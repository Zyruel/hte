class_name AlberoDisegnato
extends Control
## L'albero degli elementi come una discesa dentro la stella, disegnato in codice senza file d'immagine
## (R-COS-1925): i nodi dove li mette FormaDellAlbero, uno strato dopo l'altro fino al ferro, poi la stella che si apre e le
## zone dei capitoli (ZoneDellAlbero). Si scorre solo in verticale, con un dito o con la rotella (R-COS-1931); toccando un
## nodo si apre la sua scheda (R-COS-2430).
##
## Quali nodi si vedono lo dice R-COS-1676, un figlio alla volta; finche i suoi requisiti non ci sono tutti un nodo e da
## scoprire (R-COS-1443). La forma del cristallo dice il tipo, il colore lo stato (R-COS-2342). Se si vede e quale stato ha
## lo dice la logica (Partita): qui si disegna (R-GEN-327).
##
## Il disegno e a strati, uno sopra l'altro, ognuno nel suo file: il fondale con la roccia scavata (FondaleDellaDiscesa), i
## filoni di polvere che scorrono (CorrentiDellaDiscesa), cio che vola durante un passaggio (PassaggiDellaDiscesa), i
## legami (LegamiDellaDiscesa), i cristalli (NodiDellaDiscesa) e le scritte (ScritteDellaDiscesa). Gli strati sono in punti
## della discesa e scorrere li sposta soltanto, senza ridisegnarli. Quasi tutti sono divisi in fasce (R-GEN-558): alla
## scheda grafica arrivano solo quelle vicine allo schermo, e un nodo che cambia rifa solo la sua.
##
## I passaggi (R-COS-1935, R-COS-1936): quando si accende una zona che il giocatore non aveva visto accesa, dalla stella
## che si apre in giu, parte la sua animazione. La vista scorre fin li, poi il passaggio; un tocco lo salta. Ognuno parte
## una volta sola: i passaggi visti stanno nella partita e si salvano, cosi parte anche per un nodo preso nel riepilogo, o
## prima di chiudere il gioco, senza aver aperto l'albero.
##
## La scoperta si vede (R-COS-1775): quando un nodo si apre, comprato o preso dal tronco, fa un balzo con un
## lampo e un anello verde che si allarga; poi il figlio che compare cresce dal nulla, con il suo legame che parte dal
## genitore. La mappa confronta cio che si vede con cio che il giocatore ha visto l'ultima volta: cosi un nodo del tronco
## preso nel riepilogo del reset si anima quando la mappa si apre, e un acquisto fatto dalla scheda si anima con la scheda
## aperta.

## Mandato quando si tocca un nodo: la schermata apre la sua scheda.
signal nodo_toccato(id: String)
## Mandato quando la discesa scorre: la schermata aggiorna il nome della zona.
signal scorsa
## Mandato quando un passaggio parte: la schermata chiude la scheda, che coprirebbe il passaggio.
signal passaggio_partito
## Mandato quando i passaggi sono finiti, o saltati: la schermata puo annunciare il capitolo (R-COS-1924).
signal passaggio_finito

## Gli stati di un nodo, per il colore.
enum Stato { APERTO, COMPRABILE, NOTO, DA_SCOPRIRE }

## Le animazioni della scoperta, in secondi: il balzo del nodo che si apre, l'anello verde che si allarga,
## il figlio che cresce e quanto aspetta il figlio dopo l'apertura.
const DURATA_DEL_BALZO := 0.5
const DURATA_DELL_ANELLO := 0.8
const DURATA_DELLA_CRESCITA := 0.55
const ATTESA_DEL_FIGLIO := 0.35
## Con il foglio aperto il nodo toccato sta almeno cosi sopra il foglio e sotto la testa, oltre il suo raggio.
const MARGINE_SOPRA_IL_FOGLIO := 56.0
## Quanti nodi si rileggono in un passo del giro quattro volte al secondo (R-GEN-556).
const NODI_PER_PASSO := 24

var partita: Partita
## I nodi che si vedono, lo stato di ognuno, e le zone accese (una per zona di ZoneDellAlbero).
var visibili: Array = []
var stati: Dictionary = {}
var accese: Array = []
## Il punto della discesa in cima al riquadro: di quanto si e scorso.
var scorrimento := 0.0
## Quanto del riquadro, in basso, copre il foglio della scheda (R-COS-2430), in punti dello schermo: si puo scorrere di
## tanto oltre il fondo, perche un nodo vicino al fondo si possa portare sopra il foglio.
var riserva_in_basso := 0.0
## Quanto coprono, in alto e in basso, la testa e i bottoni della schermata, che stanno sopra la mappa.
var coperto_in_alto := 0.0
var coperto_in_basso := 0.0
## Il nodo della scheda aperta: le sue seconde vie si accendono (R-COS-1444, R-COS-1628).
var nodo_della_scheda := "":
	set(nuovo):
		nodo_della_scheda = nuovo
		_legami.ridisegna_le_seconde_vie()
