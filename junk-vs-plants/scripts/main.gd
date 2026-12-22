extends Node2D

# --- Viewport (landscape) ---
const VIEWPORT_WIDTH := 1280
const VIEWPORT_HEIGHT := 720

# --- Grid layout ---
const COLS := 10
const ROWS := 5
const CELL := 88
# 1280 - COLS * CELL - 4: wrogowie wchodza na plansze tuz przy prawej krawedzi
# ekranu, a miedzy paskiem roslin (do x=326) i plansza miesci sie kolumna kosiarek.
const GRID_LEFT := 396
const GRID_TOP := 92
const GRID_CENTER_X := GRID_LEFT + COLS * CELL / 2.0

# --- Dziesiata kolumna (indeks SAFE_COL) to zwirowa sciezka: nie sadzi sie tam
# niczego (rosliny, kupki, skarby, klatki, kladki, przesadzenia), a szkodnik,
# ktorego LEWA krawedz (e["x"]) jest jeszcze w tej kolumnie, jest nietykalny dla
# wszystkich efektow roslin (patrz _is_untouchable()). Kosiarki i wydarzenia
# (piorun, gwiazdy) dzialaja jak dotad. Kazdy nowy losowy wybor pola musi
# ograniczyc sie do kolumn 0..SAFE_COL-1. ---
const SAFE_COL := COLS - 1
const SAFE_X := GRID_LEFT + (COLS - 1) * CELL

# --- Nakladanie fal (1.2): od 3. fali nastepna rusza WAVE_OVERLAP_TIME s po
# starcie poprzedniej, nawet jesli ta jeszcze trwa. WAVE_OVERLAP_FROM = indeks
# fali, od ktorej zaczyna sie liczenie (2 = 3. fala). ---
const WAVE_OVERLAP_TIME := 20.0
const WAVE_OVERLAP_FROM := 2

# --- Pasek postepu fal u gory planszy (1.3). ---
const WAVE_BAR_X := GRID_LEFT + 4
const WAVE_BAR_Y := 58.0
const WAVE_BAR_W := 520.0
const WAVE_BAR_H := 18.0
const WAVE_BAR_TOP := 14.0
const WAVE_BAR_PAD := 16.0

# --- Kradziez lupu (1.7): po tylu sekundach szkodnik, ktory wyniosl lup poza
# plansze, wraca z prawej tym samym rzedem. ---
const LOOT_RETURN_DELAY := 2.0

# --- Enemy types (mix of junk). bite_interval/bite_dmg = jak czesto i ile
# szkodnik "odgryza" z rosliny, ktora go blokuje. ---
const ENEMY_TYPES := [
	{"name": "Butelka PET", "hp": 80, "speed": 18.0, "bite_dmg": 14, "bite_interval": 1.0, "texture": "res://assets/sprites/enemies/bottle.png"},
	{"name": "Puszka", "hp": 60, "speed": 26.0, "bite_dmg": 10, "bite_interval": 0.8, "texture": "res://assets/sprites/enemies/can.png"},
	{"name": "Kartonowy Golem", "hp": 220, "speed": 12.0, "bite_dmg": 24, "bite_interval": 1.2, "texture": "res://assets/sprites/enemies/cardboard_golem.png"},
	# Brudna Gabka: kradnie krople wody zamiast (albo oprocz) gryzc rosliny -
	# patrz _update_water_theft().
	{"name": "Brudna Gabka", "hp": 50, "speed": 20.0, "bite_dmg": 8, "bite_interval": 1.0, "texture": "res://assets/sprites/enemies/sponge.png", "water_thief": true},
]

const THORN_TEXTURE := "res://assets/sprites/ui/thorn.png"
# Pocisk Pokrzywy rozdzielony na ziarno do przekolorowania i kontur z kreskami ruchu.
const THORN_BODY_TEXTURE := "res://assets/sprites/ui/thorn_body.png"
const THORN_LINES_TEXTURE := "res://assets/sprites/ui/thorn_lines.png"
const WATER_DROP_TEXTURE := "res://assets/sprites/ui/water_drop.png"
const FERTILIZER_TEXTURE := "res://assets/sprites/ui/fertilizer.png"
const BOOST_RING_TEXTURE := "res://assets/sprites/ui/boost_ring.png"
const JUNK_PILE_TEXTURE := "res://assets/sprites/ui/junk_pile.png"

# --- Kupki smieci: pojawiaja sie w prawej polowie planszy (patrz
# "junk_pile_waves" w level_data.gd), na starcie kazdej fali wypuszczaja
# jednego slabego wroga. Rosliny moga je zestrzelic (pociski, wybuch), a
# Pnacza posadzone na kupce niszcza ja od razu. Na kupce nie da sie sadzic
# innych roslin; szkodniki przechodza po niej bez przeszkod. ---
const JUNK_PILE_HP := 250
const JUNK_PILE_MIN_COL := 5
const ENDLESS_FIRST_PILE_WAVE := 2   # tryb nieskonczony: kupka od 3. fali...
const ENDLESS_PILE_EVERY := 3        # ...i potem co tyle fal

# Roza: pocisk naprowadzany na cel w dowolnym rzedzie.
const HOMING_SPEED := 320.0
const HOMING_HIT_RADIUS := 30.0
const PROJECTILE_SPEED := 300.0
const AIMED_PROJECTILE_COLOR := Color(1.0, 0.45, 0.6)
const VOLLEY_PROJECTILE_COLOR := Color(0.65, 0.35, 0.9)
const BURN_COLOR := Color(1.0, 0.6, 0.35)
const POISON_COLOR := Color(0.7, 1.0, 0.65)
const FROZEN_COLOR := Color(0.6, 0.85, 1.0)

const HEALTH_BAR_HIDE_DELAY := 2.0
const HEALTH_BAR_HEIGHT := 6

# Kropla wody / nawozu: wizualny rozmiar ikony vs wieksze (niewidoczne) pole
# reagujace na tapniecie, zeby latwiej bylo ja zlapac.
const WATER_DROP_VISUAL_SIZE := 44
const WATER_DROP_TAP_SIZE := 88
const WATER_DROP_SPEED := 36.0
# Brudna Gabka: predkosc, z jaka skradziona kropla "dolatuje" do stwora
# (celowo wolniej niz normalny lot kropli, zeby gracz mial szanse ja odzyskac).
const WATER_DROP_STEAL_SPEED := 110.0
const WATER_DROP_STOLEN_COLOR := Color(0.42, 0.4, 0.18)
const FERTILIZER_VISUAL_SIZE := 40
const FERTILIZER_TAP_SIZE := 88

# Nawoz: tapniecie ikony nawozu w HUD, potem tapniecie wlasnej rosliny -
# roslina dostaje zloty pierscien i przez chwile mocno zwiekszona intensywnosc ataku.
const FERTILIZER_BOOST_MULTIPLIER := 2.5
const FERTILIZER_BOOST_DURATION := 9.0
# Rosliny jednorazowe trzymaja nawoz az do uzycia, zamiast tracic go po czasie.
const ONE_SHOT_ROLES := ["freeze", "burn", "bomb", "gust", "scare"]
# Kasztanowiec (lob): czas lotu, wysokosc luku (px) i o ile przed celem laduje kasztan.
const LOB_TIME := 0.75
const LOB_ARC := 90.0
const LOB_LEAD := 36.0
# Kasztan w puste pole przed Kasztanowcem (slimak za nim, przed nim pusto): tyle pol dalej.
const LOB_EMPTY_CELLS := 3.0
var lobs: Array = []
# Losowa talia, w ktorej jedynymi bijacymi sa jednorazowe: tyle s odnawiania.
const QUICK_ONE_SHOT_RECHARGE := 1.0
var quick_one_shots_cache := -1

# Podmuch wiatru: tyle pikseli na sekunde przesuwa sie chmurka, a razem z nia
# wrogowie, ktorych juz dosiegnela.
const GUST_SPEED := 600.0
# Wybuch Bumorzecha: widac go w pelnym rozmiarze w tej samej klatce, w ktorej
# wrogowie traca zycie, a potem tylko zanika.
const BOMB_FADE_TIME := 0.3

# Boss: 1s przed atakiem specjalnym boss miga na czerwono (telegraf), zeby
# gracz mial szanse zareagowac (np. postawic Bumorzecha).
const BOSS_TELEGRAPH_TIME := 1.0

# --- Pionowy pasek po lewej (licznik wody, kafelki roslin, nawoz) ---
const SIDEBAR_X := 16.0
const SIDEBAR_TOP := 16.0
const WATER_ICON_SIZE := 40
const TILE_WIDTH := 300.0
const TILE_HEIGHT := 76.0
const TILE_GAP := 8.0
# Z wypozyczonym siodmym miejscem kafelki sa nizsze, zeby nawoz zmiescil sie na ekranie.
const COMPACT_TILE_HEIGHT := 68.0
const COMPACT_TILE_GAP := 5.0
const TILE_ICON_SIZE := 64
const TILE_BORDER_COLOR := Color(0.35, 0.3, 0.22)
const TILE_SELECTED_BORDER_COLOR := Color(0.95, 0.85, 0.15)
const TILE_UNAFFORDABLE_MODULATE := Color(0.45, 0.45, 0.45)
# Kafelek wybranej rosliny: jasniejsze tlo, grubsza ramka i wysuniecie w prawo.
const TILE_BG_COLOR := Color(0.16, 0.22, 0.14)
const TILE_SELECTED_BG_COLOR := Color(0.42, 0.38, 0.1)
const TILE_BORDER_WIDTH := 4
const TILE_SELECTED_BORDER_WIDTH := 7
const TILE_SELECTED_SHIFT := 10.0
# Roslina, na ktora nie stac gracza kroplami wody - czerwony odcien i ramka.
const TILE_NO_WATER_MODULATE := Color(1.0, 0.55, 0.55)
const TILE_NO_WATER_BORDER_COLOR := Color(0.85, 0.15, 0.15)
# Cien odnawiania (jak w PvZ): ciemna nakladka, ktora kurczy sie od dolu do
# gory w miare uplywu czasu odnowienia.
const TILE_COOLDOWN_SHADE := Color(0, 0, 0, 0.6)

# --- Przycisk usuwania roslin ("X") pod prawym dolnym rogiem planszy ---
const REMOVE_BTN_SIZE := 64.0
const REMOVE_ACTIVE_BG_COLOR := Color(0.6, 0.12, 0.12)

# --- Przyciski "WYJSCIE" i pauza nad prawym gornym rogiem planszy (notatki
# 2026-10-06). Okienka pauzy i "Czy na pewno?" leza na osobnej warstwie
# (CanvasLayer), ktora dziala takze przy zatrzymanym drzewie gry. ---
const TOP_BTN_HEIGHT := 52.0
const PAUSE_BTN_WIDTH := 52.0
const EXIT_BTN_WIDTH := 120.0
const TOP_BTN_GAP := 8.0
const OVERLAY_LAYER := 10
const STAY_BTN_COLOR := Color(0.25, 0.6, 0.25)
const LEAVE_BTN_COLOR := Color(0.75, 0.18, 0.15)

const START_WATER := 100

# Zwykle poziomy: od 3. fali (indeks 2) kazda fala dostaje dodatkowych wrogow -
# tyle, ile wynosi ten ulamek jej zapisanej wielkosci (1.0 = dwa razy wiecej).
# Dodatkowi wrogowie to kopie typow z tej samej fali, w losowych rzedach.
const EXTRA_ENEMIES_FROM_WAVE_3 := 1.0
# TWARDA ZASADA: w 1. fali kazdego poziomu (i trybu nieskonczonego) najwyzej
# tylu wrogow, lacznie z tymi z kupek smieci - inaczej gracz, ktory dopiero
# zaczyna sadzic rosliny, nie ma szans. Pilnowane w _update_wave_spawning(),
# niezaleznie od danych w level_data.gd; w 1. fali nie pojawia sie tez kupka.
const MAX_FIRST_WAVE_ENEMIES := 4
const SPAWN_INTERVAL := 1.1
const BETWEEN_WAVES_TIME := 5.0

# --- Tasma roslin (wydarzenie): pasek zapelnia sie sam, co jakis czas. ---
const BELT_FIRST_PLANT_TIME := 1.0
const BELT_MIN_INTERVAL := 3.5
const BELT_MAX_INTERVAL := 6.0

# --- Pozostale wydarzenia (zasady w event_data.gd). ---
const SKY_DROP_FIRST_INTERVAL := 6.0
const SKY_DROP_INTERVAL_PER_WAVE := 1.0
const SKY_DROP_MAX_INTERVAL := 11.0
const SKY_DROP_VALUE := 20
const SKY_DROP_FALL_SPEED := 70.0
const COVER_COLOR := Color(0.03, 0.04, 0.1, 0.88)
const FOG_COLOR := Color(0.85, 0.88, 0.9, 0.9)
const FOG_FIRST_COL := 5
const FOG_ON_TIME := 20.0
const FOG_OFF_TIME := 5.0
const FOG_BLOW_TIME := 10.0
const BOSS_RUSH_BREAK := 12.0
const BOSS_RUSH_WATER := 100
const HELP_START_WATER := 50
const HELP_EXTRA_TIME := 20.0
const RACE_SPARE_TIME := 85.0
const RACE_BOSS_TIME := 30.0
const RACE_THREE_STARS := 0.4
const RACE_TWO_STARS := 0.15
const NO_FERTILIZER_LIMIT := 999
const COIN_DROP_LIFE := 6.0
const COIN_DROP_VISUAL_SIZE := 44
const BELT_PREVIEW_SIZE := 3
const BELT_PREVIEW_Y := 626.0
const BELT_PREVIEW_TILE := 72.0

# --- Gra zespolowa: wiecej wrogow (ulamek wielkosci fali), wiecej wody na start
# (woda jest wspolna), a host wysyla stan planszy tyle razy na sekunde. ---
const TEAM_EXTRA_ENEMIES := 0.5
const TEAM_START_WATER := 150
const TEAM_SNAPSHOT_INTERVAL := 1.0 / 15.0
# Podglad planszy znajomego w pojedynku (okolo 1/4 rozmiaru planszy).
const DUEL_VIEW_INTERVAL := 0.22
const DUEL_VIEW_SCALE := 0.26
const DUEL_VIEW_HEADER := 22.0
const DUEL_VIEW_MAX_ENEMIES := 80
const TEAM_VIEW_SMOOTHING := 20.0

# --- Tryb nieskonczony: trudnosc rosnie z czasem przetrwanym przez gracza
# (w minutach, patrz _endless_difficulty()). ---
const ENDLESS_FIRST_WAVE_SIZES := [2, 3]   # fale 1 i 2 celowo male
const ENDLESS_BASE_WAVE_SIZE := 5          # fala 3
const ENDLESS_SIZE_PER_WAVE := 1.0         # +wrogow z kazda kolejna fala
const ENDLESS_SIZE_PER_MINUTE := 1.5       # +wrogow za kazda przetrwana minute
const ENDLESS_HP_PER_MINUTE := 0.12        # +12% HP wrogow i bossow na minute
const ENDLESS_SPEED_PER_MINUTE := 0.04     # +4% predkosci na minute...
const ENDLESS_MAX_SPEED_MULT := 1.6        # ...ale najwyzej tyle
const ENDLESS_MIN_SPAWN_INTERVAL := 0.35
const ENDLESS_MIN_BETWEEN_WAVES := 2.0
const ENDLESS_FIRST_BOSS_WAVE := 4         # indeks fali (5. fala) z pierwszym bossem
const ENDLESS_BOSS_EVERY := 4              # potem boss co tyle fal
const ENDLESS_EXTRA_BOSS_EVERY := 12       # co tyle fal kolejny boss naraz
const ENDLESS_FIRST_FERTILIZER_WAVE := 3   # indeks fali z pierwszym nawozem
const ENDLESS_FERTILIZER_EVERY := 4        # potem nawoz co tyle fal

var PLANT_TYPES: Array
var BOSS_TYPES: Array
var waves := []
# current_wave = ile fal juz ruszylo (indeks nastepnej do uruchomienia).
var current_wave := 0
var wave_spawn_queue := []
var time_to_next_spawn := 0.0
var between_waves_timer := 0.0
# Prawda, gdy ruszyla jakas fala, a plansza i kolejka nie sa jeszcze puste.
var wave_in_progress := false
# Czas od startu ostatniej fali (do nakladania fal) i rozmiar jej kolejki (do paska).
var wave_age := 0.0
var wave_queue_total := 1
var boss_spawned := false

var endless := false
var endless_time := 0.0
var kills := 0
var kills_label: Label

var water := START_WATER
var fertilizer := 0
var fertilizer_mode := false
# Indeksy fal, na poczatku ktorych na planszy pojawia sie nawoz.
var fertilizer_waves: Array = []
# Podmuchy w locie: {"x", "row", "dmg", "knockback", "hit": [wrogowie juz trafieni]}.
var active_gusts: Array = []
# Tryb usuwania: tapniecie "X", potem tapniecie rosliny - roslina znika bez
# zwrotu kropel wody.
var remove_mode := false
var remove_button: Button
var remove_border_sb: StyleBoxFlat
var hint_shovel: Control
# Pasek postepu fal (1.3) albo, bez niego (tryb nieskonczony), licznik fal.
var wave_bar_head: Control
var wave_bar_fill: ColorRect
var wave_bar_flags: Array = []
var wave_bar_pos := 0.0
var wave_counter_label: Label
# Szkodniki, ktore wyniosly lup poza plansze i czekaja na powrot sa w enemies
# z kluczem "away" (patrz sekcja "Kradziez lupu").
# Otwarte okienko pauzy albo "Czy na pewno?" (null = gra toczy sie normalnie).
var pause_layer: CanvasLayer
# Ekran wygranej (notatki 2026-12-22): przyciemniona plansza, a na wierzchu tylko
# napis, nagrody i przyciski. Wszystko z _end_label, nagrod i przyciskow konca
# gry trafia na te warstwe, gdy istnieje (_end_parent).
var end_layer: CanvasLayer
var won_game := false
const END_LAYER := 9
const END_SHADE := Color(0.03, 0.05, 0.03, 0.86)
var top_buttons: Array = []
# plant_idx -> pozostaly czas odnowienia (s); brak wpisu = roslina gotowa.
var plant_cooldowns := {}

var grid_occupancy := []
var blocked_cells := {}
var plants := []
var enemies := []
var projectiles := []
var homing_projectiles := []
# _cell_key(col, row) -> {"node", "hp", "max_hp", "col", "row", "bar", "hurt_timer"}
var junk_piles := {}
var water_drops := []
var fertilizer_drops := []
var selected_plant_type := -1
var game_over := false

# Kosiarki (kupowane za rubiny w trakcie poziomu): rzad -> {"node", "icon", "price", "owned", "running"}.
const MOWER_SPEED := 520.0
const MOWER_DAMAGE := 1000
const MOWER_SIZE := 70.0
const MOWER_GHOST_COLOR := Color(0.2, 0.2, 0.2, 0.55)
var mowers := {}
var water_count_label: Label
var wave_label: Label
var message_label: Label
# {"plant_idx", "button", "border_sb", "base_y", "cooldown_shade"} - jeden wpis
# na kafelek rosliny w pasku
var plant_tiles := []
var tile_height := TILE_HEIGHT
var tile_gap := TILE_GAP
# {"button", "border_sb", "count_label"} - kafelek nawozu (ten sam styl co rosliny)
var fertilizer_tile: Dictionary
var boss_name_label: Label
var boss_bar_bg: ColorRect
var boss_bar_fg: ColorRect

# Tekstura ostatniego wroga/bossa, ktory dotarl do domu - do duzej ikonki na
# ekranie przegranej (runda C, C7).
var last_enemy_texture := ""

# Wydarzenie: jego zasady i pomoc kupiona na ten etap ("" = bez pomocy).
var event_game := false
var event_rules := {}
var help_type := ""
# Wszystkie pomoce tego etapu (miks wydarzen moze miec dwie); help_type to pierwsza.
var help_types: Array = []
var sky_drop_timer := SKY_DROP_FIRST_INTERVAL
var fertilizer_event_timer := 0.0
# Noc i mgla: nakladki na pola [kolumna][rzad]; latarnia swieci nad jednym rzedem.
var cover_cells: Array = []
var lantern_pending := false
var lantern_row := -1
var fog_on := true
var fog_phase_left := FOG_ON_TIME
var fog_blow_left := 0.0
var fog_blow_button: Button
# Darmowa roslina z pomocy (Bumorzech): jej przycisk i czy jest wybrana.
var free_plant_button: Button
var free_plant_selected := false
var shield_left := 0
var race_total := 0.0
var race_left := 0.0
var coin_drops: Array = []
# Tasma z podgladem: {"plant", "swapped"} i przyciski podgladu.
var belt_queue: Array = []
var belt_preview_layer: Control

# Tasma roslin: bez wody i talii; belt_items to rosliny na pasku po kolei,
# belt_slot to wybrane miejsce na pasku (-1 = zadne).
var belt := false
var belt_items: Array = []
var belt_slot := -1
var belt_timer := BELT_FIRST_PLANT_TIME

# Gra zespolowa: symulacje liczy host; gosc (is_guest) tylko wysyla akcje i
# rysuje to, co dostaje. net_views: klucz -> {"node", "target", pasek zycia...}.
var team := false
var is_guest := false
var next_entity_id := 1
var snapshot_timer := 0.0
var net_views := {}
# Host pilnuje tez odnawiania roslin goscia: indeks rosliny -> pozostaly czas.
var guest_cooldowns := {}
# Pojedynek ze znajomym (rywalizacja) i liczba pokonanych od ostatniego duzego wroga.
var duel := false
var duel_big_counter := 0
var duel_view: Control
var duel_view_units: Control
var duel_view_water: Label
var duel_view_timer := 0.0
# Zasady trybow z rotacji dodatkow (AddonModes) - null poza nimi.
var modes: AddonModes = null
# Czy gracz stracil w tej grze jakas rosline (zadanie bingo).
var plant_lost := false
# Pierwsze kroki na 1. poziomie: numer kroku i strzalka.
var tutorial_step := -1
var tutorial_arrow: Control

func _ready() -> void:
	# Pojedynek: kazdy telefon liczy wlasna gre, a wspolne sa tylko wysylani wrogowie.
	duel = NetSession.active and NetSession.mode == NetSession.MODE_DUEL
	team = NetSession.active and not duel
	is_guest = team and not NetSession.is_host
	event_game = GameState.is_event_game()
	if event_game:
		event_rules = GameState.playing_event()
		belt = event_rules["planting"] == "belt"
		if GameState.event_help_active and event_rules.has("help"):
			help_types.append(event_rules["help"]["type"])
		if GameState.event_help_active:
			help_types.append_array(GameState.event_help_types)
		GameState.event_help_types = []
		help_type = help_types[0] if not help_types.is_empty() else ""
		GameState.event_help_active = false
		# Powtorka etapu bez ponownego zakupu nie zachowuje kupionej czwartej rosliny.
		if event_rules.get("forced_deck", false) and not (help_types.has("fourth_plant") or help_types.has("reroll")):
			GameState.current_loadout = GameState.event_forced_plants.duplicate()
		# Kupka za kupka: Pnacza zawsze w talii, poza limitem miejsc.
		if event_rules.get("pile_after_pile", false) and not GameState.current_loadout.has(_plant_index("vines")):
			GameState.current_loadout.append(_plant_index("vines"))
			quick_one_shots_cache = -1
	if team:
		water = TEAM_START_WATER
	randomize()
	PLANT_TYPES = PlantData.TYPES
	BOSS_TYPES = BossData.TYPES
	endless = GameState.is_endless_level(GameState.current_level_index) or duel
	# W trybie nieskonczonym fale sa dopisywane w locie, wiec potrzebna jest
	# wlasna (modyfikowalna) tablica zamiast stalej z LevelData.
	waves = [] if endless else _current_level()["waves"]
	_setup_fertilizer_waves()
	between_waves_timer = 3.0
	_setup_grid_occupancy()
	_setup_blocked_cells()
	_build_background()
	_build_grid_visual()
	_build_mowers()
	_build_hud()
	_build_top_buttons()
	_build_water_counter()
	if _has_rented_slot():
		tile_height = COMPACT_TILE_HEIGHT
		tile_gap = COMPACT_TILE_GAP
	_build_plant_bar()
	_build_fertilizer_tile()
	_build_remove_button()
	_update_hud()
	if team:
		_setup_team()
	if duel:
		_setup_duel()
	if event_game:
		_setup_event()
		if SeasonalModes.is_seasonal(event_rules):
			modes = SeasonalModes.new(self, event_rules, help_type, help_types)
			modes.setup()
		elif AddonModes.is_needed(event_rules):
			modes = AddonModes.new(self, event_rules, help_type, help_types)
			modes.setup()
	elif not team and not duel and GameState.current_level_index == 0 and not GameState.is_guide_seen("tutorial_play"):
		_start_tutorial()

func _current_level() -> Dictionary:
	return GameState.current_level()

# Siodma roslina w talii oznacza miejsce wypozyczone za rubiny na te jedna gre.
func _has_rented_slot() -> bool:
	return not belt and GameState.current_loadout.size() > GameState.MAX_LOADOUT

# Nawozy pojawiaja sie same, rozlozone rowno na kolejne etapy poziomu.
func _setup_fertilizer_waves() -> void:
	if event_rules.has("puzzle"):
		return
	var count := LevelData.fertilizer_count(GameState.current_level_index)
	for k in range(count):
		fertilizer_waves.append(int((k + 1) * waves.size() / float(count + 1)))

func _fertilizer_appears_on_wave(wave_idx: int) -> bool:
	if endless:
		return wave_idx >= ENDLESS_FIRST_FERTILIZER_WAVE and (wave_idx - ENDLESS_FIRST_FERTILIZER_WAVE) % ENDLESS_FERTILIZER_EVERY == 0
	return fertilizer_waves.has(wave_idx)

# W grze zespolowej nawozy sa wspolne, wiec limit ustala NetSession.
func _fertilizer_limit() -> int:
	if event_rules.has("fertilizer_every"):
		return NO_FERTILIZER_LIMIT
	return NetSession.team_fertilizer_limit if team else GameState.fertilizer_limit

func _fertilizer_full_message() -> String:
	return Lang.f("fertilizer_full", [_fertilizer_limit()])

func _cactus_water_multiplier() -> float:
	return _current_level().get("cactus_water_multiplier", 1.0)

func _cell_key(col: int, row: int) -> String:
	return "%d_%d" % [col, row]

func _setup_grid_occupancy() -> void:
	grid_occupancy.clear()
	for c in range(COLS):
		var col_arr := []
		for r in range(ROWS):
			col_arr.append(null)
		grid_occupancy.append(col_arr)

func _setup_blocked_cells() -> void:
	blocked_cells.clear()
	for pos in _current_level().get("blocked_tiles", []):
		blocked_cells[_cell_key(pos[0], pos[1])] = true

func _build_background() -> void:
	add_child(UiIcons.screen_background("yard"))

