extends Node

# Dymny test miksowania (6.1-6.5): harmonogram okresow wydarzen i dodatkow (zegar
# przesuwany przez GameState.time_offset), zasady laczenia (MixRules), zapis oraz
# plansza dla KAZDEJ zgodnej pary wydarzen (kilka sekund gry z pomocami).
# Szuka bledow w logu (SCRIPT ERROR); linie "FAIL" to niespelnione oczekiwania.
# Uruchomienie: Godot --headless --path . res://tests/MixSmoke.tscn [-- shard=0/4] [-- nopairs]
# (shard=k/n uruchamia co n-ta pare od k, nopairs pomija plansze - tylko logika).

const RUN_SECONDS := 6.0
const MAX_FRAMES := 3000000
const LOADOUT := [0, 1, 4, 11, 9, 3]
const PERIOD := 5 * 86400 + 1
const ADDON_PERIOD := 7 * 86400 + 1

var frames := 0
var failures := 0
var shard := 0
var shards := 1
var run_pairs := true

func _process(_delta: float) -> void:
	frames += 1
	if frames > MAX_FRAMES:
		print("MIX SMOKE: przekroczony limit klatek")
		get_tree().quit(2)

func _ready() -> void:
	GameState.current_profile_id = ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("shard="):
			var parts := arg.substr(6).split("/")
			shard = int(parts[0])
			shards = maxi(1, int(parts[1]))
		if arg == "nopairs":
			run_pairs = false
	_rules()
	_schedule_first_pass_and_cycle()
	_mix_choice_rules()
	_addon_schedule()
	_test_code_progress()
	_save_roundtrip()
	if run_pairs:
		Engine.time_scale = 8.0
		await _all_pairs()
	Engine.time_scale = 1.0
	print("MIX SMOKE DONE, failures: %d" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		print("FAIL: " + what)

func _fresh() -> void:
	GameState._reset_progress()
	GameState.time_offset = 0

# --- Zasady laczenia (6.3) ---
func _rules() -> void:
	_check(EventData.ROTATION.size() == 36, "36 wydarzen")
	var ids := []
	for e in EventData.ROTATION:
		ids.append(e["id"])
	var pairs := MixRules.compatible_pairs(ids)
	print("MIX: zgodnych par %d z %d" % [pairs.size(), 36 * 35 / 2])
	_check(not MixRules.compatible("puzzle", "night") and not MixRules.compatible("giants", "puzzle"), "zagadka nie miksuje sie")
	_check(not MixRules.compatible("plant_belt", "sky_drops") and not MixRules.compatible("boss_rush", "relay") and not MixRules.compatible("night", "fog"), "pary niezgodne")
	_check(MixRules.compatible("night", "giants"), "zgodna para")
	_check(MixRules.compatible("fog", "narrow") == MixRules.compatible("narrow", "fog"), "symetria")
	var m := MixRules.merged("fast", "giants")
	_check(is_equal_approx(m["enemy_hp"], 1.5) and is_equal_approx(m["enemy_speed"], 1.4) and is_equal_approx(m["enemy_count"], 0.5), "mnozniki mnozone")
	_check(m["planting"] == "belt", "tasma wygrywa")
	_check(MixRules.merged("giants", "giant")["enemy_hp"] == 3.0, "limit hp 3,0")
	_check(MixRules.merged("fast", "transplant")["enemy_speed"] == 2.0, "limit speed 2,0")
	_check(MixRules.merged("narrow", "swarm")["enemy_count"] == 2.0, "limit count 2,0")
	_check(MixRules.merged("boss_rush", "tree")["final_rubies"] == 3, "rubiny razem najwyzej 3")
	_check(MixRules.merged("cleanup", "no_losses")["final_rubies"] == 3, "rubiny: suma 1+2")
	var u := MixRules.merged("night", "storm")
	_check(u.get("darkness", false) and u.get("storm", false) and u["id"] == "mix:night+storm", "flagi sumuja sie")
	_check(EventData.level_idx(u, 0) == 1 and EventData.level_idx(u, 3) == EventData.STAGES[2]["level_idx"], "trudnosc o stopien nizej")
	_check(MixRules.merged("night", "storm") == MixRules.merged("storm", "night"), "kolejnosc argumentow bez znaczenia")
	_check(u["helps"].size() == 2, "dwie pomoce w miksie")
	for pair in pairs:
		var rules := MixRules.merged(pair[0], pair[1])
		_check(not rules.is_empty() and rules.has("planting") and rules["mix_ids"].size() == 2, "merge " + str(pair))

# --- Harmonogram wydarzen (6.1) ---
# Przewija czas o jeden okres i zwraca opis okresu: {"mix": bool, "index": int}.
func _step_event() -> void:
	GameState.time_offset += PERIOD
	GameState.refresh_event()

func _pick_any_pair() -> void:
	var pairs: Array = GameState.mix_unplayed_pairs()
	if pairs.is_empty():
		var ids: Array = GameState.mix_pool()
		var all: Array = MixRules.compatible_pairs(ids)
		GameState.choose_mix(all[0])
	else:
		GameState.choose_mix(pairs[0])

func _schedule_first_pass_and_cycle() -> void:
	_fresh()
	GameState.refresh_event()
	# Oczekiwany ciag: 6 zwyklych, miks, 6 zwyklych, miks... az 36 zwyklych, potem M M M Z.
	var expected := []
	for k in range(EventData.ROTATION.size()):
		expected.append({"mix": false, "index": k})
		if (k + 1) % EventData.MIX_EVERY == 0 and k + 1 < EventData.ROTATION.size():
			expected.append({"mix": true})
	var first_pass_len := expected.size()
	var mixes_first := 0
	var seen_played := {}
	for p in range(first_pass_len):
		var want: Dictionary = expected[p]
		var is_mix: bool = GameState.event_mix_period
		_check(is_mix == want["mix"], "okres %d: miks=%s, oczekiwano %s" % [p, is_mix, want["mix"]])
		if is_mix:
			mixes_first += 1
			_check(GameState.mix_needs_choice() and GameState.current_event().is_empty(), "miks bez wyboru: brak zasad")
			var pool: Array = GameState.mix_pool()
			_check(pool.size() == GameState.event_index, "pula miksu = wydarzenia juz grane (%d vs %d)" % [pool.size(), GameState.event_index])
			_pick_any_pair()
			var chosen: Array = GameState.mix_choice
			_check(chosen.size() == 2 and pool.has(chosen[0]) and pool.has(chosen[1]), "wybrana para z puli")
			_check(GameState.current_event().get("mix", false), "current_event = zasady miksu")
			seen_played[MixRules.pair_key(chosen[0], chosen[1])] = true
		else:
			_check(GameState.event_index == want["index"], "okres %d: wydarzenie %d, oczekiwano %d" % [p, GameState.event_index, want["index"]])
			_check(GameState.current_event()["id"] == EventData.ROTATION[want["index"]]["id"], "zwykle wydarzenie zgodne z indeksem")
		_step_event()
	_check(mixes_first == 5, "5 miksow w pierwszym przejsciu (%d)" % mixes_first)
	_check(GameState.event_pass_done, "po 36 wydarzeniach: przejscie zakonczone")
	# Cykl: M M M Z, a zwykle to najdawniej grane wydarzenie.
	var plain_seen := {}
	for p in range(24):
		var pos := p % 4
		var is_mix: bool = GameState.event_mix_period
		_check(is_mix == (pos < 3), "cykl %d: miks=%s" % [p, is_mix])
		if is_mix:
			_check(GameState.mix_pool().size() == 36, "cykl: pula wszystkie 36")
			_pick_any_pair()
			_check(GameState.mix_choice.size() == 2, "cykl: para wybrana")
		else:
			# Najdawniej grane: zadne inne nie ma mniejszego numeru okresu.
			var idx := GameState.event_index
			var my_id: String = EventData.ROTATION[idx]["id"]
			_check(GameState.current_event()["id"] == my_id, "cykl: zwykle wydarzenie")
			plain_seen[idx] = true
		_step_event()
	# Zwykle wydarzenia w cyklu nie powtarzaja sie w sasiednich cyklach z rzedu (najdawniej grane).
	_check(plain_seen.size() >= 5, "cykl: roznorodne zwykle wydarzenia (%d)" % plain_seen.size())
	# Najdawniej grane: bezposredni test funkcji.
	GameState.event_last_played = {}
	for i in range(EventData.ROTATION.size()):
		GameState.event_last_played[EventData.ROTATION[i]["id"]] = 100 + (i + 7) % 36
	_check(GameState._least_recent_event() == 29, "najdawniej grane = min numeru okresu (%d)" % GameState._least_recent_event())

# --- Wybor pary (6.2) ---
func _mix_choice_rules() -> void:
	_fresh()
	GameState.event_index = 8
	GameState.event_started = GameState._now()
	GameState.event_mix_period = true
	GameState.mix_choice = []
	_check(GameState.mix_needs_choice(), "miks czeka na wybor")
	_check(not GameState.choose_mix(["night", "storm"]) and GameState.mix_choice.is_empty(), "wydarzenie spoza puli (jeszcze nie bylo) odrzucone")
	_check(not GameState.choose_mix(["plant_belt", "sky_drops"]), "para niezgodna odrzucona")
	_check(not GameState.choose_mix(["sky_drops"]), "pojedyncze wydarzenie odrzucone, gdy sa jeszcze niegrane pary")
	_check(GameState.choose_mix(["sky_drops", "night"]), "zgodna para przyjeta")
	_check(GameState.mix_choice == ["sky_drops", "night"] or GameState.mix_choice == ["night", "sky_drops"], "wybor zapisany")
	_check(not GameState.choose_mix(["fog", "cleanup"]), "wybor zablokowany do konca okresu")
	_check(GameState.is_mix_pair_played("night", "sky_drops"), "para w historii")
	# Wszystkie zgodne pary z puli zagrane: wolna wybor.
	GameState.mix_choice = []
	for pair in MixRules.compatible_pairs(GameState.mix_pool()):
		var key := MixRules.pair_key(pair[0], pair[1])
		if not GameState.mix_history.has(key):
			GameState.mix_history.append(key)
	_check(GameState.mix_free_choice(), "wszystkie pary zagrane -> wolny wybor")
	_check(GameState.choose_mix(["night", "sky_drops"]), "zagrana para wybieralna po wyczerpaniu")
	GameState.mix_choice = []
	_check(GameState.choose_mix(["fast"]) and GameState.current_event()["id"] == "fast", "pojedyncze wydarzenie po wyczerpaniu")
	# Pomoc: kazda osobno.
	GameState.mix_choice = ["night", "sky_drops"]
	GameState._mix_cache = {}
	GameState.plant_coins = 500
	var ev := GameState.current_event()
	_check(ev["helps"].size() == 2, "miks ma 2 pomoce")
	_check(GameState.buy_event_help("night") and GameState.plant_coins == 460, "kupno pomocy nocy (40)")
	_check(not GameState.buy_event_help("night"), "ta sama pomoc drugi raz nie")
	_check(GameState.start_event_game(0, true, ["night", "sky_drops"]) and GameState.plant_coins == 410, "start z dwiema pomocami: zaplacono tylko druga (50)")
	_check(GameState.event_help_types.has("lantern") and GameState.event_help_types.has("start_water"), "typy pomocy przekazane do planszy")
	GameState.clear_event_game()

# --- Dodatki po przejsciu (6.4) ---
func _addon_schedule() -> void:
	_fresh()
	var kind := AddonData.KIND_ADDON
	GameState.refresh_rotation(kind)
	var size := AddonData.ADDONS.size()
	for p in range(size):
		_check(int(GameState.rotations[kind]["index"]) == p, "dodatek: okres %d ma indeks %d" % [p, GameState.rotations[kind]["index"]])
		_check(not GameState.addon_choice_pending(), "dodatek: bez wyboru w pierwszym przejsciu")
		GameState.time_offset += ADDON_PERIOD
		GameState.refresh_rotation(kind)
	_check(GameState.rotations[kind]["pass_done"] and GameState.addon_choice_pending(), "po przejsciu: okres wyboru gracza")
	var history := []
	for p in range(40):
		var rot: Dictionary = GameState.rotations[kind]
		var current_id: String = AddonData.ADDONS[int(rot["index"])]["id"]
		if p % 2 == 0:
			_check(GameState.addon_choice_pending(), "okres %d po przejsciu: wybor gracza" % p)
			var wanted: String = AddonData.ADDONS[(p * 5 + 3) % size]["id"]
			_check(GameState.choose_addon(wanted) and GameState.rotation_entry(kind)["id"] == wanted, "wybor dodatku")
			_check(not GameState.addon_choice_pending() and not GameState.choose_addon("memory"), "wybor zablokowany po wyborze")
			current_id = wanted
		else:
			_check(not GameState.addon_choice_pending(), "okres %d po przejsciu: losowanie" % p)
			# Wylosowany nie powtarza ostatnich 3 wpisow.
			var last_three := history.slice(maxi(0, history.size() - 3))
			_check(not last_three.has(current_id), "losowanie bez powtorzen ostatnich 3 (%s w %s)" % [current_id, str(last_three)])
		history.append(current_id)
		GameState.time_offset += ADDON_PERIOD
		GameState.refresh_rotation(kind)
	_check(GameState.rotation_entry(AddonData.KIND_EDU)["id"] != "", "rotacja edukacyjna dziala")

# --- Kod testowy: zachowanie postepow (6.5) ---
func _test_code_progress() -> void:
	_fresh()
	var kind := AddonData.KIND_ADDON
	GameState.refresh_rotation(kind)
	var rot: Dictionary = GameState.rotations[kind]
	var first_id: String = AddonData.ADDONS[int(rot["index"])]["id"]
	rot["stages"] = [0, 1]
	rot["stars"] = {"1": 2}
	rot["replays"] = 3
	rot["data"] = {"x": 5}
	GameState.switch_rotation(kind, 5, true)
	_check(GameState.rotations[kind]["stages"].is_empty() and GameState.rotations[kind]["data"].is_empty(), "nowy dodatek: czysty postep")
	_check(GameState.rotation_saved_progress[kind].has(first_id), "postep zachowany w przechowalni")
	_check(GameState.rotation_seconds_left(kind) >= AddonData.DURATION_DAYS * 86400 - 5, "nowy dodatek: pelne 7 dni")
	GameState.switch_rotation(kind, 0, false)
	_check(GameState.rotations[kind]["stages"] == [0, 1] and GameState.rotations[kind]["replays"] == 3, "powrot: postep przywrocony")
	_check(int(GameState.rotations[kind]["data"].get("x", 0)) == 5 and int(GameState.rotations[kind]["stars"].get("1", 0)) == 2, "powrot: dane i gwiazdki")
	_check(not GameState.rotation_saved_progress.has(kind) or not GameState.rotation_saved_progress[kind].has(first_id), "przechowalnia oprozniona po powrocie")
	# Nie zapisuj: postep przepada, a stary zapis tez.
	GameState.rotations[kind]["stages"] = [2]
	GameState.switch_rotation(kind, 3, false)
	GameState.switch_rotation(kind, 0, false)
	_check(GameState.rotations[kind]["stages"].is_empty(), "nie zapisuj: postep przepadl")
	# Gry edukacyjne: ten sam mechanizm i pelny czas (5 dni).
	var edu := AddonData.KIND_EDU
	GameState.refresh_rotation(edu)
	GameState.rotations[edu]["stages"] = [1]
	GameState.switch_rotation(edu, 2, true)
	_check(GameState.rotation_seconds_left(edu) >= 5 * 86400 - 5, "gra edukacyjna: pelne 5 dni")
	GameState.switch_rotation(edu, 0, false)
	_check(GameState.rotations[edu]["stages"] == [1], "gra edukacyjna: postep przywrocony")
	# Wydarzenie i miks.
	_fresh()
	GameState.refresh_event()
	GameState.event_completed_stages = [0]
	GameState.switch_to_mix(true)
	_check(GameState.mix_needs_choice() and GameState.event_completed_stages.is_empty(), "kod testowy: wymuszony miks")
	_check(GameState.event_saved_progress.has("plant_belt"), "kod testowy: postep wydarzenia zachowany")
	GameState.event_index = 8
	GameState.choose_mix(["night", "sky_drops"])
	GameState.event_completed_stages = [0, 1]
	GameState.switch_event(0, true)
	_check(GameState.event_saved_progress.has("mix:sky_drops+night"), "kod testowy: postep miksu zachowany")
	GameState.switch_to_mix(false)
	GameState.event_index = 8
	GameState.choose_mix(["night", "sky_drops"])
	_check(GameState.event_completed_stages == [0, 1], "powrot do pary: postep miksu przywrocony")

# --- Zapis i odczyt nowych pol ---
func _save_roundtrip() -> void:
	_fresh()
	GameState.current_profile_id = "mixsmoke"
	GameState.refresh_event()
	GameState.event_index = 9
	GameState.event_started = GameState._now()
	GameState.event_mix_period = true
	GameState.mix_choice = []
	GameState.choose_mix(["night", "giants"])
	GameState.event_pass_done = true
	GameState.event_cycle_pos = 2
	GameState.event_periods_since_mix = 4
	GameState.event_mix_prepaid = ["night"]
	GameState.refresh_rotation(AddonData.KIND_ADDON)
	GameState.rotations[AddonData.KIND_ADDON]["pass_done"] = true
	GameState.rotations[AddonData.KIND_ADDON]["after"] = 3
	GameState.rotations[AddonData.KIND_ADDON]["choose_pending"] = true
	GameState.rotations[AddonData.KIND_ADDON]["recent"] = ["memory", "catch"]
	GameState.rotation_saved_progress = {"addon": {"memory": {"stages": [1], "stars": {}, "replays": 0, "data": {}}}}
	GameState.save_progress()
	var history: Array = GameState.mix_history.duplicate()
	var serial := GameState.event_serial
	GameState.rotation_saved_progress = {}
	GameState._reset_progress()
	GameState.load_progress()
	_check(GameState.event_mix_period and GameState.mix_choice == ["night", "giants"], "zapis: miks i wybor")
	_check(GameState.mix_history == history and GameState.event_serial == serial, "zapis: historia i licznik")
	_check(GameState.event_pass_done and GameState.event_cycle_pos == 2 and GameState.event_periods_since_mix == 4, "zapis: liczniki harmonogramu")
	_check(GameState.event_mix_prepaid == ["night"], "zapis: kupione pomoce miksu")
	var rot: Dictionary = GameState.rotations[AddonData.KIND_ADDON]
	_check(rot["pass_done"] and int(rot["after"]) == 3 and rot["choose_pending"] and rot["recent"] == ["memory", "catch"], "zapis: licznik dodatkow, wybor, ostatnie")
	_check(GameState.rotation_saved_progress.has("addon") and GameState.rotation_saved_progress["addon"].has("memory"), "zapis: przechowalnia rotacji")
	_check(GameState.current_event().get("mix", false), "zapis: zasady miksu po wczytaniu")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save_mixsmoke.json"))
	GameState.current_profile_id = ""

# --- Plansza dla kazdej zgodnej pary ---
func _all_pairs() -> void:
	_fresh()
	var ids := []
	for e in EventData.ROTATION:
		ids.append(e["id"])
	var pairs := MixRules.compatible_pairs(ids)
	var done := 0
	var crashed_free := 0
	for i in range(pairs.size()):
		if i % shards != shard:
			continue
		var pair: Array = pairs[i]
		var with_help: bool = i % 2 == 0
		var stage := i % EventData.STAGES.size()
		print("MIX PAIR %d/%d %s+%s stage %d%s" % [i, pairs.size(), pair[0], pair[1], stage, " +help" if with_help else ""])
		await _run_pair(pair[0], pair[1], stage, with_help)
		done += 1
	print("MIX PAIRS run: %d of %d (shard %d/%d)" % [done, pairs.size(), shard, shards])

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

func _run_pair(a: String, b: String, stage: int, with_help: bool) -> void:
	GameState.clear_event_game()
	GameState.event_index = 20
	GameState.event_started = GameState._now()
	GameState.event_mix_period = true
	GameState.mix_choice = [a, b]
	GameState._mix_cache = {}
	GameState.event_mix_prepaid = []
	var rules := GameState.current_event()
	var helps: Array = []
	if with_help:
		for help in rules.get("helps", []):
			helps.append(help["id"])
	GameState.plant_coins = 1000
	var ok := GameState.start_event_game(stage, with_help, helps)
	_check(ok, "start_event_game %s+%s" % [a, b])
	if not ok:
		return
	if not rules.has("puzzle") and not rules.get("forced_deck", false):
		GameState.current_loadout = LOADOUT.duplicate()
	var main: Node = await _new_main()
	main.water = 3000
	if rules["planting"] != "belt":
		for r in range(5):
			main._place_plant(0, 2, r)
		main._place_plant(1, 0, 1)
		main._place_plant(4, 3, 2)
		main._place_plant(9, 4, 3)
	await _run_for(main, RUN_SECONDS)
	main.queue_free()
	await get_tree().process_frame
