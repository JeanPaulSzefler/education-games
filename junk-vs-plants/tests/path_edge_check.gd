extends Node

# Granica trawy i zwirowej sciezki (10. kolumna, notatki 2026-12-20). Uruchamiac przed
# kazda nowa wersja (tests/run_all.sh). Dla kazdego rodzaju ataku z pociskiem:
#  A) smiec, ktory wlasnie zszedl ze sciezki (lewa krawedz 1 px przed SAFE_X), MUSI
#     dostac obrazenia - pocisk nie moze zniknac za wczesnie;
#  B) smiec na sciezce (lewa krawedz 2 px za SAFE_X) NIE MOZE dostac obrazen, a zaden
#     pocisk prosty nie moze zostac na sciezce dluzej niz jedna klatke.
# Kazdy przypadek przy zwyklym tempie i przy tempie x6 (duze kroki = przyciecia telefonu).
# Uruchomienie: Godot --headless --path . res://tests/PathEdgeCheck.tscn  (kod wyjscia 1 = blad)

# [roslina, kolumna, rzad rosliny, rzad smiecia, opis]
const CASES := [
	[0, 0, 2, 2, "Kukurydza"],
	[3, 0, 2, 2, "Pokrzywa (przebija)"],
	[9, 6, 2, 2, "Aronia (salwa)"],
	[24, 0, 2, 2, "Chryzantema (rozprysk)"],
	[25, 0, 1, 2, "Gwiazda Betlejemska (rzad obok)"],
	[22, 0, 2, 2, "Kasztanowiec (luk)"],
	[11, 0, 2, 2, "Roza (ten sam rzad)"],
	[11, 0, 0, 4, "Roza (pod katem, z innego rzedu)"],
	[11, 6, 0, 4, "Roza (stromo, blisko sciezki)"],
	[11, 7, 4, 0, "Roza (stromo w gore)"],
]
const HIT_LIMIT := 15.0
const SAFE_WAIT := 6.0

var failures := 0

func _ready() -> void:
	GameState.current_profile_id = ""
	for scale in [1.0, 6.0]:
		Engine.time_scale = scale
		for c in CASES:
			await _case(c, scale, true)
			await _case(c, scale, false)
	Engine.time_scale = 1.0
	print("PATH EDGE CHECK DONE, failures: %d" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _case(c: Array, scale: float, off_path: bool) -> void:
	GameState.clear_event_game()
	GameState.current_level_index = 20
	GameState.current_loadout = [c[0], 1]
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.between_waves_timer = 99999.0
	main.water = 5000
	for e in main.enemies.duplicate():
		e["node"].queue_free()
		main.enemies.erase(e)
	main._place_plant(c[0], c[1], c[2])
	var x: float = main.SAFE_X - 1.0 if off_path else main.SAFE_X + 2.0
	main._spawn_enemy(0, c[3], x)
	var e: Dictionary = main.enemies.back()
	e["speed"] = 0.0
	e["hp"] = 100000
	e["max_hp"] = 100000
	var t := 0.0
	var limit := HIT_LIMIT if off_path else SAFE_WAIT
	var stray := 0
	while t < limit and not main.game_over:
		await get_tree().process_frame
		t += get_process_delta_time()
		e["x"] = x
		e["node"].position.x = x
		for p in main.projectiles:
			if p.get("dir", 1.0) > 0.0 and p["x"] > main.SAFE_X:
				stray += 1
		if off_path and e["hp"] < 100000:
			break
	var hurt: bool = e["hp"] < 100000
	var where := "tuz przed sciezka" if off_path else "na sciezce"
	var ok: bool = hurt if off_path else (not hurt and stray == 0)
	print("%s %s, smiec %s, tempo x%d: obrazenia=%s, pociski na sciezce=%d" % ["OK  " if ok else "FAIL", c[4], where, int(scale), hurt, stray])
	if not ok:
		failures += 1
	main.queue_free()
	await get_tree().process_frame