func _build_grid_visual() -> void:
	var grass_texture := load("res://assets/sprites/ui/grass_tile.png")
	for c in range(COLS):
		for r in range(ROWS):
			var tile: Control
			if c == SAFE_COL:
				tile = _make_gravel_tile(c, r)
			else:
				var grass := TextureRect.new()
				grass.texture = grass_texture
				grass.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				grass.stretch_mode = TextureRect.STRETCH_SCALE
				grass.modulate = Color(1, 1, 1) if (c + r) % 2 == 0 else Color(0.88, 0.92, 0.85)
				tile = grass
			tile.position = Vector2(GRID_LEFT + c * CELL, GRID_TOP + r * CELL)
			tile.size = Vector2(CELL - 2, CELL - 2)
			tile.mouse_filter = Control.MOUSE_FILTER_STOP
			tile.gui_input.connect(_on_tile_gui_input.bind(c, r))
			if blocked_cells.has(_cell_key(c, r)):
				tile.modulate = tile.modulate.darkened(0.45)
				var blocked_overlay := ColorRect.new()
				blocked_overlay.color = Color(0.5, 0.1, 0.1, 0.4)
				blocked_overlay.size = Vector2(CELL - 2, CELL - 2)
				blocked_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tile.add_child(blocked_overlay)
			add_child(tile)

# Zwirowa sciezka 10. kolumny: plik ui/safe_path_tile.png, a bez niego piaskowe
# pole z kamyczkami rysowanymi w kodzie (te same dla danego pola przy kazdym starcie).
func _make_gravel_tile(col: int, row: int) -> Control:
	var file := UiIcons.file_icon("safe_path_tile", CELL - 2)
	if file != null:
		file.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		file.stretch_mode = TextureRect.STRETCH_SCALE
		return file
	var base := ColorRect.new()
	base.color = Color(0.78, 0.7, 0.52) if (col + row) % 2 == 0 else Color(0.73, 0.65, 0.48)
	var rng := RandomNumberGenerator.new()
	rng.seed = col * 31 + row * 7 + 5
	var shades := [Color(0.62, 0.56, 0.42), Color(0.88, 0.82, 0.66), Color(0.55, 0.5, 0.4), Color(0.92, 0.88, 0.76)]
	for i in range(14):
		var pebble := ColorRect.new()
		var side := rng.randf_range(3.0, 8.0)
		pebble.size = Vector2(side, side * rng.randf_range(0.6, 1.0))
		pebble.position = Vector2(rng.randf_range(2.0, CELL - 12.0), rng.randf_range(2.0, CELL - 12.0))
		pebble.color = shades[rng.randi() % shades.size()]
		pebble.mouse_filter = Control.MOUSE_FILTER_IGNORE
		base.add_child(pebble)
	return base

func _build_hud() -> void:
	var level_title := Label.new()
	level_title.text = Lang.t("duel_title") if duel else LevelData.title(_current_level())
	level_title.position = Vector2(GRID_LEFT, 4)
	level_title.add_theme_font_size_override("font_size", 16)
	add_child(level_title)

	# wave_label to teraz tylko podpowiedz (wybrana roslina, tryb usuwania, nawozu);
	# postep fal jest na pasku (_build_wave_bar), a w trybie nieskonczonym w liczniku.
	wave_label = Label.new()
	wave_label.position = Vector2(GRID_LEFT, 26)
	wave_label.add_theme_font_size_override("font_size", 18)
	add_child(wave_label)
	hint_shovel = UiIcons.shovel(22)
	hint_shovel.position = Vector2(GRID_LEFT, 27)
	hint_shovel.visible = false
	add_child(hint_shovel)
	_build_wave_bar()

	message_label = Label.new()
	message_label.position = Vector2(GRID_LEFT, GRID_TOP + ROWS * CELL + 8)
	message_label.add_theme_font_size_override("font_size", 20)
	add_child(message_label)

	# Pasek HP bossa: na stale nad siatka, wysrodkowany wzgledem niej (nie
	# calego ekranu, bo po lewej jest teraz pasek roslin), widoczny tylko
	# gdy boss zyje.
	boss_name_label = Label.new()
	boss_name_label.position = Vector2(GRID_CENTER_X - 150, 2)
	boss_name_label.add_theme_font_size_override("font_size", 18)
	boss_name_label.visible = false
	add_child(boss_name_label)

	boss_bar_bg = ColorRect.new()
	boss_bar_bg.color = Color(0.1, 0.1, 0.1, 0.85)
	boss_bar_bg.position = Vector2(GRID_CENTER_X - 150, 24)
	boss_bar_bg.size = Vector2(300, 14)
	boss_bar_bg.visible = false
	add_child(boss_bar_bg)

	boss_bar_fg = ColorRect.new()
	boss_bar_fg.color = Color(0.8, 0.15, 0.15)
	boss_bar_fg.position = boss_bar_bg.position
	boss_bar_fg.size = Vector2(300, 14)
	boss_bar_fg.visible = false
	add_child(boss_bar_fg)

	# Tryb nieskonczony: licznik pokonanych wrogow i rekord, w prawym gornym
	# rogu, pod przyciskami WYJSCIE i pauzy.
	kills_label = Label.new()
	kills_label.position = Vector2(GRID_LEFT + COLS * CELL - 280, TOP_BTN_HEIGHT + 4)
	kills_label.size = Vector2(280, 30)
	kills_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	kills_label.add_theme_font_size_override("font_size", 20)
	kills_label.visible = endless
	add_child(kills_label)

# --- Pasek postepu fal (1.3) ---
# Wypelnia sie od prawej do lewej, w miare jak fale wychodza. Flaga oznacza koniec
# wypuszczania kazdej fali, na samym koncu jest ikona bossa (gdy poziom go ma), a
# mala glowka smieciostwora jedzie po pasku. Grafiki opcjonalne w ui/: wave_flag,
# wave_boss, wave_head (bez nich rysunki zastepcze). Bez paska (tryb nieskonczony,
# pojedynek, Wielkie sprzatanie, Zagadka) jest tylko licznik "Fala N" albo nic.
func _wave_bar_needed() -> bool:
	return not endless and not event_rules.has("puzzle") and not event_rules.has("clean_piles") and waves.size() > 0

func _wave_bar_has_boss() -> bool:
	return _current_level().get("boss", -1) >= 0

func _wave_bar_slots() -> int:
	return waves.size() + (1 if _wave_bar_has_boss() else 0)

# x na pasku (wzgledem lewej krawedzi paska) dla ulamka postepu f: 0 = prawy koniec.
func _wave_bar_x(f: float) -> float:
	return (WAVE_BAR_W - WAVE_BAR_PAD) - f * (WAVE_BAR_W - 2.0 * WAVE_BAR_PAD)

func _build_wave_bar() -> void:
	if not _wave_bar_needed():
		wave_counter_label = Label.new()
		wave_counter_label.position = Vector2(WAVE_BAR_X, WAVE_BAR_Y + 8)
		wave_counter_label.add_theme_font_size_override("font_size", 22)
		wave_counter_label.visible = not event_rules.has("puzzle")
		add_child(wave_counter_label)
		return
	var root := Control.new()
	root.position = Vector2(WAVE_BAR_X, WAVE_BAR_Y)
	root.size = Vector2(WAVE_BAR_W, WAVE_BAR_TOP + WAVE_BAR_H + 6)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var bg := Panel.new()
	bg.position = Vector2(0, WAVE_BAR_TOP)
	bg.size = Vector2(WAVE_BAR_W, WAVE_BAR_H)
	bg.clip_contents = true
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_sb := UiIcons.round_style(Color(0.08, 0.1, 0.08, 0.8), 9)
	bg_sb.set_border_width_all(2)
	bg_sb.border_color = Color(0.45, 0.38, 0.25)
	bg.add_theme_stylebox_override("panel", bg_sb)
	root.add_child(bg)
	wave_bar_fill = ColorRect.new()
	wave_bar_fill.color = Color(0.4, 0.78, 0.3)
	wave_bar_fill.position = Vector2(WAVE_BAR_W, 0)
	wave_bar_fill.size = Vector2(0, WAVE_BAR_H)
	wave_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(wave_bar_fill)

	var slots := _wave_bar_slots()
	wave_bar_flags.clear()
	for k in range(waves.size()):
		var f := float(k + 1) / slots
		var flag := _make_wave_flag()
		flag.position = Vector2(_wave_bar_x(f) - 4.0, 0)
		root.add_child(flag)
		wave_bar_flags.append({"node": flag, "f": f})
	if _wave_bar_has_boss():
		var boss := _make_wave_boss_icon()
		boss.position = Vector2(_wave_bar_x(1.0) - 15.0, WAVE_BAR_TOP + WAVE_BAR_H / 2.0 - 15.0)
		root.add_child(boss)
		wave_bar_flags.append({"node": boss, "f": 1.0})

	wave_bar_head = UiIcons.file_icon("wave_head", 30)
	if wave_bar_head == null:
		wave_bar_head = _make_sprite(ENEMY_TYPES[0]["texture"], 30)
	wave_bar_head.position = Vector2(_wave_bar_x(0.0) - 15.0, WAVE_BAR_TOP + WAVE_BAR_H / 2.0 - 15.0)
	wave_bar_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(wave_bar_head)

# Flaga fali: maly maszt z czerwonym proporczykiem (albo ui/wave_flag.png).
func _make_wave_flag() -> Control:
	var file := UiIcons.file_icon("wave_flag", 28)
	if file != null:
		return file
	var c := Control.new()
	c.size = Vector2(22, 30)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pole := ColorRect.new()
	pole.color = Color(0.45, 0.3, 0.15)
	pole.position = Vector2(4, 0)
	pole.size = Vector2(3, 28)
	pole.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(pole)
	var cloth := Polygon2D.new()
	cloth.polygon = PackedVector2Array([Vector2(7, 1), Vector2(21, 7), Vector2(7, 13)])
	cloth.color = Color(0.9, 0.2, 0.2)
	c.add_child(cloth)
	return c

# Ikona bossa na koncu paska: czerwona glowa z bialymi oczami (albo ui/wave_boss.png).
func _make_wave_boss_icon() -> Control:
	var file := UiIcons.file_icon("wave_boss", 32)
	if file != null:
		return file
	var c := Control.new()
	c.size = Vector2(30, 30)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var head := Polygon2D.new()
	head.polygon = _circle_points(16)
	head.scale = Vector2(14, 14)
	head.position = Vector2(15, 15)
	head.color = Color(0.75, 0.12, 0.12)
	c.add_child(head)
	for eye_x in [9.0, 21.0]:
		var eye := Polygon2D.new()
		eye.polygon = _circle_points(10)
		eye.scale = Vector2(3.5, 3.5)
		eye.position = Vector2(eye_x, 12)
		eye.color = Color(1, 1, 1)
		c.add_child(eye)
	var mouth := ColorRect.new()
	mouth.color = Color(0.2, 0.05, 0.05)
	mouth.position = Vector2(8, 20)
	mouth.size = Vector2(14, 4)
	mouth.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(mouth)
	return c

# Gdzie powinna byc glowka: koniec wypuszczania fali k to flaga k, a gdy boss juz
# wyszedl - koniec paska.
func _wave_bar_target() -> float:
	var slots := _wave_bar_slots()
	if boss_spawned:
		return 1.0
	if current_wave <= 0:
		return 0.0
	var spawned := 1.0 - clampf(wave_spawn_queue.size() / float(max(1, wave_queue_total)), 0.0, 1.0)
	return clampf((current_wave - 1 + spawned) / slots, 0.0, 1.0)

func _update_wave_bar(delta: float) -> void:
	if wave_bar_head == null:
		return
	wave_bar_pos = lerpf(wave_bar_pos, _wave_bar_target(), 1.0 - exp(-6.0 * delta))
	var head_x := _wave_bar_x(wave_bar_pos)
	wave_bar_head.position.x = head_x - 15.0
	wave_bar_fill.position.x = head_x
	wave_bar_fill.size.x = WAVE_BAR_W - head_x
	for entry in wave_bar_flags:
		var reached: bool = wave_bar_pos >= entry["f"] - 0.003
		entry["node"].modulate = Color(1, 1, 1) if reached else Color(0.62, 0.62, 0.66)

func _build_water_counter() -> void:
	var icon := _make_sprite(WATER_DROP_TEXTURE, WATER_ICON_SIZE)
	icon.position = Vector2(SIDEBAR_X, SIDEBAR_TOP)
	icon.visible = not belt
	add_child(icon)

	water_count_label = Label.new()
	water_count_label.visible = not belt
	water_count_label.position = Vector2(SIDEBAR_X + WATER_ICON_SIZE + 10, SIDEBAR_TOP - 4)
	water_count_label.add_theme_font_size_override("font_size", 30)
	add_child(water_count_label)

func _sidebar_tiles_top() -> float:
	return SIDEBAR_TOP + WATER_ICON_SIZE + 18.0

# Wspolny wyglad kafelka w pasku po lewej (roslina albo nawoz): Button z
# wlasnym StyleBoxFlat i ikonka po lewej; dzieci maja mouse_filter = IGNORE,
# zeby tapniecie zawsze trafialo w sam przycisk.
func _build_tile(y: float, icon_texture: String) -> Dictionary:
	var btn := Button.new()
	btn.position = Vector2(SIDEBAR_X, y)
	btn.size = Vector2(TILE_WIDTH, tile_height)
	# flat = false: przycisk "flat" w ogole nie rysuje StyleBoxa (tla i ramki).
	btn.flat = false
	btn.focus_mode = Control.FOCUS_NONE

	var border_sb := StyleBoxFlat.new()
	border_sb.bg_color = TILE_BG_COLOR
	border_sb.set_border_width_all(TILE_BORDER_WIDTH)
	border_sb.border_color = TILE_BORDER_COLOR
	border_sb.set_corner_radius_all(10)
	for state in ["normal", "hover", "pressed"]:
		btn.add_theme_stylebox_override(state, border_sb)
	add_child(btn)

	var icon := _make_sprite(icon_texture, TILE_ICON_SIZE)
	icon.position = Vector2(10, (tile_height - TILE_ICON_SIZE) / 2.0)
	btn.add_child(icon)

	return {"button": btn, "border_sb": border_sb, "base_y": y}

# Podswietlenie wybranego kafelka: jasniejsze tlo, grubsza ramka i wysuniecie
# w prawo, zeby od razu bylo widac, co zostanie posadzone/uzyte.
func _set_tile_selected(tile: Dictionary, selected: bool, border_color: Color) -> void:
	var sb: StyleBoxFlat = tile["border_sb"]
	# Kafelek z wlasnym tlem (Sortowanie smieci: kolor pojemnika) zostaje w tym kolorze,
	# a wybrany jest tylko jasniejszy.
	if tile.has("bg_color"):
		sb.bg_color = tile["bg_color"].lightened(0.25) if selected else tile["bg_color"]
	else:
		sb.bg_color = TILE_SELECTED_BG_COLOR if selected else TILE_BG_COLOR
	sb.set_border_width_all(TILE_SELECTED_BORDER_WIDTH if selected else TILE_BORDER_WIDTH)
	sb.border_color = TILE_SELECTED_BORDER_COLOR if selected else border_color
	tile["button"].position.x = SIDEBAR_X + (TILE_SELECTED_SHIFT if selected else 0.0)

func _build_plant_bar() -> void:
	if belt:
		return
	var tiles_top := _sidebar_tiles_top()
	var loadout: Array = GameState.current_loadout
	if loadout.is_empty():
		# Np. Main.tscn odpalone wprost z edytora, bez przejscia przez
		# PlantSelect - pokaz wszystkie odblokowane rosliny (max talia).
		var unlocked := GameState.unlocked_plant_indices()
		loadout = unlocked.slice(0, min(GameState.MAX_LOADOUT, unlocked.size()))
	plant_tiles.clear()
	for i in range(loadout.size()):
		var plant_idx: int = loadout[i]
		var pt = PLANT_TYPES[plant_idx]
		var y := tiles_top + i * (tile_height + tile_gap)
		var tile := _build_tile(y, pt["texture"])
		tile["plant_idx"] = plant_idx

		# Koszt: mala kropla i obok niej liczba, przy prawej krawedzi kafelka (liczba
		# na samej kropli byla nieczytelna, a trzycyfrowa wychodzila poza nia - 1.3.1).
		var cost_icon := _make_sprite(WATER_DROP_TEXTURE, 30)
		cost_icon.position = Vector2(TILE_WIDTH - 98, (tile_height - 30) / 2.0)
		tile["button"].add_child(cost_icon)

		var cost_label := Label.new()
		cost_label.text = str(pt["cost"])
		cost_label.position = Vector2(TILE_WIDTH - 66, (tile_height - 30) / 2.0)
		cost_label.size = Vector2(56, 30)
		cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		cost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cost_label.add_theme_font_size_override("font_size", 21)
		cost_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
		cost_label.add_theme_constant_override("outline_size", 5)
		cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile["button"].add_child(cost_label)

		# Cien odnawiania - na starcie ukryty (wysokosc 0), patrz _update_cooldowns().
		var shade := ColorRect.new()
		shade.color = TILE_COOLDOWN_SHADE
		shade.size = Vector2(TILE_WIDTH, 0)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile["button"].add_child(shade)
		tile["cooldown_shade"] = shade

		tile["button"].pressed.connect(_on_plant_button_pressed.bind(plant_idx))
		plant_tiles.append(tile)

func _build_fertilizer_tile() -> void:
	var loadout_size: int = GameState.MAX_LOADOUT if belt else plant_tiles.size()
	var y :=_sidebar_tiles_top() + loadout_size * (tile_height + tile_gap)
	fertilizer_tile = _build_tile(y, FERTILIZER_TEXTURE)

	var count_label := Label.new()
	count_label.position = Vector2(TILE_ICON_SIZE + 22, (tile_height - 30) / 2.0)
	count_label.size = Vector2(90, 30)
	count_label.add_theme_font_size_override("font_size", 22)
	count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fertilizer_tile["button"].add_child(count_label)
	fertilizer_tile["count_label"] = count_label

	fertilizer_tile["button"].pressed.connect(_on_fertilizer_button_pressed)

# Przycisk "X" pod prawym dolnym rogiem planszy - wlacza/wylacza tryb usuwania.
func _build_remove_button() -> void:
	remove_button = Button.new()
	# Lopata zamiast "X" (1.6); ui/shovel.png, a bez pliku rysunek zastepczy.
	var shovel := UiIcons.shovel(REMOVE_BTN_SIZE - 16.0)
	shovel.position = Vector2(8, 8)
	shovel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	remove_button.add_child(shovel)
	remove_button.position = Vector2(GRID_LEFT + COLS * CELL - REMOVE_BTN_SIZE, GRID_TOP + ROWS * CELL + 8)
	remove_button.size = Vector2(REMOVE_BTN_SIZE, REMOVE_BTN_SIZE)
	remove_button.focus_mode = Control.FOCUS_NONE

	remove_border_sb = StyleBoxFlat.new()
	remove_border_sb.bg_color = TILE_BG_COLOR
	remove_border_sb.set_border_width_all(TILE_BORDER_WIDTH)
	remove_border_sb.border_color = TILE_BORDER_COLOR
	remove_border_sb.set_corner_radius_all(10)
	for state in ["normal", "hover", "pressed"]:
		remove_button.add_theme_stylebox_override(state, remove_border_sb)
	remove_button.pressed.connect(_on_remove_button_pressed)
	add_child(remove_button)

# --- WYJSCIE i pauza ---
func _build_top_buttons() -> void:
	var right := GRID_LEFT + COLS * CELL

	var pause_btn := _make_top_button(Vector2(right - PAUSE_BTN_WIDTH, 2), Vector2(PAUSE_BTN_WIDTH, TOP_BTN_HEIGHT))
	var icon := UiIcons.pause(TOP_BTN_HEIGHT - 12)
	icon.position = Vector2(6, 6)
	pause_btn.add_child(icon)
	pause_btn.pressed.connect(_on_pause_pressed)
	# W grze zespolowej nie ma pauzy - gra toczy sie u obu graczy naraz.
	pause_btn.visible = not team

	var exit_btn := _make_top_button(Vector2(right - PAUSE_BTN_WIDTH - TOP_BTN_GAP - EXIT_BTN_WIDTH, 2), Vector2(EXIT_BTN_WIDTH, TOP_BTN_HEIGHT))
	exit_btn.text = Lang.t("exit")
	exit_btn.add_theme_font_size_override("font_size", 20)
	exit_btn.pressed.connect(_on_exit_pressed)

	top_buttons = [pause_btn, exit_btn]

# Po koncu gry sa juz przyciski "Zagraj ponownie" / "Wybierz poziom".
func _hide_top_buttons() -> void:
	for btn in top_buttons:
		btn.visible = false

func _make_top_button(pos: Vector2, btn_size: Vector2) -> Button:
	var btn := Button.new()
	btn.position = pos
	btn.size = btn_size
	btn.focus_mode = Control.FOCUS_NONE
	var sb := StyleBoxFlat.new()
	sb.bg_color = TILE_BG_COLOR
	sb.set_border_width_all(TILE_BORDER_WIDTH)
	sb.border_color = TILE_BORDER_COLOR
	sb.set_corner_radius_all(10)
	for state in ["normal", "hover", "pressed"]:
		btn.add_theme_stylebox_override(state, sb)
	add_child(btn)
	return btn

func _on_pause_pressed() -> void:
	if game_over or pause_layer != null:
		return
	var layer := _open_pause_layer(Color(0.1, 0.25, 0.1, 0.7))

	# Duzy przycisk "graj" na srodku ekranu - wznawia gre.
	var size := 180.0
	var resume_btn := Button.new()
	resume_btn.position = Vector2(VIEWPORT_WIDTH - size, VIEWPORT_HEIGHT - size) / 2.0
	resume_btn.size = Vector2(size, size)
	resume_btn.focus_mode = Control.FOCUS_NONE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.95, 0.95, 0.9)
	sb.set_border_width_all(6)
	sb.border_color = Color(0.2, 0.2, 0.2)
	sb.set_corner_radius_all(24)
	for state in ["normal", "hover", "pressed"]:
		resume_btn.add_theme_stylebox_override(state, sb)
	var icon := UiIcons.play(size - 40, Color(0.15, 0.15, 0.15))
	icon.position = Vector2(20, 20)
	resume_btn.add_child(icon)
	resume_btn.pressed.connect(_close_pause_layer)
	layer.add_child(resume_btn)

func _on_exit_pressed() -> void:
	if game_over or pause_layer != null:
		return
	var layer := _open_pause_layer(Color(0, 0, 0, 0.55))

	var panel := Panel.new()
	panel.size = Vector2(460, 240)
	panel.position = (Vector2(VIEWPORT_WIDTH, VIEWPORT_HEIGHT) - panel.size) / 2.0
	var panel_sb := StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.95, 0.93, 0.85)
	panel_sb.set_border_width_all(5)
	panel_sb.border_color = Color(0.25, 0.2, 0.15)
	panel_sb.set_corner_radius_all(18)
	panel.add_theme_stylebox_override("panel", panel_sb)
	layer.add_child(panel)

	var question := Label.new()
	question.text = Lang.t("are_you_sure")
	question.add_theme_font_size_override("font_size", 36)
	question.add_theme_color_override("font_color", Color(0.15, 0.12, 0.1))
	question.position = Vector2(0, 30)
	question.size = Vector2(panel.size.x, 50)
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(question)

	var stay_btn := _make_dialog_button(Lang.t("stay"), STAY_BTN_COLOR, Vector2(40, 130))
	stay_btn.pressed.connect(_close_pause_layer)
	panel.add_child(stay_btn)

	var leave_btn := _make_dialog_button(Lang.t("leave"), LEAVE_BTN_COLOR, Vector2(250, 130))
	leave_btn.pressed.connect(_leave_to_level_select)
	panel.add_child(leave_btn)

func _make_dialog_button(label: String, color: Color, pos: Vector2) -> Button:
	var btn := Button.new()
	btn.text = label
	btn.position = pos
	btn.size = Vector2(170, 70)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 26)
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(35)
	for state in ["normal", "hover", "pressed"]:
		btn.add_theme_stylebox_override(state, sb)
	return btn

