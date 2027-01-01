class_name EffettiDegliElementi
extends RefCounted
## Che cosa da un elemento alla stella dopo (R-COS-1678, docs/cosmo/01-design-albero-stella-dopo.md): un nodo Elemento
## comprato cambia le run dopo secondo il ruolo vero dell'elemento nel gas da cui nasce la stella. Ogni elemento ha il
## suo effetto, nella tabella degli effetti (da R-COS-1714 a R-COS-1762). Hanno un effetto in numeri anche
## il carbonio, l'ossigeno, il magnesio, il silicio e il ferro del tronco (R-COS-1846);
## idrogeno, elio, litio e neon restano con il solo ruolo detto.
##
## I numeri vengono dal simulatore (tools/cosmo/simulatore/parametri_dell_albero.py, 'effetti_degli_elementi'), e le
## prove li confrontano con il caso progressione_dell_albero/effetti (prove/prove_della_progressione_dell_albero.gd).
## Ogni elemento moltiplica per 2 la sua grandezza, o per 0,5 una soglia o un'attesa (R-COS-1886).
##
## I sette processi (R-COS-1887): ogni elemento sta nel processo del suo sottoalbero, e quando tutti gli elementi di un
## processo sono aperti il processo e completo e ogni suo elemento conta come due nella somma degli effetti (sotto,
## "peso"). Un fattore f diventa 1 + 2 (f - 1), una soglia o un'attesa f diventa 1 / (1 + 2 (1 / f - 1)) (R-COS-1888,
## Proposta: 0,5 diventa 0,33), e il peso della polvere, la parte del seme e le copie di Nana bruna raddoppiano.
##
## E logica, senza schermo: le funzioni leggono l'albero, e chi fa i conti (la partita, il tocco, gli eventi) le chiama.
## L'effetto vale dalla run dopo l'acquisto: i nodi si comprano al reset, prima che la run nuova parta.

## Il fosforo (R-COS-1715): la metallicita al minuto di Venti stellari, per questo fattore.
const VENTI_DEL_FOSFORO := 2.0
## Il cloro (R-COS-1716): i venti contano da un tempo prima dell'accensione, i secondi dell'accensione per questo fattore.
const INIZIO_DEI_VENTI_DEL_CLORO := 0.5
## Lo zolfo (R-COS-1717): l'idrogeno che serve all'innesco, per questo fattore.
const INNESCO_DELLO_ZOLFO := 0.5
## Il ferro del tronco (R-COS-1846) spinge i venti delle stelle calde, come il fosforo. Il carbonio e l'ossigeno erano
## sull'innesco: misurato nel simulatore, l'innesco piu basso non dava resa, e stanno nella polvere (sotto).
const VENTI_DEL_FERRO := 2.0
## La polvere (da R-COS-1719 a R-COS-1729, R-COS-1757, R-COS-1765): la quota di metallicita della stella di massa
## intermedia per 1 piu 0,25 per il peso di ogni elemento della polvere aperto. Il peso e la parte dell'elemento che sta
## nella polvere nella nube piu impoverita. Gli elementi della cattura rapida con la temperatura di condensazione sopra
## 1.296 K (da rodio a uranio nella lista) non hanno una misura nel gas: il loro peso e 0,95, il piu basso tra gli elementi
## misurati con quella temperatura (il magnesio), una Licenza di gioco.
const POLVERE_PER_PESO := 1.0
const PESI_DELLA_POLVERE := {"titanio": 0.999, "cromo": 0.995, "manganese": 0.98, "rame": 0.95, "germanio": 0.88,
	"zinco": 0.72, "calcio": 0.9998, "cobalto": 0.998, "vanadio": 0.99, "alluminio": 0.997, "gallio": 1.0, "scandio": 0.995,
	"rodio": 0.95, "samario": 0.95, "europio": 0.95, "gadolinio": 0.95, "terbio": 0.95, "disprosio": 0.95, "olmio": 0.95,
	"erbio": 0.95, "tulio": 0.95, "lutezio": 0.95, "renio": 0.95, "osmio": 0.95, "iridio": 0.95, "platino": 0.95,
	"torio": 0.95, "uranio": 0.95,
	# Gli elementi del tronco che stanno nella polvere (R-COS-1846; F-COS-1883, Jenkins 2009: carbonio 39%, ossigeno 42%,
	# magnesio 95%, silicio 96%, ferro 99,4% nella nube piu impoverita).
	"carbonio": 0.39, "ossigeno": 0.42, "magnesio": 0.95, "silicio": 0.96, "ferro": 0.994}
