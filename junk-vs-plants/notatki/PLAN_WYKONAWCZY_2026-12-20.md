# Plan wykonawczy — wersja 1.3.1 (notatki z 2026-12-20)

Źródło: `JvP_notatki_20261220_transkrypcja.md`. Plan dotyczy wersji 1.3.0 (gałąź `jvp-notatki-2026-10-30`, commit `b841328`).
Przy każdym punkcie jest wskazane miejsce w kodzie, w którym siedzi problem. Rzeczy, których notatki nie rozstrzygają, są oznaczone **[DO POTWIERDZENIA]** razem z przyjętym założeniem — plan da się wykonać z tymi założeniami, ale autorka może je zmienić przed startem.

Zasady ogólne (jak w 1.3.0):
- Każdy nowy lub zmieniony tekst w 7 językach (`scripts/i18n/*.gd`).
- Bez zmian w kolejności `PlantData.TYPES`, `EventData.ROTATION`, `AddonData.ADDONS` (indeksy są w zapisach).
- Po każdym etapie: projekt uruchamia się w Godocie bez błędów parsera (`godot --headless --path junk-vs-plants --quit`). Bez Godota — napisać to wprost, nie deklarować, że działa.
- Commit po każdym etapie. Na koniec wersja `1.3.1` w `export_presets.cfg`, aktualizacja `README.md` i `WYDARZENIA.md`, APK `releases/JvP_v1.3.1.apk`.

---

## Etap 1. Pociski (`main.gd`, `plant_data.gd`)

### 1.1 Jeden kształt: przekolorowany pocisk Pokrzywy
Teraz: biały kolor oznacza grafikę Pokrzywy (`THORN_TEXTURE`), każdy inny kolor rysuje nowe kółko z zieloną obwódką i listkiem (`_make_projectile_node`, ok. linii 2147). Autorka chce tego samego kształtu co u Pokrzywy, tylko w innym kolorze.
- Z `assets/sprites/ui/thorn.png` zrobić dwie warstwy (jednorazowo, skryptem w Pythonie/PIL, wyniki w repo):
  - `ui/thorn_body.png` — samo ziarno w odcieniach szarości (jasne), do kolorowania przez `modulate`;
  - `ui/thorn_lines.png` — czarna obwódka i zielone kreski ruchu bez zmian.
  Kreski ruchu zostają zielone, więc zostaje też „ciut zielonego” z notatek 2026-11-28.
- `_make_projectile_node(color, px)`: Pokrzywa (kolor domyślny) — oryginalny `thorn.png`; każda inna roślina — `thorn_body` z `modulate = projectile_color` + `thorn_lines` na wierzchu. Usunąć rysowane kółko z listkiem.
- Dotyczy wszystkich miejsc, które tworzą pocisk: `_spawn_projectile`, Aronia (`_spawn_volley`), Róża (`_spawn_homing_projectile` — pocisk obraca się w kierunku lotu, jak dotąd), salwa do tyłu (`volley_back` w `addon_modes.gd`), widok gościa w grze zespołowej (meta `pcolor`).
- Kolory bez zmian (`projectile_color` w `PlantData.TYPES`): Kukurydza żółty, Róża różowy, Aronia fioletowy, Przebiśnieg biało-błękitny, Konwalia biało-zielony, Kasztanowiec brązowy, Gwiazda Betlejemska złoty. Sprawdzić, czy każda strzelająca roślina (role z `GameState.SHOOTING_ROLES`, także `tri_shot`, `lob`, `slow_shot`, `poison`) ma swój kolor; brakującym dopisać kolor zbliżony do koloru rośliny.

### 1.2 Wyjątek: Chryzantema
- Okrągły pocisk w jej pomarańczowym kolorze, cienka czarna obwódka (ok. 1,5 px przy 18 px), bez listka. Nowe pole `"projectile_shape": "round"` w jej wpisie; `_make_projectile_node` rysuje kółko, gdy roślina ma to pole.

