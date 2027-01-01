class_name AlberoDegliElementi
extends RefCounted
## Le regole dell'albero degli elementi (docs/cosmo/01-design-albero-degli-elementi.md): quali nodi sono aperti, quali si
## vedono e quali si comprano, la catena che si blocca, le run delle prime stelle, la metallicita dalla somma dei metalli,
## il resto che aspetta il suo nodo. I nodi sono in albero.gd (NODI_DELL_ALBERO), i livelli comprati in Partita.albero.
## E logica: la partita chiama queste funzioni, la vista legge le risposte.
##
## I numeri vengono dal simulatore (tools/cosmo/simulatore/parametri_dell_albero.py, ALBERO_DEGLI_ELEMENTI), e le prove
## li confrontano con i casi del simulatore (prove/prove_dell_albero_degli_elementi.gd).
##
## Il prototipo ha portato l'albero in due sessioni (scelta di design del 2026-12-01): il prompt 91 i capitoli 1 e 2, il
## prompt 96 dal capitolo 3 al finale. Dal prompt 96 l'albero e intero: le meccaniche, le ricette, gli eventi e le
## aperture dei capitoli dopo il 2 lavorano solo con il loro nodo (R-COS-1641, R-COS-1644), e i loro nodi si comprano con
## i requisiti della partita (requisiti_della_partita).

const R := preload("res://logica/regole_capitolo_1.gd")

## Che cosa accende ogni elemento del tronco (R-COS-1446): l'elemento di ogni generatore, nell'ordine dei generatori
## (accrescimento, fusione dell'idrogeno, dell'elio, del carbonio, del neon, dell'ossigeno, del silicio). Un generatore si
## accende solo se il suo elemento e quelli prima sono aperti.
const ACCENDE := ["idrogeno", "elio", "carbonio", "neon", "magnesio", "silicio", "ferro"]
## I nomi con cui si salvano i passaggi animati della discesa (R-COS-1935), nell'ordine dei passaggi: il nodo che apre
## la zona, e per il capitolo 2 quello della stella di massa intermedia anche se la apre l'altra stella.
const NODI_DEI_PASSAGGI := ["supernova_da_collasso", "stella_di_massa_intermedia", "capitolo_3_coppie_ed_esplosioni",
	"capitolo_4_generazioni_e_galassia", "polvere", "run_del_sole", "capitolo_7_oltre_la_galassia"]

## Le run delle prime stelle (R-COS-1445, R-COS-1630, R-COS-1635): per ognuna delle quattro, cio che apre la sua supernova
## debole (gli id dei nodi), l'elemento dell'avviso, l'ultimo strato aperto all'inizio della run, e la sua soglia.
const APERTI_DALLE_PRIME_STELLE := [["ossigeno"], ["neon", "magnesio"], ["silicio"], ["ferro", "supernova_da_collasso"]]
const AVVISO_DELLE_PRIME_STELLE := ["carbonio", "ossigeno", "magnesio", "silicio"]
const SOGLIE_DELLE_PRIME_STELLE := [210.0, 1400.0, 1.0, 1.0]

## Il tronco comprato (R-COS-1841, prompt 123): ogni nodo del tronco pronto costa 1 di metallicita spendibile. Sei nodi, in
## quattro acquisti (1, 2, 1 e 2 nodi). Il numero e quello del simulatore (COSTO_DI_UN_NODO_DEL_TRONCO in
## parametri_dell_albero.py), e una prova lo confronta.
const COSTO_DI_UN_NODO_DEL_TRONCO := 1

