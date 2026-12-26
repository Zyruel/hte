extends "res://prove/base_delle_prove.gd"
## La scheda non perde niente (prompt 142, tappa 3): per ogni voce di ogni album e per ogni elemento della Tavola, in
## piu partite (piena, con una copia sola, senza niente, con le istruzioni, con le caselle in coda), si apre la scheda
## e si controlla che a schermo ci sia tutto cio che i dati e la logica hanno da dire di quella voce: nome, strati,
## copie o livello, barra, testi, dati, bonus o effetto, voci collegate, indizio e istruzione. L'elenco di cio che ci
## deve essere e stato scritto contro la scheda di prima, prima di rifarla: se cambia la scheda, l'elenco resta.

const STATI := ["piena", "una copia", "senza niente", "istruzioni", "in coda"]


func prove_che_ogni_scheda_di_una_voce_dica_tutto() -> void:
	var prima := _togli_le_pause()
	for stato in STATI:
		await _controlla_le_voci(stato)
	_rimetti_le_pause(prima)


func prove_che_ogni_scheda_di_un_elemento_dica_tutto() -> void:
	var prima := _togli_le_pause()
	for stato in ["piena", "una copia", "senza niente"]:
		await _controlla_gli_elementi(stato)
	_rimetti_le_pause(prima)


## I fotogrammi che le prove aspettano restano gli stessi, senza la pausa tra uno e l'altro: il tetto dei fotogrammi, e
## il sonno che senza schermo Godot fa dopo ogni fotogramma. Restituisce cio che c'era, per _rimetti_le_pause.
func _togli_le_pause() -> Array:
	var prima := [Engine.max_fps, OS.low_processor_usage_mode_sleep_usec]
	Engine.max_fps = 0
	OS.low_processor_usage_mode_sleep_usec = 0
	return prima


func _rimetti_le_pause(prima: Array) -> void:
	Engine.max_fps = prima[0]
	OS.low_processor_usage_mode_sleep_usec = prima[1]


## I dati che sono un numero (R-GEN-493) si dividono davvero dal resto della loro frase: un inizio scritto a mano che
## non combacia con il valore, o un campo che la voce non ha, si vede qui e non a schermo.
func prova_che_i_numeri_dei_dati_si_dividano() -> void:
	var rotti := []
	var quanti := 0
	for voce: String in Album.S2.NUMERI:
		var campi: Array = Album.S2.NUMERI[voce].keys()
		var v := Partita.new().album.dati_della_voce(voce)
		for d in Album.dati_dello_strato_2(v):
			if d[0] in campi:
				campi.erase(d[0])
				quanti += 1
				if Album.spezza_il_numero(d[1], Album.numero_del_dato(voce, d[0])).is_empty():
					rotti.append("%s: %s" % [voce, d[0]])
		for campo in campi:
			rotti.append("%s: non ha il campo %s" % [voce, campo])
	controlla(quanti > 60 and rotti.is_empty(), "ogni numero di una voce si divide dal resto: %d, rotti %s" % [quanti, rotti])
	rotti.clear()
	quanti = 0
	for c in Tavola.D.FILA:
		for d in Tavola.dati_dello_strato_2(c["elemento"]):
			# Restano frasi solo le due che dicono che nel Sole non c'e.
			if not Tavola.D.FINE_DEL_NUMERO.has(d[0]) or (d[1] as String).begins_with("Non c'è"):
				continue
			quanti += 1
			if Album.spezza_il_numero(d[1], Tavola.numero_del_dato(d[0], d[1])).is_empty():
				rotti.append("%s: %s" % [c["elemento"], d[0]])
	controlla(quanti > 200 and rotti.is_empty(), "i numeri degli elementi si dividono: %d, rotti %s" % [quanti,
		rotti.slice(0, 8)])


