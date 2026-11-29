class_name Barra
extends PanelContainer
## La barra fissa in basso (R-GEN-310): un bottone per voce, con il pallino sulle voci nuove
## (R-GEN-333). Quali voci ci sono lo decide la logica (logica/voci_della_barra.gd); qui si disegnano.

## Mandato quando il giocatore tocca una voce: principale.gd cambia schermata.
signal scelta(nome: String)

## L'altezza della barra: le schermate e il pannello dei generatori finiscono sopra di lei.
const ALTEZZA := 92.0

var partita: Partita
var _bottoni := HBoxContainer.new()
## La voce accesa adesso, cioe la schermata che si vede.
var _attiva := "Run"
## L'elenco disegnato l'ultima volta, per ridisegnare solo se cambia.
var _disegnate: Array = []


func _init(la_partita: Partita) -> void:
	partita = la_partita


func _ready() -> void:
	theme = Stile.tema()
	add_theme_stylebox_override("panel", Stile.lastra(Stile.C_BARRA, Stile.C_BARRA, 0))
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	custom_minimum_size.y = ALTEZZA
	offset_top = -ALTEZZA
	add_child(_bottoni)
	aggiorna()


## La voce accesa: si disegna in arancio.
func accendi(nome: String) -> void:
	_attiva = nome
	_disegnate = []
	aggiorna()


## Rilegge le voci dalla logica; ricostruisce i bottoni solo se l'elenco e cambiato.
func aggiorna() -> void:
	var voci := partita.barra.voci(partita.primo_reset_fatto(), partita.aperto_il_capitolo(7), partita.finale.aperto)
	if voci == _disegnate:
		return
	_disegnate = voci
	Stile.svuota(_bottoni)
	for voce in voci:
		# Ogni voce e un bottone senza lastra che si disegna da se: l'icona sopra il nome, e la voce
		# aperta in arancio con una linea sopra (R-GEN-349).
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(Stile.MISURA_DEL_TOCCO, ALTEZZA)
		b.focus_mode = Control.FOCUS_NONE
		for stato in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			b.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
		var nome: String = voce["nome"]
		var accesa := nome == _attiva
		b.draw.connect(func(): _disegna_la_voce(b, nome, accesa))
		b.pressed.connect(func(): scelta.emit(nome))
		if voce["pallino"]:
			b.add_child(_pallino())
		_bottoni.add_child(b)


## L'icona e il nome di una voce; quella aperta e arancio, con una linea in cima.
static func _disegna_la_voce(b: Button, nome: String, accesa: bool) -> void:
	var colore := Stile.C_ACCENTO if accesa else Stile.C_SPENTO
	if accesa:
		b.draw_rect(Rect2(b.size.x * 0.2, 0.0, b.size.x * 0.6, 4.0), Stile.C_ACCENTO)
	# L'icona a Lastre (R-GEN-406), piena con lo spessore sotto.
	Icone.disegna(b, nome, Vector2(b.size.x / 2.0, 28.0), Stile.LATO_DELL_ICONA_DELLA_BARRA / 2.0, colore)
	var font := b.get_theme_default_font()
	var misura := font.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO)
	b.draw_string(font, Vector2((b.size.x - misura.x) / 2.0, 70.0), nome, HORIZONTAL_ALIGNMENT_LEFT, -1,
		Stile.CARATTERE_PICCOLO, colore)


## Un cerchietto rosso nell'angolo in alto a destra del bottone. Un Panel con gli angoli
## arrotondati quanto meta del lato e un cerchio.
static func _pallino() -> Control:
	var p := Panel.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Stile.C_PALLINO
	s.set_corner_radius_all(9)
	p.add_theme_stylebox_override("panel", s)
	p.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	p.offset_left = -26
	p.offset_right = -8
	p.offset_top = 8
	p.offset_bottom = 26
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p