## Il potassio (R-COS-1788): le copie di Nana bruna in piu dalla Nube troppo piccola.
const COPIE_DI_NANA_BRUNA_DEL_POTASSIO := 2
## Le attese degli eventi (R-COS-1787, R-COS-1759, R-COS-1762): l'elemento, l'evento e il fattore dell'attesa.
const ATTESE := {"sodio": ["Brillamento di nana rossa", 0.5], "berillio": ["Raggio cosmico", 0.5],
	"argon": ["Grumo di gas in caduta", 0.5]}
## Il fluoro (R-COS-1761, R-COS-1875): i secondi di gas di ogni tocco della Pioggia di gas, per questo fattore.
const GAS_DEL_FLUORO := 2.0
## Il nichel (R-COS-2136): i blocchi di giallo che toglie alla barra del calore. Sempre questi, anche con il processo
## completo.
const BLOCCHI_DI_GIALLO_DEL_NICHEL := 1.0
## Il boro (R-COS-1760): il calore che la Compressione del nucleo perde al secondo, per questo fattore.
const PERDITA_DI_CALORE_DEL_BORO := 0.5
## I semi (R-COS-1713, da R-COS-1732 a R-COS-1755, R-COS-1758): la run aggiunge al reset questa parte di quanto la partita
## ha gia prodotto dell'elemento. Arsenico e rubidio sulla riga del neon della stella massiccia, gli altri sulla cattura
## lenta della stella di massa intermedia; il tecnezio e seme del rutenio, in cui decade.
const PARTE_DEL_SEME := 0.02
const SEMI_DELLA_RIGA_DEL_NEON := ["arsenico", "rubidio"]
const SEMI_DELLA_CATTURA_LENTA := ["stronzio", "ittrio", "zirconio", "niobio", "molibdeno", "rutenio", "palladio",
	"cadmio", "stagno", "bario", "lantanio", "cerio", "praseodimio", "neodimio", "itterbio", "afnio", "tantalio",
	"tungsteno", "mercurio", "tallio", "piombo", "bismuto"]
## Gli elementi che decadono danno il seme a quello in cui decadono: il tecnezio sul rutenio, i radioattivi delle catene
## dell'uranio e del torio sul piombo, dove la materia si ferma.
const SEMI_CHE_DECADONO := {"tecnezio": "rutenio", "radio": "piombo", "radon": "piombo", "polonio": "piombo",
	"protoattinio": "piombo", "attinio": "piombo", "francio": "piombo", "astato": "piombo"}
## I semi della cattura rapida: la run che ha fatto una kilonova o una Supernova magnetorotazionale parte
## con la stessa parte di quanto la partita ha gia prodotto dell'elemento. Sono gli elementi della cattura rapida senza un
## ruolo nel gas e senza la polvere refrattaria, tranne quelli che sono un orologio del Grande Freddo (indio, tellurio,
## xeno) e il promezio, che decade nel samario, anche lui un orologio: con il loro seme il finale arrivava al giorno 50
## invece che al 115.
const SEMI_DELLA_CATTURA_RAPIDA := ["selenio", "bromo", "cripto", "argento", "antimonio", "iodio", "cesio", "oro", "plutonio"]


## I sette processi (R-COS-1887). Un elemento sta nel processo del primo antenato del suo nodo tra questi nodi;
## se non ne ha nessuno, nel Big Bang e fusione. Il peso di un elemento di un processo completo e questo.
const PESO_DEL_PROCESSO_COMPLETO := 2
const NODI_DEI_PROCESSI := ["raggio_cosmico", "supernova_da_collasso", "riga_del_neon", "cattura_lenta_di_neutroni",
	"cattura_rapida_di_neutroni", "run_del_sole"]
const PROCESSO_DI_PARTENZA := "big_bang_e_fusione"
const NOME_DEL_PROCESSO_DI_PARTENZA := "Big Bang e fusione"

## {elemento: id del processo} e {id del processo: [i suoi elementi]}, riempiti la prima volta dall'albero dei nodi.
## "static var" e una variabile che sta nella classe e non in un oggetto: la costruisce il primo che la chiede.
static var _processo_di := {}
static var _elementi_di := {}


static func _conosci_i_processi() -> void:
	if not _elementi_di.is_empty():
		return
	for id in NODI_DEI_PROCESSI:
		_elementi_di[id] = []
	_elementi_di[PROCESSO_DI_PARTENZA] = []
	for n in Albero.NODI_DELL_ALBERO:
		if n.get("tipo", "") != "Elemento":
			continue
		var processo := PROCESSO_DI_PARTENZA
		var x: Dictionary = n
		while not x.is_empty():
			if x["id"] in NODI_DEI_PROCESSI:
				processo = x["id"]
				break
			x = Albero.nodo_dell_albero(x.get("genitore", ""))
		var elemento: String = "azoto" if n["id"] == "cno" else n["id"]
		_processo_di[elemento] = processo
		_elementi_di[processo].append(elemento)


