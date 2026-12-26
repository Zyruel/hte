class_name OpzioniDiProva
extends RefCounted
## Le opzioni per le prove a mano, dalla riga di comando dopo "--": portano il gioco al punto da guardare, con il modo
## registrazione di Godot (skill guarda-il-gioco). Stanno in un file loro, e non in principale._ready, scelta di
## design "Si, in un file loro" con il motivo "Meno da leggere" (R-GEN-365). principale.gd chiama le funzioni di qui
## in tre momenti: prima di caricare la
## partita (scala_del_gioco), dopo averla caricata (del_prologo) e quando la scena e costruita (dopo_l_avvio).
## "p" e il nodo principale (principale.gd): le opzioni usano la sua partita, le sue schermate e le sue funzioni.
## Valgono solo nelle versioni di debug (argomenti, qui sotto): nel gioco pubblico non ne vale nessuna.
##
## Le opzioni: --avanti=MINUTI, --run-giocate=N, --pannelli-aperti,
## --supernova, --prova-conferma, --senza-finestre, --schermata=NOME, --scelto=ELEMENTO, --senza-salvataggio,
## --scegli=ELEMENTO (scelto in alto nella Tavola, dopo --schermata; --scelto apre invece la scheda),
## --tavola=capitolo-2|piena (la Tavola a un punto scelto, prima di --schermata: _riempi_la_tavola),
## --riempi-album=pieni|meta|vuoti (tutti i capitoli aperti e gli album pieni, a meta o senza voci, prima di
## --schermata: _riempi_gli_album),
## --nodi=ID,ID (livello 1 dei nodi dati; ID:L per il livello L), --assente=ORE (un'assenza di quelle ore, con la finestra dell'offline),
## --msaa=0|2|4 (l'antialiasing della stella), --camera=DA 0 A 1 (la camera della Run ferma li, dopo --avanti),
## --oscillazione=DA -1 A 1 (la stella ferma li), --resti=N (N stelle chiuse nello sfondo, di tipi alternati),
## --reset-dopo=SECONDI (il reset senza riepilogo dopo quei secondi: il resto nuovo vola al suo posto),
## --accesa (la stella gia accesa, per far valere --avanti; il calore del nucleo a zero),
## --fino-a=PUNTO (la run giocata da sola fino a un punto, per al massimo un'ora di gioco: accesa; fusione:K, la
## fusione del generatore K ha un livello; elio:Q, l'elio prodotto e Q volte il prezzo del primo livello della
## fusione dell'elio; cuore:Q, il prodotto di fine vita e Q volte la sua soglia; avviso),
## --a-vuoto=VOCE:N (N tentativi a vuoto di una voce rara, per vedere la sua istruzione esplicita),
## --misura (il contatore del costo della scena acceso, con le misure anche nel terminale),
## --margine-alto=PX (la fascia in alto alta PX, come sotto la fotocamera di un telefono),
## --scala=PER_CENTO (il gioco a quel gradino della scala, 80, 100, 115 o 130, senza salvarlo; vale anche con la scala
## nascosta, per le prove di chi sviluppa: R-GEN-495),
## --risparmio=OPZIONE,OPZIONE (quelle opzioni di risparmio energetico accese, senza salvarle: R-GEN-458; i nomi
## sono quelli di logica/risparmio_energetico.gd, per esempio tetto_a_30,sfondi_semplici),
## --impostazioni e --tutte-le-novita (le finestre dell'ingranaggio), --codice, --importa e --conferma-codice (le
## finestre del codice della partita, A-GEN-095), --finestra=NOME (rotto, di-prima, non-salva, non-importata, reset,
## annuncio-N),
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
## --fine=AZIONE:SECONDI (sulla pagina della fine della run, dopo quei secondi: nuova, tronco, tutta, avanti o
## ferma (la pagina com'e riaprendo l'app); il nome
## di un moto, per esempio collasso o magnetorotazionale, mostra quello; capitoloN aggiunge la pagina del capitolo N;
## con --supernova-dopo), --totale=N (metallicita totale e spendibile N: con 40 il capitolo 2), --classe=CLASSE (la classe della run:
## massiccia, molto_massiccia o intermedia), --scelta[=FASCIA] ("Scegli la stella"), --nube=SECONDI (la nube
## troppo piccola, compressa per quei secondi; dopo --totale=40). In --evento anche "brillamento".
## --compagno=NOME (il resto al posto "compagno", con il capitolo 3 gia aperto: per esempio "Nana bianca di carbonio e
## ossigeno"; il capitolo 3 si apre con --capitolo-4, che apre anche il 4, oppure con, in quest'ordine, --totale=40, le
## copie dei tre resti, --nodi=capitolo_3_coppie_ed_esplosioni e --run-giocate=1), --scegli-classe=CLASSE
## (la classe scelta come con il bottone della finestra, che puo rimandare il compagno a Nessuno), --scorri=PIXEL (la
## finestra aperta scorsa in giu di tanti pixel, per guardarne il fondo), --scorri-schermata=PIXEL (lo stesso per la
## schermata della barra che si vede, per esempio il fondo della Tavola).
## --banco[=RICETTA] (il Banco, anche aperto su quella ricetta), --ricetta=RICETTA:SECONDI (dopo quei secondi il dito
## scende sul bottone del Banco e resta giu: la spirale, il tocco, la scena; servono le copie, per esempio
## --copie=Stella di neutroni:2); RICETTA e "ia", "kilonova", "buco", "fusione" o "ellittica",
## --kilonove=N (N kilonove gia fatte: la prossima apre il gruppo N + 1), --lampi=N (N Lampi gamma e onda
## gravitazionale in attesa: compaiono dal primo tocco della run; con --evento=lampo uno e gia a schermo).
## --livelli=ELEMENTO:L,ELEMENTO:L (gli elementi della Tavola a quei livelli, come le prove delle righe del capitolo 3:
## per guardare le righe accese), --scorri-elementi=PIXEL (l'elenco degli elementi aperto, con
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
## vanno nell'album), --nodo-ragnatela=NODO (apre la Ragnatela con quel nodo toccato, la fascia parla di lui: "casa", "vicino", "lontano", "convergenza").
## L'albero degli elementi: --al-reset (la partita come dal riepilogo del reset, dove i nodi si comprano),
## --nodo-albero=ID (la scheda di quel nodo dell'albero aperta, con --schermata=Albero), --scorri-albero=Y (la discesa
## scorsa fino al punto Y, da 0 in cima a 14120 in fondo).
## --compra-dalla-scheda=ID:SECONDI (dopo quei secondi preme Compra nella scheda del nodo ID, con la scheda aperta: per
## guardare il balzo del nodo comprato, R-COS-1852; dopo --nodo-albero=ID e --totale=N).
## --passaggio=N o N:SECONDI (la prova del passaggio N della discesa, da 1 a 7, sopra la schermata dell'albero, su una
## partita finta; con i secondi il suo nodo si compra da solo dopo quel tempo: ProvaDeiPassaggi).
## --tutto-l-albero (tutti i nodi dell'albero al livello 1, per la discesa piena). --punto=FORMA (velato,
## filo o punto, la forma del nodo da scoprire), --anima-albero=SECONDI (dopo quei secondi la mappa rifa l'animazione
## dell'apertura di un nodo). --stella-morbida=si|no (la nube nel carattere Morbido, come di serie, o scabra: per
## confrontare con le forme scabre).
## Il finale: --finale=DECADE (i capitoli 3-7 aperti, Laniakea, e l'orologio delle decadi portato a quella decade con i
## conti della logica, con totali regalati agli elementi degli orologi: per Futuro), --pagina=NOME (la
## pagina dell'orologio con quel nome, a tutto schermo, per esempio "L'era degenere", o "Il Grande Freddo" per la pagina
## finale). Con --finale=101 l'orologio arriva al Grande Freddo, e il suo momento comincia da solo; --grande-freddo-visto
## lo da per gia visto, per guardare il Cosmo dopo). --senza-orologio=ELEMENTO (con --finale:
## quell'elemento non e mai prodotto, e il suo orologio e saltato; per esempio neodimio).
## --dopo-il-sole (la run del Sole gia chiusa, con le sue voci comuni nell'album: per lo Sciame di meteore, che in
## --evento si chiama "sciame", con --evento-dopo=SECONDI dopo --accendi-dopo, perche vuole la stella accesa).
## Il prologo (R-GEN-418 - R-GEN-426): una partita nuova comincia da li. --senza-prologo (il prologo gia fatto, per
## le prove a mano della Run: serve con --senza-salvataggio), --prologo=PASSO (il prologo dall'inizio di quel passo,
## da 0 a 5), --prologo-da-solo (il dito tiene premuto da solo e tocca a barra piena dopo un secondo e mezzo, per
## guardare tutto il prologo con il modo registrazione), --domanda-del-prologo (la partita salvata come da una
## versione senza prologo: la finestra che chiede se guardarlo), --guardalo (con --domanda-del-prologo: il bottone
## Guardalo, come toccato).


