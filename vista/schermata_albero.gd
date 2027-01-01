class_name SchermataAlbero
extends Schermata
## L'albero del Cosmo, disegnato come una discesa dentro la stella (AlberoDisegnato, FormaDellAlbero). Prende il
## posto della camera a bolle a due livelli (R-COS-1885, R-COS-1903).
##
## La mappa riempie lo schermo, da un bordo all'altro, e sopra di lei stanno, fermi: in alto il nome della zona in cui si e
## e la metallicita spendibile, con quella che il reset aggiunge (R-COS-836), e una riga d'aiuto solo quando qualcosa e
## bloccato; in basso Prossimo, che porta a uno dopo l'altro i nodi che si possono comprare. Sotto la testa e i bottoni la
## mappa svanisce nella notte. Un nodo toccato apre la sua scheda, un foglio che sale dal basso (SchedaDelNodo,
## R-COS-2430); dal riepilogo si compra (R-COS-838), durante la run si guarda (R-COS-837). Arrivando dal
## riepilogo accanto a Prossimo c'e Nuova stella
## (R-COS-746). Un capitolo che si apre comprando il suo nodo (R-COS-1644) si annuncia con una finestra subito dopo
## l'acquisto (R-COS-1659; scelta di design "Finestra subito", con il motivo "Non si perde"), o, se l'acquisto fa partire
## un passaggio della discesa, alla fine dell'animazione o appena la si salta (R-COS-1924). Se si puo comprare e quanto
## manca lo dice la logica (Partita): qui si disegna.

## Mandato da Nuova stella: principale.gd torna alla Run, dove la run nuova parte con il primo tap.
signal nuova_stella
## Mandati dai rimandi della scheda: principale.gd apre la scheda dell'elemento nella Tavola, o la voce nell'album.
signal apri_elemento(elemento: String)
signal apri_voce(album: String, voce: String)

## Il margine della testa dai lati.
const MARGINE_DEI_LATI := 40
## A che parte del riquadro della discesa, dall'alto, sta il punto che dice in quale zona si e.
const DOVE_SI_GUARDA_LA_ZONA := 0.3

var finestre: Finestre
var albero: AlberoDisegnato
var _spiegazione := Label.new()
var _nuova_stella := Button.new()
var _prossimo := Button.new()
var _spendibile := Label.new()
var _dopo := Label.new()
var _testa := VBoxContainer.new()
var _bottoni := HBoxContainer.new()
## Il buio in alto e in basso, e se in basso c'e: serve solo sotto i bottoni.
var _sfumature := Control.new()
var _buio_in_basso := true
## Il nodo la cui scheda e aperta nelle finestre comuni, per portarlo sopra il foglio; "" se non ce n'e.
var _nodo_aperto := ""
## Se quando la scheda si e scritta si poteva comprare, e che cosa diceva il suo bottone.
var _scheda_al_reset := false
var _bottone_scritto := {}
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
	add_theme_stylebox_override("panel", Stile.cielo(Stile.C_FONDO))
	# Della schermata comune resta solo il titolo: la mappa non scorre come una lista, e prende tutto lo spazio.
	if _scorri.get_parent() != null:
		_scorri.get_parent().visible = false
	if titolo.get_parent() != null:
		titolo.get_parent().remove_child(titolo)
	albero = AlberoDisegnato.new(partita)
	albero.nodo_toccato.connect(apri_la_scheda)
	albero.scorsa.connect(_aggiorna_la_testa)
	albero.passaggio_partito.connect(chiudi_la_scheda)
	albero.passaggio_finito.connect(_annuncia)
	# Con una finestra aperta sopra (l'annuncio di un capitolo) la mappa aspetta a cambiare: la scoperta si anima quando
	# la finestra si chiude. La scheda del nodo lascia vedere il suo nodo: il balzo di un nodo comprato si vede subito, con
	# la scheda aperta (R-COS-1852).
	albero.coperta = func(): return finestre != null and finestre.aperta() and _nodo_aperto == ""
	var spazio := Control.new()
	spazio.add_child(albero)
	add_child(spazio)
	albero.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sfumature.draw.connect(_disegna_le_sfumature.bind(_sfumature))
	_sfumature.mouse_filter = Control.MOUSE_FILTER_IGNORE
	albero.add_child(_sfumature)
	_sfumature.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_costruisci_la_testa()
	_costruisci_i_bottoni()
	if OS.is_debug_build():
		albero.add_child(_fotogrammi_di_prova())
		if not di_prova:
			albero.add_child(_bottone_dei_passaggi())


