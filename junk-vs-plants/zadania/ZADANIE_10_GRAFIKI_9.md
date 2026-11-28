# Zadanie 10: grafiki do gry Junk vs Plants (część 9, wersja 1.3.0)

**Status: ZREALIZOWANE (2026-11-28, część A)**

## Cel

Wygeneruj grafiki z `GRAFIKI_PROMPTY_9.md`, umieść je w repozytorium, zakommituj i wypchnij jednym commitem. Gra sama użyje każdego pliku, gdy znajdzie się pod właściwą ścieżką, więc **nie zmieniaj kodu**. Każda grafika jest opcjonalna: bez pliku gra rysuje zastępstwo w kodzie.

Część grafik jest w planach na wersję 1.3.0: mini-gry (dodatki), plansza z 10. kolumną, pasek fal i sklep. Rośliny sezonowe i nowe wydarzenia dojdą w osobnej części (sekcja „Część B” na końcu pliku z promptami).

## Repozytorium

- Repozytorium: `JeanPaulSzefler/education-games`
- Gałąź: `jvp-notatki-2026-10-30`. Pracuj na niej i nie twórz nowej.
- Projekt gry jest w podfolderze `junk-vs-plants/`. Grafiki wkładaj do `junk-vs-plants/assets/sprites/`:
  - plansza i interfejs: `assets/sprites/ui/`,
  - mini-gry: `assets/sprites/minigames/<id_gry>/`.

## Co zrobić

1. Pobierz gałąź i przeczytaj `junk-vs-plants/GRAFIKI_PROMPTY_9.md`.
2. Jako wzoru stylu użyj `junk-vs-plants/assets/sprites/plants/cactus.png` oraz `junk-vs-plants/assets/sprites/ui/plant_coin.png` (dla monet w sklepie).
3. Wygeneruj każdą grafikę osobno i zapisz ją pod ścieżką z tabel poniżej (nazwa i wielkość bez zmian).
4. Po zapisaniu każdej grafiki sprawdź rozmiar i przezroczystość.

Commit: `Add board, shop, wave bar and mini-game art (part 9)`.

## Plansza i interfejs (`assets/sprites/ui/`)

| Plik | Rozmiar | Tło | Gdzie gra go używa |
|---|---|---|---|
| `shovel.png` | 512x512 | przezroczyste | ikona łopaty przy usuwaniu rośliny (rysowana w 22 px i 48 px) |
| `safe_path_tile.png` | 512x512 | pełne (bez przezroczystości), płytka do kafelkowania | kafelek zwirowej ścieżki w 10. kolumnie planszy |
| `wave_flag.png` | 256x256 | przezroczyste | flaga fali na pasku postępu (28 px) |
| `wave_boss.png` | 256x256 | przezroczyste | ikona bossa na końcu paska fal (32 px) |
| `wave_head.png` | 256x256 | przezroczyste | główka śmieciostwora jadąca po pasku (30 px) |

Kafelek `safe_path_tile.png` jest rozciągany w kodzie na 86x86 px. Ma wyglądać jak kawałek zwirowej ścieżki widziany z góry, bez wyraźnych krawędzi.

## Sklep (`assets/sprites/ui/`), opcjonalne

Te pliki **kod jeszcze nie wczytuje**. Karty sklepu używają dziś ikon `ruby.png` i `plant_coin.png` oraz tekstowej wstążki (zwykły napis, nie grafika). Grafiki poniżej są przygotowane na przyszłość. Jeśli ich nie dodasz, nic się nie zepsuje.

| Plik | Rozmiar | Tło | Uwagi |
|---|---|---|---|
| `coin_stack.png` | 256x256 | przezroczyste | stos monet roślinnych (wzór jak `plant_coin.png`) |
| `coin_bag.png` | 256x256 | przezroczyste | worek monet roślinnych |
| `best_offer_ribbon.png` | 512x256 | przezroczyste | wstążka „najlepsza oferta” bez napisu (nie kwadrat, bo to pas) |

## Dodatki: mini-gry (`assets/sprites/minigames/`)

Ścieżki w tabelach są względne względem `assets/sprites/minigames/`. Kolumna „Tło”: `przezroczyste` = PNG z kanałem alfa, `pełne` = bez przezroczystości (sceny i kafelki). Liczby w nawiasach to rozmiary z listy grafik (`art_lists`). Gdy lista podaje tylko przybliżenie lub nic, wpisana jest wartość zalecana i zaznaczona w uwagach.

