extends "res://prove/base_delle_prove.gd"
## Le prove del Banco a tutto schermo (R-COS-2124 - R-COS-2130): dice cio che diceva la finestra di prima per ogni
## ricetta, il gesto tenuto premuto fa la ricetta una volta sola e solo quando i corpi si toccano, e a schermata ferma
## niente gira. La logica delle ricette sta in prove_del_banco.gd.

const NEUTRONI := Compagno.STELLA_DI_NEUTRONI
## Piu di quanto dura il gesto: un passo di _process che lo porta in fondo.
const FINO_AL_TOCCO := 1.5

## Le funzioni d'aiuto delle schermate a tutto schermo stanno nelle prove di Scegli la stella.
var _aiuti
var _dopo := 0


## Una partita al capitolo "capitolo", con queste copie, a metallicita totale "totale".
func _al_capitolo(capitolo: int, copie: Dictionary, totale: float = 700.0) -> Partita:
	var p := _partita_di_oggi()
	p.metallicita_totale = NumeroGrande.da(totale)
	p.metallicita_spendibile = NumeroGrande.da(totale)
	for n in range(3, capitolo + 1):
		p.apri_il_capitolo(n)
	for voce in copie:
		p.album.copie[voce] = copie[voce]
	p.album.caso.seed = 78
	return p


func _apri(p: Partita) -> Interfaccia:
	if _aiuti == null:
		_aiuti = load("res://prove/prove_della_scelta_e_della_massa.gd").new(prove)
	var ui: Interfaccia = _aiuti._interfaccia_con_le_finestre(p)
	_dopo = 0
	FinestraDelBanco.apri(p, ui.finestre, func(): _dopo += 1)
	return ui


func _chiudi(ui: Interfaccia) -> void:
	_aiuti._chiudi(ui)


## La schermata aperta, gia passata l'attesa del bottone.
func _pagina(ui: Interfaccia, subito: bool = true) -> PaginaDelBanco:
	for figlio in ui.finestre.get_children():
		if figlio is PaginaDelBanco and not figlio.is_queued_for_deletion():
			if subito:
				figlio._aperta_al = -100000
			return figlio
	return null


func _scritte(nodo: Node) -> String:
	return _aiuti._scritte(nodo).replace("\u00a0", " ")


## Controlla che ognuna di queste frasi si legga nella schermata.
func _dice(pagina: PaginaDelBanco, frasi: Array, quando: String) -> void:
	var scritte := _scritte(pagina)
	for frase in frasi:
		controlla(scritte.contains(String(frase).replace("\u00a0", " ")), "%s il banco dice \"%s\"" % [quando, frase])


func _v(voce: String) -> String:
	return Nomi.voce(voce)


func prova_del_banco_a_tutto_schermo() -> void:
	var ui := _apri(_al_capitolo(3, {NEUTRONI: 3}))
	var pagina := _pagina(ui)
	controlla(pagina != null and ui.finestre.a_tutto_schermo(), "il banco e una schermata a tutto schermo")
	_dice(pagina, ["Banco delle ricette", "Due resti dell'album diventano un'esplosione: una ricetta per run.",
		"Tieni premuto"], "Aperto,")
	controlla(pagina.corpi.size() == 2, "al centro i due corpi")
	controlla(pagina.ricetta == Banco.KILONOVA, "si apre sulla prima ricetta pronta: %s" % pagina.ricetta)
	controlla(not pagina.is_processing(), "a schermata ferma non gira niente")
	for riquadro in pagina.find_children("*", "SubViewport", true, false):
		controlla(riquadro.render_target_update_mode != SubViewport.UPDATE_ALWAYS, "nessuna figura si disegna sempre")
	pagina.find_child("Chiudi", true, false).pressed.emit()
	controlla(not ui.finestre.aperta(), "la X chiude")
	_chiudi(ui)