# Zatrzymuje gre (wrogow, pociski, krople, animacje) i zaslania ja
# polprzezroczystym tlem, ktore tez blokuje klikanie w plansze.
func _open_pause_layer(shade: Color) -> CanvasLayer:
	pause_layer = CanvasLayer.new()
	pause_layer.layer = OVERLAY_LAYER
	pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_layer)

	var bg := ColorRect.new()
	bg.color = shade
	bg.position = Vector2(0, 0)
	bg.size = Vector2(VIEWPORT_WIDTH, VIEWPORT_HEIGHT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_layer.add_child(bg)

	get_tree().paused = not team
	return pause_layer

func _close_pause_layer() -> void:
	get_tree().paused = false
	if pause_layer != null:
		pause_layer.queue_free()
		pause_layer = null

func _leave_to_level_select() -> void:
	# W trybie nieskonczonym przerwana gra tez moze pobic rekord.
	if endless and not duel:
		GameState.submit_endless_score(kills)
	NetSession.end_session()
	get_tree().paused = false
	get_tree().change_scene_to_file(GameState.play_screen() if event_game else "res://scenes/LevelSelect.tscn")

func _on_plant_button_pressed(idx: int) -> void:
	if game_over:
		return
	free_plant_selected = false
	if plant_cooldowns.has(idx):
		message_label.text = Lang.t("plant_recharging")
		return
	if water < PLANT_TYPES[idx]["cost"]:
		message_label.text = Lang.t("too_little_water")
		return
	# Ponowne tapniecie wybranej rosliny odznacza ja.
	selected_plant_type = -1 if selected_plant_type == idx else idx
	fertilizer_mode = false
	remove_mode = false
	message_label.text = ""
	_update_hud()

# Ponowne tapniecie nawozu wylacza tryb nawozu (notatki 2026-11-03).
func _on_fertilizer_button_pressed() -> void:
	if game_over:
		return
	if fertilizer_mode:
		fertilizer_mode = false
		message_label.text = ""
		_update_hud()
		return
	if fertilizer <= 0:
		return
	fertilizer_mode = true
	selected_plant_type = -1
	remove_mode = false
	_update_hud()

func _on_remove_button_pressed() -> void:
	if game_over:
		return
	remove_mode = not remove_mode
	selected_plant_type = -1
	fertilizer_mode = false
	message_label.text = ""
	_update_hud()

func _on_tile_gui_input(event: InputEvent, col: int, row: int) -> void:
	if game_over:
		return
	if not _is_tap_press(event):
		return
	if is_guest:
		if col >= SAFE_COL and not remove_mode and not fertilizer_mode:
			message_label.text = Lang.t("safe_path_here")
			return
		_guest_tile_tap(col, row)
		return
	if lantern_pending:
		lantern_pending = false
		lantern_row = row
		message_label.text = ""
		return
	if modes != null and modes.on_tile_tap(col, row):
		_update_hud()
		return
	# Zwirowa sciezka: nic sie tu nie sadzi (1.1).
	if col >= SAFE_COL and not remove_mode and not fertilizer_mode:
		message_label.text = Lang.t("safe_path_here")
		return
	if remove_mode:
		_try_remove_plant(col, row)
		return
	if fertilizer_mode:
		_try_apply_fertilizer(col, row)
		return
	_try_place_plant(col, row)

func _is_tap_press(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		return event.pressed
	if event is InputEventMouseButton:
		return event.pressed
	return false

func _try_place_plant(col: int, row: int) -> void:
	if selected_plant_type < 0:
		message_label.text = Lang.t("choose_plant_first")
		return
	var error := _place_plant(selected_plant_type, col, row)
	message_label.text = error
	if error != "":
		return
	_record_planting(selected_plant_type)
	if belt:
		belt_items.remove_at(belt_slot)
		belt_slot = -1
		_rebuild_belt_tiles()
	elif free_plant_selected:
		free_plant_selected = false
		free_plant_button.queue_free()
		free_plant_button = null
	elif modes != null and modes.skip_cooldown(selected_plant_type):
		pass
	else:
		plant_cooldowns[selected_plant_type] = _recharge_time(selected_plant_type)
	if modes != null:
		modes.after_player_plant(selected_plant_type)
	selected_plant_type = -1
	_update_hud()

# Zadania bingo zwiazane z sadzeniem i krok przewodnika na 1. poziomie.
func _record_planting(type_idx: int) -> void:
	GameState.record_bingo("plant_any")
	if type_idx == 0:
		GameState.record_bingo("plant_corn")
	elif type_idx == PlantData.cactus_index():
		GameState.record_bingo("plant_cactus")
	if tutorial_step >= 0:
		_on_tutorial_planted(type_idx)

# Pnacza nie maja czego wzmocnic na planszy, wiec ulepszenie skraca ich odnawianie.
func _recharge_time(type_idx: int) -> float:
	var recharge: float = PLANT_TYPES[type_idx]["recharge"]
	if PLANT_TYPES[type_idx]["role"] == "vines":
		recharge /= GameState.plant_power(type_idx)
	# Losowa talia (Etap 2): gdy jedynymi bijacymi sa jednorazowe, odnawiaja sie 1 s.
	if _quick_one_shots() and ONE_SHOT_ROLES.has(PLANT_TYPES[type_idx]["role"]) and GameState.plant_deals_damage(type_idx):
		return QUICK_ONE_SHOT_RECHARGE
	return modes.recharge_time(type_idx, recharge) if modes != null else recharge

# Talia losowana przez gre (Narzucona talia, Jedna roslinka), w ktorej wszystkie
# rosliny zadajace obrazenia sa jednorazowe.
func _quick_one_shots() -> bool:
	if quick_one_shots_cache < 0:
		quick_one_shots_cache = 0
		if event_game and (event_rules.get("forced_deck", false) or event_rules.has("single_plant")):
			var any_damage := false
			var all_one_shot := true
			for idx in GameState.current_loadout:
				if GameState.plant_deals_damage(idx):
					any_damage = true
					if not ONE_SHOT_ROLES.has(PLANT_TYPES[idx]["role"]):
						all_one_shot = false
			quick_one_shots_cache = 1 if any_damage and all_one_shot else 0
	return quick_one_shots_cache == 1

# Sadzi rosline (u hosta, takze na prosbe goscia). Zwraca powod odmowy albo "".
# power: sila z ulepszen gracza, ktory sadzi; 0 = gracz na tym telefonie.
func _place_plant(type_idx: int, col: int, row: int, power := 0.0) -> String:
	if power <= 0.0:
		power = GameState.plant_power(type_idx)
	if col >= SAFE_COL:
		return Lang.t("safe_path_here")
	if blocked_cells.has(_cell_key(col, row)):
		return Lang.t("cell_blocked")
	if modes != null:
		var rule_error := modes.can_place(type_idx, col, row)
		if rule_error != "":
			return rule_error
	var pt = PLANT_TYPES[type_idx]
	var pile = junk_piles.get(_cell_key(col, row))
	if pt["role"] == "vines":
		if pile == null:
			return Lang.t("vines_only_piles")
	elif pile != null:
		return Lang.t("pile_here")
	if grid_occupancy[col][row] != null:
		return Lang.t("cell_taken")
	var cost: int = 0 if belt or free_plant_selected else pt["cost"]
	if modes != null and cost > 0:
		cost = modes.adjust_cost(type_idx, col, row, cost)
	if water < cost:
		return Lang.t("too_little_water")
	water -= cost
	if pt["role"] == "vines":
		_vines_destroy_pile(pile, pt["texture"])
		return ""
	var node := _make_sprite(pt["texture"], CELL - 16)
	node.position = Vector2(GRID_LEFT + col * CELL + 8, GRID_TOP + row * CELL + 8)
	add_child(node)
	var bar := _add_health_bar(node, CELL - 16)

	# Zloty pierscien pokazywany tylko podczas dzialania nawozu.
	var ring := _make_sprite(BOOST_RING_TEXTURE, CELL)
	ring.position = Vector2(-8, -8)
	ring.visible = false
	node.add_child(ring)

	var plant_hp: float = pt["hp"] * power if pt["role"] == "wall" else float(pt["hp"])
	var plant := {
		"id": _new_entity_id(), "power": power,
		"node": node, "hp": plant_hp, "max_hp": plant_hp, "col": col, "row": row,
		"type_idx": type_idx, "atk_timer": 0.0,
		"gen_timer": pt["water_interval"] * _cactus_water_multiplier() if pt.has("water_interval") else pt.get("period", 0.0),
		"age": 0.0,
		"bar": bar, "hurt_timer": HEALTH_BAR_HIDE_DELAY + 1.0,
		"boost_ring": ring, "boosted": false, "boost_timer": 0.0,
		"disable_timer": 0.0, "used": false,
		"poison_timer": 0.0, "poison_dmg": 0,
		# Pozycja bazowa, do ktorej wracaja animacje strzalu/kontrataku (runda C).
		"base_pos": node.position,
	}
	plants.append(plant)
	grid_occupancy[col][row] = plant
	if modes != null:
		modes.on_plant_placed(plant)
	return ""

func _try_apply_fertilizer(col: int, row: int) -> void:
	var plant = grid_occupancy[col][row]
	if plant == null:
		message_label.text = Lang.t("no_plant_here")
		return
	_apply_fertilizer(plant)
	fertilizer_mode = false
	message_label.text = ""
	_update_hud()

func _apply_fertilizer(plant: Dictionary) -> void:
	fertilizer -= 1
	plant["boosted"] = true
	var one_shot: bool = ONE_SHOT_ROLES.has(PLANT_TYPES[plant["type_idx"]]["role"])
	plant["boost_timer"] = INF if one_shot else FERTILIZER_BOOST_DURATION
	plant["boost_ring"].visible = true

# Ile razy mocniej dziala teraz roslina (nawoz).
func _plant_boost(plant: Dictionary) -> float:
	return FERTILIZER_BOOST_MULTIPLIER if plant["boosted"] else 1.0

# Usuniecie wlasnej rosliny: znika bez zwrotu kropel wody i bez nawozu.
func _try_remove_plant(col: int, row: int) -> void:
	var plant = grid_occupancy[col][row]
	if plant == null:
		message_label.text = Lang.t("no_plant_here")
		return
	if modes != null and not modes.can_remove(plant):
		message_label.text = Lang.t("cannot_remove")
		return
	_remove_plant(plant)
	GameState.record_bingo("remove")
	remove_mode = false
	message_label.text = ""
	_update_hud()

func _update_hud() -> void:
	water_count_label.text = str(water)

	for i in range(plant_tiles.size()):
		var tile: Dictionary = plant_tiles[i]
		var pt = PLANT_TYPES[tile["plant_idx"]]
		var affordable: bool = belt or water >= pt["cost"]
		tile["button"].modulate = Color(1, 1, 1) if affordable else TILE_NO_WATER_MODULATE
		var is_selected: bool = (i == belt_slot and selected_plant_type >= 0) if belt else selected_plant_type == tile["plant_idx"]
		_set_tile_selected(tile, is_selected, TILE_BORDER_COLOR if affordable else TILE_NO_WATER_BORDER_COLOR)

	var limit := _fertilizer_limit()
	fertilizer_tile["count_label"].text = str(fertilizer) if limit == NO_FERTILIZER_LIMIT else "%d / %d" % [fertilizer, limit]
	fertilizer_tile["button"].modulate = Color(1, 1, 1) if fertilizer > 0 else TILE_UNAFFORDABLE_MODULATE
	_set_tile_selected(fertilizer_tile, fertilizer_mode, TILE_BORDER_COLOR)

	remove_border_sb.bg_color = REMOVE_ACTIVE_BG_COLOR if remove_mode else TILE_BG_COLOR
	remove_border_sb.set_border_width_all(TILE_SELECTED_BORDER_WIDTH if remove_mode else TILE_BORDER_WIDTH)
	remove_border_sb.border_color = TILE_SELECTED_BORDER_COLOR if remove_mode else TILE_BORDER_COLOR

	# wave_label = tylko podpowiedz; w trybie usuwania z lopata przed napisem.
	hint_shovel.visible = remove_mode
	wave_label.position.x = GRID_LEFT + (28 if remove_mode else 0)
	if remove_mode:
		wave_label.text = Lang.t("remove_mode_hint")
	elif fertilizer_mode:
		wave_label.text = Lang.t("fertilizer_mode_hint")
	elif selected_plant_type >= 0:
		wave_label.text = Lang.f("selected_plant", [PlantData.name_of(selected_plant_type)])
	else:
		wave_label.text = ""
	if wave_counter_label != null:
		wave_counter_label.text = Lang.f("wave_endless", [current_wave])

	if endless:
		kills_label.text = Lang.f("kills_only", [kills]) if duel else Lang.f("kills_record", [kills, max(kills, GameState.endless_best)])

func _process(delta: float) -> void:
	if game_over:
		return
	_update_wave_bar(delta)
	if is_guest:
		_update_cooldowns(delta)
		_update_guest_view(delta)
		return
	# Host nie zaczyna, dopoki gosc nie wczyta planszy.
	if team and not NetSession.guest_in_game:
		return

	if endless:
		endless_time += delta
	_update_cooldowns(delta)
	if belt:
		_update_belt(delta)
	_update_wave_spawning(delta)
	_update_plants(delta)
	_update_projectiles(delta)
	_update_homing_projectiles(delta)
	_update_lobs(delta)
	_update_gusts(delta)
	_update_enemies(delta)
	_update_boss_specials(delta)
	_update_boss_bar()
	_update_water_theft(delta)
	_update_mowers(delta)
	_update_water_drops(delta)
	_update_fertilizer_drops(delta)
	_update_health_bars(delta)
	if event_game:
		_update_event(delta)
	if modes != null and not game_over:
		modes.update(delta)
	if tutorial_step >= 0:
		_update_tutorial()
	if game_over:
		return
	if duel:
		_update_duel_view(delta)
	_check_win_condition()
	if team and not game_over:
		_update_snapshot(delta)

# --- Odnawianie roslin w pasku (jak w PvZ): cien zakrywa kafelek i kurczy
# sie ku gorze, az roslina znow bedzie gotowa do posadzenia. ---
func _update_cooldowns(delta: float) -> void:
	for idx in guest_cooldowns.keys():
		guest_cooldowns[idx] -= delta
		if guest_cooldowns[idx] <= 0.0:
			guest_cooldowns.erase(idx)
	var recharge_delta := delta * (modes.recharge_speed() if modes != null else 1.0)
	for idx in plant_cooldowns.keys():
		plant_cooldowns[idx] -= recharge_delta
		if plant_cooldowns[idx] <= 0.0:
			plant_cooldowns.erase(idx)
	for tile in plant_tiles:
		var idx: int = tile["plant_idx"]
		var ratio := 0.0
		if plant_cooldowns.has(idx):
			ratio = clampf(plant_cooldowns[idx] / PLANT_TYPES[idx]["recharge"], 0.0, 1.0)
		tile["cooldown_shade"].size.y = tile_height * ratio

# --- Fale ---
# Fale 1-2 ida jedna po drugiej (nastepna czeka na wyczyszczenie planszy), a od
# 3. fali nastepna rusza WAVE_OVERLAP_TIME s po starcie poprzedniej, nawet jesli
# ta jeszcze trwa (1.2); gdy plansza zostanie wyczyszczona wczesniej, rusza po
# zwyklej przerwie. Boss dopiero po wyczyszczeniu wszystkich fal.
func _update_wave_spawning(delta: float) -> void:
	# Zagadka obronna: fala rusza dopiero po przycisku "Start".
	if modes != null and modes.blocks_waves():
		return
	if wave_in_progress:
		wave_age += delta
	var more_waves: bool = endless or event_rules.has("clean_piles") or current_wave < waves.size()
	if more_waves and _wave_launch_due(delta):
		_launch_wave()

	time_to_next_spawn -= delta
	if time_to_next_spawn <= 0.0 and wave_spawn_queue.size() > 0:
		var spawn_info = wave_spawn_queue.pop_front()
		time_to_next_spawn = _spawn_interval()
		if spawn_info.has("boss"):
			_announce(Lang.f("boss_coming", [BossData.name_of(spawn_info["boss"])]))
			_spawn_boss(spawn_info["boss"], spawn_info["row"], spawn_info.get("hp", 1.0))
		elif spawn_info.has("snail"):
			modes.spawn_snail(spawn_info["row"])
		elif spawn_info.has("pile"):
			# Kupka zniszczona, zanim wrog zdazyl wyjsc - nic nie wychodzi.
			var pile: Dictionary = spawn_info["pile"]
			if junk_piles.get(_cell_key(pile["col"], pile["row"])) == pile:
				_spawn_enemy(spawn_info["type"], pile["row"], _pile_x(pile))
				_animate_pile_release(pile)
			else:
				time_to_next_spawn = 0.0
		else:
			_spawn_enemy(spawn_info["type"], spawn_info["row"])

	if wave_in_progress and wave_spawn_queue.is_empty() and enemies.is_empty():
		wave_in_progress = false
		_finish_wave()
		between_waves_timer = _between_waves_time()
		_update_hud()

	# Wszystkie fale zrobione - jesli poziom ma bossa, wystaw go po chwili.
	if more_waves or wave_in_progress:
		return
	var boss_idx: int = _current_level().get("boss", -1)
	if boss_idx >= 0 and not boss_spawned and enemies.is_empty():
		between_waves_timer -= delta
		if between_waves_timer <= 0.0:
			boss_spawned = true
			_announce(Lang.f("boss_coming", [BossData.name_of(boss_idx)]))
			_spawn_boss(boss_idx, ROWS / 2)

# Czy nadszedl czas na kolejna fale (przerwa po wyczyszczeniu albo nakladanie).
func _wave_launch_due(delta: float) -> bool:
	if not wave_in_progress:
		between_waves_timer -= delta
		return between_waves_timer <= 0.0
	return _overlap_allowed() and wave_age >= WAVE_OVERLAP_TIME and (modes == null or modes.allows_overlap(current_wave))

# Nakladanie fal obowiazuje od 3. fali, poza Boss za bossem i Zagadka; wydarzenia
# z wlasna zasada (np. Majowka) wylaczaja je kluczem "no_wave_overlap".
func _overlap_allowed() -> bool:
	if event_rules.has("boss_rush") or event_rules.has("puzzle") or event_rules.get("no_wave_overlap", false):
		return false
	return current_wave - 1 >= WAVE_OVERLAP_FROM

func _launch_wave() -> void:
	# Tryb nieskonczony i Wielkie sprzatanie dopisuja fale w locie.
	if endless and current_wave >= waves.size():
		waves.append(_generate_endless_wave(current_wave))
	if event_rules.has("clean_piles") and current_wave >= waves.size():
		waves.append(waves.back())
	var idx := current_wave
	# Poprzednia fala, ktora jeszcze trwa, liczy sie tu jako zakonczona.
	if wave_in_progress:
		_finish_wave()
	wave_in_progress = true
	wave_age = 0.0
	var queue: Array = waves[idx].duplicate()
	if not endless and idx >= 2 and not event_rules.has("boss_rush"):
		_add_extra_enemies(queue, EXTRA_ENEMIES_FROM_WAVE_3)
	if team:
		_add_extra_enemies(queue, TEAM_EXTRA_ENEMIES)
	if idx > 0 and _pile_appears_on_wave(idx):
		_spawn_junk_pile()
	if _fertilizer_appears_on_wave(idx):
		_spawn_fertilizer_drop()
	_add_pile_enemies(queue)
	if idx == 0 and queue.size() > MAX_FIRST_WAVE_ENEMIES and not event_rules.has("puzzle"):
		queue.resize(MAX_FIRST_WAVE_ENEMIES)
	if modes != null:
		modes.on_wave_launch(idx, queue)
	if wave_spawn_queue.is_empty():
		time_to_next_spawn = modes.first_spawn_delay() if modes != null else 0.0
	wave_spawn_queue.append_array(queue)
	wave_queue_total = max(1, queue.size())
	current_wave += 1
	_announce(Lang.f("wave_coming", [idx + 1]))
	_update_hud()

# Koniec fali (wyczyszczona plansza albo wejscie nastepnej): nagrody trybow.
func _finish_wave() -> void:
	if help_types.has("boss_water") and current_wave < waves.size():
		water += BOSS_RUSH_WATER
	if modes != null:
		modes.on_wave_end()

# Losowy rzad wroga; w Waskim gardle tylko z dozwolonych rzedow.
func _random_enemy_row() -> int:
	if event_rules.has("narrow_rows"):
		return event_rules["narrow_rows"].pick_random()
	return randi_range(0, ROWS - 1)

# Dopisuje do kolejki kopie typow wrogow z tej samej fali (ratio = ulamek jej
# wielkosci, w losowych rzedach), rozrzucone miedzy oryginalnych wrogow.
func _add_extra_enemies(queue: Array, ratio: float) -> void:
	var originals := queue.duplicate()
	var extra := int(ceil(originals.size() * ratio))
	for i in range(extra):
		var src: Dictionary = originals[i % originals.size()]
		var copy := {"type": src["type"], "row": _random_enemy_row()}
		queue.insert(randi_range(1, queue.size()), copy)

# --- Tryb nieskonczony ---
# Trudnosc = liczba przetrwanych minut.
func _endless_difficulty() -> float:
	return endless_time / 60.0

func _enemy_hp_multiplier() -> float:
	if event_game:
		return event_rules.get("enemy_hp", 1.0)
	return 1.0 + ENDLESS_HP_PER_MINUTE * _endless_difficulty() if endless else 1.0

func _enemy_speed_multiplier() -> float:
	if event_game:
		return event_rules.get("enemy_speed", 1.0)
	if not endless:
		return 1.0
	return min(1.0 + ENDLESS_SPEED_PER_MINUTE * _endless_difficulty(), ENDLESS_MAX_SPEED_MULT)

func _spawn_interval() -> float:
	if not endless:
		return SPAWN_INTERVAL
	return max(ENDLESS_MIN_SPAWN_INTERVAL, SPAWN_INTERVAL - 0.06 * _endless_difficulty())

func _between_waves_time() -> float:
	if event_rules.has("boss_rush"):
		return BOSS_RUSH_BREAK
	if not endless:
		return BETWEEN_WAVES_TIME + (modes.extra_break(current_wave) if modes != null else 0.0)
	return max(ENDLESS_MIN_BETWEEN_WAVES, BETWEEN_WAVES_TIME - 0.25 * _endless_difficulty())

# Fale 1-2 sa male i tylko z Butelek/Puszek; potem fale rosna z numerem fali
# i z czasem gry, dochodza Golemy (od 4. fali) i Gabki (od 6.), a od 5. fali
# co kilka fal na koncu pojawia sie losowy boss (pozniej nawet kilku naraz).
func _generate_endless_wave(n: int) -> Array:
	var size: int
	if n < ENDLESS_FIRST_WAVE_SIZES.size():
		size = ENDLESS_FIRST_WAVE_SIZES[n]
	else:
		var growth := (n - ENDLESS_FIRST_WAVE_SIZES.size()) * ENDLESS_SIZE_PER_WAVE
		size = ENDLESS_BASE_WAVE_SIZE + int(growth + ENDLESS_SIZE_PER_MINUTE * _endless_difficulty())

	var pool := [0, 0, 1, 1]
	if n >= 3:
		for i in range(min(n - 2, 4)):
			pool.append(2)
	if n >= 5:
		for i in range(min(n - 4, 3)):
			pool.append(3)

	var wave := []
	for i in range(size):
		wave.append({"type": pool[randi() % pool.size()], "row": randi_range(0, ROWS - 1)})

	if n >= ENDLESS_FIRST_BOSS_WAVE and (n - ENDLESS_FIRST_BOSS_WAVE) % ENDLESS_BOSS_EVERY == 0:
		var boss_count := 1 + (n - ENDLESS_FIRST_BOSS_WAVE) / ENDLESS_EXTRA_BOSS_EVERY
		for i in range(boss_count):
			wave.append({"boss": randi() % BOSS_TYPES.size(), "row": randi_range(0, ROWS - 1)})
	return wave

# --- Kupki smieci ---
func _pile_appears_on_wave(wave_idx: int) -> bool:
	if event_rules.has("clean_piles"):
		return false
	if endless:
		return wave_idx >= ENDLESS_FIRST_PILE_WAVE and (wave_idx - ENDLESS_FIRST_PILE_WAVE) % ENDLESS_PILE_EVERY == 0
	return _current_level().get("junk_pile_waves", []).has(wave_idx)

func _pile_x(pile: Dictionary) -> float:
	return float(GRID_LEFT + pile["col"] * CELL + 8)

# Nowa kupka na losowym wolnym polu w prawej czesci planszy (bez rosliny,
# bez innej kupki, nie na polu zablokowanym). Brak miejsca = brak kupki.
func _spawn_junk_pile() -> void:
	var free := []
	for c in range(JUNK_PILE_MIN_COL, SAFE_COL):
		for r in event_rules.get("narrow_rows", range(ROWS)):
			var key := _cell_key(c, r)
			if grid_occupancy[c][r] == null and not blocked_cells.has(key) and not junk_piles.has(key):
				free.append(Vector2i(c, r))
	if free.is_empty():
		return
	var cell: Vector2i = free[randi() % free.size()]
	_create_pile(cell.x, cell.y)
	_announce(Lang.t("pile_appeared"))

# Kupka na wskazanym polu (bez sprawdzania, czy jest wolne): wspolne dla losowych kupek
# i kupek zostawianych przez pokonanych wrogow (Kupka za kupka).
func _create_pile(col: int, row: int, hp: int = JUNK_PILE_HP) -> Dictionary:
	var node := _make_sprite(JUNK_PILE_TEXTURE, CELL - 16)
	node.position = Vector2(GRID_LEFT + col * CELL + 8, GRID_TOP + row * CELL + 8)
	node.scale = Vector2(0.2, 0.2)
	add_child(node)
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(1, 1), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var bar := _add_health_bar(node, CELL - 16)
	var pile := {
		"node": node, "hp": hp, "max_hp": hp,
		"col": col, "row": row, "bar": bar, "hurt_timer": HEALTH_BAR_HIDE_DELAY + 1.0,
	}
	junk_piles[_cell_key(col, row)] = pile
	return pile

# Kazda kupka wypuszcza na fale jednego slabego wroga (Butelke albo Puszke),
# wstawionego w losowe miejsce kolejki.
func _add_pile_enemies(queue: Array) -> void:
	# Dzien Ziemi: kupki wypuszczaja szkodniki same, na koniec fali (SeasonalModes).
	if event_rules.has("earth_day"):
		return
	for pile in junk_piles.values():
		if pile.has("cage") or pile.has("residue"):
			continue
		var entry := {"type": randi() % 2, "row": pile["row"], "pile": pile}
		queue.insert(randi_range(0, queue.size()), entry)

func _animate_pile_release(pile: Dictionary) -> void:
	var node: Control = pile["node"]
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(1.15, 0.85), 0.1)
	tw.tween_property(node, "scale", Vector2(1, 1), 0.15)

func _damage_pile(pile: Dictionary, dmg: float) -> void:
	pile["hp"] -= dmg
	_flash_health_bar(pile)
	if pile["hp"] <= 0:
		_remove_pile(pile)

# Kupka znika (kurczy sie i zanika) - od razu przestaje istniec w grze.
func _remove_pile(pile: Dictionary) -> void:
	var key := _cell_key(pile["col"], pile["row"])
	if junk_piles.get(key) != pile:
		return
	junk_piles.erase(key)
	if not pile.has("cage"):
		GameState.record_bingo("pile")
	if modes != null:
		modes.on_pile_destroyed(pile)
	var node: Control = pile["node"]
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(0.1, 0.1), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(node, "modulate:a", 0.0, 0.4)
	tw.tween_callback(node.queue_free)

# Pnacza: wyrastaja na kupce, oplataja ja (kupka znika), po czym same znikaja.
func _vines_destroy_pile(pile: Dictionary, vines_texture: String) -> void:
	var vines := _make_sprite(vines_texture, CELL - 16)
	vines.position = pile["node"].position
	vines.scale = Vector2(0.3, 0.3)
	add_child(vines)
	_remove_pile(pile)
	var tw := vines.create_tween()
	tw.tween_property(vines, "scale", Vector2(1.1, 1.1), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.3)
	tw.tween_property(vines, "modulate:a", 0.0, 0.3)
	tw.tween_callback(vines.queue_free)

func _pile_in_row_between(row: int, from_x: float, to_x: float) -> Variant:
	for pile in junk_piles.values():
		if pile["row"] == row and _pile_x(pile) >= from_x and _pile_x(pile) <= to_x:
			return pile
	return null

func _spawn_enemy(type_idx: int, row: int, start_x: float = -1.0) -> void:
	var et = ENEMY_TYPES[type_idx]
	var node := _make_sprite(et["texture"], CELL - 16)
	var x := start_x if start_x >= 0.0 else float(GRID_LEFT + COLS * CELL)
	node.position = Vector2(x, GRID_TOP + row * CELL + 8)
	add_child(node)
	var bar := _add_health_bar(node, CELL - 16)
	var hp := int(et["hp"] * _enemy_hp_multiplier())
	enemies.append({
		"id": _new_entity_id(),
		"node": node, "hp": hp, "max_hp": hp, "row": row, "x": x, "type_idx": type_idx,
		"speed": et["speed"] * _enemy_speed_multiplier(), "bite_dmg": et["bite_dmg"], "bite_interval": et["bite_interval"],
		"bite_timer": 0.0, "bar": bar, "hurt_timer": HEALTH_BAR_HIDE_DELAY + 1.0,
		"slow_timer": 0.0, "slow_factor": 1.0, "burn_timer": 0.0, "burn_dps": 0.0, "flames": null, "is_boss": false,
		"water_thief": et.get("water_thief", false), "steal_target": null,
		# Chodzenie/jedzenie (runda C): base_y do animacji podskakiwania,
		# faza losowa zeby wrogowie nie kolysali sie w idealnym takcie.
		"base_y": node.position.y, "phase": randf_range(0.0, TAU), "anim_t": 0.0,
	})
	if modes != null:
		modes.on_enemy_spawned(enemies.back())

func _spawn_boss(boss_idx: int, row: int, hp_multiplier := 1.0) -> void:
	var bt = BOSS_TYPES[boss_idx]
	var hp := int(bt["hp"] * _current_level().get("boss_hp_multiplier", 1.0) * _enemy_hp_multiplier() * hp_multiplier)
	var node := _make_sprite(bt["texture"], CELL - 4)
	var x := float(GRID_LEFT + COLS * CELL)
	node.position = Vector2(x, GRID_TOP + row * CELL + 2)
	add_child(node)
	var bar := _add_health_bar(node, CELL - 4)
	enemies.append({
		"id": _new_entity_id(),
		"node": node, "hp": hp, "max_hp": hp, "row": row, "x": x, "type_idx": -1,
		"speed": bt["speed"] * _enemy_speed_multiplier(), "bite_dmg": bt["bite_dmg"], "bite_interval": bt["bite_interval"],
		"bite_timer": 0.0, "bar": bar, "hurt_timer": HEALTH_BAR_HIDE_DELAY + 1.0,
		"slow_timer": 0.0, "slow_factor": 1.0, "burn_timer": 0.0, "burn_dps": 0.0, "flames": null,
		"is_boss": true, "boss_type_idx": boss_idx,
		"special_timer": bt["special_interval"], "telegraphing": false,
		"base_y": node.position.y, "phase": randf_range(0.0, TAU), "anim_t": 0.0,
	})
	if modes != null:
		modes.on_enemy_spawned(enemies.back())
	_show_boss_bar(BossData.name_of(boss_idx))

# --- Rosliny: strzelanie, generowanie wody i akcje jednorazowe ---
func _update_plants(delta: float) -> void:
	var dead := []
	for plant in plants:
		if plant["boost_timer"] > 0.0:
			plant["boost_timer"] -= delta
			if plant["boost_timer"] <= 0.0:
				plant["boosted"] = false
				plant["boost_ring"].visible = false
		if plant["disable_timer"] > 0.0:
			plant["disable_timer"] -= delta
		plant["age"] += delta
		if plant["poison_timer"] > 0.0:
			plant["poison_timer"] -= delta
			if plant["poison_timer"] <= 0.0:
				plant["hp"] -= plant["poison_dmg"]
				_flash_health_bar(plant)

		var pt = PLANT_TYPES[plant["type_idx"]]
		var boost := _plant_boost(plant)
		# Tempo strzelania zalezne od trybu (Cien drzew); nie wplywa na obrazenia.
		var tempo: float = modes.attack_speed(plant) if modes != null else 1.0
		var power: float = plant["power"]

		match pt["role"]:
			"shooter", "slow_shot", "poison", "splash":
				if plant["disable_timer"] <= 0.0:
					plant["atk_timer"] -= delta * boost * tempo
					if plant["atk_timer"] <= 0.0:
						var target := _find_enemy_in_row(plant["row"], plant["base_pos"].x)
						var snail_back := _snail_behind_plant(plant)
						if not target.is_empty() or _pile_in_row_between(plant["row"], plant["base_pos"].x, INF) != null or not snail_back.is_empty():
							plant["atk_timer"] = pt["interval"]
							var row: int = plant["row"]
							var muzzle_x: float = plant["base_pos"].x + CELL
							var dmg: float = pt["dmg"] * boost * power
							var pierce: bool = pt.get("pierce", false)
							var src: int = plant["type_idx"]
							# Slimak za roslina: dwa pociski (w prawo i w lewo), kazdy z polowa sily.
							var back: bool = not snail_back.is_empty()
							var shot_dmg: float = dmg * (SNAIL_SPLIT if back else 1.0)
							# Moc pocisku (trucizna Konwalii) tez dzieli sie na pol, zeby razem bylo jak zwykle.
							var shot_power: float = power * (SNAIL_SPLIT if back else 1.0)
							var back_x: float = plant["base_pos"].x - 18.0
							# Olbrzym strzela w obu swoich rzedach naraz.
							var giant_row: int = row + 1 if plant.get("giant", false) else -1
							_animate_shooter_shot(plant, func():
								_spawn_projectile(row, muzzle_x, shot_dmg, pierce, 0.4, INF, Color(1, 1, 1), src, shot_power)
								if back:
									_spawn_projectile(row, back_x, shot_dmg, pierce, 0.4, INF, Color(1, 1, 1), src, shot_power, -1.0)
								if giant_row >= 0:
									_spawn_projectile(giant_row, muzzle_x, dmg, pierce, 0.4, INF, Color(1, 1, 1), src, power))
			"volley":
				# Aronia: krotki zasieg (range_cells pol przed nia), salwa kilku
				# pociskow naraz - od gory do dolu pola.
				if plant["disable_timer"] <= 0.0:
					plant["atk_timer"] -= delta * boost * tempo
					if plant["atk_timer"] <= 0.0:
						var from_x: float = plant["base_pos"].x
						var max_x: float = from_x + CELL * (pt["range_cells"] + 1)
						var vsnail := _snail_behind_plant(plant, pt["range_cells"])
						if not _find_enemy_in_row_between(plant["row"], from_x, max_x).is_empty() or _pile_in_row_between(plant["row"], from_x, max_x) != null or not vsnail.is_empty():
							plant["atk_timer"] = pt["interval"]
							var vrow: int = plant["row"]
							var vdmg: float = pt["dmg"] * boost * power
							var count: int = pt["volley_count"]
							var vsrc: int = plant["type_idx"]
							var vgiant_row: int = vrow + 1 if plant.get("giant", false) else -1
							# Slimak za Aronia: salwa w obie strony, w kazda z polowa sily.
							var vback: bool = not vsnail.is_empty()
							var vshot: float = vdmg * (SNAIL_SPLIT if vback else 1.0)
							var min_x: float = from_x - CELL * pt["range_cells"]
							_animate_shooter_shot(plant, func():
								_spawn_volley(vrow, from_x + CELL, vshot, count, max_x, vsrc)
								if vback:
									_spawn_volley(vrow, from_x - 18.0, vshot, count, max_x, vsrc, -1.0, min_x)
								if vgiant_row >= 0:
									_spawn_volley(vgiant_row, from_x + CELL, vdmg, count, max_x, vsrc))
			"aimed":
				# Roza: celuje w szkodnika najblizszego domu, w dowolnym rzedzie.
				if plant["disable_timer"] <= 0.0:
					plant["atk_timer"] -= delta * boost * tempo
					if plant["atk_timer"] <= 0.0:
						var aim_target := _find_enemy_closest_to_house()
						# Brak szkodnikow na planszy: celuje w kupke smieci najblizsza domu.
						if aim_target.is_empty():
							aim_target = _find_pile_closest_to_house()
						if not aim_target.is_empty():
							plant["atk_timer"] = pt["interval"]
							var origin: Vector2 = plant["base_pos"] + Vector2(CELL - 16, (CELL - 16) * 0.3)
							var admg: float = pt["dmg"] * boost * power
							var asrc: int = plant["type_idx"]
							_animate_shooter_shot(plant, func(): _spawn_homing_projectile(origin, aim_target, admg, asrc))
			"melee":
				# Bitny Brokul bije sam (1.4): gdy przednia krawedz szkodnika jest
				# najwyzej o 1 pole za srodkiem Brokula (takze zanim ten go ugryzie),
				# co counter_interval s. Nawoz i ulepszenia zwiekszaja obrazenia.
				if plant["disable_timer"] <= 0.0:
					plant["atk_timer"] = max(plant["atk_timer"] - delta, -1.0)
					if plant["atk_timer"] <= 0.0:
						var foe := _find_melee_target(plant)
						if not foe.is_empty():
							plant["atk_timer"] = pt.get("counter_interval", 1.0)
							foe["hp"] -= pt["counter_dmg"] * boost * power * _damage_mult(plant["type_idx"], foe)
							_flash_health_bar(foe)
							_animate_melee_punch(plant, _enemy_center(foe))
			"generator":
				var water_speed: float = modes.water_speed(plant) if modes != null else 1.0
				# Krokus: przez boost_time s po posadzeniu daje krople 2x czesciej.
				var early_boost: float = 2.0 if pt.has("boost_time") and plant["age"] < pt["boost_time"] else 1.0
				# Zasypane sniegiem / trafione sniezka pole: roslina nie dziala.
				if plant["disable_timer"] <= 0.0:
					plant["gen_timer"] -= delta * boost * power * water_speed * early_boost
				if plant["gen_timer"] <= 0.0:
					plant["gen_timer"] = pt["water_interval"] * _cactus_water_multiplier()
					var drops: int = pt.get("water_drops", 1) * (2 if plant.get("giant", false) else 1)
					for i in range(drops):
						_spawn_water_drop(plant["node"].position, pt["water_value"])
						if modes != null:
							modes.on_cactus_drop(water_drops.back())
			"healer":
				# Serduszka: co period s leczy rosliny w polach 3x3 wokol siebie.
				if plant["disable_timer"] <= 0.0:
					plant["gen_timer"] -= delta * boost * tempo
				if plant["gen_timer"] <= 0.0:
					plant["gen_timer"] = pt["period"]
					_heal_around(plant, pt["heal"] * power * boost)
			"spell":
				# Kwiat Paproci: co period s losowy czar.
				if plant["disable_timer"] <= 0.0:
					plant["gen_timer"] -= delta * boost * tempo
				if plant["gen_timer"] <= 0.0:
					plant["gen_timer"] = pt["period"]
					_cast_spell(plant, pt, power * boost)
			"tri_shot":
				# Gwiazda Betlejemska: naraz w swoim rzedzie i w rzedach nad i pod nia.
				if plant["disable_timer"] <= 0.0:
					plant["atk_timer"] -= delta * boost * tempo
					var tsnail := _snail_behind_plant(plant)
					if plant["atk_timer"] <= 0.0 and (_tri_shot_has_target(plant) or not tsnail.is_empty()):
						plant["atk_timer"] = pt["interval"]
						var trow: int = plant["row"]
						var tdmg: float = pt["dmg"] * boost * power
						var tsrc: int = plant["type_idx"]
						var tx: float = plant["base_pos"].x + CELL
						# Slimak za nia: pocisk w jej rzedzie dzieli sie na dwa (w prawo i w lewo).
						var tback: bool = not tsnail.is_empty()
						var tbx: float = plant["base_pos"].x - 18.0
						_animate_shooter_shot(plant, func():
							for r in range(max(0, trow - 1), min(ROWS - 1, trow + 1) + 1):
								var split: bool = tback and r == trow
								_spawn_projectile(r, tx, tdmg * (SNAIL_SPLIT if split else 1.0), false, 0.4, INF, Color(1, 1, 1), tsrc, power)
								if split:
									_spawn_projectile(r, tbx, tdmg * SNAIL_SPLIT, false, 0.4, INF, Color(1, 1, 1), tsrc, power, -1.0))
			"lob":
				# Kasztanowiec: lukiem w pierwszego smiecia w rzedzie.
				if plant["disable_timer"] <= 0.0:
					plant["atk_timer"] -= delta * boost * tempo
					if plant["atk_timer"] <= 0.0:
						var lob_target := _find_enemy_in_row(plant["row"], plant["base_pos"].x)
						var lsnail := _snail_behind_plant(plant)
						if not lob_target.is_empty() or not lsnail.is_empty():
							plant["atk_timer"] = pt["interval"]
							var ldmg: float = pt["dmg"] * boost * power
							var lsrc: int = plant["type_idx"]
							var lrow: int = plant["row"]
							var lfrom: Vector2 = plant["base_pos"] + Vector2(CELL - 16, 8)
							# Slimak za nim: kasztan w kazda strone, kazdy z polowa sily.
							# Strzela w obie strony nawet przy pustym polu przed nim (jak inne rosliny).
							var lsplit: float = SNAIL_SPLIT if not lsnail.is_empty() else 1.0
							var land_x: float = max(lob_target["x"] - LOB_LEAD, plant["base_pos"].x + CELL * 0.6) if not lob_target.is_empty() \
									else min(plant["base_pos"].x + CELL * LOB_EMPTY_CELLS, SAFE_X - CELL * 0.5)
							var back_land: float = lsnail["x"] - CELL * 0.4 if not lsnail.is_empty() else 0.0
							var has_front: bool = true
							var has_back: bool = not lsnail.is_empty()
							_animate_shooter_shot(plant, func():
								if has_front:
									_spawn_lob(lfrom, lrow, land_x, ldmg * lsplit, lsrc)
								if has_back:
									_spawn_lob(lfrom, lrow, back_land, ldmg * lsplit, lsrc))
			"thorns":
				# Jezyna: smieci stojace na jej polu traca zycie (nie blokuje ich, nie da sie jej zjesc).
				if plant["disable_timer"] <= 0.0:
					var thorn_dmg: float = pt["thorns_dps"] * boost * power * delta
					for e in enemies:
						if e["row"] == plant["row"] and not _is_untouchable(e) and _enemy_col(e) == plant["col"]:
							e["hp"] -= thorn_dmg * _damage_mult(plant["type_idx"], e)
							_flash_health_bar(e)
			"gust":
				# Jednorazowa: wyzwala sie, gdy jakikolwiek szkodnik jest juz
				# CALY widoczny w jej rzedzie (a nie tylko czubkiem nosa przy
				# prawej krawedzi planszy) - nie trzeba czekac, az ja dotknie.
				if not plant["used"]:
					if not _find_fully_entered_enemy_in_row(plant["row"]).is_empty():
						plant["used"] = true
						_trigger_gust(plant, pt)
			_:
				pass

		if plant["hp"] <= 0:
			dead.append(plant)

	for plant in dead:
		_plant_beaten(plant)

# --- Rosliny sezonowe (plan 5.2) ---
# Kolumna, w ktorej stoi srodek szkodnika.
func _enemy_col(e: Dictionary) -> int:
	return clampi(int((e["x"] + (CELL - 16) / 2.0 - GRID_LEFT) / CELL), 0, COLS - 1)

# Napis unoszacy sie nad plansza (leczenie, czary, nagrody).
func _float_text(pos: Vector2, text: String, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", 5)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	var tw := label.create_tween()
	tw.tween_property(label, "position:y", pos.y - 44.0, 0.9)
	tw.parallel().tween_property(label, "modulate:a", 0.0, 0.9)
	tw.tween_callback(label.queue_free)

# Serduszka: leczy rosliny w polach 3x3 wokol (bez rosliny-sciany Jezyny).
func _heal_around(plant: Dictionary, amount: float) -> void:
	for other in plants:
		if abs(other["col"] - plant["col"]) > 1 or abs(other["row"] - plant["row"]) > 1:
			continue
		if other["max_hp"] >= 9000.0 or other["hp"] >= other["max_hp"]:
			continue
		other["hp"] = min(other["max_hp"], other["hp"] + amount)
		_flash_health_bar(other)
		_float_text(other["node"].position + Vector2(CELL / 2.0 - 20, -6), "+", Color(0.4, 1.0, 0.5))

# Kwiat Paproci: losowy czar - krople, mroz w swoim rzedzie albo odnowienie roslin w pasku.
func _cast_spell(plant: Dictionary, pt: Dictionary, strength: float) -> void:
	var origin: Vector2 = plant["node"].position + Vector2(CELL / 2.0 - 16, -10)
	match randi() % 3:
		0:
			var amount := int(round(pt["spell_water"] * strength))
			water += amount
			_float_text(origin, "+%d" % amount, Color(0.5, 0.8, 1.0))
			message_label.text = Lang.f("spell_water", [amount])
		1:
			for e in enemies:
				if e["row"] == plant["row"] and not _is_untouchable(e) and not e["is_boss"]:
					e["slow_timer"] = max(e["slow_timer"], pt["spell_freeze"] * strength)
					e["slow_factor"] = 0.0
					e["node"].modulate = FROZEN_COLOR
			_float_text(origin, "*", Color(0.7, 0.9, 1.0))
			message_label.text = Lang.t("spell_freeze")
		_:
			plant_cooldowns.clear()
			_float_text(origin, "!", Color(1.0, 0.9, 0.3))
			message_label.text = Lang.t("spell_recharge")
	_update_hud()

# Gwiazda Betlejemska strzela, gdy cokolwiek (szkodnik, kupka) jest w jej rzedzie albo obok.
func _tri_shot_has_target(plant: Dictionary) -> bool:
	for r in range(max(0, plant["row"] - 1), min(ROWS - 1, plant["row"] + 1) + 1):
		if not _find_enemy_in_row(r, plant["base_pos"].x).is_empty() or _pile_in_row_between(r, plant["base_pos"].x, INF) != null:
			return true
	return false

# Kasztan lecacy lukiem: laduje w polu celu i rani szkodniki w tym polu i w polu za nim.
func _spawn_lob(from: Vector2, row: int, land_x: float, dmg: float, src: int) -> void:
	var node := _make_projectile_node(_projectile_color(src), 24, _projectile_shape(src))
	node.position = from
	add_child(node)
	var to := Vector2(land_x + 8.0, GRID_TOP + row * CELL + CELL * 0.45)
	lobs.append({"node": node, "from": from, "to": to, "t": 0.0, "row": row, "dmg": dmg, "src": src, "land_x": land_x})

func _update_lobs(delta: float) -> void:
	for lob in lobs.duplicate():
		lob["t"] += delta
		var k: float = min(lob["t"] / LOB_TIME, 1.0)
		var pos: Vector2 = lob["from"].lerp(lob["to"], k) - Vector2(0, sin(PI * k) * LOB_ARC)
		lob["node"].position = pos
		lob["node"].rotation += delta * 9.0
		if k >= 1.0:
			_lob_impact(lob)
			lob["node"].queue_free()
			lobs.erase(lob)

func _lob_impact(lob: Dictionary) -> void:
	var from_x: float = lob["land_x"] - CELL * 0.5
	var to_x: float = lob["land_x"] + CELL * 1.5
	for e in enemies:
		if e["row"] == lob["row"] and e["x"] >= from_x and e["x"] <= to_x and not _is_untouchable(e):
			e["hp"] -= lob["dmg"] * _damage_mult(lob["src"], e)
			_flash_health_bar(e)
	for pile in junk_piles.values().duplicate():
		if pile["row"] == lob["row"] and _pile_x(pile) >= from_x and _pile_x(pile) <= to_x:
			_damage_pile(pile, lob["dmg"])
	_burst_effect(Vector2(lob["land_x"] + CELL * 0.5, GRID_TOP + lob["row"] * CELL + CELL * 0.5), CELL * 0.9, Color(0.6, 0.4, 0.2, 0.7))

# Krotki rozblysk (kolo, ktore rosnie i znika) - ladowanie kasztana, rozprysk, dynia.
func _burst_effect(center: Vector2, radius: float, color: Color) -> void:
	var fx := Polygon2D.new()
	fx.polygon = _circle_points(16)
	fx.color = color
	fx.position = center
	fx.scale = Vector2(radius * 0.4, radius * 0.4)
	add_child(fx)
	var tw := fx.create_tween()
	tw.tween_property(fx, "scale", Vector2(radius, radius), 0.18)
	tw.parallel().tween_property(fx, "modulate:a", 0.0, 0.3)
	tw.tween_callback(fx.queue_free)

# Dodatkowe skutki trafienia pociskiem zaleznie od rosliny, ktora go wystrzelila.
func _projectile_hit_effects(proj: Dictionary, e: Dictionary) -> void:
	var src: int = proj["src"]
	if src < 0 or src >= PLANT_TYPES.size():
		return
	var pt: Dictionary = PLANT_TYPES[src]
	match pt["role"]:
		"slow_shot":
			# Przebisnieg: zwalnia, ale nie nadpisuje mocniejszego zamrozenia.
			var factor: float = pt["slow_factor"]
			if e["slow_timer"] <= 0.0 or e["slow_factor"] >= factor:
				e["slow_timer"] = max(e["slow_timer"], pt["slow_time"])
				e["slow_factor"] = factor
				if not e.get("telegraphing", false):
					e["node"].modulate = _enemy_base_modulate(e)
		"poison":
			# Konwalia: trucizna bez kumulacji (nowa dopiero po wygasnieciu starej).
			if e.get("poison_timer", 0.0) <= 0.0:
				e["poison_timer"] = pt["poison_time"]
				e["poison_dps"] = pt["poison_dps"] * proj["power"] * _damage_mult(src, e)
				if not e.get("telegraphing", false):
					e["node"].modulate = _enemy_base_modulate(e)
		"splash":
			# Chryzantema: rozprysk na szkodnika tuz za celem (pole dalej od domu).
			var splash_dmg: float = proj["dmg"] * pt["splash"]
			for other in enemies:
				if other != e and other["row"] == e["row"] and not _is_untouchable(other) \
						and other["x"] > e["x"] and other["x"] <= e["x"] + CELL:
					other["hp"] -= splash_dmg * _damage_mult(src, other)
					_flash_health_bar(other)
			_burst_effect(_enemy_center(e) + Vector2(CELL * 0.4, 0), CELL * 0.6, Color(1.0, 0.7, 0.25, 0.6))

# Trucizna Konwalii: HP/s przez poison_time (czeka, gdy szkodnik jest nietykalny).
func _update_poison(e: Dictionary, delta: float) -> void:
	var left: float = e.get("poison_timer", 0.0)
	if left <= 0.0 or _is_untouchable(e):
		return
	e["poison_timer"] = left - delta
	e["hp"] -= e["poison_dps"] * min(delta, left)
	_flash_health_bar(e)
	if e["poison_timer"] <= 0.0 and not e.get("telegraphing", false):
		e["node"].modulate = _enemy_base_modulate(e)

# Lawenda: szkodnik w polach 3x3 wokol niej idzie wolniej (kilka Lawend sie nie kumuluje).
func _aura_slow_mult(e: Dictionary) -> float:
	var mult := 1.0
	var col := _enemy_col(e)
	for plant in plants:
		var pt: Dictionary = PLANT_TYPES[plant["type_idx"]]
		if pt["role"] != "aura_slow" or plant["disable_timer"] > 0.0:
			continue
		if abs(plant["col"] - col) <= 1 and abs(plant["row"] - e["row"]) <= 1:
			mult = min(mult, clampf(1.0 - (1.0 - pt["aura_factor"]) * plant["power"], 0.2, 1.0))
	return mult

# Dyniowa Latarnia: szkodniki w polach 3x3 wokol zawracaja i uciekaja w prawo przez scare_time s.
func _trigger_scare(plant: Dictionary, pt: Dictionary) -> void:
	var duration: float = pt["scare_time"] * _plant_boost(plant) * plant["power"]
	for e in enemies:
		if e["is_boss"] or _is_untouchable(e) or e.has("away") or e.has("carrying"):
			continue
		if abs(e["row"] - plant["row"]) <= 1 and abs(_enemy_col(e) - plant["col"]) <= 1:
			e["scared"] = duration
			if e["node"] is TextureRect:
				e["node"].flip_h = true
	_burst_effect(plant["node"].position + Vector2(CELL * 0.4, CELL * 0.4), CELL * 1.6, Color(1.0, 0.65, 0.15, 0.6))
	GameState.record_bingo("one_shot")
	_remove_plant(plant)

# Przestraszony szkodnik ucieka w prawo (do konca planszy), niczego nie gryzie.
func _move_scared(e: Dictionary, delta: float) -> void:
	e["scared"] -= delta
	e["x"] = min(e["x"] + e["speed"] * 1.4 * delta, float(GRID_LEFT + COLS * CELL) - 4.0)
	e["node"].position.x = e["x"]
	e["bite_timer"] = 0.0
	e["anim_t"] += delta
	e["node"].position.y = e["base_y"] + sin(e["anim_t"] * 14.0 + e["phase"]) * 3.0
	if e["scared"] <= 0.0:
		e.erase("scared")
		e["node"].position.y = e["base_y"]
		if e["node"] is TextureRect and not e.has("carrying"):
			e["node"].flip_h = false

# Widoczne wyrzucenie pocisku (Kukurydza, Pokrzywa, Aronia, Roza): nabiera
# (odchylenie w lewo + skala 0.9 w poziomie), wyrzut (do przodu + skala 1.1,
# w tej chwili wywolywane jest "fire", ktore tworzy pocisk(i) z bazowej
# pozycji rosliny - przesuniecie jest tylko wizualne), powrot do pozycji bazowej.
func _animate_shooter_shot(plant: Dictionary, fire: Callable) -> void:
	var node = plant["node"]
	var base_pos: Vector2 = plant["base_pos"]
	var running_tween = plant.get("anim_tween")
	if running_tween != null and is_instance_valid(running_tween):
		running_tween.kill()
	node.position = base_pos
	node.scale = Vector2(1, 1)

	var tw: Tween = node.create_tween()
	plant["anim_tween"] = tw
	tw.tween_property(node, "position", base_pos + Vector2(-6, 0), 0.08)
	tw.parallel().tween_property(node, "scale:x", 0.9, 0.08)
	tw.tween_callback(fire)
	tw.tween_property(node, "position", base_pos + Vector2(8, 0), 0.08)
	tw.parallel().tween_property(node, "scale:x", 1.1, 0.08)
	tw.tween_property(node, "position", base_pos, 0.1)
	tw.parallel().tween_property(node, "scale:x", 1.0, 0.1)

# Szkodnik nietykalny dla roslin (1.1): jego lewa krawedz jest jeszcze w 10.
# kolumnie (zwirowej sciezce) albo wlasnie niesie lup poza plansze i czeka na
# powrot ("away"). Kazdy efekt rosliny (pocisk, wybuch, wichura, ogien, atak
# Brokula, celowanie Rozy) musi go pomijac.
func _is_untouchable(e: Dictionary) -> bool:
	return e["x"] >= SAFE_X or e.has("away")

# from_x: slimaki (Atak z dwoch stron) na lewo od from_x sa ZA roslina - pocisk lecacy
# w prawo ich nie trafi, wiec sie nie licza (strzela do nich _snail_behind_plant).
func _find_enemy_in_row(row: int, from_x := -INF) -> Dictionary:
	for e in enemies:
		if e["row"] == row and not _is_untouchable(e):
			if e.get("snail", false) and e["x"] < from_x:
				continue
			return e
	return {}

# Atak z dwoch stron: slimak w rzedzie rosliny, za nia (na lewo), w zasiegu range_cells
# pol. Roslina strzelajaca strzela wtedy w obie strony naraz, w kazda z polowa sily
# (SNAIL_SPLIT), wiec razem zadaje tyle samo co zwykle (notatki 2026-12-20).
const SNAIL_BACK_RANGE := 3
const SNAIL_SPLIT := 0.5
func _snail_behind_plant(plant: Dictionary, range_cells := SNAIL_BACK_RANGE) -> Dictionary:
	if modes == null:
		return {}
	return modes.snail_behind(plant["row"], plant["base_pos"].x, range_cells)

func _find_enemy_in_row_between(row: int, from_x: float, to_x: float) -> Dictionary:
	for e in enemies:
		if e["row"] == row and e["x"] >= from_x - CELL / 2.0 and e["x"] <= to_x and not _is_untouchable(e):
			return e
	return {}

# Cel ciosu Brokula: najblizszy szkodnik w jego rzedzie, ktorego lewa krawedz jest
# nie dalej niz 1 pole za srodkiem Brokula (i jeszcze nie za nim).
func _find_melee_target(plant: Dictionary) -> Dictionary:
	var reach: float = plant["base_pos"].x + (CELL - 16) / 2.0 + CELL
	var behind: float = plant["base_pos"].x - CELL
	var best := {}
	for e in enemies:
		if e["row"] != plant["row"] or _is_untouchable(e):
			continue
		if e["x"] <= reach and e["x"] > behind and (best.is_empty() or e["x"] < best["x"]):
			best = e
	return best

# Jak _find_enemy_in_row, ale liczy sie tylko szkodnik, ktory juz w calosci
# wszedl na plansze (jego tylna/prawa krawedz jest juz w obrebie siatki) -
# enemies spawnuja sie tuz ZA prawa krawedzia planszy, wiec "istnieje w
# enemies[]" nie znaczy jeszcze "widac go na planszy".
func _find_fully_entered_enemy_in_row(row: int) -> Dictionary:
	var board_right := float(GRID_LEFT + COLS * CELL)
	for e in enemies:
		if e["row"] == row and e["x"] + e["node"].size.x <= board_right and not _is_untouchable(e):
			return e
	return {}

# Roza: szkodnik (juz caly na planszy) najblizej domu, w dowolnym rzedzie.
func _find_enemy_closest_to_house() -> Dictionary:
	var board_right := float(GRID_LEFT + COLS * CELL)
	var best := {}
	for e in enemies:
		if e["x"] + e["node"].size.x > board_right or _is_untouchable(e):
			continue
		if best.is_empty() or e["x"] < best["x"]:
			best = e
	return best

# y_frac: wysokosc pocisku w polu (0 = gora, 1 = dol) - czysto wizualne,
# trafienia licza sie po x/rzedzie. max_x: pocisk znika po tej odleglosci
# (Aronia strzela tylko na kilka pol).
# src: rodzaj rosliny, ktora strzelila (Sortowanie smieci liczy po nim obrazenia,
# a z niego bierze sie tez kolor pocisku - "projectile_color" w PlantData).
# tint != bialy nadpisuje kolor rosliny.
# direction -1: pocisk leci w lewo (lustrzany) i znika na min_x albo lewej krawedzi planszy.
func _spawn_projectile(row: int, x: float, dmg: float, pierce: bool = false, y_frac: float = 0.4, max_x: float = INF, tint: Color = Color(1, 1, 1), src := -1, power := 1.0, direction := 1.0, min_x := -INF) -> void:
	var color := tint if tint != Color(1, 1, 1) else _projectile_color(src)
	var node := _make_projectile_node(color, 18, _projectile_shape(src))
	if direction < 0.0:
		node.rotation = PI
	node.position = Vector2(x, GRID_TOP + row * CELL + y_frac * (CELL - 16))
	node.scale = Vector2(0.4, 0.4)
	add_child(node)
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(1, 1), 0.1)
	projectiles.append({"id": _new_entity_id(), "node": node, "row": row, "x": x, "dmg": dmg, "pierce": pierce, "hit_enemies": [], "max_x": max_x, "src": src, "power": power, "dir": direction, "min_x": min_x})

# Kolor pocisku rosliny src (bialy = zielony kolec Pokrzywy jak dawniej).
func _projectile_color(src: int) -> Color:
	if src >= 0 and src < PLANT_TYPES.size():
		return PLANT_TYPES[src].get("projectile_color", Color(1, 1, 1))
	return Color(1, 1, 1)

# Ksztalt pocisku rosliny src: "round" (Chryzantema) albo "" (pocisk Pokrzywy).
func _projectile_shape(src: int) -> String:
	if src >= 0 and src < PLANT_TYPES.size():
		return PLANT_TYPES[src].get("projectile_shape", "")
	return ""

# Pocisk (notatki 2026-12-20): ten sam ksztalt co u Pokrzywy, przekolorowany na kolor
# rosliny - ziarno (thorn_body, szare) dostaje modulate, a czarny kontur i zielone
# kreski ruchu (thorn_lines) zostaja bez zmian. Bialy = oryginalny pocisk Pokrzywy.
# shape "round": okragly pocisk z cienka czarna obwodka, bez listka (Chryzantema).
# Kolor i ksztalt zapamietane w meta "pcolor"/"pshape" - korzysta z nich widok goscia.
func _make_projectile_node(color: Color, px: int, shape := "") -> Control:
	if shape == "round":
		return _make_round_projectile(color, px)
	if color == Color(1, 1, 1):
		return _make_sprite(THORN_TEXTURE, px)
	var node := Control.new()
	node.size = Vector2(px, px)
	node.pivot_offset = node.size / 2.0
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.set_meta("pcolor", color)
	var body := _make_sprite(THORN_BODY_TEXTURE, px)
	body.modulate = color
	node.add_child(body)
	node.add_child(_make_sprite(THORN_LINES_TEXTURE, px))
	return node

func _make_round_projectile(color: Color, px: int) -> Control:
	var node := Control.new()
	node.size = Vector2(px, px)
	node.pivot_offset = node.size / 2.0
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.set_meta("pcolor", color)
	node.set_meta("pshape", "round")
	var half := px / 2.0
	var r := half * 0.62
	var ring := Polygon2D.new()
	ring.polygon = _circle_points(18)
	ring.scale = Vector2(r + maxf(1.0, px / 12.0), r + maxf(1.0, px / 12.0))
	ring.position = Vector2(half, half)
	ring.color = Color(0.05, 0.05, 0.05)
	node.add_child(ring)
	var core := Polygon2D.new()
	core.polygon = _circle_points(18)
	core.scale = Vector2(r, r)
	core.position = Vector2(half, half)
	core.color = color
	node.add_child(core)
	return node

# Aronia: kilka pociskow naraz, rozlozonych od gory do dolu pola.
func _spawn_volley(row: int, x: float, dmg: float, count: int, max_x: float, src := -1, direction := 1.0, min_x := -INF) -> void:
	for i in range(count):
		var y_frac: float = 0.05 + 0.9 * i / float(max(1, count - 1))
		_spawn_projectile(row, x, dmg, false, y_frac, max_x, Color(1, 1, 1), src, 1.0, direction, min_x)

# Mnoznik obrazen od rosliny src dla wroga e (Sortowanie smieci).
func _damage_mult(src: int, e: Dictionary) -> float:
	return modes.damage_mult(src, e) if modes != null else 1.0

func _update_projectiles(delta: float) -> void:
	var to_remove := []
	for proj in projectiles:
		var speed := PROJECTILE_SPEED * (modes.projectile_speed(proj["row"]) if modes != null else 1.0)
		# dir -1: pocisk lecacy w lewo (do slimaka za roslina, Atak z dwoch stron).
		proj["x"] += speed * proj.get("dir", 1.0) * delta
		proj["node"].position.x = proj["x"]
		for e in enemies:
			# Nietykalny szkodnik (zwirowa sciezka, niesie lup): pocisk przelatuje.
			if _is_untouchable(e):
				continue
			if e["row"] == proj["row"] and abs(e["x"] - proj["x"]) < CELL / 2 and not proj["hit_enemies"].has(e):
				e["hp"] -= proj["dmg"] * _damage_mult(proj["src"], e)
				_flash_health_bar(e)
				_projectile_hit_effects(proj, e)
				proj["hit_enemies"].append(e)
				if not proj["pierce"]:
					to_remove.append(proj)
					break
		if not to_remove.has(proj):
			for pile in junk_piles.values():
				if pile["row"] == proj["row"] and abs(_pile_x(pile) - proj["x"]) < CELL / 2 and not proj["hit_enemies"].has(pile):
					proj["hit_enemies"].append(pile)
					_damage_pile(pile, proj["dmg"])
					if not proj["pierce"]:
						to_remove.append(proj)
					break
		# Pocisk znika na koncu trawy (poczatek zwirowej sciezki, SAFE_X) - na sciezce
		# i tak nikogo nie rani; wczesniej w tej samej klatce trafia szkodniki, ktore
		# juz zeszly ze sciezki. Lecacy w lewo znika na lewej krawedzi planszy.
		var gone: bool
		if proj.get("dir", 1.0) > 0.0:
			gone = proj["x"] > SAFE_X or proj["x"] > proj["max_x"]
		else:
			gone = proj["x"] < GRID_LEFT or proj["x"] < proj.get("min_x", -INF)
		if gone and not to_remove.has(proj):
			to_remove.append(proj)
	for proj in to_remove:
		proj["node"].queue_free()
		projectiles.erase(proj)

# --- Roza: pocisk leci za celem; jesli cel zginal wczesniej, leci dalej
# prosto i trafia pierwszego napotkanego szkodnika. ---
# Kupka smieci najblizsza domu (najmniejsza kolumna) - cel Rozy, gdy nie ma szkodnikow.
func _find_pile_closest_to_house() -> Dictionary:
	var best := {}
	for pile in junk_piles.values():
		if best.is_empty() or pile["col"] < best["col"]:
			best = pile
	return best

func _is_pile(target: Dictionary) -> bool:
	return target.has("col") and junk_piles.values().has(target)

# Cel pocisku Rozy: szkodnik albo kupka smieci (srodek jej grafiki).
func _homing_target_alive(target: Dictionary) -> bool:
	return enemies.has(target) or _is_pile(target)

func _homing_target_center(target: Dictionary) -> Vector2:
	if _is_pile(target):
		return target["node"].position + target["node"].size / 2.0
	return _enemy_center(target)

func _spawn_homing_projectile(origin: Vector2, target: Dictionary, dmg: float, src := -1) -> void:
	var color := _projectile_color(src)
	if color == Color(1, 1, 1):
		color = AIMED_PROJECTILE_COLOR
	var node := _make_projectile_node(color, 20, _projectile_shape(src))
	node.position = origin
	add_child(node)
	var dir := (_homing_target_center(target) - origin).normalized() if _homing_target_alive(target) else Vector2.RIGHT
	homing_projectiles.append({"id": _new_entity_id(), "node": node, "pos": origin, "dir": dir, "target": target, "dmg": dmg, "src": src})

func _enemy_center(e: Dictionary) -> Vector2:
	return e["node"].position + e["node"].size / 2.0

func _update_homing_projectiles(delta: float) -> void:
	var to_remove := []
	for proj in homing_projectiles:
		var aimed_pile: bool = _is_pile(proj["target"])
		if aimed_pile or enemies.has(proj["target"]):
			proj["dir"] = (_homing_target_center(proj["target"]) - proj["pos"] - Vector2(8, 8)).normalized()
		proj["pos"] += proj["dir"] * HOMING_SPEED * delta
		proj["node"].position = proj["pos"]
		proj["node"].rotation = proj["dir"].angle()
		var center: Vector2 = proj["pos"] + Vector2(8, 8)
		if aimed_pile and center.distance_to(_homing_target_center(proj["target"])) < HOMING_HIT_RADIUS:
			_damage_pile(proj["target"], proj["dmg"])
			to_remove.append(proj)
			continue
		for e in enemies:
			if _is_untouchable(e):
				continue
			if center.distance_to(_enemy_center(e)) < HOMING_HIT_RADIUS:
				e["hp"] -= proj["dmg"] * _damage_mult(proj["src"], e)
				_flash_health_bar(e)
				to_remove.append(proj)
				break
		var p: Vector2 = proj["pos"]
		# Na sciezce pocisk Rozy znika - chyba ze wlasnie leci do celu, ktory juz zszedl ze
		# sciezki (lewa krawedz przed SAFE_X): srodek takiego smiecia jest jeszcze nad
		# zwirem, a pocisk lecacy pod katem z innego rzedu dosiegnalby go dopiero tam.
		var tracking: bool = (aimed_pile or enemies.has(proj["target"])) and not (enemies.has(proj["target"]) and _is_untouchable(proj["target"]))
		var off_grass: bool = p.x > SAFE_X and not tracking
		if not to_remove.has(proj) and (p.x < GRID_LEFT - CELL or off_grass or p.x > GRID_LEFT + COLS * CELL or p.y < GRID_TOP - CELL or p.y > GRID_TOP + ROWS * CELL):
			to_remove.append(proj)
	for proj in to_remove:
		proj["node"].queue_free()
		homing_projectiles.erase(proj)

# --- Szkodniki: ruch i "zjadanie" roslin ---
func _update_enemies(delta: float) -> void:
	var dead := []
	var reached_house := false
	var bombs := []
	for e in enemies:
		_update_burn(e, delta)
		_update_poison(e, delta)
		if e["hp"] <= 0:
			dead.append(e)
			continue

		# Popychany przez podmuch: jedzie razem z chmurka, nie idzie i nie gryzie.
		if e.get("push_left", 0.0) > 0.0:
			var step: float = min(e["push_left"], GUST_SPEED * delta)
			e["push_left"] -= step
			# Slimak (idzie od domu w prawo) jest odpychany w lewo, z powrotem do startu.
			if e.get("snail", false):
				e["x"] = max(e["x"] - step, float(GRID_LEFT) - CELL * 0.5)
			else:
				e["x"] = min(e["x"] + step, float(GRID_LEFT + COLS * CELL))
			e["node"].position.x = e["x"]
			continue

		# Dyniowa Latarnia: przestraszony szkodnik ucieka w prawo.
		if e.get("scared", 0.0) > 0.0:
			_move_scared(e, delta)
			continue

		# Kradziez lupu (1.7): czekajacy na powrot i uciekajacy z lupem.
		if e.has("away"):
			e["away"] -= delta
			if e["away"] <= 0.0:
				_loot_thief_returns(e)
			continue
		if e.has("carrying"):
			_move_loot_carrier(e, delta)
			continue

		# Tryby dodatkow: skret do Drzewka, kradziez skarbow, odciaganie klatek.
		if modes != null and modes.move_enemy(e, delta):
			continue

		var blocking_plant = _plant_ahead(e)
		var is_walking := false
		if blocking_plant != null:
			var bpt = PLANT_TYPES[blocking_plant["type_idx"]]

			# Roslina jednorazowa reagujaca na kontakt: aktywuje sie raz i znika.
			# ("gust" nie jest tu obslugiwany - wyzwala sie wczesniej, w
			# _update_plants(), od razu gdy szkodnik pojawi sie w jej rzedzie.)
			if bpt["role"] == "freeze" and not blocking_plant["used"]:
				blocking_plant["used"] = true
				_trigger_freeze(blocking_plant, bpt, e)
				e["bite_timer"] = 0.0
				continue
			if bpt["role"] == "burn" and not blocking_plant["used"]:
				blocking_plant["used"] = true
				_trigger_burn(blocking_plant, bpt, e)
				e["bite_timer"] = 0.0
				continue
			if bpt["role"] == "scare" and not blocking_plant["used"]:
				blocking_plant["used"] = true
				_trigger_scare(blocking_plant, bpt)
				e["bite_timer"] = 0.0
				continue
			# Bumorzech wybucha po petli, bo wybuch usuwa wrogow z tej listy.
			if bpt["role"] == "bomb":
				if not blocking_plant["used"]:
					blocking_plant["used"] = true
					bombs.append(blocking_plant)
				continue

			var slow_mult: float = e["slow_factor"] if e["slow_timer"] > 0.0 else 1.0
			e["bite_timer"] -= delta * slow_mult
			if e["bite_timer"] <= 0.0:
				e["bite_timer"] = e["bite_interval"]
				# Lisc Bananowca z nawozem lepiej znosi ugryzienia.
				var toughness: float = _plant_boost(blocking_plant) if bpt["role"] == "wall" else 1.0
				blocking_plant["hp"] -= e["bite_dmg"] / toughness
				_flash_health_bar(blocking_plant)
				_animate_bite(e, blocking_plant)
				# Brokul oddaje sam co counter_interval (patrz _update_plants), nie tylko przy ugryzieniu.
				if blocking_plant["hp"] <= 0:
					_plant_beaten(blocking_plant)
		else:
			e["bite_timer"] = 0.0
			var slow_mult2: float = e["slow_factor"] if e["slow_timer"] > 0.0 else 1.0
			if modes != null:
				slow_mult2 *= modes.enemy_speed(e)
			slow_mult2 *= _aura_slow_mult(e)
			e["x"] -= e["speed"] * slow_mult2 * delta
			e["node"].position.x = e["x"]
			if e["x"] <= GRID_LEFT and not _mower_saves_row(e["row"]):
				reached_house = true
				last_enemy_texture = BOSS_TYPES[e["boss_type_idx"]]["texture"] if e["is_boss"] else ENEMY_TYPES[e["type_idx"]]["texture"]
			# Chodzenie: podskakiwanie/kolysanie tylko gdy wrog faktycznie sie
			# porusza (nie jest calkowicie unieruchomiony przez Mrozoroslinke).
			is_walking = e["slow_timer"] <= 0.0 or e["slow_factor"] > 0.0

		if is_walking:
			e["anim_t"] += delta
			var bob: float = 6.0 if e["is_boss"] else 3.0
			var sway: float = 0.05 if e["is_boss"] else 0.08
			var wave := sin(e["anim_t"] * 10.0 + e["phase"])
			e["node"].position.y = e["base_y"] + wave * bob
			e["node"].rotation = wave * sway
		else:
			e["node"].position.y = e["base_y"]
			e["node"].rotation = 0.0

		if e["slow_timer"] > 0.0:
			e["slow_timer"] -= delta
			if e["slow_timer"] <= 0.0:
				e["node"].modulate = _enemy_base_modulate(e)

	for e in dead:
		_kill_enemy(e)
	for bomb in bombs:
		_trigger_bomb(bomb, PLANT_TYPES[bomb["type_idx"]])

	if reached_house:
		_lose_game()

# --- Kosiarki (jak w PvZ): w kazdym rzedzie stoi zarys kosiarki z cena. Po
# potwierdzeniu kosiarka z tego rzedu dziala do konca tej gry: gdy smiec dojdzie
# do domu, rusza, niszczy wszystko w rzedzie i znika. ---
func _build_mowers() -> void:
	if team or duel or (event_game and AddonModes.hides_mowers(event_rules)):
		return
	for row in range(ROWS):
		var btn := Button.new()
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.size = Vector2(MOWER_SIZE + 6.0, CELL)
		btn.position = Vector2(GRID_LEFT - MOWER_SIZE - 6.0, GRID_TOP + row * CELL)
		var icon := UiIcons.lawnmower(MOWER_SIZE - 10.0)
		icon.position = Vector2(3, 6)
		icon.modulate = MOWER_GHOST_COLOR
		btn.add_child(icon)
		var price := Control.new()
		price.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ruby := UiIcons.ruby(18)
		ruby.position = Vector2(2, CELL - 28.0)
		price.add_child(ruby)
		var price_label := Label.new()
		price_label.text = str(GameState.MOWER_RUBIES)
		price_label.position = Vector2(22, CELL - 32.0)
		price_label.add_theme_font_size_override("font_size", 18)
		price_label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		price_label.add_theme_constant_override("outline_size", 5)
		price_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		price.add_child(price_label)
		btn.add_child(price)
		btn.pressed.connect(_on_mower_pressed.bind(row))
		add_child(btn)
		mowers[row] = {"node": btn, "icon": icon, "price": price, "owned": false, "running": false, "hit": {}}

func _on_mower_pressed(row: int) -> void:
	if game_over or pause_layer != null or not mowers.has(row) or mowers[row]["owned"]:
		return
	if GameState.rubies < GameState.MOWER_RUBIES:
		message_label.text = Lang.t("mower_no_rubies")
		return
	var layer := _open_pause_layer(Color(0, 0, 0, 0.55))
	var panel := Panel.new()
	panel.size = Vector2(560, 280)
	panel.position = (Vector2(VIEWPORT_WIDTH, VIEWPORT_HEIGHT) - panel.size) / 2.0
	var panel_sb := StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.95, 0.93, 0.85)
	panel_sb.set_border_width_all(5)
	panel_sb.border_color = Color(0.25, 0.2, 0.15)
	panel_sb.set_corner_radius_all(18)
	panel.add_theme_stylebox_override("panel", panel_sb)
	layer.add_child(panel)
	var question := Label.new()
	question.text = Lang.t("mower_confirm")
	question.add_theme_font_size_override("font_size", 26)
	question.add_theme_color_override("font_color", Color(0.15, 0.12, 0.1))
	question.position = Vector2(30, 30)
	question.size = Vector2(panel.size.x - 60, 110)
	question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(question)
	var no_btn := _make_dialog_button(Lang.t("cancel"), LEAVE_BTN_COLOR, Vector2(30, 170))
	no_btn.size = Vector2(230, 80)
	no_btn.pressed.connect(_close_pause_layer)
	panel.add_child(no_btn)
	var buy_btn := _make_dialog_button("", STAY_BTN_COLOR, Vector2(300, 170))
	buy_btn.size = Vector2(230, 80)
	UiIcons.price_button(buy_btn, Lang.t("mower_buy_caption"), GameState.MOWER_RUBIES, UiIcons.CURRENCY_RUBIES)
	buy_btn.pressed.connect(func():
		_close_pause_layer()
		_buy_mower(row))
	panel.add_child(buy_btn)

