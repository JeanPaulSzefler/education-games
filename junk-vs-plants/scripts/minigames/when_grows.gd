extends MiniGame

# Kiedy to rosnie? (gra edukacyjna, raz dziennie): 8 kart. Dziecko przeciaga owoc,
# warzywo albo kwiat na pore roku, w ktorej w Polsce kwitnie lub jest zbierane
# (mozna tez dotknac karty, a potem pory roku). 10 roslimonet za dobra odpowiedz.
# Po pomylce pokazujemy dobra odpowiedz. Opcjonalne grafiki:
# res://assets/sprites/minigames/when_grows/<id>.png (140x140).

const CARDS := 8
const COINS_PER_ANSWER := 10
const CARD_SIZE := Vector2(300, 190)
const CARD_HOME := Vector2(490, 110)
const ZONE_SIZE := Vector2(290, 200)
const ZONE_Y := 440.0
const ART_DIR := "res://assets/sprites/minigames/when_grows/"
const ZONE_COLORS := [Color(0.6, 0.85, 0.5), Color(1.0, 0.85, 0.35), Color(0.9, 0.6, 0.3), Color(0.7, 0.85, 0.95)]

# id -> pora roku (0 wiosna, 1 lato, 2 jesien, 3 zima)
const PLANTS := {
	"tulip": 0, "asparagus": 0, "radish": 0, "dandelion": 0, "lily_valley": 0,
	"strawberry": 1, "cherry": 1, "watermelon": 1, "sunflower": 1, "raspberry": 1,
	"pumpkin": 2, "apple": 2, "mushrooms": 2, "chestnut": 2,
	"holly": 3, "mistletoe": 3,
}

var deck: Array = []
var index := 0
var correct := 0
var current := ""
var card: Panel
var zones: Array = []
var dragging := false
var moved := false
var selected := false
var busy := false
var grab_offset := Vector2.ZERO
var feedback_label: Label

func _ready() -> void:
	setup_screen(Color(0.8, 0.92, 0.78))
	deck = PLANTS.keys()
	deck.shuffle()
	deck = deck.slice(0, CARDS)
	var hint := make_label(Lang.t("when_grows_hint"), 24, Vector2(40, 66), Vector2(1200, 40))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)
	feedback_label = make_label("", 28, Vector2(40, 372), Vector2(1200, 60))
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiIcons.wrap_label(feedback_label, Vector2(1200, 60))
	add_child(feedback_label)
	var total := 4 * ZONE_SIZE.x + 3 * 20.0
	for i in range(4):
		var pos := Vector2((VIEWPORT_WIDTH - total) / 2.0 + i * (ZONE_SIZE.x + 20.0), ZONE_Y)
		var zone := make_box(ZONE_COLORS[i], pos, ZONE_SIZE, 18)
		var name_label := make_label(Lang.t("when_grows_season_%d" % i), 36, Vector2(0, 0), ZONE_SIZE)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		zone.add_child(name_label)
		add_child(zone)
		zones.append(zone)
	_show_card()

func _show_card() -> void:
	if card != null:
		card.queue_free()
		card = null
	if index >= deck.size():
		finish_daily(correct * COINS_PER_ANSWER, Lang.f("when_grows_result", [correct, deck.size()]))
		return
	current = deck[index]
	set_info(Lang.f("when_grows_info", [index + 1, deck.size()]))
	selected = false
	busy = false
	feedback_label.text = ""
	card = Panel.new()
	card.size = CARD_SIZE
	card.position = CARD_HOME
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_stylebox_override("panel", UiIcons.round_style(Color(0.99, 0.97, 0.9), 16))
	var art := MiniGame.texture_or_null(ART_DIR + current + ".png", Vector2(110, 110))
	var name_y := 20.0
	if art != null:
		art.position = Vector2((CARD_SIZE.x - 110) / 2.0, 6)
		card.add_child(art)
		name_y = 120.0
	else:
		# Zastepczy kolorowy kolek.
		var dot := make_box(Color.from_hsv(float(abs(current.hash()) % 100) / 100.0, 0.45, 0.95), Vector2(CARD_SIZE.x / 2.0 - 30, 12), Vector2(60, 60), 30)
		card.add_child(dot)
		name_y = 80.0
	var label := make_label(Lang.t("when_grows_" + current), 28, Vector2(8, name_y))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiIcons.wrap_label(label, Vector2(CARD_SIZE.x - 16, CARD_SIZE.y - name_y - 6))
	card.add_child(label)
	add_child(card)

func _input(event: InputEvent) -> void:
	if finished or busy or card == null:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if Rect2(card.position, CARD_SIZE).has_point(event.position):
				dragging = true
				moved = false
				grab_offset = event.position - card.position
			elif selected:
				var zone_index := _zone_at(event.position)
				if zone_index >= 0:
					_answer(zone_index)
		elif dragging:
			dragging = false
			var zone_index := _zone_at(event.position)
			if moved and zone_index >= 0:
				_answer(zone_index)
			else:
				card.position = CARD_HOME
				if not moved:
					selected = not selected
					card.modulate = Color(1, 1, 0.6) if selected else Color.WHITE
	elif event is InputEventMouseMotion and dragging:
		card.position = event.position - grab_offset
		if event.relative.length() > 0.0:
			moved = true

func _zone_at(pos: Vector2) -> int:
	for i in range(zones.size()):
		var zone: Panel = zones[i]
		if Rect2(zone.position, zone.size).has_point(pos):
			return i
	return -1

func _answer(zone_index: int) -> void:
	busy = true
	dragging = false
	card.position = CARD_HOME
	card.modulate = Color.WHITE
	var right: int = PLANTS[current]
	if zone_index == right:
		correct += 1
		feedback_label.text = Lang.f("when_grows_right", [COINS_PER_ANSWER])
		feedback_label.add_theme_color_override("font_color", Color(0.1, 0.45, 0.1))
	else:
		feedback_label.text = Lang.f("when_grows_wrong", [Lang.t("when_grows_season_%d" % right)])
		feedback_label.add_theme_color_override("font_color", Color(0.65, 0.15, 0.1))
	var wait := 0.8 if zone_index == right else 2.4
	await get_tree().create_timer(wait).timeout
	if not is_inside_tree():
		return
	index += 1
	_show_card()
