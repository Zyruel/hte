class_name GrandeFreddoASchermo
extends Control
## Il momento del Grande Freddo (R-COS-425): lo schermo si spegne piano, senza tocco e senza reset, una volta sola. Poi,
## sul nero, la pagina dell'era oscura e la pagina finale (R-COS-488, R-COS-1266); quando il giocatore la chiude il
## Cosmo torna, con l'orologio fermo. Questo nodo tiene il tempo dello spegnimento, disegna il nero e l'ultimo lampo,
## e ferma il tocco; principale.gd spegne lo sfondo e la stella con i valori che gli da, e apre le due pagine.
##
## Come si spegne: scelta di design "C: luci in ordine", con il motivo "Fedele ai dati" (sessione 9b-16, pagina di
## prova mockup/hte_grande_freddo.html). Si spegne una cosa alla volta, nell'ordine delle tappe del finale: prima le
## galassie dello sfondo, che escono dall'orizzonte (R-COS-408); poi la stella diventa brace, con i colori di un corpo
## che si raffredda (R-COS-308); poi l'interfaccia si scioglie nel nero; al centro resta un punto, l'ultimo buco nero,
## che fa un lampo piccolo ed evapora (R-COS-413). Dura 15 secondi, scelta di design con il motivo "Si vedono le tappe".

## Mandato quando lo schermo e tutto nero: principale apre la pagina dell'era oscura.
signal spento
## Mandato quando il Cosmo e tornato del tutto: principale rimette lo sfondo e la stella.
signal tornato

## Quanto dura lo spegnimento, in secondi (scelta di design).
const DURATA := 15.0
## Quanto dura il ritorno del Cosmo dopo la pagina finale, in secondi.
const DURATA_DEL_RITORNO := 1.5
## I tratti dello spegnimento, come frazioni della durata: [inizio, fine]. Si sovrappongono un poco, perche le tappe
## nella linea delle decadi si susseguono senza pause.
const SFONDO := [0.0, 0.22]
const STELLA := [0.18, 0.5]
const NERO := [0.4, 0.72]
const ULTIMO_LAMPO := [0.72, 1.0]
## La strada dei colori di un corpo che si raffredda: dal bianco al giallo, all'arancio, al rosso cupo, al nero. La
## stella si moltiplica per questi colori (modulate), quindi il bianco la lascia com'e.
const COLORI_DEL_RAFFREDDAMENTO := [Color(1.0, 0.96, 0.88), Color(1.0, 0.81, 0.47), Color(1.0, 0.55, 0.24),
	Color(0.75, 0.2, 0.08), Color(0.27, 0.05, 0.02), Color(0.0, 0.0, 0.0)]

## Vero dal primo istante dello spegnimento alla fine del ritorno: intanto il tocco non arriva sotto.
var attivo := false
## Dove sta il centro della scena della stella, dove resta l'ultimo buco nero.
var centro := Vector2.ZERO
## Quanto e passato dello spegnimento, da 0 a 1; nel ritorno, quanto e tornato il Cosmo, da 0 a 1.
var t := 0.0
var _nel_ritorno := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


## Comincia lo spegnimento. "c" e il centro della scena della stella.
func comincia(c: Vector2) -> void:
	centro = c
	t = 0.0
	_nel_ritorno = false
	attivo = true
	visible = true
	# Il tocco si ferma qui: sotto ci sono la Run, la barra e le finestre (R-COS-425: senza tocco).
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


## Dopo la pagina finale il nero si apre e il Cosmo torna.
func torna() -> void:
	_nel_ritorno = true
	t = 0.0


## Il Grande Freddo e passato: niente nero, niente blocco del tocco (anche quando la partita cambia, per le prove).
func spegni_il_momento() -> void:
	attivo = false
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if not attivo:
		return
	if _nel_ritorno:
		t = minf(t + delta / DURATA_DEL_RITORNO, 1.0)
		if t >= 1.0:
			spegni_il_momento()
			tornato.emit()
		queue_redraw()
		return
	if t >= 1.0:
		return
	t = minf(t + delta / DURATA, 1.0)
	queue_redraw()
	if t >= 1.0:
		spento.emit()


## Quanto di un tratto [inizio, fine] e passato, da 0 a 1.
static func tratto(x: float, fasce: Array) -> float:
	return clampf((x - float(fasce[0])) / (float(fasce[1]) - float(fasce[0])), 0.0, 1.0)


## Quanto si vede lo sfondo delle galassie, da 1 a 0. Nel ritorno il Cosmo e gia com'era, sotto il nero che si apre.
func luce_dello_sfondo() -> float:
	return 1.0 if _nel_ritorno else 1.0 - tratto(t, SFONDO)


## Il colore che moltiplica la stella: la strada del raffreddamento, dal giallo in poi.
func colore_della_stella() -> Color:
	if _nel_ritorno:
		return Color.WHITE
	return colore_del_raffreddamento(0.15 + tratto(t, STELLA) * 0.85)


static func colore_del_raffreddamento(x: float) -> Color:
	var n := COLORI_DEL_RAFFREDDAMENTO.size() - 1
	var pos := clampf(x, 0.0, 1.0) * n
	var i := mini(int(pos), n - 1)
	return (COLORI_DEL_RAFFREDDAMENTO[i] as Color).lerp(COLORI_DEL_RAFFREDDAMENTO[i + 1], pos - i)


## Quanto e nero lo schermo sopra tutto, da 0 a 1. Nel ritorno scende piano.
func nero() -> float:
	if _nel_ritorno:
		return 1.0 - ease(t, 0.6)
	return ease(tratto(t, NERO), 0.6)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, nero()))
	if _nel_ritorno:
		return
	# L'ultimo buco nero: un punto che compare, fa un lampo piccolo ed evapora.
	var b := tratto(t, ULTIMO_LAMPO)
	if b <= 0.0:
		return
	var luce: float
	var raggio: float
	if b < 0.75:
		luce = minf(1.0, b * 4.0) * 0.55
		raggio = 3.0
	elif b < 0.85:
		luce = 1.0
		raggio = 3.0 + (b - 0.75) * 90.0
	else:
		luce = maxf(0.0, 1.0 - (b - 0.85) / 0.15)
		raggio = 12.0 * luce
	if luce <= 0.0:
		return
	var bianco_freddo := Color(0.86, 0.9, 1.0)
	# Un alone largo e tenue, poi il punto: un lampo, non una stella.
	draw_circle(centro, raggio * 3.0, Color(bianco_freddo, 0.18 * luce))
	draw_circle(centro, raggio, Color(bianco_freddo, luce))