## La testa: il nome della zona, la metallicita e quella che il reset aggiunge, la riga d'aiuto.
func _costruisci_la_testa() -> void:
	_testa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	albero.add_child(_testa)
	_testa.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_testa.offset_left = MARGINE_DEI_LATI
	_testa.offset_right = -MARGINE_DEI_LATI
	var riga := HBoxContainer.new()
	riga.mouse_filter = Control.MOUSE_FILTER_IGNORE
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_TESTA_DELL_ALBERO)
	riga.custom_minimum_size.y = Stile.ALTEZZA_DELLA_TESTA_DELL_ALBERO
	_testa.add_child(riga)
	# In larghezza il nome non spinge la schermata: se non ci sta si taglia.
	titolo.modo = TestoConTasselli.Modo.TAGLIA
	titolo.theme_type_variation = "NomeDellaZona"
	titolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titolo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	riga.add_child(titolo)
	_dopo.theme_type_variation = "TestoPiccolo"
	_spendibile.theme_type_variation = "NomeDellaZona"
	for scritta: Label in [_dopo, _spendibile]:
		scritta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		riga.add_child(scritta)
	_spiegazione.theme_type_variation = "TestoPiccolo"
	_spiegazione.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_testa.add_child(_spiegazione)
	# Con la riga d'aiuto la testa e piu alta, e il buio sotto di lei scende.
	albero.coperto_in_alto = Stile.ALTEZZA_DELLA_TESTA_DELL_ALBERO
	_testa.resized.connect(_misura_la_testa)
	# Un riquadro non si stringe da solo quando la riga se ne va.
	_testa.minimum_size_changed.connect(func(): _testa.offset_bottom = _testa.offset_top)


func _misura_la_testa() -> void:
	albero.coperto_in_alto = maxf(Stile.ALTEZZA_DELLA_TESTA_DELL_ALBERO, _testa.size.y)
	_sfumature.queue_redraw()


## In basso, al centro: Prossimo, e Nuova stella quando ci si arriva dal riepilogo.
func _costruisci_i_bottoni() -> void:
	_prossimo = Stile.bottone("Prossimo")
	_prossimo.pressed.connect(vai_al_prossimo)
	_nuova_stella = Stile.bottone("Nuova stella")
	_nuova_stella.pressed.connect(func(): nuova_stella.emit())
	_bottoni.alignment = BoxContainer.ALIGNMENT_CENTER
	_bottoni.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bottoni.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_TESTA_DELL_ALBERO)
	for b in [_prossimo, _nuova_stella]:
		b.custom_minimum_size = Stile.BOTTONE_NELL_ALBERO
		# La veste la sceglie _vesti_i_bottoni.
		BottoneAFacce.vesti(b, BottoneAFacce.Veste.BLU)
		_bottoni.add_child(b)
	albero.add_child(_bottoni)
	_bottoni.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_bottoni.offset_top = -Stile.BOTTONE_NELL_ALBERO.y - Stile.MARGINE_SOTTO_NELL_ALBERO
	_bottoni.offset_bottom = -Stile.MARGINE_SOTTO_NELL_ALBERO


## In alto e in basso la mappa svanisce: il nome della zona e i bottoni stanno sulla notte.
func _disegna_le_sfumature(su: Control) -> void:
	var notte := Stile.C_FONDO
	var pieno := albero.coperto_in_alto - Stile.ALTEZZA_DELLA_TESTA_DELL_ALBERO * 0.55
	var alto := pieno + Stile.SFUMATURA_SOPRA_NELL_ALBERO
	su.draw_rect(Rect2(0.0, 0.0, su.size.x, pieno), notte)
	_sfuma(su, pieno, alto, notte, Color(notte, 0.0))
	if not _buio_in_basso:
		return
	var basso := su.size.y - Stile.SFUMATURA_SOTTO_NELL_ALBERO
	_sfuma(su, basso, lerpf(basso, su.size.y, 0.55), Color(notte, 0.0), notte)
	su.draw_rect(Rect2(0.0, lerpf(basso, su.size.y, 0.55), su.size.x, su.size.y), notte)


