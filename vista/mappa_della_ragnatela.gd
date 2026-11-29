class_name MappaDellaRagnatela
extends Control
## La mappa della ragnatela del capitolo 7, disegnata dai dati (scelta di design della sessione 9b-12, "Fedele ai
## dati"): i filamenti sono fiumi di puntini, le galassie che scorrono, i nodi grumi di luce piu densi, i vuoti zone
## buie che si allargano con la materia scorsa (R-COS-484), con il velo tenue delle pareti lungo il bordo quando i loro
## tre filamenti sono accesi (R-COS-507, R-COS-508). Lo spessore e la luce di un filamento dicono il flusso dell'ultimo
## reset (R-COS-485); il filamento toccato e arancio. Un nodo che attira da fuori la mappa ha i suoi filamenti tenui
## che escono dal bordo (R-COS-1029). Legge la ragnatela (logica/ragnatela.gd) e non rifa i conti (R-GEN-327).
##
## Il tocco: vicino a un nodo apre la sua scheda ("nodo_toccato"), vicino a un filamento lo sceglie
## ("filamento_toccato"). La forma della mappa e un disegno di gioco (Licenza di R-COS-479): la casa al bordo in
## basso a sinistra, la convergenza in alto, dove convergono i filamenti.

signal nodo_toccato(nodo: String)
signal filamento_toccato(filamento: int)

## Le posizioni dei nodi, in parti del riquadro.
const POSIZIONI := {"casa": Vector2(0.14, 0.82), "vicino": Vector2(0.36, 0.44), "lontano": Vector2(0.76, 0.70),
	"convergenza": Vector2(0.64, 0.20)}
## Le direzioni dei filamenti tenui verso fuori la mappa, per i nodi che attirano (R-COS-1029).
const VERSO_FUORI := {"vicino": Vector2(-1.0, -0.6), "lontano": Vector2(1.0, 0.4), "convergenza": Vector2(0.5, -1.0)}
## I colori: le galassie accese azzurro chiaro, quelle spente grigio, il filamento toccato arancio, i nodi bianco caldo.
const C_ACCESO := Color("#a0e1dc")
const C_SPENTO_DEI_FILI := Color("#5a6e96")
const C_TOCCATO := Color("#ffaa5a")
const C_NODO := Color("#fff0d2")
const C_VELO := Color("#5fd0c4")
const C_CIELO := Color("#070b16")
## Quanto vicino deve cadere il tocco, in parti del lato corto.
const RAGGIO_DEL_TOCCO := 0.09

var ragnatela: Ragnatela
## I punti a caso dei filamenti e del fondo, sempre gli stessi: si calcolano una volta.
var _semi: Array = []
var _fondo: Array = []


func _init(la_ragnatela: Ragnatela) -> void:
	ragnatela = la_ragnatela
	custom_minimum_size = Vector2(0, 560)
	mouse_filter = Control.MOUSE_FILTER_PASS
	var caso := RandomNumberGenerator.new()
	caso.seed = 1996
	for i in 260:
		_fondo.append([Vector2(caso.randf(), caso.randf()), 0.15 + caso.randf() * 0.25])
	for i in 300:
		_semi.append([caso.randf(), caso.randf() - 0.5, caso.randf(), caso.randf()])


func punto(nodo: String) -> Vector2:
	return POSIZIONI[nodo] * size


func _lato() -> float:
	return minf(size.x, size.y)


func _draw() -> void:
	var lato := _lato()
	draw_rect(Rect2(Vector2.ZERO, size), C_CIELO)
	# Il fondo: galassie sparse ovunque, piu rade dove i vuoti si allargano.
	for f in _fondo:
		draw_rect(Rect2(f[0] * size, Vector2(2, 2)), Color(Stile.C_SPENTO, f[1]))
	_disegna_i_vuoti(lato)
	var flusso_massimo := 0.0
	for f in ragnatela.ultimi_flussi_dei_filamenti:
		flusso_massimo = maxf(flusso_massimo, float(f["flusso"]))
	for i in Ragnatela.FILAMENTI.size():
		var quota := 0.2
		if flusso_massimo > 0.0 and i < ragnatela.ultimi_flussi_dei_filamenti.size():
			quota = float(ragnatela.ultimi_flussi_dei_filamenti[i]["flusso"]) / flusso_massimo
		_disegna_il_filamento(i, quota, lato)
	for n in Ragnatela.NODI:
		_disegna_il_nodo(n, lato)


