extends MiniGame

# Taczka w biegu (dodatek): taczka jedzie sama. Dotkniecie ekranu (albo spacja /
# strzalka w gore) = skok nad kamieniem i kaluza, przesuniecie palcem w dol (albo
# strzalka w dol) = schylenie pod galezia. Warzywa daja punkty, dystans tez, a
# gra z czasem przyspiesza. Koniec po 3 trafieniach (serca).
# Wynik = 2 pkt za warzywo + 1 pkt za kazde 12 m. Progi 20/50/90 pasuja.
#
# Opcjonalne grafiki (jesli sa, zastepuja rysunek z kodu):
#   res://assets/sprites/minigames/wheelbarrow/wheelbarrow.png (110x90)
#   res://assets/sprites/minigames/wheelbarrow/stone.png, puddle.png, branch.png
#   res://assets/sprites/minigames/wheelbarrow/veg_0.png, veg_1.png, veg_2.png

const ART_DIR := "res://assets/sprites/minigames/wheelbarrow/"
const GROUND_Y := 560.0
const WB_X := 220.0
const WB_SIZE := Vector2(110, 90)
const DUCK_H := 45.0
const JUMP_V := 900.0
const GRAVITY := 2600.0
const HEARTS := 3
const START_SPEED := 380.0
const MAX_SPEED := 780.0
const PX_PER_M := 50.0
const VEG_COLORS := [Color(0.95, 0.55, 0.15), Color(0.9, 0.2, 0.2), Color(0.4, 0.75, 0.3)]

var wb: Control
var items: Array = []     # {node, kind, rect_size}
var ground_marks: Array = []
var clouds: Array = []
var hearts := HEARTS
var veg := 0
var dist := 0.0
var elapsed := 0.0
var speed := START_SPEED
var jump_h := 0.0
var vy := 0.0
var duck_timer := 0.0
var invuln := 0.0
var spawn_acc := 650.0
var running := true
var pressing := false
var swiped := false
var press_pos := Vector2.ZERO
var hint: Label

func _ready() -> void:
	setup_screen(Color(0.6, 0.82, 0.95))
	for i in 4:
		var cloud := make_box(Color(1, 1, 1, 0.8), Vector2(i * 360 + 100, 90 + (i % 2) * 70), Vector2(150, 44), 22)
		add_child(cloud)
		clouds.append(cloud)
	var hill := make_box(Color(0.45, 0.72, 0.4), Vector2(-100, 430), Vector2(1500, 300), 150)
	add_child(hill)
	var ground := ColorRect.new()
	ground.color = Color(0.55, 0.4, 0.25)
	ground.position = Vector2(0, GROUND_Y)
	ground.size = Vector2(VIEWPORT_WIDTH, VIEWPORT_HEIGHT - GROUND_Y)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)
	for i in 9:
		var mark := make_box(Color(0.42, 0.3, 0.18), Vector2(i * 160, GROUND_Y + 40 + (i % 3) * 30), Vector2(70, 10), 5)
		add_child(mark)
		ground_marks.append(mark)
	wb = _make_wheelbarrow()
	add_child(wb)
	hint = make_label(Lang.t("wheelbarrow_hint"), 30, Vector2(140, 150), Vector2(1000, 90))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiIcons.wrap_label(hint, Vector2(1000, 90))
	add_child(hint)
	# podpowiedz znika po kilku sekundach
	get_tree().create_timer(5.0).timeout.connect(func(): hint.visible = false)
	_update_wb()
	_update_info()

