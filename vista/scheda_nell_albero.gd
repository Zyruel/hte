class_name SchedaNellAlbero
extends PanelContainer
## La scheda di un nodo dell'albero, come un foglio che sale dal basso (R-COS-1905): largo quanto la mappa, in
## fondo. La mappa resta sopra, e il nodo toccato, se il foglio lo coprirebbe, si sposta sopra di lui
## (AlberoDisegnato.porta_sopra_il_foglio). Sta in fondo, e non accanto al nodo, perche sul telefono coprirebbe
## i nodi vicini a quello toccato.
##
## E figlia della mappa (AlberoDisegnato), che la taglia ai suoi bordi: che cosa c'e dentro lo da SchedaDelNodo. Dall'alto:
## la pietra del nodo a cavallo del bordo di roccia, nella sua conca (R-COS-2011), con la X; le righe, che scorrono; il
## bottone, fermo in fondo e largo quanto il foglio. Qui si decide il posto: in fondo alla mappa, alto quanto il
## contenuto, al massimo i tre quarti della mappa (ALTEZZA_RELATIVA_DEL_NODO).
##
## Si chiude con la fascia della pietra (un tocco, o tirata giu), con la X, con un tocco fuori (lo vede la mappa, che manda
## "toccato_a_vuoto") e con il gesto indietro (la schermata, R-GEN-354).

## Mandato quando il foglio ha una misura nuova (alla sua apertura, e quando il contenuto cambia): la schermata porta il
## nodo sopra il foglio. Vale l'altezza del foglio, in punti.
signal misurata(alto: float)
## Mandato quando il foglio si chiude.
signal chiusa

const ALTEZZA_RELATIVA := 0.62
## Quello del nodo puo salire di piu: alla scala del 130% la pietra e il bottone lascerebbero a che cosa fa, con il suo
## numero, meno di quanto gli serve (scelta di Claude).
const ALTEZZA_RELATIVA_DEL_NODO := 0.75
## La maniglia dei fogli che hanno solo quella (FoglioDellaRun): la fascia in cima e la barretta, e di quanto va tirata
## giu per chiudere. La seconda vale anche qui.
const ALTEZZA_DELLA_MANIGLIA := 44.0
const LARGHEZZA_DELLA_MANIGLIA := 84.0
const TRASCINAMENTO_PER_CHIUDERE := 60.0
## La fascia della pietra in cima al foglio, e dove, dall'alto, sta il bordo della roccia: passa per il centro della pietra.
const ALTEZZA_DELLA_FASCIA := 162.0
const ORLO := 72.0
## Il raggio della conca, attorno alla pietra.
const RAGGIO_DELLA_CONCA := 68.0
## Il margine ai lati e in fondo, dentro il foglio.
const MARGINE := 28.0
const MARGINE_IN_FONDO := 16.0
## Meno di cosi di scorrimento non ha senso: il contenuto resterebbe una fessura.
const ALTEZZA_MINIMA_DELLO_SCORRIMENTO := 80.0

## La fascia con la pietra e la X, le righe che scorrono, il bottone.
var _colonna := VBoxContainer.new()
var _maniglia := Control.new()
var _x: Button
var _pietra: Control
var _scorri := ScrollContainer.new()
var _contenuto := VBoxContainer.new()
var _fondo := VBoxContainer.new()
## La roccia disegnata: la forma resta qui, perche la scheda grafica la legge dopo "_draw".
var _roccia: ArrayMesh
## Dove e cominciato il tocco sulla fascia, e se e in corso.
var _inizio_della_maniglia := 0.0
var _premuta := false
## Nei primi fotogrammi dopo l'apertura i testi non hanno ancora la loro larghezza e il contenuto si misura male: la scheda
## resta trasparente finche non si e assestata.
var _fotogrammi_d_attesa := 0
## Cio che si e misurato l'ultima volta (la misura della mappa) e l'altezza che ne e venuta: se non cambia, non si rimisura
## il contenuto, che costa, e non si manda "misurata". Vuoti quando la scheda si apre.
var _ultima_chiave: Array = []
var _ultimo_alto := -1.0


