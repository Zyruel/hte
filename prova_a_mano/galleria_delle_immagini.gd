extends Control
## Prova a mano delle immagini delle voci d'album (R-GEN-407, sessione scaletta-passo-9a-4): le immagini fatte in
## codice (vista/immagine_della_voce.gd), dalla forma di ogni voce (logica/forme_delle_voci.gd), in una griglia,
## per guardarle tutte insieme e per misurare quanto pesano salvate. Non e parte del gioco: non entra negli export
## (exclude_filter in export_presets.cfg), e si lancia da sola,
##   godot --path gioco --scene res://prova_a_mano/galleria_delle_immagini.tscn -- OPZIONI
## Opzioni: --voci=NOME,NOME (le voci da mostrare; un elemento si scrive "Elementi:ferro"),
## --lato=PIXEL (il lato di ogni immagine, di serie 320), --salva=CARTELLA (salva ogni immagine in PNG e in WebP
## senza perdita, dice quanto pesano, e chiude), --esci-dopo=SECONDI, --colonne=N (di serie 2),
## --foglio=FILE (salva in un PNG solo tutta la griglia, con i nomi, e chiude). --voci=galassia mostra le 18 voci
## dell'album Galassia. Una voce puo avere dopo "|" i numeri della forma da cambiare, per confrontare due modi
## ("NOME|chiave=valore", "si" vale vero e "no" falso): cosi la sessione 9b-4 ha mostrato le scelte della Galassia.
## "titolo=SCRITTA" cambia la scritta sotto l'immagine, per i fogli di confronto (sessione 9b-17).
## --voci=pianeti mostra le 14 voci dell'album Pianeti; --larghezza=PIXEL fa le immagini larghe come nella scheda,
## dove la lastra e molto piu larga che alta (sessione 9b-7). --voci=sistema_solare mostra le 33 voci dell'album Sistema
## Solare (sessione 9b-11). --voci=ragnatela mostra le 14 voci dell'album Ragnatela cosmica (sessione 9b-14).
## --voci=tutte mostra tutte le voci degli album e tutti gli elementi con il nucleo: con --salva, prima e dopo un cambio,
## per il confronto byte per byte della skill disegno-voce.
## --voci=finale mostra le 14 voci del finale, con la Nana nera, e i due disegni propri degli eventi (sessione 9b-17).
## --voci=destini_1_3 mostra le 12 voci di Destini stellari dei capitoli 1-3 che non erano nella prima prova; una voce
## con la virgola nel nome si scrive con la parte prima della virgola, "Collasso diretto" (sessione voci-destini-1-3).

const GALASSIA := ["Disco spesso", "Disco sottile", "Barra centrale", "Bracci a spirale",
	"Stelle di Popolazione III", "Stelle di Popolazione II", "Stelle di Popolazione I", "Prime galassie",
	"Ammasso globulare", "Ammasso aperto", "Alone stellare", "Galassia nana satellite", "Nube molecolare",
	"Alone di materia oscura", "Bolle di Fermi", "Buco nero supermassiccio centrale", "Galassia nana in arrivo",
	"Fusione con una galassia nana"]
const PIANETI := ["Disco protoplanetario", "Disco di detriti", "Collisione nel disco di detriti", "Pianeta terrestre",
	"Super-Terra", "Mini-Nettuno", "Nettuniano", "Gigante gassoso", "Giove caldo", "Pianeta di lava", "Mondo oceanico",
	"Pianeta attorno a due stelle", "Pianeta attorno a una pulsar", "Pianeta errante"]
const SISTEMA_SOLARE := ["Sole", "Mercurio", "Venere", "Terra", "Marte", "Giove", "Saturno", "Urano", "Nettuno", "Theia",
	"Luna", "Fascia degli asteroidi", "Cerere", "Fascia di Kuiper", "Plutone", "Haumea", "Makemake", "Eris", "Comete",
	"Sciame di meteore", "Nube di Oort", "Ganimede", "Titano", "Encelado", "Anelli di Saturno", "Eliosfera",
	"Solidi più antichi", "Europa", "Io", "Tritone", "Anelli di Urano", "Anelli di Nettuno", "Anelli di Giove"]
const RAGNATELA := ["Fondo cosmico", "Filamento", "Vuoto", "Gruppo Locale", "Galassia a disco", "Galassia ellittica",
	"Ammasso di galassie", "Galassia a disco spogliata del gas", "Gas diffuso tra le galassie", "Grande Attrattore",
	"Laniakea", "Ammasso in collisione", "Galassia nata dalla fusione", "Scontro tra ammassi"]
## Le voci del finale e i due disegni propri degli eventi (sessione 9b-17): --voci=finale.
const FINALE := ["Samario-147", "Indio-115", "Neodimio-144", "Vanadio-50", "Tungsteno-180", "Bismuto-209", "Tellurio-130",
	"Xeno-136", "Xeno-124", "Tellurio-128", "Idrogeno-1", "Nana bianca di elio", "Nana nera", "Buco nero che evapora",
	"Raggio cosmico", "Lampo gamma e onda gravitazionale"]
const DESTINI_1_3 := ["Resto di supernova", "Magnetar", "Grumo di gas in caduta", "Nana bruna", "Nana rossa",
	"Collasso diretto", "Brillamento di nana rossa", "Nova", "Supernova di tipo Ia", "Kilonova", "Binaria a raggi X",
	"Supernova magnetorotazionale"]
const DI_SERIE := ["Deuterio", "Elementi:carbonio", "Elementi:ferro", "Elementi:uranio",
	"Nana bianca di carbonio e ossigeno", "Nana bianca di ossigeno, neon e magnesio", "Pulsar",
	"Buco nero stellare", "Nebulosa planetaria"]

var _immagini := {}


