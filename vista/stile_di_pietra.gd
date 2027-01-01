class_name StileDiPietra
extends StyleBox
## Gli stili del tema (R-GEN-562): il bottone con gli angoli tagliati, l'incavo di un campo, la barra sottile, il foglio che
## sale e il chiaro di un disegno premuto. Godot ha i suoi riquadri piatti per i controlli; questi
## li sostituiscono nel tema, cosi un pezzo nuovo nasce giusto senza che la sua schermata faccia niente. Restano quelli
## di Godot solo per i controlli da editor (il grafo a nodi e i suoi pezzi, i colori pronti del selettore) e per la leva
## da pollice (VirtualJoystick), che non e un riquadro.
##
## Uno StyleBox scritto in GDScript disegna in "_draw" sul disegno del controllo che lo usa (un RID, il numero con cui
## Godot riconosce un disegno): per questo si passa da RenderingServer e non da "draw_..." di un nodo.

enum Forma { PIETRA, INCAVO, BARRA, FOGLIO, SCHIARITA }

var forma: Forma
var colore := Color.BLACK
## Quanto la pietra e premuta, in punti del disegno (BottoneAFacce.DISCESA).
var premuto := 0.0
## Il bordo del reset (R-GEN-350); trasparente, nessuno.
var bordo := Color(0, 0, 0, 0)
## Quanto il foglio esce sopra il suo posto: la cornice di una finestra di Godot tiene li il titolo.
var sporge := 0.0


static func _nuovo(la_forma: Forma, il_colore: Color, margine: float) -> StileDiPietra:
	var s := StileDiPietra.new()
	s.forma = la_forma
	s.colore = il_colore
	s.set_content_margin_all(margine)
	return s


## Un bottone, con gli stessi margini in tutto il gioco.
static func pietra(il_colore: Color, discesa: float = 0.0, il_bordo: Color = Color(0, 0, 0, 0)) -> StileDiPietra:
	var s := _nuovo(Forma.PIETRA, il_colore, Stile.MARGINE_DELLA_LASTRA)
	s.premuto = discesa
	s.bordo = il_bordo
	return s


## Il campo dove si scrive.
static func incavo() -> StileDiPietra:
	return _nuovo(Forma.INCAVO, Stile.C_BOTTONE_SPENTO, Stile.MARGINE_DELLA_LASTRA)


static func barra(il_colore: Color, margine: float = 0.0) -> StileDiPietra:
	return _nuovo(Forma.BARRA, il_colore, margine)


## Il fondo di un foglio che sale o di una finestra: la notte, appena piu chiara.
static func foglio(il_colore: Color, margine: float = Stile.MARGINE_DELLA_LASTRA) -> StileDiPietra:
	return _nuovo(Forma.FOGLIO, il_colore, margine)


## Il chiaro di un disegno premuto, della forma di una pietra.
static func schiarita() -> StileDiPietra:
	return _nuovo(Forma.SCHIARITA, Stile.C_PREMUTO, 0.0)


func _draw(disegno: RID, posto: Rect2) -> void:
	# Una forma di meno di due punti non ha triangoli da fare, e Godot lo dice come errore.
	if posto.size.x < 2.0 or posto.size.y < 2.0:
		return
	match forma:
		Forma.PIETRA:
			BottoneAFacce.disegna_il_bottone(disegno, posto, colore, premuto, bordo, 0.0)
		Forma.INCAVO, Forma.SCHIARITA:
			poligono(disegno, ottagono(posto, minf(BottoneAFacce.TAGLIO, minf(posto.size.x, posto.size.y) / 4.0)), colore)
		Forma.BARRA:
			RenderingServer.canvas_item_add_rect(disegno, posto, colore)
		Forma.FOGLIO:
			RenderingServer.canvas_item_add_rect(disegno, posto.grow_side(SIDE_TOP, sporge), colore)


static func poligono(disegno: RID, punti: PackedVector2Array, il_colore: Color) -> void:
	RenderingServer.canvas_item_add_polygon(disegno, punti, PackedColorArray([il_colore]))


static func ottagono(r: Rect2, taglio: float) -> PackedVector2Array:
	var a := r.position
	var b := r.end
	return PackedVector2Array([Vector2(a.x + taglio, a.y), Vector2(b.x - taglio, a.y), Vector2(b.x, a.y + taglio),
		Vector2(b.x, b.y - taglio), Vector2(b.x - taglio, b.y), Vector2(a.x + taglio, b.y), Vector2(a.x, b.y - taglio),
		Vector2(a.x, a.y + taglio)])



