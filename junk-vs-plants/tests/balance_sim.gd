extends Node

# Symulacja balansu (Etap 9): bot "rozsadnego gracza" gra etap na planszy bez grafiki.
# Zasady bota: normalna woda startowa (100, bez pomocy poza zamowionymi), krople i nawozy
# zbiera sam, najpierw 2-3 generatory (Kaktusy), potem strzelcy w rzedach ze szkodnikami,
# sciany przed silnymi wrogami, nawoz na rzad o najwiekszym zagrozeniu, kosiarek nie kupuje.
# Talia: najlepsze rosliny odblokowane na poziomie etapu (unlock_level), do 6 miejsc.
#
# Uruchomienie (argumenty po "--", klucz=wartosc):
#   kind=path   levels=1-20            poziomy sciezki (numer od 1)
#   kind=event  ids=all|id1,id2  stages=1,5  [nofert=1] [help=1]
#   kind=seasonal months=1-12  stages=5
#   kind=mix    count=60 seed=1 stages=1,5      losowa probka zgodnych par (albo pairs=a+b,c+d)
#   wspolne: reps=1  limit=900 (sek. gry)  scale=2 (Engine.time_scale; z --fixed-fps 60)  shard=i/n
# Wynik: linie "SIM ..." (jedna na bieg) i podsumowanie "SIM DONE".
# WAZNE: uruchamiac z "--fixed-fps 60" i scale=2 (domyslnie 10 daje klatki po 0,3 s gry, a wtedy
# pociski przeskakuja wrogow i wynik jest zanizony). Klatka = 2/60 s gry.
# Uruchomienie: Godot --headless --fixed-fps 60 --path . res://tests/BalanceSim.tscn -- kind=path levels=1-20 scale=2

const STEP := 0.25
const URGENT_ETA := 14.0   # tyle s przed dojsciem do 7. kolumny bot zaczyna kupowac obrone
const MAX_FRAMES := 20000000
const RANGED := ["shooter", "volley", "aimed", "slow_shot", "tri_shot", "lob", "splash", "poison"]
const ONE_SHOT := ["freeze", "burn", "bomb", "gust", "scare"]
# Kolejnosc "najlepszych" roslin: Kaktus, Kukurydza, Pokrzywa, Roza, ogien (tani i silny), sciana,
# bomba, Aronia, Brokul, mroz, Pnacza, Megakaktus, Wichurowy, Lisc Klonu.
const PRIORITY := [1, 0, 3, 11, 8, 2, 6, 9, 4, 5, 12, 13, 7, 10]

var frames := 0
var args := {}
var results: Array = []
var cur_rows: Array = []
var conv_rows: Array = []
var river_row := -1
var two_sides := false
var cautious := false

func _process(_delta: float) -> void:
	frames += 1
	if frames > MAX_FRAMES:
		print("SIM: przekroczony limit klatek")
		get_tree().quit(2)

func _ready() -> void:
	GameState.current_profile_id = ""
	for a in OS.get_cmdline_user_args():
		var p: PackedStringArray = a.split("=", true, 1)
		if p.size() == 2:
			args[p[0]] = p[1]
	Engine.time_scale = float(args.get("scale", "2"))
	var specs := _specs()
	var shard := 0
	var shards := 1
	if args.has("shard"):
		var parts: PackedStringArray = args["shard"].split("/")
		shard = int(parts[0])
		shards = maxi(1, int(parts[1]))
	var reps := int(args.get("reps", "1"))
	for i in range(specs.size()):
		if i % shards != shard:
			continue
		for rep in range(reps):
			var res: Dictionary = await run_case(specs[i])
			print(_line(specs[i], res))
			results.append(res)
	var wins := 0
	for r in results:
		if r["won"]:
			wins += 1
	print("SIM DONE: %d/%d wygranych" % [wins, results.size()])
	Engine.time_scale = 1.0
	get_tree().quit(0)

# --- Zestawy przypadkow ---
func _range_of(text: String) -> Array:
	var out := []
	for part in text.split(","):
		if "-" in part:
			var ends: PackedStringArray = part.split("-")
			for v in range(int(ends[0]), int(ends[1]) + 1):
				out.append(v)
		elif part != "":
			out.append(int(part))
	return out