## L'ordine dei figli (R-COS-1676, R-COS-1679, la tabella "L'ordine dei figli", da R-COS-1682 a R-COS-1710): per ogni
## genitore con piu figli da comprare, i loro id nell'ordine in cui si vedono, uno alla volta. I nodi del tronco e quelli
## aperti dall'inizio stanno fuori dall'ordine. Copia di ORDINE del simulatore (albero_degli_elementi.py): le prove la
## confrontano con il caso progressione_dell_albero/ordine.
const ORDINE_DEI_FIGLI := {
	"cattura_lenta_di_neutroni": ["stronzio", "cattura_auto"],
	"idrogeno": ["innesco", "tocco_gas", "grumo_di_gas_in_caduta"],
	"grumo_di_gas_in_caduta": ["grumo_frequenza", "grumo_ricompensa", "grumo_raccolta"],
	"elio": ["tocco_calore", "berillio_8"],
	"tocco_calore": ["tocco_innesco", "tocco_termostato", "tocco_mano"],
	"berillio_8": ["berillio_frequenza", "berillio_raccolta"],
	"raffreddamento_del_gas": ["stella_di_massa_intermedia", "brillamento_di_nana_rossa", "nube_troppo_piccola"],
	"supernova_da_collasso": ["stella_molto_massiccia", "stella_di_neutroni", "nichel", "raggio_cosmico", "arricchimento",
		"reset_auto", "titanio", "vanadio", "scandio", "potassio"],
	"raggio_cosmico": ["berillio", "boro", "raggio_frequenza", "raggio_raccolta", "raggio_fortuna", "raggio_sicuro"],
	"ferro": ["venti", "tocco_trattenuto"],
	"neon": ["sodio", "alluminio", "fosforo", "cloro", "riga_del_neon"],
	"riga_del_neon": ["rame", "rubidio"],
	"silicio": ["zolfo", "polvere"],
	"stella_di_massa_intermedia": ["cattura_lenta_di_neutroni", "fluoro", "nana_bianca_di_carbonio_e_ossigeno"],
	"brillamento_di_nana_rossa": ["brillamento_frequenza", "brillamento_raccolta"],
	"zirconio": ["niobio", "bario"],
	"bario": ["lantanio", "itterbio", "mercurio", "piombo"],
	"nichel": ["cobalto", "zinco"],
	"capitolo_3_coppie_ed_esplosioni": ["posto_compagno", "banco_delle_ricette", "supernova_magnetorotazionale", "esplosioni_ricche"],
	"posto_compagno": ["trasferimento_di_massa", "nova", "binaria_a_raggi_x"],
	"banco_delle_ricette": ["inviluppo_comune", "kilonova", "supernova_di_tipo_ia"],
	"kilonova": ["lampo_gamma_e_onda_gravitazionale", "cattura_rapida_di_neutroni", "capitolo_4_generazioni_e_galassia"],
	"cattura_rapida_di_neutroni": ["selenio", "rodio", "argento", "indio", "antimonio", "samario", "lutezio", "renio"],
	"capitolo_4_generazioni_e_galassia": ["censimento_galattico", "galassia_nana_in_arrivo",
		"buco_nero_supermassiccio_centrale", "gas_riciclato"],
	"galassia_nana_in_arrivo": ["fusione_con_una_galassia_nana", "galassia_nana_frequenza", "galassia_nana_raccolta"],
	"disco_protoplanetario": ["linea_della_neve", "accrescimento_di_ciottoli", "ambiente_tranquillo", "compagna_larga",
		"disco_massiccio", "collisione_nel_disco_di_detriti", "run_del_sole"],
	"collisione_nel_disco_di_detriti": ["collisione_frequenza", "collisione_raccolta"],
	"run_del_sole": ["nebulosa_massiccia", "giove_che_migra", "polvere_della_zona_fredda", "radio", "protoattinio", "promezio", "sciame_di_meteore"],
	"censimento_galattico": ["stelle_in_ammassi", "capitolo_7_oltre_la_galassia"],
	"sciame_di_meteore": ["sciame_frequenza", "sciame_raccolta"],
	"capitolo_7_oltre_la_galassia": ["pozzi_di_materia_oscura", "flusso_guidato", "galassie_che_cadono",
		"alone_in_crescita", "galassia_ellittica", "scontro_tra_ammassi", "finale_espansione_continua"],
	"scontro_tra_ammassi": ["scontro_frequenza", "scontro_raccolta"],
}

## Il coefficiente dei metalli (R-COS-1636): la metallicita del reset e la radice quarta di coefficiente per somma dei
## metalli per fattore di resa (R-COS-1448, R-COS-1631), tarato perche la prima supernova dia 10.
const COEFFICIENTE_DEI_METALLI := 0.0862

## Gli elementi che non sono metalli: la metallicita e tutto cio che e piu pesante dell'elio (R-COS-1448).
const NON_METALLI := ["idrogeno", "elio"]

## Il nodo di ogni resto (R-COS-1651, R-COS-1652): una run lascia il suo resto solo con il nodo comprato. La chiave e il
## resto di Classi.PROFILI; le due nane bianche hanno lo stesso nodo.
const NODI_DEI_RESTI := {"stella di neutroni": "stella_di_neutroni", "buco nero": "buco_nero_stellare",
	"nana bianca": "nana_bianca_di_carbonio_e_ossigeno"}

## I nodi delle classi (R-COS-1543, R-COS-1502, R-COS-1462): la classe si gioca con il suo nodo aperto.
const NODI_DELLE_CLASSI := {Classi.MOLTO_MASSICCIA: "stella_molto_massiccia",
	Classi.INTERMEDIA: "stella_di_massa_intermedia", Classi.NUBE_TROPPO_PICCOLA: "nube_troppo_piccola"}

