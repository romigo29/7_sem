import Flutter
import UIKit

@main
@objc class AppDelegate:
    FlutterAppDelegate,
    FlutterImplicitEngineDelegate {

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions:
            [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        return super.application(
            application,
            didFinishLaunchingWithOptions: launchOptions
        )
    }

    func didInitializeImplicitFlutterEngine(
        _ engineBridge: FlutterImplicitEngineBridge
    ) {
        GeneratedPluginRegistrant.register(
            with: engineBridge.pluginRegistry
        )

        let batteryChannel = FlutterMethodChannel(
            name: "com.example.courses/battery/ios",
            binaryMessenger:
                engineBridge.applicationRegistrar.messenger()
        )

        batteryChannel.setMethodCallHandler { call, result in
            guard call.method == "getBatteryLevel" else {
                result(FlutterMethodNotImplemented)
                return
            }

            let device = UIDevice.current
            device.isBatteryMonitoringEnabled = true

            let level = device.batteryLevel

            guard level >= 0 else {
                result(
                    FlutterError(
                        code: "UNAVAILABLE",
                        message: "Уровень заряда недоступен",
                        details: nil
                    )
                )
                return
            }

            let percent = Int((level * 100).rounded())

            result(percent)
        }
    }
}