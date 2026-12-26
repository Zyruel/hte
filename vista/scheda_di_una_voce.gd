class_name SchedaDellaVoce
extends ScrollContainer
## La scheda di una voce, una sola per tutti gli album e per gli elementi della Tavola (R-GEN-491, R-COS-2064): ci si
## scende nei suoi strati. In cima, sul buio, la freccia con il nome di dove si torna, l'immagine grande che gira al
## tocco, il nome, il livello o le copie e la barra; subito sotto che cosa da; poi una fascia di roccia per strato
## (R-GEN-153, R-GEN-492, R-GEN-493), dove uno strato chiuso e roccia scura che dice come si apre; in fondo le voci
## collegate. Una voce che manca ha la stessa scheda, con la sagoma, l'indizio, l'istruzione e i tre strati al buio
## (R-GEN-158, R-GEN-159). I conti e i testi li da la logica: qui si disegna.

const D := preload("res://logica/dati_degli_album.gd")
const ORDINALI := ["primo", "secondo", "terzo"]
const NOMI_DEGLI_STRATI := ["l'incontro", "la familiarità", "il collegamento"]

## La freccia in alto, i rimandi all'elemento nella Tavola e a un isotopo nell'album.
signal indietro_premuto
signal apri_elemento(elemento: String)
signal apri_voce(album: String, voce: String)

var partita: Partita
var _colonna := VBoxContainer.new()
## Cio che la scheda mostrava l'ultima volta: si ricostruisce solo se cambia.
var _firma := ""
## L'immagine grande, e di chi e: si tiene quando la scheda si ridisegna, cosa che durante la run succede piu volte al
## secondo.
var _immagine: Button
var _immagine_di := ""
## Le parti che cambiano durante la run senza ricostruire la scheda: la barra e la riga della run.
var _barra: Control
var _nella_run := TestoConTasselli.nuovo("", "PiccoloSullaRoccia")
## Le figure piccole delle voci collegate (R-GEN-501), disegnate una volta.
var _figure := FigureDelleVoci.new()


func _init(la_partita: Partita) -> void:
	partita = la_partita
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_colonna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Alta quanto lo schermo quando cio che mostra e poco: la roccia di una voce che manca arriva in fondo (R-GEN-498).
	_colonna.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_colonna.add_theme_constant_override("separation", 0)
	add_child(_colonna)
	add_child(_figure)
	_nella_run.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	visibility_changed.connect(_lascia_le_figure)


## Le figure si buttano quando la scheda non si vede; alla riapertura si rifanno con lei.
func _lascia_le_figure() -> void:
	if not is_visible_in_tree():
		_figure.butta()
		dimentica()


func _enter_tree() -> void:
	# Con una scala nuova (R-GEN-495) la larghezza in punti cambia: la scheda si ricostruisce.
	if not get_viewport().size_changed.is_connected(dimentica):
		get_viewport().size_changed.connect(dimentica)


## La prossima volta la scheda si ricostruisce, anche se non e cambiato niente.
func dimentica() -> void:
	_firma = ""


## Quanto e larga una riga di una fascia, in punti: lo schermo meno i margini e la barra dello scorrimento, che quando
## c'e prende il suo posto.
func _larghezza() -> float:
	return get_viewport().get_visible_rect().size.x - 2.0 * Stile.MARGINE_DELLA_RUN \
		- get_v_scroll_bar().get_combined_minimum_size().x


## Svuota la scheda, tenendo l'immagine e la riga della run.
func _svuota() -> void:
	if is_instance_valid(_immagine) and _immagine.get_parent() != null:
		_immagine.get_parent().remove_child(_immagine)
	if _nella_run.get_parent() != null:
		_nella_run.get_parent().remove_child(_nella_run)
	Stile.svuota(_colonna)
	_barra = null


func _notification(cosa: int) -> void:
	if cosa == NOTIFICATION_PREDELETE:
		# Cio che si tiene fuori dall'albero non lo libera nessun altro.
		if is_instance_valid(_nella_run) and _nella_run.get_parent() == null:
			_nella_run.free()
		if is_instance_valid(_immagine) and _immagine.get_parent() == null:
			_immagine.free()


