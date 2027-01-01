extends "res://prove/base_delle_prove.gd"
## Le finestre del gioco (R-GEN-542, R-GEN-544, R-COS-2408): fogli di roccia dal basso, con i loro bottoni di pietra, la
## X dei fogli della Run e della sua fine, la domanda del prologo (R-GEN-422) e la roccia in fondo alla scheda di una
## voce. Si montano in una finestra grande come il telefono.

const SCHERMO := Vector2i(720, 1600)


func prova_che_una_finestra_sia_un_foglio_di_roccia() -> void:
	var prima := _schermo_del_telefono()
	var finestre := _finestre_nuove()
	var piccola := Stile.testo("Una riga piccola", "TestoPiccolo")
	var titolo := Stile.testo("Il titolo", "Titolo")
	var sezione := Stile.sezione("Una sezione")
	var pietra := BottoneAFacce.pietra("Va bene", BottoneAFacce.Veste.AVORIO)
	finestre.apri([titolo, piccola, sezione], true, 1, [pietra])
	await _aspetta()
	var foglio := finestre._finestra.get_global_rect()
	controlla(foglio.position.x == 0.0 and foglio.size.x == SCHERMO.x and is_equal_approx(foglio.end.y, SCHERMO.y),
		"il foglio va da un bordo all'altro e sta in fondo: %s" % foglio)
	controlla(titolo.get_theme_color("font_color") == Stile.C_INCHIOSTRO, "sul foglio il titolo e chiaro")
	for scritta in [piccola, sezione]:
		controlla(scritta.get_theme_color("font_color") == Stile.C_SOTTO_SULLA_ROCCIA,
			"sul foglio \"%s\" ha il colore delle righe sulla roccia" % scritta.text)
	controlla(finestre.find_child("Chiudi", true, false) == null, "un foglio non ha la X")
	controlla(pietra.get_parent() == finestre._piede and finestre._piede.visible
		and pietra.get_global_rect().end.y <= SCHERMO.y and pietra.get_global_rect().position.y > 0.0,
		"il bottone del piede sta fermo in fondo, nello schermo: %s" % pietra.get_global_rect())
	finestre.chiudi()

	var sola := Stile.testo("Una riga piccola", "TestoPiccolo")
	finestre.apri([Stile.testo("Senza piede", "Titolo"), sola])
	await _aspetta()
	controlla(not finestre._piede.visible, "senza bottoni il piede non prende spazio")
	finestre.free()
	_rimetti_lo_schermo(prima)


## Con un contenuto piu lungo dello schermo scorre il mezzo: il bottone in fondo resta in vista.
func prova_che_il_piede_resti_in_vista_con_un_contenuto_lungo() -> void:
	var prima := _schermo_del_telefono()
	var finestre := _finestre_nuove()
	var righe: Array = [Stile.testo("Il titolo", "Titolo")]
	for i in 60:
		righe.append(Stile.testo("riga %d" % i))
	var pietra := BottoneAFacce.pietra("Continua", BottoneAFacce.Veste.AVORIO)
	finestre.apri(righe, false, 1, [pietra])
	await _aspetta()
	var foglio := finestre._finestra.get_global_rect()
	controlla(foglio.position.y >= 0.0 and pietra.get_global_rect().end.y <= SCHERMO.y
		and finestre._contenuto.size.y > finestre._scorri.size.y,
		"il foglio sta nello schermo (%s), il mezzo scorre e il bottone si vede (%s)" % [foglio, pietra.get_global_rect()])
	# Il piede conta nell'altezza: testa, scorrimento e piede insieme stanno nella parte di schermo di una finestra.
	var alte := finestre._testa.size.y + finestre._scorri.size.y + finestre._piede.size.y
	controlla(alte <= SCHERMO.y * Stile.FINESTRA_ALTA_AL_MASSIMO + 1.0,
		"testa, mezzo e piede stanno nella loro parte dello schermo: %s su %s" % [alte,
			SCHERMO.y * Stile.FINESTRA_ALTA_AL_MASSIMO])
	finestre.free()
	_rimetti_lo_schermo(prima)