## Le stesse parole della finestra di prima, ricetta per ricetta, pronte: che cosa consuma, con le copie, e che cosa da.
func prova_delle_parole_delle_ricette_pronte() -> void:
	var p := _al_capitolo(4, {NEUTRONI: 3, Compagno.NANA_CO: 2, Compagno.NANA_ONEMG: 1,
		"Buco nero stellare": 30, "Galassia nana satellite": 4})
	var ui := _apri(p)
	var pagina := _pagina(ui)
	_dice(pagina, ["Le copie dell'album diventano un'esplosione, un buco nero centrale o una fusione: una ricetta per run."],
		"Al capitolo 4")
	var elementi := Banco.elementi_della_ia(p.effetti_tavola.get("quota_ia", {}))
	var attese := {
		Banco.IA: ["Consuma: 2 nane bianche, prima quelle di carbonio e ossigeno. Ne hai: %s ×2; %s ×1." % [
			_v(Compagno.NANA_CO), _v(Compagno.NANA_ONEMG)], "Metallicità totale e spendibile +%d." % Banco.pacchetto_della_ia()]
			+ ["ferro", "nichel", "manganese", "cromo"].map(func(e): return "%s %s" % [Nomi.numero(e),
				NumeroGrande.da(elementi[e]).testo()]),
		Banco.KILONOVA: ["Consuma: 2 copie di %s. Ne hai 3." % _v(NEUTRONI),
			"%s di materia della cattura rapida, divisa tra gli elementi aperti; la kilonova 1 apre %s." % [
				NumeroGrande.da(Banco.MATERIA_DELLA_KILONOVA).testo(),
				", ".join(Banco.gruppo_della_kilonova(1).map(func(e): return Nomi.numero(e)))]],
		Banco.BUCO_NERO_CENTRALE: ["Consuma: 25 copie di %s. Ne hai 30." % _v("Buco nero stellare"),
			"%s nell'album." % _v(Banco.BUCO_NERO_CENTRALE)],
		Banco.FUSIONE: ["Consuma: 2 copie di %s. Ne hai 4." % _v("Galassia nana satellite"),
			"%s e %s nell'album; la spinta, ×%s alla produzione della run dopo." % [_v(Banco.FUSIONE),
				_v(Banco.ALONE_STELLARE), Stile.decimale(Banco.SPINTA)]],
	}
	controlla(pagina.caselle.keys() == Banco.ricette_visibili(p), "in basso c'e ogni ricetta: %s" % [pagina.caselle.keys()])
	for ricetta in attese:
		pagina.caselle[ricetta].pressed.emit()
		_dice(pagina, [_v(ricetta), "Tieni premuto"] + attese[ricetta], "Scelta %s," % ricetta)
		controlla(_scritte(pagina.caselle[ricetta]).contains("pronta"), "%s e pronta" % ricetta)
		controlla(pagina.corpi[0].material == null, "%s: i corpi sono accesi" % ricetta)
	pagina.scegli(Banco.BUCO_NERO_CENTRALE)
	controlla(pagina._conto.text == "×25" and pagina._conto.visible, "i due corpi stanno per 25 copie: %s" % pagina._conto.text)
	pagina.scegli(Banco.FUSIONE)
	controlla(pagina._conto.text == "", "con due copie non c'e conto")
	_chiudi(ui)


## Con Inviluppo comune le ricette per run sono due, e la riga sotto il titolo lo dice.
func prova_delle_due_ricette_per_run() -> void:
	var p := _al_capitolo(3, {NEUTRONI: 4})
	p.albero.livelli["inviluppo_comune"] = 1
	var ui := _apri(p)
	_dice(_pagina(ui), ["Due resti dell'album diventano un'esplosione: 2 ricette per run."], "Con Inviluppo comune")
	_chiudi(ui)


