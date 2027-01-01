class_name MappaDellaRagnatela
extends Control
## La mappa della ragnatela del capitolo 7, disegnata dai dati: i filamenti sono fiumi di gas, larghi quanto portano
## nell'ultimo reset (R-COS-485), e il filamento scelto e d'oro (R-COS-2379); i nodi sono foschie fredde quando sono
## spenti, gruppi di galassie quando sono accesi, e un ammasso ne ha tante dentro il gas caldo rosa (R-COS-438); i vuoti
## sono i posti senza materia, che si allargano con quella scorsa (R-COS-484). Un nodo che attira da fuori la mappa ha i
## filamenti tenui che escono dal bordo (R-COS-1029). Legge la partita (logica/ragnatela.gd) e non rifa i conti
## (R-GEN-327).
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
## Quanto dura l'accensione di un filamento o di un nodo, in secondi.
const DURATA_DEL_RACCONTO := 4.4

var partita: Partita
## Il nodo toccato: cambia solo il suo anello, la rete resta com'e.
var nodo_scelto := "":
	set(nuovo):
		if nuovo != nodo_scelto:
			nodo_scelto = nuovo
			queue_redraw()
## I punti a caso dei filamenti, sempre gli stessi: si calcolano una volta.
var _semi: Array = []
## La rete ferma e cio che si muove stanno in due disegni diversi: mentre qualcosa si accende la rete non si rifa.
var _rete := Control.new()
var _sopra := Control.new()
var _punti: PackedVector2Array
var _colori: PackedColorArray
var _trama: PackedVector2Array
var _gia_vista := false
var _filamenti_visti := []
var _nodi_visti := []
var _filamenti_nuovi := []
var _nodi_nuovi := []
## Quanto e passato dell'accensione, da 0 a 1.
var _racconto := 1.0


func _init(la_partita: Partita) -> void:
	partita = la_partita
	custom_minimum_size = Vector2(0, Stile.ALTEZZA_MINIMA_DELLA_MAPPA)
	mouse_filter = Control.MOUSE_FILTER_PASS
	var caso := RandomNumberGenerator.new()
	caso.seed = 1996
	for i in Stile.SEMI_DELLA_RAGNATELA:
		_semi.append([caso.randf(), caso.randf() - 0.5, caso.randf(), caso.randf()])
	for tela in [_rete, _sopra]:
		tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(tela)
	# La rete sta sotto i nomi e l'anello, che disegna la mappa.
	_rete.show_behind_parent = true
	_rete.draw.connect(_disegna_la_rete)
	_sopra.draw.connect(_disegna_cio_che_si_accende)
	resized.connect(_ridisegna_tutto)
	set_process(false)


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
	if nodo_scelto != "":
		draw_arc(punto(nodo_scelto), raggio_del_nodo(nodo_scelto) + Stile.STACCO_DELL_ANELLO_DEL_NODO, 0.0, TAU, 48,
			Stile.C_INCHIOSTRO, Stile.SPESSORE_DELL_ANELLO_DEL_NODO_SCELTO, true)
	_disegna_i_nomi()


## Tutto il gas della mappa in un disegno solo, che resta com'e finche non cambia la partita.
func _disegna_la_rete() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	_punti = PackedVector2Array()
	_colori = PackedColorArray()
	_trama = PackedVector2Array()
	_metti_la_materia_dei_vuoti()
	_metti_i_grani_verso_fuori()
	var r := partita.ragnatela
	var flusso_massimo := 0.0
	for f in r.ultimi_flussi_dei_filamenti:
		flusso_massimo = maxf(flusso_massimo, float(f["flusso"]))
	for i in Ragnatela.FILAMENTI.size():
		var quota := 0.2
		if flusso_massimo > 0.0 and i < r.ultimi_flussi_dei_filamenti.size():
			quota = float(r.ultimi_flussi_dei_filamenti[i]["flusso"]) / flusso_massimo
		_metti_il_filamento(i, quota)
	for n in Ragnatela.NODI:
		_metti_il_nodo(n)
	VeliDiGas.manda(_rete, _punti, _colori, _trama)


