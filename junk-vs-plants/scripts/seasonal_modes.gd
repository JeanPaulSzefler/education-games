class_name SeasonalModes
extends AddonModes

# Zasady miesiecy wyzwania sezonowego (plan 5.3, dane w SeasonalData.MONTHS). Obiekt
# dziala jak AddonModes (te same haki wywoluje main.gd), a kazdy miesiac wlacza swoje
# klucze zasad: snow, pairs, puddles, earth_day, double_waves, fireflies, heat,
# falling_stars, bell, disguise, fortune, snowballs. Zasady "darkness" i
# "no_wave_overlap" czyta main.gd. Kolumna 10. (SAFE_COL) jest bezpieczna: zadne pole
# zasad (snieg, kaluze, gwiazdy) nie dotyczy kolumn >= SAFE_COL.

# Wrozby (Andrzejki): pasek pod plansza, pod komunikatem planszy (message_label).
const FORTUNE_POS := Vector2(396, 592)
const FORTUNE_SIZE := Vector2(790, 46)
const SNOW_FIRST := 12.0
const SNOW_SHIELD_TIME := 30.0
const PUDDLE_FIRST := 8.0
const PUDDLE_SAND_SKIP := 2
const PUDDLE_FACTOR := 0.5
const PAIR_RAGE_FACTOR := 2.0
const PAIR_GAP := 0.55
const EARTH_PILES := [3, 3, 4, 4, 5]
const MAY_EXTRA_BREAK := 7.0
# Dzien Ziemi: tyle kupek najwyzej wypuszcza szkodnika po kazdej fali (kupek bywa wiecej).
const EARTH_MAX_RELEASE := 2
const GLOW_FIRST := 3.0
const HEAT_FIRST := 8.0
const HEAT_CAN_TIME := 40.0
const STAR_FIRST := 6.0
const STAR_MAGNET_BONUS := 5.0
const BELL_FIRST := 12.0
const BELL_DELAY_HELP := 15.0
const BELL_MIN_GROUP := 5
const MASK_SIZE := 30.0
const FORTUNES := ["double_row", "water", "fertilizer", "fast"]
const FORTUNE_WATER_TIME := 30.0
const FAST_FORTUNE_SPEED := 1.3
const GLOVES_COUNT := 3
const SNOWBALL_STUN_TINT := Color(0.7, 0.85, 1.0)
const MAY_START_WATER := 100

var month := 0
var info_label: Label
var info_box: Panel

# Snieg (1)
var snow_timer := SNOW_FIRST
var snow_cells: Dictionary = {}
var snow_shield_left := 0.0
# Pary (2)
var pair_wait: Dictionary = {}
var pair_spawned := 0
# Kaluze (3)
var puddle_timer := PUDDLE_FIRST
var puddles: Dictionary = {}
var puddle_skip := 0
# Swietliki (6): rzad rozswietlony teraz (-1 = brak); czyta go main.gd (modes_lit_row)
var lit_row := -1
var glow_timer := GLOW_FIRST
var glow_left := 0.0
var glow_nodes: Array = []
# Upal (7)
var hot_drop_timer := HEAT_FIRST
var can_left := 0.0
# Gwiazdy (8)
var star_timer := STAR_FIRST
var stars: Array = []
# Dzwonek (9)
var bell_timer := BELL_FIRST
var bell_rings := 0
# Przebrania (10)
var reveal_all := false
# Wrozby (11)
var fortune_next := ""
var fortune_fast := false
var fortune_label: Label
# Sniezki (12)
var gloves_left := 0

static func is_seasonal(event_rules: Dictionary) -> bool:
	return event_rules.has("seasonal_month")

