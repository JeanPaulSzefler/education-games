# Zadanie 12: review wersji 1.3.1 i APK na Google Drive

**Status: NIEZREALIZOWANE (ponowny eksport APK 1.3.1 kluczem autora)**

Historia:
- 2026-12-21: dwa razy wstrzymane po review. Trzecie review bez uwag. Review kodu jest zakończone.
- 2026-12-22: APK wgrany 2026-12-21 był podpisany kluczem debug środowiska Codexa, a nie kluczem autora (wersje 1.0.0–1.3.0). Nie instaluje się jako aktualizacja.
- 2026-12-22: doszła jeszcze jedna zmiana w grze, ekran końca gry. Wygrana i przegrana mają przyciemnienie, nad nim widać napis, nagrody i kolorowe przyciski. Polecany przycisk jest zielony: po wygranej „Wróć na ścieżkę”, po przegranej „Zagraj ponownie”. Po wygranym poziomie ścieżki dochodzi żółty „Następny poziom”, gdy następny poziom jest już otwarty. Zmiana jest w `scripts/main.gd` (`_open_end_layer`, `_end_extra`, `_show_end_buttons`, `_next_path_level`), w `scripts/i18n/core.gd` (`next_level`) i w `tests/screenshots.gd` (ujęcia `win`, `win_month_N`, `lose`).
- Teraz: zamiast całego kroku 1 zrób **krótkie review tylko tej zmiany** (commity po `3e79804`) i uruchom `tests/run_all.sh`. Istotne uwagi: zatrzymaj się tak, jak opisuje krok 1. Brak istotnych uwag: wykonaj krok 2 z kluczem autora z Google Drive (niżej). Klucz wgrywa zadanie 13. Jeśli ma ono inny status niż ZREALIZOWANE, sprawdź mimo to, czy plik jest już na Drive.

## Krok 1. Review

Przeczytaj:
- `junk-vs-plants/notatki/PLAN_WYKONAWCZY_2026-12-20.md` (co miało być zrobione, z odpowiedziami autora),
- sekcję „Wersja 1.3.1” w `junk-vs-plants/README.md`,
- zmiany w pull requeście (diff względem `jvp-notatki-2026-10-30`).

Uruchom testy z folderu `junk-vs-plants/` (Godot 4.7.x; ścieżkę do Godota podaj w zmiennej `GODOT`):

```
GODOT=/ścieżka/do/godot bash tests/run_all.sh
```

Wszystkie testy muszą mieć `OK`. Wyniki bota w etapie 5 wyzwań (`WYGRANA` / `PORAZKA`) to informacja o trudności, nie błąd.

Zgłaszaj tylko:
- błędy w działaniu gry (coś nie działa albo działa inaczej, niż mówi plan lub README),
- rozbieżności z odpowiedziami autora w planie,
- brakujące lub błędne teksty w którymś z 7 języków (`scripts/i18n/`),
- testy, które nie sprawdzają tego, co deklarują.

Pomiń styl kodu. Przy każdej uwadze podaj plik, co jest źle i jak to zobaczyć.

Zapisz review jako komentarz w pull requeście. Uwagi podziel na **istotne** (błąd, który gracz zobaczy, albo niespełniony punkt planu) i **drobne**. Nie poprawiaj kodu w ramach review.

**Jeśli są istotne uwagi:** zatrzymaj się po review. Nie buduj APK. W tym pliku i w tabeli w `zadania/README.md` wpisz status `WSTRZYMANE (data): istotne uwagi w review`. Zrób commit i push.

## Krok 2. APK (tylko gdy nie ma istotnych uwag)

### Klucz autora

- Plik `debug.keystore` jest na Google Drive autora w folderze `Junk vs Plants/klucz-podpisu`. Folder jest prywatny.
- To standardowy klucz debug z Godota: alias `androiddebugkey`, hasło magazynu i klucza `android`.
- Odcisk SHA-256 certyfikatu musi być dokładnie taki:
  `C5:D8:56:F7:DA:FC:C1:B2:55:C1:67:DC:DA:30:C3:ED:FA:2A:19:0A:81:67:FD:4A:F4:42:06:CB:6D:E2:E1:5C`
- Jeśli w folderze nie ma pliku albo hasło lub odcisk się nie zgadzają: zatrzymaj się. Wpisz status `WSTRZYMANE (data): brak klucza autora` albo `WSTRZYMANE (data): klucz o innym odcisku`, zrób commit i push. Nie podpisuj APK żadnym innym kluczem.

