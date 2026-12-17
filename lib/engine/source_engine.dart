import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_js/flutter_js.dart';
import 'package:http/http.dart' as http;
import '../core/models.dart';
import '../core/logger.dart';

const _ua =
    'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1';

Future<http.Response> _get(String url, {Map<String, String>? headers}) =>
    http.get(Uri.parse(url), headers: {'User-Agent': _ua, ...?headers}).timeout(const Duration(seconds: 20));

String _s(dynamic v) => v == null ? '' : '$v';

/// 解析用户添加的源地址：
/// - .js / .js.md5 -> JS 源（单站点）
/// - .json 配置 -> 解析 sites（CMS 站点可用；csp_ 原生站点不支持并标注）
/// - 其他 http 地址 -> 按 CMS JSON 接口处理
Future<List<SourceSite>> parseSourceConfig(String url) async {
  final u = url.trim();
  if (u.endsWith('.js') || u.endsWith('.js.md5')) {
    final host = Uri.parse(u).host;
    return [SourceSite(key: 'js-$host', name: host, type: 'js', api: u)];
  }
  final resp = await _get(u);
  if (resp.statusCode != 200) throw Exception('拉取配置失败 HTTP ${resp.statusCode}');
  final text = utf8.decode(resp.bodyBytes);
  dynamic data;
  try {
    data = jsonDecode(text);
  } catch (_) {
    // 不是 JSON，当作 CMS 接口地址
    return [SourceSite(key: 'cms-${Uri.parse(u).host}', name: Uri.parse(u).host, type: 'cms', api: u)];
  }
  if (data is Map && data['sites'] is List) {
    final sites = <SourceSite>[];
    for (final raw in data['sites'] as List) {
      final s = Map<String, dynamic>.from(raw as Map);
      final api = _s(s['api']);
      final type = (s['type'] as num?)?.toInt() ?? 0;
      if (api.endsWith('.js') || api.endsWith('.js.md5')) {
        sites.add(SourceSite(key: _s(s['key']), name: _s(s['name']), type: 'js', api: api));
      } else if (type == 0 || type == 1) {
        sites.add(SourceSite(key: _s(s['key']), name: _s(s['name']), type: 'cms', api: api));
      } else {
        RexLogger.info('源', 'config', '跳过不支持的站点 ${_s(s['name'])} type=$type api=$api');
      }
    }
    if (sites.isEmpty) throw Exception('配置里没有可用站点（仅支持 CMS 与 JS 源）');
    return sites;
  }
  return [SourceSite(key: 'cms-${Uri.parse(u).host}', name: Uri.parse(u).host, type: 'cms', api: u)];
}

abstract class SiteEngine {
  Future<List<VodItem>> home();
  Future<List<VodItem>> search(String keyword);
  Future<VodDetail> detail(VodItem item);
  Future<String> playUrl(String flag, String episodeUrl);
}

SiteEngine engineFor(SourceSite site) =>
    site.type == 'js' ? JsSiteEngine(site) : CmsSiteEngine(site);

// ---------------- CMS（苹果 CMS v10 JSON） ----------------
class CmsSiteEngine implements SiteEngine {
  final SourceSite site;
  CmsSiteEngine(this.site);

  Uri _uri(Map<String, String> q) {
    final base = Uri.parse(site.api);
    return base.replace(queryParameters: {...base.queryParameters, ...q});
  }

  VodItem _item(Map<String, dynamic> v) => VodItem(
        id: _s(v['vod_id']),
        name: _s(v['vod_name']),
        pic: _s(v['vod_pic']),
        year: _s(v['vod_year']),
        area: _s(v['vod_area']),
        typeName: _s(v['type_name']),
        remarks: _s(v['vod_remarks']),
        overview: _s(v['vod_content']).replaceAll(RegExp(r'<[^>]+>'), ''),
        rating: double.tryParse(_s(v['vod_score'])) ?? 0,
        sourceKey: site.key,
        sourceName: site.name,
      );