## I nodi che aprono il capitolo 2, le due stelle: basta il primo comprato, perche nessuna delle due viene per forza prima
## dell'altra. E quello del capitolo 3.
const NODI_DEL_CAPITOLO_2 := [NODI_DELLE_CLASSI[Classi.MOLTO_MASSICCIA], NODI_DELLE_CLASSI[Classi.INTERMEDIA]]
const NODO_DEL_CAPITOLO_3 := "capitolo_3_coppie_ed_esplosioni"

## I nodi degli eventi dei capitoli 1 e 2 (R-COS-1451): l'evento compare solo con il suo nodo comprato.
const NODI_DEGLI_EVENTI := {"Grumo di gas in caduta": "grumo_di_gas_in_caduta", "Berillio-8": "berillio_8",
	"Raggio cosmico": "raggio_cosmico", "Brillamento di nana rossa": "brillamento_di_nana_rossa",
	"Lampo gamma e onda gravitazionale": "lampo_gamma_e_onda_gravitazionale",
	"Galassia nana in arrivo": "galassia_nana_in_arrivo", "Collisione nel disco di detriti": "collisione_nel_disco_di_detriti",
	"Sciame di meteore": "sciame_di_meteore", "Scontro tra ammassi": "scontro_tra_ammassi"}

## Le meccaniche dei capitoli dal 3 al finale, che lavorano solo con il loro nodo comprato (R-COS-1641).
const POSTO_COMPAGNO := "posto_compagno"
const NOVA := "nova"
const BINARIA := "binaria_a_raggi_x"
const MAGNETOROTAZIONALE := "supernova_magnetorotazionale"
const BANCO := "banco_delle_ricette"
const CENSIMENTO := "censimento_galattico"
const DISCO := "disco_protoplanetario"

## Il nodo di ogni ricetta del banco (R-COS-1641): la ricetta si fa solo con il Banco delle ricette e il suo nodo. La
## chiave e il nome della ricetta di Banco.RICETTE.
const NODI_DELLE_RICETTE := {"Supernova di tipo Ia": "supernova_di_tipo_ia", "Kilonova": "kilonova",
	"Buco nero supermassiccio centrale": "buco_nero_supermassiccio_centrale",
	"Fusione con una galassia nana": "fusione_con_una_galassia_nana", "Galassia ellittica": "galassia_ellittica"}

## Il nodo dell'apertura di ogni capitolo dal 3 (R-COS-1450, R-COS-1644): il capitolo si apre con le sue condizioni e il
## suo nodo. Il 5 si apre con Polvere, il 6 con la Run del Sole; il finale e il capitolo 8 (Finale.CAPITOLO).
const NODI_DELLE_APERTURE := {3: "capitolo_3_coppie_ed_esplosioni", 4: "capitolo_4_generazioni_e_galassia", 5: "polvere",
	6: "run_del_sole", 7: "capitolo_7_oltre_la_galassia", 8: "finale_espansione_continua"}

## Come si dice la porta di un picco (R-COS-151), nei requisiti: "la porta dello zirconio, tappa 1".
const ARTICOLI_DEI_PICCHI := {"zirconio": "dello zirconio", "bario": "del bario", "piombo": "del piombo"}

## Le voci dei resti che un requisito "al posto" chiede (R-COS-1643): il requisito c'e quando il resto e nell'album.
const VOCI_DEL_RESTO_AL_POSTO := {"nana bianca": [Compagno.NANA_CO, Compagno.NANA_ONEMG],
	"stella di neutroni": [Compagno.STELLA_DI_NEUTRONI]}

## Le linee tratteggiate dell'albero, [da, a]: sono un disegno, non un requisito (prompt 92). Le prime otto sono le seconde vie
## della cattura lenta verso gli elementi della kilonova (R-COS-1444): la cattura lenta fa una parte dell'elemento. Le altre
## sei vanno al contrario, dall'elemento della kilonova al nodo della cattura lenta la cui strada passa per lui
## (R-COS-1628). Vengono dalla colonna Note della tabella dei nodi ("Seconda via disegnata da", "Linea tratteggiata dal").
const LINEE_TRATTEGGIATE := [["arsenico", "selenio"], ["rutenio", "rodio"], ["palladio", "argento"], ["cadmio", "indio"],
	["stagno", "antimonio"], ["neodimio", "samario"], ["itterbio", "lutezio"], ["tungsteno", "renio"],
	["cripto", "rubidio"], ["rodio", "palladio"], ["argento", "cadmio"], ["indio", "stagno"], ["lutezio", "afnio"],
	["oro", "mercurio"]]


## Vero se il passaggio che si salva con il nome di "id" e aperto, e con lui la sua zona della discesa: basta il suo
## nodo, e per quello del capitolo 2 il capitolo, che si apre con la prima delle due stelle.
static func passaggio_aperto(a: Albero, id: String) -> bool:
	return capitolo(a) >= 2 if id in NODI_DEL_CAPITOLO_2 else aperto(a, id)