### Kroki

1. Sprawdź, że w `export_presets.cfg` jest `version/name="1.3.1"` i `version/code=5`. Nie zmieniaj tego pliku.
2. Pobierz `debug.keystore` z Drive do katalogu tymczasowego **poza repozytorium**, np. `/tmp/jvp-key/debug.keystore`.
3. Sprawdź odcisk klucza: `keytool -list -v -keystore /tmp/jvp-key/debug.keystore -storepass android -alias androiddebugkey`. Pole `SHA256` musi być równe odciskowi wyżej.
4. Wskaż klucz Godotowi zmiennymi środowiskowymi, bez zapisywania ich w projekcie:
   ```
   export GODOT_ANDROID_KEYSTORE_DEBUG_PATH=/tmp/jvp-key/debug.keystore
   export GODOT_ANDROID_KEYSTORE_DEBUG_USER=androiddebugkey
   export GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD=android
   ```
   Albo ustaw te same wartości w Editor Settings → Export → Android (Debug Keystore, Debug Keystore User, Debug Keystore Pass) w ustawieniach edytora tego środowiska, nie w repozytorium.
5. Wyeksportuj APK presetem „Android” z ostatniego commita gałęzi pull requesta (po `git pull`; zapisz jego skrócony hash). Nazwa pliku: `JvP_v1.3.1.apk`. Instrukcja: „Jak zbudować APK na Androida” w `README.md`.
6. Sprawdź podpis gotowego pliku: `keytool -printcert -jarfile JvP_v1.3.1.apk`. Odcisk SHA256 musi być równy odciskowi wyżej. Inny odcisk: nie wgrywaj pliku, wpisz `WSTRZYMANE (data): inny podpis APK`.
7. Usuń klucz z dysku: `rm -rf /tmp/jvp-key`.
8. Wgraj plik na Google Drive autora, do folderu `Junk vs Plants/wydania`:
   - Stary plik `JvP_v1.3.1.apk` z 2026-12-21 (ma zły podpis) przenieś do kosza na Drive. Jeśli się nie da, zmień jego nazwę na `JvP_v1.3.1_ZLY_PODPIS.apk`.
   - Nowy plik wgraj jako `JvP_v1.3.1.apk`.
   - Nie zmieniaj ani nie usuwaj innych plików na Drive. Nie zmieniaj udostępniania folderu `klucz-podpisu`.
   - Udostępnij plik tak, żeby autor mógł go pobrać na telefon. Nie udostępniaj go publicznie.
9. **Nie dodawaj pliku `.apk` do repozytorium.** Nadpisz `junk-vs-plants/releases/JvP_v1.3.1.md` (usuń ostrzeżenie o złym podpisie). Treść:

   ```
   # Junk vs Plants 1.3.1

   - APK: <link do nowego pliku na Google Drive>
   - Folder z wydaniami: <link do folderu wydania na Google Drive>
   - Commit: <skrócony hash commita, z którego zbudowano APK>
   - Data: <RRRR-MM-DD>
   - Podpis SHA-256: C5:D8:56:F7:DA:FC:C1:B2:55:C1:67:DC:DA:30:C3:ED:FA:2A:19:0A:81:67:FD:4A:F4:42:06:CB:6D:E2:E1:5C
   ```

10. W `junk-vs-plants/releases/README.md` popraw wiersz 1.3.1: nowy link, nowa data, bez ostrzeżenia.
11. Zmień status tego zadania i wiersz w `zadania/README.md` na `ZREALIZOWANE (data)`.
12. Zrób commit i push na gałąź pull requesta. Sprawdź `git status`: żaden plik `.keystore`, `.jks` ani `.apk` nie może trafić do commita.

## Zasady

- Nie zapisuj w repozytorium adresu e-mail autora ani innych danych konta. Repozytorium jest publiczne. Wolno zapisać tylko link do pliku APK i folderu `wydania`.
- **Klucz podpisu jest tajny.** Nie dodawaj go do repozytorium, nie wklejaj w komentarze i logi, nie kopiuj w inne miejsca na Drive, nie udostępniaj go i nie zapisuj linku do folderu `klucz-podpisu`. Po eksporcie usuń lokalną kopię.
- Starych plików `.apk` w `releases/` nie usuwaj. O ich przeniesieniu na Drive zdecyduje autor.