func _ready() -> void:
	var opzioni := {}
	for a in OS.get_cmdline_user_args():
		var parti := a.trim_prefix("--").split("=", true, 1)
		opzioni[parti[0]] = parti[1] if parti.size() > 1 else ""
	var voci: Array = Array(opzioni["voci"].split(",")) if opzioni.has("voci") else DI_SERIE
	if voci == ["galassia"]:
		voci = GALASSIA
	if voci == ["pianeti"]:
		voci = PIANETI
	if voci == ["sistema_solare"]:
		voci = SISTEMA_SOLARE
	if voci == ["ragnatela"]:
		voci = RAGNATELA
	if voci == ["finale"]:
		voci = FINALE
	if voci == ["destini_1_3"]:
		voci = DESTINI_1_3
	if voci == ["tutte"]:
		voci = _tutte_le_voci()
	var lato := int(opzioni.get("lato", "320"))
	var larghezza := int(opzioni.get("larghezza", str(lato)))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fondo := ColorRect.new()
	fondo.color = Stile.C_FONDO
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var griglia := GridContainer.new()
	griglia.columns = int(opzioni.get("colonne", "2"))
	griglia.position = Vector2(24, 24)
	griglia.add_theme_constant_override("h_separation", 16)
	griglia.add_theme_constant_override("v_separation", 16)
	add_child(griglia)
	for voce in voci:
		var parti_della_voce: PackedStringArray = voce.split("|")
		var nome_della_voce := parti_della_voce[0]
		# Una voce con la virgola nel nome si scrive con la parte prima della virgola ("Collasso diretto").
		for v in load("res://logica/dati_degli_album.gd").VOCI:
			if (v["nome"] as String).begins_with(nome_della_voce + ","):
				nome_della_voce = v["nome"]
		var forma := (FormeDelleVoci.dell_elemento(nome_della_voce.trim_prefix("Elementi:"))
			if nome_della_voce.begins_with("Elementi:") else FormeDelleVoci.della_voce(nome_della_voce)).duplicate()
		var titolo: String = voce
		for cambio in parti_della_voce.slice(1):
			var kv: PackedStringArray = cambio.split("=")
			if kv[0] == "titolo":
				titolo = kv[1]
				continue
			forma[kv[0]] = true if kv[1] == "si" else (false if kv[1] == "no" else kv[1])
		var lastra := PanelContainer.new()
		lastra.add_theme_stylebox_override("panel", Stile.lastra(Stella.FONDO))
		var dentro := VBoxContainer.new()
		lastra.add_child(dentro)
		var im := ImmagineDellaVoce.new(forma)
		im.custom_minimum_size = Vector2(larghezza, lato)
		_immagini[voce] = im
		dentro.add_child(im)
		var nome := Label.new()
		nome.text = titolo
		nome.custom_minimum_size = Vector2(larghezza, 0)
		nome.autowrap_mode = TextServer.AUTOWRAP_WORD
		nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nome.add_theme_font_override("font", Stile.carattere_del_testo())
		nome.add_theme_font_size_override("font_size", 22)
		nome.add_theme_color_override("font_color", Stile.C_INCHIOSTRO)
		dentro.add_child(nome)
		griglia.add_child(lastra)
	if opzioni.has("salva"):
		_salva(opzioni["salva"])
	elif opzioni.has("foglio"):
		_foglio(opzioni["foglio"], griglia)
	if opzioni.has("esci-dopo"):
		get_tree().create_timer(float(opzioni["esci-dopo"])).timeout.connect(get_tree().quit)


## Tutte le voci degli album e tutti gli elementi con il nucleo, per salvare le immagini prima e dopo un cambio e
## confrontarle byte per byte (skill disegno-voce): anche le voci con la virgola nel nome, che --voci=NOME non sa dire.
func _tutte_le_voci() -> Array:
	var tutte := []
	for v in load("res://logica/dati_degli_album.gd").VOCI:
		if not v["nome"] in tutte:
			tutte.append(v["nome"])
	for e in FormeDelleVoci.MASSA_DEL_NUCLEO:
		tutte.append("Elementi:" + e)
	return tutte


## Salva ogni immagine com'e disegnata, con il fondo trasparente, e scrive quanto pesa ogni file.
func _salva(cartella: String) -> void:
	# Nel modo a basso consumo Godot non disegna se niente cambia, e l'attesa del disegno non finirebbe.
	OS.low_processor_usage_mode = false
	for _i in 3:
		await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(cartella)
	var png := 0
	var webp := 0
	for voce in _immagini:
		var img: Image = _immagini[voce].get_child(0).get_texture().get_image()
		var nome: String = voce.replace(":", "_")
		var p: String = cartella + "/" + nome + ".png"
		var w: String = cartella + "/" + nome + ".webp"
		img.save_png(p)
		img.save_webp(w)
		var dp := FileAccess.get_file_as_bytes(p).size()
		var dw := FileAccess.get_file_as_bytes(w).size()
		png += dp
		webp += dw
		print("SALVATA %s: %dx%d, PNG %d byte, WebP %d byte" % [voce, img.get_width(), img.get_height(), dp, dw])
	print("SALVATE %d immagini: PNG %d byte, WebP %d byte" % [_immagini.size(), png, webp])
	get_tree().quit()


## Salva tutta la griglia in un PNG solo, con i nomi sotto le immagini: la finestra si allarga alla griglia.
func _foglio(file: String, griglia: GridContainer) -> void:
	OS.low_processor_usage_mode = false
	await get_tree().process_frame
	var misura := Vector2i(griglia.get_combined_minimum_size() + Vector2(48, 48))
	get_window().size = misura
	get_window().content_scale_size = misura
	for _i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(file)
	print("FOGLIO %s: %dx%d" % [file, misura.x, misura.y])
	get_tree().quit()
