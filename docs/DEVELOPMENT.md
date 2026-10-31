# Разработка и исходное состояние

Рабочий репозиторий: [stella88-8bit/jarvisBYstella](https://github.com/stella88-8bit/jarvisBYstella), ветка `master`. Исходная точка до документов stella — `520b98143fdcf72bad855f722e7b32932d61cd46`. Будущее направление: [нативный стек macOS](macos/STACK.md).

## Окружение

Нативная версия требует Xcode с macOS SDK и Swift. Начните с `sh scripts/doctor-macos.sh` из корня репозитория. Проверка компилирует обращения к SDK, но не собирает приложение, не подключает WhisperKit и не получает разрешения микрофона.

На компьютере подготовки 2026-10-31 обнаружены macOS 27.0.1 arm64, Xcode 27.2, Swift 6.4.2, Node 26.11.1 и npm 11.20.0. Внешняя локальная папка `.toolchain/` содержит Rust 1.99.1. Инструменты, npm cache и модели в Git не публикуются.

В этом изменении `scripts/doctor-macos.sh` прошёл: Swift 6 выполнил typecheck обращений к SwiftUI, AppKit, AVFoundation, Security, SQLite3 и os с target `arm64-apple-macosx14.0` в SDK 27.2. Это подтверждает доступность использованных символов в SDK; запуск на macOS 14 и интеграция WhisperKit не проверены.

## Исходная Rust/Tauri-версия

```sh
# Из корня репозитория, когда Rust уже доступен в PATH:
cargo metadata --no-deps --format-version 1
cargo check --locked -p jarvis-cli

cd frontend
npm ci
npm run dev -- --host 127.0.0.1
# Остановить Ctrl+C; затем:
npm run check
npm run build
```

Если Rust установлен локально предыдущей настройкой в соседней `.toolchain/`, из корня репозитория можно подключить его так:

```sh
export RUSTUP_HOME="$PWD/../.toolchain/rustup"
export CARGO_HOME="$PWD/../.toolchain/cargo"
export PATH="$CARGO_HOME/bin:$PATH"
```

Этот путь относится только к существующей рабочей папке; после клонирования в другое место требуется установленный Rust или собственный путь. Node/Rust нужны для изучения старой реализации; выбранная нативная архитектура использует Xcode/SPM.

## Фактически выполненные проверки исходной версии

Проверки ниже выполнены при первоначальной подготовке рабочей копии; они не заменяют проверку будущей нативной реализации.

| Проверка | Результат |
| --- | --- |
| `cargo metadata --no-deps` | Успешно. |
| `cargo check --locked -p jarvis-cli` | Пять ошибок: четыре обращения к модулям models отключены feature-флагами; ещё одна — `OnceCell<OutputStream>`/Send/Sync на CoreAudio в `audio/rodio.rs`. |
| `npm ci` | Зависимости установлены; npm сообщил о пропущенных install-скриптах части пакетов. |
| `npm run build` после генерации маршрутов | Успешно, с предупреждениями Sass, label accessibility и путей к двум изображениям. |
| Vite | Локальный сервер запустился и вернул HTTP 200; после проверки остановлен. |
| `npm run check` | До генерации маршрутов не найден `.routify/routes.default.js`; после — ошибка implicit any в автоматически созданном `.routify/components/[...404].svelte`. |
| GUI/голос/автономность | Не проверены. |

`npm run dev` создаёт маршруты Routify; сервер сам по себе не даёт функций Tauri. `post_build.py` содержит Windows DLL, а режимы `--sync` и `--force` удаляют/заменяют содержимое целевых папок. Не использовать их как универсальный рецепт для Mac.

Перед изменениями проверять `git status`, работать небольшими коммитами и сохранять lock-файлы. Подписи приложения, ключи, персональные записи и веса моделей хранить вне Git. Лицензии исходного проекта противоречат друг другу: `LICENSE.txt`/README указывают CC BY-NC-SA 4.0, Cargo — GPL-3.0-only; условия унаследованных частей требуют уточнения до распространения.
