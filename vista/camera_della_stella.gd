class_name CameraDellaStella
extends RefCounted
## La camera della Run in 3D (R-COS-1991, R-COS-1992) e il gesto che la muove (R-COS-1957, R-COS-1958): solo conti e
## stato, niente nodi e niente schermo, cosi le prove la controllano senza finestra. La stella (stella_solida.gd) la
## legge e si mette al posto che dice.
##
## Tutte le misure sono in punti del disegno, 720 x 1600; chi disegna li porta sullo schermo vero.
## La posizione va da 0, la vista stella (tutta la stella e il cielo), a 1, la vista strati (gli strati da vicino).

## La larghezza del disegno su cui sono scritte le misure.
const LARGHEZZA := 720.0
## Il solido (R-COS-1993): il cuore, quanto sporge, quanto sta piu in fondo ogni strato rispetto a quello fuori.
const RAGGIO_DEL_CUORE := 888.0
const SPORGENZA_DEL_CUORE := 444.0
const PASSO := 116.0
## La superficie (R-COS-1997): la sfera e 1,27 volte l'apertura, con il centro 0,76 volte piu in fondo.
const SFERA := 1.27
const CENTRO_DELLA_SFERA := 0.76
## Le due posizioni (R-COS-1992).
const POSTO_DELLA_STELLA := Vector2(360, 690)
const POSTO_DEGLI_STRATI := Vector2(360, 2180)
const RAGGIO_DELLA_SFERA_A_SCHERMO := 284.0
const INCLINAZIONE := 15.0   # gradi: l'apertura guarda in alto
const GIRO := 19.0           # gradi: e a destra
const RAGGIO_STRETTO := 216.0 # con il compagno o il disco del capitolo 5 (R-COS-1985)
const X_CON_IL_COMPAGNO := 300.0
const OSCILLAZIONE := 7.0    # gradi a destra e a sinistra, da ferma
const PERIODO_DELL_OSCILLAZIONE := 16.0   # secondi
const DISTANZA := 4800.0     # dal piano dell'apertura
## Il gesto (R-COS-1957, R-COS-1958): la corsa del dito per tutto il percorso, la soglia sotto cui e un tocco, la
## parte del percorso che basta a non tornare indietro, e quanto dura il movimento lasciato andare.
const CORSA := 600.0
const SOGLIA := 16.0
const PARTE_PER_PROSEGUIRE := 0.2
const DURATA := 0.5

## Dove sta la camera adesso, da 0 a 1, e la vista a cui va (0 o 1). Oltre 1 la vista strati scende ancora, quando le
## righe non stanno nello schermo (R-COS-1958).
var posizione := 0.0
var destinazione := 0.0
## Di quanti punti del disegno la vista strati puo ancora scendere: lo dice chi la impagina.
var oltre := 0.0:
	set(nuovo):
		oltre = maxf(nuovo, 0.0)
		posizione = minf(posizione, massima())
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


## Con un compagno al posto la stella vista da lontano si stringe e va a sinistra, perche il compagno stia nello schermo;
## con il disco del capitolo 5 si stringe e basta, perche il disco ci stia (R-COS-1985).
static func misura_la_stella(con_il_compagno: bool, con_il_disco: bool) -> void:
	raggio_nella_vista_stella = RAGGIO_STRETTO if con_il_compagno or con_il_disco else RAGGIO_DELLA_SFERA_A_SCHERMO
	x_nella_vista_stella = X_CON_IL_COMPAGNO if con_il_compagno else POSTO_DELLA_STELLA.x


## Quanto e alto ogni strato con quel numero di strati di fusione (R-COS-1993).
static func altezza_dello_strato(strati: int) -> float:
	match strati:
		0, 1, 2:
			return 192.0
		3:
			return 176.0
		4:
			return 160.0
		5:
			return 152.0
		_:
			return 132.0


## Il raggio dell'apertura: il cuore piu gli strati.
static func raggio_dell_apertura(strati: int) -> float:
	return RAGGIO_DEL_CUORE + strati * altezza_dello_strato(strati)


