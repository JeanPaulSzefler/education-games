class_name MiniGame
extends Control

# Wspolna baza mini-gier (dodatki i gry edukacyjne z notatek 2026-11-28).
# Scena mini-gry dziedziczy po tej klasie ("extends MiniGame"), w _ready() woła
# setup_screen(), a na koniec gry jedno z: finish_score(score, text),
# finish_stars(stars, text) albo finish_daily(coins, text). Nagrody liczy
# GameState (liczy sie tylko wynik tej gry, 3 nagradzane gry dziennie).
#
# kind  - rotacja, z ktorej uruchomiono gre ("addon" albo "edu")
# entry - wpis AddonData (progi w entry["thresholds"])
# stage - etap 0-4 w grach z gwiazdkami (entry["stars"] == true)

const VIEWPORT_WIDTH := 1280
const VIEWPORT_HEIGHT := 720
const SCREEN_SIZE := Vector2(1280, 720)
const BACK_COLOR := Color(0.3, 0.45, 0.25)
const OK_BTN_COLOR := Color(0.25, 0.6, 0.25)
const PANEL_COLOR := Color(0.95, 0.93, 0.85)
const TEXT_COLOR := Color(0.15, 0.12, 0.1)
const ROTATION_SCENE := "res://scenes/Rotation.tscn"

var kind: String = GameState.play_kind
var entry: Dictionary = GameState.rotation_entry(GameState.play_kind if GameState.play_kind != "" else AddonData.KIND_ADDON)
var stage: int = GameState.event_stage
var info_label: Label
var finished := false

# Tlo (kolor albo gotowe tlo "menu"/"garden"), napis informacyjny u gory i przycisk "Wroc".
func setup_screen(bg_color: Color = Color(0.55, 0.78, 0.95), title := "") -> void:
	var bg := ColorRect.new()
	bg.color = bg_color
	bg.size = SCREEN_SIZE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	info_label = make_label(title, 28, Vector2(20, 12), Vector2(VIEWPORT_WIDTH - 240, 50))
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(info_label)
	var back_btn := make_button(Lang.t("back"), BACK_COLOR, Vector2(VIEWPORT_WIDTH - 180, 10), Vector2(160, 56))
	back_btn.pressed.connect(go_back)
	add_child(back_btn)

# Dotyk w dowolnym miejscu ekranu (notatki 2026-12-20): gry czytajace tapniecia
# i przesuniecia w _input zamiast _unhandled_input, bo tlo i plansza (Panel,
# ColorRect) zjadaly dotyk i dzialal on tylko na pustym polu. Tapniecie w przycisk
# (Wroc, okienko konca gry) nalezy do przycisku, a nie do gry.
func is_on_button(pos: Vector2) -> bool:
	return _button_at(self, pos)

func _button_at(node: Node, pos: Vector2) -> bool:
	for child in node.get_children():
		if child is CanvasItem and not child.visible:
			continue
		if child is BaseButton and not child.disabled and child.get_global_rect().has_point(pos):
			return true
		if _button_at(child, pos):
			return true
	return false

# Zdarzenie dotyku/myszy dla gry: false, gdy trafia w przycisk albo gra sie skonczyla.
func is_game_pointer(event: InputEvent) -> bool:
	if finished:
		return false
	if event is InputEventMouseButton and event.pressed and is_on_button(event.position):
		return false
	return true

func set_info(text: String) -> void:
	if info_label != null:
		info_label.text = text

func go_back() -> void:
	get_tree().change_scene_to_file(ROTATION_SCENE)

func make_label(text: String, font_size: int, pos: Vector2, label_size: Vector2 = Vector2.ZERO) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	if label_size != Vector2.ZERO:
		label.size = label_size
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", TEXT_COLOR)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func make_button(text: String, color: Color, pos: Vector2, btn_size: Vector2, font_size := 24) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.position = pos
	btn.size = btn_size
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", font_size)
	UiIcons.style_button(btn, color, 14)
	return btn

# Kolorowy prostokat z zaokraglonymi rogami (zastepcze grafiki rysowane w kodzie).
func make_box(color: Color, pos: Vector2, box_size: Vector2, radius := 10) -> Panel:
	var box := Panel.new()
	box.position = pos
	box.size = box_size
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_stylebox_override("panel", UiIcons.round_style(color, radius))
	return box

# Obrazek z pliku, jesli istnieje (grafiki od Codexa), inaczej null - wtedy gra
# rysuje zastepstwo sama.
static func texture_or_null(path: String, icon_size: Vector2) -> TextureRect:
	if not ResourceLoader.exists(path):
		return null
	var icon := TextureRect.new()
	icon.texture = load(path)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size = icon_size
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon

# --- Koniec gry ---

# Gra z progami wyniku (entry["thresholds"]).
func finish_score(score: int, result_text: String) -> void:
	if finished:
		return
	finished = true
	var reward := GameState.claim_score_reward(kind, AddonData.thresholds_of(entry), score)
	GameState.record_bingo("addon_game")
	_show_result(result_text, reward, true)

# Gra z etapami i gwiazdkami (1-3; 0 = przegrana bez nagrody).
func finish_stars(stars: int, result_text: String) -> void:
	if finished:
		return
	finished = true
	var reward := {"saplings": 0, "coins": 0}
	if stars > 0:
		reward = GameState.complete_rotation_stage(kind, stage, stars)
	_show_result(result_text, reward, true)

# Gra raz dziennie: roslimonety za dobre odpowiedzi.
func finish_daily(coins: int, result_text: String) -> void:
	if finished:
		return
	finished = true
	GameState.finish_daily_game(kind, coins)
	_show_result(result_text, {"coins": coins}, false)

func _show_result(result_text: String, reward: Dictionary, can_replay: bool) -> void:
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.45)
	shade.size = SCREEN_SIZE
	add_child(shade)
	var panel := Panel.new()
	panel.size = Vector2(640, 320)
	panel.position = (SCREEN_SIZE - panel.size) / 2.0
	var sb := UiIcons.round_style(PANEL_COLOR, 18)
	sb.set_border_width_all(5)
	sb.border_color = Color(0.25, 0.2, 0.15)
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)
	var lines := [result_text]
	if int(reward.get("saplings", 0)) > 0:
		lines.append(Lang.f("saplings_won", [int(reward["saplings"])]))
	if int(reward.get("coins", 0)) > 0:
		lines.append(Lang.f("coins_won", [int(reward["coins"])]))
	var text := make_label("\n".join(lines), 26, Vector2(20, 30))
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiIcons.wrap_label(text, Vector2(600, 160))
	panel.add_child(text)
	if can_replay:
		var again := make_button(Lang.t("play_again"), OK_BTN_COLOR, Vector2(40, 210), Vector2(260, 72))
		again.pressed.connect(func(): get_tree().reload_current_scene())
		panel.add_child(again)
	var back := make_button(Lang.t("back"), BACK_COLOR, Vector2(340 if can_replay else 190, 210), Vector2(260, 72))
	back.pressed.connect(go_back)
	panel.add_child(back)
