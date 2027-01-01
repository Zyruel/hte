class_name EventiASchermo
extends Control
## Gli eventi a schermo nella scena della stella: il Grumo di gas in caduta, Berillio-8, il Raggio cosmico, il
## Brillamento di nana rossa, il Lampo gamma e onda gravitazionale, la Galassia nana in arrivo, la Collisione nel disco
## di detriti, lo Sciame di meteore e lo Scontro tra ammassi.
## Quando compare un evento e per quanto si tocca lo dice la logica (logica/eventi.gd); qui si disegna il suo moto,
## che e piu lungo e continua anche dopo, preso o no (R-COS-2245), e si ascolta il dito. Il tocco chiama
## Partita.tocca_evento, che da la ricompensa; a mostrarla e premio_dell_evento.gd.
##
## Sta nella Run sotto i pannelli: l'elenco degli elementi aperto lo copre (R-COS-733). La parte dietro la stella la
## disegna "dietro", un nodo che principale.gd mette sotto la finestra in 3D. Si ridisegna solo mentre c'e qualcosa che
## si muove (R-GEN-320).
##
## Ogni evento ha il suo disegno per la vista stella e quello per la vista strati (R-COS-2400). Mentre la camera si
## muove il punto da toccare sta tra i due posti, e il disegno e uno solo, spostato li: quello della vista stella fino
## a meta della corsa, poi quello degli strati. Senza la stella in 3D (la nube dell'innesco) c'e solo il primo, attorno
## al centro e al raggio di adesso.

## Quanto e largo, in pixel attorno all'evento, il punto che il dito deve toccare: piu grande del disegno, perche un
## dito e piu grosso di un puntatore e l'evento si muove (R-COS-802). Numeri del prototipo.
## Lo schermo del gioco e largo 720 pixel: su un telefono 100 pixel sono circa un centimetro.
const BERSAGLIO := {"Grumo di gas in caduta": 95.0, "Berillio-8": 100.0, "Raggio cosmico": 105.0,
	"Brillamento di nana rossa": 100.0, "Lampo gamma e onda gravitazionale": 105.0, "Galassia nana in arrivo": 100.0,
	"Collisione nel disco di detriti": 100.0, "Sciame di meteore": 120.0, "Scontro tra ammassi": 110.0}
## Quanto il punto da toccare sta almeno dentro i bordi della scena, anche quando il disegno ne e fuori.
const DENTRO_LA_SCENA := 40.0
## L'anello che si apre sotto il dito che prende un evento: quanto dura, e i raggi nelle misure dei disegni.
const DURATA_DEL_DITO := 0.5
const RAGGIO_DEL_DITO := [14.0, 48.0]
## Le scritte che dicono che cosa e arrivato salgono per questi secondi, poi spariscono.
const DURATA_DELLA_SCRITTA := 1.4
## La grandezza delle lettere delle scritte, il Testo (R-GEN-345), e la loro larghezza: oltre, vanno a capo.
const DIMENSIONE_DELLA_SCRITTA := Stile.CARATTERE_TESTO
const LARGHEZZA_DELLA_SCRITTA := 360.0
## Lo spazio tra una scritta e i bordi della scena, che la scritta non passa mai (A-COS-161).
const MARGINE_DELLA_SCRITTA := 8.0

## Quanto della corsa della camera, da 0 a 1, fa il disegno della vista stella; oltre c'e quello degli strati.
const META_DELLA_CORSA := 0.5
## Fin dove si vedono i disegni della vista stella, nelle misure dei disegni: sotto comincia la barra (i disegni di
## riferimento li tagliano li). La fascia scura in cima, durante un evento, e alta "ALTA_L_OMBRA_IN_CIMA": le sue tre
## tappe sono [dove, quanto e scura].
const FONDO_DEI_DISEGNI := 640.0
const ALTA_L_OMBRA_IN_CIMA := 92.0
const OMBRA_IN_CIMA := [[0.0, 0.92], [0.62, 0.72], [1.0, 0.0]]

# Colori che le immagini delle voci prendono dagli eventi: quello che si vede nella scena e nell'album e lo stesso.
const C_LAMPO := ColoriDegliOggetti.LAMPO_DELL_EVENTO

## Quanto e alto, nei disegni, il cielo dove passano gli eventi mentre si compra.
const ALTO_IL_CIELO_DEI_DISEGNI := 190.0