### Mini-gra: Uderzanie (`whack/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `whack/bed.png` | 1000x640 | pełne |
| `whack/trash_can.png` | 150x150 | przezroczyste |
| `whack/trash_bottle.png` | 150x150 | przezroczyste |
| `whack/trash_bag.png` | 150x150 | przezroczyste |
| `whack/bee.png` | 150x150 | przezroczyste |
| `whack/worm.png` | 150x150 | przezroczyste |

### Mini-gra: Wężyk z winorośli (`vine_snake/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `vine_snake/grass.png` | 48x48 | pełne (kafelek trawy) |
| `vine_snake/stone.png` | 48x48 | przezroczyste |
| `vine_snake/drop.png` | 48x48 | przezroczyste |
| `vine_snake/vine_head.png` | 48x48 | przezroczyste |
| `vine_snake/vine_body.png` | 48x48 | przezroczyste |

### Mini-gra: Śpiewające kwiaty (`singing_flowers/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `singing_flowers/flower_0.png` (czerwony) | 230x230 | przezroczyste |
| `singing_flowers/flower_1.png` (pomarańczowy) | 230x230 | przezroczyste |
| `singing_flowers/flower_2.png` (żółty) | 230x230 | przezroczyste |
| `singing_flowers/flower_3.png` (niebieski) | 230x230 | przezroczyste |
| `singing_flowers/flower_4.png` (fioletowy) | 230x230 | przezroczyste |
| `singing_flowers/flower_5.png` (różowy) | 230x230 | przezroczyste |
| `singing_flowers/bg.png` | 1280x720 | pełne |

### Mini-gra: Różnice w ogrodzie (`differences/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `differences/bg.png` | 590x540 | pełne |
| `differences/mark.png` | 110x110 | przezroczyste |

### Mini-gra: Pszczoła w locie (`bee_flight/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `bee_flight/bee.png` | 72x72 | przezroczyste |
| `bee_flight/nectar.png` | 44x44 | przezroczyste |
| `bee_flight/branch.png` | 96x256 (pionowo, kod rozciąga do 96 px szer.) | przezroczyste |
| `bee_flight/web.png` | 96x256 (pionowo) | przezroczyste |

### Mini-gra: Łóżka z klocków (`bed_blocks/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `bed_blocks/board.png` | 512x512 | pełne (plansza z ziemi) |
| `bed_blocks/block.png` | 64x64 | przezroczyste (kod koloruje kafelek) |

### Mini-gra: Donice w wieży (`pot_tower/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `pot_tower/pot.png` | 280x140 (donica szersza niż wyższa, kod rozciąga) | przezroczyste |
| `pot_tower/plant.png` | 64x64 | przezroczyste |

### Mini-gra: Rzut nasionkiem (`seed_throw/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `seed_throw/seed.png` | 48x48 | przezroczyste |
| `seed_throw/pot.png` | 120x70 | przezroczyste |
| `seed_throw/slingshot.png` | 120x200 | przezroczyste |

### Mini-gra: Nasionko do drzewa (`seed_to_tree/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `seed_to_tree/stage1.png` (nasiono) | 130x130 | przezroczyste |
| `seed_to_tree/stage2.png` (kiełek) | 130x130 | przezroczyste |
| `seed_to_tree/stage3.png` (sadzonka) | 130x130 | przezroczyste |
| `seed_to_tree/stage4.png` (kwiat) | 130x130 | przezroczyste |
| `seed_to_tree/stage5.png` (krzew) | 130x130 | przezroczyste |
| `seed_to_tree/stage6.png` (drzewo) | 130x130 | przezroczyste |
| `seed_to_tree/stage7.png` (złote drzewo) | 130x130 | przezroczyste |

### Mini-gra: Rury i podlewanie (`pipes/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `pipes/barrel.png` | 130x130 | przezroczyste |
| `pipes/plant_dry.png` | 130x130 | przezroczyste |
| `pipes/plant_wet.png` | 130x130 | przezroczyste |

