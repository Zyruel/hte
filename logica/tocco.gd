class_name Tocco
extends RefCounted
## Il tocco sulla stella accesa, con i tre nodi del Tocco dell'albero (Proposta del 2026-11-22). Senza nodi un tocco
## sulla stella accesa non da niente: la cosa da toccare sono gli eventi (R-COS-791). Con i nodi il dito rende in tre modi, ognuno con la sua causa fisica:
## - Pioggia di gas: ogni tocco fa cadere sulla stella un po' del gas che le sta intorno,
##   l'idrogeno di 3 secondi di produzione al livello 1, fino a 30 al livello 10 (R-COS-1876, R-COS-1878). Senza
##   riserva e senza ricarica: i tocchi non finiscono, e tenere premuto ne fa 4 al secondo (R-COS-1877).
## - Compressione del nucleo: ogni tocco comprime e scalda il nucleo, e le fusioni vanno piu forte. Il
##   calore si perde da solo, perche la stella fa da termostato; troppo calore e la stella si gonfia e
##   per un po' il bonus sparisce. Tenere premuto porta al gonfiore: e la mossa sbagliata.
## - Pulsazione: con il nodo la stella pulsa. Il primo tocco di ogni pulsazione, se arriva quando la
##   stella e piu compressa, da qualche secondo di produzione delle fusioni; fuori tempo non da niente.
##   Tenere premuto non serve: il primo tocco di una pulsazione arriva a caso. Le stelle massicce pulsano
##   grazie ai metalli (il ferro), quindi il nodo si compra solo da una metallicita totale (albero.gd).
##
## E logica, senza schermo: la partita lo fa avanzare con il tempo della run e gli passa i tocchi; la
## vista legge il calore e la fase della pulsazione e li disegna. I numeri sono di gioco,
## segnaposto da provare sull'APK, in docs/cosmo/03-bilanciamento.md.

# --- Pioggia di gas ---
## Quanti secondi di produzione d'idrogeno da un tocco attorno alla stella, per livello del nodo (da 1 a 10): 3 secondi
## in piu a livello, 30 al decimo (R-COS-1878, segnaposto da provare). Sono gli stessi numeri del simulatore
## (PARAMETRI['eventi']['tocco']['secondi_di_gas']), con la prova che li confronta.
const SECONDI_DI_GAS := [3.0, 6.0, 9.0, 12.0, 15.0, 18.0, 21.0, 24.0, 27.0, 30.0]

# --- Compressione del nucleo ---
## Il calore va da 0 a 100. Ogni tocco ne aggiunge CALORE_PER_TOCCO, e se ne perdono
## CALORE_PERSO_AL_SECONDO: un tocco ogni 3 secondi tiene il calore dov'e.
const CALORE_PER_TOCCO := 6.0
const CALORE_PERSO_AL_SECONDO := 2.0
const CALORE_MASSIMO := 100.0
## Da questo calore in su il bonus e pieno; sotto cresce in proporzione.
const CALORE_PIENO := 40.0
## Il bonus pieno delle fusioni per livello del nodo: +10%, +20%, +30%.
const BONUS_DEL_CALORE := [0.10, 0.20, 0.30]
## Oltre il calore massimo la stella si gonfia: il calore torna a zero e per questi secondi il bonus
## non c'e e i tocchi non scaldano.
const SECONDI_DI_GONFIORE := 10.0

# --- Pulsazione ---
## Quanto dura una pulsazione, in secondi. La stella e piu compressa a meta pulsazione.
const PERIODO := 5.0
## Quanti secondi prima e dopo il momento di massima compressione il tocco e "in tempo".
const FINESTRA := 0.3
## La finestra di adesso: FINESTRA, piu larga con il nichel della stella dopo (R-COS-1718). La legge dall'albero a ogni
## avanza e a ogni tocco.
var finestra := FINESTRA
## Quanti secondi di produzione delle fusioni da un tocco in tempo, per livello del nodo.
const SECONDI_DI_PULSAZIONE := [0.5, 1.0, 1.5]

var calore := 0.0
## I secondi di gonfiore che restano; 0 se la stella non e gonfia.
var gonfiore := 0.0
## A che punto e la pulsazione, in secondi da 0 a PERIODO.
var fase_della_pulsazione := 0.0
## Vero se la pulsazione in corso ha gia avuto il suo tocco: conta solo il primo.
var pulsazione_usata := false
## I tocchi a meta di chi tiene premuto: 4 al secondo, come all'innesco (R-COS-751). Un tocco conta
## quando si arriva a uno intero.
var tocchi_tenuti := 0.0


