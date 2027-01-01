class_name RunDelSole
extends RefCounted
## La run del Sole del capitolo 6 (R-COS-291, R-COS-292): una run speciale e guidata, che si gioca una volta sola. Il Sole
## si accende come una stella di massa intermedia, poi non fonde piu niente: conta il disco (R-COS-607). Il disco e
## quello del capitolo 5, senza compagno, con la polvere per il fattore della run del Sole (R-COS-608): la polvere va
## tutta alla zona fredda finche i quattro giganti non sono costruiti, poi tutta alla zona calda; la zona fredda
## continua a crescere con i livelli che ha. Ogni zona costruisce i suoi corpi in fila, e il nucleo riparte da zero a
## ogni corpo (R-COS-609). Un corpo chiede un lavoro che e la sua massa alla potenza ESPONENTE_DEL_LAVORO: i piccoli
## chiedono piu di quanto pesano, i giganti meno, e i corpi arrivano uno alla volta (R-COS-2447); la massa che si legge a schermo e
## quella vera. Dopo Eris la fila fredda continua
## con le lune e gli anelli (R-COS-669, R-COS-670, R-COS-671). Il gas dura finche resta un gigante da costruire
## (R-COS-610). La run e completata con il Sole, gli otto pianeti, Theia, le due fasce, Cerere e Plutone (R-COS-612).
##
## E logica, senza schermo: la partita la prepara all'accensione e la fa avanzare con la run; la vista legge lo stato.
## I numeri e i conti sono quelli del simulatore (tools/cosmo/simulatore/modello_dei_capitoli.py, run_del_sole e
## corpi_della_zona; parametri_dei_capitoli.py, PARAMETRI_DEL_CAPITOLO_6; il fattore della polvere della
## ritaratura), e le prove li confrontano con i casi che il simulatore scrive (prove/prove_del_capitolo_6.gd).
## Tra un acquisto e l'altro il lavoro di una zona cresce in linea retta: il secondo di ogni corpo si calcola, esatto.
##
## La polvere di ogni zona e sua (R-COS-608, come nel simulatore): quella arrivata prima dei giganti e della zona
## fredda, quella dopo della calda. Cosi la polvere che la zona fredda non ha speso resta a lei, e la zona calda parte
## da zero quando i giganti sono fatti, come nel simulatore (proposta di Claude).

const FREDDA := Disco.FREDDA
const CALDA := Disco.CALDA
const ZONE := [FREDDA, CALDA]

