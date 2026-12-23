# Junk vs Plants

Prototyp gry typu tower-defense (na wzór Plants vs Zombies) na Androida.
Rośliny bronią ogrodu przed falami śmieci-stworów.

## Wersja 1.3.1

Poprawki z notatek autorki z 2026-12-20 (plan: `notatki/PLAN_WYKONAWCZY_2026-12-20.md`).

- **Pociski:** każda strzelająca roślina strzela tym samym pociskiem co Pokrzywa, przekolorowanym na swój kolor (czarny kontur i zielone kreski ruchu zostają). Chryzantema ma okrągły pocisk z cienką czarną obwódką. Pociski znikają na początku żwirowej ścieżki, a wcześniej trafiają śmieci, które już z niej zeszły.
- **Atak z dwóch stron:** roślina strzelająca, która ma ślimaka za sobą (do 3 pól), strzela w obie strony naraz, w każdą o połowę słabiej, także gdy przed nią jest pusto (Kasztanowiec też). Trucizna Konwalii dzieli się tak samo. Roślina nie strzela w tył, dopóki ślimak jest dalej niż 3 pola za nią (liczone od lewej krawędzi ślimaka do lewej krawędzi rośliny; wcześniej było to prawie 4 pola, a Gwiazda Betlejemska strzelała nawet z dalsza). Podmuch odpycha ślimaki w stronę domu. Ślimaki patrzą w stronę, w którą idą.
- **Wyzwanie sezonowe:** wróżby i liczniki zasad miesiąca (śnieg, kałuże, upał, dzwonek, rękawice) są pod planszą, a nie na pasku fal. Ikona wyzwania stoi w rzędzie ikon, na lewo od Ogrodu.
- **Sortowanie śmieci:** kolor pojemnika ma każda roślina oprócz dających wodę i widać go jako tło jej kafelka w pasku. Trucizna Konwalii liczy kolor pojemnika tak samo jak trafienie.
- **Wybór roślin:** wybrana roślina ma grubą złotą ramkę z poświatą i jest lekko powiększona.
- **Pasek roślin:** koszt stoi obok kropli, większą cyfrą (koszt 100 wchodził na kroplę).
- **Mini-gry:** Od nasionka do drzewa, Lot pszczółki, Żabka na liściach i Wieża z doniczek reagują na dotyk w całym ekranie.
- **Grządkowe klocki:** klocek, który nigdzie się nie zmieści, jest czerwony; rząd lub kolumna, które znikną, świecą, zanim gracz puści klocek; na grządce widać linie pól.
- **Róża:** pocisk lecący pod kątem z innego rzędu trafia też śmiecia, który dopiero zszedł ze ścieżki (wcześniej znikał nad żwirem). Gdy na planszy nie ma śmieci, strzela w kupkę śmieci najbliższą domu.
- **Ogród:** wybrana pszczółka świeci na złoto i pulsuje; czekająca świeci słabiej.
- **Koniec gry:** po wygranej cała gra jest przyciemniona, a na wierzchu widać tylko napis „Wygrana!”, nagrody (rubiny, roślimonety, sadzonki, roślinkę miesiąca, naklejkę) i dwa duże przyciski: „Zagraj ponownie” i „Wróć na ścieżkę” (w wydarzeniu: „Wróć do wydarzenia”). Po wygranej zielony jest „Wróć na ścieżkę”, a po przegranej „Zagraj ponownie”; drugi przycisk jest szary. Po wygranym poziomie ścieżki dochodzi trzeci, żółty przycisk „Następny poziom” (prowadzi do wyboru roślin na kolejny poziom). Nie ma go po przegranej, w wydarzeniach, w grze ze znajomym, na ostatnim poziomie i wtedy, gdy przed następnym poziomem trzeba jeszcze odebrać roślinkę na ścieżce. Ekran przegranej też jest teraz przyciemniony (wcześniej cień nie przykrywał planszy).
- **Ogrodowa poczta:** gołąb leci przodem (wcześniej leciał tyłem).
- **Budowanie ścieżki:** Mrozoroślinka strzela raz w najbliższego śmiecia w zasięgu, zamraża go na 5 s (z ulepszeniami dłużej) i znika, zwalniając pole. Wcześniej tylko niewidocznie spowalniała śmieci w pobliżu.

## Wersja 1.3.0

Najważniejsze zmiany dla gracza. Szczegóły zasad wydarzeń, dodatków i wyzwania sezonowego: `WYDARZENIA.md`.

