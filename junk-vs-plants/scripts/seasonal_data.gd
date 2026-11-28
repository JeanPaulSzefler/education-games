class_name SeasonalData
extends RefCounted

# Wyzwanie sezonowe (plan 5.1-5.3): w kazdym miesiacu kalendarzowym jedno wyzwanie,
# 5 etapow walki z zasada miesiaca (plansza: SeasonalModes). Etapy otwieraja sie po
# kolei, etap 5 daje roslinke miesiaca (PlantData, "season_month") na reszte miesiaca.
# Teksty: "seasonal_m<N>" (nazwa), "seasonal_m<N>_desc" (opis), "seasonal_m<N>_help"
# (pomoc) w scripts/i18n/v13_seasonal.gd. Miesiac w zapisie to rok*12 + miesiac (1-12).

# Poziom sciezki (indeks w LevelData.LEVELS) bedacy trudnoscia kazdego etapu.
const STAGE_LEVELS := [15, 22, 30, 38, 46]
const STAGE_COUNT := 5
# Od ilu ukonczonych poziomow sciezki przycisk jest dostepny.
const MIN_PATH_LEVEL := 10
# Etapy 1-4 przy pierwszym przejsciu: z tym prawdopodobienstwem jedna z malych nagrod.
const SMALL_REWARD_CHANCE := 0.5
const SMALL_REWARDS := [{"saplings": 1}, {"moves": 1}, {"coins": 20}]
const HELP_COST := 40

# Zasady miesiecy. Klucze zasad czyta SeasonalModes (plansza) i main.gd ("darkness",
# "no_wave_overlap", "enemy_count"...). "help" - pomoc za roslimonety przed etapem.
const MONTHS := {
	1: {"snow": {"every": 25.0, "count": 3, "duration": 10.0}, "help": "snow_umbrella"},
	2: {"pairs": true, "help": "heart"},
	3: {"puddles": {"every": 20.0, "duration": 15.0}, "help": "sand"},
	4: {"earth_day": true, "help": "vines_start"},
	5: {"double_waves": true, "no_wave_overlap": true, "enemy_count": 1.2, "help": "start_water_100"},
	6: {"darkness": true, "fireflies": {"every": 6.0, "duration": 4.0}, "help": "lantern"},
	7: {"heat": {"cactus_factor": 0.5, "drop_every": 15.0}, "help": "watering_can"},
	8: {"falling_stars": {"min": 10.0, "max": 15.0, "life": 5.0, "value": 30}, "help": "star_magnet"},
	9: {"bell": {"every": 30.0}, "help": "bell"},
	10: {"disguise": {"share": 0.6}, "help": "flashlight"},
	11: {"fortune": true, "help": "good_fortune"},
	12: {"snowballs": {"share": 0.25, "every": 5.0, "range": 3, "stun": 3.0}, "help": "gloves"},
}

# Zasady etapow miesiaca w formie slownika "wydarzenia" (jak EventData.ROTATION):
# main.gd traktuje je jak zasady wydarzenia ("planting", "help" itd.).
static func rules(month: int) -> Dictionary:
	var data: Dictionary = MONTHS[clampi(month, 1, 12)]
	var result := {
		"id": "seasonal_%d" % clampi(month, 1, 12), "planting": "standard",
		"seasonal_month": clampi(month, 1, 12),
		"help": {"type": data["help"], "cost": HELP_COST, "text": ""},
	}
	for key in data.keys():
		if key != "help":
			result[key] = data[key]
	return result

static func month_name(month: int) -> String:
	return Lang.t("seasonal_m%d" % month)

static func month_desc(month: int) -> String:
	return Lang.t("seasonal_m%d_desc" % month)

static func month_help(month: int) -> String:
	return Lang.t("seasonal_m%d_help" % month)

static func plant_of(month: int) -> int:
	return PlantData.seasonal_of_month(month)

# --- Czas (kalendarz telefonu) ---
static func ym_of(year: int, month: int) -> int:
	return year * 12 + month

static func month_of(ym: int) -> int:
	return (ym - 1) % 12 + 1

static func year_of(ym: int) -> int:
	return (ym - 1) / 12

static func current_ym() -> int:
	var now := Time.get_datetime_dict_from_system()
	return ym_of(int(now["year"]), int(now["month"]))

static func days_in_month(year: int, month: int) -> int:
	if month == 2:
		var leap: bool = (year % 4 == 0 and year % 100 != 0) or year % 400 == 0
		return 29 if leap else 28
	return 30 if [4, 6, 9, 11].has(month) else 31

# Ile dni zostalo do konca biezacego miesiaca kalendarzowego (dzis wlacznie).
static func days_left() -> int:
	var now := Time.get_datetime_dict_from_system()
	return days_in_month(int(now["year"]), int(now["month"])) - int(now["day"]) + 1

# Losowa mala nagroda za etapy 1-4 (albo pusty slownik: tym razem nic).
static func roll_small_reward() -> Dictionary:
	if randf() >= SMALL_REWARD_CHANCE:
		return {}
	return SMALL_REWARDS[randi() % SMALL_REWARDS.size()].duplicate()
