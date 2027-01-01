class_name SchedaDellaVoce
extends VBoxContainer
## La scheda di una voce, una sola per tutti gli album e per gli elementi della Tavola (R-GEN-567, R-COS-2064). In testa la
## freccia con il nome di dove si torna; sotto l'oggetto grande, con i suoi dati attaccati da una linea, che gira al tocco;
## poi il nome, le copie o il livello con la barra, e la pagina dello strato che si guarda (R-GEN-153, R-GEN-568,
## R-GEN-569); in fondo, sempre a portata, la striscia dei tre strati. Si apre sullo strato piu alto che c'e. Una voce che
## manca ha la sagoma, l'indizio e come trovarla (R-GEN-158, R-GEN-159). I conti e i testi li da la logica: qui si disegna.

const D := preload("res://logica/dati_degli_album.gd")

## La freccia in alto, i rimandi all'elemento nella Tavola e a un isotopo nell'album.
signal indietro_premuto
signal apri_elemento(elemento: String)
signal apri_voce(album: String, voce: String)

var partita: Partita
## Quanto e scorsa la pagina: la testa e la striscia stanno ferme.
var scroll_vertical: int:
	set(quanto):
		_scorri.scroll_vertical = quanto
	get:
		return _scorri.scroll_vertical
var _scorri := ScrollContainer.new()
var _colonna := VBoxContainer.new()
var _testa := FasciaDellaLista.new()
var _striscia := StrisciaDegliStrati.new()
var _sotto := FasciaDellaLista.new()
## Cio che la scheda mostrava l'ultima volta: si ricostruisce solo se cambia.
var _firma := ""
## Di chi e la scheda, e la pagina scelta con la striscia (0: la piu alta aperta).
var _di_chi := ""
var _pagina := 0
## L'immagine grande, e di chi e: si tiene quando la scheda si ridisegna, cosa che durante la run succede piu volte al
## secondo.
var _immagine: Button
var _immagine_di := ""
## Le parti che cambiano durante la run senza ricostruire la scheda: la barra e la riga della run.
var _barra: Control
var _nella_run := TestoConTasselli.nuovo("", "TestoPiccolo")
## Le linee e le scritte accanto all'oggetto, che spariscono mentre gira.
var _segni: Control
var _mossa_dei_richiami: Tween
## Le figure piccole delle voci collegate (R-GEN-501), disegnate una volta.
var _figure := FigureDelleVoci.new()


func _init(la_partita: Partita) -> void:
	partita = la_partita
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 0)
	add_child(_testa)
	_scorri.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scorri.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_colonna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_colonna.add_theme_constant_override("separation", 0)
	_scorri.add_child(_colonna)
	add_child(_scorri)
	_sotto.dentro.add_child(_striscia)
	add_child(_sotto)
	add_child(_figure)
	_striscia.scelto.connect(_guarda_lo_strato)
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


## La prossima volta la scheda si ricostruisce, anche se non e cambiato niente, e torna alla pagina piu alta.
func dimentica() -> void:
	_firma = ""
	_di_chi = ""


func _guarda_lo_strato(numero: int) -> void:
	var chi := _di_chi
	_pagina = numero
	_firma = ""
	if chi.begins_with("elemento|"):
		mostra_elemento(chi.get_slice("|", 1))
	else:
		mostra_voce(chi.get_slice("|", 1), chi.get_slice("|", 2))


## Vero se c'e qualcosa da ricostruire; svuota la scheda, tenendo l'immagine e la riga della run.
func _da_rifare(chi: String, firma: String) -> bool:
	if firma == _firma:
		return false
	_firma = firma
	if chi != _di_chi:
		_di_chi = chi
		_pagina = 0
	for tenuto: Control in [_immagine, _nella_run]:
		if is_instance_valid(tenuto) and tenuto.get_parent() != null:
			tenuto.get_parent().remove_child(tenuto)
	Stile.svuota(_colonna)
	Stile.svuota(_testa.dentro)
	_barra = null
	return true


func _notification(cosa: int) -> void:
	if cosa == NOTIFICATION_PREDELETE:
		# Cio che si tiene fuori dall'albero non lo libera nessun altro.
		for tenuto in [_nella_run, _immagine]:
			if is_instance_valid(tenuto) and tenuto.get_parent() == null:
				tenuto.free()


# ---------- una voce di un album ----------

