class_name UiIcons
extends RefCounted

# Proste ikonki interfejsu rysowane w kodzie (Polygon2D/Line2D wewnatrz
# Control) - jak animacje z rundy C. Gdy w grze jest gotowa grafika
# (GRAFIKI_PROMPTY_5.md), funkcja zwraca ja zamiast rysunku.
# Kazda funkcja zwraca Control o rozmiarze size x size, ktory nie lapie
# klikniec (mouse_filter IGNORE), wiec mozna go wlozyc do przycisku.

const RUBY_COLOR := Color(0.85, 0.1, 0.3)
const RUBY_LIGHT_COLOR := Color(1.0, 0.45, 0.6)
const RUBY_DARK_COLOR := Color(0.55, 0.04, 0.18)

const CHEST_TEXTURE := "res://assets/sprites/ui/chest.png"
const COIN_TEXTURE := "res://assets/sprites/ui/plant_coin.png"
const RUBY_TEXTURE := "res://assets/sprites/ui/ruby.png"
const BOOK_TEXTURE := "res://assets/sprites/ui/book.png"
const SHOP_TEXTURE := "res://assets/sprites/ui/shop_basket.png"
const SAPLING_TEXTURE := "res://assets/sprites/ui/sapling.png"
const STAR_TEXTURE := "res://assets/sprites/ui/event_star.png"
const BEE_TEXTURE := "res://assets/sprites/ui/bee.png"
const PADLOCK_TEXTURE := "res://assets/sprites/ui/padlock.png"
const SOIL_TEXTURE := "res://assets/sprites/ui/soil_plot.png"
const FOG_TEXTURE := "res://assets/sprites/ui/fog.png"
# Grafiki z GRAFIKI_PROMPTY_6.md (do tego czasu rysunki z kodu).
const MATCH_EVENT_TEXTURE := "res://assets/sprites/ui/match_event.png"
const MATCH_MOVE_TEXTURE := "res://assets/sprites/ui/match_move.png"
const MATCH_CELL_TEXTURE := "res://assets/sprites/ui/match_cell.png"
const MATCH_POP_TEXTURE := "res://assets/sprites/ui/match_pop.png"
const RENT_SLOT_TEXTURE := "res://assets/sprites/ui/rent_slot.png"
# Grafiki z GRAFIKI_PROMPTY_7.md.
const UI_DIR := "res://assets/sprites/ui/"
const BACKGROUND_TEXTURE := "res://assets/sprites/ui/background.png"
# Etapy wzrostu roslinki w ogrodzie, od sadzonki do doroslej roslinki.
const GARDEN_STAGE_TEXTURES := ["res://assets/sprites/ui/garden_stage_1.png", "res://assets/sprites/ui/garden_stage_2.png"]

const BAR_BG_COLOR := Color(0.18, 0.14, 0.1)
const BAR_EMPTY_COLOR := Color(0.42, 0.38, 0.32)
const BAR_FILL_COLOR := Color(0.35, 0.8, 0.25)

# Teczowa poswiata: kolory kraza wokol srodka, a krawedz jest przezroczysta.
const RAINBOW_SHADER_CODE := """
shader_type canvas_item;
vec3 hue(float h) {
	return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
}
void fragment() {
	vec2 p = UV - vec2(0.5);
	float r = length(p) * 2.0;
	float angle = atan(p.y, p.x) / 6.2832;
	COLOR = vec4(hue(fract(angle + TIME * 0.35)), smoothstep(1.0, 0.3, r) * 0.9);
}
"""

const TINT_SHADER_CODE := """
shader_type canvas_item;
uniform vec3 tint;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float gray = dot(tex.rgb, vec3(0.3, 0.59, 0.11));
	COLOR = vec4(min(vec3(gray) * tint * 1.5, vec3(1.0)), tex.a);
}
"""

const GRAY_SHADER_CODE := """
shader_type canvas_item;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float gray = dot(tex.rgb, vec3(0.3, 0.59, 0.11));
	COLOR = vec4(vec3(gray), tex.a);
}
"""

static func _box(size: float) -> Control:
	var c := Control.new()
	c.size = Vector2(size, size)
	c.custom_minimum_size = Vector2(size, size)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

static func _poly(parent: Control, size: float, points: Array, color: Color) -> void:
	var p := Polygon2D.new()
	var pts := PackedVector2Array()
	for pt in points:
		pts.append(pt * size)
	p.polygon = pts
	p.color = color
	parent.add_child(p)

static func _line(parent: Control, size: float, points: Array, color: Color, width: float) -> void:
	var l := Line2D.new()
	for pt in points:
		l.add_point(pt * size)
	l.default_color = color
	l.width = width
	l.joint_mode = Line2D.LINE_JOINT_ROUND
	l.begin_cap_mode = Line2D.LINE_CAP_ROUND
	l.end_cap_mode = Line2D.LINE_CAP_ROUND
	parent.add_child(l)

# Rubin (waluta za wygrane poziomy).
static func ruby(size: float) -> Control:
	var file_icon := _texture_icon(RUBY_TEXTURE, size)
	if file_icon != null:
		return file_icon
	var c := _box(size)
	_poly(c, size, [Vector2(0.25, 0.12), Vector2(0.75, 0.12), Vector2(0.98, 0.38),
		Vector2(0.5, 0.94), Vector2(0.02, 0.38)], RUBY_COLOR)
	_poly(c, size, [Vector2(0.02, 0.38), Vector2(0.98, 0.38), Vector2(0.5, 0.94)], RUBY_DARK_COLOR)
	_poly(c, size, [Vector2(0.3, 0.38), Vector2(0.7, 0.38), Vector2(0.5, 0.94)], RUBY_COLOR)
	_poly(c, size, [Vector2(0.25, 0.12), Vector2(0.45, 0.12), Vector2(0.3, 0.38), Vector2(0.1, 0.32)], RUBY_LIGHT_COLOR)
	return c

# Otwarta ksiazka ("Opis gry").
static func book(size: float) -> Control:
	var file_icon := _texture_icon(BOOK_TEXTURE, size)
	if file_icon != null:
		return file_icon
	var c := _box(size)
	var cover := Color(0.45, 0.28, 0.12)
	var page := Color(0.97, 0.94, 0.85)
	var ink := Color(0.45, 0.45, 0.5)
	_poly(c, size, [Vector2(0.04, 0.2), Vector2(0.96, 0.2), Vector2(0.96, 0.86), Vector2(0.04, 0.86)], cover)
	_poly(c, size, [Vector2(0.08, 0.16), Vector2(0.48, 0.2), Vector2(0.48, 0.8), Vector2(0.08, 0.78)], page)
	_poly(c, size, [Vector2(0.52, 0.2), Vector2(0.92, 0.16), Vector2(0.92, 0.78), Vector2(0.52, 0.8)], page)
	for y in [0.32, 0.44, 0.56, 0.68]:
		_line(c, size, [Vector2(0.15, y), Vector2(0.41, y)], ink, max(1.5, size * 0.03))
		_line(c, size, [Vector2(0.59, y), Vector2(0.85, y)], ink, max(1.5, size * 0.03))
	return c

