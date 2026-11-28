class_name LevelData
extends RefCounted

# Kazdy poziom to lista fal, kazda fala to lista {type, row} (type = indeks w
# ENEMY_TYPES w main.gd). "boss" to indeks w BossData.TYPES, -1 = bez bossa,
# spawnowany po ostatniej fali; "boss_hp_multiplier" mnozy jego HP (domyslnie 1.0).
# "cactus_water_multiplier" mnozy odstep czasu miedzy kroplami z Kaktusa
# (domyslnie 1.0). "blocked_tiles" to pola, na ktorych nie mozna sadzic.
# "junk_pile_waves" (od poziomu 7, kiedy dochodza Pnacza) to indeksy fal, na
# poczatku ktorych na planszy pojawia sie nowa kupka smieci - z kazdej kupki
# na starcie kazdej kolejnej fali wychodzi jeden wrog (patrz main.gd).
#
# TWARDA ZASADA: 1. fala kazdego poziomu ma najwyzej 4 wrogow (i nigdy nie
# ma w niej nowej kupki smieci - "junk_pile_waves" zaczyna sie od 1). main.gd
# i tak przycina 1. fale do MAX_FIRST_WAVE_ENEMIES, ale dane maja to spelniac.
#
# Ponizej sa plansze bazowe; kazda daje dwa poziomy sciezki (patrz _build_levels).
#
# Zasada ukladania fal: liczba wrogow w zwyklych falach rosnie lagodnie z
# poziomem (poz. 1: 1-3 na fale, poz. 17: 5-8 na fale, poz. 28: 7-11).
# Ostatnia fala na kazdym poziomie jest zawsze najwieksza: bez bossa - ok. 2x
# (od poz. 18: ok. 1,6x) tyle wrogow co najwieksza z wczesniejszych fal; z
# bossem - ok. 1,3x tyle (boss i tak domyka finał).
# Uwaga: od 3. fali wzwyz main.gd doklada do kazdej fali dodatkowych wrogow
# (EXTRA_ENEMIES_FROM_WAVE_3), wiec realnie sa one ok. 2x wieksze niz tutaj.
# Gra zespolowa ponizej pierwszego poziomu z bossem: slabszy boss.
const TEAM_FIRST_FULL_BOSS_LEVEL := 5
const TEAM_EARLY_BOSS_HP := 0.6

# Plansze po Sercu Gory Smieci, dodane razem z Megakaktusem (poziomy 57-60).
const EXTRA_BOARDS := [
	{"name": "Krater Smieci", "place": 28, "from": 26, "extra": 2, "boss": -1, "cactus_water_multiplier": 1.62},
	{"name": "Szczyt Gory Smieci", "place": 29, "from": 27, "extra": 2, "boss": 3, "boss_hp_multiplier": 2.4, "cactus_water_multiplier": 1.64},
]