## Il soggetto di nessuna figura ferma esce dal suo riquadro, in un album, in cima a una scheda e nei riquadri quadrati
## della pagina di fine run (R-COS-1345, R-COS-2061): il pianeta con la Terra accanto si rimpicciolisce quanto basta. La
## scheda si prova alla larghezza piu stretta, quella della scala a 130 per cento. Cio che arriva da fuori
## (PezziDelleImmagini.PUO_USCIRE) esce, e per lui il soggetto non si rimpicciolisce. Le palline ripetute (MultiMesh)
## non si contano: senza schermo Godot non dice dove stanno.
func prova_che_nessuna_figura_esca_dal_suo_riquadro() -> void:
	var fuori := []
	var quante := 0
	var scheda := Vector2(506.0, Stile.ALTEZZA_DELL_IMMAGINE_DELLA_VOCE)
	for v in DatiDegliAlbum.VOCI:
		var forma := FormeDelleVoci.della_voce(v["nome"])
		if forma.is_empty():
			continue
		quante += 1
		for misura: Vector2 in [Stile.FIGURA_OTTENUTA, Stile.FIGURA_CHE_MANCA]:
			var finestra := ImmagineDellaVoce.finestra_ferma(forma, Vector2i(misura))
			_controlla_che_stia_dentro(finestra, misura, "%s nell'album" % v["nome"], fuori)
			finestra.free()
		var bottone := ImmagineDellaVoce.nella_scheda(forma)
		prove.root.add_child(bottone)
		bottone.size = scheda
		var immagine: ImmagineDellaVoce = bottone.get_child(0)
		_controlla_che_stia_dentro(immagine._finestra, scheda, "%s nella scheda" % v["nome"], fuori)
		bottone.free()
		var quadrata := ImmagineDellaVoce.new(forma)
		prove.root.add_child(quadrata)
		quadrata.size = Vector2(440, 440)
		_controlla_che_stia_dentro(quadrata._finestra, quadrata.size, "%s alla fine della run" % v["nome"], fuori)
		quadrata.free()
	controlla(quante > 100 and fuori.is_empty(), "nessuna figura esce dal suo riquadro: %d voci, fuori %d %s" % [quante,
		fuori.size(), fuori.slice(0, 8)])
	var rimpiccioliti := []
	for nome in ["Grumo di gas in caduta", "Raggio cosmico", "Sciame di meteore", "Pianeta errante", "Eliosfera"]:
		for misura: Vector2 in [Stile.FIGURA_CHE_MANCA, scheda, Vector2(440, 440)]:
			var finestra := ImmagineDellaVoce.finestra_ferma(FormeDelleVoci.della_voce(nome), Vector2i(misura))
			for camera in finestra.get_children():
				if camera is Camera3D and not is_equal_approx(camera.fov, ImmagineDellaVoce.APERTURA):
					rimpiccioliti.append("%s a %d" % [nome, misura.x])
			finestra.free()
	controlla(rimpiccioliti.is_empty(), "le figure fatte per uscire dal riquadro restano grandi: %s" % [rimpiccioliti])
	# Un riquadro che cambia misura durante il giro: alla fine l'inquadratura e quella della figura ferma.
	var girata := ImmagineDellaVoce.new(FormeDelleVoci.della_voce("Pianeta attorno a una pulsar"))
	prove.root.add_child(girata)
	girata.size = Vector2(200, 150)
	girata.fai_un_giro()
	girata._process(ImmagineDellaVoce.DURATA_DEL_GIRO / 4.0)
	girata.size = Vector2(190, 150)
	girata._process(ImmagineDellaVoce.DURATA_DEL_GIRO)
	var ferma := ImmagineDellaVoce.finestra_ferma(FormeDelleVoci.della_voce("Pianeta attorno a una pulsar"),
		Vector2i(190, 150))
	var aperture := [(girata._finestra.get_node("camera") as Camera3D).fov, (ferma.get_node("camera") as Camera3D).fov]
	controlla(is_equal_approx(aperture[0], aperture[1]),
		"dopo il giro la figura ha l'inquadratura di quella ferma: %s" % [aperture])
	ferma.free()
	girata.free()


## Un album con un bonus ne dice il valore (R-COS-2057): Pianeti il peso di quattro elementi nella Tavola, che vale subito
## (R-COS-332), la Ragnatela cosmica quanto pesa ogni stella nel censimento, dalla run dopo (R-COS-623). Il Sistema Solare
## non ha ancora un valore (R-COS-329) e non ne dice uno.
func prova_che_il_bonus_di_un_album_si_dica() -> void:
	var p := Partita.new()
	# Due voci allo strato 2 per album: quattro strati, cioe 1 + 4/26.
	for nome in ["Pianeta terrestre", "Super-Terra", "Filamento", "Vuoto"]:
		p.album.copie[nome] = 3
	var pianeti := TestiDelleSchede.bonus_in_breve(p, "Pianeti")
	controlla(pianeti == "nella Tavola {26}, {8}, {14} e {12} contano ×1,15", "il bonus di Pianeti: " + pianeti)
	var ragnatela := TestiDelleSchede.bonus_in_breve(p, "Ragnatela cosmica")
	controlla(ragnatela == "nel censimento galattico ogni stella pesa ×1,15 dalla run dopo",
		"il bonus della Ragnatela cosmica: " + ragnatela)
	controlla(TestiDelleSchede.bonus_in_breve(p, "Sistema Solare") == "", "il Sistema Solare non ha un valore da dire")
	for album in ["Isotopi", "Destini stellari", "Pianeti", "Galassia", "Ragnatela cosmica"]:
		controlla(TestiDelleSchede.bonus_in_breve(p, album) != "" and TestiDelleSchede.SPIEGA_IL_BONUS.has(album),
			"%s ha il valore del bonus e la sua spiegazione" % album)