func prova_delle_novita_una_versione_aperta_alla_volta() -> void:
	var versioni := []
	for n in [3, 2, 1]:
		var voci := []
		for i in n * 3:
			voci.append("voce %d della versione %d" % [i, n])
		versioni.append({"versione": "1.0.0-alpha.%d" % n, "data": "2026-12-0%d" % n, "voci": voci})
	var prima := _schermo_del_telefono()
	var finestre := _finestre_nuove()
	var ui := Interfaccia.new(Partita.new(), finestre)
	ui.mostra_novita(versioni)
	await _aspetta()
	var elenco := finestre.find_children("*", "VBoxContainer", true, false).filter(
		func(n): return n is ElencoDelleNovita)[0] as ElencoDelleNovita
	var aperte := func(): return elenco.voci.map(func(v): return v.visible)
	controlla(aperte.call() == [true, false, false], "all'apertura e aperta la piu recente: %s" % [aperte.call()])
	controlla(elenco.teste.size() == 3 and String(elenco.teste[1].get_child(0).text).ends_with("2026-12-02"),
		"le versioni chiuse stanno con la loro data")
	var alta := finestre._scorri.size.y
	var cambi := [0]
	elenco.cambiata.connect(func(_testa): cambi[0] += 1)
	elenco.teste[2].pressed.emit()
	await _aspetta()
	controlla(aperte.call() == [false, false, true] and cambi[0] == 1,
		"un tocco ne apre una e chiude le altre: %s" % [aperte.call()])
	controlla(finestre._scorri.size.y < alta, "il foglio si rimisura sulla versione piu corta: %s, era %s"
		% [finestre._scorri.size.y, alta])
	elenco.teste[2].pressed.emit()
	controlla(aperte.call() == [false, false, true] and cambi[0] == 1, "toccata quella aperta non succede niente")
	ui.free()
	finestre.free()
	_rimetti_lo_schermo(prima)


## Con due versioni lunghe, toccare quella sotto chiude quella di sopra: la testa toccata sale, e deve restare in vista.
func prova_che_la_testa_toccata_resti_in_vista() -> void:
	var versioni := []
	for n in [2, 1]:
		var voci := []
		for i in 40:
			voci.append("voce %d della versione %d" % [i, n])
		versioni.append({"versione": "1.0.0-alpha.%d" % n, "data": "2026-12-0%d" % n, "voci": voci})
	var prima := _schermo_del_telefono()
	var finestre := _finestre_nuove()
	var ui := Interfaccia.new(Partita.new(), finestre)
	ui.mostra_novita(versioni)
	await _aspetta()
	var elenco := finestre.find_children("*", "VBoxContainer", true, false).filter(
		func(n): return n is ElencoDelleNovita)[0] as ElencoDelleNovita
	var testa: Button = elenco.teste[1]
	finestre._scorri.ensure_control_visible(testa)
	await _aspetta()
	controlla(finestre._scorri.scroll_vertical > 0, "per arrivare alla seconda versione si e scorso")
	testa.pressed.emit()
	await _aspetta(5)
	var vista := finestre._scorri.get_global_rect()
	var dove := testa.get_global_rect()
	controlla(dove.position.y >= vista.position.y - 1.0 and dove.end.y <= vista.end.y + 1.0,
		"la testa toccata resta in vista: %s in %s" % [dove, vista])
	ui.free()
	finestre.free()
	_rimetti_lo_schermo(prima)


## Un tocco fuori chiude solo le finestre che lo permettono (R-GEN-579): le conferme, i guasti del salvataggio e
## "Mentre eri via" restano.
func prova_del_tocco_fuori_dalla_finestra() -> void:
	var prima := _schermo_del_telefono()
	var p := _partita_con_i_generatori()
	# Fuori dal reset la pagina si chiuderebbe da sola.
	p.al_reset = true
	var finestre := _finestre_nuove()
	var ui := Interfaccia.new(p, finestre)
	prove.root.add_child(ui)
	var che_restano := {
		"Salvataggio rotto": func(): ui.mostra_il_salvataggio_rotto(["user://partita.json.rotto"], false),
		"la partita non si salva": func(): ui.mostra_il_salvataggio_non_riuscito(),
		"partita non importata": func(): ui.mostra_l_importazione_non_riuscita(),
		"sostituire la partita": func():
			ui._conferma_l_importazione({"partita": Partita.new(), "istante": 1.0, "versione": "1.0.0"}),
		"il reset": func(): ui.chiedi_conferma_del_reset(),
		"mentre eri via, con l'avviso": func(): ui.mostra_offline(_con_l_avviso(p.applica_assenza(3600.0)))}
	var che_si_chiudono := {
		"una partita nuova": func(): ui.mostra_il_salvataggio_di_prima("user://partita.json.di-prima"),
		"le novità": func(): ui.mostra_novita(Novita.VERSIONI),
		"le impostazioni": func(): ui.apri_impostazioni(),
		"importa un codice": func(): ui.chiedi_il_codice(),
		"la scheda del generatore": func(): ui.apri_la_scheda(1)}
	for gruppo in [[che_restano, true], [che_si_chiudono, false]]:
		for nome in gruppo[0]:
			gruppo[0][nome].call()
			await _aspetta()
			controlla(finestre.aperta(), "%s: la finestra si apre" % nome)
			await _tocca_fuori(finestre)
			controlla(finestre.aperta() == gruppo[1], "%s: toccando fuori %s" % [nome,
				"resta aperta" if gruppo[1] else "si chiude"])
			finestre.chiudi_tutte()
			await _aspetta()
	ui.free()
	finestre.free()
	_rimetti_lo_schermo(prima)