func setup() -> void:
	super.setup()
	month = int(rules["seasonal_month"])
	# Licznik zasad miesiaca (snieg, kaluze, upal, dzwonek...) pod plansza - u gory
	# zaslanial go pasek fal (przeglad 1.3.1). W listopadzie pod paskiem wrozb.
	var info_pos := FORTUNE_POS + Vector2(0, FORTUNE_SIZE.y + 6) if rules.has("fortune") else FORTUNE_POS
	info_box = _bottom_box(info_pos, Vector2(FORTUNE_SIZE.x, 36), Color(0.1, 0.18, 0.3, 0.8), Color(0.55, 0.75, 1.0))
	info_box.visible = false
	info_label = Label.new()
	info_label.size = info_box.size
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	info_label.add_theme_font_size_override("font_size", 20)
	info_label.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0))
	info_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_box.add_child(info_label)
	_say(Lang.t("seasonal_m%d_hint" % month))
	if rules.has("snow") and has_help("snow_umbrella"):
		var umbrella := _top_button(Lang.t("sm_umbrella"), m.GRID_LEFT + 150)
		umbrella.pressed.connect(func():
			snow_shield_left = SNOW_SHIELD_TIME
			umbrella.queue_free())
	if rules.has("puddles") and has_help("sand"):
		puddle_skip = PUDDLE_SAND_SKIP
	if rules.has("earth_day"):
		for k in range(EARTH_PILES[clampi(stage, 0, EARTH_PILES.size() - 1)]):
			m._spawn_junk_pile()
		if has_help("vines_start"):
			m._build_free_plant_button(m._plant_index("vines"))
	if rules.has("double_waves") and has_help("start_water_100"):
		m.water += MAY_START_WATER
		m._update_hud()
	if rules.has("heat") and has_help("watering_can"):
		var can := _top_button(Lang.t("sm_watering_can"), m.GRID_LEFT + 150)
		can.pressed.connect(func():
			can_left = HEAT_CAN_TIME
			can.queue_free())
	if rules.has("bell"):
		bell_timer = BELL_FIRST + (BELL_DELAY_HELP if has_help("bell") else 0.0)
	if rules.has("disguise") and has_help("flashlight"):
		var light := _top_button(Lang.t("sm_flashlight"), m.GRID_LEFT + 150)
		light.pressed.connect(func():
			reveal_all = true
			_reveal_existing()
			light.queue_free())
	if rules.has("fortune"):
		# Wrozba pod plansza (notatki 2026-12-20): u gory zaslanial ja pasek fal.
		# Ciemny pasek z napisem w wolnym miejscu pod komunikatami planszy.
		var box := _bottom_box(FORTUNE_POS, FORTUNE_SIZE, Color(0.18, 0.1, 0.3, 0.85), Color(0.75, 0.6, 1.0))
		fortune_label = Label.new()
		fortune_label.size = FORTUNE_SIZE
		fortune_label.pivot_offset = FORTUNE_SIZE / 2.0
		fortune_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fortune_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fortune_label.add_theme_font_size_override("font_size", 23)
		fortune_label.add_theme_color_override("font_color", Color(1.0, 0.92, 1.0))
		fortune_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(fortune_label)
		# 1. fala zawsze z dobra wrozba (krople albo nawoz); zle moga trafic od 2. fali.
		fortune_next = _roll_fortune(true)
		m.between_waves_timer = 6.0
		_show_fortune()
	if rules.has("snowballs") and has_help("gloves"):
		gloves_left = GLOVES_COUNT

# --- Co klatke ---
func update(delta: float) -> void:
	super.update(delta)
	if rules.has("snow"):
		_update_snow(delta)
	if rules.has("pairs"):
		_update_pairs()
	if rules.has("puddles"):
		_update_puddles(delta)
	if rules.has("fireflies"):
		_update_fireflies(delta)
	if rules.has("heat"):
		_update_heat(delta)
	if rules.has("falling_stars"):
		_update_stars(delta)
	if rules.has("bell"):
		_update_bell(delta)
	if rules.has("disguise"):
		_update_disguise()
	if rules.has("snowballs"):
		_update_snowballs(delta)
	_update_seasonal_status()

