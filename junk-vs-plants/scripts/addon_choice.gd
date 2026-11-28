extends Control

# Ekran wyboru dodatku (6.4): po pierwszym przejsciu wszystkich dodatkow co drugi okres
# gracz wybiera dodatek sam (wybor obowiazuje do konca jego 7 dni); do tego czasu gra
# sie wylosowany. Karty wszystkich dodatkow; zaznacza sie jedna i zatwierdza.

const VIEWPORT_WIDTH := 1280
const VIEWPORT_HEIGHT := 720
const COLUMNS := 5
const CARD_SIZE := Vector2(230, 84)
const BACK_COLOR := Color(0.3, 0.45, 0.25)
const OK_BTN_COLOR := Color(0.25, 0.6, 0.25)
const CARD_COLOR := Color(0.55, 0.45, 0.75)
const SELECTED_COLOR := Color(0.85, 0.75, 0.2)

var selected := ""
var cards := {}
var confirm_btn: Button
var description_label: Label

func _ready() -> void:
	GameState.refresh_rotation(AddonData.KIND_ADDON)
	add_child(UiIcons.screen_background("menu"))
	var back_btn := _button(Lang.t("back"), BACK_COLOR, Vector2(40, 630), Vector2(220, 70))
	back_btn.pressed.connect(func():
		GameState.rotation_view = AddonData.KIND_ADDON
		get_tree().change_scene_to_file("res://scenes/Rotation.tscn"))
	add_child(back_btn)
	if not GameState.addon_choice_pending():
		GameState.rotation_view = AddonData.KIND_ADDON
		get_tree().change_scene_to_file("res://scenes/Rotation.tscn")
		return

	add_child(_label(Lang.t("addon_choose_title"), 42, Vector2(0, 8)))
	var left := GameState.rotation_seconds_left(AddonData.KIND_ADDON)
	add_child(_label(Lang.f("addon_choose_info", [left / 86400, (left % 86400) / 3600]), 20, Vector2(0, 66)))

	var width := COLUMNS * CARD_SIZE.x + (COLUMNS - 1) * 10
	var scroll := ScrollContainer.new()
	scroll.position = Vector2((VIEWPORT_WIDTH - width) / 2.0, 108)
	scroll.size = Vector2(width + 12, 430)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)
	for entry in AddonData.ADDONS:
		var card := Button.new()
		card.custom_minimum_size = CARD_SIZE
		card.focus_mode = Control.FOCUS_NONE
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.text = AddonData.title(entry)
		card.add_theme_font_size_override("font_size", 19)
		var entry_id: String = entry["id"]
		card.pressed.connect(func():
			selected = entry_id
			_refresh())
		grid.add_child(card)
		cards[entry_id] = card

	description_label = _label("", 18, Vector2(300, 548))
	description_label.size = Vector2(VIEWPORT_WIDTH - 600, 70)
	UiIcons.wrap_label(description_label, description_label.size)
	add_child(description_label)
	confirm_btn = _button(Lang.t("addon_choose_confirm"), OK_BTN_COLOR, Vector2(VIEWPORT_WIDTH - 340, 630), Vector2(300, 70))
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

func _refresh() -> void:
	for id in cards.keys():
		UiIcons.style_button(cards[id], SELECTED_COLOR if id == selected else CARD_COLOR, 12)
	confirm_btn.disabled = selected == ""
	description_label.text = ""
	for entry in AddonData.ADDONS:
		if entry["id"] == selected:
			description_label.text = AddonData.description(entry)

func _on_confirm() -> void:
	if GameState.choose_addon(selected):
		GameState.rotation_view = AddonData.KIND_ADDON
		get_tree().change_scene_to_file("res://scenes/Rotation.tscn")