### Mini-gra: Żaba skacze (`frog_jump/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `frog_jump/frog.png` | 64x64 | przezroczyste |
| `frog_jump/lily_pad.png` | 130x76 | przezroczyste |
| `frog_jump/fly.png` | 36x36 | przezroczyste |

### Mini-gra: Warzywne sudoku (`veggie_sudoku/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `veggie_sudoku/veg0.png` (marchew) | 256x256 | przezroczyste |
| `veggie_sudoku/veg1.png` (pomidor) | 256x256 | przezroczyste |
| `veggie_sudoku/veg2.png` (ogórek) | 256x256 | przezroczyste |
| `veggie_sudoku/veg3.png` (bakłażan) | 256x256 | przezroczyste |
| `veggie_sudoku/veg4.png` (papryka) | 256x256 | przezroczyste |
| `veggie_sudoku/veg5.png` (dynia) | 256x256 | przezroczyste |

### Mini-gra: Cztery w rzędzie (`four_row/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `four_row/flower.png` (żeton gracza) | 68x68 | przezroczyste |
| `four_row/trash.png` (żeton komputera) | 68x68 | przezroczyste |

### Mini-gra: Połącz kwiaty (`connect_flowers/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `connect_flowers/flower_0.png` (czerwony) | 256x256 | przezroczyste |
| `connect_flowers/flower_1.png` (niebieski) | 256x256 | przezroczyste |
| `connect_flowers/flower_2.png` (zielony) | 256x256 | przezroczyste |
| `connect_flowers/flower_3.png` (żółty) | 256x256 | przezroczyste |
| `connect_flowers/flower_4.png` (pomarańczowy) | 256x256 | przezroczyste |
| `connect_flowers/flower_5.png` (fioletowy) | 256x256 | przezroczyste |
| `connect_flowers/flower_6.png` (turkusowy) | 256x256 | przezroczyste |
| `connect_flowers/flower_7.png` (różowy) | 256x256 | przezroczyste |
| `connect_flowers/flower_8.png` (brązowy) | 256x256 | przezroczyste |

### Mini-gra: Taczka (`wheelbarrow/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `wheelbarrow/wheelbarrow.png` | 110x90 | przezroczyste |
| `wheelbarrow/stone.png` | 56x46 | przezroczyste |
| `wheelbarrow/puddle.png` | 110x16 | przezroczyste |
| `wheelbarrow/branch.png` | 130x70 | przezroczyste |
| `wheelbarrow/veg_0.png` (marchew) | 38x38 | przezroczyste |
| `wheelbarrow/veg_1.png` (pomidor) | 38x38 | przezroczyste |
| `wheelbarrow/veg_2.png` (kapusta) | 38x38 | przezroczyste |

### Mini-gra: Rytm ogrodu (`garden_rhythm/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `garden_rhythm/flower_0.png` (różowy) | 140x140 | przezroczyste |
| `garden_rhythm/flower_1.png` (żółty) | 140x140 | przezroczyste |
| `garden_rhythm/flower_2.png` (niebieski) | 140x140 | przezroczyste |
| `garden_rhythm/flower_3.png` (fioletowy) | 140x140 | przezroczyste |
| `garden_rhythm/drop_0.png` (różowa kropla) | 70x70 | przezroczyste |
| `garden_rhythm/drop_1.png` (żółta kropla) | 70x70 | przezroczyste |
| `garden_rhythm/drop_2.png` (niebieska kropla) | 70x70 | przezroczyste |
| `garden_rhythm/drop_3.png` (fioletowa kropla) | 70x70 | przezroczyste |

## Gry edukacyjne (`assets/sprites/minigames/`)

### Rozkładanie śmieci (`decompose/`)

Każdy plik: 70x70 px, tło przezroczyste.

| Plik | Co przedstawia |
|---|---|
| `decompose/banana_peel.png` | skórka od banana |
| `decompose/newspaper.png` | złożona gazeta |
| `decompose/apple_core.png` | ogryzek jabłka |
| `decompose/tshirt.png` | zwinięta koszulka |
| `decompose/stick.png` | patyk |
| `decompose/food_tin.png` | otwarta puszka po jedzeniu |
| `decompose/plastic_bag.png` | zgnieciona torba foliowa |
| `decompose/drink_can.png` | puszka po napoju |
| `decompose/plastic_bottle.png` | plastikowa butelka |
| `decompose/diaper.png` | zwinięta pielucha |
| `decompose/glass_bottle.png` | szklana butelka |