func _update_seasonal_status() -> void:
	var parts := []
	if rules.has("snow"):
		parts.append(Lang.f("sm_snow_status", [snow_cells.size()]) if snow_shield_left <= 0.0 else Lang.f("sm_umbrella_status", [ceili(snow_shield_left)]))
	if rules.has("puddles"):
		parts.append(Lang.f("sm_puddle_status", [puddles.size()]))
	if rules.has("heat"):
		parts.append(Lang.t("sm_heat_status") if can_left <= 0.0 else Lang.f("sm_can_status", [ceili(can_left)]))
	if rules.has("bell"):
		parts.append(Lang.f("sm_bell_status", [maxi(0, ceili(bell_timer))]))
	if rules.has("snowballs") and gloves_left > 0:
		parts.append(Lang.f("sm_gloves_status", [gloves_left]))
	var line := "   ".join(parts)
	if info_label != null:
		info_label.text = line
		info_box.visible = line != ""

# --- Mnozniki i zasady postawienia (haki main.gd) ---
func enemy_speed(e: Dictionary) -> float:
	var mult := super.enemy_speed(e)
	if rules.has("puddles") and not puddles.is_empty():
		if puddles.has(m._cell_key(m._enemy_col(e), e["row"])):
			mult *= PUDDLE_FACTOR
	return mult

func attack_speed(plant: Dictionary) -> float:
	var mult := super.attack_speed(plant)
	if rules.has("puddles") and puddles.has(m._cell_key(plant["col"], plant["row"])):
		mult *= PUDDLE_FACTOR
	return mult

func water_speed(plant: Dictionary) -> float:
	var mult := super.water_speed(plant)
	if rules.has("heat") and can_left <= 0.0 and PlantData.TYPES[plant["type_idx"]]["role"] == "generator":
		mult *= float(rules["heat"]["cactus_factor"])
	return mult

func can_place(type_idx: int, col: int, row: int) -> String:
	if snow_cells.has(m._cell_key(col, row)):
		return Lang.t("sm_snow_here")
	return super.can_place(type_idx, col, row)

# --- Fale ---
func on_wave_launch(idx: int, queue: Array) -> void:
	super.on_wave_launch(idx, queue)
	if rules.has("double_waves") and idx >= 1 and idx + 1 < m.waves.size():
		# Majowka: od 2. fali zawsze dwie fale naraz (nastepna dochodzi do kolejki).
		var next_wave: Array = m.waves[idx + 1].duplicate(true)
		m._add_extra_enemies(next_wave, m.EXTRA_ENEMIES_FROM_WAVE_3)
		queue.append_array(next_wave)
		if m._fertilizer_appears_on_wave(idx + 1):
			m._spawn_fertilizer_drop()
		if idx + 1 > 0 and m._pile_appears_on_wave(idx + 1):
			m._spawn_junk_pile()
		m.current_wave += 1
	if rules.has("fortune"):
		_apply_fortune(fortune_next, queue)
		# Pomoc "good_fortune": wrozby na 2. i 3. fale tez sa dobre.
		fortune_next = _roll_fortune(has_help("good_fortune") and idx < 2)
		_show_fortune()

func extra_break(wave_idx: int) -> float:
	var extra := super.extra_break(wave_idx)
	if rules.has("double_waves"):
		extra += MAY_EXTRA_BREAK
	return extra

# Pierwszy dzwonek: pierwszy szkodnik fali nie wychodzi sam przy starcie fali (czeka na dzwonek).
func first_spawn_delay() -> float:
	return 3.0 if rules.has("bell") else super.first_spawn_delay()

