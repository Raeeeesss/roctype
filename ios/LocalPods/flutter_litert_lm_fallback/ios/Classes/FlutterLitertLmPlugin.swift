import Flutter
import UIKit

/// Graceful iOS fallback plugin used when Google's optional C++ `LiteRTLM.xcframework`
/// has not been compiled locally via Bazel. On iOS 26+, ROC Type uses native Apple
/// `FoundationModels` (`FoundationModelsBridge.swift`, 0 MB download) and falls
/// back cleanly to `DeterministicSgecEngine` on older iPhones.
@objc(FlutterLitertLmPlugin)
public final class FlutterLitertLmPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "flutter_litert_lm",
            binaryMessenger: registrar.messenger()
        )
        let instance = FlutterLitertLmPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        result(
            FlutterError(
                code: "IOS_USES_APPLE_FOUNDATION_MODELS",
                message: "LiteRTLM.xcframework not bundled; deferring to Apple FoundationModels / ROC Deterministic SGEC.",
                details: nil
            )
        )
    }
}
