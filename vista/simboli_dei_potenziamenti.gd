class_name SimboliDeiPotenziamenti
extends Control
## Una fila di simboli dei potenziamenti, uno per tipo (R-COS-1380, R-COS-1381, scelte di design del 2026-11-28): sta
## accanto al nome del generatore, dopo il livello, e nella scheda del generatore accanto a ogni potenziamento. I tipi
## li dice la logica (Potenziamenti.simboli); qui si disegnano soltanto, con i glifi a facce (Icone.disegna).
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

## Meta del lato di ogni simbolo: nella Run a due viste, accanto alla scorta, e piu grande.
var lato := Stile.LATO_DEL_SIMBOLO


func _init(i_tipi: Array = [], meta_del_lato: float = Stile.LATO_DEL_SIMBOLO) -> void:
	lato = meta_del_lato
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tipi = i_tipi


## La misura: un quadrato di lato 2 x LATO_DEL_SIMBOLO per simbolo, con lo spazio tra due. Senza simboli la fila non
## prende spazio.
func _misura() -> void:
	var n := tipi.size()
	var largo := 2.0 * lato
	custom_minimum_size = Vector2(n * largo + maxi(n - 1, 0) * Stile.SPAZIO_TRA_I_SIMBOLI, largo) if n > 0 else Vector2.ZERO
	visible = n > 0


func _draw() -> void:
	for i in tipi.size():
		var centro := Vector2(lato + i * (2.0 * lato + Stile.SPAZIO_TRA_I_SIMBOLI), size.y / 2.0)
		Icone.disegna(self, Stile.ICONA_DEL_POTENZIAMENTO[tipi[i]], centro, lato)
