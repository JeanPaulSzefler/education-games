class_name EventData
extends RefCounted

# Wydarzenia czasowe: kazde trwa DURATION_DAYS dni, potem znika razem z
# postepami gracza i zastepuje je nastepne z ROTATION. Czas liczy sie osobno
# dla kazdego konta, od pierwszego wejscia do gry, bo gra nie ma serwera.
# Kolejnosc i zasady zatwierdzone w ankiecie (WYDARZENIA.md).
#
# Pola zasad (wszystkie poza "planting" opcjonalne):
#   "planting"          "belt" (rosliny z tasmy, bez wody) albo "standard" (talia i krople)
#   "help"              pomoc kupowana przed etapem: {"type", "cost", "text"}
#   "banned_roles"      role roslin niedostepnych w talii
#   "enemy_hp", "enemy_speed", "enemy_count"  mnozniki wrogow
#   "narrow_rows"       jedyne rzedy, ktorymi ida wrogowie
#   "short_waves"       ile fal zostaje z poziomu
#   "boss_rush"         liczba kolejnych bossow na etap, zamiast zwyklych fal
#   "clean_piles"       kupki na start na etap; wygrywa ich zniszczenie
#   "final_rubies"      rubiny za pierwsze przejscie ostatniego etapu
#   "sky_drops", "darkness", "fog", "no_losses", "time_race", "coin_hunt",
#   "belt_preview", "forced_deck"  tryby opisane w main.gd i plant_select.gd
#   "fertilizer_every"  co tyle sekund sam pojawia sie nawoz, bez limitu
#   "shared_garden"     w tym wydarzeniu gracz moze wybrac sadzenie razem (ogrod)
#
# Tryby walki przeniesione z dodatkow (ich klucze zasad czyta AddonModes, a wydarzenie
# dziala dla nich tak samo jak dawniej dodatek): "seasons", "conveyor_rows", "storm",
# "river_row", "tree", "treasures", "swarm", "puzzle", "single_plant", "seeds",
# "transplant", "animals", "invisible", "giant" oraz nowe: "vanishing_drops",
# "pile_after_pile", "mirror", "two_sides", "post", "shade", "relay".
# Teksty wszystkich wydarzen: "event_<id>", "event_<id>_desc", "event_<id>_help"
# (scripts/i18n/*.gd, nowe w v13_events.gd).
const DURATION_DAYS := 5
# Miksowanie (6.1): w pierwszym przejsciu rotacji co MIX_EVERY-ty okres to miksowanie;
# po przejsciu wszystkich wydarzen cykl: MIX_CYCLE_MIXES okresow miksowania i 1 zwykly.
const MIX_EVERY := 6
const MIX_CYCLE_MIXES := 3
const REPLAY_SAPLINGS := 1
# Poziom sciezki (trudnosc) i sadzonki za pierwsze przejscie kazdego etapu; etapy
# 3 i 5 daja tez ruch do Roslinnych trojek (notatki 2026-11-03).
const STAGES := [
	{"level_idx": 1, "saplings": 2},
	{"level_idx": 5, "saplings": 2},
	{"level_idx": 11, "saplings": 3, "moves": 1},
	{"level_idx": 20, "saplings": 3},
	{"level_idx": 35, "saplings": 4, "moves": 1},
]
const BOSS_RUSH_HP_STEP := 0.25
# Lowy na roslimonety: progi sumy monet z calego wydarzenia i sadzonki za nie.
const HUNT_THRESHOLDS := [
	{"coins": 50, "saplings": 2},
	{"coins": 150, "saplings": 2},
	{"coins": 300, "saplings": 3},
	{"coins": 500, "saplings": 3},
	{"coins": 800, "saplings": 4},
]
const HUNT_DROP_CHANCE := 0.25
const HUNT_COIN_VALUE := 5
# Sadzenie razem: wspolny cel tygodnia (zbiory obojga) i nagroda dla kazdego,
# 2 razy wieksza niz w samotnym ogrodzie. Jedna sadzonka dziennie dla znajomego
# za darmo, kazda nastepna za GIFT_COST roslimonet.
const SHARED_GOAL_HARVESTS := 8
const SHARED_REWARD_SAPLINGS := 4
const GIFT_COST := 30

