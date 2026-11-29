class_name Albero
extends RefCounted
## L'albero del Cosmo: i livelli dei nodi comprati e i numeri dei loro effetti. E logica: la partita
## legge gli effetti (quanto vale un tap, quanto rende la fusione dell'idrogeno...) e compra i nodi;
## la vista (vista/schermata_albero.gd) disegna la lista.
##
## I numeri vengono da docs/cosmo/03-bilanciamento.md, sezione Albero del Cosmo (R-COS-364), e da
## PARAMETRI['nodi'] di tools/cosmo_multirun.py. Dalla 2.4.0 (la ritaratura completa, R-COS-1015) i nodi degli eventi
## hanno dieci livelli (R-COS-1008) e il capitolo 3 ha i suoi nodi (R-COS-970): i loro costi non sono scritti qui uno
## per uno, li calcola costi_del_nodo() con la scala dei nodi di capitolo, come il simulatore (R-COS-1002, R-COS-1009),
## e le prove li confrontano con i casi del simulatore. Le regole:
## - si divide in nodi che si comprano e nodi che si aprono con la metallicita totale (R-COS-316,
##   R-COS-739);
## - si compra con la metallicita spendibile, solo al reset (R-COS-446, R-COS-740).

## Il titolo del gruppo dei nodi del capitolo 3 nella lista dell'albero (R-COS-988).
const GRUPPO_DEL_CAPITOLO_3 := "Capitolo 3, Coppie ed esplosioni"
## Il titolo del gruppo dei nodi del capitolo 4, dopo quello del capitolo 3 (R-COS-988).
const GRUPPO_DEL_CAPITOLO_4 := "Capitolo 4, Generazioni e galassia"
## Il titolo del gruppo dei nodi del capitolo 5, dopo quello del capitolo 4 (R-COS-988).
const GRUPPO_DEL_CAPITOLO_5 := "Capitolo 5, Sistemi planetari"
const GRUPPO_DEL_CAPITOLO_6 := "Capitolo 6, Sistema Solare e Terra"
## Il titolo del gruppo dei nodi del capitolo 7, dopo quello del capitolo 6 (R-COS-988). Sessione 9b-13.
const GRUPPO_DEL_CAPITOLO_7 := "Capitolo 7, Oltre la galassia"