## Gli id dei sette processi, nell'ordine in cui li mostra la vista: il Big Bang e fusione, poi i sei nodi.
static func processi() -> Array:
	return [PROCESSO_DI_PARTENZA] + NODI_DEI_PROCESSI


## Il nome di un processo, come lo dice la vista (i nomi dei nodi, e il Big Bang e fusione).
static func nome_del_processo(processo: String) -> String:
	if processo == PROCESSO_DI_PARTENZA:
		return NOME_DEL_PROCESSO_DI_PARTENZA
	return str(Albero.nodo_dell_albero(processo).get("nome", processo))


## Il processo di un elemento ("" per un elemento senza nodo, come il nettunio).
static func processo_dell_elemento(elemento: String) -> String:
	_conosci_i_processi()
	return _processo_di.get(elemento, "")


## Gli elementi di un processo.
static func elementi_del_processo(processo: String) -> Array:
	_conosci_i_processi()
	return _elementi_di.get(processo, [])


## Quanti elementi del processo sono aperti (R-COS-1891, "Cattura lenta di neutroni 12/23").
static func aperti_del_processo(a: Albero, processo: String) -> int:
	var aperti := 0
	for e in elementi_del_processo(processo):
		if AlberoDegliElementi.elemento_aperto(a, e):
			aperti += 1
	return aperti


## Vero se tutti gli elementi del processo sono aperti (R-COS-1887).
static func processo_completo(a: Albero, processo: String) -> bool:
	return aperti_del_processo(a, processo) == elementi_del_processo(processo).size()


## I processi completi, nell'ordine di processi().
static func processi_completi(a: Albero) -> Array:
	var completi := []
	for processo in processi():
		if processo_completo(a, processo):
			completi.append(processo)
	return completi


## Quanto conta un elemento aperto nella somma degli effetti: 1, o 2 se il suo processo e completo.
static func peso(a: Albero, elemento: String) -> int:
	var processo := processo_dell_elemento(elemento)
	if processo != "" and processo_completo(a, processo):
		return PESO_DEL_PROCESSO_COMPLETO
	return 1


## Un fattore che sale (R-COS-1888): 1 + peso (f - 1). Con il peso 1 e f stesso, senza il conto.
static func fattore_col_peso(f: float, peso_: int) -> float:
	return f if peso_ == 1 else 1.0 + float(peso_) * (f - 1.0)


## Una soglia o un'attesa (R-COS-1888, Proposta): 1 / (1 + peso (1 / f - 1)). Con il peso 1 e f stesso.
static func soglia_col_peso(f: float, peso_: int) -> float:
	return f if peso_ == 1 else 1.0 / (1.0 + float(peso_) * (1.0 / f - 1.0))


## Il segno di un processo completo (R-COS-1891), lo stesso dell'effetto sulla stella dopo (interfaccia.gd).
const SEGNO_DEL_PROCESSO_COMPLETO := Nomi.STELLINA


## Vero se il nodo dell'elemento e comprato. Solo i nodi Elemento contano: un elemento senza nodo non ha un effetto.
static func comprato(a: Albero, elemento: String) -> bool:
	if not a.effetti_accesi:
		return false
	var id := AlberoDegliElementi.nodo_dell_elemento(elemento)
	return Albero.nodo_dell_albero(id).get("tipo", "") == "Elemento" and AlberoDegliElementi.aperto(a, id)


## Il fosforo e il ferro: per quanto si moltiplica la metallicita al minuto dei venti.
static func fattore_dei_venti(a: Albero) -> float:
	var fattore := 1.0
	if comprato(a, "fosforo"):
		fattore = fattore_col_peso(VENTI_DEL_FOSFORO, peso(a, "fosforo"))
	if comprato(a, "ferro"):
		fattore *= fattore_col_peso(VENTI_DEL_FERRO, peso(a, "ferro"))
	return fattore


## Il cloro: per quanto si moltiplicano i secondi dell'accensione, da cui contano i venti.
static func inizio_dei_venti(a: Albero) -> float:
	return soglia_col_peso(INIZIO_DEI_VENTI_DEL_CLORO, peso(a, "cloro")) if comprato(a, "cloro") else 1.0


## Lo zolfo: per quanto si moltiplica l'idrogeno dell'innesco.
static func fattore_dell_innesco(a: Albero) -> float:
	return soglia_col_peso(INNESCO_DELLO_ZOLFO, peso(a, "zolfo")) if comprato(a, "zolfo") else 1.0


