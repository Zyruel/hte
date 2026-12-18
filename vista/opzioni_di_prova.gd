class_name OpzioniDiProva
extends RefCounted
## Le opzioni per le prove a mano, dalla riga di comando dopo "--": portano il gioco al punto da guardare, con il modo
## registrazione di Godot (skill guarda-il-gioco). Stavano in principale._ready, che era lunga circa 370 righe quasi
## tutte di prove; con il prompt 81 sono passate qui, identiche, scelta di design "Si, in un file loro" con il motivo
## "Meno da leggere" (R-GEN-365). principale.gd chiama le funzioni di qui in tre momenti: prima di caricare la
## partita (scala_del_gioco), dopo averla caricata (del_prologo) e quando la scena e costruita (dopo_l_avvio).
## "p" e il nodo principale (principale.gd): le opzioni usano la sua partita, le sue schermate e le sue funzioni.
##
## Le opzioni:
## Per le prove a mano, dalla riga di comando dopo "--": --avanti=MINUTI, --run-giocate=N, --pannelli-aperti,
## --supernova, --prova-conferma, --senza-finestre, --schermata=NOME, --scelto=ELEMENTO, --senza-salvataggio,
## --nodi=ID,ID (livello 1 dei nodi dati; ID:L per il livello L), --assente=ORE (un'assenza di quelle ore, con la finestra dell'offline),
## --a-vuoto=VOCE:N (N tentativi a vuoto di una voce rara, per vedere la sua istruzione esplicita),
## --misura (il contatore del costo della scena acceso, con le misure anche nel terminale),
## --margine-alto=PX (la fascia in alto alta PX, come sotto la fotocamera di un telefono),
## --scala=PER_CENTO (il gioco a quel gradino della scala, 80, 100, 115 o 130, senza salvarlo: R-GEN-348),
## --risparmio=OPZIONE,OPZIONE (quelle opzioni di risparmio energetico accese, senza salvarle: R-GEN-458; i nomi
## sono quelli di logica/risparmio_energetico.gd, per esempio tetto_a_30,sfondi_semplici),
## --impostazioni e --tutte-le-novita (le finestre dell'ingranaggio), --codice, --importa e --conferma-codice (le
## finestre del codice della partita, A-GEN-095),
## --esci-dopo=SECONDI (il gioco si chiude da solo dopo quei secondi, per le misure),
## --evento=NOME:QUOTA:VARIANTE (un evento a schermo adesso, gia a QUOTA della sua corsa, da 0 a 1; NOME e
## l'inizio del nome, "grumo", "berillio", "raggio" o "brillamento"; VARIANTE da 0 a 1 sceglie da dove arriva; con
## ":preso" in fondo l'evento si prende da solo dopo un terzo di secondo, come con un tocco),
## --tocca=raffica|in-tempo (la stella accesa si tocca da sola: un tocco ogni 0,3 secondi, o uno per
## pulsazione quando e in tempo; per guardare i nodi del Tocco),
## --copie=VOCE:N (N copie di una voce degli album, per esempio "Elementi:litio:4"),
## --accendi-dopo=SECONDI (l'innesco si chiude da solo dopo quei secondi: per vedere l'accensione),
## --indietro-dopo=SECONDI (il gesto indietro di Android, finto, dopo quei secondi), --album=NOME e --voce=NOME,
## --gira-dopo=SECONDI (l'immagine della scheda aperta fa il suo giro, come al tocco),
## --tocchi=NOME:N (N tocchi gia fatti su un evento, per vedere arrivare un achievement degli eventi; NOME
## come in --evento), --supernova-dopo=SECONDI (il reset con il suo riepilogo, dopo quei secondi),
## --totale=N (metallicita totale e spendibile N: con 40 il capitolo 2), --classe=CLASSE (la classe della run:
## massiccia, molto_massiccia o intermedia), --scelta (la finestra "Scegli la stella"), --nube=SECONDI (la nube
## troppo piccola, compressa per quei secondi; dopo --totale=40). In --evento anche "brillamento".
## --compagno=NOME (il resto al posto "compagno", con il capitolo 3 gia aperto: per esempio "Nana bianca di carbonio e
## ossigeno"; il capitolo 3 si apre con --totale=40, le copie dei tre resti e --run-giocate=1), --scegli-classe=CLASSE
## (la classe scelta come con il bottone della finestra, che puo rimandare il compagno a Nessuno), --scorri=PIXEL (la
## finestra aperta scorsa in giu di tanti pixel, per guardarne il fondo), --scorri-schermata=PIXEL (lo stesso per la
## schermata della barra che si vede, per esempio il fondo della Tavola).
## --banco (la finestra del banco delle ricette), --ricetta=NOME:SECONDI (la ricetta fatta con Fai dopo quei secondi,
## "ia", "kilonova", "buco" o "fusione", con la sua scena; servono le copie, per esempio --copie=Stella di neutroni:2),
## --kilonove=N (N kilonove gia fatte: la prossima apre il gruppo N + 1), --lampi=N (N Lampi gamma e onda
## gravitazionale in attesa: compaiono dal primo tocco della run; con --evento=lampo uno e gia a schermo).
## --livelli=ELEMENTO:L,ELEMENTO:L (gli elementi della Tavola a quei livelli, come le prove delle righe del capitolo 3:
## per guardare le righe accese; prompt 81), --scorri-elementi=PIXEL (l'elenco degli elementi aperto, con
## --pannelli-aperti, scorso in giu di tanti pixel).
## Il capitolo 4: --capitolo-4 (i capitoli 3 e 4 gia aperti, con la prima kilonova), --censimento=D:A:C (i contatori
## del censimento galattico, Disco, Ammassi e alone e Centro, in masse solari); le voci dell'album Galassia con --copie.
## --spinta=1|2 (la spinta della Fusione con una galassia nana in questa run, con 2 anche nella prossima); in --evento
## anche "galassia", la Galassia nana in arrivo, con --evento-dopo=SECONDI prima, perche vuole la stella accesa.
## La scheda del generatore: --scheda-generatore=K:SECONDI (la scheda del generatore K aperta dopo quei secondi, 0
## l'accrescimento, 7 la cattura lenta; R-COS-1377), --cno=L (il Ciclo CNO al livello L, per i simboli e la scheda).
## Il capitolo 5: --capitolo-5 (i capitoli 3, 4 e 5 gia aperti, con la prima kilonova; il disco c'e dalla prossima
## accensione), --disco=C:F:SECONDI (dopo quei secondi, a stella accesa, la zona calda al livello C e la fredda al livello
## F), --scheda-disco (la scheda Disco del pannello aperta), --gas-finito=SECONDI (dopo quei secondi, a stella accesa, il
## gas del disco finito: compare la Collisione nel disco di detriti); in --evento anche "collisione", la Collisione nel
## disco di detriti, con --evento-dopo=SECONDI dopo --gas-finito, perche vuole il gas finito.
## Il capitolo 6: --run-del-sole (i capitoli 3, 4, 5 e 6 aperti, e la run di adesso e la run del Sole, con la stella
## intermedia), --sole=FASE:SECONDI (dopo quei secondi, a Sole acceso, la run del Sole portata avanti con polvere e
## livelli regalati: "giove" con Giove che cresce, "giganti" con i giganti e la fila fredda fatti, "completata" con il
## sistema completo), --chiudi-il-sole=SECONDI (dopo quei secondi la chiusura, con il suo riepilogo),
## --elementi-del-sole (plutonio, uranio, torio, potassio e cloro nella Tavola come all'inizio della run del Sole del
## frettoloso del simulatore: per vedere le catene alla chiusura), --pagina-fissa=ANNI (la run del Sole gia chiusa, con
## la pagina fissa di quegli elementi e il Sistema Solare a quell'eta: il prossimo reset ha la riga del decadimento),
## Il capitolo 7: --ragnatela=RESET:FILAMENTO:FLUSSO (i capitoli 3-7 aperti, la run del Sole fatta, e sulla mappa RESET
## reset gia scorsi con FLUSSO masse solari ciascuno e il filamento FILAMENTO toccato, da 0 a 4, -1 senza tocco: le voci
## vanno nell'album), --nodo-ragnatela=NODO (la scheda di quel nodo aperta, "casa", "vicino", "lontano", "convergenza").
## L'albero degli elementi (prompt 92): --al-reset (la partita come dal riepilogo del reset, dove i nodi si comprano),
## --nodo-albero=ID (la scheda di quel nodo dell'albero aperta, con --schermata=Albero).
## --zoom-albero=Z (la mappa dell'albero a quello zoom, attorno al suo centro). --albero-3d=GRADI (la galassia
## guardata da GRADI sul suo piano, al posto dei 45 di serie; 0 la mappa piatta, con i nodi in 2D), --tutto-l-albero (tutti i nodi
## dell'albero al livello 1, per misurare la mappa piena). Il prompt 103: --moto=MODO (ondeggia, gira o galleggia, i modi
## del moto dei solidi), --punto=FORMA (velato, filo o punto, la forma del nodo da scoprire), --anima-albero=SECONDI
## (dopo quei secondi la mappa rifa l'animazione dell'apertura di un nodo, come il bottone Anima). --stella-morbida=si|no|superficie|nube (la stella in
## sezione e la nube nel carattere Morbido, come di serie, o scabre con "no", o Morbido solo una delle due: per
## confrontare con le forme di prima del prompt 104).
## Il finale: --finale=DECADE (i capitoli 3-7 aperti, Laniakea, e l'orologio delle decadi portato a quella decade con i
## conti della logica, con totali regalati agli elementi degli orologi: per Futuro; sessione 9b-15), --pagina=NOME (la
## pagina dell'orologio con quel nome, a tutto schermo, per esempio "L'era degenere", o "Il Grande Freddo" per la pagina
## finale). Con --finale=101 l'orologio arriva al Grande Freddo, e il suo momento comincia da solo; --grande-freddo-visto
## lo da per gia visto, per guardare il Cosmo dopo (sessione 9b-16).
## --dopo-il-sole (la run del Sole gia chiusa, con le sue voci comuni nell'album: per lo Sciame di meteore, che in
## --evento si chiama "sciame", con --evento-dopo=SECONDI dopo --accendi-dopo, perche vuole la stella accesa).
## Il prologo (R-GEN-418 - R-GEN-426): una partita nuova comincia da li. --senza-prologo (il prologo gia fatto, per
## le prove a mano della Run: serve con --senza-salvataggio), --prologo=PASSO (il prologo dall'inizio di quel passo,
## da 0 a 5), --prologo-da-solo (il dito tiene premuto da solo e tocca a barra piena dopo un secondo e mezzo, per
## guardare tutto il prologo con il modo registrazione), --domanda-del-prologo (la partita salvata come da una
## versione senza prologo: la finestra che chiede se guardarlo), --guardalo (con --domanda-del-prologo: il bottone
## Guardalo, come toccato).


