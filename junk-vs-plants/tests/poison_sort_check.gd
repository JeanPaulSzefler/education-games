extends Node

# Test (review Codexa PR #6): w Sortowaniu smieci trucizna Konwalii liczy kolor
# pojemnika tak samo jak bezposrednie trafienie (zgodny x2, niezgodny x0,5).
# Uruchomienie: Godot --headless --path . res://tests/PoisonSortCheck.tscn

var failures := 0

func _ready() -> void:
	GameState.current_profile_id = ""
	var k := -1
	for i in range(PlantData.TYPES.size()):
		if PlantData.TYPES[i]["role"] == "poison":
			k = i
	var pt: Dictionary = PlantData.TYPES[k]
	# Dodatek Sortowanie smieci (jak w tests/screenshots.gd).
	GameState.clear_event_game()
	var list: Array = AddonData.entries("edu")
	var idx := 0
	for i in range(list.size()):
		if list[i]["id"] == "sorting":
			idx = i
	GameState.rotations["edu"] = {"index": idx, "started": 1, "stages": [], "stars": {}, "replays": 0, "data": {}}
	GameState.event_help_active = false
	GameState.event_stage = 0
	GameState.play_kind = "edu"
	GameState.current_level_index = EventData.STAGES[0]["level_idx"]
	GameState.event_level = LevelData.event_level(list[idx], 0, "addon_sorting")
	GameState.current_loadout = [k, 1]
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.between_waves_timer = 9999.0
	if not main.modes.rules.has("sorting"):
		print("FAIL: Sortowanie nie wlaczone")
		get_tree().quit(1)
		return
	if not main.modes.plant_bins.has(k):
		main.modes.plant_bins[k] = AddonData.BIN_YELLOW
	var bin: String = main.modes.plant_bins[k]
	var other: String = AddonData.BIN_BLUE if bin != AddonData.BIN_BLUE else AddonData.BIN_BLACK
	for case in [[bin, main.modes.SORT_MATCH, "zgodny kolor"], [other, main.modes.SORT_MISMATCH, "inny kolor"]]:
		main._spawn_enemy(0, 2)
		var e: Dictionary = main.enemies.back()
		e["bin"] = case[0]
		main._projectile_hit_effects({"src": k, "power": 1.0, "dmg": pt["dmg"]}, e)
		var want: float = pt["poison_dps"] * case[1]
		var ok: bool = absf(e.get("poison_dps", 0.0) - want) < 0.01
		print(("OK" if ok else "FAIL") + ": trucizna Konwalii, %s: %.1f HP/s (oczekiwane %.1f)" % [case[2], e.get("poison_dps", 0.0), want])
		if not ok:
			failures += 1
	print("POISON SORT CHECK DONE, failures: %d" % failures)
	get_tree().quit(1 if failures > 0 else 0)