# Koszyk ("Sklep").
static func shop(size: float) -> Control:
	var file_icon := _texture_icon(SHOP_TEXTURE, size)
	if file_icon != null:
		return file_icon
	var c := _box(size)
	var handle := Color(0.5, 0.3, 0.12)
	_line(c, size, [Vector2(0.28, 0.44), Vector2(0.32, 0.22), Vector2(0.5, 0.12),
		Vector2(0.68, 0.22), Vector2(0.72, 0.44)], handle, max(2.0, size * 0.07))
	_poly(c, size, [Vector2(0.06, 0.4), Vector2(0.94, 0.4), Vector2(0.82, 0.9), Vector2(0.18, 0.9)], Color(0.85, 0.6, 0.25))
	var weave := Color(0.6, 0.38, 0.12)
	for x in [0.32, 0.5, 0.68]:
		_line(c, size, [Vector2(x, 0.44), Vector2(x, 0.86)], weave, max(1.5, size * 0.035))
	_line(c, size, [Vector2(0.1, 0.62), Vector2(0.9, 0.62)], weave, max(1.5, size * 0.035))
	return c

# Trojkat "graj" (wznowienie po pauzie).
static func play(size: float, color := Color(1, 1, 1)) -> Control:
	var c := _box(size)
	_poly(c, size, [Vector2(0.28, 0.16), Vector2(0.86, 0.5), Vector2(0.28, 0.84)], color)
	return c

# Dwie pionowe kreski "pauza".
static func pause(size: float, color := Color(1, 1, 1)) -> Control:
	var c := _box(size)
	_poly(c, size, [Vector2(0.24, 0.18), Vector2(0.42, 0.18), Vector2(0.42, 0.82), Vector2(0.24, 0.82)], color)
	_poly(c, size, [Vector2(0.58, 0.18), Vector2(0.76, 0.18), Vector2(0.76, 0.82), Vector2(0.58, 0.82)], color)
	return c

# Okragle tlo w stylu przyciskow sciezki - wspolne dla ikon na mapie.
static func round_style(color: Color, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	return sb

# Wysokosc "spodu" przycisku i o ile zjezdza zawartosc po nacisnieciu.
const BUTTON_BASE := 6
const BUTTON_PRESS_SHIFT := 4
const CURRENCY_COINS := "coins"
const CURRENCY_RUBIES := "rubies"

# Wypukly przycisk w stylu Duolingo: ciemniejszy spod (dolna krawedz), po
# nacisnieciu zawartosc zjezdza w dol a spod znika, po puszczeniu krotkie
# sprezyste odbicie. Gdy nieaktywny - plaski i wyblakly. Rozmiar zewnetrzny
# przycisku sie nie zmienia, tekst zostaje na srodku.
static func style_button(btn: Button, color: Color, radius: int) -> void:
	btn.add_theme_stylebox_override("normal", _raised_style(color, radius))
	btn.add_theme_stylebox_override("hover", _raised_style(color.lightened(0.1), radius))
	btn.add_theme_stylebox_override("pressed", _pressed_style(color.darkened(0.1), radius))
	var off := round_style(color.lerp(Color(0.6, 0.6, 0.6), 0.6), radius)
	off.content_margin_bottom = BUTTON_BASE
	btn.add_theme_stylebox_override("disabled", off)
	_hook_press_bounce(btn, 0.96)

# Wariant lekki dla malych kafelkow (np. rosliny w pasku walki): bez spodu i
# bez zmiany wysokosci, tylko lekkie sciemnienie i drobne cofniecie skali.
static func style_tile_button(btn: Button, color: Color, radius: int) -> void:
	btn.add_theme_stylebox_override("normal", round_style(color, radius))
	btn.add_theme_stylebox_override("hover", round_style(color.lightened(0.1), radius))
	btn.add_theme_stylebox_override("pressed", round_style(color.darkened(0.15), radius))
	btn.add_theme_stylebox_override("disabled", round_style(color.lerp(Color(0.6, 0.6, 0.6), 0.6), radius))
	_hook_press_bounce(btn, 0.97)

static func _raised_style(color: Color, radius: int) -> StyleBoxFlat:
	var sb := round_style(color, radius)
	sb.border_width_bottom = BUTTON_BASE
	sb.border_color = color.darkened(0.35)
	return sb

static func _pressed_style(color: Color, radius: int) -> StyleBoxFlat:
	var sb := round_style(color, radius)
	sb.content_margin_top = BUTTON_PRESS_SHIFT
	sb.content_margin_bottom = 0
	return sb

# Skala przy nacisnieciu i sprezyste odbicie po puszczeniu (pivot w srodku).
static func _hook_press_bounce(btn: Button, press_scale: float) -> void:
	if btn.has_meta("jvp_bounce"):
		return
	btn.set_meta("jvp_bounce", true)
	btn.pivot_offset = btn.size / 2.0
	btn.resized.connect(func(): btn.pivot_offset = btn.size / 2.0)
	btn.button_down.connect(func():
		if btn.disabled:
			return
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2(press_scale, press_scale), 0.05))
	btn.button_up.connect(func():
		if btn.disabled or not btn.is_inside_tree():
			btn.scale = Vector2.ONE
			return
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2(1.04, 1.04), 0.06).set_trans(Tween.TRANS_SINE)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.06).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))

# Ikona waluty (roslimoneta albo rubin).
static func currency_icon(currency: String, size: float) -> Control:
	return ruby(size) if currency == CURRENCY_RUBIES else plant_coin(size)