func mostra_voce(album: String, voce: String) -> void:
	var v := partita.album.dati_della_voce(voce)
	# Di una voce del prologo la scheda dice anche a che livello e il suo elemento, che sale durante la run.
	var livello := Tavola.livello_di(partita, v["elemento_della_tavola"]) if v["via"] == "prologo" else 0
	if not _da_rifare("voce|%s|%s" % [album, voce], "voce|%s|%s|%s|%s|%s|%d|%d|%d" % [album, voce, partita.album.copie,
			partita.album.falliti, partita.album.coda, partita.numero_run, partita.finale.decade, livello]):
		return
	_fai_la_testa(album)
	if not partita.album.visibile(voce):
		_voce_che_manca(v)
		return
	var c := partita.album.copie_di(voce)
	var strati := partita.album.strati_di(voce)
	var pagina := _pagina if _pagina > 0 else strati
	var forma := FormeDelleVoci.della_voce(voce)
	var dati := []
	if strati >= 2:
		for d in Album.dati_dello_strato_2(v):
			dati.append([d[0], d[1], Album.numero_del_dato(voce, d[0])])
	if not forma.is_empty():
		_oggetto(voce, forma, dati)
	var colonna := _blocco()
	var copie := _riga("1 copia" if c == 1 else "%d copie" % c, "RunDettaglio", Stile.C_SPENTO)
	var elemento: String = v.get("elemento_della_tavola", "")
	if Nomi.solo_un_tassello(Nomi.voce(voce)):
		var accanto := HBoxContainer.new()
		accanto.add_theme_constant_override("separation", Stile.SPAZIO_ACCANTO_ALLA_PIETRA)
		accanto.add_child(_pietra_grande(Nomi.protoni(elemento), forma.get("protoni", 0) + forma.get("neutroni", 0)))
		copie.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		copie.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		accanto.add_child(copie)
		colonna.add_child(accanto)
	else:
		colonna.add_child(_riga(Nomi.voce(voce), "NomeNellaScheda"))
		colonna.add_child(copie)
	colonna.add_child(Stile.spazio(Stile.SPAZIO_PRIMA_DEL_TESTO))
	var testi := Album.testi_di(voce)
	var quanto_manca := ""
	if strati == 1:
		var altre := D.COPIE_PER_LO_STRATO_2 - c
		quanto_manca = "Altra copia" if altre == 1 else "Altre %d copie" % altre
	match pagina:
		1:
			_pagina_dell_incontro(colonna, testi, TestiDelleSchede.come_e_arrivata(v))
		2:
			if strati >= 2:
				_pagina_della_familiarita(colonna, testi, dati)
			elif v["via"] == "prologo":
				# Le voci del prologo arrivano una volta sola: la copia n arriva con il livello n - 1 del loro elemento nella
				# Tavola (R-COS-905). Il livello lo dice la Tavola, la vista non lo ricalcola.
				colonna.add_child(_frase("Si apre alla terza copia: %d su %d. La copia %d arriva quando %s arriva al livello %d nella Tavola: ora è al livello %d."
					% [c, D.COPIE_PER_LO_STRATO_2, c + 1, Nomi.elemento(elemento), Album.livello_per_la_copia_del_prologo(c + 1),
					Tavola.livello_di(partita, elemento)]))
			else:
				colonna.add_child(_frase("Si apre alla terza copia: %d su %d." % [c, D.COPIE_PER_LO_STRATO_2]))
		3:
			colonna.add_child(_frase("Si apre dai mondi della conoscenza: nome umano, classificazione, storia, esemplari."))
	# Che cosa da: il valore di adesso del bonus dell'album, e il bonus per sempre di questa voce.
	var bonus := TestiDelleSchede.bonus_in_breve(partita, album)
	if bonus != "":
		colonna.add_child(Stile.spazio(Stile.SPAZIO_PRIMA_DEL_TESTO))
		colonna.add_child(_riga("Bonus dell'album: %s" % bonus, "CheCosaDa"))
	_bonus_per_sempre(colonna, voce)
	# In fondo: per un isotopo, il suo elemento nella Tavola (R-GEN-060), e la riga "Nel futuro:" della tappa
	# dell'orologio che tocca questa voce, quando l'orologio ci e arrivato (R-COS-1265).
	if elemento != "":
		_collegate([_collegata(elemento, FormeDelleVoci.dell_elemento(elemento), "%s nella Tavola" % Nomi.numero(elemento),
			partita.album.elemento_visibile(elemento), func(): apri_elemento.emit(elemento), true)])
	var futuro := TestiDelFinale.nel_futuro(voce, partita.finale)
	if futuro != "":
		_blocco().add_child(_riga(Nomi.nel_testo(futuro), "TestoPiccolo"))
	_sotto.visible = true
	_striscia.mostra(strati, pagina, _colore_della_voce(album, elemento), quanto_manca)