### 1.3 Pociski znikają na końcu trawy
- Teraz pocisk znika za prawą krawędzią planszy (`_update_projectiles`, warunek `proj["x"] > GRID_LEFT + COLS * CELL`).
- Nowa granica: początek żwirowej ścieżki, `SAFE_X` (lewa krawędź 10. kolumny). Pocisk, który doleci do `SAFE_X`, znika.
- Zanim zniknie, trafia normalnie każdego śmiecia, który jest już „do trafienia” (lewa krawędź przekroczyła `SAFE_X`, `_is_untouchable` = false). Trzeba sprawdzić warunek trafienia `abs(e["x"] - proj["x"]) < CELL / 2`: śmieć, który dopiero wychodzi ze ścieżki, ma `x` tuż przed `SAFE_X`, a pocisk tuż przed zniknięciem — kolejność „najpierw trafienie, potem usunięcie” w tej samej klatce musi zostać (jest).
- To samo dla przebijających (Pokrzywa) i salwy Aronii (jej `max_x` = mniejsza z obu granic). Pocisk Róży leci za celem, a cel nie może być na ścieżce, więc bez zmian; jeśli cel zginie i pocisk leci dalej prosto, też znika na `SAFE_X`.
- Tryby, w których śmieci idą z innej strony (ślimaki, patrz 2.1): pocisk lecący w lewo znika na lewej krawędzi planszy.

---

## Etap 2. Ślimaki w „Ataku z dwóch stron” (`addon_modes.gd`, `main.gd`, `ui_icons.gd`)

### 2.1 Rośliny muszą umieć bić ślimaki od tyłu
Teraz: ślimaki wchodzą z lewej (od domu) i jedzą rośliny od tyłu. Rośliny strzelające strzelają tylko w prawo, więc ślimaka w praktyce zabija tylko Ognioroślinka (komentarz przy `spawn_snail`, ok. linii 1390). Kukurydza nawet strzela, gdy w rzędzie jest ślimak (`_find_enemy_in_row` go znajduje), ale pocisk leci w prawo — strata strzału.

Zmiana **[DO POTWIERDZENIA: założenie — rośliny „odwracają się” do ślimaka]**:
- Każda roślina strzelająca w trybie `two_sides`: jeśli w jej rzędzie, za nią, w odległości do 3 pól jest ślimak, strzela w lewo (pocisk z tym samym kształtem i kolorem, lustrzany, leci w lewo, znika na lewej krawędzi planszy). Pierwszeństwo ma ślimak, który ją gryzie albo jest bliżej; gdy za nią nie ma ślimaka, strzela w prawo jak dotąd. Grafika rośliny na czas strzału odwraca się (`flip_h`) i wraca.
- `_find_enemy_in_row` przy wyborze celu dla strzału w prawo pomija ślimaki (koniec „pustych” strzałów).
- Brokuł: już łapie ślimaka do 1 pola za sobą (`_find_melee_target`) — sprawdzić w grze, czy bije; jeśli nie, poprawić zasięg.
- Róża: celuje w śmiecia najbliżej domu, więc zwykle w ślimaka — sprawdzić; dopuszczalne.
- Wichurowy i Liść Klonu: podmuch w rzędzie odpycha ślimaki w lewo (do ich startu), a nie w prawo.
- Bumorzech, Mrozoroślinka, Ognioroślinka — działają przy zetknięciu (`_snail_contact`), bez zmian.
- Zaktualizować podpowiedź trybu (`am_snails_hint`) i opis w `WYDARZENIA.md`.

### 2.2 Ślimaki patrzą w stronę, w którą idą
- `UiIcons.snail(size, facing_right)`: plik `ui/snail.png` jest narysowany głową w prawo, a kod ustawia `flip_h = facing_right`, więc ślimak idący w prawo patrzy w lewo. Poprawka: `flip_h = not facing_right`. Sprawdzić też rysunek zastępczy i każde inne użycie `UiIcons.snail` (ikona trybu, karty), żeby ikony nie odwróciły się przy okazji źle.

---

## Etap 3. Wyzwanie sezonowe (`seasonal_modes.gd`, `level_select.gd`)

### 3.1 Wróżby pod planszą
- Teraz napis wróżby stoi w `STATUS_POS + (0, 50)` = ok. (560, 76), u góry, gdzie zasłania go pasek fal i licznik.
- Nowe miejsce: pod planszą, w wolnym pasie pod siatką (od y = `GRID_TOP + ROWS * CELL + 8` ≈ 540), na lewo od przycisku łopaty i nie na `message_label`. Jeśli `message_label` zajmuje ten pas, wróżba idzie pod niego (y ≈ 580). Ciemne półprzezroczyste tło pod napisem, czcionka 22–24, ikonka kryształowej kuli albo gwiazdki obok.
- Przy nowej wróżbie krótkie mignięcie/powiększenie napisu, żeby gracz zauważył zmianę.

