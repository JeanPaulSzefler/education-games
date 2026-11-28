# Plan wykonawczy — wersja 1.3.0 (notatki z 2026-11-28)

Źródło: `JvP_notatki_20261128_transkrypcja.md`. Wszystkie decyzje poniżej zostały ustalone z autorką w rozmowie z 2026-11-28 (pytania i ankieta), więc plan wykonuje się **bez dodatkowych pytań**. Gdzie notatki zostawiały drobny szczegół otwarty, przyjęta wartość jest zapisana wprost (oznaczone *[ustalone przy planowaniu]*).

Gałąź: `jvp-notatki-2026-10-30`. Na koniec: wersja 1.3.0, commit i **push**. APK `releases/JvP_v1.3.0.apk` dopiero po wykonaniu przez Codexa zadania z grafikami (Etap 11).

Zasady ogólne:
- Każdy nowy tekst w 7 językach (`scripts/i18n/*.gd`).
- Nowe rośliny dopisywane **na końcu** `PlantData.TYPES` (indeksy 14–25), bo indeksy są w zapisach gry.
- Nowe pola zapisu ładowane z wartościami domyślnymi (stare zapisy muszą działać).
- Grafiki: w kodzie rysowane ikony zastępcze (`UiIcons`), pliki od Codexa podmieniają je same, gdy się pojawią (wzorzec `_texture_icon`).
- Po każdym etapie: uruchomienie projektu w Godocie bez błędów parsera.

---

## Etap 1. Plansza walki (`main.gd`, `addon_modes.gd`)

### 1.1 Dziesiąta kolumna — strefa bezpieczna
- Kolumna o indeksie 9 (ostatnia) nie przyjmuje roślin, kupek, skarbów, klatek, kładek ani przesadzeń (Przesadzanie, Ruchome pasy, Zagadka, Rzeka, Drzewko, Uwolnij zwierzątka, Skarby — wszystkie losowania pól ograniczyć do kolumn 0–8). `JUNK_PILE_MIN_COL` i pokrewne zakresy kończą się na 8.
- Wygląd: inna nawierzchnia — żwirowa ścieżka zamiast trawy (zastępczo: rysowany żwir w kolorze piaskowym; plik od Codexa `ui/safe_path_tile.png`). Tapnięcie tam nic nie robi (bez komunikatu o błędzie, najwyżej krótki napis „Tu nie można sadzić”).
- Śmieć jest „nietykalny”, dopóki jego **lewa krawędź** jest w kolumnie 9. Dotyczy wszystkich sposobów zadawania obrażeń przez rośliny: pociski (także przebijające i lecące za celem — Róża nie wybiera takiego celu), salwa Aronii, wichura (Wichurowy/Liść Klonu wyzwalają się dopiero, gdy śmieć wejdzie do kolumny 0–8), wybuchy, ogień, mróz, nowe rośliny sezonowe. Pociski przelatują przez nietykalnego śmiecia bez trafienia.
- Kosiarki, pomoce i wydarzenia (piorun, gwiazdy) działają jak dotąd.
- Po zmianie przeliczyć balans (plansza jest efektywnie krótsza) — patrz Etap 9.

### 1.2 Fale nakładają się od 3. fali
- Fale 1–2 jak teraz (następna czeka na wyczyszczenie poprzedniej).
- Od fali 3: następna fala rusza po `WAVE_OVERLAP_TIME = 20 s` od startu poprzedniej, nawet jeśli poprzednia trwa *[20 s ustalone przy planowaniu; dostroić w Etapie 9]*. Jeżeli poprzednia zostanie wyczyszczona wcześniej — rusza od razu (jak teraz).
- Boss zawsze dopiero po wyczyszczeniu wszystkich fal.
- Dotyczy wszystkich walk na planszy (ścieżka, tryb nieskończony, wydarzenia, dodatki, wyzwania sezonowe, gra z drugim graczem). Wyjątki: Zagadka (jedna fala), Boss za bossem (bez fal), wyzwanie „Majówka” (własna zasada, patrz 5.3).

### 1.3 Pasek postępu fal zamiast napisu „FALA X/X”
- U góry planszy pasek (jak w znanych grach tego typu, własny wygląd): wypełnia się od prawej do lewej, w miarę jak fale wychodzą; na pasku znaczniki-flagi każdej fali, a na końcu ikona bossa (tylko gdy poziom ma bossa). Mała główka śmieciostwora przesuwa się po pasku.
- `wave_label` zostaje tylko na podpowiedzi (wybrana roślina, tryb usuwania, tryb nawozu). Tryb nieskończony: zamiast paska licznik „Fala N” (bez końca nie da się pokazać postępu).
- Grafiki: flaga i ikona bossa rysowane zastępczo; Codex: `ui/wave_flag.png`, `ui/wave_boss.png`, `ui/wave_head.png`.

### 1.4 Bitny Brokuł atakuje sam
- Brokuł uderza, gdy przednia (lewa) krawędź śmiecia w jego rzędzie przekroczy połowę pola tuż przed nim (`x_śmiecia <= środek_brokuła + 1,0 * CELL`), także gdy śmieć jeszcze go nie gryzie. Uderzenie co `counter_interval = 1,0 s` *[ustalone przy planowaniu]*, obrażenia `counter_dmg` z ulepszeniami i nawozem jak dotąd. Nie atakuje w kolumnie 9 (1.1).
- Zaktualizować opis Brokuła w 7 językach.

