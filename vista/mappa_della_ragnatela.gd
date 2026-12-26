class_name MappaDellaRagnatela
extends Control
## La mappa della ragnatela del capitolo 7, disegnata dai dati (scelta di design della sessione 9b-12, "Fedele ai
## dati"; il disegno del prompt 143, R-COS-2086): i filamenti sono fiumi di grani, larghi quanto portano nell'ultimo
## reset (R-COS-485), il filamento scelto arancio (R-COS-1389); i nodi sono galassie piccole a facce, poche e grigie in
## un nodo spento, qualcuna accesa in un gruppo, tante su un alone rosa in un ammasso (R-COS-438); i vuoti sono buchi
## neri che si allargano con la materia scorsa (R-COS-484), con l'orlo chiaro quando i loro tre filamenti sono accesi
## (R-COS-508). Un nodo che attira da fuori la mappa ha i filamenti tenui che escono dal bordo (R-COS-1029). Il fondo e
## la materia a facce della schermata. Legge la partita (logica/ragnatela.gd) e non rifa i conti (R-GEN-327).
##
## Il tocco: prima un nodo, di cui parla la fascia ("nodo_toccato"), poi il filamento piu vicino ("filamento_toccato").
## La forma della mappa e un disegno di gioco (Licenza di R-COS-479): la casa al bordo in basso a sinistra, la
## convergenza in alto, dove convergono i filamenti.

signal nodo_toccato(nodo: String)
signal filamento_toccato(filamento: int)

## Le posizioni dei nodi, in parti del riquadro.
const POSIZIONI := {"casa": Vector2(0.17, 0.80), "vicino": Vector2(0.31, 0.40), "lontano": Vector2(0.80, 0.66),
	"convergenza": Vector2(0.68, 0.16)}
## Le direzioni dei filamenti tenui verso fuori la mappa, per i nodi che attirano (R-COS-1029).
const VERSO_FUORI := {"vicino": Vector2(-1.0, -0.6), "lontano": Vector2(1.0, 0.4), "convergenza": Vector2(0.5, -1.0)}
## I nodi con il nome sopra: gli altri lo hanno sotto.
const NOME_SOPRA := ["vicino", "convergenza"]

var partita: Partita
var nodo_scelto := ""
## I punti a caso dei filamenti, sempre gli stessi: si calcolano una volta.
var _semi: Array = []
var _forma: ArrayMesh


func _init(la_partita: Partita) -> void:
	partita = la_partita
	custom_minimum_size = Vector2(0, Stile.ALTEZZA_MINIMA_DELLA_MAPPA)
	mouse_filter = Control.MOUSE_FILTER_PASS
	var caso := RandomNumberGenerator.new()
	caso.seed = 1996
	for i in Stile.GRANI_DEL_FILAMENTO:
		_semi.append([caso.randf(), caso.randf() - 0.5, caso.randf(), caso.randf()])
	resized.connect(queue_redraw)


func punto(nodo: String) -> Vector2:
	return POSIZIONI[nodo] * size


## Il raggio delle galassie di un nodo: piu grande se acceso, di piu se ammasso.
func raggio_del_nodo(nodo: String) -> float:
	var r := partita.ragnatela
	if r.e_un_ammasso(nodo, Capitolo7.livelli_dei_nodi(partita)):
		return Stile.RAGGIO_DEL_NODO_AMMASSO
	return Stile.RAGGIO_DEL_NODO_ACCESO if nodo in r.nodi_accesi else Stile.RAGGIO_DEL_NODO_SPENTO


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var t := PezziDelFondale.Tavolozza.new()
	t.scala = 1.0
	_disegna_i_vuoti(t)
	_disegna_verso_fuori(t)
	var r := partita.ragnatela
	var flusso_massimo := 0.0
	for f in r.ultimi_flussi_dei_filamenti:
		flusso_massimo = maxf(flusso_massimo, float(f["flusso"]))
	for i in Ragnatela.FILAMENTI.size():
		var quota := 0.2
		if flusso_massimo > 0.0 and i < r.ultimi_flussi_dei_filamenti.size():
			quota = float(r.ultimi_flussi_dei_filamenti[i]["flusso"]) / flusso_massimo
		_disegna_il_filamento(t, i, quota)
	for n in Ragnatela.NODI:
		_disegna_il_nodo(t, n)
	_forma = t.forma()
	draw_mesh(_forma, null)
	if nodo_scelto != "":
		draw_arc(punto(nodo_scelto), raggio_del_nodo(nodo_scelto) + Stile.STACCO_DELL_ANELLO_DEL_NODO, 0.0, TAU, 48,
			Color.WHITE, Stile.SPESSORE_DELL_ANELLO_DEL_NODO_SCELTO, true)
	_disegna_i_nomi()


