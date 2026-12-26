class_name SfondoGalassia
extends Control
## Lo sfondo della Run: le stelle chiuse (R-COS-815). Dopo ogni reset il resto della stella entra nello
## sfondo e ci resta per sempre (R-COS-849), al suo posto nella galassia vista da dentro: una fascia di
## traverso nella scena, come la Via Lattea nel cielo (R-COS-847). I resti del Disco stanno lungo la
## fascia, quelli di Ammassi e alone sparsi sopra e sotto, quelli del Centro in un rigonfiamento su un
## lato, dove la stella non lo copre. Prima del capitolo 4 si vedono solo i resti: la luce della fascia
## arriva con l'album Galassia (R-COS-850): ogni voce che si vede accende il suo pezzo, con la prima copia
## (R-COS-1310, scelta di design), sotto i resti.
##
## E un'immagine ferma: si ridisegna solo quando arriva un resto o cambia la misura della scena
## (R-COS-851, R-GEN-320). Sta sotto la stella, che ha il fondo trasparente, e non si muove con la camera: la vista
## strati mostra la stessa fascia (R-COS-1983). Si muove solo il resto nuovo, che al reset vola dal cuore al suo posto
## (R-COS-1984).
##
## Dove sta un resto lo decide un generatore di numeri a caso con un seme fisso, il numero del resto:
## cosi ogni resto ha il suo posto, sempre lo stesso, anche dopo aver chiuso il gioco.

## La pendenza della fascia, in radianti: sale verso destra.
const PENDENZA := -0.35
## Il rigonfiamento del Centro sta sulla fascia, a sinistra: le frazioni della larghezza e dell'altezza della scena. La
## fascia passa sopra la stella, e sale da (86, 428) sul disegno di 720 x 1600 (R-COS-1982).
const CENTRO_X := 86.0 / 720.0
const CENTRO_Y := 428.0 / 1508.0
## Dove un resto puo stare, in punti del disegno: dentro i lati, sotto l'intestazione, sopra le scorte e fuori dalla
## stella vista da lontano (R-COS-1982).
const BORDO_DEI_RESTI := 16.0
const SOTTO_L_INTESTAZIONE := 130.0
const SOPRA_LE_SCORTE := 240.0
const FUORI_DALLA_STELLA := 22.0
## Quanto dura il volo del resto nuovo dal cuore al suo posto, in secondi (R-COS-1984).
const DURATA_DEL_VOLO := 1.4
## Le misure del disegno di un resto nuovo e quanto si rimpicciolisce a ogni reset dopo il suo.
const MISURA_NUOVA := 7.0
const MISURA_MINIMA := 2.0
const RIMPICCIOLISCE := 0.97
## La nana bianca si raffredda (R-COS-969): nasce a 100.000 K e scende fino a
## 4000 K, come le nane bianche piu fredde vicine al Sole, nello stesso tempo in cui il punto arriva alla
## misura minima. Il colore a ogni temperatura lo da la tabella di colori_degli_oggetti.gd.
const NANA_NASCE_A := 100000.0
const NANA_FINISCE_A := 4000.0
const C_NEUTRONI := ColoriDegliOggetti.STELLA_DI_NEUTRONI
const C_FASCIO := Color(ColoriDegliOggetti.FASCIO_DELLA_PULSAR, 0.55)
const C_ANELLO := ColoriDegliOggetti.ANELLO_DEL_BUCO_NERO
const C_OMBRA_DEL_BUCO := ColoriDegliOggetti.BUCO_NERO

## I colori della luce (R-COS-1310), dalle galassie a spirale fotografate (F-COS-1362) e dal colore della
## Galassia (F-COS-1368): il giallo delle stelle vecchie, il bianco caldo della Galassia, l'azzurro delle stelle
## giovani e il rosa delle loro nubi, il nero della polvere. Licenza: i colori delle foto sono elaborati.
const C_STELLE_VECCHIE := ColoriDegliOggetti.STELLE_VECCHIE
const C_BIANCO_DELLA_GALASSIA := ColoriDegliOggetti.BIANCO_DELLA_GALASSIA
const C_STELLE_GIOVANI := ColoriDegliOggetti.STELLE_GIOVANI
const C_NUBI_ROSA := ColoriDegliOggetti.NUBI_ROSA
const C_POLVERE := ColoriDegliOggetti.POLVERE_NELLO_SFONDO
const C_BOLLE := ColoriDegliOggetti.BOLLE_DI_FERMI
const C_LONTANE := ColoriDegliOggetti.GALASSIE_LONTANE
## Le Nubi di Magellano (R-COS-1321): dove stanno, in frazioni della scena, in basso a destra, ben sotto la fascia e
## lontane dal Centro, che sta a sinistra; e la luce rossa dell'idrogeno della Nebulosa Tarantola (F-COS-1377).
const NUBE_GRANDE := Vector2(0.84, 0.8)
const NUBE_PICCOLA := Vector2(0.7, 0.9)
const C_TARANTOLA := ColoriDegliOggetti.TARANTOLA
## Gli strati di una luce sfumata: piu sono, piu il bordo e morbido. L'immagine e ferma (R-COS-851), quindi
## costano solo quando si ridisegna.
const STRATI_DELLA_LUCE := 8