## L'esito di un'assenza in cui la stella e arrivata alla fine: e il caso che si dice in una finestra (R-COS-2286).
func _con_l_avviso(esito: Dictionary) -> Dictionary:
	esito["avviso_arrivato"] = true
	return esito


## "Sostituisci" manda avanti la partita del codice; il bottone del reset nella conferma lo fa.
func prova_che_le_pietre_del_reset_facciano_cio_che_dicono() -> void:
	var prima := _schermo_del_telefono()
	var p := _partita_con_i_generatori()
	# Fuori dal reset la pagina si chiuderebbe da sola.
	p.al_reset = true
	var finestre := _finestre_nuove()
	var ui := Interfaccia.new(p, finestre)
	var importate := []
	ui.partita_importata.connect(func(nuova: Partita, istante: float): importate.append([nuova, istante]))
	var nuova := Partita.new()
	ui._conferma_l_importazione({"partita": nuova, "istante": 12.0, "versione": "1.0.0"})
	await _aspetta()
	_premi_la_prima_pietra(finestre)
	controlla(importate.size() == 1 and importate[0][0] == nuova and importate[0][1] == 12.0,
		"Sostituisci manda la partita del codice: %s" % [importate])
	controlla(not finestre.aperta(), "Sostituisci chiude la conferma")

	var fini := []
	ui.fine_della_run.connect(func(_contenuto, _dal_vivo, _posa): fini.append(true))
	var run := p.numero_run
	ui.chiedi_conferma_del_reset()
	await _aspetta()
	_premi_la_prima_pietra(finestre)
	controlla(p.numero_run == run + 1 and fini.size() == 1,
		"il bottone del reset fa il reset: run %d, era %d" % [p.numero_run, run])
	controlla(not finestre.aperta(), "il reset chiude la conferma")
	ui.free()
	finestre.free()
	_rimetti_lo_schermo(prima)


## La sagoma di una collegata che manca si legge sulla sua roccia almeno quanto quella di prima si leggeva sul buio.
func prova_che_la_sagoma_di_una_collegata_si_veda_sulla_roccia() -> void:
	var di_prima := _contrasto(Stile.C_SAGOMA_SUL_BUIO, Stile.C_SOPRA_LA_STRADA)
	var sulla_roccia := _contrasto(Stile.C_SAGOMA_SULLE_COLLEGATE, Stile.C_PANNELLO)
	controlla(sulla_roccia >= di_prima, "contrasto %.2f, sul buio era %.2f" % [sulla_roccia, di_prima])
	var p := Partita.new()
	var scheda := SchedaDellaVoce.new(p)
	prove.root.add_child(scheda)
	scheda.mostra_elemento("idrogeno")
	var scure := scheda.find_children("*", "Control", true, false).filter(
		func(n): return n.material is ShaderMaterial and n.material.get_shader_parameter("tinta") == Stile.C_SAGOMA_SULLE_COLLEGATE)
	controlla(not scure.is_empty(), "le collegate che mancano hanno quella sagoma")
	scheda.free()


## "Mentre eri via" (R-COS-2408): una riga per elemento con il numero in grande, niente tabella ne riquadri, niente X, e
## "Continua" fermo in fondo.
func prova_di_mentre_eri_via() -> void:
	var prima := _schermo_del_telefono()
	var p := _partita_con_i_generatori()
	# Fuori dal reset la pagina si chiuderebbe da sola.
	p.al_reset = true
	var finestre := _finestre_nuove()
	var ui := Interfaccia.new(p, finestre)
	var esito := p.applica_assenza(3.0 * 3600.0)
	ui.mostra_offline(esito)
	await _aspetta()
	var scritte := _scritte(finestre)
	var guadagnati := R.elementi_in_ordine().filter(
		func(e): return esito["guadagni"].has(e) and not esito["guadagni"][e].e_zero())
	controlla(not guadagnati.is_empty(), "l'assenza della prova ha guadagni")
	for e in guadagnati:
		var numero := "+%s" % esito["guadagni"][e].testo()
		var trovati := finestre._contenuto.find_children("*", "Control", true, false).filter(
			func(n): return n is TestoConTasselli and n.text == numero and n.theme_type_variation == "NumeroDelDato")
		controlla(not trovati.is_empty() and scritte.contains(Nomi.elemento(e)),
			"la riga di %s ha il numero in grande: %s" % [e, numero])
	controlla(finestre._contenuto.find_children("*", "PanelContainer", true, false).is_empty()
		and not scritte.contains("Guadagnato"), "niente tabella ne riquadri: %s" % scritte)
	controlla(scritte.contains("Assente per") and scritte.contains("contano"), "la frase con il tempo: %s" % scritte)
	controlla(finestre.find_child("Chiudi", true, false) == null, "senza X: si chiude con Continua")
	var sotto := finestre._piede.get_children()
	controlla(sotto.size() == 1 and sotto[0].text == "Continua"
		and sotto[0].get_meta("veste") == BottoneAFacce.Veste.AVORIO, "in fondo c'e la pietra Continua")
	(sotto[0] as Button).pressed.emit()
	controlla(not finestre.aperta(), "Continua chiude")
	ui.free()
	finestre.free()
	_rimetti_lo_schermo(prima)


