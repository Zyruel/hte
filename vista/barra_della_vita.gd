class_name BarraDellaVita
extends Control
## In fondo alla Run (R-COS-2222, R-COS-2399): quanto la stella e fatta, in percentuale e con una linea, che cosa succede
## dopo, e la metallicita che il reset darebbe adesso. Sta ferma nello stesso posto in tutte e due le viste. Legge la
## partita e non fa conti (R-GEN-327). Non prende i tocchi: il dito sul cuore arriva alla stella anche passando di qui.

const ALTEZZA_DELLA_LINEA := 8.0
const STACCO := 8.0
const STACCO_DAL_PERCENTO := 20.0

## La riga in piu, quando c'e: quanto e cresciuto il nucleo dell'intermedia dopo l'avviso (R-COS-2258).
var frase := TestoConTasselli.nuovo("", "TestoPiccolo", TestoConTasselli.Modo.A_CAPO)
var percento := TestoConTasselli.nuovo("", "PercentoDellaBarra", TestoConTasselli.Modo.INTERO)
var poi := TestoConTasselli.nuovo("", "RunDettaglio", TestoConTasselli.Modo.INTERO)
var premio := TestoConTasselli.nuovo("", "ScorteSottoLaStella", TestoConTasselli.Modo.INTERO)
var _quota := 0.0
var _cima_della_linea := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for t: TestoConTasselli in [frase, percento, poi, premio]:
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(t)


func aggiorna(partita: Partita) -> void:
	frase.text = TestoDelCuore.frase(partita)
	frase.visible = frase.text != ""
	percento.text = TestoDelCuore.percento(partita)
	poi.text = TestoDelCuore.poi(partita)
	# Da pieno la riga dice che cosa fare: si legge come il resto, non come una nota.
	Stile.colore(poi, "font_color", Stile.C_INCHIOSTRO if partita.avviso else Stile.C_SPENTO)
	premio.text = "%s %s" % [TestoConTasselli.STELLINA, TestoDelCuore.premio(partita)]
	var quota := TestoDelCuore.quota(partita)
	if quota != _quota:
		_quota = quota
		queue_redraw()


## Mette le scritte per una barra larga "larga" e restituisce quanto e alta.
func disponi(larga: float) -> float:
	var y := 0.0
	if frase.visible:
		frase.size = Vector2(larga, 0.0)
		var alta := frase.get_combined_minimum_size().y
		frase.position = Vector2.ZERO
		frase.size = Vector2(larga, alta)
		y = alta
	var grande := percento.get_combined_minimum_size()
	percento.position = Vector2(0.0, y)
	percento.size = grande
	# Le altre due stanno sulla riga di base del numero.
	var base := y + grande.y - Stile.carattere_dei_numeri().get_descent(Stile.CARATTERE_DELLA_PERCENTUALE)
	var suo := premio.get_combined_minimum_size()
	premio.position = Vector2(larga - suo.x, base - suo.y
		+ Stile.carattere_dei_numeri().get_descent(Stile.CARATTERE_DELLE_SCORTE))
	premio.size = suo
	var piccolo := poi.get_combined_minimum_size()
	poi.position = Vector2(grande.x + STACCO_DAL_PERCENTO, base - piccolo.y
		+ Stile.carattere_del_testo().get_descent(Stile.CARATTERE_DELLA_RUN))
	poi.size = piccolo
	y += grande.y + STACCO
	if y != _cima_della_linea:
		_cima_della_linea = y
		queue_redraw()
	size = Vector2(larga, y + ALTEZZA_DELLA_LINEA)
	return size.y


func _draw() -> void:
	var linea := Rect2(0.0, _cima_della_linea, size.x, ALTEZZA_DELLA_LINEA)
	draw_rect(linea, Stile.C_TASSELLO)
	draw_rect(Rect2(linea.position, Vector2(size.x * _quota, ALTEZZA_DELLA_LINEA)), Stile.C_INCHIOSTRO)