## Vero quando il giocatore ha scorso: da allora la mappa non si sposta da sola quando cambia misura.
var mossa := false

var _fondale := FondaleDellaDiscesa.new()
var _correnti := CorrentiDellaDiscesa.new(self)
var _passaggi := PassaggiDellaDiscesa.new(_fondale)
var _legami := LegamiDellaDiscesa.new(self)
var _nodi := NodiDellaDiscesa.new(self)
var _scritte := ScritteDellaDiscesa.new(self)
## Il nodo a cui portare la discesa quando si apre; vuoto, il primo che si puo comprare o dove la si era lasciata.
var _meta := ""
## Il tocco: dove e cominciato, se il dito si e mosso abbastanza da scorrere invece di toccare, e quando si e mosso
## l'ultima volta (per l'inerzia).
var _premuto_a := Vector2.ZERO
var _premuto := false
var _trascinato := false
var _mosso_al := 0
## La velocita dell'inerzia, in punti della discesa al secondo, e il punto a cui la discesa sta scivolando (-1 nessuno).
var _velocita := 0.0
var _verso := -1.0
## Cio che si vede, {id: [stato, livello]}, per rifare solo i nodi che cambiano.
var _visti := {}
## Cio che si ricava dagli stati e si chiede a ogni scorrimento, rifatto quando cambiano: i nodi da comprare e il fondo.
var _comprabili: Array = []
var _fine := 0.0
## Se l'ultima volta che si e guardato l'esplosione era prima del lampo.
var _prima_del_lampo := false

## Cio che il giocatore ha visto l'ultima volta sulla mappa: i nodi, {id: [stato, livello]} ("visto"), e dove l'ha
## lasciata ("lasciata"). E di tutte le schermate dell'albero, perche la schermata si puo rifare e la differenza resta da
## mostrare; l'albero di prova dei passaggi ne ha uno suo. "visto" e vuoto all'avvio del gioco, e la prima volta i nodi
## non si animano. I passaggi visti invece stanno nella partita (Partita.passaggi_visti).
static var _ricordo := ricordo_vuoto()
var ricordo: Dictionary = _ricordo


static func ricordo_vuoto() -> Dictionary:
	return {"visto": {}, "lasciata": 0.0}


## Dimentica cio che si e visto: serve quando la partita viene sostituita (un codice importato), perche la variabile
## statica sopravvive alla scena che riparte e farebbe animare, o nascondere, nodi che non sono cambiati.
static func dimentica_il_visto() -> void:
	_ricordo.merge(ricordo_vuoto(), true)


## Se una finestra copre la mappa: la schermata dice come saperlo. Coperta, la mappa non cambia e aspetta.
var coperta: Callable = func(): return false
## Se la mappa e in una scena, dove qualcuno la guarda: fuori (nelle prove) cambia subito e non si anima. Le prove delle
## animazioni lo cambiano, perche girano fuori da una scena.
var in_scena: Callable = func(): return is_inside_tree()
## Le animazioni in corso, {id: {"tipo": "apre" o "compare", "attesa": secondi}}, il tempo da
## quando sono partite, e l'aspetto di adesso dei nodi animati.
var animazioni: Dictionary = {}
var tempo := 0.0
var aspetto: Dictionary = {}


func _init(la_partita: Partita) -> void:
	partita = la_partita
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	for strato in [_fondale, _correnti, _passaggi, _legami, _nodi, _scritte]:
		add_child(strato)
	set_process(false)
	resized.connect(_al_cambio_di_misura)
	# Un passaggio che nessuno guarda si salta: il suo annuncio non resta in attesa.
	visibility_changed.connect(func():
		if not is_visible_in_tree():
			salta_il_passaggio())


## Lo stato del nodo per il colore. Il prossimo acquisto si confronta con la metallicita spendibile al reset (R-COS-838) e
## con quella dopo il reset durante la run (R-COS-837): Partita.mancano_per_il_nodo fa lui il conto giusto. "ci_sono"
## e quella metallicita gia calcolata, per chi chiede tutti i nodi insieme; sotto zero la calcola il nodo.
static func stato_del_nodo(p: Partita, id: String, ci_sono: float = -1.0) -> Stato:
	if not p.nodo_noto(id):
		return Stato.DA_SCOPRIRE
	# Un nodo del tronco pronto si prende adesso, con un tocco (R-COS-1677): arancio, come cio che si compra.
	if AlberoDegliElementi.pronto(p.albero, id):
		return Stato.COMPRABILE
	var c := p.albero.costo(id)
	# Finche un nodo del tronco e pronto gli altri non si comprano (R-COS-1842): l'arancio resta solo ai pronti.
	# Prima il prezzo, che costa poco e scarta quasi tutti i nodi: i requisiti (nodo_aperto) si scrivono a parole.
	if c > 0 and p.mancano_per_il_nodo(id, ci_sono) == 0 and not p.chiusura_del_sole and p.nodo_aperto(id) \
			and p.tronco_da_prendere().is_empty():
		return Stato.COMPRABILE
	# Aperto: al massimo, o con altri livelli che la metallicita non paga ancora (l'arco dice quanti).
	return Stato.APERTO if AlberoDegliElementi.aperto(p.albero, id) else Stato.NOTO