## La ricetta che non si puo (R-COS-2127): corpi spenti, il perche, la barra al posto del bottone, sagoma e conto.
func prova_della_ricetta_che_manca() -> void:
	var p := _al_capitolo(4, {Compagno.NANA_CO: 1, "Buco nero stellare": 7}, 60.0)
	var ui := _apri(p)
	var pagina := _pagina(ui)
	controlla(pagina.ricetta == Banco.IA, "senza ricette pronte si apre sulla prima")
	var casi := {Banco.IA: "60 di 80", Banco.KILONOVA: "0 di 2", Banco.BUCO_NERO_CENTRALE: "7 di 25",
		Banco.FUSIONE: "0 di 2"}
	for ricetta in casi:
		pagina.scegli(ricetta)
		_dice(pagina, [p.banco.motivo(p, ricetta), FinestraDelBanco.consuma(p, ricetta)], "Manca %s:" % ricetta)
		controlla(pagina.bottone == null, "%s: al posto del bottone non c'e un bottone" % ricetta)
		controlla(pagina.find_child("Chiudi", true, false) != null and pagina._azione.get_child_count() == 3,
			"%s: il perche, la barra e cio che consuma" % ricetta)
		controlla(pagina.corpi[0].material != null and pagina.corpi[1].material != null, "%s: i corpi sono spenti" % ricetta)
		controlla(_scritte(pagina.caselle[ricetta]).contains(casi[ricetta]), "%s nella fila dice %s: %s"
			% [ricetta, casi[ricetta], _scritte(pagina.caselle[ricetta])])
		var sagoma: TextureRect = pagina.caselle[ricetta].find_children("*", "TextureRect", true, false)[0]
		controlla(sagoma.material != null, "%s nella fila e una sagoma" % ricetta)
	controlla(vicini(FinestraDelBanco.quota_di_cio_che_si_ha(p, Banco.BUCO_NERO_CENTRALE), 7.0 / 25.0),
		"la barra del buco nero centrale e a 7 copie su 25")
	_dice(pagina, ["Servono 2 copie: non ce n'è nessuna."], "Scelta la Fusione senza satelliti,")
	# Con una nana sola e la metallicita sotto la soglia: motivo, barra e casella parlano della stessa cosa.
	_dice_la_metallicita(p, pagina)
	_chiudi(ui)
	# Con la metallicita sopra la soglia, alla Ia mancano le copie.
	p = _al_capitolo(3, {Compagno.NANA_CO: 1})
	ui = _apri(p)
	controlla(_scritte(_pagina(ui).caselle[Banco.IA]).contains("1 di 2")
		and vicini(FinestraDelBanco.quota_di_cio_che_si_ha(p, Banco.IA), 0.5), "con la metallicita che basta, conto delle nane")
	_chiudi(ui)
	# La Ia con le nane gia tutte ma la metallicita sotto la soglia: il conto e della metallicita.
	p = _al_capitolo(3, {Compagno.NANA_CO: 2}, 60.0)
	ui = _apri(p)
	pagina = _pagina(ui)
	_dice_la_metallicita(p, pagina)
	_chiudi(ui)
	# Senza il nodo della ricetta.
	p = _al_capitolo(3, {NEUTRONI: 2})
	p.albero.livelli[AlberoDegliElementi.NODI_DELLE_RICETTE[Banco.KILONOVA]] = 0
	ui = _apri(p)
	pagina = _pagina(ui)
	pagina.scegli(Banco.KILONOVA)
	_dice(pagina, ["Serve il nodo", "manca il nodo"], "Senza il nodo della kilonova,")
	controlla(FinestraDelBanco.quota_di_cio_che_si_ha(p, Banco.KILONOVA) == 0.0, "senza il nodo la barra e vuota")
	_chiudi(ui)


## La Ia sotto la soglia: la frase, il conto nella fila e la barra sono della metallicita.
func _dice_la_metallicita(p: Partita, pagina: PaginaDelBanco) -> void:
	pagina.scegli(Banco.IA)
	_dice(pagina, ["Dalla metallicità totale 80: ne mancano 20."], "Sotto la soglia della Ia,")
	controlla(_scritte(pagina.caselle[Banco.IA]).contains("60 di 80")
		and vicini(FinestraDelBanco.quota_di_cio_che_si_ha(p, Banco.IA), 0.75), "conto e barra sono della metallicita")


