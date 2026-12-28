# Нативная часть iOS (безопасность)

Файлы для подписанной сборки в Xcode (для App Store). В CI-сборку без подписи не подключены.

- `SostoyanieSecure.swift` — Capacitor-плагин: ключ шифрования в iOS Keychain
  (`kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly` + `.userPresence` → Face ID / Touch ID),
  метод `loadKey()` отдаёт ключ только после биометрической проверки.
- `SostoyanieSecure.m` — регистрация плагина (CAP_PLUGIN).
- `PrivacyInfo.xcprivacy` — Privacy Manifest: трекинга нет, данные не собираются,
  used API: UserDefaults (CA92.1), FileTimestamp (C617.1).

## Как подключить (в Xcode на Mac)
1. `npx cap add ios && npx cap sync ios` (или открыть `ios/App/App.xcworkspace`).
2. Перетащить `SostoyanieSecure.swift`, `SostoyanieSecure.m`, `PrivacyInfo.xcprivacy`
   в `App` target (Copy items if needed).
3. В `Info.plist` добавить (если ещё нет):
   - `NSFaceIDUsageDescription` — «Face ID используется, чтобы разблокировать данные приложения»
   - `ITSAppUsesNonExemptEncryption` = NO (используется только стандартное шифрование ОС)
4. В JS: после `importKey`/`deriveKey` вызывать
   `Capacitor.Plugins.SostoyanieSecure.saveKey({key: b64})`,
   при старте — `loadKey()` (спросит Face ID) → `importKey('raw', ...)`.
   localStorage `sost.wrap` при этом не нужен (ключ только в Keychain).
5. App Store Connect → App Privacy: «Data Not Collected»; указать политику конфиденциальности и Support URL.
