# Wydarzenia — Junk vs Plants (wersja 1.3.0)

Lista zatwierdzona w ankietach (2026-10-30 i 2026-11-28). Są trzy rotacje obok siebie: **wydarzenia** (co 5 dni, tryby walki na planszy), **dodatki** (co 7 dni, mini-gry i wydarzenia meta) oraz **gry edukacyjne** (co 5 dni). Każda kończy się po czasie i znika razem z postępami; sadzonki i waluty zostają. Kolejność i zasady są w `scripts/event_data.gd`, `scripts/addon_data.gd` i `scripts/seasonal_data.gd`.

## Wydarzenia (co 5 dni)

Wydarzenia pojawiają się po kolei w kolejności z `EventData.ROTATION`. Jest ich 36: wszystkie tryby walki na zwykłej planszy, także dawne tryby dodatków (Pory roku, Burza, Rzeka itd.). Nr w tabeli to pozycja w rotacji (0 to pierwsze).

Każde wydarzenie ma 5 etapów o rosnącej trudności (trudność poziomów 2, 6, 12, 21 i 36). Pierwsze przejście etapu daje 2/2/3/3/4 sadzonki. Etapy 3 i 5 dają też 1 ruch do Roślinnych trójek. Powtórka etapu daje 1 sadzonkę. Pomoc kupuje się przed etapem i działa tylko na to wejście.

