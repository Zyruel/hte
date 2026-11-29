class_name Icone
extends RefCounted
## Le icone dell'interfaccia nello stile a Lastre (scelta di design, R-GEN-406): forme piene, con lo spessore
## sotto, come i bottoni e l'icona del gioco (R-GEN-395, R-GEN-334). Il font di Godot non ha i simboli, e un
## pacchetto di icone avrebbe un'altra lingua: qui si disegnano con i poligoni, come il resto del Plastico.
##
## Ogni icona e disegnata in un quadrato di lato 2, da -1 a 1, centrato nel punto dato: "lato" e meta del
## quadrato in punti del gioco. Prima si disegna lo spessore, la stessa forma spostata in giu e piu scura,
## poi la forma sopra. Un foro (nell'ingranaggio, nel lucchetto) si disegna del colore dello spessore, come un
## incavo nella lastra: draw_colored_polygon di Godot non sa fare i poligoni con i buchi, e cosi il foro va bene
## su ogni fondo.

## Le icone che ci sono: le quattro voci della barra (R-GEN-310), l'ingranaggio (R-GEN-335), il ritorno
## indietro (R-GEN-355) e la voce chiusa (R-COS-843); poi i simboli dei potenziamenti dei generatori, una forma per
## tipo (R-COS-1381, scelta di design del 2026-11-28): le righe della Tavola usano l'icona della Tavola.
const NOMI := ["Run", "Ragnatela", "Albero", "Album", "Tavola", "Ingranaggio", "Indietro", "Chiusa",
	"Classe", "Destini", "CNO", "Calore", "Spinta", "FaseLunga", "Compagno"]
## Lo spessore sotto la forma, in parte del lato: in un bottone, 4 punti, come l'ombra della sua lastra.
const SPESSORE := 0.08
## Lo spessore e il colore della forma scurito di tanto.
const SCURO_DELLO_SPESSORE := 0.5


## Disegna l'icona "nome" su "dove", al centro "centro", grande 2 x "lato", con lo spessore sotto.
static func disegna(dove: CanvasItem, nome: String, centro: Vector2, lato: float, colore: Color) -> void:
	var sotto := spessore_di(colore)
	var giu := Vector2(0.0, maxf(2.0, lato * SPESSORE * 2.0))
	_forma(dove, nome, centro + giu, lato, sotto, sotto)
	_forma(dove, nome, centro, lato, colore, sotto)


## Il colore dello spessore che va con un colore del gioco: l'arancio ha la sua ombra, gli altri si scuriscono.
static func spessore_di(colore: Color) -> Color:
	return Stile.C_ACCENTO_OMBRA if colore == Stile.C_ACCENTO else colore.darkened(SCURO_DELLO_SPESSORE)