func on_wave_end() -> void:
	super.on_wave_end()
	if rules.has("earth_day") and m.current_wave >= 2:
		# Dzien Ziemi (od konca 2. fali): niezniszczone kupki wypuszczaja po jednym szkodniku.
		var released := 0
		for pile in m.junk_piles.values().duplicate():
			if pile.has("cage") or pile.has("residue"):
				continue
			if released >= EARTH_MAX_RELEASE:
				break
			m._spawn_enemy(randi() % 2, pile["row"], m._pile_x(pile))
			m._animate_pile_release(pile)
			released += 1
		if released > 0:
			_say(Lang.f("sm_earth_released", [released]))

# --- Szkodniki ---
func on_enemy_spawned(e: Dictionary) -> void:
	super.on_enemy_spawned(e)
	if e["is_boss"]:
		return
	if rules.has("pairs"):
		_pair_up(e)
	if rules.has("disguise") and randf() < float(rules["disguise"]["share"]):
		_disguise(e)
	if rules.has("snowballs") and randf() < float(rules["snowballs"]["share"]):
		e["thrower"] = true
		e["throw_timer"] = randf_range(2.0, float(rules["snowballs"]["every"]))
		var ball := UiIcons.seasonal_icon("snowball", 26.0)
		ball.position = Vector2(e["node"].size.x - 22.0, -6.0)
		ball.mouse_filter = Control.MOUSE_FILTER_IGNORE
		e["node"].add_child(ball)
	if fortune_fast:
		e["speed"] *= FAST_FORTUNE_SPEED

func on_enemy_killed(e: Dictionary) -> void:
	super.on_enemy_killed(e)
	if rules.has("pairs") and e.has("pair_id"):
		var partner := _find_enemy(int(e["pair_id"]))
		if not partner.is_empty() and not partner.get("pair_safe", false) and not partner.has("enraged"):
			partner["enraged"] = true
			partner["speed"] *= PAIR_RAGE_FACTOR
			partner["node"].self_modulate = Color(1.0, 0.65, 0.65)
			m._float_text(partner["node"].position + Vector2(0, -16), "!!", Color(1.0, 0.4, 0.3))

func _find_enemy(id: int) -> Dictionary:
	for e in m.enemies:
		if e["id"] == id:
			return e
	return {}

# --- Snieg (1) ---
func _update_snow(delta: float) -> void:
	snow_shield_left = max(0.0, snow_shield_left - delta)
	for key in snow_cells.keys():
		var cell: Dictionary = snow_cells[key]
		cell["left"] -= delta
		if cell["left"] <= 0.0:
			cell["node"].queue_free()
			snow_cells.erase(key)
	snow_timer -= delta
	if snow_timer <= 0.0:
		snow_timer = float(rules["snow"]["every"])
		if snow_shield_left <= 0.0:
			_snow_fall()
	# Rosliny pod sniegiem nie dzialaja (do chwili stopnienia).
	for plant in m.plants:
		if snow_cells.has(m._cell_key(plant["col"], plant["row"])):
			plant["disable_timer"] = max(plant["disable_timer"], 0.4)

func _snow_fall() -> void:
	var free := []
	for c in range(m.SAFE_COL):
		for r in range(m.ROWS):
			if not snow_cells.has(m._cell_key(c, r)):
				free.append(Vector2i(c, r))
	free.shuffle()
	for k in range(mini(int(rules["snow"]["count"]), free.size())):
		var cell: Vector2i = free[k]
		var node := UiIcons.seasonal_icon("snow_cover", float(m.CELL))
		node.position = _cell_pos(cell.x, cell.y)
		node.z_index = 2
		node.modulate = Color(1, 1, 1, 0.9)
		m.add_child(node)
		snow_cells[m._cell_key(cell.x, cell.y)] = {"node": node, "left": float(rules["snow"]["duration"])}
	_say(Lang.t("sm_snow_fell"))