static func _sfuma(su: Control, da: float, fino_a: float, sopra: Color, sotto: Color) -> void:
	su.draw_polygon(PackedVector2Array([Vector2(0.0, da), Vector2(su.size.x, da), Vector2(su.size.x, fino_a),
		Vector2(0.0, fino_a)]), PackedColorArray([sopra, sopra, sotto, sotto]))


## Solo nelle versioni di debug (OS.is_debug_build): i fotogrammi al secondo, per provare la discesa sul telefono. Nelle
## versioni per gli amici, in release, non ci sono.
func _fotogrammi_di_prova() -> Label:
	var fotogrammi := Label.new()
	fotogrammi.add_theme_color_override("font_color", Stile.C_CONTATORE_DI_PROVA)
	# A destra in alto, sopra la testa.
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
	bottone.offset_top = 260.0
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
	Passi.falli(passi_dell_aggiornamento())


## Lo stesso lavoro diviso, uno a fotogramma (R-GEN-556): le scritte della testa, la mappa, i bottoni.
func passi_dell_aggiornamento() -> Array[Callable]:
	var passi: Array[Callable] = [_aggiorna_le_scritte]
	passi.append_array(albero.passi_dell_aggiornamento())
	passi.append(_aggiorna_i_bottoni)
	return passi


func _aggiorna_le_scritte() -> void:
	# Un reset che parte da solo cambia il bottone della scheda aperta: adesso si compra, o non piu.
	if _nodo_aperto != "" and _scheda_al_reset != partita.al_reset:
		apri_la_scheda(_nodo_aperto)
	elif _nodo_aperto != "":
		_aggiorna_il_bottone_della_scheda()
	accanto_al_titolo.text = ""
	_spendibile.text = "%s %s" % [IntestazioneDellaRun.SEGNO_DELLA_METALLICITA, partita.metallicita_spendibile.testo()]
	var in_piu := partita.metallicita_dopo_il_reset().meno(partita.metallicita_spendibile)
	_dopo.text = "+%s" % in_piu.testo()
	# Durante la run del Sole il reset dopo e la chiusura, che non da metallicita e non compra (R-COS-612).
	var nel_sole := partita.e_la_run_del_sole and not partita.al_reset
	_dopo.visible = not partita.al_reset and not nel_sole and in_piu.almeno(1.0)
	# La riga d'aiuto solo quando qualcosa e bloccato (R-COS-2344): il resto lo dicono i nodi e il loro foglio.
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


func _aggiorna_i_bottoni() -> void:
	_nuova_stella.visible = partita.al_reset
	_nuova_stella.disabled = not partita.tronco_da_prendere().is_empty()
	# Guarda quali bottoni ci sono.
	_aggiorna_la_testa()


## La zona in cui si e: quella a un terzo del riquadro della discesa.
func zona_in_vista() -> int:
	return ZoneDellAlbero.zona_a(albero.scorrimento + albero.alto_visibile() * DOVE_SI_GUARDA_LA_ZONA)


## Cio che cambia scorrendo: il nome della zona, e quanti nodi si possono comprare.
func _aggiorna_la_testa() -> void:
	if albero.accese.is_empty():
		return
	var zona := zona_in_vista()
	titolo.text = ZoneDellAlbero.nome(zona, albero.accese[zona])
	var comprabili := albero.comprabili()
	_prossimo.text = "Prossimo · %d" % comprabili.size()
	_prossimo.visible = not comprabili.is_empty()
	# Senza bottoni la mappa arriva fino in fondo.
	var con_i_bottoni := _prossimo.visible or _nuova_stella.visible
	albero.coperto_in_basso = Stile.BOTTONE_NELL_ALBERO.y + 2.0 * Stile.MARGINE_SOTTO_NELL_ALBERO if con_i_bottoni else 0.0
	if con_i_bottoni != _buio_in_basso:
		_buio_in_basso = con_i_bottoni
		_sfumature.queue_redraw()
	_vesti_i_bottoni()


