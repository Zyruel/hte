class_name AlberoDisegnato
extends Control
## L'albero degli elementi a spirale, come una galassia, disegnato in codice senza file d'immagine (prompt 92): i nodi
## dove li mette FormaDellAlbero, legati dalla linea piena al genitore e dalle linee tratteggiate delle seconde vie
## (R-COS-1444, R-COS-1628). Si trascina in tutte le direzioni e si ingrandisce con due dita, con la rotella sul PC e con
## i bottoni + e - (scelta di design "Gesti e bottoni"). Toccando un nodo si apre la sua scheda.
##
## Un nodo non ha il nome (scelta di design, con il motivo "Una mappa pulita"): la forma dice il tipo, il colore lo stato
## (scelta di design "Forma tipo, colore stato"). Quali nodi si vedono lo dice R-COS-1676, un figlio alla volta; finche i
## suoi requisiti non ci sono tutti un nodo e un punto di domanda (R-COS-1443), in 3D come gli altri (prompt 103). Se si
## vede e quale stato ha lo dice la logica (Partita): qui si disegna (R-GEN-327).
##
## La scoperta si vede (prompt 103): quando un nodo si apre, comprato o preso dal tronco, fa un balzo con un lampo e un
## anello verde che si allarga; poi il figlio che compare cresce dal nulla, con la sua linea che parte dal genitore; e
## intanto la luce della galassia attorno si accende piano (R-COS-1669). La mappa confronta cio che si vede con cio che il
## giocatore ha visto l'ultima volta: cosi un nodo del tronco preso nel riepilogo del reset si anima quando la mappa si
## apre, e un acquisto fatto dalla scheda si anima quando la scheda si chiude.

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
## Lo sfondo della galassia, sotto le linee e i nodi, che si accende con i nodi aperti (R-COS-1668, R-COS-1669).
var sfondo := SfondoDellAlbero.new()
## La galassia di sbieco (R-COS-1670) con i nodi solidi 3D (R-COS-1671, SolidiDellAlbero): l'angolo della camera sul
## piano, in gradi. Di serie 45 (scelta di design); l'opzione di prova --albero-3d=GRADI lo cambia, e 0 e la mappa piatta.
static var alto_in_3d := 45.0
## Quanto si schiaccia in altezza il piano della galassia sullo schermo: 1 piatta, meno di 1 di sbieco. Lo zoom in altezza
## e zoom * schiaccia: cosi lo sfondo, le linee e il tocco seguono la stessa inclinazione dei solidi.
var schiaccia := 1.0
var solidi: SolidiDellAlbero
## Solo per le prove sul telefono (bottoni di debug della schermata): tutti i nodi a schermo come aperti, senza cambiare
## la partita. Serve a misurare la mappa piena anche con un salvataggio vero.
var tutti_in_prova := false

## Le animazioni della scoperta (prompt 103), in secondi: il balzo del nodo che si apre, l'anello verde che si allarga,
## il figlio che cresce, quanto aspetta il figlio dopo l'apertura, e la luce che si accende.
const DURATA_DEL_BALZO := 0.5
const DURATA_DELL_ANELLO := 0.8
const DURATA_DELLA_CRESCITA := 0.55
const ATTESA_DEL_FIGLIO := 0.35
const DURATA_DELLA_LUCE := 1.2
## Cio che il giocatore ha visto l'ultima volta sulla mappa, {id: [stato, livello]}: e di tutte le schermate dell'albero,
## perche la schermata si puo rifare e la differenza resta da mostrare. Vuoto all'avvio del gioco: la prima volta non si
## anima niente.
static var _visto_l_ultima_volta: Dictionary = {}


## Dimentica cio che si e visto: serve quando la partita viene sostituita (un codice importato), perche la variabile
## statica sopravvive alla scena che riparte e farebbe animare, o nascondere, nodi che non sono cambiati.
static func dimentica_il_visto() -> void:
	_visto_l_ultima_volta.clear()


