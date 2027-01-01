class_name NumeroGrande
extends RefCounted
## Un numero che puo andare oltre 10^308 (R-GEN-317, Proposta).
##
## I numeri decimali di Godot (float) si fermano a circa 1,8 x 10^308 (F-GEN-071), e il gioco va
## oltre, come il modo numeri_illimitati del simulatore. Qui un numero e mantissa x 10^esponente:
## la mantissa sta tra 1 e 10 (con il segno davanti), l'esponente e un intero.
## Esempio: 45.700 e mantissa 4,57 ed esponente 4.
##
## Un NumeroGrande non cambia mai: ogni operazione ne restituisce uno nuovo. Cosi un numero passato
## a una funzione non viene modificato di nascosto.
##
## Precisione: la mantissa e un float, che tiene circa 15-16 cifre, come i numeri normali del
## simulatore. Un guadagno piu piccolo di circa un decimillesimo di miliardesimo del totale si perde
## nella somma: e il limite di precisione dei calcoli, non uno scarto voluto (R-COS-356).

## Oltre questa distanza tra gli esponenti il numero piu piccolo non cambia la somma.
const DISTANZA_MASSIMA := 17
## Il logaritmo naturale di 10: serve a passare da log() a log10().
const LOG_DI_10 := 2.302585092994046
## Una mantissa che sbaglia meno di questo da 1 o da 10 e un errore di arrotondamento.
const TOLLERANZA_DI_ARROTONDAMENTO := 1e-13

var mantissa: float = 0.0
var esponente: int = 0


func _init(valore: float = 0.0, esponente_in_piu: int = 0) -> void:
	mantissa = valore
	esponente = esponente_in_piu
	_normalizza()


## Un fattore di un potenziamento: "×1,5", "×3,38", "×0,19". Tre cifre significative come gli altri numeri
## (R-GEN-329), senza gli zeri in fondo, che in un fattore non dicono niente. Lo usano la scheda del generatore
## (R-COS-1378) e gli effetti dei nodi dell'albero (R-COS-1667): sta nella logica perche lo scrivono tutte e due.
static func fattore(x: float) -> String:
	var s := NumeroGrande.da(x).testo()
	if "," in s and not "e" in s:
		s = s.rstrip("0").trim_suffix(",")
	return "×" + s


## Trasforma un numero qualsiasi (int, float o NumeroGrande) in un NumeroGrande.
static func da(valore) -> NumeroGrande:
	if valore is NumeroGrande:
		return valore
	return NumeroGrande.new(float(valore))


static func zero() -> NumeroGrande:
	return NumeroGrande.new(0.0)


## Riporta la mantissa tra 1 e 10 spostando la differenza nell'esponente.
func _normalizza() -> void:
	if mantissa == 0.0:
		esponente = 0
		return
	# Gia a posto, il caso piu comune: il conto qui sotto non cambierebbe niente.
	var assoluta := absf(mantissa)
	if assoluta > 1.0 + 2.0 * TOLLERANZA_DI_ARROTONDAMENTO and assoluta < 9.999:
		return
	if is_nan(mantissa) or is_inf(mantissa):
		push_error("NumeroGrande: il valore non e un numero finito")
		mantissa = 0.0
		esponente = 0
		return
	var spostamento := floori(log(absf(mantissa)) / LOG_DI_10)
	if absi(spostamento) <= 300:
		mantissa = mantissa / pow(10.0, spostamento)
	else:
		# Due divisioni invece di una: 10^spostamento da solo puo uscire dai float (10^-324).
		var meta := spostamento / 2
		mantissa = mantissa / pow(10.0, meta) / pow(10.0, spostamento - meta)
	esponente += spostamento
	# Vicino alle potenze di 10 logaritmo e pow() sbagliano nell'ultima cifra: 1e300 diviso
	# pow(10, 300) da 0,99999999999999. Sotto la precisione dei float vale 1.
	var segno := signf(mantissa)
	if absf(mantissa) >= 10.0 - TOLLERANZA_DI_ARROTONDAMENTO:
		mantissa /= 10.0
		esponente += 1
	elif absf(mantissa) < 1.0 - TOLLERANZA_DI_ARROTONDAMENTO:
		mantissa *= 10.0
		esponente -= 1
	if absf(absf(mantissa) - 1.0) < TOLLERANZA_DI_ARROTONDAMENTO:
		mantissa = segno


func e_zero() -> bool:
	return mantissa == 0.0


func negato() -> NumeroGrande:
	return NumeroGrande.new(-mantissa, esponente)


func piu(altro) -> NumeroGrande:
	var b := NumeroGrande.da(altro)
	if b.e_zero():
		return self
	if e_zero():
		return b
	var distanza := esponente - b.esponente
	if distanza > DISTANZA_MASSIMA:
		return self
	if distanza < -DISTANZA_MASSIMA:
		return b
	# Si porta il numero piu piccolo all'esponente del piu grande, poi si sommano le mantisse.
	if distanza >= 0:
		return NumeroGrande.new(mantissa + b.mantissa * pow(10.0, -distanza), esponente)
	return NumeroGrande.new(mantissa * pow(10.0, distanza) + b.mantissa, b.esponente)