const ROTATION := [
	{
		"id": "plant_belt", "name": "Tasma roslin", "planting": "belt",
		"description": "Bez wody i bez Kaktusow. Roslinki same pojawiaja sie na pasku - tapnij i posadz.",
	},
	{
		"id": "sky_drops", "name": "Krople z nieba", "planting": "standard",
		"description": "Nie ma Kaktusow, ale krople same spadaja z gory, coraz rzadziej. Zbieraj je szybko!",
		"banned_roles": ["generator"], "sky_drops": true,
		"help": {"type": "start_water", "cost": 50, "text": "50 kropel na start"},
	},
	{
		"id": "night", "name": "Nocny ogrod", "planting": "standard",
		"description": "Ciemno! Widac tylko pola wokol roslin, a wrogow dopiero, gdy podejda blizej.",
		"darkness": true,
		"help": {"type": "lantern", "cost": 40, "text": "Latarnia rozswietla jeden rzad"},
	},
	{
		"id": "fog", "name": "Mgla", "planting": "belt",
		"description": "Prawa polowa planszy jest pod mgla, ktora co jakis czas rzednie. Przewiduj, skad przyjda wrogowie.",
		"fog": true,
		"help": {"type": "fog_blow", "cost": 30, "text": "Podmuch rozwiewa mgle na 10 s"},
	},
	{
		"id": "cleanup", "name": "Wielkie sprzatanie", "planting": "belt",
		"description": "Na planszy leza kupki smieci. Zniszcz je wszystkie, zeby wygrac.",
		"clean_piles": [3, 4, 5, 6, 7], "final_rubies": 1,
		"help": {"type": "belt_vines", "cost": 40, "text": "Dodatkowe Pnacza na start"},
	},
	{
		"id": "fast", "name": "Mali, ale szybcy", "planting": "belt",
		"description": "Wrogowie maja o polowe mniej zycia, ale ida dwa razy szybciej.",
		"enemy_hp": 0.5, "enemy_speed": 2.0,
		"help": {"type": "belt_frost", "cost": 40, "text": "Mrozoroslinka gotowa od razu"},
	},
	{
		"id": "giants", "name": "Olbrzymy", "planting": "standard",
		"description": "Wrogow jest malo, ale maja 3 razy wiecej zycia i ida wolniej.",
		"enemy_hp": 3.0, "enemy_speed": 0.7, "enemy_count": 0.5,
		"help": {"type": "free_bomb", "cost": 50, "text": "Darmowy Bumorzech raz na etap"},
	},
	{
		"id": "narrow", "name": "Waskie gardlo", "planting": "standard",
		"description": "Wrogowie ida tylko rzedami 2 i 3, ale jest ich bardzo duzo.",
		"narrow_rows": [1, 2], "enemy_count": 2.0,
		"help": {"type": "start_fertilizer", "cost": 30, "text": "Dodatkowy nawoz na start"},
	},
	{
		"id": "forced_deck", "name": "Narzucona talia", "planting": "standard",
		"description": "Grasz 3 wylosowanymi roslinami, takze takimi, ktorych jeszcze nie masz. Zawsze jest wsrod nich Kaktus albo Megakaktus.",
		"forced_deck": true,
		"help": {"type": "fourth_plant", "cost": 40, "text": "Czwarta roslina do wyboru"},
	},
	{
		"id": "no_losses", "name": "Zadnych strat", "planting": "standard",
		"description": "Etap przepada, gdy stracisz choc jedna rosline. Fale sa za to krotkie.",
		"no_losses": true, "short_waves": 3, "final_rubies": 2,
		"help": {"type": "shield", "cost": 50, "text": "Tarcza raz ratuje rosline"},
	},
	{
		"id": "race", "name": "Wyscig", "planting": "belt",
		"description": "Pokonaj wszystkich, zanim minie czas. Im szybciej, tym wiecej gwiazdek i sadzonek.",
		"time_race": true,
		"help": {"type": "extra_time", "cost": 30, "text": "20 sekund wiecej"},
	},
	{
		"id": "crazy_fertilizer", "name": "Szalony nawoz", "planting": "belt",
		"description": "Nawozy pojawiaja sie bardzo czesto i nie ma ich limitu, ale wrogowie sa mocniejsi.",
		"fertilizer_every": 8.0, "enemy_hp": 4.0, "enemy_count": 1.8,
	},
	{
		"id": "boss_rush", "name": "Boss za bossem", "planting": "standard",
		"description": "Bez zwyklych fal: bossowie po kolei, coraz silniejsi, z krotka przerwa na sadzenie.",
		"boss_rush": [2, 3, 3, 4, 5], "final_rubies": 3,
		"help": {"type": "boss_water", "cost": 60, "text": "100 kropel miedzy bossami"},
	},
	{
		"id": "coin_hunt", "name": "Lowy na roslimonety", "planting": "standard",
		"description": "Pokonani wrogowie czasem upuszczaja monety - tapnij, zanim znikna. Liczy sie suma z calego wydarzenia. W tym wydarzeniu mozesz tez sadzic razem ze znajomym.",
		"coin_hunt": true, "shared_garden": true,
	},
	{
		"id": "belt_preview", "name": "Tasma z podgladem", "planting": "belt",
		"description": "Jak Tasma roslin, ale widac 3 kolejne rosliny. Kazda mozna raz wymienic za 20 roslimonet.",
		"belt_preview": true, "preview_swap_cost": 20,
	},
	# --- Dopisane w 1.3.0 (6.0, 7.1, 7.2): za obecnymi 15, zeby nie zepsuc indeksow w zapisach.
	# Kolejnosc przeplatana: nowe wydarzenie (N), przeniesiony z dodatkow tryb walki (P)
	# - tak, zeby nowosci pojawialy sie wczesnie; na koncu reszta przeniesionych:
	# 16 vanishing_drops (N), 17 seasons (P), 18 two_sides (N), 19 conveyor (P),
	# 20 pile_after_pile (N), 21 storm (P), 22 post (N), 23 river (P), 24 mirror (N),
	# 25 tree (P), 26 shade (N), 27 treasures (P), 28 relay (N), 29 swarm (P),
	# 30 puzzle, 31 single_plant, 32 seeds, 33 transplant, 34 animals, 35 invisible, 36 giant (P).
	{
		"id": "vanishing_drops", "name": "Znikajace krople", "planting": "standard",
		"description": "Krople z Kaktusow znikaja po 4 s, ale kazda jest warta 30 zamiast 20.",
		"vanishing_drops": true,
		"help": {"type": "long_drops", "cost": 30, "text": "Krople zostaja 8 s"},
	},
	{
		"id": "seasons", "name": "Pory roku", "planting": "standard", "seasons": true,
		"description": "Kazdy etap to inna pora roku.",
		"help": {"type": "umbrella", "cost": 40, "text": "Parasol wylacza pore roku na 30 s"},
	},
	{
		"id": "two_sides", "name": "Atak z dwoch stron", "planting": "standard", "two_sides": true,
		"description": "Z lewej wpelzaja slimaki i jedza rosliny od tylu.",
		"help": {"type": "snail_mowers", "cost": 30, "text": "Kosiarki zabieraja tez slimaki"},
	},
	{
		"id": "conveyor", "name": "Ruchome pasy ziemi", "planting": "standard", "conveyor_rows": [1, 3],
		"description": "Rzedy 2 i 4 to ruchome tasmy.",
		"help": {"type": "belt_stop", "cost": 30, "text": "Zatrzymanie tasm na 20 s"},
	},
	{
		"id": "pile_after_pile", "name": "Kupka za kupka", "planting": "standard", "pile_after_pile": true,
		"description": "Kazdy pokonany smiec zostawia kupke. Pnacza zawsze sa w talii.",
		"help": {"type": "free_vines", "cost": 40, "text": "2 Pnacza gotowe na start"},
	},
	{
		"id": "storm", "name": "Burza", "planting": "standard", "storm": true,
		"description": "Co jakis czas nadciaga burza.",
		"help": {"type": "rod", "cost": 40, "text": "Piorunochron chroni pola 3x3"},
	},
	{
		"id": "post", "name": "Ogrodowa poczta", "planting": "standard", "post": true,
		"description": "Co 30 s golab zrzuca paczke. Tapnij ja, zanim smiec ja ukradnie.",
		"help": {"type": "fast_pigeon", "cost": 30, "text": "Golab co 20 s"},
	},
	{
		"id": "river", "name": "Rzeka przez ogrod", "planting": "standard", "river_row": 2,
		"description": "Srodkowym rzedem plynie rzeka.",
		"help": {"type": "bridges", "cost": 30, "text": "2 darmowe kladki"},
	},
	{
		"id": "mirror", "name": "Lustrzany ogrod", "planting": "standard", "mirror": true,
		"description": "Roslina w rzedzie 1 pojawia sie tez w 5, a w 2 tez w 4.",
		"help": {"type": "mirror_free", "cost": 30, "text": "Pierwsze 3 rosliny w zwyklej cenie"},
	},
	{
		"id": "tree", "name": "Ochrona drzewka", "planting": "standard", "tree": true, "final_rubies": 2,
		"description": "Na planszy rosnie Drzewko Zycia.",
		"help": {"type": "tree_hp", "cost": 50, "text": "Drzewko z podwojnym zyciem"},
	},
	{
		"id": "shade", "name": "Cien drzew", "planting": "standard", "shade": true,
		"description": "Cien o szerokosci 3 kolumn przesuwa sie po ogrodzie.",
		"help": {"type": "stop_shade", "cost": 30, "text": "Cien staje na 20 s"},
	},
	{
		"id": "treasures", "name": "Skarby w ziemi", "planting": "standard", "treasures": 6,
		"description": "Pod 6 polami ukryte sa skarby.",
		"help": {"type": "detector", "cost": 30, "text": "Wykrywacz pokazuje 2 skarby"},
	},
	{
		"id": "relay", "name": "Sztafeta", "planting": "standard", "relay": true,
		"description": "Etap to 3 krotkie poziomy pod rzad. Rosliny i krople zostaja.",
		"help": {"type": "relay_water", "cost": 40, "text": "+100 kropli przed 2. i 3. poziomem"},
	},
	{
		"id": "swarm", "name": "Pszczeli roj", "planting": "standard", "swarm": true,
		"description": "Co chwile przelatuje pszczolka.",
		"help": {"type": "early_bee", "cost": 30, "text": "Pierwsza pszczolka od razu"},
	},
	{
		"id": "puzzle", "name": "Zagadka obronna", "planting": "puzzle", "puzzle": true,
		"description": "Gotowa plansza i stala liczba kropel.",
		"help": {"type": "hint", "cost": 20, "text": "Podpowiedz jednego pola"},
	},
	{
		"id": "single_plant", "name": "Jedna roslinka", "planting": "standard", "forced_deck": true, "single_plant": true,
		"description": "Grasz tylko Kaktusem i jedna wylosowana roslinka.",
		"help": {"type": "reroll", "cost": 30, "text": "Wylosuj inna roslinke (raz)"},
	},
	{
		"id": "seeds", "name": "Zbieracz nasion", "planting": "standard", "seeds": true,
		"description": "Pokonane smieci czasem gubia nasionko.",
		"help": {"type": "double_seeds", "cost": 30, "text": "Nasiona licza sie podwojnie przez 2 fale"},
	},
	{
		"id": "transplant", "name": "Przesadzanie roslin", "planting": "standard", "transplant": true, "enemy_speed": 1.3,
		"description": "Raz na 10 s mozesz przesadzic roslinke na sasiednie pole.",
		"help": {"type": "fast_move", "cost": 30, "text": "Przesadzanie co 5 s"},
	},
	{
		"id": "animals", "name": "Uwolnij zwierzatka", "planting": "standard", "animals": true,
		"description": "Na planszy stoja klatki ze zwierzatkami.",
		"help": {"type": "weak_cages", "cost": 30, "text": "Klatki maja polowe zycia"},
	},
	{
		"id": "invisible", "name": "Niewidzialne smieci", "planting": "standard", "invisible": true,
		"description": "Czesc smieci jest prawie niewidoczna.",
		"help": {"type": "firefly", "cost": 30, "text": "Swietlik pokazuje wrogow w jednym rzedzie"},
	},
	{
		"id": "giant", "name": "Olbrzymia roslinka", "planting": "standard", "giant": true, "enemy_hp": 1.3,
		"description": "Na poczatku wybierz roslinke, ktora stanie sie olbrzymem.",
		"help": {"type": "giant_boost", "cost": 40, "text": "Olbrzym zaczyna z nawozem"},
	},
]