func _buy_mower(row: int) -> void:
	if not mowers.has(row) or mowers[row]["owned"] or not GameState.buy_mower():
		return
	var mower: Dictionary = mowers[row]
	mower["owned"] = true
	mower["icon"].modulate = Color(1, 1, 1)
	mower["price"].visible = false
	mower["node"].mouse_filter = Control.MOUSE_FILTER_IGNORE

# Prawda, gdy kupiona kosiarka z tego rzedu stoi albo wlasnie jedzie: dom jest bezpieczny.
func _mower_saves_row(row: int) -> bool:
	if not mowers.has(row) or not mowers[row]["owned"]:
		return false
	mowers[row]["running"] = true
	return true

func _update_mowers(delta: float) -> void:
	for row in mowers.keys():
		var mower: Dictionary = mowers[row]
		if not mower["running"]:
			continue
		var node: Control = mower["node"]
		node.position.x += MOWER_SPEED * delta
		# Kazdy wrog i kazda kupka dostaja od kosiarki obrazenia tylko raz.
		var hit: Dictionary = mower["hit"]
		for e in enemies:
			if e.get("snail", false) and not (modes != null and modes.mower_hits_snails()):
				continue
			if e["row"] == row and not e.has("away") and e["x"] <= node.position.x + MOWER_SIZE and not hit.has(e["id"]):
				hit[e["id"]] = true
				e["hp"] = e["hp"] - MOWER_DAMAGE if e["is_boss"] else 0
		for pile in junk_piles.values().duplicate():
			var pile_id := "p" + _cell_key(pile["col"], pile["row"])
			if pile["row"] == row and _pile_x(pile) <= node.position.x + MOWER_SIZE and not hit.has(pile_id):
				hit[pile_id] = true
				_damage_pile(pile, MOWER_DAMAGE)
		if node.position.x > GRID_LEFT + COLS * CELL:
			node.queue_free()
			mowers.erase(row)

