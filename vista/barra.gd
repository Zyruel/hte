class_name Barra
extends PanelContainer
## La barra fissa in basso (R-GEN-310): un bottone per voce, con il pallino sulle voci nuove
## (R-GEN-333). Quali voci ci sono lo decide la logica (logica/voci_della_barra.gd); qui si disegnano.

## Mandato quando il giocatore tocca una voce: principale.gd cambia schermata.
signal scelta(nome: String)

## L'altezza della barra: le schermate e il pannello dei generatori finiscono sopra di lei.
const ALTEZZA := 128.0
## Il segno del premio resta per questi secondi; e largo e alto cosi, con gli angoli tagliati, e tratteggiato.
const SECONDI_DEL_SEGNO := 2.0
const MISURA_DEL_SEGNO := Vector2(108.0, 86.0)
const TAGLIO_DEL_SEGNO := 18.0
const SPESSORE_DEL_SEGNO := 4.0
const TRATTO_DEL_SEGNO := 14.0

var partita: Partita
## Le voci con il segno del premio, e il numero dell'ultimo premio: un segno vecchio non spegne quello nuovo.
var segnate: Array = []
var _premi := 0
var _bottoni := HBoxContainer.new()
## La voce accesa adesso, cioe la schermata che si vede.
var _attiva := "Run"
## L'elenco disegnato l'ultima volta, per ridisegnare solo se cambia.
var _disegnate: Array = []


func _init(la_partita: Partita) -> void:
	partita = la_partita


func _ready() -> void:
	theme = Stile.tema()
	add_theme_stylebox_override("panel", StileDiPietra.foglio(Stile.C_BARRA))
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	custom_minimum_size.y = ALTEZZA
	offset_top = -ALTEZZA
	add_child(_bottoni)
	partita.evento_preso.connect(_segna_il_premio)
	aggiorna()


## Un evento preso ha dato una voce o un frammento: la voce della barra dove stanno si cerchia, glifo e nome
## (R-COS-2239).
func _segna_il_premio(esito: Dictionary) -> void:
	var nuove := VociDellaBarra.del_premio(esito)
	if nuove.is_empty():
		return
	segnate = nuove
	_premi += 1
	_ridisegna_le_voci()
	get_tree().create_timer(SECONDI_DEL_SEGNO).timeout.connect(_togli_il_segno.bind(_premi))


func _togli_il_segno(quale: int) -> void:
	if quale == _premi:
		segnate = []
		_ridisegna_le_voci()


## Il centro di una voce sullo schermo, dove volano le schegge di un premio; INF se la voce non c'e o la barra non si
## vede.
func centro_della_voce(nome: String) -> Vector2:
	if is_visible_in_tree():
		for b: Control in _bottoni.get_children():
			if b.get_meta("voce", "") == nome:
				return b.get_global_rect().get_center()
	return Vector2.INF


func _ridisegna_le_voci() -> void:
	for b: Control in _bottoni.get_children():
		b.queue_redraw()


## La voce accesa: il glifo nei suoi colori e il nome chiaro.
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
		# Ogni voce e un bottone senza lastra che si disegna da se: il glifo sopra il nome (R-GEN-566).
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(Stile.MISURA_DEL_TOCCO, ALTEZZA)
		b.focus_mode = Control.FOCUS_NONE
		for stato in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			b.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
		var nome: String = voce["nome"]
		var accesa := nome == _attiva
		b.set_meta("voce", nome)
		b.draw.connect(func():
			_disegna_la_voce(b, nome, accesa)
			if nome in segnate:
				_disegna_il_segno(b))
		b.pressed.connect(func(): scelta.emit(nome))
		if voce["pallino"]:
			b.add_child(_pallino_sul_glifo())
		_bottoni.add_child(b)


## Il glifo e il nome di una voce: quella aperta ha il glifo nei suoi colori e il nome chiaro, le altre lo stesso glifo
## in grigio (R-GEN-566).
static func _disegna_la_voce(b: Button, nome: String, accesa: bool) -> void:
	var colore := Stile.C_INCHIOSTRO if accesa else Stile.C_SPENTO
	Icone.disegna(b, nome, Vector2(b.size.x / 2.0, Stile.CENTRO_DEL_GLIFO_NELLA_BARRA), Stile.LATO_DELL_ICONA_DELLA_BARRA / 2.0, not accesa)
	var font := b.get_theme_default_font()
	var misura := font.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO)
	b.draw_string(font, Vector2((b.size.x - misura.x) / 2.0, Stile.BASE_DEL_NOME_NELLA_BARRA), nome, HORIZONTAL_ALIGNMENT_LEFT, -1,
		Stile.CARATTERE_PICCOLO, colore)


## Il segno del premio: un riquadro arancio tratteggiato con gli angoli tagliati, attorno al glifo e al nome.
static func _disegna_il_segno(b: Button) -> void:
	# Mai piu alto del bottone, o il tratto di sotto finisce fuori dallo schermo.
	var misura := Vector2(MISURA_DEL_SEGNO.x, minf(MISURA_DEL_SEGNO.y, b.size.y - 2.0 * SPESSORE_DEL_SEGNO))
	var r := Rect2((b.size - misura) / 2.0, misura)
	var t := TAGLIO_DEL_SEGNO
	var punti := [r.position + Vector2(t, 0), Vector2(r.end.x - t, r.position.y), Vector2(r.end.x, r.position.y + t),
		r.end - Vector2(0, t), r.end - Vector2(t, 0), Vector2(r.position.x + t, r.end.y),
		Vector2(r.position.x, r.end.y - t), r.position + Vector2(0, t)]
	for i in punti.size():
		b.draw_dashed_line(punti[i], punti[(i + 1) % punti.size()], Stile.C_ACCENTO, SPESSORE_DEL_SEGNO,
			TRATTO_DEL_SEGNO)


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
