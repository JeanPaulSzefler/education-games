# Polecenia do wygenerowania grafik — Junk vs Plants (część 9)

Grafiki do wersji 1.3.0: plansza z 10. kolumną, pasek fal, sklep, mini-gry i gry edukacyjne. Lista plików, rozmiarów i tła jest w `zadania/ZADANIE_10_GRAFIKI_9.md`. Do czasu ich dodania gra rysuje zastępstwa w kodzie, więc każdą grafikę można dodać osobno.

**Jak używać:** wklej do generatora wspólny styl i blok jednej sekcji. Jako wzoru stylu dołącz `assets/sprites/plants/cactus.png`. Dla monet w sklepie dołącz też `assets/sprites/ui/plant_coin.png`. Generator ma zwracać po jednej grafice; pisz „next”, aż dostaniesz wszystkie z bloku. Zapis plików: `zadania/ZADANIE_10_GRAFIKI_9.md`.

Każdy blok zaczyna się od reguły tła (pełne albo przezroczyste). Ścieżka w nawiasie kwadratowym to miejsce zapisu pliku.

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
- no text, no letters, no numbers, no logos, no watermark
- objects have NO face and NO eyes unless an item says otherwise
```

## Reguła tła: SPRITE (przezroczyste)

```
SPRITE, differs from the shared style in these ways: fully TRANSPARENT background
(PNG with alpha), the subject centered and filling about 85-90% of the image,
no ground, no drop shadow, readable when shown at about 48-64 px.
```

## Reguła tła: SCENE (pełne)

```
SCENE or TILE, differs from the shared style in these ways: a full image with NO
transparency, filling the whole frame edge to edge. Outlines on background shapes
are thinner than on characters. The game draws white text, cards and buttons on
top of it, so keep it medium-dark, calm and slightly muted. No characters unless
the item says so.
```

---

## Plansza i interfejs (`assets/sprites/ui/`)

Reguła: **SPRITE** dla 1, 3, 4, 5 oraz **SCENE/TILE** dla 2 (patrz niżej).

1. `[ui/shovel.png, 512x512, przezroczyste]` a sturdy garden shovel seen at a diagonal: a wooden handle with a light brown grip, a silver metal blade with a small shine highlight, chunky friendly shape, icon style. SPRITE.
2. `[ui/safe_path_tile.png, 512x512, pełne, do kafelkowania]` top-down view of a square gravel garden path tile: small light-grey and beige pebbles with darker grey shade, a few tiny brown dirt specks, flat cartoon texture, calm and low-contrast, edges that tile seamlessly, no plants, no objects, no shadows. SCENE/TILE.
3. `[ui/wave_flag.png, 256x256, przezroczyste]` a small flag on a thin wooden pole: a red pennant with a white highlight and a small gold ball on top of the pole. SPRITE.
4. `[ui/wave_boss.png, 256x256, przezroczyste]` a small round junk-monster boss head icon: a grey-purple crumpled tin-can head with a jagged mouth full of teeth, two angry yellow eyes with black pupils, a small dented bottle cap on top. Cute-scary, not too frightening. SPRITE.
5. `[ui/wave_head.png, 256x256, przezroczyste]` a small cute junk-creature head: a round green plastic-bottle-cap creature with two big round eyes with white highlights, a small smile, and a crumpled paper scrap on top like hair. SPRITE.

---

## Sklep (`assets/sprites/ui/`), opcjonalne

Kod tych plików jeszcze nie wczytuje. Wygeneruj je tylko, jeśli chcesz mieć gotowe grafiki na później.

6. `[ui/coin_stack.png, 256x256, przezroczyste]` a neat stack of three round plant coins, gold with a small green leaf emblem on each, slightly offset, same style as the existing plant coin. SPRITE.
7. `[ui/coin_bag.png, 256x256, przezroczyste]` a small cloth bag full of plant coins, tied at the top with a string, golden coins peeking out of the opening, same coin style as the plant coins. SPRITE.
8. `[ui/best_offer_ribbon.png, 512x256, przezroczyste]` a wide ribbon banner with two curled tails, bright orange-red, with a golden star-shaped badge in the middle. The banner is empty: no text, no letters, no numbers. SPRITE.

---

## Dodatki: mini-gry (`assets/sprites/minigames/`)

### Uderzanie (`whack/`)

9. `[whack/bed.png, 1000x640, pełne]` top-down garden bed: rich dark brown soil with a 3x3 grid of nine round dark holes, evenly spaced, a green grass edge around the bed, a few small pebbles, calm and simple, the holes clearly visible, no characters. SCENE/TILE.
10. `[whack/trash_can.png, 150x150, przezroczyste]` an angry metal trash can monster popping out of a hole: a grey dented can with two big angry eyes, a frown, a small lid on top, arms up. SPRITE.
11. `[whack/trash_bottle.png, 150x150, przezroczyste]` an angry green plastic bottle monster popping out of a hole: angry eyes, a frown, a bottle cap as its head top. SPRITE.
12. `[whack/trash_bag.png, 150x150, przezroczyste]` an angry crumpled black plastic bag monster popping out of a hole: angry eyes, a frown, a knot on top like hair. SPRITE.
13. `[whack/bee.png, 150x150, przezroczyste]` a friendly cartoon bee facing the viewer, smiling, yellow and black stripes, tiny wings, big round eyes with white highlights. SPRITE.
14. `[whack/worm.png, 150x150, przezroczyste]` a smiling pink earthworm poking out of soil, big round eyes with highlights, a happy smile, segmented body. SPRITE.

### Wężyk z winorośli (`vine_snake/`)

15. `[vine_snake/grass.png, 48x48, pełne]` a square seamless top-down grass tile: bright green with flat darker green blades and tiny lighter highlights, edges that tile seamlessly. SCENE/TILE.
16. `[vine_snake/stone.png, 48x48, przezroczyste]` a grey rounded stone seen from above, darker grey shade and a light highlight, no face. SPRITE.
17. `[vine_snake/drop.png, 48x48, przezroczyste]` a shiny blue water drop, teardrop shape, white highlight. SPRITE.
18. `[vine_snake/vine_head.png, 48x48, przezroczyste]` a green vine snake head seen from above, facing right, big round eyes with white highlights, a friendly smile. SPRITE.
19. `[vine_snake/vine_body.png, 48x48, przezroczyste]` a round green vine segment seen from above, flat green with one darker stripe, round cel shading, no face. SPRITE.

### Śpiewające kwiaty (`singing_flowers/`)

20. `[singing_flowers/flower_0.png, 230x230, przezroczyste]` a cute red flower head with round petals and a singing face: an open mouth and small music notes beside it. SPRITE.
21. `[singing_flowers/flower_1.png, 230x230, przezroczyste]` the same singing flower head in orange petals. SPRITE.
22. `[singing_flowers/flower_2.png, 230x230, przezroczyste]` the same singing flower head in yellow petals. SPRITE.
23. `[singing_flowers/flower_3.png, 230x230, przezroczyste]` the same singing flower head in blue petals. SPRITE.
24. `[singing_flowers/flower_4.png, 230x230, przezroczyste]` the same singing flower head in purple petals. SPRITE.
25. `[singing_flowers/flower_5.png, 230x230, przezroczyste]` the same singing flower head in pink petals. SPRITE.
26. `[singing_flowers/bg.png, 1280x720, pełne]` a sunny meadow with soft green grass, a few light clouds at the top, calm and low-contrast middle area, no characters. SCENE/TILE.

### Różnice w ogrodzie (`differences/`)

27. `[differences/bg.png, 590x540, pełne]` a garden scene: blue sky at the top, a wooden fence across the upper third of the image, green grass below, simple bright cartoon, calm. SCENE/TILE.
28. `[differences/mark.png, 110x110, przezroczyste]` a thick yellow circle outline highlight ring, transparent inside, slightly glowing edge. SPRITE.

### Pszczoła w locie (`bee_flight/`)

29. `[bee_flight/bee.png, 72x72, przezroczyste]` a cartoon bee flying in side view, facing right, yellow and black stripes, tiny wings, a smiling eye. SPRITE.
30. `[bee_flight/nectar.png, 44x44, przezroczyste]` a golden drop of nectar, round glossy drop with a white highlight. SPRITE.
31. `[bee_flight/branch.png, 96x256, przezroczyste]` a vertical tree branch with brown wood and green leaves at its top end, transparent around it. SPRITE.
32. `[bee_flight/web.png, 96x256, przezroczyste]` a vertical spider web strand hanging from the top, thin grey web lines, a small cute black spider in the middle, mostly transparent. SPRITE.

### Łóżka z klocków (`bed_blocks/`)

33. `[bed_blocks/board.png, 512x512, pełne]` a square wooden-framed soil board seen from above: dark brown soil with a few small clumps, a frame edge in lighter wood. SCENE/TILE.
34. `[bed_blocks/block.png, 64x64, przezroczyste]` a rounded square tile, light grey-white with a soft shade and a small gloss highlight. Neutral white so the game can tint it. SPRITE.

### Donice w wieży (`pot_tower/`)

35. `[pot_tower/pot.png, 280x140, przezroczyste]` a terracotta flower pot seen from the side, wider than tall, orange-brown with a darker rim and a light highlight, no plant. SPRITE.
36. `[pot_tower/plant.png, 64x64, przezroczyste]` a small green sprout with two leaves, cute, no face. SPRITE.

### Rzut nasionkiem (`seed_throw/`)

37. `[seed_throw/seed.png, 48x48, przezroczyste]` a plump brown seed with a tiny green sprout leaf. SPRITE.
38. `[seed_throw/pot.png, 120x70, przezroczyste]` a terracotta pot seen from the side, orange-brown, a little wider than tall. SPRITE.
39. `[seed_throw/slingshot.png, 120x200, przezroczyste]` a wooden Y-shaped slingshot with a red elastic band. SPRITE.

### Nasionko do drzewa (`seed_to_tree/`)

40. `[seed_to_tree/stage1.png, 130x130, przezroczyste]` a single plump brown seed, teardrop shape. SPRITE.
41. `[seed_to_tree/stage2.png, 130x130, przezroczyste]` a small sprout with two leaves coming out of soil. SPRITE.
42. `[seed_to_tree/stage3.png, 130x130, przezroczyste]` a young sapling with a thin trunk and a few leaves. SPRITE.
43. `[seed_to_tree/stage4.png, 130x130, przezroczyste]` a small plant with a single pink flower. SPRITE.
44. `[seed_to_tree/stage5.png, 130x130, przezroczyste]` a round green bush with a few pink blossoms. SPRITE.
45. `[seed_to_tree/stage6.png, 130x130, przezroczyste]` a full green tree with a round crown and a brown trunk. SPRITE.
46. `[seed_to_tree/stage7.png, 130x130, przezroczyste]` a golden tree: the same tree as stage 6 with a shiny golden crown and two small golden sparkles. SPRITE.

### Rury i podlewanie (`pipes/`)

47. `[pipes/barrel.png, 130x130, przezroczyste]` a blue water barrel seen from above with an open top and a small water surface. SPRITE.
48. `[pipes/plant_dry.png, 130x130, przezroczyste]` a wilted, drooping green plant with brown leaves, seen from above, sad look without a face. SPRITE.
49. `[pipes/plant_wet.png, 130x130, przezroczyste]` a healthy blooming plant with a pink flower, seen from above. SPRITE.

### Żaba skacze (`frog_jump/`)

50. `[frog_jump/frog.png, 64x64, przezroczyste]` a top-down green frog sitting, round body, big eyes on top with white highlights. SPRITE.
51. `[frog_jump/lily_pad.png, 130x76, przezroczyste]` a round green lily pad seen from above with a small notch, a little wider than tall. SPRITE.
52. `[frog_jump/fly.png, 36x36, przezroczyste]` a tiny cute black fly with transparent wings. SPRITE.

### Warzywne sudoku (`veggie_sudoku/`)

53. `[veggie_sudoku/veg0.png, 256x256, przezroczyste]` a cute cartoon carrot, centered, no face. SPRITE.
54. `[veggie_sudoku/veg1.png, 256x256, przezroczyste]` a cute cartoon tomato, centered, no face. SPRITE.
55. `[veggie_sudoku/veg2.png, 256x256, przezroczyste]` a cute cartoon cucumber, centered, no face. SPRITE.
56. `[veggie_sudoku/veg3.png, 256x256, przezroczyste]` a cute cartoon eggplant, centered, no face. SPRITE.
57. `[veggie_sudoku/veg4.png, 256x256, przezroczyste]` a cute cartoon red pepper, centered, no face. SPRITE.
58. `[veggie_sudoku/veg5.png, 256x256, przezroczyste]` a cute cartoon pumpkin, centered, no face. SPRITE.

### Cztery w rzędzie (`four_row/`)

59. `[four_row/flower.png, 68x68, przezroczyste]` a pink cartoon flower token seen from above, round with petals. SPRITE.
60. `[four_row/trash.png, 68x68, przezroczyste]` a grey crushed tin-can token seen from above, dented. SPRITE.

### Połącz kwiaty (`connect_flowers/`)

61. `[connect_flowers/flower_0.png, 256x256, przezroczyste]` a single round flower head, one color: red. SPRITE.
62. `[connect_flowers/flower_1.png, 256x256, przezroczyste]` a single round flower head, one color: blue. SPRITE.
63. `[connect_flowers/flower_2.png, 256x256, przezroczyste]` a single round flower head, one color: green. SPRITE.
64. `[connect_flowers/flower_3.png, 256x256, przezroczyste]` a single round flower head, one color: yellow. SPRITE.
65. `[connect_flowers/flower_4.png, 256x256, przezroczyste]` a single round flower head, one color: orange. SPRITE.
66. `[connect_flowers/flower_5.png, 256x256, przezroczyste]` a single round flower head, one color: purple. SPRITE.
67. `[connect_flowers/flower_6.png, 256x256, przezroczyste]` a single round flower head, one color: cyan. SPRITE.
68. `[connect_flowers/flower_7.png, 256x256, przezroczyste]` a single round flower head, one color: pink. SPRITE.
69. `[connect_flowers/flower_8.png, 256x256, przezroczyste]` a single round flower head, one color: brown. SPRITE.

All nine flowers: same shape and size, clearly different colors, no face, no stems.

### Taczka (`wheelbarrow/`)

70. `[wheelbarrow/wheelbarrow.png, 110x90, przezroczyste]` a red wheelbarrow in side view, facing right, filled with green vegetables. SPRITE.
71. `[wheelbarrow/stone.png, 56x46, przezroczyste]` a grey rock, rounded, with a light highlight. SPRITE.
72. `[wheelbarrow/puddle.png, 110x16, przezroczyste]` a flat blue water puddle, an ellipse with a light highlight. SPRITE.
73. `[wheelbarrow/branch.png, 130x70, przezroczyste]` a hanging tree branch with brown wood and green leaves at one end. SPRITE.
74. `[wheelbarrow/veg_0.png, 38x38, przezroczyste]` a small cartoon carrot, no face. SPRITE.
75. `[wheelbarrow/veg_1.png, 38x38, przezroczyste]` a small cartoon tomato, no face. SPRITE.
76. `[wheelbarrow/veg_2.png, 38x38, przezroczyste]` a small cartoon cabbage, no face. SPRITE.

### Rytm ogrodu (`garden_rhythm/`)

77. `[garden_rhythm/flower_0.png, 140x140, przezroczyste]` a cute pink lane flower, round petals, no face. SPRITE.
78. `[garden_rhythm/flower_1.png, 140x140, przezroczyste]` a cute yellow lane flower, round petals, no face. SPRITE.
79. `[garden_rhythm/flower_2.png, 140x140, przezroczyste]` a cute blue lane flower, round petals, no face. SPRITE.
80. `[garden_rhythm/flower_3.png, 140x140, przezroczyste]` a cute purple lane flower, round petals, no face. SPRITE.
81. `[garden_rhythm/drop_0.png, 70x70, przezroczyste]` a pink glossy drop, the same color as flower_0. SPRITE.
82. `[garden_rhythm/drop_1.png, 70x70, przezroczyste]` a yellow glossy drop, the same color as flower_1. SPRITE.
83. `[garden_rhythm/drop_2.png, 70x70, przezroczyste]` a blue glossy drop, the same color as flower_2. SPRITE.
84. `[garden_rhythm/drop_3.png, 70x70, przezroczyste]` a purple glossy drop, the same color as flower_3. SPRITE.

---

## Gry edukacyjne (`assets/sprites/minigames/`)

### Rozkładanie śmieci (`decompose/`), 70x70, przezroczyste

85. `[decompose/banana_peel.png]` a yellow banana peel, no face. SPRITE.
86. `[decompose/newspaper.png]` a folded newspaper with grey lines and a small picture, no real letters. SPRITE.
87. `[decompose/apple_core.png]` a red apple core with a short stalk. SPRITE.
88. `[decompose/tshirt.png]` a folded colorful cotton T-shirt. SPRITE.
89. `[decompose/stick.png]` a brown wooden stick with a small bark texture in flat shades. SPRITE.
90. `[decompose/food_tin.png]` an open food tin can with the lid bent up. SPRITE.
91. `[decompose/plastic_bag.png]` a crumpled thin plastic shopping bag, light blue. SPRITE.
92. `[decompose/drink_can.png]` a red and silver drink can, slightly dented. SPRITE.
93. `[decompose/plastic_bottle.png]` an empty clear plastic bottle with a blue cap, slightly crushed. SPRITE.
94. `[decompose/diaper.png]` a rolled-up used disposable diaper, clean-looking, no dirt shown. SPRITE.
95. `[decompose/glass_bottle.png]` an empty green glass bottle. SPRITE.

### Kiedy co wyrośnie (`when_grows/`), 110x110, przezroczyste

Each item is one plant or fruit in the same style, centered, no face.

96. `[when_grows/tulip.png]` a red tulip with a green stem and two leaves. SPRITE.
97. `[when_grows/asparagus.png]` a bundle of green asparagus spears with tiny tips. SPRITE.
98. `[when_grows/radish.png]` a pink-red radish with a green leafy top. SPRITE.
99. `[when_grows/dandelion.png]` a yellow dandelion flower with a fluffy white seed head. SPRITE.
100. `[when_grows/lily_valley.png]` a small sprig of white lily-of-the-valley bells with green leaves. SPRITE.
101. `[when_grows/strawberry.png]` a red strawberry with a green leafy top and tiny seeds. SPRITE.
102. `[when_grows/cherry.png]` two shiny red cherries on a stem with a green leaf. SPRITE.
103. `[when_grows/watermelon.png]` a slice of watermelon with a green rind and red flesh, black seeds. SPRITE.
104. `[when_grows/sunflower.png]` a large yellow sunflower with a brown center and green leaves. SPRITE.
105. `[when_grows/raspberry.png]` a small cluster of red raspberries with a green leaf. SPRITE.
106. `[when_grows/pumpkin.png]` an orange pumpkin with a green stalk. SPRITE.
107. `[when_grows/apple.png]` a red apple with a green leaf and a small stalk. SPRITE.
108. `[when_grows/mushrooms.png]` a small group of two red mushrooms with white spots. SPRITE.
109. `[when_grows/chestnut.png]` a brown chestnut in a spiky green shell, half open. SPRITE.
110. `[when_grows/holly.png]` a sprig of holly with dark green spiky leaves and three red berries. SPRITE.
111. `[when_grows/mistletoe.png]` a sprig of mistletoe with white berries and green leaves. SPRITE.

### Oszczędzanie energii (`save_energy/`), 300x190, pełne

Each pair is two simple scenes in the same style, drawn with the same composition. `_a` shows saving (a green check mark in one corner is allowed), `_b` shows wasting (a small red mark in one corner is allowed). No text.

112. `[save_energy/shower_a.png]` a short shower: a person under a gentle shower with a few water drops, a small timer clock. SCENE/TILE.
113. `[save_energy/shower_b.png]` a full bath overflowing with water, the faucet running at full power. SCENE/TILE.
114. `[save_energy/teeth_a.png]` a person brushing teeth at a sink with the tap turned off, a cup of water ready. SCENE/TILE.
115. `[save_energy/teeth_b.png]` a person brushing teeth at a sink with the tap running and water flowing. SCENE/TILE.
116. `[save_energy/light_a.png]` a room with the light switched off, a person leaving through the door. SCENE/TILE.
117. `[save_energy/light_b.png]` an empty room with the ceiling light glowing. SCENE/TILE.
118. `[save_energy/washer_a.png]` a full washing machine with a pile of clothes, a neat load. SCENE/TILE.
119. `[save_energy/washer_b.png]` a washing machine running with only one sock inside. SCENE/TILE.
120. `[save_energy/lid_a.png]` a pot with a lid on, a little steam rising from the lid. SCENE/TILE.
121. `[save_energy/lid_b.png]` a pot without a lid on a stove, heat clouds escaping. SCENE/TILE.
122. `[save_energy/led_a.png]` a modern LED bulb glowing softly, a small leaf icon beside it. SCENE/TILE.
123. `[save_energy/led_b.png]` an old warm bulb with big heat clouds around it. SCENE/TILE.
124. `[save_energy/charger_a.png]` a phone charger unplugged from a wall socket. SCENE/TILE.
125. `[save_energy/charger_b.png]` a charger left plugged in to a wall socket with no phone attached. SCENE/TILE.
126. `[save_energy/evening_a.png]` a person watering a garden in the cool evening, a moon in the sky. SCENE/TILE.
127. `[save_energy/evening_b.png]` a person watering a garden at midday under a hot sun, dry soil around. SCENE/TILE.
128. `[save_energy/barrel_a.png]` a rain barrel under a roof gutter collecting rainwater, a watering can nearby. SCENE/TILE.
129. `[save_energy/barrel_b.png]` a garden tap running with water flowing onto the path. SCENE/TILE.
130. `[save_energy/leak_a.png]` a tap that is fixed and not dripping, a dry sink. SCENE/TILE.
131. `[save_energy/leak_b.png]` a dripping tap with drops falling into a small puddle. SCENE/TILE.
132. `[save_energy/tv_a.png]` a living room with the TV switched off and an empty sofa. SCENE/TILE.
133. `[save_energy/tv_b.png]` a TV switched on in an empty room, bright screen, nobody watching. SCENE/TILE.
134. `[save_energy/fridge_a.png]` a fridge with the door closed, a small thermometer icon. SCENE/TILE.
135. `[save_energy/fridge_b.png]` a fridge with the door open and cold air spilling out. SCENE/TILE.
136. `[save_energy/dishwasher_a.png]` a full dishwasher with many dishes inside. SCENE/TILE.
137. `[save_energy/dishwasher_b.png]` a dishwasher running with only one plate inside. SCENE/TILE.
138. `[save_energy/window_a.png]` a closed window with a heater switched on in the room, a small heat icon. SCENE/TILE.
139. `[save_energy/window_b.png]` an open window with a heater switched on, heat drifting out of the window. SCENE/TILE.
140. `[save_energy/daylight_a.png]` a person reading a book next to a sunny window, no lamp on. SCENE/TILE.
141. `[save_energy/daylight_b.png]` a lamp switched on in a room full of sunshine. SCENE/TILE.
142. `[save_energy/bucket_a.png]` a person washing a bicycle with a bucket of water, a sponge in hand. SCENE/TILE.
143. `[save_energy/bucket_b.png]` a garden hose running full force onto a bicycle, water spreading on the ground. SCENE/TILE.
144. `[save_energy/veg_a.png]` a watering can being filled with rinse water from washing vegetables, plants nearby. SCENE/TILE.
145. `[save_energy/veg_b.png]` a sink with water running down the drain after washing vegetables. SCENE/TILE.
146. `[save_energy/pc_a.png]` a computer switched off, a moon on the window. SCENE/TILE.
147. `[save_energy/pc_b.png]` a computer left switched on all night, a moon on the window, a bright screen. SCENE/TILE.
148. `[save_energy/wash30_a.png]` a washing machine dial set to 30 degrees, clothes inside. SCENE/TILE.
149. `[save_energy/wash30_b.png]` a washing machine dial set to 90 degrees, steam rising from it. SCENE/TILE.
150. `[save_energy/kettle_a.png]` a kettle with just enough water for one cup of tea, a single cup. SCENE/TILE.
151. `[save_energy/kettle_b.png]` a kettle filled to the top for one cup of tea, water spilling over the lid. SCENE/TILE.

### Ogród w liczbach (`garden_math/`), 1280x720, pełne

152. `[garden_math/bg.png]` a bright garden backdrop: soft blue sky, light green grass, small flowers in the corners, a calm middle area, no characters. SCENE/TILE.

---

## Część B — rośliny sezonowe i nowe wydarzenia (do uzupełnienia)

Ta część zostanie dopisana później, w tym samym zadaniu. Nie generuj nic z tej sekcji, dopóki nie pojawi się tutaj treść.
