#!/bin/sh
# Проверяет инструменты и доступность выбранных Apple API; не запускает ассистента.
set -eu

if [ "$(uname -s)" != Darwin ]; then
    printf '%s\n' 'Требуется macOS с Xcode и macOS SDK.' >&2
    exit 1
fi

printf 'Архитектура: %s\n' "$(uname -m)"
sw_vers -productVersion
xcodebuild -version
xcrun swift --version
xcrun --sdk macosx --show-sdk-version

if [ "$(uname -m)" != arm64 ]; then
    printf '%s\n' 'Начальная целевая платформа проекта — Apple Silicon arm64.' >&2
    exit 1
fi

probe_dir=$(mktemp -d "${TMPDIR:-/tmp}/jarvis-sdk.XXXXXX")
trap 'rm -rf "$probe_dir"' EXIT HUP INT TERM
cat > "$probe_dir/Probe.swift" <<'SWIFT'
import AppKit
import AVFoundation
import Foundation
import Observation
import Security
import SQLite3
import SwiftUI
import os

@available(macOS 14.0, *)
@MainActor
func checkSDKTypes() {
    _ = AVAudioEngine.self
    _ = AVAudioConverter.self
    _ = AVAudioPlayerNode.self
    _ = AVSpeechSynthesizer.self
    _ = AVSpeechSynthesisVoice.speechVoices
    _ = NSWorkspace.shared
    _ = MenuBarExtra("JARVIS", systemImage: "mic") { Text("Говорить") }
    _ = kSecClassGenericPassword
    _ = sqlite3_libversion
    _ = Logger(subsystem: "com.stella.jarvis", category: "sdk-probe")
}
SWIFT
xcrun swiftc -typecheck -swift-version 6 \
    -target arm64-apple-macosx14.0 \
    -module-cache-path "$probe_dir/ModuleCache" "$probe_dir/Probe.swift"
printf '%s\n' 'Проверка Apple SDK прошла. Модели, микрофон и приложение не проверялись.'