# ---------- una voce di un album ----------

func mostra_voce(album: String, voce: String) -> void:
	var v := partita.album.dati_della_voce(voce)
	# Di una voce del prologo la scheda dice anche a che livello e il suo elemento, che sale durante la run.
	var livello := Tavola.livello_di(partita, v["elemento_della_tavola"]) if v["via"] == "prologo" else 0
	var firma := "voce|%s|%s|%s|%s|%s|%d|%d|%d" % [album, voce, partita.album.copie, partita.album.falliti,
		partita.album.coda, partita.numero_run, partita.finale.decade, livello]
	if firma == _firma:
		return
	_firma = firma
	_svuota()
	var sopra := _sopra("%s › %s" % [album, TestiDelleSchede.nome_del_capitolo(v["capitolo"])])
	if not partita.album.visibile(voce):
		_sagoma_della_voce(sopra, v)
		return
	var colore: Color = Stile.C_DELL_ALBUM[album]
	var c := partita.album.copie_di(voce)
	var strati := partita.album.strati_di(voce)
	var forma := FormeDelleVoci.della_voce(voce)
	if not forma.is_empty():
		sopra.add_child(_immagine_per(voce, forma, false))
	var nome := Nomi.voce(voce)
	var isotopo := Nomi.solo_un_tassello(nome)
	sopra.add_child(_al_centro(nome, "NumeroScelto" if isotopo else "NomeNellaScheda", isotopo))
	if isotopo:
		var t := _al_centro("Isotopo", "SullaRoccia")
		t.add_theme_color_override("font_color", Stile.C_ACCENTO)
		sopra.add_child(t)
	sopra.add_child(_al_centro("%s · Strato %d di 3 aperto" % ["1 copia" if c == 1 else "%d copie" % c, strati],
		"PiccoloSullaRoccia"))
	# La barra verso la copia che apre lo strato 2. Le copie disponibili non si mostrano finche il gioco non ha il
	# crafting (R-GEN-491).
	if strati == 1:
		_metti_la_barra(sopra, float(c) / D.COPIE_PER_LO_STRATO_2, -1.0)
		sopra.add_child(_al_centro("Verso lo strato 2: %d su %d copie." % [c, D.COPIE_PER_LO_STRATO_2],
			"PiccoloSullaRoccia"))
	# Che cosa da: la sua parte del bonus dell'album, con il valore.
	var bonus := TestiDelleSchede.bonus_in_breve(partita, album)
	if bonus != "":
		var da := _blocco(_colonna)
		da.add_child(_al_centro("Bonus dell'album %s" % album, "CheCosaDa"))
		da.add_child(_al_centro("Questa voce: %s. %s Album: %s, %s." % [TestiDelleSchede.quanti_strati(strati),
			TestiDelleSchede.SPIEGA_IL_BONUS.get(album, ""),
			TestiDelleSchede.quanti_strati(partita.album.strati_dell_album(album)), bonus], "PiccoloSullaRoccia"))
	# I tre strati. I testi della voce: la riga dello strato 1, la riga di contorno con l'allusione e il testo dello
	# strato 2. Una voce che non li ha ancora non mostra le loro righe (R-GEN-356).
	var testi := Album.testi_di(voce)
	_strato_1(colore, testi, TestiDelleSchede.come_e_arrivata(v))
	if strati >= 2:
		var dati := []
		for d in Album.dati_dello_strato_2(v):
			dati.append([d[0], d[1], Album.numero_del_dato(voce, d[0])])
		_strato_2(colore, testi, dati)
	elif v["via"] == "prologo":
		# Le voci del prologo arrivano una volta sola: la copia n arriva con il livello n - 1 del loro elemento nella
		# Tavola (R-COS-905). Il livello lo dice la Tavola, la vista non lo ricalcola.
		var del_prologo: String = v["elemento_della_tavola"]
		_strato_chiuso(2, "Si apre alla terza copia: %d su %d. La copia %d arriva quando %s arriva al livello %d nella Tavola: ora è al livello %d."
			% [c, D.COPIE_PER_LO_STRATO_2, c + 1, Nomi.elemento(del_prologo), Album.livello_per_la_copia_del_prologo(c + 1),
			Tavola.livello_di(partita, del_prologo)])
	else:
		_strato_chiuso(2, "Si apre alla terza copia: %d su %d." % [c, D.COPIE_PER_LO_STRATO_2])
	_strato_chiuso(3, "Si apre dai mondi della conoscenza: nome umano, classificazione, storia, esemplari.")
	# In fondo: per un isotopo, il suo elemento nella Tavola (R-GEN-060), e la riga "Nel futuro:" della tappa
	# dell'orologio che tocca questa voce, quando l'orologio ci e arrivato (R-COS-1265).
	var elemento: String = v.get("elemento_della_tavola", "")
	var futuro := TestiDelFinale.nel_futuro(voce, partita.finale)
	if elemento == "" and futuro == "":
		_fino_in_fondo()
		return
	var fondo := _fascia(Stile.C_FOGLIO_DELLE_IMPOSTAZIONI, Stile.SEME_DELLA_FASCIA_DELLE_COLLEGATE)
	if elemento != "":
		fondo.dentro.add_child(_al_centro("Collegate", "SopraNellaFascia"))
		var vai := _collegata(elemento, FormeDelleVoci.dell_elemento(elemento), "%s nella Tavola" % Nomi.numero(elemento),
			partita.album.elemento_visibile(elemento), func(): apri_elemento.emit(elemento), true)
		vai.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		fondo.dentro.add_child(vai)
	if futuro != "":
		fondo.dentro.add_child(_al_centro(Nomi.nel_testo(futuro), "PiccoloSullaRoccia"))
	_fino_in_fondo()


