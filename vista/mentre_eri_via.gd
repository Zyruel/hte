class_name MentreEriVia
extends Control
## Che cosa e successo mentre il giocatore era via (R-COS-2286, R-COS-2408), detto sulla stella: nella vista degli acquisti
## ogni riga dice quanto e arrivato del suo elemento, al posto di quanto ce n'e, e qui stanno il titolo con il tempo e
## l'invito a continuare. Un tocco, dove si vuole, chiude. Quando c'e altro da leggere (i reset, le ricette, le novae)
## resta la finestra di interfaccia.gd.

signal chiusa

## L'assenza che si sta dicendo.
var esito_a_schermo := {}

var _colonna := VBoxContainer.new()
var _quanto := Stile.testo("", "TestoPiccolo")
var _continua := Stile.testo("Tocca per continuare", "Testo")


func _init() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_colonna.add_theme_constant_override("separation", 0)
	_colonna.add_child(Stile.testo("Mentre eri via", "Titolo"))
	_colonna.add_child(_quanto)
	add_child(_colonna)
	_continua.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_continua)
	for figlio in _colonna.get_children() + [_continua]:
		figlio.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Il tempo passato, e quanto ne conta quando non conta tutto (R-COS-987).
static func quanto_tempo(esito: Dictionary) -> String:
	var via := Interfaccia._durata(esito["secondi_via"])
	if esito["secondi_via"] <= esito["secondi_contati"] + 1.0:
		return via
	return "%s, ne contano %s ore" % [via, Stile.decimale(esito["secondi_contati"] / 3600.0)]


## Due assenze di fila come una sola: chi torna e riparte prima di toccare legge il tempo e i guadagni di tutte e due. Le
## note (i reset, le ricette) sono quelle della seconda: la prima, detta sulla stella, non ne aveva. I guadagni sono della
## run in corso: se la seconda assenza ha chiuso la run, quelli della prima erano della run di prima e non si dicono.
static func insieme(prima: Dictionary, dopo: Dictionary) -> Dictionary:
	var tutto := dopo.duplicate()
	for tempo in ["secondi_via", "secondi_contati", "secondi_di_run"]:
		tutto[tempo] = prima[tempo] + dopo[tempo]
	tutto["piu_assenze"] = true
	if not dopo.get("supernove", []).is_empty():
		return tutto
	var guadagni: Dictionary = prima["guadagni"].duplicate()
	for e in dopo["guadagni"]:
		guadagni[e] = guadagni[e].piu(dopo["guadagni"][e]) if guadagni.has(e) else dopo["guadagni"][e]
	tutto["guadagni"] = guadagni
	return tutto


func mostra(esito: Dictionary) -> void:
	esito_a_schermo = esito
	_quanto.text = quanto_tempo(esito)
	visible = true


func chiudi() -> void:
	if visible:
		visible = false
		chiusa.emit()


## Il titolo comincia a "cima", l'invito sta poco sopra "fondo". Rende dove finisce il titolo.
func disponi(cima: float, fondo: float) -> float:
	var larga := get_viewport().get_visible_rect().size.x
	_colonna.position = Vector2(Stile.MARGINE_DELLA_RUN, cima)
	_colonna.size = Vector2(larga - 2.0 * Stile.MARGINE_DELLA_RUN, 0.0)
	_continua.size = Vector2(larga, 0.0)
	_continua.position = Vector2(0.0, fondo - _continua.size.y)
	return cima + _colonna.get_combined_minimum_size().y


func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT and not evento.pressed:
		accept_event()
		chiudi()
