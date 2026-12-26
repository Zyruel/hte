class_name ImmagineDellaVoce
extends SubViewportContainer
## L'immagine di una voce d'album, in cima alla sua scheda e nelle caselle dell'album (R-GEN-491, R-COS-2061), nello
## stile Plastico (R-GEN-334): un modello a poligoni piatti costruito in codice dalla sua forma (logica/forme_delle_voci.gd),
## come la stella (stella.gd), con la stessa luce finta, la stessa camera a 3/4 e il colore scritto nelle facce.
## Niente file di modelli e niente immagini salvate: la forma nasce quando la scheda si apre (R-GEN-407).
##
## Un SubViewportContainer mostra sullo schermo cio che disegna la sua SubViewport, una piccola finestra 3D a parte.
## L'immagine e ferma (R-GEN-409): la finestra si disegna una volta sola e poi non si ridisegna piu (UPDATE_ONCE), e costa come
## un'immagine piatta (R-GEN-320). Toccata, fa un giro fluido, a ogni fotogramma (R-GEN-461), e si ferma: solo durante
## il giro la finestra si ridisegna. Con le animazioni ridotte (R-GEN-458) non gira.
##
## Il modello di ogni voce lo fa la funzione della sua famiglia (R-COS-1300), un file per famiglia, con i pezzi comuni
## in pezzi_delle_immagini.gd (R-GEN-430, scelta di design "Al capitolo 6"): immagini_dei_nuclei.gd (Nucleo),
## immagini_dei_corpi.gd (Corpo: le stelle piccole, i resti e i pianeti), immagini_dei_gusci.gd (Guscio e nube),
## immagini_degli_sciami.gd (Sciame), immagini_dei_dischi.gd (Anello e disco), immagini_delle_galassie.gd (Disco di
## galassia, e i pezzi delle galassie che servono anche alle altre), immagini_dei_disegni_propri.gd (i disegni
## propri), immagini_delle_reti.gd (Rete: i nodi e i filamenti della ragnatela, dalla sessione 9b-14). Questo file tiene il riquadro della scheda, il giro al tocco e la scelta della famiglia (modello).

## Quanto dura il giro al tocco, in secondi.
const DURATA_DEL_GIRO := 3.0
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
var _tempo := 0.0


func _init(forma: Dictionary) -> void:
	_forma = forma
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prepara_la_finestra(_finestra)
	add_child(_finestra)
	_metti_il_modello(0.0)
	# Se il riquadro cambia misura, la finestra si ridisegna una volta alla misura nuova.
	resized.connect(_sulla_misura_nuova)


func _sulla_misura_nuova() -> void:
	# Durante il giro il modello e girato: l'inquadratura si rifa alla fine, sulla figura ferma.
	if _resta_del_giro <= 0.0 and size.x > 0.0 and size.y > 0.0:
		_inquadra(_finestra, _modello, size)
	_disegna_ancora()


## La finestra 3D di un'immagine di voce: trasparente, con il suo mondo, la camera a 3/4, e disegnata una volta sola.
static func _prepara_la_finestra(finestra: SubViewport) -> void:
	finestra.own_world_3d = true
	finestra.transparent_bg = true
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
## tutto (il pianeta con la Terra accanto, R-COS-1345, o con le sue due stelle): chi ci sta gia resta com'era, e i pezzi
## fatti per uscire (PezziDelleImmagini.PUO_USCIRE) non contano.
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
## disegnare a ogni fotogramma: qui la si rimette com'era, ferma (R-GEN-461), o in giro se sta girando.
func _notification(cosa: int) -> void:
	if cosa in [NOTIFICATION_ENTER_TREE, NOTIFICATION_VISIBILITY_CHANGED] and is_visible_in_tree():
		_finestra.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if _resta_del_giro > 0.0 \
			else SubViewport.UPDATE_ONCE