- **Plansza:** ostatnia, 10. kolumna to strefa bezpieczna z żwirową ścieżką. Nic tam nie da się posadzić i śmieć, którego lewa krawędź jest w tej kolumnie, nie może zostać zraniony. Od 3. fali następna fala rusza 20 s po poprzedniej, nawet gdy poprzednia trwa. Boss zawsze dopiero po wszystkich falach.
- **Pasek fal** u góry planszy zamiast napisu „FALA X/X": flagi fal, ikona bossa i główka śmieciostwora, która przesuwa się po pasku. W trybie nieskończonym zostaje licznik „Fala N".
- **Bitny Brokuł** atakuje sam, gdy śmieć dojdzie do pola tuż przed nim.
- **Pociski** mają kolor rośliny z zieloną obwódką. Nowe rośliny sezonowe też mają własne kolory.
- **Usuwanie roślin:** przycisk pokazuje łopatę zamiast „X".
- **Kradzież:** śmieć, który zabiera skarb, klatkę albo paczkę, wynosi ją poza planszę. Jeśli zginie po drodze, gracz dostaje łup od razu.
- **Talie:** losowa talia zawsze zawiera roślinę zadającą obrażenia. Rośliny sezonowe biorą udział w losowaniu tylko w swoim miesiącu.
- **Ekrany i przyciski:** wypukłe przyciski z animacją wciśnięcia, symbole roślimonet i rubinów przy każdej cenie, wyraźna zielona ramka przy wybranej roślinie w talii, zielone sadzonki i przycisk „Wyloguj się" zamiast „Zmień konto".
- **Sklep:** kolorowe karty (Rubiny, Roślimonety, Ulepszenia, Pomoc w wydarzeniu), z wstążką „Najlepsza oferta" przy pakiecie 10 rubinów. Roślimonety można kupić za rubiny: 1 rubin = 50, 5 = 300, 10 = 650.
- **Ogród:** przycisk „Przywołaj pszczółkę" za 3 rubiny. Pszczółka przylatuje od razu.
- **Wydarzenia (36, co 5 dni):** wszystkie tryby walki, także dawne tryby dodatków. Dochodzą Znikające krople, Kupka za kupką, Lustrzany ogród, Atak z dwóch stron, Ogrodowa poczta, Cień drzew i Sztafeta. Co 6. okres w pierwszym przejściu to miksowanie: gracz łączy dwa wydarzenia, które już miał.
- **Dodatki (23, co 7 dni):** tylko mini-gry i wydarzenia meta. Po pierwszym przejściu co drugi dodatek wybiera gracz, a reszta jest losowana.
- **16 nowych mini-gier:** Wyskakujące śmieci, Rosnące pnącze, Śpiewające kwiaty, Znajdź różnice, Lot pszczółki, Grządkowe klocki, Wieża z doniczek, Rzut nasionkiem, Od nasionka do drzewa, Przeprowadź wodę, Żabka na liściach, Warzywne sudoku, Cztery w rzędzie, Połącz kwiaty, Taczka w biegu i Ogrodowy rytm.
- **Gry edukacyjne:** 4 nowe (Jak długo się rozkłada?, Ogrodowe liczenie, Kiedy to rośnie?, Oszczędzaj wodę i prąd), razem 7.
- **Nagrody w mini-grach:** każda z pierwszych 3 gier dnia w danym dodatku daje sadzonki (lub gwiazdki) według progu osiągniętego w tej grze. Kolejne gry tego dnia dają 5 roślimonet.
- **Wyzwanie sezonowe:** w każdym miesiącu jedno wyzwanie z 5 etapami i inną zasadą. Po etapie 5 odblokowuje się roślinka miesiąca, a w grze są 12 nowych roślin sezonowych (Przebiśnieg, Serduszka, Krokus, Rzeżucha, Konwalia, Kwiat Paproci, Lawenda, Jeżyna, Kasztanowiec, Dyniowa Latarnia, Chryzantema, Gwiazda Betlejemska). Wyzwanie jest dostępne od poziomu 10 ścieżki.
- **Kod testowy:** zmiana wydarzenia, dodatku, gry edukacyjnej, okresu miksowania albo miesiąca wyzwania pyta, czy zapisać postęp.

## Ustalenia projektowe (MVP)

- **Silnik:** Godot 4.x (projekt tworzony na 4.4/4.7, zadziała na dowolnej nowszej wersji 4.x)
- **Orientacja i plansza:** ekran poziomy (landscape, 1280x720), siatka ogrodu 10 kolumn x 5 wierszy, po prawej stronie ekranu (pasek roślin zajmuje lewą kolumnę). Ostatnia kolumna to strefa bezpieczna, na której nic nie da się posadzić.
- **Przeciwnicy:** mix śmieci — Butelka PET, Puszka, Kartonowy Golem, Brudna Gąbka (dane w `scripts/main.gd`, `ENEMY_TYPES`). Szkodnik, który dotrze do rośliny, "zjada" ją stopniowo (odgryza kawałek HP co jakiś czas), a nie rani jej od razu.
- **Rośliny** (dane w `scripts/plant_data.gd`, `PlantData.TYPES`, 14 stałych i 12 sezonowych) — każda stała ma pole `unlock_level`, czyli numer poziomu, od którego jest dostępna do wyboru w talii; nowa roślina co ok. 5 poziomów:
  - **Rośliny sezonowe** (indeksy 14–25, pole `season_month`): każda jest dostępna tylko w swoim miesiącu kalendarzowym. Przebiśnieg (styczeń), Serduszka (luty), Krokus (marzec), Rzeżucha (kwiecień), Konwalia (maj), Kwiat Paproci (czerwiec), Lawenda (lipiec), Jeżyna (sierpień), Kasztanowiec (wrzesień), Dyniowa Latarnia (październik), Chryzantema (listopad), Gwiazda Betlejemska (grudzień). Zasady i koszty: `WYDARZENIA.md`.
  - **Kukurydza** i **Kaktus** — od startu; **Liść Bananowca** — poz. 6; **Mrozoroślinka** — poz. 11; **Pnącza** — poz. 16; **Wichurowy** — poz. 20; **Ognioroślinka** — poz. 25; **Bumorzech** — poz. 30; **Bitny Brokuł** — poz. 34; **Liść Klonu** — poz. 39; **Aronia** — poz. 43; **Pokrzywa** — poz. 48; **Róża** — poz. 52; **Megakaktus** — poz. 57.
  - **Ognioroślinka** (15 kropli): jednorazowa — wróg, który na nią wejdzie, staje w ogniu i przez 3 s traci w sumie 200 HP, ale może iść dalej. **Aronia** (60): strzela tylko na 2 pola przed sobą, ale salwą 4 pocisków naraz. **Liść Klonu** (20): jednorazowy, odpycha wszystkich wrogów w rzędzie o 4 pola. **Róża** (80): strzela w wroga najbliższego domu w dowolnym rzędzie (pocisk leci za celem). **Pnącza** (0): sadzi się je tylko na kupkach śmieci, które od razu niszczą. **Bumorzech** (90): czeka, aż wróg dojdzie do jego pola, i wtedy od razu wybucha. **Megakaktus** (60): daje po dwie krople wody naraz. Wybuch Bumorzecha widać w pełnym rozmiarze w tej samej klatce, w której wrogowie tracą życie, a wrogów odrzuca dopiero chmurka podmuchu, gdy do nich dotrze (`_update_gusts` w `scripts/main.gd`).