## La galassia ellittica (capitolo 7), pronta, che manca e fatta: contano solo le galassie a disco del nodo di casa.
func prova_delle_parole_della_galassia_ellittica() -> void:
	var p := _al_capitolo(7, {Banco.GALASSIA_A_DISCO: 3})
	p.ragnatela.dischi_dei_nodi["casa"] = 1
	var ui := _apri(p)
	var pagina := _pagina(ui)
	pagina.scegli(Banco.ELLITTICA)
	_dice(pagina, ["Consuma: 2 copie di %s del nodo di casa. Ne hai 1." % _v(Banco.GALASSIA_A_DISCO),
		"Servono 2 copie: ce n'è una.", "%s nell'album." % _v(Banco.ELLITTICA)], "Con una sola galassia di casa")
	controlla(_scritte(pagina.caselle[Banco.ELLITTICA]).contains("1 di 2"), "nella fila l'ellittica dice 1 di 2")
	_chiudi(ui)
	p.ragnatela.dischi_dei_nodi["casa"] = 2
	ui = _apri(p)
	pagina = _pagina(ui)
	pagina.scegli(Banco.ELLITTICA)
	_dice(pagina, ["Tieni premuto", "Consuma: 2 copie di %s del nodo di casa. Ne hai 2." % _v(Banco.GALASSIA_A_DISCO),
		"%s nell'album." % _v(Banco.ELLITTICA)], "Pronta l'ellittica,")
	_fai(pagina)
	_dice(pagina, ["Negli album: %s." % _v(Banco.ELLITTICA), "Consumate: %s ×2." % _v(Banco.GALASSIA_A_DISCO)],
		"Dopo l'ellittica")
	_chiudi(ui)


## Con Spinta lunga la Fusione dice le due run dopo, prima e dopo.
func prova_della_spinta_lunga() -> void:
	var p := _al_capitolo(4, {Banco.GALASSIA_NANA_SATELLITE: 2})
	p.albero.livelli["spinta_lunga"] = 1
	var ui := _apri(p)
	var pagina := _pagina(ui)
	pagina.scegli(Banco.FUSIONE)
	_dice(pagina, ["la spinta, ×%s alla produzione delle due run dopo." % Stile.decimale(Banco.SPINTA)], "Con Spinta lunga")
	_fai(pagina)
	_dice(pagina, ["producono ×%s per due run, dalla run che sta per partire." % Stile.decimale(Banco.SPINTA)],
		"Fatta con Spinta lunga,")
	_chiudi(ui)


## La Ia fatta a run partita dice che il pacchetto entra al reset.
func prova_della_ia_a_run_partita() -> void:
	var p := _al_capitolo(3, {Compagno.NANA_CO: 2})
	p.idrogeno_dei_tap = 1.0
	var ui := _apri(p)
	var pagina := _pagina(ui)
	_fai(pagina)
	_dice(pagina, ["Metallicità totale e spendibile +%d, al reset di questa run." % Banco.pacchetto_della_ia()],
		"A run partita")
	_chiudi(ui)


## Dalla quinta kilonova il plutonio-244, prima e dopo.
func prova_del_plutonio() -> void:
	var p := _al_capitolo(3, {NEUTRONI: 2})
	p.banco.kilonove_totali = Banco.GRUPPI.size() - 1
	var ui := _apri(p)
	var pagina := _pagina(ui)
	_dice(pagina, ["%s nell'album." % _v(Banco.PLUTONIO_244)], "Alla quinta kilonova")
	_fai(pagina)
	_dice(pagina, ["Negli album: %s; %s." % [_v(Banco.KILONOVA), _v(Banco.PLUTONIO_244)]], "Fatta la quinta kilonova,")
	_chiudi(ui)


## Tiene premuto fino al tocco e guarda la scena fino in fondo.
func _fai(pagina: PaginaDelBanco) -> void:
	pagina.bottone.button_down.emit()
	pagina._process(FINO_AL_TOCCO)
	pagina.scena._process(FINO_AL_TOCCO * 4.0)


