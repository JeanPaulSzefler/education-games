# Zadanie 11: grafiki do gry Junk vs Plants (część 10, wersja 1.3.0)

**Status: ZREALIZOWANE (2026-11-28)**

## Cel

Wygeneruj 38 grafik z `GRAFIKI_PROMPTY_10.md`, umieść je w repozytorium, zakommituj i wypchnij jednym commitem. Gra sama użyje każdego pliku, gdy znajdzie się pod właściwą ścieżką, więc **nie zmieniaj kodu**. Każda grafika jest opcjonalna: bez pliku gra rysuje zastępstwo w kodzie.

Zawiera:
- 12 roślin sezonowych, po jednej na miesiąc (`assets/sprites/plants/`),
- 13 ikon wyzwania i odznak miesięcy: przycisk wyzwania sezonowego i 12 odznak miesięcy (`assets/sprites/ui/`),
- 13 ikon wydarzeń i efektów (`assets/sprites/ui/`): miksowanie, zaspy, kałuże, spadająca gwiazda, świetlik, błysk dyni, śnieżka, maska, kula, ślimak, gołąb, paczka, cień.

Nazwy plików są stałe. Kod wczyta je dokładnie tak, jak podane w tabelach.

## Repozytorium

- Repozytorium: `JeanPaulSzefler/education-games`
- Gałąź: `jvp-notatki-2026-10-30`. Pracuj na niej i nie twórz nowej.
- Projekt gry jest w podfolderze `junk-vs-plants/`. Grafiki wkładaj do:
  - rośliny: `junk-vs-plants/assets/sprites/plants/`,
  - ikony i efekty: `junk-vs-plants/assets/sprites/ui/`.

## Co zrobić

1. Pobierz gałąź i przeczytaj `junk-vs-plants/GRAFIKI_PROMPTY_10.md`.
2. Jako wzoru stylu użyj `junk-vs-plants/assets/sprites/plants/cactus.png` i `junk-vs-plants/assets/sprites/plants/nettle.png` (dla roślin sezonowych), a dla ikon także `junk-vs-plants/assets/sprites/ui/plant_coin.png`.
3. Wygeneruj każdą grafikę osobno i zapisz ją pod ścieżką z tabel poniżej (nazwa i wielkość bez zmian).
4. Po zapisaniu każdej grafiki sprawdź rozmiar i przezroczystość.
5. Sprawdź, czy pliki się nie powtarzają i czy nie ma plików spoza tabel.

Commit: `Add seasonal plant, event and challenge art (part 10)`.

## Rośliny sezonowe (`assets/sprites/plants/`)

Rozmiar 512x512 px, przezroczyste tło (wybrano 512, bo istniejące rośliny mają najdłuższy bok do ok. 512 px). Każda roślina ma twarz jak pozostałe rośliny.

| Plik | Miesiąc | Rola w grze |
|---|---|---|
| `plants/snowdrop.png` | styczeń | Przebiśnieg: strzela śnieżkami |
| `plants/bleeding_heart.png` | luty | Serduszka: leczy rośliny |
| `plants/crocus.png` | marzec | Krokus: daje krople wody |
| `plants/cress.png` | kwiecień | Rzeżucha: mały, tani mur |
| `plants/lily_of_valley.png` | maj | Konwalia: strzela trującymi jagodami |
| `plants/fern_flower.png` | czerwiec | Kwiat Paproci: rzuca zaklęcia |
| `plants/lavender.png` | lipiec | Lawenda: spowalnia wrogów |
| `plants/blackberry.png` | sierpień | Jeżyna: rani wrogów, którzy po niej przechodzą |
| `plants/chestnut.png` | wrzesień | Kasztanowiec: rzuca kasztanami |
| `plants/pumpkin_lantern.png` | październik | Dyniowa Latarnia: jednorazowy błysk płoszący śmieciostwory (przyjazna, nie straszna) |
| `plants/chrysanthemum.png` | listopad | Chryzantema: strzela pluskami płatków |
| `plants/poinsettia.png` | grudzień | Gwiazda Betlejemska: strzela gwiazdkami w 3 rzędach |

## Ikony wyzwania i odznaki miesięcy (`assets/sprites/ui/`)

Rozmiar 256x256 px, przezroczyste tło (jak `wave_flag.png` i `wave_head.png` z zadania 10). Odznaki miesięcy są okrągłe i wypełniają ok. 90% kwadratu.

| Plik | Rozmiar | Tło | Rola w grze |
|---|---|---|---|
| `ui/seasonal_challenge.png` | 256x256 | przezroczyste | przycisk miesięcznego wyzwania (kalendarz z liściem/kwiatem) |
| `ui/month_1.png` | 256x256 | przezroczyste | odznaka stycznia: płatek śniegu |
| `ui/month_2.png` | 256x256 | przezroczyste | odznaka lutego: serce |
| `ui/month_3.png` | 256x256 | przezroczyste | odznaka marca: krokus |
| `ui/month_4.png` | 256x256 | przezroczyste | odznaka kwietnia: kula ziemska |
| `ui/month_5.png` | 256x256 | przezroczyste | odznaka maja: dzwonek konwalii |
| `ui/month_6.png` | 256x256 | przezroczyste | odznaka czerwca: kwiat paproci |
| `ui/month_7.png` | 256x256 | przezroczyste | odznaka lipca: słońce w okularach |
| `ui/month_8.png` | 256x256 | przezroczyste | odznaka sierpnia: spadająca gwiazda |
| `ui/month_9.png` | 256x256 | przezroczyste | odznaka września: dzwonek szkolny i kasztan |
| `ui/month_10.png` | 256x256 | przezroczyste | odznaka października: dynia |
| `ui/month_11.png` | 256x256 | przezroczyste | odznaka listopada: liść i serce ze świecy (Andrzejki) |
| `ui/month_12.png` | 256x256 | przezroczyste | odznaka grudnia: gwiazda betlejemska |

