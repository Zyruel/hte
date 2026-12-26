class_name PietraDelNodo
extends Control
## Il nodo toccato, grande, in cima al suo foglio (R-COS-2011): la stessa pietra che ha nell'albero, del colore del suo
## stato, con il numero dell'elemento sulla faccia. Sta a cavallo del bordo di roccia del foglio, nella sua conca, che
## disegna SchedaNellAlbero. La pietra e il solido 3D dell'albero (SolidiDellAlbero), in una finestra sua con un nodo solo.

## Il lato del riquadro della pietra, in punti.
const LATO := 132.0
## Quanto del lato prende il solido: il riquadro e largo questa volta il suo raggio.
const RIQUADRO_PER_RAGGIO := 2.7
## Il raggio della pietra a schermo: quanto della mappa copre (R-COS-2066).
const RAGGIO := LATO / RIQUADRO_PER_RAGGIO
## La grandezza del numero sulla faccia davanti.
const CARATTERE_DEL_NUMERO_GRANDE := 40

var _solidi := SolidiDellAlbero.new()
var _numero := Control.new()


func _init(p: Partita, id: String) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(LATO, LATO)
	custom_minimum_size = size
	var stato := AlberoDisegnato.stato_del_nodo(p, id)
	add_child(_solidi)
	_solidi.inquadra(FormaDellAlbero.posizioni()[id],
		Stile.MISURA_DEI_SOLIDI_DELL_ALBERO * FormaDellAlbero.ingrandimento(id) * RIQUADRO_PER_RAGGIO)
	_solidi.metti([id], {id: stato})
	var nodo := Albero.nodo_dell_albero(id)
	var z := Nomi.protoni(String(nodo["nome"])) if nodo["tipo"] == "Elemento" else 0
	if z <= 0 or stato == AlberoDisegnato.Stato.DA_SCOPRIRE:
		return
	var colore := Stile.C_NUMERO_SUL_NODO_NOTO
	if stato == AlberoDisegnato.Stato.APERTO:
		colore = Stile.C_NUMERO_SUL_NODO_APERTO
	elif stato == AlberoDisegnato.Stato.COMPRABILE:
		colore = Stile.C_NUMERO_SUL_NODO_DA_COMPRARE
	_numero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_numero.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_numero.draw.connect(func():
		var font := Stile.carattere_dei_numeri()
		var testo := str(z)
		var largo := font.get_string_size(testo, HORIZONTAL_ALIGNMENT_LEFT, -1, CARATTERE_DEL_NUMERO_GRANDE).x
		_numero.draw_string(font, _numero.size / 2.0 + Vector2(-largo / 2.0, CARATTERE_DEL_NUMERO_GRANDE * 0.35), testo,
			HORIZONTAL_ALIGNMENT_LEFT, -1, CARATTERE_DEL_NUMERO_GRANDE, colore))
	add_child(_numero)
