class_name PaginaDellOrologio
extends ColorRect
## La pagina di un'era dell'orologio delle decadi cosmiche, a tutto schermo (scelta di design "X: a tutto schermo", motivo
## "Un momento"): la forma dei passi del prologo (R-COS-1263), cioe la decade, il nome, il testo e la riga di contorno,
## su un velo scuro. Si apre dopo il riepilogo del reset in cui l'orologio entra nell'era, e dalla schermata Futuro per
## rileggerla; si chiude con un tocco. I testi stanno in testi_del_finale.gd.
##
## Mostra anche le due pagine del Grande Freddo: l'era oscura, sul nero dello spegnimento, e la
## pagina finale (R-COS-1266), con i numeri della partita tra il testo e la riga di contorno.

## Mandato quando la pagina si chiude, con il suo nome: il momento del Grande Freddo passa alla pagina dopo.
signal chiusa(nome: String)

var _decade := Label.new()
var _nome := Label.new()
## Il testo con i tasselli: i nomi degli elementi (l'idrogeno della pagina finale) sono un numero in un quadratino.
var _testo := TestoConTasselli.nuovo("")
## I numeri della pagina finale, in una griglia a due colonne: che cosa e quanti.
var _numeri := GridContainer.new()
var _contorno := Label.new()
var _tocca := Label.new()
var _aperta := ""
## Il tema della pagina, uno per tutti i suoi testi.
var _tema: Theme


func _ready() -> void:
	color = Color(Stile.C_OMBRA, 0.95)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var margini := MarginContainer.new()
	margini.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lato in ["margin_left", "margin_right"]:
		margini.add_theme_constant_override(lato, Stile.MARGINE_DELLA_PAGINA_DELL_OROLOGIO)
	margini.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margini)
	var colonna := VBoxContainer.new()
	colonna.alignment = BoxContainer.ALIGNMENT_CENTER
	colonna.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_PAGINA_DELL_OROLOGIO)
	colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margini.add_child(colonna)
	var tema := Stile.tema()
	_tema = tema
	for l in [_decade, _nome]:
		l.theme = tema
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		colonna.add_child(l)
	# La pagina sta fuori dalle schermate, che hanno il tema: il testo lo prende qui, come le Label.
	_testo.theme = tema
	_testo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colonna.add_child(_testo)
	_numeri.columns = 2
	_numeri.add_theme_constant_override("h_separation", Stile.SPAZIO_TRA_I_NUMERI_DELL_OROLOGIO)
	_numeri.add_theme_constant_override("v_separation", Stile.SPAZIO_TRA_LE_RIGHE_DELL_OROLOGIO)
	_numeri.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colonna.add_child(_numeri)
	for l in [_contorno, _tocca]:
		l.theme = tema
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		colonna.add_child(l)
	_decade.theme_type_variation = "TestoPiccolo"
	_nome.theme_type_variation = "Titolo"
	_contorno.add_theme_color_override("font_color", Stile.C_GUADAGNO)
	_tocca.theme_type_variation = "TestoPiccolo"


## Mostra la pagina con questo nome (una chiave di TestiDelFinale.PAGINE). "momento" vale per l'era oscura nel momento
## del Grande Freddo: il fondo e nero pieno, e la riga in fondo non rimanda a Futuro.
func mostra(nome: String, momento := false) -> void:
	var pagina: Dictionary = TestiDelFinale.PAGINE[nome]
	var d := int(pagina["decade"])
	if d > Finale.GRANDE_FREDDO - 1:
		# L'era oscura comincia oltre la decade 100 (R-COS-414): la decade 101 del codice non si scrive.
		_decade.text = "Oltre la decade 100 · l'universo ha più di 10¹⁰⁰ anni"
	else:
		_decade.text = "Decade %d · l'universo ha %s" % [d, Finale.eta_della_decade(d)]
	_decade.visible = true
	_apri(nome, String(pagina["testo"]), String(pagina["contorno"]), {}, momento)


## Mostra la pagina finale (R-COS-1266, R-COS-1295) con i numeri della partita (Finale.numeri_della_pagina_finale).
func mostra_finale(numeri: Dictionary, momento := false) -> void:
	_decade.visible = false
	_apri(String(TestiDelFinale.PAGINA_FINALE["nome"]), String(TestiDelFinale.PAGINA_FINALE["testo"]),
		String(TestiDelFinale.PAGINA_FINALE["contorno"]), numeri, momento)


func _apri(nome: String, testo: String, contorno: String, numeri: Dictionary, momento: bool) -> void:
	_aperta = nome
	_nome.text = nome
	_testo.text = Nomi.nel_testo(testo)
	_contorno.text = contorno
	_contorno.visible = contorno != ""
	Stile.svuota(_numeri)
	_numeri.visible = not numeri.is_empty()
	if not numeri.is_empty():
		for coppia in [["Elementi nella Tavola", "%d di %d" % [numeri["elementi"], numeri["elementi_tutti"]]],
				["Voci negli album", "%d di %d" % [numeri["voci"], numeri["voci_tutte"]]],
				["Generazioni di stelle", NumeroGrande.da(numeri["generazioni"]).testo()],
				["Achievement", str(numeri["achievement"])]]:
			for i in 2:
				# Intero e non a capo: in una griglia un testo che va a capo non ha una larghezza sua, e si stringe.
				var l := TestoConTasselli.nuovo(coppia[i], "", TestoConTasselli.Modo.INTERO)
				l.theme = _tema
				l.mouse_filter = Control.MOUSE_FILTER_IGNORE
				if i == 1:
					l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
					l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_numeri.add_child(l)
	if momento and numeri.is_empty():
		_tocca.text = "Tocca per continuare."
	elif momento:
		_tocca.text = "Tocca per tornare al Cosmo. Le pagine si rileggono da Futuro."
	else:
		_tocca.text = "Tocca per continuare. La pagina si rilegge da Futuro."
	# Nel momento del Grande Freddo la pagina sta sul nero dello spegnimento; riletta da Futuro, sul velo di sempre.
	color = Color.BLACK if momento else Color(Stile.C_OMBRA, 0.95)
	visible = true


## Chiude la pagina, come un tocco: anche dal gesto indietro (principale.indietro).
func chiudi() -> void:
	visible = false
	chiusa.emit(_aperta)


func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.pressed:
		accept_event()
		chiudi()
