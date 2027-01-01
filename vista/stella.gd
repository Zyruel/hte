class_name Stella
extends Node3D
## La nube da cui nasce la stella della Run, da sola al centro della sua scena e vista a 3/4: la nube dell'innesco che
## gira, la nube troppo piccola con il suo bagliore, e il Sole della run del Sole. La stella accesa delle altre run e il
## solido di StellaSolida (stella_solida.gd, R-COS-1991).
##
## La nube e gas: nuvole morbide, senza facce (GasInVolo). Il Sole e il modello dell'album. Niente luci vere da
## calcolare, il modo piu leggero di disegnare (R-GEN-320).

## Si anima solo quando si vede: con l'elenco degli elementi aperto sopra si ferma, e la scena non
## si ridisegna.
var animata := true
## Vero mentre la stella accesa la disegna StellaSolida, con la sua camera: la camera di qui non e quella attiva.
var al_posto_la_solida := false:
	set(valore):
		al_posto_la_solida = valore
		if _camera != null:
			_camera.current = not valore

const FONDO := Color("#05070d")
## I colori stanno con quelli di tutti gli oggetti (colori_degli_oggetti.gd): la stella qualunque, la molto massiccia,
## la nube dell'innesco, gli elementi e il bagliore del deuterio della nube troppo piccola (R-COS-224).
const COLORI_DELLA_STELLA := ColoriDegliOggetti.STELLA
const COLORI_DELLA_STELLA_AZZURRA := ColoriDegliOggetti.STELLA_AZZURRA
const COLORI_DELLA_NUBE := ColoriDegliOggetti.GAS_DELLA_NUBE
const COLORI_DEL_BAGLIORE := ColoriDegliOggetti.STELLA_NANA_BRUNA
## Da dove arriva la luce finta: dall'alto, da sinistra e un po' da davanti.
const LUCE := PezziDelleImmagini.LUCE
const VELOCITA := 0.35   # radianti al secondo, la nube che gira
const RAGGIO_DELLA_STELLA := 2.1
## Il raggio della nube dell'innesco e quanto e ingrandita all'inizio, prima di stringersi: l'arco della temperatura sta
## fuori da lei.
const RAGGIO_DELLA_NUBE := 1.45
const NUBE_ALL_INIZIO := 1.35
## Con le animazioni ridotte (R-GEN-458) quante volte al secondo gira la nube: ogni passo fa ridisegnare la scena, quindi
## pochi passi consumano meno batteria (R-GEN-320). Numero del prototipo.
const PASSI_AL_SECONDO := 15.0

var _perno := Node3D.new()
## Il Sole della run del Sole (scelta di design "Isometrica fluida", motivo "Un sistema vivo"): una stella intera a facce,
## perche il Sole non fonde niente e non ha strati da mostrare (R-COS-607). Gira su se stesso a ogni fotogramma, ed e
## piu piccolo della stella delle altre run, perche nella scena ci stia il sistema.
## Licenza: il Sole vero e molto piu piccolo delle orbite, e gira in circa un mese; la misura e la velocita sono del gioco.
const SCALA_DEL_SOLE := 0.42
const GRANDEZZA_DEL_SOLE := SCALA_DEL_SOLE * RAGGIO_DELLA_STELLA / ImmaginiDeiCorpi.RAGGIO_DEL_SOLE
const GIRO_DEL_SOLE := 0.3   # radianti al secondo
## Fin dove si allarga il gas del Sole appena nato: la sua scena e bassa, e piu largo si taglierebbe al bordo.
const GAS_DEL_SOLE := 1.15
var _sole := Node3D.new()
var _e_il_sole := false
var _nube := MeshInstance3D.new()
var _bagliore := MeshInstance3D.new()
var _accesa := false
## Il Sole che nasce dalla nube: da quanti secondi, e quanto era grande la nube.
var _nascita := NascitaDellaStella.DURATA
var _nube_alla_nascita := 1.0
var _arrivo := Vector2.INF
var _quanto_all_arrivo := 1.0
## L'angolo della camera, in gradi, sul lato piu corto della scena (R-COS-1912).
const ANGOLO_DELLA_CAMERA := 40.0
var _camera: Camera3D
var _dall_ultimo_passo := 0.0