## Gli elementi citati nella frase di come e arrivata una voce e nella riga di quando vale l'effetto di un elemento sono
## scritti come nel resto del gioco, con il numero nel tassello (nomi.gd, R-COS-789): ripassarle non cambia niente.
func prova_che_le_frasi_della_scheda_passino_dai_nomi() -> void:
	var umane := []
	for v in DatiDegliAlbum.VOCI:
		var come := TestiDelleSchede.come_e_arrivata(v)
		if Nomi.nel_testo(come) != come:
			umane.append("%s: %s" % [v["nome"], come])
	controlla(umane.is_empty(), "come e arrivata una voce, con i nomi del gioco: restano %d %s" % [umane.size(), umane])
	# La riga del litio, che dice quanto elio ha la scorta: e la sola riga di effetto che nomina un elemento per esteso.
	var p := Partita.new()
	p.album.copie["Elementi:litio"] = 4
	var quando: String = Tavola.righe(p, "litio")[0]["quando"]
	controlla(quando.begins_with("Accesa") and Nomi.nel_testo(quando) == quando, "la riga del litio nomina l'elio: " + quando)


## I tentativi a vuoto di una voce che manca sono pietre, una per tentativo, piene quelle fatte (R-GEN-498).
func prova_che_i_tentativi_siano_pietre() -> void:
	var p := Partita.new()
	var scheda := SchedaDellaVoce.new(p)
	var v: Dictionary = {}
	for x in DatiDegliAlbum.VOCI:
		if x["via"] != "non_esiste" and not p.album.visibile(x["nome"]) and not p.album.istruzione_visibile(x["nome"], 0):
			v = x
			break
	scheda.mostra_voce(v["album"], v["nome"])
	var pietre: Control = scheda.find_child("Tentativi", true, false)
	controlla(pietre != null and pietre.get_meta("tutti") == DatiDegliAlbum.TENTATIVI_PER_L_ISTRUZIONE
		and pietre.get_meta("fatti") == 0, "%s: le pietre dei tentativi" % v["nome"])
	scheda.free()


## Un album chiuso dice la sua grandezza, il nome e quando si apre, ha la sua figura spenta e non si tocca
## (R-COS-2073): la scala dal piccolo al grande si legge fin dal primo capitolo.
func prova_che_un_album_chiuso_dica_la_sua_grandezza() -> void:
	var p := Partita.new()
	var s := SchermataAlbum.new(p)
	prove.root.add_child(s)
	s.aggiorna()
	await _aspetta()
	var chiusi := TestiDelleSchede.DAL_PIU_PICCOLO.filter(func(c): return not p.album.aperto(c[0]))
	controlla(chiusi.size() >= 5, "in una partita nuova quasi tutti gli album sono chiusi: %d" % chiusi.size())
	for coppia in chiusi:
		var banda := s.corpo.find_child(coppia[0], true, false)
		var scritte := banda.find_children("*", "Control", true, false).filter(func(n): return "text" in n).map(
			func(n): return String(n.text))
		var quando: String = DatiDegliAlbum.ALBUM.filter(func(a): return a["nome"] == coppia[0])[0]["si_apre"]
		controlla(scritte == [coppia[1], coppia[0], quando], "%s chiuso dice grandezza, nome e quando: %s" % [coppia[0], scritte])
		var disegno := banda.find_child("Disegno", true, false) as Control
		controlla(disegno != null and disegno.get_meta("spento") and banda.find_children("*", "Button", true, false).is_empty(),
			"%s chiuso ha la figura spenta e non si tocca" % coppia[0])
		if disegno is TextureRect:
			controlla(disegno.material == FigureDelleVoci.materiale_spento(Stile.C_FIGURA_SPENTA),
				"la figura di %s e nel colore spento" % coppia[0])
	s.free()


## I conti sono della prova: la camera di quella finestra e i vertici del modello che ha dentro.
func _controlla_che_stia_dentro(finestra: SubViewport, misura: Vector2, chi: String, fuori: Array) -> void:
	var camera: Camera3D
	var modello: Node3D
	for figlio in finestra.get_children():
		if figlio is Camera3D:
			camera = figlio
		elif not figlio.is_queued_for_deletion():
			modello = figlio
	var arriva := _fin_dove_arriva(modello, camera.transform.affine_inverse(), tan(deg_to_rad(camera.fov) / 2.0))
	if arriva.x > misura.x / misura.y or arriva.y > 1.0:
		fuori.append("%s (%.2f, %.2f)" % [chi, arriva.x, arriva.y])