## L'antialiasing delle facce della stella (--msaa=0, 2 o 4).
static var antialiasing := Viewport.MSAA_4X


## Variabili, perche le prove le cambiano per vedere il gioco come in release, con una riga di comando loro.
static var di_debug := OS.is_debug_build()
static var della_riga := OS.get_cmdline_user_args()


## Le opzioni della riga di comando dopo "--". Solo nelle versioni di debug (OS.is_debug_build: il gioco lanciato
## dall'editor, come fa tools/godot_guarda.py, e l'APK dev): nel gioco pubblico, in release, nessuna vale, perche
## alcune cancellano la partita e le altre la cambiano, e il salvataggio dopo la scrive.
static func argomenti() -> PackedStringArray:
	return della_riga if di_debug else PackedStringArray()


## Prima di caricare la partita: --senza-salvataggio la cancella, --margine-alto simula la fotocamera del telefono, e
## --scala sceglie il gradino della scala (R-GEN-495) senza toccare quello salvato. Restituisce la scala da usare.
static func scala_del_gioco(salvata: int) -> int:
	if "--senza-salvataggio" in argomenti():
		Salvataggio.cancella()
	var scala := salvata
	for argomento in argomenti():
		if argomento.begins_with("--margine-alto="):
			Stile.margine_forzato = float(argomento.get_slice("=", 1))
		if argomento.begins_with("--scala="):
			scala = int(argomento.get_slice("=", 1))
		if argomento.begins_with("--msaa="):
			antialiasing = {"0": Viewport.MSAA_DISABLED, "2": Viewport.MSAA_2X,
				"4": Viewport.MSAA_4X}[argomento.get_slice("=", 1)]
		if argomento.begins_with("--oscillazione="):
			StellaSolida.oscillazione_fissa = float(argomento.get_slice("=", 1))
		if argomento.begins_with("--punto="):
			SolidiDellAlbero.forma_del_punto = argomento.get_slice("=", 1)
		if argomento.begins_with("--stella-morbida="):
			Stella.nube_morbida = argomento.get_slice("=", 1) == "si"
	return scala


