class_name SceneDeiCapitoli
extends Control
## Il disegno della pagina di un capitolo che si apre, dal 3 in poi (R-COS-2041): gli oggetti degli album, grandi, nel
## posto dove il capitolo porta, e due o quattro richiami che li toccano con una linea. Acceso cio che c'e gia, spento cio
## che si costruira (R-COS-2463). E fermo: le figure si disegnano una volta sola.
##
## I posti sono in punti di un foglio di MISURA, che si adatta allo spazio della pagina tenendo le proporzioni.

const MISURA := Vector2(720.0, 1000.0)
## Ogni oggetto: la voce d'album (o un disegno di questo file, con "@"), il centro, il lato, e se e acceso.
const OGGETTI := {
	3: [["Binaria a raggi X", Vector2(335, 330), 860.0, true], ["Kilonova", Vector2(500, 830), 470.0, true]],
	4: [["Galassia a disco", Vector2(360, 385), 980.0, true], ["Ammasso globulare", Vector2(105, 110), 190.0, true],
		["Ammasso globulare", Vector2(612, 640), 230.0, true], ["Ammasso globulare", Vector2(630, 75), 130.0, true]],
	5: [["Disco protoplanetario", Vector2(360, 450), 1080.0, true], ["Pianeta di lava", Vector2(262, 486), 62.0, true],
		["Gigante gassoso", Vector2(560, 570), 150.0, true]],
	6: [["Sole", Vector2(360, 160), 390.0, true], ["Mercurio", Vector2(520, 290), 40.0, false],
		["Venere", Vector2(252, 388), 62.0, false], ["Terra", Vector2(420, 472), 120.0, true],
		["Marte", Vector2(196, 510), 52.0, false], ["Giove", Vector2(505, 640), 190.0, false],
		["Saturno", Vector2(190, 745), 230.0, false], ["Urano", Vector2(545, 850), 104.0, false],
		["Nettuno", Vector2(330, 945), 100.0, false]],
	7: [["@ragnatela", Vector2(360, 500), 1130.0, true]],
	8: [["Sole", Vector2(170, 130), 300.0, true], ["Nana bianca di carbonio e ossigeno", Vector2(170, 410), 150.0, false],
		["Buco nero che evapora", Vector2(170, 665), 230.0, false]],
}
## Ogni richiamo: il titolo, la riga sotto, dove sta (angolo in alto a sinistra), quanto e largo, l'allineamento, e la
## linea da dove a dove (senza linea se i due punti sono uguali). Nel finale i testi sono le ere di Finale.ERE.
const SINISTRA := HORIZONTAL_ALIGNMENT_LEFT
const CENTRO := HORIZONTAL_ALIGNMENT_CENTER
const RICHIAMI := {
	3: [["Il compagno", "un resto dell'album, accanto alla tua stella", Vector2(40, 545), 300.0, SINISTRA, Vector2(262, 566), Vector2(425, 520)],
		["Il Banco", "due resti si fondono in un'esplosione", Vector2(40, 790), 240.0, SINISTRA, Vector2(176, 811), Vector2(365, 790)]],
	4: [["Il Disco", "la stella massiccia", Vector2(20, 850), 215.0, CENTRO, Vector2(127, 760), Vector2(150, 520)],
		["Il Centro", "la stella molto massiccia", Vector2(250, 850), 220.0, CENTRO, Vector2(360, 745), Vector2(360, 410)],
		["Ammassi e alone", "la stella di massa intermedia", Vector2(480, 850), 225.0, CENTRO, Vector2(592, 768), Vector2(608, 690)]],
	5: [["Zona calda", "vicino alla stella crescono i pianeti di roccia", Vector2(40, 110), 300.0, SINISTRA, Vector2(176, 236), Vector2(252, 455)],
		["Zona fredda", "lontano crescono i pianeti di gas, finché il gas c'è", Vector2(300, 790), 380.0, SINISTRA, Vector2(480, 780), Vector2(548, 640)]],
	6: [["Zona calda", "quattro pianeti di roccia", Vector2(516, 400), 185.0, SINISTRA, Vector2.ZERO, Vector2.ZERO],
		["Zona fredda", "quattro giganti", Vector2(40, 890), 190.0, SINISTRA, Vector2.ZERO, Vector2.ZERO]],
	7: [["Casa", "il nostro gruppo di galassie", Vector2(40, 850), 260.0, SINISTRA, Vector2(112, 845), Vector2(165, 760)],
		["Un filamento", "toccane uno nella Ragnatela: porta la massa delle tue stelle", Vector2(390, 590), 260.0, SINISTRA, Vector2(382, 612), Vector2(292, 606)]],
	8: [["", "", Vector2(345, 90), 350.0, SINISTRA, Vector2.ZERO, Vector2.ZERO],
		["", "", Vector2(345, 370), 350.0, SINISTRA, Vector2.ZERO, Vector2.ZERO],
		["", "", Vector2(345, 625), 350.0, SINISTRA, Vector2.ZERO, Vector2.ZERO],
		["", "", Vector2(345, 870), 350.0, SINISTRA, Vector2.ZERO, Vector2.ZERO]],
}
## Le stelle che nutrono le tre parti della galassia, sopra i loro richiami: la classe, il centro e il raggio.
const STELLE_DELLA_GALASSIA := [[Classi.MASSICCIA, Vector2(127, 795), 34.0], [Classi.MOLTO_MASSICCIA, Vector2(360, 790), 44.0],
	[Classi.INTERMEDIA, Vector2(592, 795), 24.0]]