## I resti disegnati, nell'ordine: si ridisegna solo se cambiano.
var _resti: Array = []
## Le voci dell'album Galassia arrivate, che accendono la luce: si ridisegna solo se cambiano.
var _voci: Array = []
## Il volo del resto nuovo: quanto e passato, o DURATA_DEL_VOLO se non vola niente. Con "coperto" (una finestra sopra
## la scena) il volo aspetta, perche si veda.
var coperto := false
## Dove il cielo si spegne, in punti del nodo, e quanto (da 0 a 1): nella vista strati li stanno le scritte
## dell'Accrescimento, e i resti non ci passano dietro (R-COS-2047).
var _spento_da := 0.0
var _spento_quanto := 0.0
## Il cielo spento attorno a un punto dello schermo, durante la fine della run (R-COS-2067): un'ellisse spenta fino ai
## raggi "dentro" e sfumata fino ai raggi "fuori", e quanto (0 acceso).
var _buio_centro := Vector2.ZERO
var _buio_dentro := Vector2.ZERO
var _buio_fuori := Vector2.ZERO
var _buio_quanto := 0.0
var _volato := DURATA_DEL_VOLO
var _mai_mostrato := true
## Da dove parte il volo, in punti dello schermo: il cuore della stella, o dove il resto sta nella pagina della fine.
var _da_dove := Vector2.INF
## La pagina della fine disegna lei il resto nuovo, in grande (R-COS-2025): qui non si vede finche non parte.
var _nascosto := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


## I resti da disegnare, dal primo all'ultimo reset. Ridisegna solo se ne e arrivato uno.
func mostra(resti: Array, voci: Array = []) -> void:
	if resti == _resti and voci == _voci and not _mai_mostrato:
		return
	# Il primo disegno (il gioco che si apre) non fa volare niente: vola solo il resto di un reset.
	if not _mai_mostrato and resti.size() > _resti.size() \
			and not RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE):
		_volato = 0.0
		_da_dove = Vector2.INF
	_mai_mostrato = false
	_resti = resti.duplicate()
	_voci = voci.duplicate()
	queue_redraw()


## L'ultimo resto non si disegna finche la pagina della fine lo tiene al centro.
func nascondi_il_nuovo(si: bool) -> void:
	if si == _nascosto:
		return
	_nascosto = si
	queue_redraw()


## L'ultimo resto parte da "da" (in punti dello schermo) e va al suo posto (R-COS-2045).
func fai_volare(da: Vector2) -> void:
	nascondi_il_nuovo(false)
	if RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE):
		return
	_da_dove = da
	_volato = 0.0
	queue_redraw()


## Il cielo si spegne da "da" in giu, con forza "quanto" (la camera che entra negli strati).
func spegni_sotto(da: float, quanto: float) -> void:
	if is_equal_approx(da, _spento_da) and is_equal_approx(quanto, _spento_quanto):
		return
	_spento_da = da
	_spento_quanto = quanto
	queue_redraw()


## Il cielo si spegne attorno a "centro", in punti dello schermo, con forza "quanto": il guadagno e le scritte della fine
## della run non hanno resti dietro (R-COS-2067). Il resto nuovo in volo resta acceso.
func spegni_attorno(centro: Vector2, dentro: Vector2, fuori: Vector2, quanto: float) -> void:
	if (centro == _buio_centro and dentro == _buio_dentro and fuori == _buio_fuori
			and is_equal_approx(quanto, _buio_quanto)):
		return
	_buio_centro = centro
	_buio_dentro = dentro
	_buio_fuori = fuori
	_buio_quanto = quanto
	queue_redraw()


