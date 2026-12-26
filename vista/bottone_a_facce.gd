class_name BottoneAFacce
## I bottoni a facce della Run e della fine della run (R-COS-1970, R-COS-2038): ottagonali, come pietre tagliate. Tre vesti:
## arancio quando compra (R-GEN-350), avorio per la prossima cosa da fare, blu per il resto. Spento, tutti sono uguali.
## Il disegno sta in un Control sotto il bottone (show_behind_parent), cosi la scritta, sia quella del Button sia i due
## testi dei bottoni a due righe, gli sta sopra.

enum Veste { ARANCIO, AVORIO, BLU }

## Le misure delle facce sono quelle del bottone dello strato (stile.gd, 224 x 104): con un'altezza minore si stringono in proporzione,
## con una maggiore o una larghezza qualsiasi restano le stesse, cosi la pietra piccola e quella larga hanno lo stesso taglio.
const ALTEZZA_DEL_DISEGNO := 104.0
## Quanto il bottone premuto scende, in punti del disegno, e quanto spazio prende in fondo la sua ombra.
const DISCESA := 4.0
const OMBRA := 10.0


## Veste un bottone che c'e gia: via gli stili di Godot, sotto le facce, la scritta del colore della veste.
static func vesti(b: Button, veste: Veste) -> void:
	for stato in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		var vuoto := StyleBoxEmpty.new()
		# L'ombra in fondo non fa parte della faccia: la scritta sta nel mezzo di cio che sopra.
		vuoto.content_margin_bottom = OMBRA
		vuoto.content_margin_left = Stile.MARGINE_AI_LATI_DEL_BOTTONE_A_FACCE
		vuoto.content_margin_right = Stile.MARGINE_AI_LATI_DEL_BOTTONE_A_FACCE
		b.add_theme_stylebox_override(stato, vuoto)
	b.focus_mode = Control.FOCUS_NONE
	# Nel bottone a due righe i testi stanno nel mezzo della faccia, non sopra la sua ombra in fondo.
	if b.has_meta("sopra"):
		(b.get_meta("sopra") as Control).get_parent_control().offset_bottom = -(OMBRA - 2.0)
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
	b.add_theme_color_override("font_disabled_color", Stile.C_INCHIOSTRO)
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


static func facce(veste: Veste) -> Array:
	match veste:
		Veste.ARANCIO:
			return Stile.FACCE_DEL_BOTTONE_PRONTO
		Veste.AVORIO:
			return Stile.FACCE_DEL_BOTTONE_AVORIO
		_:
			return Stile.FACCE_DEL_BOTTONE_BLU


## L'ombra, la faccia, la luce sopra, la luce a sinistra e il mezzo; in un bottone spento la parte gia coperta del costo
## riempie il mezzo (meta "coperta", da 0 a 1).
static func _disegna(fondo: Control, b: Button) -> void:
	var colori: Array = Stile.FACCE_DEL_BOTTONE_SPENTO if b.disabled else facce(b.get_meta("veste"))
	var premuto := DISCESA if b.button_pressed or b.get_draw_mode() == BaseButton.DRAW_PRESSED else 0.0
	var bordo: Color = b.get_meta("bordo", Color(0, 0, 0, 0))
	var coperta: float = b.get_meta("coperta") if b.disabled else 0.0
	disegna_le_facce(fondo.get_canvas_item(), Rect2(Vector2.ZERO, fondo.size), colori, premuto, bordo, coperta)


