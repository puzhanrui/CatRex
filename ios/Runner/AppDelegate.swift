import Flutter
import UIKit

// CatRex 自定义启动：沿用能在 iOS 15.3.1 正常打开的 CatFlix 同款
// storyboard 生命周期，不采用 UIScene 自动迁移。
@objc(AppDelegate) class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    window?.backgroundColor = UIColor(red: 0.08, green: 0.06, blue: 0.12, alpha: 1)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
