import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme.dart';
import 'core/store.dart';
import 'core/logger.dart';
import 'pages/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await AppStore.instance.init();
  RexLogger.start();
  FlutterError.onError = (details) {
    RexLogger.error('崩溃', 'flutter', '${details.exception}\n${details.stack}');
    FlutterError.presentError(details);
  };
  runApp(const CatRexApp());
}

class CatRexApp extends StatelessWidget {
  const CatRexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CatRex',
      debugShowCheckedModeBanner: false,
      theme: rexTheme(),
      home: const RexShell(),
    );
  }
}
