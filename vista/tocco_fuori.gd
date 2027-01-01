class_name ToccoFuori
extends ColorRect
## Cio che sta sotto una scheda o un foglio aperto, da un bordo all'altro: prende ogni tocco fuori da lei, che la chiude e
## non fa altro (R-GEN-579). Con un colore e anche il velo che la stacca dal resto.
##
## Avvisa quando il dito si alza, un fotogramma dopo: dal telefono un tocco arriva due volte, come dito e come mouse, e
## sparendo prima lascerebbe il resto a cio che sta sotto, che si aprirebbe. Un trascinamento non fa niente.

signal toccato

## Dove e sceso il dito, INF se non e giu.
var _sceso := Vector2.INF


func _init(colore := Color.TRANSPARENT) -> void:
	color = colore
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gui_input.connect(_sul_tocco)
	visibility_changed.connect(func(): _sceso = Vector2.INF)


func _sul_tocco(evento: InputEvent) -> void:
	if not (evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT):
		return
	if evento.pressed:
		_sceso = evento.position
	elif _sceso != Vector2.INF:
		var tocco := _sceso.distance_to(evento.position) <= Stile.SOGLIA_DEL_TRASCINAMENTO
		_sceso = Vector2.INF
		if not tocco:
			return
		await get_tree().process_frame
		if is_visible_in_tree():
			toccato.emit()