var partita: Partita
## Il centro della stella e il suo raggio, in pixel dentro la scena: li misura principale.gd dalla
## camera della stella (Stella.centro_e_raggio_a_schermo).
## Quanto e nata la stella appena accesa, da 0 a 1 (R-COS-2412).
var nascita := 1.0
var centro := Vector2.ZERO
var raggio := 100.0
## Vero con la stella in 3D: allora valgono i dati delle due viste, che scrive la Run (run_a_due_viste.gd), tutti in
## pixel dentro la scena: la stella vista da lontano (centro, raggio, cima del cuore), quanto la camera e entrata (da 0 a
## 1), il cielo della vista strati, e il posto nel cuore in fondo.
var stella_in_3d := false
var centro_da_lontano := Vector2.ZERO
var raggio_da_lontano := 100.0
var cima_da_lontano := Vector2.ZERO
var quanto_dentro := 0.0
var cielo_degli_strati := Rect2()
var cuore_in_fondo := Vector2.ZERO
## Sotto questa altezza, in pixel dentro la scena, c'e la barra di quanto la stella e fatta: le scritte stanno sopra.
var fondo_delle_scritte := INF
## La camera della stella in 3D, che scrive principale.gd: {"t", "strati", "su"}, con "su" i pixel per punto del suo
## disegno; "osc" quanto la stella e girata adesso, in radianti, e "gonfia" quanto e gonfia (1 da ferma). Serve a mettere
## il gas sul disco che si vede e la luce tra gli strati. Vuota senza la stella in 3D.
var camera_della_stella: Dictionary = {}
## La parte dei disegni che sta dietro la stella.
var dietro := Control.new()
## I disegni degli eventi, davanti e dietro la stella: figli tagliati al fondo della scena dei disegni.
var davanti := Control.new()
var _fondale := Control.new()

## Dove sta adesso ogni evento che si tocca.
var _posizioni: Dictionary = {}
## I moti che si disegnano, per nome: {"s" secondi dalla comparsa, "quota" la parte fatta della finestra, "coda"
## secondi da quando non si tocca piu (-1 finche si tocca), "preso", "dito" dove lo ha preso il dito}.
var _moti: Dictionary = {}
## I moti di prima che finiscono mentre lo stesso evento e gia tornato: [nome, moto].
var _code: Array = []
## Le scritte che salgono: {testo, posizione, eta}.
var _scritte: Array = []
## Il punto dell'ultimo tocco su un evento, per l'anello e le schegge del premio.
var _ultimo_dito := Vector2.INF
var _secondi := 0.0
## Vero se al fotogramma prima c'era qualcosa da disegnare.
var _c_era_qualcosa := false
var _pittore := PittoreDegliEventi.new()
var _pittore_dietro := PittoreDegliEventi.new()
## Un pittore che non disegna: serve ai conti dei posti.
var _metro := PittoreDegliEventi.new()


func _init(la_partita: Partita) -> void:
	partita = la_partita
	for tela: Control in [dietro, davanti, _fondale]:
		tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for tela: Control in [davanti, _fondale]:
		tela.clip_contents = true
	dietro.add_child(_fondale)
	add_child(davanti)
	# Dietro cio che il nodo disegna per conto suo: l'anello del dito e le scritte stanno sopra gli eventi.
	davanti.show_behind_parent = true
	davanti.draw.connect(_disegna_davanti)
	_fondale.draw.connect(_disegna_dietro)


func _ready() -> void:
	# STOP: il Control riceve il tocco. Ma solo dove c'e un evento (_has_point): altrove il tocco passa
	# a cio che sta sotto, cioe alla nube da comprimere durante l'innesco.
	mouse_filter = Control.MOUSE_FILTER_STOP
	partita.evento_preso.connect(_preso)
	partita.stella_accesa.connect(_mostra_scorta_del_litio)