- **Kupki śmieci** (od poziomu 13, pole `junk_pile_waves` w `level_data.gd`): pojawiają się w prawej części planszy na początku wybranych fal; z każdej kupki na starcie każdej fali wychodzi jeden wróg. Na kupce nie da się sadzić (poza Pnączami); rośliny mogą ją zestrzelić (pociski, wybuch Bumorzecha), a Pnącza niszczą ją od razu.
- **Waluta:** krople wody unoszące się nad ekranem — zbierane tapnięciem, zanim znikną. Powstają z Kaktusa. Poziom startuje ze 100 kroplami (`START_WATER` w `scripts/main.gd`).
- **Paski życia:** pojawiają się tylko wtedy, gdy roślina/szkodnik są właśnie atakowani (znikają po ~2s bez trafienia).
- **Sterowanie:** tap-tap — tapnij kafelek rośliny w pionowym pasku po lewej (same ikonki, bez nazw, z kosztem na tle kropli), potem tapnij pole w ogrodzie; wybrany kafelek podświetla się (złota ramka, jaśniejsze tło, wysunięcie w prawo), a kafelek rośliny, na którą brakuje wody, świeci się na czerwono i nie da się go wybrać. Po posadzeniu roślina odnawia się jak w *Plants vs Zombies* — jej kafelek jest zacieniony, a cień kurczy się, aż znów można ją posadzić (Mrozoroślinka: koszt 10, ale najdłuższe odnawianie). Przycisk z **łopatą** pod prawym dolnym rogiem planszy włącza tryb usuwania: tapnij potem roślinę, żeby ją usunąć — wydane krople wody nie wracają. Nawóz (kafelek pod ostatnią rośliną, z licznikiem i limitem) zbiera się z planszy tapnięciem. Tapnij kroplę wody, żeby ją zebrać. Nad prawym górnym rogiem planszy są przyciski **WYJŚCIE** (okienko „Czy na pewno?" z ZOSTAŃ / WYJDŹ) i **pauza** (gra staje, ekran się przyciemnia, duży przycisk ▶ wznawia grę).
- **Poziomy:** 60 poziomów (`LevelData.LEVELS` w `scripts/level_data.gd`): każda z 30 plansz (`BASE_LEVELS` i `EXTRA_BOARDS`) daje dwa kolejne poziomy, a druga część ma lustrzanie ułożone rzędy. Każdy ma 4-6 fal mieszających pojedynczych szkodników i większe grupy — ostatnia fala na poziomie jest zawsze największa. Od 3. fali każda fala jest w grze ok. 2x większa niż w danych (`EXTRA_ENEMIES_FROM_WAVE_3` w `scripts/main.gd`). Bossowie (`BossData.TYPES`) pojawiają się co 6 poziomów (6, 12, ..., 48) oraz na poziomach 56 i 60; później z podwyższonym HP (`boss_hp_multiplier`). Poziom odblokowuje się po ukończeniu poprzedniego.
- **Skrzynie:** w co drugiej przerwie między roślinami (`GameState.chest_levels`, poziomy 4, 14, 23, 32, 41, 50, 59). Otwierają się po ukończeniu poziomu przed nimi i nie blokują dalszej drogi. Każda daje 1-3 rubiny, 100-300 roślimonet i 0-2 ruchy do Roślinnych trójek, losowane z przewagą niższych wartości (`CHEST_RUBY_WEIGHTS`, `CHEST_COIN_WEIGHTS`, `CHEST_MOVE_WEIGHTS`; brak ruchu w 60% skrzyń). Grafiki tymczasowe i rysowane w kodzie: prompty w `GRAFIKI_PROMPTY_6.md` i `GRAFIKI_PROMPTY_7.md` (zadanie dla ChatGPT w `zadania/ZADANIE_07_GRAFIKI.md`); gra sama użyje plików po ich dodaniu.
- **Nawozy:** pojawiają się same na planszy na różnych etapach poziomu (`LevelData.fertilizer_count`: do poz. 8 żadnego, do poz. 24 jeden, do poz. 40 dwa, potem trzy; w trybie nieskończonym co 4 fale), latają jak krople wody i czekają na tapnięcie. Pokonana roślina po prostu znika, bez nawozu. Ponowne tapnięcie nawozu na pasku wyłącza tryb nawozu. Można mieć najwyżej 2 nawozy; limit zwiększa się w sklepie za 5, 6, 7 i 8 rubinów, najwyżej do 6. Nawóz działa 2,5 raza mocniej na każdą roślinę oprócz Pnączy, które znikają od razu po posadzeniu: strzelające i Kaktusy działają szybciej, Brokuł mocniej oddaje, a Liść Bananowca wolniej traci życie (przez 9 s). Rośliny jednorazowe trzymają nawóz do chwili użycia: dłuższe zamrożenie, mocniejsze palenie i wybuch, mocniejszy i dalszy odrzut.
- **Sklep:** lista wszystkiego, co można kupić. Za rubiny: limit nawozów, przyspieszenie roślinki w ogrodzie i roślimonety (1 rubin = 50, 5 = 300, 10 = 650). Za roślimonety: pomoce bieżącego wydarzenia i dodatku, wymiana rośliny i dodatkowe sadzonki dla znajomego; kupić można tylko oferty z bieżącego wydarzenia, a reszta jest widoczna jako nieaktywna. Kupione na zapas zostają do końca wydarzenia.
- **Ulepszenia roślin:** w „Moich roślinkach” za rubiny, po tapnięciu rośliny, także jeszcze nieodblokowanej. Poziom widać jako pasek z 10 kratkami (jak w Plants vs Zombies), a nie liczbę. Każda ma 10 poziomów po +1,5% (razem +15%), a ceny rosną od 10 do 28 rubinów, czyli 190 za komplet (`PLANT_UPGRADE_*` w `scripts/game_state.gd`). Ulepszenie działa według roli rośliny: mocniejsze pociski, szybsze krople, więcej życia Liścia Bananowca, mocniejszy kontratak, dłuższe mrożenie, mocniejsze palenie, wybuch i podmuch, a u Pnączy krótsze odnawianie. W grze zespołowej każda roślina ma siłę z konta gracza, który ją posadził.
- **Ogród** (`scenes/Garden.tscn`, stały, przycisk na ścieżce): 8 pól. Gracz sadzi sadzonkę, podlewa ją kropelką i czeka 15 godzin. Przez ten czas sadzonka powoli rośnie i przechodzi w dorosłą roślinkę (jasnofioletową Pokrzywę), przez etapy `garden_stage_1/2.png`, a bez nich wprost. Gotowa roślinka świeci na tęczowo, pokazuje nagrody (50 roślimonet i 1 ruch do Roślinnych trójek) i czeka, aż gracz ją tapnie; dopiero wtedy nagrody lecą do liczników, a roślinka znika. Przyspieszenie: 15 rubinów (od razu) albo pszczółka (−3 godziny), która podlatuje do wskazanej roślinki i buja się na niej przez 3 s - w tym czasie licznik szybko spada o 3 godziny, a roślinka rośnie na oczach gracza; potem pszczółka odlatuje i wraca po 15-30 minutach. Gdy siedzi, nie można jej znowu użyć. Przycisk „Przywołaj pszczółkę” za 3 rubiny: pszczółka przylatuje od razu (przyspieszenie 3 h), a licznik powrotu zaczyna się od nowa. Sadzonka jest zielona, w odcieniu Pokrzywy. Czas liczy zegar telefonu.
- **Roślinne trójki** (`scenes/PlantMatch.tscn`, stałe wydarzenie, przycisk u góry ścieżki z liczbą ruchów): plansza 8x6 pełna wszystkich 14 roślin (w miesiącu wyzwania sezonowego także odblokowana roślinka miesiąca), bez śmieciostworów. Ruch to zamiana dwóch sąsiednich roślinek (tapnięcie obu albo przesunięcie palcem), po której co najmniej 3 takie same stoją w rzędzie lub kolumnie. Znika wtedy cała grupa stykających się roślinek tego rodzaju, a roślina dostaje punkty: 3-4 roślinki to 1 punkt, 5-6 to 2, 7-8 to 3. Roślinki z góry spadają na wolne miejsca, a nowe trójki znikają same i też dają punkty. Zamiana bez trójki nie zużywa ruchu. 8 punktów przy roślinie zamienia się w jej darmowe ulepszenie, także gdy roślina jest jeszcze zablokowana; w pełni ulepszona nie zbiera punktów. Ruchy dają roślinki z ogrodu (1 za każdą) i skrzynie (0-2). Plansza zostaje między wejściami, a gdy nie ma na niej żadnego ruchu, losuje się od nowa. Dane: `MATCH_*` w `scripts/game_state.gd`.
- **Języki:** zębatka „Ustawienia” w lewym górnym rogu ścieżki. Gra jest po polsku, angielsku, hiszpańsku, francusku, niemiecku, portugalsku i ukraińsku; język zapisuje się osobno dla każdego konta (pole `language`), a ekran kont i nowe konto używają ostatnio wybranego języka albo języka telefonu. Teksty są w `scripts/i18n/*.gd` jako `"klucz": [pl, en, es, fr, de, pt, uk]`, a kod pobiera je przez `Lang.t()` i `Lang.f()` (`scripts/lang.gd`). Brakujące tłumaczenie zastępuje tekst polski.
- **Przewodnik:** funkcje odblokowują się po kolei, wraz z postępem na ścieżce (szary przycisk z kłódką i numerem poziomu), a żółta strzałka wskazuje zawsze jedną nową rzecz. „Opis gry” pokazuje tylko odblokowane rozdziały, nowe z napisem „Nowe!”. Na 1. poziomie przy pierwszej grze strzałka prowadzi przez sadzenie Kaktusa, zbieranie kropli i Kukurydzę. Plan i kolejność: `PRZEWODNIK.md`, dane: `scripts/guide_data.gd`.
- **Dodatki** (`scenes/Rotation.tscn`, przycisk „Dodatki”): 23 mini-gry i wydarzenia meta zatwierdzone w ankietach, każdy przez 7 dni, potem następny (po ostatnim od początku). Pierwsze przejście idzie po kolei; potem co drugi dodatek wybiera gracz, a reszta jest losowana bez powtórki ostatnich 3. Mini-gry mają własne sceny (`scenes/minigames/`, wspólna baza `scripts/minigames/mini_game.gd`). Album naklejek, Ogrodowe bingo i Pojedynek ze znajomym są wydarzeniami „meta”, liczonymi w zwykłych grach. Każda z pierwszych 3 gier dnia w dodatku daje sadzonki według progu osiągniętego w tej grze (albo gwiazdki); kolejne gry dnia dają 5 roślimonet. Lista i nagrody: `WYDARZENIA.md`, dane: `scripts/addon_data.gd`.
- **Gry edukacyjne** (przycisk „Gry edukacyjne”, ten sam ekran rotacji): osobna 5-dniowa rotacja 7 gier: Quiz ekologiczny, Sortownia, Sortowanie śmieci, Jak długo się rozkłada?, Ogrodowe liczenie, Kiedy to rośnie? i Oszczędzaj wodę i prąd. Uczą segregacji odpadów według kolorów pojemników, rozkładu śmieci i oszczędzania wody.
- **Wydarzenia czasowe** (`scenes/Events.tscn`, `scripts/event_data.gd`): każde trwa 5 dni, potem znika razem z postępami, a jego miejsce zajmuje następne z `EventData.ROTATION`. Jest 36 wydarzeń: wszystkie tryby walki, także dawne tryby dodatków. Co 6. okres w pierwszym przejściu to miksowanie dwóch wydarzeń, które gracz już miał. Bez serwera czas liczy się osobno dla każdego konta od pierwszego wejścia. Pierwsze to **Taśma roślin** (5 etapów): bez wody i Kaktusów, pasek na 6 roślin zapełnia się sam losowymi roślinami, także jeszcze nieodblokowanymi, a posadzona znika z paska. Za pierwsze przejście etapu 2-4 sadzonki, za powtórkę 1. Pełna lista 36 wydarzeń z zasadami, pomocami kupowanymi za roślimonety i opcją sadzenia razem: `WYDARZENIA.md`.
- **Tryb nieskończony:** kółko **∞** na końcu ścieżki, odblokowane po poziomie 60. Od 3. fali co 3 fale pojawia się kupka śmieci. Fale są generowane w locie (`_generate_endless_wave` w `scripts/main.gd`, stałe `ENDLESS_*`): 1. i 2. fala są małe, potem fale rosną z numerem fali i z czasem gry, wrogowie z czasem mają więcej HP i są szybsi, a od 5. fali co kilka fal przychodzi losowy boss (później kilku naraz). Gra trwa, aż śmieci dotrą do domu; u góry widać licznik pokonanych wrogów i rekord (`endless_best` w zapisie). Pierwsza przegrana daje rubin i ruch, a każda następna tylko za nowy próg pokonanych wrogów w jednej grze: 100, 150, 200... (`ENDLESS_*_THRESHOLD*`, `finish_endless_game` w `scripts/game_state.gd`).
- **Trudność rośnie stopniowo:** Kaktus produkuje wodę coraz wolniej (mnożnik odstępu czasu, `cactus_water_multiplier`, rośnie z każdym kolejnym poziomem), od poziomu 6 dochodzi nowy przeciwnik — **Brudna Gąbka** (`ENEMY_TYPES`, `water_thief`): po pojawieniu się na planszy przyciąga najbliższą wolną kroplę wody (przebarwia ją na brudno-zielono i szybko ściąga w swoją stronę, `WATER_DROP_STEAL_SPEED`); gracz wciąż może ją tapnąć i odzyskać, zanim dolatuje do gąbki — wtedy znika bez zwrotu wody. Od poziomu 8 dochodzą też pola na planszy, na których nie można sadzić roślin (`blocked_tiles`, zaznaczone czerwonym nakryciem na siatce).
- **Konta graczy (lokalne):** ekran startowy (`ProfileSelect.tscn`) — przy pierwszym uruchomieniu „Utwórz konto" (nazwa + ikona, bez hasła), później gracz klika swoje konto na liście (max 6 kont na urządzeniu). Konta są tylko na tym telefonie, bez synchronizacji. Zmiana konta: plakietka gracza na ścieżce → „Wyloguj się”; tam też „Usuń konto" (po potwierdzeniu usuwa wybrane konto razem z całym postępem i wraca do ekranu kont).
- **Menu:** po wyborze konta pokazuje się przewijana w poziomie ścieżka poziomów (`LevelSelect.tscn`) — kółka poziomów połączone linią, z osobnymi kółkami na odblokowywane rośliny między nimi (jak mapa przygody w Plants vs. Zombies). Po ukończeniu poziomu, za którym stoi nowa roślina, jej kółko pulsuje na złoto — gracz musi w nie „wejść" (okienko „Odblokowujesz: …" z dużą ikoną i opisem); dopiero wtedy roślina jest dostępna i otwiera się następny poziom. W rogach ścieżki: **Opis gry** (zasady + opisy odblokowanych roślin), **Sklep** z liczbą rubinów i roślimonet (za rubiny działa zwiększanie limitu nawozów, oferty za pieniądze i reklamy to na razie podgląd), **Moje roślinki** (wszystkie rośliny, zablokowane jako cień) i plakietka **gracza** (zmiana nazwy i ikony). Przed każdym poziomem pokazuje się ekran wyboru talii (`PlantSelect.tscn`, max 6 roślin), zapamiętywany osobno dla każdego poziomu. Na ścieżce, gdy gracz ma więcej niż 6 roślin, może wypożyczyć 7. miejsce na jedną grę za 3 rubiny (`RENT_SLOT_RUBIES`). Rubiny pobiera dopiero „Graj!” z 7 wybranymi roślinami. Kafelki w pasku są wtedy niższe, a „Zagraj ponownie” wraca do wyboru talii.
- **Rubiny i roślimonety:** rubin za pierwsze wygranie każdego poziomu (z bossem także ruch do Roślinnych trójek) i nagrody z trybu nieskończonego. Rubiny i roślimonety dają też skrzynie i wygrane gry zespołowe. Roślimonety daje też ogród. Rubiny kupują limit nawozów, przyspieszenie w ogrodzie, ulepszenia roślin i 7. miejsce w talii. Roślimonetami płaci się w wydarzeniach poza ścieżką: za pomoc przed etapem, wymianę rośliny w Taśmie z podglądem i dodatkowe sadzonki dla znajomego.
- **Ikonki gracza:** ikonki dwóch roślin startowych są dostępne od razu. Pozostałe mają na plakietce gracza dwa kolejne stany: kłódka (roślina jeszcze zablokowana) i szara (do odblokowania w kilku krokach: 2 do poz. 11, 3 do poz. 34, potem 5 — `icon_steps_required` w `scripts/game_state.gd`). Zamiast reklamy każdy krok pokazuje na 5 sekund, z odliczaniem, napis „Miłego grania!" z ikonką sadzonki (`_show_greeting` w `scripts/level_select.gd`). To samo okienko ma oferta „Reklama" w sklepie: 2 rubiny raz dziennie. Po ostatnim kroku ikonka staje się kolorowa. Konta założone wcześniej zachowują wybraną ikonę.
- **Gra z innym graczem (bez serwera):** okrągły przycisk nad plakietką gracza (`scenes/TeamPlay.tscn`). Najpierw gracz wybiera współpracę (opisaną niżej) albo rywalizację: w pojedynku każdy gra na swoim telefonie na tej samej planszy z falami jak w trybie nieskończonym, każdy pokonany wróg trafia jako Butelka albo Puszka do znajomego (co 10. jako Kartonowy Golem), a kto pierwszy wpuści śmieci do domu, przegrywa. Każda skończona gra daje ruch (najwyżej 3 dziennie), wygrana współpraca 1 rubin i 50 roślimonet, wygrany pojedynek 20 roślimonet. Ten sam ekran łączy do sadzenia razem i wymiany naklejek. Telefony muszą być w tej samej sieci Wi-Fi albo jeden na hotspocie drugiego; znajdują się przez rozgłoszenie UDP (port 47810) i łączą bezpośrednio przez ENet (port 47811). Gracz wybiera znajomego z listy osób w pobliżu, a znajomy potwierdza grę na swoim koncie (musi mieć otwarty ten sam ekran); odmowa albo brak odpowiedzi przez 30 s oznacza, że nie grają. Gra toczy się na osobnej planszy zespołowej (`LevelData.team_level`): trudność to średnia poziomów obu graczy (poziomy 2 i 6 dają trudność poziomu 4), na końcu zawsze jest boss, wylosowany spośród tych, których gracze spotkaliby do tej trudności (przed pierwszym bossem ze ścieżki słabszy, 60% HP). Start ze 150 kroplami, fale o 50% większe (`TEAM_*` w `scripts/main.gd`, limit 1. fali zostaje). Każdy gracz wybiera własną talię, a plansza, woda i nawozy są wspólne (liczy się większy limit nawozów z obu kont). Symulację liczy telefon zapraszającego, drugi wysyła akcje i rysuje stan planszy (`scripts/net_session.gd`, sekcja „Gra zespołowa" w `main.gd`). Nie ma pauzy. Każda wygrana daje obu graczom 1 rubin i 50 roślimonet, ale nie posuwa ścieżki. Wersje gry z innym `PROTOCOL_VERSION` się nie widzą. Eksport na Androida wymaga uprawnień `internet`, `access_network_state`, `access_wifi_state` i `change_wifi_multicast_state`.
- **Zapis postępu:** ukończone poziomy (`completed_levels`), wybrane talie per poziom (`loadouts`), rekord trybu nieskończonego (`endless_best`), rubiny (`rubies`, `ruby_levels`), odebrane rośliny (`claimed_plants`), ikonki (`unlocked_icons`, `icon_unlock_steps`), roślimonety (`plant_coins`), otwarte skrzynie (`opened_chests`), limit nawozów (`fertilizer_limit`), ogród (`saplings`, `garden_plots`, `next_bee_time`), Roślinne trójki (`match_moves`, `match_points`, `match_board`), dodatki i gry edukacyjne (`rotations`), album (`album`, `album_pages_paid`, `album_frame`), język i przewodnik (`language`, `guide_seen`), nagrody trybu nieskończonego (`endless_steps`), wydarzenie (`event_index`, `event_started`, `event_completed_stages`), miksowanie (`mix_history`, `mix_choice`), wyzwanie sezonowe (`seasonal_month`, `seasonal_stages`, `seasonal_unlocked`) zapisywane lokalnie osobno dla każdego konta (`user://save_<id>.json`, wersja 5, przez `scripts/game_state.gd`, autoload `GameState`). Lista kont z nazwami i ikonami jest w `user://profiles.json`; zapis sprzed kont (`user://savegame.json`) staje się automatycznie pierwszym kontem „Gracz". Starsze formaty zapisu są migrowane automatycznie przy wczytaniu (przy przejściu na wersję 3 rośliny z ukończonych odcinków ścieżki są uznawane za odebrane, a za ukończone poziomy przyznawane są należne rubiny; przy przejściu na wersję 4 każdy dawny poziom przechodzi na oba nowe, bez dodatkowych rubinów; przy przejściu na wersję 5 talia trybu nieskończonego przechodzi na jego nowy numer).
- **Grafika:** wygenerowane ikony PNG w stylu naklejek (sticker, chibi-kawaii) w `assets/sprites/` (oryginały z generatora w `resources/gpt_*.png`, prompty w `GRAFIKI_PROMPTY*.md`). Grafiki w grze są przycięte do widocznej treści i zmniejszone do maks. 512 px. Nowe elementy 1.3.0 (łopata, flagi i pasek fal, sklep, gołąb, rośliny sezonowe itd.) mają zastępcze rysunki w kodzie. Gdy pojawią się pliki z zadania 10 (`zadania/ZADANIE_10_GRAFIKI_9.md`), gra użyje ich zamiast nich.
- **Animacje:** proceduralne (Tween na sprite'ach + proste kształty rysowane w kodzie, bez dodatkowych plików graficznych) — wyrzut pocisku z Kukurydzy/Pokrzywy, cios pięścią Bitnego Brokułu, przelatująca chmurka Wichurowego, wybuch Bumorzecha, chodzenie i "jedzenie" wrogów, konfetti przy wygranej, duży śmieciostwór przy przegranej.

## Struktura projektu

```
junk-vs-plants/
  project.godot              - konfiguracja projektu Godot (autoload GameState, scena startowa ProfileSelect)
  icon.svg                    - placeholder ikony gry
  scenes/ProfileSelect.tscn    - wybór / zakładanie lokalnego konta gracza (scena startowa)
  scenes/LevelSelect.tscn      - ścieżka poziomów, przewijana w poziomie
  scenes/PlantSelect.tscn      - ekran wyboru talii przed poziomem (max 6 roślin)
  scenes/Main.tscn             - scena rozgrywki (jeden poziom)
  scenes/TeamPlay.tscn         - szukanie znajomego i zaproszenia do gry zespołowej
  scenes/Garden.tscn           - ogród (sadzenie, podlewanie, pszczółka)
  scenes/Events.tscn           - ekran bieżącego wydarzenia
  scenes/PlantMatch.tscn       - Roślinne trójki (stałe wydarzenie)
  scripts/plant_match.gd       - logika Roślinnych trójek
  scenes/Rotation.tscn         - ekran dodatku albo gry edukacyjnej (rotation_screen.gd)
  scenes/MemoryGame.tscn, CatchDrops.tscn, BeeMaze.tscn, PathDefense.tscn - mini-gry z dodatków
  scenes/EcoQuiz.tscn, SortFactory.tscn - gry edukacyjne
  scripts/addon_data.gd        - dane dodatków i gier edukacyjnych
  scripts/minigames/           - mini-gry dodatków (osobny skrypt na każdą grę, wspólna baza mini_game.gd)
  scripts/mix_rules.gd         - zgodność i łączenie miksowanych wydarzeń
  scripts/seasonal_data.gd     - wyzwanie sezonowe: miesiące, etapy, pomoce
  scripts/addon_modes.gd       - zasady trybów walki z dodatków
  scripts/guide_data.gd        - kroki przewodnika
  scripts/lang.gd, i18n/*.gd   - języki i tłumaczenia
  scripts/stickers.gd          - naklejki albumu
  scenes/SharedGarden.tscn     - sadzenie razem ze znajomym
  scripts/shared_garden.gd     - logika sadzenia razem
  scripts/garden.gd            - logika ogrodu
  scripts/events.gd            - logika ekranu wydarzenia
  scripts/event_data.gd        - dane wydarzeń i kolejność ich pojawiania się
  scripts/net_session.gd       - autoload: połączenie telefonów bez serwera (wykrywanie, zaproszenia, RPC)
  scripts/team_play.gd         - logika ekranu gry zespołowej
  scripts/profile_select.gd    - logika ekranu kont
  scripts/level_select.gd      - logika przewijanej ścieżki poziomów
  scripts/plant_select.gd      - logika ekranu wyboru talii
  scripts/level_data.gd        - dane 60 poziomów (LevelData.LEVELS), używane przez Main i sciezke
  scripts/game_state.gd        - autoload: postęp gracza (ukończone poziomy, talie per poziom), zapis/odczyt
  scripts/plant_data.gd        - dane roślin (PlantData.TYPES, w tym unlock_level), używane przez Main, sciezke i PlantSelect
  scripts/boss_data.gd         - dane bossów (BossData.TYPES)
  scripts/ui_icons.gd          - ikonki interfejsu rysowane w kodzie (rubin, książka, koszyk, pauza/play)
  scripts/main.gd              - logika rozgrywki (siatka, fale, ekonomia wody, walka, zjadanie, paski życia)
  assets/sprites/plants        - grafiki roślin (PNG)
  assets/sprites/enemies       - grafiki śmieci-stworów i bossów (PNG)
  assets/sprites/ui            - grafiki interfejsu (PNG)
  assets/sounds                - dźwięki/muzyka
  levels/                      - zarezerwowane na przyszłość (osobne pliki danych poziomów)
```

## Jak otworzyć i testować

1. Zainstaluj [Godot](https://godotengine.org/download) — dowolna aktualna wersja 4.x (wersja Standard, nie .NET).
2. Otwórz Godota → "Import" → wskaż folder `junk-vs-plants` (plik `project.godot`).
3. Naciśnij F5 (lub przycisk Play), żeby uruchomić grę w oknie na komputerze. Start to ekran wyboru konta, potem przewijana ścieżka poziomów.

## Testy przed każdą wersją

Przed zbudowaniem każdego nowego APK uruchom wszystkie testy automatyczne:

```
GODOT=<ścieżka do Godota 4.7.x> bash tests/run_all.sh
```

Skrypt sprawdza składnię wszystkich skryptów i scen oraz uruchamia testy rozgrywki: granicę trawy i żwirowej ścieżki (`PathEdgeCheck` — śmieć tuż przed ścieżką musi dostać obrazenia od każdej strzelającej rośliny, a śmieć na ścieżce nie), ślimaki, Różę i kupki, planszę, wydarzenia, miksowanie i wszystkie 12 miesięcy wyzwania sezonowego (ok. 15 min; `QUICK=1` pomija ten ostatni). Na końcu wypisuje listę `OK` / `FAIL`. Wersję wydaje się tylko wtedy, gdy wszystko jest `OK`. Wyniki bota w etapie 5 wyzwań (`WYGRANA` / `PORAZKA`) są informacją o trudności, a nie błędem testu.

## Jak zbudować APK na Androida

1. W Godot: **Editor → Manage Export Templates** → pobierz szablony eksportu dopasowane do wersji Godota, której używasz.
2. Zainstaluj Android SDK + Java JDK (Godot poprowadzi przez to w **Editor → Editor Settings → Export → Android**, gdzie wskazuje się ścieżki do `Android SDK` i `debug.keystore`; Godot potrafi wygenerować domyślny debug keystore jednym kliknięciem).
3. **Project → Export...** → dodaj preset "Android" → **Export Project** → zapisz plik `.apk`.
4. Przenieś `.apk` na telefon (kabel/USB, Google Drive, itp.) i zainstaluj (włącz "Instalacja z nieznanych źródeł" w ustawieniach Androida), albo użyj `adb install junk-vs-plants.apk` po podłączeniu telefonu kablem z włączonym trybem debugowania USB.

Od wersji 1.3.1 gotowe pliki `.apk` trafiają na Google Drive autora (folder `Junk vs Plants/wydania`), a w `releases/` jest tylko plik z linkiem: `releases/JvP_v<X.Y.Z>.md` i wiersz w `releases/README.md`. Wcześniejsze wersje testowe są w `releases/` jako pliki `.apk`. Od 2026-11-02 nazwa ma numer wersji w zwykłym formacie `GŁÓWNA.MNIEJSZA.POPRAWKA`: `JvP_v<X.Y.Z>.apk`, np. `JvP_v1.1.0.apk`. Starsze pliki zostają pod nazwami `JunkVsPlants-<data>-<commit>.apk`, a ostatni z nich (2026-11-02, `b469349`) to wersja 1.0.0.

- Same poprawki błędów: rośnie ostatnia liczba (1.1.0 → 1.1.1).
- Nowe funkcje (wydarzenia, ekrany, mechaniki): rośnie środkowa liczba, a ostatnia wraca do 0 (1.1.1 → 1.2.0).
- Pierwsza liczba rośnie tylko przy dużej zmianie, ustalonej z autorem gry.
- Przed eksportem ten sam numer trzeba wpisać w `export_presets.cfg` (`version/name`), a `version/code` zwiększyć o 1, żeby Android instalował nową wersję jako aktualizację.

### Podpis APK (ważne przy aktualizacji)

Android zainstaluje nową wersję jako aktualizację tylko wtedy, gdy APK jest podpisany **tym samym kluczem** co wersja na telefonie. Inaczej pokaże błąd „Aplikacja nie została zainstalowana”. Wtedy trzeba ją odinstalować, a to kasuje postęp gry zapisany na telefonie.

- `export_presets.cfg` nie wskazuje własnego klucza, więc Godot podpisuje APK kluczem debug z **komputera, na którym się eksportuje** (Editor Settings → Export → Android → Debug Keystore). Każdy komputer i każde środowisko Codexa ma inny taki klucz.
- Wersje 1.0.0–1.3.0 podpisał klucz debug autora. Odcisk SHA-256 certyfikatu:
  `C5:D8:56:F7:DA:FC:C1:B2:55:C1:67:DC:DA:30:C3:ED:FA:2A:19:0A:81:67:FD:4A:F4:42:06:CB:6D:E2:E1:5C`
- Przed wgraniem APK sprawdź odcisk: `keytool -printcert -jarfile JvP_vX.Y.Z.apk` (pole SHA256). Jeśli jest inny, **nie publikuj** pliku.
- Pliku klucza (`debug.keystore` ani innego) nigdy nie dodawaj do repozytorium, bo repozytorium jest publiczne.
- Kopia klucza autora dla Codexa jest w prywatnym folderze na Google Drive autora (`Junk vs Plants/klucz-podpisu`). Codex wskazuje ją Godotowi zmiennymi `GODOT_ANDROID_KEYSTORE_DEBUG_PATH`, `..._USER` i `..._PASSWORD` (szczegóły: `zadania/ZADANIE_12_REVIEW_I_APK_1.3.1.md`).

Starsze pliki `.apk` są śledzone przez Git, a `.gdignore` sprawia, że Godot pomija ten folder.

## Co dalej (kolejne kroki rozwoju)

- Dalsze dostrojenie ekonomii wody, kosztów roślin i trudności fal po testach rozgrywki
- Dźwięki (sadzenie, trafienie, zbieranie wody, wygrana/przegrana)
- Ekran główny/tytułowy przed ścieżką poziomów
- Wersja na iPhone'a oraz wydanie w Google Play i App Store: lista zadań i sposób testowania w `PLAN_PUBLIKACJI.md`

## Zapisane pomysły na później

- Burza mózgów: nowe roślinki oraz nowe typy przeciwników