## Il colore di uno stato (R-COS-2342): avorio aperto, arancio si compra (l'arancio e di cio che compra, R-GEN-350), blu
## spento noto, grigio da scoprire.
static func colore_dello_stato(stato: Stato) -> Color:
	match stato:
		Stato.APERTO:
			return Stile.C_NODO_APERTO_DELL_ALBERO
		Stato.COMPRABILE:
			return Stile.C_ACCENTO
		Stato.NOTO:
			return Stile.C_NODO_NOTO_DELL_ALBERO
	return Stile.C_NODO_DA_SCOPRIRE_DELL_ALBERO


func aggiorna() -> void:
	Passi.falli(passi_dell_aggiornamento())


## Lo stesso lavoro diviso (R-GEN-556): prima si rileggono i nodi, un gruppo per passo, poi si mostra cio che e cambiato.
func passi_dell_aggiornamento() -> Array[Callable]:
	var lettura := {}
	var passi: Array[Callable] = [_comincia_a_leggere.bind(lettura)]
	for da in range(0, Albero.NODI_DELL_ALBERO.size(), NODI_PER_PASSO):
		passi.append(_leggi_i_nodi.bind(lettura, da))
	passi.append(_mostra_la_lettura.bind(lettura))
	return passi


func _comincia_a_leggere(lettura: Dictionary) -> void:
	# Con gli sfondi semplici il fondo dell'albero e un colore pieno, senza gli strati e gli scenari (R-GEN-462).
	_fondale.visible = not RisparmioEnergetico.accesa(RisparmioEnergetico.SFONDI_SEMPLICI)
	# Con le animazioni ridotte i grani si fermano, anche se i nodi non cambiano.
	_correnti.aggiorna()
	# Una volta per tutti i nodi: chiesta a ognuno era il grosso del costo di questa schermata.
	lettura["ci_sono"] = partita.metallicita_dopo_il_reset().a_float()
	lettura["momento"] = _momento()
	lettura["visti"] = {}


func _leggi_i_nodi(lettura: Dictionary, da: int) -> void:
	for i in range(da, mini(da + NODI_PER_PASSO, Albero.NODI_DELL_ALBERO.size())):
		var id: String = Albero.NODI_DELL_ALBERO[i]["id"]
		if partita.nodo_visibile(id):
			lettura["visti"][id] = [stato_del_nodo(partita, id, lettura["ci_sono"]), partita.albero.livello(id)]


## Cio che cambia di colpo con un acquisto o un reset: se cambia a meta di una lettura, i nodi letti prima e dopo non
## stanno insieme.
func _momento() -> Array:
	return [partita.albero.livelli.hash(), partita.albero.pronti.size(), partita.numero_run, partita.al_reset]


func _mostra_la_lettura(lettura: Dictionary) -> void:
	# Una lettura a cavallo di un acquisto o di un reset si butta: la rifa il giro dopo.
	if lettura["visti"] == _visti or lettura["momento"] != _momento():
		return
	# Una mappa nascosta o coperta da una finestra non cambia: il giocatore vedra la differenza, animata, quando torna a
	# guardarla. Fuori dalla scena (nelle prove) cambia subito.
	var guardata: bool = not in_scena.call() or ((is_visible_in_tree() or not is_inside_tree()) and not coperta.call())
	if not guardata:
		return
	var cambiati := _da_rifare(lettura["visti"])
	_visti = lettura["visti"]
	visibili = _visti.keys()
	stati = {}
	for id in visibili:
		stati[id] = _visti[id][0]
	accese = ZoneDellAlbero.accese(partita.albero)
	_comprabili = _calcola_i_comprabili()
	_fine = _calcola_il_fondo()
	var passaggi := []
	if in_scena.call():
		passaggi = _zone_da_passare()
		_anima_le_differenze()
		for id in visibili:
			ricordo["visto"][id] = _visti[id]
	if passaggi.is_empty():
		_fondale.accendi(accese, _passaggi.numero)
		_passaggi.prepara()
	_correnti.aggiorna()
	_fondale.scava(_scavati(), _da_comprare(), accese)
	_legami.rifai(cambiati)
	_nodi.metti(visibili, cambiati)
	_scritte.rifai(cambiati)
	if not passaggi.is_empty():
		_avvia_i_passaggi(passaggi)
	_sposta()


