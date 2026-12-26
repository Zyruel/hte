class_name RunDelSole
extends RefCounted
## La run del Sole del capitolo 6 (R-COS-291, R-COS-292): una run speciale e guidata, che si gioca una volta sola. Il Sole
## si accende come una stella di massa intermedia, poi non fonde piu niente: conta il disco (R-COS-607). Il disco e
## quello del capitolo 5, senza compagno, con la polvere per il fattore della run del Sole (R-COS-608): la polvere va
## tutta alla zona fredda finche i quattro giganti non sono costruiti, poi tutta alla zona calda; la zona fredda
## continua a crescere con i livelli che ha. Ogni zona costruisce i suoi corpi in fila: un corpo e fatto quando il
## nucleo della zona arriva alla sua massa, e il nucleo riparte da zero (R-COS-609); dopo Eris la fila fredda continua
## con le lune e gli anelli (R-COS-669, R-COS-670, R-COS-671). Il gas dura finche resta un gigante da costruire
## (R-COS-610). La run e completata con il Sole, gli otto pianeti, Theia, le due fasce, Cerere e Plutone (R-COS-612).
##
## E logica, senza schermo: la partita la prepara all'accensione e la fa avanzare con la run; la vista legge lo stato.
## I numeri e i conti sono quelli del simulatore (tools/cosmo/simulatore/modello_dei_capitoli.py, run_del_sole e
## corpi_della_zona; parametri_dei_capitoli.py, PARAMETRI_DEL_CAPITOLO_6; il fattore della polvere della ritaratura,
## letti il 2026-11-28), e le prove li confrontano con i casi che il simulatore scrive (prove/prove_del_capitolo_6.gd).
## Tra un acquisto e l'altro la massa di un nucleo cresce in linea retta: il secondo di ogni corpo si calcola, esatto.
##
## La polvere di ogni zona e sua (R-COS-608, come nel simulatore): quella arrivata prima dei giganti e della zona
## fredda, quella dopo della calda. Cosi la polvere che la zona fredda non ha speso resta a lei, e la zona calda parte
## da zero quando i giganti sono fatti, come nel simulatore (proposta di Claude).

const FREDDA := Disco.FREDDA
const CALDA := Disco.CALDA
const ZONE := [FREDDA, CALDA]

