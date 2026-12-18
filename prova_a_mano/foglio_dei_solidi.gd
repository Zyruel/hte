extends Control
## Il foglio di prova dei solidi dell'albero (prompt 102, passo 2; R-COS-1671): le sette forme di R-COS-1655 in ognuno
## dei caratteri di SolidiDellAlbero.CARATTERI, grandi e accanto alla misura che hanno sulla mappa, sul fondo della
## galassia, con il colore dello stato aperto. Ogni solido e una MultiMesh di una copia con lo shader del gioco, quindi
## si vede come nella mappa, movimento compreso. Non e parte del gioco: non entra negli export (exclude_filter in
## export_presets.cfg), e si lancia da sola,
##   godot --path gioco --scene res://prova_a_mano/foglio_dei_solidi.tscn -- OPZIONI
## Opzioni: --foglio=FILE (salva il foglio in un PNG e chiude), --colore=STATO (aperto, comprabile o noto; di serie
## aperto), --punto=1 (al posto dei caratteri, le forme del nodo da scoprire del prompt 103, SolidiDellAlbero.FORME_DEL_PUNTO,
## accanto a un nodo aperto e a uno noto, per la misura).

const GRANDE := 150
## La misura sulla mappa: il raggio di un nodo a zoom 1 (Stile.RAGGIO_DEL_NODO_DELL_ALBERO), con un po' di margine.
const PICCOLO := 44


