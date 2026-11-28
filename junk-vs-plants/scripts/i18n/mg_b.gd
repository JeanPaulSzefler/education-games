extends RefCounted

# Teksty wersji 1.3.0 (mg_b): Lot pszczolki, Gradzkowe klocki, Wieza z doniczek, Rzut nasionkiem.
# Kolejnosc jezykow: pl, en, es, fr, de, pt, uk (Lang.CODES).
const STRINGS := {
	# --- Lot pszczolki ---
	"addon_bee_flight": ["Lot pszczółki", "Bee Flight", "Vuelo de la abeja", "Le vol de l'abeille", "Bienenflug", "Voo da abelha", "Політ бджілки"],
	"addon_bee_flight_desc": [
		"Dotykaj ekranu, żeby pszczółka machała skrzydełkami. Omijaj gałęzie i pajęczyny i zbieraj nektar!",
		"Tap the screen to make the bee flap. Dodge branches and spider webs and collect nectar!",
		"Toca la pantalla para que la abeja bata las alas. ¡Esquiva ramas y telarañas y recoge néctar!",
		"Touche l'écran pour que l'abeille batte des ailes. Évite les branches et les toiles et récolte du nectar !",
		"Tippe auf den Bildschirm, damit die Biene flattert. Weiche Ästen und Spinnweben aus und sammle Nektar!",
		"Toca no ecrã para a abelha bater as asas. Desvia-te dos ramos e das teias e apanha néctar!",
		"Торкайся екрана, щоб бджілка махала крильцями. Облітай гілки та павутиння й збирай нектар!"],
	"bee_flight_info": ["Punkty: %d", "Points: %d", "Puntos: %d", "Points : %d", "Punkte: %d", "Pontos: %d", "Бали: %d"],
	"bee_flight_tap": ["Dotknij, aby polecieć!", "Tap to fly!", "¡Toca para volar!", "Touche pour voler !", "Tippe zum Fliegen!", "Toca para voar!", "Торкнись, щоб летіти!"],
	"bee_flight_result": ["Pszczółka zdobyła %d pkt!", "The bee scored %d points!", "¡La abeja consiguió %d puntos!", "L'abeille a gagné %d points !", "Die Biene hat %d Punkte!", "A abelha fez %d pontos!", "Бджілка здобула %d балів!"],
	# --- Gradzkowe klocki ---
	"addon_bed_blocks": ["Grządkowe klocki", "Garden Bed Blocks", "Bloques de huerto", "Blocs de potager", "Beet-Blöcke", "Blocos de canteiro", "Грядкові блоки"],
	"addon_bed_blocks_desc": [
		"Przeciągaj grządki na planszę. Pełny rząd lub kolumna to zbiory! Gra kończy się, gdy nic się już nie mieści.",
		"Drag garden beds onto the board. A full row or column is a harvest! The game ends when nothing fits.",
		"Arrastra los bancales al tablero. ¡Una fila o columna llena es una cosecha! El juego acaba cuando ya no cabe nada.",
		"Fais glisser les carrés de potager sur le plateau. Une ligne ou colonne pleine, c'est une récolte ! Le jeu s'arrête quand plus rien ne rentre.",
		"Ziehe Beete auf das Brett. Eine volle Reihe oder Spalte ist eine Ernte! Das Spiel endet, wenn nichts mehr passt.",
		"Arrasta os canteiros para o tabuleiro. Uma linha ou coluna cheia é uma colheita! O jogo acaba quando nada mais cabe.",
		"Перетягуй грядки на дошку. Повний рядок або стовпчик — це врожай! Гра закінчується, коли нічого не вміщується."],
	"bed_blocks_info": ["Punkty: %d", "Points: %d", "Puntos: %d", "Points : %d", "Punkte: %d", "Pontos: %d", "Бали: %d"],
	"bed_blocks_hint": ["Przeciągnij grządkę na planszę", "Drag a bed onto the board", "Arrastra un bancal al tablero", "Fais glisser un carré sur le plateau", "Ziehe ein Beet auf das Brett", "Arrasta um canteiro para o tabuleiro", "Перетягни грядку на дошку"],
	"bed_blocks_harvest": ["Zbiory x%d! +%d", "Harvest x%d! +%d", "¡Cosecha x%d! +%d", "Récolte x%d ! +%d", "Ernte x%d! +%d", "Colheita x%d! +%d", "Врожай x%d! +%d"],
	"bed_blocks_result": ["Brak miejsca! Wynik: %d", "No more room! Score: %d", "¡No hay más espacio! Puntos: %d", "Plus de place ! Score : %d", "Kein Platz mehr! Punkte: %d", "Sem espaço! Pontos: %d", "Немає місця! Результат: %d"],
	# --- Wieza z doniczek ---
	"addon_pot_tower": ["Wieża z doniczek", "Flower Pot Tower", "Torre de macetas", "La tour de pots", "Blumentopf-Turm", "Torre de vasos", "Вежа з горщиків"],
	"addon_pot_tower_desc": [
		"Upuszczaj doniczki dokładnie jedna na drugą. Idealne trafienie sprawia, że wyrasta roślinka!",
		"Drop flower pots exactly on top of each other. A perfect drop makes a plant grow!",
		"Suelta las macetas justo una sobre otra. ¡Una caída perfecta hace crecer una planta!",
		"Lâche les pots exactement l'un sur l'autre. Un lancer parfait fait pousser une plante !",
		"Lass die Blumentöpfe genau aufeinander fallen. Ein perfekter Wurf lässt eine Pflanze wachsen!",
		"Larga os vasos exatamente uns sobre os outros. Uma queda perfeita faz crescer uma planta!",
		"Скидай горщики точно один на одного. Ідеальне влучання — і виростає рослинка!"],
	"pot_tower_info": ["Doniczki: %d", "Pots: %d", "Macetas: %d", "Pots : %d", "Töpfe: %d", "Vasos: %d", "Горщики: %d"],
	"pot_tower_tap": ["Dotknij, aby upuścić doniczkę!", "Tap to drop the pot!", "¡Toca para soltar la maceta!", "Touche pour lâcher le pot !", "Tippe, um den Topf fallen zu lassen!", "Toca para largar o vaso!", "Торкнись, щоб скинути горщик!"],
	"pot_tower_perfect": ["Idealnie!", "Perfect!", "¡Perfecto!", "Parfait !", "Perfekt!", "Perfeito!", "Ідеально!"],
	"pot_tower_result": ["Wieża ma %d doniczek!", "Your tower has %d pots!", "¡Tu torre tiene %d macetas!", "Ta tour a %d pots !", "Dein Turm hat %d Töpfe!", "A tua torre tem %d vasos!", "Вежа має %d горщиків!"],
	# --- Rzut nasionkiem ---
	"addon_seed_throw": ["Rzut nasionkiem", "Seed Throw", "Lanzar la semilla", "Lancer de graine", "Samenwurf", "Lançar a semente", "Кидок насінинки"],
	"addon_seed_throw_desc": [
		"Przeciągnij nasionko do tyłu i puść, żeby wpadło do doniczki. Im dalsza doniczka, tym więcej punktów. Uważaj na wiatr!",
		"Pull the seed back and let go to land it in a pot. The farther the pot, the more points. Watch out for the wind!",
		"Tira de la semilla hacia atrás y suéltala para que caiga en una maceta. Cuanto más lejos, más puntos. ¡Cuidado con el viento!",
		"Tire la graine en arrière et lâche-la pour qu'elle tombe dans un pot. Plus le pot est loin, plus il y a de points. Attention au vent !",
		"Ziehe den Samen zurück und lass los, damit er in einem Topf landet. Je weiter der Topf, desto mehr Punkte. Achte auf den Wind!",
		"Puxa a semente para trás e solta-a para cair num vaso. Quanto mais longe, mais pontos. Cuidado com o vento!",
		"Відтягни насінинку назад і відпусти, щоб вона впала в горщик. Чим далі горщик, тим більше балів. Стережись вітру!"],
	"seed_throw_info": ["Rzut %d/10   Punkty: %d", "Throw %d/10   Points: %d", "Tiro %d/10   Puntos: %d", "Lancer %d/10   Points : %d", "Wurf %d/10   Punkte: %d", "Lançamento %d/10   Pontos: %d", "Кидок %d/10   Бали: %d"],
	"seed_throw_hint": ["Przeciągnij do tyłu i puść!", "Drag back and let go!", "¡Arrastra hacia atrás y suelta!", "Tire en arrière et lâche !", "Nach hinten ziehen und loslassen!", "Arrasta para trás e solta!", "Відтягни назад і відпусти!"],
	"seed_throw_wind": ["Wiatr", "Wind", "Viento", "Vent", "Wind", "Vento", "Вітер"],
	"seed_throw_nowind": ["Brak wiatru", "No wind", "Sin viento", "Pas de vent", "Kein Wind", "Sem vento", "Без вітру"],
	"seed_throw_miss": ["Pudło!", "Missed!", "¡Fallaste!", "Raté !", "Daneben!", "Falhaste!", "Мимо!"],
	"seed_throw_result": ["Zdobyłeś %d punktów!", "You scored %d points!", "¡Conseguiste %d puntos!", "Tu as gagné %d points !", "Du hast %d Punkte!", "Fizeste %d pontos!", "Ти здобув %d балів!"],
}
