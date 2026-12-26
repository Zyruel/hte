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
	# Una fascia di roccia scura, con il bordo di sopra spezzato.
	add_theme_stylebox_override("panel", StileDiPietra.roccia(Stile.C_BARRA, Stile.SEME_DELLA_BARRA))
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
		# Ogni voce e un bottone senza lastra che si disegna da se: il glifo sopra il nome (R-GEN-486).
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
			b.add_child(_pallino_sul_glifo())
		_bottoni.add_child(b)


## Il glifo e il nome di una voce: quella aperta ha il glifo nei suoi colori e il nome arancio, le altre lo stesso glifo
## in azzurri smorzati, senza la linea sopra (R-GEN-486).
static func _disegna_la_voce(b: Button, nome: String, accesa: bool) -> void:
	var colore := Stile.C_ACCENTO if accesa else Stile.C_SPENTO
	Icone.disegna(b, nome, Vector2(b.size.x / 2.0, Stile.CENTRO_DEL_GLIFO_NELLA_BARRA), Stile.LATO_DELL_ICONA_DELLA_BARRA / 2.0, not accesa)
	var font := b.get_theme_default_font()
	var misura := font.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO)
	b.draw_string(font, Vector2((b.size.x - misura.x) / 2.0, Stile.BASE_DEL_NOME_NELLA_BARRA), nome, HORIZONTAL_ALIGNMENT_LEFT, -1,
		Stile.CARATTERE_PICCOLO, colore)


## La pietrina che dice una cosa nuova, nell'angolo in alto a destra di un bottone (R-COS-2049).
static func _pallino() -> Control:
	var p := BottoneAFacce.pietrina()
	p.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	p.offset_left = -Stile.LATO_DELLA_PIETRINA_DI_AVVISO - Stile.MARGINE_DELLA_PIETRINA_DI_AVVISO
	p.offset_right = -Stile.MARGINE_DELLA_PIETRINA_DI_AVVISO
	p.offset_top = 0
	p.offset_bottom = Stile.LATO_DELLA_PIETRINA_DI_AVVISO
	return p


## La stessa pietrina nella barra, appoggiata all'angolo in alto a destra del glifo, che sta al centro del bottone.
static func _pallino_sul_glifo() -> Control:
	var p := BottoneAFacce.pietrina()
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	var angolo := Stile.LATO_DELL_ICONA_DELLA_BARRA / 2.0
	p.offset_left = angolo - Stile.SPORGENZA_DELLA_PIETRINA_SUL_GLIFO
	p.offset_right = p.offset_left + Stile.LATO_DELLA_PIETRINA_DI_AVVISO
	p.offset_top = Stile.CENTRO_DEL_GLIFO_NELLA_BARRA - angolo - Stile.SPORGENZA_DELLA_PIETRINA_SUL_GLIFO
	p.offset_bottom = p.offset_top + Stile.LATO_DELLA_PIETRINA_DI_AVVISO
	return p