## Vero mentre il resto nuovo e in volo.
func in_volo() -> bool:
	return _volato < DURATA_DEL_VOLO and not _resti.is_empty()


func _process(delta: float) -> void:
	if in_volo() and not coperto and not _nascosto and is_visible_in_tree():
		_volato = minf(_volato + delta, DURATA_DEL_VOLO)
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Stella.FONDO)
	if size.x <= 0.0 or size.y <= 0.0:
		return
	_disegna_la_luce()
	var n := _resti.size()
	for i in n:
		if i == n - 1 and (_nascosto or in_volo()):
			continue
		var misura := maxf(MISURA_NUOVA * pow(RIMPICCIOLISCE, n - 1 - i), MISURA_MINIMA)
		_disegna_resto(_resti[i], _posto(i, _resti[i]), misura, i)
	# L'ultimo resto arrivato ha un segno attorno, durante la run dopo il suo reset (R-COS-849).
	if n > 0 and not in_volo() and not _nascosto:
		draw_arc(_posto(n - 1, _resti[n - 1]), MISURA_NUOVA * 2.8, 0.0, TAU, 32, Color(Stile.C_SECONDO, 0.8), 2.0)
	_disegna_il_buio_attorno()
	# Il resto in volo sta sopra il buio: parte dal centro, dove il cielo e spento.
	if n > 0 and not _nascosto and in_volo():
		# Parte dal cuore, dove sta il numero della stella, e rallenta arrivando.
		var su := size.x / CameraDellaStella.LARGHEZZA
		var da := _da_dove if _da_dove.is_finite() else CameraDellaStella.POSTO_DELLA_STELLA * su
		var cuore := da - Vector2(0.0, position.y)
		var q := 1.0 - pow(1.0 - _volato / DURATA_DEL_VOLO, 3.0)
		var punto := cuore.lerp(_posto(n - 1, _resti[n - 1]), q)
		_disegna_resto(_resti[n - 1], punto, lerpf(MISURA_NUOVA * 2.5, MISURA_NUOVA, q), n - 1)
	_disegna_lo_spegnimento()


## Il fondo che torna sopra cio che il cielo ha disegnato, sfumato in alto.
func _disegna_lo_spegnimento() -> void:
	if _spento_quanto <= 0.0 or _spento_da >= size.y:
		return
	var pieno := Color(Stella.FONDO, _spento_quanto)
	var vuoto := Color(Stella.FONDO, 0.0)
	var sfuma := _spento_da - 60.0
	draw_polygon(PackedVector2Array([Vector2(0, sfuma), Vector2(size.x, sfuma), Vector2(size.x, _spento_da),
		Vector2(0, _spento_da)]), PackedColorArray([vuoto, vuoto, pieno, pieno]))
	draw_rect(Rect2(0, _spento_da, size.x, size.y - _spento_da), pieno)


## Il fondo che torna sopra il cielo attorno a un punto: pieno dentro la prima ellisse, sfumato fino alla seconda.
func _disegna_il_buio_attorno() -> void:
	if _buio_quanto <= 0.0:
		return
	var c := _buio_centro - position
	var pieno := Color(Stella.FONDO, _buio_quanto)
	var vuoto := Color(Stella.FONDO, 0.0)
	var dentro := PackedVector2Array()
	var fuori := PackedVector2Array()
	for i in 48:
		var verso := Vector2.from_angle(TAU * i / 48.0)
		dentro.append(c + verso * _buio_dentro)
		fuori.append(c + verso * _buio_fuori)
	draw_colored_polygon(dentro, pieno)
	for i in 48:
		var j := (i + 1) % 48
		draw_polygon(PackedVector2Array([dentro[i], dentro[j], fuori[j], fuori[i]]),
			PackedColorArray([pieno, pieno, vuoto, vuoto]))


## Il posto fisso del resto numero "i": nella parte della galassia che la sua classe nutre (R-COS-274), dentro la parte
## libera della scena.
func _posto(i: int, resto: String) -> Vector2:
	return _al_suo_posto(_posto_nella_galassia(i, resto))


