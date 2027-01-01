class_name VistaDellAlbum
extends VBoxContainer
## Un album aperto (R-COS-2347): in testa la freccia, il nome e quante voci ci sono; sotto una griglia sola, nell'ordine dei
## capitoli, con le voci ottenute e quelle che mancano al loro posto, in sagoma (R-COS-2354). Gli isotopi stanno in quattro
## per riga con la loro pietra, le altre voci in tre per riga con il nome. Il censimento galattico in cima alla Galassia
## (R-COS-2353); quante voci si aprono piu avanti in una riga in fondo (R-COS-2351). Toccare una voce, ottenuta
## o no, apre la sua scheda.

signal indietro_premuto
signal apri_voce(voce: String)

## La testa dell'album. Non sta tra le fasce: la schermata la mette sopra la lista che scorre, cosi la freccia resta a
## portata anche in fondo.
var testa: FasciaDellaLista
var _partita: Partita
var _figure: FigureDelleVoci
## Quanto e largo il contenuto di una fascia, in punti.
var _largo := 0.0


func _init() -> void:
	add_theme_constant_override("separation", 0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


## Un bottone senza aspetto, da mettere sopra un disegno: premuto, lo schiarisce con la forma di una pietra.
static func bottone_trasparente() -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	for stato in ["normal", "hover", "focus", "disabled"]:
		b.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
	var premuto := StileDiPietra.schiarita()
	for stato in ["pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(stato, premuto)
	return b


func riempi(partita: Partita, figure: FigureDelleVoci, album: String, largo: float) -> void:
	_partita = partita
	_figure = figure
	_largo = largo
	_fai_la_testa(album)
	if album == "Galassia":
		var in_cima := FasciaDellaLista.new()
		_censimento(in_cima.dentro)
		add_child(in_cima)
	var voci := partita.album.voci_dei_capitoli_aperti(album, partita.capitolo())
	voci.sort_custom(func(a, b): return a["capitolo"] < b["capitolo"])
	var fascia := FasciaDellaLista.new(0)
	_griglia(fascia.dentro, voci, album == "Isotopi")
	add_child(fascia)
	var arrivano := TestiDelleSchede.voci_che_arrivano(partita, album)
	var poi: int = arrivano["chiuse"]
	for capitolo in arrivano["dopo"]:
		poi += int(arrivano["dopo"][capitolo])
	if poi > 0:
		var fondo := FasciaDellaLista.new()
		fondo.dentro.add_child(Stile.testo_centrato("Un'altra voce si apre più avanti" if poi == 1
			else "Altre %d voci si aprono più avanti" % poi, "TestoPiccolo"))
		add_child(fondo)


## La testa: indietro, il nome e il conto.
func _fai_la_testa(album: String) -> void:
	testa = FasciaDellaLista.new()
	testa.dentro.add_child(Stile.testa_con_la_freccia(album, "NomeDellaPagina", func(): indietro_premuto.emit(),
		"%d di %d" % [_partita.album.ottenute(album, _partita.capitolo()), _partita.album.tutte(album, _partita.capitolo())]))


func _griglia(dove: VBoxContainer, voci: Array, isotopi: bool) -> void:
	var griglia := GridContainer.new()
	griglia.columns = Stile.COLONNE_DEGLI_ISOTOPI if isotopi else Stile.COLONNE_DI_UN_ALBUM
	griglia.add_theme_constant_override("h_separation", 0)
	griglia.add_theme_constant_override("v_separation", Stile.SPAZIO_TRA_LE_RIGHE_DI_UN_ALBUM)
	for v in voci:
		griglia.add_child(_casella(v, floorf(_largo / griglia.columns), isotopi))
	dove.add_child(griglia)


## La casella di una voce: la figura e sotto il nome, o la pietra di un isotopo; se manca, la sagoma sola. Sopra, un
## bottone senza aspetto grande quanto la casella.
func _casella(v: Dictionary, largo: float, isotopo: bool) -> MarginContainer:
	var nome: String = v["nome"]
	var avuta := _partita.album.visibile(nome)
	var casella := MarginContainer.new()
	casella.name = nome
	casella.custom_minimum_size = Vector2(largo, Stile.MISURA_DEL_TOCCO)
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", Stile.SPAZIO_DENTRO_UN_DATO)
	colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var posto := CenterContainer.new()
	posto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	posto.custom_minimum_size.y = Stile.FIGURA_DI_UN_ISOTOPO if isotopo else minf(Stile.FIGURA_NELL_ALBUM, largo)
	var lato := posto.custom_minimum_size.y
	var forma := FormeDelleVoci.della_voce(nome)
	if forma.get("famiglia", "") == "nucleo":
		lato = roundf(lato * ImmaginiDeiNuclei.misura_accanto_agli_altri(forma["protoni"] + forma["neutroni"]))
	if not forma.is_empty():
		posto.add_child(_figure.figura(nome, forma, Vector2.ONE * lato,
			Color(0, 0, 0, 0) if avuta else Stile.C_SAGOMA_SUL_BUIO))
	else:
		posto.add_child(pietra_scura(Vector2.ONE * lato))
	colonna.add_child(posto)
	if avuta:
		colonna.add_child(Stile.testo_centrato(Nomi.voce(nome), "PietraSottoLaFigura" if forma.get("famiglia", "") == "nucleo" else "NomeSottoLaFigura"))
	casella.add_child(colonna)
	var tocco := bottone_trasparente()
	tocco.pressed.connect(func(): apri_voce.emit(nome))
	casella.add_child(tocco)
	return casella


## Una voce senza immagine: una pietra scura al suo posto.
static func pietra_scura(misura: Vector2) -> Control:
	var t := PezziDelFondale.Tavolozza.new()
	t.scala = 1.0
	PezziDelFondale.pietra(t, Vector2(0, 0), minf(misura.x, misura.y) * Stile.RAGGIO_DELLA_PIETRA_CHE_MANCA,
		Stile.C_PIETRA_CHE_MANCA, 11, 9, 3)
	var forma := t.forma()
	var c := Control.new()
	c.custom_minimum_size = misura
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func(): c.draw_mesh(forma, null, Transform2D(0.0, c.size / 2.0)))
	return c


## Il censimento galattico (R-COS-1313, R-COS-1314), senza riquadro: una riga per parte, con il nome nel suo colore e la
## massa del contatore su quella dell'ultima tacca; la linea a tacche; sotto, la classe che la nutre e la prossima copia.
func _censimento(dove: VBoxContainer) -> void:
	var intestazione := HBoxContainer.new()
	var titolo := Stile.testo("Censimento galattico", "SopraNellaFascia")
	titolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intestazione.add_child(titolo)
	# Il totale sta accanto alle tre parti (R-COS-2353): e la massa che scorre sulla mappa della Ragnatela.
	intestazione.add_child(TestoConTasselli.nuovo("%s masse solari" % NumeroGrande.da(Capitolo7.totale_del_censimento(_partita)).testo(),
		"PiccoloSullaRoccia", TestoConTasselli.Modo.INTERO))
	dove.add_child(intestazione)
	var copie_di := func(voce): return _partita.album.copie_di(voce)
	for parte in Censimento.PARTI:
		var c: float = _partita.censimento.contatori[parte]
		var tacche := Censimento.tacche(parte)
		var testa := HBoxContainer.new()
		var nome := Stile.testo(Censimento.PARTI[parte]["nome"], "SullaRoccia")
		nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nome.add_theme_color_override("font_color", Stile.colore_della_parte(parte))
		testa.add_child(nome)
		testa.add_child(TestoConTasselli.nuovo("%s / %d" % [Stile.decimale(c), int(tacche[-1]["soglia"])],
			"PiccoloSullaRoccia", TestoConTasselli.Modo.INTERO))
		dove.add_child(testa)
		dove.add_child(LineaDelCensimento.nuova(parte, c,
			tacche.map(func(t): return int(copie_di.call(t["voce"])) >= int(t["copia"]))))
		var classe := String(Classi.profilo(Censimento.PARTI[parte]["classe"])["nome"]).to_lower()
		var p := _partita.censimento.prossima(parte, copie_di)
		var dopo := "tutte le voci allo strato 2"
		if not p.is_empty():
			var quale := Nomi.voce(p["voce"]) + (", strato 2" if int(p["copia"]) == 3 else "")
			dopo = "prossima: %s, %s" % [quale, "al prossimo reset" if p["guadagnata"] else "a %d" % int(p["soglia"])]
		dove.add_child(Stile.testo("dalla %s · %s" % [classe, dopo], "PiccoloSullaRoccia"))