## La pietra in un posto qualsiasi, sul disegno "disegno": la usano i bottoni vestiti qui sopra e quelli del tema
## (stile_di_pietra.gd). "bordo" trasparente e nessun bordo; "coperta" e la parte del mezzo gia coperta, da 0 a 1.
static func disegna_le_facce(disegno: RID, posto: Rect2, colori: Array, premuto: float, bordo: Color,
		coperta: float) -> void:
	# Un posto stretto o basso stringe le facce in proporzione, perche non si incrocino.
	var k := minf(1.0, minf(posto.size.x, posto.size.y) / ALTEZZA_DEL_DISEGNO)
	var sx := 2.0 * k
	var dx := posto.size.x - 2.0 * k
	var alto := 4.0 * k
	var basso := posto.size.y - 2.0 * k
	var faccia_bassa := basso - OMBRA * k
	var taglio_x := 18.0 * k
	var taglio_y := 24.0 * k
	var lati := 22.0 * k
	var poligono := func(punti: Array, colore: Color, giu: float):
		var p := PackedVector2Array()
		for q in punti:
			p.append(posto.position + q + Vector2(0.0, giu))
		StileDiPietra.poligono(disegno, p, colore)
	poligono.call([Vector2(sx + taglio_x, alto), Vector2(dx - taglio_x, alto), Vector2(dx, alto + taglio_y),
		Vector2(dx, basso - lati), Vector2(dx - taglio_x, basso), Vector2(sx + taglio_x, basso),
		Vector2(sx, basso - lati), Vector2(sx, alto + taglio_y)], colori[0], 0.0)
	poligono.call([Vector2(sx + taglio_x, alto), Vector2(dx - taglio_x, alto), Vector2(dx, alto + taglio_y),
		Vector2(dx, faccia_bassa - lati), Vector2(dx - taglio_x, faccia_bassa), Vector2(sx + taglio_x, faccia_bassa),
		Vector2(sx, faccia_bassa - lati), Vector2(sx, alto + taglio_y)], colori[1], premuto)
	var orlo_x := 34.0 * k
	var orlo_y := 14.0 * k
	var mezzo_sx := sx + orlo_x
	var mezzo_dx := dx - orlo_x
	var mezzo_alto := alto + orlo_y
	var mezzo_basso := faccia_bassa - orlo_y
	poligono.call([Vector2(sx + taglio_x, alto), Vector2(dx - taglio_x, alto), Vector2(mezzo_dx, mezzo_alto),
		Vector2(mezzo_sx, mezzo_alto)], colori[2], premuto)
	poligono.call([Vector2(sx + taglio_x, alto), Vector2(mezzo_sx, mezzo_alto), Vector2(mezzo_sx, mezzo_basso),
		Vector2(sx + taglio_x, faccia_bassa), Vector2(sx, faccia_bassa - lati), Vector2(sx, alto + taglio_y)],
		colori[3], premuto)
	poligono.call([Vector2(mezzo_sx, mezzo_alto), Vector2(mezzo_dx, mezzo_alto), Vector2(mezzo_dx, mezzo_basso),
		Vector2(mezzo_sx, mezzo_basso)], colori[4], premuto)
	if bordo.a > 0.0:
		var giro := PackedVector2Array()
		for q in [Vector2(sx + taglio_x, alto), Vector2(dx - taglio_x, alto), Vector2(dx, alto + taglio_y),
				Vector2(dx, faccia_bassa - lati), Vector2(dx - taglio_x, faccia_bassa),
				Vector2(sx + taglio_x, faccia_bassa), Vector2(sx, faccia_bassa - lati), Vector2(sx, alto + taglio_y),
				Vector2(sx + taglio_x, alto)]:
			giro.append(posto.position + q)
		RenderingServer.canvas_item_add_polyline(disegno, giro, PackedColorArray([bordo]), 3.0, true)
	if coperta > 0.0:
		var fino := mezzo_sx + (mezzo_dx - mezzo_sx) * minf(coperta, 1.0)
		poligono.call([Vector2(mezzo_sx, mezzo_alto), Vector2(fino, mezzo_alto), Vector2(fino, mezzo_basso),
			Vector2(mezzo_sx, mezzo_basso)], Stile.C_PARTE_COPERTA, premuto)


## La pietrina arancio che dice una cosa nuova (R-COS-2049): a facce, grande quanto il suo Control.
static func pietrina() -> Control:
	var p := Control.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.draw.connect(func(): _disegna_la_pietrina(p))
	return p


static func _disegna_la_pietrina(p: Control) -> void:
	var m := p.size / 2.0
	var r := minf(m.x, m.y)
	var punti := PackedVector2Array()
	for i in 8:
		punti.append(m + Vector2.from_angle(TAU * (i + 0.5) / 8.0) * r)
	var colori: Array = Stile.FACCE_DEL_BOTTONE_PRONTO
	p.draw_colored_polygon(punti, colori[1])
	# La faccia in luce, in alto a sinistra, e quella in ombra, in basso a destra.
	p.draw_colored_polygon(PackedVector2Array([m, punti[4], punti[5], punti[6]]), colori[2])
	p.draw_colored_polygon(PackedVector2Array([m, punti[0], punti[1], punti[2]]), colori[0])
	p.draw_colored_polygon(PackedVector2Array([m, punti[6], punti[7], punti[0]]), colori[4])