## I raggi dei bordi degli strati con la camera in "t": dal raggio dell'apertura (indice 0) a quello del cuore (indice
## "strati"). Da lontano vanno gli "spessori" dati, da vicino gli strati alti uguali, e in mezzo si passa insieme alla
## camera, con la curva dolce dell'inclinazione e del giro (R-COS-2106). Il raggio dell'apertura non cambia.
static func bordi(t: float, strati: int, spessori: PackedFloat32Array = spessori_di_adesso) -> PackedFloat32Array:
	var apertura := raggio_dell_apertura(strati)
	var alto := altezza_dello_strato(strati)
	var dolce := smoothstep(0.0, 1.0, clampf(t, 0.0, 1.0))
	var da_fuori := 0.0
	var raggi := PackedFloat32Array()
	for i in strati + 1:
		var uguale := apertura - i * alto
		var lontano := uguale
		if spessori.size() == strati:
			lontano = apertura * (1.0 - da_fuori)
			if i < strati:
				da_fuori += spessori[i]
		raggi.append(lerpf(lontano, uguale, dolce))
	return raggi


## La camera nella posizione "t", con "strati" strati di fusione e la stella girata di "oscillazione" radianti in piu:
## {"scala", "centro" (dove cade l'asse, sul disegno), "inclinazione", "giro" (radianti), "spinta" (quanto la stella
## e portata in avanti perche giri attorno al centro della sfera)}.
static func parametri(t: float, strati: int, oscillazione: float = 0.0) -> Dictionary:
	var apertura := raggio_dell_apertura(strati)
	# Oltre la vista strati la camera non si avvicina piu: scende soltanto.
	var vicinanza := clampf(t, 0.0, 1.0)
	# Inclinazione, giro e spinta vanno a zero con una curva dolce; la scala cresce in modo esponenziale, cosi
	# l'avvicinamento sembra costante, e il centro segue la scala.
	var dolce := smoothstep(0.0, 1.0, vicinanza)
	var lontana := raggio_nella_vista_stella / (SFERA * apertura)
	var posto_lontano := Vector2(x_nella_vista_stella, POSTO_DELLA_STELLA.y)
	var scala := exp(log(lontana) * (1.0 - vicinanza))
	var quota := (scala - lontana) / (1.0 - lontana)
	return {"scala": scala,
		"centro": posto_lontano.lerp(POSTO_DEGLI_STRATI, quota) - Vector2(0.0, maxf(t - 1.0, 0.0) * CORSA),
		"inclinazione": deg_to_rad(INCLINAZIONE) * (1.0 - dolce),
		"giro": (deg_to_rad(GIRO) + oscillazione) * (1.0 - dolce),
		"spinta": CENTRO_DELLA_SFERA * apertura * (1.0 - dolce)}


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


## Il centro e il raggio della stella sul disegno: da lontano quelli della sfera, da vicino quelli dell'apertura.
## Servono al tocco (stella o gas), agli eventi e all'anello della Pulsazione.
static func centro_e_raggio(t: float, strati: int) -> Array:
	var p := parametri(t, strati)
	var apertura := raggio_dell_apertura(strati)
	var da_lontano := t < 0.5
	var centro := Vector3(0, 0, -CENTRO_DELLA_SFERA * apertura) if da_lontano else Vector3.ZERO
	var raggio := SFERA * apertura if da_lontano else apertura
	var q := proietta(centro, p)
	return [q["punto"], raggio * q["scala"]]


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
## (R-COS-1958). Scorrendo verso l'alto si entra negli strati.
func muovi(y: float) -> bool:
	if not _premuto:
		return false
	var corsa := _partenza_del_dito - y
	if not _trascina and absf(corsa) < SOGLIA:
		return false
	_trascina = true
	# Da sotto la vista strati si torna prima in cima (R-COS-1958): lo stesso trascinamento non porta alla stella. E
	# dalla stella un trascinamento lungo si ferma in cima agli strati: si scende oltre con un altro.
	posizione = clampf(_partenza + corsa / CORSA, 1.0 if _partenza > 1.0 else 0.0,
		massima() if _partenza >= 1.0 else 1.0)
	return true


## Il dito si alza. Vero se era un trascinamento: allora la camera va alla vista verso cui si stava andando, se il
## dito ha fatto almeno un quinto del percorso, altrimenti torna (R-COS-1957). Falso se era un tocco.
func lascia() -> bool:
	if not _premuto:
		return false
	_premuto = false
	if not _trascina:
		# Il dito aveva fermato la camera a meta strada: riparte verso dove andava. Scesa oltre gli strati resta li.
		if posizione <= 1.0:
			vai(destinazione)
		return false
	_trascina = false
	# Oltre la vista strati il dito fa scorrere, e dove si ferma resta.
	if posizione > 1.0 or _partenza > 1.0:
		destinazione = 1.0
		_trascorso = DURATA
		return true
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


