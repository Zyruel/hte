class_name LineaDellaFila
extends Control
## La fila dei corpi di una zona nella run del Sole (scelta di design "1: linea a tacche", motivo "Vedere la strada"):
## una tacca per corpo, a passo uguale, chiara quando il corpo e fatto; la linea si riempie del colore della zona fino al
## corpo di adesso, con la parte che il nucleo ha gia fatto. Il passo e uguale e non la massa, perche con le masse vere
## i corpi piccoli starebbero tutti in fondo. Le tacche delle voci comuni, che servono al completamento, sono piu alte di
## quelle delle voci rare. I nomi stanno nella riga sopra: sotto diciotto tacche non ci starebbero (proposta di Claude,
## dentro la scelta di design). Legge la logica (run_del_sole.gd) senza rifare i conti.

var zona := RunDelSole.FREDDA
var fatti := 0
var parte := 0.0


static func nuova(zona_: String) -> LineaDellaFila:
	var l := LineaDellaFila.new()
	l.zona = zona_
	l.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DELLA_LINEA_DELLA_FILA)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Cambia lo stato e ridisegna solo se la linea si muove di almeno un pixel (R-GEN-320).
func mostra(fatti_: int, parte_: float) -> void:
	if fatti_ == fatti and absf(_x(fatti_, parte_) - _x(fatti, parte)) < 0.5:
		return
	fatti = fatti_
	parte = parte_
	queue_redraw()


## Dove sta la tacca del corpo k (da 0): a passo uguale, la prima un passo dopo l'inizio, l'ultima alla fine.
func _x_della_tacca(k: int) -> float:
	var n: int = RunDelSole.FILA[zona].size()
	return size.x * float(k + 1) / float(n)


## Fin dove arriva la linea: alla tacca dell'ultimo corpo fatto, piu la parte del corpo di adesso.
func _x(quanti: int, frazione: float) -> float:
	var prima := _x_della_tacca(quanti - 1) if quanti > 0 else 0.0
	if quanti >= RunDelSole.FILA[zona].size():
		return size.x
	return lerpf(prima, _x_della_tacca(quanti), clampf(frazione, 0.0, 1.0))


func _draw() -> void:
	var colore := Stile.C_ROCCIA if zona == RunDelSole.CALDA else Stile.C_GHIACCIO
	var y := size.y / 2.0
	var spessore := Stile.SPESSORE_DELLA_LINEA_DEL_NUCLEO
	draw_rect(Rect2(0, y - spessore / 2.0, size.x, spessore), Stile.C_FONDO)
	draw_rect(Rect2(0, y - spessore / 2.0, _x(fatti, parte), spessore), colore)
	var fila: Array = RunDelSole.FILA[zona]
	for k in fila.size():
		var alta: float = Stile.ALTEZZA_DELLA_TACCA if fila[k][2] else Stile.ALTEZZA_DELLA_TACCA * 0.6
		var x := clampf(_x_della_tacca(k), 1.5, size.x - 1.5)
		draw_rect(Rect2(x - 1.5, y - alta / 2.0, 3.0, alta), Stile.C_INCHIOSTRO if k < fatti else Stile.C_SPENTO)