## Se una finestra copre la mappa: la schermata dice come saperlo. Coperta, la mappa non cambia e aspetta.
var coperta: Callable = func(): return false
## Se la mappa e in una scena, dove qualcuno la guarda: fuori (nelle prove) cambia subito e non si anima. Le prove delle
## animazioni lo cambiano, perche girano fuori da una scena.
var in_scena: Callable = func(): return is_inside_tree()
## Le animazioni in corso, {id: {"tipo": "apre" o "compare", "colore_prima": Color, "attesa": secondi}}, il tempo da
## quando sono partite, e l'aspetto di adesso dei nodi animati, per SolidiDellAlbero.inquadra.
var _animazioni: Dictionary = {}
var _tempo := 0.0
var _aspetto: Dictionary = {}


func _init(la_partita: Partita) -> void:
	partita = la_partita
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(sfondo)
	set_process(false)
	if alto_in_3d > 0.0:
		cambia_vista(alto_in_3d)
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
	# Un nodo del tronco pronto si prende adesso, con un tocco (R-COS-1677): arancio, come cio che si compra.
	if AlberoDegliElementi.pronto(p.albero, id):
		return Stato.COMPRABILE
	var c := p.albero.costo(id)
	if p.nodo_aperto(id) and c > 0 and p.mancano_per_il_nodo(id) == 0 and not p.chiusura_del_sole:
		return Stato.COMPRABILE
	# Aperto: al massimo, o con altri livelli che la metallicita non paga ancora (l'arco dice quanti).
	return Stato.APERTO if AlberoDegliElementi.aperto(p.albero, id) else Stato.NOTO


## Il colore di uno stato: verde aperto, arancio si compra (l'arancio e di cio che compra, R-GEN-350), spento noto.
static func colore_dello_stato(stato: Stato) -> Color:
	match stato:
		Stato.APERTO:
			return Stile.C_NODO_APERTO_DELL_ALBERO
		Stato.COMPRABILE:
			return Stile.C_ACCENTO
		Stato.NOTO:
			return Stile.C_LINEA_DELL_ALBERO
	return Stile.C_NODO_DA_SCOPRIRE_DELL_ALBERO


func aggiorna() -> void:
	var visti := ""
	var nuovi_visibili := []
	var nuovi_stati := {}
	for n in Albero.NODI_DELL_ALBERO:
		var id: String = n["id"]
		if not tutti_in_prova and not partita.nodo_visibile(id):
			continue
		nuovi_visibili.append(id)
		nuovi_stati[id] = Stato.APERTO if tutti_in_prova else stato_del_nodo(partita, id)
		visti += "%s:%d," % [id, nuovi_stati[id]] + str(partita.albero.livello(id))
	if visti == _visti:
		return
	# Una mappa nascosta o coperta da una finestra non cambia: il giocatore vedra la differenza, animata, quando torna a
	# guardarla. Fuori dalla scena (nelle prove) cambia subito.
	var guardata: bool = not in_scena.call() or ((is_visible_in_tree() or not is_inside_tree()) and not coperta.call())
	if not guardata and not tutti_in_prova:
		return
	var prima := stati.duplicate()
	_visti = visti
	visibili = nuovi_visibili
	stati = nuovi_stati
	var animate := false
	if in_scena.call() and not tutti_in_prova:
		animate = _anima_le_differenze(prima)
		for id in visibili:
			_visto_l_ultima_volta[id] = [stati[id], partita.albero.livello(id)]
	sfondo.accendi(visibili, stati, animate)
	queue_redraw()


## Le animazioni della differenza tra cio che si vede adesso e cio che il giocatore ha visto l'ultima volta: un nodo
## aperto o salito di livello si apre, un nodo nuovo compare. Vero se ce n'e almeno una.
func _anima_le_differenze(prima: Dictionary) -> bool:
	if _visto_l_ultima_volta.is_empty():
		return false
	var nuove := {}
	for id in visibili:
		var visto: Array = _visto_l_ultima_volta.get(id, [])
		if visto.is_empty():
			nuove[id] = {"tipo": "compare"}
		elif (stati[id] == Stato.APERTO and visto[0] != Stato.APERTO) or partita.albero.livello(id) > int(visto[1]):
			nuove[id] = {"tipo": "apre", "colore_prima": colore_dello_stato(prima.get(id, visto[0]))}
	if nuove.is_empty():
		return false
	var c_e_un_apertura := nuove.values().any(func(a): return a["tipo"] == "apre")
	for id in nuove:
		nuove[id]["attesa"] = ATTESA_DEL_FIGLIO if nuove[id]["tipo"] == "compare" and c_e_un_apertura else 0.0
	_animazioni = nuove
	_tempo = 0.0
	_calcola_l_aspetto()
	set_process(true)
	return true


