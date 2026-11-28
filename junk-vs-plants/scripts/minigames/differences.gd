extends MiniGame

# Znajdz roznice: 2 obrazki ogrodu obok siebie, prawy rozni sie w 5 miejscach
# (brak elementu, inny kolor, przesuniecie, inny wariant). Stuknij roznice na
# dowolnym obrazku. Pomylka = -3 s. 60 s. Gwiazdki wg pozostalego czasu
# (>=30 s = 3, >=15 s = 2, wszystkie = 1). Etapy 0-4: wiecej elementow, subtelniejsze roznice.
# Opcjonalne grafiki w res://assets/sprites/minigames/differences/: bg.png (tlo ogrodu
# 590x540, rysowane na obu obrazkach), mark.png (znacznik znalezionej roznicy).

const ART := "res://assets/sprites/minigames/differences/"
const GAME_TIME := 60.0
const PENALTY := 3.0
const DIFF_COUNT := 5
const PIC_SIZE := Vector2(590, 540)
const PIC_POS := [Vector2(30, 110), Vector2(660, 110)]
const HIT_RADIUS := 52.0
# Parametry etapow: liczba elementow, w tym na niebie; przesuniecie; nasycenie/odsuniecie koloru.
const ELEMENTS := [8, 9, 10, 12, 14]
const SKY_COUNT := [3, 3, 4, 4, 4]
const MOVE_DIST := [60.0, 50.0, 42.0, 34.0, 28.0]
const HUE_SHIFT := [0.45, 0.35, 0.25, 0.18, 0.12]
const TINT_SAT := [0.7, 0.55, 0.42, 0.32, 0.24]
const PLANT_IDS := [0, 1, 4, 11, 3, 9]
const TRASH_TEX := ["res://assets/sprites/enemies/can.png", "res://assets/sprites/enemies/bottle.png", "res://assets/sprites/enemies/sponge.png"]
const SKY_TYPES := ["sun", "cloud", "cloud", "bird"]
const GROUND_TYPES := ["flower", "flower", "trash", "tree", "can", "plant", "flower", "trash"]
const FLOWER_COLORS := [Color(0.95, 0.25, 0.3), Color(1.0, 0.6, 0.15), Color(0.3, 0.5, 1.0), Color(0.7, 0.35, 0.9), Color(1.0, 0.5, 0.75)]

var rng := RandomNumberGenerator.new()
var left_elems: Array = []    # {"type","pos","color","variant"}
var right_elems: Array = []
var diffs: Array = []         # {"idx","kind","found"}
var pics: Array = []
var found := 0
var time_left := GAME_TIME
var tex_cache := {}
var bg_tex: Texture2D
var mark_tex: Texture2D
var ended := false
var flash: Array = [0.0, 0.0]
var flash_pos: Array = [Vector2.ZERO, Vector2.ZERO]

func _ready() -> void:
	setup_screen(Color(0.55, 0.78, 0.95))
	var d := Time.get_date_dict_from_system()
	rng.seed = hash(stage * 100003 + int(d["year"]) * 372 + int(d["month"]) * 31 + int(d["day"]))
	if ResourceLoader.exists(ART + "bg.png"):
		bg_tex = load(ART + "bg.png")
	if ResourceLoader.exists(ART + "mark.png"):
		mark_tex = load(ART + "mark.png")
	_generate()
	for s in 2:
		var pic := Control.new()
		pic.position = PIC_POS[s]
		pic.size = PIC_SIZE
		pic.clip_contents = true
		pic.mouse_filter = Control.MOUSE_FILTER_STOP
		pic.draw.connect(_draw_pic.bind(s))
		pic.gui_input.connect(_on_pic_input.bind(s))
		add_child(pic)
		pics.append(pic)
	_update_info()

# --- Generowanie obrazka ---

