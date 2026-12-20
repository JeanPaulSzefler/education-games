extends MiniGame

# Wieza z doniczek (dodatek): doniczka przesuwa sie nad wieza w lewo i w prawo,
# dotkniecie (albo spacja) ja upuszcza. Wystajaca czesc odpada, wiec wieza sie
# zweza. Idealne trafienie (kilka pikseli) = w doniczce rosnie roslinka, a
# szerokosc czesciowo wraca. Chybienie = koniec. Wynik = liczba polozonych doniczek.
#
# Opcjonalne grafiki (res://assets/sprites/minigames/pot_tower/):
#   pot.png (terakotowa doniczka, rozciagana do szerokosci), plant.png (roslinka 64x64)

const ART_DIR := "res://assets/sprites/minigames/pot_tower/"
const GROUND_Y := 640.0
const POT_H := 52.0
const BASE_W := 280.0
const MIN_W := 14.0
const PERFECT := 10.0
const GROW := 16.0
const HOVER := 70.0
const START_SPEED := 280.0
const SPEED_PER_POT := 14.0
const MAX_SPEED := 760.0
const POT_COLORS := [Color(0.85, 0.45, 0.25), Color(0.92, 0.6, 0.3), Color(0.78, 0.38, 0.3), Color(0.9, 0.7, 0.4)]

var canvas: Control
var tap_label: Label
var tex_cache := {}
var blocks: Array = []
var debris: Array = []
var cam := 0.0
var cur_x := 40.0
var cur_w := BASE_W
var dir := 1.0
var state := "move"
var drop_off := 0.0
var drop_v := 0.0
var fall_y := 0.0
var end_timer := -1.0
var score := 0

func _ready() -> void:
	setup_screen(Color(0.6, 0.84, 0.98))
	canvas = Control.new()
	canvas.size = SCREEN_SIZE
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canvas)
	move_child(canvas, 1)
	canvas.draw.connect(_draw_world)
	blocks.append({"x": (VIEWPORT_WIDTH - BASE_W) / 2.0, "w": BASE_W, "plant": false})
	tap_label = make_label(Lang.t("pot_tower_tap"), 34, Vector2(0, 80), Vector2(VIEWPORT_WIDTH, 50))
	tap_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(tap_label)
	_next_pot()
	_update_info()

func _tex(file: String) -> Texture2D:
	if not tex_cache.has(file):
		var path := ART_DIR + file
		tex_cache[file] = load(path) if ResourceLoader.exists(path) else null
	return tex_cache[file]

func _top_y() -> float:
	return GROUND_Y - blocks.size() * POT_H + cam

func _pot_y() -> float:
	return _top_y() - POT_H - (HOVER if state == "move" else drop_off)

func _next_pot() -> void:
	var top: Dictionary = blocks[blocks.size() - 1]
	cur_w = top["w"]
	dir = -dir if blocks.size() > 1 else 1.0
	cur_x = 20.0 if dir > 0.0 else VIEWPORT_WIDTH - 20.0 - cur_w
	state = "move"

func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventMouseMotion) and not is_game_pointer(event):
		return
	if finished or state != "move":
		return
	var tap := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tap = true
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		tap = true
	if tap:
		state = "drop"
		drop_off = HOVER
		drop_v = 0.0
		tap_label.visible = false

func _process(delta: float) -> void:
	if finished:
		return
	var target := maxf(0.0, blocks.size() * POT_H - 300.0)
	cam += (target - cam) * minf(1.0, 6.0 * delta)
	for d in debris.duplicate():
		d["vy"] = float(d["vy"]) + 1800.0 * delta
		d["y"] = float(d["y"]) + float(d["vy"]) * delta
		if float(d["y"]) > VIEWPORT_HEIGHT + 100.0:
			debris.erase(d)
	match state:
		"move":
			var speed := minf(START_SPEED + (blocks.size() - 1) * SPEED_PER_POT, MAX_SPEED)
			cur_x += dir * speed * delta
			if cur_x <= 20.0:
				cur_x = 20.0
				dir = 1.0
			elif cur_x + cur_w >= VIEWPORT_WIDTH - 20.0:
				cur_x = VIEWPORT_WIDTH - 20.0 - cur_w
				dir = -1.0
		"drop":
			drop_v += 2600.0 * delta
			drop_off -= drop_v * delta
			if drop_off <= 0.0:
				drop_off = 0.0
				_land()
		"fall":
			drop_v += 1800.0 * delta
			fall_y += drop_v * delta
	if end_timer >= 0.0:
		end_timer -= delta
		if end_timer < 0.0:
			finish_score(score, Lang.f("pot_tower_result", [score]))
	canvas.queue_redraw()