  Future<List<VodItem>> _list(Map<String, String> q) async {
    final resp = await _get(_uri(q).toString());
    if (resp.statusCode != 200) throw Exception('CMS 请求失败 HTTP ${resp.statusCode}');
    final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    final list = (data['list'] as List?) ?? [];
    return list.map((e) => _item(Map<String, dynamic>.from(e as Map))).toList();
  }

  @override
  Future<List<VodItem>> home() => _list({'ac': 'detail', 'pg': '1'});

  @override
  Future<List<VodItem>> search(String keyword) => _list({'ac': 'detail', 'wd': keyword});

  @override
  Future<VodDetail> detail(VodItem item) async {
    final items = await _list({'ac': 'detail', 'ids': item.id});
    if (items.isEmpty) throw Exception('详情为空');
    // 需要播放地址，重新取原始 JSON
    final resp = await _get(_uri({'ac': 'detail', 'ids': item.id}).toString());
    final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    final v = Map<String, dynamic>.from((data['list'] as List).first as Map);
    final froms = _s(v['vod_play_from']).split(r'$$$');
    final urls = _s(v['vod_play_url']).split(r'$$$');
    final lines = <PlayLine>[];
    for (var i = 0; i < urls.length; i++) {
      final eps = <Episode>[];
      for (final part in urls[i].split('#')) {
        final seg = part.split(r'$');
        if (seg.length >= 2 && seg[1].startsWith('http')) {
          eps.add(Episode(seg[0].isEmpty ? '播放' : seg[0], seg[1]));
        } else if (part.startsWith('http')) {
          eps.add(Episode('播放', part));
        }
      }
      if (eps.isNotEmpty) {
        lines.add(PlayLine(i < froms.length && froms[i].isNotEmpty ? froms[i] : '线路${i + 1}', eps));
      }
    }
    return VodDetail(_item(v), lines);
  }

  @override
  Future<String> playUrl(String flag, String episodeUrl) async => episodeUrl;
}

// ---------------- JS 源（QuickJS，自己写的宿主桥） ----------------
class JsSiteEngine implements SiteEngine {
  final SourceSite site;
  JavascriptRuntime? _js;
  Completer<String>? _pending;
  JsSiteEngine(this.site);

  Future<String> _fetchScript() async {
    var url = site.api;
    if (url.endsWith('.md5')) {
      final md5Resp = await _get(url);
      final expected = utf8.decode(md5Resp.bodyBytes).trim().toLowerCase();
      url = url.substring(0, url.length - 4);
      final resp = await _get(url);
      if (resp.statusCode != 200) throw Exception('拉取 index.js 失败 HTTP ${resp.statusCode}');
      final actual = md5.convert(resp.bodyBytes).toString();
      if (expected.isNotEmpty && expected != actual) {
        RexLogger.error('源', 'js-md5', 'md5 校验不一致 expected=$expected actual=$actual');
      }
      return utf8.decode(resp.bodyBytes);
    }
    final resp = await _get(url);
    if (resp.statusCode != 200) throw Exception('拉取 JS 源失败 HTTP ${resp.statusCode}');
    return utf8.decode(resp.bodyBytes);
  }

