class_name PlantData
extends RefCounted

# role: "shooter"   strzela w szkodnika w tym samym rzedzie (pole "pierce": true = pocisk przebija caly rzad)
#       "volley"    krotki zasieg: gdy szkodnik jest najwyzej "range_cells" pol przed nia,
#                   wystrzeliwuje naraz "volley_count" pociskow (od gory do dolu pola)
#       "aimed"     strzela w szkodnika w DOWOLNYM rzedzie (najblizszego domu), a gdy ich nie ma - w kupke smieci,
#                   pocisk leci za celem
#       "generator" co jakis czas tworzy "water_drops" kropelek wody do zebrania (domyslnie 1)
#       "wall"      tylko blokuje, nie atakuje
#       "melee"     kontratakuje szkodnika w chwili gdy ten ja gryzie (pole "counter_dmg")
#       "freeze"    jednorazowa: gdy szkodnik na nia stanie, znika, a ten szkodnik
#                   zostaje calkowicie unieruchomiony na "slow_duration" (tylko on, nie caly rzad)
#       "burn"      jednorazowa: gdy szkodnik na nia stanie, znika, a ten szkodnik plonie
#                   przez "burn_duration" s, tracac w sumie "burn_dmg" HP (moze isc dalej)
#       "bomb"      jednorazowa: wybucha od razu, gdy szkodnik dojdzie do jej pola, raniac wszystko dookola
#       "gust"      jednorazowa: gdy JAKIKOLWIEK szkodnik pojawi sie w jej rzedzie
#                   (nie trzeba czekac, az ja dotknie), rani ("gust_dmg") i odrzuca
#                   ("knockback", w pikselach) caly rzad, po czym znika
#       "vines"     sadzi sie TYLKO na kupce smieci - od razu ja niszczy i znika
#
# Rosliny sezonowe (indeksy 14-25, pole "season_month" 1-12, bez "unlock_level"): dostepne
# tylko do konca miesiaca, w ktorym gracz przeszedl wyzwanie sezonowe (GameState.is_plant_available).
# Dodatkowe role (main.gd):
#       "slow_shot" strzela jak "shooter", a trafiony zwalnia ("slow_factor" mnoznik predkosci na "slow_time" s)
#       "healer"    co "period" s leczy rosliny 3x3 wokol o "heal" HP
#       "poison"    strzela jak "shooter"; trafiony traci "poison_dps" HP/s przez "poison_time" s (bez kumulacji)
#       "spell"     co "period" s losowy czar (kropelki / mroz w rzedzie / odnowienie paska)
#       "aura_slow" smieci na polach 3x3 wokol niej ida "aura_factor" razy szybkosci
#       "thorns"    kolczasta, nie blokuje; smieci na jej polu traca "thorns_dps" HP/s; nie da sie jej zjesc
#       "lob"       rzuca pocisk lukiem w pierwszego smiecia, rani pole celu i pole za nim
#       "scare"     jednorazowa: gdy smiec do niej dojdzie, smieci 3x3 uciekaja w prawo przez "scare_time" s
#       "splash"    strzela jak "shooter"; pocisk rani tez smiecia na polu tuz za celem ("splash" = ulamek obrazen)
#       "tri_shot"  strzela naraz w swoim rzedzie i w rzedach wyzej i nizej
#       "generator" z polem "boost_time": przez tyle s po posadzeniu daje krople 2x czesciej (Krokus)
#
# recharge: czas odnowienia w sekundach (jak w Plants vs Zombies) - po
# posadzeniu rosliny jej kafelek w pasku jest zacieniony i nie da sie jej
# wybrac, dopoki licznik nie dobiegnie konca. Na starcie poziomu wszystkie
# rosliny sa gotowe. Tanie rosliny jednorazowe odnawiaja sie najdluzej.
#
# unlock_level: numer poziomu (od 1), na ktorym roslina jest juz dostepna do
# wyboru w taliii. Po ukonczeniu poziomu (unlock_level - 1) gracz musi jeszcze
# "wejsc" w kolko rosliny na sciezce (GameState.claim_plant) - dopiero wtedy
# roslina odblokowuje sie na stale, a nastepny poziom sie otwiera.
# Nowa roslina co ok. 5 poziomow, a co druga przerwe miedzy nimi skrzynia z nagroda
# (GameState.chest_levels).
#
# Kolejnosc w tablicy = indeksy zapisane w talii gracza (savegame), wiec nowe
# rosliny dopisujemy zawsze na koncu.
#
# projectile_color: kolor pocisku strzelajacej rosliny - pocisk Pokrzywy przekolorowany
#       na ten kolor (kontur i zielone kreski ruchu zostaja); Color(1, 1, 1) = oryginalny
#       pocisk Pokrzywy. projectile_shape: "round" = okragly pocisk z cienka czarna
#       obwodka zamiast ksztaltu Pokrzywy (Chryzantema). counter_interval: co ile s
#       bije Brokul ("melee") - sam, gdy szkodnik jest blisko.
#
# description: krotki opis dla dziecka - pokazywany przy odblokowaniu rosliny
# na sciezce, w "Opisie gry" i w "Moich roslinkach".
const UPGRADE_EFFECTS := {
	"shooter": "mocniejsze pociski",
	"volley": "mocniejsze pociski",
	"aimed": "mocniejsze pociski",
	"generator": "szybciej daje krople",
	"wall": "wiecej zycia",
	"melee": "mocniej oddaje",
	"freeze": "dluzej mrozi",
	"burn": "mocniej pali",
	"bomb": "mocniejszy wybuch",
	"gust": "mocniejszy podmuch",
	"vines": "szybciej odrasta",
	"slow_shot": "mocniejsze pociski",
	"healer": "mocniej leczy",
	"poison": "mocniejsza trucizna",
	"spell": "mocniejsze czary",
	"aura_slow": "mocniej spowalnia",
	"thorns": "ostrzejsze kolce",
	"lob": "mocniejsze pociski",
	"scare": "dluzej straszy",
	"splash": "mocniejsze pociski",
	"tri_shot": "mocniejsze pociski",
}