| Nr | Nazwa | Sadzenie | Na czym polega | Pomoc za roślimonety | Dodatkowa nagroda |
|---|---|---|---|---|---|
| 0 | Taśma roślin | z taśmy | Rośliny same pojawiają się na pasku. Bez wody i bez Kaktusów | brak | – |
| 1 | Krople z nieba | standardowe | Bez Kaktusów; krople same spadają z góry, coraz rzadziej | 50: 50 kropel na start | – |
| 2 | Nocny ogród | standardowe | Widać tylko pola wokół roślin i wrogów na nich | 40: latarnia na rząd wskazany tapnięciem | – |
| 3 | Mgła | z taśmy | Prawe 5 kolumn pod mgłą: 20 s mgły, 5 s przerwy | 30: podmuch rozwiewa mgłę na 10 s | – |
| 4 | Wielkie sprzątanie | z taśmy | 3-7 kupek na start; zniszczenie wszystkich to wygrana | 40: dodatkowe Pnącza na start | 1 rubin za ostatni etap |
| 5 | Mali, ale szybcy | z taśmy | Połowa życia wrogów, 2 razy większa prędkość | 40: Mrozoroślinka gotowa od razu | – |
| 6 | Olbrzymy | standardowe | Połowa wrogów, 3 razy więcej życia, prędkość 70% | 50: darmowy Bumorzech raz na etap | – |
| 7 | Wąskie gardło | standardowe | 2 razy więcej wrogów, tylko rzędami 2 i 3 | 30: dodatkowy nawóz na start | – |
| 8 | Narzucona talia | standardowe | 3 wylosowane rośliny, zawsze z Kaktusem albo Megakaktusem | 40: czwarta roślina do wyboru | – |
| 9 | Żadnych strat | standardowe | Strata rośliny kończy etap; fale są krótkie (tylko ostatnie 3) | 50: tarcza raz ratuje roślinę | 2 rubiny za ostatni etap |
| 10 | Wyścig | z taśmy | Limit czasu; 1-3 gwiazdki | 30: 20 sekund więcej | sadzonka za każdą nową gwiazdkę, zamiast 2/2/3/3/4 |
| 11 | Szalony nawóz | z taśmy | Nawóz co 8 s, bez limitu; wrogów jest 1,8 raza więcej i mają 4 razy więcej życia, więc bez nawozu trudno wygrać | brak | – |
| 12 | Boss za bossem | standardowe | Bez zwykłych fal: 2-5 bossów po kolei, każdy silniejszy, 12 s przerwy | 60: 100 kropel między bossami | 3 rubiny za ostatni etap |
| 13 | Łowy na roślimonety | standardowe | Wrogowie upuszczają monety po 5 (szansa 25%); etapy otwarte od razu. Można tu sadzić razem ze znajomym | brak | sadzonki 2/2/3/3/4 za progi 50/150/300/500/800 monet, zamiast nagród za etapy |
| 14 | Taśma z podglądem | z taśmy | Widać 3 kolejne rośliny; każdą można raz wymienić za 20 roślimonet | brak | – |
| 15 | Znikające krople | standardowe | Krople z Kaktusów znikają po 4 s, ale każda jest warta 30 zamiast 20 | 30: krople zostają 8 s | – |
| 16 | Pory roku | standardowe | Etapy 1-4: wiosna (Kaktusy x1,5), lato (rośliny bez Liścia Bananowca obok tracą 6 HP co 5 s), jesień (co 20 s wiatr odpycha wrogów o pole), zima (wrogowie i pociski x0,7). Etap 5: pory zmieniają się co 30 s | 40: parasol wyłącza porę roku na 30 s | – |
| 17 | Atak z dwóch stron | standardowe | Z lewej wpełzają ślimaki (60 HP, prędkość 40%) i jedzą rośliny od tyłu. Roślina strzelająca, która ma ślimaka za sobą (do 3 pól), strzela w obie strony naraz, w każdą o połowę słabiej; ślimaki biją też Bitny Brokuł, Róża i jednorazowe, a podmuch odpycha je w stronę domu | 30: kosiarki zabierają też ślimaki | – |
| 18 | Ruchome pasy ziemi | standardowe | Rzędy 2 i 4 to ruchome taśmy: co 15 s rośliny przesuwają się o pole w lewo; zepchnięta wraca na pasek i się odnawia | 30: zatrzymanie taśm na 20 s | – |
| 19 | Kupka za kupką | standardowe | Każdy pokonany śmieć zostawia kupkę na swoim polu (nie da się tam sadzić). 3 kupki w rzędzie spowalniają pociski o 30%. Pnącza zawsze w talii, odnawiają się 2x szybciej | 40: 2 Pnącza gotowe na start | – |
| 20 | Burza | standardowe | Co 25-35 s: 3 s ostrzeżenia nad 2 rzędami, potem 8 s deszczu (wrogowie x1,5) i piorun w kupkę albo roślinę | 40: piorunochron chroni pola 3x3 | – |
| 21 | Ogrodowa poczta | standardowe | Co 30 s gołąb zrzuca paczkę na losowe pole (kolumny 0-8). Tapnij ją: 50 kropli, nawóz albo darmowa roślina z talii. Śmieć może ją ukraść, wtedy trzeba go pokonać, zanim ucieknie | 30: gołąb co 20 s | – |
| 22 | Rzeka przez ogród | standardowe | Środkowym rzędem płynie rzeka: wrogowie w nim 2x szybsi, sadzić można tylko na kładkach (20 kropli), a Kaktusy obok rzeki dają krople 1,25x szybciej | 30: 2 darmowe kładki | – |
| 23 | Lustrzany ogród | standardowe | Roślina z rzędu 1 pojawia się też w rzędzie 5, a z rzędu 2 w rzędzie 4 (rząd 3 bez lustra). Obie kosztują 1,5 raza więcej kropel. Jeśli pole lustrzane jest zajęte, sadzisz jedną za zwykłą cenę | 30: pierwsze 3 rośliny w zwykłej cenie | – |
| 24 | Ochrona drzewka | standardowe | Drzewko Życia (1200 + 300 na etap HP) stoi w kolumnie 2, rząd 3. Wrogowie skręcają do niego; zjedzone = przegrana. Po każdej fali +50 kropel | 50: drzewko z podwójnym życiem | 2 rubiny za ostatni etap |
| 25 | Cień drzew | standardowe | Cień o szerokości 3 kolumn przesuwa się powoli tam i z powrotem; rośliny w cieniu strzelają i dają krople 2x wolniej | 30: cień staje na 20 s (raz) | – |
| 26 | Skarby w ziemi | standardowe | Pod 6 polami ukryte są skarby: 50 kropel, nawóz, 20 roślimonet albo rubin (5%). Wróg na polu skarbu go kradnie, a pokonany po drodze oddaje łup graczowi | 30: wykrywacz pokazuje 2 skarby | – |
| 27 | Sztafeta | standardowe | Etap to 3 krótkie poziomy pod rząd; rośliny i krople zostają, kosiarki się nie odnawiają | 40: +100 kropli przed 2. i 3. poziomem | – |
| 28 | Pszczeli rój | standardowe | Co 20-30 s przelatuje pszczółka. Złapana daje do wyboru premię na 15 s: odnawianie x2, wrogowie x0,5 albo krople x2 | 30: pierwsza pszczółka od razu, na 10 s | – |
| 29 | Zagadka obronna | gotowa plansza | 5 gotowych plansz z roślinami, stałą wodą i jedną falą. Dosadzasz rośliny i naciskasz Start | 20: podpowiedź jednego pola | – |
| 30 | Jedna roślinka | standardowe | Kaktus i jedna losowa roślina (bez wody i Pnączy), inna na każdym etapie. Jednorazowe odnawiają się 2 razy szybciej, a strzelające mają nawóz na start | 30: wylosowanie innej rośliny (raz) | – |
| 31 | Zbieracz nasion | standardowe | 30% szans na nasionko z wroga (tapnij je). 5 nasion = darmowa roślina z talii | 30: podwójne nasiona przez 2 fale | – |
| 32 | Przesadzanie roślin | standardowe | Co 10 s możesz przesadzić roślinę na sąsiednie wolne pole; wrogowie są 1,3 raza szybsi | 30: przesadzanie co 5 s | – |
| 33 | Uwolnij zwierzątka | standardowe | 3-5 klatek (250 HP): jeż (blokuje), ptaszek (kropla co 15 s), żabka (zjada wroga), motyl (odnawianie x1,5). Wróg, który dojdzie do klatki, zabiera ją | 30: klatki z połową życia | – |
| 34 | Niewidzialne śmieci | standardowe | 30-60% wrogów prawie niewidocznych; widać je dopiero, gdy trafią albo podejdą do 3 pól od rośliny | 30: świetlik pokazuje wrogów w wybranym rzędzie | – |
| 35 | Olbrzymia roślinka | standardowe | Wybrana roślina raz na etap jako olbrzym 2x2: 4x życie, 2 rzędy strzałów, 2x krople, większy wybuch, koszt x2. Wrogowie mają 1,3 raza więcej życia | 40: olbrzym zaczyna z nawozem | – |