## Il colore della striscia: per un isotopo quello del suo elemento, per gli altri quello dell'album.
func _colore_della_voce(album: String, elemento: String) -> Color:
	return ColoriDegliOggetti.colore_dell_elemento(Nomi.protoni(elemento)) if elemento != "" else Stile.C_STRISCIA_DELL_ALBUM


## Una voce che manca: la sagoma, l'indizio al posto del nome (R-GEN-570), e come trovarla (R-GEN-159).
func _voce_che_manca(v: Dictionary) -> void:
	_sotto.visible = false
	var forma := FormeDelleVoci.della_voce(v["nome"])
	if not forma.is_empty():
		_sagoma(v["nome"], forma)
	var colonna := _blocco()
	# Il campo "Perche e interessante" della voce, o l'indizio scritto apposta; dove manca resta "Sagoma" (R-GEN-356).
	_indizio(colonna, Album.indizio_di(v))
	# In breve da dove viene, per la sua via, finche non c'e l'istruzione.
	if not partita.album.istruzione_visibile(v["nome"], partita.numero_run - 1):
		colonna.add_child(Stile.testo_centrato(TestiDelleSchede.DA_DOVE_VIENE.get(v["via"], ""), "TestoPiccolo"))
	_come_si_ottiene(colonna, v)


func _indizio(colonna: VBoxContainer, indizio: String) -> void:
	colonna.add_child(Stile.testo_centrato(Nomi.nel_testo(indizio) if indizio != "" else "Sagoma", "NomeNellaScheda"))
	colonna.add_child(Stile.spazio(Stile.SPAZIO_PRIMA_DEL_TESTO))


## Sotto l'indizio di una voce che manca: che cosa fare per averla, o che non esiste, o che sta arrivando.
func _come_si_ottiene(blocco: VBoxContainer, v: Dictionary) -> void:
	var nome: String = v["nome"]
	# Una voce che non esiste ancora nell'universo (la nana nera, R-COS-039) non ha istruzione.
	if v["via"] == "non_esiste" and partita.album.copie_di(nome) == 0:
		blocco.add_child(Stile.testo_centrato("Non esiste ancora: nessuna nana bianca ha avuto il tempo di spegnersi.",
			"FraseDelSecondo"))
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
		blocco.add_child(Stile.testo_centrato("Dopo %d tentativi a vuoto saprai come trovarla." % D.TENTATIVI_PER_L_ISTRUZIONE,
			"FraseDelSecondo"))
		return
	_voce_del_blocco(blocco, "Come trovarla", Nomi.istruzione(partita.album.istruzione(nome)))
	# La sagoma di un evento non conta le occasioni mancate e non dice quanto resta a schermo (R-COS-2201).
	if v.has("partenza") and v["via"] == "evento":
		# Le voci rare del Raggio cosmico: la probabilita dei nodi, senza garanzia (R-COS-2186).
		blocco.add_child(Stile.testo_centrato("Ogni Raggio cosmico preso ne prova una: la probabilità è il %d%%. La alzano i suoi nodi nell'albero."
			% roundi(partita.albero.probabilita_del_raggio() * 100.0), "TestoPiccolo"))
	elif v.has("partenza"):
		# Il contatore della garanzia, visibile da quando c'e l'istruzione (R-GEN-170).
		blocco.add_child(Stile.testo_centrato("Tentativi a vuoto: %d. Al prossimo la probabilità è il %d%%." % [
			tentativi, roundi(partita.album.probabilita(nome) * 100.0)], "TestoPiccolo"))


## Il bonus per sempre della voce di un evento (R-GEN-549): che cosa potenzia, da che cosa viene e quanto vale adesso,
## sommato con le altre voci e gli achievement che potenziano la stessa cosa. Quali voci lo mostrano lo dice la logica.
func _bonus_per_sempre(colonna: VBoxContainer, voce: String) -> void:
	if not BonusDegliEventi.si_mostra(partita, voce):
		return
	var cosa := BonusDegliEventi.cosa_della_voce(voce)
	var da_che := "con lo strato 2"
	if Achievement.TOCCHI_DEGLI_EVENTI.has(voce):
		da_che += " e a ogni achievement dei tocchi"
	colonna.add_child(_riga("Per sempre +%d%% %s, %s. Finora +%d%%." % [roundi(BonusDegliEventi.VALORE * 100.0),
		BonusDegliEventi.a_che_cosa(cosa), da_che, roundi(BonusDegliEventi.quota_presa(partita, cosa) * 100.0)], "CheCosaDa"))