## I vuoti: un buco nero a facce in mezzo ai tre nodi, che si allarga con la materia scorsa; con le pareti accese,
## l'orlo chiaro.
func _disegna_i_vuoti(t: PezziDelFondale.Tavolozza) -> void:
	var apertura := partita.ragnatela.apertura_dei_vuoti()
	for v in Ragnatela.VUOTI.size():
		var nodi := _nodi_del_vuoto(v)
		var a := punto(nodi[0])
		var b := punto(nodi[1])
		var c := punto(nodi[2])
		var centro := (a + b + c) / 3.0
		var dentro := INF
		for lato in [[a, b], [b, c], [c, a]]:
			dentro = minf(dentro, centro.distance_to(Geometry2D.get_closest_point_to_segment(centro, lato[0], lato[1])))
		var raggio := dentro * (Stile.VUOTO_CHIUSO + (Stile.VUOTO_APERTO - Stile.VUOTO_CHIUSO) * apertura)
		if partita.ragnatela.pareti_accese(v):
			t.aggiungi(Stile.C_ORLO_DEL_VUOTO, _macchia(centro, raggio + Stile.ORLO_DEL_VUOTO, v))
		t.aggiungi(Stile.C_VUOTO_DI_FUORI, _macchia(centro, raggio, v))
		t.aggiungi(Stile.C_SOPRA_LA_STRADA, _macchia(centro, raggio * 0.72, v))


## Un tondo a facce un po' irregolare, piu largo che alto; il seme fissa il disegno.
func _macchia(centro: Vector2, raggio: float, seme: int) -> Array:
	var punti := []
	for i in Stile.LATI_DEL_VUOTO:
		var w := raggio * (0.86 + 0.28 * PezziDelFondale.caso(i + seme * 20))
		var a := TAU * i / Stile.LATI_DEL_VUOTO
		punti.append(centro + Vector2(w * 1.12 * cos(a), w * 0.9 * sin(a)))
	return punti


func _nodi_del_vuoto(v: int) -> Array:
	var nodi := []
	for f in Ragnatela.VUOTI[v]:
		for n in Ragnatela.FILAMENTI[f]:
			if not n in nodi:
				nodi.append(n)
	return nodi


## I filamenti tenui verso fuori la mappa dei nodi che attirano: tre file di grani che si spengono.
func _disegna_verso_fuori(t: PezziDelFondale.Tavolozza) -> void:
	for n in VERSO_FUORI:
		if float(partita.ragnatela.ultima_massa_da_fuori.get(n, 0.0)) <= 0.0:
			continue
		var verso: Vector2 = VERSO_FUORI[n].normalized()
		for k in 3:
			var giro := verso.rotated(-0.35 + 0.35 * k)
			for i in Stile.GRANI_VERSO_FUORI:
				var lontano := raggio_del_nodo(n) + i * Stile.PASSO_VERSO_FUORI
				var mosso := (PezziDelFondale.caso(i + k * 9) - 0.5) * Stile.MOSSA_VERSO_FUORI
				var p := punto(n) + giro * lontano + giro.orthogonal() * mosso
				t.aggiungi(Color(Stile.C_ORLO_DEL_VUOTO, 1.0 - float(i) / Stile.GRANI_VERSO_FUORI),
					PezziDelFondale.rombo(p.x, p.y, Stile.GRANO_VERSO_FUORI))


## Un filamento: un fiume di grani che curva appena, piu fitto e largo quanto piu porta.
func _disegna_il_filamento(t: PezziDelFondale.Tavolozza, i: int, quota: float) -> void:
	var a := punto(Ragnatela.FILAMENTI[i][0])
	var b := punto(Ragnatela.FILAMENTI[i][1])
	# A mappa ferma il filamento scelto non porta piu niente, e non e arancio (R-COS-1860).
	var scelto := i == partita.ragnatela.filamento_scelto and not partita.finale.mappa_ferma()
	var colori: Array = Stile.C_FILAMENTO_SPENTO
	if scelto:
		colori = Stile.C_FILAMENTO_SCELTO
	elif i in partita.ragnatela.filamenti_accesi:
		colori = Stile.C_FILAMENTO_ACCESO
	var normale := (b - a).orthogonal().normalized()
	var quanti := mini(int(Stile.GRANI_DI_UN_FILAMENTO_VUOTO + Stile.GRANI_PER_IL_FLUSSO * quota), _semi.size())
	var largo := Stile.LARGHEZZA_DEL_FILAMENTO.x + Stile.LARGHEZZA_DEL_FILAMENTO.y * quota
	var curva := Stile.CURVA_DEL_FILAMENTO if i % 2 else -Stile.CURVA_DEL_FILAMENTO
	for k in quanti:
		var s: Array = _semi[(k + i * 97) % _semi.size()]
		var lungo := float(s[0])
		var p := a.lerp(b, lungo) + normale * (sin(lungo * PI) * curva
			+ float(s[1]) * largo * (1.2 - 0.5 * sin(lungo * PI)))
		var misura := Stile.GRANO_DEL_FILAMENTO.x + Stile.GRANO_DEL_FILAMENTO.y * float(s[2])
		if scelto:
			misura += Stile.GRANO_IN_PIU_DELLO_SCELTO
		t.aggiungi(colori[k % colori.size()], PezziDelFondale.rombo(p.x, p.y, misura))


