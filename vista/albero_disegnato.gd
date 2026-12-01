class_name AlberoDisegnato
extends Control
## L'albero degli elementi a spirale, come una galassia, disegnato in codice senza file d'immagine (prompt 92): i nodi
## dove li mette FormaDellAlbero, legati dalla linea piena al genitore e dalle linee tratteggiate delle seconde vie
## (R-COS-1444, R-COS-1628). Si trascina in tutte le direzioni e si ingrandisce con due dita, con la rotella sul PC e con
## i bottoni + e - (scelta di design "Gesti e bottoni"). Toccando un nodo si apre la sua scheda.
##
## Un nodo non ha il nome (scelta di design, con il motivo "Una mappa pulita"): la forma dice il tipo, il colore lo stato
## (scelta di design "Forma tipo, colore stato"). Un nodo si vede quando il suo genitore e aperto (R-COS-1442); finche i
## suoi requisiti non ci sono tutti e un punto di domanda tratteggiato (R-COS-1443). Se si vede e quale stato ha lo dice
## la logica (Partita): qui si disegna (R-GEN-327).

## Mandato quando si tocca un nodo: la schermata apre la sua scheda.
signal nodo_toccato(id: String)

## Gli stati di un nodo, per il colore.
enum Stato { APERTO, COMPRABILE, NOTO, DA_SCOPRIRE }

var partita: Partita
## Lo zoom, e il punto dell'albero che sta al centro del riquadro.
var zoom := 1.0
var centro := Vector2.ZERO
## I nodi che si vedono, e lo stato di ognuno.
var visibili: Array = []
var stati: Dictionary = {}
## I tocchi delle dita, per lo zoom con due dita: {indice del dito: posizione}.
var _dita: Dictionary = {}
var _distanza_delle_dita := 0.0
## Dove e cominciato il tocco, e se il dito si e mosso abbastanza da trascinare invece di toccare.
var _premuto_a := Vector2.ZERO
var _premuto := false
var _trascinato := false
## Cio che si vede, per ridisegnare solo quando cambia.
var _visti := ""
## Vero quando il giocatore ha trascinato o ingrandito: da allora la mappa non si reinquadra da sola quando cambia misura.
var mossa := false


func _init(la_partita: Partita) -> void:
	partita = la_partita
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	# Finche il giocatore non la muove, la mappa inquadra i nodi che si vedono a ogni cambio di misura: la prima misura,
	# mentre la schermata si costruisce, e piccola.
	resized.connect(func():
		if mossa:
			_tieni_dentro()
		else:
			inquadra_i_visibili())


## Lo stato del nodo per il colore. Il prossimo acquisto si confronta con la metallicita spendibile al reset (R-COS-838) e
## con quella dopo il reset durante la run (R-COS-837): Partita.mancano_per_il_nodo fa lui il conto giusto.
static func stato_del_nodo(p: Partita, id: String) -> Stato:
	if not p.nodo_noto(id):
		return Stato.DA_SCOPRIRE
	var c := p.albero.costo(id)
	if p.nodo_aperto(id) and c > 0 and p.mancano_per_il_nodo(id) == 0 and not p.chiusura_del_sole:
		return Stato.COMPRABILE
	# Aperto: al massimo, o con altri livelli che la metallicita non paga ancora (l'arco dice quanti).
	return Stato.APERTO if AlberoDegliElementi.aperto(p.albero, id) else Stato.NOTO


## Il colore di uno stato: verde aperto, arancio si compra (l'arancio e di cio che compra, R-GEN-350), spento noto.
static func colore_dello_stato(stato: Stato) -> Color:
	match stato:
		Stato.APERTO:
			return Stile.C_SECONDO
		Stato.COMPRABILE:
			return Stile.C_ACCENTO
		Stato.NOTO:
			return Stile.C_LINEA_DELL_ALBERO
	return Stile.C_SPENTO


func aggiorna() -> void:
	var visti := ""
	visibili.clear()
	for n in Albero.NODI_DELL_ALBERO:
		var id: String = n["id"]
		if not partita.nodo_visibile(id):
			continue
		visibili.append(id)
		stati[id] = stato_del_nodo(partita, id)
		visti += "%s:%d," % [id, stati[id]] + str(partita.albero.livello(id))
	if visti != _visti:
		_visti = visti
		queue_redraw()


# ---------- lo zoom e il trascinamento ----------

## Lo zoom piu lontano: tutta la galassia nel riquadro.
func zoom_minimo() -> float:
	var r := FormaDellAlbero.rettangolo().grow(Stile.PASSO_DEL_BRACCIO)
	if size.x <= 0.0 or size.y <= 0.0:
		return 0.1
	return minf(minf(size.x / r.size.x, size.y / r.size.y), Stile.ZOOM_MASSIMO_DELL_ALBERO)


