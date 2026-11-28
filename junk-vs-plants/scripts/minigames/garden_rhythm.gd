extends MiniGame

# Ogrodowy rytm (dodatek): krople spadaja w 4 kolumnach na kwiaty na dole, w
# rytm prostej melodii. Gdy kropla dotrze do kwiatka, trzeba go dotknac (albo
# nacisnac D F J K): super / dobrze / pudlo. Gracz wybiera jedna z 3 melodii o
# rosnacym tempie. Melodia jest generowana w kodzie (AudioStreamWAV), a nuty sa
# zsynchronizowane z pozycja odtwarzania; gdy dzwiek nie dziala (np. bez karty
# dzwiekowej), czas liczy wewnetrzny zegar.
# Wynik dla finish_score = procent maksymalnych punktow (super = 100, dobrze = 60).
#
# Opcjonalne grafiki (jesli sa, zastepuja rysunek z kodu):
#   res://assets/sprites/minigames/garden_rhythm/flower_0.png ... flower_3.png (kwiat w kolumnie, 140x140)
#   res://assets/sprites/minigames/garden_rhythm/drop_0.png ... drop_3.png (kropla/nuta w kolumnie, 70x70)

const ART_DIR := "res://assets/sprites/minigames/garden_rhythm/"
const LANES := 4
const LANE_W := 200.0
const LANE_X0 := 240.0
const HIT_Y := 590.0
const TOP_Y := 90.0
const LEAD := 2.2
const SR := 16000
const PERFECT := 0.1
const GOOD := 0.2
const LANE_FREQ := [261.63, 293.66, 329.63, 392.0]
const LANE_COLORS := [Color(0.95, 0.4, 0.55), Color(0.98, 0.8, 0.2), Color(0.35, 0.6, 0.95), Color(0.7, 0.45, 0.85)]
const LANE_KEYS := [KEY_D, KEY_F, KEY_J, KEY_K]
const KEY_NAMES := ["D", "F", "J", "K"]
# Melodie: kazdy znak to jeden krok (osma nuta), cyfra = kolumna, kropka = pauza.
const MELODIES := [
	{"bpm": 80, "fall": 1.8, "pattern": "0.0.2.2.3.3.2..." + "3.3.2.2.1.1.0..." + "2.2.1.1.0.0.1..." + "2.2.1.1.0.0.1..." + "0.0.2.2.3.3.2..." + "3.3.2.2.1.1.0..." + "2.2.1.1.0.0.1..." + "0.1.2.3.2.1.0..."},
	{"bpm": 100, "fall": 1.6, "pattern": "0.12.3.21.0.2.3." + "3.21.0.12.3.1.0." + "0.0.1.2.3.3.2.1." + "3.21.0.12.3.1.0." + "0.12.3.21.0.2.3." + "0.0.1.2.3.3.2.1." + "2.3.2.1.0.1.2.2." + "3.21.0.12.3.1.0."},
	{"bpm": 120, "fall": 1.4, "pattern": "0123.321" + "0.1.2.3." + "3210.123" + "3.2.1.0." + "0.0.1.1.2.2.3.33" + "3.3.2.2.1.1.0.00" + "0123.321" + "0.1.2.3." + "01.23.01.23.3.2." + "0.0.1.1.2.2.3.33" + "3210.123" + "3.2.1.0."},
]

var melody := 0
var fall_time := 1.6
var notes: Array = []       # {t, lane, node, state} state: 0 czeka, 1 super, 2 dobrze, 3 pudlo
var flowers: Array = []
var player: AudioStreamPlayer
var clock := 0.0
var audio_ok := false
var playing := false
var counts := [0, 0, 0]     # super, dobrze, pudlo
var menu: Control

func _ready() -> void:
	setup_screen(Color(0.78, 0.9, 0.98))
	_show_menu()

func _show_menu() -> void:
	set_info(Lang.t("garden_rhythm_choose"))
	menu = Control.new()
	menu.size = SCREEN_SIZE
	add_child(menu)
	var title := make_label(Lang.t("garden_rhythm_choose"), 40, Vector2(0, 110), Vector2(VIEWPORT_WIDTH, 60))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu.add_child(title)
	var colors := [Color(0.3, 0.65, 0.3), Color(0.85, 0.65, 0.2), Color(0.8, 0.35, 0.3)]
	for i in MELODIES.size():
		var text := Lang.f("garden_rhythm_m%d" % (i + 1), [MELODIES[i]["bpm"]])
		var btn := make_button(text, colors[i], Vector2(340, 220 + i * 130), Vector2(600, 100), 32)
		var idx := i
		btn.pressed.connect(func(): _start(idx))
		menu.add_child(btn)