Nagrody za etapy są takie jak wyżej. Dodatkowa nagroda (ostatnia kolumna) przysługuje za pierwsze przejście ostatniego etapu, chyba że w tabeli napisano inaczej.

### Miksowanie

Miksowanie łączy dwa wydarzenia w jedno. Gracz gra wtedy zasadami obu naraz.

- **Kiedy:** w pierwszym przejściu rotacji co 6. okres (5 dni) zamiast kolejnego wydarzenia jest okres miksowania. Można miksować tylko wydarzenia, które gracz już miał. Po przejściu wszystkich 36 wydarzeń cykl wygląda tak: 3 okresy miksowania (ze wszystkich wydarzeń), potem 1 zwykłe wydarzenie (najdawniej grane), i od nowa.
- **Wybór pary:** na początku okresu pojawia się ekran „Miksowanie” z kartami dostępnych wydarzeń. Wybierasz 2 i zatwierdzasz. Po wybraniu pierwszej karty niezgodne z nią szarzeją z napisem „nie łączy się”. Pary już zagrane mają znaczek ✓. Gdy wszystkie zgodne pary są zagrane, można wybrać dowolną parę albo pojedyncze wydarzenie bez miksowania.
- **Czas:** wybór obowiązuje do końca okresu (5 dni). Zamknięcie ekranu bez wyboru oznacza, że wybór pojawi się przy następnym wejściu.
- **Nagrody:** sadzonki 2/2/3/3/4 za etapy oraz ruchy na etapach 3 i 5, jak w zwykłych wydarzeniach. Dodatkowe rubiny obu wydarzeń się sumują, najwyżej 3.
- **Pomoc:** można kupić pomoc każdego ze składników osobno. W sklepie widać tylko te dwie.
- **Trudność:** etapy miksu mają trudność o jeden stopień niższą (etap N jak etap N-1 w zwykłym wydarzeniu, etap 1 jak etap 1), żeby miks dało się przejść. Mnożniki wrogów się mnożą, z limitami: życie najwyżej x3, prędkość x2, liczba wrogów x2.
- **Wygląd karty:** opisy obu wydarzeń pod sobą i obie ikony.
- **Zagadka obronna** nie miksuje się wcale.

Pary, które się wykluczają (nie da się ich zmiksować):