## Una voce che manca: la sagoma, l'indizio, poi l'istruzione esplicita (R-GEN-159), e i tre strati al buio.
func _sagoma_della_voce(sopra: VBoxContainer, v: Dictionary) -> void:
	var nome: String = v["nome"]
	var forma := FormeDelleVoci.della_voce(nome)
	if not forma.is_empty():
		sopra.add_child(_immagine_per(nome, forma, true))
	# L'indizio scientifico e il titolo (R-GEN-498): quello scritto apposta per la sagoma, o per le voci che non lo
	# hanno ancora il campo "Perche e interessante" della voce nei documenti. Dove manca resta "Sagoma" (R-GEN-356).
	_titolo_di_chi_manca(sopra, Album.indizio_di(v))
	var blocco := _blocco(_colonna)
	_come_si_ottiene(blocco, v)
	var quando := "Il primo si apre quando la trovi."
	if partita.album.copie_di(nome) > 0:
		quando = "Il primo si apre quando la casella si mostra."
	elif v["via"] == "non_esiste":
		quando = "Si apriranno quando esisterà."
	_tre_strati_al_buio(quando)


## Il titolo di una voce o di un elemento che manca: il suo indizio, o "Sagoma".
func _titolo_di_chi_manca(sopra: VBoxContainer, indizio: String) -> void:
	sopra.add_child(_al_centro(Nomi.nel_testo(indizio) if indizio != "" else "Sagoma", "NomeNellaScheda"))