## La polvere della run del Sole e quella del disco del capitolo 5 per questo fattore (R-COS-608, ritarato con
## R-COS-1015): parametro 'fattore_polvere_del_sole' della ritaratura.
const FATTORE_DELLA_POLVERE := 0.0089
## Quanti corpi della zona fredda sono i giganti: finche non ci sono, la polvere va tutta alla zona fredda.
const GIGANTI := 4
## I corpi di ogni zona, in fila: nome, massa in masse terrestri, se e una voce comune (serve al completamento e alla
## Vita). Le masse sono quelle della tabella di R-COS-609 e di R-COS-669; gli anelli hanno la massa di gioco di Ganimede
## (R-COS-671). Theia sta subito prima della Terra (R-COS-293).
const FILA := {
	FREDDA: [["Giove", 317.8, true], ["Saturno", 95.2, true], ["Urano", 14.5, true], ["Nettuno", 17.1, true],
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
## La massa cresciuta in tutto da ogni zona dall'accensione: il corpo k e fatto quando arriva alla somma delle masse
## fino a k, perche il nucleo riparte da zero a ogni corpo (R-COS-609).
var massa := {FREDDA: 0.0, CALDA: 0.0}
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
	massa = {FREDDA: 0.0, CALDA: 0.0}
	fatti = {}
	completata_al = -1.0
	_nuove = []
	# Il Sole e i solidi piu antichi arrivano all'accensione (R-COS-076, R-COS-089).
	_fatto(SOLE, 0.0)
	_fatto(SOLIDI_PIU_ANTICHI, 0.0)


func spegni() -> void:
	attiva = false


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


## La massa al secondo del nucleo di una zona (R-COS-593, R-COS-602): come il disco del capitolo 5, con la riga
## dell'elio sulla fredda finche c'e il gas.
func massa_al_secondo(zona: String) -> float:
	var l: int = livelli[zona]
	var base := Disco.MASSA_PER_LIVELLO * float(massa_in_piu[zona]) * l * pow(Disco.RADDOPPIO, l / Disco.LIVELLI_PER_IL_RADDOPPIO)
	if zona == CALDA:
		return base * crescita_calda
	return base * crescita_col_gas if not giganti_fatti() else base


## La massa che il nucleo di una zona deve raggiungere per il corpo k (la somma delle masse fino a k).
static func soglia_del_corpo(zona: String, k: int) -> float:
	var s := 0.0
	for i in k + 1:
		s += float(FILA[zona][i][1])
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


## Il corpo che il nucleo di una zona sta facendo adesso, con la massa del nucleo e quella del corpo; {} a fila finita.
func corpo_di_adesso(zona: String) -> Dictionary:
	var k := corpi_fatti(zona)
	if k >= FILA[zona].size():
		return {}
	var prima := soglia_del_corpo(zona, k - 1) if k > 0 else 0.0
	return {"nome": FILA[zona][k][0], "massa_del_corpo": float(FILA[zona][k][1]),
		"massa_del_nucleo": maxf(0.0, float(massa[zona]) - prima), "indice": k}


func completata() -> bool:
	return completata_al >= 0.0


## Fa passare "dt" secondi di run. Se l'ultimo gigante arriva dentro il passo, il passo si divide li: dopo, la polvere
## va alla zona calda e la fredda cresce senza la riga dell'elio.
func avanza(dt: float) -> void:
	if not attiva or dt <= 0.0:
		return
	if not giganti_fatti():
		var pendenza := massa_al_secondo(FREDDA)
		var manca := somma_dei_giganti() - float(massa[FREDDA])
		if pendenza > 0.0 and manca / pendenza < dt:
			var prima := maxf(manca / pendenza, 0.0)
			_avanza_dritto(prima)
			massa[FREDDA] = maxf(float(massa[FREDDA]), somma_dei_giganti())
			fine_dei_giganti = secondi
			_avanza_dritto(dt - prima)
			return
	_avanza_dritto(dt)


## Fra quanti secondi arriva il prossimo corpo, o l'ultimo gigante, con i livelli di adesso; INF se mai. Serve
## all'offline, che avanza di corpo in corpo per chiudere la run al completamento (R-COS-612).
func secondi_al_prossimo_corpo() -> float:
	var attesa := INF
	for zona in ZONE:
		var c := corpo_di_adesso(zona)
		var p := massa_al_secondo(zona)
		if c.is_empty() or p <= 0.0:
			continue
		attesa = minf(attesa, maxf(0.0, soglia_del_corpo(zona, c["indice"]) - float(massa[zona])) / p)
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


## Un passo in cui niente cambia: la polvere e le masse crescono in linea retta. Guarda i corpi passati, e in quale
## secondo.
func _avanza_dritto(dt: float) -> void:
	if dt <= 0.0:
		return
	var inizio := secondi
	for zona in ZONE:
		var pendenza := massa_al_secondo(zona)
		var m0: float = massa[zona]
		var m1 := m0 + pendenza * dt
		if pendenza > 0.0:
			var soglia := 0.0
			for c in FILA[zona]:
				soglia += float(c[1])
				if m0 < soglia * (1.0 - TOLLERANZA * 1e-3) and m1 >= soglia * (1.0 - TOLLERANZA * 1e-3):
					_fatto(c[0], inizio + maxf(0.0, soglia - m0) / pendenza)
		massa[zona] = m1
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
	return {"attiva": attiva, "polvere_al_secondo": polvere_al_secondo, "polvere_dopo_i_giganti": polvere_dopo_i_giganti,
		"polvere_fino_ai_giganti": polvere_fino_ai_giganti,
		"crescita_calda": crescita_calda, "crescita_col_gas": crescita_col_gas, "massa_in_piu": massa_in_piu.duplicate(),
		"secondi": secondi, "fine_dei_giganti": fine_dei_giganti, "polvere_prodotta": polvere_prodotta.duplicate(),
		"polvere_spesa": polvere_spesa.duplicate(), "livelli": livelli.duplicate(), "massa": massa.duplicate(),
		"fatti": fatti.duplicate(), "completata_al": completata_al}


static func da_dizionario(d: Dictionary) -> RunDelSole:
	var r := RunDelSole.new()
	if d.is_empty():
		return r
	r.attiva = bool(d.get("attiva", false))
	r.polvere_al_secondo = float(d.get("polvere_al_secondo", 0.0))
	r.polvere_dopo_i_giganti = float(d.get("polvere_dopo_i_giganti", 1.0))
	r.polvere_fino_ai_giganti = float(d.get("polvere_fino_ai_giganti", 1.0))
	r.crescita_calda = float(d.get("crescita_calda", 1.0))
	r.crescita_col_gas = float(d.get("crescita_col_gas", 1.0))
	r.secondi = float(d.get("secondi", 0.0))
	r.fine_dei_giganti = float(d.get("fine_dei_giganti", -1.0))
	for zona in ZONE:
		r.massa_in_piu[zona] = float(d.get("massa_in_piu", {}).get(zona, 1.0))
		r.polvere_prodotta[zona] = float(d.get("polvere_prodotta", {}).get(zona, 0.0))
		r.polvere_spesa[zona] = float(d.get("polvere_spesa", {}).get(zona, 0.0))
		r.livelli[zona] = int(d.get("livelli", {}).get(zona, 0))
		r.massa[zona] = float(d.get("massa", {}).get(zona, 0.0))
	for v in d.get("fatti", {}):
		r.fatti[String(v)] = float(d["fatti"][v])
	r.completata_al = float(d.get("completata_al", -1.0))
	return r
