class_name SimboliDeiPotenziamenti
extends Control
## Una fila di simboli dei potenziamenti, uno per tipo (R-COS-1380, R-COS-1381, scelte di design del 2026-11-28): sta
## accanto al nome del generatore, dopo il livello, e nella scheda del generatore accanto a ogni potenziamento. I tipi
## li dice la logica (Potenziamenti.simboli); qui si disegnano soltanto, con le icone a Lastre (Icone.disegna).
##
## Non ferma il tocco: sta dentro la parte sinistra della riga, che e un bottone e apre la scheda (R-COS-1377).

## I tipi da disegnare, nell'ordine di Potenziamenti.ORDINE. Cambiarli rifa la misura e il disegno.
var tipi: Array = []:
	set(nuovi):
		if nuovi == tipi:
			return
		tipi = nuovi.duplicate()
		_misura()
		queue_redraw()


func _init(i_tipi: Array = []) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tipi = i_tipi


## La misura: un quadrato di lato 2 x LATO_DEL_SIMBOLO per simbolo, con lo spazio tra due, e lo spessore sotto. Senza
## simboli la fila non prende spazio.
func _misura() -> void:
	var n := tipi.size()
	var lato := 2.0 * Stile.LATO_DEL_SIMBOLO
	custom_minimum_size = Vector2(n * lato + maxi(n - 1, 0) * Stile.SPAZIO_TRA_I_SIMBOLI, lato + 4.0) if n > 0 else Vector2.ZERO
	visible = n > 0


func _draw() -> void:
	var l := Stile.LATO_DEL_SIMBOLO
	for i in tipi.size():
		var tipo: String = tipi[i]
		var centro := Vector2(l + i * (2.0 * l + Stile.SPAZIO_TRA_I_SIMBOLI), size.y / 2.0 - 2.0)
		Icone.disegna(self, Stile.ICONA_DEL_POTENZIAMENTO[tipo], centro, l, Stile.COLORE_DEL_POTENZIAMENTO[tipo])
