extends Node

# Zrzuty ekranu do przegladu (nie test automatyczny). Wymaga renderera (nie --headless):
#   xvfb-run -s "-screen 0 1280x720x24" Godot --path . --rendering-driver opengl3 res://tests/Screenshots.tscn
# SHOTS_DIR - katalog na pliki PNG (domyslnie user://shots). SHOTS - lista ujec po przecinku:
#   month_N (wyzwanie sezonowe, miesiac N), snail, select, path, sorting, win (ekran wygranej
#   na sciezce), win_month_N (wygrana etapu 5 wyzwania sezonowego), lose, scene:<sciezka>
const TEST_YEAR := 2030

var out_dir := "user://shots"

func _ready() -> void:
	GameState.current_profile_id = ""
	var env_dir := OS.get_environment("SHOTS_DIR")
	if env_dir != "":
		out_dir = env_dir
	DirAccess.make_dir_recursive_absolute(out_dir)
	var shots := OS.get_environment("SHOTS").split(",", false)
	for shot in shots:
		await _take(shot)
	print("SHOTS DONE")
	get_tree().quit(0)

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout

func _save(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	print("SHOT " + name)

func _main(loadout: Array) -> Node:
	GameState.current_loadout = loadout.duplicate()
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.water = 9999
	return main

func _take(shot: String) -> void:
	if shot == "lose":
		Lang.current = 0
		GameState.clear_event_game()
		GameState.play_kind = ""
		GameState.current_level_index = 4
		var lmain := await _main([0, 1, 3, 11, 2])
		await _wait(2.0)
		lmain._lose_game()
		await _wait(2.0)
		await _save(shot)
		lmain.queue_free()
		await get_tree().process_frame
	elif shot == "win" or shot.begins_with("win_month_"):
		Lang.current = 0
		GameState.clear_event_game()
		var loadout := [0, 1, 3, 11, 2]
		if shot == "win":
			GameState.play_kind = ""
			GameState.current_level_index = 4
			# Nastepny poziom otwarty: rosliny sprzed niego odebrane (przycisk "Nastepny poziom").
			for p_idx in range(PlantData.TYPES.size()):
				if PlantData.TYPES[p_idx].get("unlock_level", 1) == 6 and not GameState.claimed_plants.has(p_idx):
					GameState.claimed_plants.append(p_idx)
		else:
			var wm := int(shot.substr(10))
			GameState.seasonal_forced = SeasonalData.ym_of(TEST_YEAR, wm)
			GameState.refresh_seasonal()
			GameState.plant_coins = 500
			GameState.start_seasonal_game(4, false)
		var main := await _main(loadout)
		for r in range(5):
			main._place_plant(0, 1, r)
			main._place_plant(3, 3, r)
		await _wait(3.0)
		main._win_game()
		await _wait(2.5)
		await _save(shot)
		main.queue_free()
		await get_tree().process_frame
	elif shot.begins_with("month_"):
		var month := int(shot.substr(6))
		GameState.clear_event_game()
		GameState.seasonal_forced = SeasonalData.ym_of(TEST_YEAR, month)
		GameState.refresh_seasonal()
		GameState.plant_coins = 500
		GameState.start_seasonal_game(4, false)
		var own := PlantData.seasonal_of_month(month)
		var main := await _main([0, 1, 3, 11, 2, own])
		for r in range(5):
			main._place_plant(0, 1, r)
			main._place_plant(3, 3, r)
		main._place_plant(own, 5, 2)
		main.between_waves_timer = 1.0
		Engine.time_scale = 4.0
		await _wait(float(OS.get_environment("SHOT_WAIT")) if OS.get_environment("SHOT_WAIT") != "" else 60.0)
		Engine.time_scale = 1.0
		await _save(shot)
		main.queue_free()
		await get_tree().process_frame
	elif shot == "snail" or shot == "shots":
		GameState.clear_event_game()
		GameState.event_index = EventData.index_of("two_sides")
		GameState.event_started = GameState._now()
		GameState.start_event_game(0, false)
		var main := await _main([0, 1, 9, 11, 24, 25, 22])
		main.between_waves_timer = 9999.0
		var kinds := [0, 3, 9, 11, 24]
		for r in range(5):
			main._place_plant(kinds[r], 3, r)
			main.modes.spawn_snail(r)
			main._spawn_enemy(0, r)
		await _wait(2.5)
		await _save(shot)
		main.queue_free()
		await get_tree().process_frame
	elif shot == "sorting":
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
		var main := await _main([0, 1, 4, 9, 6, 2])
		for r in range(5):
			main._place_plant(0, 2, r)
		main._place_plant(9, 4, 1)
		main._place_plant(4, 4, 3)
		await _wait(6.0)
		await _save(shot)
		main.queue_free()
		await get_tree().process_frame
	elif shot == "bed_blocks":
		var game: Node = load("res://scenes/minigames/BedBlocks.tscn").instantiate()
		add_child(game)
		await get_tree().process_frame
		for i in range(game.N * game.N):
			game.board[i] = -1
		# Wiersz 3 pelny poza dwoma polami, kolumna 6 prawie pelna.
		for x in range(game.N):
			if x != 2 and x != 3:
				game.board[3 * game.N + x] = 1
		for y in range(game.N):
			if y != 3:
				game.board[y * game.N + 6] = 3
		# Grzadka 1: poziomy klocek 2x1; grzadka 2: 3x3, ktora sie nie zmiesci.
		game.pieces[0] = {"cells": [Vector2i(0, 0), Vector2i(1, 0)], "size": Vector2i(2, 1), "color": 0, "placed": false}
		game.pieces[1] = {"cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2)], "size": Vector2i(3, 3), "color": 4, "placed": false}
		for y in range(game.N):
			for x in range(game.N):
				if (x + y) % 3 == 0 and game.board[y * game.N + x] == -1 and y != 3:
					game.board[y * game.N + x] = 2
		game.drag_index = 0
		game.drag_pos = game.BOARD_POS + Vector2(3 * game.CELL, 3.5 * game.CELL + game.DRAG_LIFT)
		await _wait(0.5)
		await _save(shot)
		game.queue_free()
		await get_tree().process_frame
	elif shot == "garden_bee":
		var garden: Node = load("res://scenes/Garden.tscn").instantiate()
		add_child(garden)
		await get_tree().process_frame
		if garden.bee == null:
			garden._spawn_bee()
		garden._select_tool(garden.TOOL_BEE)
		await _wait(0.6)
		await _save(shot)
		garden.queue_free()
		await get_tree().process_frame
	elif shot.begins_with("scene:"):
		var node: Node = load(shot.substr(6)).instantiate()
		add_child(node)
		await _wait(1.5)
		await _save(shot.get_file().get_basename())
		node.queue_free()
		await get_tree().process_frame
