const download = document.getElementById('release-link');
const repo = document.getElementById('repo-link');
const language = document.getElementById('site-language');
const isPages = location.hostname.endsWith('.github.io');

if (isPages) {
  const owner = location.hostname.slice(0, -'.github.io'.length);
  const project = location.pathname.split('/').filter(Boolean)[0] || `${owner}.github.io`;
  const base = `https://github.com/${encodeURIComponent(owner)}/${encodeURIComponent(project)}`;
  download.href = `${base}/releases/tag/v5.2`;
  repo.href = base;
} else {
  download.href = '../VoiceBridge-Setup.exe';
  repo.href = 'https://github.com/sinkbolkon-cmd/voicebridge-desktop';
}

const translations = new Map(Object.entries({
  'Możliwości': 'Features',
  'Modele': 'Models',
  'Jak zacząć': 'Get started',
  'Pobierz ↗': 'Download ↗',
  'Aplikacja na Windows i macOS · AI lokalnie': 'Windows and macOS app · Local AI',
  'Mów swobodnie.': 'Speak naturally.',
  'VoiceBridge zapisze słowa.': 'VoiceBridge writes your words.',
  'Dyktuj po polsku, angielsku i w 28 innych językach. Tłumacz wypowiedzi, wpisuj wynik w wybranym programie i ucz VoiceBridge Mini swojego głosu.': 'Dictate in Polish, English, and 28 other languages. Translate speech, type the result into your chosen program on Windows, and train VoiceBridge Mini on your voice.',
  'Pobierz VoiceBridge': 'Download VoiceBridge',
  'Zobacz, jak działa': 'See how it works',
  'Windows 64-bit i projekt macOS · Możliwość pracy bez internetu po pobraniu modeli': 'Windows 64-bit and macOS Intel or Apple Silicon · Can work offline after models are downloaded',
  '●  AI lokalnie': '●  Local AI',
  'Wybierz model mowy i tłumaczenia niezależnie.': 'Choose speech and translation models independently.',
  'języków do wyboru': 'supported languages',
  'modeli mowy': 'speech models',
  'modele tłumaczenia': 'translation models',
  'za korzystanie z aplikacji': 'to use the app',
  '0 zł': 'Free',
  'MOŻLIWOŚCI': 'FEATURES',
  'Od głosu do gotowego tekstu': 'From speech to finished text',
  'Wszystkie najważniejsze funkcje są w jednym oknie. Możesz też dyktować bez przełączania się z programu, w którym pracujesz.': 'The main features live in one window. On Windows, you can also dictate without leaving the app you are working in.',
  'Rozpoznawanie mowy': 'Speech recognition',
  'Wybierz język oraz model. Nagrywaj zdania i poprawiaj transkrypcję przed dalszym użyciem.': 'Choose a language and a model. Record speech and correct the transcript before using it.',
  'Tłumaczenie': 'Translation',
  'Przełączaj się między lekkim Qwen3 1,7B, uniwersalnym 4B i dużym 30B-A3B.': 'Choose between the light Qwen3 1.7B, general 4B, and large 30B-A3B models.',
  'Dyktowanie skrótem': 'Dictation shortcut',
  'Spacja': 'Space',
  'zapisuje oryginał.': 'types the original.',
  'wpisuje przekład.': 'types the translation.',
  'Trening Mini': 'Mini training',
  'Popraw rozpoznany tekst i użyj nagrania do lokalnego treningu VoiceBridge Mini na swoim głosie.': 'Correct recognized text and use the recording to train VoiceBridge Mini locally on your voice.',
  'DOBIERZ ZESTAW': 'CHOOSE YOUR MODELS',
  'Od lekkiego do zaawansowanego': 'From light to advanced',
  'W instalatorze wybierasz tylko te modele, których potrzebujesz. Możesz doinstalować kolejne później.': 'On Windows, choose only the models you need in the installer. You can add more later.',
  'Model do lokalnego dostrajania na Twoim głosie. Na początku ma podstawową jakość.': 'A model you can tune locally to your voice. Its initial accuracy is basic.',
  'Lekkie modele do swobodnego dyktowania.': 'Light models for everyday dictation.',
  'Dokładniejsze rozpoznawanie przy dłuższym czasie pracy.': 'More accurate recognition with longer processing time.',
  'Duże modele do wymagających nagrań. Pełny Large v3 może działać wolno na procesorze.': 'Large models for demanding recordings. The full Large v3 can run slowly on a CPU.',
  'Lekki wybór do prostych zdań.': 'A light choice for simple sentences.',
  'Uniwersalny model do codziennego użytku.': 'A general model for daily use.',
  'Wariant dla mocnego komputera. Zalecane 32 GB RAM lub około 24 GB VRAM.': 'For a powerful computer. About 32 GB RAM or 24 GB VRAM is recommended.',
  'Jakość i szybkość zależą od języka, nagrania oraz komputera. Każdy ważny wynik warto sprawdzić.': 'Quality and speed depend on language, recording, and hardware. Review important results.',
  'PIERWSZE KROKI': 'FIRST STEPS',
  'Gotowe w trzech krokach': 'Ready in three steps',
  'Pobierz instalator': 'Download the app',
  'Uruchom go na Windows i wybierz lekki zestaw, zestaw na co dzień albo modele dla mocnego komputera.': 'Run the Windows installer and choose models, or download the matching DMG for your Mac.',
  'Wybierz języki': 'Choose languages',
  'Ustaw język mowy, wynik oraz modele. Do rozpoznawania bez tłumaczenia wybierz „Bez tłumaczenia”.': 'Set the spoken language, output language, and models. Choose “No translation” for transcription only.',
  'Powiedz zdanie': 'Speak a sentence',
  'Kliknij przycisk nagrywania lub użyj skrótu klawiszowego. Po nagraniu możesz poprawić i skopiować tekst.': 'Click Record or use a Windows shortcut. You can review and copy the resulting text.',
  'POBIERANIE': 'DOWNLOAD',
  'Wypróbuj VoiceBridge': 'Try VoiceBridge',
  'Instalator pozwala dobrać modele do komputera. Windows może poprosić o potwierdzenie uruchomienia aplikacji.': 'Choose models for your computer. The Windows installer and Mac app are unsigned test builds, so your system may show a security warning.',
  'Otwórz wydanie na GitHubie ↗': 'Open the release on GitHub ↗',
  'Wersja 5.2 · Windows 64-bit': 'Version 5.2 · Windows and macOS',
  'Dyktowanie i tłumaczenie AI na Windows i macOS.': 'AI dictation and translation for Windows and macOS.',
  'Wróć na górę ↑': 'Back to top ↑',
  'Repozytorium': 'Repository'
}));