### 1.5 Kolory pocisków
- Każdy strzelający ma pocisk w kolorze rośliny z zieloną obwódką/listkiem: Kukurydza — żółty, Róża — różowy, Aronia — fioletowy, Pokrzywa — zielony (bez zmian), nowe: Przebiśnieg — biało-błękitny, Konwalia — biało-zielony, Kasztanowiec — brązowy, Chryzantema — pomarańczowy, Gwiazda Betlejemska — złoty.
- Pole `"projectile_color"` w `PlantData.TYPES`, rysowanie w `main.gd` (kółko w kolorze + mały zielony listek/obwódka).

### 1.6 Łopata zamiast „X”
- Przycisk usuwania roślin na planszy pokazuje łopatę (`UiIcons.shovel()`; zastępczo rysowana; Codex `ui/shovel.png`). Kursor/podpowiedź trybu usuwania z ikoną łopaty.

### 1.7 Kradzież: śmieć musi wynieść łup poza planszę
- Dotyczy: Skarby w ziemi (skarb), Uwolnij zwierzątka (klatka), nowy dodatek Ogrodowa poczta (paczka) i każdy przyszły tryb z przedmiotem do kradzieży. (Drzewko nie — zjedzone drzewko to przegrana, jak było.)
- Gdy śmieć dojdzie do przedmiotu: podnosi go (przedmiot rysowany nad śmieciem), zawraca i idzie w prawo z normalną prędkością. Rośliny mogą go dalej ranić (w kolumnie 9 jest nietykalny).
- Pokonany po drodze → **gracz dostaje skarb od razu** (klatka: zwierzątko zostaje uwolnione i pomaga, paczka: nagroda trafia do gracza).
- Wyniesiony poza planszę → przedmiot przepada, a śmieć po 2 s wchodzi z powrotem z prawej tym samym rzędem i idzie na rośliny jak zwykły wróg (z życiem, które mu zostało).

---

## Etap 2. Losowe talie (Jedna roślinka, Narzucona talia)
- W losowanej talii zawsze jest co najmniej jedna roślina **zadająca obrażenia** (role: shooter, volley, aimed, melee, bomb, burn, gust z `gust_dmg > 0`, nowe sezonowe zadające obrażenia). Losowanie preferuje strzelające (waga 3:1) *[ustalone przy planowaniu]*.
- Rośliny niezadające obrażeń (wall, freeze, Liść Klonu, Lawenda, Serduszka, Kwiat Paproci, Rzeżucha) mogą się pojawić tylko jako dodatkowa, nie jako jedyna „bijąca”.
- Jeśli jedynymi bijącymi w talii są jednorazowe — dostają odnawianie **1 s** w tej grze.
- Rośliny sezonowe biorą udział w losowaniu tylko w swoim miesiącu.

---

## Etap 3. Ekrany i przyciski

### 3.1 Animacja przycisków (styl Duolingo)
- Wspólny pomocnik w `ui_icons.gd`: przycisk wypukły — ciemniejszy „spód” (dolna krawędź 6 px w przyciemnionym kolorze przycisku), po naciśnięciu zawartość zjeżdża o 4 px w dół i spód znika, po puszczeniu krótkie sprężyste odbicie (tween ~0,12 s).
- Podpiąć we wszystkich miejscach tworzenia przycisków (`_popup_button`, `_feature_button`, `_button` w garden, przyciski mini-gier, wyboru roślin, profili, rotacji). Przyciski-kafelki roślin w pasku walki: tylko lekkie wciśnięcie (bez zmiany wysokości), żeby nie przeszkadzać w grze.

### 3.2 „Zmień konto” → „Wyloguj się”
- Klucz `switch_account` we wszystkich 7 językach („Wyloguj się”, „Log out”, „Cerrar sesión”, „Se déconnecter”, „Abmelden”, „Sair”, „Вийти”). Działanie bez zmian (powrót do wyboru konta).

### 3.3 Wybór roślin: wyraźne zaznaczenie
- Zamiast zielonej kropki: gruba zielona ramka (6 px, zaokrąglona) wokół kafelka i lekko żółte podświetlenie tła. Kafelki niewybrane bez ramki.

### 3.4 Symbol waluty przy każdym zakupie
- Przejrzeć wszystkie przyciski z ceną (sklep, ulepszenia, pomoce w wydarzeniach/dodatkach przed etapem, wymiany na Taśmie z podglądem, prezenty, wynajem miejsca, przyspieszenie ogrodu, losowanie w Jednej roślince, pszczółka, nowe pakiety) i dodać ikonę roślimonety albo rubinu obok liczby. Jedna funkcja `UiIcons.price_button(cost, currency)`.

---

## Etap 4. Sklep
- **Pomoce**: w sklepie tylko pomoc bieżącego wydarzenia (i bieżącego dodatku, jeśli ma pomoc). Usunąć listę wszystkich wydarzeń i napis „gdy wydarzenie trwa”. Przy miksowaniu: pomoce obu zmiksowanych wydarzeń.
- **Roślimonety za rubiny** obok ofert rubinów: trzy karty — 1 rubin = 50, 5 rubinów = 300, 10 rubinów = 650 roślimonet.
- **Wygląd ofert**: kolorowe karty zamiast szarych wierszy — każda karta ma własny kolor tła (gradient), dużą ikonę (rubin, stos monet, worek monet, nawóz, klepsydra ogrodu, ikona wydarzenia), nagłówek, wstążkę „Najlepsza oferta” na pakiecie 10 rubinów, przycisk z ceną i symbolem waluty (3.4), animowane przyciski (3.1). Sekcje: „Rubiny”, „Roślimonety”, „Ulepszenia”, „Pomoc w wydarzeniu”. Siatka kart przewijana w pionie.

---

## Etap 5. Wyzwanie sezonowe (nowe)