## Chi ha scavato la roccia (RocciaDellaDiscesa): i nodi che il giocatore conosce, con la loro galleria, e i filoni.
func _scavati() -> Dictionary:
	var chi := {}
	for id in visibili:
		if stati[id] != Stato.DA_SCOPRIRE:
			chi[id] = true
			chi["via:" + id] = true
	var filoni := FormaDellAlbero.filoni()
	for i in filoni.size():
		if CorrentiDellaDiscesa.c_e(filoni[i], self):
			chi["filone:%d" % i] = true
	return chi


## I nodi attorno a cui la roccia si accende di arancio.
func _da_comprare() -> Dictionary:
	var chi := {}
	for id in _comprabili:
		chi[id] = true
	return chi


## I nodi cambiati, e quelli che si stanno animando: se un'animazione nuova prende il posto di quella in corso, i nodi che
## lascia a meta si ridisegnano fermi.
func _da_rifare(adesso: Dictionary) -> Array:
	var da_rifare := _cambiati(_visti, adesso)
	for id in animazioni:
		if not id in da_rifare:
			da_rifare.append(id)
	return da_rifare


## I nodi da rifare tra una lettura e l'altra: quelli comparsi, spariti, o con un altro stato o livello.
static func _cambiati(prima: Dictionary, adesso: Dictionary) -> Array:
	var cambiati := []
	for id in adesso:
		if prima.get(id, []) != adesso[id]:
			cambiati.append(id)
	for id in prima:
		if not adesso.has(id):
			cambiati.append(id)
	return cambiati


## I passaggi delle zone accese adesso che il giocatore non aveva visto, dall'alto, da 1 a 7. Da qui li ha visti, e si
## salvano con la partita: ogni passaggio parte una volta sola.
func _zone_da_passare() -> Array:
	var passaggi := []
	for i in range(ZoneDellAlbero.STRATI, accese.size()):
		var nodo: String = ZoneDellAlbero.ZONE[i]["apre"]
		if accese[i] and not nodo in partita.passaggi_visti:
			passaggi.append(i - ZoneDellAlbero.STRATI + 1)
			partita.passaggi_visti.append(nodo)
	return passaggi


## Fa partire i passaggi: la scheda si chiude, la vista scorre fino al primo, poi la sua animazione.
func _avvia_i_passaggi(passaggi: Array) -> void:
	passaggio_partito.emit()
	_ferma()
	mossa = true
	_passaggi.subito = RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE) \
		or RisparmioEnergetico.accesa(RisparmioEnergetico.SFONDI_SEMPLICI)
	_passaggi.avvia(passaggi)
	_prepara_il_passaggio()
	set_process(true)


func _prepara_il_passaggio() -> void:
	_fondale.accendi(accese, _passaggi.numero)
	_passaggi.prepara()
	_correnti.aggiorna()
	_aggiorna_la_stella_di_neutroni()


## Vero solo nel passaggio dell'esplosione, finche il nucleo crolla (R-COS-2135): la stella di neutroni non c'e ancora.
func prima_del_lampo() -> bool:
	return _passaggi.prima_del_lampo()


## Ridisegna il nodo che apre la stella solo quando il passaggio dell'esplosione comincia e quando arriva il lampo.
func _aggiorna_la_stella_di_neutroni() -> void:
	if _prima_del_lampo != prima_del_lampo():
		_prima_del_lampo = not _prima_del_lampo
		_nodi.ridisegna([FormaDellAlbero.NODO_CHE_APRE_LA_STELLA])


## Vero mentre un passaggio e in corso, anche mentre la vista ci sta andando.
func in_passaggio() -> bool:
	return _passaggi.in_corso()


## Vero per un nodo aperto o che si compra: il suo legame e acceso.
func acceso(id: String) -> bool:
	return stati.get(id) in [Stato.APERTO, Stato.COMPRABILE]


## Quanta parte di un filone si vede (CorrentiDellaDiscesa): meno di 1 mentre un passaggio lo disegna.
func parte_del_filone(i: int) -> float:
	return _passaggi.parte_del_filone(i)


## Un tocco salta i passaggi (R-COS-1936): la vista va dove sarebbe arrivata, con lo scenario finito.
func salta_il_passaggio() -> void:
	if not _passaggi.in_corso():
		return
	var ultimo := _passaggi.ultimo()
	scorri_a(_dove_guardare(PassaggiDellaDiscesa.CENTRI[ultimo - 1] * FormaDellAlbero.SCALA))
	_finisci_il_passaggio()


