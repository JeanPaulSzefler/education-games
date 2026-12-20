extends Node

# Test slimakow (notatki 2026-12-20): w Ataku z dwoch stron Kukurydza i Aronia
# strzelaja do slimaka za soba, a slimak patrzy w strone, w ktora idzie.
# Uruchomienie: Godot --headless --path . res://tests/SnailCheck.tscn

func _ready() -> void:
	Engine.time_scale = 4.0
	GameState.current_profile_id = ""
	for plant_idx in [0, 3, 9, 22, 24, 25, 4, 11]:
		await _snail_vs(plant_idx)
	print("SNAIL CHECK DONE, failures: %d" % failures)
	get_tree().quit(1 if failures > 0 else 0)

var failures := 0

func _snail_vs(plant_idx: int) -> void:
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
	main._place_plant(plant_idx, 2, 2)
	main.modes.spawn_snail(2)
	var snail: Dictionary = main.enemies.back()
	var file_icon: Node = snail["node"]
	var flip := "n/a"
	if file_icon is TextureRect:
		flip = str(file_icon.flip_h)
	var plant: Dictionary = main.grid_occupancy[2][2]
	var t := 0.0
	var back_shots := 0
	while t < 40.0 and main.enemies.has(snail):
		await get_tree().process_frame
		t += get_process_delta_time()
		for p in main.projectiles:
			if p.get("dir", 1.0) < 0.0:
				back_shots += 1
	if main.enemies.has(snail):
		failures += 1
		print("FAIL: slimak przezyl obok %s" % PlantData.TYPES[plant_idx]["name"])
	print("SNAIL vs %s: killed=%s after %.1fs, plant hp %d/%d, back-shot frames %d, snail flip_h=%s" % [
		PlantData.TYPES[plant_idx]["name"], not main.enemies.has(snail), t, plant["hp"], plant["max_hp"], back_shots, flip])
	main.queue_free()
	await get_tree().process_frame
