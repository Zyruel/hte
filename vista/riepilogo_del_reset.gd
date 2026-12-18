class_name RiepilogoDelReset
extends RefCounted
## Il riepilogo del reset (R-COS-738, R-GEN-312) con i riquadri dei capitoli che si aprono (R-COS-744) e la strada
## verso il prossimo, e la finestra Scegli la stella con il compagno (R-COS-219, R-COS-933). Spostato da
## interfaccia.gd il 2026-11-28 (sessione 9b-6 della scaletta), quando interfaccia.gd stava per superare gli 80 KB
## (R-GEN-365; scelta di design: "Riepilogo a parte", con il motivo "Spazio per i capitoli"): il testo delle funzioni e
## quello di prima, con "ui." davanti a cio che e dell'interfaccia.
##
## Sono funzioni "static", come quelle di riepilogo e ricompense nella logica: non hanno uno stato loro. L'interfaccia
## tiene le funzioni con i nomi di prima (fai_reset, apri_la_scelta), che chiamano queste: principale.gd e le prove
## non cambiano. Da qui si chiamano anche due funzioni dell'interfaccia con il trattino basso davanti
## (_testa_degli_elementi, _riga_elemento): in GDScript il trattino dice "di uso interno", non chiude la funzione, e
## restano nell'interfaccia perche le usa anche l'elenco degli elementi.

const R := preload("res://logica/regole_capitolo_1.gd")


