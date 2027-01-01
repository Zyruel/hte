class_name ArcoDellaTemperatura
extends Control
## La temperatura del nucleo nell'innesco: un arco attorno alla nube, aperto in basso, che si riempie di arancio come il
## calore fino all'accensione, e sotto il numero e la frase (R-COS-2053). Senza lastra, e non prende il tocco: il dito
## comprime la nube anche passandoci sopra. Legge quanto gli si dice, senza fare conti (R-GEN-327).

## Quanto e grosso l'arco, e quanto sta fuori dalla nube piu grande, in punti del gioco.
const SPESSORE := 12.0
const FUORI_DALLA_NUBE := 28.0
## L'arco, in gradi: comincia in basso a sinistra, passa in cima e finisce in basso a destra (Godot: 0 a destra, i gradi
## crescono in senso orario).
const DA := 125.0
const FINO_A := 415.0
## La nube piu grande, in parte del raggio della stella: la sua sfera e piu piccola di quella e all'inizio e ingrandita.
const NUBE_PIU_GRANDE := Stella.RAGGIO_DELLA_NUBE * Stella.NUBE_ALL_INIZIO / Stella.RAGGIO_DELLA_STELLA

## Quanti secondi ci mette a svanire quando la stella si accende (R-COS-2412).
const SPEGNIMENTO := 0.35

var _quota := 0.0
var _si_spegne := false
var _centro := Vector2.ZERO
var _raggio := 0.0
## Quanto spazio prende in basso la fila dei bottoni, che il testo non copre.
var _fondo_occupato := 0.0
var _testi := VBoxContainer.new()
var _valore: Label


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_testi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_testi.add_theme_constant_override("separation", Stile.SPAZIO_NEI_TESTI_DELLA_TEMPERATURA)
	var nome := _riga("Temperatura del nucleo", "TestoPiccolo")
	nome.add_theme_color_override("font_color", Stile.C_SPENTO)
	_valore = _riga("", "Testo")
	var frase := _riga("Tocca o tieni premuta la nube per comprimerla", "TestoPiccolo")
	frase.add_theme_color_override("font_color", Stile.C_SPENTO)
	add_child(_testi)
	resized.connect(_disponi)
	visibility_changed.connect(_disponi)
	# Le righe vanno a capo: la loro altezza si sa solo quando hanno la loro larghezza, un momento dopo. Allora si
	# rimette a posto il testo.
	_testi.minimum_size_changed.connect(_disponi, CONNECT_DEFERRED)


func _riga(scritta: String, variante: String) -> Label:
	var l := Label.new()
	l.text = scritta
	l.theme_type_variation = variante
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_testi.add_child(l)
	return l


## La stella si e accesa: l'arco pieno svanisce mentre la nube si stringe. "scritta" e la temperatura
## raggiunta. Senza "con_i_testi" le scritte se ne vanno
## subito: nella run del Sole al loro posto ci sono gia le scorte.
func spegniti(scritta: String, con_i_testi: bool) -> void:
	mostra(1.0, scritta)
	_testi.visible = con_i_testi
	_si_spegne = true
	var svanisce := create_tween()
	svanisce.tween_property(self, "modulate:a", 0.0, SPEGNIMENTO)
	svanisce.tween_callback(func():
		_si_spegne = false
		visible = false
		_testi.visible = true
		modulate.a = 1.0)


## Vero mentre svanisce: allora resta a schermo e non cambia posto.
func si_spegne() -> bool:
	return _si_spegne


## Quanta temperatura, da 0 a 1, e come si legge.
func mostra(quota: float, scritta: String) -> void:
	_valore.text = scritta
	if not is_equal_approx(quota, _quota):
		_quota = quota
		queue_redraw()


## Dove sta la nube: il centro e il raggio della stella nei punti di questo nodo.
func attorno_a(centro: Vector2, raggio_della_stella: float) -> void:
	if _si_spegne or centro.is_equal_approx(_centro) and is_equal_approx(raggio_della_stella, _raggio):
		return
	_centro = centro
	_raggio = raggio_della_stella
	_disponi()
	queue_redraw()


## Quanto spazio in fondo e gia preso, dalla fila dei bottoni.
func lascia_libero(fondo: float) -> void:
	if _si_spegne or is_equal_approx(fondo, _fondo_occupato):
		return
	_fondo_occupato = fondo
	_disponi()


## Il raggio dell'arco: fuori dalla nube piu grande, ma dentro lo schermo.
func _raggio_dell_arco() -> float:
	return minf(_raggio * NUBE_PIU_GRANDE + FUORI_DALLA_NUBE, size.x / 2.0 - SPESSORE - 4.0)


## Il testo sta sotto l'arco, nel vuoto dove si apre, e sotto la nube; se li sotto non c'e posto, appena sopra la fila.
func _disponi() -> void:
	_testi.size = Vector2(size.x - 2.0 * Stile.MARGINE_DELLA_SCENA, 0.0)
	var alto := _testi.get_combined_minimum_size().y
	var sotto_l_arco := _centro.y + maxf(_raggio_dell_arco() * sin(deg_to_rad(DA)) + SPESSORE,
		_raggio * NUBE_PIU_GRANDE + SPESSORE)
	var in_fondo := size.y - _fondo_occupato - Stile.MARGINE_DELLA_SCENA - alto
	_testi.position = Vector2(Stile.MARGINE_DELLA_SCENA, minf(sotto_l_arco, in_fondo))


func _draw() -> void:
	if _raggio <= 0.0:
		return
	var r := _raggio_dell_arco()
	draw_arc(_centro, r, deg_to_rad(DA), deg_to_rad(FINO_A), 96, Color(Stile.C_PANNELLO, 0.9), SPESSORE, true)
	if _quota > 0.0:
		draw_arc(_centro, r, deg_to_rad(DA), deg_to_rad(lerpf(DA, FINO_A, clampf(_quota, 0.0, 1.0))), 96,
			Stile.C_ACCENTO, SPESSORE, true)