func _finisci_il_passaggio() -> void:
	_passaggi.azzera()
	_fondale.accendi(accese)
	_correnti.aggiorna()
	_aggiorna_la_stella_di_neutroni()
	passaggio_finito.emit()


## Lo scorrimento che porta un'altezza della discesa al suo posto nel riquadro, durante un passaggio.
func _dove_guardare(y: float) -> float:
	return clampf(y - alto_visibile() * PassaggiDellaDiscesa.ALTEZZA_DEL_CENTRO, 0.0, scorrimento_massimo())


## La vista scorre fino al passaggio, poi lo porta avanti fino alla fine e passa a quello dopo.
func _segui_il_passaggio(delta: float) -> void:
	# Con una finestra aperta sopra la mappa il passaggio aspetta, o nessuno lo vedrebbe.
	if coperta.call():
		return
	var meta := _dove_guardare(_passaggi.centro())
	if _passaggi.in_arrivo:
		scorri_a(meta if _passaggi.subito else lerpf(scorrimento, meta, 1.0 - exp(-10.0 * delta)))
		_passaggi.arriva(delta, absf(meta - scorrimento) < 2.0)
		return
	# Con il riquadro che cambia misura la meta si sposta.
	scorri_a(meta)
	var finito := _passaggi.avanza(delta)
	_correnti.aggiorna()
	_aggiorna_la_stella_di_neutroni()
	if not finito:
		return
	if _passaggi.prossimo():
		_prepara_il_passaggio()
	else:
		_finisci_il_passaggio()


## Ridisegna questi nodi, con il loro legame e le loro scritte: durante un'animazione.
func _ridisegna(ids: Array) -> void:
	_correnti.ridisegna(ids)
	_legami.ridisegna(ids)
	_nodi.ridisegna(ids)
	_scritte.ridisegna(ids)


## Le animazioni della differenza tra cio che si vede adesso e cio che il giocatore ha visto l'ultima volta: un nodo
## aperto o salito di livello si apre, un nodo nuovo compare. Vero se ce n'e almeno una.
func _anima_le_differenze() -> bool:
	if ricordo["visto"].is_empty():
		return false
	var nuove := {}
	for id in visibili:
		var visto: Array = ricordo["visto"].get(id, [])
		if visto.is_empty():
			nuove[id] = {"tipo": "compare"}
		elif (stati[id] == Stato.APERTO and visto[0] != Stato.APERTO) or partita.albero.livello(id) > int(visto[1]):
			nuove[id] = {"tipo": "apre"}
	if nuove.is_empty():
		return false
	var c_e_un_apertura := nuove.values().any(func(a): return a["tipo"] == "apre")
	for id in nuove:
		nuove[id]["attesa"] = ATTESA_DEL_FIGLIO if nuove[id]["tipo"] == "compare" and c_e_un_apertura else 0.0
	_fai_partire(nuove)
	return true


func _fai_partire(nuove: Dictionary) -> void:
	animazioni = nuove
	tempo = 0.0
	_calcola_l_aspetto()
	set_process(true)


## Solo per le prove (opzione --anima-albero): rifa l'animazione dell'ultimo nodo aperto che ha un figlio che si vede,
## come se si fosse aperto adesso, con il suo figlio che compare.
func prova_l_animazione() -> void:
	var nodi := {}
	for id in visibili:
		var g: String = Albero.nodo_dell_albero(id).get("genitore", "")
		if g != "" and g in visibili and stati[g] == Stato.APERTO:
			nodi = {g: {"tipo": "apre", "attesa": 0.0}}
			nodi[id] = {"tipo": "compare", "attesa": ATTESA_DEL_FIGLIO}
	if not nodi.is_empty():
		_fai_partire(nodi)


func _process(delta: float) -> void:
	# Col dito giu la discesa segue il dito, non l'inerzia.
	if _velocita != 0.0 and not _premuto:
		scorri_a(scorrimento + _velocita * delta)
		_velocita *= pow(Stile.INERZIA_DOPO_UN_SECONDO, delta)
		if absf(_velocita) < Stile.VELOCITA_MINIMA_DELL_INERZIA or scorrimento <= 0.0 \
				or scorrimento >= scorrimento_massimo():
			_velocita = 0.0
	if _verso >= 0.0:
		var arrivato := absf(_verso - scorrimento) < 1.0
		scorri_a(_verso if arrivato else lerpf(scorrimento, _verso, 1.0 - exp(-10.0 * delta)))
		if arrivato:
			_verso = -1.0
	if _passaggi.in_corso():
		_segui_il_passaggio(delta)
	# Durante l'arrivo di un passaggio i nodi aspettano: la scoperta si vede quando la vista e li.
	if not animazioni.is_empty() and not _passaggi.in_arrivo:
		tempo += delta
		var animati := animazioni.keys()
		_calcola_l_aspetto()
		if tempo > ATTESA_DEL_FIGLIO + maxf(DURATA_DELLA_CRESCITA, DURATA_DELL_ANELLO) + 0.2:
			animazioni.clear()
			aspetto.clear()
		_ridisegna(animati)
	set_process((_velocita != 0.0 and not _premuto) or _verso >= 0.0 or not animazioni.is_empty() or _passaggi.in_corso())


