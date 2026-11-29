class_name MixRules
extends RefCounted

# Miksowanie wydarzen (6.3): laczy zasady dwoch wydarzen w jeden slownik, ktory
# main.gd i addon_modes.gd czytaja jak zwykle wydarzenie. Niektore pary wykluczaja
# sie calkowicie (INCOMPATIBLE); dla pozostalych merged() daje "spojna wersje".
#
# Zasady laczenia:
#   - sadzenie: jesli ktores jest "belt", mix tez jest "belt"; Zagadka nie miksuje sie wcale
#   - mnozniki enemy_hp / enemy_speed / enemy_count: mnozone, z limitami
#   - final_rubies: suma, najwyzej MAX_FINAL_RUBIES
#   - pozostale flagi: suma (oba tryby naraz)
#   - trudnosc etapow nizsza o jeden stopien (EventData.level_idx)
#   - pomoce: kazdy skladnik ma swoja ("helps"), kupowane osobno
const CAP_HP := 3.0
const CAP_SPEED := 2.0
const CAP_COUNT := 2.0
const MAX_FINAL_RUBIES := 3
const ID_PREFIX := "mix:"

# Pary, ktore sie wykluczaja (id wydarzen z EventData.ROTATION). Lewa strona kazdego
# wiersza wyklucza sie z kazda z prawej (wg tabeli w planie, punkt 6.3).
const INCOMPATIBLE := [
	# Taśma roślin / z podglądem: bez wody i bez własnej talii
	[["plant_belt", "belt_preview"], ["forced_deck", "single_plant", "sky_drops", "vanishing_drops", "seeds", "plant_belt", "belt_preview"]],
	# Zasłony widoku
	[["night"], ["fog", "invisible"]],
	[["fog"], ["invisible"]],
	# Boss za bossem: brak zwykłych fal
	[["boss_rush"], ["cleanup", "no_losses", "narrow", "pile_after_pile", "coin_hunt", "relay", "swarm"]],
	# Różne warunki wygranej
	[["race"], ["cleanup", "coin_hunt", "tree"]],
	[["tree"], ["river", "relay", "narrow"]],
	[["animals"], ["relay"]],
	# Talie
	[["forced_deck"], ["single_plant"]],
	[["single_plant"], ["seeds", "relay"]],
	# Układ planszy
	[["conveyor"], ["transplant", "mirror"]],
	[["transplant"], ["mirror"]],
	# Zmiany pogody
	[["storm"], ["shade", "seasons"]],
	[["seasons"], ["shade"]],
	[["invisible"], ["two_sides"]],
	[["treasures"], ["post"]],
	# Slimaki wchodza od strony domu i jedza rosliny od tylu: z Drzewkiem, Zadnymi stratami i Olbrzymami (3x HP slimakow)
	# bot przegrywa juz etap 1 (balans, Etap 9)
	[["two_sides"], ["tree", "no_losses", "giants"]],
]

# Dopisane przy implementacji (sprawdzone testem tests/MixSmoke.tscn): wydarzenia
# z tasma (sadzenie "belt") nie maja wody ani talii, wiec nie lacza sie z tym, co ich
# wymaga (kolejne kolumny: tasma, wymagane). Sa tez inne pary, w ktorych jedno
# wydarzenie zabiera to, czego drugie potrzebuje. Wszystkie ponizej wypisuje test.
const BELT_EVENTS := ["plant_belt", "fog", "cleanup", "fast", "race", "crazy_fertilizer", "belt_preview"]
# Olbrzym wybiera roslinke z talii, a Rzeka kosztuje kladki w kroplach - na tasmie nie ma ani talii, ani kropel.
const BELT_CONFLICTS := ["forced_deck", "single_plant", "sky_drops", "vanishing_drops", "seeds", "giant", "river"]
const EXTRA_INCOMPATIBLE := [
	# Krople z nieba zabieraja Kaktusy, a Narzucona talia i Jedna roslinka zawsze je daja.
	[["sky_drops"], ["forced_deck", "single_plant"]],
]