func _specs() -> Array:
	var kind: String = args.get("kind", "path")
	var limit := float(args.get("limit", "900"))
	var nofert: bool = args.get("nofert", "0") == "1"
	var help: bool = args.get("help", "0") == "1"
	var specs := []
	if kind == "path":
		for lv in _range_of(args.get("levels", "1-20")):
			specs.append({"kind": "path", "level": lv - 1, "limit": limit, "nofert": nofert})
	elif kind == "event":
		var ids: Array = []
		if args.get("ids", "all") == "all":
			for e in EventData.ROTATION:
				if not e.has("puzzle"):   # Zagadka ma wlasna symulacje (board_puzzle_sim.gd)
					ids.append(e["id"])
		else:
			ids = Array(args["ids"].split(","))
		for id in ids:
			for st in _range_of(args.get("stages", "1,5")):
				specs.append({"kind": "event", "id": id, "stage": st - 1, "limit": limit, "nofert": nofert, "help": help})
	elif kind == "seasonal":
		for m in _range_of(args.get("months", "1-12")):
			for st in _range_of(args.get("stages", "5")):
				specs.append({"kind": "seasonal", "month": m, "stage": st - 1, "limit": limit, "nofert": nofert, "help": help})
	elif kind == "mix":
		var ids := []
		for e in EventData.ROTATION:
			ids.append(e["id"])
		var pairs := MixRules.compatible_pairs(ids)
		if args.has("pairs"):   # pairs=a+b,c+d - konkretne pary zamiast losowania
			for token in args["pairs"].split(","):
				var ab: PackedStringArray = token.split("+")
				for st in _range_of(args.get("stages", "1,5")):
					specs.append({"kind": "mix", "a": ab[0], "b": ab[1], "stage": st - 1, "limit": limit, "nofert": nofert, "help": help})
			return specs
		var rng := RandomNumberGenerator.new()
		rng.seed = int(args.get("seed", "1"))
		var order := range(pairs.size())
		for i in range(order.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var tmp = order[i]
			order[i] = order[j]
			order[j] = tmp
		var count := mini(int(args.get("count", "60")), pairs.size())
		for k in range(count):
			var pair: Array = pairs[order[k]]
			for st in _range_of(args.get("stages", "1,5")):
				specs.append({"kind": "mix", "a": pair[0], "b": pair[1], "stage": st - 1, "limit": limit, "nofert": nofert, "help": help})
	return specs

func _label(spec: Dictionary) -> String:
	match spec["kind"]:
		"path":
			return "path L%d" % (spec["level"] + 1)
		"event":
			return "event %s s%d" % [spec["id"], spec["stage"] + 1]
		"seasonal":
			return "seasonal m%d s%d" % [spec["month"], spec["stage"] + 1]
		_:
			return "mix %s+%s s%d" % [spec["a"], spec["b"], spec["stage"] + 1]

func _line(spec: Dictionary, res: Dictionary) -> String:
	return "SIM %s%s%s | %s | t=%.0f | wave %d/%d | lost %d | fert %d/%d | margin %.1f | spare %.0f of %.0f | deck %s" % [
		_label(spec), " nofert" if spec.get("nofert", false) else "", " help" if spec.get("help", false) else "",
		"WIN " if res["won"] else ("LOSE" if res["over"] else "TIME"), res["t"], res["wave"], res["waves"],
		res["lost"], res["fert_used"], res["fert_got"], res["margin"], res["spare"], res.get("race_total", 0.0), str(res["deck"]) + (" | " + res["reason"] if res.has("reason") else "")]

# --- Talia ---
static func deck_for(level_number: int, banned: Array = [], own := -1) -> Array:
	var out := []
	for idx in PRIORITY:
		var pt: Dictionary = PlantData.TYPES[idx]
		if int(pt.get("unlock_level", 1)) > level_number or banned.has(pt["role"]):
			continue
		out.append(idx)
		if out.size() >= (5 if own >= 0 else GameState.MAX_LOADOUT):
			break
	if own >= 0 and not banned.has(PlantData.TYPES[own]["role"]):
		out.append(own)
	return out

# --- Przygotowanie planszy ---
func _new_main() -> Node:
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	return main

func _prepare(spec: Dictionary) -> int:
	# Zwraca numer poziomu (od 1) trudnosci etapu albo 0 przy bledzie startu.
	GameState.clear_event_game()
	match spec["kind"]:
		"path":
			GameState.current_level_index = spec["level"]
			GameState.current_loadout = deck_for(spec["level"] + 1)
			return spec["level"] + 1
		"event":
			GameState.event_index = EventData.index_of(spec["id"])
			GameState.event_started = GameState._now()
			GameState.event_help_prepaid = false
			GameState.plant_coins = 1000
			if not GameState.start_event_game(spec["stage"], spec.get("help", false)):
				return 0
			var rules := GameState.current_event()
			_loadout_for(rules, EventData.level_idx(rules, spec["stage"]) + 1)
			return EventData.level_idx(rules, spec["stage"]) + 1
		"mix":
			GameState.event_index = 20
			GameState.event_started = GameState._now()
			GameState.event_mix_period = true
			GameState.mix_choice = [spec["a"], spec["b"]]
			GameState._mix_cache = {}
			GameState.event_mix_prepaid = []
			var rules := GameState.current_event()
			var helps: Array = []
			if spec.get("help", false):
				for h in rules.get("helps", []):
					helps.append(h["id"])
			GameState.plant_coins = 1000
			if not GameState.start_event_game(spec["stage"], spec.get("help", false), helps):
				return 0
			_loadout_for(rules, EventData.level_idx(rules, spec["stage"]) + 1)
			return EventData.level_idx(rules, spec["stage"]) + 1
		"seasonal":
			GameState.seasonal_forced = SeasonalData.ym_of(2031, spec["month"])
			GameState.refresh_seasonal()
			GameState.plant_coins = 1000
			if not GameState.start_seasonal_game(spec["stage"], spec.get("help", false)):
				return 0
			var level_no: int = SeasonalData.STAGE_LEVELS[spec["stage"]] + 1
			GameState.current_loadout = deck_for(level_no, [], PlantData.seasonal_of_month(spec["month"]))
			# Dzien Ziemi: rozsadny gracz bierze Pnacza (jesli juz je ma), zeby niszczyc kupki.
			var vines := _vines_idx()
			if spec["month"] == 4 and level_no >= PlantData.TYPES[vines]["unlock_level"] and not GameState.current_loadout.has(vines):
				GameState.current_loadout[GameState.current_loadout.size() - 2] = vines
			return level_no
	return 0

func _vines_idx() -> int:
	for i in range(PlantData.TYPES.size()):
		if PlantData.TYPES[i]["role"] == "vines":
			return i
	return -1

func _loadout_for(rules: Dictionary, level_no: int) -> void:
	if rules.has("puzzle") or rules.get("forced_deck", false):
		return
	# Zadnych strat: kruche rosliny jednorazowe to ryzyko utraty rosliny, rozsadny gracz ich nie bierze.
	var banned: Array = rules.get("banned_roles", []).duplicate()
	if rules.get("no_losses", false):
		banned.append_array(ONE_SHOT)
	GameState.current_loadout = deck_for(level_no, banned)

# --- Jeden bieg ---
func run_case(spec: Dictionary) -> Dictionary:
	var res := {"won": false, "over": false, "t": 0.0, "wave": 0, "waves": 0, "lost": 0, "fert_used": 0,
		"fert_got": 0, "margin": 99.0, "spare": -1.0, "deck": []}
	var level_no := _prepare(spec)
	if level_no == 0:
		print("SIM: start nieudany " + _label(spec))
		return res
	var main: Node = await _new_main()
	res["deck"] = GameState.current_loadout.duplicate()
	conv_rows = main.event_rules.get("conveyor_rows", [])
	river_row = main.event_rules.get("river_row", -1)
	two_sides = main.event_rules.has("two_sides")
	cautious = main.event_rules.get("no_losses", false)
	var st := {"alive": {}, "seen_rows": {}, "fert_prev": main.fertilizer, "nofert": spec.get("nofert", false)}
	var t := 0.0
	var acc := STEP
	var limit: float = spec["limit"]
	while t < limit and not main.game_over:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		t += dt
		acc += dt
		if acc >= STEP:
			acc = 0.0
			_step(main, st, res)
			if args.has("dbg") and t > 39.0 and t < 52.0:
				print("  d t=%.1f w=%d row0 e=%s proj=%s plants=%s" % [t, main.water, str(main.enemies.filter(func(e): return e["row"] == 0).map(func(e): return [int(e["x"]), e["hp"]])), str(main.projectiles.filter(func(p): return p["row"] == 0).map(func(p): return int(p["x"]))), str(main.plants.filter(func(p): return p["row"] == 0).map(func(p): return [p["type_idx"], p["col"], int(p["hp"])]))])
			if args.has("verbose") and int(t) % 4 == 0 and int(t) != st.get("vt", -1):
				st["vt"] = int(t)
				print("  t=%d water=%d wave=%d plants=%s enemies=%s" % [int(t), main.water, main.current_wave, str(main.plants.map(func(p): return [p["type_idx"], p["col"], p["row"]])), str(main.enemies.map(func(e): return [e["row"], int(e["x"]), e["hp"]]))])
	res["t"] = t
	res["over"] = main.game_over
	res["won"] = false
	if main.game_over:
		# Ekran wygranej ma napis "win_title" (komunikat u gory bywa nadpisany, np. gwiazdkami Wyscigu).
		for child in main.get_children():
			if child is Label and child.text == Lang.t("win_title"):
				res["won"] = true
	if main.game_over and not res["won"]:
		for child in main.get_children():
			if child is Label and child.text != "" and child.text.length() > 12:
				res["reason"] = child.text
	res["wave"] = main.current_wave
	res["waves"] = main.waves.size()
	if main.event_rules.get("time_race", false):
		res["spare"] = main.race_left
		res["race_total"] = main.race_total
	main.queue_free()
	await get_tree().process_frame
	return res

# --- Bot ---
func _plants_of(main: Node, roles: Array) -> int:
	var n := 0
	for p in main.plants:
		if roles.has(PlantData.TYPES[p["type_idx"]]["role"]):
			n += 1
	return n

func _rows(main: Node) -> Array:
	var rows := []
	for r in range(main.ROWS):
		rows.append({"hp": 0.0, "n": 0, "near": INF, "boss": false, "golem": false, "ranged": 0, "walls": 0,
			"melee": 0, "burst": 0})
	for e in main.enemies:
		if e.get("snail", false) or e.has("away") or e.has("carrying"):
			continue
		var row: Dictionary = rows[e["row"]]
		row["hp"] += max(e["hp"], 0)
		row["n"] += 1
		row["near"] = min(row["near"], e["x"])
		if e["is_boss"]:
			row["boss"] = true
		elif e["type_idx"] == 2:
			row["golem"] = true
	for p in main.plants:
		var role: String = PlantData.TYPES[p["type_idx"]]["role"]
		var row: Dictionary = rows[p["row"]]
		if RANGED.has(role):
			row["ranged"] += 1
		elif role == "wall":
			row["walls"] += 1
		elif role == "melee":
			row["melee"] += 1
		elif ONE_SHOT.has(role):
			row["burst"] += 1
	return rows

func _near_col(main: Node, row: Dictionary) -> int:
	return clampi(int((row["near"] - main.GRID_LEFT) / main.CELL), 0, main.COLS - 1)

func _collect(main: Node) -> void:
	for d in main.water_drops.duplicate():
		main._collect_water_drop(d)
	for d in main.fertilizer_drops.duplicate():
		main._collect_fertilizer_drop(d)
	if main.modes != null and main.modes.get("stars") != null:
		for s in main.modes.stars.duplicate():
			main.modes._collect_star(s)

func _track(main: Node, st: Dictionary, res: Dictionary) -> void:
	var now := {}
	for p in main.plants:
		now[p["id"]] = PlantData.TYPES[p["type_idx"]]["role"]
	for id in st["alive"].keys():
		if not now.has(id) and not ONE_SHOT.has(st["alive"][id]) and st["alive"][id] != "vines":
			res["lost"] += 1
	st["alive"] = now
	if main.fertilizer > st["fert_prev"]:
		res["fert_got"] += main.fertilizer - st["fert_prev"]
	st["fert_prev"] = main.fertilizer
	for e in main.enemies:
		if not e.get("snail", false) and not e.has("away"):
			res["margin"] = min(res["margin"], (e["x"] - main.GRID_LEFT) / main.CELL)

func _step(main: Node, st: Dictionary, res: Dictionary) -> void:
	_collect(main)
	_track(main, st, res)
	var rows := _rows(main)
	cur_rows = rows
	for r in range(rows.size()):
		if rows[r]["n"] > 0:
			st["seen_rows"][r] = true
	if not st["nofert"] and main.fertilizer > 0:
		_fertilize(main, rows, res)
	if main.belt:
		_belt_step(main, rows)
	else:
		_deck_step(main, rows, st)

func _fertilize(main: Node, rows: Array, res: Dictionary) -> void:
	var best_row := -1
	var best := 0.0
	for r in range(rows.size()):
		if rows[r]["n"] > 0 and rows[r]["hp"] > best:
			best = rows[r]["hp"]
			best_row = r
	if best_row < 0:
		return
	var target = null
	for p in main.plants:
		if p["row"] != best_row or p["boosted"] or not GameState.plant_deals_damage(p["type_idx"]):
			continue
		var role: String = PlantData.TYPES[p["type_idx"]]["role"]
		if target == null or (not ONE_SHOT.has(role) and ONE_SHOT.has(PlantData.TYPES[target["type_idx"]]["role"])):
			target = p
	if target != null:
		main._apply_fertilizer(target)
		res["fert_used"] += 1
		main._update_hud()

func _free(main: Node, col: int, row: int) -> bool:
	return col >= 0 and col < main.SAFE_COL and main.grid_occupancy[col][row] == null \
		and not main.blocked_cells.has(main._cell_key(col, row)) and not main.junk_piles.has(main._cell_key(col, row))

func _ready_plant(main: Node, idx: int) -> bool:
	if not GameState.current_loadout.has(idx) or main.plant_cooldowns.has(idx):
		return false
	return main.water >= PlantData.TYPES[idx]["cost"]

# Sadzi rosline idx na pierwszym wolnym z pol [kolumna, rzad]; slot >= 0 oznacza tasme.
func _put(main: Node, idx: int, cells: Array, slot := -1) -> bool:
	for cell in cells:
		if not _free(main, cell[0], cell[1]):
			continue
		if cell[1] == river_row and main.modes != null and not main.modes.bridges.has(main._cell_key(cell[0], cell[1])):
			# Rzeka: najpierw kladka (darmowa albo za krople), dopiero potem roslina.
			var bridge_cost: int = 0 if main.modes.free_bridges > 0 else main.modes.BRIDGE_COST
			if main.water < bridge_cost + (0 if main.belt else PlantData.TYPES[idx]["cost"]):
				continue
			main.modes._try_build_bridge(cell[0], cell[1])
		main.selected_plant_type = idx
		if slot >= 0:
			main.belt_slot = slot
		main._try_place_plant(cell[0], cell[1])
		main.selected_plant_type = -1
		if main.grid_occupancy[cell[0]][cell[1]] != null:
			return true
	return false

func _cols_for(role: String) -> Array:
	if two_sides and (RANGED.has(role) or role == "melee"):
		return [0, 1, 2, 3]   # slimaki ida od domu: strzelec musi stac za nimi
	if role == "volley":
		return [4, 3, 5, 2]
	if role == "wall" or role == "melee":
		return [5, 4, 6, 3]
	return [2, 3, 1, 4, 5, 6]

# Pola do sadzenia w rzedzie; strzelec nie trafi szkodnika, ktory stoi juz na jego polu
# albo przed jego lufa, wiec takie pola odpadaja (jak u rozsadnego gracza).
func _cells(cols: Array, row: int) -> Array:
	var out := []
	if conv_rows.has(row):
		cols = [6, 5, 4, 3, 2]   # pas znosi rosliny w lewo: im dalej od domu, tym dluzej stoja
	var near: float = cur_rows[row]["near"] if not cur_rows.is_empty() else INF
	for c in cols:
		if near < INF and 396.0 + (c + 1) * 88.0 - 44.0 >= near:
			continue
		out.append([c, row])
	return out

# Najtanszy (albo najmocniejszy) gotowy strzelec z talii; -1, gdy brak.
func _pick_ranged(main: Node, strongest: bool) -> int:
	var best := -1
	for idx in GameState.current_loadout:
		if not RANGED.has(PlantData.TYPES[idx]["role"]) or not _ready_plant(main, idx):
			continue
		if best < 0:
			best = idx
		elif strongest == (PlantData.TYPES[idx]["cost"] > PlantData.TYPES[best]["cost"]):
			best = idx
	return best

func _pick_role(main: Node, role: String) -> int:
	for idx in GameState.current_loadout:
		if PlantData.TYPES[idx]["role"] == role and _ready_plant(main, idx):
			return idx
	return -1

func _place_ranged(main: Node, row: int, strongest: bool) -> bool:
	var idx := _pick_ranged(main, strongest)
	if idx < 0:
		return false
	return _put(main, idx, _cells(_cols_for(PlantData.TYPES[idx]["role"]), row))

# Jednorazowe: tuz przed najblizszym szkodnikiem w rzedzie.
func _place_burst(main: Node, rows: Array, r: int) -> bool:
	var row: Dictionary = rows[r]
	var nc := _near_col(main, row)
	var cells := []
	for c in [nc - 1, nc - 2, nc - 3]:
		cells.append([c, r])
	if nc > 6:
		return false
	var heavy: bool = row["n"] >= 3 or row["hp"] >= 400.0 or row["boss"]
	if heavy:
		var bomb := _pick_role(main, "bomb")
		if bomb >= 0 and _put(main, bomb, cells):
			return true
	var bare: bool = row["ranged"] == 0 and row["melee"] == 0
	if row["hp"] >= (40.0 if bare else 150.0):
		for role in ["burn", "gust", "freeze"]:
			if role == "freeze" and bare and nc > 4:
				continue
			var idx := _pick_role(main, role)
			if idx >= 0 and PlantData.TYPES[idx].get("gust_dmg", 1) > 0 and _put(main, idx, cells):
				return true
	return false

func _deck_step(main: Node, rows: Array, st: Dictionary) -> void:
	var deck: Array = GameState.current_loadout
	var gens := _plants_of(main, ["generator"])
	var has_gen := false
	for idx in deck:
		if PlantData.TYPES[idx]["role"] == "generator":
			has_gen = true
	var gen_idx := _pick_role(main, "generator")
	# Najblizsi szkodnicy pierwsi.
	var order := range(rows.size())
	order.sort_custom(func(a, b): return rows[a]["near"] < rows[b]["near"])
	# Pnacza na kupkach.
	if main.junk_piles.size() > 0:
		var vines := _pick_role(main, "vines")
		if vines >= 0:
			for pile in main.junk_piles.values():
				main.selected_plant_type = vines
				main._try_place_plant(pile["col"], pile["row"])
				main.selected_plant_type = -1
				break
	# 1. Otwarcie: generatory, o ile nie zabraknie na strzelcow w rzedach bez obrony.
	var reserve := _reserve(main, rows, gens)
	if has_gen and gens < 4 and gen_idx >= 0 and main.water - PlantData.TYPES[gen_idx]["cost"] >= reserve:
		if _put(main, gen_idx, _gen_cells(main)):
			return
	# 2. Rzedy ze szkodnikami bez obroncy.
	for r in order:
		if rows[r]["n"] == 0:
			continue
		if rows[r]["ranged"] == 0 and rows[r]["melee"] == 0:
			if (rows[r]["near"] - (main.GRID_LEFT + 6.0 * main.CELL)) / 20.0 > URGENT_ETA and gens < 4 and has_gen:
				continue   # jeszcze czas: najpierw ekonomia
			if _place_ranged(main, r, false):
				return
			if _place_burst(main, rows, r):
				return
			if _near_col(main, rows[r]) <= 5:
				return   # oszczedza krople na obrone
	# 3. Wzmocnienie: tyle strzelcow, ile wymaga zagrozenie rzedu.
	for r in order:
		var row: Dictionary = rows[r]
		if row["n"] == 0:
			continue
		if row["ranged"] == 0 and row["melee"] == 0 and has_gen and gens < 4:
			continue
		var need := clampi(ceili(row["hp"] / 140.0) + (1 if cautious else 0), 1, 5 if row["boss"] else 4)
		if row["ranged"] < need and _place_ranged(main, r, true):
			return
		if (row["boss"] or row["golem"] or cautious) and row["walls"] == 0 and row["ranged"] >= 1:
			var wall := _pick_role(main, "wall")
			if wall >= 0 and _put(main, wall, _cells(_cols_for("wall"), r)):
				return
			var brocc := _pick_role(main, "melee")
			if brocc >= 0 and row["melee"] == 0 and _put(main, brocc, _cells(_cols_for("melee"), r)):
				return
		if (row["n"] >= 3 or row["boss"]) and _place_burst(main, rows, r):
			return
		if row["n"] >= 1 and _near_col(main, row) <= 4 and row["hp"] >= 150.0 and _place_burst(main, rows, r):
			return
	# 4. Ekonomia: wiecej generatorow z kolejnymi falami.
	var target := mini(4 + main.current_wave, 8)
	if has_gen and gens < target and gen_idx >= 0 and main.water - PlantData.TYPES[gen_idx]["cost"] >= reserve and _put(main, gen_idx, _gen_cells(main)):
		return
	# 5. Zapas: strzelec w rzedach, ktore juz widzialy szkodniki.
	for r in st["seen_rows"].keys():
		if rows[r]["ranged"] == 0 and rows[r]["n"] == 0 and main.water >= 90 and _place_ranged(main, r, false):
			return
	if main.water >= 200:
		for r in st["seen_rows"].keys():
			if rows[r]["ranged"] < 2 and _place_ranged(main, r, true):
				return

func _gen_cells(main: Node) -> Array:
	var cells := []
	for c in ([2, 3, 4] if two_sides else [0, 1]):
		for r in [2, 1, 3, 0, 4]:
			if not conv_rows.has(r) and r != river_row:
				cells.append([c, r])
	return cells

# Tasma: sadzi od razu, bo rosliny sa za darmo.
func _belt_step(main: Node, rows: Array) -> void:
	var order := range(rows.size())
	order.sort_custom(func(a, b): return rows[a]["near"] < rows[b]["near"])
	for slot in range(main.belt_items.size()):
		var idx: int = main.belt_items[slot]
		var role: String = PlantData.TYPES[idx]["role"]
		if role == "vines":
			for pile in main.junk_piles.values():
				main.selected_plant_type = idx
				main.belt_slot = slot
				main._try_place_plant(pile["col"], pile["row"])
				main.selected_plant_type = -1
				return
			continue
		var placed := false
		if RANGED.has(role) or role == "melee":
			# Rzad o najwiekszym zagrozeniu wzgledem obroncow.
			var best_r := 2
			var best_score := -INF
			for r in range(rows.size()):
				var score: float = rows[r]["hp"] / (1.0 + rows[r]["ranged"] + rows[r]["melee"]) - 20.0 * rows[r]["ranged"]
				if score > best_score:
					best_score = score
					best_r = r
			placed = _put(main, idx, _cells(_cols_for(role), best_r), slot)
		elif ONE_SHOT.has(role) or role == "wall":
			for r in order:
				if rows[r]["n"] == 0:
					continue
				var nc := _near_col(main, rows[r])
				var cells := [[nc - 1, r], [nc - 2, r], [nc - 3, r]] if ONE_SHOT.has(role) else _cells(_cols_for("wall"), r)
				if role == "gust" and PlantData.TYPES[idx].get("gust_dmg", 1) <= 0 and rows[r]["n"] < 2:
					continue
				if _put(main, idx, cells, slot):
					placed = true
					break
		else:
			for r in order:
				if _put(main, idx, _cells(_cols_for("wall"), r), slot):
					placed = true
					break
		if placed:
			return
	# Tasma pelna i nic nie pasuje: nie blokuj jej - posadz cokolwiek.
	if main.belt_items.size() >= GameState.MAX_LOADOUT:
		for r in [2, 1, 3, 0, 4]:
			if _put(main, main.belt_items[0], _cells([3, 2, 4, 1, 5, 0], r), 0):
				return

# Ile kropel trzeba odlozyc na strzelcow dla rzedow bez obrony (z uwzglednieniem
# dochodu z generatorow do czasu, az pierwszy szkodnik dojdzie do 6. kolumny).
func _reserve(main: Node, rows: Array, gens: int) -> float:
	var cheapest := INF
	for idx in GameState.current_loadout:
		if RANGED.has(PlantData.TYPES[idx]["role"]):
			cheapest = min(cheapest, PlantData.TYPES[idx]["cost"])
	if cheapest == INF:
		return 0.0
	var need := 0.0
	var eta := INF
	for row in rows:
		if row["n"] > 0 and row["ranged"] == 0 and row["melee"] == 0:
			var row_eta: float = (row["near"] - (main.GRID_LEFT + 6.0 * main.CELL)) / 20.0
			if row_eta <= URGENT_ETA:
				need += cheapest
				eta = min(eta, row_eta)
	if need == 0.0:
		return 0.0
	var income: float = gens * 20.0 / (9.0 * main._cactus_water_multiplier())
	return maxf(0.0, need - income * maxf(eta, 0.0) * 0.8)