## Il reset e il riepilogo (R-COS-738, R-GEN-312).
static func fai_reset(ui: Interfaccia) -> void:
	var r := ui.partita.fai_reset()
	if r.is_empty():
		return
	# La chiusura della run del Sole ha il suo riepilogo (R-COS-612, capitolo_6.gd).
	if r.get("run_del_sole", false):
		riepilogo_della_run_del_sole(ui, r)
		return
	# Il prodotto della fine vita: il ferro per le massicce, il carbonio per l'intermedia, con quanto e cresciuto
	# il nucleo (A-COS-145, scelta di design del 2026-11-23).
	var fine := "Run %d · %s minuti · %s prodotto: %s" % [r["numero_run"], Stile.decimale(r["minuti"]),
		Nomi.numero(r["elemento_della_fine"]), r["prodotto_della_fine"].testo()]
	if r.has("crescita_del_nucleo"):
		fine += " · nucleo cresciuto del %s%%" % Stile.decimale(r["crescita_del_nucleo"] * 100.0)
	var righe := [Stile.testo(r["nome"], "Titolo"),
		Stile.testo(fine, "TestoPiccolo"),
		Stile.testo("Metallicità guadagnata: +%s" % r["metallicita_guadagnata"].testo()
			+ (", di cui %d dai venti" % int(r["metallicita_dei_venti"]) if r["metallicita_dei_venti"] > 0.0 else "")
			# I metalli trattenuti dell'album Galassia (R-COS-585, R-COS-1312).
			+ (", con i metalli trattenuti ×%s" % Stile.decimale(r["metalli_trattenuti"]) if r.get("metalli_trattenuti", 1.0) > 1.0 else "")),
		Stile.testo("Totale %s → %s · spendibile %s → %s" % [r["totale_prima"].testo(), r["totale_dopo"].testo(),
			r["spendibile_prima"].testo(), r["spendibile_dopo"].testo()])]
	# Nuova stella si fa qui, prima: il riquadro delle prime stelle la accende quando il giocatore prende il tronco.
	var nuova := Stile.bottone("Run del Sole" if ui.partita.e_la_run_del_sole else "Nuova stella")
	# Una run delle prime stelle: come e finita la stella e il tronco pronto da prendere, in un riquadro (prompt 93,
	# R-COS-1677). Finche non e preso Nuova stella e spenta (scelta di design "Nuova stella spenta", motivo "Il tocco non
	# si salta"), e una riga sotto il riquadro dice che cosa prendere.
	if r.get("prima_stella", 0) > 0:
		var prima := Stile.testo("", "TestoPiccolo")
		prima.add_theme_color_override("font_color", SchedaDelNodo.C_MANCA)
		righe.append(riquadro_della_prima_stella(int(r["prima_stella"]), ui, func():
			nuova.disabled = not ui.partita.tronco_da_prendere().is_empty()
			prima.visible = nuova.disabled))
		nuova.disabled = not ui.partita.tronco_da_prendere().is_empty()
		prima.text = "Prima di una stella nuova prendi %s." % SchermataAlbero._nomi_del_tronco(ui.partita.tronco_da_prendere())
		prima.visible = nuova.disabled
		righe.append(prima)
	# Il capitolo che il reset apre, in un riquadro (R-COS-744); poi la strada verso il prossimo (R-COS-738).
	if r.get("capitolo_nuovo", 0) == 2:
		righe.append(riquadro_del_capitolo_2(ui))
	if r.get("capitolo_nuovo", 0) == 3:
		righe.append(riquadro_del_capitolo_3(ui))
	if r.get("capitolo_nuovo", 0) == 4:
		righe.append(riquadro_del_capitolo_4(ui))
	if r.get("capitolo_nuovo", 0) == 5:
		righe.append(riquadro_del_capitolo_5(ui))
	if r.get("capitolo_nuovo", 0) == 6:
		righe.append(riquadro_del_capitolo_6(ui))
	if r.get("capitolo_nuovo", 0) == 7:
		righe.append(riquadro_del_capitolo_7(ui))
	if r.get("capitolo_nuovo", 0) == Finale.CAPITOLO:
		righe.append(riquadro_del_finale(ui))
	if r.has("finale") and not r["finale"].get("si_apre", false):
		var riga_del_finale := riga_dell_orologio(r["finale"])
		if riga_del_finale != "":
			righe.append(Stile.testo(riga_del_finale, "TestoPiccolo"))
	# La run dopo e la run del Sole (R-COS-606): il riepilogo lo dice, e la stella non si sceglie.
	if r.get("prossima_run_del_sole", false):
		righe.append(Stile.testo("La prossima run è la run del Sole: si gioca una volta sola, con la stella di massa intermedia.", "TestoPiccolo"))
	righe.append(Stile.testo(strada_verso_il_prossimo_capitolo(ui, r["totale_dopo"]), "TestoPiccolo"))
	# Dal capitolo 4: dove e andata la stella nel censimento galattico, e la cattura lenta della galassia (R-COS-1312).
	if ui.partita.capitolo() >= 4 and not r.get("censimento", {}).is_empty():
		var c: Dictionary = r["censimento"]
		righe.append(Stile.testo("Censimento galattico: %s masse solari %s %s, da %s a %s." % [Stile.decimale(c["massa"]),
			"alla parte" if c["parte"] == "ammassi_e_alone" else "al", Censimento.PARTI[c["parte"]]["nome"],
			Stile.decimale(c["prima"]), Stile.decimale(c["dopo"])]))
	# Dal capitolo 7: quanto e scorso sulla mappa, su quale filamento, e che cosa si e acceso (sessione 9b-12).
	if r.has("ragnatela"):
		righe.append(Stile.testo(riga_della_ragnatela(r["ragnatela"])))
	# Dal capitolo 5: i pianeti che il disco della run ha fatto nascere, con i due nuclei.
	if r.has("disco"):
		var dd: Dictionary = r["disco"]
		var nati: Array = r.get("pianeti", [])
		righe.append(Stile.testo("Il disco: nuclei di %s e %s masse terrestri. %s" % [SchedaDelDisco._numero(dd["massa_calda"]),
			SchedaDelDisco._numero(dd["massa_fredda"]), ("Pianeti nati: " + ", ".join(nati.map(func(v): return Nomi.voce(v))) + ".")
			if not nati.is_empty() else "Nessun pianeta: un nucleo nasce pianeta al suo primo gradino."]))
	if r.has("galassia"):
		var g: Dictionary = r["galassia"]
		var in_ordine: Array = g.keys()
		in_ordine.sort_custom(func(a, b): return Nomi.protoni(a) < Nomi.protoni(b))
		righe.append(Stile.testo("La galassia: le stelle piccole delle generazioni hanno arricchito il gas. Nella Tavola: "
			+ ", ".join(in_ordine.map(func(e): return "%s +%s" % [Nomi.numero(e), g[e].testo()])) + "."))
	# Dopo la run del Sole: l'eta del Sistema Solare e cio che la pagina fissa ha dato (R-COS-721, scelta di design "Una riga").
	if r.has("decadimento"):
		righe.append(Stile.testo("Il Sistema Solare ha %s. Dal decadimento, nella Tavola: %s." % [eta_in_parole(float(r["eta_della_pagina"])),
			elementi_in_fila(r["decadimento"])]))
	# Il compagno della run e le sue novae (R-COS-563, R-COS-564).
	if r.get("compagno", "") != "":
		var del_compagno := "Il compagno, %s: " % Nomi.voce(r["compagno"])
		if r["compagno"] == Compagno.STELLA_DI_NEUTRONI:
			# La stella di neutroni non fa novae: con la molto massiccia fa la binaria a raggi X (R-COS-262).
			del_compagno += "binaria a raggi X in questa run." if EsplosioniDelCapitolo3.BINARIA in r.get("voci", []) 				else "ha preso gas senza binaria: la binaria a raggi X chiede la stella molto massiccia."
		elif r["novae"] == 0:
			del_compagno += "nessuna nova in questa run."
		else:
			del_compagno += "%s in questa run, %s +%s, +%d %s." % ["una nova" if r["novae"] == 1 else "%d novae" % r["novae"],
				Nomi.numero("litio"), NumeroGrande.da(r["litio_delle_novae"]).testo(), r["novae"],
				"copia" if r["novae"] == 1 else "copie"]
		righe.append(Stile.testo(del_compagno))
	# La ricetta del banco della run, e il pacchetto della Ia che entra con il reset (R-COS-934, banco.gd).
	if r.get("ricetta", "") != "":
		var del_banco := "Al banco in questa run: %s." % Nomi.voce(r["ricetta"])
		if r.get("pacchetto_della_ia", 0) > 0:
			del_banco += " Il suo pacchetto entra ora: metallicità +%d." % r["pacchetto_della_ia"]
		righe.append(Stile.testo(del_banco))
	# La spinta della Fusione con una galassia nana che vale dalla run nuova (R-COS-1323).
	if r.get("spinta_in_attesa", 0) > 0:
		var x := "×" + Stile.decimale(Banco.SPINTA)
		righe.append(Stile.testo("La spinta della Fusione: la prossima run produce %s%s." % [x,
			", e anche quella dopo" if r["spinta_in_attesa"] > 1 else ""]))
	# La nebulosa planetaria (A-COS-145): la nana bianca che resta, gli elementi della cattura lenta della run.
	if r.has("nana_bianca"):
		righe.append(Stile.testo("Resta: %s." % Nomi.voce(r["nana_bianca"])))
		var cattura: Dictionary = r["cattura_lenta"]
		if not cattura.is_empty():
			righe.append(Stile.testo("La cattura lenta ha dato:"))
			righe.append(ui._testa_degli_elementi(["Quantità"]))
			for e in R.elementi_in_ordine():
				if cattura.has(e):
					righe.append(ui._riga_elemento(e, [cattura[e]]))
	# La Supernova magnetorotazionale (R-COS-264, R-COS-568): i suoi elementi, in ordine di protoni come nella Tavola.
	if r.has("elementi_della_magnetorotazionale"):
		var mr: Dictionary = r["elementi_della_magnetorotazionale"]
		var in_ordine: Array = mr.keys()
		in_ordine.sort_custom(func(a, b): return Nomi.protoni(a) < Nomi.protoni(b))
		righe.insert(1, EsplosioneDelBanco.new(EsplosioneDelBanco.MAGNETOROTAZIONALE))
		righe.append(Stile.testo("La stella girava veloce: la supernova magnetorotazionale ha lanciato due getti e lasciato una magnetar. Nella Tavola: "
			+ ", ".join(in_ordine.map(func(e): return "%s +%s" % [Nomi.numero(e), mr[e].testo()])) + "."))
	var esplosione: Dictionary = r["elementi_dell_esplosione"]
	if not esplosione.is_empty():
		righe.append(Stile.testo("Arriva con la nebulosa:" if r.has("nana_bianca") else "Arrivano con l'esplosione:"))
		righe.append(ui._testa_degli_elementi(["Quantità"]))
		for e in R.elementi_in_ordine():
			if esplosione.has(e):
				righe.append(ui._riga_elemento(e, [esplosione[e]]))
	# Cio che le righe della tavola hanno dato in piu, nella run e nell'esplosione (R-COS-771).
	var dalle_righe: Dictionary = r.get("dalle_righe", {})
	if not dalle_righe.is_empty():
		righe.append(Stile.testo("In più dalle righe della tavola:"))
		righe.append(ui._testa_degli_elementi(["In più"]))
		for e in R.elementi_in_ordine():
			if dalle_righe.has(e):
				righe.append(ui._riga_elemento(e, [dalle_righe[e]]))
	var voci: Array = r.get("voci", [])
	if not voci.is_empty():
		# Le voci si separano con il punto e virgola: nei nomi degli isotopi c'e gia la virgola ("6, massa 12").
		# Ogni voce passa da Nomi.voce, che le da il nome descrittivo (R-GEN-150).
		righe.append(Stile.testo("Negli album: " + "; ".join(voci.map(func(v): return Nomi.voce(v))) + "."))
	# Gli achievement arrivati con questo reset, con il loro nome (R-COS-856) e il loro premio (R-COS-548, R-COS-770).
	for a in r.get("achievement", []):
		var premio := ""
		if a.has("metallicita"):
			premio = "+%s di metallicità spendibile" % a["metallicita"].testo()
		elif a.has("passo"):
			# Gli achievement dei tocchi sugli eventi (R-GEN-180): un passo che resta.
			premio = "un passo in più, per sempre, sulla garanzia di " + Nomi.voce(a["evento"])
		elif a.has("idrogeno"):
			premio = "alla run dopo una scorta di %s: %s" % [Nomi.elemento("idrogeno"), a["idrogeno"].testo()]
		elif a.has("copie"):
			premio = "una copia in più di " + "; ".join(a["copie"].map(func(v): return Nomi.voce(v)))
		elif a.has("album"):
			# Un album al 100% (R-COS-1084): il premio e cosmetico e non e ancora deciso (scelta di design della 9b-16).
			premio = "tutte le voci dell'album %s. Il suo premio arriva nel gioco più avanti" % a["album"]
		else:
			var parti := []
			for e in R.elementi_in_ordine():
				if a["scorta"].has(e):
					parti.append("%s: %s" % [Nomi.elemento(e), a["scorta"][e].testo()])
			premio = "alla run dopo una scorta di " + "; ".join(parti)
			if parti.is_empty():
				# La fusione del silicio da solo ferro, che non paga nessun generatore: la scorta e vuota.
				premio = "nessuna scorta, perché " + Nomi.elemento("ferro") + " non paga nessun generatore"
		righe.append(Stile.testo("★ Achievement · %s: %s." % [Nomi.achievement(a["nome"]), premio]))
		# Sotto, la riga di contorno con l'allusione (R-GEN-389, R-COS-1085): piccola e nel colore spento, come
		# nella scheda di una voce. Un achievement senza riga (nessuno, oggi) non ne mostra.
		var contorno: String = TestiDegliAlbum.CONTORNI_DEGLI_ACHIEVEMENT.get(a["nome"], "")
		if contorno != "":
			var riga_di_contorno := Stile.testo(Nomi.nel_testo(contorno), "TestoPiccolo")
			riga_di_contorno.add_theme_color_override("font_color", Stile.C_SPENTO)
			righe.append(riga_di_contorno)
	var albero := Stile.bottone("Spendi nell'albero")
	albero.pressed.connect(func():
		ui.finestre.chiudi()
		ui.spendi_nell_albero.emit())
	nuova.pressed.connect(func():
		ui.finestre.chiudi()
		# Dal capitolo 2 la stella nuova si sceglie (R-COS-219; scelta di design del 2026-11-23).
		if ui.partita.puo_scegliere_la_classe():
			apri_la_scelta(ui)
		ui.aggiorna())
	var bottoni := HBoxContainer.new()
	var del_riepilogo := [albero, nuova]
	# Dal capitolo 3 anche il banco: una ricetta fatta qui e della run nuova (R-COS-934).
	if Banco.aperto(ui.partita):
		var banco := Stile.bottone("Banco")
		banco.pressed.connect(ui.apri_il_banco.bind(true))
		if ui.partita.banco.una_si_puo_fare(ui.partita):
			banco.add_child(Barra._pallino())
		del_riepilogo.insert(1, banco)
	for b in del_riepilogo:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bottoni.add_child(b)
	righe.append(bottoni)
	ui.finestre.apri(righe)
	ui.aggiorna()