## La polvere della run del Sole e quella del disco del capitolo 5 per questo fattore (R-COS-608): parametro
## 'fattore_polvere_del_sole' della ritaratura, una scelta di design. Va guardato insieme a Disco.POLVERE_BASE: il loro
## prodotto e la polvere del Sole. Lo stesso fattore porta la polvere delle run dopo alla scala della run del Sole, per
## lo strato 2 dell'album Sistema Solare (Capitolo6.strato_2_dalla_polvere, R-COS-991).
const FATTORE_DELLA_POLVERE := 0.06
## Il lavoro di un corpo e la sua massa, in masse terrestri, alla potenza di questo esponente.
const ESPONENTE_DEL_LAVORO := 0.2
## Il lavoro al secondo di un livello di ogni zona, prima dei nodi e delle righe.
const LAVORO_PER_LIVELLO := {FREDDA: 0.00001, CALDA: 0.000005}
## La scala della polvere del Sole: quanta ne nasce al secondo a un milione di metallicita totale, senza righe e senza
## nodi. Mette insieme i tre numeri da cui dipende, cosi il salvataggio ne scrive uno solo e un cambio di uno dei tre non
## mescola polvere di scale diverse.
const SCALA_DELLA_POLVERE := 1e6 * Disco.POLVERE_BASE * FATTORE_DELLA_POLVERE / Capitolo4.SOGLIA_POLVERE
## La scala dei salvataggi che non la dicono, quelli della 1.0.0-alpha.4: numero base 0,041, fattore 0,0089 e soglia
## Polvere 1.960.
const SCALA_SE_NON_E_SCRITTA := 1e6 * 0.041 * 0.0089 / 1960.0
## Quanti corpi della zona fredda sono i giganti: finche non ci sono, la polvere va tutta alla zona fredda.
const GIGANTI := 4
## La massa di Giove, in masse terrestri (R-COS-609).
const MASSA_DI_GIOVE := 317.8
## I corpi di ogni zona, in fila: nome, massa in masse terrestri, se e una voce comune (serve al completamento e alla
## Vita). Le masse sono quelle della tabella di R-COS-609 e di R-COS-669; gli anelli hanno la massa di gioco di Ganimede
## (R-COS-671). Theia sta subito prima della Terra (R-COS-293).
const FILA := {
	FREDDA: [["Giove", MASSA_DI_GIOVE, true], ["Saturno", 95.2, true], ["Urano", 14.5, true], ["Nettuno", 17.1, true],
		["Plutone", 0.00218, true], ["Fascia di Kuiper", 0.0136, true], ["Makemake", 0.000450, false],
		["Haumea", 0.000671, false], ["Eris", 0.00276, false], ["Encelado", 0.0000181, false],
		["Tritone", 0.00358, false], ["Europa", 0.00804, false], ["Titano", 0.0225, false],
		["Ganimede", 0.0248, false], ["Anelli di Giove", 0.0248, false], ["Anelli di Saturno", 0.0248, false],
		["Anelli di Urano", 0.0248, false], ["Anelli di Nettuno", 0.0248, false]],
	CALDA: [["Marte", 0.107, true], ["Mercurio", 0.0553, true], ["Venere", 0.815, true], ["Theia", 0.107, true],
		["Terra", 1.0, true], ["Cerere", 0.000157, true], ["Fascia degli asteroidi", 0.000244, true]],
}
const SOLE := "Sole"
## I primi solidi del Sistema Solare arrivano con la prima polvere del disco, all'accensione (R-COS-089).
const SOLIDI_PIU_ANTICHI := "Solidi più antichi"
## Io arriva quando Europa e Ganimede sono nell'album (R-COS-091): nella fila, con l'ultima delle due.
const IO := "Io"
const IO_CON := ["Europa", "Ganimede"]
const THEIA := "Theia"
const TERRA := "Terra"
const LUNA := "Luna"
## L'eliosfera arriva quando la run del Sole e completata (R-COS-088, R-COS-612).
const ELIOSFERA := "Eliosfera"
## Un soffio di tolleranza, come nel simulatore: quella di tutta la logica.
const TOLLERANZA := RegoleCapitolo1.TOLLERANZA

var attiva := false
## La polvere al secondo del disco del Sole, prima della riga di Giove che migra (R-COS-983).
var polvere_al_secondo := 0.0
## Giove che migra: dopo i quattro giganti la polvere della zona calda per questo (R-COS-983). 1 senza il nodo.
var polvere_dopo_i_giganti := 1.0
## Polvere della zona fredda (R-COS-1865): il fattore della polvere fino all'ultimo gigante.
var polvere_fino_ai_giganti := 1.0
## Le righe del disco (R-COS-178, R-COS-179, R-COS-191, scelta di design del 2026-11-21: valgono anche qui): magnesio e
## silicio sulla zona calda, l'elio sulla fredda finche c'e il gas, cioe fino all'ultimo gigante.
var crescita_calda := 1.0
var crescita_col_gas := 1.0
## I nodi Linea della neve e Accrescimento di ciottoli, che valgono anche qui (R-COS-1003).
var massa_in_piu := {FREDDA: 1.0, CALDA: 1.0}
## I secondi dall'accensione.
var secondi := 0.0
## Il secondo, dall'accensione, in cui l'ultimo gigante e fatto; -1 finche non c'e.
var fine_dei_giganti := -1.0
var polvere_prodotta := {FREDDA: 0.0, CALDA: 0.0}
var polvere_spesa := {FREDDA: 0.0, CALDA: 0.0}
var livelli := {FREDDA: 0, CALDA: 0}
## Il lavoro fatto in tutto da ogni zona dall'accensione: il corpo k e fatto quando arriva alla somma dei lavori dei
## corpi fino a k, perche il nucleo riparte da zero a ogni corpo (R-COS-609).
var lavoro := {FREDDA: 0.0, CALDA: 0.0}
## Le voci fatte, con il secondo in cui sono arrivate: i corpi delle zone, il Sole e i solidi piu antichi, Io, la Luna,
## l'eliosfera.
var fatti := {}
## Il secondo del completamento, -1 finche non c'e.
var completata_al := -1.0
## Le voci arrivate dall'ultima volta che la partita le ha prese (prendi_le_voci_nuove), nell'ordine dei secondi.
var _nuove: Array = []