# Przycisk zakupu: napis, cena i ikona waluty obok liczby. Zastepuje tekst
# przycisku (btn.text zostaje pusty), uklad jest wysrodkowany. Gdy "stacked",
# napis (zawijany) jest nad cena, a nie w jednej linii z nia.
static func price_button(btn: Button, caption: String, cost: int, currency := CURRENCY_COINS, font_size := 22, icon_size := 30.0, stacked := false) -> void:
	btn.text = ""
	var price_row := HBoxContainer.new()
	price_row.alignment = BoxContainer.ALIGNMENT_CENTER
	price_row.add_theme_constant_override("separation", 6)
	price_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = str(cost) if stacked or caption == "" else caption + " " + str(cost)
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price_row.add_child(label)
	var icon := currency_icon(currency, icon_size)
	icon.custom_minimum_size = Vector2(icon_size, icon_size)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price_row.add_child(icon)
	var holder: Control = price_row
	if stacked and caption != "":
		var column := VBoxContainer.new()
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		column.add_theme_constant_override("separation", 0)
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var cap := Label.new()
		cap.text = caption
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cap.add_theme_font_size_override("font_size", maxi(font_size - 4, 12))
		cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_child(cap)
		column.add_child(price_row)
		holder = column
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	btn.add_child(holder)
	var refresh := func(): holder.modulate = Color(1, 1, 1, 0.55) if btn.disabled else Color.WHITE
	refresh.call()
	btn.draw.connect(refresh)

# Ikona rosliny (PNG z PlantData.TYPES) w kwadracie icon_size x icon_size.
static func plant_icon(plant_idx: int, icon_size: float) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = PlantData.texture_of(plant_idx)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size = Vector2(icon_size, icon_size)
	icon.custom_minimum_size = Vector2(icon_size, icon_size)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon

# Ta sama ikona bez koloru - roslina odblokowana, ale jej ikonka gracza jeszcze nie.
static func plant_icon_gray(plant_idx: int, icon_size: float) -> TextureRect:
	var icon := plant_icon(plant_idx, icon_size)
	var shader := Shader.new()
	shader.code = GRAY_SHADER_CODE
	var material := ShaderMaterial.new()
	material.shader = shader
	icon.material = material
	return icon

# Rysunek rosliny w jednym kolorze - zachowuje kontury i cienie oryginalu.
static func plant_icon_tinted(plant_idx: int, icon_size: float, tint: Color) -> TextureRect:
	var icon := plant_icon(plant_idx, icon_size)
	var shader := Shader.new()
	shader.code = TINT_SHADER_CODE
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	icon.material = material
	return icon

# Sadzonka: dwa listki na lodyzce.
static func sapling(size: float) -> Control:
	var file_icon := _texture_icon(SAPLING_TEXTURE, size)
	if file_icon != null:
		return file_icon
	var c := _box(size)
	_line(c, size, [Vector2(0.5, 0.9), Vector2(0.5, 0.48)], Color(0.3, 0.55, 0.2), max(3.0, size * 0.07))
	_poly(c, size, [Vector2(0.5, 0.52), Vector2(0.2, 0.42), Vector2(0.12, 0.18), Vector2(0.4, 0.26)], Color(0.45, 0.8, 0.3))
	_poly(c, size, [Vector2(0.5, 0.46), Vector2(0.8, 0.36), Vector2(0.88, 0.12), Vector2(0.6, 0.2)], Color(0.35, 0.7, 0.25))
	_poly(c, size, [Vector2(0.3, 0.9), Vector2(0.7, 0.9), Vector2(0.62, 0.8), Vector2(0.38, 0.8)], Color(0.45, 0.3, 0.16))
	return c

# Gwiazdka (wydarzenia).
static func star(size: float) -> Control:
	var file_icon := _texture_icon(STAR_TEXTURE, size)
	if file_icon != null:
		return file_icon
	var c := _box(size)
	var points := []
	for i in range(10):
		var radius := 0.46 if i % 2 == 0 else 0.2
		points.append(Vector2(0.5, 0.52) + Vector2.from_angle(TAU * i / 10.0 - PI / 2.0) * radius)
	_poly(c, size, points, Color(0.98, 0.8, 0.2))
	return c

# Pszczolka: zolto-czarny brzuszek i dwa skrzydelka.
static func bee(size: float) -> Control:
	var file_icon := _texture_icon(BEE_TEXTURE, size)
	if file_icon != null:
		return file_icon
	var c := _box(size)
	var wing := Color(0.85, 0.95, 1.0, 0.85)
	_poly(c, size, [Vector2(0.34, 0.42), Vector2(0.2, 0.12), Vector2(0.46, 0.2), Vector2(0.52, 0.4)], wing)
	_poly(c, size, [Vector2(0.52, 0.4), Vector2(0.6, 0.12), Vector2(0.82, 0.22), Vector2(0.66, 0.44)], wing)
	_poly(c, size, [Vector2(0.14, 0.58), Vector2(0.28, 0.4), Vector2(0.72, 0.4), Vector2(0.9, 0.58), Vector2(0.72, 0.78), Vector2(0.28, 0.78)], Color(0.98, 0.8, 0.15))
	var stripe := Color(0.12, 0.1, 0.08)
	for x in [0.36, 0.56]:
		_poly(c, size, [Vector2(x, 0.4), Vector2(x + 0.1, 0.4), Vector2(x + 0.1, 0.78), Vector2(x, 0.78)], stripe)
	_poly(c, size, [Vector2(0.2, 0.5), Vector2(0.25, 0.5), Vector2(0.25, 0.56), Vector2(0.2, 0.56)], stripe)
	return c

# Grafika z pliku, gdy juz jest w grze; inaczej null (patrz chest, plant_coin).
static func _texture_icon(path: String, size: float) -> TextureRect:
	if not ResourceLoader.exists(path):
		return null
	var icon := TextureRect.new()
	icon.texture = load(path)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size = Vector2(size, size)
	icon.custom_minimum_size = Vector2(size, size)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon

# Tlo pola w ogrodzie i kafelek mgly: null, dopoki nie ma grafiki (wtedy gra
# uzywa jednolitego koloru).
static func soil_plot(plot_size: Vector2) -> TextureRect:
	var icon := _texture_icon(SOIL_TEXTURE, plot_size.x)
	if icon != null:
		icon.size = plot_size
		icon.custom_minimum_size = plot_size
		icon.stretch_mode = TextureRect.STRETCH_SCALE
	return icon

static func fog_tile(size: float) -> TextureRect:
	var icon := _texture_icon(FOG_TEXTURE, size)
	if icon != null:
		icon.stretch_mode = TextureRect.STRETCH_SCALE
	return icon

# Skrzynia z nagrodami.
static func chest(size: float) -> Control:
	var file_icon := _texture_icon(CHEST_TEXTURE, size)
	if file_icon != null:
		return file_icon
	var c := _box(size)
	var wood := Color(0.62, 0.38, 0.16)
	var band := Color(0.92, 0.72, 0.2)
	_poly(c, size, [Vector2(0.08, 0.46), Vector2(0.92, 0.46), Vector2(0.92, 0.9), Vector2(0.08, 0.9)], wood)
	_poly(c, size, [Vector2(0.08, 0.42), Vector2(0.16, 0.2), Vector2(0.84, 0.2), Vector2(0.92, 0.42)], wood.lightened(0.15))
	_poly(c, size, [Vector2(0.06, 0.4), Vector2(0.94, 0.4), Vector2(0.94, 0.5), Vector2(0.06, 0.5)], band)
	_poly(c, size, [Vector2(0.42, 0.36), Vector2(0.58, 0.36), Vector2(0.58, 0.62), Vector2(0.42, 0.62)], band.darkened(0.2))
	return c