## Un nodo: le sue galassie a facce. In un ammasso stanno su un alone rosa, il gas caldo che brilla (R-COS-438).
func _disegna_il_nodo(t: PezziDelFondale.Tavolozza, n: String) -> void:
	var c := punto(n)
	var r := partita.ragnatela
	var ammasso := r.e_un_ammasso(n, Capitolo7.livelli_dei_nodi(partita))
	var acceso: bool = n in r.nodi_accesi
	var raggio := raggio_del_nodo(n)
	var seme := Ragnatela.NODI.find(n)
	if ammasso:
		for k in Stile.ALONE_DELL_AMMASSO.size():
			var velo := ColoriDegliOggetti.GAS_DELL_AMMASSO.darkened(ColoriDegliOggetti.OMBRE_DELL_ALONE_DELL_AMMASSO[k])
			t.aggiungi(velo, _alone(c, Stile.ALONE_DELL_AMMASSO[k], k + seme))
	var quante: int = Stile.GALASSIE_DI_UN_NODO[2 if ammasso else (1 if acceso else 0)]
	for i in quante:
		var a := PezziDelFondale.caso(seme + i * 40) * TAU
		var d := raggio * sqrt(PezziDelFondale.caso(seme + i * 40 + 9)) * 0.8
		var qui := c + Vector2.from_angle(a) * d
		var misura := Stile.GALASSIA_SPENTA
		var colore := Stile.C_GALASSIA_SPENTA
		if acceso or ammasso:
			misura = Stile.GALASSIA_ACCESA.x + Stile.GALASSIA_ACCESA.y * PezziDelFondale.caso(seme + i + 77)
			colore = Stile.C_GALASSIE[(seme + i) % Stile.C_GALASSIE.size()]
		_galassia(t, qui, misura, PezziDelFondale.caso(seme + i + 3) * PI, colore)


func _alone(c: Vector2, raggio: float, seme: int) -> Array:
	var punti := []
	for i in 11:
		var w := raggio * (0.9 + 0.2 * PezziDelFondale.caso(i + seme + 5))
		punti.append(c + Vector2.from_angle(TAU * i / 11.0) * w)
	return punti


## Una galassia vista di taglio: due facce, una in luce e una in ombra, e il nucleo chiaro.
func _galassia(t: PezziDelFondale.Tavolozza, c: Vector2, r: float, angolo: float, colore: Color) -> void:
	var asse := Vector2.from_angle(angolo) * r
	var alto := Vector2.from_angle(angolo).orthogonal() * r * 0.42
	t.aggiungi(colore.darkened(0.35), [c - asse, c - alto, c + asse])
	t.aggiungi(colore.lightened(0.35), [c - asse, c + alto, c + asse])
	t.aggiungi(Stile.C_NUCLEO_DELLA_GALASSIA, PezziDelFondale.rombo(c.x, c.y, r * 0.26))


func _disegna_i_nomi() -> void:
	var carattere := get_theme_font("font", "Label")
	var alta := Stile.CARATTERE_TESTO
	for n in Ragnatela.NODI:
		var nome := SchermataRagnatela._nome_corto(n)
		var largo := carattere.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, alta).x
		var stacco := raggio_del_nodo(n) + Stile.STACCO_DEL_NOME_DEL_NODO
		var y := punto(n).y - stacco if n in NOME_SOPRA else punto(n).y + stacco + alta * 0.8
		var x := clampf(punto(n).x - largo / 2.0, 4.0, size.x - largo - 4.0)
		var colore := Stile.C_INCHIOSTRO if n in partita.ragnatela.nodi_accesi else Stile.C_SPENTO
		draw_string(carattere, Vector2(x, y), nome, HORIZONTAL_ALIGNMENT_LEFT, -1, alta, colore)


## Il tocco: prima i nodi, poi il filamento piu vicino, con un bersaglio di almeno la misura del dito (R-GEN-351).
func _gui_input(evento: InputEvent) -> void:
	if not (evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT):
		return
	var dove: Vector2 = evento.position
	var bersaglio := Stile.MISURA_DEL_TOCCO / 2.0
	for n in Ragnatela.NODI:
		if dove.distance_to(punto(n)) <= maxf(bersaglio, raggio_del_nodo(n)):
			nodo_toccato.emit(n)
			accept_event()
			return
	var migliore := -1
	var distanza_migliore := bersaglio + 1.0
	for i in Ragnatela.FILAMENTI.size():
		var d := dove.distance_to(Geometry2D.get_closest_point_to_segment(dove, punto(Ragnatela.FILAMENTI[i][0]),
			punto(Ragnatela.FILAMENTI[i][1])))
		if d < distanza_migliore:
			distanza_migliore = d
			migliore = i
	if migliore >= 0:
		filamento_toccato.emit(migliore)
		accept_event()