func _nuvola(dove: Vector2, raggio: float, colore: Color, seme: int) -> void:
	VeliDiGas.aggiungi(dove, Transform2D(seme * 2.4, Vector2.ONE * raggio * VeliDiGas.QUANTO_SBORDA, 0.0, Vector2.ZERO),
		colore, seme, _punti, _colori, _trama)


func _grano(dove: Vector2, raggio: float, colore: Color) -> void:
	VeliDiGas.aggiungi_un_grano(dove, raggio, colore, _punti, _colori, _trama)


## La poca materia tra i filamenti: il vuoto e il posto da cui se n'e andata, e si allarga con la materia scorsa
## (R-COS-484). Con le pareti accese l'orlo del vuoto si vede (R-COS-508).
func _metti_la_materia_dei_vuoti() -> void:
	var apertura := partita.ragnatela.apertura_dei_vuoti()
	for v in Ragnatela.VUOTI.size():
		var nodi := _nodi_del_vuoto(v)
		var angoli: Array[Vector2] = [punto(nodi[0]), punto(nodi[1]), punto(nodi[2])]
		var centro := (angoli[0] + angoli[1] + angoli[2]) / 3.0
		var dentro := INF
		for k in 3:
			dentro = minf(dentro, centro.distance_to(Geometry2D.get_closest_point_to_segment(centro, angoli[k],
				angoli[(k + 1) % 3])))
		var raggio := dentro * lerpf(Stile.VUOTO_CHIUSO, Stile.VUOTO_APERTO, apertura)
		for i in Stile.NUVOLE_INTORNO_AI_VUOTI:
			# Un posto a caso nel triangolo dei tre nodi.
			var a := PezziDelFondale.caso(i + v * 200)
			var b := PezziDelFondale.caso(i + v * 200 + 71)
			if a + b > 1.0:
				a = 1.0 - a
				b = 1.0 - b
			var dove := angoli[0] + (angoli[1] - angoli[0]) * a + (angoli[2] - angoli[0]) * b
			var resta := smoothstep(raggio * 0.8, raggio * 1.5, dove.distance_to(centro))
			if resta > 0.0:
				_nuvola(dove, Stile.NUVOLA_INTORNO_AI_VUOTI, Color(Stile.C_FILAMENTO_SPENTO, 0.26 * resta), i)
		if partita.ragnatela.pareti_accese(v):
			for i in Stile.NUVOLE_DELL_ORLO_DEL_VUOTO:
				var verso := Vector2.from_angle(TAU * i / Stile.NUVOLE_DELL_ORLO_DEL_VUOTO)
				_nuvola(centro + verso * raggio, Stile.NUVOLA_DELL_ORLO_DEL_VUOTO, Color(Stile.C_FILAMENTO_ACCESO, 0.3), i)


func _nodi_del_vuoto(v: int) -> Array:
	var nodi := []
	for f in Ragnatela.VUOTI[v]:
		for n in Ragnatela.FILAMENTI[f]:
			if not n in nodi:
				nodi.append(n)
	return nodi


## I filamenti tenui verso fuori la mappa dei nodi che attirano: tre file di grani che si spengono.
func _metti_i_grani_verso_fuori() -> void:
	for n in VERSO_FUORI:
		if float(partita.ragnatela.ultima_massa_da_fuori.get(n, 0.0)) <= 0.0:
			continue
		var verso: Vector2 = VERSO_FUORI[n].normalized()
		for k in 3:
			var giro := verso.rotated(-0.35 + 0.35 * k)
			for i in Stile.GRANI_VERSO_FUORI:
				var lontano := raggio_del_nodo(n) * 0.7 + i * Stile.PASSO_VERSO_FUORI
				var mosso := (PezziDelFondale.caso(i + k * 9) - 0.5) * Stile.PASSO_VERSO_FUORI
				var p := punto(n) + giro * lontano + giro.orthogonal() * mosso
				var forza := 1.0 - float(i) / Stile.GRANI_VERSO_FUORI
				_nuvola(p, Stile.NUVOLA_VERSO_FUORI, Color(Stile.C_FILAMENTO_ACCESO, 0.35 * forza), i + k)
				_grano(p, Stile.GRANO_DEL_FILAMENTO, Color(Stile.C_FILAMENTO_ACCESO, 0.7 * forza))