## Gli stili dei controlli nel tema. Quelli che il gioco oggi non usa ci sono lo stesso, perche un pezzo nuovo non nasca
## con il riquadro di Godot; prove_niente_di_prima confronta il tema con quello di Godot, classe per classe.
static func nel_tema(t: Theme) -> void:
	var vuoto := StyleBoxEmpty.new()
	vuoto.set_content_margin_all(Stile.MARGINE_DELLA_LASTRA)
	# Un pannello non ha fondo: il testo sta su cio che c'e sotto (R-GEN-474). Chi ha un foglio lo dice.
	t.set_stylebox("panel", "PanelContainer", vuoto)
	t.set_stylebox("panel", "Panel", vuoto)
	_bottoni_nel_tema(t)
	_campi_e_barre_nel_tema(t)
	_elenchi_e_schede_nel_tema(t)
	_finestre_nel_tema(t)


static func _metti(t: Theme, tipo: String, nomi: Array, stile: StyleBox) -> void:
	for nome in nomi:
		t.set_stylebox(nome, tipo, stile)


static func _campi_e_barre_nel_tema(t: Theme) -> void:
	for tipo in ["TextEdit", "LineEdit"]:
		for stato in ["normal", "focus", "read_only"]:
			t.set_stylebox(stato, tipo, incavo())
	t.set_stylebox("completion", "CodeEdit", incavo())
	_metti(t, "SpinBox", ["up_background_hovered", "up_background_pressed", "down_background_hovered",
		"down_background_pressed"], schiarita())
	var margine := Stile.MEZZA_BARRA_DI_SCORRIMENTO
	t.set_stylebox("background", "ProgressBar", barra(Stile.C_TASSELLO, margine))
	t.set_stylebox("fill", "ProgressBar", barra(Stile.C_INCHIOSTRO, margine))
	for tipo in ["VScrollBar", "HScrollBar"]:
		# I margini fanno la larghezza della barra.
		var mezza := Stile.MEZZA_BARRA_DI_SCORRIMENTO
		for stato in ["scroll", "scroll_focus"]:
			var binario := StyleBoxEmpty.new()
			binario.set_content_margin_all(mezza)
			t.set_stylebox(stato, tipo, binario)
		t.set_stylebox("grabber", tipo, barra(Stile.C_BORDO, mezza))
		for stato in ["grabber_highlight", "grabber_pressed"]:
			t.set_stylebox(stato, tipo, barra(Stile.C_SPENTO, mezza))
	for tipo in ["HSlider", "VSlider"]:
		var meta_alta := Stile.MEZZA_BARRA_DI_SCORRIMENTO
		t.set_stylebox("slider", tipo, barra(Stile.C_TASSELLO, meta_alta))
		for stato in ["grabber_area", "grabber_area_highlight"]:
			t.set_stylebox(stato, tipo, barra(Stile.C_INCHIOSTRO, meta_alta))


## Elenchi, alberi, linguette e riquadri che si chiudono: la scelta accesa si schiarisce, o e una pietra avorio.
static func _elenchi_e_schede_nel_tema(t: Theme) -> void:
	var vuoto := StyleBoxEmpty.new()
	var chiaro := schiarita()
	var blu := pietra(Stile.C_BOTTONE_BLU)
	# Il bordo che dice che un controllo ha il fuoco sarebbe un riquadro attorno a lui.
	for tipo in ["ScrollContainer", "LinkButton", "Label", "RichTextLabel", "FoldableContainer"]:
		t.set_stylebox("focus", tipo, vuoto)
	_metti(t, "ColorPicker", ["sample_focus", "picker_focus_rectangle", "picker_focus_circle"], vuoto)
	for tipo in ["ItemList", "Tree"]:
		_metti(t, tipo, ["panel", "focus", "cursor", "cursor_unfocused"], vuoto)
		_metti(t, tipo, ["hovered", "hovered_selected", "hovered_selected_focus", "selected", "selected_focus"], chiaro)
	_metti(t, "Tree", ["hovered_dimmed", "button_hover", "button_pressed"], chiaro)
	_metti(t, "Tree", ["title_button_normal", "title_button_hover", "title_button_pressed", "custom_button",
		"custom_button_hover", "custom_button_pressed"], blu)
	for tipo in ["TabContainer", "TabBar"]:
		t.set_stylebox("tab_selected", tipo, pietra(Stile.C_BOTTONE_AVORIO))
		t.set_stylebox("tab_unselected", tipo, pietra(Stile.C_BOTTONE_SPENTO))
		t.set_stylebox("tab_disabled", tipo, pietra(Stile.C_BOTTONE_SPENTO))
		t.set_stylebox("tab_hovered", tipo, blu)
		t.set_stylebox("tab_focus", tipo, vuoto)
		t.set_color("font_selected_color", tipo, Stile.C_FONDO)
	t.set_stylebox("panel", "TabContainer", vuoto)
	_metti(t, "TabBar", ["button_pressed", "button_highlight"], chiaro)
	_metti(t, "FoldableContainer", ["title_panel", "title_hover_panel", "title_collapsed_panel",
		"title_collapsed_hover_panel"], blu)
	t.set_stylebox("panel", "FoldableContainer", vuoto)
	_metti(t, "MenuBar", ["normal", "hover"], blu)
	t.set_stylebox("pressed", "MenuBar", pietra(Stile.C_BOTTONE_BLU, BottoneAFacce.DISCESA))
	t.set_stylebox("disabled", "MenuBar", pietra(Stile.C_BOTTONE_SPENTO))