func _generate() -> void:
	var st := clampi(stage, 0, 4)
	var n: int = ELEMENTS[st]
	var sky_n: int = SKY_COUNT[st]
	var placed: Array = []
	for i in n:
		var is_sky := i < sky_n
		var type: String = SKY_TYPES[i] if is_sky else GROUND_TYPES[rng.randi() % GROUND_TYPES.size()]
		var pos := _free_pos(placed, is_sky)
		placed.append(pos)
		var el := {"type": type, "pos": pos, "color": _base_color(type), "variant": 0}
		if type == "plant":
			el["variant"] = PLANT_IDS[rng.randi() % PLANT_IDS.size()]
		else:
			el["variant"] = rng.randi() % _variant_count(type)
		left_elems.append(el)
	for el in left_elems:
		right_elems.append(el.duplicate())
	# Wybor roznic: 5 roznych elementow, kazda inny rodzaj, gdy to mozliwe.
	var order := range(n)
	for i in range(n - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var tmp = order[i]
		order[i] = order[j]
		order[j] = tmp
	var kinds := ["missing", "color", "moved", "variant", "color"]
	for k in DIFF_COUNT:
		var idx: int = order[k]
		var kind: String = kinds[k]
		kind = _apply_diff(idx, kind, st)
		diffs.append({"idx": idx, "kind": kind, "found": false})

func _base_color(type: String) -> Color:
	match type:
		"flower": return FLOWER_COLORS[rng.randi() % FLOWER_COLORS.size()]
		"trash": return Color.from_hsv(rng.randf(), 0.5, 0.9)
		"can": return Color.from_hsv(rng.randf(), 0.6, 0.85)
		"tree": return Color(0.2, 0.62, 0.25)
		"sun": return Color(1.0, 0.85, 0.15)
		"cloud": return Color(1.0, 1.0, 1.0)
		"bird": return Color(0.3, 0.3, 0.45)
	return Color.WHITE

func _variant_count(type: String) -> int:
	match type:
		"flower", "cloud", "sun", "bird", "can", "tree": return 2
		"trash": return 3
	return 1

# Zwraca faktycznie uzyty rodzaj roznicy (czasem trzeba zmienic, gdy sie nie da).
func _apply_diff(idx: int, kind: String, st: int) -> String:
	var el: Dictionary = right_elems[idx]
	if kind == "missing":
		el["type"] = "none"
		return kind
	if kind == "moved":
		for attempt in 12:
			var ang := rng.randf() * TAU
			var np: Vector2 = el["pos"] + Vector2(cos(ang), sin(ang)) * MOVE_DIST[st]
			if _in_bounds(np, el["type"]):
				el["pos"] = np
				return kind
		kind = "color"
	if kind == "variant":
		if el["type"] == "plant":
			var cur: int = el["variant"]
			var other: int = PLANT_IDS[(PLANT_IDS.find(cur) + 1 + rng.randi() % (PLANT_IDS.size() - 1)) % PLANT_IDS.size()]
			el["variant"] = other
			return kind
		if _variant_count(el["type"]) > 1:
			el["variant"] = (int(el["variant"]) + 1) % _variant_count(el["type"])
			return kind
		kind = "color"
	# Kolor.
	if el["type"] == "plant":
		el["color"] = Color.from_hsv(rng.randf(), TINT_SAT[st], 1.0)
	elif el["type"] == "cloud":
		el["color"] = Color.from_hsv(rng.randf_range(0.0, 1.0), TINT_SAT[st] * 0.6, 1.0)
	else:
		var c: Color = el["color"]
		var sign := 1.0 if rng.randf() < 0.5 else -1.0
		el["color"] = Color.from_hsv(fposmod(c.h + sign * HUE_SHIFT[st], 1.0), maxf(c.s, 0.5), maxf(c.v, 0.8))
	return "color"

func _in_bounds(p: Vector2, type: String) -> bool:
	var sky := type in ["sun", "cloud", "bird"]
	if sky:
		return p.x > 50 and p.x < PIC_SIZE.x - 50 and p.y > 40 and p.y < 160
	return p.x > 50 and p.x < PIC_SIZE.x - 50 and p.y > 275 and p.y < 500

func _free_pos(placed: Array, sky: bool) -> Vector2:
	var min_d := 120.0 if sky else 82.0
	for round in 6:
		for attempt in 60:
			var p := Vector2(rng.randf_range(60, PIC_SIZE.x - 60), rng.randf_range(45, 150)) if sky \
				else Vector2(rng.randf_range(60, PIC_SIZE.x - 60), rng.randf_range(285, 495))
			var ok := true
			for q in placed:
				if p.distance_to(q) < min_d:
					ok = false
					break
			if ok:
				return p
		min_d *= 0.85
	return Vector2(rng.randf_range(60, PIC_SIZE.x - 60), 300 if not sky else 80)

# --- Gra ---

func _update_info() -> void:
	set_info(Lang.f("differences_info", [found, DIFF_COUNT, int(ceil(time_left))]))

func _process(delta: float) -> void:
	for s in 2:
		if flash[s] > 0.0:
			flash[s] -= delta
			pics[s].queue_redraw()
	if finished or ended:
		return
	time_left -= delta
	if time_left <= 0.0:
		time_left = 0.0
		_lose()
		return
	_update_info()

func _on_pic_input(event: InputEvent, side: int) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if finished or ended:
		return
	var p: Vector2 = event.position
	for d in diffs:
		if d["found"]:
			continue
		var l: Dictionary = left_elems[d["idx"]]
		var r: Dictionary = right_elems[d["idx"]]
		if p.distance_to(l["pos"]) <= HIT_RADIUS or (r["type"] != "none" and p.distance_to(r["pos"]) <= HIT_RADIUS):
			d["found"] = true
			found += 1
			for pic in pics:
				pic.queue_redraw()
			_update_info()
			if found >= DIFF_COUNT:
				_win()
			return
	# Pomylka.
	time_left -= PENALTY
	flash[side] = 0.4
	flash_pos[side] = p
	pics[side].queue_redraw()
	var tag := make_label(Lang.t("differences_penalty"), 40, PIC_POS[side] + p - Vector2(40, 50), Vector2(100, 50))
	tag.add_theme_color_override("font_color", Color(0.85, 0.1, 0.1))
	add_child(tag)
	var tw := create_tween()
	tw.tween_property(tag, "position:y", tag.position.y - 50, 0.6)
	tw.parallel().tween_property(tag, "modulate:a", 0.0, 0.6)
	tw.tween_callback(tag.queue_free)
	if time_left <= 0.0:
		time_left = 0.0
		_lose()

func _win() -> void:
	ended = true
	var secs := int(time_left)
	var stars := 3 if time_left >= 30.0 else (2 if time_left >= 15.0 else 1)
	finish_stars(stars, Lang.f("differences_win", [secs]))

func _lose() -> void:
	ended = true
	finish_stars(0, Lang.f("differences_lose", [found, DIFF_COUNT]))

# --- Rysowanie ---

func _get_tex(path: String) -> Texture2D:
	if not tex_cache.has(path):
		tex_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return tex_cache[path]

func _draw_pic(side: int) -> void:
	var c: Control = pics[side]
	if bg_tex != null:
		c.draw_texture_rect(bg_tex, Rect2(Vector2.ZERO, PIC_SIZE), false)
	else:
		c.draw_rect(Rect2(0, 0, PIC_SIZE.x, 230), Color(0.6, 0.82, 1.0), true)
		c.draw_rect(Rect2(0, 230, PIC_SIZE.x, PIC_SIZE.y - 230), Color(0.45, 0.75, 0.35), true)
		# Plot.
		for x in range(10, int(PIC_SIZE.x), 52):
			c.draw_rect(Rect2(x, 190, 34, 85), Color(0.75, 0.55, 0.3), true)
			c.draw_rect(Rect2(x, 190, 34, 85), Color(0.5, 0.35, 0.18), false, 3.0)
		c.draw_rect(Rect2(0, 215, PIC_SIZE.x, 12), Color(0.85, 0.65, 0.38), true)
		c.draw_rect(Rect2(0, 245, PIC_SIZE.x, 12), Color(0.85, 0.65, 0.38), true)
	c.draw_rect(Rect2(Vector2.ZERO, PIC_SIZE), Color(0.25, 0.2, 0.12), false, 6.0)
	# Elementy od gory do dolu (kolejnosc wg y).
	var list: Array = left_elems if side == 0 else right_elems
	var order := range(list.size())
	order.sort_custom(func(a, b): return list[a]["pos"].y < list[b]["pos"].y)
	for i in order:
		_draw_element(c, list[i])
	# Znaczniki znalezionych roznic.
	for d in diffs:
		if d["found"]:
			var el: Dictionary = list[d["idx"]]
			var base: Dictionary = left_elems[d["idx"]]
			var p: Vector2 = base["pos"] if el["type"] == "none" else el["pos"]
			if mark_tex != null:
				c.draw_texture_rect(mark_tex, Rect2(p - Vector2(55, 55), Vector2(110, 110)), false)
			else:
				c.draw_arc(p, 50.0, 0.0, TAU, 40, Color(0.9, 0.1, 0.1), 6.0)
	if flash[side] > 0.0:
		c.draw_circle(flash_pos[side], 30.0, Color(1, 0.1, 0.1, 0.5))

func _draw_element(c: Control, el: Dictionary) -> void:
	var p: Vector2 = el["pos"]
	var col: Color = el["color"]
	var v: int = el["variant"]
	match el["type"]:
		"flower":
			c.draw_line(p, p + Vector2(0, 50), Color(0.2, 0.55, 0.2), 6.0)
			c.draw_circle(p + Vector2(14, 34), 9.0, Color(0.25, 0.6, 0.25))
			var petals := 5 if v == 0 else 8
			for k in petals:
				var a := TAU * k / petals
				c.draw_circle(p + Vector2(cos(a), sin(a)) * 17.0, 12.0, col)
			c.draw_circle(p, 11.0, Color(1.0, 0.85, 0.2))
		"trash":
			var tex := _get_tex(TRASH_TEX[v]) if ResourceLoader.exists(TRASH_TEX[v]) else null
			if tex != null:
				c.draw_texture_rect(tex, Rect2(p - Vector2(40, 40), Vector2(80, 80)), false, col.lerp(Color.WHITE, 0.55))
			elif v == 0:
				c.draw_rect(Rect2(p.x - 20, p.y - 28, 40, 56), col, true)
				c.draw_rect(Rect2(p.x - 20, p.y - 28, 40, 10), col.darkened(0.3), true)
			elif v == 1:
				c.draw_rect(Rect2(p.x - 10, p.y - 36, 20, 24), col.darkened(0.2), true)
				c.draw_circle(p + Vector2(0, 8), 22.0, col)
			else:
				c.draw_circle(p + Vector2(0, 6), 28.0, col)
				c.draw_circle(p + Vector2(-14, -22), 8.0, col.darkened(0.25))
				c.draw_circle(p + Vector2(14, -22), 8.0, col.darkened(0.25))
		"can":
			var dirn := 1.0 if v == 0 else -1.0
			c.draw_rect(Rect2(p.x - 26, p.y - 16, 52, 38), col, true)
			c.draw_line(p + Vector2(26 * dirn, 0), p + Vector2(50 * dirn, -20), col.darkened(0.2), 7.0)
			c.draw_arc(p + Vector2(-4 * dirn, -16), 20.0, PI, TAU, 14, col.darkened(0.3), 6.0)
		"tree":
			c.draw_rect(Rect2(p.x - 9, p.y, 18, 55), Color(0.5, 0.32, 0.15), true)
			if v == 0:
				c.draw_circle(p + Vector2(0, -10), 38.0, col)
				c.draw_circle(p + Vector2(-24, 6), 26.0, col.darkened(0.08))
			else:
				c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -52), p + Vector2(-38, 20), p + Vector2(38, 20)]), col.darkened(0.1))
		"plant":
			var path: String = PlantData.TYPES[v]["texture"]
			var tex := _get_tex(path)
			if tex != null:
				c.draw_texture_rect(tex, Rect2(p - Vector2(42, 42), Vector2(84, 84)), false, col)
			else:
				c.draw_circle(p, 26.0, Color(0.3, 0.7, 0.3).lerp(col, 0.4))
		"sun":
			var rays := 8 if v == 0 else 12
			for k in rays:
				var a := TAU * k / rays
				c.draw_line(p + Vector2(cos(a), sin(a)) * 40.0, p + Vector2(cos(a), sin(a)) * 56.0, col, 6.0)
			c.draw_circle(p, 34.0, col)
		"cloud":
			c.draw_circle(p, 26.0, col)
			c.draw_circle(p + Vector2(-30, 8), 20.0, col)
			c.draw_circle(p + Vector2(32, 8), 22.0, col)
			if v == 1:
				c.draw_circle(p + Vector2(8, -22), 18.0, col)
			c.draw_rect(Rect2(p.x - 32, p.y + 6, 66, 24), col, true)
		"bird":
			var dirn := 1.0 if v == 0 else -1.0
			c.draw_circle(p, 18.0, col)
			c.draw_circle(p + Vector2(16 * dirn, -6), 11.0, col)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(24 * dirn, -8), p + Vector2(36 * dirn, -4), p + Vector2(24 * dirn, 0)]), Color(1.0, 0.65, 0.1))
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-4 * dirn, -4), p + Vector2(-14 * dirn, -32), p + Vector2(8 * dirn, -8)]), col.lightened(0.15))
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-16 * dirn, 2), p + Vector2(-38 * dirn, 14), p + Vector2(-16 * dirn, 10)]), col.darkened(0.1))