func _init() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	# La roccia del foglio si disegna in _draw: il pannello tiene solo i margini.
	var vuoto := StyleBoxEmpty.new()
	vuoto.content_margin_left = MARGINE
	vuoto.content_margin_right = MARGINE
	vuoto.content_margin_bottom = MARGINE_IN_FONDO
	add_theme_stylebox_override("panel", vuoto)
	# Sulla roccia le scritte piccole hanno il colore delle finestre.
	theme = Stile.tema_del_foglio()
	_maniglia.custom_minimum_size = Vector2(0.0, ALTEZZA_DELLA_FASCIA)
	# La fascia e la colonna non prendono il dito: lo prende il foglio, solo dove c'e la roccia o la conca (_has_point), e
	# sopra il dito passa alla mappa.
	_maniglia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_maniglia.resized.connect(_posa_in_cima)
	_x = Stile.bottone("×")
	# Solo il segno, senza riquadro: sta sulla roccia del foglio.
	_x.flat = true
	_x.custom_minimum_size = Vector2(Stile.MISURA_DEL_TOCCO, Stile.MISURA_DEL_TOCCO)
	_x.add_theme_font_size_override("font_size", Stile.CARATTERE_TITOLO)
	_x.pressed.connect(chiudi)
	_maniglia.add_child(_x)
	_contenuto.add_theme_constant_override("separation", Stile.SPAZIO_NEL_CONTENUTO_DELLA_SCHEDA_DEL_NODO)
	_contenuto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scorri.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scorri.add_child(_contenuto)
	_colonna.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_SCHEDA_DEL_NODO)
	_colonna.add_child(_maniglia)
	_colonna.add_child(_scorri)
	_colonna.add_child(_fondo)
	add_child(_colonna)
	set_process(false)


func aperta() -> bool:
	return visible


## Apre il foglio con questi pezzi (SchedaDelNodo.pezzi). Se era aperto il foglio di un altro nodo, lo sostituisce.
func apri(pezzi: Dictionary) -> void:
	_ultima_chiave = []
	_ultimo_alto = -1.0
	if _pietra != null:
		_maniglia.remove_child(_pietra)
		_pietra.queue_free()
	_pietra = pezzi["pietra"]
	_maniglia.add_child(_pietra)
	_posa_in_cima()
	Stile.svuota(_contenuto)
	Stile.svuota(_fondo)
	_scorri.scroll_vertical = 0
	for riga in pezzi["righe"]:
		_contenuto.add_child(riga)
	if pezzi["fondo"] != null:
		_fondo.add_child(pezzi["fondo"])
	_fondo.visible = pezzi["fondo"] != null
	# Una scheda nuova (aperta, rifatta dopo un acquisto o passata a un altro nodo) resta trasparente per qualche fotogramma,
	# finche i suoi testi non hanno la loro larghezza: prima, il contenuto si misura enorme e la scheda salterebbe a tutta
	# altezza. Sono tre fotogrammi, circa 50 millisecondi a 60 al secondo.
	if is_inside_tree():
		_fotogrammi_d_attesa = 3
		modulate.a = 0.0
	visible = true
	set_process(true)
	posiziona()


func chiudi() -> void:
	if not visible:
		return
	visible = false
	set_process(false)
	chiusa.emit()


func _process(_delta: float) -> void:
	if is_visible_in_tree():
		posiziona()
		if _fotogrammi_d_attesa > 0:
			_fotogrammi_d_attesa -= 1
			if _fotogrammi_d_attesa == 0:
				modulate.a = 1.0


## La pietra al centro della fascia, sul bordo della roccia; la X a destra, sotto il bordo.
func _posa_in_cima() -> void:
	var largo := _maniglia.size.x
	if _pietra != null:
		_pietra.position = Vector2((largo - _pietra.size.x) / 2.0, ORLO - _pietra.size.y / 2.0)
	_x.size = _x.custom_minimum_size
	_x.position = Vector2(largo - _x.size.x + MARGINE / 2.0, ORLO + Stile.SPAZIO_SOTTO_L_ORLO_DELLA_X)


## La roccia del foglio: dal bordo in giu, a facce come gli altri fogli, con la conca scura sotto la pietra. Sopra
## l'orlo non c'e niente, e si vede la mappa: sta li la meta alta della pietra.
func _draw() -> void:
	var centro := Vector2(size.x / 2.0, ORLO)
	# L'orlo un po' mosso, come la roccia tagliata, e sotto il resto del foglio.
	var sagoma := PackedVector2Array([Vector2(0.0, ORLO + 6.0), Vector2(size.x * 0.12, ORLO - 3.0),
		Vector2(size.x * 0.24, ORLO + 2.0), Vector2(centro.x - RAGGIO_DELLA_CONCA, ORLO),
		Vector2(centro.x + RAGGIO_DELLA_CONCA, ORLO), Vector2(size.x * 0.76, ORLO + 2.0),
		Vector2(size.x * 0.88, ORLO - 3.0), Vector2(size.x, ORLO + 6.0), size, Vector2(0.0, size.y)])
	_roccia = StileDiPietra.roccia_nella_sagoma(sagoma, Stile.C_FOGLIO_DELLE_IMPOSTAZIONI,
		Stile.SEME_DEL_FOGLIO_DEL_NODO).forma()
	draw_mesh(_roccia, null)
	var conca := PackedVector2Array()
	for i in 17:
		conca.append(centro + Vector2.from_angle(PI - PI * i / 16.0) * RAGGIO_DELLA_CONCA)
	draw_colored_polygon(conca, Stile.C_CAVITA_DELL_ALBERO)