## Solo per le prove sul telefono (bottone Anima): rifa l'animazione dell'ultimo nodo aperto che ha un figlio che si vede,
## come se si fosse aperto adesso, con i suoi figli che compaiono.
func prova_l_animazione() -> void:
	var nodi := {}
	for id in visibili:
		var g: String = Albero.nodo_dell_albero(id).get("genitore", "")
		if g != "" and g in visibili and stati[g] == Stato.APERTO:
			nodi = {g: {"tipo": "apre", "colore_prima": colore_dello_stato(Stato.COMPRABILE), "attesa": 0.0}}
			nodi[id] = {"tipo": "compare", "attesa": ATTESA_DEL_FIGLIO}
	if nodi.is_empty():
		return
	_animazioni = nodi
	_tempo = 0.0
	_calcola_l_aspetto()
	set_process(true)


func _process(delta: float) -> void:
	_tempo += delta
	_calcola_l_aspetto()
	sfondo.mescola(smoothstep(0.15, 0.15 + DURATA_DELLA_LUCE, _tempo))
	if _tempo > ATTESA_DEL_FIGLIO + maxf(DURATA_DELLA_CRESCITA, DURATA_DELLA_LUCE) + 0.2:
		_animazioni.clear()
		_aspetto.clear()
		sfondo.mescola(1.0)
		set_process(false)
	queue_redraw()


## L'aspetto di ogni nodo animato al tempo di adesso: la misura, il bagliore, il colore.
func _calcola_l_aspetto() -> void:
	_aspetto.clear()
	for id in _animazioni:
		var a: Dictionary = _animazioni[id]
		var t: float = _tempo - float(a["attesa"])
		var nuovo := colore_dello_stato(stati[id])
		if a["tipo"] == "apre":
			# Un balzo: cresce e torna, con un lampo bianco all'inizio, e il colore passa a quello nuovo.
			var k := clampf(t / DURATA_DEL_BALZO, 0.0, 1.0)
			_aspetto[id] = {"misura": 1.0 + 0.55 * sin(PI * k), "bagliore": 0.75 * maxf(0.0, 1.0 - t / 0.45),
				"colore": (a["colore_prima"] as Color).lerp(nuovo, clampf(t / 0.3, 0.0, 1.0))}
		else:
			# Cresce dal nulla e supera appena la sua misura prima di fermarsi.
			_aspetto[id] = {"misura": _supera(clampf(t / DURATA_DELLA_CRESCITA, 0.0, 1.0)), "bagliore": 0.0,
				"colore": nuovo}


## Da 0 a 1, con un piccolo salto oltre 1 prima di fermarsi (in inglese "ease out back").
static func _supera(k: float) -> float:
	var c := 1.7
	var u := k - 1.0
	return 1.0 + (c + 1.0) * u * u * u + c * u * u


## Quanta parte della linea dal genitore si vede, per un nodo che compare: parte un poco prima del nodo.
func _parte_della_linea(id: String) -> float:
	if not _animazioni.has(id) or _animazioni[id]["tipo"] != "compare":
		return 1.0
	return clampf((_tempo - float(_animazioni[id]["attesa"]) + 0.15) / 0.4, 0.0, 1.0)


## La vista della prova del prompt 102: 0 la mappa piatta, altrimenti la galassia guardata da quei gradi, con i solidi.
func cambia_vista(gradi: float) -> void:
	alto_in_3d = gradi
	if solidi != null:
		remove_child(solidi)
		solidi.queue_free()
		solidi = null
	schiaccia = 1.0
	if gradi > 0.0:
		schiaccia = SolidiDellAlbero.schiaccia_per(gradi)
		solidi = SolidiDellAlbero.new(gradi)
		add_child(solidi)
		# Subito sopra lo sfondo: i bottoni dello zoom, aggiunti dopo dalla schermata, restano sopra i solidi.
		move_child(solidi, sfondo.get_index() + 1)
	if mossa:
		_tieni_dentro()
	else:
		inquadra_i_visibili()
	queue_redraw()


## Accende o spegne tutti i nodi a schermo, per la prova.
func cambia_tutti_in_prova() -> void:
	tutti_in_prova = not tutti_in_prova
	_visti = ""
	aggiorna()
	if not mossa:
		inquadra_i_visibili()