## La strada verso il capitolo dopo quello aperto (R-COS-738): nel capitolo 1 la soglia del capitolo 2; nel
## capitolo 2 i tre resti nell'album e la soglia del capitolo 3 (R-COS-254, R-COS-930); nel capitolo 3 la prima
## kilonova e la soglia del capitolo 4 (R-COS-238, R-COS-570), che il prototipo non ha ancora (R-GEN-356).
static func strada_verso_il_prossimo_capitolo(ui: Interfaccia, totale: NumeroGrande) -> String:
	var t := totale.a_float()
	# Dal capitolo 7 la strada verso il finale: tutti i filamenti accesi danno Laniakea (R-COS-242); dopo il Grande
	# Freddo l'orologio resta fermo (R-COS-488).
	if ui.partita.aperto_il_capitolo(7):
		var r := ui.partita.ragnatela
		if ui.partita.finale.grande_freddo:
			return "Il finale: l'orologio è fermo all'era oscura, dopo il Grande Freddo. Il Cosmo resta giocabile, e niente si è perso."
		if ui.partita.finale.aperto:
			return "Il finale: l'orologio è alla decade %d. Il Grande Freddo arriva quando esce dalla decade 100." % ui.partita.finale.decade
		if r.laniakea:
			return "Il finale, l'orologio delle decadi cosmiche: si apre al prossimo reset."
		return "Finale: con tutti i cinque filamenti accesi arriva Laniakea, il nostro bacino. Ne sono accesi %d." % r.filamenti_accesi.size()
	# Dal capitolo 6 la strada verso il capitolo 7 (R-COS-241, R-COS-303): la run del Sole completata e il censimento
	# galattico alla soglia.
	if ui.partita.capitolo() >= 6:
		var sole := "la run del Sole è fatta" if ui.partita.sole_fatto else "prima la run del Sole"
		var nel_censimento := Capitolo7.totale_del_censimento(ui.partita)
		return "Capitolo 7, Oltre la galassia: %s, e il censimento galattico a %s masse solari; ne ha %s." % [sole,
			NumeroGrande.da(Capitolo7.SOGLIA_DEL_CENSIMENTO).testo(), NumeroGrande.da(nel_censimento).testo()]
	# Dal capitolo 5 la strada verso il capitolo 6 (R-COS-284), che il prototipo non ha ancora: 5 delle 7 voci comuni
	# dell'album Pianeti, e uranio e torio nell'album Elementi.
	# I conti (le voci comuni che ci sono, la metallicita che manca, i resti che mancano) li fa la logica (R-GEN-327).
	if ui.partita.capitolo() >= 5:
		return "Capitolo 6, Sistema Solare e Terra: %d delle %d voci comuni dell'album Pianeti (ne hai %d), e %s e %s nella Tavola." % [
			Capitolo6.VOCI_PER_IL_CAPITOLO_6, Capitolo6.VOCI_COMUNI_DEI_PIANETI.size(),
			Capitolo6.voci_comuni_dei_pianeti(ui.partita.album), Nomi.elemento("uranio"), Nomi.elemento("torio")]
	# Dal capitolo 4 la soglia del capitolo 5, la Polvere (R-COS-1311).
	if ui.partita.capitolo() >= 4:
		var alla_polvere := Classi.metallicita_che_manca(Capitolo4.SOGLIA_POLVERE, t)
		var mancano_alla_polvere := ", ne mancano %d" % alla_polvere if alla_polvere > 0 else ""
		return "Capitolo 5, Sistemi planetari: alla metallicità totale %d%s." % [
			int(Capitolo4.SOGLIA_POLVERE), mancano_alla_polvere]
	if ui.partita.capitolo() >= 3:
		var kilonova := "la prima kilonova è fatta" if ui.partita.banco.kilonove_totali > 0 else "con la prima kilonova, al banco"
		return "Capitolo 4, Generazioni e galassia: %s, e alla metallicità totale %d." % [
			kilonova, int(Classi.SOGLIA_DEL_CAPITOLO_4)]
	if ui.partita.capitolo() < 2:
		# Con l'albero degli elementi il capitolo 2 si apre con il nodo della stella molto massiccia (R-COS-1450).
		return "Capitolo 2, Destini stellari: con %s nell'albero, dalla metallicità totale %d." % [
			Nomi.nodo("Stella molto massiccia"), int(Classi.SOGLIA_DEL_CAPITOLO_2)]
	var mancano: Array = Classi.resti_che_mancano(ui.partita.album).map(func(v): return Nomi.voce(v))
	var parti := []
	if not mancano.is_empty():
		parti.append("nell'album mancano " + ", ".join(mancano))
	var al_capitolo_3 := Classi.metallicita_che_manca(Classi.SOGLIA_DEL_CAPITOLO_3, t)
	if al_capitolo_3 > 0:
		parti.append("alla metallicità totale %d ne mancano %d" % [int(Classi.SOGLIA_DEL_CAPITOLO_3), al_capitolo_3])
	if parti.is_empty():
		return "Capitolo 3, Coppie ed esplosioni: la strada è fatta, si apre al prossimo reset."
	return "Capitolo 3, Coppie ed esplosioni: " + "; ".join(parti) + "."