## La posizione piu bassa: 1, la vista strati, piu quello che non sta nello schermo (R-COS-1958).
func massima() -> float:
	return 1.0 + oltre / CORSA


## Un giro di rotella: in giu va agli strati, e da li scende ancora se c'e da scendere; in su il contrario.
func rotella(in_giu: bool) -> void:
	var passo := 0.2
	if in_giu:
		if destinazione < 1.0:
			vai(1.0)
		elif posizione >= 1.0:
			posizione = minf(posizione + passo, massima())
	elif posizione > 1.0:
		posizione = maxf(posizione - passo, 1.0)
	else:
		vai(0.0)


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


## Il punto a meta dello strato i (1 il piu esterno), in alto: li sta la sua riga (R-COS-1995). Con i = 0 il posto
## dell'Accrescimento, il gas appena sopra l'apertura. "raggi": i bordi() di quel momento, per chi li ha gia e chiede
## il posto di ogni riga; vuoto, si contano qui.
static func posto_dello_strato(i: int, t: float, strati: int, raggi := PackedFloat32Array()) -> Vector2:
	var raggio := raggio_dell_apertura(strati) + 0.5 * altezza_dello_strato(strati)
	if i > 0:
		if raggi.is_empty():
			raggi = bordi(t, strati)
		raggio = (raggi[i - 1] + raggi[i]) / 2.0
	return proietta(Vector3(0, raggio, -maxi(i - 1, 0) * PASSO), parametri(t, strati))["punto"]


## La cima della cupola del cuore: nella vista stella ci sta il numero, che non segue l'oscillazione (R-COS-1995). La
## cupola cresce tutta insieme con il cuore, anche in quanto sporge.
static func cima_del_cuore(t: float, strati: int) -> Vector2:
	var sporge := SPORGENZA_DEL_CUORE * bordi(t, strati)[strati] / RAGGIO_DEL_CUORE
	return proietta(Vector3(0, 0, -strati * PASSO + sporge), parametri(t, strati))["punto"]


## Dove sta il numero del cuore: alto come la cima della cupola e al centro di come la cupola si vede, che e il centro
## della sua base. Con la stella girata la cima sta piu a destra, e il testo arrivava quasi al bordo (R-COS-2048).
static func posto_del_numero(t: float, strati: int) -> Vector2:
	var base_ := proietta(Vector3(0, 0, -strati * PASSO), parametri(t, strati))
	return Vector2(base_["punto"].x, cima_del_cuore(t, strati).y)


## I contorni, sul disegno, di cio che del cuore si vede con la stella girata di "di_lato" radianti a sinistra e a
## destra: il cerchio di base della cupola e il foro dello strato che gli sta davanti. Cio che sta dentro tutti resta
## sul cuore in ogni momento dell'oscillazione (R-COS-1994).
static func contorni_del_cuore(t: float, strati: int, di_lato: float) -> Array:
	var raggio := bordi(t, strati)[strati]
	var contorni := []
	for oscillazione_: float in [-di_lato, di_lato]:
		var p := parametri(t, strati, oscillazione_)
		for profondita: int in [strati, strati - 1]:
			var punti := PackedVector2Array()
			for i in 32:
				var a := TAU * i / 32.0
				punti.append(proietta(Vector3(cos(a) * raggio, sin(a) * raggio, -profondita * PASSO), p)["punto"])
			contorni.append(punti)
	return contorni


## Il cerchio del cuore sul disegno, [centro, raggio], dove il dito lo tiene premuto: da lontano attorno al numero; da
## vicino attorno al centro della cupola, che sbuca dal basso.
static func cuore_a_schermo(t: float, strati: int) -> Array:
	var p := parametri(t, strati)
	var centro := proietta(Vector3(0, 0, -strati * PASSO), p)
	var vicino := smoothstep(0.0, 1.0, clampf(t, 0.0, 1.0))
	return [posto_del_numero(t, strati).lerp(centro["punto"], vicino), bordi(t, strati)[strati] * float(centro["scala"])]
