class_name ImmagineDellaVoce
extends SubViewportContainer
## L'immagine di una voce d'album, in cima alla sua scheda e nelle caselle dell'album (R-GEN-567, R-COS-2354), nello
## stile Plastico (R-GEN-334): un modello a poligoni piatti costruito in codice dalla sua forma (logica/forme_delle_voci.gd),
## come la stella (stella.gd), con la stessa luce finta, la stessa camera a 3/4 e il colore scritto nelle facce.
## Niente file di modelli e niente immagini salvate: la forma nasce quando la scheda si apre (R-GEN-407).
##
## Un SubViewportContainer mostra sullo schermo cio che disegna la sua SubViewport, una piccola finestra 3D a parte.
## L'immagine e ferma (R-GEN-409): la finestra si disegna una volta sola e poi non si ridisegna piu (UPDATE_ONCE), e costa come
## un'immagine piatta (R-GEN-320). Toccata, si muove a ogni fotogramma (R-GEN-582) e torna ferma: ogni voce fa cio che
## rappresenta (moti_delle_voci.gd). Solo allora la finestra si ridisegna. Con le animazioni ridotte (R-GEN-458) non si muove
## niente. Nel codice questo moto si chiama "giro".
##
## Il modello di ogni voce lo fa la funzione della sua famiglia, un file per famiglia (R-GEN-430): immagini_dei_nuclei.gd,
## immagini_dei_destini.gd, immagini_dei_corpi.gd (i pianeti, le lune, il Sole), immagini_dei_sistemi.gd (dischi, fasce,
## comete), immagini_delle_galassie.gd (la Galassia e la ragnatela). I pezzi comuni sono in scultura.gd.

## Un giro comincia (vero) o finisce (falso).
signal giro_cambiato(gira: bool)

## Quanto si aspetta, aperta la scheda, prima di preparare i pezzi del moto, in secondi.
const DOPO_L_APERTURA := 0.4
## Il raggio della cornice: un modello che arriva a questo raggio riempie l'altezza del riquadro.
const RAGGIO_DELLA_CORNICE := 2.3
## L'apertura della camera, in gradi, e di quanto si allarga oltre il necessario per un modello che non ci sta.
const APERTURA := 34.0
const RESPIRO := 1.03

var _finestra := SubViewport.new()
var _forma: Dictionary
## Il modello di adesso, dentro la finestra; durante il giro "gira" e la parte che ruota.
var _modello: Node3D
var _gira: Node3D
## Quanto manca alla fine del giro, in secondi (0: ferma), e il tempo dall'inizio del giro.
var _resta_del_giro := 0.0
## Il riquadro per cui la camera e gia a posto: inquadrare rilegge tutti i vertici del modello.
var _misura_inquadrata := Vector2.ZERO
## Il moto della voce (moti_delle_voci.gd); nessuno se la voce non ha un'immagine.
var _moto: MotiDelleVoci
var _tempo := 0.0


func _init(forma: Dictionary) -> void:
	_forma = forma
	stretch = true
	material = FigureDelleVoci.materiale_della_finestra()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prepara_la_finestra(_finestra)
	add_child(_finestra)
	_metti_il_modello()
	# Se il riquadro cambia misura, la finestra si ridisegna una volta alla misura nuova.
	resized.connect(_sulla_misura_nuova)


func _sulla_misura_nuova() -> void:
	# Durante il giro il modello e girato: l'inquadratura si rifa alla fine, sulla figura ferma.
	if _resta_del_giro <= 0.0 and size.x > 0.0 and size.y > 0.0 and size != _misura_inquadrata:
		_inquadra(_finestra, _modello, size)
		_misura_inquadrata = size
	if _resta_del_giro <= 0.0:
		_disegna_ancora()


