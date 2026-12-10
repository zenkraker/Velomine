import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    SecureStorageApiSetup.setUp(
      binaryMessenger: engineBridge.applicationRegistrar.messenger(),
      api: SecureStorage(store: SecureTokenStore())
    )
  }
}

/// The refresh token in the Keychain, for the app's generated SecureStorageApi.
private final class SecureStorage: SecureStorageApi {
  private let store: SecureTokenStore

  init(store: SecureTokenStore) {
    self.store = store
  }

  func readRefreshToken() throws -> String? {
    store.read()
  }

  func writeRefreshToken(token: String) throws -> Bool {
    store.write(token)
  }

  func clear() throws {
    _ = store.clear()
  }
}
