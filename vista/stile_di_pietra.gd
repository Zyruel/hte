class_name StileDiPietra
extends StyleBox
## Uno stile del tema fatto della materia del gioco (R-GEN-548): il bottone a facce, l'incavo di un campo, la barra a
## punte, il foglio di roccia e il chiaro di un disegno premuto. Godot ha i suoi riquadri piatti per i controlli; questi
## li sostituiscono nel tema, cosi un pezzo nuovo nasce giusto senza che la sua schermata faccia niente. Restano quelli
## di Godot solo per i controlli da editor (il grafo a nodi e i suoi pezzi, i colori pronti del selettore) e per la leva
## da pollice (VirtualJoystick), che non e un riquadro.
##
## Uno StyleBox scritto in GDScript disegna in "_draw" sul disegno del controllo che lo usa (un RID, il numero con cui
## Godot riconosce un disegno): per questo si passa da RenderingServer e non da "draw_..." di un nodo.

enum Forma { PIETRA, INCAVO, PUNTE, ROCCIA, SCHIARITA }

var forma: Forma
## Le cinque facce di una pietra (ombra, faccia, luce sopra, luce a sinistra, mezzo), le tre di un incavo (l'ombra in
## alto, il fondo, la luce in basso), o il solo colore delle altre forme.
var colori: Array = []
## Quanto la pietra e premuta, in punti del disegno (BottoneAFacce.DISCESA).
var premuto := 0.0
## Il bordo del reset (R-GEN-350); trasparente, nessuno.
var bordo := Color(0, 0, 0, 0)
## Il disegno della roccia di un foglio.
var seme := 1
## Quanto la roccia sta dentro il suo posto: serve a una finestrella di Godot, che taglia cio che esce.
var dentro := 0.0
## Quanto la roccia esce sopra il suo posto: la cornice di una finestra di Godot tiene li il titolo.
var sporge := 0.0


static func _nuovo(la_forma: Forma, le_facce: Array, margine: float) -> StileDiPietra:
	var s := StileDiPietra.new()
	s.forma = la_forma
	s.colori = le_facce
	s.set_content_margin_all(margine)
	return s


## Un bottone: la scritta sta sopra l'ombra in fondo, con gli stessi margini in tutto.
static func pietra(facce: Array, discesa: float = 0.0, il_bordo: Color = Color(0, 0, 0, 0)) -> StileDiPietra:
	var s := _nuovo(Forma.PIETRA, facce, Stile.MARGINE_DELLA_LASTRA)
	s.content_margin_top = Stile.MARGINE_DELLA_LASTRA - BottoneAFacce.OMBRA / 2.0
	s.content_margin_bottom = Stile.MARGINE_DELLA_LASTRA + BottoneAFacce.OMBRA / 2.0
	s.premuto = discesa
	s.bordo = il_bordo
	return s


## Le cinque facce di una pietra di un colore che non ha le sue (la spinta).
static func facce_di(colore: Color) -> Array:
	return [colore.darkened(0.55), colore.darkened(0.2), colore.lightened(0.5), colore.lightened(0.25), colore]


static func incavo() -> StileDiPietra:
	return _nuovo(Forma.INCAVO, [Stile.FACCE_DEL_BOTTONE_BLU[0], Stile.C_STRADA, Stile.FACCE_DEL_BOTTONE_BLU[3]],
		Stile.MARGINE_DELLA_LASTRA)


static func punte(colore: Color, margine: float = 0.0) -> StileDiPietra:
	return _nuovo(Forma.PUNTE, [colore], margine)


static func roccia(colore: Color, il_seme: int, margine: float = Stile.MARGINE_DELLA_LASTRA,
		rientro: float = 0.0) -> StileDiPietra:
	var s := _nuovo(Forma.ROCCIA, [colore], margine)
	s.seme = il_seme
	s.dentro = rientro
	return s


## Il chiaro di un disegno premuto, della forma di una pietra.
static func schiarita() -> StileDiPietra:
	return _nuovo(Forma.SCHIARITA, [Stile.C_PREMUTO], 0.0)


func _draw(disegno: RID, posto: Rect2) -> void:
	# Una forma di meno di due punti non ha triangoli da fare, e Godot lo dice come errore.
	if posto.size.x < 2.0 or posto.size.y < 2.0:
		return
	match forma:
		Forma.PIETRA:
			BottoneAFacce.disegna_le_facce(disegno, posto, colori, premuto, bordo, 0.0)
		Forma.INCAVO:
			_disegna_l_incavo(disegno, posto)
		Forma.PUNTE:
			poligono(disegno, _a_punte(posto), colori[0])
		Forma.ROCCIA:
			_disegna_la_roccia(disegno, posto.grow_side(SIDE_TOP, sporge))
		Forma.SCHIARITA:
			poligono(disegno, _ottagono(posto, minf(18.0, minf(posto.size.x, posto.size.y) / 4.0)), colori[0])


