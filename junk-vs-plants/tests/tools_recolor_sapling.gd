extends SceneTree

# Jednorazowe narzedzie: przesuwa barwe sadzonki na zielen Pokrzywy.
# Przemalowuje tylko fioletowe piksele (ziemia zostaje brazowa). Uruchomienie: godot --headless --script tests/tools_recolor_sapling.gd
const FILES := ["res://assets/sprites/ui/sapling.png", "res://assets/sprites/ui/garden_stage_1.png", "res://assets/sprites/ui/garden_stage_2.png"]
const NETTLE := "res://assets/sprites/plants/nettle.png"

func _init() -> void:
	var nettle := Image.load_from_file(ProjectSettings.globalize_path(NETTLE))
	# Srednia barwa zielonych pikseli pokrzywy.
	var sum_x := 0.0
	var sum_y := 0.0
	var n := 0
	var sat_sum := 0.0
	for y in nettle.get_height():
		for x in nettle.get_width():
			var c := nettle.get_pixel(x, y)
			if c.a > 0.5 and c.s > 0.3 and c.v > 0.25:
				sum_x += cos(c.h * TAU)
				sum_y += sin(c.h * TAU)
				sat_sum += c.s
				n += 1
	var target_h := fposmod(atan2(sum_y, sum_x) / TAU, 1.0)
	print("nettle hue=", target_h, " px=", n)
	for f in FILES:
		var path := ProjectSettings.globalize_path(f)
		var img := Image.load_from_file(path)
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a > 0.0 and c.s > 0.04 and c.h > 0.62 and c.h <= 1.0:
					c.h = target_h
					img.set_pixel(x, y, c)
		img.save_png(path)
		print("saved ", path)
	quit()