- Wydarzenia z taśmą (Taśma roślin, Taśma z podglądem, Mgła, Wielkie sprzątanie, Mali, ale szybcy, Wyścig, Szalony nawóz) nie łączą się z: Narzuconą talią, Jedną roślinką, Kroplami z nieba, Znikającymi kroplami, Zbieraczem nasion, Olbrzymią roślinką i Rzeką przez ogród. Taśma roślin nie łączy się też z Taśmą z podglądem.
- Krople z nieba nie łączą się z Narzuconą talią ani z Jedną roślinką.
- Nocny ogród nie łączy się z Mgłą ani z Niewidzialnymi śmieciami. Mgła nie łączy się z Niewidzialnymi śmieciami.
- Boss za bossem nie łączy się z Wielkim sprzątaniem, Żadnych strat, Wąskim gardłem, Kupką za kupką, Łowami na roślimonety, Sztafetą i Pszczelim rojem.
- Wyścig nie łączy się z Wielkim sprzątaniem, Łowami na roślimonety ani z Ochroną drzewka.
- Atak z dwóch stron nie łączy się z Ochroną drzewka, Żadnymi stratami ani z Olbrzymami.
- Ochrona drzewka nie łączy się z Rzeką przez ogród, Sztafetą ani z Wąskim gardłem. Uwolnij zwierzątka nie łączy się ze Sztafetą.
- Jedna roślinka nie łączy się z Zbieraczem nasion ani ze Sztafetą.
- Ruchome pasy ziemi nie łączą się z Przesadzaniem roślin ani z Lustrzanym ogrodem. Przesadzanie roślin nie łączy się z Lustrzanym ogrodem.
- Burza nie łączy się z Cieniem drzew ani z Porami roku. Pory roku nie łączą się z Cieniem drzew.
- Niewidzialne śmieci nie łączą się z Atakiem z dwóch stron. Skarby w ziemi nie łączą się z Ogrodową pocztą.

## Roślinne trójki (wydarzenie stałe)

Nie jest częścią żadnej rotacji. Przycisk jest zawsze u góry ścieżki i pokazuje liczbę ruchów. Plansza 8x6 jest pełna wszystkich 14 roślin i zostaje między wejściami. W miesiącu wyzwania sezonowego pojawia się na niej także roślinka miesiąca, ale tylko wtedy, gdy jest odblokowana (do końca miesiąca). Generator dba, żeby ruch miało zawsze co najmniej 10 rodzajów roślin (po każdym ruchu co najmniej 8), więc gracz sam wybiera, którą roślinkę ulepsza. Gracz zamienia dwie sąsiednie roślinki tak, żeby co najmniej 3 takie same stanęły w rzędzie lub kolumnie. Znika wtedy cała grupa stykających się roślinek tego rodzaju, a roślina dostaje punkty: 3-4 roślinki to 1 punkt, 5-6 to 2, 7-8 to 3. 8 punktów zamienia się w jedno ulepszenie tej rośliny, także jeszcze nieodblokowanej. Zamiana, która nie układa trójki, nie zużywa ruchu.

Ruchy (notatki 2026-11-03): 1 za każdą roślinkę zebraną w ogrodzie, 0-2 ze skrzyni (najczęściej 0), 1 za pierwsze wygranie poziomu z bossem, 1 za każdą skończoną grę z innym graczem (najwyżej 3 dziennie), 1 za etapy 3 i 5 wydarzenia, ruchy z dodatków i z trybu nieskończonego.

## Dodatki (co 7 dni)

Zatwierdzone w ankietach 2026-11-01, 2026-11-03 i 2026-11-28. Przycisk „Dodatki” na ścieżce. Każdy dodatek trwa 7 dni, potem przychodzi następny. Po ostatnim rotacja zaczyna się od początku. Postępy znikają razem z dodatkiem (album naklejek zostaje). Dane: `scripts/addon_data.gd`, zasady: `scripts/addon_modes.gd` i `scripts/minigames/`.

Pierwsze przejście: 23 dodatki po kolei. Potem okresy idą na zmianę: pierwszy po przejściu jest losowany, drugi wybiera gracz, i tak dalej. Wybór gracza to ekran z kartami wszystkich dodatków; wybór obowiązuje 7 dni. Losowany dodatek nie powtarza ostatnich 3.