## Prima di caricare la partita: --senza-salvataggio la cancella, --margine-alto simula la fotocamera del telefono, e
## --scala sceglie il gradino della scala (R-GEN-348) senza toccare quello salvato. Restituisce la scala da usare.
static func scala_del_gioco(salvata: int) -> int:
	if "--senza-salvataggio" in OS.get_cmdline_user_args():
		Salvataggio.cancella()
	var scala := salvata
	for argomento in OS.get_cmdline_user_args():
		if argomento.begins_with("--margine-alto="):
			Stile.margine_forzato = float(argomento.get_slice("=", 1))
		if argomento.begins_with("--scala="):
			scala = int(argomento.get_slice("=", 1))
		if argomento.begins_with("--albero-3d="):
			AlberoDisegnato.alto_in_3d = float(argomento.get_slice("=", 1))
		if argomento.begins_with("--moto="):
			SolidiDellAlbero.modo_del_moto = argomento.get_slice("=", 1)
		if argomento.begins_with("--punto="):
			SolidiDellAlbero.forma_del_punto = argomento.get_slice("=", 1)
		if argomento.begins_with("--stella-morbida="):
			var quali := argomento.get_slice("=", 1)
			Stella.superficie_morbida = quali in ["si", "superficie"]
			Stella.nube_morbida = quali in ["si", "nube"]
	return scala