## Ogni fotogramma: si ridisegna solo se un evento si muove o una scritta sta salendo.
func _process(delta: float) -> void:
	for s in _scritte:
		s["eta"] += delta
	_scritte = _scritte.filter(func(s): return s["eta"] < DURATA_DELLA_SCRITTA)
	_secondi += delta
	_avanza_i_moti(delta)
	var qualcosa := not _scritte.is_empty() or not _tutti_i_moti().is_empty()
	_posizioni.clear()
	for nome in Eventi.NOMI:
		if partita.eventi.visibile(nome):
			_posizioni[nome] = _posizione(nome)
			qualcosa = true
	# Ancora un disegno quando l'ultimo sparisce, per cancellarlo.
	if qualcosa or _c_era_qualcosa:
		_taglia()
		queue_redraw()
		davanti.queue_redraw()
		_fondale.queue_redraw()
	_c_era_qualcosa = qualcosa


func _avanza_i_moti(delta: float) -> void:
	# Con la nube di una run nuova i moti della stella di prima finiscono.
	if partita.fase != Partita.Fase.ACCESA:
		_moti.clear()
		_code.clear()
		return
	for coda: Array in _code:
		_avanza_un_moto(coda[1], delta)
	_code = _code.filter(func(c): return not _finito(c[0], c[1]))
	for nome in Eventi.NOMI:
		if partita.eventi.visibile(nome):
			var quota := partita.eventi.avanzamento(nome)
			# Tornato mentre il moto di prima non ha finito: quello va avanti per conto suo.
			if _moti.has(nome) and _moti[nome]["coda"] >= 0.0:
				_code.append([nome, _moti[nome]])
			_moti[nome] = {"s": quota * Eventi.durata_a_schermo(nome), "quota": quota, "coda": -1.0, "preso": false,
				"dito": Vector2.INF}
			continue
		if not _moti.has(nome):
			continue
		_avanza_un_moto(_moti[nome], delta)
		if _finito(nome, _moti[nome]):
			_moti.erase(nome)


func _avanza_un_moto(moto: Dictionary, delta: float) -> void:
	moto["s"] += delta
	moto["coda"] = maxf(moto["coda"], 0.0) + delta


func _finito(nome: String, moto: Dictionary) -> bool:
	if nome == MotiDegliEventi.GRUMO:
		return moto["coda"] >= (Eventi.CODA_DEL_GRUMO_PRESO if moto["preso"] else Eventi.CODA_DEL_GRUMO)
	return moto["s"] >= Eventi.MOTI.get(nome, 0.0)


## I moti da disegnare, [nome, moto], nell'ordine degli eventi: per ognuno prima quello di prima.
func _tutti_i_moti() -> Array:
	var tutti: Array = []
	for nome: String in Eventi.NOMI:
		for coda: Array in _code:
			if coda[0] == nome:
				tutti.append(coda)
		if _moti.has(nome):
			tutti.append([nome, _moti[nome]])
	return tutti


## Un evento preso, dal dito o dalla raccolta automatica: il suo moto va avanti fino in fondo.
func _preso(esito: Dictionary) -> void:
	var nome: String = esito["evento"]
	if not _moti.has(nome):
		# Preso senza essere mai stato disegnato: il moto parte dalla fine della finestra.
		_moti[nome] = {"s": Eventi.durata_a_schermo(nome), "quota": 1.0, "coda": 0.0, "preso": false, "dito": Vector2.INF}
	var moto: Dictionary = _moti[nome]
	moto["preso"] = true
	moto["coda"] = 0.0
	moto["dito"] = _ultimo_dito
	_ultimo_dito = Vector2.INF
	queue_redraw()


## Dove e stato preso un evento, per le schegge del premio: il dito, o senza il dito il posto del disegno.
func punto_del_premio(nome: String) -> Vector2:
	var dito: Vector2 = _moti.get(nome, {}).get("dito", Vector2.INF)
	# Presa da sola: il posto e quello del moto, non quello dell'evento appena sparito.
	return dito if dito.is_finite() else _posizione(nome, _moti.get(nome, {}).get("quota", -1.0))


# ---------- dove sta un evento ----------

## Il centro e il raggio della stella attorno a cui si misurano gli eventi: con la stella in 3D quelli della vista
## stella, anche quando la camera e altrove.
func _centro_della_stella() -> Vector2:
	return centro_da_lontano if stella_in_3d else centro


func _raggio_della_stella() -> float:
	return raggio_da_lontano if stella_in_3d else raggio


## Quanto la camera e entrata negli strati, da 0 a 1; 0 senza la stella in 3D.
func _dentro() -> float:
	return quanto_dentro if stella_in_3d else 0.0