  Future<void> _ensureRuntime() async {
    if (_js != null) return;
    final code = await _fetchScript();
    // Node 服务端源（唐三这类）在 QuickJS 里跑不了，诚实降级
    final nodeMarkers = ['createServer', 'fastify', 'require("http")', "require('http')", 'node:http', 'process.env.PORT'];
    if (nodeMarkers.any(code.contains)) {
      throw Exception('这是 Node 服务端源，需要 Node 运行时，当前版本暂不支持（可在资源库换 CMS/JS 源）');
    }
    final js = getJavascriptRuntime();
    _js = js;
    js.onMessage('rexResult', (dynamic args) {
      final c = _pending;
      if (c != null && !c.isCompleted) c.complete('$args');
    });
    js.onMessage('rexReq', (dynamic args) async {
      try {
        final req = jsonDecode('$args') as Map<String, dynamic>;
        final id = req['id'];
        final opt = (req['opt'] as Map?) ?? {};
        final headers = <String, String>{'User-Agent': _ua};
        final h = opt['headers'];
        if (h is Map) h.forEach((k, v) => headers['$k'] = '$v');
        http.Response resp;
        final method = _s(opt['method']).toUpperCase();
        if (method == 'POST') {
          resp = await http
              .post(Uri.parse(_s(req['url'])), headers: headers, body: opt['data'] is String ? opt['data'] : jsonEncode(opt['data'] ?? {}))
              .timeout(const Duration(seconds: 20));
        } else {
          resp = await _get(_s(req['url']), headers: headers);
        }
        final payload = jsonEncode({'content': utf8.decode(resp.bodyBytes, allowMalformed: true), 'code': resp.statusCode});
        js.evaluate('globalThis.__rexResolve($id, ${jsonEncode(payload)})');
      } catch (e) {
        RexLogger.error('源', 'js-req', '宿主请求失败: $e');
      }
    });
    js.onMessage('rexLog', (dynamic args) {
      RexLogger.info('源', 'js-print', '$args');
    });
    final host = '''
globalThis.__rexPending = {};
globalThis.__rexSeq = 0;
globalThis.__rexResolve = function(id, payload) {
  var p = globalThis.__rexPending[id];
  if (p) { delete globalThis.__rexPending[id]; p(JSON.parse(payload)); }
};
globalThis.req = function(url, opt) {
  return new Promise(function(resolve) {
    var id = ++globalThis.__rexSeq;
    globalThis.__rexPending[id] = resolve;
    sendMessage('rexReq', JSON.stringify({id: id, url: url, opt: opt || {}}));
  });
};
globalThis.request = globalThis.req;
globalThis.fetch = function(url, opt) {
  return globalThis.req(url, opt).then(function(r) {
    return { status: r.code, text: function() { return Promise.resolve(r.content); },
             json: function() { return Promise.resolve(JSON.parse(r.content)); } };
  });
};
globalThis.print = function() { sendMessage('rexLog', Array.prototype.join.call(arguments, ' ')); };
globalThis.console = { log: globalThis.print, error: globalThis.print, warn: globalThis.print };
globalThis.local = { get: function() { return ''; }, set: function() {}, delete: function() {} };
globalThis.md5X = function(s) { return globalThis.__rexMd5(String(s)); };
globalThis.base64Encode = function(s) { return globalThis.__rexB64e(String(s)); };
globalThis.base64Decode = function(s) { return globalThis.__rexB64d(String(s)); };
''';
    js.evaluate(_md5Js);
    js.evaluate(_b64Js);
    js.evaluate(host);
    var transformed = code
        .replaceAll(RegExp(r'^\s*import\s+.*$', multiLine: true), '')
        .replaceAll('export default', 'globalThis.__spider =')
        .replaceAll(RegExp(r'export\s*\{[^}]*\};?'), '');
    final r = js.evaluate(transformed);
    if (r.isError) {
      throw Exception('JS 源加载失败: ${r.stringResult}');
    }
    final check = js.evaluate('typeof globalThis.__spider');
    if (check.stringResult != 'object') {
      throw Exception('JS 源未导出 spider 对象（可能为 Node 服务端源，暂不支持）');
    }
    // init
    await _call('init', [jsonEncode({'skey': site.key, 'stype': 3, 'ext': ''})], rawArgs: true);
  }

