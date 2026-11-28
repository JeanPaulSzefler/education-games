# Polecenia do wygenerowania grafik — Junk vs Plants (część 10)

Grafiki do wersji 1.3.0: 12 roślin sezonowych (po jednej na miesiąc) oraz ikony wyzwania sezonowego, wydarzeń i efektów. Razem **38 plików**. Lista ścieżek, rozmiarów i ról w grze jest w `zadania/ZADANIE_11_GRAFIKI_10.md`. Do czasu ich dodania gra rysuje zastępstwa w kodzie, więc każdą grafikę można dodać osobno.

**Jak używać:** wklej do generatora wspólny styl i blok jednej sekcji. Jako wzoru stylu dołącz `assets/sprites/plants/cactus.png` i `assets/sprites/plants/nettle.png` (dla roślin sezonowych). Generator ma zwracać po jednej grafice; pisz „next”, aż dostaniesz wszystkie z bloku. Zapis plików: `zadania/ZADANIE_11_GRAFIKI_10.md`.

Każdy blok zaczyna się od reguły tła. Ścieżka w nawiasie kwadratowym to miejsce zapisu pliku.

## Wspólny styl (wklej przed każdym blokiem)

```
You are creating game images for a children's tower-defense game in which cute
garden plants fight living trash monsters. Generate exactly ONE image per reply,
in the order given, and wait until I write "next" before the next one. Each reply
is a single image only, with no collage and no extra variants.

SHARED ART STYLE:
- flat 2D cartoon sticker art, chibi-kawaii, like a modern mobile game
- thick, uniform, solid BLACK outline around each subject and each separate part
- simple cel shading: each color has one flat darker shade plus one small light
  highlight; no gradients on objects, no textures, no realistic lighting, no blur
- bright, saturated, cheerful colors
- no text, no letters, no numbers, no month names, no logos, no watermark
```

## Reguła tła: SPRITE (przezroczyste)

```
SPRITE, differs from the shared style in these ways: fully TRANSPARENT background
(PNG with alpha), the subject centered and filling about 85-90% of the image,
no ground unless the item says so, no drop shadow, readable when shown at about
48-64 px.
```

---

## Rośliny sezonowe (`assets/sprites/plants/`), 512x512, przezroczyste

Reguła: **SPRITE** plus zasady poniżej. Rośliny mają być z tej samej rodziny co `cactus.png` i `nettle.png`.

```
PLANT CHARACTER, differs from the SPRITE rule in these ways: it is a cute plant
character with a face, the same family as cactus.png and nettle.png. Each plant
stands on a small mound of soil (unless the item says otherwise). Cute face: big
round black eyes with white highlights, a small mouth, soft pink cheeks. Same
thick black outline and simple cel shading as the other plants. Square image,
512x512 px, transparent background.
```