const TYPES := [
	{
		"name": "Kukurydza", "recharge": 5.0, "cost": 50, "hp": 100, "role": "shooter",
		"dmg": 20, "interval": 1.2, "unlock_level": 1, "projectile_color": Color(1.0, 0.85, 0.2),
		"texture": "res://assets/sprites/plants/corn.png",
		"description": "Strzela ziarnami w smieci w swoim rzedzie.",
	},
	{
		"name": "Kaktus", "recharge": 5.0, "cost": 25, "hp": 80, "role": "generator",
		"water_interval": 9.0, "water_value": 20, "unlock_level": 1,
		"texture": "res://assets/sprites/plants/cactus.png",
		"description": "Co jakis czas daje krople wody - za nie sadzisz kolejne rosliny.",
	},
	{
		"name": "Lisc Bananowca", "recharge": 12.0, "cost": 50, "hp": 400, "role": "wall",
		"unlock_level": 6,
		"texture": "res://assets/sprites/plants/banana_leaf.png",
		"description": "Wielki, mocny lisc. Nie strzela, ale dlugo zatrzymuje smieci.",
	},
	{
		"name": "Pokrzywa", "recharge": 5.0, "cost": 60, "hp": 90, "role": "shooter",
		"dmg": 26, "interval": 1.2, "pierce": true, "unlock_level": 48, "projectile_color": Color(1, 1, 1),
		"texture": "res://assets/sprites/plants/nettle.png",
		"description": "Parzace pociski leca przez caly rzad i rania kazdego smiecia po drodze.",
	},
	{
		"name": "Bitny Brokul", "recharge": 8.0, "cost": 60, "hp": 220, "role": "melee",
		"counter_dmg": 30, "counter_interval": 1.0, "unlock_level": 34,
		"texture": "res://assets/sprites/plants/broccoli.png",
		"description": "Kiedy smiec zaczyna go gryzc, Brokul oddaje mu piesciami.",
	},
	{
		"name": "Mrozoroslinka", "recharge": 20.0, "cost": 10, "hp": 40, "role": "freeze",
		"slow_factor": 0.0, "slow_duration": 5.0, "unlock_level": 11,
		"texture": "res://assets/sprites/plants/frost.png",
		"description": "Jednorazowa. Smiec, ktory na nia wejdzie, zamarza na 5 sekund.",
	},
	{
		"name": "Bumorzech", "recharge": 15.0, "cost": 90, "hp": 40, "role": "bomb",
		"blast_dmg": 300, "blast_radius_cells": 1, "unlock_level": 30,
		"texture": "res://assets/sprites/plants/bomb_nut.png",
		"description": "Czeka, az smiec dojdzie do jej pola, i wtedy wybucha, mocno raniac wszystkie smieci dookola.",
	},
	{
		"name": "Wichurowy", "recharge": 12.0, "cost": 60, "hp": 40, "role": "gust",
		"gust_dmg": 220, "knockback": 130.0, "unlock_level": 20,
		"texture": "res://assets/sprites/plants/gust_leaf.png",
		"description": "Jednorazowy. Gdy w rzedzie pojawi sie smiec, wichura rani i odpycha caly rzad.",
	},
	{
		"name": "Ognioroslinka", "recharge": 20.0, "cost": 15, "hp": 40, "role": "burn",
		"burn_dmg": 200, "burn_duration": 3.0, "unlock_level": 25,
		"texture": "res://assets/sprites/plants/fire.png",
		"description": "Jednorazowa. Smiec, ktory na nia wejdzie, plonie przez 3 sekundy.",
	},
	{
		"name": "Aronia", "recharge": 5.0, "cost": 60, "hp": 100, "role": "volley",
		"dmg": 25, "interval": 1.6, "range_cells": 2, "volley_count": 4, "unlock_level": 43, "projectile_color": Color(0.65, 0.35, 0.9),
		"texture": "res://assets/sprites/plants/aronia.png",
		"description": "Strzela tylko blisko (2 pola), ale 4 pociskami naraz.",
	},
	{
		# knockback = 4 pola (CELL = 88 px w main.gd), bez obrazen.
		"name": "Lisc Klonu", "recharge": 16.0, "cost": 20, "hp": 40, "role": "gust",
		"gust_dmg": 0, "knockback": 352.0, "unlock_level": 39,
		"texture": "res://assets/sprites/plants/maple_leaf.png",
		"description": "Jednorazowy. Odpycha wszystkie smieci w rzedzie o 4 pola do tylu.",
	},
	{
		"name": "Roza", "recharge": 10.0, "cost": 80, "hp": 100, "role": "aimed",
		"dmg": 20, "interval": 1.3, "unlock_level": 52, "projectile_color": Color(1.0, 0.45, 0.6),
		"texture": "res://assets/sprites/plants/rose.png",
		"description": "Strzela w smiecia najblizej domu w dowolnym rzedzie - pocisk leci za nim.",
	},
	{
		"name": "Pnacza", "recharge": 24.0, "cost": 0, "hp": 1, "role": "vines",
		"unlock_level": 16,
		"texture": "res://assets/sprites/plants/vines.png",
		"description": "Sadzi sie je tylko na kupce smieci - od razu ja niszcza.",
	},
	{
		"name": "Megakaktus", "recharge": 8.0, "cost": 60, "hp": 120, "role": "generator",
		"water_interval": 9.0, "water_value": 20, "water_drops": 2, "unlock_level": 57,
		"texture": "res://assets/sprites/plants/mega_cactus.png",
		"description": "Wiekszy kuzyn Kaktusa: daje po dwie krople wody naraz.",
	},
	# --- Rosliny sezonowe (wyzwanie sezonowe, SeasonalData). "color" to kolor rosliny
	# (rysunek zastepczy, gdy brak pliku), "season_month" miesiac kalendarzowy. ---
	{
		# 14 snowdrop
		"name": "Przebisnieg", "recharge": 6.0, "cost": 70, "hp": 100, "role": "slow_shot",
		"dmg": 18, "interval": 1.4, "slow_factor": 0.6, "slow_time": 2.0, "season_month": 1,
		"projectile_color": Color(0.75, 0.9, 1.0), "color": Color(0.9, 0.96, 1.0),
		"texture": "res://assets/sprites/plants/snowdrop.png",
		"description": "Strzela sniezkami, ktore na chwile spowalniaja smieci.",
	},
	{
		# 15 bleeding_heart
		"name": "Serduszka", "recharge": 8.0, "cost": 60, "hp": 80, "role": "healer",
		"heal": 40, "period": 10.0, "season_month": 2, "color": Color(0.95, 0.4, 0.55),
		"texture": "res://assets/sprites/plants/bleeding_heart.png",
		"description": "Nie strzela, ale co 10 sekund leczy roslinki wokol siebie.",
	},
	{
		# 16 crocus
		"name": "Krokus", "recharge": 5.0, "cost": 25, "hp": 70, "role": "generator",
		"water_interval": 9.0, "water_value": 20, "boost_time": 30.0, "season_month": 3,
		"color": Color(0.7, 0.45, 0.9),
		"texture": "res://assets/sprites/plants/crocus.png",
		"description": "Daje krople jak Kaktus, a przez pierwsze 30 sekund dwa razy czesciej.",
	},
	{
		# 17 cress
		"name": "Rzezucha", "recharge": 3.0, "cost": 10, "hp": 150, "role": "wall",
		"season_month": 4, "color": Color(0.45, 0.8, 0.3),
		"texture": "res://assets/sprites/plants/cress.png",
		"description": "Mala, tania sciana. Szybko odrasta.",
	},
	{
		# 18 lily_of_valley
		"name": "Konwalia", "recharge": 6.0, "cost": 70, "hp": 90, "role": "poison",
		"dmg": 16, "interval": 1.4, "poison_dps": 10, "poison_time": 4.0, "season_month": 5,
		"projectile_color": Color(0.85, 1.0, 0.85), "color": Color(0.95, 1.0, 0.95),
		"texture": "res://assets/sprites/plants/lily_of_valley.png",
		"description": "Jej pociski truja: trafiony smiec traci dodatkowo zycie przez 4 sekundy.",
	},
	{
		# 19 fern_flower
		"name": "Kwiat Paproci", "recharge": 12.0, "cost": 100, "hp": 80, "role": "spell",
		"period": 20.0, "spell_water": 50, "spell_freeze": 3.0, "season_month": 6,
		"color": Color(1.0, 0.8, 0.25),
		"texture": "res://assets/sprites/plants/fern_flower.png",
		"description": "Nie strzela. Co 20 sekund rzuca losowy czar: krople, mroz w rzedzie albo odnowienie roslin.",
	},
	{
		# 20 lavender
		"name": "Lawenda", "recharge": 8.0, "cost": 50, "hp": 70, "role": "aura_slow",
		"aura_factor": 0.5, "season_month": 7, "color": Color(0.65, 0.5, 0.9),
		"texture": "res://assets/sprites/plants/lavender.png",
		"description": "Nie strzela, ale smieci wokol niej ida dwa razy wolniej.",
	},
	{
		# 21 blackberry
		"name": "Jezyna", "recharge": 8.0, "cost": 40, "hp": 9999, "role": "thorns",
		"thorns_dps": 15, "season_month": 8, "color": Color(0.3, 0.2, 0.45),
		"texture": "res://assets/sprites/plants/blackberry.png",
		"description": "Kolczasta. Smieci nie moga jej zjesc, a kazdy, kto na niej stanie, traci zycie.",
	},
	{
		# 22 chestnut
		"name": "Kasztanowiec", "recharge": 8.0, "cost": 80, "hp": 110, "role": "lob",
		"dmg": 45, "interval": 2.2, "season_month": 9, "projectile_color": Color(0.55, 0.33, 0.15),
		"color": Color(0.6, 0.38, 0.2),
		"texture": "res://assets/sprites/plants/chestnut.png",
		"description": "Rzuca kasztanem lukiem. Kasztan rani smieci na polu celu i na polu za nim.",
	},
	{
		# 23 pumpkin_lantern
		"name": "Dyniowa Latarnia", "recharge": 16.0, "cost": 50, "hp": 40, "role": "scare",
		"scare_time": 3.0, "season_month": 10, "color": Color(1.0, 0.6, 0.15),
		"texture": "res://assets/sprites/plants/pumpkin_lantern.png",
		"description": "Jednorazowa. Gdy smiec do niej dojdzie, smieci wokol uciekaja ze strachu.",
	},
	{
		# 24 chrysanthemum
		"name": "Chryzantema", "recharge": 7.0, "cost": 80, "hp": 100, "role": "splash",
		"dmg": 24, "interval": 1.3, "splash": 0.6, "season_month": 11,
		"projectile_color": Color(1.0, 0.65, 0.2), "projectile_shape": "round", "color": Color(1.0, 0.7, 0.25),
		"texture": "res://assets/sprites/plants/chrysanthemum.png",
		"description": "Jej pociski rozpryskuja sie i rania tez smiecia tuz za celem.",
	},
	{
		# 25 poinsettia
		"name": "Gwiazda Betlejemska", "recharge": 8.0, "cost": 100, "hp": 90, "role": "tri_shot",
		"dmg": 15, "interval": 1.4, "season_month": 12, "projectile_color": Color(1.0, 0.85, 0.25),
		"color": Color(0.85, 0.15, 0.2),
		"texture": "res://assets/sprites/plants/poinsettia.png",
		"description": "Strzela naraz w swoim rzedzie i w rzedach nad i pod nia.",
	},
]

