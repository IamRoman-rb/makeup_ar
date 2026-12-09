import Flutter
import Security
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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "MakeupDatabaseKey") {
      DatabaseKeyChannel.register(messenger: registrar.messenger())
    }
  }
}

/// Clave de la base local (docs/ar_engine/LOCAL_DB.md §Cifrado): 32 bytes
/// aleatorios en el Keychain, solo en este dispositivo y sin iCloud.
/// Mismo canal que MainActivity.kt.
enum DatabaseKeyChannel {
  private static let service = "makeup.db_key"
  private static let account = "local_db"

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "makeup/db_key", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "loadOrCreate":
        DispatchQueue.global(qos: .userInitiated).async {
          let value = loadOrCreate()
          DispatchQueue.main.async {
            if let key = value {
              result(key)
            } else {
              result(FlutterError(code: "db_key", message: "Keychain", details: nil))
            }
          }
        }
      case "reset":
        SecItemDelete(baseQuery() as CFDictionary)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func baseQuery() -> [String: Any] {
    return [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
    ]
  }

  private static func loadOrCreate() -> String? {
    var query = baseQuery()
    query[kSecReturnData as String] = true
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    var item: CFTypeRef?
    if SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
       let data = item as? Data, data.count == 32 {
      return hex(data)
    }
    var bytes = [UInt8](repeating: 0, count: 32)
    guard SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes) == errSecSuccess else { return nil }
    let data = Data(bytes)
    SecItemDelete(baseQuery() as CFDictionary)
    var add = baseQuery()
    add[kSecValueData as String] = data
    add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
    guard SecItemAdd(add as CFDictionary, nil) == errSecSuccess else { return nil }
    return hex(data)
  }

  private static func hex(_ data: Data) -> String {
    return data.map { String(format: "%02x", $0) }.joined()
  }
}