func meno(altro) -> NumeroGrande:
	return piu(NumeroGrande.da(altro).negato())


func per(altro) -> NumeroGrande:
	var b := NumeroGrande.da(altro)
	return NumeroGrande.new(mantissa * b.mantissa, esponente + b.esponente)


func diviso(altro) -> NumeroGrande:
	var b := NumeroGrande.da(altro)
	if b.e_zero():
		push_error("NumeroGrande: divisione per zero")
		return NumeroGrande.zero()
	return NumeroGrande.new(mantissa / b.mantissa, esponente - b.esponente)


## Il logaritmo in base 10. Per esempio 45.700 da 4,66. Vale solo per i numeri positivi.
func log10() -> float:
	return log(absf(mantissa)) / LOG_DI_10 + esponente


## Il numero elevato a p, per un numero positivo: si passa dai logaritmi, cosi non esce dai float.
## Esempio: la radice quarta del ferro (R-COS-359) e potenza(0.25).
func potenza(p: float) -> NumeroGrande:
	if e_zero():
		return self
	if mantissa < 0.0:
		push_error("NumeroGrande: potenza di un numero negativo")
		return NumeroGrande.zero()
	var risultato := log10() * p
	var intero := floori(risultato)
	return NumeroGrande.new(pow(10.0, risultato - intero), intero)


## -1 se questo numero e piu piccolo dell'altro, 0 se sono uguali, 1 se e piu grande.
func confronta(altro) -> int:
	var b := NumeroGrande.da(altro)
	var segno_a := signf(mantissa)
	var segno_b := signf(b.mantissa)
	if segno_a != segno_b:
		return 1 if segno_a > segno_b else -1
	if segno_a == 0.0:
		return 0
	if esponente != b.esponente:
		# Con i numeri positivi vince l'esponente piu grande; con i negativi il contrario.
		var piu_grande := esponente > b.esponente
		if segno_a < 0.0:
			piu_grande = not piu_grande
		return 1 if piu_grande else -1
	if mantissa == b.mantissa:
		return 0
	return 1 if mantissa > b.mantissa else -1


func almeno(altro) -> bool:
	return confronta(altro) >= 0


func minore_di(altro) -> bool:
	return confronta(altro) < 0


## Il numero come float normale: infinito se supera 10^308, zero se e troppo piccolo.
func a_float() -> float:
	if esponente > 308:
		return INF if mantissa > 0.0 else -INF
	if esponente < -323:
		return 0.0
	var meta := esponente / 2
	var x := mantissa * pow(10.0, meta) * pow(10.0, esponente - meta)
	# Un intero torna intero: senza, 106 torna 105,99999999999999, e chi tronca o arrotonda per eccesso sbaglia di uno.
	var intero := roundf(x)
	return intero if absf(x - intero) <= absf(x) * 1e-15 else x


## Arrotonda per difetto. Oltre 10^16 un float non ha decimali, e il numero resta com'e.
func per_difetto() -> NumeroGrande:
	if esponente >= 16:
		return self
	return NumeroGrande.new(floorf(a_float()))


## Per il salvataggio: due numeri che il JSON sa scrivere.
func a_dizionario() -> Dictionary:
	return {"m": mantissa, "e": esponente}


static func da_dizionario(d: Dictionary) -> NumeroGrande:
	return NumeroGrande.new(float(d.get("m", 0.0)), int(d.get("e", 0)))


## Il numero come lo legge il giocatore. Sotto 1.000 tre cifre significative (5,12; 0,0197);
## fino a un milione l'intero con il punto delle migliaia (45.700); oltre, mantissa ed esponente
## (4,81e7), come nelle tavole di stile. La scrittura e una Proposta del prototipo.
func testo() -> String:
	if e_zero():
		return "0"
	var segno := "-" if mantissa < 0.0 else ""
	var m := absf(mantissa)
	if esponente >= 6 or esponente < -3:
		return segno + _con_la_virgola("%.2f" % m) + "e" + str(esponente)
	var valore := m * pow(10.0, esponente)
	if esponente >= 3:
		# Si tronca il float di a_float(), che ridà l'intero quando è un intero: mantissa per potenza lo lascia appena
		# sotto (8110 torna 8109,999999999999).
		return segno + _con_le_migliaia(int(floorf(absf(a_float()))))
	if absf(valore - roundf(valore)) < 1e-9:
		return segno + str(int(roundf(valore)))   # un intero senza ",0": la metallicita 12
	var decimali := 2 - esponente
	return segno + _con_la_virgola(("%." + str(decimali) + "f") % valore)


static func _con_la_virgola(testo_col_punto: String) -> String:
	return testo_col_punto.replace(".", ",")


static func _con_le_migliaia(intero: int) -> String:
	var cifre := str(intero)
	var risultato := ""
	var contatore := 0
	for i in range(cifre.length() - 1, -1, -1):
		risultato = cifre[i] + risultato
		contatore += 1
		if contatore % 3 == 0 and i > 0:
			risultato = "." + risultato
	return risultato
