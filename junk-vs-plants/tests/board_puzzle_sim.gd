extends Node

# Symulacja Zagadek obronnych na prawdziwej planszy (scenes/Main.tscn): dla kazdej
# planszy sprawdza, ze zamierzone rozwiazanie wygrywa, a "Kukurydza wszedzie"
# (jak najwiecej Kukurydz w kolumnie 0, rzad po rzedzie) przegrywa.
# Uruchomienie: Godot --headless --path . res://tests/BoardPuzzleSim.tscn
# Bez profilu (current_profile_id = "") nic nie jest zapisywane.

const TIME_SCALE := 6.0
const MAX_GAME_SECONDS := 260.0

# Rozwiazania: [indeks rosliny, kolumna, rzad]
const SOLUTIONS := [
	[[0, 0, 0], [0, 0, 4], [8, 7, 1], [8, 7, 3]],
	[[3, 0, 1], [0, 0, 2], [8, 7, 0], [8, 7, 4]],
	[[6, 3, 2], [0, 0, 0], [0, 0, 4]],
	[[3, 0, 0], [3, 0, 2], [0, 0, 1], [8, 7, 3]],
	[[6, 3, 2], [3, 0, 0], [3, 0, 4]],
]

var failures := 0

func _ready() -> void:
	Engine.time_scale = TIME_SCALE
	GameState.current_profile_id = ""
	var only := -1
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--stage="):
			only = int(arg.substr(8))
	for stage in range(AddonData.PUZZLES.size()):
		if only >= 0 and stage != only:
			continue
		var win_plan: bool = await _run(stage, SOLUTIONS[stage])
		print("PUZZLE %d intended solution wins: %s" % [stage, win_plan])
		if not win_plan:
			failures += 1
		var corn_plan := _corn_everywhere(stage)
		var win_corn: bool = await _run(stage, corn_plan)
		print("PUZZLE %d corn everywhere (%d corns) wins: %s" % [stage, corn_plan.size(), win_corn])
		if win_corn:
			failures += 1
	print("PUZZLE SIM DONE, failures: %d" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _corn_everywhere(stage: int) -> Array:
	var puzzle: Dictionary = AddonData.PUZZLES[stage]
	var fixed_rows := []
	for entry in puzzle["plants"]:
		fixed_rows.append(entry[2])
	var water: int = puzzle["water"]
	var plan := []
	for row in range(5):
		if fixed_rows.has(row) or water < PlantData.TYPES[0]["cost"]:
			continue
		plan.append([0, 0, row])
		water -= PlantData.TYPES[0]["cost"]
	return plan

# Uruchamia plansze Zagadki (od 1.3.0 wydarzenie) z podanymi roslinami; zwraca
# true przy wygranej.
func _run(stage: int, plan: Array) -> bool:
	GameState.clear_event_game()
	GameState.event_index = EventData.index_of("puzzle")
	GameState.event_started = GameState._now()
	GameState.start_event_game(stage, false)
	GameState.current_loadout = AddonData.PUZZLES[stage]["deck"].duplicate()
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	for p in plan:
		var err: String = main._place_plant(p[0], p[1], p[2])
		if err != "":
			print("  placement error %s: %s" % [str(p), err])
	main.modes.puzzle_button.pressed.emit()
	var elapsed := 0.0
	while not main.game_over and elapsed < MAX_GAME_SECONDS:
		await get_tree().process_frame
		elapsed += get_process_delta_time() * 1.0
	var won: bool = main.game_over and main.message_label.text == Lang.t("win_message")
	main.queue_free()
	await get_tree().process_frame
	return won