### 3.2 Ikona wyzwania sezonowego obok ogrodu
- Teraz przycisk stoi nad rzędem ikon (`Vector2(x + 560, bottom_y - 112)`, ok. linii 558).
- Nowe miejsce: w tym samym rzędzie co Ogród, Wydarzenie, Dodatki, Gry edukacyjne, bezpośrednio na lewo od Ogrodu (x ≈ 250, `bottom_y`). Sprawdzić, czy nie nachodzi na „Moje roślinki” (x = `CORNER_MARGIN`); jeśli brakuje miejsca, przesunąć cały rząd o tyle w prawo, ile trzeba.
- Strzałka przewodnika (`GuideData`) i plakietka z dniami muszą iść za przyciskiem.

### 3.3 Przegląd wszystkich 12 miesięcy
Autorka nie sprawdziła jeszcze wszystkich wyzwań. Przed wydaniem przejść każdy miesiąc (wybór miesiąca w kodzie testowym, `seasonal_test`) i dla każdego sprawdzić listę:
- czy każdy napis i licznik trybu jest widoczny i nic go nie zasłania (pasek fal, przyciski u góry, łopata, nawozy);
- czy grafiki zasad (śnieg, kałuże, gwiazdy, świetliki, maski, śnieżki) nie lądują na żwirowej ścieżce i nie zasłaniają roślin na stałe;
- czy pomoc za roślimonety działa i jest opisana;
- czy etap da się przejść i czy na końcu przychodzi nagroda (roślinka miesiąca).
Wyniki zapisać w tabeli w `notatki/PRZEGLAD_SEZONOWY_1.3.1.md` (miesiąc, co sprawdzone, znalezione błędy, poprawka). Poprawić to, co jest oczywistym błędem; zmiany zasad wpisać jako pytania do autorki.

---

## Etap 4. Sortowanie śmieci (`addon_modes.gd`, `_setup_sorting`, ok. linii 1243)
- Teraz kolor pojemnika dostają tylko rośliny strzelające (`GameState.SHOOTING_ROLES`), a w pasku roślin pokazuje go kropka w rogu kafelka (`_bin_badge`).
- Zmiana: kolor dostają **wszystkie rośliny z talii oprócz dających wodę** (rola `generator`: Kaktus, Megakaktus i sezonowe generatory). Kolory rozdawane po kolei z trzech pojemników, jak teraz.
- Kolor pokazuje **tło kafelka** w pasku roślin (cały kafelek w kolorze pojemnika, trochę przyciemniony, żeby ikona była czytelna). Kropkę usunąć. Kafelki roślin dających wodę — zwykłe tło.
- Ziemia pod posadzoną rośliną w kolorze pojemnika (`_add_soil_patch`) — zostaje, teraz także dla roślin niestrzelających.
- `damage_mult` musi liczyć mnożnik dla każdego źródła obrażeń, nie tylko pocisków: Brokuł, Bumorzech, Ognioroślinka, Wichurowy, rośliny sezonowe. Sprawdzić, czy wszystkie te miejsca przekazują `src` (typ rośliny); gdzie przekazują `-1`, poprawić.

---

## Etap 5. Wybór roślin — wyraźna obwódka (`plant_select.gd`)
- Kod już ustawia zieloną ramkę 6 px i żółtawe tło dla wybranej karty (`_apply_card_state`), ale autorka nie widzi żadnego oznaczenia. Prawdopodobna przyczyna: karta ma `card.flat = true`, a przycisk z `flat` w Godot 4 nie rysuje swojego tła (stylebox), więc ramki nie widać. Druga możliwość: wspólny pomocnik przycisków wypukłych (1.3.0, 3.1) nadpisuje style. Ustalić przyczynę w grze, nie na ślepo.
- Poprawka: ramka rysowana jako osobny `Panel` pod ikoną (nie stylebox przycisku), gruba (6 px), jaskrawa — złota albo jasnozielona, zaokrąglona — plus lekkie podświetlenie tła i małe powiększenie karty (1.05). Kafelki niewybrane: cienka szara ramka.
- Ten sam błąd może być w innych miejscach z `flat = true` i ramką (np. wybór w „Jednej roślince”, wybór zwierzątka, sklep) — przejrzeć `grep "flat = true"` i poprawić tam, gdzie ramka ma coś oznaczać.

---