# Roslimoneta (waluta ze skrzyn i gier zespolowych).
static func plant_coin(size: float) -> Control:
	var file_icon := _texture_icon(COIN_TEXTURE, size)
	if file_icon != null:
		return file_icon
	var c := _box(size)
	var points := []
	var inner := []
	for i in range(20):
		var dir := Vector2.from_angle(TAU * i / 20.0)
		points.append(Vector2(0.5, 0.5) + dir * 0.46)
		inner.append(Vector2(0.5, 0.5) + dir * 0.36)
	_poly(c, size, points, Color(0.8, 0.58, 0.1))
	_poly(c, size, inner, Color(0.98, 0.82, 0.25))
	_poly(c, size, [Vector2(0.5, 0.24), Vector2(0.68, 0.46), Vector2(0.5, 0.74), Vector2(0.32, 0.46)], Color(0.3, 0.68, 0.22))
	return c

# Pasek z rownymi kratkami, wypelnionymi do "filled" (jak ulepszenia w Plants
# vs Zombies): ulepszenia roslin i punkty z Roslinnych trojek.
static func segment_bar(bar_size: Vector2, filled: int, total: int, fill_color := BAR_FILL_COLOR) -> Control:
	var c := Panel.new()
	c.size = bar_size
	c.custom_minimum_size = bar_size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_theme_stylebox_override("panel", round_style(BAR_BG_COLOR, int(bar_size.y / 3.0)))
	var pad := 3.0
	var gap := 2.0
	var seg_width := (bar_size.x - 2.0 * pad - gap * (total - 1)) / total
	for i in range(total):
		var seg := ColorRect.new()
		seg.position = Vector2(pad + i * (seg_width + gap), pad)
		seg.size = Vector2(seg_width, bar_size.y - 2.0 * pad)
		seg.color = fill_color if i < filled else BAR_EMPTY_COLOR
		seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(seg)
	return c

# Ruch w Roslinnych trojkach: dwa kafelki i strzalki zamiany.
static func match_move(size: float) -> Control:
	var file_icon := _texture_icon(MATCH_MOVE_TEXTURE, size)
	if file_icon != null:
		return file_icon
	var c := _box(size)
	_poly(c, size, [Vector2(0.06, 0.34), Vector2(0.42, 0.34), Vector2(0.42, 0.7), Vector2(0.06, 0.7)], Color(0.45, 0.8, 0.3))
	_poly(c, size, [Vector2(0.58, 0.34), Vector2(0.94, 0.34), Vector2(0.94, 0.7), Vector2(0.58, 0.7)], Color(0.95, 0.55, 0.2))
	var arrow := Color(0.98, 0.85, 0.2)
	var width := maxf(2.5, size * 0.07)
	_line(c, size, [Vector2(0.24, 0.26), Vector2(0.5, 0.1), Vector2(0.76, 0.26)], arrow, width)
	_poly(c, size, [Vector2(0.66, 0.22), Vector2(0.86, 0.2), Vector2(0.78, 0.38)], arrow)
	_line(c, size, [Vector2(0.76, 0.78), Vector2(0.5, 0.94), Vector2(0.24, 0.78)], arrow, width)
	_poly(c, size, [Vector2(0.34, 0.82), Vector2(0.14, 0.84), Vector2(0.22, 0.66)], arrow)
	return c

# Ikonka Roslinnych trojek: trzy roslinki w rzedzie.
static func match_event(size: float) -> Control:
	var file_icon := _texture_icon(MATCH_EVENT_TEXTURE, size)
	if file_icon != null:
		return file_icon
	var c := _box(size)
	for i in range(3):
		var x := 0.04 + i * 0.32
		_poly(c, size, [Vector2(x, 0.36), Vector2(x + 0.28, 0.36), Vector2(x + 0.28, 0.64), Vector2(x, 0.64)], Color(0.3, 0.55, 0.22))
		var icon := plant_icon(1, size * 0.28)
		icon.position = Vector2(x, 0.36) * size
		c.add_child(icon)
	_line(c, size, [Vector2(0.08, 0.76), Vector2(0.92, 0.76)], Color(0.98, 0.85, 0.2), max(2.0, size * 0.05))
	return c

# Wypozyczenie siodmego miejsca w talii: zloty klucz.
static func rent_slot(size: float) -> Control:
	var file_icon := _texture_icon(RENT_SLOT_TEXTURE, size)
	if file_icon != null:
		return file_icon
	var c := _box(size)
	var gold := Color(0.95, 0.75, 0.2)
	var points := []
	for i in range(16):
		points.append(Vector2(0.3, 0.32) + Vector2.from_angle(TAU * i / 16.0) * 0.2)
	_poly(c, size, points, gold)
	_poly(c, size, [Vector2(0.42, 0.42), Vector2(0.9, 0.84), Vector2(0.84, 0.9), Vector2(0.36, 0.48)], gold)
	_poly(c, size, [Vector2(0.66, 0.66), Vector2(0.76, 0.56), Vector2(0.82, 0.62), Vector2(0.72, 0.72)], gold)
	_poly(c, size, [Vector2(0.24, 0.26), Vector2(0.36, 0.26), Vector2(0.36, 0.38), Vector2(0.24, 0.38)], Color(0.3, 0.6, 0.2))
	return c

# Kafelek planszy Roslinnych trojek; null, gdy nie ma grafiki (wtedy kolor).
static func match_cell(size: float) -> TextureRect:
	var icon := _texture_icon(MATCH_CELL_TEXTURE, size)
	if icon != null:
		icon.stretch_mode = TextureRect.STRETCH_SCALE
	return icon

# Rozblysk, gdy roslinki znikaja z planszy; null, gdy nie ma grafiki.
static func match_pop(size: float) -> TextureRect:
	return _texture_icon(MATCH_POP_TEXTURE, size)

# Teczowa poswiata wokol gotowej roslinki w ogrodzie.
static func rainbow_glow(size: Vector2) -> ColorRect:
	var glow := ColorRect.new()
	glow.size = size
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = RAINBOW_SHADER_CODE
	var material := ShaderMaterial.new()
	material.shader = shader
	glow.material = material
	return glow

static func texture_from(path: String, size: float) -> TextureRect:
	return _texture_icon(path, size)