## --risparmio accende le opzioni di risparmio energetico dette (R-GEN-458) senza toccare il file dove sono salvate.
## principale.gd la chiama dopo RisparmioEnergetico.carica() e prima di metterle in pratica.
static func del_risparmio() -> void:
	for argomento in argomenti():
		if argomento.begins_with("--risparmio="):
			RisparmioEnergetico.accese = RisparmioEnergetico.leggi(argomento.get_slice("=", 1).replace(",", "\n"))


## Le opzioni del prologo, subito dopo aver caricato la partita: decidono da dove parte il gioco.
static func del_prologo(p) -> void:
	for argomento in argomenti():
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
	for argomento in argomenti():
		# La camera della Run a una posizione, per guardare i fotogrammi a meta del movimento.
		if argomento.begins_with("--camera="):
			p.camera_della_run.posizione = float(argomento.get_slice("=", 1))
			p.camera_della_run.destinazione = roundf(p.camera_della_run.posizione)
		if argomento.begins_with("--resti="):
			var tipi := ["nana bianca", "stella di neutroni", "nana bianca", "buco nero"]
			for i in int(argomento.get_slice("=", 1)):
				p.partita.resti.append(tipi[i % tipi.size()])
		if argomento.begins_with("--reset-dopo="):
			p.get_tree().create_timer(float(argomento.get_slice("=", 1))).timeout.connect(func():
				p.partita.fai_reset()
				p.interfaccia.aggiorna())
		if argomento == "--accesa":
			p.partita.tieni_premuto(p.partita.soglia_di_innesco() / RegoleCapitolo1.TAP_AL_SECONDO)
			p.partita.tocco.calore = 0.0
			p.partita.tocco.gonfiore = 0.0
			p.interfaccia.aggiorna()
		if argomento.begins_with("--avanti=") or argomento.begins_with("--fino-a="):
			_vai_avanti(p, argomento)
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
			# I nodi dati dalla riga di comando non fanno partire i passaggi della discesa.
			p.partita.passaggi_visti = AlberoDegliElementi.passaggi_aperti(p.partita.albero)
			p.partita._nuova_run()
		if argomento == "--tutto-l-albero":
			# Tutti i nodi dell'albero al livello 1: l'albero pieno, per misurare la mappa con tutti i nodi.
			for n in Albero.NODI_DELL_ALBERO:
				p.partita.albero.livelli[n["id"]] = 1
			p.partita.passaggi_visti = AlberoDegliElementi.passaggi_aperti(p.partita.albero)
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
		if argomento.begins_with("--scelta"):
			p.interfaccia.apri_la_scelta(argomento.get_slice("=", 1))
		if argomento == "--banco" or argomento.begins_with("--banco="):
			p.interfaccia.apri_il_banco()
			if "=" in argomento:
				p.finestre._pagina.scegli(_ricetta(argomento.get_slice("=", 1)))
		if argomento.begins_with("--livelli="):
			# Gli elementi della Tavola a quei livelli, con i totali appena sopra la soglia del livello L, L x L volte la
			# soglia (R-GEN-242), come _partita delle prove delle righe del capitolo 3; litio, berillio e boro in copie.
			# Per guardare le righe della Tavola accese (il rodio della riga del rutenio nel pannello).
			for coppia in argomento.get_slice("=", 1).split(","):
				var elemento := coppia.get_slice(":", 0)
				var l := int(coppia.get_slice(":", 1))
				if Tavola.in_copie(elemento):
					p.partita.album.copie["Elementi:" + elemento] = int(DatiDegliAlbum.COPIE_PER_LO_STRATO_2) * l * l
				else:
					p.partita.elementi_totali[elemento] = NumeroGrande.da(Tavola.soglia(elemento) * l * l * 1.0001)
			p.partita.aggiorna_righe()
		if argomento.begins_with("--tavola="):
			_riempi_la_tavola(p.partita, argomento.get_slice("=", 1))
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
			# Le teste delle catene come all'inizio della run del Sole del frettoloso a sessioni del simulatore.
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
			_premi_il_banco(p, argomento)
		if argomento.begins_with("--scorri="):
			# La finestra aperta scorsa di tanti pixel, dopo un attimo: per guardarne il fondo.
			var pixel := int(argomento.get_slice("=", 1))
			p.get_tree().create_timer(0.2).timeout.connect(func(): p.finestre._scorri.scroll_vertical = pixel)
		if argomento.begins_with("--scorri-elementi="):
			# L'elenco degli elementi aperto (con --pannelli-aperti) scorso di tanti pixel, dopo un attimo: per guardare
			# gli elementi piu pesanti, in fondo.
			var di_pixel := int(argomento.get_slice("=", 1))
			p.get_tree().create_timer(0.3).timeout.connect(func(): p.interfaccia.scorri_gli_elementi(di_pixel))
		if argomento.begins_with("--scorri-schermata="):
			# La schermata che si vede scorsa di tanti pixel, dopo un attimo (dopo --schermata).
			var di_quanto := int(argomento.get_slice("=", 1))
			p.get_tree().create_timer(0.3).timeout.connect(func():
				for s in p.schermate.values():
					if s.visible:
						s.scorri_a(di_quanto))
		if argomento.begins_with("--nube="):
			# La nube troppo piccola, gia compressa per quei secondi a tenere premuto (con 10 parte il bagliore).
			p.partita.prova_la_nube()
			p.partita.tieni_premuto(float(argomento.get_slice("=", 1)))
		if argomento in ["--impostazioni", "--tutte-le-novita"] or argomento.begins_with("--finestra="):
			_apri_la_finestra(p, argomento)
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
		if argomento.begins_with("--scegli="):
			# L'elemento scelto in alto nella Tavola, con la strada li, come dopo un tocco sulla sua pietra.
			p.schermate["Tavola"].porta_su(argomento.get_slice("=", 1))
		if argomento.begins_with("--riempi-album="):
			_riempi_gli_album(p.partita, argomento.get_slice("=", 1))
		# Il trattino basso al posto dello spazio: lo strumento dei fotogrammi divide le opzioni di un giro agli spazi.
		if argomento.begins_with("--album="):
			p.schermate["Album"].album_aperto = argomento.get_slice("=", 1).replace("_", " ")
		if argomento.begins_with("--voce="):
			var voce := argomento.get_slice("=", 1).replace("_", " ")
			p.schermate["Album"].voce_aperta = voce
			# Senza --album= l'album e quello della voce.
			if p.schermate["Album"].album_aperto == "":
				p.schermate["Album"].album_aperto = p.partita.album.dati_della_voce(voce)["album"]
		if argomento.begins_with("--ragnatela="):
			# La mappa portata avanti con i conti della logica, come se fossero passati tanti reset.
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
			# --senza-orologio=ELEMENTO: quell'elemento non si produce, e il suo orologio e saltato.
			var senza := ""
			for altro in argomenti():
				if altro.begins_with("--senza-orologio="):
					senza = altro.get_slice("=", 1)
			for o in Finale.OROLOGI:
				if o.has("elemento") and o["elemento"] != senza:
					p.partita.elementi_totali[o["elemento"]] = NumeroGrande.da(totale)
			p.partita.finale.apri(p.partita, true)
			var verso := int(argomento.get_slice("=", 1))
			var giri := 0
			while p.partita.finale.decade < verso and giri < 2000 and not p.partita.finale.grande_freddo:
				totale *= 1.5
				for o in Finale.OROLOGI:
					if o.has("elemento") and o["elemento"] != senza:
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
			# Dopo tutte le opzioni: mostrare una schermata dopo il tocco azzera il nodo scelto.
			var nodo := argomento.get_slice("=", 1)
			var apri := func():
				p.mostra("Ragnatela")
				p.schermate["Ragnatela"].scegli_il_nodo(nodo)
			apri.call_deferred()
		if argomento == "--al-reset":
			p.partita.al_reset = true
			p.schermate["Albero"].aggiorna()
		if argomento.begins_with("--nodo-albero="):
			# La scheda sta dentro la mappa (R-COS-1852): si apre quando la mappa ha la sua misura e il suo arrivo.
			var nodo_albero := argomento.get_slice("=", 1)
			p.get_tree().create_timer(0.6).timeout.connect(func(): p.schermate["Albero"].apri_la_scheda(nodo_albero))
		if argomento.begins_with("--scorri-albero="):
			var fino_a := float(argomento.get_slice("=", 1))
			p.get_tree().create_timer(0.4).timeout.connect(func():
				var discesa: AlberoDisegnato = p.schermate["Albero"].albero
				discesa.mossa = true
				discesa.scorri_a(fino_a))
		if argomento.begins_with("--compra-dalla-scheda="):
			var coppia_compra := argomento.get_slice("=", 1)
			p.get_tree().create_timer(float(coppia_compra.get_slice(":", 1))).timeout.connect(
				func(): p.schermate["Albero"].compra(coppia_compra.get_slice(":", 0)))
		if argomento.begins_with("--passaggio="):
			var del_passaggio := argomento.get_slice("=", 1)
			p.mostra("Albero")
			p.schermate["Albero"].apri_la_prova(int(del_passaggio.get_slice(":", 0)))
			if ":" in del_passaggio:
				p.get_tree().create_timer(float(del_passaggio.get_slice(":", 1))).timeout.connect(
					func(): p.schermate["Albero"].prova.compra())
		if argomento.begins_with("--anima-albero="):
			var albero: AlberoDisegnato = p.schermate["Albero"].albero
			p.get_tree().create_timer(float(argomento.get_slice("=", 1))).timeout.connect(albero.prova_l_animazione)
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
		if argomento.begins_with("--fine="):
			# Un tocco sulla pagina della fine della run (fine_della_run.gd), come fatto col dito.
			var che_cosa := argomento.get_slice("=", 1).get_slice(":", 0)
			p.get_tree().create_timer(float(argomento.get_slice(":", 1))).timeout.connect(func():
				if che_cosa == "tutta":
					p.fine_della_run.apri_il_foglio()
				elif che_cosa == "ferma":
					# La pagina com'e riaprendo l'app: ferma, senza l'esplosione (R-COS-2043).
					p.fine_della_run.mostra(p.fine_della_run.contenuto, false)
				elif che_cosa == "avanti":
					p.fine_della_run.chiudi_il_capitolo()
				elif che_cosa in SchegeDellaStella.FINI or che_cosa.begins_with("capitolo"):
					# Le fini che capitano a caso (collasso diretto, magnetorotazionale) e i capitoli si guardano cosi.
					var contenuto: Dictionary = p.fine_della_run.contenuto.duplicate()
					if che_cosa in SchegeDellaStella.FINI:
						contenuto["fine"] = che_cosa
					else:
						contenuto["capitolo"] = PaginaDellaFine._capitolo(int(che_cosa.trim_prefix("capitolo")))
					p.fine_della_run.mostra(contenuto, true)
				else:
					p.fine_della_run.premi(che_cosa))
		if argomento.begins_with("--supernova-dopo="):
			p.get_tree().create_timer(float(argomento.get_slice("=", 1))).timeout.connect(p.interfaccia.fai_reset)
		if argomento.begins_with("--accendi-dopo="):
			# L'innesco si chiude da solo dopo quei secondi, come tenendo premuta la nube.
			p.get_tree().create_timer(float(argomento.get_slice("=", 1))).timeout.connect(func():
				p.partita.tieni_premuto(p.partita.soglia_di_innesco() / RegoleCapitolo1.TAP_AL_SECONDO)
				p.interfaccia.aggiorna())


