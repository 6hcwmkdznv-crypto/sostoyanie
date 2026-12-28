import Foundation
import Capacitor
import LocalAuthentication
import Security

/// Нативный плагин: хранит ключ шифрования в iOS Keychain с защитой Face ID / Touch ID
/// и отдаёт его только после биометрической проверки.
/// (файл лежит в репозитории; подключается к target App при подписанной сборке в Xcode)
@objc(SostoyanieSecurePlugin)
public class SostoyanieSecurePlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "SostoyanieSecurePlugin"
    public let jsName = "SostoyanieSecure"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "saveKey", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "loadKey", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "deleteKey", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "hasKey", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "biometricAvailable", returnType: CAPPluginReturnPromise)
    ]

    private let service = "com.sostoyanie.app.key"
    private let account = "vault"

    private func baseQuery() -> [String: Any] {
        return [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }

    @objc func saveKey(_ call: CAPPluginCall) {
        guard let key = call.getString("key"), let data = Data(base64Encoded: key) else {
            call.reject("bad key"); return
        }
        SecItemDelete(baseQuery() as CFDictionary)
        guard let access = SecAccessControlCreateWithFlags(nil, kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly, .userPresence, nil) else {
            call.reject("access control"); return
        }
        var q = baseQuery()
        q[kSecValueData as String] = data
        q[kSecAttrAccessControl as String] = access
        let status = SecItemAdd(q as CFDictionary, nil)
        if status == errSecSuccess { call.resolve(["ok": true]) } else { call.reject("keychain \(status)") }
    }

    @objc func loadKey(_ call: CAPPluginCall) {
        let ctx = LAContext()
        ctx.localizedReason = "Разблокировать данные"
        var q = baseQuery()
        q[kSecReturnData as String] = true
        q[kSecUseAuthenticationContext as String] = ctx
        var item: CFTypeRef?
        let status = SecItemCopyMatching(q as CFDictionary, &item)
        if status == errSecSuccess, let d = item as? Data {
            call.resolve(["key": d.base64EncodedString()])
        } else if status == errSecItemNotFound {
            call.resolve(["key": NSNull()])
        } else {
            call.reject("keychain \(status)")
        }
    }

    @objc func deleteKey(_ call: CAPPluginCall) {
        SecItemDelete(baseQuery() as CFDictionary)
        call.resolve(["ok": true])
    }

    @objc func hasKey(_ call: CAPPluginCall) {
        var q = baseQuery()
        q[kSecReturnAttributes as String] = true
        q[kSecUseAuthenticationUI as String] = kSecUseAuthenticationUIFail
        var item: CFTypeRef?
        let status = SecItemCopyMatching(q as CFDictionary, &item)
        call.resolve(["has": status == errSecSuccess || status == errSecInteractionNotAllowed])
    }

    @objc func biometricAvailable(_ call: CAPPluginCall) {
        let ctx = LAContext()
        var err: NSError?
        let ok = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err)
        call.resolve(["available": ok, "biometryType": ctx.biometryType.rawValue])
    }
}
