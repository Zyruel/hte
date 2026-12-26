class_name SchermataAlbero
extends Schermata
## L'albero del Cosmo, disegnato come una discesa dentro la stella (AlberoDisegnato, FormaDellAlbero). Prende il
## posto della camera a bolle a due livelli (R-COS-1885, R-COS-1903).
##
## In testa, ferme (R-COS-2076, R-COS-2077): il nome della zona in cui si e a sinistra, la metallicita spendibile grande a
## destra, con quella dopo il reset (R-COS-836); una riga d'aiuto solo quando qualcosa e bloccato, e la striscia delle
## zone intera (StrisciaDellaDiscesa). Sotto la
## discesa, che si scorre in verticale. Un nodo toccato apre la sua scheda, un foglio che sale dal basso (SchedaDelNodo,
## SchedaNellAlbero; R-COS-1905); dal riepilogo si compra (R-COS-838), durante la run si guarda (R-COS-837). In fondo, ferme,
## Prossimo, che porta a uno dopo l'altro i nodi che si possono comprare, e Nuova stella quando ci si arriva dal riepilogo
## (R-COS-746). Un capitolo che si apre comprando il suo nodo (R-COS-1644) si annuncia con una finestra subito dopo
## l'acquisto (R-COS-1659; scelta di design "Finestra subito", con il motivo "Non si perde"), o, se l'acquisto fa partire
## un passaggio della discesa, alla fine dell'animazione o appena la si salta (R-COS-1924). Se si puo comprare e quanto
## manca lo dice la logica (Partita): qui si disegna.

## Mandato da Nuova stella: principale.gd torna alla Run, dove la run nuova parte con il primo tap.
signal nuova_stella
## Mandati dai rimandi della scheda: principale.gd apre la scheda dell'elemento nella Tavola, o la voce nell'album.
signal apri_elemento(elemento: String)
signal apri_voce(album: String, voce: String)

## Lo spazio tra la testa e il fondo della schermata e i loro lati: la discesa invece va da un lato all'altro.
const MARGINE_DEI_LATI := 14
## A che parte del riquadro della discesa, dall'alto, sta il punto che dice in quale zona si e.
const DOVE_SI_GUARDA_LA_ZONA := 0.3

var finestre: Finestre
var albero: AlberoDisegnato
## La scheda del nodo toccato, dentro la mappa; una sola per volta.
var scheda := SchedaNellAlbero.new()
var striscia := StrisciaDellaDiscesa.new()
var _spiegazione := Label.new()
var _nuova_stella := Button.new()
var _prossimo := Button.new()
var _spendibile := Label.new()
var _dopo := Label.new()
## Il nodo la cui scheda e aperta, per portarlo sopra il foglio.
var _nodo_aperto := ""
## Quanti tocchi di Prossimo: ognuno porta al nodo da comprare dopo.
var _passo := 0
## Il capitolo aperto da un acquisto che aspetta la fine del passaggio per annunciarsi (R-COS-1924).
var _annuncio: Dictionary = {}
## La prova dei passaggi aperta sopra questa schermata, e se questa schermata e quella di prova.
var prova: ProvaDeiPassaggi
var di_prova := false


func _init(la_partita: Partita, le_finestre: Finestre = null) -> void:
	super(la_partita)
	finestre = le_finestre