const BASE_LEVELS := [
	{
		"name": "Poziom 1 - Podworko",
		"boss": -1,
		"cactus_water_multiplier": 1.0,
		"waves": [
			[{"type": 0, "row": 2}],
			[{"type": 0, "row": 1}, {"type": 1, "row": 3}],
			[{"type": 1, "row": 2}, {"type": 0, "row": 3}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 0, "row": 2}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 2 - Park",
		"boss": -1,
		"cactus_water_multiplier": 1.0,
		"waves": [
			[{"type": 0, "row": 1}, {"type": 0, "row": 3}],
			[{"type": 1, "row": 2}, {"type": 1, "row": 0}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 2}, {"type": 0, "row": 4}],
			[{"type": 1, "row": 1}, {"type": 0, "row": 2}, {"type": 1, "row": 3}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 0, "row": 2}, {"type": 1, "row": 2}, {"type": 0, "row": 3}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 3 - Wysypisko",
		"boss": 0,
		"cactus_water_multiplier": 1.0,
		"waves": [
			[{"type": 1, "row": 0}, {"type": 1, "row": 4}],
			[{"type": 0, "row": 1}, {"type": 0, "row": 3}],
			[{"type": 2, "row": 2}, {"type": 1, "row": 1}, {"type": 0, "row": 3}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 2}, {"type": 0, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 0, "row": 1}, {"type": 2, "row": 3}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 4 - Sortownia Odpadow",
		"boss": -1,
		"cactus_water_multiplier": 1.0,
		"waves": [
			[{"type": 0, "row": 1}, {"type": 1, "row": 3}],
			[{"type": 1, "row": 0}, {"type": 0, "row": 2}, {"type": 1, "row": 4}],
			[{"type": 2, "row": 2}, {"type": 0, "row": 0}, {"type": 1, "row": 1}],
			[{"type": 1, "row": 2}, {"type": 0, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 0, "row": 2}, {"type": 1, "row": 3}, {"type": 0, "row": 4}],
		],
	},
	{
		"name": "Poziom 5 - Skladowisko",
		"boss": -1,
		"cactus_water_multiplier": 1.0,
		"waves": [
			[{"type": 0, "row": 0}, {"type": 1, "row": 4}],
			[{"type": 1, "row": 1}, {"type": 0, "row": 2}, {"type": 1, "row": 3}],
			[{"type": 2, "row": 2}, {"type": 0, "row": 1}, {"type": 1, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 0, "row": 3}, {"type": 1, "row": 2}],
			[{"type": 0, "row": 0}, {"type": 2, "row": 1}, {"type": 1, "row": 2}, {"type": 0, "row": 4}],
		],
	},
	{
		# Gabka (typ 3, kradnie krople wody) pojawia sie od tego poziomu.
		"name": "Poziom 6 - Plac Zabaw",
		"boss": 1,
		"cactus_water_multiplier": 1.1,
		"waves": [
			[{"type": 0, "row": 0}, {"type": 1, "row": 2}, {"type": 3, "row": 4}],
			[{"type": 1, "row": 1}, {"type": 0, "row": 3}, {"type": 2, "row": 2}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 3, "row": 2}, {"type": 1, "row": 4}],
			[{"type": 2, "row": 1}, {"type": 0, "row": 2}, {"type": 1, "row": 3}, {"type": 3, "row": 0}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 2}, {"type": 0, "row": 3}, {"type": 2, "row": 3}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 7 - Ogrodki Dzialkowe",
		"boss": -1,
		"cactus_water_multiplier": 1.1,
		"junk_pile_waves": [1, 3],
		"waves": [
			[{"type": 0, "row": 1}, {"type": 1, "row": 3}, {"type": 3, "row": 2}],
			[{"type": 2, "row": 2}, {"type": 1, "row": 0}, {"type": 0, "row": 4}],
			[{"type": 1, "row": 1}, {"type": 3, "row": 0}, {"type": 0, "row": 2}, {"type": 1, "row": 4}],
			[{"type": 2, "row": 1}, {"type": 0, "row": 0}, {"type": 1, "row": 3}, {"type": 3, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 0, "row": 1}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 8 - Brzeg Rzeki",
		"boss": -1,
		"cactus_water_multiplier": 1.2,
		"blocked_tiles": [[5, 2]],
		"waves": [
			[{"type": 0, "row": 0}, {"type": 3, "row": 2}, {"type": 1, "row": 4}],
			[{"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 0, "row": 3}, {"type": 3, "row": 4}],
			[{"type": 0, "row": 1}, {"type": 1, "row": 2}, {"type": 3, "row": 0}, {"type": 2, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 1, "row": 1}, {"type": 0, "row": 3}, {"type": 3, "row": 3}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 2}, {"type": 0, "row": 3}, {"type": 2, "row": 3}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 9 - Parking",
		"boss": 2,
		"cactus_water_multiplier": 1.2,
		"junk_pile_waves": [2],
		"blocked_tiles": [[3, 1]],
		"waves": [
			[{"type": 0, "row": 1}, {"type": 3, "row": 3}, {"type": 1, "row": 0}],
			[{"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 0, "row": 4}, {"type": 3, "row": 0}],
			[{"type": 2, "row": 0}, {"type": 1, "row": 2}, {"type": 3, "row": 3}, {"type": 0, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 2, "row": 0}, {"type": 1, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 2}, {"type": 2, "row": 3}, {"type": 0, "row": 4}],
		],
	},
	{
		"name": "Poziom 10 - Targowisko",
		"boss": -1,
		"cactus_water_multiplier": 1.25,
		"junk_pile_waves": [2],
		"blocked_tiles": [[2, 0], [6, 3]],
		"waves": [
			[{"type": 0, "row": 0}, {"type": 1, "row": 2}, {"type": 3, "row": 4}],
			[{"type": 2, "row": 1}, {"type": 0, "row": 2}, {"type": 1, "row": 3}, {"type": 3, "row": 0}],
			[{"type": 1, "row": 0}, {"type": 3, "row": 1}, {"type": 0, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 1}, {"type": 2, "row": 2}, {"type": 1, "row": 3}, {"type": 3, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 0, "row": 1}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 2}, {"type": 0, "row": 3}, {"type": 2, "row": 3}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 11 - Dworzec",
		"boss": -1,
		"cactus_water_multiplier": 1.25,
		"junk_pile_waves": [1, 3],
		"blocked_tiles": [[4, 1], [7, 3]],
		"waves": [
			[{"type": 0, "row": 2}, {"type": 1, "row": 4}, {"type": 3, "row": 0}],
			[{"type": 2, "row": 1}, {"type": 1, "row": 2}, {"type": 0, "row": 3}, {"type": 3, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 3, "row": 1}, {"type": 0, "row": 2}, {"type": 2, "row": 3}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 0, "row": 1}, {"type": 1, "row": 2}, {"type": 3, "row": 3}, {"type": 0, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 1}, {"type": 3, "row": 2}, {"type": 1, "row": 3}, {"type": 0, "row": 4}, {"type": 2, "row": 4}],
		],
	},
	{
		"name": "Poziom 12 - Port",
		"boss": 3,
		"cactus_water_multiplier": 1.3,
		"blocked_tiles": [[3, 0], [6, 3]],
		"waves": [
			[{"type": 0, "row": 0}, {"type": 1, "row": 2}, {"type": 2, "row": 3}, {"type": 3, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 3, "row": 1}, {"type": 0, "row": 2}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 1}, {"type": 1, "row": 2}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 0, "row": 1}, {"type": 1, "row": 3}, {"type": 3, "row": 3}, {"type": 0, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 2}, {"type": 1, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 2}, {"type": 0, "row": 2}, {"type": 2, "row": 3}, {"type": 3, "row": 3}, {"type": 1, "row": 4}, {"type": 0, "row": 4}],
		],
	},
	{
		"name": "Poziom 13 - Zlomowisko",
		"boss": -1,
		"cactus_water_multiplier": 1.3,
		"junk_pile_waves": [1, 3],
		"blocked_tiles": [[2, 0], [5, 2], [7, 4]],
		"waves": [
			[{"type": 0, "row": 1}, {"type": 1, "row": 3}, {"type": 2, "row": 0}, {"type": 3, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 3, "row": 2}, {"type": 0, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 0, "row": 2}, {"type": 1, "row": 2}, {"type": 3, "row": 3}, {"type": 0, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 2}, {"type": 1, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 1}, {"type": 3, "row": 2}, {"type": 0, "row": 2}, {"type": 1, "row": 3}, {"type": 2, "row": 4}, {"type": 3, "row": 4}],
		],
	},
	{
		"name": "Poziom 14 - Oczyszczalnia",
		"boss": -1,
		"cactus_water_multiplier": 1.35,
		"blocked_tiles": [[3, 0], [6, 2], [4, 4]],
		"waves": [
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 3}, {"type": 3, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 3, "row": 1}, {"type": 0, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 1}, {"type": 1, "row": 2}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 0, "row": 1}, {"type": 1, "row": 3}, {"type": 3, "row": 3}, {"type": 0, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 2}, {"type": 1, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 2}, {"type": 0, "row": 2}, {"type": 2, "row": 3}, {"type": 3, "row": 3}, {"type": 1, "row": 4}, {"type": 0, "row": 4}],
		],
	},
	{
		"name": "Poziom 15 - Hala Recyklingu",
		"boss": 4,
		"boss_hp_multiplier": 1.3,
		"cactus_water_multiplier": 1.35,
		"junk_pile_waves": [2],
		"blocked_tiles": [[1, 1], [5, 3], [8, 0]],
		"waves": [
			[{"type": 0, "row": 1}, {"type": 1, "row": 3}, {"type": 2, "row": 0}, {"type": 3, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 3, "row": 1}, {"type": 0, "row": 2}, {"type": 2, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 0, "row": 1}, {"type": 1, "row": 2}, {"type": 3, "row": 3}, {"type": 0, "row": 4}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 2}, {"type": 1, "row": 3}, {"type": 0, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 1}, {"type": 3, "row": 2}, {"type": 0, "row": 2}, {"type": 1, "row": 3}, {"type": 2, "row": 3}, {"type": 3, "row": 4}, {"type": 0, "row": 4}],
		],
	},
	{
		"name": "Poziom 16 - Stara Fabryka",
		"boss": -1,
		"cactus_water_multiplier": 1.4,
		"junk_pile_waves": [1, 2, 4],
		"blocked_tiles": [[2, 2], [5, 0], [7, 4]],
		"waves": [
			[{"type": 0, "row": 0}, {"type": 1, "row": 2}, {"type": 2, "row": 4}, {"type": 3, "row": 1}],
			[{"type": 1, "row": 0}, {"type": 3, "row": 1}, {"type": 0, "row": 2}, {"type": 2, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 1}, {"type": 3, "row": 2}, {"type": 0, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 0, "row": 1}, {"type": 1, "row": 2}, {"type": 3, "row": 3}, {"type": 2, "row": 3}, {"type": 0, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 2}, {"type": 1, "row": 3}, {"type": 0, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 2}, {"type": 0, "row": 2}, {"type": 2, "row": 3}, {"type": 3, "row": 3}, {"type": 1, "row": 4}, {"type": 0, "row": 4}, {"type": 2, "row": 4}],
		],
	},
	{
		"name": "Poziom 17 - Gora Smieci",
		"boss": -1,
		"cactus_water_multiplier": 1.4,
		"junk_pile_waves": [1, 3],
		"blocked_tiles": [[3, 1], [6, 3], [8, 0]],
		"waves": [
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 3, "row": 3}],
			[{"type": 1, "row": 0}, {"type": 3, "row": 1}, {"type": 0, "row": 2}, {"type": 2, "row": 3}, {"type": 1, "row": 4}, {"type": 0, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 2, "row": 1}, {"type": 1, "row": 2}, {"type": 3, "row": 2}, {"type": 0, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 2}, {"type": 1, "row": 3}, {"type": 0, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 1}, {"type": 3, "row": 2}, {"type": 0, "row": 2}, {"type": 1, "row": 3}, {"type": 2, "row": 3}, {"type": 3, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 2}, {"type": 0, "row": 2}, {"type": 2, "row": 3}, {"type": 3, "row": 3}, {"type": 1, "row": 4}, {"type": 0, "row": 4}],
		],
	},
	{
		"name": "Poziom 18 - Wysypisko Elektrosmieci",
		"boss": 0,
		"boss_hp_multiplier": 2.0,
		"cactus_water_multiplier": 1.42,
		"blocked_tiles": [[2, 1], [6, 3], [8, 0]],
		"junk_pile_waves": [2],
		"waves": [
			[{"type": 0, "row": 2}, {"type": 0, "row": 4}, {"type": 0, "row": 4}, {"type": 1, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 2, "row": 3}],
			[{"type": 2, "row": 0}, {"type": 2, "row": 0}, {"type": 3, "row": 2}, {"type": 2, "row": 4}, {"type": 1, "row": 4}, {"type": 0, "row": 4}],
			[{"type": 1, "row": 1}, {"type": 0, "row": 2}, {"type": 3, "row": 2}, {"type": 1, "row": 3}, {"type": 1, "row": 4}, {"type": 3, "row": 4}, {"type": 2, "row": 4}, {"type": 1, "row": 4}],
			[{"type": 0, "row": 1}, {"type": 1, "row": 1}, {"type": 0, "row": 1}, {"type": 2, "row": 2}, {"type": 0, "row": 2}, {"type": 2, "row": 2}, {"type": 0, "row": 2}, {"type": 0, "row": 3}, {"type": 1, "row": 3}],
			[{"type": 0, "row": 0}, {"type": 0, "row": 0}, {"type": 0, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 2}, {"type": 2, "row": 2}, {"type": 3, "row": 2}, {"type": 2, "row": 2}, {"type": 3, "row": 2}, {"type": 1, "row": 3}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 19 - Zatoka Plastiku",
		"boss": -1,
		"cactus_water_multiplier": 1.44,
		"blocked_tiles": [[3, 0], [5, 2], [7, 4]],
		"junk_pile_waves": [1, 2, 4],
		"waves": [
			[{"type": 1, "row": 2}, {"type": 0, "row": 3}, {"type": 1, "row": 4}, {"type": 3, "row": 4}],
			[{"type": 2, "row": 1}, {"type": 0, "row": 1}, {"type": 0, "row": 2}, {"type": 0, "row": 4}, {"type": 0, "row": 4}],
			[{"type": 3, "row": 0}, {"type": 3, "row": 0}, {"type": 2, "row": 1}, {"type": 0, "row": 1}, {"type": 1, "row": 2}, {"type": 1, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 1, "row": 0}, {"type": 1, "row": 0}, {"type": 3, "row": 2}, {"type": 2, "row": 3}, {"type": 3, "row": 4}, {"type": 1, "row": 4}, {"type": 2, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 0, "row": 2}, {"type": 1, "row": 2}, {"type": 1, "row": 2}, {"type": 3, "row": 3}, {"type": 1, "row": 3}, {"type": 0, "row": 4}, {"type": 0, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 3, "row": 1}, {"type": 1, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 1}, {"type": 1, "row": 1}, {"type": 1, "row": 1}, {"type": 0, "row": 1}, {"type": 0, "row": 2}, {"type": 1, "row": 2}, {"type": 1, "row": 3}, {"type": 1, "row": 3}, {"type": 1, "row": 4}, {"type": 0, "row": 4}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 20 - Tunel Kanalizacji",
		"boss": -1,
		"cactus_water_multiplier": 1.46,
		"blocked_tiles": [[1, 3], [4, 1], [7, 2]],
		"junk_pile_waves": [2],
		"waves": [
			[{"type": 1, "row": 1}, {"type": 3, "row": 3}, {"type": 3, "row": 3}],
			[{"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 1, "row": 1}, {"type": 1, "row": 1}, {"type": 2, "row": 1}, {"type": 3, "row": 2}, {"type": 1, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 0, "row": 1}, {"type": 0, "row": 1}, {"type": 0, "row": 3}, {"type": 1, "row": 4}, {"type": 0, "row": 4}, {"type": 1, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 3, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 2}, {"type": 0, "row": 3}, {"type": 3, "row": 3}, {"type": 0, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 0, "row": 0}, {"type": 3, "row": 0}, {"type": 1, "row": 0}, {"type": 0, "row": 1}, {"type": 2, "row": 1}, {"type": 1, "row": 2}, {"type": 0, "row": 2}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 1, "row": 3}, {"type": 2, "row": 3}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 21 - Stara Kopalnia",
		"boss": 1,
		"boss_hp_multiplier": 2.2,
		"cactus_water_multiplier": 1.48,
		"blocked_tiles": [[2, 4], [5, 0], [8, 2]],
		"junk_pile_waves": [1, 3],
		"waves": [
			[{"type": 0, "row": 1}, {"type": 3, "row": 2}, {"type": 0, "row": 4}],
			[{"type": 1, "row": 1}, {"type": 1, "row": 2}, {"type": 2, "row": 2}, {"type": 1, "row": 2}, {"type": 1, "row": 4}],
			[{"type": 3, "row": 0}, {"type": 0, "row": 1}, {"type": 0, "row": 2}, {"type": 1, "row": 2}, {"type": 3, "row": 2}, {"type": 1, "row": 4}, {"type": 2, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 0, "row": 1}, {"type": 2, "row": 1}, {"type": 0, "row": 2}, {"type": 1, "row": 3}, {"type": 1, "row": 4}, {"type": 1, "row": 4}, {"type": 3, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 3, "row": 1}, {"type": 0, "row": 1}, {"type": 0, "row": 2}, {"type": 0, "row": 2}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 2, "row": 3}, {"type": 3, "row": 4}],
			[{"type": 0, "row": 1}, {"type": 2, "row": 1}, {"type": 1, "row": 1}, {"type": 2, "row": 1}, {"type": 1, "row": 1}, {"type": 1, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 1}, {"type": 1, "row": 2}, {"type": 0, "row": 3}, {"type": 1, "row": 3}, {"type": 2, "row": 4}],
		],
	},
	{
		"name": "Poziom 22 - Spalarnia",
		"boss": -1,
		"cactus_water_multiplier": 1.5,
		"blocked_tiles": [[3, 2], [6, 0], [6, 4]],
		"junk_pile_waves": [1, 3, 5],
		"waves": [
			[{"type": 0, "row": 0}, {"type": 0, "row": 3}, {"type": 0, "row": 4}, {"type": 3, "row": 4}],
			[{"type": 2, "row": 2}, {"type": 0, "row": 3}, {"type": 2, "row": 4}, {"type": 1, "row": 4}, {"type": 0, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 1, "row": 1}, {"type": 0, "row": 1}, {"type": 3, "row": 2}, {"type": 0, "row": 2}, {"type": 1, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 1, "row": 2}, {"type": 3, "row": 2}, {"type": 3, "row": 3}, {"type": 0, "row": 3}, {"type": 0, "row": 3}, {"type": 0, "row": 3}, {"type": 2, "row": 3}, {"type": 0, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 0, "row": 0}, {"type": 0, "row": 1}, {"type": 3, "row": 2}, {"type": 0, "row": 2}, {"type": 1, "row": 3}, {"type": 1, "row": 4}, {"type": 0, "row": 4}, {"type": 0, "row": 4}],
			[{"type": 3, "row": 0}, {"type": 2, "row": 0}, {"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 2, "row": 1}, {"type": 0, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 3}, {"type": 3, "row": 3}, {"type": 2, "row": 3}, {"type": 1, "row": 3}, {"type": 1, "row": 3}, {"type": 1, "row": 4}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 23 - Bagna Zanieczyszczen",
		"boss": -1,
		"cactus_water_multiplier": 1.52,
		"blocked_tiles": [[2, 0], [4, 3], [7, 1], [8, 4]],
		"waves": [
			[{"type": 0, "row": 1}, {"type": 0, "row": 2}, {"type": 0, "row": 3}, {"type": 3, "row": 3}],
			[{"type": 2, "row": 0}, {"type": 1, "row": 1}, {"type": 1, "row": 3}, {"type": 3, "row": 3}, {"type": 3, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 0, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 2}, {"type": 1, "row": 2}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 3, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 0, "row": 0}, {"type": 0, "row": 1}, {"type": 0, "row": 2}, {"type": 3, "row": 3}, {"type": 3, "row": 4}, {"type": 0, "row": 4}, {"type": 0, "row": 4}, {"type": 1, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 3, "row": 0}, {"type": 0, "row": 1}, {"type": 0, "row": 2}, {"type": 0, "row": 3}, {"type": 3, "row": 3}, {"type": 0, "row": 3}, {"type": 0, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 0}, {"type": 3, "row": 0}, {"type": 1, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 1}, {"type": 0, "row": 2}, {"type": 2, "row": 2}, {"type": 0, "row": 3}, {"type": 3, "row": 3}, {"type": 2, "row": 3}, {"type": 2, "row": 4}, {"type": 0, "row": 4}, {"type": 2, "row": 4}],
		],
	},
	{
		"name": "Poziom 24 - Opuszczone Lotnisko",
		"boss": 2,
		"boss_hp_multiplier": 1.8,
		"cactus_water_multiplier": 1.54,
		"blocked_tiles": [[1, 2], [5, 1], [8, 3]],
		"junk_pile_waves": [2, 4],
		"waves": [
			[{"type": 0, "row": 1}, {"type": 3, "row": 1}, {"type": 0, "row": 3}, {"type": 0, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 3, "row": 1}, {"type": 2, "row": 2}, {"type": 2, "row": 3}, {"type": 2, "row": 3}],
			[{"type": 2, "row": 0}, {"type": 0, "row": 0}, {"type": 0, "row": 0}, {"type": 0, "row": 0}, {"type": 3, "row": 1}, {"type": 2, "row": 1}, {"type": 0, "row": 1}, {"type": 0, "row": 2}],
			[{"type": 3, "row": 0}, {"type": 1, "row": 0}, {"type": 0, "row": 0}, {"type": 0, "row": 0}, {"type": 2, "row": 1}, {"type": 2, "row": 1}, {"type": 3, "row": 1}, {"type": 3, "row": 4}, {"type": 3, "row": 4}],
			[{"type": 3, "row": 0}, {"type": 2, "row": 1}, {"type": 2, "row": 1}, {"type": 2, "row": 1}, {"type": 0, "row": 1}, {"type": 2, "row": 2}, {"type": 1, "row": 2}, {"type": 0, "row": 2}, {"type": 2, "row": 3}, {"type": 2, "row": 3}, {"type": 0, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 1, "row": 0}, {"type": 2, "row": 1}, {"type": 0, "row": 1}, {"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 2, "row": 3}, {"type": 3, "row": 3}, {"type": 0, "row": 3}, {"type": 1, "row": 4}, {"type": 1, "row": 4}, {"type": 1, "row": 4}, {"type": 3, "row": 4}, {"type": 0, "row": 4}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 25 - Dzielnica Przemyslowa",
		"boss": -1,
		"cactus_water_multiplier": 1.56,
		"blocked_tiles": [[3, 0], [3, 4], [6, 2], [8, 1]],
		"junk_pile_waves": [1, 2, 4],
		"waves": [
			[{"type": 1, "row": 1}, {"type": 0, "row": 2}, {"type": 1, "row": 3}, {"type": 1, "row": 3}],
			[{"type": 0, "row": 1}, {"type": 2, "row": 1}, {"type": 2, "row": 2}, {"type": 2, "row": 3}, {"type": 1, "row": 3}, {"type": 3, "row": 4}],
			[{"type": 3, "row": 0}, {"type": 0, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 1}, {"type": 3, "row": 2}, {"type": 0, "row": 2}, {"type": 0, "row": 4}, {"type": 3, "row": 4}],
			[{"type": 3, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 1, "row": 2}, {"type": 1, "row": 3}, {"type": 2, "row": 3}, {"type": 1, "row": 3}, {"type": 3, "row": 4}, {"type": 2, "row": 4}],
			[{"type": 3, "row": 0}, {"type": 2, "row": 0}, {"type": 1, "row": 0}, {"type": 1, "row": 2}, {"type": 1, "row": 2}, {"type": 0, "row": 2}, {"type": 2, "row": 3}, {"type": 3, "row": 3}, {"type": 0, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 2, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 1}, {"type": 1, "row": 1}, {"type": 1, "row": 2}, {"type": 2, "row": 2}, {"type": 1, "row": 2}, {"type": 0, "row": 2}, {"type": 0, "row": 3}, {"type": 1, "row": 3}, {"type": 3, "row": 4}, {"type": 2, "row": 4}, {"type": 3, "row": 4}, {"type": 0, "row": 4}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 26 - Wulkan Odpadow",
		"boss": -1,
		"cactus_water_multiplier": 1.58,
		"blocked_tiles": [[2, 2], [5, 0], [5, 4], [7, 2]],
		"junk_pile_waves": [1, 3],
		"waves": [
			[{"type": 1, "row": 0}, {"type": 0, "row": 2}, {"type": 3, "row": 3}, {"type": 0, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 0, "row": 0}, {"type": 3, "row": 0}, {"type": 0, "row": 0}, {"type": 1, "row": 2}, {"type": 1, "row": 2}, {"type": 1, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 2, "row": 0}, {"type": 2, "row": 1}, {"type": 2, "row": 1}, {"type": 1, "row": 2}, {"type": 2, "row": 3}, {"type": 2, "row": 3}, {"type": 0, "row": 3}, {"type": 3, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 1}, {"type": 2, "row": 1}, {"type": 2, "row": 1}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 1, "row": 3}, {"type": 1, "row": 3}, {"type": 0, "row": 4}],
			[{"type": 3, "row": 0}, {"type": 1, "row": 0}, {"type": 0, "row": 1}, {"type": 2, "row": 2}, {"type": 2, "row": 2}, {"type": 2, "row": 3}, {"type": 3, "row": 3}, {"type": 2, "row": 3}, {"type": 2, "row": 4}, {"type": 3, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 0, "row": 0}, {"type": 2, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 1}, {"type": 0, "row": 1}, {"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 1, "row": 2}, {"type": 3, "row": 2}, {"type": 3, "row": 2}, {"type": 1, "row": 3}, {"type": 1, "row": 3}, {"type": 2, "row": 3}, {"type": 1, "row": 4}, {"type": 2, "row": 4}],
		],
	},
	{
		"name": "Poziom 27 - Krawedz Wysypiska",
		"boss": -1,
		"cactus_water_multiplier": 1.6,
		"blocked_tiles": [[1, 0], [4, 2], [6, 4], [8, 1]],
		"junk_pile_waves": [1, 2, 4],
		"waves": [
			[{"type": 1, "row": 0}, {"type": 0, "row": 1}, {"type": 3, "row": 2}, {"type": 0, "row": 3}],
			[{"type": 0, "row": 0}, {"type": 0, "row": 0}, {"type": 2, "row": 1}, {"type": 2, "row": 1}, {"type": 2, "row": 1}, {"type": 2, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 3, "row": 0}, {"type": 0, "row": 1}, {"type": 0, "row": 2}, {"type": 3, "row": 3}, {"type": 2, "row": 3}, {"type": 2, "row": 4}, {"type": 0, "row": 4}, {"type": 2, "row": 4}, {"type": 0, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 1, "row": 0}, {"type": 0, "row": 0}, {"type": 2, "row": 1}, {"type": 0, "row": 2}, {"type": 1, "row": 3}, {"type": 2, "row": 4}, {"type": 2, "row": 4}, {"type": 1, "row": 4}, {"type": 3, "row": 4}],
			[{"type": 0, "row": 0}, {"type": 3, "row": 0}, {"type": 2, "row": 1}, {"type": 2, "row": 1}, {"type": 2, "row": 1}, {"type": 0, "row": 2}, {"type": 0, "row": 2}, {"type": 2, "row": 3}, {"type": 2, "row": 3}, {"type": 1, "row": 3}, {"type": 1, "row": 3}, {"type": 0, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 3, "row": 0}, {"type": 1, "row": 0}, {"type": 0, "row": 1}, {"type": 2, "row": 1}, {"type": 3, "row": 1}, {"type": 0, "row": 2}, {"type": 2, "row": 2}, {"type": 2, "row": 2}, {"type": 3, "row": 2}, {"type": 1, "row": 2}, {"type": 1, "row": 3}, {"type": 1, "row": 3}, {"type": 1, "row": 3}, {"type": 1, "row": 3}, {"type": 2, "row": 3}, {"type": 2, "row": 4}, {"type": 2, "row": 4}, {"type": 1, "row": 4}, {"type": 1, "row": 4}],
		],
	},
	{
		"name": "Poziom 28 - Serce Gory Smieci",
		"boss": 4,
		"boss_hp_multiplier": 2.2,
		"cactus_water_multiplier": 1.6,
		"blocked_tiles": [[2, 1], [4, 3], [6, 0], [7, 4], [8, 2]],
		"junk_pile_waves": [1, 3, 5],
		"waves": [
			[{"type": 0, "row": 1}, {"type": 3, "row": 2}, {"type": 1, "row": 3}, {"type": 1, "row": 4}],
			[{"type": 1, "row": 0}, {"type": 0, "row": 1}, {"type": 1, "row": 1}, {"type": 3, "row": 2}, {"type": 0, "row": 2}, {"type": 2, "row": 2}, {"type": 2, "row": 3}],
			[{"type": 1, "row": 0}, {"type": 0, "row": 0}, {"type": 2, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 3, "row": 2}, {"type": 3, "row": 2}, {"type": 3, "row": 4}, {"type": 0, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 2, "row": 1}, {"type": 3, "row": 1}, {"type": 1, "row": 2}, {"type": 1, "row": 2}, {"type": 0, "row": 2}, {"type": 3, "row": 3}, {"type": 3, "row": 3}, {"type": 2, "row": 4}],
			[{"type": 2, "row": 0}, {"type": 3, "row": 0}, {"type": 0, "row": 0}, {"type": 2, "row": 0}, {"type": 0, "row": 1}, {"type": 2, "row": 2}, {"type": 3, "row": 2}, {"type": 3, "row": 3}, {"type": 2, "row": 4}, {"type": 1, "row": 4}],
			[{"type": 3, "row": 0}, {"type": 2, "row": 0}, {"type": 2, "row": 0}, {"type": 1, "row": 1}, {"type": 2, "row": 2}, {"type": 3, "row": 3}, {"type": 1, "row": 3}, {"type": 2, "row": 3}, {"type": 2, "row": 3}, {"type": 3, "row": 3}, {"type": 2, "row": 4}, {"type": 0, "row": 4}],
			[{"type": 0, "row": 1}, {"type": 1, "row": 1}, {"type": 2, "row": 1}, {"type": 0, "row": 1}, {"type": 3, "row": 1}, {"type": 2, "row": 1}, {"type": 2, "row": 1}, {"type": 3, "row": 1}, {"type": 0, "row": 2}, {"type": 2, "row": 2}, {"type": 1, "row": 3}, {"type": 0, "row": 3}, {"type": 2, "row": 3}, {"type": 0, "row": 4}, {"type": 2, "row": 4}, {"type": 3, "row": 4}],
		],
	},
	{
		# Tryb nieskonczony: odblokowuje sie po ostatnim poziomie. Fale (lacznie z
		# bossami) generuje main.gd -> _generate_endless_wave(); gra trwa, az
		# smieci dotra do domu, a wynikiem jest liczba pokonanych wrogow.
		"name": "Tryb nieskonczony - Wieczna Gora Smieci",
		"endless": true,
		"boss": -1,
		"cactus_water_multiplier": 1.0,
		"waves": [],
	},
]

# Sciezka: kazda plansza bazowa daje dwa kolejne poziomy, zeby rosliny mogly
# odblokowywac sie co ok. 5 poziomow (notatki 2026-10-30), a trudnosc rosla
# tak samo wzgledem liczby roslin. Druga czesc ma lustrzanie ulozone rzedy i
# bossa planszy, wiec boss przychodzi co 6 poziomow i na ostatnim. Tryb
# nieskonczony zostaje na koncu.
static var LEVELS: Array = _build_levels()

static func _build_levels() -> Array:
	var boards := []
	var endless := {}
	for base in BASE_LEVELS:
		if base.get("endless", false):
			endless = base
		else:
			boards.append(base)
	for extra in EXTRA_BOARDS:
		boards.append(_harder_board(extra))

	var result := []
	for i in range(boards.size()):
		var base: Dictionary = boards[i]
		var place: int = base.get("place", i)
		var first: Dictionary = base.duplicate(true)
		first["number"] = result.size() + 1
		first["place"] = place
		first["part"] = 1
		first["boss"] = -1
		first.erase("boss_hp_multiplier")
		if i > 0:
			first["cactus_water_multiplier"] = (base["cactus_water_multiplier"] + boards[i - 1]["cactus_water_multiplier"]) / 2.0
		result.append(first)
		var second := _mirrored(base)
		second["number"] = result.size() + 1
		second["place"] = place
		second["part"] = 2
		result.append(second)
	result.append(endless)
	return result

# Plansza dodatkowa: kopia planszy "from" z "extra" wrogami wiecej w kazdej fali
# poza pierwsza (ta ma zawsze najwyzej 4 wrogow).
static func _harder_board(extra: Dictionary) -> Dictionary:
	var board: Dictionary = BASE_LEVELS[extra["from"]].duplicate(true)
	board["place"] = extra["place"]
	board["boss"] = extra["boss"]
	board["cactus_water_multiplier"] = extra["cactus_water_multiplier"]
	if extra.has("boss_hp_multiplier"):
		board["boss_hp_multiplier"] = extra["boss_hp_multiplier"]
	else:
		board.erase("boss_hp_multiplier")
	for w in range(1, board["waves"].size()):
		var wave: Array = board["waves"][w]
		var size := wave.size()
		for k in range(extra["extra"]):
			wave.append({"type": wave[k % size]["type"], "row": (k * 2 + w) % 5})
	return board

static func _mirrored(base: Dictionary) -> Dictionary:
	var level: Dictionary = base.duplicate(true)
	var last_row := 4
	for wave in level["waves"]:
		for enemy in wave:
			enemy["row"] = last_row - enemy["row"]
	for tile in level.get("blocked_tiles", []):
		tile[1] = last_row - tile[1]
	return level

# Ile nawozow pojawia sie samych na planszy w trakcie poziomu.
static func fertilizer_count(level_idx: int) -> int:
	if level_idx < 8:
		return 0
	if level_idx < 24:
		return 1
	return 2 if level_idx < 40 else 3

# Plansza etapu wydarzenia: fale poziomu zmienione wedlug zasad wydarzenia.
# Nazwa poziomu w jezyku gracza: "Poziom 7 - Park II", "Mgla - etap 2"...
static func title(level: Dictionary) -> String:
	if level.get("endless", false):
		return Lang.t("level_endless")
	if level.has("title_key"):
		var name: String = level["title_text"] if level.has("title_text") else Lang.t(level["title_key"])
		return Lang.f("stage_title", [name, level["stage"] + 1]) if level.has("stage") else name
	var place := Lang.t("place_%d" % level.get("place", 0)) + (" II" if level.get("part", 1) == 2 else "")
	return Lang.f("level_title", [level.get("number", 0), place])

# Sama nazwa miejsca (napis pod kolkiem na sciezce).
static func place_name(level: Dictionary) -> String:
	if level.get("endless", false):
		return Lang.t("level_endless_place")
	return Lang.t("place_%d" % level.get("place", 0)) + (" II" if level.get("part", 1) == 2 else "")

static func event_level(event: Dictionary, stage: int, title_key: String) -> Dictionary:
	var level: Dictionary = LEVELS[EventData.level_idx(event, stage)].duplicate(true)
	level["title_key"] = title_key
	if event.has("mix_ids"):
		level["title_text"] = EventData.title(event)
	level["stage"] = stage
	# Zagadka obronna: jedna fala z gotowej planszy, bez bossa i kupek.
	if event.has("puzzle"):
		level["boss"] = -1
		level["junk_pile_waves"] = []
		level["blocked_tiles"] = []
		level["waves"] = [AddonData.PUZZLES[stage]["wave"].duplicate(true)]
		return level
	# Bez kupek smieci tam, gdzie zajmuja miejsce potrzebne zasadom dodatku.
	if event.has("river_row") or event.has("animals") or event.has("tree"):
		level["junk_pile_waves"] = []
	if event.has("boss_rush"):
		level["boss"] = -1
		level["junk_pile_waves"] = []
		level["waves"] = _boss_rush_waves(event["boss_rush"][stage])
		return level
	if event.has("short_waves"):
		level["waves"] = level["waves"].slice(-event["short_waves"])
		level["boss"] = -1
	for wave_idx in range(level["waves"].size()):
		var wave: Array = level["waves"][wave_idx]
		if event.has("enemy_count"):
			wave = _scaled_wave(wave, event["enemy_count"])
			level["waves"][wave_idx] = wave
		if event.has("narrow_rows"):
			var rows: Array = event["narrow_rows"]
			for enemy in wave:
				enemy["row"] = rows[enemy["row"] % rows.size()]
	return level

static func _scaled_wave(wave: Array, ratio: float) -> Array:
	var count: int = max(1, roundi(wave.size() * ratio))
	var result := []
	for k in range(count):
		result.append(wave[k % wave.size()].duplicate())
	return result

# Kazda fala to jeden boss, a kazdy nastepny jest silniejszy.
static func _boss_rush_waves(count: int) -> Array:
	var result := []
	for k in range(count):
		result.append([{"boss": k % BossData.TYPES.size(), "row": 2, "hp": 1.0 + k * EventData.BOSS_RUSH_HP_STEP}])
	return result

# Plansza gry zespolowej: trudnosc poziomu sredniego obu graczy, zawsze z bossem.
static func team_level(difficulty_idx: int, boss_idx: int) -> Dictionary:
	var level: Dictionary = LEVELS[difficulty_idx].duplicate(true)
	level["title_key"] = "team_game"
	level["boss"] = boss_idx
	if difficulty_idx < TEAM_FIRST_FULL_BOSS_LEVEL:
		level["boss_hp_multiplier"] = TEAM_EARLY_BOSS_HP
	return level

# Losowy boss sposrod tych, ktorych gracze spotkaliby do tej trudnosci.
static func random_team_boss(difficulty_idx: int) -> int:
	var bosses := []
	for i in range(difficulty_idx + 1):
		var boss: int = LEVELS[i].get("boss", -1)
		if boss >= 0 and not bosses.has(boss):
			bosses.append(boss)
	return bosses.pick_random() if not bosses.is_empty() else 0

# Srednia poziomow obu graczy (np. poziomy 2 i 6 daja poziom 4).
static func team_difficulty(level_a: int, level_b: int) -> int:
	return roundi((level_a + level_b) / 2.0)

# Plansza etapu wyzwania sezonowego: poziom sciezki SeasonalData.STAGE_LEVELS[stage] z
# mnoznikiem liczby wrogow miesiaca ("enemy_count").
static func seasonal_level(rules: Dictionary, stage: int) -> Dictionary:
	var level: Dictionary = LEVELS[SeasonalData.STAGE_LEVELS[stage]].duplicate(true)
	level["title_key"] = "seasonal_m%d" % rules["seasonal_month"]
	level["stage"] = stage
	if rules.has("enemy_count"):
		for wave_idx in range(level["waves"].size()):
			level["waves"][wave_idx] = _scaled_wave(level["waves"][wave_idx], rules["enemy_count"])
	return level