# --- Start ---

func _start(idx: int) -> void:
	melody = idx
	menu.queue_free()
	var def: Dictionary = MELODIES[idx]
	fall_time = def["fall"]
	var step: float = 60.0 / float(def["bpm"]) / 2.0
	var pattern: String = def["pattern"]
	for i in pattern.length():
		var ch := pattern[i]
		if ch == ".":
			continue
		notes.append({"t": LEAD + i * step, "lane": int(ch), "node": null, "state": 0})
	_build_lanes()
	_build_audio(step, pattern.length())
	playing = true
	_update_info()

func _build_lanes() -> void:
	for i in LANES:
		var x := LANE_X0 + i * LANE_W
		var lane := make_box(Color(1, 1, 1, 0.35 if i % 2 == 0 else 0.2), Vector2(x + 4, TOP_Y - 20), Vector2(LANE_W - 8, VIEWPORT_HEIGHT - TOP_Y + 10), 16)
		add_child(lane)
	var line := ColorRect.new()
	line.color = Color(0.3, 0.45, 0.25, 0.6)
	line.position = Vector2(LANE_X0, HIT_Y - 3)
	line.size = Vector2(LANES * LANE_W, 6)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(line)
	for i in LANES:
		var cx := LANE_X0 + (i + 0.5) * LANE_W
		var flower: Control = MiniGame.texture_or_null(ART_DIR + "flower_%d.png" % i, Vector2(140, 140))
		if flower == null:
			flower = _drawn_flower(LANE_COLORS[i])
		flower.position = Vector2(cx - 70, HIT_Y - 70)
		flower.pivot_offset = Vector2(70, 70)
		add_child(flower)
		flowers.append(flower)
		var key := make_label(KEY_NAMES[i], 26, Vector2(cx - 30, HIT_Y + 72), Vector2(60, 36))
		key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(key)
	for note in notes:
		var lane: int = note["lane"]
		var drop: Control = MiniGame.texture_or_null(ART_DIR + "drop_%d.png" % lane, Vector2(70, 70))
		if drop == null:
			drop = make_box(LANE_COLORS[lane], Vector2.ZERO, Vector2(60, 60), 30)
			drop.add_child(make_box(Color(1, 1, 1, 0.6), Vector2(14, 10), Vector2(14, 14), 7))
		drop.visible = false
		add_child(drop)
		note["node"] = drop

func _drawn_flower(color: Color) -> Control:
	var root := Control.new()
	root.size = Vector2(140, 140)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in 6:
		var a := k * TAU / 6.0
		var pos := Vector2(70, 70) + Vector2.from_angle(a) * 40.0 - Vector2(25, 25)
		root.add_child(make_box(color, pos, Vector2(50, 50), 25))
	root.add_child(make_box(Color(1, 0.95, 0.5), Vector2(45, 45), Vector2(50, 50), 25))
	return root

# --- Melodia jako dzwiek ---

