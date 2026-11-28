extends Control

# Ekran wyzwania sezonowego (plan 5.1): nazwa i opis miesiaca, roslinka miesiaca,
# dni do konca miesiaca i 5 etapow walki. Etapy otwieraja sie po kolei; przed etapem
# mozna kupic pomoc za roslimonety. Za etapy 1-4 czasem mala nagroda, za etap 5
# roslinka miesiaca do konca miesiaca (GameState.complete_seasonal_stage).

const VIEWPORT_WIDTH := 1280
const VIEWPORT_HEIGHT := 720
const CARD_SIZE := Vector2(170, 200)
const CARD_GAP := 22.0
const CARD_Y := 372.0
const DONE_COLOR := Color(0.25, 0.7, 0.3)
const OPEN_COLOR := Color(0.85, 0.75, 0.2)
const LOCKED_COLOR := Color(0.4, 0.4, 0.4)
const BACK_COLOR := Color(0.3, 0.45, 0.25)
const OK_BTN_COLOR := Color(0.25, 0.6, 0.25)
const HELP_BTN_COLOR := Color(0.3, 0.5, 0.75)
const POPUP_BG_COLOR := Color(0.95, 0.93, 0.85)
const POPUP_TEXT_COLOR := Color(0.15, 0.12, 0.1)

var popup: Control
var month := 1

func _ready() -> void:
	GameState.clear_event_game()
	GameState.refresh_seasonal()
	month = SeasonalData.month_of(GameState.seasonal_month)

	add_child(UiIcons.screen_background("menu"))

	var back_btn := _button(Lang.t("back"), BACK_COLOR, Vector2(40, 620), Vector2(220, 70))
	back_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn"))
	add_child(back_btn)

	var coin_icon := UiIcons.plant_coin(40)
	coin_icon.position = Vector2(1080, 640)
	add_child(coin_icon)
	var coin_label := _label(str(GameState.plant_coins), 30, Vector2(1126, 636))
	coin_label.size.x = 130
	coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(coin_label)

	var title := _label(Lang.t("seasonal_challenge") + ": " + SeasonalData.month_name(month), 40, Vector2(0, 24))
	add_child(title)
	var icon := UiIcons.seasonal_icon("month_%d" % month, 64)
	icon.position = Vector2(60, 20)
	add_child(icon)
	var description := _label(SeasonalData.month_desc(month), 21, Vector2(120, 86))
	UiIcons.wrap_label(description, Vector2(VIEWPORT_WIDTH - 240, 70))
	add_child(description)
	add_child(_label(Lang.f("seasonal_days_left", [SeasonalData.days_left()]), 22, Vector2(0, 168)))
	_build_plant_preview()
	_build_stages()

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

# Roslinka miesiaca: rysunek, nazwa i opis oraz czy juz jest odblokowana.
func _build_plant_preview() -> void:
	var plant := SeasonalData.plant_of(month)
	if plant < 0:
		return
	var panel := Panel.new()
	panel.position = Vector2(240, 204)
	panel.size = Vector2(800, 150)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", UiIcons.round_style(Color(0.1, 0.2, 0.1, 0.55), 18))
	add_child(panel)
	var plant_icon := UiIcons.plant_icon(plant, 110)
	plant_icon.position = Vector2(20, 20)
	panel.add_child(plant_icon)
	var have := GameState.is_plant_available(plant)
	var caption := _label(Lang.t("seasonal_plant_caption") + ": " + PlantData.name_of(plant), 26, Vector2(150, 12))
	caption.size.x = 630
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	panel.add_child(caption)
	var info := _label(PlantData.description_of(plant), 18, Vector2(150, 54))
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	UiIcons.wrap_label(info, Vector2(630, 50))
	panel.add_child(info)
	var status := _label(Lang.t("seasonal_plant_have") if have else Lang.f("seasonal_plant_reward", [PlantData.name_of(plant)]), 18, Vector2(150, 108))
	status.size.x = 630
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	status.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6) if have else Color(1.0, 0.9, 0.5))
	panel.add_child(status)