## Fin dove arrivano i vertici di un nodo, in mezze altezze del riquadro: di lato, e in su o in giu.
func _fin_dove_arriva(nodo: Node, verso_la_camera: Transform3D, tangente: float) -> Vector2:
	var arriva := Vector2.ZERO
	if nodo is Node3D and (not nodo.visible or nodo.has_meta(PezziDelleImmagini.PUO_USCIRE)):
		return arriva
	if nodo is Node3D:
		verso_la_camera = verso_la_camera * nodo.transform
	if nodo is MeshInstance3D and nodo.mesh != null:
		for k in nodo.mesh.get_surface_count():
			for punto: Vector3 in nodo.mesh.surface_get_arrays(k)[Mesh.ARRAY_VERTEX]:
				var q := verso_la_camera * punto
				arriva = arriva.max(Vector2(absf(q.x), absf(q.y)) / (-q.z * tangente))
	for figlio in nodo.get_children():
		arriva = arriva.max(_fin_dove_arriva(figlio, verso_la_camera, tangente))
	return arriva


## I blocchi sul buio di una scheda senza niente dentro: R-GEN-491 non ne vuole.
func _blocchi_vuoti(s: SchedaDellaVoce) -> int:
	return s._colonna.get_children().filter(func(b):
		return not b is FasciaDiRoccia and b.get_child(0).get_child_count() == 0).size()


## I bottoni e le scritte di una schermata che stanno fuori dalla lista che scorre.
func _fermi_in_testa(s: SchermataAlbum, tipo: String) -> Array:
	return s.find_children("*", tipo, true, false).filter(func(n):
		return n.is_visible_in_tree() and not _in_una_lista(n))


## Le viste montate in una finestra grande come il telefono, al 100 e al 130 per cento: la larghezza, i bersagli di 80
## punti, il ritorno nello stesso punto, il gesto indietro (R-GEN-354) e le figure delle voci.
func prove_delle_viste_sullo_schermo() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	var scala := finestra.content_scale_factor
	var pause := _togli_le_pause()
	var a_risparmio := OS.low_processor_usage_mode
	OS.low_processor_usage_mode = false
	await prove.process_frame
	finestra.size = Vector2i(720, 1600)
	# Come il gioco (principale.gd): dentro una lista bottoni e riquadri lasciano passare il dito (R-GEN-368).
	var albero: SceneTree = prove
	albero.node_added.connect(Stile.lascia_scorrere)
	for quanto in [1.0, 1.3]:
		finestra.content_scale_factor = quanto
		await _aspetta()
		await _elenco_album_e_ritorno(quanto)
		await _le_schede_sullo_schermo(quanto)
	albero.node_added.disconnect(Stile.lascia_scorrere)
	finestra.size = misura
	finestra.content_scale_factor = scala
	_rimetti_le_pause(pause)
	OS.low_processor_usage_mode = a_risparmio


func _elenco_album_e_ritorno(quanto: float) -> void:
	var p := _partita_per("piena")
	var s := SchermataAlbum.new(p)
	prove.root.add_child(s)
	s.aggiorna()
	await _aspetta()
	controlla(absf(s.size.x - 720.0 / quanto) < 1.0, "l'album e largo come sul telefono (%s): %d" % [quanto, s.size.x])
	_controlla_il_posto(s, "elenco", quanto)
	var bande := s.corpo.find_children("*", "Button", true, false)
	controlla(bande.size() == TestiDelleSchede.DAL_PIU_PICCOLO.size(), "ogni album aperto si tocca (%s): %d" % [quanto,
		bande.size()])
	s.scorri_a(100)
	await _aspetta()
	var nell_elenco := s._scorri.scroll_vertical
	controlla(_fermi_in_testa(s, "Control").any(func(n):
		return n is TestoConTasselli and n.text == "Dal più piccolo al più grande"),
		"la testa dell'elenco resta in alto mentre si scorre (%s)" % quanto)
	(bande[0] as Button).pressed.emit()
	await _aspetta()
	controlla(s.album_aperto == "Isotopi" and s.voce_aperta == "" and s._scorri.scroll_vertical == 0,
		"la prima banda apre gli Isotopi, in cima (%s)" % quanto)
	_controlla_il_posto(s, "album", quanto)
	# Le figure si disegnano poche per volta, e solo vicino a cio che si vede.
	var caselle := s.corpo.find_children("*", "Button", true, false).size()
	for i in 20:
		await prove.process_frame
	controlla(s._figure.conto()[0] > 0 and s._figure.conto()[0] < caselle,
		"si disegnano solo le figure vicine (%s): %d di %d" % [quanto, s._figure.conto()[0], caselle])
	s.scorri_a(600)
	await _aspetta()
	var punto := s._scorri.scroll_vertical
	# Come nel disegno, la testa dell'album resta ferma: la freccia si tocca anche in fondo.
	var frecce := _fermi_in_testa(s, "Button")
	controlla(frecce.size() == 1 and frecce[0].global_position.y >= 0.0,
		"la freccia dell'album resta in alto mentre si scorre (%s): %d" % [quanto, frecce.size()])
	s.apri_la_voce("Isotopi", "Carbonio-12")
	await _aspetta()
	controlla(punto > 0 and s._scheda.visible and not s._scorri.visible, "la voce apre la sua scheda (%s)" % quanto)
	controlla(s.indietro(), "dalla scheda il gesto indietro torna all'album (R-GEN-354)")
	await _aspetta()
	controlla(s.album_aperto == "Isotopi" and s.voce_aperta == "" and s._scorri.scroll_vertical == punto,
		"tornando l'album e nello stesso punto (%s): %d, era %d" % [quanto, s._scorri.scroll_vertical, punto])
	controlla(s.indietro(), "dall'album il gesto indietro torna all'elenco")
	await _aspetta()
	controlla(s.album_aperto == "" and s._scorri.scroll_vertical == nell_elenco,
		"l'elenco e dove lo si era lasciato (%s): %d, era %d" % [quanto, s._scorri.scroll_vertical, nell_elenco])
	controlla(not s.indietro(), "sull'elenco il gesto indietro non e dell'album")
	var rimaste := s._figure.conto()
	controlla(rimaste[0] + rimaste[1] <= ElencoDegliAlbum.DISEGNI.size(),
		"lasciato l'album le figure si buttano, e restano quelle delle bande (%s): %s" % [quanto, rimaste])
	# Gli altri album: tutti larghi come lo schermo, con le caselle da toccare.
	for coppia in TestiDelleSchede.DAL_PIU_PICCOLO:
		s.album_aperto = coppia[0]
		s.aggiorna()
		await _aspetta()
		_controlla_il_posto(s, coppia[0], quanto)
	s.free()