func _build_audio(step: float, steps: int) -> void:
	var total := LEAD + steps * step + 1.5
	var count := int(total * SR)
	var mix := PackedFloat32Array()
	mix.resize(count)
	for note in notes:
		_add_tone(mix, float(note["t"]), LANE_FREQ[note["lane"]], 0.35, 0.5, 14.0)
	var t := LEAD
	while t < total - 1.5:
		_add_tone(mix, t, 65.41, 0.5, 0.25, 5.0)   # cichy bas na poczatku kazdej linijki
		t += step * 16.0
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in count:
		bytes.encode_s16(i * 2, int(clampf(mix[i], -1.0, 1.0) * 30000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SR
	stream.stereo = false
	stream.data = bytes
	player = AudioStreamPlayer.new()
	player.stream = stream
	add_child(player)
	player.play()

func _add_tone(mix: PackedFloat32Array, start: float, freq: float, length: float, volume: float, decay: float) -> void:
	var first := int(start * SR)
	var n := int(length * SR)
	for i in n:
		var idx := first + i
		if idx >= mix.size():
			return
		var t := float(i) / SR
		var env := exp(-t * decay) * minf(1.0, t / 0.005)
		var ph := TAU * freq * t
		mix[idx] += (sin(ph) + 0.25 * sin(ph * 2.0)) * env * volume

# --- Czas utworu ---

func _song_time() -> float:
	if player != null and player.playing:
		var pos := player.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
		if pos > 0.05:
			audio_ok = true
		if audio_ok:
			return pos
	return clock

func _process(delta: float) -> void:
	if not playing or finished:
		return
	clock += minf(delta, 0.05)
	var t := _song_time()
	var speed := (HIT_Y - TOP_Y) / fall_time
	var pending := false
	for note in notes:
		var node: Control = note["node"]
		var dt: float = float(note["t"]) - t
		if note["state"] == 0:
			pending = true
			if dt < -GOOD:
				_resolve(note, 3, "")
		var y := HIT_Y - dt * speed
		var shown: bool = note["state"] == 0 and dt < fall_time + 0.1 and y < HIT_Y + 90.0
		node.visible = shown
		if shown:
			var cx := LANE_X0 + (int(note["lane"]) + 0.5) * LANE_W
			node.position = Vector2(cx, y) - node.size / 2.0
	if not pending and t > float(notes[-1]["t"]) + 0.8:
		_finish()

# --- Trafienia ---

func _input(event: InputEvent) -> void:
	if not playing or finished:
		return
	if event is InputEventScreenTouch and event.pressed:
		_tap_x(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION:
		_tap_x(event.position)
	elif event is InputEventKey and event.pressed and not event.echo:
		var lane := LANE_KEYS.find(event.keycode)
		if lane >= 0:
			_tap(lane)

func _tap_x(pos: Vector2) -> void:
	if pos.y < 80.0:
		return
	var lane := int((pos.x - LANE_X0) / LANE_W)
	if pos.x >= LANE_X0 and lane >= 0 and lane < LANES:
		_tap(lane)

func _tap(lane: int) -> void:
	var flower: Control = flowers[lane]
	var tw := flower.create_tween()
	tw.tween_property(flower, "scale", Vector2(1.2, 1.2), 0.06)
	tw.tween_property(flower, "scale", Vector2.ONE, 0.1)
	var t := _song_time()
	var best = null
	var best_dt := GOOD + 0.001
	for note in notes:
		if note["state"] != 0 or note["lane"] != lane:
			continue
		var d := absf(float(note["t"]) - t)
		if d < best_dt:
			best_dt = d
			best = note
	if best == null:
		return
	if best_dt <= PERFECT:
		_resolve(best, 1, Lang.t("garden_rhythm_perfect"))
	else:
		_resolve(best, 2, Lang.t("garden_rhythm_good"))

func _resolve(note: Dictionary, state: int, text: String) -> void:
	note["state"] = state
	counts[state - 1] += 1
	note["node"].visible = false
	var lane: int = note["lane"]
	var label_text := text if state != 3 else Lang.t("garden_rhythm_miss")
	var label := make_label(label_text, 30, Vector2(LANE_X0 + lane * LANE_W, HIT_Y - 150), Vector2(LANE_W, 40))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", [Color(0.1, 0.55, 0.2), Color(0.8, 0.55, 0.0), Color(0.75, 0.2, 0.2)][state - 1])
	add_child(label)
	var tw := label.create_tween()
	tw.set_parallel(true)
	tw.tween_property(label, "position:y", label.position.y - 40.0, 0.5)
	tw.tween_property(label, "modulate:a", 0.0, 0.5)
	tw.chain().tween_callback(label.queue_free)
	_update_info()

func _percent() -> int:
	var points: int = counts[0] * 100 + counts[1] * 60
	return roundi(points / float(notes.size()))

func _update_info() -> void:
	set_info(Lang.f("garden_rhythm_info", [counts[0], counts[1], counts[2]]))

func _finish() -> void:
	playing = false
	if player != null:
		player.stop()
	var pct := _percent()
	finish_score(pct, Lang.f("garden_rhythm_result", [pct, counts[0], counts[1], counts[2]]))
