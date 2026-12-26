class_name Albero
extends RefCounted
## L'albero del Cosmo: i livelli dei nodi comprati e i numeri dei loro effetti. E logica: la partita
## legge gli effetti (quanto vale un tap, quanto rende la fusione dell'idrogeno...) e compra i nodi;
## la vista (vista/schermata_albero.gd) disegna l'albero.
##
## I numeri vengono da docs/cosmo/03-bilanciamento.md, sezione Albero del Cosmo (R-COS-364), e da
## PARAMETRI['nodi'] di tools/cosmo_multirun.py. I nodi degli eventi hanno dieci livelli (R-COS-1008, dalla ritaratura
## di R-COS-1015) e il capitolo 3 ha i suoi nodi (R-COS-970): i loro costi non sono scritti qui uno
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
## Il titolo del gruppo dei nodi del capitolo 7, dopo quello del capitolo 6 (R-COS-988).
const GRUPPO_DEL_CAPITOLO_7 := "Capitolo 7, Oltre la galassia"

## I nodi che si comprano, nell'ordine della lista. "costi" e il costo di ogni livello, in
## metallicita spendibile; quanti sono dice quanti livelli ha il nodo.
const NODI := [
	# Il Ciclo CNO e il nodo Azoto dell'albero degli elementi, con gli stessi cinque livelli, lo stesso effetto e gli stessi
	# costi (R-COS-1453); l'id resta "cno", la chiave del salvataggio e del simulatore.
	{"id": "cno", "nome": "Azoto", "costi": [2, 3, 4, 6, 8],
		"effetto": "Fusione dell'idrogeno produce {ora}."},
	{"id": "arricchimento", "nome": "Arricchimento chimico", "costi": [3, 4, 6, 8, 11, 15],
		"effetto": "La run parte con livelli già comprati: {ora}."},
	{"id": "innesco", "nome": "Innesco rapido", "costi": [2, 3, 5],
		"effetto": "Ogni tap vale {ora}: l'innesco dura {secondi} secondi."},
	{"id": "venti", "nome": "Venti stellari", "costi": [8, 16, 32],
		"effetto": "I venti danno {ora} di metallicità al minuto, fino a metà di quella del reset."},
	{"id": "rotazione", "nome": "Rotazione", "costi": [10],
		"effetto": "La stella fa anche azoto, e puoi usare l'acquisto automatico."},
	{"id": "reset_auto", "nome": "Reset automatico", "costi": [20],
		"effetto": "La supernova parte da sola a fine vita."},
	# I nodi del tocco sulla stella accesa, sotto Tocco (Proposta): senza, il
	# tocco sulla stella accesa non da niente (R-COS-791). Non hanno una versione automatica: sono il
	# ramo di chi gioca attivo. I numeri sono in tocco.gd; costi segnaposto. Nei loro effetti i numeri si scrivono
	# "{nome}", e effetto_del_nodo li prende da tocco.gd: un numero scritto a mano qui resterebbe indietro quando tocco.gd
	# cambia (R-COS-1011). Lo stesso per tutti i nodi con piu livelli: "{ora}" e il valore del livello, da numeri_dell_effetto (R-COS-1667).
	# La Pioggia di gas (R-COS-1876, R-COS-1879): dieci livelli e nessuna riserva. I costi sono quelli del simulatore
	# (PARAMETRI['nodi']['tocco_gas']): i primi tre 2, 4 e 6, poi crescono per 1,36 a livello (A-COS-247).
	{"id": "tocco_gas", "gruppo": "Tocco", "nome": "Pioggia di gas", "costi": [2, 4, 6, 8, 11, 15, 21, 28, 38, 52],
		"effetto": "Ogni tocco fa cadere il gas di {ora} secondi, senza limite: tenendo premuto ne fa {tocchi_al_secondo} al secondo."},
	{"id": "tocco_calore", "gruppo": "Tocco", "nome": "Compressione del nucleo", "costi": [3, 5, 8],
		"effetto": "Ogni tocco scalda il nucleo e alza le fusioni fino a {ora}; troppo calore gonfia la stella per {secondi_di_gonfiore} secondi."},
	# La Pulsazione si compra solo da 94 di metallicita totale: le pulsazioni delle stelle massicce
	# (beta Cephei) partono da Z = 0,007, meta della metallicita della Galassia, che sulla scala della
	# metallicita del gioco (R-COS-930: 20 punti per ogni fattore 10, 40 a [Fe/H] -3) vale 94. Scelta di design.
	{"id": "tocco_pulsazione", "gruppo": "Tocco", "nome": "Pulsazione", "costi": [3, 5, 8], "soglia_totale": 94.0,
		"effetto": "Il primo tocco di ogni pulsazione, a stella stretta, dà {ora} secondi delle fusioni."},
	# Negli effetti un evento o una voce si scrive "[voce:nome umano]": a schermo prende il nome che gli da Nomi.voce,
	# il nome descrittivo, come l'evento a schermo (R-COS-854; A-COS-194, scelta di design "Descrittivo per tutti").
	# I potenziamenti degli eventi, un nodo per potenziamento, sotto Eventi (R-COS-745). Frequenza e
	# raccolta automatica per tutti; la ricompensa solo per il Grumo, perche quella del Raggio cosmico la
	# decide la tavola (R-COS-347) e quella di Berillio-8 e la sua voce. Costi segnaposto (Proposta).
	{"id": "grumo_frequenza", "gruppo": "Eventi", "evento": "Grumo di gas in caduta", "nome": "Grumi più frequenti",
		"scala": "frequenza", "effetto": "[voce:Grumo di gas in caduta] più spesso: attesa {ora}."},
	{"id": "grumo_ricompensa", "gruppo": "Eventi", "evento": "Grumo di gas in caduta", "nome": "Grumi più grossi",
		"scala": "frequenza", "effetto": "[voce:Grumo di gas in caduta] più grosso: gas {ora}."},
	{"id": "grumo_raccolta", "gruppo": "Eventi", "evento": "Grumo di gas in caduta", "nome": "Grumi raccolti",
		"scala": "raccolta", "effetto": "[voce:Grumo di gas in caduta]: {ora} su dieci arrivano anche senza tocco."},
	{"id": "berillio_frequenza", "gruppo": "Eventi", "evento": "Berillio-8", "nome": "Berillio-8 più frequente",
		"scala": "frequenza", "effetto": "[voce:Berillio-8] più spesso: attesa {ora}."},
	{"id": "berillio_raccolta", "gruppo": "Eventi", "evento": "Berillio-8", "nome": "Berillio-8 raccolto",
		"scala": "raccolta", "effetto": "[voce:Berillio-8]: {ora} su dieci arrivano anche senza tocco."},
	{"id": "raggio_frequenza", "gruppo": "Eventi", "evento": "Raggio cosmico", "nome": "Raggi più frequenti",
		"scala": "frequenza", "effetto": "[voce:Raggio cosmico] più spesso: attesa {ora}."},
	{"id": "raggio_raccolta", "gruppo": "Eventi", "evento": "Raggio cosmico", "nome": "Raggi raccolti",
		"scala": "raccolta", "effetto": "[voce:Raggio cosmico]: {ora} su dieci arrivano anche senza tocco."},
	# I due nodi del Brillamento di nana rossa (scelta di design del 2026-11-24, Proposta): come quelli di
	# Berillio-8, l'evento gemello, con gli stessi costi. "dal_capitolo" dice da quale capitolo il nodo
	# c'e: prima non si vede nella lista e non si compra, per non nominare la nana rossa prima del tempo.
	{"id": "brillamento_frequenza", "gruppo": "Eventi", "evento": "Brillamento di nana rossa", "dal_capitolo": 2,
		"nome": "Brillamenti più frequenti", "scala": "frequenza",
		"effetto": "[voce:Brillamento di nana rossa] più spesso: attesa {ora}."},
	{"id": "brillamento_raccolta", "gruppo": "Eventi", "evento": "Brillamento di nana rossa", "dal_capitolo": 2,
		"nome": "Brillamenti raccolti", "scala": "raccolta",
		"effetto": "[voce:Brillamento di nana rossa]: {ora} su dieci arrivano anche senza tocco."},
	# Il nodo del Lampo gamma e onda gravitazionale (R-COS-915, R-COS-918): solo la raccolta automatica, perche il
	# Lampo compare a ogni kilonova e la sua frequenza non si compra. Dal capitolo 3, con l'evento.
	{"id": "lampo_raccolta", "gruppo": "Eventi", "evento": "Lampo gamma e onda gravitazionale", "dal_capitolo": 3,
		"nome": "Lampi raccolti", "scala": "raccolta",
		"effetto": "[voce:Lampo gamma e onda gravitazionale]: {ora} su dieci arrivano anche senza tocco."},
	# I due nodi della Galassia nana in arrivo (R-COS-915, R-COS-920): la frequenza e la raccolta automatica, dal
	# capitolo 4, con la scala dei costi del capitolo 4 (R-COS-1009: B 29,7). "capitolo_dei_costi" dice la scala.
	{"id": "galassia_nana_frequenza", "gruppo": "Eventi", "evento": "Galassia nana in arrivo", "dal_capitolo": 4,
		"capitolo_dei_costi": 4, "nome": "Galassie nane più frequenti", "scala": "frequenza",
		"effetto": "[voce:Galassia nana in arrivo] più spesso: attesa {ora}."},
	{"id": "galassia_nana_raccolta", "gruppo": "Eventi", "evento": "Galassia nana in arrivo", "dal_capitolo": 4,
		"capitolo_dei_costi": 4, "nome": "Galassie nane raccolte", "scala": "raccolta",
		"effetto": "[voce:Galassia nana in arrivo]: {ora} su dieci arrivano anche senza tocco."},
	# I due nodi della Collisione nel disco di detriti (R-COS-898, R-COS-902): la frequenza e la raccolta automatica, dal
	# capitolo 5, dopo quelli della Galassia nana, con la scala dei costi del capitolo 5 (R-COS-1009: B 25,9).
	{"id": "collisione_frequenza", "gruppo": "Eventi", "evento": "Collisione nel disco di detriti", "dal_capitolo": 5,
		"capitolo_dei_costi": 5, "nome": "Collisioni più frequenti", "scala": "frequenza",
		"effetto": "[voce:Collisione nel disco di detriti] più spesso: attesa {ora}."},
	{"id": "collisione_raccolta", "gruppo": "Eventi", "evento": "Collisione nel disco di detriti", "dal_capitolo": 5,
		"capitolo_dei_costi": 5, "nome": "Collisioni raccolte", "scala": "raccolta",
		"effetto": "[voce:Collisione nel disco di detriti]: {ora} su dieci arrivano anche senza tocco."},
	# I due nodi dello Sciame di meteore (R-COS-915, R-COS-920): la frequenza e la raccolta automatica, dal capitolo 6, dopo
	# quelli della Collisione, con la scala dei costi del capitolo 6, che e quella del capitolo 5 (R-COS-1009: B 25,9).
	{"id": "sciame_frequenza", "gruppo": "Eventi", "evento": "Sciame di meteore", "dal_capitolo": 6,
		"capitolo_dei_costi": 6, "nome": "Sciami più frequenti", "scala": "frequenza",
		"effetto": "[voce:Sciame di meteore] più spesso: attesa {ora}."},
	{"id": "sciame_raccolta", "gruppo": "Eventi", "evento": "Sciame di meteore", "dal_capitolo": 6,
		"capitolo_dei_costi": 6, "nome": "Sciami raccolti", "scala": "raccolta",
		"effetto": "[voce:Sciame di meteore]: {ora} su dieci arrivano anche senza tocco, il primo con [voce:Comete]."},
	# I due nodi dello Scontro tra ammassi (R-COS-898, R-COS-902): la frequenza e la raccolta automatica, dal capitolo 7,
	# dopo quelli dello Sciame, con la scala dei costi del capitolo 7 (R-COS-1009: B 103,4).
	{"id": "scontro_frequenza", "gruppo": "Eventi", "evento": "Scontro tra ammassi", "dal_capitolo": 7,
		"capitolo_dei_costi": 7, "nome": "Scontri più frequenti", "scala": "frequenza",
		"effetto": "[voce:Scontro tra ammassi] più spesso: attesa {ora}."},
	{"id": "scontro_raccolta", "gruppo": "Eventi", "evento": "Scontro tra ammassi", "dal_capitolo": 7,
		"capitolo_dei_costi": 7, "nome": "Scontri raccolti", "scala": "raccolta",
		"effetto": "[voce:Scontro tra ammassi]: {ora} su dieci arrivano anche senza tocco."},
	# I nodi di capitolo del capitolo 3 (R-COS-970, R-COS-972, R-COS-973, R-COS-974), in un gruppo con il titolo del
	# capitolo, dopo Eventi (R-COS-988): ci sono dal capitolo 3. Potenziano lo strumento nuovo del capitolo, il posto
	# "compagno" e il banco. I livelli e gli effetti sono quelli di R-COS-1001, i costi la scala del capitolo 3
	# (R-COS-1002): tre livelli che costano B, 2B e 4B, e un nodo a un livello solo che costa 4B.
	{"id": "accensione_precoce", "gruppo": GRUPPO_DEL_CAPITOLO_3, "dal_capitolo": 3, "nome": "Accensione precoce",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Le novae partono con {ora} d'idrogeno, e ce ne sono di più per run."},
	{"id": "inviluppo_comune", "gruppo": GRUPPO_DEL_CAPITOLO_3, "dal_capitolo": 3, "nome": "Inviluppo comune",
		"scala": "capitolo", "livelli": 1,
		"effetto": "Due ricette per run, anche offline."},
	{"id": "trasferimento_di_massa", "gruppo": GRUPPO_DEL_CAPITOLO_3, "dal_capitolo": 3, "nome": "Trasferimento di massa",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Al compagno arriva idrogeno {ora}, e la stella non ne perde di più."},
	# Esplosioni ricche (R-COS-1862, R-COS-1866, R-COS-1867): un nodo nuovo del capitolo 3, tre livelli, passo 1,25, con
	# i costi extra degli altri nodi nuovi (10, 20 e 39): la B degli altri nodi del capitolo non cambia, come per Alone in crescita.
	{"id": "esplosioni_ricche", "gruppo": GRUPPO_DEL_CAPITOLO_3, "dal_capitolo": 3, "nome": "Esplosioni ricche",
		"scala": "capitolo", "livelli": 3, "costi": [10, 20, 39],
		"effetto": "Nel capitolo 3 ogni run dà metallicità {ora}."},
	# I nodi di capitolo del capitolo 4 (R-COS-970, R-COS-975, R-COS-976, R-COS-977), dal capitolo 4, nel loro gruppo dopo
	# quello del capitolo 3 (R-COS-988). Potenziano il censimento, il buco nero centrale e la spinta della Fusione. I
	# livelli e gli effetti sono quelli di R-COS-1001, i costi la scala del capitolo 4 (R-COS-1002): 30, 59 e 119.
	{"id": "stelle_in_ammassi", "gruppo": GRUPPO_DEL_CAPITOLO_4, "dal_capitolo": 4, "nome": "Stelle in ammassi",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Al censimento galattico ogni stella porta massa {ora}."},
	{"id": "crescita_per_accrescimento", "gruppo": GRUPPO_DEL_CAPITOLO_4, "dal_capitolo": 4,
		"nome": "Crescita per accrescimento", "scala": "capitolo", "livelli": 3,
		"effetto": "Il buco nero centrale consuma {ora} buchi neri stellari."},
	{"id": "spinta_lunga", "gruppo": GRUPPO_DEL_CAPITOLO_4, "dal_capitolo": 4, "nome": "Spinta lunga",
		"scala": "capitolo", "livelli": 1,
		"effetto": "La spinta della Fusione con una galassia nana dura due run."},
	# Gas riciclato (R-COS-1863, R-COS-1866, R-COS-1867): come Esplosioni ricche, per il tratto del capitolo 4, con i
	# costi extra 30, 59 e 119.
	{"id": "gas_riciclato", "gruppo": GRUPPO_DEL_CAPITOLO_4, "dal_capitolo": 4, "nome": "Gas riciclato",
		"scala": "capitolo", "livelli": 3, "costi": [30, 59, 119],
		"effetto": "Nel capitolo 4 ogni run dà metallicità {ora}."},
	# I nodi di capitolo del capitolo 5 (R-COS-970, da R-COS-978 a R-COS-981), dal capitolo 5, nel loro gruppo dopo quello
	# del capitolo 4 (R-COS-988). Potenziano il disco: i nuclei, il gas e la polvere con il compagno. I livelli e gli
	# effetti sono quelli di R-COS-1001, i costi la scala del capitolo 5 (R-COS-1002): 26, 52 e 104. Nel prototipo: R-COS-1343.
	{"id": "linea_della_neve", "gruppo": GRUPPO_DEL_CAPITOLO_5, "dal_capitolo": 5, "nome": "Linea della neve",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Nella zona fredda il nucleo cresce {ora}, con la stessa polvere."},
	{"id": "accrescimento_di_ciottoli", "gruppo": GRUPPO_DEL_CAPITOLO_5, "dal_capitolo": 5,
		"nome": "Accrescimento di ciottoli", "scala": "capitolo", "livelli": 3,
		"effetto": "I nuclei delle due zone crescono {ora}."},
	{"id": "ambiente_tranquillo", "gruppo": GRUPPO_DEL_CAPITOLO_5, "dal_capitolo": 5, "nome": "Ambiente tranquillo",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Il gas del disco dura {ora}."},
	{"id": "compagna_larga", "gruppo": GRUPPO_DEL_CAPITOLO_5, "dal_capitolo": 5, "nome": "Compagna larga",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Il disco tiene il {ora} della polvere."},
	# Disco massiccio (R-COS-1864, R-COS-1866): la polvere al secondo del disco, anche nella run del Sole, con i costi
	# extra 26, 52 e 104.
	{"id": "disco_massiccio", "gruppo": GRUPPO_DEL_CAPITOLO_5, "dal_capitolo": 5, "nome": "Disco massiccio",
		"scala": "capitolo", "livelli": 3, "costi": [26, 52, 104],
		"effetto": "Il disco fa polvere {ora} al secondo."},
	# I nodi di capitolo del capitolo 6 (R-COS-970, R-COS-982, R-COS-983), dal capitolo 6, nel loro gruppo dopo quello
	# del capitolo 5 (R-COS-988): si comprano prima della run del Sole. Potenziano la run del Sole. I livelli e gli
	# effetti sono quelli di R-COS-1001, i costi la scala del capitolo 6, che e quella del capitolo 5 (R-COS-1002): 26,
	# 52 e 104.
	{"id": "nebulosa_massiccia", "gruppo": GRUPPO_DEL_CAPITOLO_6, "dal_capitolo": 6, "nome": "Nebulosa massiccia",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Nella run del Sole il disco fa polvere {ora}, e la run è più corta."},
	{"id": "giove_che_migra", "gruppo": GRUPPO_DEL_CAPITOLO_6, "dal_capitolo": 6, "nome": "Giove che migra",
		"scala": "capitolo", "livelli": 3,
		"effetto": "Nella run del Sole, dopo i giganti, la zona calda riceve polvere {ora}."},
	# Polvere della zona fredda (R-COS-1865, R-COS-1866): la polvere che la run del Sole manda alla zona fredda, fino
	# all'ultimo dei quattro giganti, con i costi extra 26, 52 e 104.
	{"id": "polvere_della_zona_fredda", "gruppo": GRUPPO_DEL_CAPITOLO_6, "dal_capitolo": 6, "nome": "Polvere della zona fredda",
		"scala": "capitolo", "livelli": 3, "costi": [26, 52, 104],
		"effetto": "Nella run del Sole, fino all'ultimo gigante, la zona fredda riceve polvere {ora}."},
	# I nodi di capitolo del capitolo 7 (R-COS-970, R-COS-984, R-COS-985, R-COS-986), dal capitolo 7, nel loro gruppo dopo
	# quello del capitolo 6 (R-COS-988). Potenziano la mappa della ragnatela; i conti li fa ragnatela.gd (R-COS-1005,
	# R-COS-1006). I livelli e gli effetti sono quelli di R-COS-1001, i costi la scala del capitolo 7 (R-COS-1002): 103,
	# 207 e 413.
	# Con la mappa spinta dall'albero (R-COS-1838) i tre nodi hanno sei livelli: i primi tre costano le parti
	# 1, 2 e 4 della B ("livelli_della_scala"), gli altri tre 1,5 volte il livello prima. La B del capitolo non
	# cambia: conta solo le parti dei primi tre livelli.
	{"id": "flusso_guidato", "gruppo": GRUPPO_DEL_CAPITOLO_7, "dal_capitolo": 7, "nome": "Flusso guidato",
		"scala": "capitolo", "livelli": 6, "livelli_della_scala": 3,
		"effetto": "Il filamento che tocchi porta il {ora} del flusso."},
	{"id": "pozzi_di_materia_oscura", "gruppo": GRUPPO_DEL_CAPITOLO_7, "dal_capitolo": 7,
		"nome": "Pozzi di materia oscura", "scala": "capitolo", "livelli": 6, "livelli_della_scala": 3,
		"effetto": "Le soglie della mappa sono {ora}."},
	{"id": "galassie_che_cadono", "gruppo": GRUPPO_DEL_CAPITOLO_7, "dal_capitolo": 7, "nome": "Galassie che cadono",
		"scala": "capitolo", "livelli": 6, "livelli_della_scala": 3,
		"effetto": "Una copia di [voce:Galassia a disco] arriva a un nodo con massa {ora}."},
	# Alone in crescita (R-COS-1836, R-COS-1839): un nodo acceso fuori casa attira da fuori la mappa piu massa a
	# ogni livello, per 1,25. Sei livelli, con gli stessi costi dei tre nodi ("costi_come"): non conta nella B del capitolo.
	{"id": "alone_in_crescita", "gruppo": GRUPPO_DEL_CAPITOLO_7, "dal_capitolo": 7, "nome": "Alone in crescita",
		"scala": "capitolo", "livelli": 6, "costi_come": "flusso_guidato",
		"effetto": "Un nodo acceso attira massa {ora} da fuori la mappa."},
]


# --- l'albero degli elementi (docs/cosmo/01-design-albero-degli-elementi.md, R-COS-1438) ---
## L'albero degli elementi: ogni cosa e un nodo, con il suo genitore, il nodo che lo apre (R-COS-1438). Una riga per nodo
## della tabella "I nodi", nel suo ordine: "id" e il nome del nodo nel simulatore (il nodo di oggi, o il nome in
## minuscolo senza accenti; tools/cosmo/simulatore/albero_degli_elementi.py), "codice" la sua regola. I requisiti oltre al
## genitore sono letti dalla tabella: "aperto_dall_inizio" e "si_apre_giocando" (i nodi del tronco, che non si comprano,
## R-COS-1439, R-COS-1445), "anche" gli altri nodi che chiede (con "Sr nell'album", il nodo Stronzio), "metallicita_totale",
## "dal_capitolo", e quelli dei capitoli dopo (kilonove, porta, al_posto, prodotti, voci_di_pianeti, censimento, voci).
## "capitolo_dei_costi" e il capitolo dei suoi costi (R-COS-1647), dove la regola lo da.
## "fuori" segna i nodi dei capitoli dal 3 in poi, come nel simulatore: serve solo a confrontare la copia.
## I 42 nodi di oggi tengono il loro id, i loro costi e i loro effetti, in NODI (R-COS-1453): il Ciclo CNO e il nodo
## Azoto. La copia si confronta con i casi del simulatore (prove_dell_albero_degli_elementi.gd).
const NODI_DELL_ALBERO := [
	{"id": "idrogeno", "nome": "Idrogeno", "codice": "R-COS-1455", "tipo": "Elemento", "aperto_dall_inizio": true},
	{"id": "innesco", "nome": "Innesco rapido", "codice": "R-COS-1456", "tipo": "Potenziamento", "acquisti": 3, "genitore": "idrogeno"},
	{"id": "tocco_gas", "nome": "Pioggia di gas", "codice": "R-COS-1457", "tipo": "Potenziamento", "acquisti": 10, "genitore": "idrogeno"},
	{"id": "grumo_di_gas_in_caduta", "nome": "Grumo di gas in caduta", "codice": "R-COS-1458", "tipo": "Evento", "genitore": "idrogeno"},
	{"id": "grumo_frequenza", "nome": "Grumi più frequenti", "codice": "R-COS-1459", "tipo": "Potenziamento", "acquisti": 10, "genitore": "grumo_di_gas_in_caduta"},
	{"id": "grumo_ricompensa", "nome": "Grumi più grossi", "codice": "R-COS-1460", "tipo": "Potenziamento", "acquisti": 10, "genitore": "grumo_di_gas_in_caduta"},
	{"id": "grumo_raccolta", "nome": "Grumi raccolti", "codice": "R-COS-1461", "tipo": "Potenziamento", "acquisti": 10, "genitore": "grumo_di_gas_in_caduta"},
	{"id": "nube_troppo_piccola", "nome": "Nube troppo piccola", "codice": "R-COS-1462", "tipo": "Classe", "genitore": "raffreddamento_del_gas"},
	{"id": "stelle_di_popolazione_iii", "nome": "Stelle di Popolazione III", "codice": "R-COS-1463", "tipo": "Meccanica", "genitore": "idrogeno", "aperto_dall_inizio": true},
	{"id": "elio", "nome": "Elio", "codice": "R-COS-1464", "tipo": "Elemento", "genitore": "idrogeno", "aperto_dall_inizio": true},
	{"id": "tocco_calore", "nome": "Compressione del nucleo", "codice": "R-COS-1465", "tipo": "Potenziamento", "acquisti": 3, "genitore": "elio"},
	{"id": "berillio_8", "nome": "Berillio-8", "codice": "R-COS-1466", "tipo": "Evento", "genitore": "elio"},
	{"id": "berillio_frequenza", "nome": "Berillio-8 più frequente", "codice": "R-COS-1467", "tipo": "Potenziamento", "acquisti": 10, "genitore": "berillio_8"},
	{"id": "berillio_raccolta", "nome": "Berillio-8 raccolto", "codice": "R-COS-1468", "tipo": "Potenziamento", "acquisti": 10, "genitore": "berillio_8"},
	{"id": "carbonio", "nome": "Carbonio", "codice": "R-COS-1469", "tipo": "Elemento", "genitore": "elio", "aperto_dall_inizio": true},
	{"id": "ossigeno", "nome": "Ossigeno", "codice": "R-COS-1470", "tipo": "Elemento", "genitore": "carbonio", "si_apre_giocando": true},
	{"id": "cno", "nome": "Azoto", "codice": "R-COS-1471", "tipo": "Elemento", "acquisti": 5, "genitore": "carbonio"},
	{"id": "rotazione", "nome": "Rotazione", "codice": "R-COS-1472", "tipo": "Potenziamento", "genitore": "cno", "metallicita_totale": 10},
	{"id": "raggio_cosmico", "nome": "Raggio cosmico", "codice": "R-COS-1473", "tipo": "Evento", "genitore": "supernova_da_collasso", "anche": ["ossigeno"]},
	{"id": "litio", "nome": "Litio", "codice": "R-COS-1474", "tipo": "Elemento", "genitore": "elio", "aperto_dall_inizio": true},
	{"id": "berillio", "nome": "Berillio", "codice": "R-COS-1475", "tipo": "Elemento", "genitore": "raggio_cosmico"},
	{"id": "boro", "nome": "Boro", "codice": "R-COS-1476", "tipo": "Elemento", "genitore": "raggio_cosmico"},
	{"id": "raggio_frequenza", "nome": "Raggi più frequenti", "codice": "R-COS-1477", "tipo": "Potenziamento", "acquisti": 10, "genitore": "raggio_cosmico"},
	{"id": "raggio_raccolta", "nome": "Raggi raccolti", "codice": "R-COS-1478", "tipo": "Potenziamento", "acquisti": 10, "genitore": "raggio_cosmico"},
	{"id": "venti", "nome": "Venti stellari", "codice": "R-COS-1479", "tipo": "Potenziamento", "acquisti": 3, "genitore": "ferro", "metallicita_totale": 20},
	{"id": "raffreddamento_del_gas", "nome": "Raffreddamento del gas", "codice": "R-COS-1480", "tipo": "Potenziamento", "genitore": "ossigeno", "metallicita_totale": 40},
	{"id": "neon", "nome": "Neon", "codice": "R-COS-1481", "tipo": "Elemento", "genitore": "carbonio", "si_apre_giocando": true},
	{"id": "sodio", "nome": "Sodio", "codice": "R-COS-1482", "tipo": "Elemento", "genitore": "neon"},
	{"id": "alluminio", "nome": "Alluminio", "codice": "R-COS-1483", "tipo": "Elemento", "genitore": "neon"},
	{"id": "fosforo", "nome": "Fosforo", "codice": "R-COS-1484", "tipo": "Elemento", "genitore": "neon"},
	{"id": "cloro", "nome": "Cloro", "codice": "R-COS-1485", "tipo": "Elemento", "genitore": "neon"},
	{"id": "arricchimento", "nome": "Arricchimento chimico", "codice": "R-COS-1486", "tipo": "Potenziamento", "acquisti": 6, "genitore": "supernova_da_collasso", "metallicita_totale": 10},
	{"id": "riga_del_neon", "nome": "Riga del neon", "codice": "R-COS-1487", "tipo": "Meccanica", "genitore": "neon", "anche": ["cno", "stronzio"]},
	{"id": "rame", "nome": "Rame", "codice": "R-COS-1488", "tipo": "Elemento", "genitore": "riga_del_neon"},
	{"id": "gallio", "nome": "Gallio", "codice": "R-COS-1489", "tipo": "Elemento", "genitore": "rame", "anche": ["zinco"]},
	{"id": "germanio", "nome": "Germanio", "codice": "R-COS-1490", "tipo": "Elemento", "genitore": "gallio"},
	{"id": "arsenico", "nome": "Arsenico", "codice": "R-COS-1491", "tipo": "Elemento", "genitore": "germanio"},
	{"id": "rubidio", "nome": "Rubidio", "codice": "R-COS-1492", "tipo": "Elemento", "genitore": "riga_del_neon"},
	{"id": "magnesio", "nome": "Magnesio", "codice": "R-COS-1493", "tipo": "Elemento", "genitore": "neon", "si_apre_giocando": true},
	{"id": "silicio", "nome": "Silicio", "codice": "R-COS-1494", "tipo": "Elemento", "genitore": "magnesio", "si_apre_giocando": true},
	{"id": "zolfo", "nome": "Zolfo", "codice": "R-COS-1495", "tipo": "Elemento", "genitore": "silicio"},
	{"id": "argon", "nome": "Argon", "codice": "R-COS-1496", "tipo": "Elemento", "genitore": "zolfo"},
	{"id": "calcio", "nome": "Calcio", "codice": "R-COS-1497", "tipo": "Elemento", "genitore": "argon"},
	{"id": "polvere", "nome": "Polvere", "codice": "R-COS-1498", "tipo": "Apertura", "genitore": "silicio", "metallicita_totale": 1960, "dal_capitolo": 4, "capitolo_dei_costi": 4, "fuori": true},
	{"id": "ferro", "nome": "Ferro", "codice": "R-COS-1499", "tipo": "Elemento", "genitore": "silicio", "si_apre_giocando": true},
	{"id": "tocco_pulsazione", "nome": "Pulsazione", "codice": "R-COS-1500", "tipo": "Potenziamento", "acquisti": 3, "genitore": "ferro", "metallicita_totale": 94},
	{"id": "supernova_da_collasso", "nome": "Supernova da collasso", "codice": "R-COS-1501", "tipo": "Meccanica", "genitore": "ferro", "si_apre_giocando": true},
	{"id": "stella_di_massa_intermedia", "nome": "Stella di massa intermedia", "codice": "R-COS-1502", "tipo": "Classe", "genitore": "raffreddamento_del_gas"},
	{"id": "fluoro", "nome": "Fluoro", "codice": "R-COS-1503", "tipo": "Elemento", "genitore": "stella_di_massa_intermedia", "anche": ["cno"]},
	{"id": "nana_bianca_di_carbonio_e_ossigeno", "nome": "Nana bianca di carbonio e ossigeno", "codice": "R-COS-1504", "tipo": "Meccanica", "genitore": "stella_di_massa_intermedia"},
	{"id": "brillamento_di_nana_rossa", "nome": "Brillamento di nana rossa", "codice": "R-COS-1505", "tipo": "Evento", "genitore": "raffreddamento_del_gas", "dal_capitolo": 2, "capitolo_dei_costi": 2},
	{"id": "brillamento_frequenza", "nome": "Brillamenti più frequenti", "codice": "R-COS-1506", "tipo": "Potenziamento", "acquisti": 10, "genitore": "brillamento_di_nana_rossa"},
	{"id": "brillamento_raccolta", "nome": "Brillamenti raccolti", "codice": "R-COS-1507", "tipo": "Potenziamento", "acquisti": 10, "genitore": "brillamento_di_nana_rossa"},
	{"id": "cattura_lenta_di_neutroni", "nome": "Cattura lenta di neutroni", "codice": "R-COS-1508", "tipo": "Meccanica", "genitore": "stella_di_massa_intermedia", "anche": ["ferro"]},
	{"id": "stronzio", "nome": "Stronzio", "codice": "R-COS-1509", "tipo": "Elemento", "genitore": "cattura_lenta_di_neutroni"},
	{"id": "ittrio", "nome": "Ittrio", "codice": "R-COS-1510", "tipo": "Elemento", "genitore": "stronzio"},
	{"id": "zirconio", "nome": "Zirconio", "codice": "R-COS-1511", "tipo": "Elemento", "genitore": "ittrio"},
	{"id": "niobio", "nome": "Niobio", "codice": "R-COS-1512", "tipo": "Elemento", "genitore": "zirconio", "porta": ["zirconio", 1], "capitolo_dei_costi": 4, "fuori": true},
	{"id": "molibdeno", "nome": "Molibdeno", "codice": "R-COS-1513", "tipo": "Elemento", "genitore": "niobio", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "tecnezio", "nome": "Tecnezio", "codice": "R-COS-1514", "tipo": "Elemento", "genitore": "molibdeno", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "rutenio", "nome": "Rutenio", "codice": "R-COS-1515", "tipo": "Elemento", "genitore": "tecnezio", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "palladio", "nome": "Palladio", "codice": "R-COS-1516", "tipo": "Elemento", "genitore": "rutenio", "porta": ["zirconio", 2], "capitolo_dei_costi": 7, "fuori": true},
	{"id": "cadmio", "nome": "Cadmio", "codice": "R-COS-1517", "tipo": "Elemento", "genitore": "palladio", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "stagno", "nome": "Stagno", "codice": "R-COS-1518", "tipo": "Elemento", "genitore": "cadmio", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "bario", "nome": "Bario", "codice": "R-COS-1519", "tipo": "Elemento", "genitore": "zirconio"},
	{"id": "lantanio", "nome": "Lantanio", "codice": "R-COS-1520", "tipo": "Elemento", "genitore": "bario", "porta": ["bario", 1], "capitolo_dei_costi": 4, "fuori": true},
	{"id": "cerio", "nome": "Cerio", "codice": "R-COS-1521", "tipo": "Elemento", "genitore": "lantanio", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "praseodimio", "nome": "Praseodimio", "codice": "R-COS-1522", "tipo": "Elemento", "genitore": "cerio", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "neodimio", "nome": "Neodimio", "codice": "R-COS-1523", "tipo": "Elemento", "genitore": "praseodimio", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "itterbio", "nome": "Itterbio", "codice": "R-COS-1524", "tipo": "Elemento", "genitore": "bario", "porta": ["bario", 2], "capitolo_dei_costi": 7, "fuori": true},
	{"id": "afnio", "nome": "Afnio", "codice": "R-COS-1525", "tipo": "Elemento", "genitore": "itterbio", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "tantalio", "nome": "Tantalio", "codice": "R-COS-1526", "tipo": "Elemento", "genitore": "afnio", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "tungsteno", "nome": "Tungsteno", "codice": "R-COS-1527", "tipo": "Elemento", "genitore": "tantalio", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "mercurio", "nome": "Mercurio", "codice": "R-COS-1528", "tipo": "Elemento", "genitore": "bario", "porta": ["bario", 3], "capitolo_dei_costi": 7, "fuori": true},
	{"id": "tallio", "nome": "Tallio", "codice": "R-COS-1529", "tipo": "Elemento", "genitore": "mercurio", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "piombo", "nome": "Piombo", "codice": "R-COS-1530", "tipo": "Elemento", "genitore": "bario"},
	{"id": "bismuto", "nome": "Bismuto", "codice": "R-COS-1531", "tipo": "Elemento", "genitore": "piombo", "porta": ["piombo", 1], "capitolo_dei_costi": 4, "fuori": true},
	{"id": "reset_auto", "nome": "Reset automatico", "codice": "R-COS-1532", "tipo": "Potenziamento", "genitore": "supernova_da_collasso"},
	{"id": "nichel", "nome": "Nichel", "codice": "R-COS-1533", "tipo": "Elemento", "genitore": "supernova_da_collasso"},
	{"id": "cobalto", "nome": "Cobalto", "codice": "R-COS-1534", "tipo": "Elemento", "genitore": "nichel"},
	{"id": "manganese", "nome": "Manganese", "codice": "R-COS-1535", "tipo": "Elemento", "genitore": "cobalto"},
	{"id": "cromo", "nome": "Cromo", "codice": "R-COS-1536", "tipo": "Elemento", "genitore": "manganese"},
	{"id": "zinco", "nome": "Zinco", "codice": "R-COS-1537", "tipo": "Elemento", "genitore": "nichel"},
	{"id": "titanio", "nome": "Titanio", "codice": "R-COS-1538", "tipo": "Elemento", "genitore": "supernova_da_collasso"},
	{"id": "scandio", "nome": "Scandio", "codice": "R-COS-1539", "tipo": "Elemento", "genitore": "supernova_da_collasso"},
	{"id": "vanadio", "nome": "Vanadio", "codice": "R-COS-1540", "tipo": "Elemento", "genitore": "supernova_da_collasso"},
	{"id": "potassio", "nome": "Potassio", "codice": "R-COS-1541", "tipo": "Elemento", "genitore": "supernova_da_collasso"},
	{"id": "stella_di_neutroni", "nome": "Stella di neutroni", "codice": "R-COS-1542", "tipo": "Meccanica", "genitore": "supernova_da_collasso"},
	{"id": "stella_molto_massiccia", "nome": "Stella molto massiccia", "codice": "R-COS-1543", "tipo": "Classe", "genitore": "supernova_da_collasso", "metallicita_totale": 40},
	{"id": "buco_nero_stellare", "nome": "Buco nero stellare", "codice": "R-COS-1544", "tipo": "Meccanica", "genitore": "stella_molto_massiccia"},
	{"id": "capitolo_3_coppie_ed_esplosioni", "nome": "Capitolo 3: Coppie ed esplosioni", "codice": "R-COS-1545", "tipo": "Apertura", "genitore": "stella_di_neutroni", "anche": ["buco_nero_stellare", "nana_bianca_di_carbonio_e_ossigeno"], "metallicita_totale": 40},
	{"id": "posto_compagno", "nome": "Posto \"compagno\"", "codice": "R-COS-1546", "tipo": "Meccanica", "genitore": "capitolo_3_coppie_ed_esplosioni", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "nova", "nome": "Nova", "codice": "R-COS-1547", "tipo": "Meccanica", "genitore": "posto_compagno", "al_posto": "nana bianca", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "accensione_precoce", "nome": "Accensione precoce", "codice": "R-COS-1548", "tipo": "Potenziamento", "acquisti": 3, "genitore": "nova", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "trasferimento_di_massa", "nome": "Trasferimento di massa", "codice": "R-COS-1549", "tipo": "Potenziamento", "acquisti": 3, "genitore": "posto_compagno", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "binaria_a_raggi_x", "nome": "Binaria a raggi X", "codice": "R-COS-1550", "tipo": "Meccanica", "genitore": "posto_compagno", "al_posto": "stella di neutroni", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "supernova_magnetorotazionale", "nome": "Supernova magnetorotazionale", "codice": "R-COS-1551", "tipo": "Meccanica", "genitore": "capitolo_3_coppie_ed_esplosioni", "anche": ["rotazione"], "capitolo_dei_costi": 3, "fuori": true},
	{"id": "esplosioni_ricche", "nome": "Esplosioni ricche", "codice": "R-COS-1869", "tipo": "Potenziamento", "acquisti": 3, "genitore": "capitolo_3_coppie_ed_esplosioni", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "banco_delle_ricette", "nome": "Banco delle ricette", "codice": "R-COS-1552", "tipo": "Meccanica", "genitore": "capitolo_3_coppie_ed_esplosioni", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "inviluppo_comune", "nome": "Inviluppo comune", "codice": "R-COS-1553", "tipo": "Potenziamento", "genitore": "banco_delle_ricette", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "supernova_di_tipo_ia", "nome": "Supernova di tipo Ia", "codice": "R-COS-1554", "tipo": "Ricetta", "genitore": "banco_delle_ricette", "metallicita_totale": 80, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "kilonova", "nome": "Kilonova", "codice": "R-COS-1555", "tipo": "Ricetta", "genitore": "banco_delle_ricette", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "lampo_gamma_e_onda_gravitazionale", "nome": "Lampo gamma e onda gravitazionale", "codice": "R-COS-1556", "tipo": "Evento", "genitore": "kilonova", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "lampo_raccolta", "nome": "Lampi raccolti", "codice": "R-COS-1557", "tipo": "Potenziamento", "acquisti": 10, "genitore": "lampo_gamma_e_onda_gravitazionale", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "cattura_rapida_di_neutroni", "nome": "Cattura rapida di neutroni", "codice": "R-COS-1558", "tipo": "Meccanica", "genitore": "kilonova", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "selenio", "nome": "Selenio", "codice": "R-COS-1559", "tipo": "Elemento", "genitore": "cattura_rapida_di_neutroni", "kilonove": 1, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "bromo", "nome": "Bromo", "codice": "R-COS-1560", "tipo": "Elemento", "genitore": "selenio", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "cripto", "nome": "Cripto", "codice": "R-COS-1561", "tipo": "Elemento", "genitore": "bromo", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "rodio", "nome": "Rodio", "codice": "R-COS-1562", "tipo": "Elemento", "genitore": "cattura_rapida_di_neutroni", "kilonove": 1, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "argento", "nome": "Argento", "codice": "R-COS-1563", "tipo": "Elemento", "genitore": "cattura_rapida_di_neutroni", "kilonove": 1, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "indio", "nome": "Indio", "codice": "R-COS-1564", "tipo": "Elemento", "genitore": "cattura_rapida_di_neutroni", "kilonove": 1, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "antimonio", "nome": "Antimonio", "codice": "R-COS-1565", "tipo": "Elemento", "genitore": "cattura_rapida_di_neutroni", "kilonove": 2, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "tellurio", "nome": "Tellurio", "codice": "R-COS-1566", "tipo": "Elemento", "genitore": "antimonio", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "iodio", "nome": "Iodio", "codice": "R-COS-1567", "tipo": "Elemento", "genitore": "tellurio", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "xeno", "nome": "Xeno", "codice": "R-COS-1568", "tipo": "Elemento", "genitore": "iodio", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "cesio", "nome": "Cesio", "codice": "R-COS-1569", "tipo": "Elemento", "genitore": "xeno", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "samario", "nome": "Samario", "codice": "R-COS-1570", "tipo": "Elemento", "genitore": "cattura_rapida_di_neutroni", "kilonove": 2, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "europio", "nome": "Europio", "codice": "R-COS-1571", "tipo": "Elemento", "genitore": "samario", "kilonove": 3, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "gadolinio", "nome": "Gadolinio", "codice": "R-COS-1572", "tipo": "Elemento", "genitore": "europio", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "terbio", "nome": "Terbio", "codice": "R-COS-1573", "tipo": "Elemento", "genitore": "gadolinio", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "disprosio", "nome": "Disprosio", "codice": "R-COS-1574", "tipo": "Elemento", "genitore": "terbio", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "olmio", "nome": "Olmio", "codice": "R-COS-1575", "tipo": "Elemento", "genitore": "disprosio", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "erbio", "nome": "Erbio", "codice": "R-COS-1576", "tipo": "Elemento", "genitore": "olmio", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "tulio", "nome": "Tulio", "codice": "R-COS-1577", "tipo": "Elemento", "genitore": "erbio", "kilonove": 4, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "lutezio", "nome": "Lutezio", "codice": "R-COS-1578", "tipo": "Elemento", "genitore": "cattura_rapida_di_neutroni", "kilonove": 4, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "renio", "nome": "Renio", "codice": "R-COS-1579", "tipo": "Elemento", "genitore": "cattura_rapida_di_neutroni", "kilonove": 4, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "osmio", "nome": "Osmio", "codice": "R-COS-1580", "tipo": "Elemento", "genitore": "renio", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "iridio", "nome": "Iridio", "codice": "R-COS-1581", "tipo": "Elemento", "genitore": "osmio", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "platino", "nome": "Platino", "codice": "R-COS-1582", "tipo": "Elemento", "genitore": "iridio", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "oro", "nome": "Oro", "codice": "R-COS-1583", "tipo": "Elemento", "genitore": "platino", "kilonove": 5, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "torio", "nome": "Torio", "codice": "R-COS-1584", "tipo": "Elemento", "genitore": "oro", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "uranio", "nome": "Uranio", "codice": "R-COS-1585", "tipo": "Elemento", "genitore": "torio", "capitolo_dei_costi": 3, "fuori": true},
	{"id": "plutonio", "nome": "Plutonio", "codice": "R-COS-1586", "tipo": "Elemento", "genitore": "uranio", "kilonove": 5, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "capitolo_4_generazioni_e_galassia", "nome": "Capitolo 4: Generazioni e galassia", "codice": "R-COS-1587", "tipo": "Apertura", "genitore": "kilonova", "metallicita_totale": 570, "capitolo_dei_costi": 3, "fuori": true},
	{"id": "censimento_galattico", "nome": "Censimento galattico", "codice": "R-COS-1588", "tipo": "Meccanica", "genitore": "capitolo_4_generazioni_e_galassia", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "stelle_in_ammassi", "nome": "Stelle in ammassi", "codice": "R-COS-1589", "tipo": "Potenziamento", "acquisti": 3, "genitore": "censimento_galattico", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "buco_nero_supermassiccio_centrale", "nome": "Buco nero supermassiccio centrale", "codice": "R-COS-1590", "tipo": "Ricetta", "genitore": "capitolo_4_generazioni_e_galassia", "anche": ["buco_nero_stellare"], "capitolo_dei_costi": 4, "fuori": true},
	{"id": "gas_riciclato", "nome": "Gas riciclato", "codice": "R-COS-1870", "tipo": "Potenziamento", "acquisti": 3, "genitore": "capitolo_4_generazioni_e_galassia", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "crescita_per_accrescimento", "nome": "Crescita per accrescimento", "codice": "R-COS-1591", "tipo": "Potenziamento", "acquisti": 3, "genitore": "buco_nero_supermassiccio_centrale", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "galassia_nana_in_arrivo", "nome": "Galassia nana in arrivo", "codice": "R-COS-1592", "tipo": "Evento", "genitore": "capitolo_4_generazioni_e_galassia", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "galassia_nana_frequenza", "nome": "Galassie nane più frequenti", "codice": "R-COS-1593", "tipo": "Potenziamento", "acquisti": 10, "genitore": "galassia_nana_in_arrivo", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "galassia_nana_raccolta", "nome": "Galassie nane raccolte", "codice": "R-COS-1594", "tipo": "Potenziamento", "acquisti": 10, "genitore": "galassia_nana_in_arrivo", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "fusione_con_una_galassia_nana", "nome": "Fusione con una galassia nana", "codice": "R-COS-1595", "tipo": "Ricetta", "genitore": "galassia_nana_in_arrivo", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "spinta_lunga", "nome": "Spinta lunga", "codice": "R-COS-1596", "tipo": "Potenziamento", "genitore": "fusione_con_una_galassia_nana", "capitolo_dei_costi": 4, "fuori": true},
	{"id": "disco_protoplanetario", "nome": "Disco protoplanetario", "codice": "R-COS-1597", "tipo": "Meccanica", "genitore": "polvere", "capitolo_dei_costi": 5, "fuori": true},
	{"id": "linea_della_neve", "nome": "Linea della neve", "codice": "R-COS-1598", "tipo": "Potenziamento", "acquisti": 3, "genitore": "disco_protoplanetario", "capitolo_dei_costi": 5, "fuori": true},
	{"id": "accrescimento_di_ciottoli", "nome": "Accrescimento di ciottoli", "codice": "R-COS-1599", "tipo": "Potenziamento", "acquisti": 3, "genitore": "disco_protoplanetario", "capitolo_dei_costi": 5, "fuori": true},
	{"id": "ambiente_tranquillo", "nome": "Ambiente tranquillo", "codice": "R-COS-1600", "tipo": "Potenziamento", "acquisti": 3, "genitore": "disco_protoplanetario", "capitolo_dei_costi": 5, "fuori": true},
	{"id": "compagna_larga", "nome": "Compagna larga", "codice": "R-COS-1601", "tipo": "Potenziamento", "acquisti": 3, "genitore": "disco_protoplanetario", "anche": ["posto_compagno"], "capitolo_dei_costi": 5, "fuori": true},
	{"id": "disco_massiccio", "nome": "Disco massiccio", "codice": "R-COS-1871", "tipo": "Potenziamento", "acquisti": 3, "genitore": "disco_protoplanetario", "capitolo_dei_costi": 5, "fuori": true},
	{"id": "collisione_nel_disco_di_detriti", "nome": "Collisione nel disco di detriti", "codice": "R-COS-1602", "tipo": "Evento", "genitore": "disco_protoplanetario", "capitolo_dei_costi": 5, "fuori": true},
	{"id": "collisione_frequenza", "nome": "Collisioni più frequenti", "codice": "R-COS-1603", "tipo": "Potenziamento", "acquisti": 10, "genitore": "collisione_nel_disco_di_detriti", "capitolo_dei_costi": 5, "fuori": true},
	{"id": "collisione_raccolta", "nome": "Collisioni raccolte", "codice": "R-COS-1604", "tipo": "Potenziamento", "acquisti": 10, "genitore": "collisione_nel_disco_di_detriti", "capitolo_dei_costi": 5, "fuori": true},
	{"id": "run_del_sole", "nome": "Run del Sole", "codice": "R-COS-1605", "tipo": "Apertura", "genitore": "disco_protoplanetario", "prodotti": ["uranio", "torio"], "voci_di_pianeti": 5, "capitolo_dei_costi": 5, "fuori": true},
	{"id": "nebulosa_massiccia", "nome": "Nebulosa massiccia", "codice": "R-COS-1606", "tipo": "Potenziamento", "acquisti": 3, "genitore": "run_del_sole", "capitolo_dei_costi": 6, "fuori": true},
	{"id": "giove_che_migra", "nome": "Giove che migra", "codice": "R-COS-1607", "tipo": "Potenziamento", "acquisti": 3, "genitore": "run_del_sole", "capitolo_dei_costi": 6, "fuori": true},
	{"id": "polvere_della_zona_fredda", "nome": "Polvere della zona fredda", "codice": "R-COS-1872", "tipo": "Potenziamento", "acquisti": 3, "genitore": "run_del_sole", "capitolo_dei_costi": 6, "fuori": true},
	{"id": "sciame_di_meteore", "nome": "Sciame di meteore", "codice": "R-COS-1608", "tipo": "Evento", "genitore": "run_del_sole", "capitolo_dei_costi": 6, "fuori": true},
	{"id": "sciame_frequenza", "nome": "Sciami più frequenti", "codice": "R-COS-1609", "tipo": "Potenziamento", "acquisti": 10, "genitore": "sciame_di_meteore", "capitolo_dei_costi": 6, "fuori": true},
	{"id": "sciame_raccolta", "nome": "Sciami raccolti", "codice": "R-COS-1610", "tipo": "Potenziamento", "acquisti": 10, "genitore": "sciame_di_meteore", "capitolo_dei_costi": 6, "fuori": true},
	{"id": "promezio", "nome": "Promezio", "codice": "R-COS-1611", "tipo": "Elemento", "genitore": "run_del_sole", "anche": ["uranio"], "capitolo_dei_costi": 6, "fuori": true},
	{"id": "radio", "nome": "Radio", "codice": "R-COS-1612", "tipo": "Elemento", "genitore": "run_del_sole", "anche": ["torio"], "capitolo_dei_costi": 6, "fuori": true},
	{"id": "radon", "nome": "Radon", "codice": "R-COS-1613", "tipo": "Elemento", "genitore": "radio", "capitolo_dei_costi": 6, "fuori": true},
	{"id": "polonio", "nome": "Polonio", "codice": "R-COS-1614", "tipo": "Elemento", "genitore": "radon", "capitolo_dei_costi": 6, "fuori": true},
	{"id": "protoattinio", "nome": "Protoattinio", "codice": "R-COS-1615", "tipo": "Elemento", "genitore": "run_del_sole", "anche": ["uranio"], "capitolo_dei_costi": 6, "fuori": true},
	{"id": "attinio", "nome": "Attinio", "codice": "R-COS-1616", "tipo": "Elemento", "genitore": "protoattinio", "capitolo_dei_costi": 6, "fuori": true},
	{"id": "francio", "nome": "Francio", "codice": "R-COS-1617", "tipo": "Elemento", "genitore": "attinio", "capitolo_dei_costi": 6, "fuori": true},
	{"id": "astato", "nome": "Astato", "codice": "R-COS-1618", "tipo": "Elemento", "genitore": "francio", "capitolo_dei_costi": 6, "fuori": true},
	{"id": "capitolo_7_oltre_la_galassia", "nome": "Capitolo 7: Oltre la galassia", "codice": "R-COS-1619", "tipo": "Apertura", "genitore": "censimento_galattico", "anche": ["run_del_sole"], "censimento": 8110, "capitolo_dei_costi": 6, "fuori": true},
	{"id": "flusso_guidato", "nome": "Flusso guidato", "codice": "R-COS-1620", "tipo": "Potenziamento", "acquisti": 6, "genitore": "capitolo_7_oltre_la_galassia", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "pozzi_di_materia_oscura", "nome": "Pozzi di materia oscura", "codice": "R-COS-1621", "tipo": "Potenziamento", "acquisti": 6, "genitore": "capitolo_7_oltre_la_galassia", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "galassie_che_cadono", "nome": "Galassie che cadono", "codice": "R-COS-1622", "tipo": "Potenziamento", "acquisti": 6, "genitore": "capitolo_7_oltre_la_galassia", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "alone_in_crescita", "nome": "Alone in crescita", "codice": "R-COS-1858", "tipo": "Potenziamento", "acquisti": 6, "genitore": "capitolo_7_oltre_la_galassia", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "scontro_tra_ammassi", "nome": "Scontro tra ammassi", "codice": "R-COS-1623", "tipo": "Evento", "genitore": "capitolo_7_oltre_la_galassia", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "scontro_frequenza", "nome": "Scontri più frequenti", "codice": "R-COS-1624", "tipo": "Potenziamento", "acquisti": 10, "genitore": "scontro_tra_ammassi", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "scontro_raccolta", "nome": "Scontri raccolti", "codice": "R-COS-1625", "tipo": "Potenziamento", "acquisti": 10, "genitore": "scontro_tra_ammassi", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "galassia_ellittica", "nome": "Galassia ellittica", "codice": "R-COS-1626", "tipo": "Ricetta", "genitore": "capitolo_7_oltre_la_galassia", "capitolo_dei_costi": 7, "fuori": true},
	{"id": "finale_espansione_continua", "nome": "Finale: Espansione continua", "codice": "R-COS-1627", "tipo": "Meccanica", "genitore": "capitolo_7_oltre_la_galassia", "voci": ["Laniakea"], "capitolo_dei_costi": 7, "fuori": true},
]

## Il prezzo in elementi dei nodi (R-COS-1894, R-COS-1896, R-COS-1897): oltre alla metallicita, il nodo
## chiede questa quantita dell'elemento del suo genitore, che si consuma quando si compra. Sono i nodi elemento dal
## terzo posto in poi della catena, nei processi di cui una classe di stella fa gli elementi. La quantita vale circa tre
## run di quella classe, con la resa che hanno quando il nodo compare (R-COS-2132). I numeri sono quelli del
## simulatore (parametri_dell_albero.py, "prezzi"; tools/cosmo_multirun.py --tara-prezzi), e la prova li confronta.
const PREZZI_IN_ELEMENTI := {
	"germanio": ["gallio", 22.0],
	"arsenico": ["germanio", 86.0],
	"zirconio": ["ittrio", 0.24],
	"niobio": ["zirconio", 0.6],
	"molibdeno": ["niobio", 0.034],
	"tecnezio": ["molibdeno", 0.071],
	"rutenio": ["tecnezio", 0.0013],
	"palladio": ["rutenio", 0.025],
	"cadmio": ["palladio", 0.031],
	"stagno": ["cadmio", 0.053],
	"bario": ["zirconio", 0.6],
	"lantanio": ["bario", 0.57],
	"cerio": ["lantanio", 0.039],
	"praseodimio": ["cerio", 0.11],
	"neodimio": ["praseodimio", 0.011],
	"itterbio": ["bario", 0.57],
	"afnio": ["itterbio", 0.02],
	"tantalio": ["afnio", 0.019],
	"tungsteno": ["tantalio", 0.0019],
	"mercurio": ["bario", 0.57],
	"tallio": ["mercurio", 0.025],
	"piombo": ["bario", 0.57],
	"bismuto": ["piombo", 0.46],
	"manganese": ["cobalto", 69.0],
	"cromo": ["manganese", 110.0],
}


## I costi dei nodi a un acquisto dei capitoli 1 e 2 (R-COS-1452, R-COS-1633, R-COS-1637): come lo strato del loro
## antenato nel tronco, per id del nodo del tronco. Segnaposto tarati nel simulatore (costi_per_strato).
const COSTI_PER_STRATO := {"idrogeno": 2, "elio": 2, "carbonio": 2, "litio": 2, "stelle_di_popolazione_iii": 2,
	"ossigeno": 2, "neon": 3, "magnesio": 5, "silicio": 8, "ferro": 12, "supernova_da_collasso": 12}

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


## I nodi che si aprivano con la metallicita totale (R-COS-316) sono, con l'albero degli elementi, nodi che si comprano
## (R-COS-1450, R-COS-1453): il Raffreddamento del gas e Polvere. La soglia resta un requisito.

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
## al livello 10 l'attesa e 0,512 volte; ogni livello dei Grumi piu grossi da il 15% d'idrogeno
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

## I livelli comprati di ogni nodo, per id: i nodi di oggi e quelli dell'albero degli elementi. Un nodo aperto ha almeno
## un livello.
var livelli: Dictionary = {}
## Vero se gli elementi comprati hanno il loro effetto sulla stella dopo (R-COS-1678). Lo spengono solo le prove che
## confrontano il gioco con un caso del simulatore giocato senza albero, dove gli effetti non ci sono, come
## l'interruttore del simulatore. Non si salva.
var effetti_accesi := true
## I nodi del tronco che una supernova delle prime stelle ha reso pronti, e che il giocatore non ha ancora preso con il
## tocco nel riepilogo del reset (R-COS-1677). Un nodo pronto non e aperto: lo apre prendi_il_tronco della partita.
var pronti: Array = []


func livello(id: String) -> int:
	return livelli.get(id, 0)


static func dati_del_nodo(id: String) -> Dictionary:
	for n in NODI:
		if n["id"] == id:
			return n
	return {}


## I nodi dell'albero degli elementi per id, fatti la prima volta che servono: una variabile statica e una sola per
## tutta la classe, come una costante, ma si puo riempire.
static var _nodi_per_id := {}
## B di ogni capitolo, calcolata una volta (base_dei_costi).
static var _basi_dei_costi := {}


## La riga di un nodo dell'albero degli elementi (NODI_DELL_ALBERO), o vuota se l'id non e un nodo dell'albero.
static func nodo_dell_albero(id: String) -> Dictionary:
	if _nodi_per_id.is_empty():
		for n in NODI_DELL_ALBERO:
			_nodi_per_id[n["id"]] = n
	return _nodi_per_id.get(id, {})


## Vero se il nodo e uno dei 42 nodi di oggi, con i suoi effetti in NODI (R-COS-1453).
static func di_oggi(id: String) -> bool:
	return not dati_del_nodo(id).is_empty()


## Il nodo del tronco da cui parte un nodo: il primo antenato, o il nodo stesso, aperto dall'inizio o che si apre giocando.
static func strato_di(id: String) -> String:
	var n := nodo_dell_albero(id)
	while not n.is_empty():
		if n.get("aperto_dall_inizio", false) or n.get("si_apre_giocando", false):
			return n["id"]
		n = nodo_dell_albero(n.get("genitore", ""))
	return ""


## Il testo dell'effetto di un nodo al livello dato, come lo legge il giocatore prima dei nomi a schermo
## (Nomi.effetto_del_nodo). In un nodo con piu livelli ogni numero e scritto "{chiave}" e diventa il valore di adesso e,
## subito dopo, il valore al livello dopo, segnato per la vista che lo scrive tra parentesi e in celeste (R-COS-1667;
## scelta di design "Solo i numeri"): "produce ×3,38 (×5,06)". Al livello massimo resta il solo valore di adesso.
## String.format sostituisce ogni "{chiave}" del testo con il valore della chiave nel dizionario; i segni "{1}" dei
## nomi degli elementi non sono chiavi del dizionario, e restano per Nomi.
## "base" e l'albero della partita: i numeri si calcolano con gli elementi gia comprati, che li cambiano (lo zolfo
## l'innesco, il fluoro il gas dei tocchi, il fosforo i venti). Senza, si calcolano sul solo nodo.
static func effetto_del_nodo(id: String, livello_: int = 0, base: Albero = null) -> String:
	var valori := {
		"tocchi_al_secondo": _cifra(RegoleCapitolo1.TAP_AL_SECONDO),
		"secondi_di_gonfiore": _cifra(Tocco.SECONDI_DI_GONFIORE),
	}
	var adesso := numeri_dell_effetto(id, livello_, base)
	var dopo := numeri_dell_effetto(id, livello_ + 1, base) if livello_ < livello_massimo(id) else {}
	for chiave in adesso:
		valori[chiave] = adesso[chiave] + (" " + Nomi.livello_dopo(dopo[chiave]) if dopo.has(chiave) else "")
	return String(dati_del_nodo(id)["effetto"]).format(valori)


## I numeri dell'effetto di un nodo con piu livelli a un livello, per chiave, scritti come li legge il giocatore. Li
## calcolano le stesse funzioni che usa la partita, su un albero con il solo nodo a quel livello: cosi il testo non
## ripete i conti e non resta indietro quando cambiano. Al livello 0 il valore e quello senza il nodo (×1, 0 su dieci).
## Un nodo a un livello solo non ha numeri: il suo testo dice che cosa apre.
## Con "base", l'albero della partita, il conto parte da una copia di lui con il solo nodo cambiato al livello dato: cosi
## gli elementi comprati, che cambiano questi numeri, ci sono. Senza, l'albero e vuoto.
static func numeri_dell_effetto(id: String, l: int, base: Albero = null) -> Dictionary:
	var a := Albero.new()
	if base != null:
		a = Albero.da_dizionario(base.a_dizionario())
		a.effetti_accesi = base.effetti_accesi
	a.livelli[id] = l
	var n := dati_del_nodo(id)
	if n.has("evento"):
		match String(n["scala"]):
			"frequenza":
				if id == "grumo_ricompensa":
					return {"ora": NumeroGrande.fattore(a.fattore_grumo())}
				return {"ora": NumeroGrande.fattore(a.fattore_frequenza(String(n["evento"])))}
			"raccolta":
				return {"ora": str(a.livello_della_raccolta(String(n["evento"])))}
	var disco := a.effetti_del_disco()
	match id:
		"cno":
			return {"ora": NumeroGrande.fattore(a.fattore_cno())}
		"arricchimento":
			var somma := 0
			for x in a.livelli_di_partenza():
				somma += int(x)
			return {"ora": str(somma)}
		"innesco":
			var per_tap := a.idrogeno_per_tap(RegoleCapitolo1.IDROGENO_PER_TAP)
			return {"ora": NumeroGrande.fattore(per_tap / RegoleCapitolo1.IDROGENO_PER_TAP),
				"secondi": _cifra(RegoleCapitolo1.SOGLIA_DI_INNESCO * EffettiDegliElementi.fattore_dell_innesco(a)
					/ (RegoleCapitolo1.TAP_AL_SECONDO * per_tap))}
		"venti":
			# Un minuto di venti con metallicita totale 0 e senza il tetto, che qui non conta: il numero del nodo da solo,
			# senza il fattore di Esplosioni ricche, che vale in un tratto di metallicita.
			return {"ora": _cifra(a.venti(1.0, 0.0, INF) / a.fattore_della_resa_dei_nodi(0.0))}
		"tocco_gas":
			return {"ora": _cifra(Tocco.SECONDI_DI_GAS[l - 1] * EffettiDegliElementi.fattore_del_gas(a)) if l > 0 else "0"}
		"tocco_calore":
			return {"ora": "+%s%%" % _cifra(Tocco.BONUS_DEL_CALORE[l - 1] * 100.0) if l > 0 else "+0%"}
		"tocco_pulsazione":
			return {"ora": _cifra(Tocco.SECONDI_DI_PULSAZIONE[l - 1]) if l > 0 else "0"}
		"accensione_precoce":
			return {"ora": _cifra(a.soglia_della_nova(Compagno.IDROGENO_PER_NOVA))}
		"trasferimento_di_massa":
			return {"ora": NumeroGrande.fattore(a.fattore_del_trasferimento())}
		"stelle_in_ammassi":
			return {"ora": NumeroGrande.fattore(a.fattore_delle_stelle_in_ammassi())}
		"crescita_per_accrescimento":
			return {"ora": str(a.copie_del_buco_nero_centrale(Banco.COPIE_DEL_BUCO_NERO_CENTRALE))}
		"esplosioni_ricche":
			return {"ora": NumeroGrande.fattore(pow(PASSO_DEI_NODI_DI_CAPITOLO, l))}
		"gas_riciclato":
			return {"ora": NumeroGrande.fattore(pow(PASSO_DEI_NODI_DI_CAPITOLO, l))}
		"disco_massiccio":
			return {"ora": NumeroGrande.fattore(disco.get("disco", 1.0))}
		"polvere_della_zona_fredda":
			return {"ora": NumeroGrande.fattore(disco.get("zona_fredda", 1.0))}
		"linea_della_neve":
			return {"ora": NumeroGrande.fattore(disco.get("fredda", 1.0))}
		"accrescimento_di_ciottoli":
			return {"ora": NumeroGrande.fattore(disco.get("calda", 1.0))}
		"ambiente_tranquillo":
			return {"ora": NumeroGrande.fattore(disco.get("gas", 1.0))}
		"compagna_larga":
			return {"ora": _cifra(disco.get("compagno", Disco.POLVERE_CON_COMPAGNO) * 100.0) + "%"}
		"nebulosa_massiccia":
			return {"ora": NumeroGrande.fattore(disco.get("sole", 1.0))}
		"giove_che_migra":
			return {"ora": NumeroGrande.fattore(disco.get("giove", 1.0))}
		"flusso_guidato":
			return {"ora": _cifra(Ragnatela.quota_del_filamento(a.livelli) * 100.0) + "%"}
		"pozzi_di_materia_oscura", "galassie_che_cadono":
			return {"ora": NumeroGrande.fattore(Ragnatela.cala(l))}
		"alone_in_crescita":
			return {"ora": NumeroGrande.fattore(Ragnatela.attrazione_per_i_livelli(a.livelli))}
	return {}


## Un numero come lo scrive un testo: senza decimali se e intero, con la virgola se no (1,5). snappedf arrotonda al
## centesimo, perche 0,1 x 100 da 10,000000000000002.
static func _cifra(x: float) -> String:
	var arrotondato := snappedf(x, 0.01)
	if arrotondato == floorf(arrotondato):
		return str(int(arrotondato))
	return String.num(arrotondato).replace(".", ",")


static func livello_massimo(id: String) -> int:
	return costi_del_nodo(id).size()


## B, il costo del primo livello dei nodi di un capitolo con l'albero degli elementi (R-COS-1646, la scala A): la quota
## della metallicita del capitolo, divisa per le parti di B di tutti i nodi del capitolo, i nodi di capitolo di oggi (7
## per un nodo a tre livelli, 4 per uno a un livello) e i nodi nuovi dell'albero (un elemento una parte, gli altri
## nodi a un acquisto quattro). Il capitolo di un nodo nuovo e il suo "capitolo_dei_costi" (R-COS-1647). Come il
## simulatore (albero_degli_elementi.base_dell_albero).
static func base_dei_costi(capitolo: int) -> float:
	# Il capitolo 6 ha la scala del capitolo 5 (R-COS-1002, 03-bilanciamento-albero.md): i suoi nodi costano come quelli.
	if capitolo == 6:
		return base_dei_costi(5)
	# B dipende solo da costanti, ma il conto passa tutti i nodi dell'albero: si fa una volta per capitolo e si tiene. Senza,
	# chi chiede i costi di tutti i nodi (la mappa dell'albero, a ogni fotogramma) rifaceva il giro per ogni nodo.
	if _basi_dei_costi.has(capitolo):
		return _basi_dei_costi[capitolo]
	var parti := _parti_dei_nodi_di_oggi(capitolo)
	for n in NODI_DELL_ALBERO:
		if not di_oggi(n["id"]) and int(n.get("capitolo_dei_costi", 0)) == capitolo:
			parti += _parti_del_nodo_nuovo(n)
	_basi_dei_costi[capitolo] = QUOTA_DEI_COSTI * METALLICITA_DEI_CAPITOLI[capitolo] / parti
	return _basi_dei_costi[capitolo]


## B di prima dell'albero degli elementi, con le sole parti dei nodi di capitolo di oggi (R-COS-1002): la tengono i nodi
## degli eventi a dieci livelli (R-COS-1648), perche con la B nuova i nodi degli eventi dei capitoli 1 e 2 costerebbero
## un quinto.
static func base_dei_costi_di_prima(capitolo: int) -> float:
	if capitolo == 6:
		return base_dei_costi_di_prima(5)
	return QUOTA_DEI_COSTI * METALLICITA_DEI_CAPITOLI[capitolo] / _parti_dei_nodi_di_oggi(capitolo)


## Le parti di B dei nodi di capitolo di oggi di un capitolo. Contano i livelli della scala (R-COS-1002): un nodo con la
## mappa spinta ha sei livelli, ma solo i primi tre pagano le parti 1, 2 e 4, e il nodo che costa come un
## altro ("costi_come", Alone in crescita) non conta: la B del capitolo non cambia (R-COS-1838); e non contano i quattro nodi nuovi
## dei capitoli dal 3 al 6 (R-COS-1866), che hanno i costi scritti ("costi") e sono extra.
static func _parti_dei_nodi_di_oggi(capitolo: int) -> int:
	var parti := 0
	for n in NODI:
		if n.get("scala", "") == "capitolo" and int(n["dal_capitolo"]) == capitolo and not n.has("costi_come") and not n.has("costi"):
			for p in _parti_del_nodo(_livelli_della_scala(n)):
				parti += p
	return parti


## I livelli di un nodo di capitolo che stanno nella scala della B: tutti, o i primi tre dei nodi della mappa spinta.
static func _livelli_della_scala(n: Dictionary) -> int:
	return int(n.get("livelli_della_scala", n["livelli"]))


## Dal quarto livello di un nodo della mappa spinta ogni livello costa questo numero di volte il precedente, all'intero
## piu vicino (R-COS-1838, come il simulatore: costo_dal_quarto).
const COSTO_DAL_QUARTO := 1.5


## Le parti di B di un nodo nuovo dei capitoli dal 3 al 7 (R-COS-1646): un elemento una parte, gli altri nodi quattro.
const PARTI_DI_UN_ELEMENTO := 1
const PARTI_DI_UN_NODO := 4


static func _parti_del_nodo_nuovo(n: Dictionary) -> int:
	return PARTI_DI_UN_ELEMENTO if n["tipo"] == "Elemento" else PARTI_DI_UN_NODO


## Un costo all'intero piu vicino, i mezzi in su, almeno 1, come il simulatore (al_intero_piu_vicino, A-COS-188).
static func _al_intero(x: float) -> int:
	return maxi(1, int(floorf(x + 0.5)))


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
	if n.is_empty():
		return _costi_del_nodo_nuovo(id)
	if n.has("costi"):
		return n["costi"]
	if n.has("costi_come"):
		return costi_del_nodo(String(n["costi_come"]))
	var costi := []
	match String(n["scala"]):
		"capitolo":
			# Con l'albero degli elementi anche i nodi di capitolo di oggi prendono la B nuova (R-COS-1646).
			var b := base_dei_costi(int(n["dal_capitolo"]))
			for p in _parti_del_nodo(_livelli_della_scala(n)):
				costi.append(_al_intero(b * p))
			# I livelli oltre la scala (la mappa spinta, R-COS-1838) costano 1,5 volte il livello prima.
			while costi.size() < int(n["livelli"]):
				costi.append(_al_intero(float(costi[-1]) * COSTO_DAL_QUARTO))
		_:
			# Gli eventi dei capitoli 1-3 usano la B del capitolo 3; quelli dei capitoli dopo la B del loro (R-COS-1009),
			# la B di prima dell'albero (R-COS-1648).
			var b_degli_eventi := base_dei_costi_di_prima(int(n.get("capitolo_dei_costi", CAPITOLO_DEI_COSTI_DEGLI_EVENTI)))
			var primo: float = SCALE_DEGLI_EVENTI[n["scala"]][0]
			var ultimo: float = SCALE_DEGLI_EVENTI[n["scala"]][1]
			var passo := pow(ultimo / primo, 1.0 / (LIVELLI_DEI_NODI_DEGLI_EVENTI - 1))
			for k in LIVELLI_DEI_NODI_DEGLI_EVENTI:
				costi.append(int(roundf(b_degli_eventi * primo * pow(passo, k))))
	return costi


## I costi di un nodo nuovo dell'albero degli elementi (R-COS-1452): i nodi del tronco non si comprano, e non hanno costi
## (R-COS-1449); quelli dei capitoli 1 e 2 costano come il loro strato (R-COS-1637), quelli dei capitoli dal 3 al 7 sulla
## scala A, B del loro capitolo per le loro parti (R-COS-1646, R-COS-1647). Un costo per acquisto.
static func _costi_del_nodo_nuovo(id: String) -> Array:
	var n := nodo_dell_albero(id)
	if n.is_empty() or n.get("aperto_dall_inizio", false) or n.get("si_apre_giocando", false):
		return []
	var capitolo := int(n.get("capitolo_dei_costi", 0))
	var costo_uno: int
	if capitolo <= 2:
		costo_uno = int(COSTI_PER_STRATO[strato_di(id)])
	else:
		costo_uno = _al_intero(base_dei_costi(capitolo) * _parti_del_nodo_nuovo(n))
	var costi := []
	for i in int(n.get("acquisti", 1)):
		costi.append(costo_uno)
	return costi


## Il prezzo in elementi del nodo, [elemento, quantita], o [] se non lo chiede (R-COS-1894).
static func prezzo_in_elementi(id: String) -> Array:
	return PREZZI_IN_ELEMENTI.get(id, [])


## La classe di stella che fa gli elementi di ogni processo che ha un prezzo (R-COS-1894), come nei parametri dei prezzi
## del simulatore ("classi").
const CLASSE_DEL_PROCESSO := {"cattura_lenta_di_neutroni": "intermedia", "supernova_da_collasso": "massiccia",
	"riga_del_neon": "massiccia"}


## La classe di stella che serve al prezzo del nodo (R-COS-1899): quella che fa l'elemento che il nodo chiede. Vuota se il
## nodo non ha un prezzo in elementi.
static func classe_del_prezzo(id: String) -> String:
	var prezzo := prezzo_in_elementi(id)
	if prezzo.is_empty():
		return ""
	return CLASSE_DEL_PROCESSO.get(EffettiDegliElementi.processo_dell_elemento(prezzo[0]), "")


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
	# Il fosforo della stella dopo (R-COS-1715): i venti danno di piu.
	al_minuto *= EffettiDegliElementi.fattore_dei_venti(self)
	# Esplosioni ricche e Gas riciclato: i venti per lo stesso fattore della formula, prima del tetto.
	al_minuto *= fattore_della_resa_dei_nodi(totale)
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

## Esplosioni ricche e Gas riciclato (R-COS-1862, R-COS-1863, R-COS-1867): il fattore della metallicita di una run,
## 1,25 alla L, solo se la metallicita totale prima della run sta nel tratto del nodo: Esplosioni ricche sotto la soglia del
## capitolo 4, Gas riciclato da li alla soglia Polvere. Come il simulatore (nodi_della_ritaratura.per_la_resa_del_tratto); 1
## senza il nodo o fuori dal tratto. Entra nella formula prima del per difetto (A-COS-244) e nei venti.
func fattore_della_resa_dei_nodi(totale: float) -> float:
	if totale < Classi.SOGLIA_DEL_CAPITOLO_4:
		return pow(PASSO_DEI_NODI_DI_CAPITOLO, livello("esplosioni_ricche"))
	if totale < Capitolo4.SOGLIA_POLVERE:
		return pow(PASSO_DEI_NODI_DI_CAPITOLO, livello("gas_riciclato"))
	return 1.0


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
	# I due nodi nuovi sulla polvere (R-COS-1864, R-COS-1865): "disco", la polvere base del disco, anche nella run
	# del Sole; "zona_fredda", la polvere che la run del Sole manda alla zona fredda fino all'ultimo gigante.
	if livello("disco_massiccio") > 0:
		effetti["disco"] = pow(PASSO_DEI_NODI_DI_CAPITOLO, livello("disco_massiccio"))
	if livello("polvere_della_zona_fredda") > 0:
		effetti["zona_fredda"] = pow(PASSO_DEI_NODI_DI_CAPITOLO, livello("polvere_della_zona_fredda"))
	var l := livello("compagna_larga")
	if l > 0:
		effetti["compagno"] = Disco.POLVERE_CON_COMPAGNO + l * (1.0 - Disco.POLVERE_CON_COMPAGNO) / LIVELLI_DELLA_COMPAGNA_LARGA
	return effetti


func a_dizionario() -> Dictionary:
	return {"livelli": livelli.duplicate(), "pronti": pronti.duplicate()}


## Rilegge l'albero. Dal salvataggio di versione 2 (R-COS-1454) i livelli sono quelli dell'albero degli elementi: un
## salvataggio di prima non arriva fin qui, perche non si converte (Salvataggio.carica).
static func da_dizionario(d: Dictionary) -> Albero:
	var a := Albero.new()
	for id in d.get("livelli", {}):
		a.livelli[id] = int(d["livelli"][id])
	# I nodi del tronco pronti da prendere (R-COS-1677). Un salvataggio di prima del tronco da prendere non li ha: i suoi nodi
	# del tronco si erano aperti da soli.
	for id in d.get("pronti", []):
		a.pronti.append(String(id))
	return a