static var _blocked := {}

static func _ensure() -> void:
	if not _blocked.is_empty():
		return
	for row in INCOMPATIBLE + EXTRA_INCOMPATIBLE:
		for a in row[0]:
			for b in row[1]:
				_blocked[_key(a, b)] = true
	for a in BELT_EVENTS:
		for b in BELT_CONFLICTS:
			_blocked[_key(a, b)] = true

static func _key(a: String, b: String) -> String:
	return a + "|" + b if a < b else b + "|" + a

# Klucz pary zagranej w miksowaniu: id w kolejnosci alfabetycznej, "a+b".
static func pair_key(a: String, b: String) -> String:
	return a + "+" + b if a < b else b + "+" + a

static func compatible(a: String, b: String) -> bool:
	if a == b:
		return false
	_ensure()
	if EventData.rules_of(a).has("puzzle") or EventData.rules_of(b).has("puzzle"):
		return false
	return not _blocked.has(_key(a, b))

# Wszystkie zgodne pary z listy id (kazda raz, w kolejnosci listy).
static func compatible_pairs(ids: Array) -> Array:
	var pairs := []
	for i in range(ids.size()):
		for j in range(i + 1, ids.size()):
			if compatible(ids[i], ids[j]):
				pairs.append([ids[i], ids[j]])
	return pairs

# Id wydarzenia z miksu ("mix:a+b") -> [a, b]; pusta lista dla zwyklego id.
static func ids_of(mix_id: String) -> Array:
	if not mix_id.begins_with(ID_PREFIX):
		return []
	return Array(mix_id.substr(ID_PREFIX.length()).split("+"))

static func mix_id(a: String, b: String) -> String:
	var first := EventData.index_of(a) <= EventData.index_of(b)
	return ID_PREFIX + (a + "+" + b if first else b + "+" + a)

# Zasady polaczonych wydarzen a i b (puste, gdy para jest niezgodna).
static func merged(a_id: String, b_id: String) -> Dictionary:
	if not compatible(a_id, b_id):
		return {}
	if EventData.index_of(a_id) > EventData.index_of(b_id):
		var swap := a_id
		a_id = b_id
		b_id = swap
	var sources := [EventData.rules_of(a_id), EventData.rules_of(b_id)]
	var out := {}
	var helps := []
	for src in sources:
		for key in src.keys():
			if ["id", "name", "description", "help", "planting"].has(key):
				continue
			if not out.has(key):
				out[key] = _copy(src[key])
			else:
				out[key] = _combine(key, out[key], src[key])
		if src.has("help"):
			var help: Dictionary = src["help"]
			helps.append({"id": src["id"], "type": help["type"], "cost": help["cost"]})
	for key in ["enemy_hp", "enemy_speed", "enemy_count"]:
		if out.has(key):
			out[key] = minf(out[key], {"enemy_hp": CAP_HP, "enemy_speed": CAP_SPEED, "enemy_count": CAP_COUNT}[key])
	if out.has("final_rubies"):
		out["final_rubies"] = mini(int(out["final_rubies"]), MAX_FINAL_RUBIES)
	out["planting"] = "belt" if sources[0]["planting"] == "belt" or sources[1]["planting"] == "belt" else "standard"
	out["id"] = mix_id(a_id, b_id)
	out["mix"] = true
	out["mix_ids"] = [a_id, b_id]
	out["helps"] = helps
	return out

static func _copy(value):
	if value is Array or value is Dictionary:
		return value.duplicate(true)
	return value

static func _combine(key: String, left, right):
	if ["enemy_hp", "enemy_speed", "enemy_count"].has(key):
		return float(left) * float(right)
	if key == "final_rubies":
		return int(left) + int(right)
	if left is bool:
		return left or right
	if left is Array and right is Array:
		var union: Array = left.duplicate()
		for v in right:
			if not union.has(v):
				union.append(v)
		return union
	if (left is int or left is float) and (right is int or right is float):
		return maxf(left, right) if left is float or right is float else maxi(left, right)
	return left
