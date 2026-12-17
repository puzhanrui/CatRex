import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 主题（CatRex Rex 化：紫色强调、深色近黑带紫调面、浅色近白带淡粉紫、
/// 大圆角卡片/弹窗/底部面板、胶囊按钮）。
class AppTheme {
  AppTheme._();

  static const Color pink = Color(0xFF8B5CF6); // Rex 紫（原粉色强调位）
  static const Color violet = Color(0xFF7C4DFF);
  static const Color orange = Color(0xFFFF8A3D);
  static const Color accent = pink;

  static const Gradient accentGradient = LinearGradient(
    colors: [Color(0xFFFF8FB3), pink, violet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// R48 顶部黑边根因：旧值 0xFF101014（深灰）是主题
  /// scaffoldBackgroundColor，MainShell 的 SafeArea 把各页压到状态栏
  /// 以下，状态栏条带露出这层深灰，而媒体/我的/详情/播放页本体是
  /// 纯黑，交界成一条黑边（帧实测：状态栏区 RGB≈17,16,22，页面
  /// 纯黑）。biecuile 全 App 纯黑底，故深色背景统一为纯黑；卡片面
  /// darkSurface/darkChip 不变，靠面色与黑底拉开层次。靠主题底色的
  /// 页（资源/设置/搜索/配置等）随之整页纯黑，顶部不再有色差。
  /// 播放页本体本就是纯黑，此改动对它无视觉影响。
  static const Color darkBackground = Colors.black;
  static const Color darkSurface = Color(0xFF1D1A26);
  static const Color darkChip = Color(0xFF2B2738);
  static const Color lightBackground = Color(0xFFFAF7FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightChip = Color(0xFFF0EAF6);
  static const Color lightText1 = Color(0xFF1A1A1E);
  static const Color lightText2 = Color(0xFF5C5C66);
  static const Color lightText3 = Color(0xFF9A9AA5);

  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: pink,
          brightness: Brightness.dark,
          primary: pink,
          secondary: orange,
        ),
        scaffoldBackgroundColor: darkBackground,
        cardColor: darkSurface,
        dividerColor: const Color(0x14FFFFFF),
        cardTheme: const CardThemeData(
          color: darkSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(24))),
        ),
        chipTheme: const ChipThemeData(
          shape: StadiumBorder(),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(shape: const StadiumBorder()),
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: darkSurface,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28))),
          titleTextStyle: TextStyle(
              color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
          contentTextStyle: TextStyle(color: Colors.white70, fontSize: 14),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: darkSurface,
          modalBackgroundColor: darkSurface,
          shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(28))),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          hintStyle: TextStyle(color: Colors.white38),
          labelStyle: TextStyle(color: Colors.white70),
        ),
        listTileTheme: const ListTileThemeData(
          textColor: Colors.white,
          iconColor: Colors.white70,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white),
          bodySmall: TextStyle(color: Colors.white70),
          titleLarge: TextStyle(color: Colors.white),
          titleMedium: TextStyle(color: Colors.white),
          titleSmall: TextStyle(color: Colors.white),
          labelLarge: TextStyle(color: Colors.white),
          labelMedium: TextStyle(color: Colors.white70),
          labelSmall: TextStyle(color: Colors.white54),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: darkBackground,
          foregroundColor: Colors.white,
          elevation: 0,
          // R48：黑底上状态栏图标强制白色，与页面背景同色无边。
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.transparent,
        ),
      );

  static ThemeData light() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: pink,
          brightness: Brightness.light,
          primary: pink,
          secondary: orange,
        ),
        scaffoldBackgroundColor: lightBackground,
        cardColor: lightSurface,
        dividerColor: const Color(0x14000000),
        cardTheme: const CardThemeData(
          color: lightSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(24))),
        ),
        chipTheme: const ChipThemeData(
          shape: StadiumBorder(),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(shape: const StadiumBorder()),
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: lightSurface,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28))),
          titleTextStyle: TextStyle(
              color: lightText1, fontSize: 17, fontWeight: FontWeight.w600),
          contentTextStyle: TextStyle(color: lightText2, fontSize: 14),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: lightSurface,
          modalBackgroundColor: lightSurface,
          shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(28))),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          hintStyle: TextStyle(color: lightText3),
          labelStyle: TextStyle(color: lightText2),
        ),
        listTileTheme: const ListTileThemeData(
          textColor: lightText1,
          iconColor: lightText2,
        ),
        iconTheme: const IconThemeData(color: lightText1),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: lightText1),
          bodyMedium: TextStyle(color: lightText1),
          bodySmall: TextStyle(color: lightText2),
          titleLarge: TextStyle(color: lightText1),
          titleMedium: TextStyle(color: lightText1),
          titleSmall: TextStyle(color: lightText1),
          labelLarge: TextStyle(color: lightText1),
          labelMedium: TextStyle(color: lightText2),
          labelSmall: TextStyle(color: lightText2),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: lightBackground,
          foregroundColor: Colors.black87,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
      );
}

/// R87 语义色：全 App 浅色适配的统一入口。深色值与历史硬编码
/// 逐一对齐（纯黑底/1C1C22 面/2A2A33 chip/白字三档），深色
/// 视觉零回退；浅色给对应浅底/白面/深字。用法 context.text1
/// 等（变量名 ctx/sheetCtx 同样可用）。海报/视频上叠加文字、
/// 粉色按钮白字、二维码白卡不走这里，保持原色。
extension AppColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// 页面底色（深色纯黑，R48 口径）。
  Color get pageBg =>
      isDark ? AppTheme.darkBackground : AppTheme.lightBackground;

  /// 卡片/分组面。
  Color get surface =>
      isDark ? AppTheme.darkSurface : AppTheme.lightSurface;

  /// chip/输入框/次级面。
  Color get chip => isDark ? AppTheme.darkChip : AppTheme.lightChip;

  /// 主文字/主图标。
  Color get text1 => isDark ? Colors.white : AppTheme.lightText1;

  /// 次文字（深色 white70）。
  Color get text2 => isDark ? Colors.white70 : AppTheme.lightText2;

  /// 弱文字/占位（深色 white38）。
  Color get text3 => isDark ? Colors.white38 : AppTheme.lightText3;

  /// 发丝分隔线/描边。
  Color get hairline => isDark
      ? Colors.white.withValues(alpha: 0.08)
      : Colors.black.withValues(alpha: 0.08);
}
