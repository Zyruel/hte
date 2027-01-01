class_name Disco
extends RefCounted
## Il disco del capitolo 5, la seconda linea della run (R-COS-218, R-COS-280): quando la stella si accende resta un
## disco che produce polvere; due zone, calda e fredda, sono due generatori che si pagano con la polvere e fanno
## crescere il nucleo della loro zona (R-COS-593). Il nucleo arriva a gradini, in masse terrestri, presi dai pianeti
## veri (R-COS-594); nella zona fredda i gradini con il gas valgono solo finche il gas c'e (R-COS-282, R-COS-595), dopo
## il nucleo cresce solo verso il mondo oceanico (R-COS-288). Al reset ogni zona da il pianeta del gradino piu alto
## raggiunto (R-COS-596); il gigante arrivato con piu di meta del gas e il Giove caldo (R-COS-597).
##
## E logica, senza schermo: la partita lo prepara all'accensione e lo fa avanzare con la run; la vista legge lo stato.
## I numeri sono quelli del simulatore (tools/cosmo/simulatore/modello_dei_capitoli.py, disco_della_run, e
## parametri_dei_capitoli.py, PARAMETRI_DEL_CAPITOLO_5, letti il 2026-11-28), e le prove li confrontano con i casi
## che il simulatore scrive (prove/prove_del_capitolo_5.gd). I conti sono esatti: tra un acquisto e l'altro la massa
## di un nucleo cresce in linea retta, quindi il secondo in cui arriva a un gradino si calcola, non si cerca a passi.
##
## Il tempo del disco si conta dall'accensione, in secondi di run: offline il disco va con lo stesso fattore ridotto
## della stella, perche la run stessa va piu piano (R-COS-599).

const CALDA := "calda"
const FREDDA := "fredda"
const ZONE := [CALDA, FREDDA]

## Il numero base della polvere al secondo (R-COS-602, ritarato con R-COS-1015): all'apertura del capitolo 5, con la
## metallicita totale alla soglia Polvere, il disco fa questa polvere al secondo.
const POLVERE_BASE := 0.028
## Con un resto al posto "compagno" il disco fa questa parte della polvere (R-COS-598): una compagna vicina toglie
## pianeti.
const POLVERE_CON_COMPAGNO := 0.34
## Le due zone hanno la forma degli altri generatori (R-COS-593): costo 10 x 1,15^livello in polvere.
const COSTO_BASE := 10.0
const CRESCITA_DEL_COSTO := 1.15
## La massa del nucleo al secondo per livello, in masse terrestri (R-COS-602, segnaposto), raddoppiata ogni 25 livelli
## come la produzione degli altri generatori.
const MASSA_PER_LIVELLO := 0.1
const LIVELLI_PER_IL_RADDOPPIO := 25
const RADDOPPIO := 2.0
## I gradini salgono con la metallicita (A-COS-334): le masse dei gradini restano quelle dei pianeti veri, ma la massa al
## secondo dei nuclei si divide per (metallicita totale della run / soglia Polvere, mai meno di 1) alla potenza di questo
## esponente. Senza, con i bonus per sempre il nucleo salterebbe i gradini bassi e il capitolo 6 non si aprirebbe.
const ESPONENTE_DEI_GRADINI := 2.0
## I minuti di run, dall'accensione, in cui c'e il gas (R-COS-595): attorno alle stelle sopra 2 masse solari la meta.
const MINUTI_DI_GAS := {Classi.INTERMEDIA: 4.0, Classi.MASSICCIA: 2.0, Classi.MOLTO_MASSICCIA: 2.0}
## I gradini (R-COS-594): la massa in masse terrestri e la voce dell'album Pianeti.
const GRADINI := {
	CALDA: [[1.0, "Pianeta terrestre"], [2.0, "Super-Terra"]],
	FREDDA: [[2.0, "Mini-Nettuno"], [14.5, "Nettuniano"], [95.2, "Gigante gassoso"]],
}
## A gas finito il nucleo della zona fredda arriva solo al mondo oceanico, al gradino della super-Terra (R-COS-288).
const GRADINO_DEL_MONDO_OCEANICO := 2.0
const MONDO_OCEANICO := "Mondo oceanico"
const GIGANTE_GASSOSO := "Gigante gassoso"
const GIOVE_CALDO := "Giove caldo"
## Il Giove caldo e un gigante arrivato quando resta piu di questa parte del gas (R-COS-597).
const GIOVE_CALDO_QUOTA_DEL_GAS := 0.5
## Il giocatore simulato spende meta della polvere in ogni zona (R-COS-602): l'acquisto automatico fa lo stesso.
const QUOTA_DELLA_ZONA_CALDA := 0.5
## La Collisione nel disco di detriti porta la polvere che il disco fa in questi secondi (R-COS-896, R-COS-899;
## PARAMETRI['eventi']['collisione']['secondi_di_polvere'] del simulatore): scelta di design.
const SECONDI_DI_POLVERE_DELLA_COLLISIONE := 15.0