## Il dito che scivola fuori dal bottone senza alzarsi lascia il gesto, con gli eventi veri del mouse (il tocco sul
## telefono arriva cosi).
func prova_del_dito_che_scivola_fuori() -> void:
	var p := _al_capitolo(3, {NEUTRONI: 3})
	var ui := _apri(p)
	var pagina := _pagina(ui)
	for i in 3:
		await prove.process_frame
	var riquadro := pagina.bottone.get_global_rect()
	_mouse(InputEventMouseButton.new(), riquadro.get_center())
	controlla(pagina.stato == PaginaDelBanco.Stato.TENUTA, "il dito sul bottone comincia il gesto")
	_mouse(InputEventMouseMotion.new(), riquadro.get_center() + Vector2(riquadro.size.x * 0.25, 0.0))
	controlla(pagina.stato == PaginaDelBanco.Stato.TENUTA, "mosso dentro il bottone, il gesto va avanti")
	_mouse(InputEventMouseMotion.new(), Vector2(riquadro.get_center().x, riquadro.position.y - 40.0))
	controlla(pagina.stato == PaginaDelBanco.Stato.SI_ALLONTANA, "scivolato fuori, il gesto si lascia")
	pagina._process(FINO_AL_TOCCO)
	pagina._process(FINO_AL_TOCCO)
	controlla(p.album.disponibili(NEUTRONI) == 3 and not p.banco.fatta_in_questa_run(p), "e non si consuma niente")
	var su := InputEventMouseButton.new()
	su.button_index = MOUSE_BUTTON_LEFT
	su.position = riquadro.position - Vector2(0.0, 40.0)
	prove.root.push_input(su, true)
	_chiudi(ui)


## Un evento del mouse con il tasto giu, nel punto "dove".
func _mouse(evento: InputEventMouse, dove: Vector2) -> void:
	if evento is InputEventMouseButton:
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.pressed = true
	evento.button_mask = MOUSE_BUTTON_MASK_LEFT
	evento.position = dove
	evento.global_position = dove
	prove.root.push_input(evento, true)


## Durante la scena un tocco sulla fila, anche sulla ricetta gia scelta, non butta cio che la ricetta ha dato.
func prova_di_un_tocco_sulla_fila_durante_la_scena() -> void:
	var p := _al_capitolo(3, {NEUTRONI: 3, Compagno.NANA_CO: 2})
	var ui := _apri(p)
	var pagina := _pagina(ui)
	pagina.scegli(Banco.KILONOVA)
	pagina.bottone.button_down.emit()
	pagina._process(FINO_AL_TOCCO)
	var scena := pagina.scena
	for ricetta in [Banco.IA, Banco.KILONOVA]:
		pagina.caselle[ricetta].pressed.emit()
		controlla(pagina.stato == PaginaDelBanco.Stato.SCENA and pagina.scena == scena and pagina.ricetta == Banco.KILONOVA,
			"toccata %s durante la scena, la scena resta" % ricetta)
	scena._process(FINO_AL_TOCCO * 4.0)
	_dice(pagina, ["Negli album: "], "Finita la scena")
	pagina.caselle[Banco.IA].pressed.emit()
	controlla(pagina.stato == PaginaDelBanco.Stato.FERMA and pagina.ricetta == Banco.IA, "dopo, la fila si tocca di nuovo")
	_chiudi(ui)