## La polvere: per quanto si moltiplica la quota di metallicita della stella di massa intermedia. I pesi degli elementi
## aperti si sommano, come le righe della Tavola sullo stesso elemento (R-GEN-239), e un elemento di un processo completo
## pesa il doppio (R-COS-1887).
static func quota_della_polvere(a: Albero) -> float:
	return a.ricorda("quota_della_polvere", _calcola_la_quota_della_polvere.bind(a))


static func _calcola_la_quota_della_polvere(a: Albero) -> float:
	var pesi := 0.0
	for e in PESI_DELLA_POLVERE:
		if comprato(a, e):
			pesi += float(PESI_DELLA_POLVERE[e]) * float(peso(a, e))
	return 1.0 + POLVERE_PER_PESO * pesi


## Il potassio: le copie di Nana bruna in piu.
static func copie_di_nana_bruna_in_piu(a: Albero) -> int:
	return COPIE_DI_NANA_BRUNA_DEL_POTASSIO * peso(a, "potassio") if comprato(a, "potassio") else 0


## Il sodio, il berillio e l'argon: per quanto si moltiplica l'attesa dell'evento.
static func fattore_dell_attesa(a: Albero, evento: String) -> float:
	var fattore := 1.0
	for e in ATTESE:
		if ATTESE[e][0] == evento and comprato(a, e):
			fattore *= soglia_col_peso(float(ATTESE[e][1]), peso(a, e))
	return fattore


## Il fluoro: per quanto si moltiplicano i secondi di gas di ogni tocco della Pioggia di gas.
static func fattore_del_gas(a: Albero) -> float:
	return fattore_col_peso(GAS_DEL_FLUORO, peso(a, "fluoro")) if comprato(a, "fluoro") else 1.0


## Il nichel: i blocchi di giallo in meno. Il processo completo non li raddoppia (R-COS-2136).
static func blocchi_di_giallo_in_meno(a: Albero) -> float:
	return BLOCCHI_DI_GIALLO_DEL_NICHEL if comprato(a, "nichel") else 0.0


## Il boro: per quanto si moltiplica il calore perso al secondo dalla Compressione del nucleo.
static func fattore_della_perdita_di_calore(a: Albero) -> float:
	return soglia_col_peso(PERDITA_DI_CALORE_DEL_BORO, peso(a, "boro")) if comprato(a, "boro") else 1.0


## I semi della run, {elemento: quantita}, da aggiungere al reset: ogni elemento seme aperto da la parte del seme di
## quanto la partita ne ha gia prodotto, prima di questa run ("totali", {elemento: NumeroGrande}). Arsenico e rubidio solo
## se la run ha la riga del neon accesa, gli altri solo se la cattura lenta della run e partita; gli elementi della cattura
## rapida solo se la run ha fatto una kilonova o una Supernova magnetorotazionale; il tecnezio sul rutenio, i radioattivi
## delle catene sul piombo.
## Il seme non e prodotto della stella: non ha il fattore di resa. Come il simulatore, il seme resta sull'elemento
## (R-COS-1766): la regola dice che la cattura lo porta avanti dal suo posto.
static func semi(a: Albero, totali: Dictionary, cattura_lenta: bool, riga_del_neon: bool, cattura_rapida: bool = false) -> Dictionary:
	var candidati := []
	var decadono := SEMI_CHE_DECADONO.duplicate()
	if riga_del_neon:
		candidati.append_array(SEMI_DELLA_RIGA_DEL_NEON)
	if cattura_lenta:
		candidati.append_array(SEMI_DELLA_CATTURA_LENTA)
		candidati.append_array(SEMI_CHE_DECADONO.keys())
	if cattura_rapida:
		candidati.append_array(SEMI_DELLA_CATTURA_RAPIDA)
	var esito := {}
	for e in candidati:
		if not comprato(a, e) or not totali.has(e):
			continue
		# la parte del seme conta due volte se il processo dell'elemento e completo (R-COS-1887)
		var quanto: NumeroGrande = (totali[e] as NumeroGrande).per(PARTE_DEL_SEME * float(peso(a, e)))
		if quanto.e_zero():
			continue
		var dove: String = decadono.get(e, e)
		esito[dove] = esito.get(dove, NumeroGrande.zero()).piu(quanto)
	return esito


