# VoiceBridge 5.2

VoiceBridge converts speech to text and can translate the result locally. The app interface is available in **English and Polish**. Speech recognition supports 30 languages. On Windows, the installer lets you choose a Whisper speech model and an optional Qwen3 translation model. On macOS, you select local model files inside the app.

VoiceBridge processes recordings in approximately 45-second segments while listening continues. A session can last up to 24 hours. Processing speed depends on your computer and the selected models.

[Download the latest release](https://github.com/sinkbolkon-cmd/voicebridge-desktop/releases) · [Website](https://sinkbolkon-cmd.github.io/voicebridge-desktop/)

## English: installation

**Windows 64-bit:** Download `VoiceBridge-Setup.exe` from the 5.2 release. Run the installer and choose the speech model and, if needed, a translation model. Model downloads require internet access during installation. Open VoiceBridge, select **English** or **Polski** in the Interface menu, and allow microphone access. `Ctrl+Shift+Space` starts dictation; `Ctrl+Shift+F9` starts translated dictation.

**macOS Intel and Apple Silicon:** Choose the `.dmg` that matches your Mac. Open it and drag `VoiceBridge.app` into Applications. Allow microphone access. Select a local Whisper `ggml` model for recognition; for translation, also select a local Qwen3 `GGUF` model. Models are not included in the Mac download. macOS 13 or newer is required. Choose **English** or **Polski** in the Interface menu.

The Mac app shows and copies the result in its window. System-wide typing shortcuts and Mini voice training are currently Windows features. The Windows installer is unsigned. The Mac app uses an ad-hoc signature and is not Apple notarized, so the operating system may show a warning. Check important names, numbers and translations before using the result.

## Polski: instalacja

**Windows 64-bit:** Pobierz `VoiceBridge-Setup.exe` z wydania 5.2. Uruchom instalator i wybierz model rozpoznawania oraz opcjonalny model tłumaczenia. Do pobrania modeli podczas instalacji potrzebny jest internet. W aplikacji wybierz **Polski** albo **English** w menu Interfejs i zezwól na użycie mikrofonu. `Ctrl+Shift+Spacja` rozpoczyna dyktowanie, a `Ctrl+Shift+F9` dyktowanie z tłumaczeniem.

**macOS Intel i Apple Silicon:** Wybierz `.dmg` odpowiedni dla swojego Maca. Otwórz go i przeciągnij `VoiceBridge.app` do Aplikacji. Zezwól na dostęp do mikrofonu. Wskaż lokalny model Whisper `ggml` do rozpoznawania, a do tłumaczenia także model Qwen3 `GGUF`. Modele nie są dołączone do pliku Mac. Wymagany jest macOS 13 lub nowszy. W menu Interfejs wybierz **Polski** lub **English**.

Wersja Mac pokazuje i kopiuje tekst w oknie. Globalne skróty wpisujące tekst do innych programów i trenowanie Mini są obecnie dostępne na Windowsie. Instalator Windows nie ma podpisu cyfrowego. Aplikacja Mac ma podpis tymczasowy i nie jest notaryzowana przez Apple, więc system może pokazać ostrzeżenie. Sprawdzaj ważne nazwy, liczby i tłumaczenia.

## Build from source / Budowanie ze źródeł

The macOS source is in `VoiceBridge.swift`, `Info.plist`, and `build-macos.sh`. The workflow at `.github/workflows/build-macos.yml` builds separate Intel and Apple Silicon artifacts. / Kod macOS jest w tych plikach, a workflow buduje osobne wersje dla Intela i Apple Silicon.
