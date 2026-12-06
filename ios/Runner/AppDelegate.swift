import Flutter
import UIKit
import UserNotifications

// MARK: - App Delegate

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // 1. Push notifications
        if #available(iOS 10.0, *) {
            UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
        }
        application.registerForRemoteNotifications()

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

        if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "IOS26LiquidGlassNavPlugin") {
            let factory = IOS26LiquidGlassFactory(messenger: registrar.messenger())
            registrar.register(factory, withId: "uz.cordialsoft.easyenglish/ios26_liquid_glass_nav")
            registrar.register(factory, withId: "uz.cordialsoft.easyenglish/liquid_nav_bar")
        }
    }
}
