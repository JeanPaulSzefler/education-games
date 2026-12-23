extends MiniGame

# Zabka na lisciach (dodatek): dotkniecie = skok o rzad do przodu (w gore ekranu).
# Rzedy lisci plyna na przemian w lewo i w prawo, coraz szybciej. Wpadniesz do wody
# albo prad zniesie zabke poza ekran - koniec. Muchy na lisciach daja +3 punkty.
# Wynik = pokonane rzedy + 3 * muchy. Widok przewija sie za zabka.
# Opcjonalne grafiki: assets/sprites/minigames/frog_jump/frog.png, lily_pad.png, fly.png

const ROW_H := 90.0
const PAD_W := 130.0
const PAD_R := 58.0
const FROG_SCREEN_Y := 540.0
const JUMP_TIME := 0.2
const FLY_BONUS := 3
const BANK_EVERY := 10
const ROWS_AHEAD := 10
const ROWS_BEHIND := 4
const ART_DIR := "res://assets/sprites/minigames/frog_jump/"

var world: Control
var rows := {}
var frog: Control
var frog_x := 640.0
var frog_prog := 0.0
var frog_lift := 0.0
var cur_row := 0
var jumping := false
var queued := false
var attached = null
var attach_offset := 0.0
var flies := 0
var dead := false
var started := false
var generated_to := -3
var hint_label: Label

func _ready() -> void:
	setup_screen(Color(0.2, 0.5, 0.78))
	world = Control.new()
	world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(world)
	move_child(world, 1)
	world.position.y = FROG_SCREEN_Y
	frog = _make_frog()
	_ensure_rows()
	world.add_child(frog)
	hint_label = make_label(Lang.t("frog_jump_hint"), 28, Vector2(0, 640), Vector2(1280, 40))
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint_label)
	_update_frog()
	_update_info()

func _score() -> int:
	return cur_row + flies * FLY_BONUS

func _update_info() -> void:
	set_info(Lang.f("frog_jump_info", [cur_row, flies, _score()]))

# --- Rzedy ---

func _is_bank(r: int) -> bool:
	return r <= 0 or r % BANK_EVERY == 0

func _ensure_rows() -> void:
	while generated_to < cur_row + ROWS_AHEAD:
		generated_to += 1
		_make_row(generated_to)
	for r in rows.keys():
		if r < cur_row - ROWS_BEHIND:
			rows[r]["node"].queue_free()
			rows.erase(r)
	if frog != null and frog.get_parent() == world:
		world.move_child(frog, -1)

func _make_row(r: int) -> void:
	var node := Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = Vector2(0, -r * ROW_H)
	world.add_child(node)
	var bank := _is_bank(r)
	var band := ColorRect.new()
	band.position = Vector2(0, -ROW_H / 2.0)
	band.size = Vector2(1280, ROW_H)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if bank:
		band.color = Color(0.45, 0.72, 0.35)
	else:
		band.color = Color(0.2, 0.5, 0.78) if r % 2 == 0 else Color(0.24, 0.55, 0.83)
	node.add_child(band)
	var data := {"node": node, "bank": bank, "pads": [], "dir": 0.0, "speed": 0.0, "span": 0.0}
	if not bank:
		var spacing := 230.0 + minf(r, 40.0) * 3.0 + randf_range(-15.0, 15.0)
		var count := ceili(1500.0 / spacing)
		data["dir"] = 1.0 if r % 2 == 1 else -1.0
		data["speed"] = minf(60.0 + r * 3.5, 240.0) * randf_range(0.88, 1.12)
		data["span"] = count * spacing
		var offset := randf() * spacing
		for k in range(count):
			var pad := _make_pad(node, r)
			pad["x"] = -100.0 + offset + k * spacing
			data["pads"].append(pad)
	rows[r] = data

func _make_pad(row_node: Control, r: int) -> Dictionary:
	var pad_node: Control = MiniGame.texture_or_null(ART_DIR + "lily_pad.png", Vector2(PAD_W, 76))
	if pad_node == null:
		pad_node = Control.new()
		pad_node.size = Vector2(PAD_W, 76)
		pad_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pad_node.draw.connect(_draw_pad.bind(pad_node))
	row_node.add_child(pad_node)
	var fly: Control = null
	if r >= 2 and randf() < 0.28:
		fly = MiniGame.texture_or_null(ART_DIR + "fly.png", Vector2(36, 36))
		if fly == null:
			fly = Control.new()
			fly.size = Vector2(36, 36)
			fly.mouse_filter = Control.MOUSE_FILTER_IGNORE
			fly.draw.connect(_draw_fly.bind(fly))
		fly.position = Vector2(PAD_W / 2.0 - 18, 76 / 2.0 - 18)
		pad_node.add_child(fly)
	return {"node": pad_node, "x": 0.0, "fly": fly}

func _draw_pad(c: Control) -> void:
	var m := c.size / 2.0
	var pts := PackedVector2Array()
	for i in range(1, 27):
		var a := 0.35 + TAU * (i - 1) / 26.0 * 0.94
		pts.append(m + Vector2(cos(a) * 62, sin(a) * 33))
	pts.append(m)
	c.draw_colored_polygon(pts, Color(0.25, 0.68, 0.3))
	var inner := PackedVector2Array()
	for i in range(18):
		var a := TAU * i / 18.0
		inner.append(m + Vector2(cos(a) * 44, sin(a) * 22))
	c.draw_colored_polygon(inner, Color(0.32, 0.76, 0.36))
	c.draw_line(m, m + Vector2(60, 8), Color(0.18, 0.5, 0.25), 2)

