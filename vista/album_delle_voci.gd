class_name VistaDellAlbum
extends VBoxContainer
## Un album aperto (R-COS-2055): in testa la freccia, il nome, il bonus di adesso e il conto; poi una fascia di terreno per
## capitolo aperto, con le voci ottenute tre per riga e la figura grande, e sotto quelle che mancano quattro per riga, in
## sagoma scura con da dove vengono (R-COS-2061). Il censimento galattico in cima alla prima fascia della Galassia
## (R-COS-2060); le voci dei capitoli non ancora aperti in una riga sola in fondo (R-COS-2075). Toccare una voce, ottenuta o
## no, apre la sua scheda.

const D := preload("res://logica/dati_degli_album.gd")

signal indietro_premuto
signal apri_voce(voce: String)

## La testa dell'album. Non sta tra le fasce: la schermata la mette sopra la lista che scorre, cosi la freccia resta a
## portata anche in fondo.
var testa: FasciaDiRoccia
var _partita: Partita
var _figure: FigureDelleVoci
## Quanto e largo il contenuto di una fascia, in punti.
var _largo := 0.0


func _init() -> void:
	add_theme_constant_override("separation", 0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


## Le voci ottenute di un album, e quelle dei capitoli aperti: quelle di un capitolo non ancora aperto non contano
## (R-COS-841).
static func ottenute(partita: Partita, album: String) -> int:
	return partita.album.voci_dell_album(album).filter(func(v): return partita.album.visibile(v["nome"])).size()


static func tutte(partita: Partita, album: String) -> int:
	return D.VOCI.filter(func(v): return v["album"] == album and v["capitolo"] <= partita.capitolo()).size()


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
	# Il posto del bordo spezzato della prima fascia, che la lista altrimenti taglierebbe dritto.
	add_child(Stile.spazio(int(Stile.ONDA_DEL_TERRENO)))
	var colore: Color = Stile.C_DELL_ALBUM[album]
	var arrivano := TestiDelleSchede.voci_che_arrivano(partita, album)
	var fasce := 0
	for capitolo in range(0, partita.capitolo() + 1):
		var voci := partita.album.voci_dell_album(album).filter(func(v): return v["capitolo"] == capitolo)
		var dopo: int = arrivano["dopo"].get(capitolo, 0)
		if voci.is_empty() and dopo == 0:
			continue
		var fascia := FasciaDiRoccia.new(colore.darkened(minf(fasce, 3) * Stile.PASSO_DI_SCURO), 40 + capitolo * 5)
		add_child(fascia)
		if fasce == 0 and album == "Galassia":
			_censimento(fascia.dentro)
			fascia.dentro.add_child(Stile.spazio(Stile.SPAZIO_SOTTO_I_DATI))
		fasce += 1
		_capitolo(fascia.dentro, capitolo, voci)
		if dopo > 0:
			# R-COS-2059: un capitolo aperto di cui il gioco non ha ancora tutte le voci (R-GEN-356, R-COS-942).
			fascia.dentro.add_child(Stile.testo("%s · %d %s più avanti" % [TestiDelleSchede.nome_del_capitolo(capitolo), dopo,
				"voce arriva" if dopo == 1 else "voci arrivano"], "PiccoloSullaRoccia"))
	var chiuse: int = arrivano["chiuse"]
	if chiuse > 0:
		var fondo := FasciaDiRoccia.new(Stile.C_STRATO_CHIUSO[0], 77)
		var riga := Stile.testo("Un'altra voce si apre più avanti" if chiuse == 1
			else "Altre %d voci si aprono più avanti" % chiuse, "PiccoloSullaRoccia")
		riga.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fondo.dentro.add_child(riga)
		add_child(fondo)


## La testa: indietro, il nome con il bonus sotto, il conto con la sua barra.
func _fai_la_testa(album: String) -> void:
	testa = FasciaDiRoccia.new(Stile.C_SOPRA_LA_STRADA, 1, Stile.MARGINE_SOPRA_NELLA_FASCIA)
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_SCHEDA)
	var freccia := Stile.bottone_indietro()
	freccia.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	freccia.pressed.connect(func(): indietro_premuto.emit())
	riga.add_child(freccia)
	var nomi := VBoxContainer.new()
	nomi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nomi.add_child(Stile.testo(album, "TitoloDelloStrato"))
	var bonus := TestiDelleSchede.bonus_in_breve(_partita, album)
	if bonus != "":
		nomi.add_child(Stile.testo(bonus, "PiccoloSullaRoccia"))
	riga.add_child(nomi)
	var quante := ottenute(_partita, album)
	var su := tutte(_partita, album)
	var conto := VBoxContainer.new()
	var numeri := TestoConTasselli.nuovo("%d / %d" % [quante, su], "SullaRoccia", TestoConTasselli.Modo.INTERO)
	numeri.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	conto.add_child(numeri)
	if quante >= su:
		var completo := TestoConTasselli.nuovo("completo", "SullaRoccia", TestoConTasselli.Modo.INTERO)
		completo.add_theme_color_override("font_color", Stile.C_COMPLETO)
		conto.add_child(completo)
	riga.add_child(conto)
	testa.dentro.add_child(riga)