func _le_schede_sullo_schermo(quanto: float) -> void:
	var p := _partita_per("piena")
	var s := SchermataAlbum.new(p)
	prove.root.add_child(s)
	for coppia in [["Isotopi", "Carbonio-12"], ["Destini stellari", "Pulsar"], ["Sistema Solare", "Terra"],
			["Destini stellari", "Nana nera"]]:
		s.apri_la_voce(coppia[0], coppia[1])
		await _aspetta()
		_controlla_il_posto(s, coppia[1], quanto)
		if coppia[1] == "Pulsar":
			# R-GEN-493: i numeri stanno due per riga; a 130 per cento uno puo prendere la riga intera.
			var celle := s._scheda.find_children("*", "HFlowContainer", true, false)[0].get_children()
			controlla(celle.size() >= 2 and (quanto > 1.0 or celle[0].position.y == celle[1].position.y),
				"i numeri della Pulsar stanno due per riga (%s): %s e %s" % [quanto, celle[0].position, celle[1].position])
	s.free()
	var t := SchermataTavola.new(p)
	prove.root.add_child(t)
	for elemento in ["carbonio", "oro"]:
		t.apri_la_scheda(elemento)
		await _aspetta()
		_controlla_il_posto(t, elemento, quanto)
		# Un numero rimasto da solo sulla sua riga sta al centro, come tutto il resto della scheda.
		var fila: HFlowContainer = t._scorri_scheda.find_children("*", "HFlowContainer", true, false)[0]
		var ultima: Control = fila.get_child(fila.get_child_count() - 1)
		var sola := fila.get_children().all(func(c): return c == ultima or c.position.y < ultima.position.y)
		controlla(sola and absf(ultima.position.x + ultima.size.x / 2.0 - fila.size.x / 2.0) <= 1.0,
			"l'ultimo numero di %s, da solo, sta al centro (%s): %s in %d" % [elemento, quanto, ultima.position, fila.size.x])
	t.free()


## Di cio che si vede: niente e piu largo dello schermo, niente e alto a sproposito (un testo creato a larghezza zero
## chiede un'altezza enorme), ogni bottone ha almeno 80 punti (R-GEN-351) e niente dentro una lista trattiene il dito.
func _controlla_il_posto(s: Schermata, dove: String, quanto: float) -> void:
	var larghi := []
	var piccoli := []
	var fermi := []
	for nodo: Control in s.find_children("*", "Control", true, false):
		if not nodo.is_visible_in_tree() or nodo is ScrollBar:
			continue
		if nodo.mouse_filter == Control.MOUSE_FILTER_STOP and _in_una_lista(nodo):
			fermi.append(nodo.get_class())
		if nodo is TestoConTasselli and nodo.size.y > 600.0:
			larghi.append("alto %d: %s" % [nodo.size.y, nodo.text.left(30)])
		if nodo is Container and nodo.get_global_rect().end.x > s.get_global_rect().end.x + 1.0:
			larghi.append("%s fino a %d" % [nodo.get_class(), nodo.get_global_rect().end.x])
		if nodo is Button and (nodo.size.x < Stile.MISURA_DEL_TOCCO or nodo.size.y < Stile.MISURA_DEL_TOCCO):
			piccoli.append(nodo.size)
	controlla(larghi.is_empty(), "%s sta nello schermo (%s): %s" % [dove, quanto, larghi.slice(0, 4)])
	controlla(piccoli.is_empty(), "%s ha bersagli di almeno 80 punti (%s): %s" % [dove, quanto, piccoli.slice(0, 4)])
	controlla(fermi.is_empty(), "%s scorre partendo da ogni punto (%s): %s" % [dove, quanto, fermi.slice(0, 4)])


