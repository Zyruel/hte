class_name IntestazioneDellaRun
extends HBoxContainer
## L'intestazione della Run a due viste (R-COS-1964): a sinistra il nome della stella e, sotto, la massa in masse solari
## con il segno sulla fascia della sua classe; a destra la metallicita spendibile con la stellina e l'ingranaggio. Dietro
## non c'e nessun pannello. Legge la partita e non fa conti (R-GEN-327).

const SEGNO_DELLA_METALLICITA := "✦"
const ORDINALI := ["prima", "seconda", "terza", "quarta"]
## La barretta della fascia: quanto e larga e alta.
const LARGHEZZA_DELLA_FASCIA := 220.0
const ALTEZZA_DELLA_FASCIA := 6.0

var ui: Interfaccia
var _nome := TestoConTasselli.nuovo("", "Titolo", TestoConTasselli.Modo.TAGLIA)
var _sotto := TestoConTasselli.nuovo("", "RunDettaglio", TestoConTasselli.Modo.INTERO)
var _fascia := Control.new()
var _metallicita := Label.new()
var ingranaggio := Button.new()
## Il segno sulla fascia, da 0 a 1.
var _posto_nella_fascia := 0.0


func _init(l_interfaccia: Interfaccia) -> void:
	ui = l_interfaccia
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var colonna := VBoxContainer.new()
	colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colonna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colonna.add_theme_constant_override("separation", Stile.SPAZIO_NELL_INTESTAZIONE)
	_nome.add_theme_color_override("font_color", Stile.C_INCHIOSTRO)
	for t in [_nome, _sotto]:
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		colonna.add_child(t)
	_fascia.custom_minimum_size = Vector2(LARGHEZZA_DELLA_FASCIA, ALTEZZA_DELLA_FASCIA + 2.0 * Stile.SPORGENZA_DEL_SEGNO_SULLA_FASCIA)
	_fascia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fascia.draw.connect(_disegna_la_fascia)
	colonna.add_child(_fascia)
	add_child(colonna)
	_sotto.add_theme_color_override("font_color", Stile.C_SPENTO)
	_metallicita.theme_type_variation = "ScorteSottoLaStella"
	_metallicita.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_metallicita.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_metallicita.custom_minimum_size.y = Stile.MISURA_DEL_TOCCO
	_metallicita.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_metallicita)
	ingranaggio.focus_mode = Control.FOCUS_NONE
	ingranaggio.custom_minimum_size = Vector2(Stile.MISURA_DEL_TOCCO, Stile.MISURA_DEL_TOCCO)
	ingranaggio.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	for stato in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		ingranaggio.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
	ingranaggio.draw.connect(func(): Stile.disegna_ingranaggio(ingranaggio))
	ingranaggio.pressed.connect(ui.apri_impostazioni)
	ingranaggio.gui_input.connect(func(e): ui.trascina_da_un_bottone(ingranaggio, e))
	add_child(ingranaggio)


## Il nome della stella di questa run.
static func nome(partita: Partita) -> String:
	if partita.nube_piccola != null:
		return Classi.NUBE["nome"]
	if partita.e_la_run_del_sole:
		return Nomi.voce("Sole")
	return Classi.profilo(partita.classe)["nome"]


## La riga sotto il nome: la massa della stella, o quale delle prime stelle e (la loro massa non si dice, R-COS-1445).
static func sotto(partita: Partita) -> String:
	if partita.nube_piccola != null:
		return ""
	if partita.e_la_run_del_sole:
		return "1 massa solare"
	if partita.classe == Classi.PRIME_STELLE:
		var stadio := AlberoDegliElementi.stadio_delle_prime_stelle(partita.albero)
		return "La %s delle prime stelle" % ORDINALI[clampi(stadio - 1, 0, ORDINALI.size() - 1)]
	if not con_la_fascia(partita):
		return ""
	return "%s masse solari" % Stile.massa_solare(_massa(partita))


## Vero se la stella di questa run ha la sua massa e la barretta della fascia: una classe della scelta, non le prime
## stelle (la loro massa e "molte decine di masse solari", R-COS-1445), non il Sole, non la nube troppo piccola.
static func con_la_fascia(partita: Partita) -> bool:
	return partita.classe in Classi.ORDINE and not partita.e_la_run_del_sole and partita.nube_piccola == null


static func _massa(partita: Partita) -> float:
	return Censimento.massa(partita.classe, partita.metallicita_totale.a_float())


func aggiorna(partita: Partita) -> void:
	var il_nome := nome(partita)
	if _nome.text != il_nome:
		_nome.text = il_nome
		# Se il nome non ci sta resta quello corto della classe.
		_nome.testo_corto = Classi.nome_breve(partita.classe) if partita.classe in Classi.ORDINE else il_nome
	_sotto.text = sotto(partita)
	_sotto.visible = _sotto.text != ""
	_fascia.visible = con_la_fascia(partita)
	if _fascia.visible:
		var posto := Classi.posizione_nella_fascia(partita.classe, _massa(partita))
		if not is_equal_approx(posto, _posto_nella_fascia):
			_posto_nella_fascia = posto
			_fascia.queue_redraw()
	_metallicita.text = "%s %s" % [SEGNO_DELLA_METALLICITA, partita.metallicita_spendibile.testo()]


func _disegna_la_fascia() -> void:
	var y := Stile.SPORGENZA_DEL_SEGNO_SULLA_FASCIA
	_fascia.draw_rect(Rect2(0.0, y, LARGHEZZA_DELLA_FASCIA, ALTEZZA_DELLA_FASCIA), Stile.C_BORDO)
	var x := clampf(LARGHEZZA_DELLA_FASCIA * _posto_nella_fascia - 3.0, 0.0, LARGHEZZA_DELLA_FASCIA - 6.0)
	_fascia.draw_rect(Rect2(x, 0.0, 6.0, ALTEZZA_DELLA_FASCIA + 2.0 * Stile.SPORGENZA_DEL_SEGNO_SULLA_FASCIA), Stile.C_ACCENTO)