# Nazwa i opis rosliny w jezyku gracza (scripts/i18n/content.gd).
static func name_of(plant_idx: int) -> String:
	return Lang.t("plant_%d" % plant_idx)

static func description_of(plant_idx: int) -> String:
	return Lang.t("plant_%d_desc" % plant_idx)

static func cactus_index() -> int:
	return 1

# Indeksy roslin w kolejnosci, w jakiej gracz je odblokowuje na sciezce.
static func unlock_order() -> Array:
	# Rosliny sezonowe dokleja GameState.shown_plants() (tylko te dostepne teraz).
	var order := range(TYPES.size()).filter(func(i): return not is_seasonal(i))
	order.sort_custom(func(a, b): return TYPES[a].get("unlock_level", 1) < TYPES[b].get("unlock_level", 1) \
		or (TYPES[a].get("unlock_level", 1) == TYPES[b].get("unlock_level", 1) and a < b))
	return order

# --- Rosliny sezonowe i grafiki ---
static func is_seasonal(plant_idx: int) -> bool:
	return plant_idx >= 0 and plant_idx < TYPES.size() and TYPES[plant_idx].has("season_month")

# Indeks rosliny sezonowej danego miesiaca (1-12) albo -1.
static func seasonal_of_month(month: int) -> int:
	for i in range(TYPES.size()):
		if TYPES[i].get("season_month", 0) == month:
			return i
	return -1