| Nr | Nazwa | Rodzaj | Na czym polega | Nagroda / progi |
|---|---|---|---|---|
| 1 | Pamięć ogrodnika | mini-gra | 20 kart (10 par). Druga karta kosztuje ruch z trójek; znaleziona para go oddaje i daje roślinie punkt do ulepszenia. Plansza zostaje do końca dodatku | ruch wraca i punkt do ulepszenia za parę |
| 2 | Wyskakujące śmieci | mini-gra | 9 dziurek w grządce. Śmieciostwory wyskakują, tapnij je, zanim się schowają. Pszczółek i dżdżownic nie tapać (minus punkty). 60 s, coraz szybciej | punkty; progi 15/30/40 = 1/2/3 sadzonki |
| 3 | Łapanie kropli | mini-gra | Konewka łapie krople (5 pkt), nawóz podwaja punkty, śmieć zabiera 1 z 3 serc. 60 s, coraz szybciej | progi 100/250/500 pkt = 1/2/3 sadzonki |
| 4 | Rosnące pnącze | mini-gra | Pnącze sterowane palcem (4 kierunki) rośnie po siatce i zbiera krople (+1 długości). Nie może wpaść na siebie ani na kamienie. Z czasem szybsze | długość; progi 10/18/28 = 1/2/3 sadzonki |
| 5 | Ogrodowe bingo | meta | Karta 4x4 z 20 zadań do wykonania w zwykłych grach. Linia: na zmianę sadzonka i ruch. Cała karta: 5 rubinów | linia: sadzonka lub ruch na zmianę; karta: 5 rubinów |
| 6 | Śpiewające kwiaty | mini-gra | 4 kwiaty (od długości 8: 6 kwiatów) grają sekwencję dźwięków. Gracz ją powtarza, a co rundę sekwencja jest o 1 dłuższa | najdłuższa sekwencja; progi 5/8/12 = 1/2/3 sadzonki |
| 7 | Labirynt pszczółki | mini-gra (etapy) | 5 labiryntów. Pszczółka prowadzona palcem. Nektar skraca czas (-2 s), pajęczyna cofa na start | 1-3 gwiazdki za czas = 1-3 sadzonki; ruch za pierwsze przejście ostatniego labiryntu |
| 8 | Znajdź różnice | mini-gra (etapy) | 5 plansz: dwa obrazki ogrodu, 5 różnic w 60 s. Pomyłka kosztuje 3 s | 1-3 gwiazdki za czas = 1-3 sadzonki |
| 9 | Album naklejek | meta | 24 naklejki (rośliny, śmieciostwory, bossowie, pszczółka) za wygrane i zbiory w ogrodzie. Strona (8 naklejek): 5 rubinów. Cały album: złota ramka plakietki. Powtórki wymienisz ze znajomym przez Wi-Fi | 5 rubinów za stronę; złota ramka za cały album |
| 10 | Lot pszczółki | mini-gra | Pszczółka sama leci w prawo. Tap = poderwanie w górę, inaczej opada. Omija gałęzie i pajęczyny, zbiera nektar. Coraz szybciej | punkty; progi 10/25/45 = 1/2/3 sadzonki |
| 11 | Budowanie ścieżki | mini-gra (etapy) | Plansza 12x7: układasz ścieżkę od wejścia do domu (12 pól i 8-12 kamieni), potem sadzisz obok Kukurydzę, Pokrzywę (obszar) i Mrozoroślinkę (raz zamraża najbliższego śmiecia na 5 s i znika). Pomoc: 3 dodatkowe kamienie | etapy: 1 sadzonka, 1 ruch, 2 sadzonki, 1 ruch, 2 sadzonki i rubin; powtórka 10 roślimonet (co trzecia też sadzonka) |
| 12 | Grządkowe klocki | mini-gra | Plansza 8x8. Po 3 klocki-grządki do przeciągnięcia. Pełny rząd albo kolumna znika i daje punkty. Koniec, gdy nic się nie mieści | punkty; progi 250/600/1200 = 1/2/3 sadzonki |
| 13 | Pojedynek ze znajomym | meta | Okres pojedynków: każdy broni swojego ogrodu, a pokonany wróg leci do znajomego | pierwsza wygrana dnia: +1 rubin i +30 roślimonet ekstra |
| 14 | Wieża z doniczek | mini-gra | Doniczka jeździ nad wieżą, tap ją upuszcza. Wystająca część odpada, wieża się zwęża. Idealne trafienie: roślinka w doniczce i bonus | wysokość; progi 10/20/35 = 1/2/3 sadzonki |
| 15 | Rzut nasionkiem | mini-gra | Przeciągnij i puść jak procą. Nasionko leci łukiem do doniczek w różnych odległościach (dalsze = więcej punktów). Czasem wieje wiatr. 10 rzutów | punkty; progi 15/30/45 = 1/2/3 sadzonki |
| 16 | Od nasionka do drzewa | mini-gra | Plansza 4x4. Przesunięcie palcem przesuwa wszystkie kafelki. Dwa takie same łączą się w wyższy etap: nasionko, kiełek, sadzonka, kwiat, krzak, drzewo, złote drzewo | dojście do kwiatu, krzaka lub drzewa = 1/2/3 sadzonki |
| 17 | Przeprowadź wodę | mini-gra (etapy) | Tap obraca kawałki rur. Woda ma dopłynąć z beczki do wszystkich roślin. 5 plansz od łatwych do trudnych | 1-3 gwiazdki za liczbę ruchów = 1-3 sadzonki |
| 18 | Żabka na liściach | mini-gra | Liście lilii płyną w poprzek stawu. Tap = skok do przodu, trzeba trafić na liść. Muchy dają punkty | odległość; progi 12/25/40 = 1/2/3 sadzonki |
| 19 | Warzywne sudoku | mini-gra (etapy) | Plansza 4x4 (etapy 1-3) i 6x6 (etapy 4-5) z obrazkami warzyw. Każde warzywo raz w rzędzie, kolumnie i kwadracie | 1-3 gwiazdki za czas = 1-3 sadzonki |
| 20 | Cztery w rzędzie | mini-gra | Gracz (kwiatki) kontra komputer (śmieci). Plansza 7x6, żetony wrzucane do kolumn, 4 w linii wygrywa. Poziomy komputera: losowy z blokowaniem / 2 ruchy w przód / 4 ruchy w przód | wygrana na poziomie 1/2/3 = 1/2/3 sadzonki |
| 21 | Połącz kwiaty | mini-gra (etapy) | Pary takich samych kwiatków. Rysujesz ścieżki łączące pary bez krzyżowania, zapełniając całą planszę. 5 plansz (5x5 do 8x8) | 1-3 gwiazdki za czas = 1-3 sadzonki |
| 22 | Taczka w biegu | mini-gra | Taczka jedzie sama. Tap = podskok nad kamieniem albo kałużą, przesunięcie w dół = schylenie pod gałęzią. Zbiera warzywa, coraz szybciej. 3 uderzenia = koniec | punkty; progi 20/50/90 = 1/2/3 sadzonki |
| 23 | Ogrodowy rytm | mini-gra | Krople spadają w rytm melodii w 4 kolumnach na kwiaty. Tap w chwili trafienia (idealnie, dobrze, pudło). 3 melodie, rosnące tempo | wynik w % trafień; progi 50/70/90% = 1/2/3 sadzonki |

