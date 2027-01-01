class_name Tocco
extends RefCounted
## Il dito sulla stella accesa, con i nodi del Tocco dell'albero. Senza nodi non da niente: la cosa da toccare sono gli
## eventi (R-COS-791). Con i nodi il dito fa due cose, ognuna con la sua causa fisica (R-COS-2140):
## - Pioggia di gas: ogni tocco nello spazio fa cadere sulla stella un po' del gas che le sta intorno,
##   l'idrogeno di 3 secondi di produzione al livello 1, fino a 30 al livello 10 (R-COS-1876, R-COS-2141). Senza
##   riserva e senza ricarica: i tocchi non finiscono, e tenere premuto ne fa 4 al secondo (R-COS-1877).
## - Compressione del nucleo: scorrendo il dito lungo il bordo della stella si scalda il nucleo, e le fusioni vanno
##   piu forte. Il calore e una barra a blocchi con tre zone (R-COS-2146): nel giallo il bonus cresce, nel verde e
##   pieno, e appena si arriva al rosso il bonus si perde e si aspetta il raffreddamento. Il calore si perde da solo,
##   perche la stella fa da termostato. Quattro nodi cambiano le zone, la perdita e quanto riempie uno swipe
##   (R-COS-2148); il nichel e il boro della stella dopo anche.
##
## E logica, senza schermo: la partita lo fa avanzare con il tempo della run e gli passa i tocchi e l'angolo percorso
## dal dito; la vista legge il calore e lo disegna. I numeri sono di gioco (R-COS-2153), e sono quelli del
## simulatore: li confrontano le prove.

# --- Pioggia di gas ---
## Quanti secondi di produzione d'idrogeno da un tocco attorno alla stella, per livello del nodo (da 1 a 10): 3 secondi
## in piu a livello, 30 al decimo (R-COS-2141, segnaposto da provare). Sono gli stessi numeri del simulatore
## (PARAMETRI['eventi']['tocco']['secondi_di_gas']), con la prova che li confronta.
const SECONDI_DI_GAS := [3.0, 6.0, 9.0, 12.0, 15.0, 18.0, 21.0, 24.0, 27.0, 30.0]

# --- Compressione del nucleo: il calore a blocchi (R-COS-2153) ---
const BLOCCHI_DEL_CALORE := 10.0
## Senza nodi: i blocchi del giallo, quelli del rosso in cima, i secondi per perdere un blocco, i blocchi di uno swipe.
const GIALLO_DEL_CALORE := 5.0
const ROSSO_DEL_CALORE := 3.0
const SECONDI_PER_BLOCCO := 5.0
const BLOCCHI_PER_SWIPE := 1.0
## I quattro nodi, un numero per livello: Innesco facile (meno giallo), Termostato (meno rosso), Calore trattenuto (il
## calore si perde piu piano), Mano pesante (lo swipe riempie di piu).
const GIALLO_DEI_LIVELLI := [4.0, 3.0, 2.0]
const ROSSO_DEI_LIVELLI := [2.0, 1.0]
const SECONDI_PER_BLOCCO_DEI_LIVELLI := [7.0, 10.0, 15.0]
const BLOCCHI_PER_SWIPE_DEI_LIVELLI := [1.5, 2.0, 2.5]
## Il bonus pieno delle fusioni per livello della Compressione del nucleo: +10%, +20%, +30%.
const BONUS_DEL_CALORE := [0.10, 0.20, 0.30]
## Dopo il rosso: per questi secondi il bonus non c'e e lo swipe non scalda.
const ATTESA_DEL_ROSSO := 10.0
## Quanto e lungo uno swipe: un giro intero attorno alla stella (R-COS-2324). Conta l'angolo percorso, non i fotogrammi.
const ANGOLO_DI_UNO_SWIPE := TAU
## I margini per i conti in virgola mobile: un giro fatto a pezzetti e uno swipe (l'angolo viene da punti a schermo, a 32
## bit), e un blocco pieno e pieno.
const MARGINE_DEL_GIRO := 0.01
const MARGINE := 1e-6

## Il calore, in blocchi.
var calore := 0.0
## I secondi di attesa dopo il rosso, con la stella gonfia; 0 se non lo e.
var gonfiore := 0.0
## L'angolo del giro cominciato e non ancora chiuso, in radianti, con il segno del verso. Il dito che si alza lo perde.
var angolo := 0.0
## I tocchi a meta di chi tiene premuto: 4 al secondo, come all'innesco (R-COS-751). Un tocco conta
## quando si arriva a uno intero.
var tocchi_tenuti := 0.0


