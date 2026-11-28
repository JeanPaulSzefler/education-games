extends Node

# Kontrola wersji 1.3.0: wczytuje kazdy skrypt i scene projektu i wypisuje te,
# ktorych nie da sie zaladowac (bledy skladni, brakujace pliki). Uruchamianie:
#   bash tests/check.sh  (uruchamia scene tests/CheckAll.tscn z autoloadami)
# Kod wyjscia 0 = wszystko w porzadku.

var failures := 0

func _ready() -> void:
	_scan("res://scripts", ".gd")
	_scan("res://scenes", ".tscn")
	print("CHECK DONE, failures: %d" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _scan(dir_path: String, ext: String) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for sub in dir.get_directories():
		_scan(dir_path + "/" + sub, ext)
	for file in dir.get_files():
		if not file.ends_with(ext):
			continue
		var path := dir_path + "/" + file
		var res = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
		if res == null:
			failures += 1
			print("FAIL: " + path)
		elif res is PackedScene and not (res as PackedScene).can_instantiate():
			failures += 1
			print("FAIL (scene): " + path)