## I nodi che aprono il passaggio di "id".
static func nodi_del_passaggio(id: String) -> Array:
	return NODI_DEL_CAPITOLO_2 if id in NODI_DEL_CAPITOLO_2 else [id]


## I nodi dei passaggi gia aperti in questo albero.
static func passaggi_aperti(a: Albero) -> Array:
	return NODI_DEI_PASSAGGI.filter(func(id): return passaggio_aperto(a, id))


# ---------- i nodi aperti ----------

## Vero se il nodo e aperto: comprato, o aperto dall'inizio, o aperto giocando, cioe con almeno un livello.
static func aperto(a: Albero, id: String) -> bool:
	if Albero.nodo_dell_albero(id).is_empty():
		return true
	return a.livello(id) >= 1


## L'id del nodo di un elemento: il nome del nodo in minuscolo (l'azoto e il nodo "cno", R-COS-1453).
static func nodo_dell_elemento(elemento: String) -> String:
	return "cno" if elemento == "azoto" else elemento


## Vero se l'elemento e aperto (R-COS-1440): il suo nodo e aperto. Un elemento senza nodo (il nettunio, della Tecnica)
## conta come aperto: l'albero non lo chiude.
static func elemento_aperto(a: Albero, elemento: String) -> bool:
	var id := nodo_dell_elemento(elemento)
	if Albero.nodo_dell_albero(id).get("tipo", "") != "Elemento":
		return true
	return aperto(a, id)


## Gli elementi di un dizionario {elemento: quantita} senza quelli chiusi (R-COS-1440).
static func solo_aperti(a: Albero, elementi: Dictionary) -> Dictionary:
	var aperti := {}
	for e in elementi:
		if elemento_aperto(a, e):
			aperti[e] = elementi[e]
	return aperti


## Apre i nodi aperti dall'inizio (R-COS-1439): l'Idrogeno, l'Elio, il Carbonio, il Litio e le Stelle di Popolazione
## III. A inizio partita.
static func apri_l_inizio(a: Albero) -> void:
	for n in Albero.NODI_DELL_ALBERO:
		if n.get("aperto_dall_inizio", false) and a.livello(n["id"]) < 1:
			a.livelli[n["id"]] = 1


## Quanti generatori accende il tronco aperto (R-COS-1446): i primi, finche il loro elemento e aperto.
static func generatori_accesi(a: Albero) -> int:
	var accesi := 0
	for elemento in ACCENDE:
		if not elemento_aperto(a, elemento):
			break
		accesi += 1
	return accesi


# ---------- le run delle prime stelle (R-COS-1445) ----------

## La run delle prime stelle che viene, da 1 a 4, o 0 se il ferro e aperto: allora la stella e quella di oggi. Conta gli
## strati gia aperti dalle supernove deboli: uno strato pronto e non ancora preso (R-COS-1677) non e aperto.
static func stadio_delle_prime_stelle(a: Albero) -> int:
	for i in APERTI_DALLE_PRIME_STELLE.size():
		for id in APERTI_DALLE_PRIME_STELLE[i]:
			if Albero.nodo_dell_albero(id).get("tipo", "") == "Elemento" and not aperto(a, id):
				return i + 1
	return 0


## La supernova debole della run delle prime stelle numero "stadio" rende pronto il suo strato (R-COS-1677): i suoi nodi
## del tronco aspettano il tocco del giocatore nel riepilogo del reset. Restituisce gli id.
static func rendi_pronto_lo_strato(a: Albero, stadio: int) -> Array:
	var pronti: Array = APERTI_DALLE_PRIME_STELLE[stadio - 1]
	for id in pronti:
		if not aperto(a, id) and not id in a.pronti:
			a.pronti.append(id)
	return pronti.duplicate()


## Quanto costano i nodi del tronco "ids" (R-COS-1841): 1 di metallicita spendibile ciascuno.
static func costo_del_tronco(ids: Array) -> int:
	return ids.size() * COSTO_DI_UN_NODO_DEL_TRONCO


## Il tocco del giocatore (R-COS-1677): i nodi del tronco pronti diventano aperti, e si vede il loro primo figlio. Il prezzo
## lo paga Partita.prendi_il_tronco (R-COS-1841). Con "ids" prende solo quelli (il bottone della scheda di un nodo), senza
## prende tutti i pronti (il bottone del riquadro). Restituisce gli id presi, nell'ordine in cui erano pronti.
static func prendi_i_pronti(a: Albero, ids: Array = []) -> Array:
	var presi := a.pronti.filter(func(id): return ids.is_empty() or id in ids)
	for id in presi:
		a.livelli[id] = maxi(1, a.livello(id))
		a.pronti.erase(id)
	return presi