1. `[plants/snowdrop.png, 512x512, przezroczyste]` Przebiśnieg, a cute snowdrop plant character: several white bell-shaped snowdrop flowers hanging down on thin green stems, small green tips on the petals, a sleepy-cute face, a small white snowball held in one leaf as if about to throw it. SPRITE, PLANT CHARACTER.
2. `[plants/bleeding_heart.png, 512x512, przezroczyste]` Serduszka, a cute plant character with arching stems of pink heart-shaped flowers dangling from them, each heart with a small white drop at the bottom, a loving, kind face with pink cheeks, one tiny red heart sparkle beside it. SPRITE, PLANT CHARACTER.
3. `[plants/crocus.png, 512x512, przezroczyste]` Krokus, a cute purple crocus plant character: one bright purple cup-shaped flower with orange stamens, grass-like green leaves, a cheerful spring face, one blue water drop floating beside it. SPRITE, PLANT CHARACTER.
4. `[plants/cress.png, 512x512, przezroczyste]` Rzeżucha, a cute little plant character sitting in a small cracked eggshell planter, filled with dense bright green cress sprouts with tiny round leaves, a cheerful face on the eggshell, small, simple and cheap-looking but cute. Stands on the eggshell, no soil mound. SPRITE, PLANT CHARACTER.
5. `[plants/lily_of_valley.png, 512x512, przezroczyste]` Konwalia, a cute plant character with a row of small white bell-shaped lily-of-the-valley flowers on an arching stem between broad green leaves, one small round red berry hanging at the base, a calm face with a slightly mischievous smile. SPRITE, PLANT CHARACTER.
6. `[plants/fern_flower.png, 512x512, przezroczyste]` Kwiat Paproci, a cute green fern plant character with feathery fronds, a magical glowing flower bloom at the top with a soft golden-blue glow and tiny sparkles and stars around it, a dreamy, friendly face. Folk fairy-tale mood, not scary. SPRITE, PLANT CHARACTER.
7. `[plants/lavender.png, 512x512, przezroczyste]` Lawenda, a cute purple lavender bush character with long purple flower spikes, grey-green leaves, and a few small curly fragrance swirl lines floating around it, a calm, sleepy-cute face. SPRITE, PLANT CHARACTER.
8. `[plants/blackberry.png, 512x512, przezroczyste]` Jeżyna, a low, friendly blackberry bramble character lying close to the ground on a small mound of soil: green leaves, a few small, friendly thorns, a cluster of shiny dark purple-black berries, a cheerful face with cute round eyes. Low and wide, not tall. SPRITE, PLANT CHARACTER.
9. `[plants/chestnut.png, 512x512, przezroczyste]` Kasztanowiec, a cute small horse-chestnut tree character: a round green crown with a few spiky green conker husks, two glossy brown conkers on the ground at its base, a brown trunk with a cheerful face, a school-day, bright mood. SPRITE, PLANT CHARACTER.
10. `[plants/pumpkin_lantern.png, 512x512, przezroczyste]` Dyniowa Latarnia, a friendly carved pumpkin lantern plant character: a round orange pumpkin with a green stalk and two green leaves, a carved happy face (triangle eyes and a wide smile, clearly friendly, NOT scary), a soft warm candle glow inside the pumpkin. SPRITE, PLANT CHARACTER.
11. `[plants/chrysanthemum.png, 512x512, przezroczyste]` Chryzantema, a cute plant character with one big orange and golden chrysanthemum flower head with layered round petals, green leaves, a cheerful face in the center of the flower, a few small petals flying out like a splash. SPRITE, PLANT CHARACTER.
12. `[plants/poinsettia.png, 512x512, przezroczyste]` Gwiazda Betlehemska, a cute poinsettia plant character with big red star-shaped leaves (bracts) around a small yellow center, dark green pointed leaves, a cheerful, festive face, a few tiny golden sparkles. SPRITE, PLANT CHARACTER.

---

## Ikony wyzwania sezonowego i miesięcy (`assets/sprites/ui/`), 256x256, przezroczyste

Reguła: **SPRITE**.

13. `[ui/seasonal_challenge.png, 256x256, przezroczyste]` a calendar page with rounded corners and two small binder rings on top, a bright green leaf and a small pink flower drawn on the page, friendly icon style. SPRITE.

Miesięczne odznaki: okrągłe, płaskie krążki. Każda ma mieć gruby czarny kontur, kolor krążka z lekko jaśniejszą obwódką i motyw w środku. Motyw ma zajmować ok. 90% średnicy odznaki. Bez napisów, bez cyfr, bez nazw miesięcy. Każdy plik: **SPRITE**, 256x256.

14. `[ui/month_1.png, 256x256, przezroczyste]` January badge: round light-blue disc with a white snowflake in the center. SPRITE.
15. `[ui/month_2.png, 256x256, przezroczyste]` February badge: round pink disc with a big red heart in the center, a small white highlight on the heart. SPRITE.
16. `[ui/month_3.png, 256x256, przezroczyste]` March badge: round light-yellow disc with a purple crocus flower in the center. SPRITE.
17. `[ui/month_4.png, 256x256, przezroczyste]` April badge: round light-green disc with a blue-and-green Earth globe in the center, with simple continents, a small leaf near it. SPRITE.
18. `[ui/month_5.png, 256x256, przezroczyste]` May badge: round soft mint disc with a white lily-of-the-valley bell and two green leaves in the center. SPRITE.
19. `[ui/month_6.png, 256x256, przezroczyste]` June badge: round golden-yellow disc with a magical glowing fern flower in the center, a few sparkles around it. SPRITE.
20. `[ui/month_7.png, 256x256, przezroczyste]` July badge: round bright orange-yellow disc with a cheerful yellow sun wearing dark sunglasses in the center. SPRITE.
21. `[ui/month_8.png, 256x256, przezroczyste]` August badge: round deep blue night disc with a golden shooting star with a bright tail in the center. SPRITE.
22. `[ui/month_9.png, 256x256, przezroczyste]` September badge: round light-orange disc with a small school bell and a brown chestnut with a spiky green husk in the center. SPRITE.
23. `[ui/month_10.png, 256x256, przezroczyste]` October badge: round dark-orange disc with a friendly smiling orange pumpkin with a green stalk in the center. SPRITE.
24. `[ui/month_11.png, 256x256, przezroczyste]` November badge: round warm brown-red disc with a falling golden leaf and a small candle-wax heart in the center. SPRITE.
25. `[ui/month_12.png, 256x256, przezroczyste]` December badge: round deep-red disc with a big golden Christmas star in the center, a few tiny sparkles. SPRITE.