## A inizio run il nucleo e freddo e la pulsazione all'inizio. Il gas non ha riserva: non c'e niente da riempire.
func nuova_run() -> void:
	calore = 0.0
	gonfiore = 0.0
	fase_della_pulsazione = 0.0
	pulsazione_usata = false
	tocchi_tenuti = 0.0


## Passano "secondi" di run con la stella accesa: il calore si perde, il gonfiore passa, la pulsazione va avanti.
func avanza(secondi: float, albero: Albero) -> void:
	if secondi <= 0.0:
		return
	# Il boro della stella dopo (R-COS-1760): il calore si perde piu piano.
	calore = maxf(0.0, calore - CALORE_PERSO_AL_SECONDO * EffettiDegliElementi.fattore_della_perdita_di_calore(albero)
		* secondi)
	finestra = FINESTRA * EffettiDegliElementi.fattore_della_finestra(albero)
	gonfiore = maxf(0.0, gonfiore - secondi)
	if albero.livello("tocco_pulsazione") > 0:
		var giri := (fase_della_pulsazione + secondi) / PERIODO
		# Una pulsazione nuova (si passa dallo zero) libera di nuovo il tocco.
		if giri >= 1.0:
			pulsazione_usata = false
		fase_della_pulsazione = fmod(fase_della_pulsazione + secondi, PERIODO)


## I due posti dove si tocca la scena con la stella accesa: il gas attorno alla stella e la stella.
## Il dito tocca la cosa su cui agisce (scelta di design): attorno alla stella il gas, sulla
## stella il calore del nucleo e la pulsazione. Cosi un tocco non agisce su due cose insieme.
const GAS := "gas"
const STELLA := "stella"


## Quanti secondi di produzione d'idrogeno da adesso un tocco attorno alla stella: il livello della Pioggia di gas, per il
## fluoro della stella dopo (R-COS-1761, R-COS-1875); 0 senza il nodo. Lo da il tocco e lo scrive la fascia a schermo
## (R-COS-1881): la vista legge questo numero e non rifa il conto (R-GEN-327).
static func secondi_di_gas_a_tocco(albero: Albero) -> float:
	var l_gas := albero.livello("tocco_gas")
	if l_gas <= 0:
		return 0.0
	return SECONDI_DI_GAS[l_gas - 1] * EffettiDegliElementi.fattore_del_gas(albero)


## Un tocco nella scena con la stella accesa, "dove" e GAS o STELLA. Dice che cosa ha fatto, perche la
## partita dia le ricompense e la vista le mostri:
## {"secondi_di_gas": secondi di produzione d'idrogeno (0 senza il nodo),
##  "calore": il calore dopo il tocco, "gonfia": vero se il tocco ha gonfiato la stella,
##  "pulsazione": "in tempo", "fuori tempo", "gia usata" o "" senza nodo,
##  "secondi_di_fusione": secondi di produzione delle fusioni dalla pulsazione}.
## "fase", se data, e il momento della pulsazione in cui il dito e sceso: nella Run a due viste il tocco agisce
## quando il dito si alza, se non ha trascinato, ma la Pulsazione si gioca sull'istante in cui e sceso (R-COS-1958).
func tocca(albero: Albero, dove: String = STELLA, fase := -1.0) -> Dictionary:
	var esito := {"secondi_di_gas": 0.0, "calore": calore, "gonfia": false, "pulsazione": "",
		"secondi_di_fusione": 0.0, "dove": dove}
	if dove == GAS:
		# Senza riserva: ogni tocco da il suo gas, con il fluoro della stella dopo.
		esito["secondi_di_gas"] = secondi_di_gas_a_tocco(albero)
		return esito
	if albero.livello("tocco_calore") > 0 and gonfiore <= 0.0:
		calore += CALORE_PER_TOCCO
		if calore > CALORE_MASSIMO:
			calore = 0.0
			gonfiore = SECONDI_DI_GONFIORE
			esito["gonfia"] = true
		esito["calore"] = calore
	var l_puls := albero.livello("tocco_pulsazione")
	finestra = FINESTRA * EffettiDegliElementi.fattore_della_finestra(albero)
	if l_puls > 0:
		if pulsazione_usata:
			esito["pulsazione"] = "gia usata"
		else:
			pulsazione_usata = true
			if in_tempo(fase):
				esito["pulsazione"] = "in tempo"
				esito["secondi_di_fusione"] = SECONDI_DI_PULSAZIONE[l_puls - 1]
			else:
				esito["pulsazione"] = "fuori tempo"
	return esito