static func poligono(disegno: RID, punti: PackedVector2Array, colore: Color) -> void:
	RenderingServer.canvas_item_add_polygon(disegno, punti, PackedColorArray([colore]))


static func _ottagono(r: Rect2, taglio: float) -> PackedVector2Array:
	var a := r.position
	var b := r.end
	return PackedVector2Array([Vector2(a.x + taglio, a.y), Vector2(b.x - taglio, a.y), Vector2(b.x, a.y + taglio),
		Vector2(b.x, b.y - taglio), Vector2(b.x - taglio, b.y), Vector2(a.x + taglio, b.y), Vector2(a.x, b.y - taglio),
		Vector2(a.x, a.y + taglio)])


## La barra a punte, in largo o in alto secondo il posto.
static func _a_punte(r: Rect2) -> PackedVector2Array:
	if r.size.x >= r.size.y:
		return PackedVector2Array(StradaDellaTavola.esagono(r.position, r.size))
	var punta := r.size.x / 2.0
	var a := r.position
	var b := r.end
	return PackedVector2Array([Vector2(a.x + punta, a.y), Vector2(b.x, a.y + punta), Vector2(b.x, b.y - punta),
		Vector2(a.x + punta, b.y), Vector2(a.x, b.y - punta), Vector2(a.x, a.y + punta)])


## Un incavo nella roccia: la luce viene dall'alto a sinistra, quindi l'ombra sta in alto e il chiaro in basso.
func _disegna_l_incavo(disegno: RID, posto: Rect2) -> void:
	var taglio := minf(10.0, minf(posto.size.x, posto.size.y) / 3.0)
	var fuori := _ottagono(posto, taglio)
	poligono(disegno, fuori, colori[1])
	var filo := minf(6.0, posto.size.y / 3.0)
	poligono(disegno, PackedVector2Array([fuori[7], fuori[0], fuori[1], fuori[2],
		Vector2(posto.end.x - taglio, posto.position.y + filo), Vector2(posto.position.x + taglio, posto.position.y + filo)]),
		colori[0])
	poligono(disegno, PackedVector2Array([fuori[3], fuori[4], fuori[5], fuori[6],
		Vector2(posto.position.x + taglio, posto.end.y - filo), Vector2(posto.end.x - taglio, posto.end.y - filo)]),
		colori[2])


func _disegna_la_roccia(disegno: RID, posto: Rect2) -> void:
	var fondo := dentro + Stile.ONDA_DEL_TERRENO + Stile.CODA_DELLA_FASCIA if dentro > 0.0 else 0.0
	var t := forma_della_roccia(posto.size.x, dentro, posto.size.y - fondo, colori[0], seme)
	if t.vertici.is_empty():
		return
	var punti := PackedVector2Array()
	var indici := PackedInt32Array()
	for i in t.vertici.size():
		punti.append(t.vertici[i] + posto.position)
		indici.append(i)
	RenderingServer.canvas_item_add_triangle_array(disegno, indici, punti, t.colori)


## La roccia di un foglio, larga "largo" e tra le due quote, con il bordo di sopra spezzato.
static func forma_della_roccia(largo: float, y0: float, y1: float, colore: Color,
		il_seme: int) -> PezziDelFondale.Tavolozza:
	var t := PezziDelFondale.Tavolozza.new()
	t.scala = 1.0
	StradaDellaTavola.fascia(t, largo, y0, y1, colore, il_seme)
	# L'ultima faccia della fascia passa il bordo: il foglio non esce dal suo posto, a destra.
	for i in t.vertici.size():
		t.vertici[i].x = minf(t.vertici[i].x, largo)
	return t