## Porta un punto della galassia dentro la parte libera: cio che esce dai lati rimbalza indietro lungo la fascia, cio che
## esce in alto o in basso rimbalza dentro, e cio che cadrebbe dietro la stella si sposta appena fuori dal suo bordo
## (R-COS-1982). Il posto non dipende dalla camera ne dal compagno.
func _al_suo_posto(p: Vector2) -> Vector2:
	var su := size.x / CameraDellaStella.LARGHEZZA
	var lato := BORDO_DEI_RESTI * su
	var x := pingpong(p.x - lato, maxf(size.x - 2.0 * lato, 1.0)) + lato
	var sopra := SOTTO_L_INTESTAZIONE * su
	var y := p.y + (x - p.x) * tan(PENDENZA)
	y = pingpong(y - sopra, maxf(size.y - SOPRA_LE_SCORTE * su - sopra, 1.0)) + sopra
	var stella := CameraDellaStella.POSTO_DELLA_STELLA * su - Vector2(0.0, position.y)
	var raggio := (CameraDellaStella.RAGGIO_DELLA_SFERA_A_SCHERMO + FUORI_DALLA_STELLA) * su
	var da := Vector2(x, y) - stella
	if da.length() < raggio:
		return stella + (da.normalized() if da.length() > 1.0 else Vector2.UP) * raggio
	return Vector2(x, y)


func _posto_nella_galassia(i: int, resto: String) -> Vector2:
	var caso := RandomNumberGenerator.new()
	caso.seed = 7919 * (i + 1) + resto.length()
	var centro := Vector2(size.x * CENTRO_X, size.y * CENTRO_Y)
	var lungo := Vector2(cos(PENDENZA), sin(PENDENZA))
	var traverso := Vector2(-lungo.y, lungo.x)
	match resto:
		"buco nero":
			# Il Centro: stretti attorno al rigonfiamento.
			return centro + lungo * caso.randfn(0.0, size.x * 0.04) + traverso * caso.randfn(0.0, size.y * 0.03)
		"nana bianca":
			# Ammassi e alone: sparsi sopra e sotto la fascia, attorno al centro.
			var a := caso.randf() * TAU
			var r := sqrt(caso.randf())
			return centro + Vector2(cos(a) * size.x * 0.85 * r, sin(a) * size.y * 0.55 * r)
		_:
			# Il Disco: lungo la fascia, piu fitti vicino al centro; le pulsar ricevono una spinta alla
			# nascita e alcune si allontanano dal piano (F-COS-744, F-COS-745).
			var lungo_la_fascia := caso.randfn(0.0, size.x * 0.5)
			lungo_la_fascia = absf(lungo_la_fascia) * (1.0 if caso.randf() < 0.8 else -0.3)
			var fuori := caso.randfn(0.0, size.y * (0.03 if caso.randf() < 0.75 else 0.09))
			return centro + lungo * lungo_la_fascia + traverso * fuori


## Il disegno di un resto (R-COS-848): la nana bianca un punto chiaro e caldo, del colore della sua
## temperatura; la stella di neutroni un punto con i due fasci del faro, fermi; il buco nero un'ombra
## nera con un anello di luce, piu forte da un lato.
func _disegna_resto(resto: String, p: Vector2, m: float, i: int) -> void:
	match resto:
		"nana bianca":
			var colore := colore_della_nana(m)
			draw_circle(p, m * 2.0, Color(colore, 0.12))
			draw_circle(p, m * 0.8, colore)
		"buco nero":
			draw_arc(p, m * 1.25, 0.0, TAU, 24, Color(C_ANELLO, 0.45), maxf(m * 0.35, 1.0))
			# Il lato piu brillante dell'anello: la luce del gas che viene verso di noi.
			draw_arc(p, m * 1.25, PI * 0.6, PI * 1.4, 12, C_ANELLO, maxf(m * 0.4, 1.0))
			draw_circle(p, m, C_OMBRA_DEL_BUCO)
		_:
			# I fasci si vedono finche il resto non e diventato un punto.
			if m > 2.5:
				var a := float(i) * 2.399
				var v := Vector2(cos(a), sin(a)) * m * 3.2
				draw_line(p - v, p + v, C_FASCIO, maxf(m * 0.3, 1.0))
			draw_circle(p, m * 0.6, C_NEUTRONI)


