class_name SceltaDellaStella
extends RefCounted
## Scegli la stella (R-COS-2118 - R-COS-2121): quali fasce ci sono, che cosa dice la schermata di ognuna e che cosa fa il
## suo bottone. I nomi, le masse e i testi delle classi stanno in Classi; la massa della prossima stella la dice
## Censimento.massa: qui si compone e basta (R-GEN-327). La schermata la disegna pagina_della_scelta.gd.


## Apre la schermata. "fascia": quella accesa all'apertura; senza, la classe di adesso. Chiusa senza scegliere (la X o il
## gesto indietro), resta la classe di prima.
static func apri(ui: Interfaccia, fascia := "") -> void:
	if fasce(ui.partita).is_empty():
		return
	ui.finestre.apri_la_pagina(func(): return PaginaDellaScelta.new(ui, fascia))


## Le fasce con un corpo sull'asse, dalla piu grande: una per ogni classe aperta; la nana rossa compare con la nube.
static func fasce(p: Partita) -> Array:
	var ids := []
	for f in Classi.FASCE_DELL_ASSE:
		var id: String = f["id"]
		if p.classe_aperta(Classi.NUBE_TROPPO_PICCOLA if id == Classi.NANA_ROSSA else id):
			ids.append(id)
	return ids


static func fascia_di_partenza(p: Partita, chiesta: String) -> String:
	var aperte := fasce(p)
	if chiesta in aperte:
		return chiesta
	return p.classe if p.classe in aperte else aperte[0]


## Quello che fa il bottone in fondo per la fascia scelta: la run parte con il primo tocco sulla nube, come sempre.
static func scegli(ui: Interfaccia, id: String) -> void:
	if id == Classi.NUBE_TROPPO_PICCOLA:
		ui.partita.prova_la_nube()
	else:
		ui.partita.scegli_classe(id)
	ui.finestre.chiudi()
	ui.aggiorna()


## Il testo del bottone in fondo e se si puo toccare (R-COS-2120): "Ancora la massiccia" sulla classe di adesso, "Accendi
## l'intermedia" sulle altre, "Prova questa nube" con la nube, e spento, con il perche, dove non c'e niente da accendere.
static func testo_del_bottone(p: Partita, id: String) -> Dictionary:
	if id == Classi.NANA_ROSSA:
		return {"testo": "La nana rossa non si gioca", "attivo": false}
	if id == Classi.NUBE_TROPPO_PICCOLA:
		if not p.classe_giocabile(id):
			return {"testo": "Si apre più avanti", "attivo": false}
		# La prova si fa prima del primo tap della run nuova; dopo, la run e partita (R-COS-2267).
		if p.puo_provare_la_nube():
			return {"testo": "Prova questa nube", "attivo": true}
		return {"testo": "Si prova all'inizio di una run", "attivo": false}
	if not p.classe_giocabile(id):
		return {"testo": "Si apre più avanti", "attivo": false}
	var articolo: String = Classi.fascia_dell_asse(id)["articolo"]
	return {"testo": ("Ancora " if id == p.classe else "Accendi ") + articolo, "attivo": true}


## La fascia in una riga: la massa della prossima stella e una cosa sua, l'ultima run fino all'avviso o che la massa sale
## con la metallicita totale. La dice il corpo sull'asse a chi ci passa sopra con il mouse.
static func riga_della_fascia(p: Partita, id: String) -> String:
	match id:
		Classi.NANA_ROSSA:
			return "da 0,08 a 0,4 · non si gioca: vive più dell'universo"
		Classi.NUBE_TROPPO_PICCOLA:
			return "sotto 0,08 · un bagliore, una nana bruna"
	if not p.classe_giocabile(id):
		return "Si apre più avanti"
	var massa := Stile.massa_solare(Censimento.massa(id, p.metallicita_totale.a_float()))
	if p.ultime_durate.has(id):
		return "%s · ultima run %s min" % [massa, Stile.decimale(p.ultime_durate[id])]
	return "%s · %s" % [massa, _come_va_la_massa(id)]


static func _come_va_la_massa(id: String) -> String:
	return "sempre questa massa" if Classi.fascia(id).is_empty() else "sale con la metallicità totale"


## La massa scritta sotto il corpo sull'asse (R-COS-2118): quella della prossima stella della classe, o l'intervallo per
## la nana rossa e la nube.
static func massa_sull_asse(p: Partita, id: String) -> String:
	if id == Classi.NANA_ROSSA:
		var f := Classi.fascia_dell_asse(id)
		return "%s-%s" % [Stile.massa_solare(f["da"]), Stile.massa_solare(f["a"])]
	if id == Classi.NUBE_TROPPO_PICCOLA:
		return "sotto %s" % Stile.massa_solare(Classi.fascia_dell_asse(id)["a"])
	return Stile.massa_solare(Censimento.massa(id, p.metallicita_totale.a_float()))


## Il colore vero della stella appena accesa, come nella Run (R-COS-2118).
static func colore_della_fascia(id: String) -> Color:
	return ColoriDegliOggetti.colore_della_stella(id, StellaCheInvecchia.Fase.NASCITA)


# ---------- il dettaglio ----------

