class_name PrologoASchermo
extends Control
## Il prologo a schermo (R-GEN-424): la scena di un passo su tutto lo schermo, sul buio, e sopra, nella meta bassa,
## il nome del passo, il testo e la riga di contorno, scritti al centro senza lastra, con dietro un velo scuro. In
## fondo la barra a tacche, un tratto per frase (R-GEN-418). Le regole le tiene la logica (logica/prologo.gd): qui
## si passano i tocchi e si mostra che cosa dice.
##
## Prende tutti i tocchi dello schermo: sotto ci sono la Run, trasparente, e il suo ingranaggio, che nel prologo non
## si toccano (R-GEN-423). Quando il prologo finisce manda "finito"; il passaggio al Cosmo lo fa principale.gd
## (R-GEN-426), che mette anche la nube 3D della stella sotto la scena del passo 5.

## Il prologo e finito: l'ultimo tocco dopo il passo 5.
signal finito

## La scena va fluida, a ogni fotogramma (R-GEN-460); con le animazioni ridotte (R-GEN-458) a scatti, 15 passi al secondo,
## come la nube dell'innesco.
const PASSI_AL_SECONDO := 15.0
## Le frasi sotto la barra (R-GEN-424).
const AIUTO_DURANTE := "Tocca o tieni premuto per andare avanti"
const AIUTO_A_BARRA_PIENA := "Tocca per il passo dopo"

var prologo: Prologo
var _scena := ScenaDelPrologo.new()
var _velo := Control.new()
var _colonna := VBoxContainer.new()
var _nome := TestoConTasselli.nuovo("", "Titolo")
var _testo := TestoConTasselli.nuovo("")
var _contorno := TestoConTasselli.nuovo("", "TestoPiccolo")
var _barra := Control.new()
var _aiuto := TestoConTasselli.nuovo("", "TestoPiccolo")
## Vero mentre il dito tiene premuto lo schermo.
var premuto := false
## Quanto e andata avanti la scena: insegue la barra in un quarto di secondo circa, cosi un tocco non la fa saltare.
var _avanzamento := 0.0
var _dall_ultimo_passo_della_scena := 0.0
var _finito := false


func _init(il_prologo: Prologo) -> void:
	prologo = il_prologo


func _ready() -> void:
	theme = Stile.tema()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# STOP: il prologo ferma ogni tocco, e la Run sotto non lo riceve.
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_scena)
	_scena.passo = prologo.passo
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_velo.draw.connect(_disegna_il_velo)
	add_child(_velo)
	_colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_colonna.add_theme_constant_override("separation", 14)
	for t: TestoConTasselli in [_nome, _testo, _contorno, _aiuto]:
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Il contorno si legge come un a parte: piccolo e nel colore spento, come nelle schede (R-GEN-387).
	_contorno.add_theme_color_override("font_color", Stile.C_SPENTO)
	for t in [_nome, _testo, _contorno]:
		_colonna.add_child(t)
	add_child(_colonna)
	_barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barra.draw.connect(_disegna_la_barra)
	add_child(_barra)
	add_child(_aiuto)
	resized.connect(_disponi)
	_aggiorna_il_testo()
	_disponi()


## Il dito sullo schermo: un tocco quando si appoggia, e "premuto" finche resta giu (R-GEN-418). Su Android il
## tocco arriva come un clic del mouse: Godot lo traduce da solo.
func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		premuto = evento.pressed
		if evento.pressed:
			tocca()
		accept_event()


## Un tocco: la logica dice che cosa e cambiato, e lo schermo lo segue.
func tocca() -> void:
	if _finito:
		return
	_mostra(prologo.tocca())


func _mostra(esito: String) -> void:
	match esito:
		Prologo.FRASE:
			_aggiorna_il_testo()
		Prologo.PASSO:
			_avanzamento = 0.0
			_scena.avanzamento = 0.0
			_scena.passo = prologo.passo
			_aggiorna_il_testo()
		Prologo.FINE:
			_finito = true
			premuto = false
			finito.emit()
	_barra.queue_redraw()


func _process(delta: float) -> void:
	if _finito:
		return
	if premuto:
		_mostra(prologo.tieni_premuto(delta))
		_barra.queue_redraw()
	_avanzamento += (prologo.quota() - _avanzamento) * minf(1.0, delta * 4.0)
	# La scena cambia a ogni fotogramma; con le animazioni ridotte solo a scatti di 1/15 di secondo, e tra uno e
	# l'altro lo schermo non si ridisegna.
	_dall_ultimo_passo_della_scena += delta
	if not RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE) or _dall_ultimo_passo_della_scena >= 1.0 / PASSI_AL_SECONDO:
		_scena.avanzamento = _avanzamento
		_scena.tempo += _dall_ultimo_passo_della_scena
		_dall_ultimo_passo_della_scena = 0.0


