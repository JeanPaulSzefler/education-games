extends Control

# Ekran "Miksowanie" (6.2): siatka kart wydarzen, ktore gracz juz mial. Wybiera sie dwa;
# po pierwszej karcie te, ktore sie z nia nie lacza (MixRules), szarzeja z napisem
# "nie laczy sie", a pary juz zagrane maja znaczek (wybieralne dopiero, gdy wszystkie
# zgodne pary byly grane - wtedy wolno tez wybrac jedno wydarzenie). Wybor obowiazuje
# do konca okresu; zamkniecie ekranu bez wyboru = wybor przy nastepnym wejsciu.

const VIEWPORT_WIDTH := 1280
const VIEWPORT_HEIGHT := 720
const COLUMNS := 6
const CARD_SIZE := Vector2(190, 84)
const BACK_COLOR := Color(0.3, 0.45, 0.25)
const OK_BTN_COLOR := Color(0.25, 0.6, 0.25)
const CARD_COLOR := Color(0.35, 0.5, 0.75)
const SELECTED_COLOR := Color(0.85, 0.75, 0.2)
const BLOCKED_COLOR := Color(0.4, 0.4, 0.4)

var pool: Array = []
var selected: Array = []
var free_choice := false
var cards := {}
var confirm_btn: Button
var hint_label: Label

func _ready() -> void:
	GameState.refresh_event()
	add_child(UiIcons.screen_background("menu"))
	var back_btn := _button(Lang.t("back"), BACK_COLOR, Vector2(40, 630), Vector2(220, 70))
	back_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn"))
	add_child(back_btn)
	if not GameState.mix_needs_choice():
		# Wybor juz zrobiony (albo to nie okres miksowania): wracamy do wydarzenia.
		get_tree().change_scene_to_file("res://scenes/Events.tscn")
		return
	pool = GameState.mix_pool()
	free_choice = GameState.mix_free_choice()

	var icon: Control = UiIcons.file_icon("mixing", 56)
	if icon == null:
		icon = UiIcons.star(56)
	icon.position = Vector2(VIEWPORT_WIDTH / 2.0 - 190, 10)
	add_child(icon)
	add_child(_label(Lang.t("mix_title"), 42, Vector2(40, 8)))
	var left := GameState.event_seconds_left()
	var info := Lang.t("mix_pick_free") if free_choice else Lang.t("mix_pick_two")
	hint_label = _label(info, 22, Vector2(0, 70))
	add_child(hint_label)
	add_child(_label(Lang.f("mix_locked_info", [left / 86400, (left % 86400) / 3600]), 18, Vector2(0, 100)))

	var scroll := ScrollContainer.new()
	scroll.position = Vector2((VIEWPORT_WIDTH - (COLUMNS * CARD_SIZE.x + (COLUMNS - 1) * 10)) / 2.0, 136)
	scroll.size = Vector2(COLUMNS * CARD_SIZE.x + (COLUMNS - 1) * 10 + 12, 470)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)
	for id in pool:
		var card := Button.new()
		card.custom_minimum_size = CARD_SIZE
		card.focus_mode = Control.FOCUS_NONE
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_theme_font_size_override("font_size", 17)
		var card_id: String = id
		card.pressed.connect(func(): _on_card_pressed(card_id))
		grid.add_child(card)
		cards[id] = card

	confirm_btn = _button(Lang.t("mix_confirm"), OK_BTN_COLOR, Vector2(VIEWPORT_WIDTH - 340, 630), Vector2(300, 70))
	confirm_btn.pressed.connect(_on_confirm)
	add_child(confirm_btn)
	_refresh()

func _label(text: String, font_size: int, pos: Vector2) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.size = Vector2(VIEWPORT_WIDTH, font_size + 16)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _button(text: String, color: Color, pos: Vector2, btn_size: Vector2) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.position = pos
	btn.size = btn_size
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 24)
	UiIcons.style_button(btn, color, 16)
	return btn

# Czy karta id moze byc teraz dobrana (po wybranej pierwszej karcie).
func _blocked_reason(id: String) -> String:
	if selected.is_empty() or selected.has(id):
		return ""
	if selected.size() >= 2:
		return "full"
	var first: String = selected[0]
	if not MixRules.compatible(first, id):
		return "incompatible"
	if not GameState.mix_pair_allowed(first, id):
		return "played"
	return ""

func _on_card_pressed(id: String) -> void:
	if selected.has(id):
		selected.erase(id)
	elif _blocked_reason(id) == "":
		selected.append(id)
	_refresh()

func _refresh() -> void:
	for id in cards.keys():
		var card: Button = cards[id]
		var reason := _blocked_reason(id)
		var title := Lang.t("event_" + id)
		var color := CARD_COLOR
		if selected.has(id):
			color = SELECTED_COLOR
		elif reason == "incompatible":
			color = BLOCKED_COLOR
			title += "\n" + Lang.t("mix_incompatible")
		elif reason == "played":
			color = BLOCKED_COLOR
			title += "\n✓"
		elif reason == "full":
			color = BLOCKED_COLOR
		elif not selected.is_empty() and GameState.is_mix_pair_played(selected[0], id):
			title += " ✓"
		card.text = title
		UiIcons.style_button(card, color, 12)
		card.disabled = reason != ""
	var can_confirm: bool = selected.size() == 2 or (selected.size() == 1 and free_choice)
	confirm_btn.disabled = not can_confirm

func _on_confirm() -> void:
	if GameState.choose_mix(selected.duplicate()):
		get_tree().change_scene_to_file("res://scenes/Events.tscn")
