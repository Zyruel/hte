class_name Contatore
extends Label
## Il contatore del costo della scena (R-GEN-320), per provare il gioco sul telefono: quante volte al
## secondo si ridisegna lo schermo, quanti millisecondi costa ogni fotogramma e quanti disegni manda
## alla scheda grafica. E nascosto: si accende e si spegne toccando 5 volte la riga della versione
## nella finestra Novita, e resta come lo si lascia anche alla partita dopo (prompt 63).
##
## Con "--misura" dalla riga di comando scrive le stesse misure anche nel terminale, per le prove sul PC.

const FILE := "user://contatore.txt"
## Ogni quanto si rinfresca il testo, in secondi.
const OGNI_QUANTO := 0.5

var _da_ultimo := 0.0
var _nel_terminale := false
## Le misure dall'accensione: quanti campioni e la somma dei millisecondi, per una media.
var _campioni := 0
var _somma_ms := 0.0
## Le altre finestre di disegno da misurare insieme a quella principale: la SubViewport della stella.
var finestre_in_piu: Array[RID] = []


func _ready() -> void:
	theme_type_variation = "TestoPiccolo"
	# Nell'angolo in alto a sinistra della scena della stella: lo mette a posto principale.gd.
	position = Vector2(12, 200)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_color_override("font_color", Stile.C_CONTATORE_DI_PROVA)
	_nel_terminale = "--misura" in OS.get_cmdline_user_args()
	if _nel_terminale:
		# Le impostazioni che decidono il consumo, come le legge il gioco adesso: nel web alcune hanno un
		# valore solo loro (project.godot, suffisso .web), e qui si vede se lo hanno preso (A-GEN-093).
		print("MISURA impostazioni: tetto %d fps, basso consumo %s, pausa %d us" % [Engine.max_fps,
			OS.low_processor_usage_mode, OS.low_processor_usage_mode_sleep_usec])
	visible = _nel_terminale or FileAccess.file_exists(FILE)
	# Il tempo che la scheda grafica passa su ogni fotogramma si misura solo se lo si chiede.
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)


## Aggiunge una finestra di disegno alla misura (principale.gd ci passa quella della stella).
func misura_anche(finestra: Viewport) -> void:
	var rid := finestra.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	finestre_in_piu.append(rid)


## Accende o spegne il contatore, e se lo ricorda in un file.
func cambia() -> void:
	visible = not visible
	if visible:
		var f := FileAccess.open(FILE, FileAccess.WRITE)
		if f:
			f.store_string("acceso\n")
	elif FileAccess.file_exists(FILE):
		DirAccess.remove_absolute(FILE)


func _process(delta: float) -> void:
	if not visible:
		return
	_da_ultimo += delta
	if _da_ultimo < OGNI_QUANTO:
		return
	_da_ultimo = 0.0
	var fotogrammi := Engine.get_frames_per_second()
	var rid := get_viewport().get_viewport_rid()
	var disegno_ms := RenderingServer.viewport_get_measured_render_time_cpu(rid) \
		+ RenderingServer.get_frame_setup_time_cpu()
	var scheda_ms := RenderingServer.viewport_get_measured_render_time_gpu(rid)
	for altra in finestre_in_piu:
		disegno_ms += RenderingServer.viewport_get_measured_render_time_cpu(altra)
		scheda_ms += RenderingServer.viewport_get_measured_render_time_gpu(altra)
	var disegni := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var triangoli := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	# Il tempo degli script (Performance.TIME_PROCESS) non si mostra: nelle prove sul PC comprendeva
	# anche l'attesa tra un fotogramma e l'altro, e diceva 10 ms dove la logica ne costa 0,3.
	text = "%d fps · disegno %.1f ms · scheda %.1f ms · %d disegni · %d triangoli" % [
		fotogrammi, disegno_ms, scheda_ms, disegni, triangoli]
	if _nel_terminale:
		_campioni += 1
		_somma_ms += disegno_ms + scheda_ms
		print("MISURA ", text)
