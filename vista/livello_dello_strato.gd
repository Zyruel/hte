class_name LivelloDelloStrato
extends Control
## Il livello di un generatore nella sua riga degli acquisti, con quanto manca al prossimo raddoppio (R-COS-2427): "Liv.
## 39" in alto a destra, con accanto due frecce in cerchio se il generatore si compra da solo; sotto il nome una linea lunga quanto la riga, che si riempie da un raddoppio all'altro, e sotto la
## linea "×2 al 50". La cattura lenta non raddoppia, e ha il solo livello. Legge i numeri che gli si danno, senza fare
## conti (R-GEN-327).

const SPESSORE := 4.0
## Le due frecce, larghe cosi, e lo spazio tra loro e il livello.
const AUTOMATICO := 26.0
const STACCO_DELL_AUTOMATICO := 8.0

var _livello := ""
var _raddoppio := ""
var _quota := 0.0
var _da_solo := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## "raddoppio" e il livello del prossimo raddoppio, 0 se non ce n'e; "quota" quanto della strada dal raddoppio di prima
## e fatta, da 0 a 1; "da_solo" se si compra da solo.
func mostra(livello: int, raddoppio: int, quota: float, da_solo: bool) -> void:
	var scritta := "Liv. %d" % livello
	var al := "" if raddoppio == 0 else "×2 %s%d" % [Nomi.davanti_al_numero("al", str(raddoppio)), raddoppio]
	if scritta == _livello and al == _raddoppio and quota == _quota and da_solo == _da_solo:
		return
	_livello = scritta
	_raddoppio = al
	_quota = quota
	_da_solo = da_solo
	queue_redraw()


## Quanto posto prendono il livello e le due frecce, a destra del nome.
func largo_in_testa() -> float:
	var frecce := AUTOMATICO + STACCO_DELL_AUTOMATICO if _da_solo else 0.0
	return _largo_del_livello() + frecce


func _largo_del_livello() -> float:
	return Stile.carattere_dei_numeri().get_string_size(_livello, HORIZONTAL_ALIGNMENT_LEFT, -1,
		Stile.CARATTERE_NELLA_RIGA).x


## Quanto posto prende "×2 al 50", a destra dei potenziamenti.
func largo_del_raddoppio() -> float:
	return Stile.carattere_del_testo().get_string_size(_raddoppio, HORIZONTAL_ALIGNMENT_LEFT, -1,
		Stile.CARATTERE_NELLA_RIGA).x


func _draw() -> void:
	_a_destra(_livello, Stile.carattere_dei_numeri(), 0.0, VistaStrati.ALTEZZA_DEL_NOME, Stile.C_INCHIOSTRO)
	if _da_solo:
		Icone.disegna(self, "Automatico", Vector2(size.x - largo_in_testa() + AUTOMATICO / 2.0,
			VistaStrati.ALTEZZA_DEL_NOME / 2.0), AUTOMATICO / 2.0)
	if _raddoppio == "":
		return
	_a_destra(_raddoppio, Stile.carattere_del_testo(), VistaStrati.SOPRA_I_POTENZIAMENTI, VistaStrati.ALTEZZA_DEI_POTENZIAMENTI,
		Stile.C_SPENTO)
	var linea := Rect2(0.0, VistaStrati.ALTEZZA_DEL_NOME + (VistaStrati.ALTEZZA_DELLA_LINEA - SPESSORE) / 2.0,
		size.x, SPESSORE)
	draw_rect(linea, Stile.C_TASSELLO)
	draw_rect(Rect2(linea.position, Vector2(linea.size.x * _quota, SPESSORE)), Stile.C_INCHIOSTRO)


func _a_destra(scritta: String, carattere: Font, sopra: float, alto: float, colore: Color) -> void:
	var grande := Stile.CARATTERE_NELLA_RIGA
	var largo := carattere.get_string_size(scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, grande).x
	draw_string(carattere, Vector2(size.x - largo, sopra + (alto + carattere.get_ascent(grande) - carattere.get_descent(grande)) / 2.0),
		scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, grande, colore)
