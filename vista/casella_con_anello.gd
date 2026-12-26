class_name CasellaConAnello
extends Button
## Una casella di una fila in fondo a una pagina a tutto schermo: un'immagine, sotto una riga, e l'anello bianco attorno
## se e quella scelta. La usano il compagno di Scegli la stella (R-COS-2121) e le ricette del Banco (R-COS-2124).

## Vero se ha l'anello.
var scelta := false
var _raggio: float
var _vuota: bool


## "raggio" e quello dell'anello. "figura" nulla: al suo posto un trattino. "colore" e quello della riga sotto; senza
## (alfa zero), quello di un testo piccolo.
func _init(misura: Vector2, raggio: float, figura: TextureRect, sotto: String, colore := Color(0, 0, 0, 0)) -> void:
	_raggio = raggio
	_vuota = figura == null
	custom_minimum_size = misura
	for stato in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		add_theme_stylebox_override(stato, StyleBoxEmpty.new())
	focus_mode = Control.FOCUS_NONE
	var scritta := Stile.testo(sotto, "TestoPiccolo")
	scritta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scritta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scritta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scritta.offset_top = raggio * 2.0 + Stile.SPESSORE_DELL_ANELLO_DELLA_SCELTA
	if colore.a > 0.0:
		scritta.add_theme_color_override("font_color", colore)
	add_child(scritta)
	if figura != null:
		figura.size = figura.custom_minimum_size
		figura.position = _centro() - figura.size / 2.0
		add_child(figura)


func segna(vero: bool) -> void:
	scelta = vero
	queue_redraw()


func _centro() -> Vector2:
	return Vector2(custom_minimum_size.x / 2.0, _raggio + Stile.SPESSORE_DELL_ANELLO_DELLA_SCELTA / 2.0)


func _draw() -> void:
	if _vuota:
		draw_rect(Rect2(_centro() - Stile.TRATTINO_DI_NESSUNO / 2.0, Stile.TRATTINO_DI_NESSUNO), Stile.C_FIGURA_SPENTA)
	if scelta:
		draw_arc(_centro(), _raggio, 0.0, TAU, 64, Color.WHITE, Stile.SPESSORE_DELL_ANELLO_DELLA_SCELTA, true)