# ---------- lo zoom e il trascinamento ----------

## Lo zoom piu lontano: tutta la galassia nel riquadro.
func zoom_minimo() -> float:
	var r := FormaDellAlbero.rettangolo().grow(Stile.PASSO_DEL_BRACCIO)
	if size.x <= 0.0 or size.y <= 0.0:
		return 0.1
	return minf(minf(size.x / r.size.x, size.y / (r.size.y * schiaccia)), Stile.ZOOM_MASSIMO_DELL_ALBERO)


## Inquadra i nodi che si vedono: all'inizio pochi, vicini, e grandi; a fine partita tutta la galassia.
func inquadra_i_visibili() -> void:
	if visibili.is_empty() or size.x <= 0.0:
		return
	var r := FormaDellAlbero.rettangolo(visibili).grow(Stile.PASSO_DEL_BRACCIO)
	zoom = clampf(minf(size.x / r.size.x, size.y / (r.size.y * schiaccia)), zoom_minimo(),
		Stile.ZOOM_MASSIMO_DELL_ALBERO)
	centro = r.get_center()
	queue_redraw()


## Ingrandisce, o rimpicciolisce con un fattore sotto 1, tenendo fermo il punto dello schermo dato.
func ingrandisci(fattore: float, attorno: Vector2) -> void:
	mossa = true
	var punto := dal_riquadro(attorno)
	zoom = clampf(zoom * fattore, zoom_minimo(), Stile.ZOOM_MASSIMO_DELL_ALBERO)
	centro = punto - (attorno - size / 2.0) / _scala()
	_tieni_dentro()


## Il centro non esce dalla galassia: si trascina fino ai suoi bordi, non oltre.
func _tieni_dentro() -> void:
	var r := FormaDellAlbero.rettangolo()
	centro = centro.clamp(r.position, r.end)
	queue_redraw()


## Lo zoom in larghezza e in altezza: in altezza il piano inclinato si schiaccia.
func _scala() -> Vector2:
	return Vector2(zoom, zoom * schiaccia)


func nel_riquadro(punto: Vector2) -> Vector2:
	return (punto - centro) * _scala() + size / 2.0


func dal_riquadro(punto: Vector2) -> Vector2:
	return (punto - size / 2.0) / _scala() + centro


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
			centro -= evento.relative / _scala()
			_tieni_dentro()
	elif evento is InputEventMagnifyGesture:
		ingrandisci(evento.factor, evento.position)
	elif evento is InputEventPanGesture:
		mossa = true
		centro += evento.delta * 8.0 / _scala()
		_tieni_dentro()
	else:
		return
	accept_event()


# ---------- il disegno ----------