  Future<dynamic> _call(String method, List<String> jsonArgs, {bool rawArgs = false}) async {
    await _ensureRuntime();
    final js = _js!;
    _pending = Completer<String>();
    final args = jsonArgs.join(',');
    final script = '''
(async function() {
  try {
    var fn = globalThis.__spider['$method'];
    if (!fn) { sendMessage('rexResult', JSON.stringify({__error: '源未实现 $method'})); return; }
    var r = await fn($args);
    sendMessage('rexResult', typeof r === 'string' ? r : JSON.stringify(r));
  } catch (e) {
    sendMessage('rexResult', JSON.stringify({__error: String(e && e.message || e)}));
  }
})();
''';
    js.evaluate(script);
    final text = await _pending!.future.timeout(const Duration(seconds: 30),
        onTimeout: () => throw Exception('JS 源 $method 超时'));
    dynamic data;
    try {
      data = jsonDecode(text);
    } catch (_) {
      return text;
    }
    if (data is Map && data['__error'] != null) {
      throw Exception('JS 源 $method 失败: ${data['__error']}');
    }
    return data;
  }

  VodItem _item(Map<String, dynamic> v) => VodItem(
        id: _s(v['vod_id']),
        name: _s(v['vod_name']),
        pic: _s(v['vod_pic']),
        year: _s(v['vod_year']),
        area: _s(v['vod_area']),
        typeName: _s(v['type_name']),
        remarks: _s(v['vod_remarks']),
        overview: _s(v['vod_content']).replaceAll(RegExp(r'<[^>]+>'), ''),
        sourceKey: site.key,
        sourceName: site.name,
      );

  List<VodItem> _items(dynamic data) {
    if (data is Map && data['list'] is List) {
      return (data['list'] as List)
          .map((e) => _item(Map<String, dynamic>.from(e as Map)))
          .where((v) => v.name.isNotEmpty)
          .toList();
    }
    return [];
  }

  @override
  Future<List<VodItem>> home() async {
    final home = await _call('home', ['false']);
    final vod = await _call('homeVod', []);
    final items = _items(vod);
    if (items.isNotEmpty) return items;
    // 退化：取第一个分类
    if (home is Map && home['class'] is List && (home['class'] as List).isNotEmpty) {
      final first = Map<String, dynamic>.from((home['class'] as List).first as Map);
      final cat = await _call('category', [jsonEncode(_s(first['type_id'])), '1', 'false', '{}']);
      return _items(cat);
    }
    return [];
  }

  @override
  Future<List<VodItem>> search(String keyword) async {
    final data = await _call('search', [jsonEncode(keyword), 'false']);
    return _items(data);
  }

  @override
  Future<VodDetail> detail(VodItem item) async {
    final data = await _call('detail', [jsonEncode(item.id)]);
    final items = _items(data);
    if (items.isEmpty) throw Exception('详情为空');
    final v = Map<String, dynamic>.from(((data as Map)['list'] as List).first as Map);
    final froms = _s(v['vod_play_from']).split(r'$$$');
    final urls = _s(v['vod_play_url']).split(r'$$$');
    final lines = <PlayLine>[];
    for (var i = 0; i < urls.length; i++) {
      final eps = <Episode>[];
      for (final part in urls[i].split('#')) {
        final seg = part.split(r'$');
        if (seg.length >= 2) {
          eps.add(Episode(seg[0].isEmpty ? '播放' : seg[0], seg.sublist(1).join(r'$')));
        } else if (part.isNotEmpty) {
          eps.add(Episode('播放', part));
        }
      }
      if (eps.isNotEmpty) {
        lines.add(PlayLine(i < froms.length && froms[i].isNotEmpty ? froms[i] : '线路${i + 1}', eps));
      }
    }
    return VodDetail(_item(v), lines);
  }

  @override
  Future<String> playUrl(String flag, String episodeUrl) async {
    if (episodeUrl.startsWith('http') &&
        (episodeUrl.contains('.m3u8') || episodeUrl.contains('.mp4'))) {
      return episodeUrl;
    }
    final data = await _call('play', [jsonEncode(flag), jsonEncode(episodeUrl), '[]']);
    if (data is Map && _s(data['url']).isNotEmpty) return _s(data['url']);
    return episodeUrl;
  }
}