# --- Dostep do wydarzenia po id (miksowanie, wyzwania sezonowe, testy) ---
static func index_of(event_id: String) -> int:
	for i in range(ROTATION.size()):
		if ROTATION[i]["id"] == event_id:
			return i
	return -1

# Zasady (slownik wpisu ROTATION) wydarzenia o tym id; pusty, gdy nie ma takiego.
static func rules_of(event_id: String) -> Dictionary:
	var idx := index_of(event_id)
	return ROTATION[idx] if idx >= 0 else {}

# Poziom sciezki (trudnosc) etapu; w miksie o jeden stopien nizszy (6.3).
static func level_idx(entry: Dictionary, stage: int) -> int:
	if entry.get("mix", false):
		return STAGES[maxi(stage - 1, 0)]["level_idx"]
	return STAGES[stage]["level_idx"]

# Nazwa i opis; miks (entry["mix_ids"]) sklada je z obu wydarzen.
static func title(entry: Dictionary) -> String:
	if entry.has("mix_ids"):
		var names := []
		for id in entry["mix_ids"]:
			names.append(Lang.t("event_" + id))
		return " + ".join(names)
	return Lang.t("event_" + entry["id"])

static func description(entry: Dictionary) -> String:
	if entry.has("mix_ids"):
		var texts := []
		for id in entry["mix_ids"]:
			texts.append("%s: %s" % [Lang.t("event_" + id), Lang.t("event_%s_desc" % id)])
		return "\n".join(texts)
	return Lang.t("event_%s_desc" % entry["id"])

static func help_text(entry: Dictionary) -> String:
	return Lang.t("event_%s_help" % entry["id"])