## Vero se il nodo del tronco e pronto e aspetta il tocco (R-COS-1677).
static func pronto(a: Albero, id: String) -> bool:
	return id in a.pronti


## L'elemento dell'avviso di una run delle prime stelle (R-COS-1630): l'ultimo strato aperto all'inizio della run.
static func elemento_dell_avviso(stadio: int) -> String:
	return AVVISO_DELLE_PRIME_STELLE[stadio - 1]


## La soglia dell'avviso di una run delle prime stelle (R-COS-1635).
static func soglia_dell_avviso(stadio: int) -> float:
	return SOGLIE_DELLE_PRIME_STELLE[stadio - 1]


# ---------- le classi e i capitoli ----------

## Vero se la classe si gioca (R-COS-1445, R-COS-1438): le prime stelle finche il ferro e chiuso, e allora solo loro; poi
## la stella massiccia, e le altre con il loro nodo.
static func classe_aperta(a: Albero, classe: String) -> bool:
	var prime := stadio_delle_prime_stelle(a) > 0
	if classe == Classi.PRIME_STELLE:
		return prime
	if prime:
		return false
	if classe == Classi.MASSICCIA:
		return true
	return NODI_DELLE_CLASSI.has(classe) and aperto(a, NODI_DELLE_CLASSI[classe])


## Il capitolo aperto, fino al 2: il capitolo 2 si apre con il nodo della prima stella comprata, molto massiccia o di
## massa intermedia (R-COS-2456).
static func capitolo(a: Albero) -> int:
	return 2 if NODI_DEL_CAPITOLO_2.any(func(id): return aperto(a, id)) else 1


## Vero se la run lascia il suo resto (R-COS-1651): con il nodo del resto aperto. Una classe senza resto non ne lascia.
static func resto_lasciato(a: Albero, resto: String) -> bool:
	return resto != "" and (not NODI_DEI_RESTI.has(resto) or aperto(a, NODI_DEI_RESTI[resto]))


## Vero se l'evento compare nelle run (R-COS-1451): con il suo nodo comprato.
static func evento_comprato(a: Albero, evento: String) -> bool:
	return not NODI_DEGLI_EVENTI.has(evento) or aperto(a, NODI_DEGLI_EVENTI[evento])


# ---------- vedere e comprare un nodo (R-COS-1442, R-COS-1443, R-COS-1449, R-COS-1450) ----------

## Il capitolo e i fratelli prima di ogni nodo, per id: dipendono solo dalle tabelle, e la mappa li chiede per tutti i
## nodi. Si calcolano una volta.
static var _capitoli := {}
static var _fratelli := {}


## Gli altri nodi che un nodo chiede, oltre al genitore: gli "anche".
static func nodi_chiesti(id: String) -> Array:
	return Albero.nodo_dell_albero(id).get("anche", [])


## Il capitolo da cui un nodo c'e: il suo "dal capitolo" nella tabella, o quello del nodo di oggi (R-COS-895). Un nodo di
## un capitolo non si vede prima del capitolo (R-COS-1442) e non si compra (come il simulatore, Modello.nodo_comprabile).
static func capitolo_del_nodo(id: String) -> int:
	if not _capitoli.has(id):
		_capitoli[id] = maxi(int(Albero.nodo_dell_albero(id).get("dal_capitolo", 1)),
			int(Albero.dati_del_nodo(id).get("dal_capitolo", 1)))
	return _capitoli[id]


## I fratelli che vengono prima del nodo nell'ordine dei figli (R-COS-1676). Vuoto per un nodo fuori dall'ordine: un
## figlio unico, un nodo del tronco o uno aperto dall'inizio (R-COS-1679).
static func fratelli_prima(id: String) -> Array:
	if not _fratelli.has(id):
		var figli: Array = ORDINE_DEI_FIGLI.get(String(Albero.nodo_dell_albero(id).get("genitore", "")), [])
		var i := figli.find(id)
		_fratelli[id] = figli.slice(0, i) if i > 0 else []
		_fratelli[id].make_read_only()
	return _fratelli[id]


## I fratelli prima del nodo ancora chiusi: lo fermano, un figlio alla volta (R-COS-1676, R-COS-1679). Un fratello che
## si vede ma non si puo ancora comprare ferma anche lui i fratelli dopo.
static func fratelli_prima_chiusi(a: Albero, id: String) -> Array:
	return fratelli_prima(id).filter(func(x): return not aperto(a, x))


## Vero se il nodo e del tronco: aperto dall'inizio o che si apre giocando. Non si compra.
static func del_tronco(id: String) -> bool:
	var n := Albero.nodo_dell_albero(id)
	return n.get("aperto_dall_inizio", false) or n.get("si_apre_giocando", false)