## Il colore della nana bianca disegnata con la misura "m". La misura scende a ogni reset (R-COS-849), e
## la temperatura con lei: alla misura nuova 100.000 K, alla misura minima 4000 K, in mezzo in scala
## logaritmica, cosi ogni reset toglie la stessa parte di temperatura. Il colore si legge tra le due
## temperature della tabella piu vicine, anche qui in scala logaritmica.
## Licenza (R-COS-969): un reset non e tempo cosmico; quanto in fretta si raffredda lo sceglie il gioco.
static func colore_della_nana(m: float) -> Color:
	var quanto := log(MISURA_NUOVA / clampf(m, MISURA_MINIMA, MISURA_NUOVA)) / log(MISURA_NUOVA / MISURA_MINIMA)
	return ColoriDegliOggetti.colore_della_temperatura(NANA_NASCE_A * pow(NANA_FINISCE_A / NANA_NASCE_A, quanto))


# ---------- la luce della galassia (R-COS-1310) ----------

## La luce delle voci arrivate, sotto i resti. Si disegna nel sistema della fascia: x lungo la fascia, y di
## traverso, con lo zero nel rigonfiamento del Centro. Ogni pezzo ha il suo seme fisso: resta sempre uguale.
func _disegna_la_luce() -> void:
	if _voci.is_empty():
		return
	var centro := Vector2(size.x * CENTRO_X, size.y * CENTRO_Y)
	# La fascia passa da parte a parte: lunga tre volte la diagonale, perche il suo zero sta nel Centro, a sinistra.
	var lungo := size.length() * 3.0
	var h := size.y
	draw_set_transform(centro, PENDENZA, Vector2.ONE)
	if _ha("Disco spesso"):
		_fascia(lungo, h * 0.16, C_STELLE_VECCHIE, 0.1)
	if _ha("Disco sottile"):
		_fascia(lungo, h * 0.045, C_BIANCO_DELLA_GALASSIA, 0.24)
	if _ha("Barra centrale"):
		_ovale(Vector2.ZERO, Vector2(size.x * 0.16, h * 0.07), C_STELLE_VECCHIE, 0.4)
	if _ha("Bolle di Fermi"):
		# Due lobi sopra e sotto il Centro, di traverso alla fascia (F-COS-151); l'occhio non li vede (Licenza).
		for verso in [-1.0, 1.0]:
			var c := Vector2(0, verso * h * 0.1)
			_ovale(c, Vector2(size.x * 0.07, h * 0.09), C_BOLLE, 0.08)
			draw_set_transform(centro + c.rotated(PENDENZA), PENDENZA, Vector2(size.x * 0.07, h * 0.09) / (h * 0.09))
			draw_arc(Vector2.ZERO, h * 0.09, 0.0, TAU, 48, Color(C_BOLLE, 0.3), 1.5)
			draw_set_transform(centro, PENDENZA, Vector2.ONE)
	if _ha("Bracci a spirale"):
		# Nodi azzurri di stelle giovani lungo la fascia, con qualche nube rosa (F-COS-1362).
		var caso := _caso(11)
		for i in 9:
			var p := Vector2(caso.randf_range(-lungo * 0.15, lungo * 0.6), caso.randfn(0.0, h * 0.012))
			_ovale(p, Vector2(size.x * 0.06, h * 0.018), C_STELLE_GIOVANI if i % 3 != 2 else C_NUBI_ROSA, 0.35)
	if _ha("Nube molecolare"):
		# Strisce scure di polvere lungo il mezzo della fascia, come la Grande Fenditura (F-COS-1361).
		var caso := _caso(3)
		for i in 26:
			var p := Vector2(caso.randf_range(-lungo * 0.2, lungo * 0.7), caso.randfn(0.0, h * 0.008))
			var r := Vector2(caso.randf_range(size.x * 0.015, size.x * 0.06), caso.randf_range(h * 0.003, h * 0.009))
			_ovale(p, r, C_POLVERE, 0.7)
	if _ha("Ammasso aperto"):
		# Grappoli di stelle giovani lungo la fascia (F-COS-1364).
		var caso := _caso(13)
		for i in 6:
			var c := Vector2(caso.randf_range(-lungo * 0.1, lungo * 0.6), caso.randfn(0.0, h * 0.02))
			for j in 7:
				draw_circle(c + Vector2(caso.randfn(0.0, 5.0), caso.randfn(0.0, 3.5)), 1.4, Color(C_STELLE_GIOVANI, 0.95))
	if _ha("Stelle di Popolazione I"):
		var caso := _caso(17)
		for i in 40:
			draw_circle(Vector2(caso.randf_range(-lungo * 0.2, lungo * 0.7), caso.randfn(0.0, h * 0.02)), 1.2,
				Color(C_STELLE_GIOVANI, 0.8))
	if _ha("Stelle di Popolazione II"):
		var caso := _caso(19)
		for i in 30:
			var lato := 1.0 if caso.randf() < 0.5 else -1.0
			draw_circle(Vector2(caso.randf_range(-lungo * 0.15, lungo * 0.5), lato * caso.randf_range(h * 0.06, h * 0.4)),
				1.1, Color(C_STELLE_VECCHIE, 0.75))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _ha("Ammasso globulare"):
		# Punti tondi e sfumati attorno al Centro, quasi a sfera, piu fitti verso il Centro (F-COS-1364, F-COS-1365).
		var caso := _caso(5)
		for i in 12:
			var a := caso.randf() * TAU
			var r := pow(caso.randf(), 1.6)
			var p := centro + Vector2(cos(a) * size.x * 0.8 * r, sin(a) * h * 0.5 * r)
			draw_circle(p, 5.0, Color(C_BIANCO_DELLA_GALASSIA, 0.18))
			draw_circle(p, 2.0, Color(C_BIANCO_DELLA_GALASSIA, 0.9))
	if _ha("Prime galassie"):
		# Macchioline lontane, piccole, deboli e rossastre (F-COS-1366, F-COS-1367); l'occhio non le vede (Licenza).
		var caso := _caso(9)
		for i in 10:
			var p := Vector2(caso.randf() * size.x, caso.randf() * h)
			draw_set_transform(p, caso.randf() * PI, Vector2(1.0, 0.45))
			draw_circle(Vector2.ZERO, caso.randf_range(3.0, 5.0), Color(C_LONTANE, 0.5))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _ha("Galassia nana satellite"):
		# Le due Nubi di Magellano (R-COS-1321): due macchie chiare e sfumate ben sotto la fascia, lontane dal Centro
		# (F-COS-1375, F-COS-1376); la piu grande con un punto rosso, la Nebulosa Tarantola (F-COS-1377). Quanto sono
		# grandi lo sceglie il gioco (Licenza). Le altre voci del banco e dell'evento del capitolo 4 non si vedono.
		var grande := Vector2(size.x * NUBE_GRANDE.x, h * NUBE_GRANDE.y)
		var piccola := Vector2(size.x * NUBE_PICCOLA.x, h * NUBE_PICCOLA.y)
		draw_set_transform(grande, -0.4, Vector2.ONE)
		_ovale(Vector2.ZERO, Vector2(size.x * 0.06, size.x * 0.035), C_BIANCO_DELLA_GALASSIA, 0.32)
		draw_circle(Vector2(size.x * 0.018, -size.x * 0.006), 2.2, Color(C_TARANTOLA, 0.9))
		draw_set_transform(piccola, -0.2, Vector2.ONE)
		_ovale(Vector2.ZERO, Vector2(size.x * 0.035, size.x * 0.022), C_BIANCO_DELLA_GALASSIA, 0.26)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _ha(voce: String) -> bool:
	return voce in _voci