func _ready() -> void:
	var opzioni := {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and "=" in a:
			opzioni[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	var stato: int = {"aperto": AlberoDisegnato.Stato.APERTO, "comprabile": AlberoDisegnato.Stato.COMPRABILE,
		"noto": AlberoDisegnato.Stato.NOTO}.get(opzioni.get("colore", "aperto"), AlberoDisegnato.Stato.APERTO)
	var colore := AlberoDisegnato.colore_dello_stato(stato)
	var fondo := ColorRect.new()
	fondo.color = Stile.C_FONDO_DELLA_GALASSIA
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var colonna := VBoxContainer.new()
	colonna.position = Vector2(16, 16)
	colonna.add_theme_constant_override("separation", 6)
	add_child(colonna)
	if opzioni.has("punto"):
		_foglio_del_punto(colonna)
		if opzioni.has("foglio"):
			_foglio(opzioni["foglio"], colonna)
		return
	var testa := HBoxContainer.new()
	testa.add_child(_scritta("", 110))
	for c in SolidiDellAlbero.CARATTERI:
		testa.add_child(_scritta(String(c).capitalize(), GRANDE + PICCOLO + 8, 26))
	colonna.add_child(testa)
	for tipo in SolidiDellAlbero.TIPI:
		var riga := HBoxContainer.new()
		riga.add_child(_scritta(tipo, 110))
		for c in SolidiDellAlbero.CARATTERI:
			var cella := HBoxContainer.new()
			cella.add_theme_constant_override("separation", 8)
			cella.alignment = BoxContainer.ALIGNMENT_CENTER
			cella.add_child(_solido(tipo, c, colore, GRANDE))
			cella.add_child(_solido(tipo, c, colore, PICCOLO))
			riga.add_child(cella)
		colonna.add_child(riga)
	if opzioni.has("foglio"):
		_foglio(opzioni["foglio"], colonna)


func _scritta(testo: String, larghezza: int, grandezza: int = 20) -> Label:
	var l := Label.new()
	l.text = testo
	l.custom_minimum_size = Vector2(larghezza, 0)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", Stile.carattere_del_testo())
	l.add_theme_font_size_override("font_size", grandezza)
	l.add_theme_color_override("font_color", Stile.C_INCHIOSTRO)
	return l


## Le forme del nodo da scoprire: una colonna per forma, grande e alla misura della mappa, e sotto la stessa forma accanto
## a un elemento aperto e a un potenziamento noto, come sulla mappa.
func _foglio_del_punto(colonna: VBoxContainer) -> void:
	var spento := AlberoDisegnato.colore_dello_stato(AlberoDisegnato.Stato.DA_SCOPRIRE)
	var testa := HBoxContainer.new()
	for f in SolidiDellAlbero.FORME_DEL_PUNTO:
		testa.add_child(_scritta(String(f).capitalize(), GRANDE + PICCOLO + 8, 26))
	colonna.add_child(testa)
	var grandi := HBoxContainer.new()
	var vicini := HBoxContainer.new()
	for f in SolidiDellAlbero.FORME_DEL_PUNTO:
		var cella := HBoxContainer.new()
		cella.add_theme_constant_override("separation", 8)
		cella.custom_minimum_size = Vector2(GRANDE + PICCOLO + 8, 0)
		cella.alignment = BoxContainer.ALIGNMENT_CENTER
		cella.add_child(_parti(SolidiDellAlbero.parti_del_punto(f), spento, GRANDE, f))
		cella.add_child(_parti(SolidiDellAlbero.parti_del_punto(f), spento, PICCOLO, f))
		grandi.add_child(cella)
		var accanto := HBoxContainer.new()
		accanto.add_theme_constant_override("separation", 4)
		accanto.custom_minimum_size = Vector2(GRANDE + PICCOLO + 8, 0)
		accanto.alignment = BoxContainer.ALIGNMENT_CENTER
		accanto.add_child(_solido("Elemento", "morbido", AlberoDisegnato.colore_dello_stato(AlberoDisegnato.Stato.APERTO),
			PICCOLO * 2))
		accanto.add_child(_parti(SolidiDellAlbero.parti_del_punto(f), spento, PICCOLO * 2, f))
		accanto.add_child(_solido("Potenziamento", "morbido",
			AlberoDisegnato.colore_dello_stato(AlberoDisegnato.Stato.NOTO), PICCOLO * 2))
		vicini.add_child(accanto)
	colonna.add_child(grandi)
	colonna.add_child(vicini)


## Un solido in una finestra 3D sua, con la camera dritta e la posa della mappa.
func _solido(tipo: String, quale: String, colore: Color, lato: int) -> SubViewportContainer:
	return _parti([{"solido": SolidiDellAlbero.solido(tipo, quale), "velata": false, "scala": 1.0}], colore, lato,
		tipo + quale)


## Le parti di un solido (come SolidiDellAlbero.parti_del_punto) in una finestra 3D sua, con la camera dritta e la posa
## della mappa.
func _parti(parti: Array, colore: Color, lato: int, seme: String) -> SubViewportContainer:
	var contenitore := SubViewportContainer.new()
	contenitore.stretch = true
	contenitore.custom_minimum_size = Vector2(lato, lato)
	contenitore.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var finestra := SubViewport.new()
	finestra.own_world_3d = true
	finestra.transparent_bg = true
	finestra.msaa_3d = Viewport.MSAA_4X
	contenitore.add_child(finestra)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.6
	camera.position = Vector3(0, 0, 10)
	finestra.add_child(camera)
	var posa := Basis(Vector3.UP, SolidiDellAlbero.POSA_DI_LATO) * Basis(Vector3.RIGHT, SolidiDellAlbero.POSA_IN_ALTO)
	for parte in parti:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = parte["solido"]
		mm.instance_count = 1
		mm.set_instance_transform(0, Transform3D(posa.scaled_local(Vector3.ONE * float(parte["scala"])), Vector3.ZERO))
		var c := colore
		if parte["velata"]:
			c.a = SolidiDellAlbero.VELO
		mm.set_instance_color(0, c)
		# La fase del movimento, la misura 1 e nessun bagliore (lo shader).
		mm.set_instance_custom_data(0, Color(float(hash(seme) % 1000) / 1000.0, 1.0, 0.0, 0.0))
		var istanze := MultiMeshInstance3D.new()
		istanze.multimesh = mm
		var materiale := SolidiDellAlbero.materiale_dei_solidi(true, parte["velata"])
		materiale.set_shader_parameter("modo", SolidiDellAlbero.MODI_DEL_MOTO.find(SolidiDellAlbero.modo_del_moto))
		istanze.material_override = materiale
		finestra.add_child(istanze)
	return contenitore


func _foglio(file: String, colonna: Control) -> void:
	OS.low_processor_usage_mode = false
	await get_tree().process_frame
	var misura := Vector2i(colonna.get_combined_minimum_size() + Vector2(32, 32))
	get_window().size = misura
	get_window().content_scale_size = misura
	for _i in 6:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(file)
	print("FOGLIO %s: %dx%d" % [file, misura.x, misura.y])
	get_tree().quit()