## Il posto lungo un filamento, che curva appena: "lungo" va da 0 a 1, "di_lato" in punti.
func _lungo_il_filamento(i: int, lungo: float, di_lato: float) -> Vector2:
	var a := punto(Ragnatela.FILAMENTI[i][0])
	var b := punto(Ragnatela.FILAMENTI[i][1])
	var curva := Stile.CURVA_DEL_FILAMENTO if i % 2 else -Stile.CURVA_DEL_FILAMENTO
	return a.lerp(b, lungo) + (b - a).orthogonal().normalized() * (sin(lungo * PI) * curva + di_lato)


## Un filamento: un fiume di gas con i suoi grani, piu fitto e largo quanto piu porta.
func _metti_il_filamento(i: int, quota: float) -> void:
	# A mappa ferma il filamento scelto non porta piu niente, e non si distingue (R-COS-1860).
	var scelto := i == partita.ragnatela.filamento_scelto and not partita.finale.mappa_ferma()
	var acceso: bool = i in partita.ragnatela.filamenti_accesi
	var colore: Color = Stile.C_FILAMENTO_SPENTO
	if scelto:
		colore = Stile.C_FILAMENTO_SCELTO
	elif acceso:
		colore = Stile.C_FILAMENTO_ACCESO
	var raro: Color = Stile.C_FILAMENTO_RARO if scelto or acceso else colore.lightened(0.2)
	var largo: float = Stile.LARGHEZZA_DEL_FILAMENTO.x + Stile.LARGHEZZA_DEL_FILAMENTO.y * quota
	var quante := int(Stile.NUVOLE_DEL_FILAMENTO.x + Stile.NUVOLE_DEL_FILAMENTO.y * quota)
	for k in quante:
		var s: Array = _semi[(k + i * 97) % _semi.size()]
		var lungo := (k + float(s[0])) / quante
		var dove := _lungo_il_filamento(i, lungo, float(s[1]) * largo * 0.7)
		_nuvola(dove, largo * (0.5 + 0.45 * float(s[2])), Color(raro if k % 5 == 0 else colore, 0.5 + 0.3 * float(s[3])), k)
	for k in quante * 4:
		var s: Array = _semi[(k + i * 53) % _semi.size()]
		var dove := _lungo_il_filamento(i, float(s[0]), float(s[1]) * largo * 1.5)
		var chiaro := (raro if k % 5 == 0 else colore).lightened(0.25)
		_grano(dove, Stile.GRANO_DEL_FILAMENTO * (0.6 + float(s[2])), Color(chiaro, 0.45 + 0.5 * float(s[3])))


## Un nodo: gas e galassie viste da lontano, che sono macchie di luce. Spento e una foschia fredda; un gruppo ha qualche
## galassia; un ammasso ne ha tante, dentro il gas caldo rosa che brilla (R-COS-438).
func _metti_il_nodo(n: String) -> void:
	var c := punto(n)
	var r := partita.ragnatela
	var ammasso := r.e_un_ammasso(n, Capitolo7.livelli_dei_nodi(partita))
	var acceso: bool = ammasso or n in r.nodi_accesi
	var raggio := raggio_del_nodo(n)
	var seme := Ragnatela.NODI.find(n) * 40
	var gas: Color = ColoriDegliOggetti.GAS_DELL_AMMASSO if ammasso \
		else (Stile.C_GAS_DEL_GRUPPO if acceso else Stile.C_NODO_SPENTO)
	for i in Stile.NUVOLE_DEL_NODO:
		_nuvola(c + _a_caso_nel_nodo(seme + i) * raggio * 0.6, raggio * (0.45 + 0.3 * PezziDelFondale.caso(seme + i + 5)),
			Color(gas, 0.5), seme + i)
	for i in Stile.GRANI_DEL_NODO * (2 if ammasso else 1):
		_grano(c + _a_caso_nel_nodo(seme + i + 300) * raggio, Stile.GRANO_DEL_FILAMENTO,
			Color(gas.lightened(0.4), 0.7))
	if not acceso:
		return
	for i in Stile.GALASSIE_DI_UN_NODO[1 if ammasso else 0]:
		var qui := c + _a_caso_nel_nodo(seme + i * 3 + 600) * raggio * 0.75
		var misura: float = Stile.GALASSIA_ACCESA * (0.7 + 0.6 * PezziDelFondale.caso(seme + i + 77))
		var colore: Color = Stile.C_GALASSIE[(seme + i) % Stile.C_GALASSIE.size()]
		# Vista di taglio: una nuvola schiacciata con il suo nucleo chiaro.
		var forma := Transform2D(PezziDelFondale.caso(seme + i + 3) * PI, Vector2(misura, misura * 0.45)
			* VeliDiGas.QUANTO_SBORDA, 0.0, Vector2.ZERO)
		VeliDiGas.aggiungi(qui, forma, colore, i, _punti, _colori, _trama)
		_grano(qui, misura * 0.5, Stile.C_NUCLEO_DELLA_GALASSIA)