## Quanto si e raccolta la nube del passo 5, da 0 a 1: come la nebbia della scena (scena_del_prologo.gd).
func raccolta_della_nube() -> float:
	return minf(1.0, _scena.avanzamento * 1.2) if prologo.passo == Prologo.PASSI.size() - 1 else 0.0


## Vero nel passo 5, quando sotto la scena si vede la nube 3D della stella.
func mostra_la_nube() -> bool:
	return prologo.passo == Prologo.PASSI.size() - 1


## Dove sta la nube del passo 5: al centro della scena, grande quanto "misura", la scena della stella nella Run,
## cosi alla fine del prologo la nube va al suo posto senza cambiare grandezza (R-GEN-426). Mentre si raccoglie
## cresce da un terzo.
func rettangolo_della_nube(misura: Vector2) -> Rect2:
	var grande := misura * lerpf(0.35, 1.0, raccolta_della_nube())
	var centro := Vector2(size.x / 2.0, size.y * Stile.CENTRO_DELLA_SCENA_DEL_PROLOGO)
	return Rect2(centro - grande / 2.0, grande)


func _aggiorna_il_testo() -> void:
	_nome.text = Nomi.nel_testo(prologo.nome())
	_testo.text = Nomi.nel_testo(" ".join(prologo.frasi_mostrate()))
	_contorno.text = Nomi.nel_testo(prologo.contorno()) if prologo.contorno_mostrato() else ""
	_contorno.visible = prologo.contorno_mostrato()
	_aiuto.text = AIUTO_A_BARRA_PIENA if prologo.barra_piena() else AIUTO_DURANTE


func _disponi() -> void:
	var margine := Stile.MARGINE_DEL_TESTO_DEL_PROLOGO
	_colonna.position = Vector2(margine, size.y * Stile.INIZIO_DEL_TESTO_DEL_PROLOGO)
	_colonna.size = Vector2(size.x - 2.0 * margine, 0.0)
	# Prima la larghezza, poi l'altezza: un testo che va a capo e alto quanto le righe che gli servono in quella
	# larghezza, e senza larghezza andrebbe a capo a ogni parola.
	_aiuto.size = Vector2(size.x - 2.0 * margine, 0.0)
	var altezza_dell_aiuto := _aiuto.get_combined_minimum_size().y
	_aiuto.position = Vector2(margine, size.y - margine - altezza_dell_aiuto)
	_aiuto.size = Vector2(size.x - 2.0 * margine, altezza_dell_aiuto)
	_barra.position = Vector2(margine, _aiuto.position.y - 14.0 - Stile.ALTEZZA_DELLA_BARRA_DELLA_TEMPERATURA)
	_barra.size = Vector2(size.x - 2.0 * margine, Stile.ALTEZZA_DELLA_BARRA_DELLA_TEMPERATURA)
	_velo.queue_redraw()


## Il velo scuro dietro le parole: trasparente in alto, pieno sotto (R-GEN-424). Un poligono con un colore per
## vertice: Godot sfuma i colori tra i vertici.
func _disegna_il_velo() -> void:
	var sopra := size.y * Stile.INIZIO_DEL_VELO_DEL_PROLOGO
	var pieno := size.y * Stile.VELO_PIENO_DEL_PROLOGO
	var scuro := Stella.FONDO
	scuro.a = Stile.SCURO_DEL_VELO_DEL_PROLOGO
	var chiaro := Stella.FONDO
	chiaro.a = 0.0
	_velo.draw_polygon(PackedVector2Array([Vector2(0, sopra), Vector2(size.x, sopra), Vector2(size.x, pieno), Vector2(0, pieno)]),
		PackedColorArray([chiaro, chiaro, scuro, scuro]))
	_velo.draw_rect(Rect2(0, pieno, size.x, size.y - pieno), scuro)


## La barra a tacche: il fondo, la parte piena in arancio e una tacca a ogni frase (R-GEN-418).
func _disegna_la_barra() -> void:
	var tutta := Rect2(Vector2.ZERO, _barra.size)
	_barra.draw_rect(tutta, Stile.C_TASSELLO)
	_barra.draw_rect(Rect2(Vector2.ZERO, Vector2(_barra.size.x * prologo.quota(), _barra.size.y)), Stile.C_ACCENTO)
	var tratti := prologo.tratti()
	for k in range(1, tratti):
		var x := _barra.size.x * k / tratti
		_barra.draw_line(Vector2(x, 0), Vector2(x, _barra.size.y), Stella.FONDO, 3.0)
