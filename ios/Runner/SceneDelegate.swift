import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    for ctx in connectionOptions.urlContexts {
      _ = KeyboardAudioHandoff.shared.handleIncomingURL(ctx.url)
    }
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    var unhandled = Set<UIOpenURLContext>()
    for ctx in URLContexts {
      if !KeyboardAudioHandoff.shared.handleIncomingURL(ctx.url) {
        unhandled.insert(ctx)
      }
    }
    if !unhandled.isEmpty {
      super.scene(scene, openURLContexts: unhandled)
    }
  }
}