### 5.1 Zasady
- Miesiąc **kalendarzowy** (data w telefonie). W każdym miesiącu jedno wyzwanie; po grudniu znów styczeń.
- Wyzwanie = 5 etapów walki z zasadą miesiąca. Etapy 1–4 trudne, etap 5 najtrudniejszy. Trudność (poziom ścieżki jako baza): 15, 22, 30, 38, 46 *[ustalone przy planowaniu; każdy etap musi być przechodzony — weryfikacja w Etapie 9]*. Etapy otwierają się po kolei.
- Etapy 1–4 przy pierwszym przejściu: **czasem** mała nagroda — 50% szans, losowo: 1 sadzonka / 1 ruch do Roślinnych trójek / 20 roślimonet *[ustalone przy planowaniu]*. Etap 5: roślinka miesiąca.
- Roślinka dostępna do końca miesiąca kalendarzowego (talia, tryb nieskończony, wydarzenia, gra z drugim graczem). Potem znika z talii (zapisane talie ją pomijają) i wraca dopiero, gdy gracz znów przejdzie wyzwanie za rok. **Ulepszenia zostają** (zapisane na stałe).
- Gdy roślinka jest odblokowana: można ją ulepszać w zwykły sposób i pojawia się na planszy Roślinnych trójek; gdy niedostępna — nie pojawia się na trójkach (istniejące pola z nią podmienić na losowe dostępne).
- Postęp etapów kasuje się na początku miesiąca.
- Wejście: nowy przycisk na ścieżce (obok Wydarzenia/Dodatków) z ikoną miesiąca i licznikiem dni do końca. Dostępny od poziomu 10 ścieżki *[ustalone przy planowaniu, żeby nowi gracze mieli talię]*.
- Zapis: `seasonal_month` (rok*12+miesiąc), `seasonal_stages`, `seasonal_unlocked` (indeks rośliny + rok-miesiąc).

### 5.2 Roślinki (PlantData, indeksy 14–25; pole `"season_month": 1..12`, bez `unlock_level`)
| Mies. | Roślinka | Koszt | Rola i działanie |
|---|---|---|---|
| 1 | Przebiśnieg | 70 | Strzela śnieżkami w swoim rzędzie; trafienie spowalnia o 40% na 2 s |
| 2 | Serduszka | 60 | Nie strzela; co 10 s leczy rośliny 3x3 o 40 HP |
| 3 | Krokus | 25 | Daje krople jak Kaktus; przez pierwsze 30 s po posadzeniu 2x częściej |
| 4 | Rzeżucha | 10 | Mała ściana 150 HP, odnawianie 3 s |
| 5 | Konwalia | 70 | Truje: trafiony traci dodatkowo 10 HP/s przez 4 s (bez kumulacji) |
| 6 | Kwiat Paproci | 100 | Nie strzela; co 20 s losowy czar: +50 kropli / zamrożenie swojego rzędu 3 s / odnowienie wszystkich roślin w pasku |
| 7 | Lawenda | 50 | Nie strzela; śmieci na polach 3x3 wokół niej idą o 50% wolniej |
| 8 | Jeżyna | 40 | Kolczasta, nie blokuje; śmieci na jej polu tracą 15 HP/s; nie da się jej zjeść |
| 9 | Kasztanowiec | 80 | Rzuca kasztanem łukiem w pierwszego śmiecia w rzędzie; rani śmieci na polu celu i polu za nim |
| 10 | Dyniowa Latarnia | 50 | Jednorazowa; gdy śmieć do niej dojdzie, śmieci 3x3 zawracają i uciekają w prawo przez 3 s |
| 11 | Chryzantema | 80 | Pociski rozpryskują się: ranią też śmieci na polu tuż za celem |
| 12 | Gwiazda Betlejemska | 100 | Strzela naraz w swoim rzędzie i w rzędach wyżej i niżej |

Pozostałe statystyki (HP, odnawianie, obrażenia, interwał) dobrać w skali istniejących roślin; ulepszenia z `UPGRADE_EFFECTS` (nowe role dostają własne wpisy). Nowe role w `main.gd`: `slow_shot`, `healer`, `poison`, `spell`, `aura_slow`, `thorns`, `lob`, `scare`, `splash`, `tri_shot` (Krokus = `generator` z polem `boost_time`, Rzeżucha = `wall`).

### 5.3 Zasady miesięcy (klucze w nowym `scripts/seasonal_data.gd`)
| Mies. | Nazwa | Zasada |
|---|---|---|
| 1 | Śnieżyca | Co 25 s śnieg zasypuje 3 losowe pola (kolumny 0–8) na 10 s: nie da się sadzić, rośliny tam nie strzelają/nie działają |
| 2 | Śmieci w parach | Śmieci chodzą parami w jednym rzędzie; gdy jeden zginie, drugi idzie 2x szybciej |
| 3 | Roztopy | Co 20 s kałuża na losowym polu na 15 s: roślina strzela 2x wolniej, śmieć idzie 2x wolniej |
| 4 | Dzień Ziemi | Kupki śmieci na start; każda niezniszczona do końca fali wypuszcza nowego śmiecia |
| 5 | Majówka | Duże grupy z dłuższymi przerwami; od 2. fali zawsze po 2 fale naraz |
| 6 | Najkrótsza noc | Ciemno jak w Nocnym ogrodzie; świetliki co chwilę (co ~6 s, na 4 s) oświetlają losowy rząd |
| 7 | Upał | Kaktusy (i Megakaktus, Krokus) dają krople 2x wolniej; co 15 s spada kropla z nieba |
| 8 | Spadające gwiazdy | Co 10–15 s spada gwiazda: tapnięta = 30 kropli, nietapnięta po 5 s = kupka śmieci |
| 9 | Pierwszy dzwonek | Śmieci przychodzą „klasami”: co 30 s grupa naraz we wszystkich rzędach |
| 10 | Halloween | Śmieci w przebraniach: wyglądają jak inny rodzaj (inne HP niż wygląd); przebranie spada po pierwszym trafieniu |
| 11 | Andrzejkowe wróżby | 5 s przed każdą falą losuje się i pokazuje wróżbę: rząd z 2x śmieciami / krople x2 / darmowy nawóz / śmieci szybsze o 30% |
| 12 | Śnieżki | Część śmieci (25%) z odległości 3 pól rzuca śnieżkami co 5 s: trafiona roślina nie działa 3 s |

