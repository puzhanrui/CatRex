import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/models.dart';
import '../core/logger.dart';

/// 发现页数据：豆瓣公开接口（自己写的请求），失败返回空列表由界面兜底。
class DoubanService {
  static const _headers = {
    'User-Agent':
        'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15',
    'Referer': 'https://movie.douban.com/',
  };

  static Future<List<VodItem>> chart(String type, {int count = 20}) async {
    // type: movie | tv
    final uri = Uri.parse(
        'https://movie.douban.com/j/search_subjects?type=$type&tag=%E7%83%AD%E9%97%A8&sort=recommend&page_limit=$count&page_start=0');
    try {
      final resp = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 12));
      if (resp.statusCode != 200) return [];
      final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final subjects = (data['subjects'] as List?) ?? [];
      return subjects.map((raw) {
        final s = Map<String, dynamic>.from(raw as Map);
        return VodItem(
          id: '${s['id'] ?? ''}',
          name: '${s['title'] ?? ''}',
          pic: '${s['cover'] ?? ''}',
          backdrop: '${s['cover'] ?? ''}',
          rating: double.tryParse('${s['rate'] ?? ''}') ?? 0,
          typeName: type == 'movie' ? '电影' : '剧集',
          sourceKey: 'douban',
          sourceName: '豆瓣',
        );
      }).where((v) => v.name.isNotEmpty).toList();
    } catch (e) {
      RexLogger.error('发现', 'douban', '豆瓣 $type 请求失败: $e');
      return [];
    }
  }

  static Future<List<VodItem>> search(String keyword) async {
    final uri = Uri.parse(
        'https://movie.douban.com/j/subject_suggest?q=${Uri.encodeQueryComponent(keyword)}');
    try {
      final resp = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 12));
      if (resp.statusCode != 200) return [];
      final list = jsonDecode(utf8.decode(resp.bodyBytes)) as List;
      return list.map((raw) {
        final s = Map<String, dynamic>.from(raw as Map);
        return VodItem(
          id: '${s['id'] ?? ''}',
          name: '${s['title'] ?? ''}',
          pic: '${s['img'] ?? ''}',
          year: '${s['year'] ?? ''}',
          typeName: '${s['type'] ?? ''}',
          sourceKey: 'douban',
          sourceName: '豆瓣',
        );
      }).where((v) => v.name.isNotEmpty).toList();
    } catch (e) {
      RexLogger.error('搜索', 'douban', '豆瓣搜索失败: $e');
      return [];
    }
  }
}