## Le orbite del Sistema Solare, in punti dal centro del Sole.
const ORBITE := [206.0, 252.0, 318.0, 386.0, 501.0, 609.0, 714.0, 786.0]
## La ragnatela, nelle misure della cornice (Scultura): i nodi, il primo e la casa, e i fili tra loro; acceso solo il primo.
const NODI := [Vector3(-0.47, -0.6, 0.0), Vector3(0.02, 0.1, 0.0), Vector3(0.58, 0.36, 0.0), Vector3(-0.44, 0.5, 0.0),
	Vector3(0.95, -0.3, 0.0), Vector3(0.14, 0.92, 0.0), Vector3(-1.05, 0.02, 0.0), Vector3(1.0, 0.95, 0.0), Vector3(-0.95, 0.9, 0.0),
	Vector3(0.5, -1.14, 0.0)]
const FILI := [[0, 1], [1, 2], [1, 3], [2, 4], [2, 5], [3, 5], [0, 6], [6, 3], [2, 7], [3, 8], [5, 8], [5, 7], [0, 9], [9, 4]]

var _numero: int
var _immagini: Array[ImmagineDellaVoce] = []
var _scritte: Array[VBoxContainer] = []
var _linee := Control.new()


func _init(numero: int) -> void:
	_numero = numero
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for o in OGGETTI[numero]:
		var nome: String = o[0]
		var forma := {"famiglia": "capitolo", "disegno": nome.trim_prefix("@")} if nome.begins_with("@") else FormeDelleVoci.della_voce(nome)
		var im := ImmagineDellaVoce.new(forma)
		if not o[3]:
			im.material = FigureDelleVoci.materiale_spento(Stile.C_FIGURA_SPENTA)
		# Le orbite e la strada del tempo, che disegna questo nodo, passano dietro gli oggetti; i richiami davanti.
		add_child(im)
		_immagini.append(im)
	for i in RICHIAMI[numero].size():
		var r: Array = RICHIAMI[numero][i]
		# Nel finale le ere dopo la prima non sono ancora arrivate: anche la scritta e spenta.
		var arrivata: bool = numero != Finale.CAPITOLO or _scritte.is_empty()
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_MASSA)
		var testi := testi_dell_era(i) if numero == Finale.CAPITOLO else [r[0], r[1]]
		for riga in [[testi[0], "ForteDellaFine"], [testi[1], "SottoLaFine"]]:
			var t := Stile.testo(riga[0], riga[1])
			t.horizontal_alignment = r[4]
			if not arrivata:
				t.add_theme_color_override("font_color", Stile.C_SPENTO)
			v.add_child(t)
		add_child(v)
		_scritte.append(v)
		# Un testo che va a capo sa quanto e alto solo dopo aver saputo quanto e largo: allora si rimette a posto.
		v.minimum_size_changed.connect(_metti_a_posto, CONNECT_DEFERRED)
	_linee.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_linee.draw.connect(_disegna_le_linee)
	add_child(_linee)
	resized.connect(_metti_a_posto)


## Il nome di un'era e da quando comincia (R-COS-487).
static func testi_dell_era(i: int) -> Array:
	var era: Array = Finale.ERE[i]
	if i == Finale.ERE.size() - 1:
		return [era[0], "oltre " + Finale.eta_della_decade(Finale.GRANDE_FREDDO - 1)]
	return [era[0], ("adesso, " if i == 0 else "da ") + Finale.eta_della_decade(era[1])]


## Quanto e grande il foglio nello spazio che c'e, e dove comincia.
func _foglio() -> Transform2D:
	var scala := minf(get_viewport_rect().size.x / MISURA.x, size.y / MISURA.y)
	return Transform2D(0.0, Vector2.ONE * scala, 0.0, (size - MISURA * scala) / 2.0)


func _metti_a_posto() -> void:
	if size.y <= 0.0:
		return
	var f := _foglio()
	var scala := f.get_scale().x
	for i in _immagini.size():
		var o: Array = OGGETTI[_numero][i]
		_immagini[i].size = Vector2.ONE * float(o[2]) * scala
		_immagini[i].position = f * (o[1] as Vector2) - _immagini[i].size / 2.0
	for i in _scritte.size():
		var r: Array = RICHIAMI[_numero][i]
		_scritte[i].position = f * (r[2] as Vector2)
		_scritte[i].size = Vector2(float(r[3]) * scala, 0.0)
	queue_redraw()
	_linee.queue_redraw()


