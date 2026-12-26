class_name StrisciaDellaDiscesa
extends Control
## La striscia in testa alla discesa (prompt 138, R-COS-2076): le zone una attaccata all'altra, fino alla prima chiusa,
## larga ognuna quanto e alta la zona; un segno attorno a quella in cui si e, una pietrina arancio dove c'e da comprare,
## e un tocco porta li.

## Mandato quando si tocca il segmento di una zona.
signal toccata(zona: int)

## I segmenti, uno per zona che si vede: {"peso": la larghezza relativa, "colore", "di_adesso", "da_comprare"}.
var tappe: Array = []


func _init() -> void:
	custom_minimum_size = Vector2(0.0, Stile.ALTEZZA_DELLA_STRISCIA)
	mouse_filter = Control.MOUSE_FILTER_STOP


## Le zone da mostrare, fino alla prima chiusa dopo l'ultima che il giocatore conosce, con la zona in cui si e e quelle dove
## c'e da comprare. "comprabili" sono gli id dei nodi che si possono comprare, "fine" il fondo di cio che si guarda.
static func tappe_di(accese: Array, di_adesso: int, comprabili: Array, fine: float) -> Array:
	var quali := []
	var zone_con_un_acquisto := comprabili.map(func(id): return ZoneDellAlbero.zona_del_nodo(id))
	for i in ZoneDellAlbero.ZONE.size():
		if i > 0 and ZoneDellAlbero.cima(i) >= fine:
			break
		var alta := (ZoneDellAlbero.fondo(i) - ZoneDellAlbero.cima(i)) / FormaDellAlbero.SCALA
		var colore: Color = ZoneDellAlbero.ZONE[i]["colore"] if accese[i] else Stile.C_BORDO
		quali.append({"peso": clampf(alta / 300.0, 0.7, 2.2), "colore": colore, "di_adesso": i == di_adesso,
			"da_comprare": i in zone_con_un_acquisto})
	return quali


func mostra(nuove: Array) -> void:
	if str(nuove) == str(tappe):
		return
	tappe = nuove
	queue_redraw()


## Il riquadro del segmento i in larghezza, da sinistra a destra.
func rettangolo(i: int) -> Rect2:
	var totale := 0.0
	for t in tappe:
		totale += t["peso"]
	var x := 0.0
	for k in i:
		x += size.x * tappe[k]["peso"] / totale
	return Rect2(x, 0.0, size.x * tappe[i]["peso"] / totale, size.y)


func _draw() -> void:
	var mezzo := size.y / 2.0
	var adesso := -1
	for i in tappe.size():
		var r := rettangolo(i)
		draw_colored_polygon(_segmento(r.position.x, r.end.x, Stile.SEGMENTO_DELLA_STRISCIA, i == 0,
			i == tappe.size() - 1), tappe[i]["colore"])
		if tappe[i]["di_adesso"]:
			adesso = i
	# Il segno sta sopra le zone vicine, cosi si disegna dopo tutte: una pietra chiara a punte, con dentro il colore
	# della zona.
	if adesso >= 0:
		var r := rettangolo(adesso)
		var filo := Stile.SPESSORE_DEL_SEGNO_DELLA_ZONA
		var largo := maxf(r.size.x, Stile.LARGHEZZA_MINIMA_DEL_SEGNO)
		var da := clampf(r.get_center().x - largo / 2.0, 0.0, size.x - largo)
		draw_colored_polygon(_segmento(da, da + largo, Stile.SEGNO_DELLA_ZONA_DI_ADESSO, true, true), Stile.C_INCHIOSTRO)
		draw_colored_polygon(_segmento(da + filo, da + largo - filo, Stile.SEGNO_DELLA_ZONA_DI_ADESSO - 2.0 * filo,
			true, true), tappe[adesso]["colore"])
	var raggio := Stile.RAGGIO_DELLA_PIETRINA_DELLA_STRISCIA
	for i in tappe.size():
		if not tappe[i]["da_comprare"]:
			continue
		var q := Vector2(rettangolo(i).get_center().x, mezzo)
		draw_colored_polygon(PackedVector2Array(PezziDelFondale.rombo(q.x, q.y, raggio + 3.0)), Stile.C_SU_ACCENTO)
		draw_colored_polygon(PackedVector2Array(PezziDelFondale.rombo(q.x, q.y, raggio)), Stile.C_ACCENTO)


## Un pezzo della striscia, alto "alto" attorno al mezzo, con la punta ai capi che ne hanno: le zone stanno attaccate, e
## la striscia intera e una barra a punte.
func _segmento(da: float, a: float, alto: float, punta_a_sinistra: bool, punta_a_destra: bool) -> PackedVector2Array:
	var mezzo := size.y / 2.0
	# La punta non passa un quarto del pezzo: su uno stretto, due punte lunghe farebbero un rombo.
	var punta := minf(alto / 2.0, (a - da) / 4.0)
	var sinistra := punta if punta_a_sinistra else 0.0
	var destra := punta if punta_a_destra else 0.0
	var punti := PackedVector2Array([Vector2(da + sinistra, mezzo - alto / 2.0), Vector2(a - destra, mezzo - alto / 2.0)])
	if punta_a_destra:
		punti.append(Vector2(a, mezzo))
	punti.append(Vector2(a - destra, mezzo + alto / 2.0))
	punti.append(Vector2(da + sinistra, mezzo + alto / 2.0))
	if punta_a_sinistra:
		punti.append(Vector2(da, mezzo))
	return punti


func _gui_input(evento: InputEvent) -> void:
	if not (evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT and not evento.pressed):
		return
	for i in tappe.size():
		if rettangolo(i).has_point(evento.position):
			toccata.emit(i)
			accept_event()
			return
