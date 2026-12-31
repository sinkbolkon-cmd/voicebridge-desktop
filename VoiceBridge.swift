import SwiftUI
import AVFoundation
import UniformTypeIdentifiers
import AppKit

private let languages: [(String, String)] = [
    ("Polski", "pl"), ("English", "en"), ("Русский", "ru"), ("Deutsch", "de"),
    ("Українська", "uk"), ("Français", "fr"), ("Español", "es"), ("Italiano", "it"),
    ("Português", "pt"), ("Nederlands", "nl"), ("Čeština", "cs"), ("Slovenčina", "sk"),
    ("Svenska", "sv"), ("Dansk", "da"), ("Norsk", "no"), ("Suomi", "fi"),
    ("Türkçe", "tr"), ("العربية", "ar"), ("中文", "zh"), ("日本語", "ja"),
    ("한국어", "ko"), ("हिन्दी", "hi"), ("Română", "ro"), ("Magyar", "hu"),
    ("Ελληνικά", "el"), ("עברית", "he"), ("Tiếng Việt", "vi"), ("Bahasa Indonesia", "id"),
    ("ไทย", "th"), ("Български", "bg")
]

@MainActor final class VoiceBridgeState: NSObject, ObservableObject {
    @Published var uiLanguage = UserDefaults.standard.string(forKey: "VoiceBridgeUILanguage") ?? "pl" {
        didSet { UserDefaults.standard.set(uiLanguage, forKey: "VoiceBridgeUILanguage") }
    }
    @Published var source = "pl"
    @Published var target = "none"
    @Published var transcript = ""
    @Published var translation = ""
    @Published var status = "Gotowe do nagrania"
    @Published var recording = false
    @Published var elapsed: TimeInterval = 0
    @Published var speechModel: URL?
    @Published var translationModel: URL?
    @Published var chooseSpeech = false
    @Published var chooseTranslation = false

    override init() {
        super.init()
        status = text("Gotowe do nagrania", "Ready to record")
    }

    func text(_ polish: String, _ english: String) -> String {
        uiLanguage == "en" ? english : polish
    }

    private var recorder: AVAudioRecorder?
    private var timer: Timer?
    private var started = Date()
    private let processing = DispatchQueue(label: "VoiceBridge.transcription")
    private let whisper = Bundle.main.url(forResource: "whisper-cli", withExtension: nil, subdirectory: "Tools")!
    private let llama = Bundle.main.url(forResource: "llama-completion", withExtension: nil, subdirectory: "Tools")!