## L'immagine in cima alla scheda, larga quanto la scheda e senza lastra sotto, sul buio (R-GEN-491). E un bottone:
## toccato, l'immagine fa un giro. Dentro una lista che scorre il bottone lascia passare il trascinamento
## (Stile.lascia_scorrere), come le caselle.
static func nella_scheda(forma: Dictionary) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DELL_IMMAGINE_DELLA_VOCE)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for stato in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
	var immagine := ImmagineDellaVoce.new(forma)
	immagine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(immagine)
	b.pressed.connect(immagine.fai_un_giro)
	return b


## Un giro al tocco: la finestra si ridisegna a ogni passo per DURATA_DEL_GIRO secondi, poi torna ferma.
func fai_un_giro() -> void:
	# Con le animazioni ridotte (R-GEN-458) l'immagine resta ferma.
	if _resta_del_giro > 0.0 or RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE):
		return
	_resta_del_giro = DURATA_DEL_GIRO
	_tempo = 0.0
	_finestra.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE


func _process(delta: float) -> void:
	if _resta_del_giro <= 0.0:
		return
	_resta_del_giro -= delta
	_tempo += delta
	var finito := _resta_del_giro <= 0.0
	var angolo := TAU * clampf(_tempo / DURATA_DEL_GIRO, 0.0, 1.0)
	if finito:
		angolo = 0.0
	if _forma.get("famiglia", "") in ["buco_nero", "guscio"] or _forma.get("pianeta", false) 			or _forma.get("tipo", "") == "binaria_a_raggi_x":
		# Il disco e i gusci si rifanno girati: il lato chiaro del disco resta dalla parte del gas che viene verso
		# di noi, e lo spicchio tolto dei gusci resta davanti alla camera. Cambia solo il disegno delle facce.
		# I pianeti girano su se stessi con lo spicchio davanti, e la luce della loro stella resta dov'e.
		_metti_il_modello(angolo)
	elif _gira != null:
		_gira.rotation.y = angolo
	if finito:
		_resta_del_giro = 0.0
		_sulla_misura_nuova()


func _disegna_ancora() -> void:
	_finestra.render_target_update_mode = SubViewport.UPDATE_ONCE


func _metti_il_modello(angolo: float) -> void:
	if _modello != null:
		_finestra.remove_child(_modello)
		_modello.queue_free()
	_modello = ImmagineDellaVoce.modello(_forma, angolo)
	_finestra.add_child(_modello)
	_gira = _modello.get_node_or_null("gira")


## Le famiglie (la chiave "famiglia" della forma) disegnate nel carattere Morbido (R-COS-1675): tutte, scelta di design
## sul foglio di prova del prompt 104. Una famiglia nuova si aggiunge qui. Una forma con "morbido" vero o falso sceglie
## da sola: cosi la galleria mostra la stessa voce prima e dopo ("NOME|morbido=no").
const FAMIGLIE_MORBIDE: Array[String] = ["nucleo", "corpo", "anello_e_disco", "buco_nero", "guscio", "rete",
	"disco_di_galassia", "sciame", "proprio"]


## La forma di una voce: un Node3D con dentro le sue mesh. Se ha una parte che gira, si chiama "gira".
## "angolo" serve alle famiglie che durante il giro si rifanno (il disco del buco nero, i gusci).
static func modello(forma: Dictionary, angolo: float = 0.0) -> Node3D:
	PezziDelleImmagini.morbido = forma.get("morbido", forma.get("famiglia", "") in FAMIGLIE_MORBIDE)
	var fatto := _modello_della_famiglia(forma, angolo)
	PezziDelleImmagini.morbido = false
	return fatto