func _build_stages() -> void:
	var count: int = SeasonalData.STAGE_COUNT
	var start_x := (VIEWPORT_WIDTH - (count * CARD_SIZE.x + (count - 1) * CARD_GAP)) / 2.0
	for i in range(count):
		var done: bool = GameState.seasonal_stages.has(i)
		var open := GameState.is_seasonal_stage_open(i)
		var card := Button.new()
		card.position = Vector2(start_x + i * (CARD_SIZE.x + CARD_GAP), CARD_Y)
		card.size = CARD_SIZE
		card.focus_mode = Control.FOCUS_NONE
		card.disabled = not open
		var color := LOCKED_COLOR
		if done:
			color = DONE_COLOR
		elif open:
			color = OPEN_COLOR
		UiIcons.style_button(card, color, 18)
		add_child(card)

		var number := _label(str(i + 1), 56, Vector2(0, 14))
		number.size.x = CARD_SIZE.x
		card.add_child(number)
		_add_card_reward(card, i, done)
		var stage := i
		card.pressed.connect(func(): _on_stage_pressed(stage))

# Etapy 1-4: znak zapytania i szansa na mala nagrode; etap 5: roslinka miesiaca.
func _add_card_reward(card: Button, stage: int, done: bool) -> void:
	if stage == SeasonalData.STAGE_COUNT - 1:
		var plant := SeasonalData.plant_of(month)
		if plant >= 0:
			var icon := UiIcons.plant_icon(plant, 70)
			icon.position = Vector2((CARD_SIZE.x - 70) / 2.0, 100)
			card.add_child(icon)
		return
	if done:
		return
	var chance := _label("50%", 24, Vector2(0, 100))
	chance.size.x = CARD_SIZE.x
	card.add_child(chance)
	var small := UiIcons.sapling(34)
	small.position = Vector2(CARD_SIZE.x / 2.0 - 72, 138)
	card.add_child(small)
	var move := UiIcons.match_move(34)
	move.position = Vector2(CARD_SIZE.x / 2.0 - 17, 138)
	card.add_child(move)
	var coin := UiIcons.plant_coin(34)
	coin.position = Vector2(CARD_SIZE.x / 2.0 + 38, 138)
	card.add_child(coin)

# Przed etapem gracz wybiera, czy kupic pomoc miesiaca.
func _on_stage_pressed(stage: int) -> void:
	var rules := SeasonalData.rules(month)
	var help: Dictionary = rules["help"]
	popup = Control.new()
	popup.size = Vector2(VIEWPORT_WIDTH, VIEWPORT_HEIGHT)
	add_child(popup)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.size = popup.size
	popup.add_child(shade)

	var panel := Panel.new()
	panel.size = Vector2(700, 300)
	panel.position = (popup.size - panel.size) / 2.0
	var sb := UiIcons.round_style(POPUP_BG_COLOR, 18)
	sb.set_border_width_all(5)
	sb.border_color = Color(0.25, 0.2, 0.15)
	panel.add_theme_stylebox_override("panel", sb)
	popup.add_child(panel)

	var question := _label(Lang.f("help_for_stage", [SeasonalData.month_help(month)]), 26, Vector2(20, 40))
	UiIcons.wrap_label(question, Vector2(panel.size.x - 40, 90))
	question.add_theme_color_override("font_color", POPUP_TEXT_COLOR)
	panel.add_child(question)

	var play_btn := _button(Lang.t("play_without_help"), OK_BTN_COLOR, Vector2(30, 170), Vector2(300, 80))
	play_btn.pressed.connect(func(): _start_stage(stage, false))
	panel.add_child(play_btn)

	var help_btn := _button("", HELP_BTN_COLOR, Vector2(370, 170), Vector2(300, 80))
	help_btn.disabled = GameState.plant_coins < help["cost"]
	UiIcons.price_button(help_btn, Lang.t("buy_and_play"), help["cost"], UiIcons.CURRENCY_COINS, 20)
	help_btn.pressed.connect(func(): _start_stage(stage, true))
	panel.add_child(help_btn)

	var close_btn := _button("X", BACK_COLOR, Vector2(panel.size.x - 60, 8), Vector2(52, 44))
	close_btn.pressed.connect(func(): popup.queue_free())
	panel.add_child(close_btn)

func _start_stage(stage: int, with_help: bool) -> void:
	# Miesiac moze sie skonczyc przy otwartym ekranie: pokaz aktualny.
	if not GameState.start_seasonal_game(stage, with_help):
		get_tree().reload_current_scene()
		return
	get_tree().change_scene_to_file("res://scenes/PlantSelect.tscn")