## Vero se il nodo si vede nell'albero (R-COS-1676): di un nodo aperto si vede un figlio solo, il primo dei suoi figli
## nell'ordine dei figli non ancora aperto; un figlio unico si vede con il genitore aperto. Mai prima del suo capitolo.
## La radice, l'Idrogeno, si vede sempre. Un nodo del tronco si vede da quando e pronto (R-COS-1677): prima non e un punto
## di domanda, come nella vista del simulatore, che non lo conta (Proposta di Claude, prompt 109). Il capitolo 2 c'e
## dalla sua soglia di metallicita totale, come per comprare (A-COS-210); i capitoli dopo quando sono aperti.
static func visibile(p: Partita, id: String) -> bool:
	var n := Albero.nodo_dell_albero(id)
	if aperto(p.albero, id) and n.get("aperto_dall_inizio", false):
		return true
	if n.get("si_apre_giocando", false):
		return aperto(p.albero, id) or pronto(p.albero, id)
	if not _capitolo_c_e(p, capitolo_del_nodo(id)):
		return false
	# Un nodo gia comprato si vede anche con il genitore chiuso: un salvataggio di prima puo avere il Capitolo 7
	# comprato senza il Censimento galattico, che ora e il suo genitore.
	if n.get("genitore", "") != "" and not aperto(p.albero, n["genitore"]) and not aperto(p.albero, id):
		return false
	return aperto(p.albero, id) or fratelli_prima_chiusi(p.albero, id).is_empty()


## Vero se il capitolo c'e per i nodi: il 2 dalla sua soglia di metallicita totale (R-COS-248), come il simulatore, gli
## altri quando sono aperti.
static func _capitolo_c_e(p: Partita, capitolo_n: int) -> bool:
	if capitolo_n <= 1:
		return true
	if capitolo_n == 2:
		return p.capitolo() >= 2 or p.metallicita_totale.a_float() >= Classi.SOGLIA_DEL_CAPITOLO_2
	return p.aperto_il_capitolo(capitolo_n)


## I requisiti di un nodo, oltre al genitore, uno per uno, ognuno con la sua spunta (R-COS-1443): [[testo, vero se c'e]].
## Le parole sono nomi umani: la vista li fa passare da Nomi. Ci sono anche i requisiti della partita (prompt 96, come il
## simulatore, albero_degli_elementi.requisiti_della_partita): le kilonove fatte (R-COS-154), la porta del picco aperta
## (R-COS-151), il resto al posto (R-COS-1643), gli elementi prodotti, le voci comuni dell'album Pianeti (R-COS-284), il
## censimento (R-COS-1642), le voci nell'album.
static func requisiti(p: Partita, id: String) -> Array:
	var a := p.albero
	var totale := p.metallicita_totale.a_float()
	var n := Albero.nodo_dell_albero(id)
	var lista := []
	if n.get("genitore", "") != "":
		var g := Albero.nodo_dell_albero(n["genitore"])
		lista.append([String(g["nome"]), aperto(a, g["id"])])
	for altro in nodi_chiesti(id):
		lista.append([String(Albero.nodo_dell_albero(altro)["nome"]), aperto(a, altro)])
	# Un nodo che ne chiede un altro fino all'ultimo livello (R-COS-2166).
	for altro in n.get("al_massimo", []):
		lista.append(["%s al massimo" % Albero.nodo_dell_albero(altro)["nome"], a.livello(altro) >= Albero.livello_massimo(altro)])
	# O almeno fino a un livello (R-COS-2278).
	var al_livello: Dictionary = n.get("al_livello", {})
	for altro in al_livello:
		lista.append(["%s al livello %d" % [Albero.nodo_dell_albero(altro)["nome"], al_livello[altro]], a.livello(altro) >= al_livello[altro]])
	if n.has("metallicita_totale"):
		var soglia := float(n["metallicita_totale"])
		lista.append([con_quanto_manca("metallicità totale almeno %d" % int(soglia), totale, soglia), totale >= soglia])
	var c := capitolo_del_nodo(id)
	if c >= 2:
		# Il capitolo 2, come il simulatore: la sua soglia di metallicita totale (R-COS-248); dal 3, il capitolo aperto.
		lista.append(["capitolo %d aperto" % c, _capitolo_c_e(p, c)])
	lista.append_array(requisiti_della_partita(p, n))
	return lista