# ---------- un elemento della Tavola ----------

func mostra_elemento(elemento: String) -> void:
	var s := Tavola.scheda(partita, elemento)
	var nella_run: NumeroGrande = s["nella_run"]
	# Quanto ne ha prodotto la run, che entra nel totale al reset (R-COS-761).
	_nella_run.text = "Questa run +%s, contano alla fine" % nella_run.testo() if not nella_run.e_zero() else ""
	_nella_run.visible = _nella_run.text != ""
	# Con la coda: un isotopo che ne esce accende il suo bottone in fondo, senza che cambi altro.
	if not _da_rifare("elemento|" + elemento, "elemento|%s|%s|%d|%s|%s|%s|%s" % [elemento, s["aperta"], s["livello"],
			s["totale"].testo(), s["righe"], partita.album.copie, partita.album.coda]):
		if _barra != null:
			_cambia_la_barra(s["quota"], s["con_la_run"])
		return
	_fai_la_testa("Tavola")
	var testi: Dictionary = s["testi"]
	var forma := FormeDelleVoci.dell_elemento(elemento)
	if not s["aperta"]:
		_sotto.visible = false
		if not forma.is_empty():
			_sagoma(elemento, forma)
		# L'indizio scientifico della sagoma (R-GEN-096, R-GEN-159), scritto apposta: dice da dove viene l'elemento senza
		# la via (R-GEN-384), ed e il titolo (R-GEN-570).
		_indizio(_blocco(), testi.get("indizio", ""))
		return
	# Il nucleo dell'elemento (R-COS-1301), poi la pietra con il soprannome, il livello o le copie e la barra.
	if not forma.is_empty():
		_oggetto(elemento, forma, [])
	var strati := 1 + int(s["strato_2"])
	var pagina := _pagina if _pagina > 0 else strati
	var colonna := _blocco()
	_nome_dell_elemento(colonna, elemento, s)
	colonna.add_child(Stile.spazio(Stile.SPAZIO_PRIMA_DEL_TESTO))
	var quanto_manca := ""
	if strati == 1:
		quanto_manca = "Al livello 1" if s["soglia"] > 0.0 else ("Alla copia %d" % D.COPIE_PER_LO_STRATO_2 if s.has("copie") else "")
	match pagina:
		1:
			_pagina_dell_incontro(colonna, testi, s["come"])
		2:
			if s["strato_2"]:
				var dati := []
				for d in s["dati_2"]:
					dati.append([d[0], d[1], Tavola.numero_del_dato(d[0], d[1])])
				_pagina_della_familiarita(colonna, testi, dati, s["righe"])
			elif s.has("copie"):
				colonna.add_child(_frase("Si apre alla terza copia: %d su %d." % [s["copie"], D.COPIE_PER_LO_STRATO_2]))
			elif s["soglia"] > 0.0:
				colonna.add_child(_frase("Si apre al livello 1, a un totale di %s." % Tavola.totale_del_livello(s["soglia"], 1).testo()))
			else:
				colonna.add_child(_frase("Nel Cosmo nessuna run produce questo elemento."))
		3:
			colonna.add_child(_frase("Si apre da un altro mondo: il nome umano, la classificazione, la storia."))
	if pagina != 2 or not s["strato_2"]:
		_che_cosa_aiuta(colonna, s["righe"])
	# Litio, berillio e boro sono anche voci rare del Raggio cosmico: con lo strato 2 danno il bonus (R-COS-2214).
	_bonus_per_sempre(colonna, "Elementi:" + elemento)
	# In fondo i suoi isotopi nell'album Isotopi (R-GEN-060), se ne ha.
	var isotopi := []
	for v in partita.album.voci_dell_album("Isotopi"):
		if v.get("elemento_della_tavola", "") == elemento:
			var da_aprire: String = v["nome"]
			isotopi.append(_collegata(da_aprire, FormeDelleVoci.della_voce(da_aprire), Nomi.voce(da_aprire),
				partita.album.visibile(da_aprire), func(): apri_voce.emit("Isotopi", da_aprire), false))
	if not isotopi.is_empty():
		_collegate(isotopi)
	_sotto.visible = true
	_striscia.mostra(strati, pagina, ColoriDegliOggetti.colore_dell_elemento(Nomi.protoni(elemento)), quanto_manca)


