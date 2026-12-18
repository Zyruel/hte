class_name SchermataAlbero
extends Schermata
## L'albero del Cosmo, disegnato come albero degli elementi a spirale, come una galassia (prompt 92; AlberoDisegnato,
## FormaDellAlbero). Prende il posto della lista in due parti (R-COS-739, Sostituita il 2026-12-01: le regole ora danno i
## legami tra i nodi, R-COS-1438).
##
## In cima, ferma, la metallicita spendibile adesso e quella dopo il reset (R-COS-836); sotto la mappa, che si trascina e
## si ingrandisce, con i bottoni + e - in un angolo. Un nodo toccato apre la sua scheda nella finestra comune
## (SchedaDelNodo); dal riepilogo si compra (R-COS-838), durante la run si guarda (R-COS-837). In fondo, ferma, Nuova
## stella quando ci si arriva dal riepilogo (R-COS-746). Un capitolo che si apre comprando il suo nodo (R-COS-1644) si
## annuncia con una finestra subito dopo l'acquisto (R-COS-1659; scelta di design "Finestra subito", con il motivo "Non si
## perde"). Se si puo comprare e quanto manca lo dice la logica (Partita): qui si disegna.

## Mandato da Nuova stella: principale.gd torna alla Run, dove la run nuova parte con il primo tap.
signal nuova_stella
## Mandati dai rimandi della scheda: principale.gd apre la scheda dell'elemento nella Tavola, o la voce nell'album.
signal apri_elemento(elemento: String)
signal apri_voce(album: String, voce: String)

var finestre: Finestre
var albero: AlberoDisegnato
var _spiegazione := Label.new()
var _nuova_stella := Button.new()
var _spendibile := Label.new()
var _dopo := Label.new()
var _riquadro_dopo := PanelContainer.new()


func _init(la_partita: Partita, le_finestre: Finestre = null) -> void:
	super(la_partita)
	finestre = le_finestre


func costruisci() -> void:
	titolo.text = "Albero del Cosmo"
	# La mappa non scorre come una lista: prende il posto dello scorrimento della schermata, nella sua colonna. Costruita
	# senza schermo (nelle prove) la colonna non c'e ancora: tutto va nel corpo.
	var colonna: Node = _scorri.get_parent() if _scorri.get_parent() != null else corpo
	if colonna != corpo:
		_scorri.visible = false
	colonna.add_child(_due_riquadri())
	_spiegazione.theme_type_variation = "TestoPiccolo"
	_spiegazione.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	colonna.add_child(_spiegazione)
	albero = AlberoDisegnato.new(partita)
	albero.nodo_toccato.connect(apri_la_scheda)
	# Con una finestra aperta sopra (la scheda di un nodo) la mappa aspetta a cambiare: la scoperta si anima quando la
	# finestra si chiude (prompt 103).
	albero.coperta = func(): return finestre != null and finestre.aperta()
	albero.add_child(_bottoni_dello_zoom())
	if OS.is_debug_build():
		albero.add_child(_bottoni_della_prova_3d())
	colonna.add_child(albero)
	# Nuova stella sta ferma in fondo, sotto la mappa.
	_nuova_stella = Stile.bottone("Nuova stella")
	_nuova_stella.pressed.connect(func(): nuova_stella.emit())
	colonna.add_child(_nuova_stella)


## I bottoni + e - nell'angolo in basso a destra della mappa (scelta di design "Gesti e bottoni"): ingrandiscono attorno
## al centro del riquadro, e funzionano anche dove lo zoom con due dita non arriva.
func _bottoni_dello_zoom() -> VBoxContainer:
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", 8)
	colonna.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	colonna.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	colonna.grow_vertical = Control.GROW_DIRECTION_BEGIN
	colonna.offset_right = -8.0
	colonna.offset_bottom = -8.0
	for coppia in [["+", Stile.PASSO_DELLO_ZOOM], ["−", 1.0 / Stile.PASSO_DELLO_ZOOM]]:
		var b := Stile.bottone(coppia[0])
		b.custom_minimum_size = Vector2(Stile.MISURA_DEL_TOCCO, Stile.MISURA_DEL_TOCCO)
		b.add_theme_font_size_override("font_size", Stile.CARATTERE_TITOLO)
		var fattore: float = coppia[1]
		b.pressed.connect(func(): albero.ingrandisci(fattore, albero.size / 2.0))
		colonna.add_child(b)
	return colonna


