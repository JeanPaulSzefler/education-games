extends MiniGame

# Jak dlugo sie rozklada? (gra edukacyjna, raz dziennie): 5 rund, w kazdej 4-5 kart ze
# smieciami. Dziecko przeciaga karty od tego, co rozklada sie najszybciej, do tego, co
# najwolniej, naciska "Sprawdz" i widzi przyblizone czasy. 15 roslimonet za runde.
# Zestawy sa dobrane tak, by zadne dwie rzeczy w rundzie nie mialy podobnego czasu.
# Opcjonalne grafiki: res://assets/sprites/minigames/decompose/<id>.png (70x70),
# a dla smieci z quizu takze ui/trash_<id>.png.

const ROUNDS := 5
const COINS_PER_ROUND := 15
const CARD_SIZE := Vector2(220, 220)
const CARD_GAP := 20.0
const CARD_Y := 250.0
const ART_DIR := "res://assets/sprites/minigames/decompose/"

# id: [klucz czasu, wartosc do porownania (dni), klucz nazwy]
const ITEMS := {
	"banana_peel": ["m1", 30, "trash_banana_peel"],
	"newspaper": ["w6", 45, "trash_newspaper"],
	"apple_core": ["m2", 60, "trash_apple_core"],
	"tshirt": ["m5", 150, "decompose_tshirt"],
	"stick": ["y3", 1000, "decompose_stick"],
	"food_tin": ["y50", 18250, "trash_food_tin"],
	"plastic_bag": ["y100", 36500, "trash_plastic_bag"],
	"drink_can": ["y200", 73000, "trash_drink_can"],
	"plastic_bottle": ["y450", 164250, "trash_plastic_bottle"],
	"diaper": ["y450", 164250, "trash_diaper"],
	"glass_bottle": ["my", 400000000, "trash_glass_bottle"],
}

const SETS := [
	["banana_peel", "apple_core", "tshirt", "stick", "food_tin"],
	["banana_peel", "tshirt", "food_tin", "plastic_bottle", "glass_bottle"],
	["newspaper", "stick", "plastic_bag", "plastic_bottle", "glass_bottle"],
	["apple_core", "tshirt", "food_tin", "diaper", "glass_bottle"],
	["newspaper", "apple_core", "stick", "drink_can", "glass_bottle"],
	["banana_peel", "tshirt", "food_tin", "drink_can", "diaper"],
	["newspaper", "tshirt", "plastic_bag", "plastic_bottle"],
]

var sets_left: Array = []
var round_no := 0
var correct_rounds := 0
var order: Array = []        # id-ki w kolejnosci ulozonej przez dziecko
var cards: Dictionary = {}   # id -> Panel
var time_labels: Dictionary = {}
var held_id := ""
var held_offset := Vector2.ZERO
var checked := false
var cards_layer: Control
var check_btn: Button
var next_btn: Button
var verdict_label: Label

func _ready() -> void:
	setup_screen(Color(0.85, 0.92, 0.75))
	sets_left = SETS.duplicate()
	sets_left.shuffle()
	var hint := make_label(Lang.t("decompose_hint"), 24, Vector2(40, 74), Vector2(1200, 80))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiIcons.wrap_label(hint, Vector2(1200, 80))
	add_child(hint)
	var fast := make_label("< " + Lang.t("decompose_fast"), 26, Vector2(50, 195), Vector2(400, 40))
	add_child(fast)
	var slow := make_label(Lang.t("decompose_slow") + " >", 26, Vector2(830, 195), Vector2(400, 40))
	slow.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(slow)
	cards_layer = Control.new()
	cards_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cards_layer)
	verdict_label = make_label("", 26, Vector2(40, 490), Vector2(1200, 90))
	verdict_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiIcons.wrap_label(verdict_label, Vector2(1200, 90))
	add_child(verdict_label)
	check_btn = make_button(Lang.t("decompose_check"), OK_BTN_COLOR, Vector2(500, 600), Vector2(280, 80), 30)
	check_btn.pressed.connect(_check)
	add_child(check_btn)
	next_btn = make_button(Lang.t("decompose_next"), OK_BTN_COLOR, Vector2(500, 600), Vector2(280, 80), 30)
	next_btn.pressed.connect(_start_round)
	next_btn.visible = false
	add_child(next_btn)
	_start_round()