## Quanto e grande una misura dei disegni nella vista stella e nella vista strati, e dove cade il loro angolo.
func _scala_alla_stella() -> float:
	return _raggio_della_stella() / PittoreDegliEventi.RAGGIO_DELLA_STELLA


func _origine_alla_stella() -> Vector2:
	return _centro_della_stella() - PittoreDegliEventi.STELLA * _scala_alla_stella()


## Mentre si compra gli eventi passano piu piccoli, nella fascia di cielo sopra la stella e a sinistra delle righe.
func _scala_nel_cielo() -> float:
	return clampf(cielo_degli_strati.size.y / ALTO_IL_CIELO_DEI_DISEGNI, 0.6 * size.x / 720.0,
		maxf(cielo_degli_strati.size.x, size.x * 0.4) / 360.0)


func _origine_nel_cielo() -> Vector2:
	# Il cielo dei disegni degli strati sta attorno a y = 128.
	return Vector2(0.0, cielo_degli_strati.get_center().y - 128.0 * _scala_nel_cielo())


## La parte del moto fatta, da 0 a 1; per il Grumo la strada della caduta.
func _parte_fatta(nome: String, quota: float, secondi: float) -> float:
	if nome == MotiDegliEventi.GRUMO:
		return quota * MotiDegliEventi.FINE_DELLA_CADUTA
	return clampf(secondi / Eventi.MOTI[nome], 0.0, 1.0)


## La posizione da toccare di un evento, dal suo avanzamento "quota" nella finestra (senza, quello di adesso): tra il
## posto della vista stella e quello della vista strati, quanto la camera e entrata, e dentro la scena.
func _posizione(nome: String, quota: float = -1.0) -> Vector2:
	if quota < 0.0:
		quota = partita.eventi.avanzamento(nome)
	var punto := _punto(nome, _parte_fatta(nome, quota, quota * Eventi.durata_a_schermo(nome)))
	# Il Berillio-8 sta nel cuore, ovunque il cuore sia.
	if nome == MotiDegliEventi.BERILLIO:
		return punto
	var fondo := minf(size.y, fondo_delle_scritte)
	return punto.clamp(Vector2.ONE * DENTRO_LA_SCENA,
		Vector2(maxf(DENTRO_LA_SCENA, size.x - DENTRO_LA_SCENA), maxf(DENTRO_LA_SCENA, fondo - DENTRO_LA_SCENA)))


## Il posto di un evento tra le due viste, quanto la camera e entrata, anche fuori dalla scena.
func _punto(nome: String, t: float) -> Vector2:
	var punto := _alla_stella(nome, t)
	return punto.lerp(_nel_cielo(nome, t), _dentro()) if _dentro() > 0.0 else punto


func _alla_stella(nome: String, t: float) -> Vector2:
	_prepara(_metro, false)
	return _metro.nella_scena(MotiDegliEventi.posto(nome, t, _metro, _metro.dai_disegni(_cuore_alla_stella())))


## Vero quando il disegno in scena e quello degli strati.
func _disegno_nel_cielo() -> bool:
	return _dentro() >= META_DELLA_CORSA


## Porta il disegno di un evento dove lo si tocca: di quanto il punto tra le due viste sta lontano dal posto che ha
## nella vista del disegno.
func _sposta(p: PittoreDegliEventi, nome: String, t: float) -> void:
	var suo := _nel_cielo(nome, t) if _disegno_nel_cielo() else _alla_stella(nome, t)
	p.spostamento = _punto(nome, t) - suo


func _cuore_alla_stella() -> Vector2:
	return cima_da_lontano if stella_in_3d else centro


func _nel_cielo(nome: String, t: float) -> Vector2:
	# Il Berillio-8 sta nel cuore, in fondo agli strati.
	if nome == MotiDegliEventi.BERILLIO:
		return cuore_in_fondo
	return _origine_nel_cielo() + MotiDegliEventi.posto_negli_strati(nome, t) * _scala_nel_cielo()