func _caso(seme: int) -> RandomNumberGenerator:
	var c := RandomNumberGenerator.new()
	c.seed = 104729 * seme
	return c


## Una fascia lunga "lungo", alta 2 x "alta", sfumata verso i bordi con STRATI_DELLA_LUCE strati uno sull'altro.
func _fascia(lungo: float, alta: float, colore: Color, alfa: float) -> void:
	for k in STRATI_DELLA_LUCE:
		var parte := 1.0 - float(k) / STRATI_DELLA_LUCE
		draw_rect(Rect2(-lungo / 2.0, -alta * parte, lungo, 2.0 * alta * parte), Color(colore, alfa / STRATI_DELLA_LUCE * 2.0))


## Un ovale sfumato con i raggi "r", con STRATI_DELLA_LUCE strati, nel sistema di disegno di adesso.
func _ovale(c: Vector2, r: Vector2, colore: Color, alfa: float) -> void:
	for k in STRATI_DELLA_LUCE:
		var parte := 1.0 - float(k) / STRATI_DELLA_LUCE
		var punti := PackedVector2Array()
		for j in 24:
			var a := TAU * j / 24.0
			punti.append(c + Vector2(cos(a) * r.x * parte, sin(a) * r.y * parte))
		draw_colored_polygon(punti, Color(colore, alfa / STRATI_DELLA_LUCE * 2.0))
