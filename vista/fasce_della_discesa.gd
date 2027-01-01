class_name FasceDellaDiscesa
extends Node2D
## Un disegno lungo quanto la discesa dell'albero, diviso in fasce una sotto l'altra, ognuna un nodo suo (R-GEN-558). In un
## nodo solo la scheda grafica riceverebbe tutta la discesa anche se se ne vede un decimo; cosi disegna solo le fasce
## vicine allo schermo, e quando un nodo cambia si rifa la sua fascia e non tutto. Le altre sono nascoste, e Godot le
## disegna quando tornano a vedersi.
## Che cosa si disegna lo dice chi la usa: le "voci" sono cio che vuole lui (id di nodi, numeri di zone), "disegna" le
## disegna, "da_dove_a_dove" dice da che altezza a che altezza della discesa sta ognuna.

const ALTA := 480.0

var _da_dove_a_dove: Callable
var _fasce: Array[Fascia] = []
## La fascia di ogni voce.
var _fascia_di := {}
var _in_vista := Vector2.ZERO


class Fascia extends Node2D:
	var voci: Array = []
	var disegna: Callable
	## Da che altezza a che altezza arrivano le sue voci, che possono uscirne: un legame lungo ne passa molte.
	var estensione := Vector2.ZERO

	func _draw() -> void:
		if voci.is_empty():
			return
		# Godot scarta cio che sta fuori dallo schermo guardando il riquadro delle forme senza il loro spostamento: i
		# solidi dei nodi sparirebbero appena si scorre. Il riquadro vero glielo si dice.
		RenderingServer.canvas_item_set_custom_rect(get_canvas_item(), true, Rect2(-FormaDellAlbero.LARGHEZZA,
			estensione.x - ALTA, FormaDellAlbero.LARGHEZZA * 3.0, estensione.y - estensione.x + ALTA * 2.0))
		disegna.call(self, voci)


## "disegna" riceve (su: CanvasItem, voci: Array); "da_dove_a_dove" una voce, e rende un Vector2 (alto, basso).
func _init(disegna: Callable, da_dove_a_dove: Callable) -> void:
	_da_dove_a_dove = da_dove_a_dove
	for i in ceili(FormaDellAlbero.ALTEZZA / ALTA):
		var f := Fascia.new()
		f.disegna = disegna
		f.visible = false
		add_child(f)
		_fasce.append(f)


## Le voci di adesso, nell'ordine in cui si disegnano. Si rifanno le fasce che ne hanno di diverse, e quelle delle voci
## "cambiate".
func metti(voci: Array, cambiate: Array = []) -> void:
	var nuove := []
	nuove.resize(_fasce.size())
	for i in nuove.size():
		nuove[i] = []
	var posti := {}
	for voce in voci:
		var tratto: Vector2 = _da_dove_a_dove.call(voce)
		var i := clampi(floori(tratto.x / ALTA), 0, _fasce.size() - 1)
		posti[voce] = i
		nuove[i].append([voce, tratto])
	_fascia_di = posti
	for i in _fasce.size():
		var f := _fasce[i]
		var sue: Array = nuove[i].map(func(x): return x[0])
		f.estensione = Vector2(INF, -INF)
		for x in nuove[i]:
			f.estensione = Vector2(minf(f.estensione.x, x[1].x), maxf(f.estensione.y, x[1].y))
		if sue != f.voci:
			f.voci = sue
			f.queue_redraw()
	ridisegna(cambiate)
	_mostra_le_vicine()


## Rifa le fasce di queste voci; quelle che non ci sono si saltano.
func ridisegna(voci: Array) -> void:
	for voce in voci:
		if _fascia_di.has(voce):
			_fasce[_fascia_di[voce]].queue_redraw()


## Il tratto della discesa a schermo: si vedono le fasce che lo toccano, con il posto di una fascia prima e dopo, cosi
## scorrendo una fascia e gia pronta quando entra.
func in_vista(alto: float, basso: float) -> void:
	_in_vista = Vector2(alto, basso)
	_mostra_le_vicine()


func _mostra_le_vicine() -> void:
	for f in _fasce:
		f.visible = not f.voci.is_empty() and f.estensione.y >= _in_vista.x - ALTA and f.estensione.x <= _in_vista.y + ALTA


## Quante fasce si vedono adesso, e quante ce ne sono, per le prove.
func a_schermo() -> int:
	return _fasce.filter(func(f): return f.visible).size()


func quante() -> int:
	return _fasce.filter(func(f): return not f.voci.is_empty()).size()
