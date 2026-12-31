# VoiceBridge 5.1 for macOS

This is the macOS source project. `build-macos.sh` builds a `.app`, a `.dmg`, and a ZIP of the app on a Mac. The GitHub Actions workflow in `.github/workflows/build-macos.yml` builds separate Intel and Apple Silicon artifacts.

The app records 45-second WAV segments while continuing to listen. It processes each saved segment on a serial queue and displays the transcript and optional translation as each part finishes. The session limit is 24 hours. Speech and translation may fall behind real time on slow hardware.

The app needs a local Whisper ggml model file and, for translation, a local Qwen3 GGUF model file. Select both paths in the app. The model files are not included in the DMG. Use [Whisper models](https://huggingface.co/ggerganov/whisper.cpp) and [Qwen3 GGUF models](https://huggingface.co/unsloth), following their licenses.

This macOS project has not yet been compiled or tested on a Mac. The Windows app remains the fully tested build. The Mac interface supports recording, transcription, translation and copying text. System-wide hotkeys, typing into another app, and Mini voice training are not yet implemented on macOS.

The generated app uses an ad-hoc signature. Public distribution to other Macs should use an Apple Developer ID signature and notarization to avoid Gatekeeper warnings.