func prova_dei_bottoni_del_codice_e_delle_conferme() -> void:
	var prima := _schermo_del_telefono()
	var p := _partita_con_i_generatori()
	# Fuori dal reset la pagina si chiuderebbe da sola.
	p.al_reset = true
	var finestre := _finestre_nuove()
	var ui := Interfaccia.new(p, finestre)

	ui.chiedi_il_codice()
	await _aspetta()
	var vesti := finestre._contenuto.find_children("*", "Button", true, false).filter(
		func(b): return b.has_meta("veste")).map(func(b): return [b.text, b.get_meta("veste")])
	controlla(vesti == [["Incolla", BottoneAFacce.Veste.BLU], ["Importa", BottoneAFacce.Veste.AVORIO]],
		"Incolla e Importa sono pietre: %s" % [vesti])
	var ultima := finestre._contenuto.get_child(finestre._contenuto.get_child_count() - 1) as Control
	controlla(ultima.custom_minimum_size.y == Stile.ALTEZZA_LASCIATA_ALLA_TASTIERA,
		"sotto i bottoni resta il posto per la tastiera")
	finestre.chiudi()

	ui._conferma_l_importazione({"partita": Partita.new(), "istante": 1.0, "versione": "1.0.0"})
	await _aspetta()
	_controlla_le_due_pietre(finestre, "Sostituisci", "Annulla", "l'importazione")
	ui.chiedi_conferma_del_reset()
	await _aspetta()
	_controlla_le_due_pietre(finestre, ui.nome_del_reset(), "Continua la run", "il reset")
	p.e_la_run_del_sole = true
	ui.chiedi_conferma_del_reset()
	await _aspetta()
	controlla(_scritte(finestre).contains("Chiudere la run del Sole?"), "la conferma della run del Sole")
	_controlla_le_due_pietre(finestre, ui.nome_del_reset(), "Continua la run", "la run del Sole")
	ui.free()
	finestre.free()
	_rimetti_lo_schermo(prima)


## La scheda del generatore e le Impostazioni sono fogli: le righe piccole prendono il colore della roccia.
func prova_della_scheda_del_generatore_e_delle_impostazioni() -> void:
	var prima := _schermo_del_telefono()
	var p := _partita_con_i_generatori()
	# Fuori dal reset la pagina si chiuderebbe da sola.
	p.al_reset = true
	var finestre := _finestre_nuove()
	var ui := Interfaccia.new(p, finestre)
	prove.root.add_child(ui)
	for apri in [func(): ui.apri_la_scheda(1), func(): ui.apri_impostazioni()]:
		apri.call()
		await _aspetta()
		var piccole := finestre._finestra.find_children("*", "Control", true, false).filter(
			func(n): return n is TestoConTasselli and n.theme_type_variation in ["TestoPiccolo", "Sezione"])
		controlla(not piccole.is_empty() and piccole.all(
			func(n): return n.get_theme_color("font_color") == Stile.C_SOTTO_SULLA_ROCCIA),
			"le %d righe piccole hanno il colore della roccia: %s" % [piccole.size(),
				piccole.map(func(n): return n.text)])
		finestre.chiudi()
		await _aspetta()
	ui.free()
	finestre.free()
	_rimetti_lo_schermo(prima)


## I bottoni di prova della discesa dell'albero sono pietre blu.
func prova_delle_pietre_dei_passaggi() -> void:
	var albero := SchermataAlbero.new(Partita.new())
	var passaggi := albero._bottone_dei_passaggi()
	var prova := ProvaDeiPassaggi.new(albero, null)
	var comandi := prova._comandi()
	for b in [passaggi] + comandi.get_children():
		controlla(b.get_meta("veste", -1) == BottoneAFacce.Veste.BLU, "\"%s\" e una pietra blu" % b.text)
	passaggi.free()
	comandi.free()
	prova.free()
	albero.free()