## Sotto l'indizio di una voce che manca: che cosa fare per averla, o che non esiste, o che sta arrivando.
func _come_si_ottiene(blocco: VBoxContainer, v: Dictionary) -> void:
	var nome: String = v["nome"]
	# Una voce che non esiste ancora nell'universo (la nana nera, R-COS-039) non ha istruzione.
	if v["via"] == "non_esiste" and partita.album.copie_di(nome) == 0:
		blocco.add_child(_al_centro("Non esiste ancora: nessuna nana bianca ha avuto il tempo di spegnersi.",
			"SullaRoccia"))
		return
	if partita.album.copie_di(nome) > 0:
		# Ottenuta, ma la sua casella aspetta il turno (R-COS-559): quante se ne mostrano per run lo dicono i dati.
		_voce_del_blocco(blocco, "In arrivo",
			"È già tua: la sua casella si mostra nelle prossime run, %d caselle nuove per run." % D.CASELLE_PER_RUN)
		return
	var reset_fatti := partita.numero_run - 1
	var tentativi := partita.album.tentativi_a_vuoto(nome, reset_fatti)
	if not partita.album.istruzione_visibile(nome, reset_fatti):
		blocco.add_child(_pietre_dei_tentativi(tentativi, D.TENTATIVI_PER_L_ISTRUZIONE))
		blocco.add_child(_al_centro("Dopo %d tentativi a vuoto arriva l'istruzione." % D.TENTATIVI_PER_L_ISTRUZIONE,
			"SullaRoccia"))
		return
	_voce_del_blocco(blocco, "Istruzione · aperto", partita.album.istruzione(nome))
	if v["via"] == "evento" and not v.has("partenza"):
		# Le voci degli eventi: le occasioni mancate, e per Berillio-8 quanto resta a schermo (R-COS-021).
		var testo := "Occasioni mancate: %d." % tentativi
		if Eventi.DATI[v["evento"]].has("allungo"):
			testo += " Adesso resta a schermo %s secondi." % NumeroGrande.da(Eventi.durata_a_schermo(
				v["evento"], tentativi, partita.album.passi_della_garanzia(nome))).testo()
		blocco.add_child(_al_centro(testo, "PiccoloSullaRoccia"))
	if v.has("partenza"):
		# Il contatore della garanzia, visibile da quando c'e l'istruzione (R-GEN-170).
		blocco.add_child(_al_centro("Tentativi a vuoto: %d. Al prossimo la probabilità è il %d%%." % [
			tentativi, roundi(partita.album.probabilita(nome) * 100.0)], "PiccoloSullaRoccia"))


# ---------- un elemento della Tavola ----------