Pomoc za roślimonety przed etapem — jedna na miesiąc (40 roślimonet) *[ustalone przy planowaniu]*: 1 parasol na śnieg (pola nie zasypywane przez 30 s), 2 „Serce” (pierwsza para nie przyspiesza), 3 piasek (2 kałuże mniej), 4 Pnącza na start, 5 +100 kropli na start, 6 latarnia w wybranym rzędzie, 7 konewka (Kaktusy normalnie przez 40 s), 8 magnes gwiazd (gwiazdy zostają 10 s), 9 dzwonek (pierwsza klasa 15 s później), 10 latarka (pokazuje prawdziwy rodzaj), 11 dobra wróżba na start, 12 rękawice (pierwsze 3 śnieżki chybiają).

---

## Etap 6. Podział: Wydarzenia = walka, Dodatki = mini-gry; miksowanie

### 6.0 Podział (decyzja z 2026-11-28)
- **Wydarzenia** (przycisk „Wydarzenie”, **5 dni** — `EventData.DURATION_DAYS = 5`, `EventData.ROTATION`): wszystkie tryby walki na planszy. Dochodzą do nich tryby walki dotąd będące dodatkami: Pory roku, Ruchome pasy ziemi, Burza, Rzeka przez ogród, Ochrona drzewka, Skarby w ziemi, Pszczeli rój, Zagadka obronna, Jedna roślinka, Zbieracz nasion, Przesadzanie roślin, Uwolnij zwierzątka, Niewidzialne śmieci, Olbrzym (`giant`), oraz 4 nowe tryby walki z ankiety (7.2). Razem z 15 obecnymi i 3 nowymi (7.1): **36 wydarzeń**.
- **Dodatki** (przycisk „Dodatki”, **7 dni** — `AddonData.DURATION_DAYS = 7`, `AddonData.ADDONS`): tylko mini-gry i wydarzenia meta — Pamięć ogrodnika, Łapanie kropli, Ogrodowe bingo, Labirynt pszczółki, Album naklejek, Budowanie ścieżki (osobna plansza 12x7, zostaje jako mini-gra), Pojedynek ze znajomym, oraz 16 nowych mini-gier (7.4). Razem **23 dodatki**.
- Gry edukacyjne — bez zmian, osobna rotacja (7.3).
- Technicznie: przeniesione tryby dostają w `EventData` wpisy z tymi samymi kluczami zasad, co w `AddonData` (`seasons`, `storm`, `tree`…); `addon_modes.gd` obsługuje je dalej, tylko uruchamia się na podstawie zasad wydarzenia (`play_kind == "weekly"`). Nazwy/opisy/pomoce przenieść do kluczy `event_<id>*` (7 języków).
- Nagrody przeniesionych trybów — jak wydarzeń: 2/2/3/3/4 sadzonki, ruch na etapach 3 i 5, powtórka 1 sadzonka; `final_rubies` zostaje (Ochrona drzewka: 2). Pomoce za roślimonety bez zmian.
- Kolejność nowych wpisów w `EventData.ROTATION` (dopisywane za obecnymi 15, żeby nie zepsuć zapisów): przeplatane — nowe wydarzenie, przeniesiony tryb, nowy tryb walki… (dokładna lista w `event_data.gd` z komentarzem).
- **Migracja zapisów**: jeśli bieżący dodatek gracza to tryb przeniesiony do wydarzeń — dodatek przechodzi od razu do następnej mini-gry w nowej rotacji (indeks wyliczany po `id`). Postęp etapów przeniesionego trybu przepada (jak przy zwykłej zmianie dodatku). `event_index` bez zmian.

### 6.1 Miksowanie wydarzeń — kiedy
- **Podczas pierwszego przejścia rotacji**: co 6. okres (5 dni) zamiast kolejnego wydarzenia jest okres miksowania (po 6 zwykłych wydarzeniach — 1 miksowanie, potem rotacja idzie dalej od miejsca, w którym stanęła). Można miksować **tylko wydarzenia, które gracz już miał** (indeksy < bieżący).
- **Po przejściu wszystkich 36**: cykl 3 okresy miksowania (ze wszystkich wydarzeń) + 1 okres zwykłego wydarzenia (najdawniej granego), i od nowa.
- Gdy gracz zagra wszystkie zgodne pary — w okresie miksowania może wybrać dowolną parę albo pojedyncze wydarzenie bez miksowania.

### 6.2 Wybór pary
- Na początku okresu miksowania gracz widzi ekran „Miksowanie”: siatka kart dostępnych wydarzeń; wybiera 2 i zatwierdza. Po wyborze pierwszej karty niezgodne z nią (6.3) szarzeją z napisem „nie łączy się”. Pary już zagrane mają znaczek ✓ (wybieralne dopiero, gdy wszystkie zgodne pary z dostępnej puli były grane; wtedy też można wybrać pojedyncze wydarzenie).
- Wybór obowiązuje do końca okresu (5 dni). Zamknięcie ekranu bez wyboru = wybór przy następnym wejściu.
- Nagrody: sadzonki 2/2/3/3/4 + ruchy na etapach 3 i 5; `final_rubies` — suma z obu, najwyżej 3.
- Pomoc: można kupić pomoc każdego z dwóch składników (każdą osobno); w sklepie widać tylko te dwie.
- Zapis: `mix_history` (zagrane pary), `mix_choice`, licznik okresów do miksowania (co 6.) i cyklu 3+1.