## La pietra grande, e accanto il soprannome, il livello o le copie con la prossima meta, e la barra che ci arriva, con la
## parte della run piu chiara (R-COS-2064, R-COS-761, R-COS-805).
func _nome_dell_elemento(colonna: VBoxContainer, elemento: String, s: Dictionary) -> void:
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", Stile.SPAZIO_ACCANTO_ALLA_PIETRA)
	riga.add_child(_pietra_grande(Nomi.protoni(elemento), 0))
	var accanto := VBoxContainer.new()
	accanto.add_theme_constant_override("separation", Stile.SPAZIO_IN_ALTO_NELLA_TAVOLA)
	accanto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	accanto.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	accanto.add_child(_riga(Nomi.soprannome(elemento), "TitoloDelNodo"))
	if s["soglia"] > 0.0 or s.has("copie"):
		var sotto := HBoxContainer.new()
		var adesso := "livello %d" % s["livello"]
		if s.has("copie"):
			adesso = "1 copia" if s["copie"] == 1 else "%d copie" % s["copie"]
		var livello := _riga(adesso, "RunDettaglio", Stile.C_SPENTO)
		livello.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sotto.add_child(livello)
		var meta := TestoConTasselli.nuovo(s["meta_in_breve"], "RunDettaglio", TestoConTasselli.Modo.INTERO)
		meta.add_theme_color_override("font_color", Stile.C_SPENTO)
		sotto.add_child(meta)
		accanto.add_child(sotto)
		_barra = Stile.barra_a_punte(s["quota"], Stile.BARRA_NELLA_SCHEDA, Stile.C_INCHIOSTRO, Stile.C_TASSELLO, false,
			s["con_la_run"])
		accanto.add_child(_barra)
		accanto.add_child(_nella_run)
	riga.add_child(accanto)
	colonna.add_child(riga)


## Che cosa da un elemento nel Cosmo (R-COS-846): ogni riga cio che moltiplica e, a destra, quanto adesso (R-GEN-500).
func _che_cosa_aiuta(colonna: VBoxContainer, righe: Array) -> void:
	colonna.add_child(Stile.spazio(Stile.SPAZIO_PRIMA_DEL_TESTO))
	if righe.is_empty():
		colonna.add_child(_riga("Non aiuta nessuno: conta altrove.", "TestoPiccolo"))
	for r in righe:
		var riga := HBoxContainer.new()
		riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_SCHEDA)
		var che := _riga(Nomi.nel_testo(r["aiuta"]), "CheCosaDa")
		che.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		riga.add_child(che)
		if r["accanto"] != "":
			var quanto := TestoConTasselli.nuovo(r["accanto"], "QuantoDa", TestoConTasselli.Modo.INTERO)
			riga.add_child(quanto)
		colonna.add_child(riga)
		if r["quando"] != "":
			colonna.add_child(_riga(r["quando"], "TestoPiccolo"))


# ---------- le pagine degli strati ----------

## Lo strato 1 (R-GEN-568): la riga di testo in grande, sotto come e stata ottenuta la voce, in fondo la riga di
## contorno, piccola, che si legge come un a parte.
func _pagina_dell_incontro(colonna: VBoxContainer, testi: Dictionary, come: String) -> void:
	if testi.has("riga"):
		colonna.add_child(_riga(Nomi.nel_testo(testi["riga"]), "FraseDellaFascia"))
	colonna.add_child(_riga(come, "TestoPiccolo"))
	if testi.get("contorno", "") != "":
		colonna.add_child(_riga(Nomi.nel_testo(testi["contorno"]), "TestoPiccolo", Stile.C_CONTORNO_SULLA_ROCCIA))


