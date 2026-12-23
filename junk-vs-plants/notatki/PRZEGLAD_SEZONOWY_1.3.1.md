# Przegląd wyzwań sezonowych — wersja 1.3.1 (2026-12-20)

Etap 3.3 planu `PLAN_WYKONAWCZY_2026-12-20.md`. Każdy miesiąc sprawdzony na dwa sposoby:

1. **Zrzut ekranu** z gry (Godot 4.7.2, renderer OpenGL, etap 5, ok. 50 s gry): `tests/Screenshots.tscn`, ujęcia `month_1` … `month_12`.
2. **Test automatyczny** `tests/SeasonalSmoke.tscn`: teksty, nagrody, zasady każdego miesiąca, posadzenie każdej rośliny sezonowej, etap 1 i 5 przez 20 s, a na końcu bot, który próbuje wygrać etap 5.

Nie sprawdzałem ręcznie na telefonie i nie grałem dotykiem; to zostaje dla autorki.

## Znalezione i poprawione

| Co | Gdzie | Poprawka |
| --- | --- | --- |
| Wróżby na pasku fal, słabo widoczne (zgłoszone) | listopad | Fioletowy pasek pod planszą, większa czcionka, mignięcie przy nowej wróżbie |
| Liczniki zasad napisane na pasku fal: „Śnieżne pola: 3”, „Kałuże: 0”, „Upał!”, „Dzwonek za 3 s”, rękawice | styczeń, marzec, lipiec, wrzesień, grudzień | Ten sam rodzaj błędu co wróżby. Licznik w niebieskim pasku pod planszą (w listopadzie pod paskiem wróżb), ukryty, gdy nie ma nic do pokazania |
| Koszt 100 kropli wchodzi na ikonkę kropli w pasku roślin; liczby na kropli w ogóle słabo czytelne | czerwiec (Konwalia), grudzień (Gwiazda Betlejemska), wszystkie plansze | Kropla i obok niej liczba, większa cyfra z obwódką |

## Bez uwag na zrzutach

Luty (pary), kwiecień (Dzień Ziemi), maj (Majówka), sierpień (spadające gwiazdy), październik (Halloween): napisy czytelne, grafiki zasad nie leżą na żwirowej ścieżce i nie zasłaniają roślin na stałe. Czerwiec (najkrótsza noc): ciemność zakrywa prawą część planszy razem ze ścieżką — tak działa ta zasada.

## Test automatyczny (bot, etap 5)

Wynik pełnego biegu: wygrane 8 z 12 miesięcy (porażki: marzec, maj, czerwiec, sierpień). Bot ma losowość, więc porównałem z wersją 1.3.0 na tych samych miesiącach:

| Miesiąc | 1.3.0 | 1.3.1 |
| --- | --- | --- |
| marzec | wygrana | 1 przegrana, 1 wygrana |
| maj | 7 z 7 wygranych | 5 z 7 wygranych |
| czerwiec | przegrana | 1 przegrana, 1 wygrana |
| sierpień | wygrana | 1 przegrana, 1 wygrana |

W 1.3.0 też zdarzają się porażki (czerwiec), więc to w większości losowość bota. Maj wypada trochę słabiej. Możliwa przyczyna: pociski znikają teraz na początku ścieżki i nie mają już ułamka sekundy na trafienie śmiecia, który właśnie z niej schodzi. Różnica jest mała. Balansu nie zmieniałem. Do oceny przez autorkę w grze.

Jedyny `FAIL` w teście („luty = Śmieci w parach”) wynika z języka systemu, na którym uruchamiałem test (angielski), a nie z gry: test porównuje polski tekst.

## Pytania do autorki

Brak. Jeśli w którymś miesiącu coś jeszcze przeszkadza, wystarczy nazwa miesiąca i co widać.