## L'aspetto di ogni nodo animato al tempo di adesso: la misura e il bagliore.
func _calcola_l_aspetto() -> void:
	aspetto.clear()
	for id in animazioni:
		var a: Dictionary = animazioni[id]
		var t: float = tempo - float(a["attesa"])
		if a["tipo"] == "apre":
			# Un balzo: cresce e torna, con un lampo all'inizio.
			var k := clampf(t / DURATA_DEL_BALZO, 0.0, 1.0)
			aspetto[id] = {"misura": 1.0 + 0.55 * sin(PI * k), "bagliore": maxf(0.0, 1.0 - t / 0.45)}
		else:
			# Cresce dal nulla e supera appena la sua misura prima di fermarsi.
			aspetto[id] = {"misura": supera(clampf(t / DURATA_DELLA_CRESCITA, 0.0, 1.0)), "bagliore": 0.0}

## Da 0 a 1, con un piccolo salto oltre 1 prima di fermarsi (in inglese "ease out back").
static func supera(k: float) -> float:
	var c := 1.7
	var u := k - 1.0
	return 1.0 + (c + 1.0) * u * u * u + c * u * u


## La misura di un nodo adesso: 1, o quella della sua animazione.
func misura_del_nodo(id: String) -> float:
	return maxf(0.0, float(aspetto.get(id, {}).get("misura", 1.0)))


## Quanto un nodo e acceso dalla sua animazione, da 0 a 1.
func bagliore_del_nodo(id: String) -> float:
	return float(aspetto.get(id, {}).get("bagliore", 0.0))


## Quanta parte del legame dal genitore si vede, per un nodo che compare: parte un poco prima del nodo.
func parte_della_linea(id: String) -> float:
	if not animazioni.has(id) or animazioni[id]["tipo"] != "compare":
		return 1.0
	return clampf((tempo - float(animazioni[id]["attesa"]) + 0.15) / 0.4, 0.0, 1.0)


# ---------- lo scorrimento ----------

## Quanti punti dello schermo fa un punto della discesa: 1 su uno schermo largo 720 o di piu, meno su uno piu stretto.
func scala() -> float:
	return minf(1.0, size.x / FormaDellAlbero.LARGHEZZA) if size.x > 0.0 else 1.0


## Quanti punti della discesa stanno nell'altezza del riquadro.
func alto_visibile() -> float:
	return size.y / scala()


## Il fondo di cio che si guarda (R-COS-2133): poco dopo la prima zona chiusa dopo l'ultima che il giocatore conosce, cioe
## accesa o con un nodo noto; mai sopra l'ultimo nodo che si vede fin li. Un punto di domanda piu in basso, un elemento che
## aspetta una cosa di una zona che il giocatore non conosce, non allunga la discesa: si trova quando ci si arriva (R-COS-2437).
func fine_della_discesa() -> float:
	return _fine


func _calcola_il_fondo() -> float:
	var ultima := 0
	for i in accese.size():
		if accese[i]:
			ultima = i
	var posizioni := FormaDellAlbero.posizioni()
	var fine := 0.0
	for id in visibili:
		if stati[id] != Stato.DA_SCOPRIRE and not _elemento_in_una_zona_spenta(id):
			ultima = maxi(ultima, ZoneDellAlbero.zona_del_nodo(id))
	for id in visibili:
		if ZoneDellAlbero.zona_del_nodo(id) <= ultima or stati[id] in [Stato.NOTO, Stato.COMPRABILE]:
			fine = maxf(fine, posizioni[id].y + Stile.SPAZIO_DOPO_LA_PRIMA_ZONA_CHIUSA / 2.0)
	if ultima + 1 >= ZoneDellAlbero.ZONE.size():
		return FormaDellAlbero.ALTEZZA
	return minf(FormaDellAlbero.ALTEZZA,
		maxf(fine, ZoneDellAlbero.cima(ultima + 1) + Stile.SPAZIO_DOPO_LA_PRIMA_ZONA_CHIUSA))


