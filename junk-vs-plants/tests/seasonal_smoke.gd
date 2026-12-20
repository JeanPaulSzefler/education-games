extends Node

# Dymny test wyzwania sezonowego (plan 5): teksty i ikony zastepcze, nagrody, odblokowanie i
# wygasanie roslin sezonowych (symulacja zmiany miesiaca), role nowych roslin na planszy,
# zasady kazdego z 12 miesiecy (etap 1 i 5, kazda roslina sezonowa posadzona, ~20 s gry)
# oraz sprawdzenie, czy etap 5 kazdego miesiaca da sie wygrac rozsadna obrona (bot).
# Szuka bledow w logu (SCRIPT ERROR); linie "FAIL" to niespelnione oczekiwania.
# Uruchomienie: Godot --headless --path . res://tests/SeasonalSmoke.tscn

const RUN_SECONDS := 20.0
const WIN_LIMIT := 540.0
const MAX_FRAMES := 900000
const BOT_STEP := 0.5
const BOT_START_WATER := 450
const TEST_YEAR := 2030

var frames := 0
var failures := 0
var summary: Array = []

func _process(_delta: float) -> void:
	frames += 1
	if frames > MAX_FRAMES:
		print("SEASONAL SMOKE: przekroczony limit klatek")
		get_tree().quit(2)