## Che cosa da un elemento alla stella dopo, in parole e senza numeri (R-COS-1658): una frase con il guadagno e la sua
## condizione. La scheda la usa quando non c'e un numero di prima e dopo (prima_e_dopo). Vuota per un elemento senza
## effetto in numeri (idrogeno, elio, litio e neon, R-COS-1846). I nomi sono umani: la vista li fa passare da Nomi.nel_testo.
static func frase(elemento: String, albero: Albero = null) -> String:
	if elemento == "ferro":
		# Il ferro ha due effetti: i venti e la polvere (R-COS-1846).
		return "Con Venti stellari ×%s di metallicità, e la stella di massa intermedia ne dà di più al reset." % _cifra(VENTI_DEL_FERRO)
	if PESI_DELLA_POLVERE.has(elemento):
		return "La stella di massa intermedia dà più metallicità al reset."
	if ha_un_seme(elemento):
		# Con il nodo aperto e il processo completo il seme raddoppia (R-COS-1887).
		var volte := 1 if albero == null else peso(_albero_con(albero, elemento, true), elemento)
		return _frase_del_seme(elemento, volte * int(PARTE_DEL_SEME * 100.0))
	if ATTESE.has(elemento):
		return "%s passa più spesso." % Nomi.voce(ATTESE[elemento][0])
	match elemento:
		"fosforo":
			return "Con Venti stellari ×%s di metallicità." % _cifra(VENTI_DEL_FOSFORO)
		"cloro":
			return "Con Venti stellari: contano già da %s dell'innesco." % _parte(INIZIO_DEI_VENTI_DEL_CLORO)
		"zolfo":
			return "L'innesco chiede ×%s di idrogeno." % _cifra(INNESCO_DELLO_ZOLFO)
		"nichel":
			return "Con Compressione del nucleo: un blocco di giallo in meno."
		"boro":
			return "Con Compressione del nucleo: il calore si perde più piano."
		"fluoro":
			return "Con Pioggia di gas: ogni tocco dà ×%s di gas." % _cifra(GAS_DEL_FLUORO)
		"potassio":
			# Con il processo del potassio completo le copie raddoppiano (R-COS-1887), e la scheda lo deve dire.
			var copie := COPIE_DI_NANA_BRUNA_DEL_POTASSIO
			if albero != null:
				copie = copie_di_nana_bruna_in_piu(_albero_con(albero, "potassio", true))
			return "La Nube troppo piccola dà %d copie in più di Nana bruna." % copie
	return ""


## Vero se l'elemento da un seme (una parte di quanto gia prodotto) alla run dopo.
static func ha_un_seme(elemento: String) -> bool:
	return elemento in SEMI_DELLA_RIGA_DEL_NEON or elemento in SEMI_DELLA_CATTURA_LENTA \
			or elemento in SEMI_DELLA_CATTURA_RAPIDA or SEMI_CHE_DECADONO.has(elemento)


## La frase di un seme. Chi decade non resta: la stella parte con l'elemento in cui decade (SEMI_CHE_DECADONO), calcolato
## su quanto fatto di quello di partenza, e la frase li dice tutti e due. "quanto" e il numero tra parentesi, se c'e.
static func _frase_del_seme(elemento: String, per_cento: int, quanto: String = "") -> String:
	var che_cosa := "il %d%% di quanto hai fatto finora di %s" % [per_cento, elemento]
	if SEMI_CHE_DECADONO.has(elemento):
		che_cosa = "%s: %s" % [SEMI_CHE_DECADONO[elemento], che_cosa]
	if quanto != "":
		che_cosa += " (%s)" % quanto
	return "%s parte con %s." % [_chi_parte(elemento), che_cosa]


## Il soggetto della frase di un seme: chi parte con l'elemento, e a quale condizione.
static func _chi_parte(elemento: String) -> String:
	if elemento in SEMI_DELLA_RIGA_DEL_NEON:
		return "Con la riga del neon, la stella massiccia"
	if elemento in SEMI_DELLA_CATTURA_RAPIDA:
		return "La kilonova o la supernova magnetorotazionale"
	return "La stella di massa intermedia"


## Il fattore dei venti del cloro in parole: quale parte dell'innesco contano (0,5 la meta, un terzo col processo completo).
static func _parte(fattore: float) -> String:
	if is_equal_approx(fattore, 0.5):
		return "metà"
	if is_equal_approx(fattore, 1.0 / 3.0):
		return "un terzo"
	return "una parte"


## Gli effetti degli elementi che agiscono in questa run, per la Run (R-COS-1851): una voce per effetto, con
## "elementi" (i nomi degli elementi comprati che lo portano: i pezzi della polvere e i semi sono una voce sola, per non
## riempire la Run), "riga" (la frase intera, con il numero) e "breve" (la stessa in poche parole). Solo quelli che agiscono
## nella run di adesso: i venti solo in una run con i venti (la stella intermedia non li ha, R-COS-363) e con Venti stellari
## comprati; la polvere e i semi della cattura lenta solo nella stella di massa intermedia; il gas e il calore
## solo con il loro nodo del Tocco. I nomi sono umani: li cambia Nomi.nel_testo. Vuota con gli effetti spenti.
## Dipende solo dai nodi comprati e dalla classe, e si ricorda: chi la riceve non la modifica.
static func nella_run(p: Partita) -> Array:
	return p.albero.ricorda("nella_run di " + p.classe, _calcola_le_voci_della_run.bind(p.albero, p.classe))