## Vero nelle run partite con il capitolo 5 aperto: solo allora il disco c'e (R-COS-593).
var attivo := false
var classe := Classi.MASSICCIA
var polvere_al_secondo := 0.0
## Il secondo, dall'accensione, in cui finisce il gas.
var fine_del_gas := 0.0
## Le righe del disco (R-COS-178, R-COS-179, R-COS-191): magnesio e silicio sulla crescita della zona calda, l'elio su
## quella della zona fredda finche c'e il gas. 1 senza righe.
var crescita_calda := 1.0
var crescita_col_gas := 1.0
## I nodi del capitolo 5 (R-COS-978, R-COS-979): per quanto si moltiplica la massa al secondo del nucleo di ogni zona,
## per sempre, anche dopo il gas. 1 senza nodi. Li da Albero.effetti_del_disco all'accensione.
var massa_in_piu := {CALDA: 1.0, FREDDA: 1.0}
## Per quanto si divide la massa al secondo dei nuclei in questa run: (metallicita totale / soglia Polvere, mai meno di 1)
## alla ESPONENTE_DEI_GRADINI, calcolata all'accensione. 1 in un salvataggio di prima.
var lentezza_dei_nuclei := 1.0
## La polvere arrivata con le Collisioni nel disco di detriti della run (R-COS-896): e anche nella polvere prodotta,
## perche si spende come quella, e l'acquisto automatico ne da meta a ogni zona come per la polvere prodotta.
var polvere_delle_collisioni := 0.0
## I secondi dall'accensione.
var secondi := 0.0
var polvere_prodotta := 0.0
var polvere_spesa := 0.0
## Quanta polvere ha speso ogni zona: serve all'acquisto automatico, che ne da meta a ciascuna.
var spesa_della_zona := {CALDA: 0.0, FREDDA: 0.0}
var livelli := {CALDA: 0, FREDDA: 0}
var massa := {CALDA: 0.0, FREDDA: 0.0}
## La voce del gradino piu alto raggiunto da ogni zona, e il secondo in cui ci e arrivata; "" e -1 se nessuno.
var voce := {CALDA: "", FREDDA: ""}
var secondo_della_voce := {CALDA: -1.0, FREDDA: -1.0}


## Prepara il disco all'accensione di una run partita a capitolo 5 aperto (R-COS-593, R-COS-602): la polvere al
## secondo e il numero base per la metallicita totale divisa per la soglia Polvere, per 0,34 con un resto al posto
## compagno, per la riga dell'alluminio. "righe" e cio che RigheDellaTavola.effetti da in "disco". "effetti" sono i
## nodi del capitolo 5, come li da Albero.effetti_del_disco e come il simulatore (effetti_del_disco): "calda" e
## "fredda" la massa al secondo dei nuclei, "gas" la durata del gas, "compagno" la parte della polvere con il compagno.
## Fissa anche la lentezza dei nuclei, dalla stessa metallicita totale.
func prepara(classe_della_run: String, totale: float, con_compagno: bool, righe: Dictionary,
		effetti: Dictionary = {}) -> void:
	attivo = true
	classe = classe_della_run
	# Con il nodo Disco massiccio il numero base sale (R-COS-1864).
	polvere_al_secondo = POLVERE_BASE * float(effetti.get("disco", 1.0)) * totale / Capitolo4.SOGLIA_POLVERE
	if con_compagno:
		# Con il nodo Compagna larga la polvere con il compagno sale (R-COS-981).
		polvere_al_secondo *= float(effetti.get("compagno", POLVERE_CON_COMPAGNO))
	polvere_al_secondo *= float(righe.get("polvere", 1.0))
	crescita_calda = float(righe.get("zona_calda", 1.0))
	crescita_col_gas = float(righe.get("col_gas", 1.0))
	massa_in_piu = {CALDA: float(effetti.get("calda", 1.0)), FREDDA: float(effetti.get("fredda", 1.0))}
	lentezza_dei_nuclei = lentezza_per(totale)
	# Con il nodo Ambiente tranquillo il gas dura di piu (R-COS-980); il Giove caldo si conta sul gas di questa run.
	fine_del_gas = 60.0 * float(MINUTI_DI_GAS.get(classe, 2.0)) * float(effetti.get("gas", 1.0))
	polvere_delle_collisioni = 0.0
	secondi = 0.0
	polvere_prodotta = 0.0
	polvere_spesa = 0.0
	spesa_della_zona = {CALDA: 0.0, FREDDA: 0.0}
	livelli = {CALDA: 0, FREDDA: 0}
	massa = {CALDA: 0.0, FREDDA: 0.0}
	voce = {CALDA: "", FREDDA: ""}
	secondo_della_voce = {CALDA: -1.0, FREDDA: -1.0}


