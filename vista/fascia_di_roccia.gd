class_name FasciaDiRoccia
extends MarginContainer
## Una fascia di terreno a facce da un bordo all'altro, come quelle della Tavola: negli album fa le bande dell'elenco, i
## capitoli di un album e gli strati di una scheda (R-COS-2054, R-COS-2055, R-GEN-491). Il contenuto sta dentro, con i
## margini della Run; sotto si disegna la roccia, con il bordo di sopra spezzato che copre la fascia che la precede.

var _colore: Color
var _seme: int
var _roccia: ArrayMesh
var _misura := Vector2.ZERO
## La colonna dove si aggiunge il contenuto.
var dentro := VBoxContainer.new()


func _init(colore: Color, seme: int = 1, sopra: int = Stile.MARGINE_SOPRA_NELLA_FASCIA,
		sotto: int = Stile.MARGINE_SOTTO_NELLA_FASCIA) -> void:
	_colore = colore
	_seme = seme
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Il tocco passa: sotto c'e la lista che scorre.
	mouse_filter = Control.MOUSE_FILTER_PASS
	add_theme_constant_override("margin_left", int(Stile.MARGINE_DELLA_RUN))
	add_theme_constant_override("margin_right", int(Stile.MARGINE_DELLA_RUN))
	add_theme_constant_override("margin_top", sopra)
	add_theme_constant_override("margin_bottom", sotto)
	dentro.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_FASCIA)
	add_child(dentro)


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	if _roccia == null or _misura != size:
		_misura = size
		var t := PezziDelFondale.Tavolozza.new()
		t.scala = 1.0
		StradaDellaTavola.fascia(t, size.x, 0.0, size.y, _colore, _seme)
		_roccia = t.forma()
	draw_mesh(_roccia, null)


func _notification(cosa: int) -> void:
	if cosa == NOTIFICATION_RESIZED:
		queue_redraw()
