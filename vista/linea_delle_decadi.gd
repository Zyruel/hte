class_name LineaDelleDecadi
extends Control
## La linea delle decadi cosmiche (R-COS-487): una sola linea dalla decade 10 a oltre la 100, in scala di decadi, cioe a
## passo uguale per ogni decade. Le ere sono fasce, le tappe sono tacche, e la parte fatta e accesa fino alla decade di
## adesso, con un segno sopra. Una tacca toccata manda "tappa_toccata" con la sua decade: la schermata Futuro mostra le
## righe delle tappe di quella decade (R-COS-1265). Legge la logica (finale.gd) senza rifare i conti.

signal tappa_toccata(decade_della_tacca: int)

## La prima e l'ultima decade della linea: l'ultima e quella del Grande Freddo, oltre la 100.
const PRIMA := 10
const ULTIMA := Finale.GRANDE_FREDDO
## Le fasce delle ere, dalla piu chiara alla piu buia: il futuro si spegne.
const COLORI_DELLE_ERE := [Color("#3a4f86"), Color("#4b3f73"), Color("#2c2a48"), Color("#191a28")]

var decade := PRIMA
var aperto := false


static func nuova() -> LineaDelleDecadi:
	var l := LineaDelleDecadi.new()
	l.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DELLA_LINEA_DELLE_DECADI)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


## Cambia la decade e ridisegna solo se e cambiata (R-GEN-320).
func mostra(decade_: int, aperto_: bool) -> void:
	if decade_ == decade and aperto_ == aperto:
		return
	decade = decade_
	aperto = aperto_
	queue_redraw()


## Dove sta una decade sulla linea: a passo uguale, con un margine ai due lati per le tacche.
func x_della_decade(d: float) -> float:
	var margine := Stile.MARGINE_DELLA_LINEA_DELLE_DECADI
	return margine + (size.x - 2.0 * margine) * (d - PRIMA) / float(ULTIMA - PRIMA)


func _draw() -> void:
	var alto := size.y * 0.30
	var basso := size.y * 0.62
	for i in Finale.ERE.size():
		var da := float(Finale.ERE[i][1])
		var a := float(Finale.ERE[i + 1][1]) if i + 1 < Finale.ERE.size() else float(ULTIMA) + 0.6
		draw_rect(Rect2(x_della_decade(da), alto, x_della_decade(a) - x_della_decade(da), basso - alto), COLORI_DELLE_ERE[i])
	if aperto:
		var fino := x_della_decade(float(decade))
		var fatta := Color(Stile.C_ACCENTO, 0.35)
		draw_rect(Rect2(x_della_decade(PRIMA), alto, fino - x_della_decade(PRIMA), basso - alto), fatta)
		var punta := PackedVector2Array([Vector2(fino, alto - 3.0), Vector2(fino - 6.0, alto - 13.0), Vector2(fino + 6.0, alto - 13.0)])
		draw_colored_polygon(punta, Stile.C_ACCENTO)
	for t in TestiDelFinale.TAPPE:
		var x := x_della_decade(float(t["decade"]))
		var raggiunta := aperto and int(t["decade"]) <= decade
		draw_line(Vector2(x, alto - 4.0), Vector2(x, basso + 4.0), Stile.C_INCHIOSTRO if raggiunta else Stile.C_SPENTO, 2.0)
	var carattere := Stile.carattere_dei_numeri()
	for d in [10, 37, 68, 100]:
		# Il numero sta centrato sulla sua decade, ma dentro la linea: il primo e l'ultimo non escono dai bordi.
		var largo := carattere.get_string_size(str(d), HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO).x
		var x := clampf(x_della_decade(float(d)) - largo / 2.0, 0.0, size.x - largo)
		draw_string(carattere, Vector2(x, size.y - 4.0), str(d), HORIZONTAL_ALIGNMENT_LEFT,
			-1, Stile.CARATTERE_PICCOLO, Stile.C_SPENTO)


## Un tocco vicino a una tacca raggiunta manda la sua tappa: la piu vicina, entro la misura del tocco.
func _gui_input(evento: InputEvent) -> void:
	if not (evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT):
		return
	var migliore := -1
	var distanza := Stile.MISURA_DEL_TOCCO / 2.0
	for i in TestiDelFinale.TAPPE.size():
		var t: Dictionary = TestiDelFinale.TAPPE[i]
		if not aperto or int(t["decade"]) > decade:
			continue
		var dx := absf(evento.position.x - x_della_decade(float(t["decade"])))
		if dx <= distanza:
			distanza = dx
			migliore = i
	if migliore >= 0:
		tappa_toccata.emit(int(TestiDelFinale.TAPPE[migliore]["decade"]))
		accept_event()
