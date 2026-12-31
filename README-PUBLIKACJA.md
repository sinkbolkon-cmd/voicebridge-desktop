# Publikacja strony VoiceBridge na GitHub Pages

Strona znajduje się w plikach `index.html`, `style.css`, `script.js`, `favicon.svg` i `preview.png`. Plik `.nojekyll` również powinien trafić do repozytorium. Do działania strony wystarczy GitHub Pages. Nie trzeba instalować Node.js ani budować projektu.

## 1. Utwórz repozytorium

Zaloguj się na GitHubie i wybierz **New repository**. Nazwij je na przykład `voicebridge-desktop`. Wybierz repozytorium publiczne i utwórz je.

## 2. Dodaj pliki strony

W nowym repozytorium wybierz **Add file → Upload files**. Przeciągnij zawartość tego folderu, w tym `index.html`, do katalogu głównego repozytorium. Zatwierdź zmianę przyciskiem **Commit changes**. Pliku `README-PUBLIKACJA.md` nie trzeba wysyłać.

## 3. Włącz GitHub Pages

Otwórz **Settings → Pages**. W części **Build and deployment** wybierz **Deploy from a branch**. Wybierz gałąź `main`, folder `/(root)` i kliknij **Save**. GitHub pokaże adres strony, zwykle `https://TWOJA-NAZWA.github.io/voicebridge-desktop/`. Publikacja może potrwać kilka minut.

## 4. Dodaj instalator jako wydanie

W repozytorium otwórz **Releases → Draft a new release**. Utwórz znacznik `v4.0`, wpisz nazwę `VoiceBridge 4.0` i dołącz plik `VoiceBridge-Setup.exe` z folderu `outputs` jako plik wydania. Opublikuj wydanie. Na stronie przycisk „Otwórz wydanie na GitHubie” sam zbuduje adres do najnowszego wydania na podstawie adresu GitHub Pages.

Pliki modeli AI mają wiele gigabajtów. Instalator pozwala użytkownikowi wybrać i pobrać potrzebne modele. Nie dodawaj folderu `AI` do repozytorium strony. GitHub blokuje pliki większe niż 100 MiB w zwykłym repozytorium, a wgrywanie plików przez przeglądarkę ma niższy limit.

## Podgląd lokalny

Otwórz `index.html` w przeglądarce. Lokalny przycisk pobierania wskazuje instalator w folderze nadrzędnym `outputs`. Po opublikowaniu na GitHub Pages przycisk wskazuje stronę najnowszego wydania.

## Źródła instrukcji

- [Konfiguracja GitHub Pages](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site)
- [Tworzenie wydania](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository)
- [Limity rozmiaru plików](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github)
