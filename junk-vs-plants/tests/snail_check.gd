extends Node

# Test slimakow (notatki 2026-12-20, review Codexa PR #6):
# - kazda strzelajaca roslina zabija slimaka idacego od domu,
# - slimak patrzy w strone, w ktora idzie (w prawo: plik ui/snail.png bez odbicia),
# - przy slimaku za roslina pierwszy strzal idzie w obie strony, kazdy z polowa sily
#   (takze gdy przed roslina jest pusto) - Kukurydza, Pokrzywa, Aronia, Konwalia,
#   Kasztanowiec, Chryzantema, Gwiazda Betlejemska, Przebisnieg,
# - roslina nie strzela, dopoki slimak jest dalej niz SNAIL_BACK_RANGE pol za nia
#   (granica sprawdzana na zatrzymanym slimaku: dokladnie 3 pola - tak, o 1 px dalej - nie),
# - moc pocisku (trucizna Konwalii) tez jest dzielona na pol.
# Uruchomienie: Godot --headless --path . res://tests/SnailCheck.tscn

const PLANT_COL := 6

var failures := 0

func _ready() -> void:
	Engine.time_scale = 4.0
	GameState.current_profile_id = ""
	var poison_idx := -1
	for i in range(PlantData.TYPES.size()):
		if PlantData.TYPES[i]["role"] == "poison":
			poison_idx = i
	await _range_edge()
	var slow_idx := -1
	for i in range(PlantData.TYPES.size()):
		if PlantData.TYPES[i]["role"] == "slow_shot":
			slow_idx = i
	for plant_idx in [0, 3, 9, poison_idx, slow_idx, 22, 24, 25, 4, 11]:
		await _snail_vs(plant_idx)
	print("SNAIL CHECK DONE, failures: %d" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _fail(msg: String) -> void:
	failures += 1
	print("FAIL: " + msg)

func _snail_vs(plant_idx: int) -> void:
	var pt: Dictionary = PlantData.TYPES[plant_idx]
	var name: String = pt["name"]
	GameState.clear_event_game()
	GameState.event_index = EventData.index_of("two_sides")
	GameState.event_started = GameState._now()
	GameState.start_event_game(0, false)
	GameState.current_loadout = [plant_idx, 1]
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.between_waves_timer = 9999.0
	main.water = 2000
	main._place_plant(plant_idx, PLANT_COL, 2)
	main.modes.spawn_snail(2)
	var snail: Dictionary = main.enemies.back()
	var icon: Node = snail["node"]
	if icon is TextureRect and icon.flip_h:
		_fail("slimak idacy w prawo jest odbity (patrzy w lewo)")
	var plant: Dictionary = main.grid_occupancy[PLANT_COL][2]
	var plant_x: float = plant["base_pos"].x
	var split_role: bool = ["shooter", "slow_shot", "poison", "splash", "volley", "lob", "tri_shot"].has(pt["role"])
	var seen := {}
	var first_checked := false
	var t := 0.0
	while t < 90.0 and main.enemies.has(snail):
		await get_tree().process_frame
		t += get_process_delta_time()
		var fresh := []
		for p in main.projectiles:
			if not seen.has(p["id"]):
				seen[p["id"]] = true
				if p["row"] == 2:
					fresh.append({"dir": p.get("dir", 1.0), "dmg": p["dmg"], "power": p["power"]})
		for l in main.lobs:
			if not seen.has(l):
				seen[l] = true
				fresh.append({"dir": -1.0 if l["land_x"] < plant_x else 1.0, "dmg": l["dmg"], "power": -1.0})
		if fresh.is_empty() or not split_role or first_checked:
			continue
		first_checked = true
		var gap_cells: float = (plant_x - snail["x"]) / main.CELL
		# Tolerancja: ruch slimaka w jednej klatce (tempo x4).
		if gap_cells > main.SNAIL_BACK_RANGE + 0.05:
			_fail("%s strzela, gdy slimak jest %.1f pola za nia (zasieg %d)" % [name, gap_cells, main.SNAIL_BACK_RANGE])
		_check_split(main, plant, pt, fresh)
	if split_role and not first_checked:
		_fail("%s nie strzelila ani razu" % name)
	if main.enemies.has(snail):
		_fail("slimak przezyl obok %s" % name)
	print("SNAIL vs %s: killed=%s after %.1fs, plant hp %d/%d" % [name, not main.enemies.has(snail), t, plant["hp"], plant["max_hp"]])
	main.queue_free()
	await get_tree().process_frame

# Pierwszy strzal przy slimaku za roslina: w obie strony, kazdy z polowa sily.
func _check_split(main: Node, plant: Dictionary, pt: Dictionary, fresh: Array) -> void:
	var name: String = pt["name"]
	var full: float = pt["dmg"] * main._plant_boost(plant) * plant["power"]
	var half: float = full * main.SNAIL_SPLIT
	var fwd := fresh.filter(func(s): return s["dir"] > 0.0)
	var back := fresh.filter(func(s): return s["dir"] < 0.0)
	if fwd.is_empty() or back.is_empty():
		_fail("%s: pierwszy strzal nie idzie w obie strony (w prawo %d, w lewo %d)" % [name, fwd.size(), back.size()])
		return
	for s in fresh:
		if absf(s["dmg"] - half) > 0.01:
			_fail("%s: pocisk %s ma %.2f obrazen zamiast %.2f (polowa z %.2f)" % [name, "w lewo" if s["dir"] < 0 else "w prawo", s["dmg"], half, full])
		if pt["role"] == "poison" and absf(s["power"] - plant["power"] * main.SNAIL_SPLIT) > 0.001:
			_fail("%s: moc pocisku %.2f zamiast %.2f (trucizna bylaby podwojna)" % [name, s["power"], plant["power"] * main.SNAIL_SPLIT])
	print("OK split %s: %d w prawo + %d w lewo po %.2f" % [name, fwd.size(), back.size(), half])

# Granica zasiegu na zatrzymanym slimaku (review Codexa PR #6, ponowne).
func _range_edge() -> void:
	GameState.clear_event_game()
	GameState.event_index = EventData.index_of("two_sides")
	GameState.event_started = GameState._now()
	GameState.start_event_game(0, false)
	GameState.current_loadout = [0, 1]
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.between_waves_timer = 9999.0
	main.water = 2000
	main._place_plant(0, PLANT_COL, 2)
	main.modes.spawn_snail(2)
	var snail: Dictionary = main.enemies.back()
	var plant: Dictionary = main.grid_occupancy[PLANT_COL][2]
	var edge: float = plant["base_pos"].x - main.CELL * main.SNAIL_BACK_RANGE
	for c in [[edge, true, "dokladnie 3 pola"], [edge - 1.0, false, "3 pola i 1 px"], [plant["base_pos"].x - main.CELL, true, "1 pole"]]:
		snail["x"] = c[0]
		var found: bool = not main._snail_behind_plant(plant).is_empty()
		if found != c[1]:
			_fail("slimak %s za roslina: wykryty=%s, oczekiwane %s" % [c[2], found, c[1]])
		else:
			print("OK zasieg: slimak %s za roslina, wykryty=%s" % [c[2], found])
	main.queue_free()
	await get_tree().process_frame