# Etykieta zawijajaca tekst w podanym rozmiarze. Rozmiar jest ustawiany
# jeszcze raz po wejsciu do drzewa, bo zmiana czcionki czy rodzica potrafi
# poszerzyc etykiete do dlugosci calego tekstu.
static func wrap_label(label: Label, label_size: Vector2) -> void:
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size = label_size
	label.call_deferred("set_size", label_size)

# Grafika assets/sprites/ui/<name>.png, gdy juz jest w grze; inaczej null.
static func file_icon(name: String, size: float) -> TextureRect:
	return _texture_icon(UI_DIR + name + ".png", size)

static func _circle(c: Control, size: float, center: Vector2, radius: float, color: Color) -> void:
	var points := []
	for i in range(16):
		points.append(center + Vector2.from_angle(TAU * i / 16.0) * radius)
	_poly(c, size, points, color)

# Tlo ekranow menu (wybrane w ankiecie); null, dopoki nie ma grafiki.
static func background(screen_size: Vector2) -> TextureRect:
	var icon := _texture_icon(BACKGROUND_TEXTURE, screen_size.x)
	if icon != null:
		icon.size = screen_size
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	return icon

# Tla ekranow w czterech grupach: menu, ogrod, plansza walki ("yard") i gry
# edukacyjne ("leaves"). Gradient jest zawsze; jesli istnieje rysunek, kladzie
# sie na nim, a "shade" przyciemnia go pod bialymi napisami.
const SCREEN_BACKGROUNDS := {
	"menu": {"top": Color("1f5d3a"), "bottom": Color("0f3b2a"), "texture": BACKGROUND_TEXTURE, "shade": 0.4},
	"garden": {"top": Color("3f7f33"), "bottom": Color("28592a"), "texture": "", "shade": 0.0},
	"yard": {"top": Color("7a5c3a"), "bottom": Color("4f3a22"), "texture": "res://assets/sprites/ui/bg_yard.png", "shade": 0.25},
	"leaves": {"top": Color("2f7f6f"), "bottom": Color("1d5249"), "texture": "res://assets/sprites/ui/bg_leaves.png", "shade": 0.25},
}

static func screen_background(kind: String, screen_size: Vector2 = Vector2(1280, 720)) -> Control:
	var spec: Dictionary = SCREEN_BACKGROUNDS[kind]
	var root := Control.new()
	root.size = screen_size
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gradient := Gradient.new()
	gradient.set_color(0, spec["top"])
	gradient.set_color(1, spec["bottom"])
	var gradient_texture := GradientTexture2D.new()
	gradient_texture.gradient = gradient
	gradient_texture.fill_from = Vector2(0, 0)
	gradient_texture.fill_to = Vector2(0, 1)
	var fill := TextureRect.new()
	fill.texture = gradient_texture
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.stretch_mode = TextureRect.STRETCH_SCALE
	fill.size = screen_size
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fill)
	var path: String = spec["texture"]
	if path != "" and ResourceLoader.exists(path):
		var picture := TextureRect.new()
		picture.texture = load(path)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		picture.size = screen_size
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(picture)
		if spec["shade"] > 0.0:
			var shade := ColorRect.new()
			shade.color = Color(0, 0, 0, spec["shade"])
			shade.size = screen_size
			shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
			root.add_child(shade)
	return root

# Kosiarka stojaca przed domem w jednym rzedzie (kupowana za rubiny).
static func lawnmower(size: float) -> Control:
	var file := file_icon("lawnmower", size)
	if file != null:
		return file
	var c := _box(size)
	_line(c, size, [Vector2(0.62, 0.5), Vector2(0.9, 0.15)], Color(0.25, 0.25, 0.28), max(3.0, size * 0.07))
	_poly(c, size, [Vector2(0.1, 0.45), Vector2(0.7, 0.45), Vector2(0.78, 0.78), Vector2(0.1, 0.78)], Color(0.85, 0.15, 0.15))
	_poly(c, size, [Vector2(0.1, 0.45), Vector2(0.7, 0.45), Vector2(0.7, 0.55), Vector2(0.1, 0.55)], Color(1.0, 0.45, 0.4))
	_circle(c, size, Vector2(0.28, 0.82), 0.12, Color(0.15, 0.15, 0.17))
	_circle(c, size, Vector2(0.66, 0.82), 0.12, Color(0.15, 0.15, 0.17))
	_poly(c, size, [Vector2(0.02, 0.7), Vector2(0.12, 0.62), Vector2(0.12, 0.78), Vector2(0.02, 0.78)], Color(0.7, 0.7, 0.75))
	return c

# Lopata do wykopywania roslin (zamiast "X" w trybie usuwania, notatki 2026-11-28).
static func shovel(size: float) -> Control:
	var file := file_icon("shovel", size)
	if file != null:
		return file
	var c := _box(size)
	_line(c, size, [Vector2(0.78, 0.12), Vector2(0.45, 0.55)], Color(0.55, 0.35, 0.18), max(3.0, size * 0.09))
	_line(c, size, [Vector2(0.7, 0.08), Vector2(0.88, 0.2)], Color(0.45, 0.28, 0.14), max(3.0, size * 0.09))
	_poly(c, size, [Vector2(0.4, 0.48), Vector2(0.54, 0.62), Vector2(0.3, 0.9), Vector2(0.12, 0.88), Vector2(0.14, 0.7)], Color(0.7, 0.72, 0.76))
	_poly(c, size, [Vector2(0.4, 0.48), Vector2(0.47, 0.55), Vector2(0.22, 0.85), Vector2(0.14, 0.82)], Color(0.85, 0.87, 0.9))
	return c

# Drzewko Zycia (dodatek Ochrona drzewka).
static func tree(size: float) -> Control:
	var file := file_icon("tree_of_life", size)
	if file != null:
		return file
	var c := _box(size)
	_poly(c, size, [Vector2(0.42, 0.95), Vector2(0.58, 0.95), Vector2(0.56, 0.55), Vector2(0.44, 0.55)], Color(0.5, 0.32, 0.15))
	_circle(c, size, Vector2(0.5, 0.36), 0.32, Color(0.25, 0.65, 0.25))
	_circle(c, size, Vector2(0.36, 0.42), 0.18, Color(0.3, 0.75, 0.3))
	_circle(c, size, Vector2(0.64, 0.42), 0.18, Color(0.3, 0.75, 0.3))
	_circle(c, size, Vector2(0.42, 0.3), 0.05, Color(1.0, 0.5, 0.6))
	_circle(c, size, Vector2(0.6, 0.24), 0.05, Color(1.0, 0.5, 0.6))
	return c