## Un posto a caso in un tondo di raggio 1, piu fitto verso il centro.
static func _a_caso_nel_nodo(seme: int) -> Vector2:
	return Vector2.from_angle(PezziDelFondale.caso(seme) * TAU) * pow(PezziDelFondale.caso(seme + 9), 0.8)


# ---------- cio che si accende ----------

## Da chiamare quando la partita e cambiata: ridisegna, e racconta i filamenti e i nodi accesi dall'ultima volta che la
## mappa si e vista (R-COS-2379). La prima volta non c'e un prima, e non si racconta niente.
func cambia() -> void:
	var filamenti: Array = partita.ragnatela.filamenti_accesi.duplicate()
	var nodi: Array = partita.ragnatela.nodi_accesi.duplicate()
	if _gia_vista:
		# Un racconto gia partito va avanti, se non c'e niente di nuovo da raccontare.
		var accesi := filamenti.filter(func(f): return not f in _filamenti_visti)
		var nati := nodi.filter(func(n): return not n in _nodi_visti)
		if not accesi.is_empty() or not nati.is_empty():
			_filamenti_nuovi = accesi
			_nodi_nuovi = nati
			_racconto = 0.0
			set_process(true)
	_gia_vista = true
	_filamenti_visti = filamenti
	_nodi_visti = nodi
	_ridisegna_tutto()


func _ridisegna_tutto() -> void:
	queue_redraw()
	_rete.queue_redraw()


func _process(delta: float) -> void:
	_racconto = minf(1.0, _racconto + delta / DURATA_DEL_RACCONTO)
	# La rete non si rifa: si ridisegna solo cio che si muove.
	_sopra.queue_redraw()
	if _racconto >= 1.0:
		set_process(false)


## I grani che corrono lungo i filamenti nuovi verso i nodi, e il lampo dei nodi nuovi.
func _disegna_cio_che_si_accende() -> void:
	if _racconto >= 1.0:
		return
	_punti = PackedVector2Array()
	_colori = PackedColorArray()
	_trama = PackedVector2Array()
	for i in _filamenti_nuovi:
		for k in Stile.GRANI_CHE_CORRONO:
			var s: Array = _semi[k]
			var lungo := fposmod(float(s[0]) + _racconto * 1.6, 1.0)
			var forza := sin(PI * _racconto) * minf(1.0, minf(lungo, 1.0 - lungo) * 8.0)
			_grano(_lungo_il_filamento(i, lungo, float(s[1]) * Stile.LARGHEZZA_DEL_FILAMENTO.x),
				Stile.GRANO_DEL_FILAMENTO * 2.0, Color(Stile.C_NUCLEO_DELLA_GALASSIA, forza))
	if not _punti.is_empty():
		VeliDiGas.manda(_sopra, _punti, _colori, _trama)
	for n in _nodi_nuovi:
		LuciECorpi.raggi(_sopra, punto(n), Stile.LAMPO_DEL_NODO, LuciECorpi.tra(_racconto, 0.33, 0.6),
			LuciECorpi.LUCE_CALDA, Stile.C_FILAMENTO_RARO, 40)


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