## Con il giro vero del gioco, dove la ricetta fatta aggiorna lo schermo e con lui il banco: ne il gesto, ne la scena,
## ne cio che e arrivato si rifanno.
func prova_dello_schermo_che_si_aggiorna_sotto_il_banco() -> void:
	var p := _al_capitolo(3, {NEUTRONI: 3})
	var ui := _apri(p)
	ui.finestre.chiudi()
	prove.root.add_child(ui)
	ui.apri_il_banco()
	var pagina := _pagina(ui)
	pagina.bottone.button_down.emit()
	pagina._process(0.6)
	p.album.copie[NEUTRONI] = 5
	ui.aggiorna()
	controlla(pagina.stato == PaginaDelBanco.Stato.TENUTA and pagina.avanzamento > 0.0, "durante il gesto non si rilegge")
	pagina._process(FINO_AL_TOCCO)
	var scena := pagina.scena
	ui.aggiorna()
	controlla(pagina.stato == PaginaDelBanco.Stato.SCENA and scena != null and pagina.scena == scena
		and p.album.disponibili(NEUTRONI) == 3, "al tocco lo schermo si aggiorna, e la scena resta")
	if scena != null:
		scena._process(FINO_AL_TOCCO * 4.0)
	p.album.copie[NEUTRONI] = 6
	ui.aggiorna()
	controlla(pagina.stato == PaginaDelBanco.Stato.FATTA, "cio che e arrivato resta")
	_dice(pagina, ["Negli album: "], "Aggiornato lo schermo,")
	_chiudi(ui)


## Il gesto lasciato a meta: i corpi si allontanano e non si consuma niente.
func prova_del_gesto_lasciato_a_meta() -> void:
	var p := _al_capitolo(3, {NEUTRONI: 3})
	var ui := _apri(p)
	var pagina := _pagina(ui)
	# L'orbita si stringe e i corpi ci girano sopra: si guarda quanto e larga, e che si muovano.
	var larga := pagina._raggi().x
	var prima := pagina.corpi[0].position
	pagina.bottone.button_down.emit()
	controlla(pagina.is_processing(), "tenuto premuto, i corpi si muovono")
	pagina._process(0.6)
	var stretta := pagina._raggi().x
	controlla(stretta < larga and pagina.corpi[0].position != prima, "i corpi si avvicinano: %s, da %s" % [stretta, larga])
	pagina.bottone.button_up.emit()
	pagina._process(0.1)
	controlla(pagina._raggi().x > stretta, "lasciato, si allontanano")
	for i in 10:
		pagina._process(0.2)
	controlla(pagina.stato == PaginaDelBanco.Stato.FERMA and pagina.avanzamento == 0.0 and not pagina.is_processing()
		and pagina.corpi[0].position == prima, "tornati al loro posto, tutto si ferma")
	controlla(p.album.disponibili(NEUTRONI) == 3 and not p.banco.fatta_in_questa_run(p) and _dopo == 0,
		"non si e consumato niente")
	_chiudi(ui)


## Chiusa la schermata, o messa da parte l'app, a meta della spirale non e successo niente.
func prova_del_gesto_interrotto() -> void:
	var p := _al_capitolo(3, {NEUTRONI: 3})
	var ui := _apri(p)
	var pagina := _pagina(ui)
	pagina.bottone.button_down.emit()
	pagina._process(0.6)
	pagina.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	controlla(pagina.stato == PaginaDelBanco.Stato.SI_ALLONTANA, "l'app messa da parte lascia il gesto")
	pagina.bottone.button_down.emit()
	pagina._process(0.3)
	ui.finestre.chiudi()
	pagina._process(FINO_AL_TOCCO)
	for i in 3:
		await prove.process_frame
	controlla(p.album.disponibili(NEUTRONI) == 3 and not p.banco.fatta_in_questa_run(p),
		"chiusa la schermata a meta, niente si consuma")
	ui.apri_il_banco()
	controlla(_pagina(ui).avanzamento == 0.0, "riaperto, il banco e fermo")
	# Un'altra ricetta scelta col dito ancora sul bottone: il gesto si lascia.
	pagina = _pagina(ui)
	pagina.bottone.button_down.emit()
	pagina._process(0.6)
	pagina.caselle[Banco.IA].pressed.emit()
	pagina._process(FINO_AL_TOCCO)
	controlla(pagina.stato == PaginaDelBanco.Stato.FERMA and not pagina.is_processing()
		and p.album.disponibili(NEUTRONI) == 3, "scelta un'altra ricetta, la prima non si fa")
	_chiudi(ui)