## La finestra 3D di un'immagine di voce: trasparente, con il suo mondo, la camera a 3/4, e disegnata una volta sola.
static func _prepara_la_finestra(finestra: SubViewport) -> void:
	finestra.own_world_3d = true
	finestra.transparent_bg = true
	finestra.msaa_3d = Viewport.MSAA_4X
	finestra.render_target_update_mode = SubViewport.UPDATE_ONCE
	var camera := Camera3D.new()
	camera.name = "camera"
	camera.fov = APERTURA
	# La stessa inquadratura a 3/4 della stella: 32 gradi sopra l'orizzonte, 45 di lato. La camera tiene
	# l'altezza: un riquadro piu largo che alto mostra il modello intero, centrato.
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	var alto := deg_to_rad(32.0)
	var lato := deg_to_rad(45.0)
	var distanza := RAGGIO_DELLA_CORNICE / sin(deg_to_rad(camera.fov / 2.0))
	camera.look_at_from_position(Vector3(sin(lato) * cos(alto), sin(alto), cos(lato) * cos(alto)) * distanza,
		Vector3.ZERO)
	finestra.add_child(camera)


## Con il modello fermo e il riquadro di questa misura, allarga l'apertura quanto serve perche il soggetto ci stia
## tutto (R-COS-2069): chi ci sta gia resta com'era, e i pezzi fatti per uscire (PezziDelleImmagini.PUO_USCIRE) non
## contano.
static func _inquadra(finestra: SubViewport, pezzo: Node3D, misura: Vector2) -> void:
	var camera: Camera3D = finestra.get_node("camera")
	var tangente := tan(deg_to_rad(APERTURA / 2.0))
	var arriva := _ingombro(pezzo, camera.transform.affine_inverse()) / tangente
	var serve := maxf(arriva.x / (misura.x / misura.y), arriva.y)
	camera.fov = APERTURA if serve <= 1.0 else rad_to_deg(2.0 * atan(tangente * serve * RESPIRO))


## Fin dove arrivano i vertici di un modello visti dalla camera, di lato e in su o in giu, come rapporto con la distanza.
## Le palline ripetute (MultiMesh) non contano: i nuclei sono a misura di riquadro, e le nubi di stelle e granelli escono
## apposta. Cosi il conto e lo stesso anche senza schermo, dove Godot non dice dove stanno.
static func _ingombro(nodo: Node, verso_la_camera: Transform3D) -> Vector2:
	var arriva := Vector2.ZERO
	if nodo is Node3D:
		if not nodo.visible or nodo.has_meta(PezziDelleImmagini.PUO_USCIRE):
			return arriva
		verso_la_camera *= nodo.transform
	if nodo is MeshInstance3D and nodo.mesh != null:
		for k in nodo.mesh.get_surface_count():
			for punto: Vector3 in nodo.mesh.surface_get_arrays(k)[Mesh.ARRAY_VERTEX]:
				var q := verso_la_camera * punto
				arriva = arriva.max(Vector2(absf(q.x), absf(q.y)) / -q.z)
	for figlio in nodo.get_children():
		arriva = arriva.max(_ingombro(figlio, verso_la_camera))
	return arriva


## Una finestra con il modello di una voce, gia pronta a disegnare la sua figura ferma, di "pixel" pixel: le figure
## piccole degli album (figure_delle_voci.gd), che non girano.
static func finestra_ferma(forma: Dictionary, pixel: Vector2i) -> SubViewport:
	var finestra := SubViewport.new()
	_prepara_la_finestra(finestra)
	finestra.size = pixel
	var pezzo := ImmagineDellaVoce.modello(forma)
	finestra.add_child(pezzo)
	_inquadra(finestra, pezzo, Vector2(pixel))
	return finestra


## Un SubViewportContainer, entrando nella scena e ogni volta che torna visibile, rimette da se la sua finestra a
## disegnare a ogni fotogramma: qui la si rimette com'era, ferma (R-GEN-582), o in giro se sta girando.
func _notification(cosa: int) -> void:
	if cosa in [NOTIFICATION_ENTER_TREE, NOTIFICATION_VISIBILITY_CHANGED] and is_visible_in_tree():
		_finestra.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if _resta_del_giro > 0.0 \
			else SubViewport.UPDATE_ONCE
	elif cosa == NOTIFICATION_VISIBILITY_CHANGED and is_inside_tree():
		_ferma_se_non_si_vede()
	elif cosa == NOTIFICATION_EXIT_TREE:
		# La scheda che si rifa toglie l'immagine e la rimette subito, e il moto continua: si guarda a fine fotogramma.
		_ferma_se_non_si_vede.call_deferred()


## Chi non si vede non si muove: riaperta la scheda, l'oggetto e fermo.
func _ferma_se_non_si_vede() -> void:
	if _resta_del_giro > 0.0 and not is_visible_in_tree():
		_finisci_il_giro()