## Spegne il disco: la run nuova non l'ha ancora, o non e del capitolo 5.
func spegni() -> void:
	attivo = false


func gas_finito() -> bool:
	return secondi >= fine_del_gas


## I secondi di gas che restano.
func gas_che_resta() -> float:
	return maxf(0.0, fine_del_gas - secondi)


func polvere_disponibile() -> float:
	return maxf(0.0, polvere_prodotta - polvere_spesa)


## Il costo del prossimo livello di una zona, e di "quanti" livelli insieme.
func costo(zona: String, quanti: int = 1) -> float:
	return costo_dal_livello(livelli[zona], quanti)


## Il costo in polvere di "quanti" livelli a partire da "livello": lo stesso per le zone del disco e per quelle del
## Sole (run_del_sole.gd).
static func costo_dal_livello(livello: int, quanti: int) -> float:
	var somma := 0.0
	for i in quanti:
		somma += COSTO_BASE * pow(CRESCITA_DEL_COSTO, livello + i)
	return somma


## Un soffio di tolleranza, come nel simulatore: un acquisto che manca il costo per un arrotondamento si fa. E quella
## di tutta la logica.
const TOLLERANZA := RegoleCapitolo1.TOLLERANZA


## La polvere disponibile basta per pagare "da_pagare", con la tolleranza. La usa anche la run del Sole.
static func polvere_basta(disponibile: float, da_pagare: float) -> bool:
	return disponibile + TOLLERANZA * da_pagare >= da_pagare


func puo_comprare(zona: String, quanti: int = 1) -> bool:
	return attivo and polvere_basta(polvere_disponibile(), costo(zona, quanti))


## Quanti livelli si possono pagare adesso, per il bottone Max.
func quanti_al_massimo(zona: String) -> int:
	return al_massimo(func(quanti): return puo_comprare(zona, quanti))


## Il piu grande numero di livelli, fino a 1000, per cui "si_puo" dice di si: il conto di Max di una zona, anche per la
## run del Sole.
static func al_massimo(si_puo: Callable) -> int:
	var n := 0
	while si_puo.call(n + 1) and n < 1000:
		n += 1
	return n


## I secondi che mancano perche la polvere paghi "quanti" livelli; INF se il disco non fa polvere.
func secondi_per_pagare(zona: String, quanti: int = 1) -> float:
	var manca := costo(zona, quanti) - polvere_disponibile()
	if manca <= 0.0:
		return 0.0
	return manca / polvere_al_secondo if polvere_al_secondo > 0.0 else INF


func compra(zona: String, quanti: int = 1) -> bool:
	if not puo_comprare(zona, quanti):
		return false
	var c := costo(zona, quanti)
	polvere_spesa += c
	spesa_della_zona[zona] += c
	livelli[zona] += quanti
	return true


## Di quanto i nuclei crescono piu piano a questa metallicita totale: il rapporto con la soglia Polvere (mai meno
## di 1) alla potenza dei gradini che salgono, come nel simulatore. Lo usa anche il salvataggio di prima.
static func lentezza_per(totale: float) -> float:
	return pow(maxf(1.0, totale / Capitolo4.SOGLIA_POLVERE), ESPONENTE_DEI_GRADINI)