Pomoc za roślimonety w dodatkach: Pamięć ogrodnika 30 (podgląd planszy przez 3 s), Ogrodowe bingo 40 (zamiana zadania), Budowanie ścieżki 40 (3 kamienie więcej). Pozostałe nowe mini-gry nie mają pomocy.

### Nagrody w mini-grach

- Liczy się wynik tej jednej gry, bez rekordu. Każda z **pierwszych 3 gier dnia** w aktualnym dodatku daje sadzonki według najwyższego progu osiągniętego w tej grze. W grach z gwiazdkami: 1, 2 albo 3 gwiazdki = 1, 2 albo 3 sadzonki.
- Kolejne gry tego dnia dają 5 roślimonet.
- Na ekranie dodatku widać licznik „Nagradzane gry dziś: x/3”.
- Labirynt: dodatkowy ruch za pierwsze przejście ostatniego labiryntu.
- Gry „raz dziennie” (Jak długo się rozkłada?, Kiedy to rośnie?) nie mają progów: dają roślimonety za dobre odpowiedzi, a potem czekają do jutra.

## Gry edukacyjne (osobna rotacja co 5 dni)

Gry edukacyjne mają własny przycisk na ścieżce i własną rotację. Nowe gry dopisuje się do `AddonData.EDU`. Zasady segregacji według systemu w Polsce: żółty (metale i tworzywa), niebieski (papier), zielony (szkło), brązowy (bio), czarny (zmieszane).