## A inizio run il nucleo e freddo. Il gas non ha riserva: non c'e niente da riempire.
func nuova_run() -> void:
	calore = 0.0
	gonfiore = 0.0
	angolo = 0.0
	tocchi_tenuti = 0.0


## La barra con i nodi e gli elementi di questo albero: {"giallo": blocchi del giallo, "cima": da dove comincia il rosso
## (il calore fino a qui compreso e salvo), "secondi_per_blocco", "swipe": blocchi di uno swipe}.
static func barra(albero: Albero) -> Dictionary:
	# Il nichel della stella dopo toglie un blocco di giallo (R-COS-2136), il boro perde il calore piu piano (R-COS-1760).
	var giallo: float = _valore(albero, "tocco_innesco", GIALLO_DEI_LIVELLI, GIALLO_DEL_CALORE)
	giallo -= EffettiDegliElementi.blocchi_di_giallo_in_meno(albero)
	var secondi: float = _valore(albero, "tocco_trattenuto", SECONDI_PER_BLOCCO_DEI_LIVELLI, SECONDI_PER_BLOCCO)
	return {"giallo": giallo,
		"cima": BLOCCHI_DEL_CALORE - float(_valore(albero, "tocco_termostato", ROSSO_DEI_LIVELLI, ROSSO_DEL_CALORE)),
		"secondi_per_blocco": secondi / EffettiDegliElementi.fattore_della_perdita_di_calore(albero),
		"swipe": _valore(albero, "tocco_mano", BLOCCHI_PER_SWIPE_DEI_LIVELLI, BLOCCHI_PER_SWIPE)}


static func _valore(albero: Albero, nodo: String, dei_livelli: Array, senza: float) -> float:
	var l := albero.livello(nodo)
	return dei_livelli[mini(l, dei_livelli.size()) - 1] if l > 0 else senza


## Passano "secondi" di run con la stella accesa: il calore si perde e l'attesa passa.
func avanza(secondi: float, albero: Albero) -> void:
	if secondi <= 0.0:
		return
	calore = maxf(0.0, calore - secondi / float(barra(albero)["secondi_per_blocco"]))
	gonfiore = maxf(0.0, gonfiore - secondi)


## I due posti della scena con la stella accesa: il gas attorno alla stella e la stella. Toccare o tenere premuto
## da qualcosa solo sul gas; la stella si scalda con lo swipe sul bordo (scorri), e tocca() su di lei non fa niente.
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


## Un tocco nella scena con la stella accesa, "dove" e GAS o STELLA. Sul gas da l'idrogeno; sulla stella non fa niente,
## perche la scalda solo lo swipe (R-COS-2161). Restituisce {"secondi_di_gas", "calore", "dove"}.
func tocca(albero: Albero, dove: String = STELLA) -> Dictionary:
	var esito := {"secondi_di_gas": 0.0, "calore": calore, "dove": dove}
	if dove == GAS:
		# Senza riserva: ogni tocco da il suo gas, con il fluoro della stella dopo.
		esito["secondi_di_gas"] = secondi_di_gas_a_tocco(albero)
	return esito


## Il dito ha percorso "radianti" lungo il bordo della stella (con il segno del verso). Ogni giro intero e uno swipe,
## che riempie la barra; se la porta nel rosso il calore si azzera e la stella aspetta. Restituisce {"swipe": quanti,
## "calore", "dove"}. Senza la Compressione del nucleo, o nell'attesa, non scalda.
func scorri(albero: Albero, radianti: float) -> Dictionary:
	var esito := {"secondi_di_gas": 0.0, "swipe": 0, "calore": calore, "dove": STELLA}
	if albero.livello("tocco_calore") <= 0 or gonfiore > 0.0:
		angolo = 0.0
		return esito
	var b := barra(albero)
	angolo += radianti
	while absf(angolo) >= ANGOLO_DI_UNO_SWIPE - MARGINE_DEL_GIRO:
		angolo -= signf(angolo) * ANGOLO_DI_UNO_SWIPE
		calore += float(b["swipe"])
		esito["swipe"] += 1
		if calore > float(b["cima"]) + MARGINE:
			calore = 0.0
			angolo = 0.0
			gonfiore = ATTESA_DEL_ROSSO
			break
	esito["calore"] = calore
	return esito