# Klatka ze smieci (dodatek Uwolnij zwierzatka).
static func cage(size: float) -> Control:
	var file := file_icon("cage", size)
	if file != null:
		return file
	var c := _box(size)
	var bar := Color(0.45, 0.45, 0.5)
	_poly(c, size, [Vector2(0.06, 0.1), Vector2(0.94, 0.1), Vector2(0.94, 0.2), Vector2(0.06, 0.2)], bar)
	_poly(c, size, [Vector2(0.06, 0.86), Vector2(0.94, 0.86), Vector2(0.94, 0.96), Vector2(0.06, 0.96)], bar)
	for x in [0.1, 0.32, 0.54, 0.76]:
		_poly(c, size, [Vector2(x, 0.2), Vector2(x + 0.06, 0.2), Vector2(x + 0.06, 0.86), Vector2(x, 0.86)], bar)
	return c

# Zwierzatka z klatek: jez, ptaszek, zabka, motyl.
static func animal(kind: String, size: float) -> Control:
	var file := file_icon("animal_" + kind, size)
	if file != null:
		return file
	var c := _box(size)
	match kind:
		"hedgehog":
			_poly(c, size, [Vector2(0.1, 0.8), Vector2(0.2, 0.4), Vector2(0.35, 0.3), Vector2(0.5, 0.2), Vector2(0.65, 0.3), Vector2(0.8, 0.4), Vector2(0.9, 0.8)], Color(0.4, 0.28, 0.18))
			_circle(c, size, Vector2(0.78, 0.66), 0.14, Color(0.85, 0.7, 0.5))
		"bird":
			_circle(c, size, Vector2(0.45, 0.55), 0.3, Color(0.35, 0.6, 0.95))
			_poly(c, size, [Vector2(0.72, 0.5), Vector2(0.95, 0.56), Vector2(0.72, 0.62)], Color(1.0, 0.75, 0.2))
		"frog":
			_circle(c, size, Vector2(0.5, 0.62), 0.32, Color(0.3, 0.75, 0.3))
			_circle(c, size, Vector2(0.32, 0.32), 0.12, Color(0.3, 0.75, 0.3))
			_circle(c, size, Vector2(0.68, 0.32), 0.12, Color(0.3, 0.75, 0.3))
		_:
			_poly(c, size, [Vector2(0.5, 0.5), Vector2(0.1, 0.15), Vector2(0.05, 0.55)], Color(0.95, 0.5, 0.8))
			_poly(c, size, [Vector2(0.5, 0.5), Vector2(0.9, 0.15), Vector2(0.95, 0.55)], Color(0.95, 0.5, 0.8))
			_poly(c, size, [Vector2(0.5, 0.5), Vector2(0.2, 0.85), Vector2(0.42, 0.9)], Color(0.7, 0.4, 0.95))
			_poly(c, size, [Vector2(0.5, 0.5), Vector2(0.8, 0.85), Vector2(0.58, 0.9)], Color(0.7, 0.4, 0.95))
	return c

# Nasionko (dodatek Zbieracz nasion).
static func seed_icon(size: float) -> Control:
	var file := file_icon("seed", size)
	if file != null:
		return file
	var c := _box(size)
	_poly(c, size, [Vector2(0.5, 0.08), Vector2(0.8, 0.45), Vector2(0.7, 0.85), Vector2(0.5, 0.95), Vector2(0.3, 0.85), Vector2(0.2, 0.45)], Color(0.65, 0.42, 0.18))
	_poly(c, size, [Vector2(0.5, 0.2), Vector2(0.58, 0.45), Vector2(0.5, 0.8), Vector2(0.42, 0.45)], Color(0.8, 0.6, 0.3))
	return c

# Zebatka (ustawienia, jezyk).
static func gear(size: float) -> Control:
	var file := file_icon("settings_gear", size)
	if file != null:
		return file
	var c := _box(size)
	var color := Color(0.85, 0.85, 0.9)
	for i in range(8):
		var dir := Vector2.from_angle(TAU * i / 8.0)
		var side := dir.orthogonal() * 0.08
		_poly(c, size, [Vector2(0.5, 0.5) + dir * 0.2 - side, Vector2(0.5, 0.5) + dir * 0.46 - side, Vector2(0.5, 0.5) + dir * 0.46 + side, Vector2(0.5, 0.5) + dir * 0.2 + side], color)
	_circle(c, size, Vector2(0.5, 0.5), 0.32, color)
	_circle(c, size, Vector2(0.5, 0.5), 0.13, Color(0.3, 0.45, 0.25))
	return c

# Dodatki: prezent z kokarda.
static func addon(size: float) -> Control:
	var file := file_icon("addon_gift", size)
	if file != null:
		return file
	var c := _box(size)
	_poly(c, size, [Vector2(0.12, 0.4), Vector2(0.88, 0.4), Vector2(0.88, 0.92), Vector2(0.12, 0.92)], Color(0.9, 0.3, 0.45))
	_poly(c, size, [Vector2(0.06, 0.28), Vector2(0.94, 0.28), Vector2(0.94, 0.42), Vector2(0.06, 0.42)], Color(0.95, 0.4, 0.55))
	_poly(c, size, [Vector2(0.44, 0.28), Vector2(0.56, 0.28), Vector2(0.56, 0.92), Vector2(0.44, 0.92)], Color(0.98, 0.85, 0.2))
	_poly(c, size, [Vector2(0.5, 0.28), Vector2(0.28, 0.08), Vector2(0.22, 0.24)], Color(0.98, 0.85, 0.2))
	_poly(c, size, [Vector2(0.5, 0.28), Vector2(0.72, 0.08), Vector2(0.78, 0.24)], Color(0.98, 0.85, 0.2))
	return c

# Gry edukacyjne: kolorowe pojemniki na smieci.
static func education(size: float) -> Control:
	var file := file_icon("education_bins", size)
	if file != null:
		return file
	var c := _box(size)
	var colors := [Color(0.98, 0.85, 0.15), Color(0.2, 0.45, 0.95), Color(0.2, 0.7, 0.3)]
	for i in range(3):
		var x := 0.06 + i * 0.31
		_poly(c, size, [Vector2(x, 0.3), Vector2(x + 0.26, 0.3), Vector2(x + 0.23, 0.9), Vector2(x + 0.03, 0.9)], colors[i])
		_poly(c, size, [Vector2(x - 0.02, 0.22), Vector2(x + 0.28, 0.22), Vector2(x + 0.28, 0.3), Vector2(x - 0.02, 0.3)], colors[i].darkened(0.25))
	return c

