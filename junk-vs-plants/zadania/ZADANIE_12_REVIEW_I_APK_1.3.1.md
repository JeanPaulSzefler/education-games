# Zadanie 12: review wersji 1.3.1 i APK na Google Drive

**Status: WSTRZYMANE (2026-12-22): APK z innym podpisem**

2026-12-22: APK 1.3.1 na Drive (eksport z 2026-12-21, commit `37d4306`) jest podpisany kluczem debug środowiska Codexa, a nie kluczem autora, którym podpisane są wersje 1.0.0–1.3.0. Nie zainstaluje się jako aktualizacja 1.3.0. Ten plik nie jest wydaniem. Zadanie wraca po decyzji autora, skąd wziąć klucz (sekcja „Podpis APK” w `README.md`). Review kodu jest zakończone, bez uwag.

Historia: 2026-12-21 wstrzymane dwa razy. Po pierwszym review były 4 istotne uwagi i 3 drobne, po ponownym 1 istotna (zasięg strzału do ślimaka) i 2 drobne. Poprawki są na gałęzi pull requesta (komentarze w PR #6 „Poprawki po review” i „Poprawki po ponownym review”). Zrób kolejne review: sprawdź, czy uwagi z obu review są naprawione, i przejrzyj zmiany od commita `3ddb38b`. Potem wykonaj krok 2 tak jak niżej.

## Cel

1. Zrób review pull requesta z wersją 1.3.1 (gałąź `claude/optimistic-meitner-jqoj2z` → `jvp-notatki-2026-10-30`).
2. Jeśli nie ma istotnych uwag, zbuduj `JvP_v1.3.1.apk` i umieść go na Google Drive autora. W repozytorium zostaje tylko link do pliku.

## Repozytorium

- Repozytorium: `JeanPaulSzefler/education-games`, projekt w podfolderze `junk-vs-plants/`.
- Pull request: z gałęzi `claude/optimistic-meitner-jqoj2z` do `jvp-notatki-2026-10-30`. Numer: #6 (https://github.com/JeanPaulSzefler/education-games/pull/6).
- Pracuj na gałęzi pull requesta (`claude/optimistic-meitner-jqoj2z`). Nie scalaj pull requesta, to robi autor.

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

1. Sprawdź, że w `export_presets.cfg` jest `version/name="1.3.1"` i `version/code=5`.
2. Użyj klucza autora (sekcja „Podpis APK” w `README.md`). Swojego klucza debug nie używaj. Bez klucza autora zatrzymaj się i wpisz `WSTRZYMANE (data): brak klucza autora`.
3. Wyeksportuj APK presetem „Android” (instrukcja: „Jak zbudować APK na Androida” w `README.md`) z ostatniego commita gałęzi pull requesta. Nazwa pliku: `JvP_v1.3.1.apk`.
4. Sprawdź podpis: `keytool -printcert -jarfile JvP_v1.3.1.apk`. Odcisk SHA256 musi być taki jak w README. Inny odcisk: nie wgrywaj pliku, zatrzymaj się i wpisz `WSTRZYMANE (data): inny podpis`.
5. Wgraj plik na Google Drive autora (masz dostęp do jego Drive'a):
   - folder: `Junk vs Plants/wydania`. Jeśli już istnieje folder na APK tej gry, użyj go. Jeśli nie, utwórz go.
   - nie zmieniaj ani nie usuwaj innych plików na Drive.
   - ustaw udostępnianie pliku tak, żeby autor mógł go pobrać na telefon. Nie udostępniaj go publicznie, jeśli autor nie zdecydował inaczej.
6. **Nie dodawaj pliku `.apk` do repozytorium.** Zamiast tego utwórz `junk-vs-plants/releases/JvP_v1.3.1.md` z treścią:

   ```
   # Junk vs Plants 1.3.1

   - APK: <link do pliku na Google Drive>
   - Folder z wydaniami: <link do folderu na Google Drive>
   - Commit: <skrócony hash commita, z którego zbudowano APK>
   - Data: <RRRR-MM-DD>
   - Podpis SHA-256: <odcisk, zgodny z README>
   ```

7. W `junk-vs-plants/releases/README.md` dopisz wiersz z wersją 1.3.1 i linkiem. Jeśli pliku nie ma, utwórz go z tabelą: Wersja | Link | Commit | Data.
8. Zmień status tego zadania i wiersz w `zadania/README.md` na `ZREALIZOWANE (data)`.
9. Zrób commit i push na gałąź pull requesta.

## Zasady

- Nie zapisuj w repozytorium adresu e-mail autora ani innych danych konta. Repozytorium jest publiczne. Wolno zapisać tylko link do pliku i folderu.
- Starych plików `.apk` w `releases/` nie usuwaj. O ich przeniesieniu na Drive zdecyduje autor.