func _ready() -> void:
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	# Il fondo della scena 3D e trasparente: dietro la stella c'e lo sfondo delle stelle chiuse
	# (sfondo_galassia.gd, R-COS-815), che disegna anche il blu notte.
	ambiente.environment.background_mode = Environment.BG_CLEAR_COLOR
	ambiente.environment.background_color = FONDO
	add_child(ambiente)

	# La camera guarda dall'alto e di sbieco (3/4): 32 gradi sopra l'orizzonte, 45 di lato.
	var camera := Camera3D.new()
	_camera = camera
	# L'angolo della camera si misura sul lato piu corto della scena, cosi la stella entra intera (R-COS-1912): quando la
	# scena e piu larga che alta, sull'altezza, come sempre (R-COS-772); quando e piu alta che larga, sulla larghezza.
	_misura_l_inquadratura()
	get_viewport().size_changed.connect(_misura_l_inquadratura)
	# Senza la lastra la stella riempie quasi tutta l'altezza della scena (R-GEN-334).
	var distanza := 8.4
	var alto := deg_to_rad(32.0)
	var lato := deg_to_rad(45.0)
	camera.position = Vector3(sin(lato) * cos(alto), sin(alto), cos(lato) * cos(alto)) * distanza
	add_child(camera)
	# La camera guarda un po' sopra il centro della stella, per riportarla al centro della scena (misurato sui
	# fotogrammi).
	camera.look_at_from_position(camera.position, Vector3(0, 0.45, 0))

	# La nube dell'innesco gira attorno al perno.
	add_child(_perno)
	_nube.mesh = GasInVolo.nube(RAGGIO_DELLA_NUBE, COLORI_DELLA_NUBE, 11)
	_perno.add_child(_nube)
	# Il bagliore della nube troppo piccola: la stessa nube, di rosso cupo, al posto dell'altra.
	_bagliore.mesh = GasInVolo.nube(RAGGIO_DELLA_NUBE, COLORI_DEL_BAGLIORE, 11)
	_bagliore.visible = false
	_perno.add_child(_bagliore)

	# Il Sole della run del Sole: lo stesso dell'album, con la grana e i getti ad arco.
	_sole.add_child(ImmagineDellaVoce.modello(FormeDelleVoci.della_voce("Sole")))
	_sole.scale = Vector3.ONE * GRANDEZZA_DEL_SOLE
	_sole.visible = false
	add_child(_sole)


func _process(delta: float) -> void:
	if not animata or al_posto_la_solida:
		return
	_avanza_la_nascita(delta)
	# Il Sole gira a ogni fotogramma: e la scena viva della run del Sole (scelta di design, "Isometrica fluida").
	if _accesa:
		if _e_il_sole:
			_sole.rotate_y(GIRO_DEL_SOLE * delta)
		return
	# La nube dell'innesco gira fluida, a ogni fotogramma; a passi con l'opzione delle animazioni ridotte (R-GEN-458).
	_dall_ultimo_passo += delta
	if (not RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)
			or _dall_ultimo_passo >= 1.0 / PASSI_AL_SECONDO):
		_perno.rotate_y(VELOCITA * _dall_ultimo_passo)
		_dall_ultimo_passo = 0.0


## L'inquadratura della camera per una scena di questa larghezza e altezza (R-COS-1912): l'angolo di 40 gradi si misura
## sull'altezza se la scena e piu larga che alta (la stella resta della misura di sempre, R-COS-772), sulla larghezza se
## e piu alta che larga, perche li l'altezza basterebbe e i fianchi della stella uscirebbero dai due lati. A scena
## quadrata le due misure sono la stessa, e l'inquadratura non salta. Restituisce {"keep": ..., "fov": ...}.
static func inquadratura(larghezza: float, altezza: float) -> Dictionary:
	if altezza <= 0.0 or larghezza >= altezza:
		return {"keep": Camera3D.KEEP_HEIGHT, "fov": ANGOLO_DELLA_CAMERA}
	return {"keep": Camera3D.KEEP_WIDTH, "fov": ANGOLO_DELLA_CAMERA}


## Rimisura la camera sulla scena com'e adesso: la chiama _ready e, dopo, ogni cambio di misura della scena.
func _misura_l_inquadratura() -> void:
	if _camera == null:
		return
	var misura := get_viewport().get_visible_rect().size
	var q := inquadratura(misura.x, misura.y)
	_camera.keep_aspect = q["keep"]
	_camera.fov = q["fov"]


## Dove sta la stella sullo schermo della sua scena: il centro e il raggio in pixel, proiettati dalla
## camera. Servono agli eventi a schermo, che cadono sulla stella o compaiono nel suo nucleo.
func centro_e_raggio_a_schermo() -> Array:
	var centro := _camera.unproject_position(Vector3.ZERO)
	var raggio := RAGGIO_DELLA_STELLA * (SCALA_DEL_SOLE if _e_il_sole and _accesa else 1.0)
	var di_lato := _camera.unproject_position(_camera.global_transform.basis.x * raggio)
	return [centro, centro.distance_to(di_lato)]


