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
## (R-COS-851, R-GEN-320). Sta sotto la stella, che ha il fondo trasparente.
##
## Dove sta un resto lo decide un generatore di numeri a caso con un seme fisso, il numero del resto:
## cosi ogni resto ha il suo posto, sempre lo stesso, anche dopo aver chiuso il gioco.

## La pendenza della fascia, in radianti: sale verso destra.
const PENDENZA := -0.35
## Il rigonfiamento del Centro sta sulla fascia, a sinistra della stella: le frazioni della larghezza
## e dell altezza della scena.
const CENTRO_X := 0.12
## E in alto: la fascia passa sopra la stella, che non la copre tutta.
const CENTRO_Y := 0.42
## Le misure del disegno di un resto nuovo e quanto si rimpicciolisce a ogni reset dopo il suo.
const MISURA_NUOVA := 7.0
const MISURA_MINIMA := 2.0
const RIMPICCIOLISCE := 0.97
## La nana bianca si raffredda (R-COS-969): nasce a 100.000 K e scende fino a
## 4000 K, come le nane bianche piu fredde vicine al Sole, nello stesso tempo in cui il punto arriva alla
## misura minima. I colori sono quelli dei modelli ad atmosfera di idrogeno (F-COS-1219):
## coppie temperatura in kelvin e colore, dalla piu calda alla piu fredda.
const NANA_NASCE_A := 100000.0
const NANA_FINISCE_A := 4000.0
const COLORI_DELLA_NANA := [
	[100000.0, "#98B4FF"], [40000.0, "#9CB8FF"], [20000.0, "#A8C5FF"], [15000.0, "#B1CDFF"],
	[10000.0, "#C9DAFF"], [8000.0, "#DBE3FF"], [7000.0, "#EAECFF"], [6000.0, "#FFF7FA"],
	[5000.0, "#FFE6C3"], [4000.0, "#FFCF8B"],
]
const C_NEUTRONI := Color("#cfe3ff")
const C_FASCIO := Color(0.75, 0.86, 1.0, 0.55)
const C_ANELLO := Color("#ffb04f")
const C_OMBRA_DEL_BUCO := Color("#05070d")

## I colori della luce (R-COS-1310), dalle galassie a spirale fotografate (F-COS-1362) e dal colore della
## Galassia (F-COS-1368): il giallo delle stelle vecchie, il bianco caldo della Galassia, l'azzurro delle stelle
## giovani e il rosa delle loro nubi, il nero della polvere. Licenza: i colori delle foto sono elaborati.
const C_STELLE_VECCHIE := Color("#ffd58a")
const C_BIANCO_DELLA_GALASSIA := Color("#ffe6c8")
const C_STELLE_GIOVANI := Color("#aacdff")
const C_NUBI_ROSA := Color("#ff8fb0")
const C_POLVERE := Color("#070a14")
const C_BOLLE := Color("#ff8f6b")
const C_LONTANE := Color("#ff9f8a")
## Le Nubi di Magellano (R-COS-1321): dove stanno, in frazioni della scena, in basso a destra, ben sotto la fascia e
## lontane dal Centro, che sta a sinistra; e la luce rossa dell'idrogeno della Nebulosa Tarantola (F-COS-1377).
const NUBE_GRANDE := Vector2(0.84, 0.8)
const NUBE_PICCOLA := Vector2(0.7, 0.9)
const C_TARANTOLA := Color("#ff6f7d")
## Gli strati di una luce sfumata: piu sono, piu il bordo e morbido. L'immagine e ferma (R-COS-851), quindi
## costano solo quando si ridisegna.
const STRATI_DELLA_LUCE := 8

## I resti disegnati, nell'ordine: si ridisegna solo se cambiano.
var _resti: Array = []
## Le voci dell'album Galassia arrivate, che accendono la luce: si ridisegna solo se cambiano.
var _voci: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


## I resti da disegnare, dal primo all'ultimo reset. Ridisegna solo se ne e arrivato uno.
func mostra(resti: Array, voci: Array = []) -> void:
	if resti == _resti and voci == _voci:
		return
	_resti = resti.duplicate()
	_voci = voci.duplicate()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Stella.FONDO)
	if size.x <= 0.0 or size.y <= 0.0:
		return
	_disegna_la_luce()
	var n := _resti.size()
	for i in n:
		var eta := n - 1 - i
		var misura := maxf(MISURA_NUOVA * pow(RIMPICCIOLISCE, eta), MISURA_MINIMA)
		var punto := _posto(i, _resti[i])
		_disegna_resto(_resti[i], punto, misura, i)
	# L'ultimo resto arrivato ha un segno attorno, durante la run dopo il suo reset (R-COS-849).
	if n > 0:
		draw_arc(_posto(n - 1, _resti[n - 1]), MISURA_NUOVA * 2.8, 0.0, TAU, 32, Color(Stile.C_SECONDO, 0.8), 2.0)


## Il posto fisso del resto numero "i", nella parte della galassia che la sua classe nutre (R-COS-274).
func _posto(i: int, resto: String) -> Vector2:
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
	var kelvin := NANA_NASCE_A * pow(NANA_FINISCE_A / NANA_NASCE_A, quanto)
	for k in range(1, COLORI_DELLA_NANA.size()):
		var caldo: Array = COLORI_DELLA_NANA[k - 1]
		var freddo: Array = COLORI_DELLA_NANA[k]
		if kelvin >= freddo[0]:
			var t := log(caldo[0] / kelvin) / log(caldo[0] / freddo[0])
			return Color(caldo[1]).lerp(Color(freddo[1]), t)
	return Color(COLORI_DELLA_NANA[-1][1])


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