## Il riquadro del capitolo 3 nel riepilogo (R-COS-744, R-COS-941): il posto "compagno" e le novae (R-COS-260), il banco, la
## binaria a raggi X, la Supernova magnetorotazionale e il Lampo gamma e onda gravitazionale (prompt 78, sessione C).
static func riquadro_del_capitolo_3(ui: Interfaccia) -> PanelContainer:
	var p := Stile.riquadro("Capitolo 3: " + Classi.NOMI_DEI_CAPITOLI[3], "si apre", true)
	Stile.riga(p, Nomi.nel_testo("Accanto alla stella c'è un posto per un compagno: un resto dell'album, che prende un decimo del suo idrogeno."), "")
	Stile.riga(p, Nomi.nel_testo("Una nana bianca al posto lo brucia in novae che si ripetono, e non si consuma: ogni nova lascia litio, con una sua copia, e una voce nuova."))
	Stile.riga(p, "Il compagno si sceglie in Scegli la stella, insieme alla stella.")
	Stile.riga(p, "In alto a sinistra della stella c'è il banco: due stelle di neutroni fanno una kilonova, e dalla metallicità totale %d due nane bianche fanno una supernova di tipo Ia. Una ricetta per run." % int(Banco.SOGLIA_DELLA_IA))
	Stile.riga(p, "Una stella di neutroni accanto alla stella molto massiccia le prende gas: è la binaria a raggi X.")
	Stile.riga(p, "Con il nodo Rotazione la stella massiccia può finire, per caso, in una supernova magnetorotazionale, che lascia una magnetar.")
	Stile.riga(p, "Dopo ogni kilonova passa un lampo gamma con la sua onda gravitazionale: dura un istante, toccalo.")
	return p