| Nr | Nazwa | Na czym polega | Nagrody |
|---|---|---|---|
| 1 | Quiz ekologiczny | Raz dziennie 5 pytań z 39 śmieci: do którego pojemnika? Po odpowiedzi gra pokazuje właściwy pojemnik | 20 roślimonet za dobrą odpowiedź, sadzonka za 5/5 |
| 2 | Sortownia | Taśma ze śmieciami, przeciąganie do 5 pojemników, coraz szybciej. 3 błędy albo 90 s kończą rundę | 1/2/3 sadzonki za 15/30/50 pkt (każdy próg raz) |
| 3 | Sortowanie śmieci | Walka: wrogowie mają kolor pojemnika (butelka i puszka żółte, karton niebieski, gąbka czarna), każda roślina poza dającymi wodę ma losowy kolor na etap, widoczny jako tło jej kafelka w pasku. Ten sam kolor: obrażenia x2, inny: x0,5 | jak etapy dodatków |
| 4 | Jak długo się rozkłada? | Raz dziennie 5 rund: ułóż 4-5 śmieci od najszybciej do najwolniej rozkładającego się. Potem pokazują się czasy (ok., ponad) | 15 roślimonet za każdą rundę w pełni dobrze |
| 5 | Ogrodowe liczenie | 60 s zadań z kroplami i cenami roślin (dodawanie i odejmowanie do 100), coraz trudniejsze. Pomyłka zabiera 3 s | progi 10/20/30 dobrych odpowiedzi = 1/2/3 sadzonki |
| 6 | Kiedy to rośnie? | Raz dziennie 8 kart: przeciągnij owoc, warzywo albo kwiat do pory roku zbioru lub kwitnienia | 10 roślimonet za dobrą odpowiedź |
| 7 | Oszczędzaj wodę i prąd | 60 s: dwa obrazki, tapnij ten, który oszczędza wodę albo prąd. Z każdą chwilą masz mniej czasu | progi 10/20/30 = 1/2/3 sadzonki |

## Wyzwanie sezonowe

Wyzwanie sezonowe pojawia się na ścieżce obok Wydarzeń i Dodatków, z ikoną miesiąca i licznikiem dni do końca. Jest dostępne od poziomu 10 ścieżki.

- **Miesiąc kalendarzowy** (data w telefonie). W każdym miesiącu jedno wyzwanie. Po grudniu znów styczeń.
- **5 etapów** z zasadą miesiąca. Trudność jak poziomy ścieżki: 15, 22, 30, 38, 46. Etapy otwierają się po kolei.
- **Etapy 1-4** przy pierwszym przejściu: z szansą 50% mała nagroda, losowo: 1 sadzonka, 1 ruch do Roślinnych trójek albo 20 roślimonet.
- **Etap 5** daje roślinkę miesiąca. Jest dostępna do końca miesiąca kalendarzowego (w talii, w trybie nieskończonym, w wydarzeniach i w grze z drugim graczem). Potem znika z talii; zapisane talie ją pomijają. Wraca dopiero, gdy gracz znów przejdzie wyzwanie w tym miesiącu za rok.
- **Ulepszenia zostają** na stałe. Gdy roślinka jest odblokowana, można ją ulepszać jak zwykłe rośliny. Pojawia się też na planszy Roślinnych trójek, a gdy jest niedostępna, nie pojawia się tam.
- **Pomoc:** jedna na miesiąc, za 40 roślimonet, kupowana przed etapem.
- **Postęp etapów** kasuje się na początku miesiąca.