func mostra_elemento(elemento: String) -> void:
	var s := Tavola.scheda(partita, elemento)
	var nella_run: NumeroGrande = s["nella_run"]
	# Quanto ne ha prodotto la run, che entra nel totale al reset (R-COS-761).
	_nella_run.text = "Questa run: +%s, entra nel totale al reset." % nella_run.testo() if not nella_run.e_zero() else ""
	_nella_run.visible = _nella_run.text != ""
	# Con la coda: un isotopo che ne esce accende il suo bottone in fondo, senza che cambi altro.
	var firma := "elemento|%s|%s|%d|%s|%s|%s|%s" % [elemento, s["aperta"], s["livello"], s["totale"].testo(), s["righe"],
		partita.album.copie, partita.album.coda]
	if firma == _firma:
		if _barra != null:
			_cambia_la_barra(s["quota"], s["con_la_run"])
		return
	_firma = firma
	_svuota()
	var sopra := _sopra("Tavola")
	var testi: Dictionary = s["testi"]
	var forma := FormeDelleVoci.dell_elemento(elemento)
	if not s["aperta"]:
		if not forma.is_empty():
			sopra.add_child(_immagine_per(elemento, forma, true))
		# L'indizio scientifico della sagoma (R-GEN-096, R-GEN-159), scritto apposta: dice da dove viene l'elemento senza
		# la via (R-GEN-384), ed e il titolo (R-GEN-498). Un elemento che non lo ha ancora dice "Sagoma".
		_titolo_di_chi_manca(sopra, testi.get("indizio", ""))
		_tre_strati_al_buio("Il primo si apre quando l'elemento arriva.")
		return
	# Il nucleo dell'elemento (R-COS-1301), poi il numero nel tassello, il soprannome, il livello o le copie.
	if not forma.is_empty():
		sopra.add_child(_immagine_per(elemento, forma, false))
	sopra.add_child(_al_centro(Nomi.numero(elemento), "NumeroScelto", true))
	sopra.add_child(_al_centro(Nomi.soprannome(elemento), "NomeNellaScheda"))
	var strati := 1 + int(s["strato_2"])
	var in_copie := s.has("copie")
	var con_scala: bool = s["soglia"] > 0.0 or in_copie
	var stato := "Strato %d di 3 aperto" % strati
	if in_copie:
		stato = "%s · %s" % ["1 copia" if s["copie"] == 1 else "%d copie" % s["copie"], stato]
	elif con_scala:
		stato = "Livello %d · %s" % [s["livello"], stato]
	sopra.add_child(_al_centro(stato, "PiccoloSullaRoccia"))
	# La barra fino alla prossima tappa, con la parte della run piu chiara (R-COS-846, R-COS-761, R-COS-805).
	if con_scala:
		_metti_la_barra(sopra, s["quota"], s["con_la_run"])
		var obiettivo: String = s["obiettivo"]
		if not in_copie:
			obiettivo += " Totale prodotto: %s." % s["totale"].testo()
		sopra.add_child(_al_centro(obiettivo, "PiccoloSullaRoccia"))
		sopra.add_child(_nella_run)
	# Che cosa da: la sua riga di effetto nel Cosmo (R-COS-846).
	var da := _blocco(_colonna)
	da.add_child(_al_centro("Nel Cosmo", "SopraNellaFascia"))
	if s["righe"].is_empty():
		da.add_child(_al_centro("Non aiuta nessuno: conta altrove.", "CheCosaDa"))
	for r in s["righe"]:
		# Il moltiplicatore di adesso sta accanto a cio che moltiplica (R-GEN-500).
		var aiuta := Nomi.nel_testo(r["aiuta"])
		if r["accanto"] != "":
			aiuta += " · " + r["accanto"]
		da.add_child(_al_centro(aiuta, "CheCosaDa"))
		if r["quando"] != "":
			da.add_child(_al_centro(r["quando"], "PiccoloSullaRoccia"))
	var colore: Color = Stile.C_DELL_ALBUM["Elementi"]
	_strato_1(colore, testi, s["come"])
	if s["strato_2"]:
		var dati := []
		for d in s["dati_2"]:
			dati.append([d[0], d[1], Tavola.numero_del_dato(d[0], d[1])])
		_strato_2(colore, testi, dati)
	elif in_copie:
		_strato_chiuso(2, "Si apre alla terza copia: %d su %d." % [s["copie"], D.COPIE_PER_LO_STRATO_2])
	elif s["soglia"] > 0.0:
		_strato_chiuso(2, "Si apre al livello 1, a un totale di %s." % Tavola.totale_del_livello(s["soglia"], 1).testo())
	else:
		_strato_chiuso(2, "Nel Cosmo nessuna run produce questo elemento.")
	_strato_chiuso(3, "Si apre da un altro mondo: il nome umano, la classificazione, la storia.")
	_collega_gli_isotopi(elemento)
	_fino_in_fondo()


## In fondo alla scheda di un elemento i suoi isotopi nell'album Isotopi (R-GEN-060), se ne ha.
func _collega_gli_isotopi(elemento: String) -> void:
	var isotopi := []
	for v in partita.album.voci_dell_album("Isotopi"):
		if v.get("elemento_della_tavola", "") == elemento:
			isotopi.append(v["nome"])
	if isotopi.is_empty():
		return
	var fondo := _fascia(Stile.C_FOGLIO_DELLE_IMPOSTAZIONI, Stile.SEME_DELLA_FASCIA_DELLE_COLLEGATE)
	fondo.dentro.add_child(_al_centro("Collegate", "SopraNellaFascia"))
	var fila := HFlowContainer.new()
	fila.alignment = FlowContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("h_separation", Stile.SPAZIO_TRA_LE_CASELLE)
	fila.add_theme_constant_override("v_separation", Stile.SPAZIO_TRA_LE_CASELLE)
	for nome_voce in isotopi:
		var da_aprire: String = nome_voce
		fila.add_child(_collegata(nome_voce, FormeDelleVoci.della_voce(nome_voce), Nomi.voce(nome_voce),
			partita.album.visibile(nome_voce), func(): apri_voce.emit("Isotopi", da_aprire), false))
	fondo.dentro.add_child(fila)


# ---------- i pezzi ----------