## Il riquadro del capitolo 4 nel riepilogo (R-COS-744, R-COS-1311): la galassia che le stelle costruiscono, il
## censimento in cima all'album Galassia, le Popolazioni, i metalli trattenuti e la cattura lenta della galassia; il
## banco del capitolo, l'evento e i nodi (sessione 9b-3).
static func riquadro_del_capitolo_4(ui: Interfaccia) -> PanelContainer:
	var p := Stile.riquadro("Capitolo 4: " + Classi.NOMI_DEI_CAPITOLI[4], "si apre", true)
	Stile.riga(p, "Le stelle che muoiono costruiscono la galassia, in tre parti: il Disco lo nutre la stella massiccia, Ammassi e alone la stella di massa intermedia, il Centro la stella molto massiccia.", "")
	Stile.riga(p, "Il censimento galattico le conta dalla prima stella: sta in cima all'album Galassia, che si apre ora, e ogni parte dà le sue voci.")
	Stile.riga(p, "Alle soglie della metallicità totale arrivano le stelle povere e poi quelle ricche di metalli.")
	Stile.riga(p, "Ogni strato dell'album Galassia trattiene più metalli: il reset dà più metallicità.")
	Stile.riga(p, Nomi.nel_testo("A ogni reset di una stella che non è di massa intermedia, le stelle piccole della galassia fanno la loro cattura lenta: stronzio, ittrio, zirconio, bario e piombo nella Tavola."))
	Stile.riga(p, "Al banco: il buco nero centrale, con tanti buchi neri della stella molto massiccia, e la fusione con una piccola galassia, che dà una spinta alla run dopo.")
	Stile.riga(p, "Lontano, sotto la fascia della galassia, passa a volte una piccola galassia in arrivo: dura un istante, toccala. Ogni tocco dà una piccola galassia in orbita, per la fusione.")
	Stile.riga(p, "Nell'albero ci sono i nodi del capitolo 4.")
	return p


## Il riquadro del capitolo 5 nel riepilogo (R-COS-744), come quello del capitolo 4 (R-COS-1311): il disco, le
## zone, il gas, i pianeti al reset, il compagno e l'album Pianeti; dalla sessione 9b-6 la Collisione nel disco di
## detriti e i nodi del capitolo.
static func riquadro_del_capitolo_5(ui: Interfaccia) -> PanelContainer:
	var p := Stile.riquadro("Capitolo 5: " + Classi.NOMI_DEI_CAPITOLI[5], "si apre", true)
	Stile.riga(p, "Quando la stella si accende resta un disco di gas e polvere: la polvere cresce con la metallicità totale.", "")
	Stile.riga(p, "Nel pannello c'è la scheda Disco: la zona calda e la zona fredda si comprano con la polvere, e fanno crescere il nucleo di un pianeta.")
	Stile.riga(p, "Il gas del disco finisce presto: i pianeti di gas crescono solo finché c'è. Attorno alla stella di massa intermedia dura di più.")
	Stile.riga(p, "Al reset ogni zona dà il pianeta del gradino più alto raggiunto dal suo nucleo. L'album Pianeti si apre ora.")
	Stile.riga(p, "Con un resto al posto del compagno il disco fa meno polvere, ma i suoi pianeti girano attorno a due stelle. Ora anche la pulsar e il buco nero possono stare al posto.")
	Stile.riga(p, Nomi.nel_testo("Ogni strato dell'album Pianeti pesa di più ferro, ossigeno, silicio e magnesio nella Tavola."))
	Stile.riga(p, "Quando il gas è finito, sul disco si accende a volte una nube di polvere: è uno scontro nel disco, dura un istante, toccala. Dà polvere e un disco di polvere e ghiaccio.")
	Stile.riga(p, "Nell'albero ci sono i nodi del capitolo 5.")
	return p


## Il riquadro del capitolo 6 nel riepilogo (R-COS-744), come quelli dei capitoli 4 e 5: la run del Sole, la fila dei
## corpi, la Luna, il completamento e i nodi del capitolo (sessione 9b-8).
static func riquadro_del_capitolo_6(ui: Interfaccia) -> PanelContainer:
	var p := Stile.riquadro("Capitolo 6: " + Classi.NOMI_DEI_CAPITOLI[6], "si apre", true)
	Stile.riga(p, "La prossima run è la run del Sole: una run sola, guidata, in cui nasce il nostro sistema. Il Sole si accende e non muore.", "")
	Stile.riga(p, "Conta solo il disco: prima la polvere va alla zona fredda, che costruisce i quattro giganti, poi alla zona calda, che costruisce i pianeti di roccia.")
	Stile.riga(p, "Ogni zona fa i suoi corpi in fila: quando il nucleo arriva alla massa di un corpo, il corpo nasce e il nucleo riparte.")
	Stile.riga(p, "Dopo la Terra, dallo scontro con il pianeta che la precede nasce la Luna. L'album Sistema Solare si apre con il Sole.")
	Stile.riga(p, "Quando il sistema è completo la run si chiude, senza metallicità, e si torna alle stelle di sempre.")
	Stile.riga(p, "Nell'albero ci sono i nodi del capitolo 6: si comprano prima della run del Sole.")
	return p


## Il riquadro del capitolo 7 nel riepilogo (R-COS-744), come quelli dei capitoli 4-6: la mappa, il tocco, i nodi, le
## galassie a disco e il banco (sessione 9b-12).
static func riquadro_del_capitolo_7(ui: Interfaccia) -> PanelContainer:
	var p := Stile.riquadro("Capitolo 7: " + Classi.NOMI_DEI_CAPITOLI[7], "si apre", true)
	Stile.riga(p, "La galassia è piena. Nella barra c'è la Ragnatela: la mappa della materia attorno a noi, già tracciata, debole, dai semi della luce più antica.", "")
	Stile.riga(p, "A ogni reset scorre sulla mappa la massa che la stella porta al censimento galattico. Tocca un filamento: dal reset dopo porta metà del flusso.")
	Stile.riga(p, "I nodi nutriti si accendono, poi i filamenti tra loro; i vuoti si allargano da soli. Il nodo di casa è il nostro gruppo, gli altri possono diventare ammassi.")
	Stile.riga(p, "Lungo i filamenti arrivano galassie a disco: due del nodo di casa, al banco, fanno una galassia ellittica.")
	Stile.riga(p, "Ogni strato dell'album Ragnatela cosmica fa pesare di più ogni stella nel censimento.")
	return p


