class_name BottoneAFacce
## I bottoni del gioco (R-COS-2396, R-COS-2376): un colore pieno con gli angoli tagliati, senza facce e senza ombra. Tre
## vesti: arancio quando compra (R-GEN-350), avorio per la prossima cosa da fare, blu per il resto. Spento, tutti sono
## uguali. Il disegno sta in un Control sotto il bottone (show_behind_parent), cosi la scritta, sia quella del Button sia i
## due testi dei bottoni a due righe, gli sta sopra.

enum Veste { ARANCIO, AVORIO, BLU }

## Il taglio degli angoli, e quanto puo essere al massimo in parte dell'altezza.
const TAGLIO := 16.0
const TAGLIO_AL_MASSIMO := 0.25
## Quanto il bottone premuto rientra da ogni lato, in punti del disegno.
const DISCESA := 3.0


## Veste un bottone che c'e gia: via gli stili di Godot, sotto le facce, la scritta del colore della veste.
static func vesti(b: Button, veste: Veste) -> void:
	for stato in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		var vuoto := StyleBoxEmpty.new()
		vuoto.content_margin_left = Stile.MARGINE_AI_LATI_DEL_BOTTONE_A_FACCE
		vuoto.content_margin_right = Stile.MARGINE_AI_LATI_DEL_BOTTONE_A_FACCE
		b.add_theme_stylebox_override(stato, vuoto)
	b.focus_mode = Control.FOCUS_NONE
	if not b.has_meta("coperta"):
		b.set_meta("coperta", 0.0)
	var fondo := Control.new()
	fondo.show_behind_parent = true
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# In coda: i figli del bottone a due righe restano al loro posto, e sotto il bottone ci va comunque.
	b.add_child(fondo)
	b.set_meta("fondo", fondo)
	fondo.draw.connect(func(): _disegna(fondo, b))
	b.draw.connect(fondo.queue_redraw)
	imposta_veste(b, veste)


## Il bottone del reset (R-GEN-350): la pietra blu con il bordo e la scritta arancio, non l'arancio pieno di cio che si
## compra.
static func vesti_del_reset(b: Button) -> void:
	vesti(b, Veste.BLU)
	b.set_meta("bordo", Stile.C_ACCENTO)
	for nome in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color",
			"font_focus_color"]:
		b.add_theme_color_override(nome, Stile.C_ACCENTO)


## La scritta grande, del carattere dei titoli, dei bottoni in fondo a una pagina.
static func scritta_grande(b: Button) -> void:
	b.add_theme_font_size_override("font_size", Stile.CARATTERE_FORTE_DELLA_FINE)
	b.add_theme_font_override("font", Stile.carattere_dei_titoli())


## Il bottone di una finestra: una pietra con la scritta grande, alta come quelle in fondo a una pagina.
static func pietra(scritta: String, veste: Veste) -> Button:
	var b := Stile.bottone(scritta)
	vesti(b, veste)
	_grande_come_in_fondo(b)
	return b


## La pietra del reset (e di cio che sostituisce la partita), con le stesse misure.
static func pietra_del_reset(scritta: String) -> Button:
	var b := Stile.bottone_del_reset(scritta)
	vesti_del_reset(b)
	_grande_come_in_fondo(b)
	return b


static func _grande_come_in_fondo(b: Button) -> void:
	scritta_grande(b)
	b.custom_minimum_size.y = Stile.ALTEZZA_DEL_BOTTONE_DELLA_SCELTA


static func imposta_veste(b: Button, veste: Veste) -> void:
	b.set_meta("veste", veste)
	var colore := colore_della_scritta(veste)
	for nome in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color",
			"font_focus_color"]:
		b.add_theme_color_override(nome, colore)
	b.add_theme_color_override("font_disabled_color", Stile.C_SPENTO)
	if b.has_meta("fondo"):
		(b.get_meta("fondo") as Control).queue_redraw()


## Il colore delle scritte sopra le facce di una veste accesa.
static func colore_della_scritta(veste: Veste) -> Color:
	match veste:
		Veste.ARANCIO:
			return Stile.C_SU_ACCENTO
		Veste.AVORIO:
			return Stile.C_FONDO
		_:
			return Stile.C_INCHIOSTRO