## --ricetta: dopo quei secondi il dito scende sul bottone del banco e resta giu: la spirale, il tocco, la scena e cio
## che ha dato. L'attesa del bottone appena aperto si salta: registrando, il tempo del gioco non e quello dell'orologio.
static func _premi_il_banco(p, argomento: String) -> void:
	var quale := _ricetta(argomento.get_slice("=", 1).get_slice(":", 0))
	var dopo := float(argomento.get_slice(":", 1)) if ":" in argomento else 0.5
	p.get_tree().create_timer(dopo).timeout.connect(func():
		p.finestre.chiudi_tutte()
		p.interfaccia.apri_il_banco()
		var pagina: PaginaDelBanco = p.finestre._pagina
		pagina.scegli(quale)
		pagina._aperta_al = -100000
		if pagina.bottone != null:
			pagina.bottone.button_down.emit())


## Le finestre dell'ingranaggio e, con --finestra=, quelle che nel gioco chiedono un guasto o un momento preciso.
static func _apri_la_finestra(p, argomento: String) -> void:
	if argomento == "--impostazioni":
		p.interfaccia.apri_impostazioni()
		return
	if argomento == "--tutte-le-novita":
		p.interfaccia._mostra_tutte_le_novita()
		return
	p.finestre.chiudi_tutte()
	var nome := argomento.get_slice("=", 1)
	var rotti := ["user://partita.json.rotto"]
	match nome:
		"rotto":
			p.interfaccia.mostra_il_salvataggio_rotto(rotti, false)
		"di-prima":
			p.interfaccia.mostra_il_salvataggio_di_prima(rotti[0])
		"non-salva":
			p.interfaccia.mostra_il_salvataggio_non_riuscito()
		"non-importata":
			p.interfaccia.mostra_l_importazione_non_riuscita()
		"reset":
			p.interfaccia.chiedi_conferma_del_reset()
		_:
			if nome.begins_with("annuncio-"):
				p.finestre.apri(SchermataAlbero.righe_dell_annuncio({"capitolo": int(nome.get_slice("-", 1)), "voci": []}), true)