# --- Pary (2) ---
func _pair_up(e: Dictionary) -> void:
	if pair_wait.is_empty() or not m.enemies.has(pair_wait):
		pair_wait = e
		return
	var partner: Dictionary = pair_wait
	pair_wait = {}
	# Drugi z pary idzie w tym samym rzedzie, tuz za pierwszym.
	e["row"] = partner["row"]
	e["base_y"] = partner["base_y"]
	e["node"].position.y = e["base_y"]
	e["x"] = max(e["x"], partner["x"] + m.CELL * PAIR_GAP)
	e["node"].position.x = e["x"]
	e["pair_id"] = partner["id"]
	partner["pair_id"] = e["id"]
	pair_spawned += 1
	if pair_spawned == 1 and has_help("heart"):
		e["pair_safe"] = true
		partner["pair_safe"] = true

func _update_pairs() -> void:
	pass

# --- Kaluze (3) ---
func _update_puddles(delta: float) -> void:
	for key in puddles.keys():
		var puddle: Dictionary = puddles[key]
		puddle["left"] -= delta
		if puddle["left"] <= 0.0:
			puddle["node"].queue_free()
			puddles.erase(key)
	puddle_timer -= delta
	if puddle_timer > 0.0:
		return
	puddle_timer = float(rules["puddles"]["every"])
	if puddle_skip > 0:
		puddle_skip -= 1
		return
	var cell := Vector2i(randi_range(0, m.SAFE_COL - 1), randi_range(0, m.ROWS - 1))
	var key: String = m._cell_key(cell.x, cell.y)
	if puddles.has(key):
		return
	var node := UiIcons.seasonal_icon("puddle", float(m.CELL))
	node.position = _cell_pos(cell.x, cell.y)
	node.z_index = 1
	m.add_child(node)
	puddles[key] = {"node": node, "left": float(rules["puddles"]["duration"])}
	_say(Lang.t("sm_puddle_appeared"))

# --- Swietliki (6): co kilka sekund losowy rzad swieci przez chwile ---
func _update_fireflies(delta: float) -> void:
	if glow_left > 0.0:
		glow_left -= delta
		if glow_left <= 0.0:
			lit_row = -1
			for node in glow_nodes:
				node.queue_free()
			glow_nodes.clear()
	glow_timer -= delta
	if glow_timer <= 0.0 and lit_row < 0:
		glow_timer = float(rules["fireflies"]["every"])
		lit_row = randi_range(0, m.ROWS - 1)
		glow_left = float(rules["fireflies"]["duration"])
		for k in range(4):
			var fly := UiIcons.seasonal_icon("firefly", 34.0)
			fly.position = _cell_pos(0, lit_row) + Vector2(randf_range(40.0, m.COLS * m.CELL - 80.0), randf_range(6.0, m.CELL - 40.0))
			fly.z_index = 3
			m.add_child(fly)
			glow_nodes.append(fly)
			var tw := fly.create_tween().set_loops()
			tw.tween_property(fly, "position:y", fly.position.y - 10.0, 0.5).set_trans(Tween.TRANS_SINE)
			tw.tween_property(fly, "position:y", fly.position.y, 0.5).set_trans(Tween.TRANS_SINE)

# --- Upal (7): kropla z nieba co kilkanascie sekund; Kaktusy wolniejsze (water_speed) ---
func _update_heat(delta: float) -> void:
	can_left = max(0.0, can_left - delta)
	hot_drop_timer -= delta
	if hot_drop_timer <= 0.0:
		hot_drop_timer = float(rules["heat"]["drop_every"])
		var x := randf_range(m.GRID_LEFT, m.GRID_LEFT + m.COLS * m.CELL - m.WATER_DROP_TAP_SIZE)
		m._spawn_water_drop(Vector2(x, m.GRID_TOP), m.SKY_DROP_VALUE)
		var drop: Dictionary = m.water_drops.back()
		drop["falling"] = true
		drop["node"].position = Vector2(x, m.GRID_TOP - m.WATER_DROP_TAP_SIZE / 2.0)