### 6.3 Spójne wersje (reguły łączenia) — `scripts/mix_rules.gd`
Łączenie dwóch słowników zasad:
- `planting`: jeśli którykolwiek to `belt` → `belt`. Zagadka obronna nie miksuje się wcale.
- Mnożniki (`enemy_hp`, `enemy_speed`, `enemy_count`): mnożone, z limitem hp ≤ 3,0, speed ≤ 2,0, count ≤ 2,0; po łączeniu trudność etapów obniżona o jeden stopień (etap N używa poziomu etapu N-1 wg `STAGES`; etap 1 — poziom 1), żeby miks był przechodzony.
- Pozostałe flagi — suma (oba tryby naraz).
- **Niezgodne pary** (wykluczają się całkowicie):
  - Taśma roślin / Taśma z podglądem ↔ Narzucona talia, Jedna roślinka, Krople z nieba, Znikające krople, Zbieracz nasion; Taśma roślin ↔ Taśma z podglądem;
  - Nocny ogród ↔ Mgła, Niewidzialne śmieci (zasłony widoku); Mgła ↔ Niewidzialne śmieci;
  - Boss za bossem ↔ Wielkie sprzątanie, Żadnych strat, Wąskie gardło, Kupka za kupką, Łowy na roślimonety, Sztafeta, Pszczeli rój (brak zwykłych fal);
  - Wyścig ↔ Wielkie sprzątanie, Łowy na roślimonety, Ochrona drzewka (różne warunki wygranej);
  - Ochrona drzewka ↔ Rzeka przez ogród, Sztafeta, Wąskie gardło; Uwolnij zwierzątka ↔ Sztafeta;
  - Narzucona talia ↔ Jedna roślinka; Jedna roślinka ↔ Zbieracz nasion, Sztafeta;
  - Ruchome pasy ↔ Przesadzanie roślin, Lustrzany ogród; Przesadzanie roślin ↔ Lustrzany ogród;
  - Burza ↔ Cień drzew, Pory roku (zmiany pogody); Pory roku ↔ Cień drzew;
  - Niewidzialne śmieci ↔ Atak z dwóch stron; Skarby w ziemi ↔ Ogrodowa poczta (dwa systemy łupów).
- Test przy implementacji (skrypt w `res://tests/`): dla **każdej** zgodnej pary buduje zasady i uruchamia planszę na kilka sekund gry bez błędu — to są „spójne wersje każdej opcji” z notatki. Balans par — Etap 9.
- Opis miksu na karcie: oba opisy pod sobą + obie ikony.

### 6.4 Dodatki po przejściu rotacji
- Pierwsze przejście: 23 dodatki po kolei, po 7 dni.
- Potem na zmianę: **co drugi dodatek gracz wybiera sam** (ekran wyboru z kartami wszystkich dodatków; wybór obowiązuje 7 dni), a pozostałe są **losowane** (bez powtórzenia ostatnich 3).
- Zapis: licznik okresów po rotacji i `addon_choice`.

### 6.5 Kod testowy: zachowanie postępów także w dodatkach i grach edukacyjnych
- Dziś przy zmianie kodem testowym tylko wydarzenia pytają „Zapisać postępy / Nie zapisywać” (`switch_event` + `event_saved_progress`), a dodatki i gry edukacyjne **zawsze tracą postępy** (`switch_rotation` woła `_reset_rotation_progress`).
- Zmiana: przy przełączaniu dodatku i gry edukacyjnej kodem testowym pokazuje się to samo okno co przy wydarzeniach („Zapisać postępy z <nazwa>?” — „Nie zapisuj” / „Zapisz”).
  - „Zapisz”: postęp bieżącego wpisu (`stages`, `stars`, `replays`, `data` — plansza Pamięci, karta bingo, album, licznik nagradzanych gier dnia itd.) trafia do `rotation_saved_progress[kind][id]`; po powrocie do tego wpisu kodem testowym jest przywracany i usuwany z przechowalni.
  - „Nie zapisuj”: postęp przepada (jak dziś), a stary zapis tego wpisu w przechowalni też jest usuwany.
- To samo dotyczy wyzwania sezonowego, jeśli kod testowy pozwala zmienić miesiąc *[ustalone przy planowaniu: kod testowy dostaje też wybór miesiąca wyzwania, żeby dało się przetestować wszystkie 12]*, oraz okresu miksowania.
- Czas nowego wpisu po zmianie kodem: pełny okres danego rodzaju (wydarzenie 5 dni, dodatek 7 dni, gra edukacyjna jak dotąd) — poprawić komentarz „z pełnymi 5 dniami”.
- Nowe pole zapisu ładowane z wartością domyślną `{}`; teksty okna już istnieją (`keep_progress_question`, `save`, `dont_save`), trzeba tylko podać nazwę dodatku/gry.

---

## Etap 7. Nowe treści (zatwierdzone w ankietach)

### 7.1 Nowe wydarzenia
| id | Nazwa | Sadzenie | Zasada | Pomoc |
|---|---|---|---|---|
| `vanishing_drops` | Znikające krople | standardowe | Krople z Kaktusów znikają po 4 s, każda warta 30 zamiast 20 | 30: krople zostają 8 s |
| `pile_after_pile` | Kupka za kupką | standardowe | Każdy pokonany śmieć zostawia kupkę na swoim polu (blokuje sadzenie; 3 kupki w rzędzie spowalniają pociski o 30%); Pnącza zawsze w talii (poza limitem), odnawianie 2x szybsze | 40: 2 Pnącza gotowe na start |
| `mirror` | Lustrzany ogród | standardowe | Roślina w rzędzie 1 pojawia się też w 5 (2↔4; rząd 3 bez lustra), za 1,5x kropli; jeśli pole lustrzane zajęte — tylko jedna roślina, cena zwykła | 30: pierwsze 3 rośliny w zwykłej cenie |