func _in_una_lista(nodo: Node) -> bool:
	var sopra := nodo.get_parent()
	while sopra != null and not sopra is ScrollContainer:
		sopra = sopra.get_parent()
	return sopra != null


func _controlla_le_voci(stato: String) -> void:
	var p := _partita_per(stato)
	var s := SchermataAlbum.new(p)
	prove.root.add_child(s)
	var mancanti := []
	var quante := 0
	for v in DatiDegliAlbum.VOCI:
		var nome: String = v["nome"]
		s.apri_la_voce(v["album"], nome)
		var testi := _testi_a_schermo(s)
		for frammento in _attesi_di_una_voce(s, p, v):
			if not _c_e(testi, frammento):
				mancanti.append("%s: %s" % [nome, frammento])
		if p.album.visibile(nome) and not FormeDelleVoci.della_voce(nome).is_empty() and not _ha_l_immagine(s):
			mancanti.append("%s: l'immagine" % nome)
		if _blocchi_vuoti(s._scheda) > 0:
			mancanti.append("%s: un blocco vuoto" % nome)
		quante += 1
		if quante % 20 == 0:
			await prove.process_frame
	controlla(quante == DatiDegliAlbum.VOCI.size() and mancanti.is_empty(),
		"la scheda di ogni voce dice tutto (%s): %d voci, mancano %d %s" % [stato, quante, mancanti.size(),
		mancanti.slice(0, 8)])
	s.queue_free()
	await prove.process_frame


func _controlla_gli_elementi(stato: String) -> void:
	var p := _partita_per(stato)
	var s := SchermataTavola.new(p)
	prove.root.add_child(s)
	var mancanti := []
	var quante := 0
	for c in Tavola.D.FILA:
		var elemento: String = c["elemento"]
		if not Tavola.in_alto(p, elemento)["ha_la_scheda"]:
			continue
		s.apri_la_scheda(elemento)
		var testi := _testi_a_schermo(s)
		for frammento in _attesi_di_un_elemento(p, elemento):
			if not _c_e(testi, frammento):
				mancanti.append("%s: %s" % [elemento, frammento])
		if Tavola.scheda(p, elemento)["aperta"] and not FormeDelleVoci.dell_elemento(elemento).is_empty() \
				and not _ha_l_immagine(s):
			mancanti.append("%s: l'immagine" % elemento)
		if _blocchi_vuoti(s._scorri_scheda) > 0:
			mancanti.append("%s: un blocco vuoto" % elemento)
		quante += 1
		if quante % 20 == 0:
			await prove.process_frame
	controlla(quante > 80 and mancanti.is_empty(), "la scheda di ogni elemento dice tutto (%s): %d elementi, mancano %d %s"
		% [stato, quante, mancanti.size(), mancanti.slice(0, 8)])
	s.queue_free()
	await prove.process_frame


## Una partita con tutti i capitoli aperti, in uno degli STATI.
func _partita_per(stato: String) -> Partita:
	var p := Partita.new()
	for n in range(3, 8):
		p.apri_il_capitolo(n)
	p.sole_fatto = true
	p.album.prima_run = false
	p.finale.aperto = true
	p.finale.decade = Finale.GRANDE_FREDDO
	match stato:
		"piena":
			OpzioniDiProva._riempi_la_tavola(p, "piena")
			# Una parte della strada della run in corso, per la riga "Questa run".
			for elemento in ["carbonio", "ferro", "oro"]:
				p.prodotto[elemento] = NumeroGrande.da(Tavola.soglia(elemento))
			for v in DatiDegliAlbum.VOCI:
				if v["via"] != "non_esiste":
					p.album.copie[v["nome"]] = 3
		"una copia":
			p.album.elementi_visti.append_array(["carbonio", "ferro", "oro", "berillio"])
			p.album.copie["Elementi:berillio"] = 1
			p.aggiorna_righe()
			for v in DatiDegliAlbum.VOCI:
				if v["via"] != "non_esiste":
					p.album.copie[v["nome"]] = 1
		"istruzioni":
			p.numero_run = 200
			for v in DatiDegliAlbum.VOCI:
				p.album.falliti[v["nome"]] = 100
				if v.has("evento"):
					p.album.falliti[v["evento"]] = 100
		"in coda":
			for v in DatiDegliAlbum.VOCI:
				p.album.copie[v["nome"]] = 1
				p.album.coda.append(v["nome"])
	return p


