class_name ImmagineDellaVoce
extends SubViewportContainer
## L'immagine di una voce d'album, in cima al blocco B della scheda (R-GEN-153, strato 1; R-GEN-408), nello stile Plastico
## (R-GEN-334): un modello a poligoni piatti costruito in codice dalla sua forma (logica/forme_delle_voci.gd),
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
	_finestra.own_world_3d = true
	_finestra.transparent_bg = true
	_finestra.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_finestra)
	var camera := Camera3D.new()
	camera.fov = 34.0
	# La stessa inquadratura a 3/4 della stella: 32 gradi sopra l'orizzonte, 45 di lato. La camera tiene
	# l'altezza: un riquadro piu largo che alto mostra il modello intero, centrato.
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	var alto := deg_to_rad(32.0)
	var lato := deg_to_rad(45.0)
	var distanza := RAGGIO_DELLA_CORNICE / sin(deg_to_rad(camera.fov / 2.0))
	camera.look_at_from_position(Vector3(sin(lato) * cos(alto), sin(alto), cos(lato) * cos(alto)) * distanza,
		Vector3.ZERO)
	_finestra.add_child(camera)
	_metti_il_modello(0.0)
	# Se il riquadro cambia misura, la finestra si ridisegna una volta alla misura nuova.
	resized.connect(_disegna_ancora)


## Il riquadro della scheda: una lastra come i riquadri della scheda, larga quanto la scheda,
## con dentro l'immagine. E un bottone: toccato, l'immagine fa un giro. Dentro una lista che scorre il bottone
## lascia passare il trascinamento (Stile.lascia_scorrere), come le caselle.
static func nella_scheda(forma: Dictionary) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DELL_IMMAGINE_DELLA_VOCE)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lastra := Stile.lastra(Stile.C_PANNELLO)
	lastra.set_content_margin_all(0)
	for stato in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(stato, lastra)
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
		_disegna_ancora()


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