## Etap 6. Dotyk w mini-grach na całym ekranie (`scripts/minigames/`)
- Teraz pięć mini-gier czyta dotyk w `_unhandled_input`: `seed_to_tree.gd`, `bee_flight.gd`, `frog_jump.gd`, `pot_tower.gd`, `veggie_sudoku.gd`. Każdy element interfejsu, który łapie mysz (`Panel`, `ColorRect`, tło planszy — domyślnie `MOUSE_FILTER_STOP`), zjada dotyk, więc działa on tylko tam, gdzie nic nie leży (czarne pole po lewej).
- Poprawka: w tych grach dotyk i przesunięcia czytane w `_input` (z pominięciem przycisków: Wyjście, Pauza, okienka końca gry — sprawdzić pozycję albo stan gry), albo wszystkie elementy tła i planszy z `mouse_filter = IGNORE`. Zalecane: `_input` + pomocnik w `mini_game.gd` (`is_on_button(pos)`), żeby zachowanie było jednakowe.
- Sprawdzić też pozostałe mini-gry i gry edukacyjne: tapnięcie i przesunięcie w dowolnym miejscu planszy ma działać.

---

## Etap 7. Grządkowe klocki (`scripts/minigames/bed_blocks.gd`)
1. **Klocek bez miejsca na czerwono**: w podajniku każdy klocek, który nie mieści się nigdzie na planszy (`_piece_fits_anywhere` = false), rysowany na czerwono / przyciemniony z czerwoną ramką i nie da się go podnieść. Stan przeliczany po każdym położeniu klocka.
2. **Podgląd zbioru**: gdy gracz trzyma klocek nad planszą w miejscu, gdzie da się go położyć, a położenie zapełniłoby rząd albo kolumnę — ten rząd/kolumna podświetla się (jasny, pulsujący kolor klocka), zanim gracz puści palec. Obok obecnego „ducha” klocka (`ghost`, ok. linii 283).
3. **Linie pól**: na pustej planszy widać kratki 8x8 — cienkie, jaśniejsze linie między polami i lekko ciemniejsze tło pustych pól, żeby było widać, ile miejsca zostało.

---

## Etap 8. Pszczółka w ogrodzie podświetlona (`garden.gd`)
- **[DO POTWIERDZENIA: której pszczoły dotyczy]** Przyjęte założenie: chodzi o pszczółkę latającą w ogrodzie. Gdy gracz ją tapnie (narzędzie `TOOL_BEE`), ma się podświetlić tak jak wybrane sadzonka i konewka — złota poświata wokół pszczółki i lekkie pulsowanie, dopóki gracz nie wybierze roślinki. Dodatkowo, gdy pszczółka jest dostępna, delikatnie świeci, żeby było widać, że można jej użyć.
- Teraz `_select_tool` podświetla przyciski narzędzi (`_build_tools`), ale pszczółka jest osobnym przyciskiem (`_spawn_bee`) i nie dostaje podświetlenia.
- Jeśli autorce chodziło o inną pszczołę (np. przycisk „Przywołaj pszczółkę”, pszczółkę w „Wyskakujących śmieciach” albo w „Pszczelim roju”) — zmienić miejsce, zasada ta sama.

---

## Etap 9. Sprawdzenie i wydanie
- Uruchomienie bez błędów parsera; jeśli są testy w `tests/`, uruchomić je i podać wynik.
- Ręczny przegląd w grze (zrzuty ekranu z Godota albo z telefonu): pociski wszystkich strzelających roślin, koniec lotu na ścieżce, tryb „Atak z dwóch stron” z talią bez Ognioroślinki (np. Kukurydza, Kaktus, Liść Bananowca), wróżby, ikona sezonowa, Sortowanie, wybór roślin, pięć mini-gier z Etapu 6, Grządkowe klocki, ogród.
- Wersja 1.3.1, `README.md` (pociski, ślimaki, sortowanie), `WYDARZENIA.md`, APK.

## Kolejność
1 → 5 → 6 → 2 → 4 → 3.1–3.2 → 7 → 8 → 3.3 → 9. Najpierw poprawki widoczne w każdej grze (pociski, wybór roślin, dotyk), potem tryby, na końcu przegląd sezonowy, bo może dorzucić nowe poprawki.

## Pytania do autorki
1. Ślimaki: czy rośliny strzelające mają się odwracać i strzelać do ślimaka za sobą (założenie planu)? Inne możliwości: ślimaki słabsze (mniej życia), albo tylko część roślin bije do tyłu.
2. Pszczółka: czy chodzi o pszczółkę w ogrodzie po jej tapnięciu (założenie planu), czy o inne miejsce?
3. Grządkowe klocki: czy podświetlenie rzędu przed puszczeniem klocka dobrze odczytałem („to się wyświetla” — zapis na kartce trudno czytelny)?