static func colore_della_veste(veste: Veste) -> Color:
	match veste:
		Veste.ARANCIO:
			return Stile.C_BOTTONE_PRONTO
		Veste.AVORIO:
			return Stile.C_BOTTONE_AVORIO
		_:
			return Stile.C_BOTTONE_BLU


## Il colore pieno; in un bottone spento la parte gia coperta del costo lo riempie da sinistra (meta "coperta", da 0 a 1).
## Con la meta "punte" il bottone finisce a punta ai lati, come una pietra: e quello che apre gli acquisti.
static func _disegna(fondo: Control, b: Button) -> void:
	var colore: Color = Stile.C_BOTTONE_SPENTO if b.disabled else colore_della_veste(b.get_meta("veste"))
	var premuto := DISCESA if b.button_pressed or b.get_draw_mode() == BaseButton.DRAW_PRESSED else 0.0
	var bordo: Color = b.get_meta("bordo", Color(0, 0, 0, 0))
	var coperta: float = b.get_meta("coperta") if b.disabled else 0.0
	disegna_il_bottone(fondo.get_canvas_item(), Rect2(Vector2.ZERO, fondo.size), colore, premuto, bordo, coperta,
		b.get_meta("punte", false))


## Il bottone in un posto qualsiasi, sul disegno "disegno": lo usano i bottoni vestiti qui sopra e quelli del tema
## (stile_di_pietra.gd). "bordo" trasparente e nessun bordo; "coperta" e la parte gia coperta, da 0 a 1.
static func disegna_il_bottone(disegno: RID, posto: Rect2, colore: Color, premuto: float, bordo: Color,
		coperta: float, a_punta := false) -> void:
	var dentro := posto.grow(-premuto)
	var forma := _a_punta(dentro) if a_punta else _tagliato(dentro)
	StileDiPietra.poligono(disegno, forma, colore.darkened(0.12) if premuto > 0.0 else colore)
	if coperta > 0.0:
		var fatta := Rect2(dentro.position, Vector2(dentro.size.x * minf(coperta, 1.0), dentro.size.y))
		for pezzo in Geometry2D.intersect_polygons(forma, PackedVector2Array([fatta.position,
				Vector2(fatta.end.x, fatta.position.y), fatta.end, Vector2(fatta.position.x, fatta.end.y)])):
			if pezzo.size() >= 3:
				StileDiPietra.poligono(disegno, pezzo, Stile.C_PARTE_COPERTA)
	if bordo.a > 0.0:
		var giro := forma.duplicate()
		giro.append(forma[0])
		RenderingServer.canvas_item_add_polyline(disegno, giro, PackedColorArray([bordo]), 3.0, true)


static func _tagliato(r: Rect2) -> PackedVector2Array:
	return StileDiPietra.ottagono(r, minf(TAGLIO, r.size.y * TAGLIO_AL_MASSIMO))


static func _a_punta(r: Rect2) -> PackedVector2Array:
	var t := minf(20.0, r.size.x / 4.0)
	var mezzo := r.get_center().y
	return PackedVector2Array([Vector2(r.position.x + t, r.position.y), Vector2(r.end.x - t, r.position.y),
		Vector2(r.end.x, mezzo), Vector2(r.end.x - t, r.end.y), Vector2(r.position.x + t, r.end.y),
		Vector2(r.position.x, mezzo)])


## Il rombo arancio che dice una cosa nuova (R-COS-2049), grande quanto il suo Control.
static func pietrina() -> Control:
	var p := Control.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.draw.connect(func(): _disegna_la_pietrina(p))
	return p


static func _disegna_la_pietrina(p: Control) -> void:
	disegna_il_rombo(p, p.size / 2.0, minf(p.size.x, p.size.y) / 2.0)


static func disegna_il_rombo(dove: CanvasItem, centro: Vector2, raggio: float, colore := Stile.C_ACCENTO) -> void:
	var largo := raggio * 0.84
	dove.draw_colored_polygon(PackedVector2Array([centro + Vector2(0, -raggio), centro + Vector2(largo, 0),
		centro + Vector2(0, raggio), centro + Vector2(-largo, 0)]), colore)