## La riga "Nell'albero" di Scegli la stella: senza riquadro, tutta da toccare, porta al nodo.
func prova_della_riga_nell_albero() -> void:
	var p := _partita_di_oggi()
	var id: String = Classi.MASSICCIA
	for nodo in MiniaturaDellAlbero.nodi_serviti(id).slice(0, 2):
		p.albero.livelli.erase(nodo)
	var finestre := _finestre_nuove()
	var ui := Interfaccia.new(p, finestre)
	var quanti := MiniaturaDellAlbero.quanti_da_aprire(p, id)
	controlla(quanti > 0, "la stella della prova ha nodi da aprire")
	var riga := SceltaDellaStella._riga_nell_albero(ui, id)
	var scritte := _scritte(riga)
	controlla(scritte.contains("Nell'albero") and scritte.contains("da aprire con questa stella"),
		"la riga dice quanti nodi: %s" % scritte)
	var bottoni := riga.find_children("*", "Button", true, false)
	controlla(bottoni.size() == 1 and bottoni[0].get_theme_stylebox("normal") is StyleBoxEmpty,
		"un solo bottone, senza riquadro")
	var portato := []
	ui.porta_al_nodo.connect(func(nodo: String): portato.append(nodo))
	(bottoni[0] as Button).pressed.emit()
	controlla(portato == [MiniaturaDellAlbero.primo_da_aprire(p, id)], "toccata porta al primo nodo: %s" % [portato])
	riga.free()
	ui.free()
	finestre.free()


## La domanda del prologo (R-GEN-422), nella scena vera su file di prova: un foglio senza X, che non si chiude con un
## tocco fuori, il gesto indietro o Esc, con due pietre in fondo; ognuna risponde una volta, e solo Guardalo fa partire
## il prologo.
func prova_della_domanda_del_prologo() -> void:
	var prima := _schermo_del_telefono()
	# La scena su file di prova la apre e la chiude il file delle prove del salvataggio.
	var aiuti = load("res://prove/prove_del_salvataggio.gd").new(prove)
	for scelta in ["No, grazie", "Guardalo"]:
		aiuti._pulisci()
		var p := Partita.new()
		p.prologo = Prologo.gia_fatto(true)
		Salvataggio.salva_in(aiuti.PERCORSO, p, Time.get_unix_time_from_system())
		var scena: Node = await aiuti._apri_la_scena()
		var finestre: Finestre = scena.finestre
		await _aspetta()
		var foglio := finestre._finestra.get_global_rect()
		var schermo := finestre.get_viewport_rect().size
		controlla(finestre.aperta() and foglio.position.x == 0.0 and foglio.size.x == schermo.x
			and is_equal_approx(foglio.end.y, schermo.y), "la domanda del prologo sta sul foglio: %s" % foglio)
		controlla(finestre.find_child("Chiudi", true, false) == null, "la domanda del prologo non ha la X")
		await _tocca_fuori(finestre)
		controlla(finestre.aperta(), "toccando fuori la domanda resta")
		scena.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		controlla(finestre.aperta(), "il gesto indietro non chiude la domanda")
		aiuti._premi(scena, KEY_ESCAPE)
		controlla(finestre.aperta() and scena.partita.prologo.domanda_da_fare, "Esc non chiude la domanda")
		var pietre := finestre._piede.get_children()
		controlla(pietre.map(func(b): return [b.text, b.get_meta("veste", -1)])
			== [["No, grazie", BottoneAFacce.Veste.BLU], ["Guardalo", BottoneAFacce.Veste.AVORIO]],
			"in fondo No, grazie sopra e Guardalo avorio sotto: %s" % [pietre.map(func(b): return b.text)])
		for b in pietre:
			if b.text == scelta:
				b.pressed.emit()
		controlla(not finestre.aperta() and not scena.partita.prologo.domanda_da_fare,
			"%s chiude la domanda, che non torna" % scelta)
		controlla((scena.prologo_a_schermo != null) == (scelta == "Guardalo"),
			"dopo %s il prologo %s" % [scelta, "si vede" if scelta == "Guardalo" else "non parte"])
		aiuti._chiudi_la_scena(scena)
	_rimetti_lo_schermo(prima)