## Mette il foglio: larghezza della mappa, altezza del contenuto, in fondo. Il conto del posto sta in disposizione(), che non
## guarda i testi: qui si misura il contenuto e si applica il risultato.
func posiziona() -> void:
	var mappa := get_parent() as Control
	if mappa == null or mappa.size.x <= 0.0:
		return
	var chiave := [mappa.size]
	if _fotogrammi_d_attesa == 0 and chiave == _ultima_chiave:
		return
	_ultima_chiave = chiave
	# L'altezza fissa (fascia, bottone, margini, separazioni) e quella che chiede il contenuto, misurata alla larghezza di adesso.
	_colonna.custom_minimum_size.x = mappa.size.x - _margini().x
	var fissa := _maniglia.get_combined_minimum_size().y + _colonna.get_theme_constant("separation") + _margini().y
	if _fondo.visible:
		fissa += _fondo.get_combined_minimum_size().y + _colonna.get_theme_constant("separation")
	var voluta := fissa + _contenuto.get_combined_minimum_size().y
	var rettangolo := disposizione(mappa.size, voluta, fissa, ALTEZZA_RELATIVA_DEL_NODO)
	var scorri_alto := rettangolo.size.y - fissa
	if absf(_scorri.custom_minimum_size.y - scorri_alto) > 0.5:
		_scorri.custom_minimum_size.y = scorri_alto
	custom_minimum_size.x = rettangolo.size.x
	size = rettangolo.size
	position = rettangolo.position
	queue_redraw()
	# La misura si manda solo quando e quella buona: nei primi fotogrammi i testi si misurano enormi, e la discesa
	# scorrerebbe di tanto per un foglio che poi e basso.
	if _fotogrammi_d_attesa <= 1 and absf(rettangolo.size.y - _ultimo_alto) > 0.5:
		_ultimo_alto = rettangolo.size.y
		misurata.emit(rettangolo.size.y)


## Dove sta il foglio, in coordinate della mappa (R-COS-1905): largo quanto la mappa, in fondo; la mappa e grande "mappa", il
## contenuto chiede "voluta" di altezza, di cui "fissa" e la parte che non scorre. Alto quanto il contenuto, con almeno un po'
## di scorrimento, e mai piu della quota "quota" della mappa: oltre, il contenuto scorre.
static func disposizione(mappa: Vector2, voluta: float, fissa: float, quota := ALTEZZA_RELATIVA) -> Rect2:
	var tetto := maxf(mappa.y * quota, fissa + ALTEZZA_MINIMA_DELLO_SCORRIMENTO)
	var altezza := clampf(voluta, fissa + ALTEZZA_MINIMA_DELLO_SCORRIMENTO, tetto)
	return Rect2(0.0, mappa.y - altezza, mappa.x, altezza)


## I margini del pannello: a sinistra e a destra insieme (x), in alto e in basso insieme (y).
func _margini() -> Vector2:
	var lastra := get_theme_stylebox("panel") as StyleBox
	return Vector2(lastra.get_margin(SIDE_LEFT) + lastra.get_margin(SIDE_RIGHT),
		lastra.get_margin(SIDE_TOP) + lastra.get_margin(SIDE_BOTTOM))


## Il foglio prende il dito solo sotto il bordo di roccia e nella conca: sopra si vede la mappa, ed e lei che lo prende.
func _has_point(punto: Vector2) -> bool:
	if not Rect2(Vector2.ZERO, size).has_point(punto):
		return false
	return punto.y >= ORLO or punto.distance_to(Vector2(size.x / 2.0, ORLO)) <= RAGGIO_DELLA_CONCA


func _gui_input(evento: InputEvent) -> void:
	if _premuta or (evento is InputEventMouseButton and evento.position.y < ALTEZZA_DELLA_FASCIA):
		_sulla_maniglia(evento)


## La fascia della pietra si tocca (chiude) o si tira giu (chiude, dopo TRASCINAMENTO_PER_CHIUDERE punti).
func _sulla_maniglia(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		if evento.pressed:
			_premuta = true
			_inizio_della_maniglia = evento.position.y
		else:
			var era_un_tocco := _premuta and absf(evento.position.y - _inizio_della_maniglia) < Stile.SOGLIA_DEL_TRASCINAMENTO
			_premuta = false
			if era_un_tocco:
				chiudi()
		_maniglia.accept_event()
	elif evento is InputEventMouseMotion and _premuta:
		if evento.position.y - _inizio_della_maniglia >= TRASCINAMENTO_PER_CHIUDERE:
			_premuta = false
			chiudi()
		_maniglia.accept_event()