# Kolor wroga poza efektami chwilowymi: zamrozony > plonacy > normalny.
func _enemy_base_modulate(e: Dictionary) -> Color:
	if e["slow_timer"] > 0.0:
		return FROZEN_COLOR
	if e["burn_timer"] > 0.0:
		return BURN_COLOR
	if e.get("poison_timer", 0.0) > 0.0:
		return POISON_COLOR
	return Color(1, 1, 1)

# Ognioroslinka: plonacy wrog traci HP rownomiernie przez caly czas palenia.
func _update_burn(e: Dictionary, delta: float) -> void:
	# Nietykalny szkodnik (zwirowa sciezka) nie traci zycia od ognia.
	if e["burn_timer"] <= 0.0 or _is_untouchable(e):
		return
	var tick: float = min(delta, e["burn_timer"])
	e["burn_timer"] -= delta
	e["hp"] -= e["burn_dps"] * tick
	_flash_health_bar(e)
	if e["burn_timer"] <= 0.0:
		_stop_flames(e)
		if not e.get("telegraphing", false):
			e["node"].modulate = _enemy_base_modulate(e)

func _stop_flames(e: Dictionary) -> void:
	var flames = e["flames"]
	e["flames"] = null
	if flames != null and is_instance_valid(flames):
		flames.emitting = false
		get_tree().create_timer(0.6).timeout.connect(flames.queue_free)
# Jedyne miejsce, w ktorym pokonany wrog znika z gry (strzaly, kontratak,
# wybuch, wichura) - oddaje ewentualnie porwana krople i liczy pokonanych.
func _kill_enemy(e: Dictionary) -> void:
	if not enemies.has(e):
		return
	_release_stolen_drop(e)
	# Zabity w drodze z lupem: gracz dostaje lup (patrz "Kradziez lupu").
	if e.has("carrying"):
		_loot_recovered(e)
	if event_rules.has("coin_hunt") and randf() < EventData.HUNT_DROP_CHANCE:
		_spawn_coin_drop(e["node"].position)
	if modes != null:
		modes.on_enemy_killed(e)
	e["node"].queue_free()
	enemies.erase(e)
	kills += 1
	GameState.record_bingo("kill")
	if e["is_boss"]:
		GameState.record_bingo("boss")
	if duel:
		_duel_send_enemy()
	if endless:
		_update_hud()

# --- Kradziez lupu (1.7) ---
# Wspolny mechanizm dla trybow, w ktorych szkodnik kradnie przedmiot z planszy
# (Skarby w ziemi, Uwolnij zwierzatka, Ogrodowa poczta i kazdy przyszly tryb z lupem).
# API (wywoluje tryb, np. z AddonModes.move_enemy):
#   var ok: bool = m.carry_loot(e, icon, on_recovered, on_lost)
#     e            - szkodnik (slownik z enemies), ktory doszedl do przedmiotu
#     icon         - Control rysowany NAD szkodnikiem; main.gd go przejmuje i zwalnia
#     on_recovered - Callable(e): szkodnik zginal w drodze -> gracz dostaje lup od razu
#     on_lost      - Callable(e) (opcjonalnie): wyniosl lup poza prawa krawedz -> lup przepadl
#   Wywolujacy sam zdejmuje przedmiot z planszy przed wywolaniem i sam wie, co to jest
#   (dane lupu trzyma w domknieciach Callable). Zwraca false, gdy szkodnik juz cos niesie.
#   Dalej: szkodnik zawraca (odwrocony sprite) i idzie w prawo z normalna predkoscia
#   (spowolnienia dzialaja), rosliny moga go ranic, a w 10. kolumnie jest nietykalny.
#   Wyjscie poza plansze: on_lost, potem 2 s (LOOT_RETURN_DELAY) klucz e["away"]
#   (niewidoczny, nietykalny, plansza nadal "zajeta") i powrot z prawej tym samym
#   rzedem z pozostalym zyciem - dalej zwykly wrog. e["carrying"] istnieje tylko, gdy niesie lup.
func carry_loot(e: Dictionary, icon: Control, on_recovered: Callable, on_lost := Callable()) -> bool:
	if e.has("carrying") or e.has("away") or not enemies.has(e):
		return false
	var node: Control = e["node"]
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.z_index = 2
	icon.position = Vector2(node.size.x / 2.0 - icon.size.x / 2.0, -icon.size.y * 0.7)
	node.add_child(icon)
	if node is TextureRect:
		node.flip_h = true
	e["carrying"] = {"icon": icon, "recovered": on_recovered, "lost": on_lost}
	e["bite_timer"] = 0.0
	return true