## Vero per un elemento dei rami che sta in una zona ancora spenta, quella della stella che ne fa polvere (R-COS-2435): da
## solo non fa conoscere la zona. Uno che si puo comprare allunga la discesa solo fino a lui.
func _elemento_in_una_zona_spenta(id: String) -> bool:
	return not accese[ZoneDellAlbero.zona_del_nodo(id)] and Albero.nodo_dell_albero(id)["tipo"] == "Elemento" \
		and not AlberoDegliElementi.del_tronco(id)


func scorrimento_massimo() -> float:
	return maxf(0.0, fine_della_discesa() - alto_visibile() + maxf(riserva_in_basso, coperto_in_basso) / scala())


## Scorre fino a un punto della discesa, senza uscire dai suoi capi.
func scorri_a(y: float) -> void:
	scorrimento = clampf(y, 0.0, scorrimento_massimo())
	_sposta()


## Mette gli strati al posto dello scorrimento di adesso.
func _sposta() -> void:
	var s := scala()
	var origine := nel_riquadro(Vector2.ZERO)
	for strato: Node2D in [_fondale, _correnti, _passaggi, _legami, _nodi, _scritte]:
		strato.position = origine
		strato.scale = Vector2(s, s)
	_correnti.in_vista(Rect2(0.0, scorrimento, FormaDellAlbero.LARGHEZZA, alto_visibile()))
	for strato in [_fondale, _legami, _nodi, _scritte]:
		strato.in_vista(scorrimento, scorrimento + alto_visibile())
	if mossa:
		ricordo["lasciata"] = scorrimento
	scorsa.emit()


## Da un punto della discesa a un punto del riquadro: la discesa sta al centro della larghezza.
func nel_riquadro(punto: Vector2) -> Vector2:
	var s := scala()
	return punto * s + Vector2((size.x - FormaDellAlbero.LARGHEZZA * s) / 2.0, -scorrimento * s)


## Dove sta un nodo nel riquadro della mappa.
func punto_del_nodo(id: String) -> Vector2:
	return nel_riquadro(FormaDellAlbero.posizioni()[id])


## Il raggio di un nodo a schermo, con il buio attorno.
func raggio_del_nodo_a_schermo(id: String) -> float:
	return FormaDellAlbero.raggio_della_cavita(id) * scala()


## Il nodo visibile piu vicino al punto del riquadro, entro il raggio del tocco (R-COS-1931); vuoto se non ce n'e, o se il
## punto sta sotto la testa o la riga dei bottoni, dove la mappa e al buio.
func nodo_in(punto: Vector2) -> String:
	if punto.y < coperto_in_alto or punto.y > size.y - coperto_in_basso:
		return ""
	var scelto := ""
	var migliore := Stile.RAGGIO_DEL_TOCCO_DELL_ALBERO
	for id in visibili:
		var d := punto_del_nodo(id).distance_to(punto)
		if d <= migliore:
			migliore = d
			scelto = id
	return scelto


## I nodi che si possono comprare, dall'alto: per il bottone Prossimo e per l'apertura.
func comprabili() -> Array:
	return _comprabili


func _calcola_i_comprabili() -> Array:
	var posizioni := FormaDellAlbero.posizioni()
	var ids := visibili.filter(func(id): return stati[id] == Stato.COMPRABILE)
	ids.sort_custom(func(a, b): return posizioni[a].y < posizioni[b].y)
	return ids


## La discesa si apre (R-COS-1931): va al primo nodo che si puo comprare, o dove il giocatore l'aveva lasciata.
func arriva() -> void:
	vai_al_nodo("")


## Porta la discesa a un nodo, o, con l'id vuoto, come all'apertura.
func vai_al_nodo(id: String) -> void:
	# All'apertura un passaggio appena partito comanda; un nodo chiesto lo salta.
	if id == "" and _passaggi.in_corso():
		return
	salta_il_passaggio()
	_ferma()
	mossa = false
	_meta = id
	_metti_all_arrivo()


func _metti_all_arrivo() -> void:
	if visibili.is_empty() or size.y <= 0.0:
		return
	var id := _meta
	if id == "" and not comprabili().is_empty():
		id = comprabili()[0]
	if id in visibili:
		scorri_a(FormaDellAlbero.posizioni()[id].y - alto_visibile() * Stile.ALTEZZA_DEL_NODO_DI_ARRIVO)
	else:
		scorri_a(ricordo["lasciata"])


## Scorre piano fino a un punto della discesa (il bottone Prossimo); fuori da una scena subito.
func scivola_a(y: float) -> void:
	salta_il_passaggio()
	_ferma()
	mossa = true
	if not in_scena.call():
		scorri_a(y)
		return
	_verso = clampf(y, 0.0, scorrimento_massimo())
	set_process(true)


## Ferma l'inerzia e lo scivolamento: il dito torna a comandare.
func _ferma() -> void:
	_velocita = 0.0
	_verso = -1.0


