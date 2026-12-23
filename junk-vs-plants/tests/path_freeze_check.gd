extends Node
# Test Budowania sciezki: Mrozoroslinka raz zamraza NAJBLIZSZEGO smiecia i znika.
# Dwa smieci w zasiegu: blizszy jest mniej zaawansowany na sciezce, wiec wybor
# "najdalej na sciezce" (jak u Kukurydzy) dalby inny wynik (review Codexa PR #6).
# Wynik: linie "OK"/"FAIL"; kod wyjscia 1 przy bledzie.

var fails := 0

func _ready() -> void:
	var game: Node = load("res://scenes/PathDefense.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	# Prosta sciezka od wejscia (11,3) do domku (0,3).
	game.path = []
	for x in range(game.ENTRY.x, game.HOUSE.x - 1, -1):
		game.path.append(Vector2i(x, game.ENTRY.y))
	game._start_defense()
	game.water = 1000
	game.to_spawn = 2
	game.running = false
	game.spawn_timer = 0.0
	game._spawn(0.1)
	game.spawn_timer = 0.0
	game._spawn(0.1)
	_check(game.enemies.size() == 2, "dwa smieci na sciezce")
	# Mrozoroslinka nad polem (8,3). Blizszy smiec: pole (8,3), 1 pole od niej, 3 pola od
	# wejscia. Dalszy: pole (6,3), ok. 2,2 pola od niej, ale 5 pol od wejscia.
	var near: Dictionary = game.enemies[0]
	var far: Dictionary = game.enemies[1]
	near["progress"] = 3.0
	far["progress"] = 5.0
	game.selected_tower = 2
	game._place_tower(Vector2i(8, game.ENTRY.y - 1))
	_check(game.towers.size() == 1, "mrozoroslinka posadzona")
	game._shoot(0.016)
	_check(near["frozen"] > 0.0, "zamrozony najblizszy smiec")
	_check(far["frozen"] <= 0.0, "dalszy smiec (dalej na sciezce) nie jest zamrozony")
	_check(game.towers.is_empty(), "mrozoroslinka zniknela po strzale")
	_check(absf(near["frozen"] - game.FREEZE_TIME * GameState.plant_power(5)) < 0.01, "zamrozenie trwa standardowy czas")
	# Zamrozony stoi, niezamrozony idzie dalej.
	game.running = true
	game.to_spawn = 99
	game.spawned = 2
	game.spawn_timer = 999.0
	var p_near: float = near["progress"]
	var p_far: float = far["progress"]
	var wait := 0.0
	while wait < 1.5:
		await get_tree().process_frame
		wait += get_process_delta_time()
	_check(is_equal_approx(p_near, near["progress"]), "zamrozony smiec stoi w miejscu")
	_check(far["progress"] > p_far, "niezamrozony smiec idzie dalej")
	game.running = false
	print("PATH FREEZE DONE, failures: %d" % fails)
	get_tree().quit(1 if fails > 0 else 0)

func _check(ok: bool, what: String) -> void:
	print(("OK: " if ok else "FAIL: ") + what)
	if not ok:
		fails += 1