func costruisci() -> void:
	# La discesa va da un lato all'altro dello schermo: i margini li hanno la testa e il fondo, non la schermata.
	add_theme_stylebox_override("panel", Stile.cielo(Stile.C_FONDO))
	# La mappa non scorre come una lista: prende il posto dello scorrimento della schermata, nella sua colonna. Costruita
	# senza schermo (nelle prove) la colonna non c'e ancora: tutto va nel corpo.
	var colonna: Node = _scorri.get_parent() if _scorri.get_parent() != null else corpo
	if colonna != corpo:
		_scorri.visible = false
		colonna.add_theme_constant_override("separation", 0)
	colonna.add_child(_testa())
	albero = AlberoDisegnato.new(partita)
	albero.nodo_toccato.connect(apri_la_scheda)
	albero.toccato_a_vuoto.connect(chiudi_la_scheda)
	albero.scorsa.connect(_aggiorna_la_testa)
	albero.passaggio_partito.connect(chiudi_la_scheda)
	albero.passaggio_finito.connect(_annuncia)
	# Il foglio della scheda porta il nodo toccato sopra di se; chiuso, torna tutto com'era.
	scheda.misurata.connect(_al_foglio_misurato)
	scheda.chiusa.connect(_al_foglio_chiuso)
	# Con una finestra aperta sopra (l'annuncio di un capitolo) la mappa aspetta a cambiare: la scoperta si anima quando
	# la finestra si chiude. La scheda del nodo e dentro la mappa e non la copre: il balzo di un nodo
	# comprato si vede subito, con la scheda aperta (R-COS-1852).
	albero.coperta = func(): return finestre != null and finestre.aperta()
	albero.add_child(scheda)
	if OS.is_debug_build():
		albero.add_child(_fotogrammi_di_prova())
		if not di_prova:
			albero.add_child(_bottone_dei_passaggi())
	colonna.add_child(albero)
	colonna.add_child(_fondo())


## La testa: il nome della zona e la metallicita, la riga d'aiuto, la striscia da un bordo all'altro.
func _testa() -> VBoxContainer:
	var testa := VBoxContainer.new()
	testa.add_theme_constant_override("separation", 0)
	var margini := _con_i_margini(Stile.MARGINE_SOPRA_NELLA_TESTA_DELL_ALBERO)
	testa.add_child(margini)
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_TESTA_DELL_ALBERO)
	margini.add_child(colonna)
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_RIGA_DELL_ALBERO)
	# Il titolo della schermata scende nella testa, accanto alla metallicita; la sua riga di prima resta vuota.
	var di_prima := titolo.get_parent()
	if di_prima != null:
		di_prima.remove_child(titolo)
		di_prima.visible = false
	titolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# La testa non cambia misura scorrendo (R-COS-1932). Il nome cambia con la zona, e la zona dipende da quanto e alta la
	# mappa: se il nome cambiasse l'altezza della testa, al confine tra due zone la mappa si accorcerebbe, la zona
	# tornerebbe quella di prima e la mappa si riallungherebbe, senza fine, con il gioco bloccato. Un nome di soli tasselli
	# ("{2}") e piu basso di uno con le lettere: il posto e sempre quello del piu alto. In larghezza il nome non spinge la
	# schermata: se non ci sta si taglia.
	titolo.modo = TestoConTasselli.Modo.TAGLIA
	titolo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	titolo.custom_minimum_size.y = _altezza_del_nome_della_zona()
	riga.add_child(titolo)
	var soldi := VBoxContainer.new()
	soldi.add_theme_constant_override("separation", 0)
	_spendibile.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_spendibile.add_theme_font_override("font", Stile.carattere_dei_numeri())
	_spendibile.add_theme_font_size_override("font_size", Stile.CARATTERE_DEL_NUMERO_DEL_DATO)
	soldi.add_child(_spendibile)
	_dopo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_dopo.theme_type_variation = "TestoPiccolo"
	_dopo.add_theme_color_override("font_color", SchedaDelNodo.C_BASTA)
	soldi.add_child(_dopo)
	riga.add_child(soldi)
	colonna.add_child(riga)
	_spiegazione.theme_type_variation = "TestoPiccolo"
	_spiegazione.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	colonna.add_child(_spiegazione)
	striscia.toccata.connect(vai_alla_zona)
	testa.add_child(striscia)
	return testa


## L'altezza di un nome di zona con lettere e tassello insieme, il piu alto che ci sia.
static func _altezza_del_nome_della_zona() -> float:
	var paragrafo := TextParagraph.new()
	TestoConTasselli.componi(paragrafo, "Ag {26}", Stile.carattere_dei_titoli(), Stile.CARATTERE_TITOLO,
		TestoConTasselli.Modo.TAGLIA, HORIZONTAL_ALIGNMENT_LEFT)
	return paragrafo.get_size().y


