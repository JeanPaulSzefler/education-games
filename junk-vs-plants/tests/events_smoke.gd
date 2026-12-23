extends Node

# Dymny test wydarzen (1.3.0): kazde z 36 wydarzen (EventData.ROTATION), etap 1, bez pomocy
# i z pomoca, przez kilka sekund gry na planszy; do tego scenariusze nowych trybow
# (lustro, kupki, slimaki, poczta, cien, sztafeta, znikajace krople) i migracja zapisu.
# Szuka bledow w logu (SCRIPT ERROR); linie "FAIL" to niespelnione oczekiwania.
# Uruchomienie: Godot --headless --path . res://tests/EventsSmoke.tscn

const RUN_SECONDS := 18.0
const HELP_SECONDS := 10.0
const MAX_FRAMES := 400000

var frames := 0
var failures := 0

func _process(_delta: float) -> void:
	frames += 1
	if frames > MAX_FRAMES:
		print("EVENTS SMOKE: przekroczony limit klatek")
		get_tree().quit(2)

func _ready() -> void:
	Engine.time_scale = 8.0
	GameState.current_profile_id = ""
	print("EVENTS: %d, ADDONS: %d" % [EventData.ROTATION.size(), AddonData.ADDONS.size()])
	_check(EventData.ROTATION.size() == 36, "36 wydarzen")
	_check(AddonData.ADDONS.size() == 23, "23 dodatki")
	_texts()
	_migration()
	await _scenario_mirror()
	await _scenario_piles()
	await _scenario_snails()
	await _scenario_post()
	await _scenario_shade()
	await _scenario_relay()
	await _scenario_vanishing()
	for i in range(EventData.ROTATION.size()):
		await _run_event(i, false, RUN_SECONDS)
		if EventData.ROTATION[i].has("help"):
			await _run_event(i, true, HELP_SECONDS)
	print("EVENTS SMOKE DONE, failures: %d" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		print("FAIL: " + what)

# Kazde wydarzenie ma nazwe, opis i (gdy ma pomoc) tekst pomocy we wszystkich jezykach.
func _texts() -> void:
	for event in EventData.ROTATION:
		for suffix in ["", "_desc"] + (["_help"] if event.has("help") else []):
			var key: String = "event_%s%s" % [event["id"], suffix]
			_check(Lang.has(key), "brak klucza " + key)
			if Lang.has(key):
				for lang in range(Lang.CODES.size()):
					Lang.current = lang
					_check(Lang.t(key) != "", "pusty tekst %s (%s)" % [key, Lang.CODES[lang]])
				Lang.current = 0
	for key in ["am_relay_level", "am_relay_level_start", "am_post_dropped", "am_post_water", "am_post_fertilizer",
			"am_post_plant", "am_post_carried", "am_post_lost", "am_shade_stop", "am_snails_hint", "am_mirror_hint"]:
		_check(Lang.has(key), "brak klucza " + key)
	for entry in AddonData.ADDONS:
		_check(Lang.has("addon_" + entry["id"]), "brak nazwy dodatku " + entry["id"])

# Migracja rotacji dodatkow: stary indeks -> id -> nowy indeks.
func _migration() -> void:
	var old: Array = AddonData.OLD_ADDON_IDS
	# Wpis, ktory zostal (np. "catch" = stary indeks 2): ten sam wpis, postep zachowany.
	var rot := {"index": old.find("catch"), "id": "", "started": 123, "stages": [1], "stars": {}, "replays": 2, "data": {"x": 1}}
	GameState.rotations[AddonData.KIND_ADDON] = rot
	GameState._migrate_rotation_entry(AddonData.KIND_ADDON, rot)
	_check(AddonData.ADDONS[rot["index"]]["id"] == "catch" and rot["stages"] == [1], "migracja: wpis zostaje")
	# Przeniesiony tryb (np. "storm" = stary indeks 5): nastepny istniejacy (maze), postep zerowy, czas zostaje.
	rot = {"index": old.find("storm"), "id": "", "started": 123, "stages": [1], "stars": {}, "replays": 2, "data": {"x": 1}}
	GameState.rotations[AddonData.KIND_ADDON] = rot
	GameState._migrate_rotation_entry(AddonData.KIND_ADDON, rot)
	_check(AddonData.ADDONS[rot["index"]]["id"] == "maze" and rot["stages"].is_empty() and rot["started"] == 123, "migracja: przeniesiony -> maze")
	# Z "id" w zapisie (nowy format) indeks liczy sie po id.
	rot = {"index": 99, "id": "duel", "started": 5, "stages": [], "stars": {}, "replays": 0, "data": {}}
	GameState._migrate_rotation_entry(AddonData.KIND_ADDON, rot)
	_check(AddonData.ADDONS[rot["index"]]["id"] == "duel", "migracja: po id")
	# Ostatni stary wpis przeniesiony (giant, indeks 20) -> nastepna mini-gra whack.
	rot = {"index": old.find("giant"), "id": "", "started": 5, "stages": [], "stars": {}, "replays": 0, "data": {}}
	GameState._migrate_rotation_entry(AddonData.KIND_ADDON, rot)
	_check(AddonData.ADDONS[rot["index"]]["id"] == "whack", "migracja: giant -> whack")
	GameState.rotations.clear()

func _new_main() -> Node:
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	return main

func _run_for(main: Node, seconds: float) -> void:
	var t := 0.0
	while t < seconds and not main.game_over:
		await get_tree().process_frame
		t += get_process_delta_time()

func _free_main(main: Node) -> void:
	main.queue_free()
	await get_tree().process_frame

# Przygotowuje etap wydarzenia o danym id jak EventsScreen + PlantSelect.
func _start(event_id: String, stage: int, with_help: bool, loadout := [0, 1, 4, 11, 9, 3]) -> void:
	GameState.clear_event_game()
	GameState.event_index = EventData.index_of(event_id)
	GameState.event_started = GameState._now()
	GameState.event_help_prepaid = with_help
	var ok := GameState.start_event_game(stage, with_help)
	_check(ok, "start_event_game " + event_id)
	var rules := GameState.current_event()
	if not rules.has("puzzle") and not rules.get("forced_deck", false):
		GameState.current_loadout = loadout.duplicate()

func _run_event(idx: int, with_help: bool, seconds: float) -> void:
	var event: Dictionary = EventData.ROTATION[idx]
	_start(event["id"], 0, with_help)
	var main: Node = await _new_main()
	main.water = 3000
	if event["planting"] != "belt" and not event.has("puzzle"):
		for r in range(5):
			main._place_plant(0, 2, r)
		main._place_plant(1, 0, 1)
		main._place_plant(4, 3, 2)
		main._place_plant(9, 4, 3)
	await _run_for(main, seconds)
	print("EVENT %d %s%s: wave %d enemies %d game_over %s modes %s" % [idx, event["id"], " +help" if with_help else "", main.current_wave, main.enemies.size(), main.game_over, main.modes != null])
	await _free_main(main)

# --- Scenariusze ---
func _scenario_mirror() -> void:
	_start("mirror", 0, false)
	var main: Node = await _new_main()
	main.water = 1000
	var error: String = main._place_plant(0, 3, 0)
	main.modes.after_player_plant(0)
	_check(error == "", "lustro: sadzenie")
	_check(main.grid_occupancy[3][4] != null, "lustro: roslina w rzedzie 5")
	_check(main.water == 1000 - ceili(50 * 1.5), "lustro: koszt 1,5x (%d)" % main.water)
	main._place_plant(0, 5, 2)
	_check(main.grid_occupancy[5][2] != null and main.grid_occupancy[5][0] == null and main.grid_occupancy[5][4] == null, "lustro: rzad 3 bez lustra")
	# zajete pole lustrzane: jedna roslina za zwykla cene
	# zajmujemy tylko pole lustrzane (bez odbicia w rzedzie 1)
	main.modes.mirroring = true
	main._place_plant(0, 6, 4)
	main.modes.mirroring = false
	var before: int = main.water
	main.modes.mirror_free_left = 0
	main._place_plant(0, 6, 0)
	_check(main.water == before - 50, "lustro: zajete lustro, zwykla cena (%d)" % (before - main.water))
	await _free_main(main)

func _scenario_piles() -> void:
	_start("pile_after_pile", 0, false)
	var main: Node = await _new_main()
	_check(main.modes != null and GameState.current_loadout.has(main._plant_index("vines")), "kupka: Pnacza w talii")
	main._spawn_enemy(0, 2, 600.0)
	var e: Dictionary = main.enemies[0]
	e["hp"] = 0
	main.between_waves_timer = 9999.0
	await get_tree().process_frame
	await get_tree().process_frame
	var found := false
	for pile in main.junk_piles.values():
		if pile.get("residue", false):
			found = true
	_check(found, "kupka: pozostalosc po wrogu")
	# 3 kupki w rzedzie spowalniaja pociski
	for c in [1, 2, 3]:
		var pile: Dictionary = main._create_pile(c, 0, 90)
		pile["residue"] = true
	main.modes._count_piles()
	_check(main.modes.projectile_speed(0) < 0.9, "kupka: spowolnienie pociskow")
	_check(main.modes.recharge_time(main._plant_index("vines"), 24.0) == 12.0, "kupka: Pnacza 2x szybciej")
	await _free_main(main)

func _scenario_snails() -> void:
	_start("two_sides", 0, true)
	var main: Node = await _new_main()
	main.water = 3000
	main._place_plant(0, 4, 2)
	main._place_plant(4, 6, 2)
	main.modes.spawn_snail(2)
	var snail: Dictionary = main.enemies.back()
	_check(snail.get("snail", false), "slimak: utworzony")
	var hp_before: float = main.grid_occupancy[4][2]["hp"]
	var guard := 0.0
	while guard < 60.0 and main.enemies.has(snail) and is_instance_valid(main) and not main.game_over:
		await get_tree().process_frame
		guard += get_process_delta_time()
	_check(not main.enemies.has(snail) or main.grid_occupancy[4][2] == null or main.grid_occupancy[4][2]["hp"] < hp_before, "slimak: gryzie albo zginal")
	print("SNAIL: snail alive %s, plant hp %s" % [main.enemies.has(snail), str(main.grid_occupancy[4][2]["hp"]) if main.grid_occupancy[4][2] != null else "gone"])
	# mower hits snails only with the help
	_check(main.modes.mower_hits_snails(), "slimak: pomoc kosiarek")
	await _free_main(main)

func _scenario_post() -> void:
	_start("post", 0, true)
	var main: Node = await _new_main()
	main.water = 100
	# Golab zrzuca paczke w losowej chwili, a smiec moze ja zabrac - czekamy, az jakas
	# lezy na planszy (najwyzej 60 s gry), zamiast sprawdzac po stalych 14 s.
	var waited := 0.0
	while waited < 60.0 and main.modes.parcels.is_empty() and not main.game_over:
		await get_tree().process_frame
		waited += get_process_delta_time()
	_check(not main.modes.parcels.is_empty(), "poczta: paczka lezy na planszy (%d)" % main.modes.parcels.size())
	var water_before: int = main.water
	for key in main.modes.parcels.keys():
		main.modes.parcels[key]["kind"] = "water"
		main.modes._collect_parcel(key)
		break
	_check(main.water == water_before + 50, "poczta: odebranie paczki (+50)")
	# kradziez: wrog dochodzi do paczki
	main.modes._drop_parcel(Vector2i(4, 1), "water")
	main.between_waves_timer = 9999.0
	main._spawn_enemy(0, 1, float(main.GRID_LEFT + 4 * main.CELL + 20))
	var thief: Dictionary = main.enemies.back()
	await _run_for(main, 3.0)
	_check(thief.has("carrying") or thief.has("away") or not main.enemies.has(thief), "poczta: kradziez paczki")
	await _free_main(main)

func _scenario_shade() -> void:
	_start("shade", 0, true)
	var main: Node = await _new_main()
	main.water = 3000
	main._place_plant(1, 0, 0)
	var plant: Dictionary = main.grid_occupancy[0][0]
	main.modes.shade_pos = 0.0
	_check(main.modes.attack_speed(plant) == 0.5 and main.modes.water_speed(plant) == 0.5, "cien: wolniej w cieniu")
	main.modes.shade_pos = 4.0
	_check(main.modes.attack_speed(plant) == 1.0, "cien: normalnie poza cieniem")
	await _run_for(main, 8.0)
	await _free_main(main)

func _scenario_relay() -> void:
	_start("relay", 2, true)
	var main: Node = await _new_main()
	main.water = 3000
	for r in range(5):
		main._place_plant(0, 2, r)
		main._place_plant(0, 3, r)
		main._place_plant(11, 1, r)
	var starts: Array = main.modes._relay_starts()
	print("RELAY: waves %d, starts %s" % [main.waves.size(), str(starts)])
	_check(starts.size() == 2, "sztafeta: dwa nastepne poziomy")
	_check(not main.modes.allows_overlap(starts[0]), "sztafeta: bez nakladania na starcie poziomu")
	await _run_for(main, 90.0)
	print("RELAY after: wave %d level %d game_over %s water %d" % [main.current_wave, main.modes.relay_level, main.game_over, main.water])
	await _free_main(main)

func _scenario_vanishing() -> void:
	_start("vanishing_drops", 0, false)
	var main: Node = await _new_main()
	main.water = 3000
	main._place_plant(1, 0, 0)
	main.plants[0]["gen_timer"] = 0.1
	main.between_waves_timer = 9999.0
	await _run_for(main, 1.0)
	_check(not main.water_drops.is_empty() and main.water_drops[0]["value"] == 30 and main.water_drops[0].has("life"), "znikajace krople: wartosc i czas")
	await _run_for(main, 5.0)
	_check(main.water_drops.is_empty() or main.water_drops.size() <= 1, "znikajace krople: znikaja")
	await _free_main(main)
