extends MiniGame

# Rzut nasionkiem (dodatek): proca. Gracz przeciaga nasionko do tylu (w lewo i w
# dol) i puszcza - nasionko leci parabola do doniczek. Dalsza doniczka = wiecej
# punktow (3 / 5 / 8). Czasem wieje wiatr (strzalka pokazuje kierunek i sile).
# 10 rzutow, wynik = suma punktow. Podpowiedz toru pokazuje tylko poczatek lotu
# (bez wiatru).
#
# Opcjonalne grafiki (res://assets/sprites/minigames/seed_throw/):
#   seed.png (nasionko 48x48), pot.png (doniczka 120x70), slingshot.png (proca 120x200)

const ART_DIR := "res://assets/sprites/minigames/seed_throw/"
const ANCHOR := Vector2(170, 470)
const GROUND_Y := 650.0
const POT_TOP := 590.0
const POT_HALF := 48.0
const GRAVITY := 900.0
const POWER := 5.0
const MAX_PULL := 200.0
const MIN_PULL := 40.0
const WIND_ACCEL := 35.0
const THROWS := 10
const HINT_TIME := 0.55
# Zakresy polozenia doniczek (x) i punkty: blisko, srodek, daleko.
const POT_RANGES := [Vector3(520, 660, 3), Vector3(760, 900, 5), Vector3(1000, 1170, 8)]

var canvas: Control
var tex_cache := {}
var pots: Array = []
var wind := 0
var throws_done := 0
var score := 0
var state := "aim"
var wait_timer := 0.0
var press_pos := Vector2.ZERO
var dragging := false
var seed_pos := ANCHOR
var seed_vel := Vector2.ZERO
var seed_visible := true

func _ready() -> void:
	setup_screen(Color(0.6, 0.84, 0.98))
	canvas = Control.new()
	canvas.size = SCREEN_SIZE
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canvas)
	move_child(canvas, 1)
	canvas.draw.connect(_draw_world)
	_new_round()
	var hint := make_label(Lang.t("seed_throw_hint"), 28, Vector2(20, 680), Vector2(560, 36))
	add_child(hint)

func _tex(file: String) -> Texture2D:
	if not tex_cache.has(file):
		var path := ART_DIR + file
		tex_cache[file] = load(path) if ResourceLoader.exists(path) else null
	return tex_cache[file]

func _new_round() -> void:
	pots.clear()
	for r in POT_RANGES:
		pots.append({"x": randf_range(r.x, r.y), "points": int(r.z)})
	wind = 0
	if randf() < 0.5:
		wind = (randi() % 3 + 1) * (1 if randf() < 0.5 else -1)
	seed_pos = ANCHOR
	seed_visible = true
	state = "aim"
	_update_info()

func _update_info() -> void:
	set_info(Lang.f("seed_throw_info", [mini(throws_done + 1, THROWS), score]))

# --- Wejscie ---

func _input(event: InputEvent) -> void:
	if finished or state != "aim":
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if event.position.y > 80.0:
				dragging = true
				press_pos = event.position
		elif dragging:
			dragging = false
			_release()
	elif event is InputEventMouseMotion and dragging:
		var d: Vector2 = event.position - press_pos
		seed_pos = ANCHOR + d.limit_length(MAX_PULL)

func _release() -> void:
	var pull := ANCHOR - seed_pos
	if pull.length() < MIN_PULL or pull.x <= 0.0:
		seed_pos = ANCHOR
		return
	seed_vel = pull * POWER
	state = "fly"

func _hit_pot(x: float) -> int:
	for i in range(pots.size()):
		if absf(x - float(pots[i]["x"])) <= POT_HALF:
			return i
	return -1

func _process(delta: float) -> void:
	if finished:
		return
	if state == "fly":
		seed_vel.y += GRAVITY * delta
		seed_vel.x += wind * WIND_ACCEL * delta
		seed_pos += seed_vel * delta
		if seed_vel.y > 0.0 and seed_pos.y >= POT_TOP:
			var idx := _hit_pot(seed_pos.x)
			if idx >= 0:
				var pts: int = pots[idx]["points"]
				score += pts
				seed_pos = Vector2(pots[idx]["x"], POT_TOP + 14.0)
				_end_throw("+%d" % pts, Vector2(pots[idx]["x"], POT_TOP - 70.0), Color(0.1, 0.5, 0.15))
				return
		if seed_pos.y >= GROUND_Y or seed_pos.x > VIEWPORT_WIDTH + 40.0 or seed_pos.x < -40.0:
			seed_pos.y = minf(seed_pos.y, GROUND_Y)
			_end_throw(Lang.t("seed_throw_miss"), Vector2(clampf(seed_pos.x, 100.0, 1100.0), GROUND_Y - 110.0), Color(0.75, 0.2, 0.1))
	elif state == "wait":
		wait_timer -= delta
		if wait_timer <= 0.0:
			if throws_done >= THROWS:
				finish_score(score, Lang.f("seed_throw_result", [score]))
			else:
				_new_round()
	canvas.queue_redraw()

func _end_throw(text: String, at: Vector2, color: Color) -> void:
	throws_done += 1
	state = "wait"
	wait_timer = 1.0
	_update_info()
	var label := make_label(text, 48, at - Vector2(100, 0), Vector2(200, 60))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", color)
	add_child(label)
	var tw := label.create_tween()
	tw.tween_property(label, "position:y", at.y - 60.0, 0.9)
	tw.parallel().tween_property(label, "modulate:a", 0.0, 0.9)
	tw.tween_callback(label.queue_free)