## I requisiti di un nodo che dipendono dalla partita (prompt 95 e 96): [[testo, vero se c'e]].
static func requisiti_della_partita(p: Partita, n: Dictionary) -> Array:
	var lista := []
	if n.has("kilonove"):
		var k := int(n["kilonove"])
		var fatte := "una kilonova fatta al banco" if k == 1 else "%d kilonove fatte al banco" % k
		lista.append([con_quanto_manca(fatte, p.banco.kilonove_totali, k), p.banco.kilonove_totali >= k])
	if n.has("porta"):
		var picco: String = n["porta"][0]
		var tappa := int(n["porta"][1])
		lista.append(["nella Tavola, la porta %s aperta fino alla tappa %d" % [ARTICOLI_DEI_PICCHI.get(picco, "del " + picco), tappa],
			RigheDellaTavola.porta_aperta({picco: Tavola.livello_di(p, picco)}, picco, tappa)])
	if n.has("al_posto"):
		var voci: Array = VOCI_DEL_RESTO_AL_POSTO[n["al_posto"]]
		lista.append(["una %s nell'album Destini stellari" % n["al_posto"], voci.any(func(v): return p.album.copie_di(v) >= 1)])
	for e in n.get("prodotti", []):
		var nome := String(Albero.nodo_dell_albero(e)["nome"])
		lista.append(["%s già prodotto" % nome.to_lower(), p.elementi_totali.has(e) and not (p.elementi_totali[e] as NumeroGrande).e_zero()])
	if n.has("voci_di_pianeti"):
		var voci := Capitolo6.voci_comuni_dei_pianeti(p.album)
		var servono := int(n["voci_di_pianeti"])
		lista.append([con_quanto_manca("%d voci nell'album Pianeti" % servono, voci, servono), voci >= servono])
	if n.has("censimento"):
		var censito := Capitolo7.totale_del_censimento(p)
		var soglia_del_censimento := float(n["censimento"])
		# La soglia con la tolleranza del capitolo 7, per la spunta e per "(ora ...)".
		var basta := soglia_del_censimento * (1.0 - Capitolo7.TOLLERANZA)
		lista.append([con_quanto_manca("censimento galattico di %d masse solari" % int(soglia_del_censimento), censito,
			basta), censito >= basta])
	for v in n.get("voci", []):
		lista.append(["%s nell'album" % v, p.album.copie_di(v) >= 1])
	return lista


## Il testo di un requisito con un numero: se manca, dice anche dove si e arrivati, "metallicità totale almeno 40
## (ora 23)" (prompt 93, Proposta). Il numero di adesso si arrotonda per difetto, cosi non sembra gia arrivato.
static func con_quanto_manca(testo: String, adesso: float, serve: float) -> String:
	if adesso >= serve:
		return testo
	return "%s (ora %d)" % [testo, int(floorf(adesso))]


## Vero se i requisiti del nodo ci sono tutti, oltre al costo: allora il punto di domanda lascia il posto al nome
## (R-COS-1443). Un nodo aperto ha il nome.
static func noto(p: Partita, id: String) -> bool:
	if aperto(p.albero, id):
		return true
	for r in requisiti(p, id):
		if not r[1]:
			return false
	return true


## Le regole dell'albero per comprare il nodo, senza il costo e il momento (R-COS-1449, R-COS-1450): non del tronco, con
## tutti i requisiti, e con l'elemento che il nodo chiede come prezzo (R-COS-1894, R-COS-1897); con_il_prezzo falso non lo
## guarda, per dire se manca solo quello.
static func comprabile(p: Partita, id: String, con_il_prezzo: bool = true) -> bool:
	var n := Albero.nodo_dell_albero(id)
	if n.is_empty():
		return true
	if n.get("aperto_dall_inizio", false) or n.get("si_apre_giocando", false):
		return false
	# Un figlio alla volta (R-COS-1676): si compra solo il primo figlio non ancora aperto, come nel simulatore.
	if not fratelli_prima_chiusi(p.albero, id).is_empty():
		return false
	for r in requisiti(p, id):
		if not r[1]:
			return false
	return not con_il_prezzo or prezzo_pagabile(p, id)


## Quanto resta da spendere di un elemento (R-COS-1894): il totale prodotto meno quanto i nodi ne hanno consumato.
static func elementi_che_restano(p: Partita, elemento: String) -> float:
	var prodotto: float = p.elementi_totali.get(elemento, NumeroGrande.zero()).a_float()
	var speso: float = p.elementi_spesi.get(elemento, NumeroGrande.zero()).a_float()
	return prodotto - speso


## Vero se il nodo non ha un prezzo in elementi, o se la partita ha l'elemento che chiede (R-COS-1897): senza, il nodo non
## si compra, anche con la metallicita che basta. Il margine di un miliardesimo e per i conti in virgola mobile, come nel
## simulatore.
static func prezzo_pagabile(p: Partita, id: String) -> bool:
	var prezzo := Albero.prezzo_in_elementi(id)
	if prezzo.is_empty():
		return true
	return elementi_che_restano(p, prezzo[0]) >= float(prezzo[1]) * (1.0 - 1e-9)