## La roccia di un foglio che ha un orlo suo: le facce ritagliate dentro "sagoma", un poligono che non si incrocia.
static func roccia_nella_sagoma(sagoma: PackedVector2Array, colore: Color,
		il_seme: int) -> PezziDelFondale.Tavolozza:
	var posto := Rect2(sagoma[0], Vector2.ZERO)
	for p in sagoma:
		posto = posto.expand(p)
	# La fascia comincia sopra la sagoma di quanto il suo bordo ondeggia, perche il taglio sia tutto della sagoma.
	var intera := forma_della_roccia(posto.end.x, posto.position.y - 2.0 * Stile.ONDA_DEL_TERRENO, posto.end.y,
		colore, il_seme)
	var t := PezziDelFondale.Tavolozza.new()
	t.scala = 1.0
	for i in range(0, intera.vertici.size(), 3):
		for pezzo in Geometry2D.intersect_polygons(intera.vertici.slice(i, i + 3), sagoma):
			var triangoli := Geometry2D.triangulate_polygon(pezzo)
			for k in range(0, triangoli.size(), 3):
				t.aggiungi(intera.colori[i], [pezzo[triangoli[k]], pezzo[triangoli[k + 1]], pezzo[triangoli[k + 2]]])
	return t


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
	t.set_stylebox("background", "ProgressBar", punte(Stile.C_TASSELLO, margine))
	t.set_stylebox("fill", "ProgressBar", punte(Stile.C_SECONDO, margine))
	for tipo in ["VScrollBar", "HScrollBar"]:
		# I margini fanno la larghezza della barra.
		var mezza := Stile.MEZZA_BARRA_DI_SCORRIMENTO
		for stato in ["scroll", "scroll_focus"]:
			var binario := StyleBoxEmpty.new()
			binario.set_content_margin_all(mezza)
			t.set_stylebox(stato, tipo, binario)
		t.set_stylebox("grabber", tipo, punte(Stile.C_BORDO, mezza))
		for stato in ["grabber_highlight", "grabber_pressed"]:
			t.set_stylebox(stato, tipo, punte(Stile.C_SPENTO, mezza))
	for tipo in ["HSlider", "VSlider"]:
		var meta_alta := Stile.MEZZA_BARRA_DI_SCORRIMENTO
		t.set_stylebox("slider", tipo, punte(Stile.C_STRADA, meta_alta))
		for stato in ["grabber_area", "grabber_area_highlight"]:
			t.set_stylebox(stato, tipo, punte(Stile.C_SECONDO, meta_alta))


## Elenchi, alberi, linguette e riquadri che si chiudono: la scelta accesa si schiarisce, o e una pietra avorio.
static func _elenchi_e_schede_nel_tema(t: Theme) -> void:
	var vuoto := StyleBoxEmpty.new()
	var chiaro := schiarita()
	var blu := pietra(Stile.FACCE_DEL_BOTTONE_BLU)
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
		t.set_stylebox("tab_selected", tipo, pietra(Stile.FACCE_DEL_BOTTONE_AVORIO))
		t.set_stylebox("tab_unselected", tipo, pietra(Stile.FACCE_DEL_BOTTONE_SPENTO))
		t.set_stylebox("tab_disabled", tipo, pietra(Stile.FACCE_DEL_BOTTONE_SPENTO))
		t.set_stylebox("tab_hovered", tipo, blu)
		t.set_stylebox("tab_focus", tipo, vuoto)
		t.set_color("font_selected_color", tipo, Stile.C_FONDO)
	t.set_stylebox("panel", "TabContainer", vuoto)
	_metti(t, "TabBar", ["button_pressed", "button_highlight"], chiaro)
	_metti(t, "FoldableContainer", ["title_panel", "title_hover_panel", "title_collapsed_panel",
		"title_collapsed_hover_panel"], blu)
	t.set_stylebox("panel", "FoldableContainer", vuoto)
	_metti(t, "MenuBar", ["normal", "hover"], blu)
	t.set_stylebox("pressed", "MenuBar", pietra(Stile.FACCE_DEL_BOTTONE_BLU, BottoneAFacce.DISCESA))
	t.set_stylebox("disabled", "MenuBar", pietra(Stile.FACCE_DEL_BOTTONE_SPENTO))


## Le finestre di Godot: il suggerimento, il menu di un campo di testo e le finestre di dialogo.
static func _finestre_nel_tema(t: Theme) -> void:
	for tipo in ["TooltipPanel", "PopupPanel", "PopupMenu", "PopupDialog", "AcceptDialog"]:
		t.set_stylebox("panel", tipo, roccia(Stile.C_FOGLIO_DELLE_IMPOSTAZIONI, Stile.SEME_DELLE_FINESTRELLE,
			Stile.MARGINE_DELLA_LASTRA, Stile.ONDA_DEL_TERRENO))
	var cornice := roccia(Stile.C_FOGLIO_DELLE_IMPOSTAZIONI, Stile.SEME_DELLE_FINESTRELLE)
	cornice.sporge = ThemeDB.get_default_theme().get_constant("title_height", "Window")
	_metti(t, "Window", ["embedded_border", "embedded_unfocused_border"], cornice)
	t.set_stylebox("hover", "PopupMenu", schiarita())
	t.set_color("font_color", "TooltipLabel", Stile.C_INCHIOSTRO)
	t.set_color("font_color", "PopupMenu", Stile.C_INCHIOSTRO)
	t.set_color("font_hover_color", "PopupMenu", Stile.C_INCHIOSTRO)


static func _bottoni_nel_tema(t: Theme) -> void:
	var blu: Array = Stile.FACCE_DEL_BOTTONE_BLU
	var arancio: Array = Stile.FACCE_DEL_BOTTONE_PRONTO
	var avorio: Array = Stile.FACCE_DEL_BOTTONE_AVORIO
	var spento: Array = Stile.FACCE_DEL_BOTTONE_SPENTO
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
