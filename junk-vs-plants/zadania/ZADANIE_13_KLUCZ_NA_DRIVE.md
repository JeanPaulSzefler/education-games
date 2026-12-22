# Zadanie 13: klucz podpisu APK na Google Drive

**Status: ZREALIZOWANE (2026-12-22)**

Wynik: klucz znaleziony w domyślnym miejscu Godota, odcisk SHA256 zgodny z podanym w kroku 2. Autor wgrał `debug.keystore` do folderu `klucz-podpisu` ręcznie (konektor Drive nie mógł wysłać pliku spoza folderu repozytorium). Na Drive: 2666 bajtów, jak oryginał; folder i plik prywatne, tylko autor; bez linków do udostępniania.

**Wykonawca:** Claude Code w VS Code na komputerze autora, tym, na którym jest Godot i z którego eksportowano wersje 1.0.0–1.3.0. To zadanie nie jest dla Codexa, bo klucz jest tylko na tym komputerze.

## Cel

Skopiuj klucz debug Godota, którym autor podpisywał dotąd APK, do prywatnego folderu `Junk vs Plants/klucz-podpisu` na Google Drive autora. Codex użyje go w zadaniu 12 do ponownego eksportu wersji 1.3.1. Dzięki temu nowe APK zainstalują się jako aktualizacja.

Tło: sekcja „Podpis APK” w `junk-vs-plants/README.md` i `zadania/ZADANIE_12_REVIEW_I_APK_1.3.1.md`.

## Repozytorium

- `JeanPaulSzefler/education-games`, gałąź `claude/optimistic-meitner-jqoj2z` (pull request #6). Zrób `git pull`, zanim zaczniesz.

## Kroki

Polecenia są dla PowerShell.

1. **Znajdź klucz.**
   - Domyślne miejsce to `$env:APPDATA\Godot\keystores\debug.keystore`.
   - Jeśli go tam nie ma, odczytaj ścieżkę z ustawień edytora: `Select-String -Path "$env:APPDATA\Godot\editor_settings-4*.tres" -Pattern "debug_keystore"`.
   - Nie twórz nowego klucza. Nowy klucz miałby inny podpis i nic by nie naprawił.

2. **Sprawdź, że to właściwy klucz.**
   - `keytool` jest w JDK, którego używa Godot. Ścieżkę JDK znajdziesz tak: `Select-String -Path "$env:APPDATA\Godot\editor_settings-4*.tres" -Pattern "java_sdk_path"`.
   - Uruchom:
     ```
     & "<java_sdk_path>\bin\keytool.exe" -list -v -keystore "<ścieżka do debug.keystore>" -storepass android -alias androiddebugkey
     ```
   - Pole `SHA256` musi być dokładnie takie:
     `C5:D8:56:F7:DA:FC:C1:B2:55:C1:67:DC:DA:30:C3:ED:FA:2A:19:0A:81:67:FD:4A:F4:42:06:CB:6D:E2:E1:5C`
   - Jeśli odcisk jest inny albo hasło `android` nie działa, zatrzymaj się. Opisz autorowi, co znalazłeś. Niczego nie wgrywaj.

3. **Wgraj plik na Drive** do folderu `Junk vs Plants/klucz-podpisu`. Folder już istnieje i jest prywatny, dostęp ma tylko autor. Nazwa pliku: `debug.keystore`.
   - Jeśli jest zainstalowany Dysk Google na komputer: skopiuj plik do `<litera dysku Google>:\Mój dysk\Junk vs Plants\klucz-podpisu\` (w wersji angielskiej `My Drive`). Poczekaj, aż się zsynchronizuje.
   - Jeśli ta sesja ma konektor Google Drive: znajdź folder po nazwie `klucz-podpisu` (w folderze `Junk vs Plants`) i wgraj plik jako plik binarny, bez konwersji.
   - Jeśli nie ma żadnej z tych dróg: otwórz Eksploratora z zaznaczonym plikiem (`explorer /select,"<ścieżka do debug.keystore>"`). Poproś autora, żeby przeciągnął plik do tego folderu w przeglądarce.

4. **Sprawdź Drive.**
   - W folderze jest `debug.keystore` o tym samym rozmiarze co oryginał.
   - Udostępnianie folderu i pliku się nie zmieniło: dostęp ma tylko autor.
   - Nie twórz linków do udostępniania.

5. **Zapisz wynik w repozytorium.**
   - Zmień status tego zadania i wiersz w `zadania/README.md` na `ZREALIZOWANE (data)`.
   - Zrób commit i push.
   - Przed commitem sprawdź `git status`: żaden plik `.keystore` ani `.jks` nie może trafić do repozytorium.

## Zasady

- **Klucz jest tajny.** Nie kopiuj go do repozytorium ani do innych folderów. Nie wklejaj jego zawartości do rozmowy, komentarzy ani logów. Nie zapisuj w repozytorium linku do folderu `klucz-podpisu`.
- Oryginału na komputerze autora nie przenoś ani nie usuwaj. Godot dalej go używa.
- Repozytorium jest publiczne: nie zapisuj w nim adresu e-mail autora ani ścieżek z jego nazwą użytkownika.

## Potem

Autor uruchamia Codexa z zadaniem 12 (ponowny eksport APK 1.3.1 tym kluczem).