    private func captureURL() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("voicebridge-\(UUID().uuidString).wav")
    }

    private func beginPart() throws {
        let options: [String: Any] = [AVFormatIDKey: Int(kAudioFormatLinearPCM), AVSampleRateKey: 16000,
                                      AVNumberOfChannelsKey: 1, AVLinearPCMBitDepthKey: 16,
                                      AVLinearPCMIsFloatKey: false, AVLinearPCMIsBigEndianKey: false]
        let next = try AVAudioRecorder(url: captureURL(), settings: options)
        
        guard next.record() else { throw NSError(domain: "VoiceBridge", code: 1, userInfo: [NSLocalizedDescriptionKey: text("Nie można rozpocząć nagrywania.", "Could not start recording.")]) }
        recorder = next
    }

    func toggle() {
        if recording { finish(); return }
        guard speechModel != nil else { status = text("Najpierw wybierz plik modelu mowy ggml.", "Select a ggml speech model file first."); return }
        AVCaptureDevice.requestAccess(for: .audio) { allowed in
            Task { @MainActor in
                guard allowed else { self.status = self.text("Zezwól VoiceBridge na dostęp do mikrofonu.", "Allow VoiceBridge to use the microphone."); return }
                do {
                    self.transcript = ""; self.translation = ""; self.elapsed = 0
                    self.started = Date(); try self.beginPart(); self.recording = true
                    self.status = self.text("Nagrywam… pierwszy fragment pojawi się po 45 sekundach", "Recording… the first segment will appear after 45 seconds")
                    self.timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
                        Task { @MainActor in self?.tick() }
                    }
                } catch { self.status = error.localizedDescription }
            }
        }
    }

    private func tick() {
        guard recording else { return }
        elapsed = Date().timeIntervalSince(started)
        if (recorder?.currentTime ?? 0) >= 45 { rotate() }
        if elapsed >= 86_400 { finish() }
    }

    private func rotate() {
        guard let old = recorder else { return }
        old.stop(); let file = old.url
        do { try beginPart(); enqueue(file) }
        catch { recording = false; timer?.invalidate(); status = error.localizedDescription; enqueue(file) }
    }

    private func finish() {
        guard let old = recorder else { return }
        recording = false; timer?.invalidate(); old.stop(); recorder = nil
        enqueue(old.url)
        status = text("Kończę rozpoznawanie fragmentów…", "Finishing segment transcription…")
    }

    nonisolated private static func run(_ executable: URL, _ arguments: [String]) throws -> String {
        let task = Process(); task.executableURL = executable; task.arguments = arguments
        var environment = ProcessInfo.processInfo.environment
        environment["DYLD_LIBRARY_PATH"] = executable.deletingLastPathComponent().path
        task.environment = environment
        let pipe = Pipe(); task.standardOutput = pipe; task.standardError = Pipe()
        try task.run(); let data = pipe.fileHandleForReading.readDataToEndOfFile(); task.waitUntilExit()
        guard task.terminationStatus == 0 else { throw NSError(domain: "VoiceBridge", code: Int(task.terminationStatus), userInfo: [NSLocalizedDescriptionKey: "Model zakończył pracę z błędem."]) }
        return String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func enqueue(_ file: URL) {
        let speech = speechModel, translator = translationModel, from = source, to = target
        let whisperExecutable = whisper, llamaExecutable = llama
        processing.async { [weak self] in
            defer { try? FileManager.default.removeItem(at: file) }
            guard let self, let speech else { return }
            do {
                let words = try Self.run(whisperExecutable, ["-m", speech.path, "-f", file.path, "-l", from, "-t", "4", "-np", "-nt"])
                if words.isEmpty { return }
                Task { @MainActor in
                    self.transcript += (self.transcript.isEmpty ? "" : " ") + words
                    self.status = self.recording ? self.text("Nagrywam dalej • tekst jest aktualizowany", "Still recording • text is being updated") : self.text("Kończę rozpoznawanie…", "Finishing transcription…")
                }
                var translated = ""
                if to != "none", let translator {
                    let prompt = "<|im_start|>system\nTranslate from \(from) to \(to). Output only the translation.\n<|im_end|>\n<|im_start|>user\n\(words)\n<|im_end|>\n<|im_start|>assistant\n"
                    let promptFile = FileManager.default.temporaryDirectory.appendingPathComponent("voicebridge-\(UUID().uuidString).txt")
                    defer { try? FileManager.default.removeItem(at: promptFile) }
                    try prompt.write(to: promptFile, atomically: true, encoding: .utf8)
                    translated = try Self.run(llamaExecutable, ["-m", translator.path, "-f", promptFile.path, "-t", "4", "-c", "4096", "-n", "1536", "--temp", "0", "--no-conversation", "--no-display-prompt", "--no-warmup"])
                    translated = translated.replacingOccurrences(of: "<|im_end|>", with: "").replacingOccurrences(of: "[end of text]", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
                }
                Task { @MainActor in
                    if !translated.isEmpty { self.translation += (self.translation.isEmpty ? "" : " ") + translated }
                    self.status = self.recording ? self.text("Nagrywam dalej • tekst jest aktualizowany", "Still recording • text is being updated") : self.text("Gotowe", "Ready")
                }
            } catch { Task { @MainActor in self.status = self.text("Błąd fragmentu: ", "Segment error: ") + error.localizedDescription } }
        }
    }
}

struct ContentView: View {
    @StateObject private var state = VoiceBridgeState()
    private let navy = Color(red: 0.09, green: 0.13, blue: 0.25)
    private let violet = Color(red: 0.32, green: 0.29, blue: 0.85)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack { Text("▥").font(.largeTitle).foregroundStyle(violet); Text("VoiceBridge").font(.largeTitle.bold()); Spacer(); Picker(state.text("Interfejs", "Interface"), selection: $state.uiLanguage) { Text("Polski").tag("pl"); Text("English").tag("en") }.frame(width: 170); Text("●  AI offline").foregroundStyle(.green) }
                HStack {
                    Picker(state.text("Język mowy", "Speech language"), selection: $state.source) { ForEach(Array(languages.enumerated()), id: \.offset) { item in Text(item.element.0).tag(item.element.1) } }
                    Picker(state.text("Wynik", "Output"), selection: $state.target) { Text(state.text("Bez tłumaczenia", "No translation")).tag("none"); ForEach(Array(languages.enumerated()), id: \.offset) { item in Text(item.element.0).tag(item.element.1) } }
                }
                HStack {
                    Button(state.speechModel?.lastPathComponent ?? state.text("Wybierz model mowy", "Select speech model")) { state.chooseSpeech = true }
                    Button(state.translationModel?.lastPathComponent ?? state.text("Wybierz model tłumaczenia", "Select translation model")) { state.chooseTranslation = true }
                }
                VStack(spacing: 18) {
                    HStack { Text(state.status).font(.headline); Spacer(); Text(formatTime(state.elapsed)).monospacedDigit() }
                    HStack(spacing: 6) { ForEach(0..<53, id: \.self) { i in Capsule().fill(Color.cyan.opacity(0.5 + Double(i % 5) * 0.1)).frame(width: 4, height: CGFloat(9 + (i * 7) % 28)) } }
                    Button(state.recording ? state.text("■  Zakończ nagranie", "■  Stop recording") : state.text("●  Zacznij mówić", "●  Start speaking")) { state.toggle() }.keyboardShortcut(.space, modifiers: [.control, .shift]).buttonStyle(.borderedProminent).tint(Color.mint)
                }.foregroundStyle(.white).padding(24).frame(maxWidth: .infinity).background(LinearGradient(colors: [navy, violet], startPoint: .leading, endPoint: .trailing)).clipShape(RoundedRectangle(cornerRadius: 20))
                VStack(alignment: .leading, spacing: 12) {
                    HStack { Text(state.text("Twój tekst", "Your text")).font(.headline); Spacer(); Button(state.text("Kopiuj", "Copy")) { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(state.transcript, forType: .string) } }
                    TextEditor(text: $state.transcript).frame(minHeight: 130)
                    if state.target != "none" {
                        HStack { Text(state.text("Tłumaczenie", "Translation")).font(.headline); Spacer(); Button(state.text("Kopiuj", "Copy")) { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(state.translation, forType: .string) } }
                        TextEditor(text: $state.translation).frame(minHeight: 130)
                    }
                }.padding(20).background(.white).clipShape(RoundedRectangle(cornerRadius: 18))
                Text(state.text("Nagranie do 24 godzin. Co około 45 sekund VoiceBridge zapisuje fragment i rozpoznaje go podczas dalszego nagrywania.", "Record for up to 24 hours. About every 45 seconds, VoiceBridge saves a segment and transcribes it while recording continues.")).font(.caption).foregroundStyle(.secondary)
            }.padding(26)
        }.background(Color(red: 0.95, green: 0.96, blue: 0.98))
        .frame(minWidth: 690, minHeight: 670)
        .fileImporter(isPresented: $state.chooseSpeech, allowedContentTypes: [.data]) { if case let .success(url) = $0 { state.speechModel = url } }
        .fileImporter(isPresented: $state.chooseTranslation, allowedContentTypes: [.data]) { if case let .success(url) = $0 { state.translationModel = url } }
    }
    private func formatTime(_ seconds: TimeInterval) -> String {
        let n = Int(seconds); return String(format: "%02d:%02d:%02d", n/3600, (n/60)%60, n%60)
    }
}

@main struct VoiceBridgeApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

