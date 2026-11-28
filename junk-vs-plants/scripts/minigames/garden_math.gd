extends MiniGame

# Ogrodowe liczenie (gra edukacyjna): 60 s zadan tekstowych o kroplach wody i roslinach,
# dodawanie i odejmowanie w zakresie 100. Trudnosc rosnie z liczba dobrych odpowiedzi
# (jednocyfrowe -> dwucyfrowe z przekroczeniem progu dziesiatki). Do wyboru 4 duze
# przyciski. Pomylka = -3 s. Wynik = liczba dobrych odpowiedzi (progi z AddonData).
# Opcjonalna grafika: res://assets/sprites/minigames/garden_math/bg.png (1280x720 tlo).

const GAME_TIME := 60.0
const PENALTY := 3.0
const ADD_TEXTS := ["garden_math_add_drop", "garden_math_add_plant", "garden_math_add_row"]
const SUB_TEXTS := ["garden_math_sub_drop", "garden_math_sub_plant", "garden_math_sub_pick"]
const ANSWER_COLORS := [Color(0.25, 0.55, 0.85), Color(0.9, 0.55, 0.2), Color(0.55, 0.4, 0.8), Color(0.2, 0.65, 0.5)]

var time_left := GAME_TIME
var score := 0
var running := true
var answer := 0
var locked := false
var question_label: Label
var feedback_label: Label
var buttons: Array = []

func _ready() -> void:
	setup_screen(Color(0.7, 0.88, 0.95))
	var bg := MiniGame.texture_or_null("res://assets/sprites/minigames/garden_math/bg.png", SCREEN_SIZE)
	if bg != null:
		add_child(bg)
		move_child(bg, 1)
	var panel := make_box(PANEL_COLOR, Vector2(100, 100), Vector2(1080, 250), 20)
	add_child(panel)
	question_label = make_label("", 34, Vector2(130, 120), Vector2(1020, 210))
	question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	question_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiIcons.wrap_label(question_label, Vector2(1020, 210))
	add_child(question_label)
	feedback_label = make_label("", 28, Vector2(100, 365), Vector2(1080, 50))
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(feedback_label)
	for i in range(4):
		var btn := make_button("", ANSWER_COLORS[i], Vector2(100 + i * 280, 440), Vector2(240, 160), 52)
		btn.pressed.connect(_on_answer.bind(i))
		add_child(btn)
		buttons.append(btn)
	_next_question()
	_update_info()

func _process(delta: float) -> void:
	if not running:
		return
	time_left -= delta
	if time_left <= 0.0:
		time_left = 0.0
		_update_info()
		_finish()
		return
	_update_info()

func _update_info() -> void:
	set_info(Lang.f("garden_math_info", [score, ceili(time_left)]))

func _level() -> int:
	return mini(3, score / 5)

func _next_question() -> void:
	locked = false
	var level := _level()
	var adding := randf() < 0.5
	var a := 0
	var b := 0
	var tries := 0
	while true:
		tries += 1
		if adding:
			match level:
				0:
					a = randi_range(1, 9)
					b = randi_range(1, 9)
				1:
					a = randi_range(10, 40)
					b = randi_range(1, 9)
				2:
					a = randi_range(15, 80)
					b = randi_range(2, 9)
					if a % 10 + b < 10:
						continue
				_:
					a = randi_range(11, 85)
					b = randi_range(11, 99 - a)
					if a % 10 + b % 10 < 10 and tries < 30:
						continue
			if a + b <= 100 and b >= 1:
				break
		else:
			match level:
				0:
					a = randi_range(3, 12)
					b = randi_range(1, a - 1)
				1:
					a = randi_range(12, 50)
					b = randi_range(1, 9)
				2:
					a = randi_range(21, 99)
					b = randi_range(2, 9)
					if b <= a % 10:
						continue
				_:
					a = randi_range(32, 99)
					b = randi_range(11, a - 1)
					if b % 10 <= a % 10 and tries < 30:
						continue
			if a - b >= 1 and a - b != a:
				break
	answer = a + b if adding else a - b
	var key: String = (ADD_TEXTS if adding else SUB_TEXTS).pick_random()
	question_label.text = Lang.f(key, [a, b])
	var options: Array = [answer]
	var candidates: Array = [answer + 1, answer - 1, answer + 2, answer - 2, answer + 10, answer - 10, answer + 3, answer - 3]
	candidates.shuffle()
	for c in candidates:
		if options.size() >= 4:
			break
		if c >= 0 and c <= 100 and not options.has(c):
			options.append(c)
	options.shuffle()
	for i in range(4):
		buttons[i].text = str(options[i])
		buttons[i].set_meta("value", options[i])

func _on_answer(index: int) -> void:
	if not running or locked:
		return
	var value: int = buttons[index].get_meta("value")
	if value == answer:
		score += 1
		feedback_label.text = Lang.t("garden_math_right")
		feedback_label.add_theme_color_override("font_color", Color(0.1, 0.45, 0.1))
	else:
		time_left -= PENALTY
		feedback_label.text = Lang.f("garden_math_wrong", [answer])
		feedback_label.add_theme_color_override("font_color", Color(0.65, 0.15, 0.1))
	_next_question()

func _finish() -> void:
	running = false
	finish_score(score, Lang.f("garden_math_result", [score]))