## Il dettaglio della fascia accesa (R-COS-2119), un pezzo per riga. Con "figure", "Lascia" ha l'immagine del resto.
static func dettaglio_della_fascia(ui: Interfaccia, id: String, figure: FigureDelleVoci = null) -> Array:
	var p := ui.partita
	if id == Classi.NANA_ROSSA:
		return [_nome("Nana rossa"), _massa("da 0,08 a 0,4 masse solari"), _frase("Larga da un decimo a quasi metà del Sole."),
			_frase("Non si gioca: è una voce d'album, non una classe, e vive più dell'universo.")]
	if id == Classi.NUBE_TROPPO_PICCOLA:
		var pezzi := [_nome(Classi.NUBE["nome"]), _massa("sotto 0,08 masse solari, fino a 13 masse di Giove"),
			_frase(Classi.NUBE["testo"]), _frase("Una nana bruna giovane è larga da 2 a 6 volte Giove."),
			_lascia(p, "Nana bruna", figure)]
		if p.classe_giocabile(id) and not p.puo_provare_la_nube():
			pezzi.append(_frase("La prova si fa prima del primo tocco della stella nuova."))
		return pezzi
	var pr := Classi.profilo(id)
	var massa := Censimento.massa(id, p.metallicita_totale.a_float())
	var run: String = pr["tipo"]
	if p.ultime_durate.has(id):
		run += " · l'ultima: %s min fino all'avviso" % Stile.decimale(p.ultime_durate[id])
	else:
		run += " · " + ("la massa " if not Classi.fascia(id).is_empty() else "") + _come_va_la_massa(id)
	var finale: String = Nomi.nel_testo(pr["testo_del_finale"])
	var pezzi := [_nome(pr["nome"]), _massa("nasce da %s masse solari" % Stile.massa_solare(massa)),
		_frase("Appena accesa è larga %s volte il Sole." % Stile.decimale(Classi.larghezza_alla_nascita(massa))), _frase(run),
		# La parola sopra solo dove la frase non la dice gia.
		_frase(finale) if finale.begins_with("Dopo l'avviso") else _con_la_parola("Dopo l'avviso", finale),
		_con_la_parola("Elementi", elementi_in_tasselli(Classi.elementi_della_classe(id)))]
	if pr["finale"] == Classi.CATTURA_LENTA:
		pezzi.append(_con_la_parola("Cattura lenta", elementi_in_tasselli(CatturaLenta.ELEMENTI)))
	pezzi.append(_lascia(p, pr["voce_del_resto"], figure))
	pezzi.append(_riga_nell_albero(ui, id))
	return pezzi


## Gli elementi come tasselli col numero dei protoni, in fila (R-COS-816).
static func elementi_in_tasselli(elementi: Array) -> String:
	var parti := []
	for e in elementi:
		parti.append(Nomi.numero(e))
	return " ".join(parti)


static func _nome(nome: String) -> Control:
	return Stile.testo(nome, "NomeNellaScheda")


static func _massa(scritta: String) -> Control:
	return Stile.testo(scritta, "NomeDelGuadagno")


static func _frase(scritta: String) -> Control:
	return Stile.testo(scritta, "RigaDellaFine")


## Una frase con la sua parola sopra, piccola.
static func _con_la_parola(parola: String, scritta: String) -> VBoxContainer:
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", Stile.SPAZIO_NELLE_RIGHE_DELLA_SCELTA)
	colonna.add_child(Stile.testo(parola, "TestoPiccolo"))
	colonna.add_child(_frase(scritta))
	return colonna


## "Lascia": l'immagine di cio che resta, il suo nome e le copie nell'album, o che manca (R-COS-220).
static func _lascia(p: Partita, voce: String, figure: FigureDelleVoci) -> HBoxContainer:
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_RIGA_DELLA_SCELTA)
	var copie := p.album.copie_di(voce)
	if figure != null:
		var immagine := figure.figura("lascia " + voce, FormeDelleVoci.della_voce(voce),
			Stile.FIGURA_DEL_RESTO_NELLA_SCELTA)
		if copie == 0:
			immagine.material = FigureDelleVoci.materiale_spento(Stile.C_FIGURA_SPENTA)
		riga.add_child(immagine)
	var colonna := _con_la_parola("Lascia", "manca" if copie == 0 else "nell'album ×%d" % copie)
	var nome := Stile.testo(Nomi.voce(voce), "CheCosaDa")
	colonna.add_child(nome)
	colonna.move_child(nome, 1)
	colonna.alignment = BoxContainer.ALIGNMENT_CENTER
	colonna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga.add_child(colonna)
	return riga


## La riga Nell'albero: quanti nodi si aprono con questa stella. I nodi che la classe serve sono quelli che chiedono un
## elemento che lei fa (R-COS-2335); senza nodi da aprire la riga lo dice e non porta da nessuna parte. Il tocco apre
## l'albero al primo di quei nodi (R-COS-1931).
static func _riga_nell_albero(ui: Interfaccia, id: String) -> Control:
	var da_aprire := MiniaturaDellAlbero.quanti_da_aprire(ui.partita, id)
	if da_aprire == 0:
		return _con_la_parola("Nell'albero", "nessun nodo ancora da aprire con questa stella")
	# Una riga come le altre, con la punta a destra, e sopra, tutta da toccare, un bottone senza aspetto: in un
	# MarginContainer i figli stanno uno sull'altro.
	var riga := MarginContainer.new()
	riga.custom_minimum_size.y = Stile.MISURA_DEL_TOCCO
	var colonna := _con_la_parola("Nell'albero", "1 nodo da aprire con questa stella" if da_aprire == 1
		else "%d nodi da aprire con questa stella" % da_aprire)
	colonna.alignment = BoxContainer.ALIGNMENT_CENTER
	riga.add_child(colonna)
	var b := VistaDellAlbum.bottone_trasparente()
	b.draw.connect(func(): Stile.disegna_la_punta(b))
	b.pressed.connect(func():
		ui.finestre.chiudi()
		ui.porta_al_nodo.emit(MiniaturaDellAlbero.primo_da_aprire(ui.partita, id)))
	riga.add_child(b)
	return riga