## Inquadra i nodi che si vedono: all'inizio pochi, vicini, e grandi; a fine partita tutta la galassia.
func inquadra_i_visibili() -> void:
	if visibili.is_empty() or size.x <= 0.0:
		return
	var r := FormaDellAlbero.rettangolo(visibili).grow(Stile.PASSO_DEL_BRACCIO)
	zoom = clampf(minf(size.x / r.size.x, size.y / r.size.y), zoom_minimo(), Stile.ZOOM_MASSIMO_DELL_ALBERO)
	centro = r.get_center()
	queue_redraw()


## Ingrandisce, o rimpicciolisce con un fattore sotto 1, tenendo fermo il punto dello schermo dato.
func ingrandisci(fattore: float, attorno: Vector2) -> void:
	mossa = true
	var punto := dal_riquadro(attorno)
	zoom = clampf(zoom * fattore, zoom_minimo(), Stile.ZOOM_MASSIMO_DELL_ALBERO)
	centro = punto - (attorno - size / 2.0) / zoom
	_tieni_dentro()


## Il centro non esce dalla galassia: si trascina fino ai suoi bordi, non oltre.
func _tieni_dentro() -> void:
	var r := FormaDellAlbero.rettangolo()
	centro = centro.clamp(r.position, r.end)
	queue_redraw()


func nel_riquadro(punto: Vector2) -> Vector2:
	return (punto - centro) * zoom + size / 2.0


func dal_riquadro(punto: Vector2) -> Vector2:
	return (punto - size / 2.0) / zoom + centro


## Il nodo visibile piu vicino al punto del riquadro, entro il raggio del tocco; vuoto se non ce n'e.
func nodo_in(punto: Vector2) -> String:
	var scelto := ""
	var migliore := maxf(Stile.RAGGIO_DEL_TOCCO_DELL_ALBERO, Stile.RAGGIO_DEL_NODO_DELL_ALBERO * zoom)
	var posizioni := FormaDellAlbero.posizioni()
	for id in visibili:
		var d := nel_riquadro(posizioni[id]).distance_to(punto)
		if d <= migliore:
			migliore = d
			scelto = id
	return scelto


## Il tocco. Un dito: trascina, o tocca un nodo se non si e mosso. Due dita: ingrandiscono. La rotella e i gesti del
## touchpad del PC: ingrandiscono e trascinano. In Godot un dito sullo schermo arriva anche come mouse (il tocco emulato),
## e qui il dito singolo si legge come mouse: le due dita si contano dagli eventi del tocco.
func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventScreenTouch:
		if evento.pressed:
			_dita[evento.index] = evento.position
		else:
			_dita.erase(evento.index)
		if _dita.size() == 2:
			_distanza_delle_dita = _dita.values()[0].distance_to(_dita.values()[1])
			_trascinato = true
	elif evento is InputEventScreenDrag:
		_dita[evento.index] = evento.position
		if _dita.size() == 2:
			var a: Vector2 = _dita.values()[0]
			var b: Vector2 = _dita.values()[1]
			var distanza := a.distance_to(b)
			if _distanza_delle_dita > 0.0:
				ingrandisci(distanza / _distanza_delle_dita, (a + b) / 2.0)
			_distanza_delle_dita = distanza
	elif evento is InputEventMouseButton:
		if evento.button_index == MOUSE_BUTTON_WHEEL_UP and evento.pressed:
			ingrandisci(Stile.PASSO_DELLA_ROTELLA, evento.position)
		elif evento.button_index == MOUSE_BUTTON_WHEEL_DOWN and evento.pressed:
			ingrandisci(1.0 / Stile.PASSO_DELLA_ROTELLA, evento.position)
		elif evento.button_index == MOUSE_BUTTON_LEFT:
			if evento.pressed:
				_premuto = true
				_premuto_a = evento.position
				_trascinato = _dita.size() >= 2
			else:
				if _premuto and not _trascinato:
					var id := nodo_in(evento.position)
					if id != "":
						nodo_toccato.emit(id)
				_premuto = false
	elif evento is InputEventMouseMotion and _premuto and _dita.size() < 2:
		if evento.position.distance_to(_premuto_a) > Stile.SOGLIA_DEL_TRASCINAMENTO:
			_trascinato = true
		if _trascinato:
			mossa = true
			centro -= evento.relative / zoom
			_tieni_dentro()
	elif evento is InputEventMagnifyGesture:
		ingrandisci(evento.factor, evento.position)
	elif evento is InputEventPanGesture:
		mossa = true
		centro += evento.delta * 8.0 / zoom
		_tieni_dentro()
	else:
		return
	accept_event()


# ---------- il disegno ----------