# --- Spadajace gwiazdy (8): tap = krople, bez tapniecia po kilku sekundach kupka ---
func _update_stars(delta: float) -> void:
	for star in stars.duplicate():
		star["left"] -= delta
		if star["left"] <= 0.0:
			stars.erase(star)
			star["node"].queue_free()
			_star_lost(star)
		elif star["left"] < 1.2:
			star["node"].modulate.a = 0.4 if int(star["left"] * 8.0) % 2 == 0 else 1.0
	star_timer -= delta
	if star_timer <= 0.0:
		var spec: Dictionary = rules["falling_stars"]
		star_timer = randf_range(float(spec["min"]), float(spec["max"]))
		_spawn_star()

func _spawn_star() -> void:
	# Gwiazda spada w prawej polowie planszy (tam, gdzie zwykle leza kupki): kupka z niej
	# wypuszcza szkodnika, wiec nie moze lezec przy domu.
	var cells := _free_cells(m.JUNK_PILE_MIN_COL, m.SAFE_COL - 1)
	for star in stars:
		cells = cells.filter(func(c: Vector2i): return c != star["cell"])
	if cells.is_empty():
		return
	var cell: Vector2i = cells.pick_random()
	var life := float(rules["falling_stars"]["life"]) + (STAR_MAGNET_BONUS if has_help("star_magnet") else 0.0)
	var hit := Control.new()
	hit.size = Vector2(m.CELL - 20, m.CELL - 20)
	hit.position = _cell_pos(cell.x, cell.y) + Vector2(10, -m.CELL * 2.0)
	hit.mouse_filter = Control.MOUSE_FILTER_STOP
	hit.z_index = 4
	var visual := UiIcons.seasonal_icon("falling_star", hit.size.x)
	hit.add_child(visual)
	m.add_child(hit)
	var star := {"node": hit, "cell": cell, "left": life}
	stars.append(star)
	var tw := hit.create_tween()
	tw.tween_property(hit, "position:y", float(_cell_pos(cell.x, cell.y).y + 10.0), 0.5).set_trans(Tween.TRANS_QUAD)
	hit.gui_input.connect(func(event: InputEvent):
		if m._is_tap_press(event) and stars.has(star):
			_collect_star(star))

func _collect_star(star: Dictionary) -> void:
	stars.erase(star)
	var value: int = int(rules["falling_stars"]["value"])
	m.water += value
	m._float_text(star["node"].position + Vector2(10, 0), "+%d" % value, Color(1.0, 0.9, 0.3))
	star["node"].queue_free()
	m._update_hud()

# Nietapnieta gwiazda zamienia sie w kupke smieci na swoim polu (o ile jest wolne).
func _star_lost(star: Dictionary) -> void:
	var cell: Vector2i = star["cell"]
	var key: String = m._cell_key(cell.x, cell.y)
	if m.grid_occupancy[cell.x][cell.y] != null or m.blocked_cells.has(key) or m.junk_piles.has(key):
		return
	m._create_pile(cell.x, cell.y)
	_say(Lang.t("sm_star_pile"))

# --- Pierwszy dzwonek (9): normalne wypuszczanie wylaczone, co 30 s "klasa" naraz ---
func _update_bell(delta: float) -> void:
	m.time_to_next_spawn = max(m.time_to_next_spawn, 3.0)
	bell_timer -= delta
	# Plansza pusta, a w kolejce czekaja szkodniki: dzwonek nie kaze czekac w nieskonczonosc.
	if m.enemies.is_empty() and not m.wave_spawn_queue.is_empty() and bell_timer > 3.0 and bell_rings > 0:
		bell_timer = 3.0
	if bell_timer <= 0.0 and not m.wave_spawn_queue.is_empty():
		bell_timer = float(rules["bell"]["every"])
		bell_rings += 1
		_ring_bell()