## Vero se adesso la stella e abbastanza vicina alla massima compressione, a meta pulsazione.
func in_tempo(fase := -1.0) -> bool:
	return absf((fase_della_pulsazione if fase < 0.0 else fase) - PERIODO / 2.0) <= finestra


## Quanti secondi mancano al momento piu stretto della pulsazione, a meta: positivi prima, negativi dopo.
## La vista ci disegna l'anello che si chiude (tocco_a_schermo.gd): la logica dice il tempo, la vista
## il disegno (R-GEN-327).
func secondi_al_momento_giusto() -> float:
	return PERIODO / 2.0 - fase_della_pulsazione


## Quanto e compressa la stella adesso, da 0 (all'inizio della pulsazione) a 1 (a meta): la vista la
## rimpicciolisce di poco. Una curva dolce, come un respiro.
func compressione() -> float:
	return (1.0 - cos(TAU * fase_della_pulsazione / PERIODO)) / 2.0


## Il bonus delle fusioni con il calore "c": pieno da CALORE_PIENO in su, in proporzione sotto.
static func _bonus(c: float, massimo: float) -> float:
	return massimo * minf(c / CALORE_PIENO, 1.0)


## Per quanto si moltiplica adesso la produzione delle fusioni.
func fattore_del_calore(albero: Albero) -> float:
	var l := albero.livello("tocco_calore")
	if l == 0 or gonfiore > 0.0:
		return 1.0
	return 1.0 + _bonus(calore, BONUS_DEL_CALORE[l - 1])


## Il fattore medio delle fusioni nei prossimi "secondi", senza tocchi: il calore scende in linea retta
## fino a zero, e il bonus e pieno sopra CALORE_PIENO e in proporzione sotto. Cosi la produzione e
## esatta anche con un passo lungo, come l'offline (R-COS-356): l'area sotto la curva del bonus,
## divisa per i secondi.
func fattore_medio_del_calore(secondi: float, albero: Albero) -> float:
	var l := albero.livello("tocco_calore")
	if l == 0 or secondi <= 0.0:
		return 1.0
	var massimo: float = BONUS_DEL_CALORE[l - 1]
	# Durante il gonfiore non c'e bonus, e il calore e a zero: dopo, resta a zero.
	if gonfiore > 0.0:
		return 1.0
	var k := CALORE_PERSO_AL_SECONDO
	# Tratto 1: dal calore di adesso fino a CALORE_PIENO il bonus e pieno.
	var t_pieno := maxf(0.0, (calore - CALORE_PIENO) / k)
	# Tratto 2: da CALORE_PIENO (o da adesso, se e gia sotto) fino a zero il bonus scende in linea retta.
	var c_inizio := minf(calore, CALORE_PIENO)
	var t_zero := c_inizio / k
	var area := 0.0
	var t := minf(secondi, t_pieno)
	area += massimo * t
	var resto := secondi - t
	if resto > 0.0 and t_zero > 0.0:
		var u := minf(resto, t_zero)
		# Il calore va da c_inizio a c_inizio - k u: il bonus medio e quello del calore medio.
		area += _bonus(c_inizio - k * u / 2.0, massimo) * u
	return 1.0 + area / secondi


## Il dito scende: il tenere premuto riparte da zero, cosi un tocco breve non eredita il resto di una pressione di
## prima e non ne regala un altro.
func nuova_pressione() -> void:
	tocchi_tenuti = 0.0


## Tenere premuto la stella accesa: 4 tocchi al secondo (R-COS-751); restituisce quanti tocchi interi
## sono arrivati adesso, e la partita li tocca uno per uno.
func tocchi_da_tenere(secondi: float, al_secondo: float) -> int:
	tocchi_tenuti += secondi * al_secondo
	var interi := floori(tocchi_tenuti)
	tocchi_tenuti -= interi
	return interi


# ---------- il salvataggio ----------

func a_dizionario() -> Dictionary:
	return {"calore": calore, "gonfiore": gonfiore,
		"fase_della_pulsazione": fase_della_pulsazione, "pulsazione_usata": pulsazione_usata}


static func da_dizionario(d: Dictionary) -> Tocco:
	var t := Tocco.new()
	# Un salvataggio di prima ha anche "riserva": non c'e piu, e si ignora (R-COS-1876).
	t.calore = float(d.get("calore", 0.0))
	t.gonfiore = float(d.get("gonfiore", 0.0))
	t.fase_della_pulsazione = float(d.get("fase_della_pulsazione", 0.0))
	t.pulsazione_usata = bool(d.get("pulsazione_usata", false))
	return t