## Mette un pittore nella vista stella o nel cielo degli strati.
func _prepara(p: PittoreDegliEventi, nel_cielo: bool) -> void:
	p.secondi = _secondi
	p.origine = _origine_nel_cielo() if nel_cielo else _origine_alla_stella()
	p.scala = _scala_nel_cielo() if nel_cielo else _scala_alla_stella()
	p.velatura = 1.0
	p.spostamento = Vector2.ZERO
	p.camera_del_disco = {}
	p.disco_dei_pianeti = Vector2.ZERO
	if partita.disco.attivo and not nel_cielo:
		p.disco_dei_pianeti = Vector2(_raggio_della_stella() * DiscoNellaScena.BORDO_INTERNO,
			DiscoNellaScena.semiasse(_raggio_della_stella(), size.x)) / p.scala
	if stella_in_3d and not camera_della_stella.is_empty() and not nel_cielo:
		p.strati = camera_della_stella["strati"]
		p.camera_del_disco = CameraDellaStella.parametri(0.0)
		p.su = camera_della_stella["su"]
		p.da = position


## Lo stesso per chi disegna con gli stessi mattoni il gas e il calore (tocco_a_schermo.gd), sempre nella vista stella.
func prepara_alla_stella(p: PittoreDegliEventi) -> void:
	_prepara(p, false)


# ---------- il tocco ----------

## Godot chiede a un Control se un punto e suo: qui solo i punti vicini a un evento a schermo.
func _has_point(punto: Vector2) -> bool:
	return _evento_in(punto) != ""


func _evento_in(punto: Vector2) -> String:
	for nome in _posizioni:
		if punto.distance_to(_posizioni[nome]) <= BERSAGLIO[nome]:
			return nome
	return ""


func _gui_input(evento: InputEvent) -> void:
	var premuto: bool = (evento is InputEventMouseButton and evento.pressed) or (evento is InputEventScreenTouch and evento.pressed)
	if not premuto:
		return
	var nome := _evento_in(evento.position)
	if nome != "":
		_ultimo_dito = evento.position
		partita.tocca_evento(nome)
		accept_event()


# ---------- la stella e il disco ----------

## Che cosa gli eventi fanno adesso alla stella in 3D: {"luci" (ognuna {"tinta", "dove" in pixel della scena, "r",
## "a"}), "disco" (MotiDegliEventi.disco, o vuoto), "onda" (quanto la stella e schiacciata)}. Si spengono entrando
## negli strati, dove la stella non si vede da fuori.
func effetti_sulla_stella() -> Dictionary:
	var effetti := {"luci": [], "disco": {}, "onda": 0.0}
	var fuori := 1.0 - _dentro()
	if fuori <= 0.0:
		return effetti
	_prepara(_metro, false)
	var cuore := _metro.dai_disegni(_cuore_alla_stella())
	# Il disco fa una mossa sola: quella dell'evento che lo muove di piu.
	var peso := 0.0
	for coppia: Array in _tutti_i_moti():
		var nome: String = coppia[0]
		var moto: Dictionary = coppia[1]
		var luci: Array = []
		if nome == MotiDegliEventi.GRUMO:
			var a := MotiDegliEventi.arrivo_del_grumo(moto["coda"]) if moto["preso"] else 0.0
			luci = [{"tinta": ColoriDegliOggetti.CODA_DELLA_SCIA, "dove": PittoreDegliEventi.STELLA, "a": 0.5 * a, "r": 210.0}]
		else:
			var t := _parte_fatta(nome, moto["quota"], moto["s"])
			luci = MotiDegliEventi.luci(nome, t, cuore)
			var disco := MotiDegliEventi.disco(nome, t)
			if MotiDegliEventi.peso_del_disco(disco) > peso:
				peso = MotiDegliEventi.peso_del_disco(disco)
				disco["forza"] *= fuori
				effetti["disco"] = disco
			if nome == MotiDegliEventi.LAMPO and absf(MotiDegliEventi.onda(t)) > 0.0:
				effetti["onda"] = MotiDegliEventi.onda(t) * fuori
		for luce: Dictionary in luci:
			if luce["a"] * fuori > 0.01:
				effetti["luci"].append({"tinta": luce["tinta"], "dove": _metro.nella_scena(luce["dove"]),
					"r": luce["r"] * _metro.scala, "a": luce["a"] * fuori})
	# La stella ne tiene poche: le piu forti davanti.
	effetti["luci"].sort_custom(func(x, y): return x["a"] > y["a"])
	return effetti


# ---------- che cosa e arrivato ----------