## Il fondo: Prossimo, e Nuova stella quando ci si arriva dal riepilogo.
func _fondo() -> MarginContainer:
	var margini := _con_i_margini(Stile.MARGINE_DEL_FONDO_DELL_ALBERO)
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_RIGA_DELL_ALBERO)
	margini.add_child(riga)
	_prossimo = Stile.bottone("Prossimo")
	_prossimo.pressed.connect(vai_al_prossimo)
	_nuova_stella = Stile.bottone("Nuova stella")
	_nuova_stella.pressed.connect(func(): nuova_stella.emit())
	for b in [_prossimo, _nuova_stella]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = Stile.MISURA_DEL_TOCCO + BottoneAFacce.OMBRA
		# Le pietre a facce (R-COS-2077): la veste la sceglie _aggiorna_la_testa.
		BottoneAFacce.vesti(b, BottoneAFacce.Veste.BLU)
		riga.add_child(b)
	return margini


static func _con_i_margini(sopra_e_sotto: int) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", MARGINE_DEI_LATI)
	m.add_theme_constant_override("margin_right", MARGINE_DEI_LATI)
	m.add_theme_constant_override("margin_top", sopra_e_sotto)
	m.add_theme_constant_override("margin_bottom", sopra_e_sotto)
	return m


## Solo nelle versioni di debug (OS.is_debug_build): i fotogrammi al secondo, per provare la discesa sul telefono. Nelle
## versioni per gli amici, in release, non ci sono.
func _fotogrammi_di_prova() -> Label:
	var fotogrammi := Label.new()
	fotogrammi.add_theme_color_override("font_color", Stile.C_CONTATORE_DI_PROVA)
	# A destra in alto, dove non copre i titoli delle zone.
	fotogrammi.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	fotogrammi.offset_left = -96.0
	fotogrammi.offset_right = -8.0
	fotogrammi.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var orologio := Timer.new()
	orologio.wait_time = 0.5
	orologio.autostart = true
	orologio.timeout.connect(func(): fotogrammi.text = "%d fps" % Engine.get_frames_per_second())
	fotogrammi.add_child(orologio)
	return fotogrammi


## Solo nelle versioni di debug: apre la prova dei sette passaggi della discesa, sotto i fotogrammi.
func _bottone_dei_passaggi() -> Button:
	var bottone := Stile.bottone("Passaggi")
	BottoneAFacce.vesti(bottone, BottoneAFacce.Veste.BLU)
	bottone.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	bottone.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	bottone.offset_top = 40.0
	bottone.offset_right = -8.0
	bottone.pressed.connect(apri_la_prova)
	return bottone


## La prova dei passaggi, dal passaggio "n", sopra questa schermata (ProvaDeiPassaggi): su una partita finta.
func apri_la_prova(n: int = 1) -> void:
	if prova != null:
		return
	chiudi_la_scheda()
	prova = ProvaDeiPassaggi.new(self, finestre, n)
	get_parent().add_child(prova)


func aggiorna() -> void:
	accanto_al_titolo.text = ""
	_spendibile.text = "%s %s" % [IntestazioneDellaRun.SEGNO_DELLA_METALLICITA, partita.metallicita_spendibile.testo()]
	_dopo.text = "Dopo il reset %s" % partita.metallicita_dopo_il_reset().testo()
	# Durante la run del Sole il reset dopo e la chiusura, che non da metallicita e non compra (R-COS-612).
	var nel_sole := partita.e_la_run_del_sole and not partita.al_reset
	_dopo.visible = not partita.al_reset and not nel_sole
	# La riga d'aiuto solo quando qualcosa e bloccato (R-COS-2076): il resto lo dicono i nodi e il loro foglio.
	var spiegazione := ""
	if nel_sole:
		spiegazione = "Durante la run del Sole l'albero si guarda: tocca un nodo per la sua scheda; si compra al reset dopo la chiusura."
	# La chiusura della run del Sole e anche lei un reset, ma non compra nodi (R-COS-612).
	if partita.chiusura_del_sole:
		spiegazione = "La chiusura della run del Sole non compra nodi: tocca un nodo per la sua scheda; si compra al prossimo reset."
	# Il tronco pronto si prende prima della stella nuova (R-COS-1677; scelta di design "Nuova stella spenta").
	var da_prendere := partita.tronco_da_prendere()
	if partita.al_reset and not da_prendere.is_empty():
		# La riga e un Label semplice, che non disegna i tasselli dei nomi: dice il colore del nodo, non il nome.
		spiegazione = ("Prima della stella nuova prendi il nodo arancio: è pronto, e costa 1 di metallicità."
			if da_prendere.size() == 1 else
			"Prima della stella nuova prendi i nodi arancio: sono pronti, e costano 1 di metallicità ciascuno.")
	_spiegazione.text = spiegazione
	_spiegazione.visible = spiegazione != ""
	albero.aggiorna()
	_aggiorna_la_testa()
	_nuova_stella.visible = partita.al_reset
	_nuova_stella.disabled = not da_prendere.is_empty()
	_vesti_i_bottoni()