static func _calcola_le_voci_della_run(a: Albero, classe: String) -> Array:
	var voci := []
	if not a.effetti_accesi:
		return voci
	var con_i_venti := a.livello("venti") > 0 and bool(Classi.profilo(classe)["venti"])
	if con_i_venti and comprato(a, "fosforo"):
		voci.append(_voce(["fosforo"], "Fosforo: i Venti stellari rendono il %s%% in più." % _per_cento(fattore_col_peso(VENTI_DEL_FOSFORO, peso(a, "fosforo")) - 1.0),
			"Fosforo: venti ×%s" % _cifra(fattore_col_peso(VENTI_DEL_FOSFORO, peso(a, "fosforo")))))
	if con_i_venti and comprato(a, "cloro"):
		voci.append(_voce(["cloro"], "Cloro: i Venti stellari cominciano a contare prima, dal %s%% dei secondi dell'accensione." % _per_cento(inizio_dei_venti(a)),
			"Cloro: venti in anticipo"))
	if con_i_venti and comprato(a, "ferro"):
		voci.append(_voce(["ferro"], "Ferro: i Venti stellari rendono il %s%% in più." % _per_cento(fattore_col_peso(VENTI_DEL_FERRO, peso(a, "ferro")) - 1.0),
			"Ferro: venti ×%s" % _cifra(fattore_col_peso(VENTI_DEL_FERRO, peso(a, "ferro")))))
	if comprato(a, "zolfo"):
		voci.append(_voce(["zolfo"], "Zolfo: l'innesco chiede il %s%% di idrogeno in meno." % _per_cento(1.0 - fattore_dell_innesco(a)),
			"Zolfo: innesco ×%s" % _cifra(fattore_dell_innesco(a))))
	if classe == Classi.INTERMEDIA:
		var polvere := []
		for e in PESI_DELLA_POLVERE:
			if comprato(a, e):
				polvere.append(e)
		if not polvere.is_empty():
			voci.append(_voce(polvere, "Polvere (%d %s): la quota di metallicità della stella di massa intermedia è ×%s." % [
				polvere.size(), "elemento" if polvere.size() == 1 else "elementi", _cifra(quota_della_polvere(a))],
				"Polvere: quota ×%s" % _cifra(quota_della_polvere(a))))
		var semi_ := []
		for e in SEMI_DELLA_CATTURA_LENTA + SEMI_CHE_DECADONO.keys():
			if comprato(a, e):
				semi_.append(e)
		if not semi_.is_empty():
			# Un numero per ogni peso presente: il 4% per gli elementi di un processo completo (R-COS-1887).
			var quote := []
			for e in semi_:
				var quota := "il %d%%" % (peso(a, e) * int(PARTE_DEL_SEME * 100.0))
				if not quota in quote:
					quote.append(quota)
			quote.sort()
			voci.append(_voce(semi_, "Semi (%d %s): la cattura lenta di questa run parte con %s di quello già prodotto." % [
				semi_.size(), "elemento" if semi_.size() == 1 else "elementi", " o ".join(quote)],
				"Semi: %d" % semi_.size()))
	for e in ATTESE:
		if comprato(a, e):
			voci.append(_voce([e], "%s: %s compare prima, con l'attesa ×%s." % [str(e).capitalize(), ATTESE[e][0], _cifra(soglia_col_peso(float(ATTESE[e][1]), peso(a, e)))],
				"%s: attesa ×%s" % [str(e).capitalize(), _cifra(soglia_col_peso(float(ATTESE[e][1]), peso(a, e)))]))
	if a.livello("tocco_gas") > 0 and comprato(a, "fluoro"):
		voci.append(_voce(["fluoro"], "Fluoro: ogni tocco della Pioggia di gas dà il %s%% di gas in più." % _per_cento(fattore_del_gas(a) - 1.0),
			"Fluoro: gas ×%s" % _cifra(fattore_del_gas(a))))
	if a.livello("tocco_calore") > 0 and comprato(a, "nichel"):
		voci.append(_voce(["nichel"], "Nichel: la barra del calore ha un blocco di giallo in meno.", "Nichel: giallo −1"))
	if a.livello("tocco_calore") > 0 and comprato(a, "boro"):
		voci.append(_voce(["boro"], "Boro: la Compressione del nucleo perde il %s%% di calore in meno." % _per_cento(1.0 - fattore_della_perdita_di_calore(a)),
			"Boro: calore ×%s" % _cifra(fattore_della_perdita_di_calore(a))))
	if a.livello("nube_troppo_piccola") > 0 and comprato(a, "potassio"):
		var copie := copie_di_nana_bruna_in_piu(a)
		voci.append(_voce(["potassio"], "Potassio: la Nube troppo piccola dà %d Nane brune in più." % copie, "Potassio: +%d Nane brune" % copie))
	return voci