## Prepara la run del Sole all'accensione (R-COS-608): la polvere al secondo e quella del disco del capitolo 5 senza
## compagno, per il fattore, per la riga dell'alluminio e per il nodo Nebulosa massiccia (R-COS-982). "righe" e cio che
## RigheDellaTavola.effetti da in "disco"; "effetti" sono i nodi, come Albero.effetti_del_disco: "fredda" e "calda"
## sulla massa al secondo dei nuclei, "sole" sulla polvere, "giove" sulla polvere della zona calda dopo i giganti.
func prepara(totale: float, righe: Dictionary, effetti: Dictionary = {}) -> void:
	attiva = true
	# Disco massiccio (R-COS-1864) alza il numero base anche qui.
	polvere_al_secondo = Disco.POLVERE_BASE * float(effetti.get("disco", 1.0)) * totale / Capitolo4.SOGLIA_POLVERE * FATTORE_DELLA_POLVERE
	polvere_al_secondo *= float(righe.get("polvere", 1.0))
	polvere_al_secondo *= float(effetti.get("sole", 1.0))
	polvere_dopo_i_giganti = float(effetti.get("giove", 1.0))
	# Polvere della zona fredda (R-COS-1865): la polvere fino all'ultimo gigante, per 1,25 alla L; poi non conta.
	polvere_fino_ai_giganti = float(effetti.get("zona_fredda", 1.0))
	crescita_calda = float(righe.get("zona_calda", 1.0))
	crescita_col_gas = float(righe.get("col_gas", 1.0))
	massa_in_piu = {FREDDA: float(effetti.get("fredda", 1.0)), CALDA: float(effetti.get("calda", 1.0))}
	secondi = 0.0
	fine_dei_giganti = -1.0
	polvere_prodotta = {FREDDA: 0.0, CALDA: 0.0}
	polvere_spesa = {FREDDA: 0.0, CALDA: 0.0}
	livelli = {FREDDA: 0, CALDA: 0}
	lavoro = {FREDDA: 0.0, CALDA: 0.0}
	fatti = {}
	completata_al = -1.0
	_nuove = []
	# Il Sole e i solidi piu antichi arrivano all'accensione (R-COS-076, R-COS-089).
	_fatto(SOLE, 0.0)
	_fatto(SOLIDI_PIU_ANTICHI, 0.0)


func spegni() -> void:
	attiva = false


## Una quantita di polvere nata con un'altra scala, alla scala di oggi: senza, la polvere di un salvataggio di prima e
## quella delle run nuove non si potrebbero sommare ne confrontare.
static func alla_scala_di_oggi(polvere: float, scala: float) -> float:
	return polvere * SCALA_DELLA_POLVERE / scala if scala > 0.0 else polvere


## La zona che riceve la polvere e che si puo comprare: la fredda finche i giganti non ci sono, poi la calda.
func zona_attiva() -> String:
	return FREDDA if fine_dei_giganti < 0.0 else CALDA


func giganti_fatti() -> bool:
	return fine_dei_giganti >= 0.0


## Il gas c'e finche resta un gigante da costruire (R-COS-610).
func gas_finito() -> bool:
	return giganti_fatti()


## La polvere al secondo che arriva adesso, alla zona attiva.
func polvere_al_secondo_adesso() -> float:
	return polvere_al_secondo * (polvere_dopo_i_giganti if giganti_fatti() else polvere_fino_ai_giganti)


## La polvere arrivata dall'accensione, spesa o no, nelle due zone insieme.
func polvere_in_tutto() -> float:
	return polvere_prodotta[FREDDA] + polvere_prodotta[CALDA]