static func _modello_della_famiglia(forma: Dictionary, angolo: float) -> Node3D:
	match forma.get("famiglia", ""):
		"nucleo":
			return ImmaginiDeiNuclei.nucleo(forma["protoni"], forma["neutroni"])
		"corpo":
			if forma.get("pianeta", false):
				return ImmaginiDeiCorpi.pianeta(forma, angolo)
			return ImmaginiDeiCorpi.corpo(forma)
		"anello_e_disco":
			match forma.get("tipo", ""):
				"anelli":
					return ImmaginiDeiDischi.anelli_attorno_al_pianeta(forma)
				"binaria_a_raggi_x":
					return ImmaginiDeiDischi.binaria_a_raggi_x(angolo)
				"fascia":
					return ImmaginiDeiDischi.fascia(forma)
			return ImmaginiDeiDischi.disco_attorno_alla_stella(forma)
		"buco_nero":
			if forma.get("stelle_attorno", false):
				return ImmaginiDeiDischi.buco_nero_centrale(angolo)
			if forma.get("collasso_diretto", false):
				return ImmaginiDeiDischi.collasso_diretto(forma, angolo)
			if forma.get("evapora", false):
				return ImmaginiDeiDischi.buco_nero_che_evapora(forma, angolo)
			return ImmaginiDeiDischi.buco_nero(angolo)
		"guscio":
			match forma.get("tipo", "nebulosa"):
				"nube_molecolare":
					return ImmaginiDeiGusci.nube_molecolare(angolo)
				"alone_oscuro":
					return ImmaginiDeiGusci.alone_oscuro(angolo)
				"bolle_di_fermi":
					return ImmaginiDeiGusci.bolle_di_fermi(angolo)
				"nube_di_oort":
					return ImmaginiDeiGusci.nube_di_oort(angolo)
				"eliosfera":
					return ImmaginiDeiGusci.eliosfera(angolo)
				"luce_piu_antica":
					return ImmaginiDeiGusci.luce_piu_antica(angolo, forma)
				"bolla_che_si_svuota":
					return ImmaginiDeiGusci.bolla_che_si_svuota(angolo)
				"resto_di_supernova":
					return ImmaginiDeiGusci.resto_di_supernova(angolo, forma)
				"nova":
					return ImmaginiDeiGusci.nova(angolo)
				"supernova_ia":
					return ImmaginiDeiGusci.supernova_ia(angolo)
				"kilonova":
					return ImmaginiDeiGusci.kilonova(angolo)
				"magnetorotazionale":
					return ImmaginiDeiGusci.magnetorotazionale(angolo)
				"grumo_in_caduta":
					return ImmaginiDeiGusci.grumo_in_caduta(angolo)
			return ImmaginiDeiGusci.nebulosa(angolo)
		"rete":
			match forma.get("tipo", ""):
				"gas_dei_filamenti":
					return ImmaginiDelleReti.filamento(true)
				"grande_attrattore":
					return ImmaginiDelleReti.grande_attrattore()
				"laniakea":
					return ImmaginiDelleReti.laniakea()
				"ammasso_in_collisione":
					return ImmaginiDelleReti.ammasso_in_collisione()
			return ImmaginiDelleReti.filamento(false)
		"disco_di_galassia":
			return ImmaginiDelleGalassie.disco_di_galassia(forma)
		"sciame":
			if forma.get("tipo", "") == "solidi_antichi":
				return ImmaginiDegliSciami.solidi_antichi()
			return ImmaginiDegliSciami.sciame(forma)
		"proprio":
			match forma.get("disegno", ""):
				"nana_in_arrivo":
					return ImmaginiDeiDisegniPropri.nana_in_arrivo()
				"fusione":
					return ImmaginiDeiDisegniPropri.fusione()
				"collisione":
					return ImmaginiDeiDisegniPropri.collisione()
				"comete":
					return ImmaginiDeiDisegniPropri.comete()
				"sciame_di_meteore":
					return ImmaginiDeiDisegniPropri.sciame_di_meteore(forma)
				"raggio_cosmico":
					return ImmaginiDeiDisegniPropri.raggio_cosmico(forma)
				"lampo":
					return ImmaginiDeiDisegniPropri.lampo(forma)
				"scontro_tra_nodi":
					# Lo Scontro tra nodi (R-COS-649), come la sua voce a schermo (R-COS-1395): il momento
					# dell'incontro dei due ammassi della famiglia Rete, uno sull'altro, con il gas acceso nel mezzo.
					return ImmaginiDelleReti.due_ammassi(0.0)
	return Node3D.new()