## Lo strato 2 (R-GEN-568, R-GEN-569): prima la sua frase, poi che cosa aiuta un elemento, e i dati, ognuno con il suo
## campo sopra; di un dato che comincia con un numero, il numero grande. "dati" sono [campo, valore, numero] con i nomi
## umani. Un campo senza fatto non ha la sua riga (R-GEN-356).
func _pagina_della_familiarita(colonna: VBoxContainer, testi: Dictionary, dati: Array, righe := []) -> void:
	if testi.has("testo"):
		colonna.add_child(_frase(Nomi.nel_testo(testi["testo"])))
	if _di_chi.begins_with("elemento|"):
		_che_cosa_aiuta(colonna, righe)
	for d in dati:
		colonna.add_child(Stile.spazio(Stile.SPAZIO_PRIMA_DEL_TESTO))
		colonna.add_child(_riga(d[0], "TestoPiccolo"))
		var diviso := Album.spezza_il_numero(d[1], d[2])
		if diviso.is_empty():
			colonna.add_child(_riga(Nomi.nel_testo(d[1]), "Testo"))
			continue
		colonna.add_child(_riga(Nomi.nel_testo(diviso[0]), "NumeroDelDato"))
		if diviso[1] != "":
			colonna.add_child(_riga(Nomi.nel_testo(diviso[1]), "Testo"))


# ---------- l'oggetto e i suoi richiami ----------

## L'oggetto grande a sinistra, con cio che si sa di lui scritto accanto e una linea che lo tocca: di un nucleo i protoni e
## i neutroni, degli altri la massa, e sotto quanto e largo. Con la scala piu grande lo schermo e piu stretto:
## l'oggetto si stringe con lui, e la colonna accanto resta larga abbastanza.
func _oggetto(chi: String, forma: Dictionary, dati: Array) -> void:
	var quanto := _quanto_ci_sta()
	var posto := Control.new()
	posto.custom_minimum_size.y = Stile.ALTEZZA_DELL_OGGETTO * quanto
	posto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var immagine := _immagine_per(chi, forma, false)
	immagine.position = Vector2(Stile.A_SINISTRA_DELL_OGGETTO, 0.0) * quanto
	immagine.size = Vector2.ONE * Stile.LATO_DELL_OGGETTO * quanto
	posto.add_child(immagine)
	var richiami := _richiami(forma, dati)
	if not richiami.is_empty():
		var segni := Control.new()
		segni.name = "Richiami"
		segni.mouse_filter = Control.MOUSE_FILTER_IGNORE
		segni.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		segni.draw.connect(_disegna_i_richiami.bind(segni, richiami, quanto))
		for r in richiami:
			var scritta := Stile.testo(r[1], "Testo")
			scritta.position = Vector2(Stile.A_DESTRA_DELL_OGGETTO * quanto, r[2] * quanto - Stile.CARATTERE_TESTO * 0.62)
			scritta.size.x = get_viewport_rect().size.x - Stile.A_DESTRA_DELL_OGGETTO * quanto - Stile.MARGINE_DELLA_RUN / 2.0
			segni.add_child(scritta)
			# Nato stretto, il testo aveva chiesto troppe righe: si riprende l'altezza giusta.
			scritta.minimum_size_changed.connect(func(): scritta.size.y = 0.0)
		posto.add_child(segni)
		# La scheda puo rifarsi mentre l'immagine, che resta la stessa, sta girando.
		if (immagine.get_child(0) as ImmagineDellaVoce).sta_girando():
			segni.modulate.a = 0.0
		_segni = segni
	else:
		# Senza niente accanto, l'oggetto sta nel mezzo.
		posto.resized.connect(func(): immagine.position.x = (posto.size.x - immagine.size.x) / 2.0)
	_colonna.add_child(posto)


## Quanto si stringe l'oggetto grande: 1 su uno schermo largo quanto il disegno.
func _quanto_ci_sta() -> float:
	return minf(get_viewport_rect().size.x / CameraDellaStella.LARGHEZZA, 1.0)