## La ricetta si fa una volta sola, quando i corpi si toccano, anche con due tocchi insieme e con due ricette per run.
func prova_di_due_tocchi_insieme() -> void:
	var p := _al_capitolo(3, {NEUTRONI: 6})
	p.albero.livelli["inviluppo_comune"] = 1
	var ui := _apri(p)
	var pagina := _pagina(ui)
	var bottone := pagina.bottone
	bottone.button_down.emit()
	bottone.button_down.emit()
	pagina._process(0.9)
	controlla(p.album.disponibili(NEUTRONI) == 6, "prima del tocco le copie ci sono tutte")
	pagina._process(0.2)
	controlla(p.album.disponibili(NEUTRONI) == 4 and p.banco.fatte_in_questa_run(p) == 1 and _dopo == 1,
		"al tocco la ricetta si fa: %d copie" % p.album.disponibili(NEUTRONI))
	bottone.button_down.emit()
	pagina._process(FINO_AL_TOCCO)
	controlla(p.album.disponibili(NEUTRONI) == 4 and _dopo == 1, "un altro tocco durante la scena non la rifa")
	controlla(pagina.bottone == null and pagina.scena != null, "durante la scena non c'e bottone")
	_chiudi(ui)


## Appena compare, il bottone non ascolta: il secondo tocco su "Banco" non spende copie.
func prova_del_bottone_appena_comparso() -> void:
	for ridotte in [false, true]:
		if ridotte:
			RisparmioEnergetico.accese.append(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)
		var p := _al_capitolo(3, {NEUTRONI: 3})
		var ui := _apri(p)
		var pagina := _pagina(ui, false)
		pagina.bottone.button_down.emit()
		pagina.bottone.pressed.emit()
		pagina._process(FINO_AL_TOCCO)
		controlla(p.album.disponibili(NEUTRONI) == 3 and pagina.stato == PaginaDelBanco.Stato.FERMA,
			"appena aperta il bottone non fa niente (animazioni ridotte: %s)" % ridotte)
		_chiudi(ui)
		RisparmioEnergetico.accese.erase(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)


## Con Animazioni ridotte basta un tocco, e due tocchi fanno una ricetta sola.
func prova_con_le_animazioni_ridotte() -> void:
	RisparmioEnergetico.accese.append(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)
	var p := _al_capitolo(3, {NEUTRONI: 6})
	p.albero.livelli["inviluppo_comune"] = 1
	var ui := _apri(p)
	var pagina := _pagina(ui)
	_dice(pagina, ["Tocca per fare la ricetta"], "Con le animazioni ridotte")
	var bottone := pagina.bottone
	bottone.button_down.emit()
	controlla(p.album.disponibili(NEUTRONI) == 6, "il dito che scende non basta")
	bottone.pressed.emit()
	bottone.pressed.emit()
	controlla(p.album.disponibili(NEUTRONI) == 4 and p.banco.fatte_in_questa_run(p) == 1, "un tocco, una ricetta")
	_chiudi(ui)
	RisparmioEnergetico.accese.erase(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)


## La ricetta gia fatta, qui o intanto altrove, non si rifa.
func prova_della_ricetta_gia_fatta() -> void:
	var p := _al_capitolo(3, {NEUTRONI: 6, Compagno.NANA_CO: 2})
	var ui := _apri(p)
	var pagina := _pagina(ui)
	var bottone := pagina.bottone
	# Fatta intanto senza la schermata: il bottone rimasto non spende altre copie, e la schermata si rilegge.
	p.fai_la_ricetta(Banco.KILONOVA)
	bottone.button_down.emit()
	controlla(pagina.stato == PaginaDelBanco.Stato.FERMA and not pagina.is_processing() and pagina.bottone == null,
		"gia fatta, il gesto non comincia")
	pagina._process(FINO_AL_TOCCO)
	controlla(p.album.disponibili(NEUTRONI) == 4, "le copie non si toccano")
	_dice(pagina, ["Fatta in questa run: %s. La prossima nella run dopo." % _v(Banco.KILONOVA), "Fatta in questa run."],
		"Gia fatta,")
	controlla(_scritte(pagina.caselle[Banco.KILONOVA]).contains("fatta")
		and _scritte(pagina.caselle[Banco.IA]).contains("run dopo"), "nella fila: fatta, e le altre alla run dopo")
	controlla(pagina.corpi[0].material != null, "i corpi sono spenti")
	_chiudi(ui)
	# La partita va avanti sotto la schermata aperta: aggiorna() rilegge solo se qualcosa e cambiato.
	p = _al_capitolo(3, {NEUTRONI: 3})
	ui = _apri(p)
	prove.root.add_child(ui)
	pagina = _pagina(ui)
	bottone = pagina.bottone
	ui.aggiorna()
	controlla(pagina.bottone == bottone, "a partita ferma non si rifa niente")
	p.album.copie[NEUTRONI] = 5
	ui.aggiorna()
	_dice(pagina, ["Ne hai 5."], "Arrivate due copie,")
	_chiudi(ui)