| Mies. | Wyzwanie | Zasada | Roślinka (koszt) | Co robi roślinka | Pomoc (40 roślimonet) |
|---|---|---|---|---|---|
| 1 | Śnieżyca | Co 25 s śnieg zasypuje 3 losowe pola na 10 s: tam nie da się sadzić, a rośliny nie działają | Przebiśnieg (70) | Strzela śnieżkami w swoim rzędzie; trafienie spowalnia śmieci o 40% na 2 s | Parasol: przez 30 s śnieg nie zasypuje pól |
| 2 | Śmieci w parach | Śmieci chodzą parami w jednym rzędzie. Gdy jeden zginie, drugi idzie 2x szybciej | Serduszka (60) | Nie strzela; co 10 s leczy rośliny w polu 3x3 o 40 HP | Serce: pierwsza para nie przyspiesza |
| 3 | Roztopy | Co 20 s kałuża na losowym polu na 15 s: roślina strzela tam 2x wolniej, śmieć idzie 2x wolniej | Krokus (25) | Daje krople jak Kaktus; przez pierwsze 30 s po posadzeniu 2x częściej | Piasek: o 2 kałuże mniej |
| 4 | Dzień Ziemi | Kupki śmieci leżą na starcie; każda niezniszczona do końca fali wypuszcza nowego śmiecia | Rzeżucha (10) | Mała ściana: 150 HP, odnawia się w 3 s | Pnącza na start: raz za darmo niszczą kupkę |
| 5 | Majówka | Duże grupy z dłuższymi przerwami. Od 2. fali zawsze po 2 fale naraz | Konwalia (70) | Trucizna: trafiony śmieć traci dodatkowo 10 HP/s przez 4 s (bez kumulacji) | +100 kropli na start |
| 6 | Najkrótsza noc | Ciemno jak w Nocnym ogrodzie. Świetliki co ok. 6 s na 4 s oświetlają losowy rząd | Kwiat Paproci (100) | Nie strzela; co 20 s losowy czar: +50 kropli, zamrożenie swojego rzędu na 3 s albo odnowienie wszystkich roślin | Latarnia: jeden wybrany rząd jest oświetlony |
| 7 | Upał | Kaktusy (także Megakaktus i Krokus) dają krople 2x wolniej. Co 15 s z nieba spada kropla | Lawenda (50) | Nie strzela; śmieci na polach 3x3 wokół niej idą o 50% wolniej | Konewka: Kaktusy działają normalnie przez 40 s |
| 8 | Spadające gwiazdy | Co 10-15 s spada gwiazda. Tapnięta = 30 kropli. Nietapnięta po 5 s zamienia się w kupkę śmieci | Jeżyna (40) | Kolczasta, nie blokuje; śmieci na jej polu tracą 15 HP/s; nie da się jej zjeść | Magnes: gwiazdy zostają 10 s |
| 9 | Pierwszy dzwonek | Śmieci przychodzą „klasami”: co 30 s cała grupa naraz we wszystkich rzędach | Kasztanowiec (80) | Rzuca kasztanem łukiem w pierwszego śmiecia w rzędzie; rani śmieci na polu celu i na polu za nim | Dzwonek: pierwsza klasa przychodzi 15 s później |
| 10 | Halloween | Śmieci w przebraniach wyglądają jak inny rodzaj. Przebranie spada po pierwszym trafieniu | Dyniowa Latarnia (50) | Jednorazowa. Gdy śmieć do niej dojdzie, śmieci 3x3 zawracają i uciekają w prawo przez 3 s | Latarka: pokazuje prawdziwy rodzaj przebranych śmieci |
| 11 | Andrzejkowe wróżby | 5 s przed każdą falą losuje się wróżba: rząd z podwójnymi śmieciami, krople x2, darmowy nawóz albo śmieci szybsze o 30% | Chryzantema (80) | Pociski rozpryskują się i ranią też śmiecia tuż za celem | Dobra wróżba na start: krople x2 albo darmowy nawóz |
| 12 | Śnieżki | Co czwarty śmieć (25%) z odległości 3 pól rzuca śnieżkami co 5 s. Trafiona roślina nie działa przez 3 s | Gwiazda Betlejemska (100) | Strzela naraz w swoim rzędzie i w rzędach nad i pod nią | Rękawice: pierwsze 3 śnieżki chybiają |

## Kod testowy

Na plakietce każdego konta jest przycisk „Kod testowy”. Poprawny kod pozwala raz zmienić bieżące wydarzenie, dodatek, grę edukacyjną, okres miksowania albo miesiąc wyzwania sezonowego na dowolny inny. Kolejna zmiana wymaga ponownego wpisania kodu. Przy każdej zmianie gra pyta: „Zapisać postępy z …?” (Nie zapisuj / Zapisz). Zapisany postęp wraca po ponownym wejściu w ten sam wpis kodem, a niezapisany przepada. Nowy wpis zaczyna się z pełnym okresem danego rodzaju (wydarzenie 5 dni, dodatek 7 dni, gra edukacyjna 5 dni). Po 3 nieudanych próbach z rzędu opcja blokuje się na 10 minut na całym telefonie. W repozytorium jest tylko skrót kodu (`TEST_CODE_SHA256` w `scripts/game_state.gd`). **Przed wydaniem gry ten kod trzeba usunąć.**

## Sadzenie razem (opcja w wydarzeniu Łowy na roślimonety)

To nie jest osobne wydarzenie. Podczas Łowów ogród pyta gracza, czy chce sadzić razem ze znajomym. Dzięki temu w tym wydarzeniu sadzonki można zdobywać w Łowach.

Po zatwierdzeniu ogród działa dalej, a na ekranie pojawia się przycisk „Sadzimy razem”, który łączy z osobą w tej samej sieci Wi-Fi. Połączeni gracze wysyłają sobie sadzonki: jedna dziennie za darmo, każda następna za 30 roślimonet. Zbiory obojga liczą się do wspólnego celu 8 roślinek. Po jego osiągnięciu każdy dostaje 4 sadzonki.