func polvere_disponibile(zona: String = "") -> float:
	var z := zona if zona != "" else zona_attiva()
	return maxf(0.0, polvere_prodotta[z] - polvere_spesa[z])


func costo(zona: String, quanti: int = 1) -> float:
	return Disco.costo_dal_livello(livelli[zona], quanti)


## Si compra solo la zona attiva (R-COS-608): la run e guidata.
func puo_comprare(zona: String, quanti: int = 1) -> bool:
	return attiva and zona == zona_attiva() and Disco.polvere_basta(polvere_disponibile(zona), costo(zona, quanti))


func quanti_al_massimo(zona: String) -> int:
	return Disco.al_massimo(func(quanti): return puo_comprare(zona, quanti))


func secondi_per_pagare(zona: String, quanti: int = 1) -> float:
	if zona != zona_attiva():
		return INF
	var manca := costo(zona, quanti) - polvere_disponibile(zona)
	if manca <= 0.0:
		return 0.0
	var al_secondo := polvere_al_secondo_adesso()
	return manca / al_secondo if al_secondo > 0.0 else INF


func compra(zona: String, quanti: int = 1) -> bool:
	if not puo_comprare(zona, quanti):
		return false
	polvere_spesa[zona] += costo(zona, quanti)
	livelli[zona] += quanti
	return true


## L'acquisto automatico, come il giocatore simulato (R-COS-617): la zona attiva compra appena la sua polvere paga.
func compra_da_solo() -> int:
	if not attiva:
		return 0
	var comprati := 0
	var z := zona_attiva()
	while compra(z):
		comprati += 1
	return comprati


## Fra quanti secondi la zona attiva puo comprare il prossimo livello; INF se mai.
func secondi_al_prossimo_acquisto() -> float:
	if not attiva:
		return INF
	return secondi_per_pagare(zona_attiva())


## Il lavoro al secondo di una zona: la forma del disco del capitolo 5 (R-COS-593), con la riga dell'elio sulla fredda
## finche c'e il gas.
func lavoro_al_secondo(zona: String) -> float:
	var l: int = livelli[zona]
	var base := float(LAVORO_PER_LIVELLO[zona]) * float(massa_in_piu[zona]) * l * pow(Disco.RADDOPPIO, l / Disco.LIVELLI_PER_IL_RADDOPPIO)
	if zona == CALDA:
		return base * crescita_calda
	return base * crescita_col_gas if not giganti_fatti() else base


## Il lavoro che chiede un corpo di questa massa, in masse terrestri.
static func lavoro_del_corpo(massa: float) -> float:
	return pow(massa, ESPONENTE_DEL_LAVORO)


## Il lavoro che una zona deve raggiungere per il corpo k (la somma dei lavori fino a k).
static func soglia_del_corpo(zona: String, k: int) -> float:
	var s := 0.0
	for i in k + 1:
		s += lavoro_del_corpo(float(FILA[zona][i][1]))
	return s


static func somma_dei_giganti() -> float:
	return soglia_del_corpo(FREDDA, GIGANTI - 1)


## Quanti corpi della fila ha fatto una zona.
func corpi_fatti(zona: String) -> int:
	var n := 0
	for c in FILA[zona]:
		if fatti.has(c[0]):
			n += 1
	return n


## Il corpo che il nucleo di una zona sta facendo adesso: la massa vera del corpo, e quella del nucleo, che ne e la stessa
## parte del lavoro fatto; {} a fila finita.
func corpo_di_adesso(zona: String) -> Dictionary:
	var k := corpi_fatti(zona)
	if k >= FILA[zona].size():
		return {}
	var prima := soglia_del_corpo(zona, k - 1) if k > 0 else 0.0
	var massa := float(FILA[zona][k][1])
	var parte := clampf((float(lavoro[zona]) - prima) / lavoro_del_corpo(massa), 0.0, 1.0)
	return {"nome": FILA[zona][k][0], "massa_del_corpo": massa, "massa_del_nucleo": massa * parte, "indice": k}


func completata() -> bool:
	return completata_al >= 0.0