## Una scritta che sale da "dove", per cio che non e un evento: il tocco sulla stella accesa
## (tocco_a_schermo.gd), la nova del compagno. Con la stessa "chiave" una scritta ancora giovane si aggiorna invece di
## farne un'altra sopra: i tocchi a raffica fanno una scritta sola. "dimensione" sono le lettere.
func scritta(testo: String, dove: Vector2, chiave: String = "", dimensione: int = DIMENSIONE_DELLA_SCRITTA) -> void:
	if chiave != "":
		for s in _scritte:
			if s.get("chiave", "") == chiave and s["eta"] < 0.4:
				s["testo"] = testo
				s["eta"] = 0.0
				queue_redraw()
				return
	_scritte.append({"testo": testo, "posizione": dove, "eta": 0.0, "chiave": chiave,
		"dimensione": dimensione})
	queue_redraw()


## Quando la stella si accende con la scorta della riga del litio, sopra la stella sale una scritta
## con l'elio e il litio da cui viene, "{2} +87 dal {3}" (R-COS-820). Senza scorta, niente scritta.
func _mostra_scorta_del_litio() -> void:
	if partita.elio_dal_litio.e_zero():
		return
	var testo := "%s +%s dal %s" % [Nomi.numero("elio"), partita.elio_dal_litio.testo(), Nomi.numero("litio")]
	scritta(testo, _centro_della_stella() - Vector2(0.0, _raggio_della_stella() * 0.7), "litio")


# ---------- il disegno ----------

## Le tele dei disegni sono larghe quanto la scena; nella vista stella finiscono dove comincia la barra.
func _taglia() -> void:
	var fondo := size.y
	if not _disegno_nel_cielo():
		fondo = clampf(_origine_alla_stella().y + FONDO_DEI_DISEGNI * _scala_alla_stella(), 0.0,
			maxf(0.0, minf(size.y, fondo_delle_scritte)))
	davanti.size = Vector2(size.x, fondo)
	_fondale.size = davanti.size


## La parte dietro la stella: c'e solo nella vista stella.
func _disegna_dietro() -> void:
	if not _disegno_nel_cielo():
		_disegna_i_moti(_pittore_dietro, true)
		_pittore_dietro.manda(_fondale)


## Il buio del Berillio-8 e della cima, poi i disegni davanti alla stella, o tutti quelli degli strati.
func _disegna_davanti() -> void:
	var buio := 0.0
	for coppia: Array in _tutti_i_moti():
		if coppia[0] == MotiDegliEventi.BERILLIO:
			var moto: Dictionary = coppia[1]
			buio = maxf(buio, MotiDegliEventi.buio(_parte_fatta(coppia[0], moto["quota"], moto["s"])))
	if buio > 0.0:
		davanti.draw_rect(Rect2(Vector2.ZERO, Vector2(size.x, minf(size.y, fondo_delle_scritte))),
			Color(Stile.C_OMBRA, buio))
	_disegna_i_moti(_pittore, false)
	_pittore.manda(davanti)
	if not _tutti_i_moti().is_empty():
		_disegna_l_ombra_in_cima()


## Raccoglie nel pittore i disegni di tutti i moti, ognuno spostato dove lo si tocca.
func _disegna_i_moti(p: PittoreDegliEventi, sul_retro: bool) -> void:
	var nel_cielo := _disegno_nel_cielo()
	_prepara(p, nel_cielo)
	for coppia: Array in _tutti_i_moti():
		var nome: String = coppia[0]
		var moto: Dictionary = coppia[1]
		_sposta(p, nome, _parte_fatta(nome, moto["quota"], moto["s"]))
		if nel_cielo:
			_nel_cielo_degli_strati(p, nome, moto)
		else:
			_nella_vista_stella(p, nome, moto, sul_retro)


## La fascia scura in cima alla scena mentre c'e un evento, sotto le scritte dell'intestazione.
func _disegna_l_ombra_in_cima() -> void:
	var cima := -position.y
	var alta := ALTA_L_OMBRA_IN_CIMA * _scala_nel_cielo()
	for i in OMBRA_IN_CIMA.size() - 1:
		var su: float = cima + alta * OMBRA_IN_CIMA[i][0]
		var giu: float = cima + alta * OMBRA_IN_CIMA[i + 1][0]
		var sopra := Color(Stile.C_OMBRA, OMBRA_IN_CIMA[i][1])
		var sotto := Color(Stile.C_OMBRA, OMBRA_IN_CIMA[i + 1][1])
		davanti.draw_polygon(PackedVector2Array([Vector2(0, su), Vector2(size.x, su), Vector2(size.x, giu), Vector2(0, giu)]),
			PackedColorArray([sopra, sopra, sotto, sotto]))