## --risparmio accende le opzioni di risparmio energetico dette (R-GEN-458) senza toccare il file dove sono salvate.
## principale.gd la chiama dopo RisparmioEnergetico.carica() e prima di metterle in pratica.
static func del_risparmio() -> void:
	for argomento in OS.get_cmdline_user_args():
		if argomento.begins_with("--risparmio="):
			RisparmioEnergetico.accese = RisparmioEnergetico.leggi(argomento.get_slice("=", 1).replace(",", "\n"))


## Le opzioni del prologo, subito dopo aver caricato la partita: decidono da dove parte il gioco.
static func del_prologo(p) -> void:
	for argomento in OS.get_cmdline_user_args():
		if argomento == "--senza-prologo":
			p.partita.prologo = Prologo.gia_fatto(false)
		if argomento == "--domanda-del-prologo":
			p.partita.prologo = Prologo.gia_fatto(true)
		if argomento.begins_with("--prologo="):
			p.partita.prologo = Prologo.new()
			p.partita.prologo.passo = clampi(int(argomento.get_slice("=", 1)), 0, Prologo.PASSI.size() - 1)
		if argomento == "--prologo-da-solo":
			p._prologo_da_solo = true


## Le altre opzioni, quando la scena e costruita. Per le prove a mano: lanciato con "-- --avanti=MINUTI" il gioco parte
## con quei minuti di run gia giocati, comprando il massimo a ogni secondo. La partita salvata non si tocca finche non
## si salva.
static func dopo_l_avvio(p) -> void:
	# Dopo quanti secondi compare l'evento di --evento (--evento-dopo, prima di --evento).
	var evento_dopo := 0.0
	for argomento in OS.get_cmdline_user_args():
		if argomento.begins_with("--avanti="):
			p._gioca_da_solo(float(argomento.get_slice("=", 1)) * 60.0)
		if argomento == "--pannelli-aperti":
			p.interfaccia.apri_pannelli()
		if argomento == "--supernova":
			p.interfaccia.fai_reset()
		if argomento.begins_with("--run-giocate="):
			# Gioca da solo N run intere, fino alla fine vita, con il reset senza riepilogo.
			for i in int(argomento.get_slice("=", 1)):
				p._gioca_da_solo(16.0 * 60.0)
				p.partita.fai_reset()
			p.interfaccia.aggiorna()
		if argomento.begins_with("--nodi="):
			for id in argomento.get_slice("=", 1).split(","):
				p.partita.albero.livelli[id.get_slice(":", 0)] = int(id.get_slice(":", 1)) if ":" in id else 1
			p.partita._nuova_run()
		if argomento == "--tutto-l-albero":
			# Tutti i nodi dell'albero al livello 1: l'albero pieno, per misurare la mappa con tutti i nodi (prompt 102).
			for n in Albero.NODI_DELL_ALBERO:
				p.partita.albero.livelli[n["id"]] = 1
			p.partita._nuova_run()
		if argomento.begins_with("--a-vuoto="):
			var coppia := argomento.get_slice("=", 1)
			p.partita.album.falliti[coppia.get_slice(":", 0)] = int(coppia.get_slice(":", 1))
		if argomento.begins_with("--assente="):
			p.finestre.chiudi_tutte()
			p.interfaccia.mostra_offline(p.partita.applica_assenza(float(argomento.get_slice("=", 1)) * 3600.0))
		if argomento == "--prova-conferma":
			# Il bottone piccolo del reset, poi Supernova nella conferma: deve restare il riepilogo.
			p.interfaccia.chiedi_conferma_del_reset()
			p.interfaccia.supernova_dalla_conferma()
		if argomento.begins_with("--evento-dopo="):
			evento_dopo = float(argomento.get_slice("=", 1))
		if argomento.begins_with("--esci-dopo="):
			p.get_tree().create_timer(float(argomento.get_slice("=", 1))).timeout.connect(p.get_tree().quit)
		if argomento.begins_with("--evento="):
			var parti := argomento.get_slice("=", 1).split(":")
			# Con --evento-dopo l'evento compare dopo quei secondi: la Galassia nana vuole la stella accesa.
			if evento_dopo > 0.0:
				p.get_tree().create_timer(evento_dopo).timeout.connect(func(): p._metti_l_evento(parti))
			else:
				p._metti_l_evento(parti)
		if argomento.begins_with("--totale="):
			# La metallicita totale (e spendibile) data: per guardare il capitolo 2 senza giocarci fino.
			p.partita.metallicita_totale = NumeroGrande.da(float(argomento.get_slice("=", 1)))
			p.partita.metallicita_spendibile = NumeroGrande.da(float(argomento.get_slice("=", 1)))
		if argomento.begins_with("--classe="):
			# La classe della run, scelta come dalla finestra (prima del primo tap).
			p.partita.classe = argomento.get_slice("=", 1)
			p.partita._nuova_run()
		if argomento.begins_with("--compagno="):
			p.partita.scegli_compagno(argomento.get_slice("=", 1))
			p.interfaccia.aggiorna()
		if argomento.begins_with("--scegli-classe="):
			# La classe scelta come con il bottone "Questa stella": a differenza di --classe passa da scegli_classe,
			# che con un'altra classe rimanda a Nessuno la stella di neutroni al posto (R-COS-951).
			p.partita.scegli_classe(argomento.get_slice("=", 1))
			p.interfaccia.aggiorna()
		if argomento == "--scelta":
			p.interfaccia.apri_la_scelta()
		if argomento == "--banco":
			p.interfaccia.apri_il_banco()
		if argomento.begins_with("--livelli="):
			# Gli elementi della Tavola a quei livelli, con i totali appena sopra la soglia del livello L, L x L volte la
			# soglia (R-GEN-242), come _partita delle prove delle righe del capitolo 3; litio, berillio e boro in copie.
			# Per guardare le righe della Tavola accese (prompt 81: il rodio della riga del rutenio nel pannello).
			for coppia in argomento.get_slice("=", 1).split(","):
				var elemento := coppia.get_slice(":", 0)
				var l := int(coppia.get_slice(":", 1))
				if Tavola.in_copie(elemento):
					p.partita.album.copie["Elementi:" + elemento] = int(DatiDegliAlbum.COPIE_PER_LO_STRATO_2) * l * l
				else:
					p.partita.elementi_totali[elemento] = NumeroGrande.da(Tavola.soglia(elemento) * l * l * 1.0001)
			p.partita.aggiorna_righe()
		if argomento.begins_with("--kilonove="):
			p.partita.banco.kilonove_totali = int(argomento.get_slice("=", 1))
		if argomento == "--capitolo-4":
			# Il capitolo 4 gia aperto, con il capitolo 3 e la prima kilonova (R-COS-1304): per le prove a mano.
			p.partita.apri_il_capitolo(3)
			p.partita.apri_il_capitolo(4)
			p.partita.banco.kilonove_totali = maxi(p.partita.banco.kilonove_totali, 1)
		if argomento == "--capitolo-5":
			# Il capitolo 5 gia aperto, con i capitoli 3 e 4 e la prima kilonova (R-COS-239): per le prove a mano.
			p.partita.apri_il_capitolo(3)
			p.partita.apri_il_capitolo(4)
			p.partita.apri_il_capitolo(5)
			p.partita.banco.kilonove_totali = maxi(p.partita.banco.kilonove_totali, 1)
		if argomento.begins_with("--disco="):
			var parti_del_disco := argomento.get_slice("=", 1).split(":")
			p.get_tree().create_timer(float(parti_del_disco[2]) if parti_del_disco.size() > 2 else 1.0).timeout.connect(func():
				p.partita.disco.livelli[Disco.CALDA] = int(parti_del_disco[0])
				p.partita.disco.livelli[Disco.FREDDA] = int(parti_del_disco[1]) if parti_del_disco.size() > 1 else 0
				p.interfaccia.aggiorna())
		if argomento.begins_with("--gas-finito="):
			p.get_tree().create_timer(float(argomento.get_slice("=", 1))).timeout.connect(func():
				p.partita.disco.avanza(p.partita.disco.gas_che_resta() + 0.01)
				p.interfaccia.aggiorna())
		if argomento == "--run-del-sole":
			# La run del Sole come dopo il reset che apre il capitolo 6 (R-COS-606): per le prove a mano.
			p.partita.apri_il_capitolo(3)
			p.partita.apri_il_capitolo(4)
			p.partita.apri_il_capitolo(5)
			p.partita.apri_il_capitolo(6)
			p.partita.banco.kilonove_totali = maxi(p.partita.banco.kilonove_totali, 1)
			p.partita.e_la_run_del_sole = true
			p.partita.classe_prima_del_sole = p.partita.classe
			p.partita.classe = Classi.INTERMEDIA
			p.partita._nuova_run()
		if argomento == "--elementi-del-sole":
			# Le teste delle catene come all'inizio della run del Sole del frettoloso a sessioni del simulatore (sessione 9b-9).
			var teste := {"plutonio": 0.1217, "uranio": 23.04, "torio": 41.61, "potassio": 2726.5, "cloro": 40.0}
			for e in teste:
				p.partita.elementi_totali[e] = NumeroGrande.da(teste[e])
			p.partita.aggiorna_righe()
		if argomento.begins_with("--pagina-fissa="):
			# La run del Sole gia chiusa, con la scorta della pagina fissa e l'eta data: per le prove a mano del decadimento.
			p.partita.apri_il_capitolo(3)
			p.partita.apri_il_capitolo(4)
			p.partita.apri_il_capitolo(5)
			p.partita.apri_il_capitolo(6)
			p.partita.banco.kilonove_totali = maxi(p.partita.banco.kilonove_totali, 1)
			p.partita.sole_fatto = true
			p.partita.pagina_fissa = PaginaFissa.scorta(p.partita.elementi_totali)
			p.partita.eta_della_pagina = float(argomento.get_slice("=", 1))
			p.partita.aggiorna_righe()
		if argomento == "--dopo-il-sole":
			# La run del Sole gia chiusa, con le sue voci comuni nell'album, la Terra e i quattro giganti compresi: nelle run
			# dopo compare lo Sciame di meteore (R-COS-914). Per le prove a mano, con --evento=sciame e --evento-dopo.
			p.partita.apri_il_capitolo(3)
			p.partita.apri_il_capitolo(4)
			p.partita.apri_il_capitolo(5)
			p.partita.apri_il_capitolo(6)
			p.partita.banco.kilonove_totali = maxi(p.partita.banco.kilonove_totali, 1)
			p.partita.sole_fatto = true
			for voce in Capitolo6.VOCI_DELLA_VITA:
				if p.partita.album.copie_di(voce) == 0:
					p.partita.album.aggiungi_copia(voce)
		if argomento.begins_with("--sole="):
			var parti_del_sole := argomento.get_slice("=", 1).split(":")
			p.get_tree().create_timer(float(parti_del_sole[1]) if parti_del_sole.size() > 1 else 1.0).timeout.connect(func():
				var s: RunDelSole = p.partita.run_del_sole
				s.polvere_prodotta[RunDelSole.FREDDA] += 1.0e7
				s.compra(RunDelSole.FREDDA, 30)
				p.partita.avanza(60.0 if parti_del_sole[0] == "giove" else 160.0)
				if parti_del_sole[0] == "completata":
					s.polvere_prodotta[RunDelSole.CALDA] += 1.0e7
					s.compra(RunDelSole.CALDA, 20)
					p.partita.avanza(5.0)
				p.interfaccia.aggiorna())
		if argomento.begins_with("--chiudi-il-sole="):
			p.get_tree().create_timer(float(argomento.get_slice("=", 1))).timeout.connect(func():
				p.finestre.chiudi_tutte()
				p.interfaccia.fai_reset())
		if argomento.begins_with("--scheda-generatore="):
			# La scheda del generatore K, dopo quei secondi (R-COS-1377): K:SECONDI, 0 l'accrescimento, 7 la cattura lenta.
			var k := int(argomento.get_slice("=", 1).get_slice(":", 0))
			var dopo := float(argomento.get_slice(":", 1)) if ":" in argomento else 0.5
			p.get_tree().create_timer(dopo).timeout.connect(func(): p.interfaccia.apri_la_scheda(k))
		if argomento.begins_with("--cno="):
			# Il Ciclo CNO a quel livello, per guardare i simboli e la scheda (R-COS-1380).
			p.partita.albero.livelli["cno"] = int(argomento.get_slice("=", 1))
		if argomento == "--scheda-disco":
			p.interfaccia.mostra_la_scheda_del_disco()
		if argomento.begins_with("--censimento="):
			# I contatori del censimento galattico, Disco:Ammassi e alone:Centro, in masse solari (R-COS-274).
			var masse := argomento.get_slice("=", 1).split(":")
			for k in mini(masse.size(), 3):
				p.partita.censimento.contatori[Censimento.PARTI.keys()[k]] = float(masse[k])
		if argomento.begins_with("--spinta="):
			# La spinta della Fusione nella run: 1 per questa run, 2 anche per la prossima (R-COS-916, R-COS-1382).
			# La run la prende al primo tocco, come dopo una Fusione fatta dal riepilogo.
			p.partita.banco.spinta_in_attesa = int(argomento.get_slice("=", 1))
		if argomento.begins_with("--lampi="):
			p.partita.banco.lampi_in_attesa = int(argomento.get_slice("=", 1))
		if argomento.begins_with("--ricetta="):
			# La ricetta come con il bottone Fai della finestra del banco, dopo quei secondi.
			var quale: String = {"ia": Banco.IA, "kilonova": Banco.KILONOVA, "buco": Banco.BUCO_NERO_CENTRALE,
				"fusione": Banco.FUSIONE}.get(argomento.get_slice("=", 1).get_slice(":", 0), Banco.KILONOVA)
			var dopo := float(argomento.get_slice(":", 1)) if ":" in argomento else 0.5
			p.get_tree().create_timer(dopo).timeout.connect(func():
				var esito: Dictionary = p.partita.fai_la_ricetta(quale)
				if not esito.is_empty():
					p.finestre.chiudi_tutte()
					FinestraDelBanco._mostra_l_esplosione(esito, p.finestre)
				p.interfaccia.aggiorna())
		if argomento.begins_with("--scorri="):
			# La finestra aperta scorsa di tanti pixel, dopo un attimo: per guardarne il fondo.
			var pixel := int(argomento.get_slice("=", 1))
			p.get_tree().create_timer(0.2).timeout.connect(func(): p.finestre._scorri.scroll_vertical = pixel)
		if argomento.begins_with("--scorri-elementi="):
			# L'elenco degli elementi aperto (con --pannelli-aperti) scorso di tanti pixel, dopo un attimo: per guardare
			# gli elementi piu pesanti, in fondo (prompt 81).
			var di_pixel := int(argomento.get_slice("=", 1))
			p.get_tree().create_timer(0.3).timeout.connect(func(): p.interfaccia._scorri_elementi.scroll_vertical = di_pixel)
		if argomento.begins_with("--scorri-schermata="):
			# La schermata che si vede scorsa di tanti pixel, dopo un attimo (dopo --schermata).
			var di_quanto := int(argomento.get_slice("=", 1))
			p.get_tree().create_timer(0.3).timeout.connect(func():
				for s in p.schermate.values():
					if s.visible:
						s._scorri.scroll_vertical = di_quanto)
		if argomento.begins_with("--nube="):
			# La nube troppo piccola, gia compressa per quei secondi a tenere premuto (con 10 parte il bagliore).
			p.partita.prova_la_nube()
			p.partita.tieni_premuto(float(argomento.get_slice("=", 1)))
		if argomento == "--impostazioni":
			p.interfaccia._apri_impostazioni()
		if argomento == "--tutte-le-novita":
			p.interfaccia._mostra_tutte_le_novita()
		# Il codice della partita (A-GEN-095): la finestra del codice, quella dove incollarlo, e la conferma
		# con il codice di questa stessa partita, fatto un'ora fa.
		if argomento == "--codice":
			p.interfaccia.mostra_il_codice()
		if argomento == "--importa":
			p.interfaccia.chiedi_il_codice()
		if argomento == "--conferma-codice":
			var versione_adesso: String = ProjectSettings.get_setting("application/config/version", "")
			var codice := CodiceDellaPartita.scrivi(p.partita, versione_adesso, Time.get_unix_time_from_system() - 3600.0)
			p.interfaccia._conferma_l_importazione(CodiceDellaPartita.leggi(codice, versione_adesso))
		if argomento == "--guardalo" and p.partita.prologo.domanda_da_fare:
			# Il bottone Guardalo della domanda del prologo, come toccato (R-GEN-422).
			p.finestre.chiudi_tutte()
			p._rispondi_al_prologo()
			p._comincia_il_prologo(Prologo.new(), false)
		if argomento == "--senza-finestre":
			p.finestre.chiudi_tutte()
		if argomento.begins_with("--scelto="):
			p.schermate["Tavola"].apri_la_scheda(argomento.get_slice("=", 1))
		if argomento.begins_with("--album="):
			p.schermate["Album"].album_aperto = argomento.get_slice("=", 1)
		if argomento.begins_with("--voce="):
			p.schermate["Album"].voce_aperta = argomento.get_slice("=", 1)
		if argomento.begins_with("--ragnatela="):
			# La mappa portata avanti con i conti della logica, come se fossero passati tanti reset (sessione 9b-12).
			var parti := argomento.get_slice("=", 1).split(":")
			for n in range(3, 8):
				p.partita.apri_il_capitolo(n)
			p.partita.sole_fatto = true
			p.partita.album.aggiungi_copia(Capitolo7.ELIOSFERA)
			p.partita.album.aggiungi_copia(Capitolo7.FONDO_COSMICO)
			p.partita.ragnatela.tocca(int(parti[1]) if parti.size() > 1 else -1)
			for i in int(parti[0]):
				var esito: Dictionary = p.partita.ragnatela.al_reset(float(parti[2]) if parti.size() > 2 else 600.0)
				for v in esito["copie"]:
					for k in int(esito["copie"][v]):
						p.partita.album.aggiungi_copia(v)
			p.barra.aggiorna()
		if argomento.begins_with("--finale="):
			# L'orologio portato avanti con i conti della logica: a ogni passo i totali degli elementi crescono di un
			# fattore 100, cosi l'orologio passa una decade o poco piu, come al reset.
			for n in range(3, 8):
				p.partita.apri_il_capitolo(n)
			p.partita.sole_fatto = true
			p.partita.ragnatela.laniakea = true
			var totale := 1e6
			for o in Finale.OROLOGI:
				if o.has("elemento"):
					p.partita.elementi_totali[o["elemento"]] = NumeroGrande.da(totale)
			p.partita.finale.apri(p.partita, true)
			var verso := int(argomento.get_slice("=", 1))
			var giri := 0
			while p.partita.finale.decade < verso and giri < 2000 and not p.partita.finale.grande_freddo:
				totale *= 1.5
				for o in Finale.OROLOGI:
					if o.has("elemento"):
						p.partita.elementi_totali[o["elemento"]] = NumeroGrande.da(totale)
				if Finale.nome_dell_orologio(p.partita.finale.orologio()) == "buco nero":
					p.partita.album.aggiungi_copia("Buco nero stellare")
				p.partita.finale.avanza(p.partita)
				p.partita.finale.voci_uniche_verso_lo_strato_2(p.partita)
				giri += 1
			p.partita.finale.pagine_da_mostrare.clear()
			p.barra.aggiorna()
		if argomento.begins_with("--pagina="):
			var nome_della_pagina := argomento.get_slice("=", 1)
			if nome_della_pagina == TestiDelFinale.PAGINA_FINALE["nome"]:
				p.pagina_dell_orologio.mostra_finale(Finale.numeri_della_pagina_finale(p.partita))
			else:
				p.pagina_dell_orologio.mostra(nome_della_pagina)
		if argomento == "--grande-freddo-visto":
			p.partita.finale.grande_freddo_visto = true
		if argomento.begins_with("--schermata="):
			p.mostra(argomento.get_slice("=", 1))
		if argomento.begins_with("--nodo-ragnatela="):
			p.schermate["Ragnatela"]._apri_il_nodo(argomento.get_slice("=", 1))
		if argomento == "--al-reset":
			p.partita.al_reset = true
			p.schermate["Albero"].aggiorna()
		if argomento.begins_with("--nodo-albero="):
			p.schermate["Albero"].apri_la_scheda(argomento.get_slice("=", 1))
		if argomento.begins_with("--anima-albero="):
			var albero: AlberoDisegnato = p.schermate["Albero"].albero
			p.get_tree().create_timer(float(argomento.get_slice("=", 1))).timeout.connect(albero.prova_l_animazione)
		if argomento.begins_with("--zoom-albero="):
			var a: AlberoDisegnato = p.schermate["Albero"].albero
			a.ingrandisci(float(argomento.get_slice("=", 1)) / a.zoom, a.size / 2.0)
		if argomento.begins_with("--tocca="):
			p._tocca_da_solo = argomento.get_slice("=", 1)
		if argomento.begins_with("--copie="):
			# Il numero dopo l'ultimo ":" sono le copie; prima c'e il nome della voce, che puo avere ":".
			var coppia := argomento.get_slice("=", 1)
			var dove := coppia.rfind(":")
			p.partita.album.copie[coppia.substr(0, dove)] = int(coppia.substr(dove + 1))
		if argomento.begins_with("--gira-dopo="):
			# L'immagine della scheda aperta fa il suo giro, come al tocco, dopo quei secondi (R-GEN-409).
			p.get_tree().create_timer(float(argomento.get_slice("=", 1))).timeout.connect(func():
				for c in p.get_tree().root.find_children("*", "SubViewportContainer", true, false):
					if c is ImmagineDellaVoce and c.is_visible_in_tree():
						c.fai_un_giro())
		if argomento.begins_with("--indietro-dopo="):
			# Il gesto indietro, finto, dopo quei secondi: per provarlo con il modo registrazione (R-GEN-354).
			p.get_tree().create_timer(float(argomento.get_slice("=", 1))).timeout.connect(func():
				p.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST))
		if argomento.begins_with("--tocchi="):
			# I tocchi gia fatti su un evento: il prossimo tocco puo far arrivare il suo achievement.
			var parti_dei_tocchi := argomento.get_slice("=", 1).split(":")
			for nome in Eventi.NOMI:
				if nome.to_lower().begins_with(parti_dei_tocchi[0].to_lower()):
					p.partita.achievement.tocchi[nome] = int(parti_dei_tocchi[1])
		if argomento.begins_with("--supernova-dopo="):
			p.get_tree().create_timer(float(argomento.get_slice("=", 1))).timeout.connect(p.interfaccia.fai_reset)
		if argomento.begins_with("--accendi-dopo="):
			# L'innesco si chiude da solo dopo quei secondi, come tenendo premuta la nube.
			p.get_tree().create_timer(float(argomento.get_slice("=", 1))).timeout.connect(func():
				p.partita.tieni_premuto(p.partita.soglia_di_innesco() / RegoleCapitolo1.TAP_AL_SECONDO)
				p.interfaccia.aggiorna())