## Le due file sono finite, anche con i pianeti nani, le lune e gli anelli che il completamento non aspetta.
func tutti_i_corpi_fatti() -> bool:
	return ZONE.all(func(zona): return corpi_fatti(zona) >= FILA[zona].size())


## La run si chiude, a mano o da sola, solo quando ci sono tutti i corpi: si gioca una volta sola, e chi manca non
## arriverebbe piu (R-COS-612).
func si_puo_chiudere() -> bool:
	return completata() and tutti_i_corpi_fatti()


## A run completata, quanti corpi mancano ancora: sono tutti della zona fredda, che va avanti con i livelli che ha.
func corpi_che_mancano() -> int:
	return FILA[FREDDA].size() - corpi_fatti(FREDDA)


## Fa passare "dt" secondi di run. Se l'ultimo gigante arriva dentro il passo, il passo si divide li: dopo, la polvere
## va alla zona calda e la fredda cresce senza la riga dell'elio.
func avanza(dt: float) -> void:
	if not attiva or dt <= 0.0:
		return
	if not giganti_fatti():
		var pendenza := lavoro_al_secondo(FREDDA)
		var manca := somma_dei_giganti() - float(lavoro[FREDDA])
		if pendenza > 0.0 and manca / pendenza < dt:
			var prima := maxf(manca / pendenza, 0.0)
			_avanza_dritto(prima)
			lavoro[FREDDA] = maxf(float(lavoro[FREDDA]), somma_dei_giganti())
			fine_dei_giganti = secondi
			_avanza_dritto(dt - prima)
			return
	_avanza_dritto(dt)


## Fra quanti secondi arriva il prossimo corpo, o l'ultimo gigante, con i livelli di adesso; INF se mai. Serve
## all'offline, che avanza di corpo in corpo per chiudere la run all'ultimo (R-COS-612).
func secondi_al_prossimo_corpo() -> float:
	var attesa := INF
	for zona in ZONE:
		var c := corpo_di_adesso(zona)
		var p := lavoro_al_secondo(zona)
		if c.is_empty() or p <= 0.0:
			continue
		attesa = minf(attesa, maxf(0.0, soglia_del_corpo(zona, c["indice"]) - float(lavoro[zona])) / p)
	return attesa


## Le voci arrivate dall'ultima chiamata, nell'ordine in cui sono arrivate: la partita da le loro copie.
func prendi_le_voci_nuove() -> Array:
	var v := _nuove
	_nuove = []
	return v


func _fatto(nome: String, secondo: float) -> void:
	if fatti.has(nome):
		return
	fatti[nome] = secondo
	_nuove.append(nome)


## Un passo in cui niente cambia: la polvere e il lavoro crescono in linea retta. Guarda i corpi passati, e in quale
## secondo.
func _avanza_dritto(dt: float) -> void:
	if dt <= 0.0:
		return
	var inizio := secondi
	for zona in ZONE:
		var pendenza := lavoro_al_secondo(zona)
		var m0: float = lavoro[zona]
		var m1 := m0 + pendenza * dt
		if pendenza > 0.0:
			var soglia := 0.0
			for c in FILA[zona]:
				soglia += lavoro_del_corpo(float(c[1]))
				if m0 < soglia * (1.0 - TOLLERANZA * 1e-3) and m1 >= soglia * (1.0 - TOLLERANZA * 1e-3):
					_fatto(c[0], inizio + maxf(0.0, soglia - m0) / pendenza)
		lavoro[zona] = m1
	polvere_prodotta[zona_attiva()] += polvere_al_secondo_adesso() * dt
	secondi = inizio + dt
	_dopo_i_corpi()


## Io con l'ultima tra Europa e Ganimede (R-COS-091); la Luna appena c'e la Terra (R-COS-613); l'eliosfera al
## completamento (R-COS-612).
func _dopo_i_corpi() -> void:
	if not fatti.has(IO) and IO_CON.all(func(v): return fatti.has(v)):
		_fatto(IO, maxf(float(fatti[IO_CON[0]]), float(fatti[IO_CON[1]])))
	if not fatti.has(LUNA) and fatti.has(TERRA) and fatti.has(THEIA):
		_fatto(LUNA, float(fatti[TERRA]))
	if completata_al < 0.0:
		var ultimo := 0.0
		for zona in ZONE:
			for c in FILA[zona]:
				if c[2]:
					if not fatti.has(c[0]):
						return
					ultimo = maxf(ultimo, float(fatti[c[0]]))
		completata_al = ultimo
		_fatto(ELIOSFERA, ultimo)