func _make_wheelbarrow() -> Control:
	var art := MiniGame.texture_or_null(ART_DIR + "wheelbarrow.png", WB_SIZE)
	var root: Control
	if art != null:
		root = art
	else:
		root = Control.new()
		root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.size = WB_SIZE
		root.add_child(make_box(Color(0.5, 0.33, 0.18), Vector2(50, 38), Vector2(60, 8), 4))
		root.add_child(make_box(Color(0.3, 0.6, 0.3), Vector2(0, 8), Vector2(85, 42), 10))
		root.add_child(make_box(Color(0.95, 0.55, 0.15), Vector2(14, 0), Vector2(18, 18), 9))
		root.add_child(make_box(Color(0.9, 0.2, 0.2), Vector2(38, 0), Vector2(20, 20), 10))
		root.add_child(make_box(Color(0.2, 0.2, 0.22), Vector2(62, 46), Vector2(44, 44), 22))
		root.add_child(make_box(Color(0.7, 0.7, 0.72), Vector2(76, 60), Vector2(16, 16), 8))
	root.pivot_offset = Vector2(WB_SIZE.x / 2.0, WB_SIZE.y)
	return root

func _ducking() -> bool:
	return jump_h <= 0.0 and (duck_timer > 0.0 or Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S))

func _update_wb() -> void:
	var duck := _ducking()
	wb.scale = Vector2(1.0, DUCK_H / WB_SIZE.y) if duck else Vector2.ONE
	wb.position = Vector2(WB_X, GROUND_Y - WB_SIZE.y - jump_h)
	wb.modulate.a = 0.4 if (invuln > 0.0 and int(invuln * 10.0) % 2 == 0) else 1.0

func _wb_rect() -> Rect2:
	var h := DUCK_H if _ducking() else WB_SIZE.y
	var bottom := GROUND_Y - jump_h
	return Rect2(WB_X + 14.0, bottom - h + 6.0, WB_SIZE.x - 28.0, h - 6.0)

# --- Sterowanie ---

func _jump() -> void:
	if jump_h <= 0.0 and running:
		vy = JUMP_V

func _duck() -> void:
	duck_timer = 0.7
	if jump_h > 0.0:
		vy = minf(vy, -JUMP_V)   # w powietrzu: szybkie opadanie

func _input(event: InputEvent) -> void:
	if finished or not running:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if event.position.y < 70:
				return
			pressing = true
			swiped = false
			press_pos = event.position
		elif pressing:
			pressing = false
			if not swiped and event.position.distance_to(press_pos) < 45.0:
				_jump()
	elif event is InputEventMouseMotion and pressing and not swiped:
		if event.position.y - press_pos.y > 50.0:
			swiped = true
			_duck()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE or event.keycode == KEY_UP or event.keycode == KEY_W:
			_jump()
		elif event.keycode == KEY_DOWN or event.keycode == KEY_S:
			_duck()

# --- Petla gry ---

func _process(delta: float) -> void:
	if not running:
		return
	elapsed += delta
	speed = minf(START_SPEED + elapsed * 7.0, MAX_SPEED)
	dist += speed * delta
	duck_timer = maxf(duck_timer - delta, 0.0)
	invuln = maxf(invuln - delta, 0.0)
	if jump_h > 0.0 or vy > 0.0:
		jump_h += vy * delta
		vy -= GRAVITY * delta
		if jump_h <= 0.0:
			jump_h = 0.0
			vy = 0.0
	_update_wb()
	_scroll_background(delta)
	spawn_acc -= speed * delta
	if spawn_acc <= 0.0:
		_spawn_pattern()
		spawn_acc = randf_range(480.0, 700.0) + (speed - START_SPEED) * 0.6
	_move_items(delta)
	_update_info()

func _scroll_background(delta: float) -> void:
	for mark in ground_marks:
		mark.position.x -= speed * delta
		if mark.position.x < -100.0:
			mark.position.x += 1440.0
	for cloud in clouds:
		cloud.position.x -= speed * 0.15 * delta
		if cloud.position.x < -200.0:
			cloud.position.x += 1500.0

func _move_items(delta: float) -> void:
	var body := _wb_rect()
	for item in items.duplicate():
		var node: Control = item["node"]
		node.position.x -= speed * delta
		if node.position.x < -250.0:
			node.queue_free()
			items.erase(item)
			continue
		var rect := Rect2(node.position, node.size)
		if item["kind"] == "veg":
			if rect.intersects(Rect2(body.position - Vector2(6, 6), body.size + Vector2(12, 12))):
				veg += 1
				node.queue_free()
				items.erase(item)
		elif invuln <= 0.0 and rect.grow(-5.0).intersects(body):
			_hit(item)
			if not running:
				return