func _attesi_di_una_voce(s: SchermataAlbum, p: Partita, v: Dictionary) -> Array:
	var nome: String = v["nome"]
	var album: String = v["album"]
	var testi := Album.testi_di(nome)
	if not p.album.visibile(nome):
		return _attesi_di_una_sagoma(p, v)
	var c := p.album.copie_di(nome)
	var strati := p.album.strati_di(nome)
	var attesi: Array = [Nomi.voce(nome), album, "Strato %d di 3 aperto" % strati, {"copie": c},
		TestiDelleSchede.come_e_arrivata(v), "Si apre dai mondi della conoscenza: nome umano, classificazione, storia, esemplari."]
	if Nomi.solo_un_tassello(Nomi.voce(nome)):
		attesi.append("Isotopo")
	if strati == 1:
		attesi.append("Verso lo strato 2: %d su %d copie." % [c, DatiDegliAlbum.COPIE_PER_LO_STRATO_2])
	for chiave in ["riga", "contorno"]:
		attesi.append(Nomi.nel_testo(testi.get(chiave, "")))
	if strati >= 2:
		attesi.append(Nomi.nel_testo(testi.get("testo", "")))
		for d in Album.dati_dello_strato_2(v):
			attesi.append(_dato(d[0], d[1], Album.numero_del_dato(nome, d[0])))
	elif v["via"] == "prologo":
		var elemento: String = v["elemento_della_tavola"]
		attesi.append("Si apre alla terza copia: %d su %d. La copia %d arriva quando %s arriva al livello %d nella Tavola: ora è al livello %d."
			% [c, DatiDegliAlbum.COPIE_PER_LO_STRATO_2, c + 1, Nomi.elemento(elemento),
			Album.livello_per_la_copia_del_prologo(c + 1), Tavola.livello_di(p, elemento)])
	else:
		attesi.append("Si apre alla terza copia: %d su %d." % [c, DatiDegliAlbum.COPIE_PER_LO_STRATO_2])
	var bonus := TestiDelleSchede.bonus_in_breve(p, album)
	if bonus != "":
		attesi.append_array(["Bonus dell'album %s" % album, "Questa voce: %s." % TestiDelleSchede.quanti_strati(strati),
			"Album: %s, %s." % [TestiDelleSchede.quanti_strati(p.album.strati_dell_album(album)), bonus]])
	if v.get("elemento_della_tavola", "") != "":
		attesi.append("%s nella Tavola" % Nomi.numero(v["elemento_della_tavola"]))
	attesi.append(Nomi.nel_testo(TestiDelFinale.nel_futuro(nome, p.finale)))
	return attesi


func _attesi_di_una_sagoma(p: Partita, v: Dictionary) -> Array:
	var nome: String = v["nome"]
	var indizio := Album.indizio_di(v)
	var attesi: Array = [Nomi.nel_testo(indizio) if indizio != "" else "Sagoma", v["album"], "Tre strati da scoprire"]
	if v["via"] == "non_esiste" and p.album.copie_di(nome) == 0:
		attesi.append("Non esiste ancora: nessuna nana bianca ha avuto il tempo di spegnersi.")
		return attesi
	if p.album.copie_di(nome) > 0:
		attesi.append_array(["In arrivo", "È già tua: la sua casella si mostra nelle prossime run, %d caselle nuove per run."
			% DatiDegliAlbum.CASELLE_PER_RUN])
		return attesi
	var reset_fatti := p.numero_run - 1
	var tentativi := p.album.tentativi_a_vuoto(nome, reset_fatti)
	if not p.album.istruzione_visibile(nome, reset_fatti):
		attesi.append("Dopo %d tentativi a vuoto arriva l'istruzione." % DatiDegliAlbum.TENTATIVI_PER_L_ISTRUZIONE)
		return attesi
	attesi.append_array(["Istruzione", p.album.istruzione(nome)])
	if v["via"] == "evento" and not v.has("partenza"):
		attesi.append("Occasioni mancate: %d." % tentativi)
		if Eventi.DATI[v["evento"]].has("allungo"):
			attesi.append("Adesso resta a schermo %s secondi." % NumeroGrande.da(Eventi.durata_a_schermo(v["evento"],
				tentativi, p.album.passi_della_garanzia(nome))).testo())
	if v.has("partenza"):
		attesi.append("Tentativi a vuoto: %d. Al prossimo la probabilità è il %d%%." % [tentativi,
			roundi(p.album.probabilita(nome) * 100.0)])
	return attesi