func _nella_vista_stella(p: PittoreDegliEventi, nome: String, moto: Dictionary, sul_retro: bool) -> void:
	var t := _parte_fatta(nome, moto["quota"], moto["s"])
	match nome:
		MotiDegliEventi.GRUMO:
			if not moto["preso"] and moto["coda"] >= 0.0:
				DisegniDegliEventiVicini.fionda(p, moto["coda"], sul_retro)
			else:
				DisegniDegliEventiVicini.grumo(p, t, moto["coda"], sul_retro)
		MotiDegliEventi.BERILLIO:
			if not sul_retro:
				DisegniDegliEventiVicini.berillio(p, t, p.dai_disegni(_cuore_alla_stella()), anelli(p))
		MotiDegliEventi.RAGGIO:
			if not sul_retro:
				DisegniDegliEventiVicini.raggio_cosmico(p, t)
		MotiDegliEventi.BRILLAMENTO:
			DisegniDegliEventiVicini.brillamento(p, t, sul_retro)
		MotiDegliEventi.LAMPO:
			DisegniDegliEventiVicini.lampo(p, t, sul_retro)
		MotiDegliEventi.GALASSIA:
			DisegniDegliEventiLontani.galassia(p, t, sul_retro)
		MotiDegliEventi.COLLISIONE:
			DisegniDegliEventiLontani.collisione(p, t, sul_retro)
		MotiDegliEventi.SCIAME:
			DisegniDegliEventiLontani.sciame(p, t, sul_retro)
		MotiDegliEventi.SCONTRO:
			DisegniDegliEventiLontani.scontro(p, t, sul_retro)


func _nel_cielo_degli_strati(p: PittoreDegliEventi, nome: String, moto: Dictionary) -> void:
	var t := _parte_fatta(nome, moto["quota"], moto["s"])
	match nome:
		MotiDegliEventi.GRUMO:
			DisegniDegliEventiNegliStrati.grumo(p, t, moto["coda"], moto["preso"])
		MotiDegliEventi.BERILLIO:
			var cuore := p.dai_disegni(cuore_in_fondo)
			DisegniDegliEventiVicini.corrente(p, anelli(p), (t - 0.31) / 0.19 if t > 0.3 else -1.0,
				ColoriDegliOggetti.LAMPO_DELL_EVENTO, 1.0)
			DisegniDegliEventiNegliStrati.berillio(p, t, cuore)
		MotiDegliEventi.RAGGIO:
			DisegniDegliEventiNegliStrati.raggio_cosmico(p, t)
		MotiDegliEventi.BRILLAMENTO:
			DisegniDegliEventiNegliStrati.brillamento(p, t)
		MotiDegliEventi.LAMPO:
			DisegniDegliEventiVicini.lampo(p, t, true)
			DisegniDegliEventiVicini.lampo(p, t, false)
		MotiDegliEventi.GALASSIA:
			DisegniDegliEventiNegliStrati.galassia(p, t)
		MotiDegliEventi.COLLISIONE:
			DisegniDegliEventiNegliStrati.collisione(p, t)
		MotiDegliEventi.SCIAME:
			DisegniDegliEventiNegliStrati.sciame(p, t)
		MotiDegliEventi.SCONTRO:
			DisegniDegliEventiNegliStrati.scontro(p, t)


## I contorni degli strati come si vedono adesso, dal cuore in fuori, nelle misure dei disegni del pittore "p". Stanno
## sugli strati anche quando il disegno e spostato.
func anelli(p: PittoreDegliEventi) -> Array:
	if not stella_in_3d or camera_della_stella.is_empty():
		return []
	var t: float = camera_della_stella["t"]
	var strati: int = camera_della_stella["strati"]
	var come := CameraDellaStella.parametri(t, camera_della_stella.get("osc", 0.0))
	var gonfia: float = camera_della_stella.get("gonfia", 1.0)
	var mezzo: Vector2 = CameraDellaStella.centro_e_raggio(t, strati)[0]
	var raggi := CameraDellaStella.bordi(t, strati)
	var contorni: Array = []
	for i in range(strati, -1, -1):
		var punti: Array = []
		for k in 33:
			var a := TAU * k / 32.0
			var q: Vector2 = CameraDellaStella.proietta(Vector3(cos(a) * raggi[i], -sin(a) * raggi[i],
				-i * CameraDellaStella.PASSO), come)["punto"]
			q = mezzo + (q - mezzo) * gonfia
			punti.append(p.dai_disegni(q * float(camera_della_stella["su"]) - position - p.spostamento))
		contorni.append(punti)
	return contorni