func _hit(item: Dictionary) -> void:
	hearts -= 1
	invuln = 1.3
	item["node"].queue_free()
	items.erase(item)
	if hearts <= 0:
		_finish()

func _update_info() -> void:
	set_info(Lang.f("wheelbarrow_info", [_score(), "♥".repeat(maxi(hearts, 0)), int(dist / PX_PER_M)]))

func _score() -> int:
	return veg * 2 + int(dist / PX_PER_M / 12.0)

func _finish() -> void:
	running = false
	finish_score(_score(), Lang.f("wheelbarrow_result", [_score(), int(dist / PX_PER_M)]))

# --- Przeszkody i warzywa ---

func _spawn_pattern() -> void:
	var roll := randf()
	var kind := "stone" if roll < 0.4 else ("puddle" if roll < 0.65 else "branch")
	var x := VIEWPORT_WIDTH + 60.0
	var node := _make_obstacle(kind)
	node.position.x = x
	add_child(node)
	items.append({"node": node, "kind": kind})
	var cx := x + node.size.x / 2.0
	if kind == "branch":
		for i in 3:
			_spawn_veg(cx - 50.0 + i * 50.0, GROUND_Y - 60.0)
	else:
		var heights := [100.0, 150.0, 100.0]
		for i in 3:
			_spawn_veg(cx - 70.0 + i * 70.0, GROUND_Y - heights[i])
	if randf() < 0.4:
		for i in 3:
			_spawn_veg(x + 330.0 + i * 55.0, GROUND_Y - 50.0)

func _spawn_veg(cx: float, cy: float) -> void:
	var idx := randi() % 3
	var vsize := Vector2(38, 38)
	var node: Control = MiniGame.texture_or_null(ART_DIR + "veg_%d.png" % idx, vsize)
	if node == null:
		node = make_box(VEG_COLORS[idx], Vector2.ZERO, vsize, 19)
		node.add_child(make_box(Color(0.25, 0.6, 0.25), Vector2(14, -5), Vector2(10, 8), 4))
	node.position = Vector2(cx - vsize.x / 2.0, cy - vsize.y / 2.0)
	add_child(node)
	items.append({"node": node, "kind": "veg"})

func _make_obstacle(kind: String) -> Control:
	var osize := Vector2(56, 46)
	if kind == "puddle":
		osize = Vector2(110, 16)
	elif kind == "branch":
		osize = Vector2(130, 70)
	var node: Control = MiniGame.texture_or_null(ART_DIR + kind + ".png", osize)
	if node == null:
		node = Control.new()
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		node.size = osize
		match kind:
			"stone":
				node.add_child(make_box(Color(0.5, 0.5, 0.55), Vector2.ZERO, osize, 18))
				node.add_child(make_box(Color(0.68, 0.68, 0.72), Vector2(10, 8), Vector2(20, 12), 6))
			"puddle":
				node.add_child(make_box(Color(0.3, 0.6, 0.9), Vector2.ZERO, osize, 8))
				node.add_child(make_box(Color(0.6, 0.82, 1.0), Vector2(18, 3), Vector2(36, 5), 3))
			_:
				node.add_child(make_box(Color(0.45, 0.3, 0.15), Vector2(60, -430), Vector2(10, 430), 3))
				node.add_child(make_box(Color(0.5, 0.33, 0.15), Vector2(0, 10), Vector2(130, 44), 20))
				node.add_child(make_box(Color(0.3, 0.65, 0.3), Vector2(10, 0), Vector2(34, 30), 15))
				node.add_child(make_box(Color(0.3, 0.65, 0.3), Vector2(85, 2), Vector2(34, 30), 15))
	node.size = osize
	node.position.y = GROUND_Y - osize.y
	if kind == "branch":
		node.position.y = GROUND_Y - 130.0
	return node