func _capitolo(dove: VBoxContainer, capitolo: int, voci: Array) -> void:
	if voci.is_empty():
		return
	var avute := voci.filter(func(v): return _partita.album.visibile(v["nome"]))
	var mancanti := voci.filter(func(v): return not _partita.album.visibile(v["nome"]))
	var riga := HBoxContainer.new()
	var nome := Stile.testo(TestiDelleSchede.nome_del_capitolo(capitolo), "SopraNellaFascia")
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga.add_child(nome)
	riga.add_child(TestoConTasselli.nuovo("%d / %d" % [avute.size(), voci.size()], "PiccoloSullaRoccia",
		TestoConTasselli.Modo.INTERO))
	dove.add_child(riga)
	for gruppo in [[avute, Stile.COLONNE_OTTENUTE, true], [mancanti, Stile.COLONNE_MANCANTI, false]]:
		if gruppo[0].is_empty():
			continue
		var colonne: int = gruppo[1]
		var griglia := GridContainer.new()
		griglia.columns = colonne
		griglia.add_theme_constant_override("h_separation", Stile.SPAZIO_TRA_LE_CASELLE)
		griglia.add_theme_constant_override("v_separation", Stile.SPAZIO_TRA_LE_CASELLE)
		var cella := floorf((_largo - (colonne - 1) * Stile.SPAZIO_TRA_LE_CASELLE) / colonne)
		for v in gruppo[0]:
			griglia.add_child(_casella(v, gruppo[2], cella))
		dove.add_child(griglia)


## La casella di una voce: ottenuta, la figura, il nome, le copie e le pietrine degli strati; se manca, la sagoma e da
## dove viene. Sopra, un bottone senza aspetto grande quanto la casella.
func _casella(v: Dictionary, avuta: bool, largo: float) -> MarginContainer:
	var casella := MarginContainer.new()
	casella.name = v["nome"]
	casella.custom_minimum_size = Vector2(largo, Stile.MISURA_DEL_TOCCO)
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", Stile.SPAZIO_DENTRO_UN_DATO)
	colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nome: String = v["nome"]
	var piena := Stile.FIGURA_OTTENUTA if avuta else Stile.FIGURA_CHE_MANCA
	var misura := (piena * minf(1.0, largo / piena.x)).floor()
	var forma := FormeDelleVoci.della_voce(nome)
	if not forma.is_empty():
		var figura := _figure.figura(nome, forma, misura, Color(0, 0, 0, 0) if avuta else Stile.C_SAGOMA_SULLA_ROCCIA)
		figura.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		colonna.add_child(figura)
	elif not avuta:
		colonna.add_child(pietra_scura(misura))
	if avuta:
		var scritta := _al_centro(Nomi.voce(nome), "SullaRoccia" if forma.is_empty() else "PiccoloSullaRoccia")
		scritta.add_theme_color_override("font_color", Stile.C_INCHIOSTRO)
		if forma.is_empty():
			scritta.custom_minimum_size.y = misura.y
			scritta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		colonna.add_child(scritta)
		colonna.add_child(_al_centro("×%d" % _partita.album.copie_di(nome), "PiccoloSullaRoccia"))
		colonna.add_child(_pietrine(_partita.album.strati_di(nome)))
	else:
		colonna.add_child(_al_centro(TestiDelleSchede.DA_DOVE_VIENE.get(v["via"], ""), "PiccoloSullaRoccia"))
	casella.add_child(colonna)
	var tocco := bottone_trasparente()
	tocco.pressed.connect(func(): apri_voce.emit(nome))
	casella.add_child(tocco)
	return casella


func _al_centro(scritta: String, variante: String) -> TestoConTasselli:
	var t := Stile.testo(scritta, variante)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return t


## Le tre pietrine degli strati: chiare quelle aperte.
func _pietrine(aperti: int) -> Control:
	var c := Control.new()
	var r := Stile.RAGGIO_DELLA_PIETRINA
	c.custom_minimum_size = Vector2(0, r * 2.0)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_meta("aperti", aperti)
	c.draw.connect(func():
		var passo := r * 2.0 + Stile.SPAZIO_TRA_LE_PIETRINE
		for k in 3:
			var da := Vector2(c.size.x / 2.0 + (k - 1.5) * passo + Stile.SPAZIO_TRA_LE_PIETRINE / 2.0, 0.0)
			c.draw_colored_polygon(PackedVector2Array([da + Vector2(r, 0), da + Vector2(r * 2.0, r), da + Vector2(r, r * 2.0),
				da + Vector2(0, r)]), Stile.C_FILO_DELLA_STRADA if k < aperti else Stile.C_STRADA))
	return c


## Una voce senza immagine che manca: una pietra scura al suo posto.
static func pietra_scura(misura: Vector2) -> Control:
	var t := PezziDelFondale.Tavolozza.new()
	t.scala = 1.0
	StradaDellaTavola.pietra(t, Vector2(0, 0), minf(misura.x, misura.y) * Stile.RAGGIO_DELLA_PIETRA_CHE_MANCA,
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
	# Il totale sta accanto alle tre parti (R-COS-2078): e la massa che scorre sulla mappa della Ragnatela.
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