## Dietro gli oggetti: le orbite del Sistema Solare, e la strada del tempo.
func _draw() -> void:
	if size.y <= 0.0:
		return
	draw_set_transform_matrix(_foglio())
	if _numero == 6:
		var al_foglio := _foglio().affine_inverse()
		var scritte := _scritte.map(func(v: Control) -> Rect2: return (al_foglio * v.get_rect()).grow(10.0))
		for r in ORBITE:
			_orbita(OGGETTI[6][0][1], r, scritte)
	elif _numero == 8:
		var x: float = OGGETTI[8][0][1].x
		draw_line(Vector2(x, 130), Vector2(x, 290), Stile.C_INCHIOSTRO, 8.0)
		draw_line(Vector2(x, 290), Vector2(x, 1000), Stile.C_FASCIA_SPENTA, 8.0)


## Mezza orbita sotto il Sole, interrotta dove passerebbe dietro una scritta.
func _orbita(centro: Vector2, r: float, scritte: Array) -> void:
	var pezzo := PackedVector2Array()
	for i in 181:
		var p := centro + Vector2.from_angle(deg_to_rad(i)) * r
		if not scritte.any(func(s: Rect2) -> bool: return s.has_point(p)):
			pezzo.append(p)
			if i < 180:
				continue
		if pezzo.size() > 1:
			draw_polyline(pezzo, Stile.C_FIGURA_SPENTA, 2.0, true)
		pezzo.clear()


## Davanti agli oggetti: le linee dei richiami, con un punto dove toccano, e le stelle che nutrono la galassia.
func _disegna_le_linee() -> void:
	if size.y <= 0.0:
		return
	var f := _foglio()
	_linee.draw_set_transform_matrix(f)
	for r in RICHIAMI[_numero]:
		if r[5] != r[6]:
			_linee.draw_line(r[5], r[6], Stile.C_INCHIOSTRO, 2.0, true)
			_linee.draw_circle(r[6], 5.0, Stile.C_INCHIOSTRO, true, -1.0, true)
	if _numero == 4:
		_linee.draw_set_transform_matrix(Transform2D.IDENTITY)
		for s in STELLE_DELLA_GALASSIA:
			LuciECorpi.sfera(_linee, f * (s[1] as Vector2), float(s[2]) * f.get_scale().x, SceltaDellaStella.colore_della_fascia(s[0]))


# ---------- i disegni che non sono voci d'album ----------

static func modello(quale: String) -> Node3D:
	var piano := Scultura.piano()
	match quale:
		"ragnatela":
			_ragnatela(Scultura.new(83), piano[1])
	return piano[0]


## La ragnatela come sta all'inizio del capitolo 7: gia tracciata e debole, con la casa accesa e il primo filo che si riempie.
static func _ragnatela(s: Scultura, g: Node3D) -> void:
	var spento := Stile.C_FIGURA_SPENTA
	var ciuffi := []
	var galassie := []
	for k in FILI.size():
		var a: Vector3 = NODI[FILI[k][0]]
		var b: Vector3 = NODI[FILI[k][1]]
		var di_lato := Vector3(a.y - b.y, b.x - a.x, 0.0) * (0.05 if k % 2 else -0.06)
		var strada := PackedVector3Array([a, a.lerp(b, 0.33) + di_lato, a.lerp(b, 0.67) + di_lato, b])
		for _i in int((300.0 if k == 0 else 190.0) * a.distance_to(b)):
			var t := s.a_caso()
			var qui := Scultura.sulla_curva(strada, t)
			var acceso := (1.0 - smoothstep(0.55, 0.95, t)) if k == 0 else 0.0
			var largo := 0.03 + 0.09 * absf(t - 0.5) + 0.03 * s.a_caso()
			ciuffi.append([qui + Vector3(s.raccolto(), s.raccolto(), s.raccolto()) * largo, 1.9 + 0.8 * acceso,
				Scultura.tra(spento, ColoriDegliOggetti.GAS_DEI_FILI, acceso), (b - a).angle_to(Vector3.RIGHT) * signf(b.y - a.y)])
			if acceso > 0.3 and s.a_caso() < 0.22:
				galassie.append([qui + Vector3(s.raccolto(), s.raccolto(), 0.0) * 0.04, 0.9, ColoriDegliOggetti.NODO_DEI_FILI, null])
	for n in NODI.size():
		for _i in 90 if n == 0 else 46:
			var d := s.direzione() * pow(s.a_caso(), 0.8) * (0.15 if n == 0 else 0.11)
			ciuffi.append([(NODI[n] as Vector3) + d, 2.6, ColoriDegliOggetti.NODO_DEI_FILI if n == 0 else spento.lightened(0.15), null])
	s.gas(g, ciuffi, 22, 3, 2.0, 1.8, 0.09)
	s.gas(g, galassie, 8, 2, 1.0, 1.0, 0.5)
