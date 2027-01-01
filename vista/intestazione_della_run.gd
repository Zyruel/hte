class_name IntestazioneDellaRun
extends HBoxContainer
## L'intestazione della Run a due viste (R-COS-2425): a sinistra il nome della stella, a destra la metallicita
## spendibile con la stellina e l'ingranaggio, su una riga sola e senza pannello. A sinistra della metallicita, a stella
## accesa, il bottone che apre l'elenco degli elementi, che dice anche la massa. Legge la partita e non fa conti (R-GEN-327).

const SEGNO_DELLA_METALLICITA := Nomi.STELLINA
const ORDINALI := ["prima", "seconda", "terza", "quarta"]

signal apri_elenco

var ui: Interfaccia
var _nome := TestoConTasselli.nuovo("", "NomeDellaStella", TestoConTasselli.Modo.TAGLIA)
var _metallicita := TestoConTasselli.nuovo("", "ScorteSottoLaStella", TestoConTasselli.Modo.INTERO)
var elementi := Button.new()
var ingranaggio := Button.new()


func _init(l_interfaccia: Interfaccia) -> void:
	ui = l_interfaccia
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", Stile.SPAZIO_NELL_INTESTAZIONE)
	_nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for t: TestoConTasselli in [_nome, _metallicita]:
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.custom_minimum_size.y = Stile.MISURA_DEL_TOCCO
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_nome)
	Stile.senza_lastra(elementi)
	elementi.custom_minimum_size = Vector2(Stile.MISURA_DEL_TOCCO, Stile.MISURA_DEL_TOCCO)
	elementi.draw.connect(func(): Stile.disegna_le_tre_pietre(elementi))
	elementi.pressed.connect(func(): apri_elenco.emit())
	elementi.gui_input.connect(func(e): ui.trascina_da_un_bottone(elementi, e))
	add_child(elementi)
	add_child(_metallicita)
	Stile.senza_lastra(ingranaggio)
	# L'ingranaggio e largo la meta del suo bersaglio: il bersaglio esce dal margine, e il disegno sta in riga.
	ingranaggio.custom_minimum_size = Vector2(Stile.MISURA_DEL_TOCCO, Stile.MISURA_DEL_TOCCO)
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


## La massa della stella, o quale delle prime stelle e (la loro massa non si dice, R-COS-1445).
static func sotto(partita: Partita) -> String:
	if partita.nube_piccola != null:
		return ""
	if partita.e_la_run_del_sole:
		return "1 massa solare"
	if partita.classe == Classi.PRIME_STELLE:
		var stadio := AlberoDegliElementi.stadio_delle_prime_stelle(partita.albero)
		return "La %s delle prime stelle" % ORDINALI[clampi(stadio - 1, 0, ORDINALI.size() - 1)]
	if not partita.classe in Classi.ORDINE:
		return ""
	return "%s masse solari" % Stile.massa_solare(Censimento.massa(partita.classe, partita.metallicita_totale.a_float()))


func aggiorna(partita: Partita) -> void:
	elementi.visible = partita.fase == Partita.Fase.ACCESA
	var il_nome := nome(partita)
	if _nome.text != il_nome:
		_nome.text = il_nome
		# Se il nome non ci sta resta quello corto della classe.
		_nome.testo_corto = Classi.nome_breve(partita.classe) if partita.classe in Classi.ORDINE else il_nome
	_metallicita.text = "%s %s" % [SEGNO_DELLA_METALLICITA, partita.metallicita_spendibile.testo()]