static func _voce(elementi: Array, riga: String, breve: String) -> Dictionary:
	return {"elementi": elementi, "riga": riga, "breve": breve}


## La metallicita al minuto di Venti stellari, senza e con l'elemento, sulla metallicita totale di questa partita; senza il
## nodo Venti stellari dice il fattore dell'elemento.
static func _venti_prima_e_dopo(p: Partita, c: Dictionary, fattore: float) -> String:
	if p.albero.livello("venti") == 0:
		return "Con Venti stellari ×%s di metallicità al minuto." % _cifra(fattore)
	return "La metallicità al minuto di Venti stellari passa da %s a %s." % [c["prima"], c["dopo"]]


## Una copia dell'albero con il nodo dell'elemento chiuso o aperto, per i conti del prima e del dopo. Gli effetti restano
## accesi: la scheda dice che cosa farebbe l'elemento. La copia passa dal dizionario, cosi l'albero della partita non cambia.
static func _albero_con(a: Albero, elemento: String, aperto_: bool) -> Albero:
	var copia := Albero.da_dizionario(a.a_dizionario())
	copia.effetti_accesi = true
	copia.livelli[AlberoDegliElementi.nodo_dell_elemento(elemento)] = 1 if aperto_ else 0
	return copia


## L'attesa media di un evento, in secondi, con i nodi dell'albero dato: il mezzo dell'intervallo per la frequenza dei suoi
## nodi e per il sodio, il berillio o l'argon (come Eventi._attesa, senza il caso).
static func _attesa_media(a: Albero, evento: String) -> float:
	var intervallo: Array = Eventi.DATI[evento]["intervallo"]
	return (float(intervallo[0]) + float(intervallo[1])) / 2.0 * a.fattore_frequenza(evento) * fattore_dell_attesa(a, evento)


## Il numero di prima e quello di dopo di un elemento della stella dopo (R-COS-1850), in una frase intera con la
## sua condizione: "prima" e la grandezza con il nodo chiuso, "dopo" con il nodo aperto, calcolate dalle stesse
## funzioni che usa la partita (come i numeri dei nodi, R-COS-1667), sull'albero e sui totali della partita "p". Dove il
## numero dipende dalla partita (i venti, il seme) e il numero di questa partita, e il giocatore lo vede cambiare. Vuota per
## un elemento il cui effetto non sposta una grandezza che si legge a schermo (il potassio) e per un elemento senza effetto
## in numeri. I nomi sono umani: li cambia Nomi.nel_testo.
static func prima_e_dopo(p: Partita, elemento: String) -> String:
	var senza := _albero_con(p.albero, elemento, false)
	var con := _albero_con(p.albero, elemento, true)
	var c := coppia(p, elemento)
	match elemento:
		"fosforo":
			return _venti_prima_e_dopo(p, c, fattore_dei_venti(con) / fattore_dei_venti(senza))
		"ferro":
			# Il ferro ha due numeri: i venti e la quota della polvere (R-COS-1846), in una frase sola.
			var venti := _venti_prima_e_dopo(p, c, fattore_dei_venti(con) / fattore_dei_venti(senza)).trim_suffix(".")
			return "%s; la metallicità della stella di massa intermedia passa da ×%s a ×%s." % [
				venti, _cifra(quota_della_polvere(senza)), _cifra(quota_della_polvere(con))]
		"cloro":
			if c.is_empty():
				return "Con Venti stellari: contano già da %s dell'innesco." % _parte(inizio_dei_venti(con))
			# "dall'80", "dall'8,5": l'articolo dipende dal numero, che si sa solo giocando.
			return "Con Venti stellari: contano dal secondo %s invece che %s%s." % [
				c["dopo"], Nomi.davanti_al_numero("dal", c["prima"]), c["prima"]]
		"zolfo":
			return "L'idrogeno dell'innesco passa da %s a %s." % [c["prima"], c["dopo"]]
		"sodio", "berillio", "argon":
			# Il nome a schermo dell'evento e quello della sua voce (R-COS-854).
			return "%s più spesso: attesa da %s a %s secondi." % [Nomi.voce(ATTESE[elemento][0]), c["prima"], c["dopo"]]
		"fluoro":
			return "Con Pioggia di gas al livello %d, un tocco passa da %s a %s secondi di gas." % [
				maxi(p.albero.livello("tocco_gas"), 1), c["prima"], c["dopo"]]
		"nichel":
			return "Con Compressione del nucleo: i blocchi di giallo passano da %s a %s." % [c["prima"], c["dopo"]]
		"boro":
			return "Con Compressione del nucleo: un blocco si perde ogni %s secondi invece che ogni %s." % [c["dopo"], c["prima"]]
	if PESI_DELLA_POLVERE.has(elemento):
		return "La metallicità della stella di massa intermedia passa da %s a %s." % [c["prima"], c["dopo"]]
	if ha_un_seme(elemento):
		var prodotto: NumeroGrande = p.elementi_totali.get(elemento, NumeroGrande.zero())
		var parte := float(peso(con, elemento)) * PARTE_DEL_SEME
		return _frase_del_seme(elemento, int(round(parte * 100.0)), prodotto.per(parte).testo())
	return ""