### 7.2 Nowe tryby walki (teraz jako wydarzenia, nie dodatki)
| id | Nazwa | Zasada | Pomoc |
|---|---|---|---|
| `two_sides` | Atak z dwóch stron | Z lewej (od domu) wpełzają ślimaki (60 HP, prędkość 40%), jedzą rośliny od tyłu; pociski lecą tylko w prawo, więc ślimaki bije Brokuł, Aronia (w tym trybie strzela w obie strony w swoim zasięgu), Róża, jednorazowe | 30: kosiarki zabierają też ślimaki |
| `post` | Ogrodowa poczta | Co 30 s gołąb zrzuca paczkę na losowe pole (kol. 0–8); tap = nagroda (50 kropli / nawóz / darmowa roślina z talii); śmieć ją kradnie zgodnie z 1.7 | 30: gołąb co 20 s |
| `shade` | Cień drzew | Cień szerokości 3 kolumn przesuwa się powoli tam i z powrotem; rośliny w cieniu strzelają i dają krople 2x wolniej | 30: cień staje na 20 s (raz) |
| `relay` | Sztafeta | Etap = 3 krótkie poziomy pod rząd; rośliny i krople zostają; kosiarki się nie odnawiają | 40: +100 kropli przed 2. i 3. poziomem |

### 7.3 Gry edukacyjne (dopisać do `AddonData.EDU`, nowe sceny)
| id | Nazwa | Zasada | Nagroda |
|---|---|---|---|
| `decompose` | Jak długo się rozkłada? | Raz dziennie 5 rund: ułóż 4–5 śmieci od najszybciej do najwolniej rozkładającego się; potem pokazują się prawdziwe czasy | 15 roślimonet za każdą rundę w pełni dobrze |
| `garden_math` | Ogrodowe liczenie | 60 s zadań z kroplami (dodawanie/odejmowanie do 100, kontekst roślin i cen), coraz trudniejsze | progi jak w Sortowni: 10/20/30 dobrych = 1/2/3 sadzonki |
| `when_grows` | Kiedy to rośnie? | Raz dziennie 8 kart: przeciągnij owoc/warzywo/kwiat do pory roku zbioru albo kwitnienia | 10 roślimonet za dobrą odpowiedź |
| `save_energy` | Oszczędzaj wodę i prąd | 60 s: dwa obrazki, tapnij ten oszczędzający; coraz szybciej | progi 10/20/30 = 1/2/3 sadzonki |

Dane merytoryczne (czasy rozkładu, pory roku, pary zachowań) — sprawdzone, ostrożne zakresy („ok.”, „ponad”), w 7 językach.


### 7.4 Nowe dodatki — mini-gry (każda w osobnej scenie, dopisać do `AddonData.ADDONS`)
| id | Nazwa | Zasada | Wynik / nagroda |
|---|---|---|---|
| `whack` | Wyskakujące śmieci | 9 dziurek w grządce; wyskakują śmieciostwory — tap, zanim się schowają; pszczółka/dżdżownica — nie tapać (−punkty). 60 s, coraz szybciej | punkty; progi 15/30/50 |
| `vine_snake` | Rosnące pnącze | Pnącze sterowane przesunięciem palca (4 kierunki), rośnie po siatce, zbiera krople (+1 długości), nie może wpaść na siebie ani kamienie; z czasem szybsze | długość; progi 8/15/25 |
| `singing_flowers` | Śpiewające kwiaty | 4 kwiaty (od długości 8: 6 kwiatów) zapalają się i grają dźwięk; gracz powtarza sekwencję, co rundę +1 | najdłuższa sekwencja; progi 5/8/12 |
| `differences` | Znajdź różnice | 5 plansz-etapów: dwa obrazki ogrodu, 5 różnic w 60 s. Obrazki składane w kodzie z elementów (rośliny, śmieci, płot, chmury); druga wersja różni się 5 losowymi elementami | 1–3 gwiazdki za czas |
| `bee_flight` | Lot pszczółki | Pszczółka sama leci w prawo, tap = poderwanie w górę, inaczej opada; omija gałęzie i pajęczyny, zbiera nektar; coraz szybciej | punkty; progi 10/25/45 |
| `bed_blocks` | Grządkowe klocki | Plansza 8x8, po 3 klocki-grządki do przeciągnięcia; pełny rząd/kolumna = zbiór (znika, punkty); koniec, gdy nic się nie mieści | punkty; progi 300/800/1500 |
| `pot_tower` | Wieża z doniczek | Doniczka jeździ nad wieżą, tap ją upuszcza; wystająca część odpada, wieża się zwęża; idealne trafienie = roślinka w doniczce i bonus (szerokość wraca o trochę) | wysokość; progi 10/20/35 |
| `seed_throw` | Rzut nasionkiem | Przeciągnij i puść jak procą; nasionko leci łukiem do doniczek w różnych odległościach (dalsze = więcej punktów); czasem wiatr (strzałka). 10 rzutów | punkty; progi 15/30/45 |
| `seed_to_tree` | Od nasionka do drzewa | Plansza 4x4, przesunięcie palcem przesuwa wszystko; dwa takie same łączą się: nasionko → kiełek → sadzonka → kwiat → krzak → drzewo → złote drzewo | najwyższy etap; progi: kwiat/krzak/drzewo |
| `pipes` | Przeprowadź wodę | Tap obraca kawałki rur; woda ma dopłynąć z beczki do wszystkich roślin. 5 plansz-etapów od łatwych do trudnych | 1–3 gwiazdki za liczbę ruchów |
| `frog_jump` | Żabka na liściach | Liście lilii płyną w poprzek stawu, tap = skok do przodu, trzeba trafić na liść; muchy = +punkty | odległość; progi 15/35/60 |
| `veggie_sudoku` | Warzywne sudoku | 4x4 (etapy 1–3), 6x6 (etapy 4–5) z obrazkami warzyw; każde warzywo raz w rzędzie, kolumnie i kwadracie. Plansze generowane z jednoznacznym rozwiązaniem | 1–3 gwiazdki za czas |
| `four_row` | Cztery w rzędzie | Gracz (kwiatki) kontra komputer (śmieci), plansza 7x6, żetony wrzucane do kolumn; 4 w linii wygrywa. 3 poziomy komputera (losowy z blokowaniem / 2 ruchy w przód / 4 ruchy w przód) | wygrana na poziomie 1/2/3 = 1/2/3 sadzonki |
| `connect_flowers` | Połącz kwiaty | Pary takich samych kwiatków; rysuj ścieżki łączące pary bez krzyżowania, zapełniając całą planszę. 5 plansz-etapów (5x5 → 8x8), gotowe plansze w danych | 1–3 gwiazdki za czas |
| `wheelbarrow` | Taczka w biegu | Taczka sama jedzie; tap = podskok nad kamieniem/kałużą, przesunięcie w dół = schylenie pod gałęzią; zbiera warzywa; coraz szybciej; 3 uderzenia = koniec | punkty; progi 20/50/90 |
| `garden_rhythm` | Ogrodowy rytm | Krople spadają w rytm melodii w 4 kolumnach na kwiaty; tap w chwili trafienia (idealnie/dobrze/pudło). 3 melodie (proste, własne, generowane w kodzie dźwiękiem syntezy), rosnące tempo | punkty; progi 50%/70%/90% maks. |