const textNodes = [];
const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
while (walker.nextNode()) {
  const node = walker.currentNode;
  const original = node.textContent.trim();
  if (translations.has(original)) textNodes.push({ node, original });
}

function setLanguage(code) {
  const english = code === 'en';
  document.documentElement.lang = english ? 'en' : 'pl';
  document.title = english ? 'VoiceBridge — AI dictation and translation' : 'VoiceBridge — dyktowanie i tłumaczenie AI';
  document.querySelector('meta[name="description"]').content = english
    ? 'VoiceBridge is a local speech recognition and translation app for Windows and macOS.'
    : 'VoiceBridge to aplikacja na Windows i macOS do lokalnego dyktowania i tłumaczenia.';
  document.querySelector('.brand').setAttribute('aria-label', english ? 'VoiceBridge — home' : 'VoiceBridge — początek');
  document.querySelector('.preview img').alt = english ? 'VoiceBridge app with language, speech model, and translation choices' : 'Okno VoiceBridge z wyborem języka, modelu mowy i tłumacza';
  for (const { node, original } of textNodes) {
    const current = node.textContent;
    const leading = current.match(/^\s*/)[0];
    const trailing = current.match(/\s*$/)[0];
    node.textContent = leading + (english ? translations.get(original) : original) + trailing;
  }
  if (!isPages) download.textContent = english ? 'Download installer ↗' : 'Pobierz instalator ↗';
  language.value = english ? 'en' : 'pl';
  try { localStorage.setItem('voicebridge-site-language', language.value); } catch (_) {}
}

language.addEventListener('change', () => setLanguage(language.value));
let preferred;
try { preferred = localStorage.getItem('voicebridge-site-language'); } catch (_) {}
setLanguage(preferred || (navigator.language.toLowerCase().startsWith('pl') ? 'pl' : 'en'));