func _start_round() -> void:
	if round_no >= ROUNDS:
		finish_daily(correct_rounds * COINS_PER_ROUND, Lang.f("decompose_result", [correct_rounds, ROUNDS]))
		return
	round_no += 1
	checked = false
	check_btn.visible = true
	next_btn.visible = false
	verdict_label.text = ""
	set_info(Lang.f("decompose_round", [round_no, ROUNDS]))
	for c in cards_layer.get_children():
		c.queue_free()
	cards.clear()
	time_labels.clear()
	var ids: Array = sets_left.pop_back().duplicate()
	ids.shuffle()
	# Losowa kolejnosc nie moze byc od razu poprawna.
	while _is_sorted(ids):
		ids.shuffle()
	order = ids
	for id in order:
		_make_card(id)
	_layout()

func _is_sorted(ids: Array) -> bool:
	for i in range(ids.size() - 1):
		if ITEMS[ids[i]][1] > ITEMS[ids[i + 1]][1]:
			return false
	return true

func _make_card(id: String) -> void:
	var card := Panel.new()
	card.size = CARD_SIZE
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_stylebox_override("panel", UiIcons.round_style(Color(0.99, 0.97, 0.9), 14))
	var icon := MiniGame.texture_or_null(ART_DIR + id + ".png", Vector2(70, 70))
	if icon == null:
		icon = UiIcons.file_icon("trash_" + id, 70)
	var name_y := 14.0
	if icon != null:
		icon.position = Vector2((CARD_SIZE.x - 70) / 2.0, 6)
		card.add_child(icon)
		name_y = 80.0
	var name_label := make_label(Lang.t(ITEMS[id][2]), 24, Vector2(8, name_y))
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiIcons.wrap_label(name_label, Vector2(CARD_SIZE.x - 16, 80))
	card.add_child(name_label)
	var time_label := make_label("", 24, Vector2(8, 160))
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	time_label.add_theme_color_override("font_color", Color(0.1, 0.35, 0.1))
	UiIcons.wrap_label(time_label, Vector2(CARD_SIZE.x - 16, 56))
	card.add_child(time_label)
	cards_layer.add_child(card)
	cards[id] = card
	time_labels[id] = time_label

func _slot_x(index: int) -> float:
	var total := order.size() * CARD_SIZE.x + (order.size() - 1) * CARD_GAP
	return (VIEWPORT_WIDTH - total) / 2.0 + index * (CARD_SIZE.x + CARD_GAP)

func _layout() -> void:
	for i in range(order.size()):
		var id: String = order[i]
		if id == held_id:
			continue
		cards[id].position = Vector2(_slot_x(i), CARD_Y)

func _input(event: InputEvent) -> void:
	if finished or checked:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			for id in order:
				var card: Panel = cards[id]
				if Rect2(card.position, CARD_SIZE).has_point(event.position):
					held_id = id
					held_offset = event.position - card.position
					cards_layer.move_child(card, cards_layer.get_child_count() - 1)
					return
		elif held_id != "":
			_drop(event.position)
	elif event is InputEventMouseMotion and held_id != "":
		cards[held_id].position = event.position - held_offset

func _drop(pos: Vector2) -> void:
	var id := held_id
	held_id = ""
	var center_x: float = cards[id].position.x + CARD_SIZE.x / 2.0
	var target := 0
	for i in range(order.size()):
		if center_x > _slot_x(i):
			target = i
	order.erase(id)
	order.insert(clampi(target, 0, order.size()), id)
	_layout()

func _check() -> void:
	if checked:
		return
	checked = true
	held_id = ""
	check_btn.visible = false
	var ok := true
	for i in range(order.size() - 1):
		if ITEMS[order[i]][1] > ITEMS[order[i + 1]][1]:
			ok = false
	for id in order:
		time_labels[id].text = Lang.t("decompose_time_" + ITEMS[id][0])
	if ok:
		correct_rounds += 1
		verdict_label.text = Lang.f("decompose_good", [COINS_PER_ROUND])
		verdict_label.add_theme_color_override("font_color", Color(0.1, 0.45, 0.1))
	else:
		# Pokaz poprawna kolejnosc.
		order.sort_custom(func(a, b): return ITEMS[a][1] < ITEMS[b][1])
		_layout()
		verdict_label.text = Lang.t("decompose_bad")
		verdict_label.add_theme_color_override("font_color", Color(0.6, 0.15, 0.1))
	next_btn.visible = true