// 纯 JS md5（自己写的紧凑实现，供源脚本 md5X 同步调用）
const _md5Js = r'''
globalThis.__rexMd5 = function(input) {
  function rl(n, c) { return (n << c) | (n >>> (32 - c)); }
  function add(x, y) { var l = (x & 0xffff) + (y & 0xffff); var m = (x >> 16) + (y >> 16) + (l >> 16); return (m << 16) | (l & 0xffff); }
  var K = [], S = [7,12,17,22,7,12,17,22,7,12,17,22,7,12,17,22,5,9,14,20,5,9,14,20,5,9,14,20,5,9,14,20,4,11,16,23,4,11,16,23,4,11,16,23,4,11,16,23,6,10,15,21,6,10,15,21,6,10,15,21,6,10,15,21];
  for (var i = 0; i < 64; i++) K[i] = Math.floor(Math.abs(Math.sin(i + 1)) * 4294967296);
  var str = unescape(encodeURIComponent(input));
  var words = [];
  for (i = 0; i < str.length; i++) words[i >> 2] |= str.charCodeAt(i) << ((i % 4) * 8);
  words[str.length >> 2] |= 0x80 << ((str.length % 4) * 8);
  words[(((str.length + 8) >> 6) + 1) * 16 - 2] = str.length * 8;
  var a0 = 0x67452301, b0 = 0xefcdab89, c0 = 0x98badcfe, d0 = 0x10325476;
  for (var j = 0; j < words.length; j += 16) {
    var a = a0, b = b0, c = c0, d = d0;
    for (i = 0; i < 64; i++) {
      var f, g;
      if (i < 16) { f = (b & c) | (~b & d); g = i; }
      else if (i < 32) { f = (d & b) | (~d & c); g = (5 * i + 1) % 16; }
      else if (i < 48) { f = b ^ c ^ d; g = (3 * i + 5) % 16; }
      else { f = c ^ (b | ~d); g = (7 * i) % 16; }
      var tmp = d; d = c; c = b;
      b = add(b, rl(add(add(a, f), add(K[i], words[j + g] | 0)), S[i]));
      a = tmp;
    }
    a0 = add(a0, a); b0 = add(b0, b); c0 = add(c0, c); d0 = add(d0, d);
  }
  function hex(n) { var s = ''; for (var i = 0; i < 4; i++) { var byte = (n >> (i * 8)) & 0xff; s += (byte < 16 ? '0' : '') + byte.toString(16); } return s; }
  return hex(a0) + hex(b0) + hex(c0) + hex(d0);
};
''';

const _b64Js = r'''
globalThis.__rexB64e = function(s) {
  var chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
  var str = unescape(encodeURIComponent(s)), out = '';
  for (var i = 0; i < str.length; i += 3) {
    var a = str.charCodeAt(i), b = i + 1 < str.length ? str.charCodeAt(i + 1) : 0, c = i + 2 < str.length ? str.charCodeAt(i + 2) : 0;
    out += chars[a >> 2] + chars[((a & 3) << 4) | (b >> 4)] +
      (i + 1 < str.length ? chars[((b & 15) << 2) | (c >> 6)] : '=') +
      (i + 2 < str.length ? chars[c & 63] : '=');
  }
  return out;
};
globalThis.__rexB64d = function(s) {
  var chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
  s = s.replace(/[^A-Za-z0-9+/=]/g, '');
  var out = '';
  for (var i = 0; i < s.length; i += 4) {
    var a = chars.indexOf(s[i]), b = chars.indexOf(s[i + 1]);
    var c = s[i + 2] === '=' ? 0 : chars.indexOf(s[i + 2]);
    var d = s[i + 3] === '=' ? 0 : chars.indexOf(s[i + 3]);
    out += String.fromCharCode((a << 2) | (b >> 4));
    if (s[i + 2] !== '=') out += String.fromCharCode(((b & 15) << 4) | (c >> 2));
    if (s[i + 3] !== '=') out += String.fromCharCode(((c & 3) << 6) | d);
  }
  return decodeURIComponent(escape(out));
};
''';