func _draw_fly(c: Control) -> void:
	var m := c.size / 2.0
	c.draw_circle(m + Vector2(-8, -8), 9, Color(1, 1, 1, 0.8))
	c.draw_circle(m + Vector2(8, -8), 9, Color(1, 1, 1, 0.8))
	c.draw_circle(m, 8, Color(0.1, 0.1, 0.12))
	c.draw_circle(m + Vector2(-3, -2), 2, Color(1, 0.3, 0.3))
	c.draw_circle(m + Vector2(3, -2), 2, Color(1, 0.3, 0.3))

# --- Zabka ---

func _make_frog() -> Control:
	var f: Control = MiniGame.texture_or_null(ART_DIR + "frog.png", Vector2(64, 64))
	if f == null:
		f = Control.new()
		f.size = Vector2(64, 64)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		f.draw.connect(_draw_frog.bind(f))
	f.pivot_offset = Vector2(32, 32)
	return f

func _draw_frog(c: Control) -> void:
	var dark := Color(0.15, 0.5, 0.2)
	var body := Color(0.3, 0.78, 0.28)
	c.draw_circle(Vector2(12, 52), 11, dark)
	c.draw_circle(Vector2(52, 52), 11, dark)
	c.draw_circle(Vector2(12, 26), 8, dark)
	c.draw_circle(Vector2(52, 26), 8, dark)
	c.draw_circle(Vector2(32, 38), 22, body)
	c.draw_circle(Vector2(32, 44), 12, Color(0.75, 0.92, 0.55))
	for x in [21, 43]:
		c.draw_circle(Vector2(x, 17), 9, body)
		c.draw_circle(Vector2(x, 17), 6, Color(1, 1, 1))
		c.draw_circle(Vector2(x, 15), 3, Color(0.05, 0.05, 0.05))

func _update_frog() -> void:
	frog.position = Vector2(frog_x - 32.0, -frog_prog * ROW_H - 32.0 - frog_lift)

# --- Skok ---

func _jump() -> void:
	if dead or finished:
		return
	if jumping:
		queued = true
		return
	if not started:
		started = true
		hint_label.visible = false
	jumping = true
	attached = null
	var from_row := cur_row
	var tw := create_tween()
	tw.tween_method(_jump_step.bind(from_row), 0.0, 1.0, JUMP_TIME)
	tw.tween_callback(_land)

func _jump_step(t: float, from_row: int) -> void:
	frog_prog = from_row + t
	frog_lift = sin(t * PI) * 34.0
	frog.scale = Vector2.ONE * (1.0 + sin(t * PI) * 0.25)
	_update_frog()

func _land() -> void:
	frog_lift = 0.0
	frog.scale = Vector2.ONE
	jumping = false
	var row = rows.get(cur_row + 1)
	if row == null:
		return
	if row["bank"]:
		cur_row += 1
		frog_prog = cur_row
	else:
		var pad = _pad_under(row, frog_x)
		if pad == null:
			frog_prog = cur_row + 1
			_update_frog()
			_die("frog_jump_splash", true)
			return
		cur_row += 1
		frog_prog = cur_row
		attached = {"row": row, "pad": pad}
		attach_offset = frog_x - pad["x"]
		if pad["fly"] != null:
			pad["fly"].queue_free()
			pad["fly"] = null
			flies += 1
	_ensure_rows()
	_update_frog()
	_update_info()
	if queued:
		queued = false
		_jump()

func _pad_under(row: Dictionary, x: float):
	for pad in row["pads"]:
		if absf(pad["x"] - x) <= PAD_R:
			return pad
	return null

func _die(reason_key: String, sink: bool) -> void:
	if dead:
		return
	dead = true
	if sink:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(frog, "scale", Vector2(0.1, 0.1), 0.5)
		tw.tween_property(frog, "modulate", Color(0.4, 0.6, 1.0, 0.0), 0.6)
	_update_info()
	var text := Lang.t(reason_key) + "\n" + Lang.f("frog_jump_result", [_score(), cur_row, flies])
	get_tree().create_timer(0.9).timeout.connect(func(): finish_score(_score(), text))

# --- Petla ---

func _process(delta: float) -> void:
	for r in rows:
		var row: Dictionary = rows[r]
		if row["bank"]:
			continue
		var step: float = row["dir"] * row["speed"] * delta
		for pad in row["pads"]:
			var x: float = pad["x"] + step
			if x > -100.0 + row["span"]:
				x -= row["span"]
			elif x < -100.0:
				x += row["span"]
			pad["x"] = x
			pad["node"].position = Vector2(x - PAD_W / 2.0, -38)
			if pad["fly"] != null:
				pad["fly"].position.y = 38 - 18 + sin(Time.get_ticks_msec() / 200.0 + x) * 5.0
	if attached != null and not jumping and not dead:
		frog_x = attached["pad"]["x"] + attach_offset
		_update_frog()
		if frog_x < 4.0 or frog_x > 1276.0:
			attached = null
			_die("frog_jump_away", false)
	var target := FROG_SCREEN_Y + frog_prog * ROW_H
	world.position.y = lerpf(world.position.y, target, 1.0 - exp(-9.0 * delta))

func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventMouseMotion) and not is_game_pointer(event):
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_jump()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE or event.keycode == KEY_UP or event.keycode == KEY_W:
			_jump()
