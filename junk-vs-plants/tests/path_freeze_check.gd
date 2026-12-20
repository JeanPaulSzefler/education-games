extends Node
# Test Budowania sciezki: Mrozoroslinka raz zamraza najblizszego smiecia i znika.
# Wynik: linie "OK"/"FAIL"; kod wyjscia 1 przy bledzie.

var fails := 0

func _ready() -> void:
	var game: Node = load("res://scenes/PathDefense.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	# Prosta sciezka od wejscia do domku.
	game.path = []
	for x in range(game.ENTRY.x, game.HOUSE.x - 1, -1):
		game.path.append(Vector2i(x, game.ENTRY.y))
	game._start_defense()
	game.to_spawn = 1
	game.spawn_timer = 0.0
	game.water = 1000
	game.selected_tower = 2
	game._place_tower(Vector2i(8, game.ENTRY.y - 1))
	_check(game.towers.size() == 1, "mrozoroslinka posadzona")
	var froze_at := -1.0
	var t := 0.0
	while t < 20.0 and game.enemies.size() <= 1:
		await get_tree().process_frame
		t += get_process_delta_time()
		if froze_at < 0.0 and not game.enemies.is_empty() and game.enemies[0]["frozen"] > 0.0:
			froze_at = t
			break
	_check(froze_at >= 0.0, "smiec zamrozony")
	await get_tree().process_frame
	await get_tree().process_frame
	_check(game.towers.is_empty(), "mrozoroslinka zniknela po strzale")
	if not game.enemies.is_empty():
		var e: Dictionary = game.enemies[0]
		var p0: float = e["progress"]
		var wait := 0.0
		while wait < 2.0:
			await get_tree().process_frame
			wait += get_process_delta_time()
		_check(is_equal_approx(p0, e["progress"]), "zamrozony smiec stoi w miejscu")
		_check(abs(e["frozen"] - (game.FREEZE_TIME * GameState.plant_power(5) - wait)) < 0.5, "zamrozenie trwa standardowy czas")
	game.running = false
	print("PATH FREEZE DONE, failures: %d" % fails)
	get_tree().quit(1 if fails > 0 else 0)

func _check(ok: bool, what: String) -> void:
	print(("OK: " if ok else "FAIL: ") + what)
	if not ok:
		fails += 1