## Un doppio tocco sul bottone che chiude una finestra non arriva a quella che aspettava in coda: il suo bottone sta nello
## stesso punto, e risponderebbe da solo. Passata l'attesa risponde.
func prova_del_doppio_tocco_tra_due_finestre() -> void:
	var prima := _schermo_del_telefono()
	var finestre := _finestre_nuove()
	var risposte := [0]
	var va_bene := BottoneAFacce.pietra("Va bene", BottoneAFacce.Veste.AVORIO)
	va_bene.pressed.connect(finestre.chiudi)
	var guardalo := BottoneAFacce.pietra("Guardalo", BottoneAFacce.Veste.AVORIO)
	guardalo.pressed.connect(func(): risposte[0] += 1)
	finestre.apri([Stile.testo("Avviso", "Titolo")], false, 1, [va_bene])
	finestre.apri([Stile.testo("Domanda", "Titolo")], false, 1, [guardalo], true)
	await _aspetta(5)
	var dove := va_bene.get_global_rect().get_center()
	_clic_vero(dove)
	await _aspetta(5)
	controlla(guardalo.is_visible_in_tree() and guardalo.get_global_rect().has_point(dove), "il secondo bottone sta dov'era il primo")
	_clic_vero(dove)
	controlla(risposte[0] == 0, "il secondo tocco, subito, non risponde")
	var attesa := Stile.SECONDI_PRIMA_DEL_BOTTONE_DI_PAGINA + 0.05
	await prove.create_timer(attesa).timeout
	_clic_vero(dove)
	controlla(risposte[0] == 1, "dopo l'attesa il bottone risponde")
	# Anche una pagina a tutto schermo, e anche se non era in coda: chi chiude la apre subito dopo.
	finestre.chiudi()
	finestre.apri_la_pagina(func():
		var pagina := Button.new()
		pagina.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		pagina.pressed.connect(func(): risposte[0] += 1)
		return pagina)
	await _aspetta(2)
	_clic_vero(dove)
	controlla(risposte[0] == 1, "nemmeno la pagina risponde subito")
	finestre.indietro()
	controlla(finestre.aperta(), "ne la chiude un secondo gesto indietro")
	await prove.create_timer(attesa).timeout
	_clic_vero(dove)
	controlla(risposte[0] == 2, "poi la pagina risponde")
	finestre.indietro()
	controlla(not finestre.aperta(), "e si chiude")
	controlla(finestre._attesa.dura() and not finestre._attesa._has_point(dove), "se non si apre altro, sotto si tocca subito")
	finestre.free()
	_rimetti_lo_schermo(prima)


## Un tocco vero, che passa da cio che sta sopra.
func _clic_vero(dove: Vector2) -> void:
	for giu in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if giu else 0
		e.pressed = giu
		e.position = dove
		e.global_position = dove
		prove.root.push_input(e, true)


## Ogni scheda dal basso si apre e si chiude allo stesso modo (R-GEN-579): il buio sotto e la maniglia, senza X; la chiudono
## un tocco fuori, la testa tirata giu e il gesto indietro. Tirata di poco torna su. Una domanda non si tira.
func prova_ogni_scheda_si_chiude_allo_stesso_modo() -> void:
	var prima := _schermo_del_telefono()
	var finestre := _finestre_nuove()
	var p := _partita_con_i_generatori()
	p.al_reset = true
	var ui := Interfaccia.new(p, finestre)
	prove.root.add_child(ui)
	var albero := SchermataAlbero.new(p, finestre)
	prove.root.add_child(albero)
	albero.aggiorna()
	var fine := FineDellaRun.new(ui, null)
	prove.root.add_child(fine)
	fine.size = SCHERMO
	fine.stato = FineDellaRun.Stato.FINE
	fine.contenuto = {"tipo": "nube", "tutta": [{"tipo": "testo", "testo": "prova"}]}
	# Sopra tutto, come nel gioco.
	finestre.move_to_front()
	var schede := {"generatore": ui.apri_la_scheda.bind(0), "elementi": ui.apri_l_elenco, "Disco": ui.mostra_la_scheda_del_disco,
		"nodo": albero.apri_la_scheda.bind("idrogeno"), "Tutta la run": fine.apri_il_foglio, "Impostazioni": ui.apri_impostazioni}
	var modi := {
		"un tocco fuori": func(): await _tocca_fuori(finestre),
		"la testa tirata giu": func(): await _tira_la_testa(finestre, Stile.TRASCINAMENTO_CHE_CHIUDE + 5.0),
		"il gesto indietro": finestre.indietro}
	for chi in schede:
		for modo in modi:
			schede[chi].call()
			await _aspetta()
			finestre._attesa.fino_a = 0
			controlla(finestre.aperta() and finestre._velo.visible and finestre._maniglia.visible
				and finestre._finestra.modulate.a == 1.0 and finestre.find_child("Chiudi", true, false) == null,
				"%s: si apre, con il buio e la maniglia, senza X" % chi)
			await modi[modo].call()
			controlla(not finestre.aperta() and not finestre._velo.visible, "%s: %s la chiude" % [chi, modo])
			if finestre.aperta():
				finestre.chiudi()
	ui.apri_l_elenco()
	await _aspetta()
	finestre._attesa.fino_a = 0
	var posto := finestre._finestra.position.y
	await _tira_la_testa(finestre, Stile.TRASCINAMENTO_CHE_CHIUDE / 2.0)
	controlla(finestre.aperta() and is_equal_approx(finestre._finestra.position.y, posto), "tirata di poco torna su")
	finestre.chiudi()
	finestre.apri([Stile.testo("Una domanda", "Titolo")], false, 1, [], true)
	await _aspetta()
	finestre._attesa.fino_a = 0
	await _tira_la_testa(finestre, Stile.TRASCINAMENTO_CHE_CHIUDE + 5.0)
	controlla(finestre.aperta() and not finestre._maniglia.visible, "una domanda non ha la maniglia e non si tira")
	finestre.chiudi()
	for pezzo in [fine, albero, ui, finestre]:
		pezzo.free()
	_rimetti_lo_schermo(prima)