Wszystkie progi to wartości startowe — dostroić tak, żeby próg 1 osiągał prawie każdy, próg 3 tylko dobra gra (Etap 9). Kolejność w rotacji dodatków: nowe mini-gry przeplatane z dotychczasowymi.

### 7.5 Nagrody za progi i gwiazdki — liczy się bieżąca gra
- Dotyczy wszystkich mini-gier z progami lub gwiazdkami: Łapanie kropli, Sortownia, Labirynt pszczółki, Ogrodowe liczenie, Oszczędzaj wodę i prąd oraz wszystkie nowe mini-gry z 7.4 (Cztery w rzędzie: nagroda według poziomu komputera, na którym gracz wygrał w tej grze).
- Nie ma już progów „raz na dodatek” ani rekordu: **każda z pierwszych 3 gier dnia** w danej mini-grze daje nagrodę według najwyższego progu osiągniętego **w tej grze** (próg 1/2/3 = 1/2/3 sadzonki; gwiazdki: 1/2/3 gwiazdki = 1/2/3 sadzonki). Kolejne gry tego dnia: +5 roślimonet.
- Dzięki temu opłaca się od razu grać najlepiej (nie trzeba „stopniować” wyników). Na ekranie dodatku: „Nagradzane gry dziś: 2/3”.
- `claim_score_thresholds` przepisać na `claim_game_reward(kind, thresholds, score)` z licznikiem dziennym w `rotation_data`; rekord (`best`) zostaje tylko do wyświetlania.
- Labirynt: dodatkowy ruch za pierwsze przejście ostatniego labiryntu zostaje bez zmian.

---

## Etap 8. Ogród, sortowanie, zagadka

### 8.1 Ogród
- **Sadzonki zielone** w odcieniu Pokrzywy: przemalować `assets/sprites/ui/sapling*.png` (przesunięcie barwy z fioletu na zieleń, skrypt jednorazowy), sprawdzić też wszystkie miejsca, gdzie sadzonka jest rysowana (ogród, nagrody, sklep, wspólny ogród).
- **Przycisk „Przywołaj pszczółkę 3 [rubin]”**: pszczółka przylatuje od razu (przyspieszenie 3 h jak zwykle, licznik powrotu ustawia się od nowa po użyciu). Nieaktywny, gdy pszczółka już jest albo gracz ma < 3 rubiny. Stała `BEE_SUMMON_RUBIES = 3`.

### 8.2 Sortowanie śmieci (gra edukacyjna walki `sorting`)
- Usunąć kropki przy roślinach, które nie mają pojemnika (Kaktus, Megakaktus, Krokus i inne niestrzelające).
- Kropki przy strzelających roślinach zamienić na zabarwione pole ziemi pod rośliną (kolor pojemnika, półprzezroczysty), a przy śmieciostworach — na kolorowy cień/plamę pod nimi.

### 8.3 Zagadka obronna (przeprojektowanie)
- Wszystkie 5 plansz od nowa: dużo więcej kropel (wystarczy, żeby obsadzić wszystkie 5 rzędów, ale tylko przy rozsądnym planie — kupienie samej Kukurydzy wszędzie **nie** wystarcza), fale we wszystkich rzędach, w talii 3–5 różnych roślin o różnych cenach (tanie jednorazowe, Aronia, Pokrzywa, Liść Bananowca...).
- Przed startem po prawej widać, które śmieci przyjdą którym rzędem (podgląd fali) — gracz planuje, a nie zgaduje.
- Każda plansza sprawdzona ręcznie/obliczeniem: istnieje rozwiązanie, a „wszędzie Kukurydza” przegrywa. Podpowiedź (pomoc) wskazuje pole z tego rozwiązania.

