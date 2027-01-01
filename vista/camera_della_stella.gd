class_name CameraDellaStella
extends RefCounted
## La camera della Run in 3D (R-COS-1991, R-COS-2380) e il gesto che la muove (R-COS-2383, R-COS-2384): solo conti e
## stato, niente nodi e niente schermo, cosi le prove la controllano senza finestra. La stella (stella_solida.gd) la
## legge e si mette al posto che dice.
##
## Tutte le misure sono in punti del disegno, 720 x 1600; chi disegna li porta sullo schermo vero.
## La posizione va da 0, la vista stella (tutta la stella e il cielo), a 1, la vista strati (gli strati da vicino).

## La larghezza del disegno su cui sono scritte le misure.
const LARGHEZZA := 720.0
## Il solido (R-COS-2381): il raggio dell'apertura, il cuore con cui si fa la forma, quanto sporge, quanto sta piu in
## fondo ogni strato rispetto a quello fuori.
const APERTURA := 1680.0
const RAGGIO_DEL_CUORE := 520.0
const SPORGENZA_DEL_CUORE := 230.0
const PASSO := 80.0
## Quanto e grande il cuore negli acquisti, in parti dell'apertura, per numero di strati: con pochi e piu grande.
const CUORE_NEGLI_ACQUISTI := [0.6, 0.5, 0.42, 0.36, 0.33, 0.31, 0.3]
## Quanto contano gli spessori veri nella vista stella: il resto e uguale per tutti, cosi ogni strato si vede sempre.
const PARTE_VERA := 0.25
## La superficie (R-COS-2387): la sfera e 1,05 volte l'apertura, con il centro 0,31 volte piu in fondo.
const SFERA := 1.048
const CENTRO_DELLA_SFERA := 0.314
## Le due posizioni (R-COS-2380): tutta intera in mezzo, e meta che esce a sinistra, con gli acquisti a destra.
const POSTO_DELLA_STELLA := Vector2(360, 772)
const POSTO_DEGLI_STRATI := Vector2(-40, 756)
const RAGGIO_DELLA_SFERA_A_SCHERMO := 272.0
const RAGGIO_NEGLI_ACQUISTI := 380.0
const INCLINAZIONE := 11.5   # gradi: l'apertura guarda in alto
const GIRO := 28.6           # gradi: e a destra
const RAGGIO_STRETTO := 216.0 # con il compagno o il disco del capitolo 5 (R-COS-1985)
const X_CON_IL_COMPAGNO := 300.0
const OSCILLAZIONE := 5.0    # gradi a destra e a sinistra, da ferma
const PERIODO_DELL_OSCILLAZIONE := 16.0   # secondi
const DISTANZA := 12000.0    # dal centro della sfera
## Gli angoli, in gradi da destra verso il basso, dei punti da cui parte il filo della prima e dell'ultima riga.
const ANGOLI_DEI_FILI := [-52.0, 45.0]
## Il gesto (R-COS-2383, R-COS-2384): la corsa del dito per tutto il percorso, la soglia sotto cui e un tocco, la
## parte del percorso che basta a non tornare indietro, e quanto dura il movimento lasciato andare.
const CORSA := 600.0
const SOGLIA := 16.0
const PARTE_PER_PROSEGUIRE := 0.2
const DURATA := 0.5
## Quanto e largo, da una parte e dall'altra del cerchio della stella, il bordo dove lo swipe scalda: una fascia
## di 112 punti, piu del bersaglio piu piccolo (R-GEN-351), da provare con il dito.
const BORDO_DEL_DITO := 56.0

## Dove sta la camera adesso, da 0 a 1, e la vista a cui va (0 o 1).
var posizione := 0.0
var destinazione := 0.0
## Il dito: premuto, dove e sceso, da dove partiva la camera, e se sta trascinando.
var _premuto := false
var _partenza_del_dito := 0.0
var _partenza := 0.0
var _trascina := false
## Il movimento lasciato andare: da dove parte e da quanto tempo.
var _da := 0.0
var _trascorso := DURATA