## I richiami di un oggetto, nelle misure del disegno: il punto che toccano, che cosa dicono, a che altezza stanno. Un punto con x negativa e un
## metro sotto l'oggetto.
func _richiami(forma: Dictionary, dati: Array) -> Array:
	var lato := Stile.LATO_DELL_OGGETTO
	var origine := Vector2(Stile.A_SINISTRA_DELL_OGGETTO, 0.0)
	var alti := [Stile.RICHIAMO_IN_ALTO, Stile.RICHIAMO_IN_BASSO]
	if forma.get("famiglia", "") == "nucleo":
		var p: int = forma["protoni"]
		var n: int = forma["neutroni"]
		var tocca := ImmaginiDeiNuclei.dove_si_toccano(p, n)
		var due := [[tocca[1], "1 neutrone" if n == 1 else "%d neutroni" % n], [tocca[0], "1 protone" if p == 1 else "%d protoni" % p]]
		if n == 0:
			due.remove_at(0)
		elif due[0][0].y > due[1][0].y:
			due.reverse()
		var richiami := []
		for i in due.size():
			richiami.append([origine + due[i][0] * lato, due[i][1], alti[i]])
		return richiami
	var fatti := []
	var accanto := TestiDelleSchede.accanto_all_oggetto(dati)
	if accanto["massa"] != "":
		fatti.append([origine + Stile.DOVE_TOCCA_LA_MASSA * lato, accanto["massa"], alti[0]])
	if accanto["quanto_e_largo"] != "":
		fatti.append([Vector2(-1.0, 0.0), accanto["quanto_e_largo"], Stile.ALTEZZA_DELL_OGGETTO - Stile.SPAZIO_DEL_METRO])
	return fatti


func _disegna_i_richiami(segni: Control, richiami: Array, quanto: float) -> void:
	segni.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * quanto)
	for r in richiami:
		var tocca: Vector2 = r[0]
		var y: float = r[2]
		var fine := Stile.A_DESTRA_DELL_OGGETTO - Stile.STACCO_DEL_RICHIAMO
		if tocca.x < 0.0:
			# Il metro: largo quanto l'oggetto, con le due tacche.
			var da := Stile.MARGINE_DELL_OGGETTO_NELLA_CORNICE * Stile.LATO_DELL_OGGETTO + Stile.A_SINISTRA_DELL_OGGETTO
			segni.draw_line(Vector2(da, y), Vector2(fine, y), Stile.C_INCHIOSTRO, Stile.SPESSORE_DEL_RICHIAMO, true)
			for x in [da, fine]:
				segni.draw_line(Vector2(x, y - 12.0), Vector2(x, y + 12.0), Stile.C_INCHIOSTRO, Stile.SPESSORE_DEL_RICHIAMO, true)
			continue
		var gomito := Vector2(minf(fine - 28.0, maxf(tocca.x, fine - 28.0 - absf(tocca.y - y))), y)
		segni.draw_polyline(PackedVector2Array([tocca, gomito, Vector2(fine, y)]), Stile.C_INCHIOSTRO,
			Stile.SPESSORE_DEL_RICHIAMO, true)
		segni.draw_circle(tocca, Stile.PUNTO_DEL_RICHIAMO, Stile.C_INCHIOSTRO, true, -1.0, true)


## Mentre l'oggetto gira i richiami non toccherebbero piu niente: spariscono, e tornano a giro finito.
func _togli_i_richiami_nel_giro(gira: bool) -> void:
	if not is_instance_valid(_segni):
		return
	if _mossa_dei_richiami != null:
		_mossa_dei_richiami.kill()
	_mossa_dei_richiami = _segni.create_tween()
	_mossa_dei_richiami.tween_property(_segni, "modulate:a", 0.0 if gira else 1.0, 0.15 if gira else 0.25)


## L'oggetto di chi manca: la sagoma, di un colore solo, nel mezzo.
func _sagoma(chi: String, forma: Dictionary) -> void:
	var immagine := _immagine_per(chi, forma, true)
	immagine.custom_minimum_size = Vector2(0.0, Stile.ALTEZZA_DELLA_SAGOMA)
	immagine.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_colonna.add_child(immagine)


## L'immagine grande, senza lastra sotto: toccata si muove (R-GEN-582). Quella di prima se e della stessa voce. Di una
## voce che manca e la sagoma, la stessa figura di un colore solo, e sta ferma.
func _immagine_per(chi: String, forma: Dictionary, sagoma: bool) -> Button:
	var chiave := "%s %s" % [chi, sagoma]
	if not is_instance_valid(_immagine) or _immagine_di != chiave:
		if is_instance_valid(_immagine):
			_immagine.queue_free()
		_immagine = ImmagineDellaVoce.nella_scheda(forma, not sagoma)
		if sagoma:
			_immagine.get_child(0).material = FigureDelleVoci.materiale_della_sagoma(Stile.C_SAGOMA_SUL_BUIO)
			_immagine.disabled = true
		(_immagine.get_child(0) as ImmagineDellaVoce).giro_cambiato.connect(_togli_i_richiami_nel_giro)
		_immagine_di = chiave
	return _immagine


