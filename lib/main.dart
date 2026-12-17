import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme.dart';
import 'core/store.dart';
import 'core/logger.dart';
import 'pages/shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    RexLogger.error('崩溃', 'flutter', '${details.exception}\n${details.stack}');
    FlutterError.presentError(details);
  };
  runZonedGuarded(() {
    runApp(const CatRexApp());
  }, (e, s) {
    RexLogger.error('崩溃', 'zone', '$e\n$s');
  });
}

class CatRexApp extends StatefulWidget {
  const CatRexApp({super.key});
  @override
  State<CatRexApp> createState() => _CatRexAppState();
}

class _CatRexAppState extends State<CatRexApp> {
  bool _ready = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    try {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      await AppStore.instance.init().timeout(const Duration(seconds: 5));
    } catch (e) {
      _error = '$e';
    }
    try {
      RexLogger.start();
      RexLogger.flush();
    } catch (_) {}
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CatRex',
      debugShowCheckedModeBanner: false,
      theme: rexTheme(),
      home: !_ready
          ? const Scaffold(
              backgroundColor: Color(0xFF14101F),
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text('CatRex 启动中…', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ],
                ),
              ),
            )
          : (_error != null
              ? Scaffold(
                  backgroundColor: const Color(0xFF14101F),
                  body: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('启动遇到问题：$_error\n点任意处继续',
                          style: const TextStyle(color: Colors.white, fontSize: 15)),
                    ),
                  ),
                )
              : const RexShell()),
    );
  }
}
