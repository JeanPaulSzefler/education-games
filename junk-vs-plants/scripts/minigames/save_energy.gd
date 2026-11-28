extends MiniGame

# Oszczedzaj wode i prad (gra edukacyjna): 60 s, dwa obrazki obok siebie (prosty
# rysunek w kodzie + podpis), dziecko dotyka ten, ktory oszczedza wode albo prad.
# Strona jest losowa, a czas na jedna pare maleje z wynikiem. Po pomylce krotko
# pokazujemy dlaczego (zegar stoi). Wynik = dobre wybory (progi z AddonData).
# Opcjonalne grafiki: res://assets/sprites/minigames/save_energy/<id>_a.png (oszczedza)
# i <id>_b.png (marnuje), kazda ok. 300x200.

const GAME_TIME := 60.0
const START_PAIR_TIME := 8.0
const MIN_PAIR_TIME := 3.0
const ART_DIR := "res://assets/sprites/minigames/save_energy/"
const PANEL_SIZE := Vector2(520, 340)
const PANEL_Y := 190.0

# id -> kategoria rysunku: "water" (kropla) albo "power" (zarowka)
const PAIRS := {
	"shower": "water", "teeth": "water", "light": "power", "washer": "water", "lid": "power",
	"led": "power", "charger": "power", "evening": "water", "barrel": "water", "leak": "water",
	"tv": "power", "fridge": "power", "dishwasher": "water", "window": "power", "daylight": "power",
	"bucket": "water", "veg": "water", "pc": "power", "wash30": "power", "kettle": "power",
}

# Prosty rysunek zastepczy: kropla albo zarowka (taki sam po obu stronach, wiec nie zdradza odpowiedzi).
class IconDraw extends Control:
	var category := "water"

	func _draw() -> void:
		var c := size / 2.0
		if category == "water":
			draw_circle(c + Vector2(0, 18), 42, Color(0.25, 0.6, 0.95))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-38, 0), c + Vector2(38, 0), c + Vector2(0, -62)]), Color(0.25, 0.6, 0.95))
			draw_circle(c + Vector2(-14, 18), 10, Color(1, 1, 1, 0.55))
		else:
			draw_circle(c + Vector2(0, -8), 44, Color(1.0, 0.88, 0.3))
			draw_rect(Rect2(c + Vector2(-20, 34), Vector2(40, 12)), Color(0.55, 0.55, 0.6))
			draw_rect(Rect2(c + Vector2(-14, 48), Vector2(28, 10)), Color(0.4, 0.4, 0.45))
			draw_circle(c + Vector2(-14, -20), 10, Color(1, 1, 1, 0.55))

var time_left := GAME_TIME
var pair_left := START_PAIR_TIME
var score := 0
var running := true
var paused := false
var deck: Array = []
var current := ""
var save_on_left := true
var buttons: Array = []
var captions: Array = []
var icon_slots: Array = []
var feedback_label: Label
var pair_bar: ColorRect

func _ready() -> void:
	setup_screen(Color(0.78, 0.9, 0.95))
	var hint := make_label(Lang.t("save_energy_hint"), 28, Vector2(40, 72), Vector2(1200, 44))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)
	pair_bar = ColorRect.new()
	pair_bar.color = Color(0.3, 0.7, 0.3)
	pair_bar.position = Vector2(80, 130)
	pair_bar.size = Vector2(1120, 20)
	pair_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pair_bar)
	for i in range(2):
		var btn := make_button("", Color(0.97, 0.95, 0.85), Vector2(80 + i * 600, PANEL_Y), PANEL_SIZE)
		btn.pressed.connect(_on_tap.bind(i))
		add_child(btn)
		buttons.append(btn)
		var slot := Control.new()
		slot.position = Vector2(110, 10)
		slot.size = Vector2(300, 190)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(slot)
		icon_slots.append(slot)
		var caption := make_label("", 28, Vector2(10, 205))
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		UiIcons.wrap_label(caption, Vector2(PANEL_SIZE.x - 20, 125))
		btn.add_child(caption)
		captions.append(caption)
	feedback_label = make_label("", 28, Vector2(40, 560), Vector2(1200, 120))
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiIcons.wrap_label(feedback_label, Vector2(1200, 120))
	add_child(feedback_label)
	_next_pair()
	_update_info()

func _pair_time() -> float:
	return maxf(MIN_PAIR_TIME, START_PAIR_TIME - score * 0.18)

func _next_pair() -> void:
	if deck.is_empty():
		deck = PAIRS.keys()
		deck.shuffle()
		# Ta sama para nie moze isc dwa razy pod rzad.
		if deck.back() == current:
			deck.reverse()
	current = deck.pop_back()
	save_on_left = randf() < 0.5
	pair_left = _pair_time()
	paused = false
	for i in range(2):
		var saves := (i == 0) == save_on_left
		var suffix := "_a" if saves else "_b"
		captions[i].text = Lang.t("save_energy_" + current + suffix)
		buttons[i].disabled = false
		for child in icon_slots[i].get_children():
			child.queue_free()
		var art := MiniGame.texture_or_null(ART_DIR + current + suffix + ".png", Vector2(300, 190))
		if art != null:
			icon_slots[i].add_child(art)
		else:
			var draw := IconDraw.new()
			draw.category = PAIRS[current]
			draw.size = Vector2(300, 190)
			draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon_slots[i].add_child(draw)

func _process(delta: float) -> void:
	if not running or paused:
		return
	time_left -= delta
	pair_left -= delta
	pair_bar.size.x = 1120.0 * clampf(pair_left / _pair_time(), 0.0, 1.0)
	_update_info()
	if time_left <= 0.0:
		time_left = 0.0
		_update_info()
		running = false
		finish_score(score, Lang.f("save_energy_result", [score]))
		return
	if pair_left <= 0.0:
		_show_feedback(Lang.t("save_energy_late"), false)
		_next_pair()

func _update_info() -> void:
	set_info(Lang.f("save_energy_info", [score, ceili(time_left)]))

func _show_feedback(text: String, good: bool) -> void:
	feedback_label.text = text
	feedback_label.add_theme_color_override("font_color", Color(0.1, 0.45, 0.1) if good else Color(0.65, 0.15, 0.1))

func _on_tap(index: int) -> void:
	if not running or paused:
		return
	var saves := (index == 0) == save_on_left
	if saves:
		score += 1
		_show_feedback(Lang.t("save_energy_right"), true)
		_next_pair()
		return
	# Pomylka: pokaz dlaczego, zegar stoi.
	paused = true
	for b in buttons:
		b.disabled = true
	_show_feedback(Lang.f("save_energy_wrong", [Lang.t("save_energy_" + current + "_why")]), false)
	await get_tree().create_timer(2.2).timeout
	if not is_inside_tree() or not running:
		return
	_next_pair()