func _al_cambio_di_misura() -> void:
	# Finche il giocatore non scorre, la mappa resta al suo arrivo: la prima misura, mentre la schermata si costruisce, e
	# piccola.
	if mossa:
		scorri_a(scorrimento)
	else:
		_metti_all_arrivo()
	_sposta()
	queue_redraw()


## Porta un nodo sopra un foglio che copre "alto_del_foglio" punti in fondo al riquadro (R-COS-2430): se il foglio lo
## coprirebbe, la discesa scorre, anche oltre il suo fondo (riserva_in_basso).
func porta_sopra_il_foglio(id: String, alto_del_foglio: float) -> void:
	riserva_in_basso = alto_del_foglio
	_sposta_di(spostamento_sopra_il_foglio(punto_del_nodo(id).y, raggio_del_nodo_a_schermo(id), size.y,
		alto_del_foglio, coperto_in_alto))


## Scorre in modo che i nodi vadano in giu di "dy" punti dello schermo (in su se negativo).
func _sposta_di(dy: float) -> void:
	if absf(dy) > 0.01:
		_ferma()
		mossa = true
		scorri_a(scorrimento - dy / scala())


## Il foglio si e chiuso: si torna a non scorrere oltre il fondo.
func togli_il_foglio() -> void:
	riserva_in_basso = 0.0
	scorri_a(scorrimento)


## Di quanto si sposta un nodo, in punti dello schermo e verso il basso se positivo, per stare sopra un foglio alto
## "alto_del_foglio" in fondo a un riquadro alto "alto_della_mappa", e sotto una testa alta "coperto_sopra": il nodo sta a
## "y", e con il suo raggio e il margine deve stare tutto nella parte libera. Zero se ci sta gia.
static func spostamento_sopra_il_foglio(y: float, raggio: float, alto_della_mappa: float, alto_del_foglio: float,
		coperto_sopra := 0.0) -> float:
	var piu_in_alto := coperto_sopra + MARGINE_SOPRA_IL_FOGLIO + raggio
	var piu_in_basso := maxf(piu_in_alto, alto_della_mappa - alto_del_foglio - MARGINE_SOPRA_IL_FOGLIO - raggio)
	return clampf(y, piu_in_alto, piu_in_basso) - y


## Il tocco. Un dito trascina in verticale, con l'inerzia quando si alza, o tocca un nodo se non si e mosso. Sul PC la
## rotella e il touchpad scorrono. In Godot un dito sullo schermo arriva anche come mouse (il tocco emulato), e qui si
## legge come mouse.
func _gui_input(evento: InputEvent) -> void:
	# Un tocco salta il passaggio, e quel tocco non apre niente.
	if _passaggi.in_corso() and evento is InputEventMouseButton and evento.pressed:
		salta_il_passaggio()
		if evento.button_index == MOUSE_BUTTON_LEFT:
			_premuto = true
			_premuto_a = evento.position
			_trascinato = true
			accept_event()
			return
	if evento is InputEventMouseButton:
		if evento.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if evento.pressed:
				_scorri_di(Stile.PASSO_DELLA_ROTELLA * (1.0 if evento.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1.0))
		elif evento.button_index == MOUSE_BUTTON_LEFT:
			if evento.pressed:
				# Un dito che ferma la discesa che corre non tocca il nodo sotto.
				var correva := _velocita != 0.0 or _verso >= 0.0
				_ferma()
				# Chi tocca la mappa la sta usando: da qui non si sposta da sola quando cambia misura.
				mossa = true
				ricordo["lasciata"] = scorrimento
				_premuto = true
				_premuto_a = evento.position
				_trascinato = correva
			else:
				if _premuto and not _trascinato:
					var id := nodo_in(evento.position)
					if id != "":
						nodo_toccato.emit(id)
				elif _premuto and Time.get_ticks_msec() - _mosso_al < 80 and _velocita != 0.0:
					set_process(true)
				else:
					_velocita = 0.0
				_premuto = false
	elif evento is InputEventMouseMotion and _premuto:
		if evento.position.distance_to(_premuto_a) > Stile.SOGLIA_DEL_TRASCINAMENTO:
			_trascinato = true
		if _trascinato:
			mossa = true
			_mosso_al = Time.get_ticks_msec()
			_velocita = -evento.velocity.y / scala()
			scorri_a(scorrimento - evento.relative.y / scala())
	elif evento is InputEventPanGesture:
		_scorri_di(evento.delta.y * 40.0)
	else:
		return
	accept_event()


func _scorri_di(punti: float) -> void:
	_ferma()
	mossa = true
	scorri_a(scorrimento + punti)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), FondaleDellaDiscesa.C_CIELO)
