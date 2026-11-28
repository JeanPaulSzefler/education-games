extends MiniGame

# Spiewajace kwiaty: gra pamieciowa. Kwiaty zapalaja sie i graja ton po kolei, gracz
# powtarza kolejnosc; kazda runda dodaje jeden kwiat. Od dlugosci 8 kwiatow jest 6.
# Wynik: najdluzsza poprawnie powtorzona sekwencja (finish_score).
# Tony generowane w kodzie (AudioStreamWAV). Opcjonalne grafiki w
# res://assets/sprites/minigames/singing_flowers/: flower_0..flower_5.png (+ bg.png)

const ART := "res://assets/sprites/minigames/singing_flowers/"
const FLOWER_SIZE := Vector2(230, 230)
const SIX_FROM := 8
const MAX_ROUNDS := 25
const MIX_RATE := 22050
const PETAL_COLORS := [
	Color(0.95, 0.25, 0.3), Color(1.0, 0.6, 0.15), Color(1.0, 0.88, 0.2),
	Color(0.3, 0.5, 1.0), Color(0.7, 0.35, 0.9), Color(1.0, 0.5, 0.75),
]
const FREQS := [262.0, 330.0, 392.0, 523.0, 294.0, 440.0]
const POS_4 := [Vector2(190, 400), Vector2(490, 400), Vector2(790, 400), Vector2(1090, 400)]
const POS_6 := [Vector2(320, 260), Vector2(640, 260), Vector2(960, 260), Vector2(320, 520), Vector2(640, 520), Vector2(960, 520)]

var seq: Array = []
var best := 0
var count := 4
var flowers: Array = []      # Control
var players: Array = []      # AudioStreamPlayer
var lit_time: Array = []
var buzz: AudioStreamPlayer
var status: Label
var input_on := false
var input_pos := 0
var token := 0
var rng := RandomNumberGenerator.new()
var flower_art: Array = []

func _ready() -> void:
	rng.randomize()
	setup_screen(Color(0.6, 0.82, 0.55))
	var bg := texture_or_null(ART + "bg.png", SCREEN_SIZE)
	if bg != null:
		add_child(bg)
		move_child(bg, 1)
	status = make_label("", 38, Vector2(0, 90), Vector2(VIEWPORT_WIDTH, 56))
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(status)
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.stream = _make_tone(FREQS[i], 0.55)
		add_child(p)
		players.append(p)
		lit_time.append(0.0)
	buzz = AudioStreamPlayer.new()
	buzz.stream = _make_tone(110.0, 0.5, true)
	add_child(buzz)
	_build_flowers()
	_next_round()