## Solo nelle versioni di debug (OS.is_debug_build), per la prova di fattibilita del prompt 102 sul telefono, dove non ci
## sono le opzioni della riga di comando: "Vista" passa dalla mappa piatta alla galassia inclinata a 45, 55 e 65 gradi con i
## solidi 3D; "Pieno" mostra tutti i nodi come aperti, senza cambiare la partita; accanto, i fotogrammi al secondo. Nelle
## versioni per gli amici, in release, non ci sono. "Sfondo" spegne lo sfondo della galassia, per capire sul telefono che
## cosa pesa sui fotogrammi. Per le scelte del prompt 103: "Moto" passa tra i modi del moto dei solidi e "no", "?" tra le
## forme del nodo da scoprire, "Anima" rifa l'animazione dell'apertura di un nodo.
func _bottoni_della_prova_3d() -> HFlowContainer:
	var riga := HFlowContainer.new()
	riga.add_theme_constant_override("h_separation", 8)
	riga.add_theme_constant_override("v_separation", 8)
	riga.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	riga.offset_left = 8.0
	riga.offset_top = 8.0
	riga.offset_right = -8.0
	riga.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var viste := [0.0, 45.0, 55.0, 65.0]
	var vista := Stile.bottone("Vista: 2D" if AlberoDisegnato.alto_in_3d == 0.0 else "Vista: %d°" % int(AlberoDisegnato.alto_in_3d))
	vista.pressed.connect(func():
		var dopo: float = viste[(viste.find(AlberoDisegnato.alto_in_3d) + 1) % viste.size()]
		albero.cambia_vista(dopo)
		vista.text = "Vista: 2D" if dopo == 0.0 else "Vista: %d°" % int(dopo))
	riga.add_child(vista)
	var pieno := Stile.bottone("Pieno: no")
	pieno.pressed.connect(func():
		albero.cambia_tutti_in_prova()
		pieno.text = "Pieno: sì" if albero.tutti_in_prova else "Pieno: no")
	riga.add_child(pieno)
	var sfondo := Stile.bottone("Sfondo: sì")
	sfondo.pressed.connect(func():
		albero.sfondo.visible = not albero.sfondo.visible
		sfondo.text = "Sfondo: sì" if albero.sfondo.visible else "Sfondo: no")
	riga.add_child(sfondo)
	var modi: Array = SolidiDellAlbero.MODI_DEL_MOTO + ["no"]
	var moto := Stile.bottone("Moto: " + SolidiDellAlbero.modo_del_moto)
	moto.pressed.connect(func():
		var adesso: String = SolidiDellAlbero.modo_del_moto if SolidiDellAlbero.moto else "no"
		var dopo: String = modi[(modi.find(adesso) + 1) % modi.size()]
		SolidiDellAlbero.moto = dopo != "no"
		if dopo != "no":
			SolidiDellAlbero.modo_del_moto = dopo
		albero.cambia_vista(AlberoDisegnato.alto_in_3d)
		moto.text = "Moto: " + dopo)
	riga.add_child(moto)
	var punto := Stile.bottone("?: " + SolidiDellAlbero.forma_del_punto)
	punto.pressed.connect(func():
		var forme := SolidiDellAlbero.FORME_DEL_PUNTO
		SolidiDellAlbero.forma_del_punto = forme[(forme.find(SolidiDellAlbero.forma_del_punto) + 1) % forme.size()]
		albero.cambia_vista(AlberoDisegnato.alto_in_3d)
		punto.text = "?: " + SolidiDellAlbero.forma_del_punto)
	riga.add_child(punto)
	var anima := Stile.bottone("Anima")
	anima.pressed.connect(albero.prova_l_animazione)
	riga.add_child(anima)
	var fotogrammi := Label.new()
	fotogrammi.add_theme_color_override("font_color", Color("#7dffb0"))
	riga.add_child(fotogrammi)
	var orologio := Timer.new()
	orologio.wait_time = 0.5
	orologio.autostart = true
	orologio.timeout.connect(func(): fotogrammi.text = "%d fps" % Engine.get_frames_per_second())
	riga.add_child(orologio)
	return riga


## I due riquadri in cima: la spendibile adesso e quella dopo il reset, con il bordo verde (R-COS-836).
func _due_riquadri() -> HBoxContainer:
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", 12)
	var primo := _riquadro("Spendibile ora", _spendibile, Stile.lastra(Stile.C_PANNELLO, Stile.C_OMBRA, 8))
	riga.add_child(primo)
	var bordo := Stile.lastra(Stile.C_PANNELLO, Stile.C_OMBRA, 8)
	bordo.set_border_width_all(2)
	bordo.border_color = SchedaDelNodo.C_BASTA
	_riquadro_dopo = _riquadro("Dopo il reset", _dopo, bordo)
	_dopo.add_theme_color_override("font_color", SchedaDelNodo.C_BASTA)
	riga.add_child(_riquadro_dopo)
	return riga