# Gra z innym graczem: dwie roslinki (wspolpraca) albo roslinki naprzeciw (rywalizacja).
static func multiplayer_icon(size: float, duel := false) -> Control:
	var file := file_icon("mode_duel" if duel else "mode_coop", size)
	if file != null:
		return file
	var c := _box(size)
	var left := plant_icon(0, size * 0.55)
	left.position = Vector2(0.02, 0.3) * size
	c.add_child(left)
	var right := plant_icon(1, size * 0.55)
	right.position = Vector2(0.43, 0.3) * size
	if duel:
		right.flip_h = true
		_poly(c, size, [Vector2(0.45, 0.05), Vector2(0.55, 0.05), Vector2(0.52, 0.3), Vector2(0.48, 0.3)], Color(0.95, 0.3, 0.25))
	else:
		_circle(c, size, Vector2(0.5, 0.15), 0.1, Color(0.95, 0.4, 0.5))
	c.add_child(right)
	return c

# Strzalka przewodnika wskazujaca w dol.
static func guide_arrow(size: float) -> Control:
	var file := file_icon("guide_arrow", size)
	if file != null:
		return file
	var c := _box(size)
	_poly(c, size, [Vector2(0.35, 0.05), Vector2(0.65, 0.05), Vector2(0.65, 0.5), Vector2(0.88, 0.5), Vector2(0.5, 0.95), Vector2(0.12, 0.5), Vector2(0.35, 0.5)], Color(1.0, 0.85, 0.15))
	return c

# Klodka (ikonka rosliny, ktorej gracz jeszcze nie odblokowal).
static func padlock(size: float) -> Control:
	var file_icon := _texture_icon(PADLOCK_TEXTURE, size)
	if file_icon != null:
		return file_icon
	var c := _box(size)
	_line(c, size, [Vector2(0.3, 0.46), Vector2(0.3, 0.28), Vector2(0.4, 0.14), Vector2(0.6, 0.14),
		Vector2(0.7, 0.28), Vector2(0.7, 0.46)], Color(0.3, 0.3, 0.32), max(3.0, size * 0.09))
	_poly(c, size, [Vector2(0.16, 0.44), Vector2(0.84, 0.44), Vector2(0.84, 0.92), Vector2(0.16, 0.92)], Color(0.85, 0.65, 0.2))
	_poly(c, size, [Vector2(0.44, 0.58), Vector2(0.56, 0.58), Vector2(0.56, 0.78), Vector2(0.44, 0.78)], Color(0.3, 0.22, 0.1))
	return c

# --- Wydarzenia 1.3.0: slimak (Atak z dwoch stron), golab i paczka (Ogrodowa poczta).
# Opcjonalne pliki: ui/snail.png (patrzy w prawo), ui/pigeon.png
# (patrzy w prawo, odbijany - golab leci w lewo), ui/parcel.png. Bez nich rysowane zastepstwa. ---
# facing_right: slimak idzie w prawo (plik odbijany, rysunek lustrzany).
static func snail(size: float, facing_right := false) -> Control:
	var file := file_icon("snail", size)
	if file != null:
		# ui/snail.png patrzy w prawo, wiec odbijamy go tylko dla slimaka patrzacego w lewo.
		file.flip_h = not facing_right
		return file
	var c := _box(size)
	var sx := -1.0 if facing_right else 1.0
	var shell := Color(0.72, 0.5, 0.25)
	var body := Color(0.78, 0.74, 0.5)
	# punkty rysowane dla slimaka patrzacego w lewo; x lustrzane wokol 0.5, gdy w prawo
	var fx := func(x: float) -> float: return 0.5 + (x - 0.5) * sx
	_poly(c, size, [Vector2(fx.call(0.08), 0.78), Vector2(fx.call(0.14), 0.58), Vector2(fx.call(0.3), 0.56), Vector2(fx.call(0.95), 0.62), Vector2(fx.call(0.95), 0.86), Vector2(fx.call(0.08), 0.86)], body)
	_line(c, size, [Vector2(fx.call(0.16), 0.58), Vector2(fx.call(0.1), 0.38)], body, max(2.0, size * 0.05))
	_line(c, size, [Vector2(fx.call(0.26), 0.57), Vector2(fx.call(0.28), 0.36)], body, max(2.0, size * 0.05))
	_circle(c, size, Vector2(fx.call(0.1), 0.36), 0.045, Color(0.1, 0.1, 0.1))
	_circle(c, size, Vector2(fx.call(0.28), 0.34), 0.045, Color(0.1, 0.1, 0.1))
	_circle(c, size, Vector2(fx.call(0.62), 0.5), 0.3, shell)
	_circle(c, size, Vector2(fx.call(0.62), 0.5), 0.2, shell.lightened(0.18))
	_circle(c, size, Vector2(fx.call(0.62), 0.5), 0.1, shell.darkened(0.2))
	return c

# Golab leci w lewo (nad plansza w strone domu). ui/pigeon.png patrzy w prawo,
# wiec odbijamy go, zeby nie lecial tylem (notatki autorki, 2026-12-20).
static func pigeon(size: float) -> Control:
	var file := file_icon("pigeon", size)
	if file != null:
		file.flip_h = true
		return file
	var c := _box(size)
	var grey := Color(0.62, 0.64, 0.7)
	_poly(c, size, [Vector2(0.95, 0.4), Vector2(0.7, 0.45), Vector2(0.9, 0.62)], grey.darkened(0.15))
	_circle(c, size, Vector2(0.55, 0.55), 0.3, grey)
	_circle(c, size, Vector2(0.28, 0.38), 0.17, grey.lightened(0.1))
	_poly(c, size, [Vector2(0.12, 0.35), Vector2(0.0, 0.4), Vector2(0.12, 0.44)], Color(1.0, 0.7, 0.2))
	_circle(c, size, Vector2(0.25, 0.34), 0.03, Color(0.1, 0.1, 0.1))
	_poly(c, size, [Vector2(0.4, 0.5), Vector2(0.75, 0.3), Vector2(0.7, 0.62)], grey.darkened(0.25))
	return c

static func parcel(size: float) -> Control:
	var file := file_icon("parcel", size)
	if file != null:
		return file
	var c := _box(size)
	var cardboard := Color(0.76, 0.56, 0.3)
	_poly(c, size, [Vector2(0.1, 0.25), Vector2(0.9, 0.25), Vector2(0.9, 0.9), Vector2(0.1, 0.9)], cardboard)
	_poly(c, size, [Vector2(0.1, 0.25), Vector2(0.9, 0.25), Vector2(0.9, 0.4), Vector2(0.1, 0.4)], cardboard.lightened(0.15))
	_poly(c, size, [Vector2(0.44, 0.25), Vector2(0.56, 0.25), Vector2(0.56, 0.9), Vector2(0.44, 0.9)], Color(0.95, 0.85, 0.35))
	_circle(c, size, Vector2(0.5, 0.2), 0.1, Color(0.85, 0.25, 0.3))
	return c