## Il riquadro del finale nel riepilogo, come quelli dei capitoli: Laniakea apre l'orologio delle decadi cosmiche
## (R-COS-242, R-COS-306), sessione 9b-15.
static func riquadro_del_finale(ui: Interfaccia) -> PanelContainer:
	var p := Stile.riquadro("Finale: " + Classi.NOMI_DEI_CAPITOLI[Finale.CAPITOLO], "si apre", true)
	Stile.riga(p, "Laniakea è completa. Nella barra c'è Futuro: l'orologio delle decadi cosmiche, che porta l'universo da oggi, 10¹⁰ anni, verso il futuro.", "")
	Stile.riga(p, "L'orologio avanza al reset con i decadimenti radioattivi: ogni orologio è un isotopo sempre più lento, e legge il totale del suo elemento nella Tavola.")
	Stile.riga(p, "Le run restano quelle di sempre, e sono loro a farlo avanzare. Dalla decade 11 la mappa della Ragnatela è ferma.")
	return p


## La riga dell'orologio nel riepilogo di un reset in cui e avanzato: le decadi passate e l'orologio di adesso. Vuota
## se non e passata nessuna decade.
static func riga_dell_orologio(f: Dictionary) -> String:
	var passate: Array = f.get("decadi_passate", [])
	if passate.is_empty():
		return ""
	var testo := "L'orologio delle decadi è alla decade %d: l'universo ha %s." % [int(f["decade"]), Finale.eta_della_decade(int(f["decade"]))]
	if f.get("grande_freddo", false):
		testo += " È uscito dalla decade 100: è il Grande Freddo."
	elif String(f["orologio"]) in ["protone", "buco nero"]:
		testo += " Lo misura %s." % ("il protone" if f["orologio"] == "protone" else "l'evaporazione dei buchi neri")
	else:
		testo += " Lo misura %s." % Nomi.nel_testo(String(f["orologio"]))
	return testo


## La riga della mappa nel riepilogo: quanto e scorso, su quale filamento, che cosa si e acceso.
static func riga_della_ragnatela(g: Dictionary) -> String:
	var testo := "La ragnatela: sono scorse %s masse solari" % NumeroGrande.da(float(g["flusso"])).testo()
	if int(g["filamento"]) >= 0:
		testo += ", metà sul filamento %s" % SchermataRagnatela._nome_del_filamento(int(g["filamento"]))
	testo += "."
	var accese: Array = (g["voci"] as Array).filter(func(v): return v in [Ragnatela.GRUPPO_LOCALE, Ragnatela.FILAMENTO,
		Ragnatela.GRANDE_ATTRATTORE, Ragnatela.AMMASSO, Ragnatela.LANIAKEA])
	if not accese.is_empty():
		testo += " Nuovo sulla mappa: %s." % ", ".join(accese.map(func(v): return Nomi.voce(v)))
	return testo


## Gli elementi e le quantita di un dizionario, in ordine di protoni: "radio +0,04, radon +0,02".
static func elementi_in_fila(d: Dictionary) -> String:
	var in_ordine: Array = d.keys()
	in_ordine.sort_custom(func(a, b): return Nomi.protoni(a) < Nomi.protoni(b))
	return ", ".join(in_ordine.map(func(e): return "%s +%s" % [Nomi.numero(e), NumeroGrande.da(d[e]).testo()]))


## L'eta del Sistema Solare in parole: "17,6 milioni di anni", "1,2 miliardi di anni".
static func eta_in_parole(anni: float) -> String:
	if anni >= 1e9:
		return "%s miliardi di anni" % Stile.decimale(anni / 1e9)
	if anni >= 1e6:
		return "%s milioni di anni" % Stile.decimale(anni / 1e6)
	return "%s anni" % Stile.decimale(anni)


## Il riepilogo della chiusura della run del Sole (R-COS-612): la durata, i corpi nati, la galassia, la Vita, e la
## strada verso il capitolo 7. Poi Nuova stella, con la scelta della stella: si torna alle run di sempre.
static func riepilogo_della_run_del_sole(ui: Interfaccia, r: Dictionary) -> void:
	var righe := [Stile.testo("Run del Sole", "Titolo"),
		Stile.testo("Run %d · %s minuti%s" % [r["numero_run"], Stile.decimale(r["minuti"]),
			(" · completata al minuto %s" % Stile.decimale(r["minuti_al_completamento"])) if r["completata"] else ""], "TestoPiccolo"),
		Stile.testo("Il Sistema Solare è nato: resta così, e non si azzera più. La chiusura non dà metallicità.")]
	var corpi: Array = r.get("corpi", [])
	if not corpi.is_empty():
		righe.append(Stile.testo("Negli album: " + "; ".join(corpi.map(func(v): return Nomi.voce(v))) + "."))
	if r.has("galassia"):
		var g: Dictionary = r["galassia"]
		var in_ordine: Array = g.keys()
		in_ordine.sort_custom(func(a, b): return Nomi.protoni(a) < Nomi.protoni(b))
		righe.append(Stile.testo("La galassia: le stelle piccole delle generazioni hanno arricchito il gas. Nella Tavola: "
			+ ", ".join(in_ordine.map(func(e): return "%s +%s" % [Nomi.numero(e), g[e].testo()])) + "."))
	# Le catene di decadimento alla chiusura, e la pagina fissa se la run e andata avanti dopo il completamento (R-COS-720,
	# R-COS-721, scelta di design "Una riga").
	if not r.get("catene", {}).is_empty():
		righe.append(Stile.testo("Le catene di uranio e torio, e il potassio: nella Tavola %s." % elementi_in_fila(r["catene"])))
	if not r.get("decadimento", {}).is_empty():
		righe.append(Stile.testo("Dopo il completamento il Sistema Solare ha %s. Dal decadimento, nella Tavola: %s." % [
			eta_in_parole(float(r["eta_della_pagina"])), elementi_in_fila(r["decadimento"])]))
	if r.get("vita", false):
		righe.append(Stile.testo("Il Sistema Solare e gli elementi della biologia ci sono: qui si aprirebbe la Vita, il mondo dopo il Cosmo. Nel gioco arriva più avanti."))
	righe.append(Stile.testo(strada_verso_il_prossimo_capitolo(ui, r["totale_dopo"]), "TestoPiccolo"))
	var nuova := Stile.bottone("Nuova stella")
	nuova.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nuova.pressed.connect(func():
		ui.finestre.chiudi()
		if ui.partita.puo_scegliere_la_classe():
			apri_la_scelta(ui)
		ui.aggiorna())
	righe.append(nuova)
	ui.finestre.apri(righe)
	ui.aggiorna()