func _riquadro(nome: String, valore: Label, lastra: StyleBoxFlat) -> PanelContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", lastra)
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", 0)
	var n := Label.new()
	n.text = nome
	n.theme_type_variation = "TestoPiccolo"
	colonna.add_child(n)
	valore.add_theme_font_size_override("font_size", Stile.CARATTERE_TITOLO)
	colonna.add_child(valore)
	p.add_child(colonna)
	return p


func aggiorna() -> void:
	accanto_al_titolo.text = ""
	_spendibile.text = partita.metallicita_spendibile.testo()
	_dopo.text = partita.metallicita_dopo_il_reset().testo()
	_riquadro_dopo.visible = not partita.al_reset
	_spiegazione.text = ("Dal riepilogo della supernova: tocca un nodo per comprarlo, prima del primo tap."
		if partita.al_reset else "Durante la run l'albero si guarda: tocca un nodo per la sua scheda; si compra al reset.")
	# Il tronco pronto si prende prima della stella nuova (R-COS-1677; scelta di design "Nuova stella spenta").
	var da_prendere := partita.tronco_da_prendere()
	if partita.al_reset and not da_prendere.is_empty():
		# La riga e un Label semplice, che non disegna i tasselli dei nomi: dice il colore del nodo, non il nome.
		_spiegazione.text = "Prima della stella nuova prendi il nodo arancio: è pronto, e si prende gratis."
	albero.aggiorna()
	_nuova_stella.visible = partita.al_reset
	_nuova_stella.disabled = not da_prendere.is_empty()


## I nomi dei nodi del tronco, con l'articolo: "l'ossigeno", "il neon e il magnesio".
static func _nomi_del_tronco(ids: Array) -> String:
	var nomi := ids.map(func(id): return Nomi.nel_testo(TestiDellAlbero.CON_L_ARTICOLO.get(id, id)))
	return " e ".join(nomi)


## Quando la schermata si apre dalla barra: la mappa inquadra i nodi che si vedono (scelta di Claude, Proposta).
func torna_in_cima() -> void:
	albero.mossa = false
	albero.inquadra_i_visibili()


## Apre la scheda del nodo nella finestra comune, con il titolo e il sottotitolo fermi.
func apri_la_scheda(id: String) -> void:
	if finestre == null:
		return
	finestre.apri(SchedaDelNodo.righe(partita, id, compra, _vai), true, 2)


## Un rimando della scheda: chiude la finestra e va alla Tavola o all'album.
func _vai(album: String, voce: String) -> void:
	if finestre != null:
		finestre.chiudi()
	if album == "Tavola":
		apri_elemento.emit(voce)
	else:
		apri_voce.emit(album, voce)


## Compra un livello dal bottone della scheda; poi la scheda si riapre con il livello nuovo, o, se l'acquisto ha aperto un
## capitolo, al suo posto si apre l'annuncio del capitolo.
func compra(id: String) -> void:
	# Il bottone Prendi di un nodo del tronco pronto (R-COS-1677).
	if id in partita.tronco_da_prendere():
		partita.prendi_il_tronco()
		aggiorna()
		if finestre != null:
			finestre.chiudi()
			apri_la_scheda(id)
		return
	if not partita.compra_nodo(id):
		return
	aggiorna()
	if finestre == null:
		return
	finestre.chiudi()
	var apertura := partita.ultima_apertura
	if apertura.is_empty():
		apri_la_scheda(id)
	else:
		finestre.apri(righe_dell_annuncio(apertura), true)


## Le righe della finestra che annuncia un capitolo aperto comprando il suo nodo: il titolo, il riquadro del capitolo del
## riepilogo del reset (R-COS-744), che dice che cosa porta, e le voci arrivate nell'album.
static func righe_dell_annuncio(apertura: Dictionary) -> Array:
	var c := int(apertura["capitolo"])
	var righe := [Stile.testo("Il finale si apre" if c == Finale.CAPITOLO else "Capitolo %d aperto" % c, "Titolo")]
	var riquadro := _riquadro_del_capitolo(c)
	if riquadro != null:
		righe.append(riquadro)
	var voci: Array = apertura.get("voci", [])
	if not voci.is_empty():
		righe.append(Stile.testo("Nell'album: " + ", ".join(voci.map(func(v): return Nomi.voce(String(v)))) + ".",
			"TestoPiccolo"))
	return righe


static func _riquadro_del_capitolo(c: int) -> PanelContainer:
	match c:
		3:
			return RiepilogoDelReset.riquadro_del_capitolo_3(null)
		4:
			return RiepilogoDelReset.riquadro_del_capitolo_4(null)
		5:
			return RiepilogoDelReset.riquadro_del_capitolo_5(null)
		6:
			return RiepilogoDelReset.riquadro_del_capitolo_6(null)
		7:
			return RiepilogoDelReset.riquadro_del_capitolo_7(null)
		Finale.CAPITOLO:
			return RiepilogoDelReset.riquadro_del_finale(null)
	return null
