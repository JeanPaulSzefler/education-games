extends Node

# Dymny test planszy: zwykly poziom (nakladanie fal, pasek, Brokul), tryby z lupem
# (Skarby, Zwierzatka), Sortowanie i losowe talie. Szuka bledow w logu (SCRIPT ERROR).
# Uruchomienie: Godot --headless --path . res://tests/BoardSmoke.tscn

func _ready() -> void:
	Engine.time_scale = 8.0
	GameState.current_profile_id = ""
	await _path_level(5, 60.0)
	await _loot_api()
	await _rotation_mode("addon", "treasures", 0, 50.0)
	await _rotation_mode("addon", "animals", 0, 50.0)
	await _rotation_mode("edu", "sorting", 0, 40.0)
	_decks()
	print("BOARD SMOKE DONE")
	get_tree().quit(0)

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

func _path_level(idx: int, seconds: float) -> void:
	GameState.clear_event_game()
	GameState.current_level_index = idx
	GameState.current_loadout = [0, 1, 4, 3]
	var main: Node = await _new_main()
	main.water = 2000
	for r in range(5):
		main._place_plant(0, 1, r)
		main._place_plant(4, 0, r)
	main._place_plant(1, 2, 0)
	var launched_max := 0
	var t := 0.0
	while t < seconds and not main.game_over:
		await get_tree().process_frame
		t += get_process_delta_time()
		launched_max = max(launched_max, main.current_wave)
	print("PATH level %d: waves launched %d of %d, game_over %s, enemies %d" % [idx, main.current_wave, main.waves.size(), main.game_over, main.enemies.size()])
	main.queue_free()
	await get_tree().process_frame

func _loot_api() -> void:
	GameState.clear_event_game()
	GameState.current_level_index = 0
	GameState.current_loadout = [0, 1]
	var main: Node = await _new_main()
	main.between_waves_timer = 9999.0
	main._spawn_enemy(0, 2)
	var e: Dictionary = main.enemies[0]
	e["x"] = 600.0
	e["node"].position.x = 600.0
	var result := {"lost": false, "got": false}
	main.carry_loot(e, UiIcons.chest(30), func(_w): result["got"] = true, func(_w): result["lost"] = true)
	await _run_for(main, 100.0)
	print("LOOT escaped: lost=%s away=%s" % [result["lost"], e.has("away")])
	await _run_for(main, 5.0)
	print("LOOT returned: away=%s x=%d carrying=%s" % [e.has("away"), int(e["x"]), e.has("carrying")])
	e["x"] = 900.0
	e["node"].position.x = 900.0
	main.game_over = false
	# drugi zlodziej zabity po drodze
	main._spawn_enemy(1, 3)
	var e2: Dictionary = main.enemies.back()
	e2["x"] = 700.0
	main.carry_loot(e2, UiIcons.chest(30), func(_w): result["got"] = true)
	e2["hp"] = 0
	await _run_for(main, 1.0)
	print("LOOT recovered after kill: %s" % result["got"])
	main.queue_free()
	await get_tree().process_frame

func _rotation_mode(kind: String, id: String, stage: int, seconds: float) -> void:
	# Tryby walki z dodatkow sa od 1.3.0 wydarzeniami - uruchamiamy je jako wydarzenie.
	if EventData.index_of(id) >= 0:
		GameState.clear_event_game()
		GameState.event_index = EventData.index_of(id)
		GameState.event_started = GameState._now()
		GameState.start_event_game(stage, false)
		GameState.current_loadout = [0, 1, 4, 11]
		var event_main: Node = await _new_main()
		event_main.water = 2000
		for r in range(5):
			event_main._place_plant(0, 2, r)
		await _run_for(event_main, seconds)
		print("MODE %s: wave %d enemies %d game_over %s" % [id, event_main.current_wave, event_main.enemies.size(), event_main.game_over])
		event_main.queue_free()
		await get_tree().process_frame
		return
	var list: Array = AddonData.entries(kind)
	var idx := 0
	for i in range(list.size()):
		if list[i]["id"] == id:
			idx = i
	var entry: Dictionary = list[idx]
	GameState.rotations[kind] = {"index": idx, "started": 1, "stages": [], "stars": {}, "replays": 0, "data": {}}
	GameState.event_help_active = false
	GameState.event_stage = stage
	GameState.play_kind = kind
	GameState.current_level_index = EventData.STAGES[stage]["level_idx"]
	GameState.event_level = LevelData.event_level(entry, stage, "addon_" + id)
	GameState.current_loadout = [0, 1, 4, 11]
	var main: Node = await _new_main()
	main.water = 2000
	for r in range(5):
		main._place_plant(0, 2, r)
	await _run_for(main, seconds)
	print("MODE %s: wave %d enemies %d game_over %s" % [id, main.current_wave, main.enemies.size(), main.game_over])
	main.queue_free()
	await get_tree().process_frame

func _decks() -> void:
	for i in range(200):
		var forced: Array = GameState._random_forced_deck(i % 5)
		var single: Array = GameState._random_single_plant_deck()
		var ok := false
		for idx in forced:
			ok = ok or GameState.plant_deals_damage(idx)
		if not ok or not GameState.plant_deals_damage(single[0] if single[0] != 1 else single[1]):
			print("FAIL: talia bez rosliny zadajacej obrazenia ", forced, single)
	print("DECKS checked")
