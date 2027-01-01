extends Node
## Prova a mano dei moti delle voci degli album (vista/moti_delle_voci.gd): registra il moto di una voce, un'immagine per
## fotogramma, sulla notte del gioco. Non e parte del gioco: non entra negli export. Si lancia da sola,
##   godot --path gioco --fixed-fps 30 --scene res://prova_a_mano/filmino_dei_moti.tscn -- --voci=Pulsar --cartella=DOVE
## Opzioni: --voci=NOME,NOME (un elemento e "Elementi:oro"; senza, le voci di --album), --album=NOME, --elenco: scrive solo i
## nomi; --cartella=DOVE, --lato=PIXEL (di serie 480), --fps=N (di serie 30), --fogli=N: solo N momenti per voce, affiancati
## in un'immagine sola; --momenti=0.1,0.5 quei momenti; --confronta: la figura ferma con gli shader di sempre e con quelli
## del moto, prima e dopo, e quanti pixel cambiano. I file si chiamano come la voce, minuscola e senza spazi.

var _opzioni := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var parti := a.trim_prefix("--").split("=", true, 1)
		_opzioni[parti[0]] = parti[1] if parti.size() > 1 else "si"
	# Nel modo a basso consumo Godot non disegna se niente cambia, e l'attesa del disegno non finirebbe.
	OS.low_processor_usage_mode = false
	for quale: String in _quali():
		if _opzioni.has("elenco"):
			print("VOCE ", quale)
		else:
			await _registra(quale)
	get_tree().quit()


func _quali() -> Array:
	if _opzioni.has("voci"):
		return Array(_opzioni["voci"].split(","))
	var quali := []
	for v in load("res://logica/dati_degli_album.gd").VOCI:
		if v["album"] == _opzioni.get("album", v["album"]) and not FormeDelleVoci.della_voce(v["nome"]).is_empty():
			quali.append(v["nome"])
	if _opzioni.get("album", "Elementi") == "Elementi":
		for elemento: String in FormeDelleVoci.MASSA_DEL_NUCLEO:
			quali.append("Elementi:" + elemento)
	return quali


static func _forma(voce: String) -> Dictionary:
	return FormeDelleVoci.dell_elemento(voce.trim_prefix("Elementi:")) if voce.begins_with("Elementi:") else FormeDelleVoci.della_voce(voce)


func _scatta(finestra: SubViewport) -> Image:
	finestra.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	return finestra.get_texture().get_image()


## L'immagine sulla notte: la finestra e trasparente, con i colori gia moltiplicati per quanto coprono.
static func _sulla_notte(img: Image) -> Image:
	img.convert(Image.FORMAT_RGBA8)
	var dati := img.get_data()
	var notte := Stile.C_FONDO
	var fondo := [notte.r8, notte.g8, notte.b8]
	for i in range(0, dati.size(), 4):
		var resta := 255 - dati[i + 3]
		if resta > 0:
			for k in 3:
				dati[i + k] = mini(255, dati[i + k] + fondo[k] * resta / 255)
			dati[i + 3] = 255
	return Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, dati)


func _registra(voce: String) -> void:
	var forma := _forma(voce)
	var quale := voce.to_lower().replace(" ", "_").replace(":", "_").replace(",", "")
	var lato := int(_opzioni.get("lato", "480"))
	var finestra := ImmagineDellaVoce.finestra_ferma(forma, Vector2i(lato, lato))
	add_child(finestra)
	var prima: Image = await _scatta(finestra)
	var moto := MotiDelleVoci.della_forma(forma, finestra.find_child("gira", true, false))
	if _opzioni.has("confronta"):
		var con_il_moto: Image = await _scatta(finestra)
		moto.comincia()
		moto.al_tempo(0.5)
		await _scatta(finestra)
		moto.ferma()
		var dopo: Image = await _scatta(finestra)
		print("CONFRONTO %s: con gli shader del moto %d pixel diversi, dopo il moto %d" % [quale, _diversi(prima, con_il_moto), _diversi(prima, dopo)])
		finestra.free()
		return
	moto.comincia()
	var momenti := []
	if _opzioni.has("momenti"):
		for m in _opzioni["momenti"].split(","):
			momenti.append(float(m))
	else:
		var quanti := int(_opzioni.get("fogli", str(int(moto.durata * float(_opzioni.get("fps", "30"))))))
		for i in quanti:
			momenti.append(float(i) / (maxi(quanti - 1, 1) if _opzioni.has("fogli") else quanti))
	var a_fogli := _opzioni.has("fogli") or _opzioni.has("momenti")
	var foglio := Image.create(lato * momenti.size(), lato, false, Image.FORMAT_RGBA8)
	DirAccess.make_dir_recursive_absolute(_opzioni["cartella"] + ("" if a_fogli else "/" + quale))
	for i in momenti.size():
		moto.al_tempo(momenti[i])
		var img := await _scatta(finestra)
		if a_fogli:
			foglio.blit_rect(_sulla_notte(img), Rect2i(0, 0, lato, lato), Vector2i(lato * i, 0))
		else:
			img.save_webp("%s/%s/%04d.webp" % [_opzioni["cartella"], quale, i])
	if a_fogli:
		foglio.save_png("%s/%s.png" % [_opzioni["cartella"], quale])
	finestra.free()
	print("FATTO %s: %d" % [quale, momenti.size()])


static func _diversi(a: Image, b: Image) -> int:
	var x := a.get_data()
	var y := b.get_data()
	var quanti := 0
	for i in range(0, x.size(), 4):
		if absi(x[i] - y[i]) > 3 or absi(x[i + 1] - y[i + 1]) > 3 or absi(x[i + 2] - y[i + 2]) > 3 or absi(x[i + 3] - y[i + 3]) > 3:
			quanti += 1
	return quanti