---

## Wydarzenia i efekty (`assets/sprites/ui/`), 256x256, przezroczyste

Reguła: **SPRITE**. Obiekty bez twarzy, chyba że opis mówi inaczej.

26. `[ui/mixing.png, 256x256, przezroczyste]` two small glowing event cards or potion bottles, one pink and one blue, swirling together into one bright purple glowing potion with a small curved arrow between them. SPRITE.
27. `[ui/snow_cover.png, 256x256, przezroczyste]` a top-down view of a soft white snow drift covering a garden tile: a rounded, uneven snow mound with a light-blue shade on one side, a few small snowflakes, organic irregular edges, the rest of the image transparent. It is an overlay on a tile. SPRITE, no ground.
28. `[ui/puddle.png, 256x256, przezroczyste]` a top-down view of a flat blue water puddle: an irregular ellipse with a darker blue rim, a light highlight, and one tiny ripple ring, the rest of the image transparent. SPRITE, no ground.
29. `[ui/falling_star.png, 256x256, przezroczyste]` a small golden shooting star with a bright yellow-white glow and a short sparkly tail, shaped to be easy to tap. SPRITE.
30. `[ui/firefly.png, 256x256, przezroczyste]` a small cute firefly: a round black-and-yellow-green body with a glowing lime-yellow lower abdomen, tiny transparent-looking wings, a soft yellow glow halo around it. No face. SPRITE.
31. `[ui/pumpkin_flash.png, 256x256, przezroczyste]` a bright orange starburst flash: spiky rays in orange and yellow around a hot yellow-white center, an energetic burst, no face. SPRITE.
32. `[ui/snowball.png, 256x256, przezroczyste]` a round white snowball with a light-blue shade, a bumpy snowy surface, two or three tiny sparkles. No face. SPRITE.
33. `[ui/disguise_mask.png, 256x256, przezroczyste]` a colorful party carnival mask with two eye holes, a purple and gold design, small feathers on one side, a ribbon tie at the back, the mask itself has no face features. SPRITE.
34. `[ui/fortune_ball.png, 256x256, przezroczyste]` a shiny crystal fortune ball on a small wooden stand, with a soft purple-blue swirl of light inside and a few small sparkles. No face. SPRITE.
35. `[ui/snail.png, 256x256, przezroczyste]` a garden snail in side view, facing RIGHT: a round brown-orange spiral shell, a soft green body, two eye stalks with round black eyes and white highlights, a friendly, slightly mischievous expression. SPRITE.
36. `[ui/pigeon.png, 256x256, przezroczyste]` a cartoon pigeon flying in side view, facing RIGHT: grey-blue feathers with a shiny green neck, orange feet tucked up, wings spread, carrying a small brown parcel tied with string in its claws. Cute face with a round eye. SPRITE.
37. `[ui/parcel.png, 256x256, przezroczyste]` a small brown cardboard parcel seen from above, tied with a red string in a cross and a small bow, with a blank beige paper label (no text) on top. Fits a single garden tile. SPRITE.
38. `[ui/shade.png, 256x256, przezroczyste]` a soft semi-transparent tree or cloud shadow blob: a dark green-grey, rounded, soft-edged patch with NO outline and NO sharp edges, about 40% opacity, no highlights, no face. It must repeat seamlessly vertically, so its top and bottom edges match. SPRITE, no outline, no ground.