func _attesi_di_un_elemento(p: Partita, elemento: String) -> Array:
	var d := Tavola.scheda(p, elemento)
	var testi: Dictionary = d["testi"]
	if not d["aperta"]:
		# Il titolo e l'indizio, e dove non c'e resta "Sagoma" (R-GEN-498).
		var indizio: String = testi.get("indizio", "")
		return ["Tavola", Nomi.nel_testo(indizio) if indizio != "" else "Sagoma", "Tre strati da scoprire"]
	var attesi: Array = ["Tavola", Nomi.numero(elemento), Nomi.soprannome(elemento),
		"Strato %d di 3 aperto" % (1 + int(d["strato_2"])), d["come"], Nomi.nel_testo(testi.get("riga", "")),
		Nomi.nel_testo(testi.get("contorno", "")),
		"Si apre da un altro mondo: il nome umano, la classificazione, la storia.", "Nel Cosmo"]
	var in_copie := d.has("copie")
	if d["soglia"] > 0.0 or in_copie:
		attesi.append({"copie": d["copie"]} if in_copie else {"livello": d["livello"]})
		var obiettivo: String = d["obiettivo"]
		if not in_copie:
			obiettivo += " Totale prodotto: %s." % d["totale"].testo()
		attesi.append(obiettivo)
		var nella_run: NumeroGrande = d["nella_run"]
		if not nella_run.e_zero():
			attesi.append("Questa run: +%s, entra nel totale al reset." % nella_run.testo())
	if d["strato_2"]:
		attesi.append(Nomi.nel_testo(testi.get("testo", "")))
		for dato in d["dati_2"]:
			attesi.append(_dato(dato[0], dato[1], Tavola.numero_del_dato(dato[0], dato[1])))
	elif in_copie:
		attesi.append("Si apre alla terza copia: %d su %d." % [d["copie"], DatiDegliAlbum.COPIE_PER_LO_STRATO_2])
	elif d["soglia"] > 0.0:
		attesi.append("Si apre al livello 1, a un totale di %s." % Tavola.totale_del_livello(d["soglia"], 1).testo())
	else:
		attesi.append("Nel Cosmo nessuna run produce questo elemento.")
	if d["righe"].is_empty():
		attesi.append("Non aiuta nessuno: conta altrove.")
	for r in d["righe"]:
		attesi.append_array([Nomi.nel_testo(r["aiuta"]), r["accanto"], r["quando"]])
	# Le voci collegate che si hanno dicono il nome; quelle che mancano sono sagome senza nome (R-GEN-501).
	for v in p.album.voci_dell_album("Isotopi"):
		if v.get("elemento_della_tavola", "") == elemento and p.album.visibile(v["nome"]):
			attesi.append(Nomi.voce(v["nome"]))
	return attesi


## Cio che a schermo deve esserci di un dato dello strato 2: il campo e il valore di una frase; di un numero (R-GEN-493)
## il numero in grande, il resto della frase e il nome del campo.
func _dato(campo: String, valore: String, numero: String) -> Dictionary:
	var diviso := Album.spezza_il_numero(valore, numero)
	if diviso.is_empty():
		return {"campo": campo, "valore": Nomi.nel_testo(valore)}
	return {"campo": campo, "valore": Nomi.nel_testo(diviso[0]), "resto": Nomi.nel_testo(diviso[1])}


## Vero se a schermo c'e il frammento: un testo da cercare dentro i testi (vuoto: niente da cercare), un numero di copie
## o un livello, o un dato dello strato 2 con il suo campo.
func _c_e(testi: Array, frammento) -> bool:
	if frammento is Dictionary:
		if frammento.has("valore"):
			return _c_e(testi, frammento["campo"]) and _c_e(testi, frammento["valore"]) \
				and _c_e(testi, frammento.get("resto", ""))
		if frammento.has("copie"):
			var n: int = frammento["copie"]
			return str(n) in testi or _c_e(testi, "1 copia" if n == 1 else "%d copie" % n)
		return str(frammento["livello"]) in testi or _c_e(testi, "Livello %d" % frammento["livello"])
	var cercato := str(frammento)
	if cercato == "":
		return true
	for t in testi:
		if cercato in t:
			return true
	return false


## I testi che si vedono: etichette, testi con tasselli e bottoni, nell'ordine in cui stanno.
func _testi_a_schermo(nodo: Node, testi: Array = []) -> Array:
	if nodo is CanvasItem and not nodo.visible:
		return testi
	if (nodo is Label or nodo is TestoConTasselli or nodo is Button) and nodo.text != "":
		testi.append(nodo.text)
	for figlio in nodo.get_children():
		_testi_a_schermo(figlio, testi)
	return testi


func _ha_l_immagine(nodo: Node) -> bool:
	if nodo is CanvasItem and not nodo.visible:
		return false
	if nodo is ImmagineDellaVoce:
		return true
	return nodo.get_children().any(_ha_l_immagine)