## La misura della stella vista da lontano, di adesso: la stessa per tutti i conti, perche il disegno, il tocco e gli
## eventi cadano nello stesso posto. La decide misura_la_stella.
static var raggio_nella_vista_stella := RAGGIO_DELLA_SFERA_A_SCHERMO
static var x_nella_vista_stella := POSTO_DELLA_STELLA.x
## Gli spessori degli strati di adesso, dal fuori verso il cuore, in parti del raggio dell'apertura: il cuore e cio che
## resta (R-COS-2100). Li scrive chi disegna la stella della Run, per lo stesso motivo. Vuoti: strati alti uguali.
static var spessori_di_adesso := PackedFloat32Array()
## Quanto e cresciuto lo strato appena nato, l'ultimo prima del cuore, da 0 a 1 (R-COS-2411). La scrive chi disegna la
## stella della Run: i bordi e le righe degli acquisti si spostano insieme a lui.
static var crescita_di_adesso := 1.0
## Quanti strati c'erano prima di quello che cresce.
static var strati_di_prima := 1


## Con un compagno al posto la stella vista da lontano si stringe e va a sinistra, perche il compagno stia nello schermo;
## con il disco del capitolo 5 si stringe e basta, perche il disco ci stia (R-COS-1985).
static func misura_la_stella(con_il_compagno: bool, con_il_disco: bool) -> void:
	raggio_nella_vista_stella = RAGGIO_STRETTO if con_il_compagno or con_il_disco else RAGGIO_DELLA_SFERA_A_SCHERMO
	x_nella_vista_stella = X_CON_IL_COMPAGNO if con_il_compagno else POSTO_DELLA_STELLA.x


## Quanto e alto ogni strato negli acquisti, con quel numero di strati di fusione (R-COS-2381).
static func altezza_dello_strato(strati: int) -> float:
	var cuore: float = CUORE_NEGLI_ACQUISTI[clampi(strati, 0, CUORE_NEGLI_ACQUISTI.size() - 1)]
	return APERTURA * (1.0 - cuore) / maxi(strati, 1)


## I raggi dei bordi degli strati con la camera in "t": dal raggio dell'apertura (indice 0) a quello del cuore (indice
## "strati"). Da lontano contano anche gli "spessori" dati, da vicino gli strati sono alti uguali, e in mezzo si passa
## insieme alla camera, con la curva dolce dell'inclinazione e del giro (R-COS-2389). Il raggio dell'apertura non cambia.
## Con "crescita" sotto 1 gli strati dopo "strati_di_prima" stanno nascendo: i bordi vengono da quelli di prima, dove
## loro non c'erano.
static func bordi(t: float, strati: int, spessori: PackedFloat32Array = spessori_di_adesso,
		crescita: float = crescita_di_adesso) -> PackedFloat32Array:
	var apertura := APERTURA
	var alto := altezza_dello_strato(strati)
	var dolce := smoothstep(0.0, 1.0, clampf(t, 0.0, 1.0))
	var da_fuori := 0.0
	var raggi := PackedFloat32Array()
	for i in strati + 1:
		var uguale := apertura - i * alto
		var lontano := uguale
		if spessori.size() == strati:
			lontano = lerpf(uguale, apertura * (1.0 - da_fuori), PARTE_VERA)
			if i < strati:
				da_fuori += spessori[i]
		raggi.append(lerpf(lontano, uguale, dolce))
	if crescita < 1.0 and strati > strati_di_prima:
		var prima := bordi(t, strati_di_prima,
			spessori.slice(0, strati_di_prima) if spessori.size() == strati else spessori, 1.0)
		for i in strati + 1:
			raggi[i] = lerpf(prima[mini(i, strati_di_prima)], raggi[i], crescita)
	return raggi