## Le finestre di Godot: il suggerimento, il menu di un campo di testo e le finestre di dialogo.
static func _finestre_nel_tema(t: Theme) -> void:
	for tipo in ["TooltipPanel", "PopupPanel", "PopupMenu", "PopupDialog", "AcceptDialog"]:
		t.set_stylebox("panel", tipo, foglio(Stile.C_PANNELLO))
	var cornice := foglio(Stile.C_PANNELLO)
	cornice.sporge = ThemeDB.get_default_theme().get_constant("title_height", "Window")
	_metti(t, "Window", ["embedded_border", "embedded_unfocused_border"], cornice)
	t.set_stylebox("hover", "PopupMenu", schiarita())
	t.set_color("font_color", "TooltipLabel", Stile.C_INCHIOSTRO)
	t.set_color("font_color", "PopupMenu", Stile.C_INCHIOSTRO)
	t.set_color("font_hover_color", "PopupMenu", Stile.C_INCHIOSTRO)


static func _bottoni_nel_tema(t: Theme) -> void:
	var blu := Stile.C_BOTTONE_BLU
	var arancio := Stile.C_BOTTONE_PRONTO
	var avorio := Stile.C_BOTTONE_AVORIO
	var spento := Stile.C_BOTTONE_SPENTO
	for stato in ["normal", "hover"]:
		t.set_stylebox(stato, "Button", pietra(blu))
	for stato in ["pressed", "hover_pressed"]:
		t.set_stylebox(stato, "Button", pietra(blu, BottoneAFacce.DISCESA))
	t.set_stylebox("disabled", "Button", pietra(spento))
	# Il menu a tendina ha anche gli stili della scrittura da destra a sinistra, che non eredita dal bottone.
	_metti(t, "OptionButton", ["normal_mirrored", "hover_mirrored"], pietra(blu))
	t.set_stylebox("pressed_mirrored", "OptionButton", pietra(blu, BottoneAFacce.DISCESA))
	t.set_stylebox("disabled_mirrored", "OptionButton", pietra(spento))
	# Il fuoco si disegna sopra il bottone e lo coprirebbe: non ha disegno suo.
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for stato in ["normal", "hover"]:
		t.set_stylebox(stato, "BottoneAccento", pietra(arancio))
	for stato in ["pressed", "hover_pressed"]:
		t.set_stylebox(stato, "BottoneAccento", pietra(arancio, BottoneAFacce.DISCESA))
	for stato in ["normal", "hover"]:
		t.set_stylebox(stato, "BottoneReset", pietra(blu, 0.0, Stile.C_ACCENTO))
	for stato in ["pressed", "hover_pressed"]:
		t.set_stylebox(stato, "BottoneReset", pietra(blu, BottoneAFacce.DISCESA, Stile.C_ACCENTO.darkened(0.2)))
	t.set_stylebox("disabled", "BottoneReset", pietra(spento, 0.0, Stile.C_BORDO))
	for stato in ["pressed", "hover_pressed"]:
		t.set_stylebox(stato, "BottoneScelta", pietra(avorio))