# Rysunki zastepcze roslin sezonowych (gdy nie ma jeszcze pliku), po sciezce tekstury.
static var _placeholders := {}

static func texture_of(plant_idx: int) -> Texture2D:
	return load_texture(TYPES[plant_idx]["texture"])

# Tekstura z pliku; gdy pliku rosliny sezonowej jeszcze nie ma - kolorowy kwiatek
# narysowany w kodzie. Wszystkie miejsca, ktore wczytuja rysunki roslin, ida tedy.
static func load_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	for i in range(TYPES.size()):
		if is_seasonal(i) and TYPES[i]["texture"] == path:
			if not _placeholders.has(path):
				_placeholders[path] = _draw_placeholder(TYPES[i].get("color", Color(0.9, 0.5, 0.7)))
			return _placeholders[path]
	return load(path)

# Zielona lodyga z dwoma listkami i kwiat z szesciu platkow w kolorze rosliny, 128x128.
static func _draw_placeholder(color: Color) -> Texture2D:
	var size := 128
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var green := Color(0.28, 0.65, 0.25)
	var centre := Vector2(64, 50)
	for y in range(size):
		for x in range(size):
			var p := Vector2(x, y)
			var c := Color(0, 0, 0, 0)
			if absf(p.x - 64.0) < 4.0 and p.y > 60.0 and p.y < 118.0:
				c = green
			for side in [-1.0, 1.0]:
				var d := p - Vector2(64.0 + side * 18.0, 94.0)
				if (d.x * d.x) / 324.0 + (d.y * d.y) / 64.0 < 1.0:
					c = green.lightened(0.1)
			for k in range(6):
				var pc := centre + Vector2.from_angle(TAU * k / 6.0) * 22.0
				var dist := p.distance_to(pc)
				if dist < 17.0:
					c = color if dist < 14.5 else color.darkened(0.25)
			var dc := p.distance_to(centre)
			if dc < 13.0:
				c = Color(1.0, 0.85, 0.2) if dc < 11.0 else Color(0.85, 0.65, 0.1)
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)