# --- Wyzwanie sezonowe (1.3.0): ikona wyzwania, 12 ikon miesiecy i znaczki zasad.
# Opcjonalne pliki ui/<nazwa>.png (seasonal_challenge, month_1..month_12, snow_cover,
# puddle, falling_star, firefly, pumpkin_flash, snowball, disguise_mask, fortune_ball);
# bez nich rysunki zastepcze w kodzie. ---
const MONTH_COLORS := [
	Color(0.7, 0.85, 1.0), Color(0.95, 0.5, 0.65), Color(0.55, 0.8, 0.9), Color(0.55, 0.8, 0.35),
	Color(0.4, 0.8, 0.5), Color(0.2, 0.2, 0.55), Color(1.0, 0.75, 0.2), Color(0.9, 0.45, 0.85),
	Color(0.9, 0.6, 0.25), Color(0.95, 0.5, 0.1), Color(0.6, 0.45, 0.8), Color(0.85, 0.2, 0.25),
]

static func seasonal_icon(name: String, size: float) -> Control:
	var file := file_icon(name, size)
	if file != null:
		return file
	var c := _box(size)
	if name.begins_with("month_"):
		var month := clampi(name.substr(6).to_int(), 1, 12)
		var color: Color = MONTH_COLORS[month - 1]
		_poly(c, size, [Vector2(0.08, 0.16), Vector2(0.92, 0.16), Vector2(0.92, 0.92), Vector2(0.08, 0.92)], color.darkened(0.35))
		_poly(c, size, [Vector2(0.08, 0.16), Vector2(0.92, 0.16), Vector2(0.92, 0.34), Vector2(0.08, 0.34)], color)
		_circle(c, size, Vector2(0.28, 0.12), 0.06, Color(0.95, 0.95, 0.95))
		_circle(c, size, Vector2(0.72, 0.12), 0.06, Color(0.95, 0.95, 0.95))
		_circle(c, size, Vector2(0.5, 0.64), 0.2, color.lightened(0.3))
		_circle(c, size, Vector2(0.5, 0.64), 0.09, color)
		return c
	match name:
		"seasonal_challenge":
			_poly(c, size, [Vector2(0.1, 0.18), Vector2(0.9, 0.18), Vector2(0.9, 0.92), Vector2(0.1, 0.92)], Color(0.9, 0.9, 0.82))
			_poly(c, size, [Vector2(0.1, 0.18), Vector2(0.9, 0.18), Vector2(0.9, 0.36), Vector2(0.1, 0.36)], Color(0.85, 0.3, 0.3))
			_circle(c, size, Vector2(0.5, 0.64), 0.2, Color(0.55, 0.8, 0.35))
			_circle(c, size, Vector2(0.5, 0.64), 0.09, Color(1.0, 0.85, 0.2))
		"snow_cover":
			_circle(c, size, Vector2(0.5, 0.62), 0.38, Color(0.92, 0.96, 1.0))
			_circle(c, size, Vector2(0.3, 0.52), 0.22, Color(1, 1, 1))
			_circle(c, size, Vector2(0.68, 0.5), 0.2, Color(1, 1, 1))
		"puddle":
			_circle(c, size, Vector2(0.5, 0.62), 0.4, Color(0.3, 0.55, 0.9, 0.85))
			_circle(c, size, Vector2(0.4, 0.55), 0.16, Color(0.6, 0.8, 1.0, 0.9))
		"falling_star":
			_line(c, size, [Vector2(0.1, 0.1), Vector2(0.5, 0.5)], Color(1.0, 0.9, 0.4, 0.7), size * 0.08)
			var star_pts := []
			for i in range(10):
				var r := 0.34 if i % 2 == 0 else 0.15
				star_pts.append(Vector2(0.6, 0.6) + Vector2.from_angle(TAU * i / 10.0 - PI / 2.0) * r)
			_poly(c, size, star_pts, Color(1.0, 0.85, 0.2))
		"firefly":
			_circle(c, size, Vector2(0.5, 0.5), 0.4, Color(1.0, 1.0, 0.4, 0.3))
			_circle(c, size, Vector2(0.5, 0.5), 0.2, Color(1.0, 1.0, 0.5))
			_circle(c, size, Vector2(0.5, 0.5), 0.1, Color(1.0, 0.95, 0.8))
		"pumpkin_flash":
			_circle(c, size, Vector2(0.5, 0.58), 0.36, Color(1.0, 0.6, 0.15))
			_poly(c, size, [Vector2(0.35, 0.5), Vector2(0.45, 0.5), Vector2(0.4, 0.62)], Color(1.0, 0.95, 0.4))
			_poly(c, size, [Vector2(0.55, 0.5), Vector2(0.65, 0.5), Vector2(0.6, 0.62)], Color(1.0, 0.95, 0.4))
			_poly(c, size, [Vector2(0.4, 0.7), Vector2(0.6, 0.7), Vector2(0.5, 0.78)], Color(1.0, 0.95, 0.4))
			_poly(c, size, [Vector2(0.47, 0.14), Vector2(0.53, 0.14), Vector2(0.53, 0.26), Vector2(0.47, 0.26)], Color(0.3, 0.6, 0.25))
		"snowball":
			_circle(c, size, Vector2(0.5, 0.5), 0.36, Color(0.75, 0.85, 0.98))
			_circle(c, size, Vector2(0.46, 0.46), 0.3, Color(1, 1, 1))
		"disguise_mask":
			_poly(c, size, [Vector2(0.1, 0.25), Vector2(0.9, 0.25), Vector2(0.82, 0.62), Vector2(0.6, 0.8), Vector2(0.4, 0.8), Vector2(0.18, 0.62)], Color(0.55, 0.3, 0.7))
			_circle(c, size, Vector2(0.33, 0.45), 0.09, Color(1, 1, 1))
			_circle(c, size, Vector2(0.67, 0.45), 0.09, Color(1, 1, 1))
		"fortune_ball":
			_circle(c, size, Vector2(0.5, 0.45), 0.36, Color(0.5, 0.45, 0.85))
			_circle(c, size, Vector2(0.4, 0.34), 0.12, Color(0.85, 0.85, 1.0, 0.8))
			_poly(c, size, [Vector2(0.25, 0.78), Vector2(0.75, 0.78), Vector2(0.85, 0.92), Vector2(0.15, 0.92)], Color(0.45, 0.3, 0.2))
		_:
			_circle(c, size, Vector2(0.5, 0.5), 0.4, Color(0.8, 0.8, 0.8))
	return c
