class_name LineaDelCensimento
extends Control
## La linea a tacche di una parte del censimento galattico (R-COS-1314, scelta di design): una tacca per ogni copia
## di ogni voce della parte, alla sua soglia (R-COS-581), piu alta per la terza copia, che apre lo strato 2, e chiara
## quando la copia e arrivata; la linea si riempie del colore della parte fino alla massa del contatore, con un segno
## sopra. La scala va da zero all'ultima tacca. Le tacche e le soglie le da la logica (censimento.gd): qui si disegna.

var parte := ""
var contatore := 0.0
## Per ogni tacca di Censimento.tacche(parte), vero se la copia e arrivata.
var prese: Array = []


static func nuova(parte_: String, contatore_: float, prese_: Array) -> LineaDelCensimento:
	var l := LineaDelCensimento.new()
	l.parte = parte_
	l.contatore = contatore_
	l.prese = prese_
	l.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DELLA_LINEA_DEL_CENSIMENTO)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _draw() -> void:
	var tacche := Censimento.tacche(parte)
	var fine: float = tacche[-1]["soglia"]
	# Il segno sta sopra la linea; la linea al centro, le tacche attorno.
	var y := size.y * 0.62
	var spessore := Stile.SPESSORE_DELLA_LINEA_DEL_CENSIMENTO
	var colore := Stile.colore_della_parte(parte)
	draw_rect(Rect2(0, y - spessore / 2.0, size.x, spessore), Stile.C_FONDO)
	var quota := clampf(contatore / fine, 0.0, 1.0)
	draw_rect(Rect2(0, y - spessore / 2.0, size.x * quota, spessore), colore)
	for i in tacche.size():
		var x := clampf(size.x * float(tacche[i]["soglia"]) / fine, 1.5, size.x - 1.5)
		var alta := Stile.ALTEZZA_DELLA_TACCA_DELLO_STRATO_2 if int(tacche[i]["copia"]) == 3 else Stile.ALTEZZA_DELLA_TACCA
		var presa: bool = i < prese.size() and prese[i]
		draw_rect(Rect2(x - 1.5, y - alta / 2.0, 3.0, alta), Stile.C_INCHIOSTRO if presa else Stile.C_SPENTO)
	# Il segno del contatore: un triangolo che punta in giu, del colore dell'accento.
	var xs := size.x * quota
	var lato := Stile.LATO_DEL_SEGNO_DEL_CENSIMENTO
	var punta := y - Stile.ALTEZZA_DELLA_TACCA_DELLO_STRATO_2 / 2.0 - 2.0
	draw_colored_polygon(PackedVector2Array([Vector2(xs - lato / 2.0, punta - lato), Vector2(xs + lato / 2.0, punta - lato),
		Vector2(xs, punta)]), Stile.C_ACCENTO)