func _draw() -> void:
	_disegna_il_dito()
	_disegna_le_scritte()


func _disegna_il_dito() -> void:
	for coppia: Array in _tutti_i_moti():
		var moto: Dictionary = coppia[1]
		var dito: Vector2 = moto["dito"]
		if moto["coda"] < 0.0 or moto["coda"] >= DURATA_DEL_DITO or not dito.is_finite():
			continue
		var p: float = moto["coda"] / DURATA_DEL_DITO
		draw_arc(dito, lerpf(RAGGIO_DEL_DITO[0], RAGGIO_DEL_DITO[1], p) * _scala_nel_cielo(), 0.0, TAU, 40,
			Color(Stile.C_INCHIOSTRO, (1.0 - p) * 0.9), 5.0, true)


func _disegna_le_scritte() -> void:
	var font := get_theme_default_font()
	for s in _scritte:
		var quota: float = s["eta"] / DURATA_DELLA_SCRITTA
		var dimensione: int = s["dimensione"]
		var colore := Stile.C_INCHIOSTRO
		colore.a = 1.0 - quota * quota
		# Il paragrafo della scritta, con i tasselli dei numeri (R-COS-816): si compone una volta, e
		# di nuovo solo se la scritta cambia (un tocco che si somma a quello di prima).
		if s.get("composto", "") != s["testo"]:
			var paragrafo := TextParagraph.new()
			s["tasselli"] = TestoConTasselli.componi(paragrafo, s["testo"], font, dimensione,
				TestoConTasselli.Modo.A_CAPO, HORIZONTAL_ALIGNMENT_CENTER)
			paragrafo.width = LARGHEZZA_DELLA_SCRITTA
			s["paragrafo"] = paragrafo
			s["composto"] = s["testo"]
		var dove := posto_di_una_scritta(s["posizione"], quota, s["paragrafo"].get_size().y,
			font.get_ascent(dimensione))
		TestoConTasselli.disegna(self, s["paragrafo"], s["tasselli"], dove, colore, font, dimensione,
			8, Color(Stile.C_OMBRA, colore.a))


## Dove si disegna una scritta di questa scena: sopra la barra di quanto la stella e fatta.
func posto_di_una_scritta(punto: Vector2, quota: float, alta: float, ascesa: float) -> Vector2:
	return angolo_della_scritta(punto, quota, alta, ascesa, Vector2(size.x, minf(size.y, fondo_delle_scritte)))


## L'angolo in alto a sinistra di una scritta che sale da "punto", a "quota" della sua vita (da 0 a 1), alta
## "alta" pixel, in una scena di misura "scena". Larga 360 pixel attorno al punto, ma dentro la scena; parte poco
## sopra il punto ("ascesa" e la parte delle lettere sopra la riga di base) e sale di 60 pixel.
## Tutte le righe restano dentro la scena, mai sotto i pannelli (scelta di design, A-COS-161): vicino al bordo
## alto la scritta parte piu in basso e sale solo quanto c'e posto.
static func angolo_della_scritta(punto: Vector2, quota: float, alta: float, ascesa: float, scena: Vector2) -> Vector2:
	var x := clampf(punto.x - LARGHEZZA_DELLA_SCRITTA / 2.0, MARGINE_DELLA_SCRITTA,
		maxf(MARGINE_DELLA_SCRITTA, scena.x - LARGHEZZA_DELLA_SCRITTA - MARGINE_DELLA_SCRITTA))
	var y := punto.y - 40.0 - 60.0 * quota - ascesa
	y = clampf(y, MARGINE_DELLA_SCRITTA, maxf(MARGINE_DELLA_SCRITTA, scena.y - alta - MARGINE_DELLA_SCRITTA))
	return Vector2(x, y)