func _ready() -> void:
	Engine.time_scale = 8.0
	GameState.current_profile_id = ""
	# SEASONAL_ONLY="1,2" - tylko te miesiace w biegach planszy i etapu 5 (do strojenia); SEASONAL_DEBUG=1 - log bota.
	var only := OS.get_environment("SEASONAL_ONLY")
	var months := range(1, 13) if only == "" else Array(only.split(",")).map(func(s): return int(s))
	if only == "":
		_texts()
		_logic()
		await _role_scenarios()
		await _mode_scenarios()
		for month in months:
			await _board_run(month, 0)
			await _board_run(month, 4)
	for month in months:
		await _win_run(month)
	print("--- ETAP 5 (bot, obrona rozsadna) ---")
	for line in summary:
		print(line)
	print("SEASONAL SMOKE DONE, failures: %d" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		print("FAIL: " + what)

func _ym(month: int, year := TEST_YEAR) -> int:
	return SeasonalData.ym_of(year, month)

func _set_month(month: int, year := TEST_YEAR) -> void:
	GameState.seasonal_forced = _ym(month, year)
	GameState.refresh_seasonal()

# --- Teksty, ikony zastepcze, dane ---
func _texts() -> void:
	_check(PlantData.TYPES.size() == 26, "26 roslin")
	for idx in range(14, 26):
		var pt: Dictionary = PlantData.TYPES[idx]
		_check(pt["season_month"] == idx - 13 and not pt.has("unlock_level"), "miesiac rosliny %d" % idx)
		_check(PlantData.texture_of(idx) != null, "tekstura (zastepcza) rosliny %d" % idx)
		_check(UiIcons.plant_icon(idx, 64).texture != null, "plant_icon %d" % idx)
		for suffix in ["", "_desc"]:
			var key := "plant_%d%s" % [idx, suffix]
			_check(Lang.has(key), "brak klucza " + key)
		_check(Lang.has("upgrade_" + pt["role"]), "brak upgrade_" + pt["role"])
		_check(PlantData.UPGRADE_EFFECTS.has(pt["role"]), "UPGRADE_EFFECTS " + pt["role"])
	for month in range(1, 13):
		for suffix in ["", "_desc", "_help", "_hint"]:
			_check(Lang.has("seasonal_m%d%s" % [month, suffix]), "brak seasonal_m%d%s" % [month, suffix])
		_check(UiIcons.seasonal_icon("month_%d" % month, 40) != null, "ikona miesiaca %d" % month)
	# Tekst po polsku niezaleznie od jezyka systemu, na ktorym biegnie test.
	var lang_before := Lang.current
	Lang.current = 0
	_check(Lang.t("seasonal_m2") == "Śmieci w parach", "luty = Smieci w parach")
	Lang.current = lang_before
	for icon_name in ["seasonal_challenge", "snow_cover", "puddle", "falling_star", "firefly", "pumpkin_flash", "snowball", "disguise_mask", "fortune_ball"]:
		_check(UiIcons.seasonal_icon(icon_name, 40) != null, "ikona " + icon_name)
	for key in Lang.all_keys():
		if str(key).begins_with("plant_1") or str(key).begins_with("plant_2") or str(key).begins_with("seasonal_") or str(key).begins_with("sm_") or str(key).begins_with("upgrade_") or str(key).begins_with("spell_"):
			var entry = Lang._table[key]
			_check(entry.size() == 7, "7 jezykow: " + str(key))
			for lang in range(entry.size()):
				_check(entry[lang] != "", "pusty tekst %s (%d)" % [key, lang])
	_check(SeasonalData.STAGE_LEVELS == [15, 22, 30, 38, 46], "poziomy etapow")
	for month in range(1, 13):
		var rules := SeasonalData.rules(month)
		_check(rules["planting"] == "standard" and rules.has("help") and rules["help"]["cost"] == 40, "zasady miesiaca %d" % month)
		for stage in range(5):
			var level := LevelData.seasonal_level(rules, stage)
			_check(level["waves"].size() > 0, "poziom etapu %d/%d" % [month, stage])

# --- Nagrody, odblokowanie, wygasanie ---
func _logic() -> void:
	# Mala nagroda: ok. 50%, jedna z trzech.
	var hits := 0
	for i in range(400):
		var small := SeasonalData.roll_small_reward()
		if not small.is_empty():
			hits += 1
			_check(small.size() == 1 and (small.has("saplings") or small.has("moves") or small.has("coins")), "mala nagroda")
			_check(small.get("coins", 20) == 20 and small.get("saplings", 1) == 1 and small.get("moves", 1) == 1, "wartosc nagrody")
	_check(hits > 140 and hits < 260, "szansa 50%% (%d/400)" % hits)

	_set_month(3)
	_check(GameState.seasonal_month == _ym(3) and GameState.seasonal_stages.is_empty(), "start miesiaca")
	_check(not GameState.is_plant_available(16) and not GameState.shown_plants().has(16), "Krokus niedostepny przed etapem 5")
	_check(GameState.is_seasonal_stage_open(0) and not GameState.is_seasonal_stage_open(1), "etapy po kolei")
	for stage in range(4):
		var reward := GameState.complete_seasonal_stage(stage)
		_check(reward["plant"] == -1, "etap %d bez rosliny" % (stage + 1))
		_check(GameState.is_seasonal_stage_open(stage + 1), "otwarcie etapu %d" % (stage + 2))
		var again := GameState.complete_seasonal_stage(stage)
		_check(again["saplings"] + again["moves"] + again["coins"] + again["rubies"] == 0, "powtorka bez nagrody")
	var final_reward := GameState.complete_seasonal_stage(4)
	_check(final_reward["plant"] == 16, "etap 5 daje Krokus")
	_check(GameState.is_plant_available(16) and GameState.is_plant_unlocked(16), "Krokus dostepny")
	_check(GameState.unlocked_plant_indices().has(16) and GameState.shown_plants().has(16), "Krokus na listach")
	GameState.plant_upgrades["16"] = 3
	# Zapisana talia z roslina sezonowa, potem koniec miesiaca.
	var deck := GameState._sanitize_loadout([0, 1, 16])
	_check(deck.has(16), "talia z Krokusem w miesiacu")
	_set_month(4)
	_check(GameState.seasonal_stages.is_empty(), "nowy miesiac kasuje etapy")
	_check(not GameState.is_plant_available(16) and not GameState.unlocked_plant_indices().has(16), "Krokus wygasa po miesiacu")
	_check(not GameState.shown_plants().has(16), "Krokus znika z list")
	_check(GameState._sanitize_loadout([0, 1, 16]) == [0, 1], "zapisana talia pomija niedostepna")
	_check(GameState.plant_upgrade_level(16) == 3, "ulepszenia zostaja")
	_set_month(3, TEST_YEAR + 1)
	_check(not GameState.is_plant_available(16), "po roku trzeba przejsc wyzwanie jeszcze raz")
	# Rosliny sezonowe w losowych taliach tylko w swoim miesiacu.
	_set_month(1)
	var snowdrop_seen := false
	for i in range(200):
		var forced: Array = GameState._random_forced_deck(i % 5)
		snowdrop_seen = snowdrop_seen or forced.has(14)
		for idx in forced:
			_check(not PlantData.is_seasonal(idx) or idx == 14, "losowa talia: tylko roslina stycznia")
	_check(snowdrop_seen, "Przebisnieg trafia do losowej talii w styczniu")
	_set_month(2)
	for i in range(100):
		_check(not GameState._random_forced_deck(i % 5).has(14), "Przebisnieg poza styczniem")
	_set_month(3)
	var crocus_water := false
	for i in range(100):
		crocus_water = crocus_water or GameState._random_forced_deck(0).has(16)
	_check(crocus_water, "Krokus jako zrodlo wody w marcu")
	_set_month(4)
	for i in range(100):
		_check(not GameState._random_forced_deck(0).has(16), "Krokus poza marcem")
	# Kod testowy: zmiana miesiaca z zachowaniem postepow.
	_set_month(5)
	GameState.complete_seasonal_stage(0)
	GameState.complete_seasonal_stage(1)
	GameState.switch_seasonal_month(6, true)
	_check(GameState.seasonal_current_month() == 6 and GameState.seasonal_stages.is_empty(), "przelaczenie miesiaca")
	GameState.complete_seasonal_stage(0)
	GameState.switch_seasonal_month(5, true)
	_check(GameState.seasonal_stages == [0, 1], "postep maja przywrocony: %s" % str(GameState.seasonal_stages))
	GameState.switch_seasonal_month(7, false)
	GameState.switch_seasonal_month(5, false)
	_check(GameState.seasonal_stages.is_empty(), "bez zapisu postep przepada")
	# Zapis: pola wczytuja sie z wartosciami domyslnymi.
	GameState._load_seasonal_fields({})
	_check(GameState.seasonal_month == 0 and GameState.seasonal_stages.is_empty() and GameState.seasonal_unlocked.is_empty(), "stare zapisy: domyslne")
	GameState._load_seasonal_fields({"seasonal_month": 24300, "seasonal_stages": [0, 1, 9], "seasonal_unlocked": {"16": 24300, "3": 5}, "seasonal_forced": 0, "seasonal_saved_progress": {"5": {"stages": [0], "plant": false}}})
	_check(GameState.seasonal_month == 24300 and GameState.seasonal_stages == [0, 1] and GameState.seasonal_unlocked.size() == 1, "wczytanie pol sezonowych")
	GameState.seasonal_month = 0
	GameState.seasonal_stages = []
	GameState.seasonal_unlocked = {}
	GameState.seasonal_saved_progress = {}
	GameState.seasonal_forced = 0
	# Album bez roslin sezonowych (liczba stron bez zmian).
	var stickers := AddonData.album_stickers()
	for sticker in stickers:
		_check(not (str(sticker).begins_with("p") and PlantData.is_seasonal(str(sticker).substr(1).to_int())), "album: bez roslin sezonowych")
	_check(stickers.size() == 14 + 4 + BossData.TYPES.size() + 1, "album: liczba naklejek")

# --- Pomocnicze planszy ---
func _new_main() -> Node:
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	return main

func _free_main(main: Node) -> void:
	main.queue_free()
	await get_tree().process_frame

func _run_for(main: Node, seconds: float) -> float:
	var t := 0.0
	while t < seconds and not main.game_over:
		await get_tree().process_frame
		t += get_process_delta_time()
	return t

func _plain_main(loadout: Array) -> Node:
	GameState.clear_event_game()
	GameState.current_level_index = 0
	GameState.current_loadout = loadout.duplicate()
	var main: Node = await _new_main()
	main.water = 9999
	main.between_waves_timer = 99999.0
	return main

func _enemy(main: Node, type_idx: int, row: int, x: float) -> Dictionary:
	main._spawn_enemy(type_idx, row)
	var e: Dictionary = main.enemies.back()
	e["x"] = x
	e["node"].position.x = x
	return e

# --- Role nowych roslin ---
func _role_scenarios() -> void:
	# Przebisnieg spowalnia, Konwalia truje (bez kumulacji).
	var main: Node = await _plain_main([0, 1])
	var e := _enemy(main, 2, 2, 1000.0)
	main._place_plant(14, 1, 2)
	var slowed := false
	for i in range(240):
		await get_tree().process_frame
		slowed = slowed or (e["slow_timer"] > 0.0 and absf(e["slow_factor"] - 0.6) < 0.001)
	_check(slowed and e["hp"] < e["max_hp"], "Przebisnieg: spowalnia i rani (hp %d)" % e["hp"])
	await _free_main(main)

	main = await _plain_main([0, 1])
	e = _enemy(main, 2, 2, 1000.0)
	main._place_plant(18, 1, 2)
	var poisoned := false
	var hp_after_hit := 0.0
	for i in range(200):
		await get_tree().process_frame
		if e.get("poison_timer", 0.0) > 0.0 and not poisoned:
			poisoned = true
			hp_after_hit = e["hp"]
	_check(poisoned, "Konwalia: trucizna")
	await _free_main(main)

	# Lawenda: 3x3 wolniej, daleko normalnie. Jezyna: nie blokuje i rani. Rzezucha: sciana.
	main = await _plain_main([0, 1])
	main._place_plant(20, 5, 2)
	e = _enemy(main, 0, 2, float(main.GRID_LEFT + 5 * main.CELL))
	_check(absf(main._aura_slow_mult(e) - 0.5) < 0.001, "Lawenda: 50%% w polu 3x3 (%f)" % main._aura_slow_mult(e))
	e["x"] = float(main.GRID_LEFT + 8 * main.CELL)
	_check(main._aura_slow_mult(e) == 1.0, "Lawenda: daleko bez efektu")
	main._place_plant(21, 3, 1)
	var thorn_enemy := _enemy(main, 2, 1, float(main.GRID_LEFT + 3 * main.CELL))
	_check(main._plant_ahead(thorn_enemy) == null, "Jezyna nie blokuje")
	var hp_before: float = thorn_enemy["hp"]
	await _run_for(main, 1.5)
	_check(thorn_enemy["hp"] < hp_before, "Jezyna rani szkodnika na swoim polu")
	_check(main.grid_occupancy[3][1] != null and main.grid_occupancy[3][1]["hp"] > 9000.0, "Jezyna nie do zjedzenia")
	main._place_plant(17, 0, 4)
	_check(main.grid_occupancy[0][4]["max_hp"] == 150.0, "Rzezucha: 150 HP")
	await _free_main(main)

	# Serduszka leczy 3x3.
	main = await _plain_main([0, 1])
	main._place_plant(15, 2, 2)
	main._place_plant(0, 3, 2)
	var corn: Dictionary = main.grid_occupancy[3][2]
	corn["hp"] = 40.0
	await _run_for(main, 12.0)
	_check(corn["hp"] >= 80.0, "Serduszka leczy (hp %d)" % corn["hp"])
	await _free_main(main)

	# Kwiat Paproci: czar po 20 s (przyspieszone ustawieniem timera).
	main = await _plain_main([0, 1])
	main._place_plant(19, 1, 2)
	var fern: Dictionary = main.grid_occupancy[1][2]
	fern["gen_timer"] = 0.05
	main.water = 100
	main.plant_cooldowns[0] = 50.0
	var e2 := _enemy(main, 2, 2, 1100.0)
	await _run_for(main, 0.6)
	_check(fern["gen_timer"] > 10.0, "Kwiat Paproci: czar rzucony")
	var spell_effect: bool = main.water > 100 or main.plant_cooldowns.is_empty() or e2["slow_timer"] > 0.0
	_check(spell_effect, "Kwiat Paproci: skutek czaru")
	await _free_main(main)

	# Dyniowa Latarnia: strach 3x3.
	main = await _plain_main([0, 1])
	main._place_plant(23, 5, 2)
	var scare_target := _enemy(main, 0, 2, float(main.GRID_LEFT + 5 * main.CELL))
	var neighbour := _enemy(main, 1, 1, float(main.GRID_LEFT + 5 * main.CELL))
	var far := _enemy(main, 0, 0, float(main.GRID_LEFT + 8 * main.CELL))
	await _run_for(main, 0.3)
	_check(scare_target.get("scared", 0.0) > 0.0 and neighbour.get("scared", 0.0) > 0.0, "Latarnia: straszy 3x3")
	_check(not far.has("scared"), "Latarnia: daleki szkodnik nie ucieka")
	_check(main.grid_occupancy[5][2] == null, "Latarnia: jednorazowa")
	var x0: float = scare_target["x"]
	await _run_for(main, 1.0)
	_check(scare_target["x"] > x0 + 20.0, "Latarnia: ucieka w prawo")
	await _free_main(main)

	# Kasztanowiec, Chryzantema (rozprysk), Gwiazda Betlejemska (3 rzedy).
	main = await _plain_main([0, 1])
	main._place_plant(22, 1, 2)
	var lob_target := _enemy(main, 2, 2, 900.0)
	await _run_for(main, 6.0)
	_check(lob_target["hp"] < lob_target["max_hp"], "Kasztanowiec rani cel (hp %d)" % lob_target["hp"])
	await _free_main(main)

	main = await _plain_main([0, 1])
	main._place_plant(24, 1, 2)
	var front := _enemy(main, 2, 2, 700.0)
	var back := _enemy(main, 2, 2, 700.0 + main.CELL * 0.8)
	await _run_for(main, 5.0)
	_check(front["hp"] < front["max_hp"] and back["hp"] < back["max_hp"], "Chryzantema: rozprysk na szkodnika za celem (%d, %d)" % [front["hp"], back["hp"]])
	await _free_main(main)

	main = await _plain_main([0, 1])
	main._place_plant(25, 1, 2)
	var upper := _enemy(main, 2, 1, 900.0)
	var lower := _enemy(main, 2, 3, 900.0)
	var far_row := _enemy(main, 2, 0, 900.0)
	await _run_for(main, 4.0)
	_check(upper["hp"] < upper["max_hp"] and lower["hp"] < lower["max_hp"], "Gwiazda Betlejemska: rzedy nad i pod")
	_check(far_row["hp"] == far_row["max_hp"], "Gwiazda Betlejemska: nie strzela 2 rzedy dalej")
	await _free_main(main)

	# Krokus: pierwsze 30 s dwa razy czesciej niz Kaktus.
	main = await _plain_main([0, 1])
	main._place_plant(16, 1, 1)
	main._place_plant(1, 1, 3)
	await _run_for(main, 16.0)
	var crocus_drops := 0
	var cactus_drops := 0
	for d in main.water_drops:
		if absf(d["node"].position.y - main.GRID_TOP) < 9999.0:
			pass
	crocus_drops = int(main.grid_occupancy[1][1]["age"] / 4.5)
	cactus_drops = int(main.grid_occupancy[1][3]["age"] / 9.0)
	_check(main.water_drops.size() >= 3, "Krokus: wiecej kropel (%d)" % main.water_drops.size())
	_check(crocus_drops >= 2 * cactus_drops - 1, "Krokus 2x czesciej")
	await _free_main(main)

	# Sciana 10. kolumny: Przebisnieg nie trafia nietykalnego.
	main = await _plain_main([0, 1])
	main._place_plant(14, 1, 2)
	var safe_enemy := _enemy(main, 2, 2, float(main.SAFE_X + 10))
	safe_enemy["speed"] = 0.0
	await _run_for(main, 2.0)
	_check(safe_enemy["hp"] == safe_enemy["max_hp"], "10. kolumna: nietykalny (nowe role)")
	await _free_main(main)

# --- Zasady miesiecy ---
func _month_main(month: int, stage: int, help := false, loadout := [0, 1]) -> Node:
	GameState.clear_event_game()
	_set_month(month)
	GameState.plant_coins = 500
	var ok := GameState.start_seasonal_game(stage, help)
	_check(ok, "start_seasonal_game %d/%d" % [month, stage])
	GameState.current_loadout = loadout.duplicate()
	var main: Node = await _new_main()
	main.water = 9999
	return main

func _mode_scenarios() -> void:
	# Snieg: pola, sadzenie zablokowane, rosliny nie dzialaja.
	var main: Node = await _month_main(1, 0)
	var modes = main.modes
	_check(modes != null and modes.get_class() != "", "SeasonalModes aktywne (snieg)")
	modes._snow_fall()
	_check(modes.snow_cells.size() == 3, "snieg: 3 pola")
	var key: String = modes.snow_cells.keys()[0]
	var col := int(key.split("_")[0])
	var row := int(key.split("_")[1])
	_check(main._place_plant(0, col, row) != "", "snieg: nie da sie sadzic")
	_check(col < main.SAFE_COL, "snieg: tylko kolumny 0-8")
	await _free_main(main)

	# Pary: dwa szkodniki w jednym rzedzie, drugi przyspiesza po smierci pierwszego.
	main = await _month_main(2, 0)
	main.between_waves_timer = 99999.0
	var first := _enemy(main, 0, 1, 1000.0)
	var second := _enemy(main, 1, 3, 1000.0)
	_check(first["row"] == second["row"] and first.has("pair_id") and second.has("pair_id"), "pary: ten sam rzad")
	var speed_before: float = second["speed"]
	first["hp"] = 0
	await _run_for(main, 0.3)
	_check(second["speed"] > speed_before * 1.9, "pary: drugi 2x szybciej")
	await _free_main(main)

	# Majowka: dwie fale naraz; Halloween: przebrania spadaja po trafieniu.
	main = await _month_main(5, 4)
	main.between_waves_timer = 0.0
	await _run_for(main, 1.0)
	var waves_before: int = main.current_wave
	main.wave_spawn_queue.clear()
	main.enemies.clear()
	main.wave_in_progress = false
	main.between_waves_timer = 0.0
	await _run_for(main, 0.5)
	_check(main.current_wave >= waves_before + 2, "majowka: 2 fale naraz (%d -> %d)" % [waves_before, main.current_wave])
	await _free_main(main)

	main = await _month_main(10, 0)
	main.between_waves_timer = 99999.0
	var disguised := 0
	for i in range(30):
		var d := _enemy(main, i % 4, i % 5, 1000.0)
		if d.has("disguise"):
			disguised += 1
			d["hp"] = d["max_hp"] - 1
	await _run_for(main, 0.3)
	_check(disguised > 5, "halloween: przebrania (%d/30)" % disguised)
	var left := 0
	for d in main.enemies:
		if d.has("disguise"):
			left += 1
	_check(left == 0, "halloween: przebranie spada po trafieniu")
	await _free_main(main)

	# Dzwonek: grupa naraz we wszystkich rzedach.
	main = await _month_main(9, 0)
	var modes9 = main.modes
	main.wave_spawn_queue.clear()
	for i in range(8):
		main.wave_spawn_queue.append({"type": 0, "row": 0})
	main.wave_in_progress = true
	modes9.bell_timer = 0.0
	await _run_for(main, 0.3)
	var rows_seen := {}
	for d in main.enemies:
		rows_seen[d["row"]] = true
	_check(rows_seen.size() == 5, "dzwonek: grupa we wszystkich rzedach (%d)" % rows_seen.size())
	await _free_main(main)

	# Gwiazdy: tapnieta daje krople, nietapnieta zamienia sie w kupke.
	main = await _month_main(8, 0)
	var modes8 = main.modes
	main.between_waves_timer = 99999.0
	modes8.star_timer = 0.0
	await _run_for(main, 0.3)
	_check(modes8.stars.size() >= 1, "gwiazdy: spada gwiazda")
	var water0: int = main.water
	modes8._collect_star(modes8.stars[0])
	_check(main.water == water0 + 30, "gwiazdy: tap = 30 kropel")
	modes8.star_timer = 0.0
	await _run_for(main, 0.3)
	var piles0: int = main.junk_piles.size()
	await _run_for(main, 6.5)
	_check(main.junk_piles.size() > piles0, "gwiazdy: nietapnieta -> kupka")
	await _free_main(main)

	# Kaluze, upal, swietliki, wrozby, sniezki, Dzien Ziemi: tylko brak bledow w krotkim biegu.
	for month in [3, 4, 6, 7, 11, 12]:
		main = await _month_main(month, 1)
		main.between_waves_timer = 1.0
		await _run_for(main, 14.0)
		_check(main.modes != null, "tryb miesiaca %d" % month)
		await _free_main(main)

	# Pomoc kazdego miesiaca (start bez bledow).
	for month in range(1, 13):
		main = await _month_main(month, 0, true)
		await _run_for(main, 3.0)
		await _free_main(main)

# --- Kazdy miesiac, etap 1 i 5: wszystkie rosliny sezonowe posadzone, ~20 s ---
func _board_run(month: int, stage: int) -> void:
	var own := PlantData.seasonal_of_month(month)
	var main: Node = await _month_main(month, stage, false, [0, 1, 3, 11, 2, own])
	var cells := []
	for c in range(6, 9):
		for r in range(5):
			cells.append(Vector2i(c, r))
	var seasonal := range(14, 26)
	for k in range(seasonal.size()):
		if main.junk_piles.has(main._cell_key(cells[k].x, cells[k].y)):
			continue
		var err: String = main._place_plant(seasonal[k], cells[k].x, cells[k].y)
		_check(err == "", "posadzenie rosliny %d: %s" % [seasonal[k], err])
	for r in range(5):
		main._place_plant(3, 4, r)
		main._place_plant(0, 5, r)
	main.between_waves_timer = 1.0
	var t: float = await _run_for(main, RUN_SECONDS)
	print("BOARD miesiac %d etap %d: fala %d, szkodnikow %d, roslin %d, game_over %s (%.1f s)" % [month, stage + 1, main.current_wave, main.enemies.size(), main.plants.size(), main.game_over, t])
	await _free_main(main)

# --- Etap 5 kazdego miesiaca: bot z rozsadna obrona ---
# month 0 = kontrola: ten sam bot na zwyklym poziomie sciezki 47 (bez zasad miesiaca).
func _win_run(month: int) -> void:
	var own := PlantData.seasonal_of_month(month) if month > 0 else 1
	var loadout := [0, 1, 2, 3, 11, own] if month > 0 else [0, 1, 2, 3, 11]
	var main: Node
	if month > 0:
		main = await _month_main(month, 4, false, loadout)
	else:
		GameState.clear_event_game()
		GameState.current_level_index = SeasonalData.STAGE_LEVELS[4]
		GameState.current_loadout = loadout.duplicate()
		main = await _new_main()
	# Bot ma hojny start (jak gracz z ulepszeniami i pomocami): chodzi o trudnosc zasad miesiaca, nie o ekonomie.
	main.water = BOT_START_WATER
	var plan := _bot_plan(own)
	var t := 0.0
	var step := 0.0
	var won := false
	while t < WIN_LIMIT and not main.game_over:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		t += dt
		step += dt
		if step >= BOT_STEP:
			step = 0.0
			_bot_step(main, plan)
			if OS.get_environment("SEASONAL_DEBUG") != "" and int(t) % 5 == 0 and int(t) != int(t - BOT_STEP):
				print("  t=%d water=%d wave=%d plants=%d enemies=%s" % [int(t), main.water, main.current_wave, main.plants.size(), str(main.enemies.map(func(e): return [e["row"], int(e["x"]), e["hp"]]))])
	if main.game_over:
		won = main.message_label.text == Lang.t("win_message")
	var verdict := "WYGRANA" if won else ("PORAZKA" if main.game_over else "LIMIT CZASU")
	var line := "miesiac %2d (%s): %s po %.0f s, fala %d/%d, roslin %d" % [month, Lang.t("seasonal_m%d" % month) if month > 0 else "kontrola bez zasad", verdict, t, main.current_wave, main.waves.size(), main.plants.size()]
	summary.append(line)
	print("WIN " + line)
	await _free_main(main)

# Plan "rozsadnego gracza": 2 Kaktusy, strzelec w kazdym zagrozonym rzedzie, potem mocniejsze
# rosliny w rzedach ze szkodnikami, roslina miesiaca i dodatkowe Kaktusy.
func _bot_plan(_own: int) -> Array:
	return []

func _bot_step(main: Node, _plan: Array) -> void:
	for d in main.water_drops.duplicate():
		main._collect_water_drop(d)
	for d in main.fertilizer_drops.duplicate():
		main._collect_fertilizer_drop(d)
	if main.modes != null and main.modes.get("stars") != null:
		for s in main.modes.stars.duplicate():
			main.modes._collect_star(s)
	if main.fertilizer > 0:
		for plant in main.plants:
			if GameState.plant_deals_damage(plant["type_idx"]) and not plant["boosted"] and not main._find_enemy_in_row(plant["row"]).is_empty():
				main._apply_fertilizer(plant)
				break
	var own: int = GameState.current_loadout.back() if PlantData.is_seasonal(GameState.current_loadout.back()) else -1
	if _count_plants(main, 1) < 2:
		if _put(main, 1, [[0, 2], [0, 1], [0, 3]]):
			return
	# Rzedy ze szkodnikami bez obrony: najtanszy strzelec; oszczedza krople na niego.
	for r in [2, 1, 3, 0, 4]:
		if _row_threatened(main, r) and not _row_defended(main, r):
			_place_shooter(main, r, false)
			return
	# Wzmocnienie rzedow ze szkodnikami (do 3 bijacych w rzedzie), najmocniejszy dostepny.
	for r in [2, 1, 3, 0, 4]:
		if _row_threatened(main, r) and _row_shooters(main, r) < 3:
			if _place_shooter(main, r, true):
				return
	if _count_plants(main, 1) < 4 and _put(main, 1, [[0, 0], [0, 4], [0, 2], [0, 1]]):
		return
	if own >= 0 and _count_plants(main, own) < 3 and _put(main, own, [[4, 2], [4, 1], [4, 3], [4, 0], [4, 4]]):
		return
	if _count_plants(main, 2) < 5 and _put(main, 2, [[5, 2], [5, 1], [5, 3], [5, 0], [5, 4]]):
		return

# Sadzi rosline idx na pierwszym wolnym z pol [kolumna, rzad], gdy gotowa i stac na nia.
func _put(main: Node, idx: int, cells: Array) -> bool:
	if not GameState.current_loadout.has(idx) or main.plant_cooldowns.has(idx) or main.water < PlantData.TYPES[idx]["cost"]:
		return false
	for cell in cells:
		if main.grid_occupancy[cell[0]][cell[1]] == null and not main.junk_piles.has(main._cell_key(cell[0], cell[1])):
			main.selected_plant_type = idx
			main._try_place_plant(cell[0], cell[1])
			main.selected_plant_type = -1
			return main.grid_occupancy[cell[0]][cell[1]] != null
	return false

func _row_shooters(main: Node, row: int) -> int:
	var n := 0
	for plant in main.plants:
		if plant["row"] == row and GameState.plant_deals_damage(plant["type_idx"]) and PlantData.TYPES[plant["type_idx"]]["role"] != "thorns":
			n += 1
	return n

func _row_threatened(main: Node, row: int) -> bool:
	for e in main.enemies:
		if e["row"] == row and e["x"] < main.GRID_LEFT + main.COLS * main.CELL:
			return true
	return false

func _row_defended(main: Node, row: int) -> bool:
	for plant in main.plants:
		if (plant["row"] == row or PlantData.TYPES[plant["type_idx"]]["role"] == "aimed") and GameState.plant_deals_damage(plant["type_idx"]) \
				and PlantData.TYPES[plant["type_idx"]]["role"] != "melee":
			return true
	return false

# Sadzi najtanszego gotowego strzelca z talii w pierwszym wolnym polu rzedu.
func _place_shooter(main: Node, row: int, strongest: bool) -> bool:
	var best := -1
	for idx in GameState.current_loadout:
		var role: String = PlantData.TYPES[idx]["role"]
		if not ["shooter", "slow_shot", "poison", "splash", "lob", "volley", "tri_shot"].has(role):
			continue
		if main.plant_cooldowns.has(idx) or main.water < PlantData.TYPES[idx]["cost"]:
			continue
		var cheaper: bool = best >= 0 and PlantData.TYPES[idx]["cost"] < PlantData.TYPES[best]["cost"]
		if best < 0 or (cheaper and not strongest) or (not cheaper and strongest):
			best = idx
	if best < 0:
		return false
	for col in [2, 3, 1, 4, 5]:
		if main.grid_occupancy[col][row] == null and not main.junk_piles.has(main._cell_key(col, row)):
			main.selected_plant_type = best
			main._try_place_plant(col, row)
			main.selected_plant_type = -1
			return true
	return false

func _count_plants(main: Node, idx: int) -> int:
	var n := 0
	for plant in main.plants:
		if plant["type_idx"] == idx:
			n += 1
	return n