### Kiedy co wyrośnie (`when_grows/`)

Każdy plik: 110x110 px, tło przezroczyste (kod skaluje do 110 px; komentarz w kodzie podaje 140 px, patrz uwagi).

| Plik | Co przedstawia |
|---|---|
| `when_grows/tulip.png` | tulipan |
| `when_grows/asparagus.png` | szparag |
| `when_grows/radish.png` | rzodkiewka |
| `when_grows/dandelion.png` | mlecz |
| `when_grows/lily_valley.png` | konwalia |
| `when_grows/strawberry.png` | truskawka |
| `when_grows/cherry.png` | wiśnia |
| `when_grows/watermelon.png` | arbuz |
| `when_grows/sunflower.png` | słonecznik |
| `when_grows/raspberry.png` | malina |
| `when_grows/pumpkin.png` | dynia |
| `when_grows/apple.png` | jabłko |
| `when_grows/mushrooms.png` | grzyby |
| `when_grows/chestnut.png` | kasztan |
| `when_grows/holly.png` | ostrokrzew |
| `when_grows/mistletoe.png` | jemioła |

### Oszczędzanie energii (`save_energy/`)

Każda para to dwie sceny w tym samym stylu: `<id>_a.png` (oszczędzanie) i `<id>_b.png` (marnowanie). Rozmiar każdej: 300x190 px, tło **pełne** (proste sceny, bez przezroczystości).

| Id | Para (a = oszczędzanie, b = marnowanie) |
|---|---|
| `shower` | krótki prysznic / pełna wanna z przelewającą się wodą |
| `teeth` | mycie zębów przy zakręconym kranie / przy lejącej się wodzie |
| `light` | zgaszone światło przy wychodzeniu / świecące w pustym pokoju |
| `washer` | pełna pralka / pralka z jedną skarpetką |
| `lid` | garnek z pokrywką / garnek bez pokrywki |
| `led` | żarówka LED / stara żarówka z kłębami ciepła |
| `charger` | ładowarka wyjęta z gniazdka / zostawiona w gniazdku bez telefonu |
| `evening` | podlewanie ogrodu wieczorem / w południe w upale |
| `barrel` | beczka na deszczówkę / woda lecąca z kranu |
| `leak` | naprawiony kapiący kran / kapiący kran z kałużą |
| `tv` | telewizor wyłączony przy pustej kanapie / włączony dla nikogo |
| `fridge` | zamknięta lodówka / otwarte drzwi lodówki |
| `dishwasher` | pełna zmywarka / zmywarka z jednym talerzem |
| `window` | zamknięte okno z włączonym grzejnikiem / otwarte okno z włączonym grzejnikiem |
| `daylight` | czytanie przy świetle dziennym / lampa włączona w słońcu |
| `bucket` | mycie roweru wiadrem / wąż lejący wodę na rower |
| `veg` | woda po myciu warzyw na roślinach / woda lecąca do zlewu |
| `pc` | komputer wyłączony / zostawiony włączony na całą noc |
| `wash30` | pranie w 30 stopniach / w 90 stopniach |
| `kettle` | czajnik z wodą na jedną herbatę / pełny czajnik na jedną herbatę |

Pliki do zrobienia: 20 par, czyli 40 plików.

### Ogród w liczbach (`garden_math/`)

| Plik | Rozmiar | Tło |
|---|---|---|
| `garden_math/bg.png` | 1280x720 | pełne (jasne tło ogrodu, spokojny środek) |

## Wymagania techniczne

- Format PNG. Obiekty z kanałem alfa (prawdziwa przezroczystość, bez szachownicy). Tła i sceny bez kanału alfa.
- Żadnych napisów, liter, cyfr ani znaków wodnych.
- Wszystkie grafiki mają wyglądać jak jeden zestaw, spójny z `cactus.png`: cartoon, czarny kontur, prosty cel shading.
- Tła i sceny mają być średnio ciemne i spokojne, bo gra rysuje na nich białe napisy.
- Dla sprite'ów bez twarzy: nie rysuj twarzy, chyba że opis w prompcie to mówi.

## Czego nie robić