## Avorio la prossima cosa da fare, blu l'altra: Prossimo finche c'e da comprare, poi Nuova stella. Prossimo non
## compra, quindi non e mai arancio (R-COS-2343).
func _vesti_i_bottoni() -> void:
	var prima := _prossimo if _prossimo.visible else _nuova_stella
	for b in [_prossimo, _nuova_stella]:
		var veste := BottoneAFacce.Veste.AVORIO if b == prima else BottoneAFacce.Veste.BLU
		if b.get_meta("veste") != veste:
			BottoneAFacce.imposta_veste(b, veste)


## Il bottone Prossimo: la discesa scorre al nodo da comprare, uno dopo l'altro dall'alto.
func vai_al_prossimo() -> void:
	var comprabili := albero.comprabili()
	if comprabili.is_empty():
		return
	chiudi_la_scheda()
	var id: String = comprabili[_passo % comprabili.size()]
	_passo += 1
	albero.scivola_a(FormaDellAlbero.posizioni()[id].y - albero.alto_visibile() * Stile.ALTEZZA_DEL_NODO_DI_ARRIVO)


## La scheda ha una misura: il nodo che si guarda sta sopra di lei (R-COS-2430). "alto" si conta dal fondo dello schermo, e
## la mappa finisce prima, sopra la barra.
func _al_foglio_misurato(alto: float) -> void:
	if _nodo_aperto == "" or not albero.visibili.has(_nodo_aperto):
		return
	var sotto_la_mappa := finestre.size.y - albero.get_global_rect().end.y if albero.is_inside_tree() else 0.0
	albero.porta_sopra_il_foglio(_nodo_aperto, maxf(alto - sotto_la_mappa, 0.0))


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


## Apre la scheda del nodo nelle finestre comuni, con la testa ferma e il bottone fermo in fondo; il nodo si sposta sopra
## di lei se serve (R-COS-2430), e le sue seconde vie si accendono (R-COS-1444). Se e gia aperta quella di un nodo, la
## riscrive.
func apri_la_scheda(id: String) -> void:
	if finestre == null or (finestre.aperta() and _nodo_aperto == ""):
		return
	var gia_aperta := _nodo_aperto != ""
	_nodo_aperto = id
	_scheda_al_reset = partita.al_reset
	_bottone_scritto = PaginaDelNodo.bottone(partita, id)
	albero.nodo_della_scheda = id
	var pezzi := SchedaDelNodo.pezzi(partita, id, compra, _vai)
	var righe: Array = [pezzi["testa"]] + pezzi["righe"]
	var piede: Array = [pezzi["fondo"]] if pezzi["fondo"] != null else []
	if gia_aperta:
		finestre.riempi(righe, 1, piede)
	else:
		finestre.apri(righe, true, 1, piede, false, _al_foglio_chiuso, _al_foglio_misurato)


## Durante la run cresce la metallicita del reset, e "mancano 12" scende: si rifa solo il bottone, cosi le righe sopra
## restano dove il dito le ha portate.
func _aggiorna_il_bottone_della_scheda() -> void:
	var bottone := PaginaDelNodo.bottone(partita, _nodo_aperto)
	if bottone == _bottone_scritto:
		return
	_bottone_scritto = bottone
	var fondo := SchedaDelNodo.fondo(PaginaDelNodo.di(partita, _nodo_aperto), compra)
	finestre.rifai_il_piede([fondo] if fondo != null else [])


## Vero mentre la scheda di un nodo e aperta.
func legge_un_nodo() -> bool:
	return _nodo_aperto != ""


func chiudi_la_scheda() -> void:
	if _nodo_aperto != "":
		finestre.chiudi()


## Il gesto indietro (R-GEN-354). La scheda del nodo, come ogni finestra, la chiude gia principale.gd.
func indietro() -> bool:
	if prova != null:
		prova.indietro()
		return true
	if albero.in_passaggio():
		albero.salta_il_passaggio()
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
		if _nodo_aperto != "":
			apri_la_scheda(id)
		return
	if not partita.compra_nodo(id):
		return
	aggiorna()
	var apertura := partita.ultima_apertura
	if apertura.is_empty():
		if _nodo_aperto != "":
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