## Il dito vero sul titolo, giu di "quanto" e su: il tocco passa dallo schermo, come sul telefono.
func _tira_la_testa(finestre: Finestre, quanto: float) -> void:
	var titolo := finestre._testa.get_child(0) as Control
	var da := titolo.get_global_rect().position + Vector2(20.0, 20.0)
	for passo in [[true, 0.0], [null, quanto], [false, quanto]]:
		var evento: InputEventMouse
		if passo[0] == null:
			evento = InputEventMouseMotion.new()
			evento.button_mask = MOUSE_BUTTON_MASK_LEFT
		else:
			evento = InputEventMouseButton.new()
			evento.button_index = MOUSE_BUTTON_LEFT
			evento.pressed = passo[0]
		evento.position = da + Vector2(0.0, passo[1])
		evento.global_position = evento.position
		prove.root.push_input(evento)
		await prove.process_frame
	await prove.process_frame


## Con una scheda di dettaglio davanti il gioco va avanti (R-COS-2314); con una domanda aspetta. Le schede della run
## finita si chiudono da sole, e aprirne una non lascia niente in giro.
func prova_il_gioco_sotto_una_scheda() -> void:
	var finestre := _finestre_nuove()
	var p := _partita_con_i_generatori()
	var ui := Interfaccia.new(p, finestre)
	prove.root.add_child(ui)
	await _aspetta()
	ui.apri_l_elenco()
	controlla(finestre.aperta() and not finestre.vuole_il_giocatore(), "sotto l'elenco gli automatismi vanno avanti")
	finestre.chiudi()
	await _aspetta()
	var orfani := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	for i in 3:
		for apri in [ui.apri_l_elenco, ui.apri_la_scheda.bind(0), ui.mostra_la_scheda_del_disco]:
			apri.call()
			apri.call()
			finestre.chiudi()
	await _aspetta()
	controlla(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) <= orfani, "nessun nodo resta senza padre")
	finestre.apri([Stile.testo("Una domanda", "Titolo")])
	controlla(finestre.vuole_il_giocatore(), "con una domanda aspettano")
	finestre.chiudi()
	var fine := FineDellaRun.new(ui, null)
	prove.root.add_child(fine)
	fine.stato = FineDellaRun.Stato.FINE
	fine.contenuto = {"tipo": "nube", "tutta": []}
	fine._t = FineDellaRun.DURATA_DELLA_FINE
	fine.apri_il_foglio()
	controlla(finestre.aperta() and not fine.lascia_partire(), "con Tutta la run aperta la stella nuova aspetta")
	fine._chiudi()
	controlla(not finestre.aperta(), "chiusa la pagina, si chiude anche Tutta la run")
	for pezzo in [fine, ui, finestre]:
		pezzo.free()