## La zona in cui si e: quella a un terzo del riquadro della discesa.
func zona_in_vista() -> int:
	return ZoneDellAlbero.zona_a(albero.scorrimento + albero.alto_visibile() * DOVE_SI_GUARDA_LA_ZONA)


## Cio che cambia scorrendo: il nome della zona, la striscia, e quanti nodi si possono comprare.
func _aggiorna_la_testa() -> void:
	if albero.accese.is_empty():
		return
	var zona := zona_in_vista()
	titolo.text = ZoneDellAlbero.nome(zona, albero.accese[zona])
	var comprabili := albero.comprabili()
	striscia.mostra(StrisciaDellaDiscesa.tappe_di(albero.accese, zona, comprabili, albero.fine_della_discesa()))
	_prossimo.text = "Niente da comprare" if comprabili.is_empty() else "Prossimo · %d" % comprabili.size()
	_prossimo.disabled = comprabili.is_empty()
	_vesti_i_bottoni()


## Avorio la prossima cosa da fare, blu l'altra: Prossimo finche c'e da comprare, poi Nuova stella. Prossimo non
## compra, quindi non e mai arancio (R-COS-2077).
func _vesti_i_bottoni() -> void:
	var prima := _prossimo if not _prossimo.disabled else _nuova_stella
	for b in [_prossimo, _nuova_stella]:
		var veste := BottoneAFacce.Veste.AVORIO if b == prima else BottoneAFacce.Veste.BLU
		if b.get_meta("veste") != veste:
			BottoneAFacce.imposta_veste(b, veste)


## Il tocco su un segmento della striscia: la discesa scorre alla cima di quella zona.
func vai_alla_zona(zona: int) -> void:
	chiudi_la_scheda()
	albero.scivola_a(ZoneDellAlbero.cima(zona) - (12.0 if zona > 0 else 80.0))


## Il bottone Prossimo: la discesa scorre al nodo da comprare, uno dopo l'altro dall'alto.
func vai_al_prossimo() -> void:
	var comprabili := albero.comprabili()
	if comprabili.is_empty():
		return
	chiudi_la_scheda()
	var id: String = comprabili[_passo % comprabili.size()]
	_passo += 1
	albero.scivola_a(FormaDellAlbero.posizioni()[id].y - albero.alto_visibile() * Stile.ALTEZZA_DEL_NODO_DI_ARRIVO)


## Il foglio ha una misura: il nodo che si guarda sta sopra di lui (R-COS-1905).
func _al_foglio_misurato(alto: float) -> void:
	if _nodo_aperto != "" and albero.visibili.has(_nodo_aperto):
		albero.porta_sopra_il_foglio(_nodo_aperto, alto)


func _al_foglio_chiuso() -> void:
	_nodo_aperto = ""
	albero.nodo_della_scheda = ""
	albero.togli_il_foglio()


## Quando la schermata si apre dalla barra: la discesa va al primo nodo da comprare, o dove si era lasciata (R-COS-1931).
func torna_in_cima() -> void:
	chiudi_la_scheda()
	_passo = 0
	albero.arriva()


## La riga Nell'albero di Scegli la stella porta al nodo che quella classe serve (R-COS-1909, R-COS-1931).
func porta_al_nodo(id: String) -> void:
	albero.vai_al_nodo(id)