## Consuma l'elemento che il nodo chiede (R-COS-1894), dopo l'acquisto. Senza prezzo non fa niente.
static func paga_il_prezzo(p: Partita, id: String) -> void:
	var prezzo := Albero.prezzo_in_elementi(id)
	if prezzo.is_empty():
		return
	var elemento: String = prezzo[0]
	p.elementi_spesi[elemento] = p.elementi_spesi.get(elemento, NumeroGrande.zero()).piu(float(prezzo[1]))


# ---------- le meccaniche e le aperture dei capitoli dopo il 2 (R-COS-1641, R-COS-1644) ----------

## Vero se il banco fa la ricetta (R-COS-1641): con il Banco delle ricette e il nodo della ricetta.
static func ricetta_comprata(a: Albero, ricetta: String) -> bool:
	return aperto(a, BANCO) and (not NODI_DELLE_RICETTE.has(ricetta) or aperto(a, NODI_DELLE_RICETTE[ricetta]))


## Vero se il resto puo andare al posto "compagno" (R-COS-1641): con il Posto "compagno"; una nana bianca solo con la Nova,
## una stella di neutroni (anche la pulsar) solo con la Binaria a raggi X. Nessuno ("") si puo sempre.
static func resto_al_posto(a: Albero, resto: String) -> bool:
	if resto == "":
		return true
	if not aperto(a, POSTO_COMPAGNO):
		return false
	if Compagno.fa_novae(resto):
		return aperto(a, NOVA)
	if resto in [Compagno.STELLA_DI_NEUTRONI, Compagno.PULSAR]:
		return aperto(a, BINARIA)
	return true


## Vero se il nodo dell'apertura del capitolo e comprato (R-COS-1450, R-COS-1644). Un capitolo senza nodo (1, 2) si.
static func apertura_comprata(a: Albero, capitolo_n: int) -> bool:
	return not NODI_DELLE_APERTURE.has(capitolo_n) or aperto(a, NODI_DELLE_APERTURE[capitolo_n])


## Il capitolo che un nodo apre, se e un'apertura dal capitolo 3 in poi; 0 se no.
static func capitolo_dell_apertura(id: String) -> int:
	for c in NODI_DELLE_APERTURE:
		if NODI_DELLE_APERTURE[c] == id:
			return c
	return 0


# ---------- la metallicita del reset (R-COS-1448, R-COS-1631, R-COS-1632) ----------

## Per ogni generatore della run, quanti metalli fa per unita del suo prodotto della catena (R-COS-1632): il prodotto stesso
## se e un metallo, gli altri elementi delle sue fusioni, all'ultimo generatore delle stelle massicce gli elementi
## dell'esplosione, alla fusione dell'elio l'azoto della Rotazione. Solo gli elementi aperti, e senza le righe della
## Tavola: cosi la somma cresce in linea retta dentro ogni tratto della run, come nel simulatore (pesi_dei_metalli).
static func pesi_dei_metalli(p: Partita) -> Array:
	var pesi := []
	var n := p.fusioni()
	for k in n:
		var peso := 0.0
		var prodotto: String = R.GENERATORI[k]["produce"]
		if not prodotto in NON_METALLI and elemento_aperto(p.albero, prodotto):
			peso += 1.0
		var altri := p.in_piu(k)
		for e in altri:
			if not e in NON_METALLI and elemento_aperto(p.albero, e) and float(altri[e]) > 0.0:
				peso += float(altri[e])
		pesi.append(peso)
	# Gli elementi dell'esplosione, delle stelle massicce con la catena intera (R-COS-521).
	if not Classi.fascia(p.classe).is_empty() and n == R.GENERATORI.size():
		for e in R.AL_RESET:
			if elemento_aperto(p.albero, e) and float(R.AL_RESET[e]) > 0.0:
				pesi[n - 1] += float(R.AL_RESET[e])
	# L'azoto della Rotazione, dal carbonio (Albero.azoto).
	if p.albero.livello("rotazione") > 0 and Classi.profilo(p.classe)["rotazione"] and elemento_aperto(p.albero, "azoto") \
			and n > Partita.FUSIONE_DELL_ELIO:
		pesi[Partita.FUSIONE_DELL_ELIO] += Albero.ROTAZIONE_QUOTA / (1.0 + p.metallicita_totale.a_float() / Albero.ROTAZIONE_DIVISORE)
	return pesi


## La somma dei metalli della run: il prodotto della catena di ogni generatore per il suo peso.
static func metalli_della_run(p: Partita) -> NumeroGrande:
	var pesi := pesi_dei_metalli(p)
	var somma := NumeroGrande.zero()
	for k in pesi.size():
		if pesi[k] > 0.0:
			somma = somma.piu(p.prodotto_dal_generatore[k].per(pesi[k]))
	return somma
