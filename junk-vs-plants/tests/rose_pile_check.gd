extends Node

# Roza strzela w kupke smieci, gdy na planszy nie ma szkodnikow (2026-12-20).
# Uruchomienie: Godot --headless --path . res://tests/RosePileCheck.tscn

func _ready() -> void:
	Engine.time_scale = 4.0
	GameState.current_profile_id = ""
	GameState.clear_event_game()
	GameState.current_level_index = 20
	GameState.current_loadout = [11, 1]
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.between_waves_timer = 9999.0
	main.water = 2000
	for e in main.enemies.duplicate():
		e["node"].queue_free()
		main.enemies.erase(e)
	var pile: Dictionary = main._create_pile(6, 0)
	main.junk_piles[main._cell_key(6, 0)] = pile
	main._place_plant(11, 1, 3)
	var hp_start: float = pile["hp"]
	var t := 0.0
	while t < 30.0 and main.junk_piles.has(main._cell_key(6, 0)):
		await get_tree().process_frame
		t += get_process_delta_time()
	print("ROSE PILE: start hp %d, destroyed=%s after %.1fs, hp now %d, enemies %d" % [hp_start, not main.junk_piles.has(main._cell_key(6, 0)), t, pile["hp"], main.enemies.size()])
	var destroyed: bool = not main.junk_piles.has(main._cell_key(6, 0))
	if not destroyed:
		print("FAIL: Roza nie zniszczyla kupki bez szkodnikow")
	print("ROSE PILE CHECK DONE, failures: %d" % (0 if destroyed else 1))
	get_tree().quit(0 if destroyed else 1)