## La pietra grande di un elemento; di un isotopo ha accanto, fuori in alto, la massa.
func _pietra_grande(protoni: int, massa: int) -> Control:
	var c := Control.new()
	c.name = "PietraGrande"
	var font := Stile.carattere_dei_numeri()
	var scritta := str(massa) if massa > 0 else ""
	var prima := font.get_string_size(scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_DELLA_MASSA_GRANDE).x
	c.custom_minimum_size = Stile.PIETRA_GRANDE + Vector2(prima, 0.0)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		if massa > 0:
			c.draw_string(font, Vector2(0.0, Stile.CARATTERE_DELLA_MASSA_GRANDE), scritta, HORIZONTAL_ALIGNMENT_LEFT, -1,
				Stile.CARATTERE_DELLA_MASSA_GRANDE, Stile.C_INCHIOSTRO)
		c.draw_set_transform(Vector2(prima, 0.0))
		Stile.disegna_la_pietra_grande(c, protoni))
	return c


# ---------- i pezzi ----------

## La testa della scheda: la freccia con il nome di dove si torna.
func _fai_la_testa(dove: String) -> void:
	_testa.dentro.add_child(Stile.testa_con_la_freccia(dove, "TestoPiccolo", func(): indietro_premuto.emit()))


## Una colonna sul fondo buio, con i margini della Run.
func _blocco() -> VBoxContainer:
	var fascia := FasciaDellaLista.new(0, Stile.SPAZIO_NELLA_SCHEDA)
	_colonna.add_child(fascia)
	return fascia.dentro


func _riga(scritta: String, variante: String, colore := Color(0, 0, 0, 0)) -> TestoConTasselli:
	var t := Stile.testo(scritta, variante)
	if colore.a > 0.0:
		t.add_theme_color_override("font_color", colore)
	return t


func _frase(scritta: String) -> TestoConTasselli:
	return _riga(scritta, "FraseDelSecondo")


## Un titolo piccolo e sotto il suo testo, al centro: l'istruzione.
func _voce_del_blocco(blocco: VBoxContainer, titolo: String, testo: String) -> void:
	blocco.add_child(Stile.testo_centrato(titolo, "TestoPiccolo"))
	blocco.add_child(Stile.testo_centrato(testo, "FraseDelSecondo"))


## La fila delle voci collegate, in fondo alla pagina.
func _collegate(quali: Array) -> void:
	var fila := HFlowContainer.new()
	fila.add_theme_constant_override("h_separation", Stile.SPAZIO_TRA_LE_CASELLE)
	fila.add_theme_constant_override("v_separation", Stile.SPAZIO_TRA_LE_CASELLE)
	for q in quali:
		fila.add_child(q)
	var blocco := _blocco()
	blocco.add_child(Stile.spazio(Stile.SPAZIO_PRIMA_DEL_TESTO))
	blocco.add_child(fila)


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
			colonna.add_child(VistaDellAlbum.pietra_scura(Stile.FIGURA_COLLEGATA))
	else:
		# La figura grande uguale anche se manca: le collegate stanno sulla stessa riga.
		var figura := _figure.figura(chiave, forma, Stile.FIGURA_COLLEGATA,
			Color(0, 0, 0, 0) if avuta else Stile.C_SAGOMA_SULLE_COLLEGATE)
		figura.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		colonna.add_child(figura)
	if avuta or sempre_con_il_nome:
		var nome := Stile.testo_centrato(scritta, "TestoPiccolo")
		nome.custom_minimum_size.x = Stile.LARGHEZZA_DI_UNA_COLLEGATA
		colonna.add_child(nome)
	casella.add_child(colonna)
	var tocco := VistaDellAlbum.bottone_trasparente()
	tocco.disabled = not (avuta or sempre_con_il_nome)
	tocco.pressed.connect(apri)
	casella.add_child(tocco)
	return casella


## I tentativi a vuoto come pietre che si riempiono, una per tentativo (R-GEN-570).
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
			Stile.disegna_la_pietra(c, Rect2(primo + passo * k - r, 0.0, r * 2.0, r * 2.0 * 0.94),
				Stile.C_INCHIOSTRO if k < fatti else Stile.C_PIETRA_CHE_MANCA))
	return c


func _cambia_la_barra(quota: float, con_la_run: float) -> void:
	if _barra.get_meta("quota") == quota and _barra.get_meta("con_la_run") == con_la_run:
		return
	_barra.set_meta("quota", quota)
	_barra.set_meta("con_la_run", con_la_run)
	_barra.queue_redraw()