## La ricetta del banco dal nome corto di --banco e --ricetta.
static func _ricetta(corto: String) -> String:
	return {"ia": Banco.IA, "kilonova": Banco.KILONOVA, "buco": Banco.BUCO_NERO_CENTRALE, "fusione": Banco.FUSIONE,
		"ellittica": Banco.ELLITTICA}.get(corto, Banco.KILONOVA)


## --avanti gioca quei minuti; --fino-a gioca fino al punto e scrive nel log che cosa dice la logica della stella.
static func _vai_avanti(p, argomento: String) -> void:
	var valore := argomento.get_slice("=", 1)
	if argomento.begins_with("--avanti="):
		p._gioca_da_solo(float(valore) * 60.0)
		return
	p._gioca_da_solo(3600.0, func(): return al_punto(p.partita, valore))
	if not al_punto(p.partita, valore):
		push_error("--fino-a=%s: non raggiunto in un'ora di gioco" % valore)
	var superficie := StellaCheInvecchia.superficie(p.partita)
	print("--fino-a=%s: %s, colore %s, spessori %s" % [valore, superficie,
		ColoriDegliOggetti.colore_della_superficie(superficie).to_html(false), StellaCheInvecchia.spessori(p.partita)])


## Vero se la run e arrivata al punto di --fino-a. Un punto che non c'e lo dice e ferma subito la run.
static func al_punto(partita: Partita, punto: String) -> bool:
	var quanto := float(punto.get_slice(":", 1))
	match punto.get_slice(":", 0):
		"accesa":
			return partita.fase == Partita.Fase.ACCESA
		"fusione":
			return partita.livelli[int(quanto)] > 0
		"elio":
			return partita.quantita_prodotta("elio").almeno(partita.costo(Partita.FUSIONE_DELL_ELIO, 1).per(quanto))
		"cuore":
			return partita.quantita_prodotta(partita.prodotto_di_fine_vita()).almeno(partita.soglia_di_fine_vita() * quanto)
		"avviso":
			return partita.avviso
	push_error("--fino-a: punto sconosciuto, %s" % punto)
	return true