---

## Etap 9. Balans (po wszystkich zmianach mechaniki)
- Narzędzie: skrypt symulacji bez grafiki (headless Godot, `--script`) liczący przebieg etapu przy rozsądnej talii (np. Kaktusy + najlepsze dostępne strzelające) — sprawdza czas, przejście i czy potrzebny był nawóz/pomoc.
- **Wyścig**: dla wszystkich 5 etapów sprawdzić, czy limit czasu wystarcza przy dobrej grze z zapasem ≥ 15 s (z uwzględnieniem 10. kolumny i nakładania fal); w razie potrzeby zwiększyć `RACE_SPARE_TIME`/`RACE_BOSS_TIME` lub progi gwiazdek.
- **Mini-gry**: dostroić progi z 7.4 (próg 1 — prawie każdy, próg 3 — tylko dobra gra) i sprawdzić, że każda plansza etapowa (Różnice, Rury, Sudoku, Połącz kwiaty) ma rozwiązanie.
- **Za łatwe**: przejrzeć wszystkie wydarzenia (także przeniesione z dodatków). Cel: ostatni etap nie do przejścia bez użycia głównej mechaniki trybu (w Szalonym nawozie — bez nawozu). Szalony nawóz: start od `enemy_hp 2,2`, `enemy_count 1,4` i dostroić symulacją.
- **Za trudne**: każdy etap wyzwań sezonowych i każdy zgodny miks — przechodzony (symulacja dla wszystkich par; jeśli któraś para nieprzechodzona — obniżyć mnożniki w tej parze lub oznaczyć jako niezgodną).
- Ścieżka 60 poziomów: szybki przegląd po 10. kolumnie i nakładaniu fal; jeśli poziomy 1–10 robią się trudniejsze, dla nich wydłużyć przerwy między falami.

---

## Etap 10. Grafiki dla Codexa
- Nowy plik `zadania/ZADANIE_10_GRAFIKI_9.md` + `GRAFIKI_PROMPTY_9.md` (wzór: zadanie 09 i GRAFIKI_PROMPTY_8), wpis w tabeli `zadania/README.md` ze statusem NIEZREALIZOWANE.
- Lista: 12 roślinek sezonowych (`plants/<id>.png`), łopata, żwirowa ścieżka 10. kolumny, flaga/boss/główka paska fal, ikona wyzwania sezonowego + 12 małych ikon miesięcy, ikona miksowania, ikona pszczółki-przywołania, karty sklepu (stos i worek roślimonet, wstążka „najlepsza oferta”), gołąb + paczka, ślimak, cień drzew, kałuża, zaspa śnieżna, gwiazda spadająca, świetlik, błysk dyni, śnieżka, przebrania (maska) dla śmieci, grafiki gier edukacyjnych (śmieci z czasami rozkładu, owoce/warzywa/kwiaty do pór roku, pary obrazków oszczędzania), mini-gry: grządka z dziurkami, dżdżownica, kamień i głowa pnącza, 6 śpiewających kwiatów, elementy scen do Różnic (płot, chmura, konewka, ptak), pszczółka w locie + gałąź + pajęczyna + nektar, klocki-grządki, doniczka do wieży, proca i doniczki-cele, 7 etapów od nasionka do złotego drzewa, kawałki rur i beczka, żabka + liść lilii + mucha, 6 warzyw do sudoku, żetony kwiatek/śmieć, kwiatki do łączenia (8 kolorów), taczka + kamień + kałuża + gałąź + warzywa, kwiaty i krople do rytmu, ikony kart wszystkich 16 nowych dodatków. Wszystko ma też rysowane zastępstwa w kodzie, żeby mini-gry działały bez grafik. Styl i rozmiary jak w poprzednich zadaniach.

---

## Etap 11. Dokumentacja, wersja, wydanie
- `WYDARZENIA.md`: przebudować pod nowy podział — Wydarzenia (36, co 5 dni, z miksowaniem), Dodatki (23 mini-gry, co 7 dni, potem na zmianę wybór/losowanie), gry edukacyjne, wyzwanie sezonowe (tabela roślinek i zasad), nowe zasady nagród w mini-grach.
- `README.md`: opis zmian 1.3.0, nowe roślinki w opisie gry; opisy w „Opisie gry” w aplikacji (`guide_data.gd`) dla nowych ekranów.
- `export_presets.cfg`: `version/name = 1.3.0`, `version/code` +1.
- Commity tematyczne (po etapach), na końcu `git push` gałęzi `jvp-notatki-2026-10-30` (kod, plan, zadanie dla Codexa — **bez APK**).
- **APK nie budować, dopóki Codex nie wykona zadania z grafikami (ZADANIE_10).** Dopiero gdy w `zadania/README.md` zadanie 10 ma status ZREALIZOWANE i grafiki są w repo: sprawdzić, że gra je wczytuje (zamiast ikon zastępczych), wtedy eksport → `releases/JvP_v1.3.0.apk`, commit i push.
- Pliki zdjęć notatek z 2026-11-28, transkrypcję i ten plan dołączyć do commitu.

## Kolejność wykonania
1 → 2 → 3 → 4 → 8 → 5 → 6.0 (podział i migracja) → 7.1–7.3 → 6.1–6.5 (miksowanie, rotacja dodatków, kod testowy) → 7.4–7.5 (mini-gry, nagrody) → 9 → 10 → 11. Miksowanie po nowych trybach walki, bo reguły zgodności je obejmują; balans na końcu, gdy cała mechanika jest gotowa. 16 mini-gier to największa część pracy — każda jako osobna scena wg wzoru `catch_drops.gd`/`bee_maze.gd`, commit po każdych 2–4.