## Il riquadro del capitolo 2 nel riepilogo (R-COS-744): il capitolo e cio che arriva con lui. La nube troppo
## piccola arriva con la terza sessione del prompt 75 (R-GEN-356).
## Il riquadro di una run delle prime stelle, da 1 a 4 (prompt 93): il titolo e il testo di TestiDellAlbero, come il
## riquadro di un capitolo che si apre (R-COS-744). Sotto, il bottone che prende il tronco pronto (R-COS-1677; scelta di
## design "È pronto" e Prendi, motivo "Il gesto e il perché"): al tocco diventa la spunta "Preso", e sotto compare il
## ruolo vero degli elementi presi (R-COS-1711, R-COS-1712). "preso" si chiama dopo il tocco. Senza ui (nelle prove del
## testo) il riquadro non ha il bottone.
static func riquadro_della_prima_stella(stadio: int, ui: Interfaccia = null, preso: Callable = Callable()) -> PanelContainer:
	var t: Dictionary = TestiDellAlbero.RIQUADRI_DELLE_PRIME_STELLE[stadio - 1]
	var p := Stile.riquadro(t["titolo"], "run %d di 4" % stadio, true)
	Stile.riga(p, Nomi.nel_testo(t["testo"]), "")
	if ui == null:
		return p
	var ruoli := []
	for id in AlberoDegliElementi.APERTI_DALLE_PRIME_STELLE[stadio - 1]:
		var ruolo := TestiDellAlbero.nella_stella_dopo(id)
		if ruolo != "":
			ruoli.append(Nomi.nel_testo(ruolo))
	var ruolo := Stile.testo(" ".join(ruoli), "TestoPiccolo")
	var riga := HBoxContainer.new()
	var vuoto := Control.new()
	vuoto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga.add_child(vuoto)
	var da_prendere := not ui.partita.tronco_da_prendere().is_empty()
	var bottone: Button
	if da_prendere:
		bottone = Stile.bottone_a_due_righe(true)
		Stile.scrivi_nel_bottone(bottone, Nomi.nel_testo(t["bottone"]), "gratis")
	else:
		bottone = _preso()
	riga.add_child(bottone)
	p.get_child(0).add_child(riga)
	p.get_child(0).add_child(ruolo)
	ruolo.visible = not da_prendere
	if da_prendere:
		bottone.pressed.connect(func():
			ui.partita.prendi_il_tronco()
			riga.remove_child(bottone)
			bottone.queue_free()
			riga.add_child(_preso())
			ruolo.visible = true
			if preso.is_valid():
				preso.call()
			ui.aggiorna())
	return p


## La spunta verde "Preso", al posto del bottone che ha preso il tronco.
static func _preso() -> Button:
	var fatto := Stile.riquadro_del_bottone(true)
	Stile.scrivi_nel_bottone(fatto, "Preso", "", -1.0)
	fatto.get_meta("sopra").add_theme_color_override("font_color", SchedaDelNodo.C_BASTA)
	return fatto


static func riquadro_del_capitolo_2(ui: Interfaccia) -> PanelContainer:
	var p := Stile.riquadro("Capitolo 2: " + Classi.NOMI_DEI_CAPITOLI[2], "si apre", true)
	Stile.riga(p, "A ogni nuova stella scegli la sua massa: la massa decide come finisce e che cosa lascia.", "")
	Stile.riga(p, "Si apre la stella molto massiccia: uno sprint che lascia un buco nero.")
	Stile.riga(p, "Si apre la stella di massa intermedia: una run lenta che lascia una nana bianca e, con la cattura lenta di neutroni, elementi nuovi.")
	Stile.riga(p, "Tra le stelle da scegliere c'è anche la nube troppo piccola: non si accende, e lascia una nana bruna.")
	return p


# ---------- la scelta della stella (R-COS-219, R-COS-220; scelta di design del 2026-11-23) ----------

## La finestra "Scegli la stella": una carta per classe, in ordine di massa (R-COS-226), con la massa, il
## tipo di run e quanto e durata l'ultima, il finale e che cosa lascia, e se il resto manca nell'album. Il
## bottone di una carta fa la scelta; la run parte con il primo tap sulla nube, come sempre. Sotto, una riga
## bassa per la nube troppo piccola (R-COS-224). Le classi aperte ma non ancora nel prototipo sono spente,
## con "Si apre più avanti" (R-GEN-356). Chiusa senza scegliere (il gesto indietro), resta la classe di prima.
static func apri_la_scelta(ui: Interfaccia) -> void:
	var righe: Array = [Stile.testo("Scegli la stella", "Titolo"),
		Stile.testo("La massa decide come finisce la stella e che cosa lascia.", "TestoPiccolo")]
	for c in Classi.ORDINE:
		# Le classi con il loro nodo dell'albero degli elementi (R-COS-1438).
		if not ui.partita.classe_aperta(c):
			continue
		righe.append(carta_della_classe(ui, c, ui.partita.classe_giocabile(c)))
	# Dal capitolo 3 il compagno, sotto le carte delle classi (R-COS-933).
	if ui.partita.capitolo() >= 3:
		righe.append(Stile.sezione("Compagno"))
		righe.append(scelta_del_compagno(ui))
	if ui.partita.classe_aperta(Classi.NUBE_TROPPO_PICCOLA):
		var nube := Stile.riquadro(Classi.NUBE["nome"],
			"" if ui.partita.classe_giocabile(Classi.NUBE_TROPPO_PICCOLA) else "Si apre più avanti", false)
		Stile.riga(nube, Classi.NUBE["testo"])
		var copie := ui.partita.album.copie_di("Nana bruna")
		Stile.riga(nube, Nomi.voce("Nana bruna") + (": non ancora nell'album" if copie == 0 else ": nell'album ×%d" % copie))
		# La prova si fa prima del primo tap della run nuova; dopo, la run e partita (R-COS-858).
		if ui.partita.puo_provare_la_nube():
			var b := Stile.bottone("Prova questa nube")
			b.pressed.connect(func():
				ui.partita.prova_la_nube()
				ui.finestre.chiudi()
				ui.aggiorna())
			nube.get_child(0).add_child(b)
		righe.append(nube)
	# Ferme in alto: il titolo e il sottotitolo (R-GEN-339).
	ui.finestre.apri(righe, false, 2)