## Apre la scheda del nodo, il foglio che sale dal basso, con il titolo e il sottotitolo fermi (R-COS-1905); il nodo si
## sposta sopra il foglio se serve, e le sue seconde vie si accendono (R-COS-1444). Se ce n'e una aperta, la sostituisce.
func apri_la_scheda(id: String) -> void:
	_nodo_aperto = id
	albero.nodo_della_scheda = id
	scheda.apri(SchedaDelNodo.pezzi(partita, id, compra, _vai))


func chiudi_la_scheda() -> void:
	scheda.chiudi()


## Il gesto indietro (R-GEN-354): chiude la scheda aperta. Senza scheda non fa niente: la finestra comune la chiude gia
## principale.gd.
func indietro() -> bool:
	if prova != null:
		prova.indietro()
		return true
	if albero.in_passaggio():
		albero.salta_il_passaggio()
		return true
	if scheda.aperta():
		scheda.chiudi()
		return true
	return false


## Un rimando della scheda: chiude la scheda e va alla Tavola o all'album.
func _vai(album: String, voce: String) -> void:
	chiudi_la_scheda()
	if album == "Tavola":
		apri_elemento.emit(voce)
	else:
		apri_voce.emit(album, voce)


## Compra un livello dal bottone della scheda; poi la scheda si rifa con il livello nuovo, o, se l'acquisto ha aperto un
## capitolo, si chiude e al suo posto si apre l'annuncio del capitolo nella finestra comune. La mappa non e coperta: il
## balzo del nodo comprato si vede subito (R-COS-1852). Se l'acquisto accende una zona, la scheda si chiude e parte il
## passaggio (passaggio_partito), e l'annuncio aspetta la sua fine.
func compra(id: String) -> void:
	# Il bottone Prendi di un nodo del tronco pronto (R-COS-1677): lo compra pagando 1 di metallicita (R-COS-1849).
	if id in partita.tronco_da_prendere():
		if partita.prendi_il_tronco([id]).is_empty():
			return
		aggiorna()
		if scheda.aperta():
			apri_la_scheda(id)
		return
	if not partita.compra_nodo(id):
		return
	aggiorna()
	var apertura := partita.ultima_apertura
	if apertura.is_empty():
		if scheda.aperta():
			apri_la_scheda(id)
		return
	chiudi_la_scheda()
	_annuncio = apertura
	if not albero.in_passaggio():
		_annuncia()


func _annuncia() -> void:
	if _annuncio.is_empty():
		return
	var apertura := _annuncio
	_annuncio = {}
	if finestre != null:
		finestre.apri(righe_dell_annuncio(apertura), true)


## Le righe della finestra che annuncia un capitolo aperto comprando il suo nodo: il titolo, il nome del capitolo con
## che cosa porta, le righe della pagina della fine (R-COS-744), e le voci arrivate nell'album.
static func righe_dell_annuncio(apertura: Dictionary) -> Array:
	var c := int(apertura["capitolo"])
	var righe := [Stile.testo("Il finale si apre" if c == Finale.CAPITOLO else "Capitolo %d aperto" % c, "Titolo")]
	righe.append_array(_righe_del_capitolo_aperto(c))
	var voci: Array = apertura.get("voci", [])
	if not voci.is_empty():
		righe.append(Stile.testo("Nell'album: " + ", ".join(voci.map(func(v): return Nomi.voce(String(v)))) + ".",
			"TestoPiccolo"))
	return righe


## Dal capitolo 3, il nome del capitolo (o del finale) e le righe di che cosa porta: la prima a grandezza piena, le
## altre piccole.
static func _righe_del_capitolo_aperto(c: int) -> Array:
	if not c in [3, 4, 5, 6, 7, Finale.CAPITOLO]:
		return []
	var righe := [Stile.testo(Classi.NOMI_DEI_CAPITOLI[c], "ForteDellaFine")]
	var dette := PaginaDellaFine.righe_del_capitolo(c)
	for i in dette.size():
		righe.append(Stile.testo(dette[i], "" if i == 0 else "TestoPiccolo"))
	return righe