## L'immagine in cima alla scheda, larga quanto la scheda e senza lastra sotto, sul buio (R-GEN-567). E un bottone:
## toccato, l'immagine si muove. Dentro una lista che scorre il bottone lascia passare il trascinamento
## (Stile.lascia_scorrere), come le caselle. "si_tocca" falso: la sagoma di chi manca, che non si muove mai.
static func nella_scheda(forma: Dictionary, si_tocca := true) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DELL_IMMAGINE_DELLA_VOCE)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for stato in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
	var immagine := ImmagineDellaVoce.new(forma)
	immagine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(immagine)
	if si_tocca and not RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE):
		immagine._prepara_il_moto()
		immagine.ready.connect(immagine._prepara_i_pezzi_del_moto, CONNECT_ONE_SHOT)
	if si_tocca:
		b.pressed.connect(immagine.fai_un_giro)
	return b


## Il moto al tocco: la finestra si ridisegna a ogni fotogramma per quanto_dura() secondi, poi torna ferma.
func fai_un_giro() -> void:
	# Con le animazioni ridotte (R-GEN-458) l'immagine resta ferma.
	if _resta_del_giro > 0.0 or RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE):
		return
	_prepara_il_moto()
	if _moto == null:
		return
	_moto.comincia()
	_resta_del_giro = quanto_dura()
	_tempo = 0.0
	_finestra.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	giro_cambiato.emit(true)


func _prepara_il_moto() -> void:
	if _moto == null:
		_moto = MotiDelleVoci.della_forma(_forma, _gira)


## I pezzi che si vedono solo durante il moto nascono appena la scheda si e aperta: ne all'apertura ne al tocco si aspetta.
func _prepara_i_pezzi_del_moto() -> void:
	if _moto != null:
		get_tree().create_timer(DOPO_L_APERTURA).timeout.connect(_comincia_se_si_vede)


## Una scheda gia chiusa non prepara niente: se si riapre, i pezzi nascono al tocco.
func _comincia_se_si_vede() -> void:
	if is_visible_in_tree():
		_moto.comincia()


## Quanti secondi dura il moto al tocco.
func quanto_dura() -> float:
	return _moto.durata if _moto != null else 0.0


func sta_girando() -> bool:
	return _resta_del_giro > 0.0


func _process(delta: float) -> void:
	if _resta_del_giro <= 0.0:
		return
	_resta_del_giro -= delta
	_tempo += delta
	if _resta_del_giro <= 0.0:
		_finisci_il_giro()
	else:
		_muovi(clampf(_tempo / quanto_dura(), 0.0, 1.0))


## La figura a questa parte del suo moto: 0 e 1 sono la figura ferma.
func _muovi(fatto: float) -> void:
	if _moto != null:
		_moto.al_tempo(fatto)


func _finisci_il_giro() -> void:
	_resta_del_giro = 0.0
	_muovi(0.0)
	_sulla_misura_nuova()
	giro_cambiato.emit(false)


func _disegna_ancora() -> void:
	_finestra.render_target_update_mode = SubViewport.UPDATE_ONCE


func _metti_il_modello() -> void:
	if _modello != null:
		_finestra.remove_child(_modello)
		_modello.queue_free()
	_modello = ImmagineDellaVoce.modello(_forma)
	_finestra.add_child(_modello)
	_gira = _modello.get_node_or_null("gira")
	_misura_inquadrata = Vector2.ZERO


## La forma di una voce, dalla sua famiglia (R-COS-2359): un Node3D con dentro le sue mesh. La parte che gira si chiama
## "gira".
static func modello(forma: Dictionary) -> Node3D:
	match forma.get("famiglia", ""):
		"nucleo":
			return ImmaginiDeiNuclei.nucleo(forma["protoni"], forma["neutroni"])
		"destino":
			return ImmaginiDeiDestini.destino(forma["disegno"])
		"corpo":
			return ImmaginiDeiCorpi.corpo(forma)
		"sistema":
			return ImmaginiDeiSistemi.sistema(forma["disegno"])
		"galassia":
			return ImmaginiDelleGalassie.galassia(forma["disegno"])
		"capitolo":
			return SceneDeiCapitoli.modello(forma["disegno"])
	return Node3D.new()