## La roccia arriva in fondo allo schermo: l'ultima fascia della scheda prende lo spazio che resta.
func _fino_in_fondo() -> void:
	(_colonna.get_child(_colonna.get_child_count() - 1) as Control).size_flags_vertical = Control.SIZE_EXPAND_FILL

## La cima della scheda, sul buio: la freccia con il nome di dove si torna, e la colonna per cio che sta sotto.
func _sopra(dove: String) -> VBoxContainer:
	var colonna := _blocco(_colonna)
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_SCHEDA)
	var freccia := Stile.bottone_indietro()
	freccia.pressed.connect(func(): indietro_premuto.emit())
	riga.add_child(freccia)
	var d := Stile.testo(dove, "PiccoloSullaRoccia")
	d.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga.add_child(d)
	colonna.add_child(riga)
	return colonna


## Un blocco sul fondo buio, con i margini della Run.
func _blocco(dove: VBoxContainer) -> VBoxContainer:
	var margini := MarginContainer.new()
	margini.add_theme_constant_override("margin_left", int(Stile.MARGINE_DELLA_RUN))
	margini.add_theme_constant_override("margin_right", int(Stile.MARGINE_DELLA_RUN))
	margini.add_theme_constant_override("margin_top", Stile.SPAZIO_NELLA_SCHEDA)
	margini.add_theme_constant_override("margin_bottom", Stile.SPAZIO_NELLA_SCHEDA)
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_SCHEDA)
	margini.add_child(colonna)
	dove.add_child(margini)
	return colonna


func _al_centro(scritta: String, variante: String, intero := false) -> TestoConTasselli:
	var t := TestoConTasselli.nuovo(scritta, variante,
		TestoConTasselli.Modo.INTERO if intero else TestoConTasselli.Modo.A_CAPO)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if intero:
		t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return t


## Un titolo piccolo e sotto il suo testo, al centro: l'indizio, l'istruzione.
func _voce_del_blocco(blocco: VBoxContainer, titolo: String, testo: String) -> void:
	blocco.add_child(_al_centro(titolo, "SopraNellaFascia"))
	blocco.add_child(_al_centro(testo, "SullaRoccia"))


## Una voce collegata, senza riquadro (R-GEN-501): l'immagine piccola con il nome sotto; se manca, la sagoma sola, e
## non si tocca. Il rimando all'elemento nella Tavola ha il nome anche quando manca, e si tocca: la sua scheda dice
## l'indizio. Sopra, un bottone senza aspetto che la apre.
func _collegata(chiave: String, forma: Dictionary, scritta: String, avuta: bool, apri: Callable,
		sempre_con_il_nome: bool) -> MarginContainer:
	var casella := MarginContainer.new()
	casella.custom_minimum_size = Vector2(Stile.LARGHEZZA_DI_UNA_COLLEGATA, Stile.MISURA_DEL_TOCCO)
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", Stile.SPAZIO_DENTRO_UN_DATO)
	colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if forma.is_empty():
		if not avuta:
			colonna.add_child(VistaDellAlbum.pietra_scura(Stile.FIGURA_OTTENUTA))
	else:
		# La figura grande quanto quella di un album, anche se manca: le collegate stanno sulla stessa riga.
		var figura := _figure.figura(chiave, forma, Stile.FIGURA_OTTENUTA,
			Color(0, 0, 0, 0) if avuta else Stile.C_SAGOMA_SULLE_COLLEGATE)
		figura.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		colonna.add_child(figura)
	if avuta or sempre_con_il_nome:
		var nome := _al_centro(scritta, "SullaRoccia")
		nome.custom_minimum_size.x = Stile.LARGHEZZA_DI_UNA_COLLEGATA
		colonna.add_child(nome)
	casella.add_child(colonna)
	var tocco := VistaDellAlbum.bottone_trasparente()
	tocco.disabled = not (avuta or sempre_con_il_nome)
	tocco.pressed.connect(apri)
	casella.add_child(tocco)
	return casella


