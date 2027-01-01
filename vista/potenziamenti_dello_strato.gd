class_name PotenziamentiDelloStrato
extends Control
## I potenziamenti attivi di un generatore, nella sua riga degli acquisti (R-COS-2418), in fila da sinistra: il simbolo di
## ognuno e quanto moltiplica, "×1,5". Se tutti cosi non ci stanno, ci sono i simboli di tutti e il fattore di tutti
## insieme.

const STACCO := 5.0
const DOPO_IL_SIMBOLO := 2.0
## La misura di un fattore, perche la fila non cambi forma mentre il calore sale e scende.
const CAMPIONE := "×1,25"

var _tipi: Array = []
var _fattori: Array = []
var _insieme := ""
## Quanto posto a destra e di un'altra scritta.
var _preso := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## "potenziamenti" e la lista di Potenziamenti.attivi, "preso" il posto a destra che non e suo.
func mostra(potenziamenti: Array, preso: float) -> void:
	var tipi := potenziamenti.map(func(v: Dictionary) -> String: return v["tipo"])
	var fattori := potenziamenti.map(func(v: Dictionary) -> String: return Stile.fattore(v["fattore"]))
	if tipi == _tipi and fattori == _fattori and preso == _preso:
		return
	_tipi = tipi
	_fattori = fattori
	_preso = preso
	_insieme = Stile.fattore(Potenziamenti.tutti_insieme(potenziamenti))
	queue_redraw()


func _largo(scritta: String) -> float:
	return Stile.carattere_del_testo().get_string_size(scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_MINIMO).x


## Vero se ogni simbolo ha accanto il suo fattore.
func uno_per_uno() -> bool:
	var tutto := -STACCO
	for f: String in _fattori:
		tutto += 2.0 * Stile.LATO_DEL_SIMBOLO + DOPO_IL_SIMBOLO + maxf(_largo(f), _largo(CAMPIONE)) + STACCO
	return tutto + STACCO + _preso <= size.x


func _draw() -> void:
	if _tipi.is_empty():
		return
	var lato := Stile.LATO_DEL_SIMBOLO
	var con_i_fattori := uno_per_uno()
	var x := 0.0
	for i in _tipi.size():
		Icone.disegna(self, Stile.ICONA_DEL_POTENZIAMENTO[_tipi[i]], Vector2(x + lato, size.y / 2.0), lato)
		x += 2.0 * lato + DOPO_IL_SIMBOLO
		if con_i_fattori:
			x += _scrivi(_fattori[i], x) + STACCO
	if not con_i_fattori:
		_scrivi(_insieme, x)


func _scrivi(scritta: String, x: float) -> float:
	var carattere := Stile.carattere_del_testo()
	var grande := Stile.CARATTERE_MINIMO
	draw_string(carattere, Vector2(x, (size.y + carattere.get_ascent(grande) - carattere.get_descent(grande)) / 2.0),
		scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, grande, Stile.C_INCHIOSTRO)
	return _largo(scritta)