## La massa al secondo del nucleo di una zona adesso (R-COS-593, R-COS-602): 0,1 per livello, raddoppiata ogni 25
## livelli, per le righe del disco, divisa per la lentezza dei nuclei; quella dell'elio sulla zona fredda solo
## finche c'e il gas.
func massa_al_secondo(zona: String) -> float:
	var l: int = livelli[zona]
	# I nodi Linea della neve e Accrescimento di ciottoli moltiplicano la massa per livello (R-COS-978, R-COS-979).
	var base := MASSA_PER_LIVELLO * float(massa_in_piu[zona]) * l * pow(RADDOPPIO, l / LIVELLI_PER_IL_RADDOPPIO)
	base /= lentezza_dei_nuclei
	if zona == CALDA:
		return base * crescita_calda
	return base * crescita_col_gas if not gas_finito() else base


## Fa passare "dt" secondi di run. Se il gas finisce dentro il passo, il passo si divide li: dopo, la zona fredda
## cresce senza la riga dell'elio e non arriva piu ai gradini con il gas.
func avanza(dt: float) -> void:
	if not attivo or dt <= 0.0:
		return
	if secondi < fine_del_gas and secondi + dt > fine_del_gas:
		var prima := fine_del_gas - secondi
		_avanza_dritto(prima)
		secondi = fine_del_gas
		_avanza_dritto(dt - prima)
		return
	_avanza_dritto(dt)


## Un passo in cui niente cambia: la polvere e le masse crescono in linea retta. Guarda se un nucleo passa un gradino,
## e in quale secondo.
func _avanza_dritto(dt: float) -> void:
	if dt <= 0.0:
		return
	var inizio := secondi
	var con_il_gas := not gas_finito()
	for zona in ZONE:
		var pendenza := massa_al_secondo(zona)
		var m0: float = massa[zona]
		var m1 := m0 + pendenza * dt
		if pendenza > 0.0:
			_guarda_i_gradini(zona, m0, m1, pendenza, inizio, con_il_gas)
		massa[zona] = m1
	polvere_prodotta += polvere_al_secondo * dt
	secondi = inizio + dt


## I gradini passati tra la massa m0 e m1 in un tratto dritto: la voce piu alta resta, con il suo secondo.
func _guarda_i_gradini(zona: String, m0: float, m1: float, pendenza: float, inizio: float, con_il_gas: bool) -> void:
	if zona == CALDA:
		for g in GRADINI[CALDA]:
			if m0 < g[0] and m1 >= g[0]:
				voce[zona] = g[1]
				secondo_della_voce[zona] = inizio + (g[0] - m0) / pendenza
		return
	if con_il_gas:
		for g in GRADINI[FREDDA]:
			if m0 < g[0] and m1 >= g[0]:
				var s: float = inizio + (g[0] - m0) / pendenza
				var nome: String = g[1]
				# Il gigante arrivato con piu di meta del gas ancora da venire e il Giove caldo (R-COS-597).
				if nome == GIGANTE_GASSOSO and s < GIOVE_CALDO_QUOTA_DEL_GAS * fine_del_gas:
					nome = GIOVE_CALDO
				voce[zona] = nome
				secondo_della_voce[zona] = s
		return
	# A gas finito: il mondo oceanico, se il nucleo non e arrivato a nessun gradino con il gas (R-COS-288, R-COS-594).
	if voce[zona] == "" and m0 < GRADINO_DEL_MONDO_OCEANICO and m1 >= GRADINO_DEL_MONDO_OCEANICO:
		voce[zona] = MONDO_OCEANICO
		secondo_della_voce[zona] = inizio + (GRADINO_DEL_MONDO_OCEANICO - m0) / pendenza


## La polvere di una Collisione nel disco di detriti presa o raccolta (R-COS-896): quella che il disco fa in 15
## secondi, con il compagno e le righe. Entra nella polvere prodotta, come nel simulatore, che la divide tra le zone
## come la polvere prodotta. Restituisce quanta ne e arrivata.
func polvere_della_collisione() -> float:
	if not attivo:
		return 0.0
	var quanta := polvere_al_secondo * SECONDI_DI_POLVERE_DELLA_COLLISIONE
	polvere_prodotta += quanta
	polvere_delle_collisioni += quanta
	return quanta


## I pianeti che il disco da al reset, uno per zona (R-COS-596): la zona calda, poi la fredda.
func pianeti() -> Array:
	var p := []
	if not attivo:
		return p
	for zona in ZONE:
		if voce[zona] != "":
			p.append(voce[zona])
	return p