## I vuoti: il centro buio che si allarga con la materia scorsa; con le pareti accese, il velo lungo il bordo.
func _disegna_i_vuoti(lato: float) -> void:
	var apertura := ragnatela.apertura_dei_vuoti()
	for v in Ragnatela.VUOTI.size():
		var nodi := _nodi_del_vuoto(v)
		var centro := (punto(nodi[0]) + punto(nodi[1]) + punto(nodi[2])) / 3.0
		var punti := PackedVector2Array()
		for n in nodi:
			punti.append(centro.lerp(punto(n), 0.2 + 0.5 * apertura))
		draw_colored_polygon(punti, Color(0.0, 0.0, 0.0, 0.55))
		if ragnatela.pareti_accese(v):
			var bordo := PackedVector2Array()
			for n in nodi:
				bordo.append(centro.lerp(punto(n), 0.82))
			bordo.append(bordo[0])
			draw_polyline(bordo, Color(C_VELO, 0.10), lato * 0.05, true)


func _nodi_del_vuoto(v: int) -> Array:
	var nodi := []
	for f in Ragnatela.VUOTI[v]:
		for n in Ragnatela.FILAMENTI[f]:
			if not n in nodi:
				nodi.append(n)
	return nodi


## Un filamento: un fiume di puntini che ondeggia appena, piu fitto e largo quanto piu porta.
func _disegna_il_filamento(i: int, quota: float, lato: float) -> void:
	var a := punto(Ragnatela.FILAMENTI[i][0])
	var b := punto(Ragnatela.FILAMENTI[i][1])
	var acceso := i in ragnatela.filamenti_accesi
	var colore := C_TOCCATO if i == ragnatela.filamento_scelto else (C_ACCESO if acceso else C_SPENTO_DEI_FILI)
	var normale := (b - a).orthogonal().normalized()
	var quanti := int(40 + (140 if acceso else 30) * quota) + 30
	var larghezza := lato * (0.01 + 0.04 * quota)
	for k in quanti:
		var s: Array = _semi[(k * 7 + i * 31) % _semi.size()]
		var lungo := fmod(float(s[0]) + k * 0.6180339, 1.0)
		var onda := sin(lungo * TAU + i) * lato * 0.02
		var p := a.lerp(b, lungo) + normale * (onda + float(s[1]) * larghezza)
		draw_circle(p, lato * (0.002 + 0.004 * float(s[2])), Color(colore, 0.35 + 0.6 * float(s[3])))


## Un nodo: un grumo di luce, grande se acceso, con un anello per un ammasso e i filamenti tenui verso fuori la mappa
## se attira (R-COS-1029).
func _disegna_il_nodo(n: String, lato: float) -> void:
	var c := punto(n)
	var acceso := n in ragnatela.nodi_accesi
	var ammasso := ragnatela.e_un_ammasso(n)
	if float(ragnatela.ultima_massa_da_fuori.get(n, 0.0)) > 0.0 and VERSO_FUORI.has(n):
		var verso: Vector2 = VERSO_FUORI[n].normalized()
		for k in 3:
			var giro := verso.rotated(-0.35 + 0.35 * k)
			draw_line(c, c + giro * lato * 0.5, Color(C_ACCESO, 0.12), lato * 0.012, true)
	var raggio := lato * (0.09 if acceso else 0.05) * (1.3 if ammasso else 1.0)
	for k in 6:
		var q := 1.0 - float(k) / 6.0
		draw_circle(c, raggio * q, Color(C_NODO if acceso else C_SPENTO_DEI_FILI, 0.12 + 0.12 * float(k)))
	if ammasso:
		# Il gas caldo che brilla in raggi X attorno all'ammasso (R-COS-438): un alone viola tenue.
		draw_arc(c, raggio * 1.25, 0.0, TAU, 48, Color("#c9a7ff", 0.6), lato * 0.008, true)


## Il tocco: prima i nodi, poi il filamento piu vicino.
func _gui_input(evento: InputEvent) -> void:
	if not (evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT):
		return
	var dove: Vector2 = evento.position
	var lato := _lato()
	for n in Ragnatela.NODI:
		if dove.distance_to(punto(n)) <= lato * RAGGIO_DEL_TOCCO:
			nodo_toccato.emit(n)
			accept_event()
			return
	var migliore := -1
	var distanza_migliore := lato * RAGGIO_DEL_TOCCO
	for i in Ragnatela.FILAMENTI.size():
		var d := dove.distance_to(Geometry2D.get_closest_point_to_segment(dove, punto(Ragnatela.FILAMENTI[i][0]),
			punto(Ragnatela.FILAMENTI[i][1])))
		if d < distanza_migliore:
			distanza_migliore = d
			migliore = i
	if migliore >= 0:
		filamento_toccato.emit(migliore)
		accept_event()