## --riempi-album=pieni, meta o vuoti: tutti i capitoli aperti, la run del Sole fatta, e gli album con tutte le voci (da 1 a
## 14 copie), con una voce si e una no, o senza nessuna. Per guardare gli album. La Nana nera non esiste
## ancora e non ha mai copie.
static func _riempi_gli_album(partita: Partita, quale: String) -> void:
	for n in range(3, 8):
		partita.apri_il_capitolo(n)
	partita.sole_fatto = true
	partita.album.prima_run = false
	partita.album.coda.clear()
	var i := 0
	for v in DatiDegliAlbum.VOCI:
		i += 1
		var copie := 0
		# Le voci del finale restano al loro capitolo, che qui non e aperto.
		if v["capitolo"] <= partita.capitolo() and v["via"] != "non_esiste" \
				and (quale == "pieni" or (quale == "meta" and i % 2 == 1)):
			copie = [1, 3, 5, 14][i % 4]
		if copie > 0:
			partita.album.copie[v["nome"]] = copie
		else:
			partita.album.copie.erase(v["nome"])
	for parte in partita.censimento.contatori:
		partita.censimento.contatori[parte] = {"pieni": 900.0, "meta": 140.0, "vuoti": 0.0}.get(quale, 0.0)


## --tavola=capitolo-2 o piena: la Tavola a un punto scelto, per guardarla. "capitolo-2" ha il capitolo 2
## aperto e, arrivati, gli elementi del disegno della Tavola (mockup/hte_run/Tavola.dc.html) ai suoi livelli, con il nodo
## del sodio comprato e il sodio non ancora arrivato; "piena" ha tutti i capitoli aperti e tutti gli elementi arrivati,
## con livelli da 0 a 11, tranne quelli che il Cosmo non da. L'ultimo cambiato e il carbonio, o il plutonio.
static func _riempi_la_tavola(partita: Partita, quale: String) -> void:
	var livelli := {"idrogeno": 9, "elio": 8, "litio": 0, "carbonio": 6, "azoto": 3, "ossigeno": 6, "neon": 4,
		"magnesio": 4, "silicio": 4, "ferro": 3}
	var ultimo := "carbonio"
	if quale == "piena":
		for n in range(3, 8):
			partita.apri_il_capitolo(n)
		livelli = {}
		for c in Tavola.D.FILA:
			if c["capitolo"] != Tavola.D.CAPITOLO_DELLA_TECNICA:
				livelli[c["elemento"]] = int(c["protoni"]) % 12
		ultimo = "plutonio"
	else:
		partita.albero.livelli["stella_molto_massiccia"] = 1
		partita.albero.livelli["sodio"] = 1
	partita.album.prima_run = false
	partita.album.coda.clear()
	for elemento in livelli:
		var l: int = livelli[elemento]
		if not elemento in partita.album.elementi_visti:
			partita.album.elementi_visti.append(elemento)
		if Tavola.in_copie(elemento):
			partita.album.copie["Elementi:" + elemento] = maxi(1, int(DatiDegliAlbum.COPIE_PER_LO_STRATO_2) * l * l)
		else:
			# Poco sopra il livello, e una parte della strada verso il successivo: le barre hanno lunghezze diverse.
			partita.elementi_totali[elemento] = NumeroGrande.da(Tavola.soglia(elemento) * maxf(0.3, l * l * (1.0 + (l % 4) * 0.12)))
	partita.aggiorna_righe()
	# Segnata come vista, se no tutto cio che e appena arrivato vincerebbe sull'ultimo scelto qui.
	Tavola.segna_i_cambiamenti(partita)
	partita.tavola_ultimo = ultimo
	partita.elementi_accesi_di_recente.clear()