## I due numeri di un elemento, senza e con il suo nodo, scritti come li legge il giocatore: {"prima", "dopo"}. Li usano la
## frase di prima_e_dopo e il foglio del nodo, che li scrive in grande. Vuoto se l'elemento non sposta una grandezza, o se
## la grandezza non si sa ancora (i venti senza il loro nodo, il cloro prima di un'accensione). Il ferro ne ha due: qui sono
## quelli dei venti, o quelli della polvere se il nodo dei venti non c'e.
static func coppia(p: Partita, elemento: String) -> Dictionary:
	var senza := _albero_con(p.albero, elemento, false)
	var con := _albero_con(p.albero, elemento, true)
	match elemento:
		"fosforo", "ferro":
			if p.albero.livello("venti") > 0:
				var totale := p.metallicita_totale.a_float()
				return _due(NumeroGrande.da(senza.venti(1.0, totale, INF)).testo(),
					NumeroGrande.da(con.venti(1.0, totale, INF)).testo())
			if elemento == "fosforo":
				return {}
		"cloro":
			# I venti contano da un tempo prima dell'accensione: i secondi dell'accensione di questa run, o di quella
			# prima, per il fattore. Fuori da una run con l'accensione fatta si dice solo quale parte dell'innesco.
			var secondi := p.secondi_all_accensione
			if secondi <= 0.0:
				return {}
			return _due(_cifra(snappedf(secondi, 0.1)), _cifra(snappedf(secondi * inizio_dei_venti(con), 0.1)))
		"zolfo":
			return _due(_cifra(RegoleCapitolo1.SOGLIA_DI_INNESCO * fattore_dell_innesco(senza)),
				_cifra(RegoleCapitolo1.SOGLIA_DI_INNESCO * fattore_dell_innesco(con)))
		"sodio", "berillio", "argon":
			var evento: String = ATTESE[elemento][0]
			return _due(_cifra(snappedf(_attesa_media(senza, evento), 0.1)), _cifra(snappedf(_attesa_media(con, evento), 0.1)))
		"fluoro":
			# Il gas di un tocco dipende dal livello della Pioggia di gas: senza il nodo si dice quello del livello 1.
			var gas: float = Tocco.SECONDI_DI_GAS[maxi(p.albero.livello("tocco_gas"), 1) - 1]
			return _due(_cifra(gas * fattore_del_gas(senza)), _cifra(gas * fattore_del_gas(con)))
		"nichel":
			return _due(_cifra(Tocco.barra(senza)["giallo"]), _cifra(Tocco.barra(con)["giallo"]))
		"boro":
			return _due(_cifra(Tocco.barra(senza)["secondi_per_blocco"]), _cifra(Tocco.barra(con)["secondi_per_blocco"]))
	if elemento == "ferro" or PESI_DELLA_POLVERE.has(elemento):
		return _due("×" + _cifra(quota_della_polvere(senza)), "×" + _cifra(quota_della_polvere(con)))
	return {}


static func _due(prima: String, dopo: String) -> Dictionary:
	return {"prima": prima, "dopo": dopo}


## Le copie in piu di Nana bruna che dara il potassio aperto: doppie con il suo processo completo (R-COS-1887).
static func copie_del_potassio(a: Albero) -> int:
	return copie_di_nana_bruna_in_piu(_albero_con(a, "potassio", true))


## Una frazione in percentuale intera, per le righe della Run: 2/3 e "67".
static func _per_cento(frazione: float) -> String:
	return str(roundi(frazione * 100.0))


## Un numero con la virgola e senza zeri in coda: 1,25, 0,8.
static func _cifra(x: float) -> String:
	var t := ("%.3f" % x).rstrip("0").rstrip(".")
	return t.replace(".", ",")