# Ruch szkodnika z lupem: w prawo, z normalna predkoscia.
func _move_loot_carrier(e: Dictionary, delta: float) -> void:
	var slow_mult: float = e["slow_factor"] if e["slow_timer"] > 0.0 else 1.0
	if modes != null:
		slow_mult *= modes.enemy_speed(e)
	e["x"] += e["speed"] * slow_mult * delta
	e["node"].position.x = e["x"]
	if e["slow_timer"] <= 0.0 or e["slow_factor"] > 0.0:
		e["anim_t"] += delta
		var wave := sin(e["anim_t"] * 10.0 + e["phase"])
		e["node"].position.y = e["base_y"] + wave * 3.0
		e["node"].rotation = wave * 0.08
	if e["slow_timer"] > 0.0:
		e["slow_timer"] -= delta
		if e["slow_timer"] <= 0.0:
			e["node"].modulate = _enemy_base_modulate(e)
	if e["x"] >= GRID_LEFT + COLS * CELL:
		_loot_escaped(e)

func _loot_escaped(e: Dictionary) -> void:
	var carry: Dictionary = e["carrying"]
	e.erase("carrying")
	if is_instance_valid(carry["icon"]):
		carry["icon"].queue_free()
	if carry["lost"].is_valid():
		carry["lost"].call(e)
	e["away"] = LOOT_RETURN_DELAY
	e["x"] = float(GRID_LEFT + COLS * CELL)
	e["node"].position.x = e["x"]
	e["node"].visible = false

func _loot_thief_returns(e: Dictionary) -> void:
	e.erase("away")
	e["bite_timer"] = 0.0
	e["node"].visible = true
	e["node"].position.y = e["base_y"]
	if e["node"] is TextureRect:
		e["node"].flip_h = false

func _loot_recovered(e: Dictionary) -> void:
	var carry: Dictionary = e["carrying"]
	e.erase("carrying")
	if is_instance_valid(carry["icon"]):
		carry["icon"].queue_free()
	if carry["recovered"].is_valid():
		carry["recovered"].call(e)

func _plant_ahead(e: Dictionary) -> Variant:
	var col := int((e["x"] - GRID_LEFT) / CELL)
	col = clamp(col, 0, COLS - 1)
	var candidate = grid_occupancy[col][e["row"]]
	if candidate != null and abs((GRID_LEFT + col * CELL) - e["x"]) < CELL:
		# Jezyna (thorns) nie blokuje szkodnikow - przechodza przez nia.
		if PLANT_TYPES[candidate["type_idx"]]["role"] == "thorns":
			return null
		return candidate
	return null

# Roslina pokonana przez wrogow. W "Zadnych strat" konczy to etap, chyba ze
# zostala tarcza, ktora raz przywraca roslinie cale zycie.
func _plant_beaten(plant: Dictionary) -> void:
	if not plants.has(plant):
		return
	plant_lost = true
	if modes != null and modes.on_plant_beaten(plant):
		return
	if event_rules.has("no_losses"):
		if shield_left > 0:
			shield_left -= 1
			plant["hp"] = plant["max_hp"]
			message_label.text = Lang.t("shield_saved")
			return
		_remove_plant(plant)
		if not game_over:
			_lose_game(Lang.t("lose_reason_plant"))
		return
	_remove_plant(plant)

func _remove_plant(plant: Dictionary) -> void:
	if not plants.has(plant):
		return
	grid_occupancy[plant["col"]][plant["row"]] = null
	# Olbrzym zajmuje 4 pola.
	for cell in plant.get("cells", []):
		grid_occupancy[cell.x][cell.y] = null
	plant["node"].queue_free()
	plants.erase(plant)

# --- Proste ksztalty (kolko/gwiazdka) rysowane w kodzie na potrzeby animacji
# (runda C) - kazdy Polygon2D uzywajacy tych punktow ma promien 1.0, wlasciwy
# rozmiar ustawia sie przez node.scale. ---
func _circle_points(segments: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(segments):
		var angle := TAU * i / segments
		pts.append(Vector2(cos(angle), sin(angle)))
	return pts

func _star_points(spikes: int, inner_ratio: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var total := spikes * 2
	for i in range(total):
		var r := 1.0 if i % 2 == 0 else inner_ratio
		var angle := TAU * i / total - PI / 2.0
		pts.append(Vector2(cos(angle), sin(angle)) * r)
	return pts

# --- "Jedzenie": przy kazdym ugryzieniu wrog wypada w lewo i splaszcza sie,
# a z rosliny odlatuja zielone okruszki. ---
func _animate_bite(e: Dictionary, plant: Dictionary) -> void:
	var node = e["node"]
	var lunge: float = 14.0 if e["is_boss"] else 8.0
	var half_dur: float = 0.15 if e["is_boss"] else 0.075
	var base_x: float = node.position.x

	var running_tween = e.get("bite_tween")
	if running_tween != null and is_instance_valid(running_tween):
		running_tween.kill()
	node.scale = Vector2(1, 1)

	var tw: Tween = node.create_tween()
	e["bite_tween"] = tw
	tw.tween_property(node, "position:x", base_x - lunge, half_dur)
	tw.parallel().tween_property(node, "scale:y", 0.85, half_dur)
	tw.tween_property(node, "position:x", base_x, half_dur)
	tw.parallel().tween_property(node, "scale:y", 1.0, half_dur)

	_spawn_bite_crumbs(plant["node"].position + Vector2(CELL / 2.0, CELL / 2.0))

func _spawn_bite_crumbs(origin: Vector2) -> void:
	var count := randi_range(3, 4)
	for i in range(count):
		var crumb := ColorRect.new()
		crumb.color = Color(0.35, 0.55, 0.2)
		crumb.size = Vector2(6, 6)
		crumb.position = origin + Vector2(randf_range(-6.0, 6.0), randf_range(-6.0, 6.0))
		crumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(crumb)
		var drift := Vector2(randf_range(-24.0, 24.0), randf_range(-40.0, -10.0))
		var tw := crumb.create_tween()
		tw.tween_property(crumb, "position", crumb.position + drift, 0.4)
		tw.parallel().tween_property(crumb, "modulate:a", 0.0, 0.4)
		tw.tween_callback(crumb.queue_free)

# --- Cios piescia Bitnego Brokula przy kontrataku. ---
func _animate_melee_punch(plant: Dictionary, enemy_center: Vector2) -> void:
	var node = plant["node"]
	var base_pos: Vector2 = plant["base_pos"]

	var running_tween = plant.get("anim_tween")
	if running_tween != null and is_instance_valid(running_tween):
		running_tween.kill()
	node.position = base_pos

	var tw: Tween = node.create_tween()
	plant["anim_tween"] = tw
	tw.tween_property(node, "position", base_pos + Vector2(14, 0), 0.075)
	tw.tween_property(node, "position", base_pos, 0.075)

	_spawn_punch_effect(enemy_center)

func _spawn_punch_effect(center: Vector2) -> void:
	var effect := Node2D.new()
	effect.position = center
	add_child(effect)

	var fist := Polygon2D.new()
	fist.polygon = _circle_points(10)
	fist.scale = Vector2(13, 13)
	fist.color = Color(0.25, 0.75, 0.25)
	effect.add_child(fist)

	var star := Polygon2D.new()
	star.polygon = _star_points(5, 0.45)
	star.scale = Vector2(5, 5)
	star.color = Color(0.95, 0.85, 0.2)
	effect.add_child(star)

	var tw := effect.create_tween()
	tw.tween_property(star, "scale", Vector2(16, 16), 0.2)
	tw.parallel().tween_property(effect, "modulate:a", 0.0, 0.2)
	tw.tween_callback(effect.queue_free)

# --- Rosliny jednorazowe: mrozoroslinka, bumorzech, wichurowy ---
func _trigger_freeze(plant: Dictionary, pt: Dictionary, target: Dictionary) -> void:
	# Mrozoroslinka znika, ale szkodnik, ktory na nia stanal, zostaje
	# calkowicie unieruchomiony (nie moze sie ruszyc ani nic zniszczyc) az do
	# rozmrozenia - reszta rzedu porusza sie normalnie.
	target["slow_timer"] = pt["slow_duration"] * _plant_boost(plant) * plant["power"]
	target["slow_factor"] = pt["slow_factor"]
	target["node"].modulate = FROZEN_COLOR
	GameState.record_bingo("freeze")
	GameState.record_bingo("one_shot")
	_remove_plant(plant)

# Ognioroslinka znika, a szkodnik, ktory na nia wszedl, staje w ogniu: przez
# burn_duration s traci w sumie burn_dmg HP, ale moze isc dalej.
func _trigger_burn(plant: Dictionary, pt: Dictionary, target: Dictionary) -> void:
	target["burn_timer"] = pt["burn_duration"]
	target["burn_dps"] = pt["burn_dmg"] * _plant_boost(plant) * plant["power"] * _damage_mult(plant["type_idx"], target) / pt["burn_duration"]
	GameState.record_bingo("one_shot")
	if not target.get("telegraphing", false):
		target["node"].modulate = _enemy_base_modulate(target)
	if target["flames"] == null:
		target["flames"] = _make_flames(target["node"])
	_remove_plant(plant)

# Plomienie: male pomaranczowo-zolte kwadraciki unoszace sie z wroga.
func _make_flames(enemy_node: Control) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = Vector2(enemy_node.size.x / 2.0, enemy_node.size.y * 0.7)
	p.texture = _make_square_texture(6)
	p.amount = 18
	p.lifetime = 0.6
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(enemy_node.size.x * 0.3, 6)
	p.direction = Vector2(0, -1)
	p.spread = 20.0
	p.gravity = Vector2(0, -60)
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 50.0
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.6
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(1.0, 0.9, 0.3), Color(1.0, 0.45, 0.1), Color(0.8, 0.2, 0.05, 0.0)])
	gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	p.color_ramp = gradient
	enemy_node.add_child(p)
	p.emitting = true
	return p

func _trigger_gust(plant: Dictionary, pt: Dictionary) -> void:
	_spawn_gust_cloud(plant["node"].position.x, plant["row"])
	if team:
		NetSession.send_event("gust", [plant["node"].position.x, plant["row"]])
	var boost: float = _plant_boost(plant) * plant["power"]
	active_gusts.append({
		"x": plant["node"].position.x, "row": plant["row"],
		"dmg": pt["gust_dmg"] * boost, "knockback": pt["knockback"] * boost, "hit": [], "src": plant["type_idx"],
	})
	GameState.record_bingo("one_shot")
	_remove_plant(plant)

# Chmurka leci przez rzad; kazdy wrog dostaje obrazenia dopiero, gdy go dosiegnie,
# i od tej chwili jedzie razem z nia. Pokonanych wrogow usuwa _update_enemies().
func _update_gusts(delta: float) -> void:
	var board_right := float(GRID_LEFT + COLS * CELL)
	for gust in active_gusts.duplicate():
		gust["x"] += GUST_SPEED * delta
		for e in enemies:
			if _is_untouchable(e):
				continue
			if e["row"] == gust["row"] and e["x"] <= gust["x"] + CELL / 2.0 and not gust["hit"].has(e):
				gust["hit"].append(e)
				if gust["dmg"] > 0.0:
					e["hp"] -= gust["dmg"] * _damage_mult(gust["src"], e)
					_flash_health_bar(e)
				e["push_left"] = gust["knockback"]
		if gust["x"] >= board_right:
			active_gusts.erase(gust)

# Przesuwajaca sie niebieska chmurka: startuje w polu rosliny i leci do prawej
# krawedzi planszy w tym rzedzie, potem zanika. Leci z predkoscia GUST_SPEED,
# tak jak front podmuchu w _update_gusts(), wiec wrogowie ruszaja razem z nia.
func _spawn_gust_cloud(start_x: float, row: int) -> void:
	var y: float = GRID_TOP + row * CELL + CELL / 2.0
	var end_x: float = float(GRID_LEFT + COLS * CELL)

	var cloud := Node2D.new()
	cloud.position = Vector2(start_x, y)
	add_child(cloud)

	var puff_offsets := [Vector2(-10, -6), Vector2(6, -10), Vector2(0, 8), Vector2(16, 0)]
	for i in range(puff_offsets.size()):
		var puff := Polygon2D.new()
		puff.polygon = _circle_points(12)
		puff.scale = Vector2(18.0 + i * 2.0, 18.0 + i * 2.0)
		puff.position = puff_offsets[i]
		puff.color = Color(0.6, 0.8, 1.0, 0.55)
		cloud.add_child(puff)

	var tw := cloud.create_tween()
	tw.tween_property(cloud, "position:x", end_x, (end_x - start_x) / GUST_SPEED)
	tw.tween_property(cloud, "modulate:a", 0.0, 0.2)
	tw.tween_callback(cloud.queue_free)

func _trigger_bomb(plant: Dictionary, pt: Dictionary) -> void:
	_spawn_bomb_explosion(plant["col"], plant["row"])
	if team:
		NetSession.send_event("bomb", [plant["col"], plant["row"]])
	var blast_x := float(GRID_LEFT + plant["col"] * CELL)
	# Olbrzymi Bumorzech wybucha na wieksza odleglosc.
	var radius_cells: int = pt["blast_radius_cells"] + (1 if plant.get("giant", false) else 0)
	var blast_dmg: float = pt["blast_dmg"] * _plant_boost(plant) * plant["power"]
	GameState.record_bingo("one_shot")
	var dead := []
	for e in enemies:
		if _is_untouchable(e):
			continue
		if abs(e["row"] - plant["row"]) <= radius_cells and abs(e["x"] - blast_x) <= CELL * (radius_cells + 0.9):
			e["hp"] -= blast_dmg * _damage_mult(plant["type_idx"], e)
			_flash_health_bar(e)
			if e["hp"] <= 0:
				dead.append(e)
	for e in dead:
		_kill_enemy(e)
	for pile in junk_piles.values():
		if abs(pile["row"] - plant["row"]) <= radius_cells and abs(pile["col"] - plant["col"]) <= radius_cells:
			_damage_pile(pile, blast_dmg)
	_remove_plant(plant)

# Wybuch Bumorzecha: pomaranczowe kolko na ok. 3 pola srednicy z zoltym srodkiem
# i bialym blyskiem jest widoczne od razu w pelnym rozmiarze - w tej samej
# klatce, w ktorej wrogowie obrywaja - a potem zanika, z lekkim potrzasnieciem plansza.
func _spawn_bomb_explosion(col: int, row: int) -> void:
	var center := Vector2(
		GRID_LEFT + col * CELL + CELL / 2.0,
		GRID_TOP + row * CELL + CELL / 2.0
	)
	var effect := Node2D.new()
	effect.position = center
	add_child(effect)

	var radius := CELL * 1.5

	var outer := Polygon2D.new()
	outer.polygon = _circle_points(20)
	outer.color = Color(0.95, 0.5, 0.1, 0.85)
	outer.scale = Vector2(radius, radius)
	effect.add_child(outer)

	var inner := Polygon2D.new()
	inner.polygon = _circle_points(20)
	inner.color = Color(1.0, 0.9, 0.3, 0.9)
	inner.scale = Vector2(radius * 0.6, radius * 0.6)
	effect.add_child(inner)

	var flash := Polygon2D.new()
	flash.polygon = _circle_points(20)
	flash.color = Color(1, 1, 1, 0.9)
	flash.scale = Vector2(radius, radius)
	effect.add_child(flash)

	var tw := effect.create_tween()
	tw.tween_property(flash, "modulate:a", 0.0, 0.1)
	tw.parallel().tween_property(outer, "modulate:a", 0.0, BOMB_FADE_TIME)
	tw.parallel().tween_property(inner, "modulate:a", 0.0, BOMB_FADE_TIME)
	tw.tween_callback(effect.queue_free)

	_shake_board()

func _shake_board() -> void:
	var tw := create_tween()
	tw.tween_property(self, "position", Vector2(4, 0), 0.05)
	tw.tween_property(self, "position", Vector2(-4, 0), 0.05)
	tw.tween_property(self, "position", Vector2(4, 0), 0.05)
	tw.tween_property(self, "position", Vector2(0, 0), 0.05)

# --- Bossowie: telegrafowany atak specjalny ---
func _update_boss_specials(delta: float) -> void:
	for e in enemies:
		if not e["is_boss"]:
			continue
		e["special_timer"] -= delta
		if e["special_timer"] <= BOSS_TELEGRAPH_TIME and not e["telegraphing"]:
			e["telegraphing"] = true
			e["node"].modulate = Color(1.0, 0.35, 0.35)
		if e["special_timer"] <= 0.0:
			_trigger_boss_special(e)
			e["telegraphing"] = false
			e["node"].modulate = _enemy_base_modulate(e)
			e["special_timer"] = BOSS_TYPES[e["boss_type_idx"]]["special_interval"]

func _trigger_boss_special(e: Dictionary) -> void:
	var bt = BOSS_TYPES[e["boss_type_idx"]]
	match bt["special"]:
		"power_bite":
			var bite_target = _plant_ahead(e)
			if bite_target != null:
				var dmg := int(e["bite_dmg"] * bt["power_bite_multiplier"])
				bite_target["hp"] -= dmg
				_flash_health_bar(bite_target)
				if bite_target["hp"] <= 0:
					_plant_beaten(bite_target)
		"phase_jump":
			var jump_target = _plant_ahead(e)
			if jump_target != null:
				e["x"] -= CELL
				e["node"].position.x = e["x"]
		"row_crush":
			for plant in plants:
				if plant["row"] == e["row"]:
					plant["hp"] -= bt["row_crush_dmg"]
					_flash_health_bar(plant)
			for plant in plants.duplicate():
				if plant["row"] == e["row"] and plant["hp"] <= 0:
					_plant_beaten(plant)
		"magnet_pulse":
			for plant in plants:
				if plant["row"] == e["row"]:
					plant["disable_timer"] = bt["disable_duration"]
		"toxic_cloud":
			var poison_target = _plant_ahead(e)
			if poison_target != null:
				poison_target["poison_timer"] = bt["poison_delay"]
				poison_target["poison_dmg"] = bt["poison_dmg"]

func _show_boss_bar(boss_name: String) -> void:
	boss_name_label.text = boss_name
	boss_name_label.visible = true
	boss_bar_bg.visible = true
	boss_bar_fg.visible = true
	boss_bar_fg.size.x = 300

func _update_boss_bar() -> void:
	var boss = null
	for e in enemies:
		if e["is_boss"]:
			boss = e
			break
	if boss == null:
		if boss_bar_bg.visible:
			boss_bar_bg.visible = false
			boss_bar_fg.visible = false
			boss_name_label.visible = false
		return
	var ratio: float = clamp(float(boss["hp"]) / float(boss["max_hp"]), 0.0, 1.0)
	boss_bar_fg.size.x = 300 * ratio

# --- Krople wody: pojawiaja sie z Kaktusa, lataja losowo nad plansza odbijajac
# sie od jej krawedzi, i czekaja na tapniecie (nie znikaja same) ---
func _spawn_water_drop(origin: Vector2, value: int) -> void:
	# hit_area to wieksze, niewidoczne pole reagujace na tapniecie; visual to
	# mniejsza ikonka kropli wysrodkowana wewnatrz niego.
	var hit_area := Control.new()
	hit_area.size = Vector2(WATER_DROP_TAP_SIZE, WATER_DROP_TAP_SIZE)
	var visual_offset := (WATER_DROP_TAP_SIZE - WATER_DROP_VISUAL_SIZE) / 2
	hit_area.position = origin + Vector2(CELL / 2 - WATER_DROP_TAP_SIZE / 2, -10 - visual_offset)
	hit_area.position.x = clamp(hit_area.position.x, GRID_LEFT, GRID_LEFT + COLS * CELL - WATER_DROP_TAP_SIZE)
	hit_area.position.y = clamp(hit_area.position.y, GRID_TOP, GRID_TOP + ROWS * CELL - WATER_DROP_TAP_SIZE)
	hit_area.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(hit_area)

	var visual := _make_sprite(WATER_DROP_TEXTURE, WATER_DROP_VISUAL_SIZE)
	visual.position = Vector2(visual_offset, visual_offset)
	hit_area.add_child(visual)

	var angle := randf_range(0.0, TAU)
	var drop := {
		"id": _new_entity_id(),
		"node": hit_area,
		"visual": visual,
		"vx": cos(angle) * WATER_DROP_SPEED,
		"vy": sin(angle) * WATER_DROP_SPEED,
		"value": value,
		"stolen_by": null,
	}
	hit_area.gui_input.connect(_on_water_drop_gui_input.bind(drop))
	water_drops.append(drop)

func _on_water_drop_gui_input(event: InputEvent, drop: Dictionary) -> void:
	if not _is_tap_press(event):
		return
	_collect_water_drop(drop)

func _collect_water_drop(drop: Dictionary) -> void:
	if not water_drops.has(drop):
		return
	water += drop["value"]
	drop["node"].queue_free()
	water_drops.erase(drop)
	GameState.record_bingo("water")
	if tutorial_step == 2:
		_set_tutorial_step(3)
	_update_hud()

func _update_water_drops(delta: float) -> void:
	for drop in water_drops.duplicate():
		if drop["stolen_by"] != null:
			continue
		# Znikajace krople: po "life" sekundach znikaja, ostatnia sekunde migaja.
		if drop.has("life"):
			drop["life"] -= delta
			if drop["life"] <= 0.0:
				drop["node"].queue_free()
				water_drops.erase(drop)
				continue
			drop["node"].modulate.a = 0.35 if drop["life"] < 1.0 and int(drop["life"] * 8.0) % 2 == 0 else 1.0
		if drop.get("falling", false):
			drop["node"].position.y += SKY_DROP_FALL_SPEED * delta
			if drop["node"].position.y > GRID_TOP + ROWS * CELL:
				drop["node"].queue_free()
				water_drops.erase(drop)
		else:
			_fly_over_board(drop, delta)

# Krople i nawozy lataja nad plansza, odbijajac sie od jej krawedzi.
func _fly_over_board(drop: Dictionary, delta: float) -> void:
	var min_x := float(GRID_LEFT)
	var max_x := float(GRID_LEFT + COLS * CELL - WATER_DROP_TAP_SIZE)
	var min_y := float(GRID_TOP)
	var max_y := float(GRID_TOP + ROWS * CELL - WATER_DROP_TAP_SIZE)
	var node: Control = drop["node"]
	var pos: Vector2 = node.position + Vector2(drop["vx"], drop["vy"]) * delta
	if pos.x < min_x or pos.x > max_x:
		drop["vx"] *= -1.0
		pos.x = clamp(pos.x, min_x, max_x)
	if pos.y < min_y or pos.y > max_y:
		drop["vy"] *= -1.0
		pos.y = clamp(pos.y, min_y, max_y)
	node.position = pos

# --- Brudna Gabka: po pojawieniu sie "przyciaga" najblizsza wolna kropla wody -
# przebarwia ja na brudno-zielono i powoli sciaga w swoja strone. Gracz moze ja
# jeszcze tapnac i odzyskac, zanim dolatuje do stwora - wtedy znika bez zwrotu wody. ---
func _update_water_theft(delta: float) -> void:
	for e in enemies:
		if not e.get("water_thief", false) or e["hp"] <= 0:
			continue
		var target = e.get("steal_target")
		if target != null and not water_drops.has(target):
			target = null
			e["steal_target"] = null
		if target == null:
			target = _find_unstolen_water_drop(e)
			if target != null:
				target["stolen_by"] = e
				target["visual"].modulate = WATER_DROP_STOLEN_COLOR
				e["steal_target"] = target
		if target == null:
			continue
		var drop_node: Control = target["node"]
		var enemy_center: Vector2 = e["node"].position + e["node"].size / 2
		var drop_center: Vector2 = drop_node.position + drop_node.size / 2
		var to_enemy: Vector2 = enemy_center - drop_center
		if to_enemy.length() <= 6.0:
			water_drops.erase(target)
			drop_node.queue_free()
			e["steal_target"] = null
			continue
		drop_node.position += to_enemy.normalized() * WATER_DROP_STEAL_SPEED * delta

func _find_unstolen_water_drop(e: Dictionary) -> Variant:
	var closest = null
	var closest_dist := INF
	for drop in water_drops:
		if drop["stolen_by"] != null:
			continue
		var d: float = e["node"].position.distance_to(drop["node"].position)
		if d < closest_dist:
			closest_dist = d
			closest = drop
	return closest

func _release_stolen_drop(e: Dictionary) -> void:
	var target = e.get("steal_target")
	if target == null or not water_drops.has(target):
		return
	target["stolen_by"] = null
	target["visual"].modulate = Color(1, 1, 1)
	var angle := randf_range(0.0, TAU)
	target["vx"] = cos(angle) * WATER_DROP_SPEED
	target["vy"] = sin(angle) * WATER_DROP_SPEED

# --- Nawozy: pojawiaja sie same (patrz _setup_fertilizer_waves), lataja nad
# plansza jak krople wody i czekaja na tapniecie ---
func _spawn_fertilizer_drop() -> void:
	var hit_area := Control.new()
	hit_area.size = Vector2(FERTILIZER_TAP_SIZE, FERTILIZER_TAP_SIZE)
	var visual_offset := (FERTILIZER_TAP_SIZE - FERTILIZER_VISUAL_SIZE) / 2
	hit_area.position = Vector2(
		randf_range(GRID_LEFT, GRID_LEFT + COLS * CELL - FERTILIZER_TAP_SIZE),
		randf_range(GRID_TOP, GRID_TOP + ROWS * CELL - FERTILIZER_TAP_SIZE)
	)
	hit_area.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(hit_area)

	var visual := _make_sprite(FERTILIZER_TEXTURE, FERTILIZER_VISUAL_SIZE)
	visual.position = Vector2(visual_offset, visual_offset)
	hit_area.add_child(visual)

	var angle := randf_range(0.0, TAU)
	var drop := {"id": _new_entity_id(), "node": hit_area, "vx": cos(angle) * WATER_DROP_SPEED, "vy": sin(angle) * WATER_DROP_SPEED}
	hit_area.gui_input.connect(_on_fertilizer_drop_gui_input.bind(drop))
	fertilizer_drops.append(drop)

func _on_fertilizer_drop_gui_input(event: InputEvent, drop: Dictionary) -> void:
	if not _is_tap_press(event):
		return
	_collect_fertilizer_drop(drop)

func _collect_fertilizer_drop(drop: Dictionary) -> void:
	if not fertilizer_drops.has(drop):
		return
	if fertilizer >= _fertilizer_limit():
		message_label.text = _fertilizer_full_message()
		return
	fertilizer += 1
	drop["node"].queue_free()
	fertilizer_drops.erase(drop)
	GameState.record_bingo("fertilizer")
	_update_hud()

func _update_fertilizer_drops(delta: float) -> void:
	for drop in fertilizer_drops:
		_fly_over_board(drop, delta)