- Nie zmieniaj plików `.gd`, `.tscn`, `project.godot` ani istniejących grafik (np. `background.png`, `bg_yard.png`, `bg_leaves.png`).
- Nie dodawaj plików `.import` ani folderu `.godot/`.
- Nie dodawaj plików, których nie ma w tabelach (np. `soap_a.png`, wersji roboczych, kolaży).
- Nie wypychaj na `master` i nie używaj `git push --force`.

## Uwagi o zgodności z kodem

- **Sklep:** `coin_stack.png`, `coin_bag.png`, `best_offer_ribbon.png` nie są wczytywane przez kod (`level_select.gd` nie ma takich nazw). Wstążka „najlepsza oferta” jest w kodzie zwykłym napisem. Te trzy pliki są opcjonalne.
- **Oszczędzanie energii:** lista grafik zawiera także id `soap` (`tap off soaping/running`). Kod nie ma tego id w tabeli `PAIRS` w `save_energy.gd`, więc `soap_a.png` i `soap_b.png` pominięto. Dodać je można dopiero po dodaniu pary do kodu.
- **Kiedy co wyrośnie:** komentarz w `when_grows.gd` mówi o 140x140, a kod wczytuje grafikę w rozmiarze 110x110 (lista też podaje ~110). Użyj 110x110.
- **Oszczędzanie energii:** komentarz w kodzie mówi „ok. 300x200”, a kod ładuje 300x190. Użyj 300x190.
- **Warzywne sudoku, połącz kwiaty:** lista grafik nie podaje konkretnego rozmiaru (tylko „kwadratowe ikony” i „ok. 90% komórki”). Zalecane 256x256.
- **Kafelek 10. kolumny:** `safe_path_tile.png` w kodzie jest rozciągany na 86x86 px. Jeśli plik nie istnieje, gra rysuje piaskowe pole z kamyczkami.
- **Dodatki (karty listy):** `level_select.gd` używa dla wszystkich dodatków jednej ikony `addon_gift.png`, a nie grafik per mini-gra. Dlatego ikon kart dla poszczególnych mini-gier nie dodano.
- **Łopata:** `shovel.png` jest wczytywana w `main.gd` przez `UiIcons.shovel()`. Bez pliku gra rysuje łopatę z prostych kształtów.

## Lista kontrolna przed commitem

- [x] Pliki są dokładnie pod ścieżkami i nazwami z tabel.
- [x] Rozmiary zgadzają się z tabelami, tła i sceny są bez przezroczystości, sprite'y mają przezroczyste tło.
- [x] Na żadnej grafice nie ma tekstu ani znaku wodnego.
- [x] Nie dodano plików, których nie ma w tabelach (np. `soap_*`).
- [x] Przed aktualizacją statusów `git status` pokazuje tylko nowe pliki PNG z tego zadania.

## Wynik

Dodano 152 pliki PNG z części A, w tym trzy opcjonalne ikony sklepu i 20 par ilustracji do gry „Oszczędzanie energii”. Wszystkie pozycje z tabel są gotowe. Pierwsza wersja łączyła obrazy z generatora i ilustracje wektorowe. W poprawce wizualnej zastąpiono 140 ilustracji wektorowych nowymi grafikami opartymi na ImageGen. Kolory kwiatów i kropli przygotowano ze wspólnego wzoru, żeby zachować czytelne kształty w obrębie gry. Część B czeka na opisy.

Sprawdzono nazwy, wymiary, przezroczystość i wygląd grafik. Godot 4.7.2 zaimportował wszystkie 152 pliki. Próba uruchomienia 20 scen mini-gier i sprawdzenie pięciu grafik planszy zakończyły się bez błędów ładowania. Test planszy doszedł do `BOARD SMOKE DONE` przed dodaniem grafik i po ich dodaniu. W obu przebiegach silnik zgłosił ten sam wyciek zasobu przy zamknięciu. Po zamknięciu „Połącz kwiaty” silnik zgłosił cztery węzły `TextureRect`, które scena przechowuje poza drzewem w słowniku `art`. Testy przeprowadzono w trybie headless.

## Część B — rośliny sezonowe i nowe wydarzenia (do uzupełnienia)

Ta część zostanie dopisana później, w tym samym zadaniu. Nie wykonuj jej, dopóki nie pojawi się tutaj treść.
