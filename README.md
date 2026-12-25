# Состояние — дневник симптомов

PWA-приложение (один HTML + манифест + service worker) и обёртки для Android / iOS / Windows.
Все данные хранятся только на устройстве в зашифрованном виде.

## Что где

- `www/` — сайт (GitHub Pages отдаёт именно его)
- `capacitor.config.json`, корневой `package.json` — Android/iOS сборки через Capacitor
- `electron/` — десктопная обёртка (Electron)
- `.github/workflows/build.yml` — 4 джобы: web, android, ios, windows

## Как запустить сборки

1. Создать пустой репозиторий на GitHub.
2. Запушить файлы в ветку `main`.
3. Settings → Pages → Source: **GitHub Actions** (один раз).
4. Вкладка Actions → workflow `build` → дождаться, когда все 4 джобы станут зелёными.
5. Готовые файлы: артефакты джоб `android-apk` (app-debug.apk), `ios-ipa-unsigned` (Sostoyanie-unsigned.ipa), `windows-exe` (*.exe).
6. Сайт: адрес из джобы `web` (https://<логин>.github.io/<репозиторий>/).

## Важно

- `app-debug.apk` подписан debug-ключом Capacitor и ставится на телефон (настройки → разрешить установку из этого источника).
- `Sostoyanie-unsigned.ipa` — **без подписи**. Подписывается отдельно:
  - Sideloadly / AltStore (бесплатно, свой Apple ID, переподпись раз в 7 дней);
  - или пересобрать в Xcode с командой разработчика (нужен Apple Developer аккаунт $99/год).
  После подписи ставится через Apple Configurator / Xcode / Sideloadly.
- Для iPhone проще и надёжнее: открыть сайт в Safari → Поделиться → **На экран Домой** (PWA, работает офлайн, без адресной строки).