# --- Paski zycia: widoczne tylko podczas ataku ---
func _add_health_bar(parent_node: Control, width: int) -> Dictionary:
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.1, 0.1, 0.8)
	bg.position = Vector2(0, -12)
	bg.size = Vector2(width, HEALTH_BAR_HEIGHT)
	bg.visible = false
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent_node.add_child(bg)

	var fg := ColorRect.new()
	fg.color = Color(0.2, 0.85, 0.3)
	fg.position = Vector2(0, -12)
	fg.size = Vector2(width, HEALTH_BAR_HEIGHT)
	fg.visible = false
	fg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent_node.add_child(fg)

	return {"bg": bg, "fg": fg, "width": width}

func _flash_health_bar(entity: Dictionary) -> void:
	entity["hurt_timer"] = 0.0
	var bar = entity["bar"]
	var ratio: float = clamp(float(entity["hp"]) / float(entity["max_hp"]), 0.0, 1.0)
	bar["bg"].visible = true
	bar["fg"].visible = true
	bar["fg"].size.x = bar["width"] * ratio
	bar["fg"].color = Color(0.85, 0.2, 0.2) if ratio < 0.34 else (Color(0.9, 0.8, 0.2) if ratio < 0.7 else Color(0.2, 0.85, 0.3))

func _update_health_bars(delta: float) -> void:
	for plant in plants:
		plant["hurt_timer"] += delta
		if plant["hurt_timer"] > HEALTH_BAR_HIDE_DELAY:
			plant["bar"]["bg"].visible = false
			plant["bar"]["fg"].visible = false
	for e in enemies + junk_piles.values():
		e["hurt_timer"] += delta
		if e["hurt_timer"] > HEALTH_BAR_HIDE_DELAY:
			e["bar"]["bg"].visible = false
			e["bar"]["fg"].visible = false

func _make_sprite(texture_path: String, target_size: int) -> TextureRect:
	var node := TextureRect.new()
	node.texture = PlantData.load_texture(texture_path)
	# Kolejnosc ma znaczenie: expand_mode/stretch_mode musza byc ustawione
	# PRZED size, inaczej Control chwilowo liczy minimalny rozmiar na
	# podstawie natywnej rozdzielczosci tekstury i "zatrzaskuje" node na tym
	# duzym rozmiarze, zanim zdazymy powiedziec mu, zeby ja ignorowal.
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.size = Vector2(target_size, target_size)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Wysrodkowany pivot, zeby skalowanie/obrot w animacjach (runda C) dzialy
	# sie wokol srodka sprite'a, a nie lewego gornego rogu.
	node.pivot_offset = node.size / 2.0
	return node

# --- Tasma roslin: pasek jest pusty, co jakis czas dochodzi losowa roslina (takze
# jeszcze nieodblokowana). Pelny pasek czeka, az gracz zwolni miejsce. ---
func _update_belt(delta: float) -> void:
	belt_timer -= delta
	if belt_timer > 0.0 or belt_items.size() >= GameState.MAX_LOADOUT:
		return
	belt_timer = randf_range(BELT_MIN_INTERVAL, BELT_MAX_INTERVAL)
	belt_items.append(_next_belt_plant())
	_rebuild_belt_tiles()
	# Nowa roslina wjezdza od dolu ekranu.
	var new_tile: Button = plant_tiles.back()["button"]
	var target_y := new_tile.position.y
	new_tile.position.y = VIEWPORT_HEIGHT
	new_tile.create_tween().tween_property(new_tile, "position:y", target_y, 0.4).set_trans(Tween.TRANS_SINE)
	_update_hud()

# Bez Kaktusow (woda nie jest tu potrzebna), a Pnacza tylko gdy jest na czym je sadzic.
func _random_belt_plant() -> int:
	var pool := []
	for i in range(PLANT_TYPES.size()):
		var role: String = PLANT_TYPES[i]["role"]
		if role == "generator" or (role == "vines" and junk_piles.is_empty()):
			continue
		# Rosliny sezonowe tylko w swoim miesiacu.
		if PlantData.is_seasonal(i) and not GameState._deck_candidate_season(i):
			continue
		pool.append(i)
	return pool.pick_random()

func _rebuild_belt_tiles() -> void:
	for tile in plant_tiles:
		tile["button"].queue_free()
	plant_tiles.clear()
	for i in range(belt_items.size()):
		var plant_idx: int = belt_items[i]
		var tile := _build_tile(_sidebar_tiles_top() + i * (tile_height + tile_gap), PLANT_TYPES[plant_idx]["texture"])
		tile["plant_idx"] = plant_idx
		var shade := ColorRect.new()
		shade.size = Vector2(TILE_WIDTH, 0)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile["button"].add_child(shade)
		tile["cooldown_shade"] = shade
		tile["button"].pressed.connect(_on_belt_tile_pressed.bind(i))
		plant_tiles.append(tile)

func _on_belt_tile_pressed(slot: int) -> void:
	if game_over:
		return
	var deselect: bool = belt_slot == slot and selected_plant_type >= 0
	belt_slot = -1 if deselect else slot
	selected_plant_type = -1 if deselect else belt_items[slot]
	fertilizer_mode = false
	remove_mode = false
	message_label.text = ""
	_update_hud()

# Tasma z podgladem bierze rosline z kolejki widocznej pod plansza.
func _next_belt_plant() -> int:
	if belt_queue.is_empty():
		return _random_belt_plant()
	var next: int = belt_queue.pop_front()["plant"]
	belt_queue.append({"plant": _random_belt_plant(), "swapped": false})
	_rebuild_belt_preview()
	return next

func _rebuild_belt_preview() -> void:
	for child in belt_preview_layer.get_children():
		child.queue_free()
	var swap_note := Label.new()
	swap_note.text = Lang.f("swap_for_coins", [event_rules["preview_swap_cost"]])
	swap_note.position = Vector2(GRID_LEFT + 110 + BELT_PREVIEW_SIZE * (BELT_PREVIEW_TILE + 10) + 6, BELT_PREVIEW_Y)
	swap_note.size = Vector2(200, BELT_PREVIEW_TILE)
	swap_note.visible = GameState.event_swap_credits <= 0
	swap_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	swap_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	swap_note.add_theme_font_size_override("font_size", 15)
	swap_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	belt_preview_layer.add_child(swap_note)
	for i in range(belt_queue.size()):
		var entry: Dictionary = belt_queue[i]
		var btn := Button.new()
		btn.position = Vector2(GRID_LEFT + 110 + i * (BELT_PREVIEW_TILE + 10), BELT_PREVIEW_Y)
		btn.size = Vector2(BELT_PREVIEW_TILE, BELT_PREVIEW_TILE)
		btn.focus_mode = Control.FOCUS_NONE
		UiIcons.style_tile_button(btn, TILE_BG_COLOR, 10)
		btn.disabled = entry["swapped"]
		var icon := _make_sprite(PLANT_TYPES[entry["plant"]]["texture"], int(BELT_PREVIEW_TILE - 12))
		icon.position = Vector2(6, 6)
		btn.add_child(icon)
		btn.pressed.connect(_on_preview_pressed.bind(i))
		belt_preview_layer.add_child(btn)

# Kazda rosline z podgladu mozna raz wymienic za roslimonety.
func _on_preview_pressed(i: int) -> void:
	if game_over:
		return
	if not GameState.use_swap_credit() and not GameState.spend_coins(event_rules["preview_swap_cost"]):
		message_label.text = Lang.t("too_few_coins")
		return
	belt_queue[i] = {"plant": _random_belt_plant(), "swapped": true}
	_rebuild_belt_preview()

# --- Wydarzenia: przygotowanie etapu ---
func _setup_event() -> void:
	for help_item in help_types:
		match help_item:
			"start_water":
				water += HELP_START_WATER
			"start_fertilizer":
				fertilizer = 1
			"shield":
				shield_left = 1
			"lantern":
				lantern_pending = true
				message_label.text = Lang.t("lantern_hint")
			"belt_vines":
				belt_items.append(_plant_index("vines"))
			"belt_frost":
				belt_items.append(_plant_index("freeze"))
			"free_bomb":
				_build_free_plant_button(_plant_index("bomb"))
			"fog_blow":
				_build_fog_blow_button()
	if event_rules.get("darkness", false) or event_rules.get("fog", false):
		_build_cover()
	if event_rules.has("clean_piles"):
		for i in range(event_rules["clean_piles"][GameState.event_stage]):
			_spawn_junk_pile()
		message_label.text = Lang.t("destroy_all_piles")
	if event_rules.get("time_race", false):
		race_total = _race_time() + (HELP_EXTRA_TIME if help_types.has("extra_time") else 0.0)
		race_left = race_total
		kills_label.visible = true
	if event_rules.get("coin_hunt", false):
		kills_label.visible = true
	if event_rules.get("belt_preview", false):
		belt_preview_layer = Control.new()
		belt_preview_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(belt_preview_layer)
		for i in range(BELT_PREVIEW_SIZE):
			belt_queue.append({"plant": _random_belt_plant(), "swapped": false})
		_rebuild_belt_preview()
		var caption := Label.new()
		caption.text = Lang.t("next_plants")
		caption.position = Vector2(GRID_LEFT, BELT_PREVIEW_Y + 20)
		caption.add_theme_font_size_override("font_size", 20)
		add_child(caption)
	if belt and not belt_items.is_empty():
		_rebuild_belt_tiles()
	_update_hud()

func _plant_index(role: String) -> int:
	for i in range(PlantData.TYPES.size()):
		if PlantData.TYPES[i]["role"] == role:
			return i
	return 0

func _build_free_plant_button(plant_idx: int) -> void:
	free_plant_button = Button.new()
	free_plant_button.position = Vector2(SIDEBAR_X + 170, SIDEBAR_TOP - 8)
	free_plant_button.size = Vector2(64, 56)
	free_plant_button.focus_mode = Control.FOCUS_NONE
	UiIcons.style_button(free_plant_button, Color(0.85, 0.7, 0.15), 10)
	var icon := _make_sprite(PLANT_TYPES[plant_idx]["texture"], 48)
	icon.position = Vector2(8, 4)
	free_plant_button.add_child(icon)
	free_plant_button.pressed.connect(func():
		selected_plant_type = plant_idx
		free_plant_selected = true
		fertilizer_mode = false
		remove_mode = false
		message_label.text = Lang.f("free_plant_tap", [PlantData.name_of(plant_idx)])
		_update_hud())
	add_child(free_plant_button)

func _build_fog_blow_button() -> void:
	var x := GRID_LEFT + COLS * CELL - PAUSE_BTN_WIDTH - TOP_BTN_GAP * 2 - EXIT_BTN_WIDTH - 130.0
	fog_blow_button = _make_top_button(Vector2(x, 2), Vector2(130, TOP_BTN_HEIGHT))
	fog_blow_button.text = Lang.t("gust_button")
	fog_blow_button.add_theme_font_size_override("font_size", 20)
	fog_blow_button.pressed.connect(func():
		fog_blow_left = FOG_BLOW_TIME
		fog_blow_button.queue_free()
		fog_blow_button = null)

func _build_cover() -> void:
	var darkness: bool = event_rules.get("darkness", false)
	for c in range(COLS):
		var column := []
		for r in range(ROWS):
			var rect: Control = null if darkness else UiIcons.fog_tile(CELL)
			if rect == null:
				rect = ColorRect.new()
				rect.color = COVER_COLOR if darkness else FOG_COLOR
			rect.position = Vector2(GRID_LEFT + c * CELL, GRID_TOP + r * CELL)
			rect.size = Vector2(CELL, CELL)
			rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(rect)
			column.append(rect)
		cover_cells.append(column)

# Limit czasu Wyscigu: tyle, ile trwa wypuszczenie wszystkich wrogow, plus zapas.
func _race_time() -> float:
	var total := RACE_SPARE_TIME
	for i in range(waves.size()):
		var size: int = waves[i].size() * (2 if i >= 2 else 1)
		total += size * SPAWN_INTERVAL + BETWEEN_WAVES_TIME
	if _current_level().get("boss", -1) >= 0:
		total += RACE_BOSS_TIME
	return total

func _race_stars() -> int:
	var part := race_left / race_total
	if part >= RACE_THREE_STARS:
		return 3
	return 2 if part >= RACE_TWO_STARS else 1

# --- Wydarzenia: co klatke ---
func _update_event(delta: float) -> void:
	if event_rules.get("sky_drops", false):
		_update_sky_drops(delta)
	if event_rules.has("fertilizer_every"):
		fertilizer_event_timer -= delta
		if fertilizer_event_timer <= 0.0:
			fertilizer_event_timer = event_rules["fertilizer_every"]
			_spawn_fertilizer_drop()
	if event_rules.get("fog", false):
		_update_fog(delta)
	if not cover_cells.is_empty():
		_update_cover()
	if not coin_drops.is_empty():
		_update_coin_drops(delta)
	if event_rules.get("coin_hunt", false):
		kills_label.text = Lang.f("coins_count", [GameState.event_hunt_coins])
	if event_rules.get("time_race", false):
		race_left -= delta
		kills_label.text = Lang.f("time_left_s", [ceili(max(race_left, 0.0))])
		if race_left <= 0.0:
			_lose_game(Lang.t("time_up"))

# Krople spadaja coraz rzadziej i przepadaja, gdy mina dol planszy.
func _update_sky_drops(delta: float) -> void:
	sky_drop_timer -= delta
	if sky_drop_timer <= 0.0:
		sky_drop_timer = min(SKY_DROP_FIRST_INTERVAL + current_wave * SKY_DROP_INTERVAL_PER_WAVE, SKY_DROP_MAX_INTERVAL)
		var x := randf_range(GRID_LEFT, GRID_LEFT + COLS * CELL - WATER_DROP_TAP_SIZE)
		_spawn_water_drop(Vector2(x, GRID_TOP), SKY_DROP_VALUE)
		var drop: Dictionary = water_drops.back()
		drop["falling"] = true
		drop["node"].position = Vector2(x, GRID_TOP - WATER_DROP_TAP_SIZE / 2.0)

func _update_fog(delta: float) -> void:
	fog_blow_left = max(0.0, fog_blow_left - delta)
	fog_phase_left -= delta
	if fog_phase_left <= 0.0:
		fog_on = not fog_on
		fog_phase_left = FOG_ON_TIME if fog_on else FOG_OFF_TIME

# Rzad rozswietlony przez swietliki (Najkrotsza noc), -1 = brak.
func modes_lit_row() -> int:
	var row = modes.get("lit_row") if modes != null else null
	return int(row) if row != null else -1

func _is_covered(col: int, row: int, lit: Dictionary) -> bool:
	if event_rules.get("darkness", false):
		return row != lantern_row and modes_lit_row() != row and not lit.has(_cell_key(col, row))
	return fog_on and fog_blow_left <= 0.0 and col >= FOG_FIRST_COL

func _update_cover() -> void:
	var lit := {}
	for plant in plants:
		for c in range(plant["col"] - 1, plant["col"] + 2):
			for r in range(plant["row"] - 1, plant["row"] + 2):
				lit[_cell_key(c, r)] = true
	for c in range(COLS):
		for r in range(ROWS):
			cover_cells[c][r].visible = _is_covered(c, r, lit)
	for e in enemies:
		var col := clampi(int((e["x"] - GRID_LEFT) / CELL), 0, COLS - 1)
		e["node"].visible = not e.has("away") and not _is_covered(col, e["row"], lit)
	for pile in junk_piles.values():
		pile["node"].visible = not _is_covered(pile["col"], pile["row"], lit)

# Lowy: moneta wypada z pokonanego wroga, lata nad plansza i po chwili znika.
func _spawn_coin_drop(origin: Vector2) -> void:
	var hit_area := Control.new()
	hit_area.size = Vector2(FERTILIZER_TAP_SIZE, FERTILIZER_TAP_SIZE)
	hit_area.position = Vector2(
		clamp(origin.x, GRID_LEFT, GRID_LEFT + COLS * CELL - FERTILIZER_TAP_SIZE),
		clamp(origin.y, GRID_TOP, GRID_TOP + ROWS * CELL - FERTILIZER_TAP_SIZE)
	)
	hit_area.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(hit_area)
	var visual := UiIcons.plant_coin(COIN_DROP_VISUAL_SIZE)
	visual.position = Vector2.ONE * (FERTILIZER_TAP_SIZE - COIN_DROP_VISUAL_SIZE) / 2.0
	hit_area.add_child(visual)
	var angle := randf_range(0.0, TAU)
	var drop := {"node": hit_area, "vx": cos(angle) * WATER_DROP_SPEED, "vy": sin(angle) * WATER_DROP_SPEED, "life": COIN_DROP_LIFE}
	hit_area.gui_input.connect(func(event: InputEvent):
		if _is_tap_press(event) and coin_drops.has(drop):
			_collect_coin_drop(drop))
	coin_drops.append(drop)

func _collect_coin_drop(drop: Dictionary) -> void:
	var saplings := GameState.add_hunt_coins(EventData.HUNT_COIN_VALUE)
	if saplings > 0:
		message_label.text = Lang.f("threshold_reached", [saplings])
	drop["node"].queue_free()
	coin_drops.erase(drop)

func _update_coin_drops(delta: float) -> void:
	for drop in coin_drops.duplicate():
		_fly_over_board(drop, delta)
		drop["life"] -= delta
		if drop["life"] <= 0.0:
			drop["node"].queue_free()
			coin_drops.erase(drop)

# --- Gra zespolowa ---
func _setup_team() -> void:
	NetSession.session_lost.connect(_on_team_session_lost)
	if is_guest:
		NetSession.snapshot_received.connect(_apply_snapshot)
		NetSession.event_received.connect(_on_team_event)
		NetSession.action_error_received.connect(func(text: String): message_label.text = text)
		NetSession.place_confirmed.connect(_on_place_confirmed)
		NetSession.game_over_received.connect(_on_team_game_over)
		NetSession.notify_guest_in_game()
	else:
		NetSession.action_received.connect(_on_guest_action)

func _new_entity_id() -> int:
	next_entity_id += 1
	return next_entity_id

# Komunikat o przebiegu gry (fale, bossowie) - widza go obaj gracze. Podpowiedzi
# typu "To pole jest zajete" trafiaja tylko do gracza, ktory je wywolal.
func _announce(text: String) -> void:
	message_label.text = text
	if team:
		NetSession.send_event("message", [text])

func _on_team_session_lost() -> void:
	if game_over:
		NetSession.notice = ""
		return
	game_over = true
	_close_pause_layer()
	_hide_top_buttons()
	message_label.text = NetSession.notice
	NetSession.notice = ""
	_show_end_buttons()

# --- Host: stan planszy dla goscia i wykonywanie jego akcji ---
func _update_snapshot(delta: float) -> void:
	snapshot_timer -= delta
	if snapshot_timer <= 0.0:
		snapshot_timer = TEAM_SNAPSHOT_INTERVAL
		NetSession.send_snapshot(_build_snapshot())

func _build_snapshot() -> Dictionary:
	var enemy_rows := []
	var boss := []
	for e in enemies:
		var kind: int = -1 - e["boss_type_idx"] if e["is_boss"] else e["type_idx"]
		enemy_rows.append([e["id"], kind, e["node"].position, e["node"].rotation, e["hp"], e["max_hp"], e["node"].modulate])
		if e["is_boss"] and boss.is_empty():
			boss = [boss_name_label.text, float(e["hp"]) / float(e["max_hp"])]
	var plant_rows := []
	for p in plants:
		plant_rows.append([p["id"], p["type_idx"], p["node"].position, p["hp"], p["max_hp"], p["boosted"]])
	var shot_rows := []
	for s in projectiles + homing_projectiles:
		shot_rows.append([s["id"], s["node"].position, s["node"].rotation, s["node"].get_meta("pcolor", Color(1, 1, 1)), int(s["node"].size.x), s["node"].get_meta("pshape", "")])
	var pile_rows := []
	for pile in junk_piles.values():
		pile_rows.append([_cell_key(pile["col"], pile["row"]), pile["node"].position, pile["hp"], pile["max_hp"]])
	var water_rows := []
	for d in water_drops:
		water_rows.append([d["id"], d["node"].position, d["stolen_by"] != null])
	var fertilizer_rows := []
	for d in fertilizer_drops:
		fertilizer_rows.append([d["id"], d["node"].position])
	return {
		"water": water, "fertilizer": fertilizer, "wave": current_wave, "boss": boss,
		"enemies": enemy_rows, "plants": plant_rows, "shots": shot_rows, "piles": pile_rows,
		"water_drops": water_rows, "fertilizer_drops": fertilizer_rows,
	}

func _on_guest_action(kind: String, args: Array) -> void:
	if game_over:
		return
	match kind:
		"place":
			if _is_valid_cell(args, 1) and args[0] is int and args[0] >= 0 and args[0] < PLANT_TYPES.size():
				if guest_cooldowns.has(args[0]):
					NetSession.send_action_error(Lang.t("plant_recharging"))
					return
				var guest_power := clampf(float(args[3]), 1.0, GameState.max_plant_power()) if args.size() > 3 else 1.0
				var error := _place_plant(args[0], args[1], args[2], guest_power)
				if error == "":
					guest_cooldowns[args[0]] = PLANT_TYPES[args[0]]["recharge"] / guest_power
					NetSession.send_place_confirmed(args[0])
				else:
					NetSession.send_action_error(error)
				_update_hud()
		"remove":
			if _is_valid_cell(args, 0):
				if grid_occupancy[args[0]][args[1]] == null:
					NetSession.send_action_error(Lang.t("no_plant_here"))
				else:
					_remove_plant(grid_occupancy[args[0]][args[1]])
		"fertilizer":
			if _is_valid_cell(args, 0) and fertilizer > 0:
				if grid_occupancy[args[0]][args[1]] == null:
					NetSession.send_action_error(Lang.t("no_plant_here"))
				else:
					_apply_fertilizer(grid_occupancy[args[0]][args[1]])
					_update_hud()
		"water":
			for d in water_drops:
				if not args.is_empty() and d["id"] == args[0]:
					_collect_water_drop(d)
					break
		"fertilizer_drop":
			if fertilizer >= _fertilizer_limit():
				NetSession.send_action_error(_fertilizer_full_message())
				return
			for d in fertilizer_drops:
				if not args.is_empty() and d["id"] == args[0]:
					_collect_fertilizer_drop(d)
					break

func _is_valid_cell(args: Array, offset: int) -> bool:
	if args.size() < offset + 2 or not (args[offset] is int) or not (args[offset + 1] is int):
		return false
	return args[offset] >= 0 and args[offset] < COLS and args[offset + 1] >= 0 and args[offset + 1] < ROWS

# --- Gosc: akcje ida do hosta, a plansza jest rysowana ze stanu od niego ---
func _guest_tile_tap(col: int, row: int) -> void:
	if remove_mode:
		NetSession.send_action("remove", [col, row])
		remove_mode = false
	elif fertilizer_mode:
		NetSession.send_action("fertilizer", [col, row])
		fertilizer_mode = false
	elif selected_plant_type < 0:
		message_label.text = Lang.t("choose_plant_first")
		return
	else:
		NetSession.send_action("place", [selected_plant_type, col, row, GameState.plant_power(selected_plant_type)])
		selected_plant_type = -1
	message_label.text = ""
	_update_hud()

func _on_place_confirmed(plant_idx: int) -> void:
	plant_cooldowns[plant_idx] = _recharge_time(plant_idx)

func _on_team_event(kind: String, args: Array) -> void:
	match kind:
		"message":
			message_label.text = args[0]
		"bomb":
			_spawn_bomb_explosion(args[0], args[1])
		"gust":
			_spawn_gust_cloud(args[0], args[1])

func _on_team_game_over(won: bool, enemy_texture: String) -> void:
	if won:
		# Ostatni stan planszy moze nie zdazyc dojsc, a wszyscy wrogowie sa juz pokonani.
		for key in net_views.keys():
			if key.begins_with("e"):
				net_views[key]["node"].queue_free()
				net_views.erase(key)
		_apply_boss_bar([])
		_win_game()
	else:
		if enemy_texture.begins_with("res://assets/"):
			last_enemy_texture = enemy_texture
		_lose_game()

func _apply_snapshot(s: Dictionary) -> void:
	if game_over:
		return
	var seen := {}
	for row in s["enemies"]:
		var key := "e%d" % row[0]
		seen[key] = true
		var view: Dictionary = net_views.get(key, {})
		if view.is_empty():
			view = _make_enemy_view(key, row[1], row[2])
		view["target"] = row[2]
		view["node"].rotation = row[3]
		view["node"].modulate = row[6]
		_update_view_hp(view, row[4], row[5])
	for row in s["plants"]:
		var key := "p%d" % row[0]
		seen[key] = true
		var view: Dictionary = net_views.get(key, {})
		if view.is_empty():
			view = _make_plant_view(key, row[1], row[2])
		view["target"] = row[2]
		view["ring"].visible = row[5]
		_update_view_hp(view, row[3], row[4])
	for row in s["shots"]:
		var key := "s%d" % row[0]
		seen[key] = true
		var view: Dictionary = net_views.get(key, {})
		if view.is_empty():
			view = _add_view(key, _make_projectile_node(row[3], row[4], row[5] if row.size() > 5 else ""), row[1])
		view["target"] = row[1]
		view["node"].rotation = row[2]
	for row in s["piles"]:
		var key := "j" + str(row[0])
		seen[key] = true
		var view: Dictionary = net_views.get(key, {})
		if view.is_empty():
			var node := _make_sprite(JUNK_PILE_TEXTURE, CELL - 16)
			view = _add_view(key, node, row[1])
			view["bar"] = _add_health_bar(node, CELL - 16)
		_update_view_hp(view, row[2], row[3])
	for row in s["water_drops"]:
		var key := "w%d" % row[0]
		seen[key] = true
		var view: Dictionary = net_views.get(key, {})
		if view.is_empty():
			view = _make_drop_view(key, row[1], WATER_DROP_TEXTURE, WATER_DROP_VISUAL_SIZE, WATER_DROP_TAP_SIZE, "water", row[0])
		view["target"] = row[1]
		view["visual"].modulate = WATER_DROP_STOLEN_COLOR if row[2] else Color(1, 1, 1)
	for row in s["fertilizer_drops"]:
		var key := "f%d" % row[0]
		seen[key] = true
		var view: Dictionary = net_views.get(key, {})
		if view.is_empty():
			view = _make_drop_view(key, row[1], FERTILIZER_TEXTURE, FERTILIZER_VISUAL_SIZE, FERTILIZER_TAP_SIZE, "fertilizer_drop", row[0])
		view["target"] = row[1]
	for key in net_views.keys():
		if not seen.has(key):
			net_views[key]["node"].queue_free()
			net_views.erase(key)

	var hud_changed: bool = water != s["water"] or fertilizer != s["fertilizer"] or current_wave != s["wave"]
	water = s["water"]
	fertilizer = s["fertilizer"]
	current_wave = s["wave"]
	if hud_changed:
		_update_hud()
	_apply_boss_bar(s["boss"])

func _add_view(key: String, node: Control, pos: Vector2) -> Dictionary:
	node.position = pos
	add_child(node)
	var view := {"node": node, "target": pos}
	net_views[key] = view
	return view