## Wydarzenia i efekty (`assets/sprites/ui/`)

Rozmiar 256x256 px, przezroczyste tło. Płytki (zaspa, kałuża, cień) to nakładki na kafelek: mają być przezroczyste poza motywem.

| Plik | Rozmiar | Tło | Rola w grze |
|---|---|---|---|
| `ui/mixing.png` | 256x256 | przezroczyste | ikona „Miksowanie” (dwie karty wydarzeń zlewają się w jedną) |
| `ui/snow_cover.png` | 256x256 | przezroczyste | zaspa na kafelku planszy, widok z góry |
| `ui/puddle.png` | 256x256 | przezroczyste | kałuża na kafelku planszy, widok z góry |
| `ui/falling_star.png` | 256x256 | przezroczyste | spadająca gwiazda do stuknięcia |
| `ui/firefly.png` | 256x256 | przezroczyste | świetlik |
| `ui/pumpkin_flash.png` | 256x256 | przezroczyste | błysk Dyniowej Latarni |
| `ui/snowball.png` | 256x256 | przezroczyste | pocisk: śnieżka |
| `ui/disguise_mask.png` | 256x256 | przezroczyste | maska, którą śmieciostwór zakłada jako przebranie |
| `ui/fortune_ball.png` | 256x256 | przezroczyste | kula wróżbiarska (karta Andrzejek) |
| `ui/snail.png` | 256x256 | przezroczyste | ślimak, wróg w widoku z boku, zwrócony w prawo (przychodzi z lewej) |
| `ui/pigeon.png` | 256x256 | przezroczyste | gołąb z paczką, lot w widoku z boku, zwrócony w prawo |
| `ui/parcel.png` | 256x256 | przezroczyste | paczka związana sznurkiem, widok z góry, mieści się w kafelku |
| `ui/shade.png` | 256x256 | przezroczyste (półprzezroczysty cień) | cień drzewa lub chmury, na całą szerokość kafelka, powtarzany w pionie |

## Wymagania techniczne

- Format PNG z kanałem alfa (prawdziwa przezroczystość, bez szachownicy).
- Żadnych napisów, liter, cyfr, nazw miesięcy ani znaków wodnych.
- Wszystkie grafiki mają wyglądać jak jeden zestaw, spójny z `cactus.png` i `nettle.png`: cartoon, czarny kontur, prosty cel shading.
- Rośliny sezonowe mają twarz (duże okrągłe oczy z białymi refleksami, mały uśmiech). Obiekty i ikony bez twarzy nie dostają twarzy.
- `shade.png` musi się powtarzać w pionie bez widocznego szwu: górna i dolna krawędź pasują do siebie.
- Ślimak i gołąb są zwrócone w prawo.

## Czego nie robić

- Nie zmieniaj plików `.gd`, `.tscn`, `project.godot` ani istniejących grafik.
- Nie dodawaj plików `.import` ani folderu `.godot/`.
- Nie dodawaj plików, których nie ma w tabelach (np. wersji roboczych, kolaży, wariantów `_a`/`_b`).
- Nie wypychaj na `master` i nie używaj `git push --force`.

## Lista kontrolna przed commitem

- [x] Pliki są dokładnie pod ścieżkami i nazwami z tabel (12 roślin, 26 ikon w `ui/`, razem 38).
- [x] Rośliny mają 512x512 px, ikony i efekty 256x256 px, wszystkie z przezroczystym tłem.
- [x] Na żadnej grafice nie ma tekstu, cyfr ani znaku wodnego.
- [x] `shade.png` jest półprzezroczysty i nadaje się do pionowego powtarzania.
- [x] Przed commitem `git status` pokazuje tylko nowe pliki PNG z tego zadania oraz zaktualizowane pliki `zadania/README.md`, `GRAFIKI_PROMPTY_9.md` i `zadania/ZADANIE_10_GRAFIKI_9.md` (tylko wpis o części B).

## Wynik

Wygenerowano osobno wszystkie 38 grafik za pomocą ImageGen. Zapisano 12 roślin 512×512 px oraz 26 ikon i efektów 256×256 px jako osobne pliki PNG z kanałem alfa. Ślimak i gołąb są zwrócone w prawo. Cień ma do 40% krycia i identyczne górną oraz dolną krawędź, więc powtarza się pionowo bez szwu.

Godot 4.7.2 wczytał wszystkie 38 tekstur. Test 36 wydarzeń zakończył się z wynikiem 0 nieudanych sprawdzeń. Ostrzeżenia przy zamykaniu silnika wystąpiły również przed dodaniem grafik. Aktualna gałąź używa już ślimaka, gołębia, paczki i cienia w wydarzeniach. Rośliny sezonowe i odznaki są gotowe do podpięcia w kodzie.