# --- Rysowanie ---

func _draw_world() -> void:
	canvas.draw_rect(Rect2(0, GROUND_Y - 10, VIEWPORT_WIDTH, VIEWPORT_HEIGHT), Color(0.3, 0.62, 0.25))
	canvas.draw_rect(Rect2(0, GROUND_Y - 10, VIEWPORT_WIDTH, 10), Color(0.22, 0.5, 0.18))
	_draw_wind()
	_draw_sling_back()
	# Doniczki z punktami.
	var font := ThemeDB.fallback_font
	for p in pots:
		var x: float = p["x"]
		var pot_tex := _tex("pot.png")
		if pot_tex != null:
			canvas.draw_texture_rect(pot_tex, Rect2(x - 60, POT_TOP - 10, 120, 70), false)
		else:
			var body := PackedVector2Array([Vector2(x - 56, POT_TOP), Vector2(x + 56, POT_TOP), Vector2(x + 40, GROUND_Y), Vector2(x - 40, GROUND_Y)])
			canvas.draw_colored_polygon(body, Color(0.8, 0.42, 0.25))
			canvas.draw_rect(Rect2(x - 60, POT_TOP - 8, 120, 18), Color(0.9, 0.52, 0.3))
			canvas.draw_rect(Rect2(x - 46, POT_TOP - 4, 92, 6), Color(0.35, 0.2, 0.1))
		canvas.draw_string(font, Vector2(x - 40, POT_TOP + 42), str(p["points"]), HORIZONTAL_ALIGNMENT_CENTER, 80, 32, Color(1, 1, 1))
	# Podpowiedz toru - tylko poczatek luku.
	if state == "aim" and dragging:
		var pull := ANCHOR - seed_pos
		if pull.length() >= MIN_PULL and pull.x > 0.0:
			var v := pull * POWER
			var t := 0.05
			while t <= HINT_TIME:
				var pos := ANCHOR + v * t + Vector2(0, 0.5 * GRAVITY * t * t)
				var fade := 1.0 - t / (HINT_TIME + 0.1)
				canvas.draw_circle(pos, 7.0, Color(1, 1, 1, fade))
				t += 0.06
	_draw_seed()
	_draw_sling_front()

func _draw_seed() -> void:
	if not seed_visible:
		return
	var tex := _tex("seed.png")
	if tex != null:
		canvas.draw_texture_rect(tex, Rect2(seed_pos - Vector2(24, 24), Vector2(48, 48)), false)
	else:
		canvas.draw_circle(seed_pos, 18, Color(0.45, 0.28, 0.12))
		canvas.draw_circle(seed_pos + Vector2(-5, -5), 6, Color(0.7, 0.5, 0.25))
		canvas.draw_circle(seed_pos + Vector2(8, -10), 5, Color(0.3, 0.75, 0.25))

func _draw_sling_back() -> void:
	var tex := _tex("slingshot.png")
	if tex != null:
		canvas.draw_texture_rect(tex, Rect2(ANCHOR.x - 60, ANCHOR.y - 40, 120, 200), false)
		return
	var wood := Color(0.45, 0.3, 0.16)
	canvas.draw_line(Vector2(ANCHOR.x, 640), Vector2(ANCHOR.x, 540), wood, 16.0)
	canvas.draw_line(Vector2(ANCHOR.x, 545), Vector2(ANCHOR.x - 38, 450), wood, 14.0)
	if state == "aim" and dragging:
		canvas.draw_line(Vector2(ANCHOR.x - 38, 455), seed_pos, Color(0.25, 0.15, 0.1), 5.0)

func _draw_sling_front() -> void:
	var tex := _tex("slingshot.png")
	if tex != null:
		return
	var wood := Color(0.55, 0.38, 0.2)
	canvas.draw_line(Vector2(ANCHOR.x, 545), Vector2(ANCHOR.x + 38, 450), wood, 14.0)
	if state == "aim" and dragging:
		canvas.draw_line(Vector2(ANCHOR.x + 38, 455), seed_pos, Color(0.25, 0.15, 0.1), 5.0)

func _draw_wind() -> void:
	var font := ThemeDB.fallback_font
	var cx := 640.0
	var y := 105.0
	if wind == 0:
		canvas.draw_string(font, Vector2(cx - 150, y + 10), Lang.t("seed_throw_nowind"), HORIZONTAL_ALIGNMENT_CENTER, 300, 28, Color(0.15, 0.12, 0.1))
		return
	canvas.draw_string(font, Vector2(cx - 150, y - 30), Lang.t("seed_throw_wind"), HORIZONTAL_ALIGNMENT_CENTER, 300, 28, Color(0.15, 0.12, 0.1))
	var sgn := 1.0 if wind > 0 else -1.0
	var arrow_len := absf(wind) * 45.0
	var col := Color(0.2, 0.4, 0.8)
	var tail := Vector2(cx - sgn * arrow_len / 2.0, y)
	var head := Vector2(cx + sgn * arrow_len / 2.0, y)
	canvas.draw_line(tail, head, col, 10.0)
	canvas.draw_colored_polygon(PackedVector2Array([head + Vector2(sgn * 22, 0), head + Vector2(0, -20), head + Vector2(0, 20)]), col)