# Sinusoida 16-bit mono z krotka atak i wygaszaniem (pila przy "buzz" - brzydszy ton).
func _make_tone(freq: float, dur: float, rough := false) -> AudioStreamWAV:
	var n := int(MIX_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / MIX_RATE
		var env := minf(1.0, t / 0.015) * pow(1.0 - t / dur, 1.5)
		var v := sin(TAU * freq * t) * 0.6 + sin(TAU * freq * 2.0 * t) * 0.15
		if rough:
			v = signf(sin(TAU * freq * t)) * 0.4
		data.encode_s16(i * 2, int(clampf(v * env, -1.0, 1.0) * 30000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = MIX_RATE
	w.stereo = false
	w.data = data
	return w

func _build_flowers() -> void:
	for f in flowers:
		f.queue_free()
	flowers.clear()
	var positions: Array = POS_4 if count == 4 else POS_6
	for i in count:
		var f := Control.new()
		f.size = FLOWER_SIZE
		f.position = positions[i] - FLOWER_SIZE / 2.0
		f.pivot_offset = FLOWER_SIZE / 2.0
		f.mouse_filter = Control.MOUSE_FILTER_STOP
		var art := texture_or_null(ART + "flower_%d.png" % i, FLOWER_SIZE)
		if art != null:
			f.add_child(art)
		f.draw.connect(_draw_flower.bind(i))
		f.gui_input.connect(_on_flower_input.bind(i))
		add_child(f)
		flowers.append(f)

func _draw_flower(i: int) -> void:
	var f: Control = flowers[i]
	var lit: bool = lit_time[i] > 0.0
	var c := FLOWER_SIZE / 2.0
	var col: Color = PETAL_COLORS[i]
	if lit:
		f.draw_circle(c, 112.0, Color(1, 1, 0.8, 0.55))
	if f.get_child_count() > 0:
		f.modulate = Color(1.4, 1.4, 1.4) if lit else Color.WHITE
		f.scale = Vector2.ONE * (1.15 if lit else 1.0)
		return
	f.scale = Vector2.ONE * (1.15 if lit else 1.0)
	var petal := col.lightened(0.35) if lit else col
	for k in 8:
		var a := TAU * k / 8.0
		f.draw_circle(c + Vector2(cos(a), sin(a)) * 62.0, 38.0, petal)
	f.draw_circle(c, 52.0, Color(0.5, 0.3, 0.12) if not lit else Color(0.75, 0.5, 0.2))
	# Buzia: zamknieta, a podczas spiewu otwarta.
	f.draw_circle(c + Vector2(-17, -10), 8.0, Color.WHITE)
	f.draw_circle(c + Vector2(17, -10), 8.0, Color.WHITE)
	f.draw_circle(c + Vector2(-17, -9), 4.0, Color.BLACK)
	f.draw_circle(c + Vector2(17, -9), 4.0, Color.BLACK)
	if lit:
		f.draw_circle(c + Vector2(0, 20), 13.0, Color(0.35, 0.05, 0.1))
	else:
		f.draw_arc(c + Vector2(0, 10), 16.0, 0.3, PI - 0.3, 10, Color(0.2, 0.08, 0.04), 4.0)

func _process(delta: float) -> void:
	for i in flowers.size():
		if lit_time[i] > 0.0:
			lit_time[i] -= delta
			if lit_time[i] <= 0.0:
				lit_time[i] = 0.0
			flowers[i].queue_redraw()

func _light(i: int, secs: float) -> void:
	lit_time[i] = secs
	players[i].play()
	flowers[i].queue_redraw()

# --- Przebieg gry ---

func _next_round() -> void:
	if seq.size() >= SIX_FROM - 1 and count == 4:
		count = 6
		_build_flowers()
	seq.append(rng.randi() % count)
	set_info(Lang.f("singing_flowers_info", [seq.size()]))
	_play_sequence()

func _play_sequence() -> void:
	token += 1
	var my := token
	input_on = false
	status.text = Lang.t("singing_flowers_watch")
	await get_tree().create_timer(0.8).timeout
	var gap := maxf(0.4, 0.75 - 0.025 * seq.size())
	for idx in seq:
		if not is_inside_tree() or my != token:
			return
		_light(idx, gap * 0.8)
		await get_tree().create_timer(gap).timeout
	if not is_inside_tree() or my != token:
		return
	input_pos = 0
	input_on = true
	status.text = Lang.t("singing_flowers_turn")

func _on_flower_input(event: InputEvent, i: int) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if not input_on or finished:
		return
	if i == seq[input_pos]:
		_light(i, 0.35)
		input_pos += 1
		if input_pos >= seq.size():
			input_on = false
			best = seq.size()
			_after_round()
	else:
		input_on = false
		buzz.play()
		_end_game()

func _after_round() -> void:
	await get_tree().create_timer(0.8).timeout
	if not is_inside_tree():
		return
	if seq.size() >= MAX_ROUNDS:
		_end_game()
	else:
		_next_round()

func _end_game() -> void:
	await get_tree().create_timer(0.9).timeout
	if not is_inside_tree():
		return
	finish_score(best, Lang.f("singing_flowers_result", [best]))