## "foro" e il colore dei fori: quello dello spessore.
static func _forma(dove: CanvasItem, nome: String, c: Vector2, l: float, colore: Color, foro: Color) -> void:
	# p(x, y): un punto del quadrato da -1 a 1, portato sullo schermo.
	var p := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * l
	var poligono := func(punti: Array) -> void:
		var v := PackedVector2Array()
		for q in punti:
			v.append(p.call(q[0], q[1]))
		dove.draw_colored_polygon(v, colore)
	var rettangolo := func(x: float, y: float, w: float, h: float) -> void:
		dove.draw_rect(Rect2(p.call(x, y), Vector2(w, h) * l), colore)
	match nome:
		"Run":
			# Una stella piena a otto punte: la stella della Run.
			var punti := []
			for i in 16:
				var r := 0.82 if i % 2 == 0 else 0.4
				var a := -PI / 2.0 + PI * i / 8.0
				punti.append([r * cos(a), r * sin(a)])
			poligono.call(punti)
		"Ragnatela":
			# La mappa del capitolo 7 (R-COS-479): quattro nodi tondi, la casa in basso a sinistra, legati dai cinque
			# filamenti (sessione 9b-12).
			var nodi := [[-0.62, 0.55], [-0.18, -0.22], [0.55, 0.38], [0.42, -0.62]]
			var spessore := 0.14 * l
			for f in [[0, 1], [0, 2], [1, 2], [1, 3], [2, 3]]:
				dove.draw_line(p.call(nodi[f[0]][0], nodi[f[0]][1]), p.call(nodi[f[1]][0], nodi[f[1]][1]), colore, spessore)
			for n in nodi:
				dove.draw_circle(p.call(n[0], n[1]), 0.26 * l, colore)
		"Albero":
			# Tre nodi quadrati, uno in alto e due in basso, legati da rami spessi.
			var spessore := 0.18 * l
			dove.draw_line(p.call(0.0, -0.55), p.call(0.0, 0.05), colore, spessore)
			dove.draw_line(p.call(0.0, 0.0), p.call(-0.55, 0.5), colore, spessore)
			dove.draw_line(p.call(0.0, 0.0), p.call(0.55, 0.5), colore, spessore)
			rettangolo.call(-0.26, -0.84, 0.52, 0.52)
			rettangolo.call(-0.81, 0.24, 0.52, 0.52)
			rettangolo.call(0.29, 0.24, 0.52, 0.52)
		"Album":
			# Un libro pieno: il dorso stretto a sinistra, staccato dalla copertina.
			rettangolo.call(-0.6, -0.75, 0.22, 1.5)
			rettangolo.call(-0.28, -0.75, 0.88, 1.5)
		"Tavola":
			# Quattro caselle piene.
			for dx in [-0.72, 0.08]:
				for dy in [-0.72, 0.08]:
					rettangolo.call(dx, dy, 0.64, 0.64)
		"Ingranaggio":
			# Otto denti e un foro, come un incavo.
			var punti := []
			for j in 64:
				var a := TAU * j / 64.0
				var r := 0.8 if int(j / 4) % 2 == 0 else 0.56
				punti.append([r * cos(a), r * sin(a)])
			poligono.call(punti)
			dove.draw_circle(c, 0.24 * l, foro)
		"Indietro":
			# Una freccia piena verso sinistra.
			poligono.call([[-0.8, 0.0], [-0.18, -0.62], [0.08, -0.62], [-0.38, -0.16], [0.8, -0.16],
				[0.8, 0.16], [-0.38, 0.16], [0.08, 0.62], [-0.18, 0.62]])
		"Chiusa":
			# Il lucchetto: l'arco spesso sopra, il corpo pieno, e il buco della chiave come un incavo.
			dove.draw_arc(p.call(0.0, -0.36), 0.32 * l, PI, TAU, 16, colore, 0.18 * l)
			dove.draw_line(p.call(-0.32, -0.36), p.call(-0.32, -0.1), colore, 0.18 * l)
			dove.draw_line(p.call(0.32, -0.36), p.call(0.32, -0.1), colore, 0.18 * l)
			rettangolo.call(-0.6, -0.12, 1.2, 0.9)
			dove.draw_rect(Rect2(p.call(-0.07, 0.12), Vector2(0.14, 0.36) * l), foro)
		# --- i simboli dei potenziamenti (R-COS-1381): forme semplici, perche a 26 punti si leggano ---
		"Classe":
			# La classe della stella: una stella a quattro punte.
			var punti := []
			for i in 8:
				var r := 0.95 if i % 2 == 0 else 0.3
				var a := -PI / 2.0 + PI * i / 4.0
				punti.append([r * cos(a), r * sin(a)])
			poligono.call(punti)
		"Destini":
			# Destini stellari: un resto con il suo anello, visto di traverso; il buco dell'anello e un incavo.
			_ellisse(dove, c, Vector2(0.95, 0.34) * l, 0.0, colore)
			_ellisse(dove, c, Vector2(0.64, 0.14) * l, 0.0, foro)
			dove.draw_circle(c, 0.44 * l, colore)
		"CNO":
			# Il Ciclo CNO: un anello, il ciclo che torna su se stesso; il buco e un incavo.
			dove.draw_circle(c, 0.84 * l, colore)
			dove.draw_circle(c, 0.4 * l, foro)
		"Calore":
			# Il calore del nucleo: una fiamma.
			poligono.call([[0.0, -0.95], [0.32, -0.45], [0.6, -0.05], [0.66, 0.4], [0.42, 0.78], [0.0, 0.9],
				[-0.42, 0.78], [-0.66, 0.4], [-0.6, 0.0], [-0.38, -0.3], [-0.22, 0.02], [-0.12, -0.5]])
		"Spinta":
			# La spinta della Fusione con una galassia nana: due galassie che si incrociano.
			_ellisse(dove, c, Vector2(0.92, 0.34) * l, -0.5, colore)
			_ellisse(dove, c, Vector2(0.92, 0.34) * l, 0.5, colore)
		"FaseLunga":
			# La fase lunga dell'intermedia: una clessidra, la stella che va piu piano.
			poligono.call([[-0.64, -0.92], [0.64, -0.92], [0.64, -0.66], [0.14, 0.0], [0.64, 0.66], [0.64, 0.92],
				[-0.64, 0.92], [-0.64, 0.66], [-0.14, 0.0], [-0.64, -0.66]])
		"Compagno":
			# Il compagno: due stelle, una grande e una piccola accanto.
			dove.draw_circle(p.call(-0.2, 0.2), 0.66 * l, colore)
			dove.draw_circle(p.call(0.62, -0.6), 0.3 * l, colore)


## Un'ellisse piena con i semiassi "assi", girata di "angolo" radianti: Godot disegna i cerchi, non le ellissi, e
## qui si fa con un poligono di 32 lati.
static func _ellisse(dove: CanvasItem, centro: Vector2, assi: Vector2, angolo: float, colore: Color) -> void:
	var v := PackedVector2Array()
	for i in 32:
		var a := TAU * i / 32.0
		v.append(centro + Vector2(assi.x * cos(a), assi.y * sin(a)).rotated(angolo))
	dove.draw_colored_polygon(v, colore)