## La scena nello stesso posto (R-COS-2126, R-COS-2129), poi cio che e arrivato e "Continua".
func prova_della_scena_e_di_cio_che_arriva() -> void:
	var p := _al_capitolo(3, {NEUTRONI: 3})
	var ui := _apri(p)
	var pagina := _pagina(ui)
	pagina.bottone.button_down.emit()
	pagina._process(FINO_AL_TOCCO)
	controlla(pagina.scena != null and pagina.scena.ricetta == Banco.KILONOVA and not pagina.corpi[0].visible,
		"al posto dei corpi parte la scena della ricetta")
	controlla(not pagina.is_processing() and not _scritte(pagina).contains("Negli album"),
		"durante la scena cio che arriva non si legge ancora")
	pagina.scena._process(FINO_AL_TOCCO * 4.0)
	controlla(pagina.stato == PaginaDelBanco.Stato.FATTA and pagina.scena.finita() and not pagina.scena.is_processing(),
		"finita, la scena resta ferma")
	controlla(pagina.bottone.text == "Continua", "il bottone diventa Continua")
	_dice(pagina, ["Negli album: ", "Consumate: %s ×2." % _v(NEUTRONI), "Nella Tavola: ", "Elementi nuovi: ",
		"Nella run arriva il suo lampo gamma, con l'onda gravitazionale: dura un istante, toccalo.",
		"Fatta in questa run: %s." % _v(Banco.KILONOVA)], "Dopo la kilonova")
	controlla(_scritte(pagina.caselle[Banco.KILONOVA]).contains("fatta")
		and _scritte(pagina.caselle[Banco.IA]).contains("run dopo"), "la fila dice che la ricetta e fatta")
	pagina.bottone.pressed.emit()
	controlla(not ui.finestre.aperta(), "Continua chiude il banco")
	_chiudi(ui)


## Che cosa si legge dopo ogni altra ricetta: le stesse parole della finestra di prima.
func prova_delle_parole_dopo_le_ricette() -> void:
	var copie := {Compagno.NANA_CO: 2, "Buco nero stellare": 25, "Galassia nana satellite": 2}
	for ricetta in [Banco.IA, Banco.BUCO_NERO_CENTRALE, Banco.FUSIONE]:
		var p := _al_capitolo(4, copie)
		var ui := _apri(p)
		var pagina := _pagina(ui)
		pagina.scegli(ricetta)
		pagina.bottone.button_down.emit()
		pagina._process(FINO_AL_TOCCO)
		pagina.scena._process(FINO_AL_TOCCO * 4.0)
		var attese := ["Negli album: ", "Consumate: ", _v(ricetta)]
		if ricetta == Banco.IA:
			attese += ["Nella Tavola: ", "Metallicità totale e spendibile +%d" % Banco.pacchetto_della_ia()]
		elif ricetta == Banco.FUSIONE:
			attese += ["La spinta: tutti i generatori della stella producono ×%s per una run, dalla run che sta per partire."
				% Stile.decimale(Banco.SPINTA)]
		_dice(pagina, attese, "Dopo %s" % ricetta)
		_chiudi(ui)