## I nodi che si comprano, nell'ordine della lista. "costi" e il costo di ogni livello, in
## metallicita spendibile; quanti sono dice quanti livelli ha il nodo.
const NODI := [
	{"id": "cno", "nome": "Ciclo CNO", "costi": [2, 3, 4, 6, 8],
		"effetto": "Fusione dell'idrogeno produce 1,5 volte tanto a ogni livello."},
	{"id": "arricchimento", "nome": "Arricchimento chimico", "costi": [3, 4, 6, 8, 11, 15],
		"effetto": "La run parte con livelli già comprati: una fase in più a ogni livello."},
	{"id": "innesco", "nome": "Innesco rapido", "costi": [2, 3, 5],
		"effetto": "Ogni tap vale il doppio a ogni livello: l'innesco dura 50, 25, 12 e 6 secondi."},
	{"id": "venti", "nome": "Venti stellari", "costi": [8, 16, 32],
		"effetto": "Una parte della metallicità arriva dai venti, di più nelle run lunghe e con più metallicità totale."},
	{"id": "rotazione", "nome": "Rotazione", "costi": [10],
		"effetto": "La stella produce anche azoto, il figlio del ciclo. Apre l'acquisto automatico dei generatori."},
	{"id": "reset_auto", "nome": "Reset automatico", "costi": [20],
		"effetto": "La supernova parte da sola, appena la stella arriva alla fine."},
	# I nodi del tocco sulla stella accesa, sotto Tocco (prompt 65, Proposta del 2026-11-22): senza, il
	# tocco sulla stella accesa non da niente (R-COS-791). Non hanno una versione automatica: sono il
	# ramo di chi gioca attivo. I numeri sono in tocco.gd; costi segnaposto. Nei loro effetti i numeri si scrivono
	# "{nome}", e effetto_del_nodo li prende da tocco.gd: un numero scritto a mano qui restava indietro quando tocco.gd
	# cambiava (la Riserva di gas diceva 1, 2 o 3 secondi dopo la ritaratura a 3, 6 e 9, R-COS-1011; prompt 81).
	{"id": "tocco_gas", "gruppo": "Tocco", "nome": "Riserva di gas", "costi": [2, 4, 6],
		"effetto": "Ogni tocco attorno alla stella accesa fa cadere il gas di {secondi_di_gas} secondi di accrescimento. La riserva tiene {riserva_massima} tocchi e ne ricarica uno ogni {ricarica_secondi} secondi."},
	{"id": "tocco_calore", "gruppo": "Tocco", "nome": "Compressione del nucleo", "costi": [3, 5, 8],
		"effetto": "Ogni tocco sulla stella scalda il nucleo e le fusioni vanno più forte, fino a {bonus_del_calore}. Il calore si perde da solo; troppo, e la stella si gonfia per {secondi_di_gonfiore} secondi."},
	# La Pulsazione si compra solo da 94 di metallicita totale: le pulsazioni delle stelle massicce
	# (beta Cephei) partono da Z = 0,007, meta della metallicita della Galassia, che sulla scala della
	# metallicita del gioco (R-COS-930: 20 punti per ogni fattore 10, 40 a [Fe/H] -3) vale 94. Scelta di design.
	{"id": "tocco_pulsazione", "gruppo": "Tocco", "nome": "Pulsazione", "costi": [3, 5, 8], "soglia_totale": 94.0,
		"effetto": "Con abbastanza metalli la stella pulsa. Il primo tocco di ogni pulsazione, quando la stella è più stretta, dà {secondi_di_pulsazione} secondi delle fusioni."},
	# Negli effetti un evento o una voce si scrive "[voce:nome umano]": a schermo prende il nome che gli da Nomi.voce,
	# il nome descrittivo, come l'evento a schermo (R-COS-854; A-COS-194, scelta di design "Descrittivo per tutti").
	# I potenziamenti degli eventi, un nodo per potenziamento, sotto Eventi (R-COS-745). Frequenza e
	# raccolta automatica per tutti; la ricompensa solo per il Grumo, perche quella del Raggio cosmico la
	# decide la tavola (R-COS-347) e quella di Berillio-8 e la sua voce. Costi segnaposto (Proposta).
	{"id": "grumo_frequenza", "gruppo": "Eventi", "evento": "Grumo di gas in caduta", "nome": "Grumi più frequenti",
		"scala": "frequenza", "effetto": "L'evento [voce:Grumo di gas in caduta] arriva più spesso: l'attesa scende di circa un quindicesimo a ogni livello, e al livello 10 è la metà."},
	{"id": "grumo_ricompensa", "gruppo": "Eventi", "evento": "Grumo di gas in caduta", "nome": "Grumi più grossi",
		"scala": "frequenza", "effetto": "Ogni evento [voce:Grumo di gas in caduta] porta il 15% di gas in più a ogni livello: al livello 10, due volte e mezzo."},
	{"id": "grumo_raccolta", "gruppo": "Eventi", "evento": "Grumo di gas in caduta", "nome": "Grumi raccolti",
		"scala": "raccolta", "effetto": "Degli eventi [voce:Grumo di gas in caduta] che nessuno tocca ne arriva lo stesso alla stella uno su dieci a ogni livello, a turno, con tutto il suo gas: al livello 10 tutti."},
	{"id": "berillio_frequenza", "gruppo": "Eventi", "evento": "Berillio-8", "nome": "Berillio-8 più frequente",
		"scala": "frequenza", "effetto": "L'evento [voce:Berillio-8] compare più spesso: l'attesa scende di circa un quindicesimo a ogni livello, e al livello 10 è la metà."},
	{"id": "berillio_raccolta", "gruppo": "Eventi", "evento": "Berillio-8", "nome": "Berillio-8 raccolto",
		"scala": "raccolta", "effetto": "Degli eventi [voce:Berillio-8] che nessuno tocca ne dà lo stesso la sua voce uno su dieci a ogni livello, a turno: al livello 10 tutti."},
	{"id": "raggio_frequenza", "gruppo": "Eventi", "evento": "Raggio cosmico", "nome": "Raggi più frequenti",
		"scala": "frequenza", "effetto": "L'evento [voce:Raggio cosmico] passa più spesso: l'attesa scende di circa un quindicesimo a ogni livello, e al livello 10 è la metà."},
	{"id": "raggio_raccolta", "gruppo": "Eventi", "evento": "Raggio cosmico", "nome": "Raggi raccolti",
		"scala": "raccolta", "effetto": "Degli eventi [voce:Raggio cosmico] che nessuno tocca ne porta lo stesso i suoi frammenti uno su dieci a ogni livello, a turno: al livello 10 tutti."},
	# I due nodi del Brillamento di nana rossa (scelta di design del 2026-11-24, Proposta): come quelli di
	# Berillio-8, l'evento gemello, con gli stessi costi. "dal_capitolo" dice da quale capitolo il nodo
	# c'e: prima non si vede nella lista e non si compra, per non nominare la nana rossa prima del tempo.
	{"id": "brillamento_frequenza", "gruppo": "Eventi", "evento": "Brillamento di nana rossa", "dal_capitolo": 2,
		"nome": "Brillamenti più frequenti", "scala": "frequenza",
		"effetto": "L'evento [voce:Brillamento di nana rossa] compare più spesso: l'attesa scende di circa un quindicesimo a ogni livello, e al livello 10 è la metà."},
	{"id": "brillamento_raccolta", "gruppo": "Eventi", "evento": "Brillamento di nana rossa", "dal_capitolo": 2,
		"nome": "Brillamenti raccolti", "scala": "raccolta",
		"effetto": "Degli eventi [voce:Brillamento di nana rossa] che nessuno tocca ne dà lo stesso la sua voce e una copia di [voce:Nana rossa] uno su dieci a ogni livello, a turno: al livello 10 tutti."},
	# Il nodo del Lampo gamma e onda gravitazionale (R-COS-915, R-COS-918): solo la raccolta automatica, perche il
	# Lampo compare a ogni kilonova e la sua frequenza non si compra. Dal capitolo 3, con l'evento.
	{"id": "lampo_raccolta", "gruppo": "Eventi", "evento": "Lampo gamma e onda gravitazionale", "dal_capitolo": 3,
		"nome": "Lampi raccolti", "scala": "raccolta",
		"effetto": "Degli eventi [voce:Lampo gamma e onda gravitazionale] che nessuno tocca ne dà lo stesso la sua voce e i suoi elementi uno su dieci a ogni livello, a turno: al livello 10 tutti."},
	# I due nodi della Galassia nana in arrivo (R-COS-915, R-COS-920): la frequenza e la raccolta automatica, dal
	# capitolo 4, con la scala dei costi del capitolo 4 (R-COS-1009: B 29,7). "capitolo_dei_costi" dice la scala.
	{"id": "galassia_nana_frequenza", "gruppo": "Eventi", "evento": "Galassia nana in arrivo", "dal_capitolo": 4,
		"capitolo_dei_costi": 4, "nome": "Galassie nane più frequenti", "scala": "frequenza",
		"effetto": "L'evento [voce:Galassia nana in arrivo] compare più spesso: l'attesa scende di circa un quindicesimo a ogni livello, e al livello 10 è la metà."},
	{"id": "galassia_nana_raccolta", "gruppo": "Eventi", "evento": "Galassia nana in arrivo", "dal_capitolo": 4,
		"capitolo_dei_costi": 4, "nome": "Galassie nane raccolte", "scala": "raccolta",
		"effetto": "Degli eventi [voce:Galassia nana in arrivo] che nessuno tocca ne dà lo stesso la sua voce e una copia di [voce:Galassia nana satellite] uno su dieci a ogni livello, a turno: al livello 10 tutti."},
	# I due nodi della Collisione nel disco di detriti (R-COS-898, R-COS-902): la frequenza e la raccolta automatica, dal
	# capitolo 5, dopo quelli della Galassia nana, con la scala dei costi del capitolo 5 (R-COS-1009: B 25,9).
	{"id": "collisione_frequenza", "gruppo": "Eventi", "evento": "Collisione nel disco di detriti", "dal_capitolo": 5,
		"capitolo_dei_costi": 5, "nome": "Collisioni più frequenti", "scala": "frequenza",
		"effetto": "L'evento [voce:Collisione nel disco di detriti] compare più spesso: l'attesa scende di circa un quindicesimo a ogni livello, e al livello 10 è la metà."},
	{"id": "collisione_raccolta", "gruppo": "Eventi", "evento": "Collisione nel disco di detriti", "dal_capitolo": 5,
		"capitolo_dei_costi": 5, "nome": "Collisioni raccolte", "scala": "raccolta",
		"effetto": "Degli eventi [voce:Collisione nel disco di detriti] che nessuno tocca ne dà lo stesso la sua voce, una copia di [voce:Disco di detriti] e la sua polvere uno su dieci a ogni livello, a turno: al livello 10 tutti."},
	# I due nodi dello Sciame di meteore (R-COS-915, R-COS-920): la frequenza e la raccolta automatica, dal capitolo 6, dopo
	# quelli della Collisione, con la scala dei costi del capitolo 6, che e quella del capitolo 5 (R-COS-1009: B 25,9).
	{"id": "sciame_frequenza", "gruppo": "Eventi", "evento": "Sciame di meteore", "dal_capitolo": 6,
		"capitolo_dei_costi": 6, "nome": "Sciami più frequenti", "scala": "frequenza",
		"effetto": "L'evento [voce:Sciame di meteore] compare più spesso: l'attesa scende di circa un quindicesimo a ogni livello, e al livello 10 è la metà."},
	{"id": "sciame_raccolta", "gruppo": "Eventi", "evento": "Sciame di meteore", "dal_capitolo": 6,
		"capitolo_dei_costi": 6, "nome": "Sciami raccolti", "scala": "raccolta",
		"effetto": "Degli eventi [voce:Sciame di meteore] che nessuno tocca ne dà lo stesso la sua voce uno su dieci a ogni livello, a turno, e il primo anche [voce:Comete]: al livello 10 tutti."},
	# I due nodi dello Scontro tra ammassi (R-COS-898, R-COS-902): la frequenza e la raccolta automatica, dal capitolo 7,
	# dopo quelli dello Sciame, con la scala dei costi del capitolo 7 (R-COS-1009: B 103,4). Sessione 9b-13.
	{"id": "scontro_frequenza", "gruppo": "Eventi", "evento": "Scontro tra ammassi", "dal_capitolo": 7,
		"capitolo_dei_costi": 7, "nome": "Scontri più frequenti", "scala": "frequenza",
		"effetto": "L'evento [voce:Scontro tra ammassi] compare più spesso: l'attesa scende di circa un quindicesimo a ogni livello, e al livello 10 è la metà."},
	{"id": "scontro_raccolta", "gruppo": "Eventi", "evento": "Scontro tra ammassi", "dal_capitolo": 7,
		"capitolo_dei_costi": 7, "nome": "Scontri raccolti", "scala": "raccolta",
		"effetto": "Degli eventi [voce:Scontro tra ammassi] che nessuno tocca ne dà lo stesso la sua voce, una copia di [voce:Ammasso in collisione] e la spinta all'ammasso uno su dieci a ogni livello, a turno: al livello 10 tutti."},
	# I nodi di capitolo del capitolo 3 (R-COS-970, R-COS-972, R-COS-973, R-COS-974), in un gruppo con il titolo del
	# capitolo, dopo Eventi (R-COS-988): ci sono dal capitolo 3. Potenziano lo strumento nuovo del capitolo, il posto
	# "compagno" e il banco. I livelli e gli effetti sono quelli di R-COS-1001, i costi la scala del capitolo 3
	# (R-COS-1002): tre livelli che costano B, 2B e 4B, e un nodo a un livello solo che costa 4B.
	{"id": "accensione_precoce", "gruppo": GRUPPO_DEL_CAPITOLO_3, "dal_capitolo": 3, "nome": "Accensione precoce",
		"scala": "capitolo", "livelli": 3,
		"effetto": "La nana bianca al posto compagno fa la nova con meno idrogeno: un quinto in meno a ogni livello, da 200 a 160, 128 e 102. Più novae per run."},
	{"id": "inviluppo_comune", "gruppo": GRUPPO_DEL_CAPITOLO_3, "dal_capitolo": 3, "nome": "Inviluppo comune",
		"scala": "capitolo", "livelli": 1,
		"effetto": "Il banco fa due ricette per run invece di una, anche offline."},
	{"id": "trasferimento_di_massa", "gruppo": GRUPPO_DEL_CAPITOLO_3, "dal_capitolo": 3, "nome": "Trasferimento di massa",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Al compagno arriva un quarto d'idrogeno in più a ogni livello, senza toglierne di più alla stella: al livello 3 quasi il doppio."},
	# I nodi di capitolo del capitolo 4 (R-COS-970, R-COS-975, R-COS-976, R-COS-977), dal capitolo 4, nel loro gruppo dopo
	# quello del capitolo 3 (R-COS-988). Potenziano il censimento, il buco nero centrale e la spinta della Fusione. I
	# livelli e gli effetti sono quelli di R-COS-1001, i costi la scala del capitolo 4 (R-COS-1002): 30, 59 e 119.
	{"id": "stelle_in_ammassi", "gruppo": GRUPPO_DEL_CAPITOLO_4, "dal_capitolo": 4, "nome": "Stelle in ammassi",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Ogni stella che muore porta un quarto di massa in più al censimento galattico a ogni livello: le voci della galassia arrivano prima. Al livello 3 quasi il doppio."},
	{"id": "crescita_per_accrescimento", "gruppo": GRUPPO_DEL_CAPITOLO_4, "dal_capitolo": 4,
		"nome": "Crescita per accrescimento", "scala": "capitolo", "livelli": 3,
		"effetto": "Il buco nero centrale cresce soprattutto mangiando gas: la sua ricetta consuma due buchi neri stellari in meno a ogni livello, da 25 a 23, 21 e 19."},
	{"id": "spinta_lunga", "gruppo": GRUPPO_DEL_CAPITOLO_4, "dal_capitolo": 4, "nome": "Spinta lunga",
		"scala": "capitolo", "livelli": 1,
		"effetto": "La spinta della Fusione con una galassia nana dura due run invece di una."},
	# I nodi di capitolo del capitolo 5 (R-COS-970, da R-COS-978 a R-COS-981), dal capitolo 5, nel loro gruppo dopo quello
	# del capitolo 4 (R-COS-988). Potenziano il disco: i nuclei, il gas e la polvere con il compagno. I livelli e gli
	# effetti sono quelli di R-COS-1001, i costi la scala del capitolo 5 (R-COS-1002): 26, 52 e 104. Nel prototipo: R-COS-1343.
	{"id": "linea_della_neve", "gruppo": GRUPPO_DEL_CAPITOLO_5, "dal_capitolo": 5, "nome": "Linea della neve",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Oltre la linea della neve gela il ghiaccio: il nucleo della zona fredda cresce di un quarto in più a ogni livello, con la stessa polvere. Al livello 3 quasi il doppio."},
	{"id": "accrescimento_di_ciottoli", "gruppo": GRUPPO_DEL_CAPITOLO_5, "dal_capitolo": 5,
		"nome": "Accrescimento di ciottoli", "scala": "capitolo", "livelli": 3,
		"effetto": "I ciottoli frenati dal gas cadono sui nuclei: i nuclei delle due zone crescono di un quarto in più a ogni livello. Al livello 3 quasi il doppio."},
	{"id": "ambiente_tranquillo", "gruppo": GRUPPO_DEL_CAPITOLO_5, "dal_capitolo": 5, "nome": "Ambiente tranquillo",
		"scala": "capitolo", "livelli": 3,
		"effetto": "La stella è nata lontano dalle stelle massicce, che fanno evaporare i dischi: il gas del disco dura un quarto in più a ogni livello. Al livello 3 quasi il doppio."},
	{"id": "compagna_larga", "gruppo": GRUPPO_DEL_CAPITOLO_5, "dal_capitolo": 5, "nome": "Compagna larga",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Il resto al posto compagno gira più lontano: il disco perde meno polvere, da 0,34 a 0,56, 0,78 e al livello 3 a nessuna perdita."},
	# I nodi di capitolo del capitolo 6 (R-COS-970, R-COS-982, R-COS-983), dal capitolo 6, nel loro gruppo dopo quello
	# del capitolo 5 (R-COS-988): si comprano prima della run del Sole. Potenziano la run del Sole. I livelli e gli
	# effetti sono quelli di R-COS-1001, i costi la scala del capitolo 6, che e quella del capitolo 5 (R-COS-1002): 26,
	# 52 e 104. Nel prototipo dalla 2.12.0, sessione 9b-8.
	{"id": "nebulosa_massiccia", "gruppo": GRUPPO_DEL_CAPITOLO_6, "dal_capitolo": 6, "nome": "Nebulosa massiccia",
		"scala": "capitolo", "livelli": 3,
		"effetto": "La nube da cui nasce il Sistema Solare era più massiccia del minimo: nella run del Sole il disco fa un quarto di polvere in più a ogni livello, e la run si accorcia. Al livello 3 quasi il doppio."},
	{"id": "giove_che_migra", "gruppo": GRUPPO_DEL_CAPITOLO_6, "dal_capitolo": 6, "nome": "Giove che migra",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Giove scende verso la stella e poi torna indietro, e stringe la materia dei pianeti di roccia: nella run del Sole, dopo i quattro giganti, la zona calda riceve un quarto di polvere in più a ogni livello. Al livello 3 quasi il doppio."},
	# I nodi di capitolo del capitolo 7 (R-COS-970, R-COS-984, R-COS-985, R-COS-986), dal capitolo 7, nel loro gruppo dopo
	# quello del capitolo 6 (R-COS-988). Potenziano la mappa della ragnatela; i conti li fa ragnatela.gd (R-COS-1005,
	# R-COS-1006). I livelli e gli effetti sono quelli di R-COS-1001, i costi la scala del capitolo 7 (R-COS-1002): 103,
	# 207 e 413. Sessione 9b-13.
	{"id": "flusso_guidato", "gruppo": GRUPPO_DEL_CAPITOLO_7, "dal_capitolo": 7, "nome": "Flusso guidato",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Negli ammassi la materia arriva soprattutto lungo i filamenti: il filamento che tocchi porta più flusso, perché la parte degli altri quattro cala di un quinto a ogni livello. Al livello 3 il filamento toccato porta tre quarti del flusso invece della metà."},
	{"id": "pozzi_di_materia_oscura", "gruppo": GRUPPO_DEL_CAPITOLO_7, "dal_capitolo": 7,
		"nome": "Pozzi di materia oscura", "scala": "capitolo", "livelli": 3,
		"effetto": "La massa degli ammassi è soprattutto materia oscura: le soglie che accendono un nodo della mappa e lo fanno ammasso calano di un quinto a ogni livello. Al livello 3 circa la metà."},
	{"id": "galassie_che_cadono", "gruppo": GRUPPO_DEL_CAPITOLO_7, "dal_capitolo": 7, "nome": "Galassie che cadono",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Gli ammassi crescono raccogliendo galassie lungo i filamenti: una copia di [voce:Galassia a disco] arriva a un nodo con un quinto di massa in meno a ogni livello. Al livello 3 basta circa la metà."},
]


# --- i costi della scala dei nodi di capitolo (R-COS-1002, R-COS-1009, numeri di R-COS-1015) ---
## B, il costo del primo livello dei nodi di un capitolo, e la quota della metallicita del capitolo divisa per le parti
## di B di tutti i suoi nodi. La metallicita del capitolo e la scala fissa della ritaratura (R-COS-1016).
const QUOTA_DEI_COSTI := 0.34
const METALLICITA_DEI_CAPITOLI := {3: 521.0, 4: 1572.0, 5: 2132.0, 7: 6384.0}
## I nodi degli eventi dei capitoli 1, 2 e 3 usano la B del capitolo 3: i capitoli 1 e 2 insieme danno 40 di
## metallicita, e i loro nodi si pagano dal capitolo 3 (R-COS-1009).
const CAPITOLO_DEI_COSTI_DEGLI_EVENTI := 3
## I nodi degli eventi hanno dieci livelli (R-COS-1008). La frequenza e i Grumi piu grossi costano da B/4 al livello 1
## a 4B al livello 10, la raccolta da B/2 a 8B: ogni livello per 16 alla un nono, circa 1,36.
const LIVELLI_DEI_NODI_DEGLI_EVENTI := 10
const SCALE_DEGLI_EVENTI := {"frequenza": [0.25, 4.0], "raccolta": [0.5, 8.0]}

## I costi dei nodi degli eventi prima della 2.4.0 (R-COS-799, R-COS-893, R-COS-918): servono solo a convertire un
## salvataggio di prima. Scelta di design, il rimborso: i nodi tornano a zero e la metallicita spesa torna spendibile.
const COSTI_DEI_NODI_DEGLI_EVENTI_DI_PRIMA := {"grumo_frequenza": [2, 3, 5], "grumo_ricompensa": [2, 3, 5],
	"grumo_raccolta": [6], "berillio_frequenza": [3, 5, 8], "berillio_raccolta": [10], "raggio_frequenza": [3, 5, 8],
	"raggio_raccolta": [12], "brillamento_frequenza": [3, 5, 8], "brillamento_raccolta": [10], "lampo_raccolta": [10]}
## Il segno, nel salvataggio, che i nodi degli eventi hanno gia i dieci livelli.
const FORMA_DEI_NODI_DEGLI_EVENTI := "dieci livelli"

## I nodi che si aprono con la metallicita totale (R-COS-316, R-COS-364). La soglia Polvere e quella della
## ritaratura (R-COS-1015), come nel simulatore (soglia_capitolo_5). I numeri sono quelli delle regole che le soglie
## aprono, in classi.gd e capitolo_4.gd: prima stavano scritti anche qui (prompt 81).
const SOGLIE := [
	{"nome": "Raffreddamento del gas", "soglia": Classi.SOGLIA_DEL_RAFFREDDAMENTO, "effetto": "Apre la stella di massa intermedia, dal capitolo 2."},
	{"nome": "Polvere", "soglia": Capitolo4.SOGLIA_POLVERE, "effetto": "Apre il capitolo 5."},
]

# --- gli effetti, dal simulatore ---
const FATTORE_CNO := 1.5
const FATTORE_INNESCO := 2.0
## Arricchimento chimico: i livelli gia comprati a inizio run, uno per generatore, per ogni livello del nodo.
const SCALA_ARRICCHIMENTO := [[5, 5, 2, 0, 0, 0, 0], [10, 10, 4, 2, 0, 0, 0], [15, 15, 6, 4, 2, 0, 0],
	[20, 20, 8, 6, 4, 2, 0], [25, 25, 10, 8, 6, 4, 0], [25, 25, 12, 10, 8, 6, 2]]
## Venti stellari: 0,1 di metallicita al minuto per livello, per (1 + totale / 100) alla 0,7; al
## massimo meta della metallicita della formula.
const VENTI_AL_MINUTO := 0.1
const VENTI_DIVISORE := 100.0
const VENTI_ESPONENTE := 0.7
const VENTI_TETTO := 0.5
## Rotazione: azoto pari al 5% del carbonio prodotto, diviso (1 + totale / 100).
const ROTAZIONE_QUOTA := 0.05
const ROTAZIONE_DIVISORE := 100.0
## Eventi (R-COS-1008): ogni livello della frequenza moltiplica l'attesa per 0,512 alla un decimo, circa 0,935, cosi
## al livello 10 l'attesa e 0,512 volte, come prima al livello 3; ogni livello dei Grumi piu grossi da il 15% d'idrogeno
## in piu, cosi al livello 10 il Grumo da 2,5 volte. Il numero e scritto intero perche una costante non chiama pow().
const FREQUENZA_PER_LIVELLO := 0.9352484478226213
const RICOMPENSA_PER_LIVELLO := 0.15
## Il passo dei nodi di capitolo (R-COS-1001): ogni livello moltiplica per 1,25 la grandezza su cui agisce, o per 0,8,
## cioe 1 / 1,25, una soglia.
const PASSO_DEI_NODI_DI_CAPITOLO := 1.25
## Il nodo della frequenza e quello della raccolta automatica di ogni evento.
const NODI_DEGLI_EVENTI := {
	"Grumo di gas in caduta": {"frequenza": "grumo_frequenza", "raccolta": "grumo_raccolta"},
	"Berillio-8": {"frequenza": "berillio_frequenza", "raccolta": "berillio_raccolta"},
	"Raggio cosmico": {"frequenza": "raggio_frequenza", "raccolta": "raggio_raccolta"},
	"Brillamento di nana rossa": {"frequenza": "brillamento_frequenza", "raccolta": "brillamento_raccolta"},
	# Il Lampo ha solo la raccolta (R-COS-915).
	"Lampo gamma e onda gravitazionale": {"raccolta": "lampo_raccolta"},
	"Galassia nana in arrivo": {"frequenza": "galassia_nana_frequenza", "raccolta": "galassia_nana_raccolta"},
	"Collisione nel disco di detriti": {"frequenza": "collisione_frequenza", "raccolta": "collisione_raccolta"},
	"Sciame di meteore": {"frequenza": "sciame_frequenza", "raccolta": "sciame_raccolta"},
	"Scontro tra ammassi": {"frequenza": "scontro_frequenza", "raccolta": "scontro_raccolta"},
}

## I livelli comprati di ogni nodo, per id.
var livelli: Dictionary = {}
## La metallicita spendibile che un salvataggio di prima della 2.4.0 restituisce (i nodi degli eventi rimborsati): la
## partita la aggiunge alla spendibile quando rilegge il salvataggio.
var rimborso := 0


func livello(id: String) -> int:
	return livelli.get(id, 0)


static func dati_del_nodo(id: String) -> Dictionary:
	for n in NODI:
		if n["id"] == id:
			return n
	return {}


## Il testo dell'effetto di un nodo, come lo legge il giocatore prima dei nomi a schermo (Nomi.effetto_del_nodo): i
## numeri scritti "{nome}" vengono dalle costanti della logica che li usa (i nodi del Tocco, da tocco.gd).
## String.format sostituisce ogni "{chiave}" del testo con il valore della chiave nel dizionario; i segni "{1}" dei
## nomi degli elementi non sono chiavi del dizionario, e restano per Nomi.
static func effetto_del_nodo(id: String) -> String:
	return String(dati_del_nodo(id)["effetto"]).format({
		"secondi_di_gas": _elenco_con_o(Tocco.SECONDI_DI_GAS),
		"riserva_massima": _cifra(Tocco.RISERVA_MASSIMA),
		"ricarica_secondi": _cifra(Tocco.RICARICA_SECONDI),
		"bonus_del_calore": _elenco_con_o(Tocco.BONUS_DEL_CALORE.map(func(b): return b * 100.0), "+", "%"),
		"secondi_di_gonfiore": _cifra(Tocco.SECONDI_DI_GONFIORE),
		"secondi_di_pulsazione": _elenco_con_o(Tocco.SECONDI_DI_PULSAZIONE),
	})


## Un numero come lo scrive un testo: senza decimali se e intero, con la virgola se no (1,5). snappedf arrotonda al
## centesimo, perche 0,1 x 100 da 10,000000000000002.
static func _cifra(x: float) -> String:
	var arrotondato := snappedf(x, 0.01)
	if arrotondato == floorf(arrotondato):
		return str(int(arrotondato))
	return String.num(arrotondato).replace(".", ",")


## I numeri dei livelli di un nodo in un elenco: "3, 6 o 9"; "+10%, +20% o +30%" con il prima e il dopo.
static func _elenco_con_o(valori: Array, prima: String = "", dopo: String = "") -> String:
	var parti: Array = valori.map(func(x): return prima + _cifra(x) + dopo)
	if parti.size() < 2:
		return ", ".join(parti)
	return ", ".join(parti.slice(0, parti.size() - 1)) + " o " + parti[-1]


static func livello_massimo(id: String) -> int:
	return costi_del_nodo(id).size()


## B, il costo del primo livello dei nodi di un capitolo (R-COS-1002): la quota della metallicita del capitolo, divisa
## per le parti di B di tutti i nodi di capitolo del capitolo (7 per un nodo a tre livelli, 4 per uno a un livello).
static func base_dei_costi(capitolo: int) -> float:
	# Il capitolo 6 ha la scala del capitolo 5 (R-COS-1002, 03-bilanciamento-albero.md): i suoi nodi costano come quelli.
	if capitolo == 6:
		return base_dei_costi(5)
	var parti := 0
	for n in NODI:
		if n.get("scala", "") == "capitolo" and int(n["dal_capitolo"]) == capitolo:
			for p in _parti_del_nodo(int(n["livelli"])):
				parti += p
	return QUOTA_DEI_COSTI * METALLICITA_DEI_CAPITOLI[capitolo] / parti


## Le parti di B dei livelli di un nodo di capitolo: ogni livello il doppio del precedente, 1, 2 e 4; un nodo a un
## livello solo costa come il terzo livello degli altri, 4.
static func _parti_del_nodo(quanti_livelli: int) -> Array:
	if quanti_livelli == 1:
		return [4]
	var parti := []
	for k in quanti_livelli:
		parti.append(int(pow(2, k)))
	return parti


## I costi di tutti i livelli di un nodo, in metallicita spendibile. I nodi con "costi" li hanno scritti; quelli con
## "scala" li calcolano come il simulatore, e li arrotondano all'intero piu vicino (R-COS-1002, R-COS-1009), come il
## simulatore dal passo 7c (A-COS-188).
static func costi_del_nodo(id: String) -> Array:
	var n := dati_del_nodo(id)
	if n.has("costi"):
		return n["costi"]
	var costi := []
	match String(n["scala"]):
		"capitolo":
			var b := base_dei_costi(int(n["dal_capitolo"]))
			for p in _parti_del_nodo(int(n["livelli"])):
				costi.append(int(roundf(b * p)))
		_:
			# Gli eventi dei capitoli 1-3 usano la B del capitolo 3; quelli dei capitoli dopo la B del loro (R-COS-1009).
			var b_degli_eventi := base_dei_costi(int(n.get("capitolo_dei_costi", CAPITOLO_DEI_COSTI_DEGLI_EVENTI)))
			var primo: float = SCALE_DEGLI_EVENTI[n["scala"]][0]
			var ultimo: float = SCALE_DEGLI_EVENTI[n["scala"]][1]
			var passo := pow(ultimo / primo, 1.0 / (LIVELLI_DEI_NODI_DEGLI_EVENTI - 1))
			for k in LIVELLI_DEI_NODI_DEGLI_EVENTI:
				costi.append(int(roundf(b_degli_eventi * primo * pow(passo, k))))
	return costi


## Il costo del prossimo livello, o -1 se il nodo e al massimo.
func costo(id: String) -> int:
	var costi := costi_del_nodo(id)
	var l := livello(id)
	return costi[l] if l < costi.size() else -1


func aggiungi_livello(id: String) -> void:
	livelli[id] = livello(id) + 1


# --- gli effetti che la partita legge ---

func idrogeno_per_tap(base: float) -> float:
	return base * pow(FATTORE_INNESCO, livello("innesco"))


func fattore_cno() -> float:
	return pow(FATTORE_CNO, livello("cno"))


## I livelli con cui parte la run (Arricchimento chimico): sette numeri, uno per generatore.
func livelli_di_partenza() -> Array:
	var l := livello("arricchimento")
	return SCALA_ARRICCHIMENTO[l - 1].duplicate() if l > 0 else [0, 0, 0, 0, 0, 0, 0]


## La metallicita dei venti di una run, prima di arrotondarla: dipende dai minuti dall'accensione e
## dalla metallicita totale prima del reset; al massimo meta della formula.
func venti(minuti_da_accensione: float, totale: float, formula: float) -> float:
	var l := livello("venti")
	if l == 0:
		return 0.0
	var al_minuto := VENTI_AL_MINUTO * l * pow(1.0 + totale / VENTI_DIVISORE, VENTI_ESPONENTE)
	return minf(al_minuto * minuti_da_accensione, VENTI_TETTO * formula)


## L'azoto della Rotazione, dal carbonio prodotto nella run.
func azoto(carbonio: float, totale: float) -> float:
	if livello("rotazione") == 0:
		return 0.0
	return ROTAZIONE_QUOTA * carbonio / (1.0 + totale / ROTAZIONE_DIVISORE)


## Vero se c'e almeno un nodo del Tocco: solo allora il tocco sulla stella accesa da qualcosa.
func ha_nodi_del_tocco() -> bool:
	return livello("tocco_gas") + livello("tocco_calore") + livello("tocco_pulsazione") > 0


func acquisto_automatico() -> bool:
	return livello("rotazione") > 0


func reset_automatico() -> bool:
	return livello("reset_auto") > 0


## Per quanto si moltiplica l'attesa tra due comparse dell'evento: circa 0,935 a ogni livello della frequenza
## (R-COS-1008). Un evento senza nodi vale 1.
func fattore_frequenza(evento: String) -> float:
	if not NODI_DEGLI_EVENTI.has(evento) or not NODI_DEGLI_EVENTI[evento].has("frequenza"):
		return 1.0
	return pow(FREQUENZA_PER_LIVELLO, livello(NODI_DEGLI_EVENTI[evento]["frequenza"]))


## Vero se l'evento ha la raccolta automatica, a qualunque livello (R-COS-346).
func raccolta_automatica(evento: String) -> bool:
	return livello_della_raccolta(evento) > 0


## Il livello della raccolta automatica dell'evento, da 0 a 10 (R-COS-346, R-COS-1008).
func livello_della_raccolta(evento: String) -> int:
	return livello(NODI_DEGLI_EVENTI[evento]["raccolta"]) if NODI_DEGLI_EVENTI.has(evento) else 0


## Vero se la raccolta automatica dell'evento raccoglie l'evento non toccato numero "numero", contato da 0
## dall'inizio della partita (R-COS-1010): il livello L su dieci ne raccoglie L su dieci, a turno, senza caso. Lo
## raccoglie quando L per (numero + 1) diviso 10, per difetto, e piu grande di L per numero diviso 10, per difetto.
func raccoglie(evento: String, numero: int) -> bool:
	var l := livello_della_raccolta(evento)
	return (numero + 1) * l / LIVELLI_DEI_NODI_DEGLI_EVENTI > numero * l / LIVELLI_DEI_NODI_DEGLI_EVENTI


## Per quanto si moltiplica l'idrogeno di un Grumo di gas in caduta: il 15% in piu a ogni livello (R-COS-1008).
func fattore_grumo() -> float:
	return 1.0 + RICOMPENSA_PER_LIVELLO * livello("grumo_ricompensa")


# --- gli effetti dei nodi del capitolo 3 (R-COS-1001) ---

## Accensione precoce (R-COS-972): l'idrogeno che serve a una nova, per 0,8 a ogni livello.
func soglia_della_nova(soglia: float) -> float:
	return soglia * pow(1.0 / PASSO_DEI_NODI_DI_CAPITOLO, livello("accensione_precoce"))


## Trasferimento di massa (R-COS-974): per quanto si moltiplica l'idrogeno che arriva al compagno, 1,25 a ogni
## livello, senza toglierne di piu alla stella.
func fattore_del_trasferimento() -> float:
	return pow(PASSO_DEI_NODI_DI_CAPITOLO, livello("trasferimento_di_massa"))


## Inviluppo comune (R-COS-973): le ricette che il banco fa in una run, una, due con il nodo, anche offline.
func ricette_per_run() -> int:
	return 1 + livello("inviluppo_comune")


# --- gli effetti dei nodi del capitolo 4 (R-COS-1001) ---

## Le copie di buco nero stellare che il buco nero centrale toglie a ogni livello di Crescita per accrescimento
## (R-COS-976; PARAMETRI['nodi_di_capitolo']['copie_in_meno'] del simulatore).
const COPIE_IN_MENO_PER_LIVELLO := 2

## Stelle in ammassi (R-COS-975, R-COS-1005): per quanto si moltiplica la massa che la stella porta al censimento
## galattico, 1,25 a ogni livello.
func fattore_delle_stelle_in_ammassi() -> float:
	return pow(PASSO_DEI_NODI_DI_CAPITOLO, livello("stelle_in_ammassi"))


## Crescita per accrescimento (R-COS-976): le copie di buco nero stellare della ricetta del buco nero centrale, due in
## meno a ogni livello, almeno una, come nel simulatore (copie_del_buco_nero_centrale).
func copie_del_buco_nero_centrale(copie: int) -> int:
	return maxi(1, copie - COPIE_IN_MENO_PER_LIVELLO * livello("crescita_per_accrescimento"))


## Spinta lunga (R-COS-977): le run della spinta della Fusione con una galassia nana, una, due con il nodo.
func run_della_spinta() -> int:
	return 1 + livello("spinta_lunga")


# --- gli effetti dei nodi del capitolo 5 (R-COS-1001) ---

## Compagna larga (R-COS-981): la polvere del disco con un resto al posto compagno sale di un terzo di cio che perde a
## ogni livello, da 0,34 a 0,56, 0,78 e 1 (PARAMETRI['nodi_di_capitolo']['nodi']['compagna_larga'] del simulatore).
const LIVELLI_DELLA_COMPAGNA_LARGA := 3

## Gli effetti dei nodi del capitolo 5 sul disco, come il simulatore (nodi_della_ritaratura.effetti_del_disco): "fredda"
## e "calda" la massa al secondo dei nuclei, 1,25 alla somma dei livelli di Linea della neve e Accrescimento di ciottoli
## per la zona fredda, di Accrescimento di ciottoli per la calda (R-COS-978, R-COS-979); "gas" la durata del gas, con
## Ambiente tranquillo (R-COS-980); "compagno" la parte della polvere con un resto al posto, con Compagna larga
## (R-COS-981). Un effetto a livello 0 non c'e, come nel simulatore.
func effetti_del_disco() -> Dictionary:
	var effetti := {}
	var fredda := livello("linea_della_neve") + livello("accrescimento_di_ciottoli")
	if fredda > 0:
		effetti["fredda"] = pow(PASSO_DEI_NODI_DI_CAPITOLO, fredda)
	if livello("accrescimento_di_ciottoli") > 0:
		effetti["calda"] = pow(PASSO_DEI_NODI_DI_CAPITOLO, livello("accrescimento_di_ciottoli"))
	if livello("ambiente_tranquillo") > 0:
		effetti["gas"] = pow(PASSO_DEI_NODI_DI_CAPITOLO, livello("ambiente_tranquillo"))
	# I nodi del capitolo 6 sulla run del Sole (R-COS-982, R-COS-983): la polvere, e quella della zona calda dopo i giganti.
	if livello("nebulosa_massiccia") > 0:
		effetti["sole"] = pow(PASSO_DEI_NODI_DI_CAPITOLO, livello("nebulosa_massiccia"))
	if livello("giove_che_migra") > 0:
		effetti["giove"] = pow(PASSO_DEI_NODI_DI_CAPITOLO, livello("giove_che_migra"))
	var l := livello("compagna_larga")
	if l > 0:
		effetti["compagno"] = Disco.POLVERE_CON_COMPAGNO + l * (1.0 - Disco.POLVERE_CON_COMPAGNO) / LIVELLI_DELLA_COMPAGNA_LARGA
	return effetti


func a_dizionario() -> Dictionary:
	return {"livelli": livelli.duplicate(), "nodi_degli_eventi": FORMA_DEI_NODI_DEGLI_EVENTI}


## Rilegge l'albero. Un salvataggio di prima della 2.4.0 non ha il segno "nodi_degli_eventi": i suoi nodi degli
## eventi avevano tre livelli (la frequenza e i Grumi piu grossi) o uno (la raccolta), con i costi di prima. La
## conversione, scelta di design: i nodi degli eventi tornano a zero, e la metallicita spesa per loro torna
## spendibile ("rimborso", che la partita aggiunge). Gli altri nodi restano come sono.
static func da_dizionario(d: Dictionary) -> Albero:
	var a := Albero.new()
	for id in d.get("livelli", {}):
		a.livelli[id] = int(d["livelli"][id])
	if d.get("nodi_degli_eventi", "") != FORMA_DEI_NODI_DEGLI_EVENTI:
		for id in COSTI_DEI_NODI_DEGLI_EVENTI_DI_PRIMA:
			var costi_di_prima: Array = COSTI_DEI_NODI_DEGLI_EVENTI_DI_PRIMA[id]
			for l in mini(a.livello(id), costi_di_prima.size()):
				a.rimborso += int(costi_di_prima[l])
			a.livelli.erase(id)
	return a