func _draw() -> void:
	var posizioni := FormaDellAlbero.posizioni()
	var spessore := Stile.SPESSORE_DELLE_LINEE_DELL_ALBERO
	var linea := Stile.C_LINEA_DELL_ALBERO
	for id in visibili:
		var g: String = Albero.nodo_dell_albero(id).get("genitore", "")
		if g == "" or not g in visibili:
			continue
		# Il primo nodo di un ramo e legato al suo elemento del tronco da una linea curva, lungo la barra e la spina del
		# braccio; gli altri nodi da una linea dritta al genitore. La barra, il tronco, ha la linea dorata.
		var percorso := FormaDellAlbero.percorso(id)
		if percorso.is_empty():
			var del_tronco: bool = id in FormaDellAlbero.tronco() and g in FormaDellAlbero.tronco()
			draw_line(nel_riquadro(posizioni[g]), nel_riquadro(posizioni[id]), Stile.C_DISCO if del_tronco else linea,
				spessore * (2.0 if del_tronco else 1.0), true)
		else:
			var punti := PackedVector2Array()
			for q in percorso:
				punti.append(nel_riquadro(q))
			draw_polyline(punti, Color(linea, 0.55), spessore, true)
	for l in linee_tratteggiate_visibili():
		draw_dashed_line(nel_riquadro(posizioni[l[0]]), nel_riquadro(posizioni[l[1]]), linea, spessore,
			Stile.TRATTO_DELLE_LINEE_TRATTEGGIATE)
	# Il raggio cresce con lo zoom, ma non scende sotto un minimo, perche da lontano un nodo resti un punto che si vede.
	var raggio := maxf(Stile.RAGGIO_DEL_NODO_DELL_ALBERO * zoom, 5.0)
	for id in visibili:
		var c := nel_riquadro(posizioni[id])
		if not Rect2(Vector2.ZERO, size).grow(raggio * 2.0).has_point(c):
			continue
		disegna_il_nodo(self, c, raggio, String(Albero.nodo_dell_albero(id)["tipo"]), stati[id])
		var massimo := Albero.livello_massimo(id)
		var livello := partita.albero.livello(id)
		if massimo > 1 and stati[id] != Stato.DA_SCOPRIRE:
			# Il livello di un nodo con piu acquisti: un arco verde attorno, che si chiude al massimo (al posto dei
			# pallini, R-COS-840).
			draw_arc(c, raggio * 1.45, 0.0, TAU, 32, Color(Stile.C_LINEA_DELL_ALBERO, 0.6), maxf(2.0, raggio * 0.14))
			if livello > 0:
				draw_arc(c, raggio * 1.45, -PI / 2.0, -PI / 2.0 + TAU * livello / massimo, 32, Stile.C_SECONDO,
					maxf(2.0, raggio * 0.14))


## Le linee tratteggiate che si vedono: quelle con tutti e due i nodi visibili (scelta di Claude, Proposta).
func linee_tratteggiate_visibili() -> Array:
	return AlberoDegliElementi.LINEE_TRATTEGGIATE.filter(func(l): return l[0] in visibili and l[1] in visibili)


## Un nodo: la forma del suo tipo, piena del colore del suo stato (scelta di design "Forma tipo, colore stato"). Un nodo da
## scoprire e un cerchio tratteggiato con il punto di domanda. Le forme sono piene e semplici, come le icone a Lastre
## (R-GEN-406), perche si leggano anche piccole.
static func disegna_il_nodo(dove: CanvasItem, c: Vector2, r: float, tipo: String, stato: Stato) -> void:
	if stato == Stato.DA_SCOPRIRE:
		var passi := 16
		for i in passi:
			if i % 2 == 0:
				dove.draw_arc(c, r * 0.9, TAU * i / passi, TAU * (i + 1) / passi, 4, Stile.C_SPENTO, maxf(1.5, r * 0.1))
		var carattere := Stile.carattere_dei_titoli()
		var grandezza := maxi(int(r * 1.1), 8)
		var misura := carattere.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, grandezza)
		dove.draw_string(carattere, c + Vector2(-misura.x / 2.0, grandezza * 0.36), "?", HORIZONTAL_ALIGNMENT_LEFT, -1,
			grandezza, Stile.C_SPENTO)
		return
	var colore := colore_dello_stato(stato)
	var punti := func(lati: int, giro: float, raggi: Array) -> PackedVector2Array:
		var v := PackedVector2Array()
		for i in lati:
			var a := giro + TAU * i / lati
			v.append(c + Vector2(cos(a), sin(a)) * r * float(raggi[i % raggi.size()]))
		return v
	match tipo:
		"Elemento":
			dove.draw_circle(c, r * 0.85, colore)
		"Potenziamento":
			dove.draw_colored_polygon(punti.call(3, -PI / 2.0, [1.0]), colore)
		"Evento":
			dove.draw_colored_polygon(punti.call(4, -PI / 2.0, [0.95]), colore)
		"Meccanica":
			dove.draw_colored_polygon(punti.call(6, -PI / 2.0, [0.9]), colore)
		"Classe":
			dove.draw_colored_polygon(punti.call(8, -PI / 2.0, [1.0, 0.42]), colore)
		"Ricetta":
			dove.draw_rect(Rect2(c - Vector2(r, r) * 0.72, Vector2(r, r) * 1.44), colore)
		"Apertura":
			dove.draw_arc(c, r * 0.68, 0.0, TAU, 32, colore, r * 0.36)
		_:
			dove.draw_circle(c, r * 0.85, colore)