func _ring_bell() -> void:
	var count: int = maxi(BELL_MIN_GROUP, ceili(m.wave_spawn_queue.size() / 2.0))
	count = mini(count, m.wave_spawn_queue.size())
	var per_row := [0, 0, 0, 0, 0]
	var start_row := randi_range(0, m.ROWS - 1)
	_say(Lang.t("sm_bell_ring"))
	for k in range(count):
		var entry: Dictionary = m.wave_spawn_queue.pop_front()
		var row: int = (start_row + k) % m.ROWS
		if entry.has("pile"):
			var pile: Dictionary = entry["pile"]
			if m.junk_piles.get(m._cell_key(pile["col"], pile["row"])) == pile:
				m._spawn_enemy(entry["type"], pile["row"], m._pile_x(pile))
				m._animate_pile_release(pile)
			continue
		if entry.has("boss"):
			m._announce(Lang.f("boss_coming", [BossData.name_of(entry["boss"])]))
			m._spawn_boss(entry["boss"], entry["row"], entry.get("hp", 1.0))
			continue
		if entry.has("snail"):
			continue
		m._spawn_enemy(entry["type"], row)
		# Kilku w jednym rzedzie: kolejni ustawieni tuz za pierwszym.
		var extra: float = per_row[row] * m.CELL * 0.7
		per_row[row] += 1
		var spawned: Dictionary = m.enemies.back()
		spawned["x"] += extra
		spawned["node"].position.x = spawned["x"]

# --- Halloween (10): przebrania ---
func _disguise(e: Dictionary) -> void:
	var kinds := []
	for k in range(m.ENEMY_TYPES.size()):
		if k != e["type_idx"]:
			kinds.append(k)
	var look: int = kinds.pick_random()
	e["disguise"] = look
	e["mask_nodes"] = []
	var node: Control = e["node"]
	if node is TextureRect:
		node.texture = PlantData.load_texture(m.ENEMY_TYPES[look]["texture"])
	var mask := UiIcons.seasonal_icon("disguise_mask", MASK_SIZE)
	mask.position = Vector2(node.size.x / 2.0 - MASK_SIZE / 2.0, node.size.y * 0.18)
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_child(mask)
	e["mask_nodes"].append(mask)
	if reveal_all:
		_show_true_kind(e)

# Latarka: pod przebraniem widac maly obrazek prawdziwego rodzaju.
func _show_true_kind(e: Dictionary) -> void:
	if e.get("true_kind_shown", false) or not e.has("disguise"):
		return
	e["true_kind_shown"] = true
	var icon: TextureRect = m._make_sprite(m.ENEMY_TYPES[e["type_idx"]]["texture"], 30)
	icon.position = Vector2(-6.0, -10.0)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	e["node"].add_child(icon)
	e["mask_nodes"].append(icon)

func _reveal_existing() -> void:
	for e in m.enemies:
		_show_true_kind(e)

# Przebranie spada po pierwszym trafieniu: szkodnik wraca do prawdziwego wygladu.
func _update_disguise() -> void:
	for e in m.enemies:
		if e.has("disguise") and e["hp"] < e["max_hp"]:
			_unmask(e)

func _unmask(e: Dictionary) -> void:
	e.erase("disguise")
	for n in e.get("mask_nodes", []):
		if is_instance_valid(n):
			n.queue_free()
	e["mask_nodes"] = []
	if e["node"] is TextureRect:
		e["node"].texture = PlantData.load_texture(m.ENEMY_TYPES[e["type_idx"]]["texture"])
	m._float_text(e["node"].position + Vector2(0, -10), "?!", Color(1.0, 0.8, 0.3))

# --- Andrzejkowe wrozby (11) ---
func _roll_fortune(good: bool) -> String:
	if good:
		return ["water", "fertilizer"].pick_random()
	return FORTUNES.pick_random()

# Ciemny pasek z ramka pod plansza (wrozby, licznik zasad miesiaca).
func _bottom_box(pos: Vector2, box_size: Vector2, fill: Color, border: Color) -> Panel:
	var box := Panel.new()
	box.position = pos
	box.size = box_size
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := UiIcons.round_style(fill, 12)
	sb.set_border_width_all(2)
	sb.border_color = border
	box.add_theme_stylebox_override("panel", sb)
	m.add_child(box)
	return box

