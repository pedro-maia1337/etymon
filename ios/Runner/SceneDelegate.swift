import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  /// Toque no widget com o app já aberto. Fechado, ele já abre em T2.
  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    if URLContexts.contains(where: { $0.url.scheme == "etymon" }) {
      AppDelegate.canalWidget?.invokeMethod("abrirHoje", arguments: nil)
    } else {
      super.scene(scene, openURLContexts: URLContexts)
    }
  }
}