func _draw() -> void:
	sfondo.inquadra(zoom, centro, schiaccia)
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
		var parte := _parte_della_linea(id)
		if parte <= 0.0:
			continue
		if percorso.is_empty():
			var del_tronco: bool = id in FormaDellAlbero.tronco() and g in FormaDellAlbero.tronco()
			var da := nel_riquadro(posizioni[g])
			draw_line(da, da.lerp(nel_riquadro(posizioni[id]), parte), Stile.C_DISCO if del_tronco else linea,
				spessore * (2.0 if del_tronco else 1.0), true)
		else:
			var punti := PackedVector2Array()
			for q in percorso:
				punti.append(nel_riquadro(q))
			punti = _taglia(punti, parte)
			if punti.size() >= 2:
				draw_polyline(punti, Color(linea, 0.55), spessore, true)
	for l in linee_tratteggiate_visibili():
		draw_dashed_line(nel_riquadro(posizioni[l[0]]), nel_riquadro(posizioni[l[1]]), linea, spessore,
			Stile.TRATTO_DELLE_LINEE_TRATTEGGIATE)
	# Il raggio cresce con lo zoom, ma non scende sotto un minimo, perche da lontano un nodo resti un punto che si vede.
	var raggio := maxf(Stile.RAGGIO_DEL_NODO_DELL_ALBERO * zoom, 5.0)
	if solidi != null:
		solidi.inquadra(zoom, centro, raggio, visibili, stati, _aspetto)
	for id in visibili:
		var c := nel_riquadro(posizioni[id])
		if not Rect2(Vector2.ZERO, size).grow(raggio * 4.0).has_point(c):
			continue
		var come: Dictionary = _aspetto.get(id, {})
		var r: float = raggio * float(come.get("misura", 1.0))
		# L'anello verde che si allarga attorno al nodo che si apre.
		if _animazioni.has(id) and _animazioni[id]["tipo"] == "apre" and _tempo < DURATA_DELL_ANELLO:
			var k := _tempo / DURATA_DELL_ANELLO
			draw_arc(c, raggio * lerpf(1.0, 3.4, sqrt(k)), 0.0, TAU, 48, Color(Stile.C_NODO_APERTO_DELL_ALBERO, 0.9 * (1.0 - k)),
				maxf(2.0, raggio * 0.18 * (1.0 - k * 0.6)), true)
		# Con i solidi in 3D qui non si disegna il nodo: e tutto nei solidi, anche quello da scoprire.
		if solidi == null:
			disegna_il_nodo(self, c, r, String(Albero.nodo_dell_albero(id)["tipo"]), stati[id], come.get("colore"))
		var massimo := Albero.livello_massimo(id)
		var livello := partita.albero.livello(id)
		if massimo > 1 and stati[id] != Stato.DA_SCOPRIRE and r > 0.0:
			# Il livello di un nodo con piu acquisti: un arco verde attorno, che si chiude al massimo (al posto dei
			# pallini, R-COS-840).
			draw_arc(c, r * 1.45, 0.0, TAU, 32, Color(Stile.C_LINEA_DELL_ALBERO, 0.6), maxf(2.0, raggio * 0.14))
			if livello > 0:
				draw_arc(c, r * 1.45, -PI / 2.0, -PI / 2.0 + TAU * livello / massimo, 32, Stile.C_NODO_APERTO_DELL_ALBERO,
					maxf(2.0, raggio * 0.14))


## I primi punti di una linea spezzata, fino a "parte" della sua lunghezza (da 0 a 1).
static func _taglia(punti: PackedVector2Array, parte: float) -> PackedVector2Array:
	if parte >= 1.0 or punti.size() < 2:
		return punti
	var lunga := 0.0
	for i in range(1, punti.size()):
		lunga += punti[i - 1].distance_to(punti[i])
	var resta := lunga * parte
	var tagliati := PackedVector2Array([punti[0]])
	for i in range(1, punti.size()):
		var d := punti[i - 1].distance_to(punti[i])
		if d >= resta:
			tagliati.append(punti[i - 1].lerp(punti[i], resta / maxf(d, 0.0001)))
			return tagliati
		resta -= d
		tagliati.append(punti[i])
	return tagliati


## Le linee tratteggiate che si vedono: quelle con tutti e due i nodi visibili (scelta di Claude, Proposta).
func linee_tratteggiate_visibili() -> Array:
	return AlberoDegliElementi.LINEE_TRATTEGGIATE.filter(func(l): return l[0] in visibili and l[1] in visibili)


## Un nodo: la forma del suo tipo, piena del colore del suo stato (scelta di design "Forma tipo, colore stato"). Un nodo da
## scoprire e un cerchio tratteggiato con il punto di domanda. Le forme sono piene e semplici, come le icone a Lastre
## (R-GEN-406), perche si leggano anche piccole.
static func disegna_il_nodo(dove: CanvasItem, c: Vector2, r: float, tipo: String, stato: Stato,
		colore_animato: Variant = null) -> void:
	if r <= 0.0:
		return
	if stato == Stato.DA_SCOPRIRE:
		var passi := 16
		for i in passi:
			if i % 2 == 0:
				dove.draw_arc(c, r * 0.9, TAU * i / passi, TAU * (i + 1) / passi, 4, Stile.C_NODO_DA_SCOPRIRE_DELL_ALBERO, maxf(1.5, r * 0.1))
		var carattere := Stile.carattere_dei_titoli()
		var grandezza := maxi(int(r * 1.1), 8)
		var misura := carattere.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, grandezza)
		dove.draw_string(carattere, c + Vector2(-misura.x / 2.0, grandezza * 0.36), "?", HORIZONTAL_ALIGNMENT_LEFT, -1,
			grandezza, Stile.C_NODO_DA_SCOPRIRE_DELL_ALBERO)
		return
	var colore: Color = colore_dello_stato(stato) if colore_animato == null else colore_animato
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