func _show_fortune() -> void:
	if fortune_label != null:
		fortune_label.text = Lang.f("sm_fortune_next", [Lang.t("sm_fortune_" + fortune_next)])
		# Krotkie powiekszenie, zeby gracz zauwazyl nowa wrozbe.
		fortune_label.scale = Vector2(1.15, 1.15)
		fortune_label.create_tween().tween_property(fortune_label, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK)

func _apply_fortune(kind: String, queue: Array) -> void:
	fortune_fast = false
	match kind:
		"double_row":
			var row := randi_range(0, m.ROWS - 1)
			var added := 0
			for entry in queue.duplicate():
				if entry.get("row", -1) == row and not entry.has("boss") and not entry.has("pile") and not entry.has("snail"):
					queue.insert(randi_range(0, queue.size()), entry.duplicate())
					added += 1
			while added < 3 and not queue.is_empty():
				queue.insert(randi_range(0, queue.size()), {"type": randi() % 2, "row": row})
				added += 1
			_say(Lang.f("sm_fortune_double_row_now", [row + 1]))
		"water":
			bonus_left["water"] = FORTUNE_WATER_TIME
			_say(Lang.t("sm_fortune_water_now"))
		"fertilizer":
			m._spawn_fertilizer_drop()
			_say(Lang.t("sm_fortune_fertilizer_now"))
		"fast":
			fortune_fast = true
			_say(Lang.t("sm_fortune_fast_now"))

# --- Sniezki (12): czesc szkodnikow rzuca sniezkami w rosliny z odleglosci kilku pol ---
func _update_snowballs(delta: float) -> void:
	var spec: Dictionary = rules["snowballs"]
	for e in m.enemies:
		if not e.get("thrower", false) or e.has("away") or e.has("carrying") or e.get("scared", 0.0) > 0.0:
			continue
		if m._is_untouchable(e):
			continue
		e["throw_timer"] -= delta
		if e["throw_timer"] > 0.0:
			continue
		var target := _snowball_target(e, int(spec["range"]))
		if target.is_empty():
			e["throw_timer"] = 0.4
			continue
		e["throw_timer"] = float(spec["every"])
		_throw_snowball(e, target, float(spec["stun"]))

# Najblizsza roslina w rzedzie szkodnika, najwyzej "range" pol przed nim (w strone domu).
func _snowball_target(e: Dictionary, reach: int) -> Dictionary:
	var col: int = m._enemy_col(e)
	var best := {}
	for plant in m.plants:
		if plant["row"] != e["row"] or plant["col"] >= col or col - plant["col"] > reach:
			continue
		if PlantData.TYPES[plant["type_idx"]]["role"] == "thorns":
			continue
		if best.is_empty() or plant["col"] > best["col"]:
			best = plant
	return best

func _throw_snowball(e: Dictionary, plant: Dictionary, stun: float) -> void:
	var ball := UiIcons.seasonal_icon("snowball", 30.0)
	ball.z_index = 4
	var from: Vector2 = m._enemy_center(e) - Vector2(15, 15)
	var to: Vector2 = plant["node"].position + Vector2(m.CELL * 0.25, 0)
	var miss := gloves_left > 0
	if miss:
		gloves_left -= 1
		to += Vector2(-m.CELL * 0.8, 30)
	ball.position = from
	m.add_child(ball)
	var tw := ball.create_tween()
	tw.tween_property(ball, "position", to, 0.4)
	tw.tween_callback(ball.queue_free)
	if miss:
		return
	plant["disable_timer"] = max(plant["disable_timer"], stun)
	var node: Control = plant["node"]
	node.self_modulate = SNOWBALL_STUN_TINT
	var recover := node.create_tween()
	recover.tween_interval(stun)
	recover.tween_callback(func(): node.self_modulate = Color(1, 1, 1))