## La nube troppo piccola si e spenta (R-COS-224): una finestra dice che cosa e successo e che cosa e arrivato,
## e riporta a Scegli la stella. La classe resta quella di prima.
static func nube_spenta(ui: Interfaccia) -> void:
	var righe := [Stile.testo(Classi.NUBE["nome"], "Titolo"),
		Stile.testo("Il %s ha brillato per un attimo, ma la nube è troppo piccola: la fusione dell'idrogeno non è partita." % Nomi.voce("Deuterio")),
		Stile.testo("Negli album: %s ×%d. Niente reset e niente metallicità." % [Nomi.voce("Nana bruna"), ui.partita.album.copie_di("Nana bruna")], "TestoPiccolo")]
	var b := Stile.bottone("Scegli la stella")
	b.pressed.connect(func():
		ui.finestre.chiudi()
		apri_la_scelta(ui))
	righe.append(b)
	ui.finestre.apri(righe)
	ui.aggiorna()


static func carta_della_classe(ui: Interfaccia, c: String, giocabile: bool) -> PanelContainer:
	var pr := Classi.profilo(c)
	var p := Stile.riquadro(pr["nome"], "" if giocabile else "Si apre più avanti", giocabile)
	var durata := ""
	if ui.partita.ultime_durate.has(c):
		durata = " · l'ultima: %s min fino all'avviso" % Stile.decimale(ui.partita.ultime_durate[c])
	Stile.riga(p, "Massa: " + pr["masse"] + ".")
	Stile.riga(p, pr["tipo"] + durata)
	Stile.riga(p, Nomi.nel_testo(pr["testo_del_finale"]))
	Stile.riga(p, Nomi.nel_testo(pr["lascia"]))
	var copie := ui.partita.album.copie_di(pr["voce_del_resto"])
	Stile.riga(p, Nomi.voce(pr["voce_del_resto"]) + (": non ancora nell'album" if copie == 0 else ": nell'album ×%d" % copie))
	if giocabile:
		var b := Stile.bottone("Questa stella" if c != ui.partita.classe else "Ancora questa")
		b.pressed.connect(func():
			ui.partita.scegli_classe(c)
			ui.finestre.chiudi()
			ui.aggiorna())
		p.get_child(0).add_child(b)
	return p


## La scelta del compagno in Scegli la stella (R-COS-933): un tassello per Nessuno e uno per ogni resto che al posto fa
## qualcosa, le due nane bianche e la stella di neutroni, con le copie nell'album; sotto, in una riga, che cosa fa
## quello scelto. Un resto senza copie e spento; la stella di neutroni dice "Si apre più avanti" fino alla binaria a
## raggi X (sessione C del prompt 78, R-GEN-356). Il buco nero non c'e: al posto non fa niente (R-COS-940).
static func scelta_del_compagno(ui: Interfaccia) -> PanelContainer:
	var p := Stile.riquadro("Accanto alla stella", "", true)
	var colonna: Container = p.get_child(0)
	var griglia := GridContainer.new()
	griglia.columns = 2
	griglia.add_theme_constant_override("h_separation", 8)
	griglia.add_theme_constant_override("v_separation", 8)
	colonna.add_child(griglia)
	var spiega := Stile.testo("", "TestoPiccolo")
	var bottoni := {}
	var rinfresca := func():
		for resto in bottoni:
			var scelto: bool = ui.partita.compagno.resto == resto
			bottoni[resto][0].button_pressed = scelto
			# Sul fondo chiaro della scelta accesa la scritta e scura (R-GEN-349).
			if scelto:
				bottoni[resto][1].add_theme_color_override("font_color", Stile.C_FONDO)
			elif not bottoni[resto][0].disabled:
				bottoni[resto][1].remove_theme_color_override("font_color")
		spiega.text = Nomi.nel_testo(Compagno.CHE_COSA_FA[ui.partita.compagno.resto])
	for resto in [""] + Compagno.RESTI:
		var b := Stile.bottone("")
		b.theme_type_variation = "BottoneScelta"
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DEL_TASSELLO_DEL_COMPAGNO)
		var t := Stile.testo_nel_bottone(b)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if resto == "":
			t.text = "Nessuno"
		else:
			var copie := ui.partita.album.copie_di(resto)
			var sotto := "non ancora nell'album" if copie == 0 else "×%d" % copie
			if not resto in Compagno.NEL_PROTOTIPO:
				sotto = "Si apre più avanti"
			elif resto in Compagno.DAL_CAPITOLO_5 and ui.partita.capitolo() < 5:
				sotto = "Dal capitolo 5"
			t.text = Nomi.voce(resto) + "\n" + sotto
		b.disabled = resto != "" and not ui.partita.puo_scegliere_il_compagno(resto) and ui.partita.compagno.resto != resto
		if b.disabled:
			t.add_theme_color_override("font_color", Stile.C_SPENTO)
		var scelta: String = resto
		b.pressed.connect(func():
			ui.partita.scegli_compagno(scelta)
			rinfresca.call())
		bottoni[resto] = [b, t]
		griglia.add_child(b)
	colonna.add_child(spiega)
	rinfresca.call()
	return p