func _make_enemy_view(key: String, kind: int, pos: Vector2) -> Dictionary:
	var is_boss := kind < 0
	var texture: String = BOSS_TYPES[-1 - kind]["texture"] if is_boss else ENEMY_TYPES[kind]["texture"]
	var size: int = CELL - 4 if is_boss else CELL - 16
	var node := _make_sprite(texture, size)
	var view := _add_view(key, node, pos)
	view["bar"] = _add_health_bar(node, size)
	return view

func _make_plant_view(key: String, type_idx: int, pos: Vector2) -> Dictionary:
	var node := _make_sprite(PLANT_TYPES[type_idx]["texture"], CELL - 16)
	var view := _add_view(key, node, pos)
	view["bar"] = _add_health_bar(node, CELL - 16)
	var ring := _make_sprite(BOOST_RING_TEXTURE, CELL)
	ring.position = Vector2(-8, -8)
	node.add_child(ring)
	view["ring"] = ring
	return view

# Kropla u goscia: po tapnieciu od razu znika, a host zbiera ja u siebie.
func _make_drop_view(key: String, pos: Vector2, texture: String, visual_size: int, tap_size: int, action: String, id: int) -> Dictionary:
	var hit_area := Control.new()
	hit_area.size = Vector2(tap_size, tap_size)
	hit_area.mouse_filter = Control.MOUSE_FILTER_STOP
	var visual := _make_sprite(texture, visual_size)
	visual.position = Vector2.ONE * (tap_size - visual_size) / 2.0
	hit_area.add_child(visual)
	hit_area.gui_input.connect(func(event: InputEvent):
		if _is_tap_press(event) and hit_area.visible:
			if action == "fertilizer_drop" and fertilizer >= _fertilizer_limit():
				message_label.text = _fertilizer_full_message()
				return
			hit_area.visible = false
			NetSession.send_action(action, [id]))
	var view := _add_view(key, hit_area, pos)
	view["visual"] = visual
	return view

# Pasek zycia rysujemy tak jak u hosta: pokazuje sie przy utracie HP.
func _update_view_hp(view: Dictionary, hp: float, max_hp: float) -> void:
	var hurt: bool = view.has("hp") and hp < view["hp"]
	view["hp"] = hp
	view["max_hp"] = max_hp
	if not view.has("hurt_timer"):
		view["hurt_timer"] = HEALTH_BAR_HIDE_DELAY + 1.0
	if hurt:
		_flash_health_bar(view)

func _update_guest_view(delta: float) -> void:
	var weight := 1.0 - exp(-TEAM_VIEW_SMOOTHING * delta)
	for view in net_views.values():
		view["node"].position = view["node"].position.lerp(view["target"], weight)
		if view.has("hurt_timer"):
			view["hurt_timer"] += delta
			if view["hurt_timer"] > HEALTH_BAR_HIDE_DELAY:
				view["bar"]["bg"].visible = false
				view["bar"]["fg"].visible = false

func _apply_boss_bar(boss: Array) -> void:
	var alive := not boss.is_empty()
	boss_name_label.visible = alive
	boss_bar_bg.visible = alive
	boss_bar_fg.visible = alive
	if alive:
		boss_name_label.text = boss[0]
		boss_bar_fg.size.x = 300 * clampf(boss[1], 0.0, 1.0)

# --- Koniec gry ---
func _check_win_condition() -> void:
	if endless:
		return
	if event_rules.has("clean_piles"):
		if junk_piles.is_empty():
			_win_game()
		return
	if current_wave < waves.size():
		return
	if not enemies.is_empty() or wave_in_progress:
		return
	var boss_idx: int = _current_level().get("boss", -1)
	if boss_idx >= 0 and not boss_spawned:
		return
	_win_game()

func _lose_game(reason := "") -> void:
	if game_over:
		return
	game_over = true
	_hide_duel_view()
	if reason == "":
		reason = Lang.t("lose_reason_house")
	# Przegrana bez wroga w domu (czas, stracona roslina): ogolny smieciostwor.
	if last_enemy_texture == "":
		last_enemy_texture = ENEMY_TYPES[0]["texture"]
	if team and not is_guest:
		NetSession.send_game_over(false, last_enemy_texture)
	if duel:
		NetSession.send_duel_lost()
	_hide_top_buttons()
	message_label.text = Lang.t("lose_message")

	# Ten sam przyciemniony ekran co przy wygranej (dawny ColorRect nie przykrywal planszy).
	_open_end_layer()

	var icon := _make_sprite(last_enemy_texture, 320)
	icon.position = Vector2(VIEWPORT_WIDTH / 2.0 - 160, VIEWPORT_HEIGHT / 2.0 - 220)
	icon.scale = Vector2(0.01, 0.01)
	_end_parent().add_child(icon)
	var icon_tw := icon.create_tween()
	icon_tw.tween_property(icon, "scale", Vector2(1, 1), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var lose_label := _end_label(reason, 32, Color(0.95, 0.4, 0.3), VIEWPORT_HEIGHT / 2.0 + 110)
	lose_label.text = reason

	if team or duel:
		_show_rewards(GameState.award_multiplayer_game(duel, false), VIEWPORT_HEIGHT / 2.0 + 170)
	elif endless:
		var new_record := GameState.submit_endless_score(kills)
		var score_text := Lang.f("endless_score", [kills, GameState.endless_best])
		_end_label((Lang.t("new_record") + " " if new_record else "") + score_text, 26, Color(1.0, 0.85, 0.2), VIEWPORT_HEIGHT / 2.0 + 160)
		var reward := GameState.finish_endless_game(kills)
		_show_rewards(reward, VIEWPORT_HEIGHT / 2.0 + 205)
		if reward["rubies"] == 0:
			_end_label(Lang.f("endless_next_goal", [GameState.endless_next_threshold()]), 20, Color(0.9, 0.9, 0.9), VIEWPORT_HEIGHT / 2.0 + 205)
		_update_hud()

	_show_end_buttons()

func _end_label(text: String, font_size: int, color: Color, y: float) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.position = Vector2(VIEWPORT_WIDTH / 2.0 - 450, y)
	label.size = Vector2(900, font_size + 16)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_end_parent().add_child(label)
	return label

# Rodzic elementow ekranu konca gry: warstwa wygranej albo sama scena.
func _end_parent() -> Node:
	return end_layer if end_layer != null else self

# Przyciemnia cala gre (plansze, pasek roslin, napisy) i blokuje tapniecia w nia.
func _open_end_layer() -> void:
	end_layer = CanvasLayer.new()
	end_layer.layer = END_LAYER
	add_child(end_layer)
	var shade := ColorRect.new()
	shade.color = END_SHADE
	shade.position = Vector2.ZERO
	shade.size = Vector2(VIEWPORT_WIDTH, VIEWPORT_HEIGHT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.modulate.a = 0.0
	end_layer.add_child(shade)
	shade.create_tween().tween_property(shade, "modulate:a", 1.0, 0.35)

func _win_game() -> void:
	if game_over:
		return
	game_over = true
	won_game = true
	_hide_duel_view()
	_hide_top_buttons()
	message_label.text = Lang.t("win_message")
	# Gra zespolowa nie posuwa sciezki: gosc moze grac na poziomie, ktorego
	# jeszcze nie ma otwartego.
	if team and not is_guest:
		NetSession.send_game_over(true, "")
	var path_level := not team and not duel and not event_game
	if path_level:
		GameState.complete_level(GameState.current_level_index)
		GameState.record_bingo("win_level")
		if not plant_lost:
			GameState.record_bingo("win_no_loss")

	_open_end_layer()
	_spawn_confetti()
	_end_label(Lang.t("win_title"), 72, Color(1.0, 0.85, 0.2), WIN_TITLE_Y)

	var y := WIN_REWARDS_Y
	if event_game:
		_show_event_reward()
	elif team or duel:
		_show_rewards(GameState.award_multiplayer_game(duel, true), y)
	else:
		# Rubin (i ruch za poziom z bossem) tylko za pierwsze wygranie tego poziomu.
		_show_rewards(GameState.award_level_ruby(GameState.current_level_index), y)
	# W tygodniu albumu wygrana daje naklejke.
	if path_level or event_game:
		_show_sticker(GameState.drop_sticker())

	var delay := get_tree().create_timer(1.5)
	delay.timeout.connect(_show_end_buttons)

func _show_event_reward() -> void:
	var stars: int = _race_stars() if event_rules.get("time_race", false) else 0
	var reward := GameState.complete_event_stage(stars)
	if stars > 0:
		message_label.text = Lang.f("stars_got", [stars])
		_end_label(Lang.f("stars_got", [stars]), 24, Color(1.0, 0.95, 0.7), WIN_TITLE_Y + 96)
	_show_rewards(reward, WIN_REWARDS_Y)
	# Wyzwanie sezonowe: etap 5 odblokowuje roslinke miesiaca.
	if reward.get("plant", -1) >= 0:
		_end_extra(Lang.f("seasonal_plant_got", [PlantData.name_of(reward["plant"])]), UiIcons.plant_icon(reward["plant"], 64), Color(1.0, 0.9, 0.4))

# Rzad nagrod na ekranie konca gry: rubiny, roslimonety, ruchy i sadzonki.
func _show_rewards(reward: Dictionary, y: float) -> void:
	var items := []
	if reward.get("rubies", 0) > 0:
		items.append(["+%d" % reward["rubies"], UiIcons.ruby(64)])
	if reward.get("coins", 0) > 0:
		items.append(["+%d" % reward["coins"], UiIcons.plant_coin(64)])
	if reward.get("moves", 0) > 0:
		items.append(["+%d" % reward["moves"], UiIcons.match_move(64)])
	if reward.get("saplings", 0) > 0:
		items.append(["+%d" % reward["saplings"], UiIcons.sapling(64)])
	var width := 160.0 + 40.0 * 2
	var start_x := VIEWPORT_WIDTH / 2.0 - (items.size() * width) / 2.0
	for i in range(items.size()):
		_show_ruby_reward(Vector2(start_x + i * width, y), 64, false, items[i][0], items[i][1])

func _show_sticker(sticker: String) -> void:
	if sticker == "":
		return
	_end_extra(Lang.f("sticker_got", [Stickers.title(sticker)]), Stickers.icon(sticker, 56), Color(1.0, 0.95, 0.7))

# Dodatkowa nagroda pod rzedem nagrod (roslinka miesiaca, naklejka): napis i ikona.
# Dwie naraz stoja obok siebie, kazda w swojej polowie ekranu.
var end_extras: Array = []
const WIN_TITLE_Y := 120.0
const WIN_REWARDS_Y := 270.0
const WIN_EXTRA_Y := 370.0

func _end_extra(text: String, icon: Control, color: Color) -> void:
	var label := _end_label(text, 22, color, WIN_EXTRA_Y)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_end_parent().add_child(icon)
	end_extras.append([label, icon])
	var n := end_extras.size()
	var slot_w: float = VIEWPORT_WIDTH / float(n)
	for i in range(n):
		var l: Label = end_extras[i][0]
		var ic: Control = end_extras[i][1]
		var cx: float = slot_w * (i + 0.5)
		l.size = Vector2(min(900.0, slot_w - 40.0), 60)
		l.position = Vector2(cx - l.size.x / 2.0, WIN_EXTRA_Y)
		ic.position = Vector2(cx - ic.size.x / 2.0, WIN_EXTRA_Y + 64)

# --- Pojedynek ze znajomym ---
# Kazdy pokonany wrog idzie do znajomego jako zwykly smieciostwor, a co 10. jako
# Kartonowy Golem. Kto pierwszy wpusci smieci do domu, przegrywa.
const DUEL_BIG_EVERY := 10

func _setup_duel() -> void:
	NetSession.session_lost.connect(_on_team_session_lost)
	NetSession.duel_enemy_received.connect(func(type_idx: int):
		if not game_over:
			_spawn_enemy(clampi(type_idx, 0, ENEMY_TYPES.size() - 1), randi_range(0, ROWS - 1))
			message_label.text = Lang.t("duel_enemy_came"))
	NetSession.duel_lost_received.connect(func():
		if not game_over:
			message_label.text = Lang.t("duel_friend_lost")
			_win_game())
	NetSession.duel_view_received.connect(_on_duel_view)
	NetSession.session_lost.connect(func(): duel_view.visible = false)
	_build_duel_view()
	kills_label.visible = true

# --- Pojedynek: podglad planszy znajomego na dole ekranu (tylko do ogladania) ---
func _build_duel_view() -> void:
	var board_size := Vector2(COLS * CELL, ROWS * CELL) * DUEL_VIEW_SCALE
	duel_view = Control.new()
	duel_view.size = board_size + Vector2(0, DUEL_VIEW_HEADER)
	duel_view.position = Vector2(GRID_LEFT + (COLS * CELL - board_size.x) / 2.0, VIEWPORT_HEIGHT - duel_view.size.y - 4.0)
	duel_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(duel_view)
	var frame := ColorRect.new()
	frame.color = Color(0, 0, 0, 0.6)
	frame.position = Vector2(-4, -3)
	frame.size = duel_view.size + Vector2(8, 7)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	duel_view.add_child(frame)
	var title := Label.new()
	title.text = Lang.t("duel_friend_view")
	title.add_theme_font_size_override("font_size", 13)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	duel_view.add_child(title)
	duel_view_water = Label.new()
	duel_view_water.position = Vector2(board_size.x - 62, 0)
	duel_view_water.size = Vector2(44, DUEL_VIEW_HEADER)
	duel_view_water.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	duel_view_water.add_theme_font_size_override("font_size", 13)
	duel_view_water.mouse_filter = Control.MOUSE_FILTER_IGNORE
	duel_view.add_child(duel_view_water)
	var drop := _make_sprite(WATER_DROP_TEXTURE, 16)
	drop.position = Vector2(board_size.x - 18, 3)
	duel_view.add_child(drop)
	var board := ColorRect.new()
	board.color = Color(0.22, 0.4, 0.2)
	board.position = Vector2(0, DUEL_VIEW_HEADER)
	board.size = board_size
	board.clip_contents = true
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	duel_view.add_child(board)
	duel_view_units = board
	duel_view.visible = false

# Wysyla uproszczony stan swojej planszy: rodzaj i pole roslin oraz rodzaj,
# polozenie i rzad wrogow (bez pasokow zycia i animacji).
func _update_duel_view(delta: float) -> void:
	duel_view_timer -= delta
	if duel_view_timer > 0.0:
		return
	duel_view_timer = DUEL_VIEW_INTERVAL
	var plant_rows := []
	for p in plants:
		plant_rows.append([p["type_idx"], p["col"], p["row"]])
	var enemy_rows := []
	for e in enemies:
		enemy_rows.append([-1 - e["boss_type_idx"] if e["is_boss"] else e["type_idx"], int(e["x"] - GRID_LEFT), e["row"]])
	NetSession.send_duel_view({"w": water, "p": plant_rows, "e": enemy_rows})

func _on_duel_view(data: Dictionary) -> void:
	if game_over or duel_view == null:
		return
	var plant_rows = data.get("p", [])
	var enemy_rows = data.get("e", [])
	if not (plant_rows is Array and enemy_rows is Array) or not _is_number(data.get("w", 0)):
		return
	duel_view.visible = true
	duel_view_water.text = str(int(data["w"]))
	for child in duel_view_units.get_children():
		child.queue_free()
	var cell := CELL * DUEL_VIEW_SCALE
	var sprite_size := int(cell) - 2
	# Pakiet od drugiego telefonu moze byc zepsuty: ograniczamy liczbe wpisow i
	# sprawdzamy typy, zanim cokolwiek narysujemy.
	for row in plant_rows.slice(0, COLS * ROWS):
		if not _is_view_row(row) or int(row[0]) < 0 or int(row[0]) >= PLANT_TYPES.size():
			continue
		var node := _make_sprite(PLANT_TYPES[int(row[0])]["texture"], sprite_size)
		node.position = Vector2(clampi(int(row[1]), 0, COLS - 1), clampi(int(row[2]), 0, ROWS - 1)) * cell
		duel_view_units.add_child(node)
	for row in enemy_rows.slice(0, DUEL_VIEW_MAX_ENEMIES):
		if not _is_view_row(row):
			continue
		var kind := int(row[0])
		var texture := ""
		if kind < 0 and -1 - kind < BOSS_TYPES.size():
			texture = BOSS_TYPES[-1 - kind]["texture"]
		elif kind >= 0 and kind < ENEMY_TYPES.size():
			texture = ENEMY_TYPES[kind]["texture"]
		if texture == "":
			continue
		var node := _make_sprite(texture, sprite_size)
		node.position = Vector2(clampf(float(row[1]), 0.0, COLS * CELL) * DUEL_VIEW_SCALE, clampi(int(row[2]), 0, ROWS - 1) * cell)
		duel_view_units.add_child(node)

func _hide_duel_view() -> void:
	if duel_view != null:
		duel_view.visible = false

func _is_number(value: Variant) -> bool:
	return value is int or value is float

func _is_view_row(row: Variant) -> bool:
	return row is Array and row.size() >= 3 and _is_number(row[0]) and _is_number(row[1]) and _is_number(row[2])

func _duel_send_enemy() -> void:
	if game_over:
		return
	duel_big_counter += 1
	if duel_big_counter >= DUEL_BIG_EVERY:
		duel_big_counter = 0
		NetSession.send_duel_enemy(2)
	else:
		NetSession.send_duel_enemy(randi() % 2)

# --- Pierwsze kroki (1. poziom, raz na konto) ---
# 0: wybierz Kaktusa, 1: posadz go, 2: zbierz krople, 3: wybierz Kukurydze,
# 4: posadz ja, potem koniec.
func _start_tutorial() -> void:
	tutorial_arrow = UiIcons.guide_arrow(56)
	tutorial_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tutorial_arrow)
	var tw := tutorial_arrow.create_tween().set_loops()
	tw.tween_property(tutorial_arrow, "modulate:a", 0.55, 0.45)
	tw.tween_property(tutorial_arrow, "modulate:a", 1.0, 0.45)
	_set_tutorial_step(0)

func _set_tutorial_step(step: int) -> void:
	tutorial_step = step
	if step > 4:
		tutorial_step = -1
		tutorial_arrow.queue_free()
		message_label.text = Lang.t("tutorial_done")
		GameState.mark_guide_seen("tutorial_play")
		return
	message_label.text = Lang.t("tutorial_%d" % step)

# Strzalka podaza za tym, co gracz ma teraz tapnac.
func _update_tutorial() -> void:
	var target := Vector2(-200, -200)
	match tutorial_step:
		0, 3:
			var wanted := PlantData.cactus_index() if tutorial_step == 0 else 0
			for tile in plant_tiles:
				if tile["plant_idx"] == wanted:
					target = tile["button"].position + Vector2(TILE_WIDTH - 40, -20)
		1, 4:
			target = Vector2(GRID_LEFT + CELL * 0.5 + (CELL if tutorial_step == 4 else 0.0), GRID_TOP + 2 * CELL - 50)
		2:
			if not water_drops.is_empty():
				target = water_drops[0]["node"].position + Vector2(16, -40)
	tutorial_arrow.position = target - Vector2(28, 28) + Vector2(0, sin(Time.get_ticks_msec() / 200.0) * 8.0)
	if tutorial_step == 0 and selected_plant_type == PlantData.cactus_index():
		_set_tutorial_step(1)
	elif tutorial_step == 3 and selected_plant_type == 0:
		_set_tutorial_step(4)

func _on_tutorial_planted(type_idx: int) -> void:
	if tutorial_step == 1 and type_idx == PlantData.cactus_index():
		_set_tutorial_step(2)
	elif tutorial_step == 4 and type_idx == 0:
		_set_tutorial_step(5)

# Konfetti: kolorowe prostokaciki spadajace z gravitacja i obrotem z gory
# ekranu. Tekstura kwadratu tworzona w kodzie (bez nowych plikow graficznych).
func _spawn_confetti() -> void:
	var particles := CPUParticles2D.new()
	particles.position = Vector2(VIEWPORT_WIDTH / 2.0, -20.0)
	particles.texture = _make_square_texture(8)
	particles.emitting = true
	particles.one_shot = true
	particles.amount = 180
	particles.lifetime = 3.0
	particles.explosiveness = 0.15
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(VIEWPORT_WIDTH / 2.0, 4.0)
	particles.direction = Vector2(0, 1)
	particles.spread = 25.0
	particles.gravity = Vector2(0, 220.0)
	particles.initial_velocity_min = 40.0
	particles.initial_velocity_max = 120.0
	particles.angular_velocity_min = -180.0
	particles.angular_velocity_max = 180.0
	particles.scale_amount_min = 0.5
	particles.scale_amount_max = 1.0

	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([
		Color(0.95, 0.3, 0.3), Color(0.3, 0.6, 0.95), Color(0.95, 0.85, 0.2),
		Color(0.4, 0.85, 0.4), Color(0.8, 0.4, 0.9),
	])
	particles.color_ramp = gradient
	_end_parent().add_child(particles)

	var cleanup := get_tree().create_timer(3.2)
	cleanup.timeout.connect(particles.queue_free)

# "+1 [rubin]" wyskakujacy w danym miejscu; fade = po chwili znika (w trakcie
# gry), bez fade zostaje na ekranie (ekran wygranej).
func _show_ruby_reward(pos: Vector2, icon_size: float, fade := true, amount := "+1", icon: Control = null) -> void:
	var box := Control.new()
	box.position = pos
	box.size = Vector2(icon_size * 2.2, icon_size)
	box.pivot_offset = box.size / 2.0
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.scale = Vector2(0.01, 0.01)
	if fade:
		add_child(box)
	else:
		_end_parent().add_child(box)

	var plus := Label.new()
	plus.text = amount
	plus.add_theme_font_size_override("font_size", int(icon_size * 0.75))
	plus.add_theme_color_override("font_color", UiIcons.RUBY_LIGHT_COLOR)
	plus.add_theme_color_override("font_outline_color", UiIcons.RUBY_DARK_COLOR.darkened(0.5))
	plus.add_theme_constant_override("outline_size", 8)
	plus.position = Vector2(0, 0)
	plus.size = Vector2(icon_size * 1.1, icon_size)
	plus.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	plus.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(plus)

	var reward_icon: Control = icon if icon != null else UiIcons.ruby(icon_size)
	reward_icon.position = Vector2(icon_size * 1.2, 0)
	box.add_child(reward_icon)

	var tw := box.create_tween()
	tw.tween_property(box, "scale", Vector2(1, 1), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if fade:
		tw.tween_interval(1.5)
		tw.tween_property(box, "modulate:a", 0.0, 0.6)
		tw.tween_callback(box.queue_free)

func _make_square_texture(size: int) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	return ImageTexture.create_from_image(img)

# Przyciski konca gry (notatki 2026-12-22): na srodku ekranu, duze i kolorowe.
# Zielony jest ten, ktory warto kliknac: po wygranej wyjscie (sciezka / wydarzenie),
# po przegranej "Zagraj ponownie". Drugi jest szary. Po wygranym poziomie sciezki
# dochodzi trzeci, zolty "Nastepny poziom" - tylko gdy nastepny poziom jest juz otwarty
# (jesli przed nim trzeba odebrac roslinke na sciezce, zostaje "Wroc na sciezke").
const END_BTN_SIZE := Vector2(300, 66)
const END_BTN_GAP := 32.0
# END_LEAVE_COLOR: zielony (przycisk polecany), END_RETRY_COLOR: szary (drugi).
const END_RETRY_COLOR := Color(0.42, 0.44, 0.47)
const END_LEAVE_COLOR := Color(0.2, 0.62, 0.25)
const END_NEXT_COLOR := Color(0.96, 0.76, 0.16)
const END_NEXT_TEXT_COLOR := Color(0.3, 0.18, 0.02)

func _end_button(text: String, color: Color, x: float, y: float, text_color := Color(1, 1, 1)) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.position = Vector2(x, y)
	btn.size = END_BTN_SIZE
	btn.pivot_offset = END_BTN_SIZE / 2.0
	btn.add_theme_font_size_override("font_size", 24)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		btn.add_theme_color_override(state, text_color)
	UiIcons.style_button(btn, color, 14)
	_end_parent().add_child(btn)
	return btn

func _show_end_buttons() -> void:
	# Wygrana: przyciski pod nagrodami; przegrana: nizej, pod wynikiem trybu nieskonczonego.
	var y: float = VIEWPORT_HEIGHT - 190.0 if won_game else VIEWPORT_HEIGHT - END_BTN_SIZE.y - 18.0
	if team or duel:
		var back_btn := _end_button(Lang.t("back_to_path"), END_LEAVE_COLOR, VIEWPORT_WIDTH / 2.0 - END_BTN_SIZE.x / 2.0, y)
		back_btn.pressed.connect(_leave_to_level_select)
		return
	var next_idx := _next_path_level()
	var count := 3 if next_idx >= 0 else 2
	var left_x: float = VIEWPORT_WIDTH / 2.0 - (count * END_BTN_SIZE.x + (count - 1) * END_BTN_GAP) / 2.0
	var retry_btn := _end_button(Lang.t("play_again"), END_RETRY_COLOR if won_game else END_LEAVE_COLOR, left_x, y)
	retry_btn.pressed.connect(func():
		# Wydarzenie skonczylo sie w trakcie gry: etapu nie da sie juz powtorzyc.
		if event_game and GameState.playing_seconds_left() == 0:
			get_tree().change_scene_to_file(GameState.play_screen())
		# Wypozyczone miejsce bylo na jedna gre - talie wybiera sie od nowa.
		elif _has_rented_slot():
			get_tree().change_scene_to_file("res://scenes/PlantSelect.tscn")
		else:
			get_tree().reload_current_scene())

	var select_btn := _end_button(Lang.t("back_to_event") if event_game else Lang.t("back_to_path"), END_LEAVE_COLOR if won_game else END_RETRY_COLOR, left_x + END_BTN_SIZE.x + END_BTN_GAP, y)
	select_btn.pressed.connect(func(): get_tree().change_scene_to_file(GameState.play_screen() if event_game else "res://scenes/LevelSelect.tscn"))
	if next_idx >= 0:
		var next_btn := _end_button(Lang.t("next_level"), END_NEXT_COLOR, left_x + 2.0 * (END_BTN_SIZE.x + END_BTN_GAP), y, END_NEXT_TEXT_COLOR)
		next_btn.pressed.connect(func():
			# Jak tapniecie poziomu na sciezce: wybor roslin, potem gra.
			GameState.current_level_index = next_idx
			get_tree().change_scene_to_file("res://scenes/PlantSelect.tscn"))

# Indeks nastepnego poziomu sciezki, jesli po tej wygranej mozna od razu w niego
# zagrac; -1 w innych trybach, po przegranej, na ostatnim poziomie albo gdy
# nastepny poziom czeka jeszcze na odebranie roslinki na sciezce.
func _next_path_level() -> int:
	if not won_game or team or duel or event_game or endless:
		return -1
	var nxt: int = GameState.current_level_index + 1
	if nxt >= LevelData.LEVELS.size() or not GameState.is_level_unlocked(nxt):
		return -1
	return nxt