## La nube come si vede adesso, per la stella che nasce da lei (R-COS-2412): la mesh, il centro e il raggio nella finestra
## in 3D, e come e girata verso la camera.
func nube_a_schermo() -> Dictionary:
	var misura := centro_e_raggio_a_schermo()
	return {"mesh": _nube.mesh, "centro": misura[0],
		"raggio": float(misura[1]) * RAGGIO_DELLA_NUBE * _nube.scale.x / RAGGIO_DELLA_STELLA,
		"girata": _camera.global_transform.basis.inverse() * _perno.basis}


## Il Sole della run del Sole si accende dalla nube, nello stesso modo.
func fai_nascere_il_sole() -> void:
	_nascita = 0.0
	_arrivo = Vector2.INF
	_nube_alla_nascita = _nube.scale.x
	_nube.material_override = _nube.mesh.surface_get_material(0).duplicate()


func sta_nascendo() -> bool:
	return _nascita < NascitaDellaStella.DURATA


func nascita() -> float:
	return _nascita


## Dove finisce il Sole che nasce, in pixel di questa scena, e quanto piu piccolo: la sua scena si accorcia (principale.gd).
func va_verso(punto: Vector2, quanto: float) -> void:
	_arrivo = punto
	_quanto_all_arrivo = quanto


## Sposta la nube e il Sole verso l'arrivo mentre la nube si stringe. Restituisce quanto sono piu piccoli li.
func _vai_verso_l_arrivo() -> float:
	if _arrivo == Vector2.INF:
		return 1.0
	var parte := smoothstep(0.0, NascitaDellaStella.STRETTA, _nascita)
	var qui := centro_e_raggio_a_schermo()
	var un_pixel := RAGGIO_DELLA_STELLA * SCALA_DEL_SOLE / float(qui[1])
	var via: Vector2 = (_arrivo - qui[0]) * parte * un_pixel
	var base := _camera.global_transform.basis
	_perno.position = base.x * via.x - base.y * via.y
	_sole.position = _perno.position
	return lerpf(1.0, _quanto_all_arrivo, parte)


func _avanza_la_nascita(delta: float) -> void:
	if _nascita >= NascitaDellaStella.DURATA:
		return
	_nascita = minf(_nascita + delta, NascitaDellaStella.DURATA)
	var finita := _nascita >= NascitaDellaStella.DURATA or not _accesa
	_nube.visible = not finita or not _accesa
	var quanto := _vai_verso_l_arrivo()
	_sole.scale = Vector3.ONE * GRANDEZZA_DEL_SOLE * quanto * maxf(NascitaDellaStella.stella(_nascita), 0.001)
	if finita:
		_nascita = NascitaDellaStella.DURATA
		_sole.scale = Vector3.ONE * GRANDEZZA_DEL_SOLE
		_sole.position = Vector3.ZERO
		_perno.position = Vector3.ZERO
		_nube.material_override = null
		return
	_nube.scale = Vector3.ONE * _nube_alla_nascita * quanto * minf(NascitaDellaStella.nube(_nascita), GAS_DEL_SOLE)
	var m := _nube.material_override as ShaderMaterial
	m.set_shader_parameter("calore", NascitaDellaStella.calore(_nascita))
	m.set_shader_parameter("quanto_si_vede", NascitaDellaStella.gas(_nascita))


## Mostra la nube durante l'innesco, piu grande man mano che si comprime, e il Sole acceso nella run del Sole.
func mostra(accesa: bool, quota_dell_innesco: float) -> void:
	_bagliore.visible = false
	if accesa != _accesa or (not accesa and not _nube.visible):
		_accesa = accesa
		_nube.visible = not accesa
	if _sole.visible != (accesa and _e_il_sole):
		_sole.visible = accesa and _e_il_sole
	var scala := 1.0 if accesa else lerpf(NUBE_ALL_INIZIO, 0.8, clampf(quota_dell_innesco, 0.0, 1.0))
	if not accesa and not is_equal_approx(_nube.scale.x, scala):
		_nube.scale = Vector3.ONE * scala


## La nube troppo piccola (logica/nube_troppo_piccola.gd): piu piccola della nube dell'innesco e si stringe
## poco; quando brilla il deuterio diventa arancione e si spegne rimpicciolendo. "luce" va da 0 a 1.
func mostra_nube_piccola(quota: float, luce: float, spenta: bool) -> void:
	_nube.visible = luce <= 0.0 and not spenta
	_bagliore.visible = luce > 0.0
	var scala := lerpf(0.75, 0.55, clampf(quota, 0.0, 1.0))
	if not is_equal_approx(_nube.scale.x, scala):
		_nube.scale = Vector3.ONE * scala
	if luce > 0.0:
		_bagliore.scale = Vector3.ONE * scala * lerpf(0.6, 1.0, luce)


## La run del Sole: la stella accesa e il Sole intero che gira.
func mostra_sole(si: bool) -> void:
	_e_il_sole = si
