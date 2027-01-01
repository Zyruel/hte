class_name Interruttore
extends Button
## L'interruttore di un automatismo (R-COS-2273, R-COS-2280): la scritta sul fondo e la levetta a facce, senza
## riquadro. Lo stesso nella scheda del nodo e nella Run. La scelta sta nella partita (automatismi.gd): qui si mostra
## e si cambia.

const STATI := ["normal", "hover", "pressed", "hover_pressed", "focus"]

var partita: Partita
var id := ""
var _scritta: TestoConTasselli
## Con la scritta vuota nel costruttore la scritta dice lo stato, "Acceso" o "Spento".
var _dice_lo_stato := false


## "compatto": la scritta sopra e la levetta sotto, largo quanto la levetta, per la riga di uno strato.
func _init(la_partita: Partita, il_nodo: String, scritta: String = "", compatto: bool = false) -> void:
	partita = la_partita
	id = il_nodo
	_dice_lo_stato = scritta == ""
	toggle_mode = true
	focus_mode = Control.FOCUS_NONE
	for stato in STATI:
		add_theme_stylebox_override(stato, StyleBoxEmpty.new())
	_scritta = TestoConTasselli.nuovo(scritta, "RunDettaglio", TestoConTasselli.Modo.INTERO)
	_scritta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scritta.contorno = Stile.CONTORNO_DEL_NOME
	_scritta.colore_del_contorno = Stile.C_OMBRA
	_scritta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_scritta)
	if compatto:
		_scritta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_scritta.offset_bottom = -Stile.LEVETTA.y - Stile.STACCO_DELLA_LEVETTA / 2.0
		_scritta.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		custom_minimum_size = Vector2(Stile.LEVETTA.x + Stile.STACCO_DELLA_LEVETTA, Stile.MISURA_DEL_TOCCO)
		draw.connect(func(): disegna_la_levetta(self,
			Vector2((size.x - Stile.LEVETTA.x) / 2.0, size.y / 2.0 + Stile.STACCO_DELLA_LEVETTA / 4.0), button_pressed))
	else:
		_scritta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_scritta.offset_right = -Stile.LEVETTA.x - Stile.STACCO_DELLA_LEVETTA
		custom_minimum_size.y = Stile.MISURA_DEL_TOCCO
		draw.connect(func(): disegna_la_levetta(self,
			Vector2(size.x - Stile.LEVETTA.x, (size.y - Stile.LEVETTA.y) / 2.0), button_pressed))
	toggled.connect(func(acceso: bool):
		Automatismi.interruttore(partita, id, acceso)
		aggiorna())
	aggiorna()


## Rilegge la partita: c'e solo con il nodo comprato, e se chi lo ospita lo mostra.
func aggiorna(mostra := true) -> void:
	visible = mostra and partita.albero.livello(id) > 0
	var acceso := Automatismi.acceso(partita, id)
	# A schermo fermo non si ridisegna niente (R-GEN-320): solo quando lo stato cambia.
	if button_pressed != acceso:
		set_pressed_no_signal(acceso)
		queue_redraw()
	if _dice_lo_stato:
		var scritta := "Acceso" if acceso else "Spento"
		if _scritta.text != scritta:
			_scritta.text = scritta


## La levetta a facce: la pietrina avorio a destra e il fondo chiaro quando e accesa. La usano anche le Impostazioni.
static func disegna_la_levetta(c: CanvasItem, da: Vector2, accesa: bool) -> void:
	var misura := Stile.LEVETTA
	c.draw_colored_polygon(PackedVector2Array(PezziDelFondale.esagono(da, misura)),
		Stile.C_LEVETTA_ACCESA if accesa else Stile.C_STRADA)
	var pietra := Vector2(misura.y * 1.1, misura.y)
	var dove := da + Vector2(misura.x - pietra.x if accesa else 0.0, 0.0)
	c.draw_colored_polygon(PackedVector2Array(PezziDelFondale.esagono(dove, pietra)), Stile.C_INCHIOSTRO)