## Il dito si alza dal bordo: il giro a meta non conta (R-COS-2324).
func lascia_il_bordo() -> void:
	angolo = 0.0


## Quanto del giro di adesso e fatto, da 0 a 1.
func parte_del_giro() -> float:
	return minf(1.0, absf(angolo) / ANGOLO_DI_UNO_SWIPE)


## Il bonus delle fusioni con il calore "c": pieno dal giallo in su, in proporzione sotto.
static func _bonus(c: float, massimo: float, giallo: float) -> float:
	return massimo * minf(c / giallo, 1.0)


## Per quanto si moltiplica adesso la produzione delle fusioni.
func fattore_del_calore(albero: Albero) -> float:
	var l := albero.livello("tocco_calore")
	if l == 0 or gonfiore > 0.0:
		return 1.0
	return 1.0 + _bonus(calore, BONUS_DEL_CALORE[l - 1], barra(albero)["giallo"])


## Vero dal verde in su, con la stella non gonfia: la stella respira, e si vede soltanto (R-COS-2160).
func respira(albero: Albero) -> bool:
	return albero.livello("tocco_calore") > 0 and gonfiore <= 0.0 and calore >= float(barra(albero)["giallo"])


## Il fattore medio delle fusioni nei prossimi "secondi", senza swipe: il calore scende in linea retta
## fino a zero, e il bonus e pieno sopra il giallo e in proporzione sotto. Cosi la produzione e
## esatta anche con un passo lungo, come l'offline (R-COS-356): l'area sotto la curva del bonus,
## divisa per i secondi.
func fattore_medio_del_calore(secondi: float, albero: Albero) -> float:
	var l := albero.livello("tocco_calore")
	# Nell'attesa dopo il rosso non c'e bonus, e il calore e a zero: dopo, resta a zero.
	if l == 0 or secondi <= 0.0 or gonfiore > 0.0:
		return 1.0
	var b := barra(albero)
	var massimo: float = BONUS_DEL_CALORE[l - 1]
	var giallo: float = b["giallo"]
	var k := 1.0 / float(b["secondi_per_blocco"])
	# Tratto 1: dal calore di adesso fino al giallo il bonus e pieno.
	var t_pieno := maxf(0.0, (calore - giallo) / k)
	# Tratto 2: dal giallo (o da adesso, se e gia sotto) fino a zero il bonus scende in linea retta.
	var c_inizio := minf(calore, giallo)
	var t_zero := c_inizio / k
	var t := minf(secondi, t_pieno)
	var area := massimo * t
	var resto := secondi - t
	if resto > 0.0 and t_zero > 0.0:
		var u := minf(resto, t_zero)
		# Il calore va da c_inizio a c_inizio - k u: il bonus medio e quello del calore medio.
		area += _bonus(c_inizio - k * u / 2.0, massimo, giallo) * u
	return 1.0 + area / secondi


## Il dito scende: il tenere premuto e lo swipe ripartono da zero, cosi un gesto non eredita il resto di quello di prima.
func nuova_pressione() -> void:
	tocchi_tenuti = 0.0
	angolo = 0.0


## Tenere premuto la stella accesa: 4 tocchi al secondo (R-COS-751); restituisce quanti tocchi interi
## sono arrivati adesso, e la partita li tocca uno per uno.
func tocchi_da_tenere(secondi: float, al_secondo: float) -> int:
	tocchi_tenuti += secondi * al_secondo
	var interi := floori(tocchi_tenuti)
	tocchi_tenuti -= interi
	return interi


# ---------- il salvataggio ----------

func a_dizionario() -> Dictionary:
	return {"calore_a_blocchi": calore, "gonfiore": gonfiore}


static func da_dizionario(d: Dictionary) -> Tocco:
	var t := Tocco.new()
	# Un salvataggio di prima ha "calore" su una scala da 0 a 100, e a volte "riserva" e la Pulsazione: si ignorano, e
	# il nucleo parte freddo.
	t.calore = float(d.get("calore_a_blocchi", 0.0))
	t.gonfiore = float(d.get("gonfiore", 0.0))
	return t