## La camera nella posizione "t", con la stella girata di "oscillazione" radianti in piu:
## {"scala", "centro" (dove cade il centro della sfera, sul disegno), "inclinazione", "giro" (radianti), "spinta" (quanto
## la stella e portata in avanti perche giri attorno al centro della sfera)}. La stella e la stessa nelle due viste:
## cambiano solo il posto, la grandezza e quanto e girata.
static func parametri(t: float, oscillazione: float = 0.0) -> Dictionary:
	var dolce := smoothstep(0.0, 1.0, clampf(t, 0.0, 1.0))
	return {"scala": lerpf(raggio_nella_vista_stella, RAGGIO_NEGLI_ACQUISTI, dolce) / (SFERA * APERTURA),
		"centro": Vector2(x_nella_vista_stella, POSTO_DELLA_STELLA.y).lerp(POSTO_DEGLI_STRATI, dolce),
		"inclinazione": deg_to_rad(INCLINAZIONE) * (1.0 - dolce),
		"giro": (deg_to_rad(GIRO) + oscillazione) * (1.0 - dolce),
		"spinta": CENTRO_DELLA_SFERA * APERTURA}


## L'oscillazione della stella ferma, in radianti, dopo "secondi".
static func oscillazione(secondi: float) -> float:
	return deg_to_rad(OSCILLAZIONE) * sin(TAU * secondi / PERIODO_DELL_OSCILLAZIONE)


## Come si gira la stella con quei parametri: prima attorno alla verticale (il giro), poi l'inclinazione.
static func base(p: Dictionary) -> Basis:
	return Basis(Vector3.RIGHT, -p["inclinazione"]) * Basis(Vector3.UP, p["giro"])


## Dove cade sul disegno un punto del solido (x a destra, y in su, z verso chi guarda), e quanto e ingrandito li:
## {"punto": Vector2, "scala": float}. Sono gli stessi conti della camera 3D.
static func proietta(punto: Vector3, p: Dictionary) -> Dictionary:
	var v: Vector3 = base(p) * (punto + Vector3(0, 0, p["spinta"]))
	var vicino := DISTANZA / (DISTANZA - v.z)
	var scala: float = vicino * p["scala"]
	return {"punto": p["centro"] + Vector2(v.x, -v.y) * scala, "scala": scala}


## Il centro e il raggio della stella sul disegno. Servono al tocco (stella o gas), e agli eventi.
static func centro_e_raggio(t: float, strati: int) -> Array:
	var p := parametri(t)
	return [p["centro"], SFERA * APERTURA * p["scala"]]


# ---------- il gesto ----------

## Vero mentre il dito e sulla camera.
func dito_giu() -> bool:
	return _premuto


## Il dito scende a quell'altezza (in punti del disegno). La camera si ferma dove si trova.
func premi(y: float) -> void:
	_premuto = true
	_trascina = false
	_partenza_del_dito = y
	_partenza = posizione
	_trascorso = DURATA


## Il dito si muove. Vero da quando il movimento e un trascinamento e non piu un tocco: sotto la soglia non lo e
## (R-COS-2384). Scorrendo verso l'alto si entra negli strati.
func muovi(y: float) -> bool:
	if not _premuto:
		return false
	var corsa := _partenza_del_dito - y
	if not _trascina and absf(corsa) < SOGLIA:
		return false
	_trascina = true
	posizione = clampf(_partenza + corsa / CORSA, 0.0, 1.0)
	return true


## Il dito si alza. Vero se era un trascinamento: allora la camera va alla vista verso cui si stava andando, se il
## dito ha fatto almeno un quinto del percorso, altrimenti torna (R-COS-2383). Falso se era un tocco.
func lascia() -> bool:
	if not _premuto:
		return false
	_premuto = false
	if not _trascina:
		# Il dito aveva fermato la camera a meta strada: riparte verso dove andava.
		vai(destinazione)
		return false
	_trascina = false
	var fatta := posizione - _partenza
	if absf(fatta) >= PARTE_PER_PROSEGUIRE:
		vai(1.0 if fatta > 0.0 else 0.0)
	else:
		vai(roundf(_partenza))
	return true


## La camera va a quella vista (0 la stella, 1 gli strati) con il movimento di mezzo secondo: la freccia, la rotella,
## il gesto indietro.
func vai(vista: float) -> void:
	destinazione = clampf(roundf(vista), 0.0, 1.0)
	if is_equal_approx(posizione, destinazione):
		posizione = destinazione
		_trascorso = DURATA
		return
	_da = posizione
	_trascorso = 0.0


