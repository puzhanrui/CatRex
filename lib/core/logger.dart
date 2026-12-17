import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'store.dart';

/// 简单远程日志：上报到用户自己的日志服务，与旧版共用端点，
/// 标记 CatRex-new-1.0.0 区分。失败静默，绝不影响 App。
class RexLogger {
  static const _endpoint = 'https://logs.susu888.us.ci/ingest';
  static const _token = '48a2b061e2639ea9bee325cbea1f7daf9250c6fc5333f3ac';
  static const appVersion = 'CatRex-new-1.0.0';
  static final List<Map<String, dynamic>> _queue = [];
  static Timer? _timer;
  static final List<String> recent = [];

  static void start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => flush());
    log('info', '启动', 'boot', '[stage=boot] version=$appVersion');
  }

  static void log(String level, String screen, String operation, String message) {
    final line = '${DateTime.now().toIso8601String()} [$level] $screen/$operation $message';
    recent.insert(0, line);
    if (recent.length > 200) recent.removeLast();
    _queue.add({
      'ts': DateTime.now().toUtc().toIso8601String(),
      'level': level,
      'screen': screen,
      'operation': operation,
      'message': message.length > 4000 ? message.substring(0, 4000) : message,
      'stack': '',
    });
    if (level == 'error' || _queue.length >= 20) flush();
  }

  static void info(String screen, String operation, String message) =>
      log('info', screen, operation, message);
  static void error(String screen, String operation, String message) =>
      log('error', screen, operation, message);

  static Future<void> flush() async {
    if (_queue.isEmpty) return;
    final batch = _queue.take(20).toList();
    _queue.removeRange(0, batch.length);
    try {
      final resp = await http
          .post(Uri.parse(_endpoint),
              headers: {'Content-Type': 'application/json; charset=utf-8', 'X-Ingest-Token': _token},
              body: jsonEncode({
                'deviceId': AppStore.instance.deviceId.isEmpty ? 'unknown' : AppStore.instance.deviceId,
                'appVersion': appVersion,
                'logs': batch,
              }))
          .timeout(const Duration(seconds: 10));
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        _queue.insertAll(0, batch);
      }
    } catch (_) {
      _queue.insertAll(0, batch);
      if (_queue.length > 500) _queue.removeRange(500, _queue.length);
    }
  }
}