## I bottoni della fine stanno in una riga sola, con le scritte dentro (R-COS-2422); la casella "+" apre Tutta la run.
func prova_dei_bottoni_della_fine_in_una_riga() -> void:
	var prima := _schermo_del_telefono()
	var p := _partita_con_i_generatori()
	# Fuori dal reset la pagina si chiuderebbe da sola.
	p.al_reset = true
	var finestre := _finestre_nuove()
	var ui := Interfaccia.new(p, finestre)
	prove.root.add_child(ui)
	for caso in [[720.0, 0, 1], [720.0, 3, 1], [554.0, 0, 1], [554.0, 3, 2]]:
		p.capitolo_aperto = caso[1]
		p.metallicita_spendibile = NumeroGrande.da(9876)
		var fine := FineDellaRun.new(ui, null)
		prove.root.add_child(fine)
		fine.size = Vector2(caso[0], SCHERMO.y)
		fine.visible = true
		fine.contenuto = PaginaDellaFine.dalla_nube(p)
		fine.contenuto["tipo"] = "sole"
		fine.contenuto["tutta"] = [{"tipo": "testo", "testo": "prova"}]
		fine.contenuto["fila"] = PaginaDellaFine.con_l_ultima_casella([], true)
		p.fine_della_run = fine.contenuto
		fine.stato = FineDellaRun.Stato.FINE
		fine._costruisci_la_pagina()
		await _aspetta()
		var righe := fine._bottoni.get_children()
		controlla(righe.size() == caso[2], "%s: righe di bottoni %d" % [caso, righe.size()])
		var tutti: Array = righe.filter(func(b): return b is Button) + righe.back().get_children()
		controlla(tutti.size() == (3 if caso[1] >= 3 else 2), "%s: bottoni %d" % [caso, tutti.size()])
		for b: Button in tutti:
			controlla(FineDellaRun._larghezza_delle_scritte(b) <= b.size.x,
				"%s: la scritta di %s sta nel bottone, %.0f in %.0f" % [caso, b.get_meta("azione"),
				FineDellaRun._larghezza_delle_scritte(b), b.size.x])
		controlla(fine._bottoni.size.x <= caso[0], "%s: i bottoni stanno nello schermo" % [caso])
		(fine._pezzi["fila"].get_child(0) as Button).pressed.emit()
		controlla(finestre.aperta(), "la casella in fondo alla fila apre Tutta la run")
		finestre.chiudi()
		# Il nodo del tronco con la scritta piu lunga.
		for tronco in ["Prendi il 26 e la supernova"] if caso == [720.0, 0, 1] else []:
			var largo := FineDellaRun._larghezza_delle_scritte(fine._bottone({"testo": tronco, "sotto": "costa 1, ne hai 3",
				"veste": "arancio", "azione": "tronco", "pallino": false}))
			var albero := FineDellaRun._larghezza_delle_scritte(fine._bottone({"testo": "Guarda l'albero", "sotto": "",
				"veste": "blu", "azione": "albero", "pallino": false}))
			controlla(largo + albero + 4.0 * Stile.MARGINE_NEL_BOTTONE_DELLA_FINE + Stile.SPAZIO_TRA_I_BOTTONI_DELLA_FINE
				<= fine._bottoni.size.x, "anche con il tronco: %.0f e %.0f" % [largo, albero])
		fine.free()
	ui.free()
	finestre.free()
	_rimetti_lo_schermo(prima)


func _controlla_le_due_pietre(finestre: Finestre, sopra: String, sotto: String, chi: String) -> void:
	var piede := finestre._piede.get_children()
	controlla(piede.size() == 2 and piede[0].text == sopra and piede[1].text == sotto,
		"%s: in fondo \"%s\" sopra e \"%s\" sotto" % [chi, sopra, sotto])
	if piede.size() == 2:
		controlla(piede[0].has_meta("bordo") and piede[0].get_meta("veste") == BottoneAFacce.Veste.BLU
			and piede[1].get_meta("veste") == BottoneAFacce.Veste.AVORIO,
			"%s: la pietra del reset e quella avorio" % chi)
	finestre.chiudi()


## Il tocco sul velo, cioe fuori dalla finestra.
func _tocca_fuori(finestre: Finestre) -> void:
	var tocco := InputEventMouseButton.new()
	tocco.button_index = MOUSE_BUTTON_LEFT
	for giu in [true, false]:
		tocco.pressed = giu
		finestre._velo.gui_input.emit(tocco)
	await prove.process_frame
	await prove.process_frame


func _premi_la_prima_pietra(finestre: Finestre) -> void:
	(finestre._piede.get_child(0) as Button).pressed.emit()


## Il rapporto di contrasto tra due colori, dal piu chiaro al piu scuro, come lo misurano le linee guida del web.
func _contrasto(a: Color, b: Color) -> float:
	var la := a.srgb_to_linear().get_luminance() + 0.05
	var lb := b.srgb_to_linear().get_luminance() + 0.05
	return maxf(la, lb) / minf(la, lb)


func _partita_con_i_generatori() -> Partita:
	var p := Partita.new()
	p.prologo = Prologo.gia_fatto(false)
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	for giro in 5:
		for k in p.generatori():
			p.compra(k, p.quanti_al_massimo(k))
		p.avanza(30.0)
	return p


func _schermo_del_telefono() -> Array:
	var finestra: Window = prove.root
	var prima := [finestra.size, finestra.content_scale_factor]
	finestra.size = SCHERMO
	finestra.content_scale_factor = 1.0
	return prima


func _rimetti_lo_schermo(prima: Array) -> void:
	prove.root.size = prima[0]
	prove.root.content_scale_factor = prima[1]