## La camera subito a una vista, senza movimento: la vista ricordata quando l'app riapre (R-COS-1979).
func salta(vista: int) -> void:
	destinazione = clampf(vista, 0.0, 1.0)
	posizione = destinazione
	_premuto = false
	_trascina = false
	_trascorso = DURATA


## Un giro di rotella: in giu va agli acquisti, in su alla stella.
func rotella(in_giu: bool) -> void:
	vai(1.0 if in_giu else 0.0)


## Vero mentre la camera si muove, con il dito o da sola: allora si ridisegna a ogni fotogramma.
func si_muove() -> bool:
	return _trascina or _trascorso < DURATA


## Fa avanzare il movimento di "delta" secondi.
func avanza(delta: float) -> void:
	if _premuto or _trascorso >= DURATA:
		return
	_trascorso = minf(_trascorso + delta, DURATA)
	# Parte svelta e arriva piano.
	var q := 1.0 - pow(1.0 - _trascorso / DURATA, 3.0)
	posizione = lerpf(_da, destinazione, q)


## Il punto della stella da cui parte il filo della riga "i" degli acquisti (R-COS-2382), di "strati" + 1: ogni strato ha
## la riga dell'elemento di cui e fatto, e l'ultima e del cuore. I punti girano da in alto a in basso, come le righe.
static func punto_della_riga(i: int, strati: int) -> Vector2:
	var raggi := bordi(1.0, strati, spessori_di_adesso, 1.0)
	var raggio := raggi[strati] * 0.65 if i >= strati else (raggi[i] + raggi[i + 1]) / 2.0
	var a := deg_to_rad(lerpf(ANGOLI_DEI_FILI[0], ANGOLI_DEI_FILI[1], float(i) / maxi(strati, 1)))
	return proietta(Vector3(cos(a) * raggio, -sin(a) * raggio, -i * PASSO), parametri(1.0))["punto"]


## La cima della cupola del cuore, che non segue l'oscillazione. La cupola cresce tutta insieme con il cuore, anche in
## quanto sporge.
static func cima_del_cuore(t: float, strati: int) -> Vector2:
	var sporge := SPORGENZA_DEL_CUORE * bordi(t, strati)[strati] / RAGGIO_DEL_CUORE
	return proietta(Vector3(0, 0, -strati * PASSO + sporge), parametri(t))["punto"]


## Dove sta il cuore nella vista stella, per gli eventi e per il dito che lo tiene premuto: alto come la cima della
## cupola e al centro di come la cupola si vede, che e il centro della sua base. Con la stella girata la cima sta piu a
## destra.
static func posto_del_cuore(t: float, strati: int) -> Vector2:
	var base_ := proietta(Vector3(0, 0, -strati * PASSO), parametri(t))
	return Vector2(base_["punto"].x, cima_del_cuore(t, strati).y)


## Vero se il punto del disegno sta sul bordo della stella, da dove parte lo swipe che scalda (R-COS-2325): a
## meno di BORDO_DEL_DITO dal cerchio della stella, dentro o fuori.
static func sul_bordo(punto: Vector2, t: float, strati: int) -> bool:
	var c := centro_e_raggio(t, strati)
	return absf(punto.distance_to(c[0]) - float(c[1])) <= BORDO_DEL_DITO


## Il cerchio del cuore sul disegno, [centro, raggio], dove il dito lo tiene premuto: da lontano attorno al numero; da
## vicino attorno al centro della cupola, che sbuca dal basso.
static func cuore_a_schermo(t: float, strati: int) -> Array:
	var p := parametri(t)
	var centro := proietta(Vector3(0, 0, -strati * PASSO), p)
	var vicino := smoothstep(0.0, 1.0, clampf(t, 0.0, 1.0))
	return [posto_del_cuore(t, strati).lerp(centro["punto"], vicino), bordi(t, strati)[strati] * float(centro["scala"])]