func a_dizionario() -> Dictionary:
	return {"attiva": attiva, "polvere_al_secondo": polvere_al_secondo, "scala_della_polvere": SCALA_DELLA_POLVERE,
		"polvere_dopo_i_giganti": polvere_dopo_i_giganti,
		"polvere_fino_ai_giganti": polvere_fino_ai_giganti,
		"crescita_calda": crescita_calda, "crescita_col_gas": crescita_col_gas, "massa_in_piu": massa_in_piu.duplicate(),
		"secondi": secondi, "fine_dei_giganti": fine_dei_giganti, "polvere_prodotta": polvere_prodotta.duplicate(),
		"polvere_spesa": polvere_spesa.duplicate(), "livelli": livelli.duplicate(), "lavoro": lavoro.duplicate(),
		"fatti": fatti.duplicate(), "completata_al": completata_al}


## Una run accesa con altri numeri va avanti con quelli di oggi: la polvere passa alla scala di oggi, e una run che ha
## la massa dei nuclei al posto del lavoro tiene i corpi fatti e la parte fatta di quello in corso.
static func da_dizionario(d: Dictionary) -> RunDelSole:
	var r := RunDelSole.new()
	if d.is_empty():
		return r
	r.attiva = bool(d.get("attiva", false))
	var scala := float(d.get("scala_della_polvere", SCALA_SE_NON_E_SCRITTA))
	r.polvere_al_secondo = alla_scala_di_oggi(float(d.get("polvere_al_secondo", 0.0)), scala)
	r.polvere_dopo_i_giganti = float(d.get("polvere_dopo_i_giganti", 1.0))
	r.polvere_fino_ai_giganti = float(d.get("polvere_fino_ai_giganti", 1.0))
	r.crescita_calda = float(d.get("crescita_calda", 1.0))
	r.crescita_col_gas = float(d.get("crescita_col_gas", 1.0))
	r.secondi = float(d.get("secondi", 0.0))
	r.fine_dei_giganti = float(d.get("fine_dei_giganti", -1.0))
	for zona in ZONE:
		r.massa_in_piu[zona] = float(d.get("massa_in_piu", {}).get(zona, 1.0))
		r.polvere_prodotta[zona] = alla_scala_di_oggi(float(d.get("polvere_prodotta", {}).get(zona, 0.0)), scala)
		# La spesa non si riscala: i livelli comprati restano al prezzo di allora, e la differenza e un regalo, una volta sola.
		r.polvere_spesa[zona] = float(d.get("polvere_spesa", {}).get(zona, 0.0))
		r.livelli[zona] = int(d.get("livelli", {}).get(zona, 0))
	for v in d.get("fatti", {}):
		r.fatti[String(v)] = float(d["fatti"][v])
	for zona in ZONE:
		r.lavoro[zona] = float(d["lavoro"].get(zona, 0.0)) if d.has("lavoro") \
			else r._lavoro_dalla_massa(zona, float(d.get("massa", {}).get(zona, 0.0)))
	r.completata_al = float(d.get("completata_al", -1.0))
	return r


## Il lavoro di una zona dalla massa cresciuta in tutto, per un salvataggio che ha solo quella: i lavori dei corpi fatti,
## piu la parte di quello in corso che la massa dice.
func _lavoro_dalla_massa(zona: String, massa: float) -> float:
	var k := corpi_fatti(zona)
	var fatto := soglia_del_corpo(zona, k - 1)
	if k >= FILA[zona].size():
		return fatto
	var avanzo := massa
	for i in k:
		avanzo -= float(FILA[zona][i][1])
	var del_corpo := float(FILA[zona][k][1])
	return fatto + lavoro_del_corpo(del_corpo) * clampf(avanzo / del_corpo, 0.0, 1.0)