## La polvere che l'acquisto automatico da a una zona (R-COS-602): meta di quella prodotta.
func cassa_automatica(zona: String) -> float:
	var quota := QUOTA_DELLA_ZONA_CALDA if zona == CALDA else 1.0 - QUOTA_DELLA_ZONA_CALDA
	return polvere_prodotta * quota


## L'acquisto automatico delle zone, come il giocatore simulato (R-COS-602): ogni zona compra finche cio che ha speso
## piu il prossimo livello sta nella sua meta della polvere. Restituisce quanti livelli ha comprato.
func compra_da_solo() -> int:
	if not attivo:
		return 0
	var comprati := 0
	for zona in ZONE:
		while spesa_della_zona[zona] + costo(zona) <= cassa_automatica(zona) * (1.0 + TOLLERANZA) and compra(zona):
			comprati += 1
	return comprati


## Fra quanti secondi l'acquisto automatico puo comprare il prossimo livello di una zona; INF se mai.
func secondi_al_prossimo_acquisto() -> float:
	if not attivo or polvere_al_secondo <= 0.0:
		return INF
	var attesa := INF
	for zona in ZONE:
		var quota := QUOTA_DELLA_ZONA_CALDA if zona == CALDA else 1.0 - QUOTA_DELLA_ZONA_CALDA
		var manca: float = spesa_della_zona[zona] + costo(zona) - cassa_automatica(zona)
		var manca_disponibile := costo(zona) - polvere_disponibile()
		attesa = minf(attesa, maxf(maxf(manca, 0.0) / (polvere_al_secondo * quota),
			maxf(manca_disponibile, 0.0) / polvere_al_secondo))
	return attesa


func a_dizionario() -> Dictionary:
	return {"attivo": attivo, "classe": classe, "polvere_al_secondo": polvere_al_secondo, "fine_del_gas": fine_del_gas,
		"crescita_calda": crescita_calda, "crescita_col_gas": crescita_col_gas, "massa_in_piu": massa_in_piu.duplicate(),
		"lentezza_dei_nuclei": lentezza_dei_nuclei, "polvere_delle_collisioni": polvere_delle_collisioni, "secondi": secondi,
		"polvere_prodotta": polvere_prodotta, "polvere_spesa": polvere_spesa, "spesa_della_zona": spesa_della_zona.duplicate(),
		"livelli": livelli.duplicate(), "massa": massa.duplicate(), "voce": voce.duplicate(),
		"secondo_della_voce": secondo_della_voce.duplicate()}


static func da_dizionario(d: Dictionary) -> Disco:
	var disco := Disco.new()
	if d.is_empty():
		return disco
	disco.attivo = bool(d.get("attivo", false))
	disco.classe = String(d.get("classe", Classi.MASSICCIA))
	disco.polvere_al_secondo = float(d.get("polvere_al_secondo", 0.0))
	disco.fine_del_gas = float(d.get("fine_del_gas", 0.0))
	disco.crescita_calda = float(d.get("crescita_calda", 1.0))
	disco.crescita_col_gas = float(d.get("crescita_col_gas", 1.0))
	# Un salvataggio della 2.9.0 non ha i nodi del capitolo 5 ne le Collisioni: 1 e 0.
	disco.polvere_delle_collisioni = float(d.get("polvere_delle_collisioni", 0.0))
	# Mai sotto 1: un file guasto non deve dare una divisione per zero.
	disco.lentezza_dei_nuclei = maxf(1.0, float(d.get("lentezza_dei_nuclei", 1.0)))
	disco.secondi = float(d.get("secondi", 0.0))
	disco.polvere_prodotta = float(d.get("polvere_prodotta", 0.0))
	disco.polvere_spesa = float(d.get("polvere_spesa", 0.0))
	for zona in ZONE:
		disco.spesa_della_zona[zona] = float(d.get("spesa_della_zona", {}).get(zona, 0.0))
		disco.livelli[zona] = int(d.get("livelli", {}).get(zona, 0))
		disco.massa[zona] = float(d.get("massa", {}).get(zona, 0.0))
		disco.massa_in_piu[zona] = float(d.get("massa_in_piu", {}).get(zona, 1.0))
		disco.voce[zona] = String(d.get("voce", {}).get(zona, ""))
		disco.secondo_della_voce[zona] = float(d.get("secondo_della_voce", {}).get(zona, -1.0))
	return disco