## I tentativi a vuoto come pietre che si riempiono, una per tentativo (R-GEN-498).
func _pietre_dei_tentativi(fatti: int, tutti: int) -> Control:
	var c := Control.new()
	c.name = "Tentativi"
	c.set_meta("fatti", fatti)
	c.set_meta("tutti", tutti)
	var r := Stile.RAGGIO_DELLA_PIETRA_DEI_TENTATIVI
	c.custom_minimum_size = Vector2(0, r * 2.0)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var passo := r * 2.0 + Stile.SPAZIO_TRA_LE_PIETRE_DEI_TENTATIVI
		var primo := c.size.x / 2.0 - passo * (tutti - 1) / 2.0
		for k in tutti:
			var q := Vector2(primo + passo * k, r)
			var punti := PackedVector2Array(PezziDelFondale.rombo(q.x, q.y, r))
			if k < fatti:
				c.draw_colored_polygon(punti, Stile.C_FILO_DELLA_STRADA)
			else:
				punti.append(punti[0])
				c.draw_polyline(punti, Stile.C_SOTTO_SULLA_ROCCIA, Stile.SPESSORE_DELLA_PIETRA_VUOTA, true))
	return c


## L'immagine grande, senza lastra sotto: toccata fa un giro (R-GEN-461). Quella di prima se e della stessa voce. Di una
## voce che manca e la sagoma, la stessa figura di un colore solo, e sta ferma.
func _immagine_per(chi: String, forma: Dictionary, sagoma: bool) -> Button:
	var chiave := "%s %s" % [chi, sagoma]
	if not is_instance_valid(_immagine) or _immagine_di != chiave:
		if is_instance_valid(_immagine):
			_immagine.queue_free()
		_immagine = ImmagineDellaVoce.nella_scheda(forma)
		if sagoma:
			_immagine.get_child(0).material = FigureDelleVoci.materiale_della_sagoma(Stile.C_SAGOMA_SUL_BUIO)
			_immagine.disabled = true
		_immagine_di = chiave
	return _immagine


func _metti_la_barra(dove: VBoxContainer, quota: float, con_la_run: float) -> void:
	_barra = Stile.barra_a_punte(quota, Stile.BARRA_NELLA_SCHEDA, Stile.C_FILO_DELLA_STRADA, Stile.C_PANNELLO, true, con_la_run)
	dove.add_child(_barra)


func _cambia_la_barra(quota: float, con_la_run: float) -> void:
	if _barra.get_meta("quota") == quota and _barra.get_meta("con_la_run") == con_la_run:
		return
	_barra.set_meta("quota", quota)
	_barra.set_meta("con_la_run", con_la_run)
	_barra.queue_redraw()


## Il nome di uno strato in testa alla sua fascia: "Primo strato, l'incontro", o "Il primo strato è ancora chiuso".
func _titolo_dello_strato(numero: int, aperto: bool) -> TestoConTasselli:
	var scritta := "%s strato, %s" % [ORDINALI[numero - 1].capitalize(), NOMI_DEGLI_STRATI[numero - 1]] if aperto \
		else "Il %s strato è ancora chiuso" % ORDINALI[numero - 1]
	return _al_centro(scritta, "SopraNellaFascia")


func _fascia(colore: Color, seme: int) -> FasciaDiRoccia:
	var f := FasciaDiRoccia.new(colore, seme)
	_colonna.add_child(f)
	return f


## Lo strato 1 (R-GEN-492): la riga di testo in grande, sotto come e stata ottenuta la voce, in fondo la riga di
## contorno, piccola, che si legge come un a parte.
func _strato_1(colore: Color, testi: Dictionary, come: String) -> void:
	var f := _fascia(colore, 5)
	f.dentro.add_child(_titolo_dello_strato(1, true))
	if testi.has("riga"):
		f.dentro.add_child(_al_centro(Nomi.nel_testo(testi["riga"]), "FraseDellaFascia"))
	f.dentro.add_child(_al_centro(come, "SullaRoccia"))
	if testi.get("contorno", "") != "":
		f.dentro.add_child(Stile.spazio(Stile.SPAZIO_PRIMA_DEL_TESTO))
		var contorno := _al_centro(Nomi.nel_testo(testi["contorno"]), "PiccoloSullaRoccia")
		contorno.add_theme_color_override("font_color", Stile.C_CONTORNO_SULLA_ROCCIA)
		f.dentro.add_child(contorno)


