class_name FasciaDellaLista
extends MarginContainer
## Una fascia da un bordo all'altro, senza fondo: sotto c'e la notte (R-COS-2346, R-COS-2347, R-GEN-567). Il contenuto sta
## dentro, con i margini della Run, e si stacca dalla fascia prima con lo spazio.

## La colonna dove si aggiunge il contenuto.
var dentro := VBoxContainer.new()


func _init(sopra: int = Stile.MARGINE_SOPRA_NELLA_FASCIA,
		sotto: int = Stile.MARGINE_SOTTO_NELLA_FASCIA) -> void:

	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Il tocco passa: sotto c'e la lista che scorre.
	mouse_filter = Control.MOUSE_FILTER_PASS
	add_theme_constant_override("margin_left", int(Stile.MARGINE_DELLA_RUN))
	add_theme_constant_override("margin_right", int(Stile.MARGINE_DELLA_RUN))
	add_theme_constant_override("margin_top", sopra)
	add_theme_constant_override("margin_bottom", sotto)
	dentro.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_FASCIA)
	add_child(dentro)