func _land() -> void:
	var top: Dictionary = blocks[blocks.size() - 1]
	var x0: float = top["x"]
	var w0: float = top["w"]
	var left := maxf(cur_x, x0)
	var right := minf(cur_x + cur_w, x0 + w0)
	if right - left < MIN_W:
		# Chybione calkiem: doniczka spada obok wiezy.
		state = "fall"
		fall_y = _top_y() - POT_H
		drop_v = 0.0
		end_timer = 1.0
		return
	var landing_y := _top_y() - POT_H
	var new_block := {"x": left, "w": right - left, "plant": false}
	if absf(cur_x - x0) <= PERFECT:
		var new_w := minf(w0 + GROW, BASE_W)
		new_block = {"x": x0 - (new_w - w0) / 2.0, "w": new_w, "plant": true}
		_popup(Lang.t("pot_tower_perfect"))
	else:
		if cur_x < x0:
			debris.append({"x": cur_x, "w": x0 - cur_x, "y": landing_y, "vy": 0.0})
		if cur_x + cur_w > x0 + w0:
			debris.append({"x": x0 + w0, "w": cur_x + cur_w - (x0 + w0), "y": landing_y, "vy": 0.0})
	blocks.append(new_block)
	score += 1
	_update_info()
	_next_pot()

func _popup(text: String) -> void:
	var label := make_label(text, 44, Vector2(0, 150), Vector2(VIEWPORT_WIDTH, 60))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color(0.1, 0.5, 0.15))
	add_child(label)
	var tw := label.create_tween()
	tw.tween_property(label, "position:y", 100.0, 0.7)
	tw.parallel().tween_property(label, "modulate:a", 0.0, 0.7)
	tw.tween_callback(label.queue_free)

func _update_info() -> void:
	set_info(Lang.f("pot_tower_info", [score]))

# --- Rysowanie ---

func _draw_pot(x: float, y: float, w: float, color: Color) -> void:
	var tex := _tex("pot.png")
	if tex != null:
		canvas.draw_texture_rect(tex, Rect2(x, y, w, POT_H), false)
		return
	var inset := minf(14.0, w * 0.2)
	var body := PackedVector2Array([
		Vector2(x + 4, y + 12), Vector2(x + w - 4, y + 12),
		Vector2(x + w - inset, y + POT_H), Vector2(x + inset, y + POT_H)])
	canvas.draw_colored_polygon(body, color.darkened(0.12))
	canvas.draw_rect(Rect2(x, y, w, 16), color)
	canvas.draw_rect(Rect2(x + 4, y + 2, w - 8, 4), color.lightened(0.3))

func _draw_plant(x: float, w: float, y: float, full: bool) -> void:
	var tex := _tex("plant.png")
	if tex != null and full:
		canvas.draw_texture_rect(tex, Rect2(x + w / 2.0 - 32, y - 56, 64, 64), false)
		return
	var leaf := Color(0.25, 0.7, 0.25)
	canvas.draw_circle(Vector2(x + 8, y + 2), 12, leaf)
	canvas.draw_circle(Vector2(x + w - 8, y + 2), 12, leaf)
	if full:
		var cx := x + w / 2.0
		canvas.draw_line(Vector2(cx, y + 4), Vector2(cx, y - 30), Color(0.2, 0.55, 0.2), 6.0)
		canvas.draw_circle(Vector2(cx - 14, y - 16), 11, leaf)
		canvas.draw_circle(Vector2(cx + 14, y - 22), 11, leaf)
		for i in range(5):
			canvas.draw_circle(Vector2(cx, y - 40) + Vector2.from_angle(TAU * i / 5.0) * 12.0, 8, Color(1, 0.5, 0.65))
		canvas.draw_circle(Vector2(cx, y - 40), 7, Color(1, 0.9, 0.3))

func _draw_world() -> void:
	canvas.draw_rect(Rect2(0, GROUND_Y + cam, VIEWPORT_WIDTH, VIEWPORT_HEIGHT + 400), Color(0.3, 0.62, 0.25))
	canvas.draw_rect(Rect2(0, GROUND_Y + cam, VIEWPORT_WIDTH, 10), Color(0.22, 0.5, 0.18))
	for i in range(blocks.size()):
		var b: Dictionary = blocks[i]
		var y := GROUND_Y - (i + 1) * POT_H + cam
		if y > VIEWPORT_HEIGHT or y < -POT_H:
			continue
		_draw_pot(b["x"], y, b["w"], POT_COLORS[i % POT_COLORS.size()])
		if b["plant"]:
			_draw_plant(b["x"], b["w"], y, i == blocks.size() - 1)
	for d in debris:
		_draw_pot(d["x"], d["y"], d["w"], Color(0.7, 0.4, 0.3))
	if state == "fall":
		_draw_pot(cur_x, fall_y, cur_w, Color(0.7, 0.4, 0.3))
	else:
		_draw_pot(cur_x, _pot_y(), cur_w, POT_COLORS[blocks.size() % POT_COLORS.size()])