## Lo strato 2 (R-GEN-492, R-GEN-493): prima la sua frase, poi i numeri grandi, due per riga, e i dati che sono una
## frase. "dati" sono [campo, valore, numero] con i nomi umani. Un campo senza fatto non ha la sua riga (R-GEN-356).
func _strato_2(colore: Color, testi: Dictionary, dati: Array) -> void:
	var f := _fascia(colore.darkened(Stile.PASSO_DI_SCURO), 9)
	f.dentro.add_child(_titolo_dello_strato(2, true))
	if testi.has("testo"):
		f.dentro.add_child(_al_centro(Nomi.nel_testo(testi["testo"]), "FraseDelSecondo"))
		f.dentro.add_child(Stile.spazio(Stile.SPAZIO_PRIMA_DEL_TESTO))
	var numeri := HFlowContainer.new()
	# Un numero rimasto da solo sulla sua riga sta al centro, come il resto della scheda.
	numeri.alignment = FlowContainer.ALIGNMENT_CENTER
	numeri.add_theme_constant_override("h_separation", Stile.SPAZIO_TRA_I_DATI)
	numeri.add_theme_constant_override("v_separation", Stile.SPAZIO_SOTTO_I_DATI)
	var frasi := []
	var font := Stile.carattere_dei_numeri()
	var mezza := floorf((_larghezza() - Stile.SPAZIO_TRA_I_DATI) / 2.0)
	for d in dati:
		var diviso := Album.spezza_il_numero(d[1], d[2])
		if diviso.is_empty():
			frasi.append(d)
			continue
		var cella := VBoxContainer.new()
		cella.add_theme_constant_override("separation", 0)
		var grande := Nomi.nel_testo(diviso[0])
		cella.add_child(_al_centro(grande, "NumeroDelDato"))
		if diviso[1] != "":
			cella.add_child(_al_centro(Nomi.nel_testo(diviso[1]), "SullaRoccia"))
		# Il resto della frase non dice sempre di che cosa e il numero: in fondo va sempre il nome del campo.
		cella.add_child(_al_centro(d[0], "PiccoloSullaRoccia"))
		# Un numero che non sta in mezza riga prende la riga intera.
		var largo := font.get_string_size(grande, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_DEL_NUMERO_DEL_DATO).x
		cella.custom_minimum_size.x = _larghezza() if largo > mezza else mezza
		numeri.add_child(cella)
	if numeri.get_child_count() > 0:
		f.dentro.add_child(numeri)
	else:
		numeri.free()
	for d in frasi:
		var dato := VBoxContainer.new()
		dato.add_theme_constant_override("separation", Stile.SPAZIO_DENTRO_UN_DATO)
		dato.add_child(_al_centro(d[0], "PiccoloSullaRoccia"))
		dato.add_child(_al_centro(Nomi.nel_testo(d[1]), "SullaRoccia"))
		f.dentro.add_child(dato)


func _strato_chiuso(numero: int, come_si_apre: String) -> void:
	var f := _fascia(Stile.C_STRATO_CHIUSO[numero % 2], 14 + numero)
	f.dentro.add_child(_titolo_dello_strato(numero, false))
	f.dentro.add_child(_al_centro(come_si_apre, "PiccoloSullaRoccia"))


## I tre strati di una voce che manca: una fascia sola di roccia, fino in fondo allo schermo (R-GEN-498).
func _tre_strati_al_buio(quando: String) -> void:
	var f := _fascia(Stile.C_STRATO_CHIUSO[1], 21)
	f.size_flags_vertical = Control.SIZE_EXPAND_FILL
	f.dentro.add_child(_al_centro("Tre strati da scoprire", "SopraNellaFascia"))
	f.dentro.add_child(_al_centro(quando, "PiccoloSullaRoccia"))
