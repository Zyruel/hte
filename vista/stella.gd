class_name Stella
extends Node3D
## La stella del Plastico (R-GEN-334), da sola al centro della sua scena, vista a 3/4, su un fondo blu notte.
## Durante l'innesco e una nube che gira; accesa, e la stella in sezione (R-COS-775): una stella a
## facce piatte con uno spicchio tolto, che mostra dentro gli strati e le fusioni che bruciano.
##
## Le facce esterne hanno un colore pieno scelto quando si costruisce la forma, in base a quanto
## guardano verso una luce finta: niente luci vere da calcolare, il modo piu leggero di disegnare
## (R-GEN-320). Le due facce del taglio le colora uno shader (taglio_della_stella.gdshader) con i
## numeri della logica (logica/sezione_della_stella.gd). I colori vengono dalle tavole di stile
## (mockup/hte_tavole_stile.html, Plastico).

## Si anima solo quando si vede: con l'elenco degli elementi aperto sopra si ferma, e la scena non
## si ridisegna.
var animata := true

## Il carattere Morbido (R-COS-1675, prompt 104): la superficie della stella e la nube lisce, con i vertici tutti alla
## stessa distanza dal centro, invece che scabre. La nube vale anche per il suo bagliore e per il Sole della run del
## Sole, fatti con lo stesso poliedro. Tutte e due Morbido, scelta di design sul foglio di prova del prompt 104. Si
## leggono quando la stella si costruisce; l'opzione di prova --stella-morbida= le cambia (opzioni_di_prova.gd).
static var superficie_morbida := true
static var nube_morbida := true

const FONDO := Color("#05070d")
const COLORI_DELLA_STELLA := [Color("#a83a22"), Color("#e0562b"), Color("#ff8a3d"),
	Color("#ffb04f"), Color("#ffd27a"), Color("#fff1b8")]
## La superficie della stella molto massiccia, una supergigante blu (R-COS-890): #9CBDFF, il colore di una
## stella di 19.000-21.000 K della tabella 5 di Harre e Heller 2021 portato in sRGB (F-COS-1042, F-COS-1830),
## sulle facce in piena luce. Le facce in ombra sono la stessa luce piu debole (in luce lineare), quella che
## guarda la luce e piu vicina al bianco; i passi sono quelli della tavolozza di prima.
const COLORI_DELLA_STELLA_AZZURRA := [Color("#3e4d6b"), Color("#566990"), Color("#738cbe"),
	Color("#8dace8"), Color("#9cbdff"), Color("#cbdaff")]
const COLORI_DELLA_NUBE :=[Color("#2b3550"), Color("#36456a"), Color("#4a5d88"),
	Color("#6a7fae"), Color("#8d9bbd"), Color("#b9c4dd")]
## Il colore di ogni elemento nella sezione: gli strati (R-COS-777) e i granelli (R-COS-779).
## Proposta del prototipo: dal rosso dell'idrogeno al giallo chiaro del silicio, come la stella che
## si scalda verso il centro; il ferro, che non brucia piu, freddo come l'acciaio.
const COLORI_DEGLI_ELEMENTI := {
	"idrogeno": Color("#b8402a"), "elio": Color("#ec7432"), "carbonio": Color("#6c6a80"),
	"neon": Color("#ff5f9e"), "ossigeno": Color("#ffb44c"), "silicio": Color("#ffe9a8"),
	"ferro": Color("#a9b4cc"),
	# I granelli della cattura lenta dell'intermedia diventano piombo, il suo prodotto piu abbondante:
	# grigio piombo, piu scuro e piu blu del ferro (prompt 75, Proposta).
	"piombo": Color("#7a8094")}
## Il bagliore del deuterio della nube troppo piccola (R-COS-224): arancione, come una nana bruna giovane che
## brucia il deuterio, a 2000-3000 K (Harre e Heller 2021: #FF913F a 2300-2400 K, in RGB lineare, che in sRGB
## e #FFB777; F-COS-905, F-COS-1830). Le facce piu scure sono la stessa luce in ombra (in luce lineare).
const COLORI_DEL_BAGLIORE := [Color("#563b23"), Color("#7e5937"), Color("#ae7b4f"),
	Color("#d79a63"), Color("#ffb777"), Color("#ffc9a0")]
## Da dove arriva la luce finta: dall'alto, da sinistra e un po' da davanti.
const LUCE := Vector3(-0.5, 0.8, 0.45)
const VELOCITA := 0.35   # radianti al secondo, la nube che gira
const RAGGIO_DELLA_STELLA := 2.1
## Di quanto si stringe la stella nel momento piu stretto della Pulsazione: un ventesimo (R-COS-813). Lo legge
## anche l'anello che si chiude (tocco_a_schermo.gd), che finisce proprio sul bordo della stella stretta.
const STRETTA_DELLA_PULSAZIONE := 0.05
## Quante volte al secondo avanza l'animazione della sezione: ogni passo fa ridisegnare la scena,
## quindi pochi passi consumano meno batteria (R-GEN-320). Numero del prototipo.
const PASSI_AL_SECONDO := 15.0
## La sfera della stella: 16 spicchi attorno all'asse e 10 fasce dal polo nord al polo sud.
const SPICCHI := 16
const FASCE := 10
## Gli spicchi tolti (R-COS-776): 4 su 16, un quarto, quelli che guardano la camera.
const SPICCHI_TOLTI := 4
## Il disco dell'Accrescimento (disco_dell_accrescimento.gdshader): dove finisce, in raggi della stella, e i
## suoi colori. Il gas e l'idrogeno della sezione, i granelli e l'anello caldo piu chiari, come la stella che
## si scalda verso il centro. Numeri e colori del prototipo.
const RAGGIO_DEL_DISCO := 1.4
const COLORE_DEL_GAS := Color("#b8402a")
const COLORE_DEI_GRANELLI := Color("#ff8a3d")
const COLORE_DELL_ANELLO := Color("#fff1b8")

var _perno := Node3D.new()
## Il Sole della run del Sole (scelta di design "Isometrica fluida", motivo "Un sistema vivo"): una stella intera a facce,
## senza lo spicchio, perche il Sole non fonde niente e la sezione non ha niente da mostrare (R-COS-607). Gira su se
## stesso a ogni fotogramma, ed e piu piccolo della stella delle altre run, perche nella scena ci stia il sistema.
## Licenza: il Sole vero e molto piu piccolo delle orbite, e gira in circa un mese; la misura e la velocita sono del gioco.
const SCALA_DEL_SOLE := 0.42
const GIRO_DEL_SOLE := 0.3   # radianti al secondo
var _sole := MeshInstance3D.new()
var _e_il_sole := false
var _nube := MeshInstance3D.new()
var _bagliore := MeshInstance3D.new()
var _sezione := Node3D.new()
var _superficie_arancione := MeshInstance3D.new()
var _superficie_azzurra := MeshInstance3D.new()
var _materiale_del_taglio := ShaderMaterial.new()
var _disco := MeshInstance3D.new()
var _materiale_del_disco := ShaderMaterial.new()
var _accesa := false
var _camera: Camera3D
var _tempo := 0.0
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
	# La scena della stella e piu larga che alta (R-COS-772): l'angolo della camera si misura
	# sull'altezza, cosi la stella entra intera nello spazio libero.
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	camera.fov = 40.0
	# Senza la lastra la stella riempie quasi tutta l'altezza della scena (R-GEN-334).
	var distanza := 8.4
	var alto := deg_to_rad(32.0)
	var lato := deg_to_rad(45.0)
	camera.position = Vector3(sin(lato) * cos(alto), sin(alto), cos(lato) * cos(alto)) * distanza
	add_child(camera)
	# La camera guarda un po' sopra il centro della stella. Lo spicchio tolto e la parte davanti, e da
	# sopra la parte davanti in basso e il bordo inferiore della stella: senza di lei la stella sembra
	# piu in alto, e mirare piu su la riporta al centro della scena (misurato sui fotogrammi).
	camera.look_at_from_position(camera.position, Vector3(0, 0.45, 0))

	# La nube dell'innesco gira attorno al perno.
	add_child(_perno)
	_nube.mesh = _poliedro(1.45, COLORI_DELLA_NUBE, 11)
	_perno.add_child(_nube)
	# Il bagliore della nube troppo piccola: la stessa nube, di rosso cupo, al posto dell'altra.
	_bagliore.mesh = _poliedro(1.45, COLORI_DEL_BAGLIORE, 11)
	_bagliore.visible = false
	_perno.add_child(_bagliore)

	# La stella in sezione non gira: lo spicchio tolto guarda sempre la camera (R-COS-776).
	_sezione.visible = false
	add_child(_sezione)
	var taglio := MeshInstance3D.new()
	var forme := _stella_con_lo_spicchio(RAGGIO_DELLA_STELLA, 7, COLORI_DELLA_STELLA)
	_superficie_arancione.mesh = forme["superficie"]
	# La pelle azzurra della molto massiccia: la stessa forma (stesso seme), con l'altra tavolozza. Si
	# costruisce una volta sola e si mostra l'una o l'altra: cambiare colore non costa niente.
	_superficie_azzurra.mesh = _stella_con_lo_spicchio(RAGGIO_DELLA_STELLA, 7,
		COLORI_DELLA_STELLA_AZZURRA)["superficie"]
	_superficie_azzurra.visible = false
	taglio.mesh = forme["taglio"]
	_materiale_del_taglio.shader = preload("res://vista/taglio_della_stella.gdshader")
	_materiale_del_taglio.set_shader_parameter("raggio_della_stella", RAGGIO_DELLA_STELLA)
	taglio.material_override = _materiale_del_taglio
	_sezione.add_child(_superficie_arancione)
	_sezione.add_child(_superficie_azzurra)
	_sezione.add_child(taglio)

	# Il disco dell'Accrescimento: nel piano dell'equatore, con lo spicchio tolto come la stella.
	_disco.mesh = _disco_con_lo_spicchio(RAGGIO_DELLA_STELLA * 0.95, RAGGIO_DELLA_STELLA * RAGGIO_DEL_DISCO)
	_materiale_del_disco.shader = preload("res://vista/disco_dell_accrescimento.gdshader")
	var md := _materiale_del_disco
	md.set_shader_parameter("raggio_della_stella", RAGGIO_DELLA_STELLA)
	md.set_shader_parameter("raggio_esterno", RAGGIO_DEL_DISCO)
	md.set_shader_parameter("colore_del_gas", COLORE_DEL_GAS)
	md.set_shader_parameter("colore_dei_granelli", COLORE_DEI_GRANELLI)
	md.set_shader_parameter("colore_dell_anello", COLORE_DELL_ANELLO)
	_disco.material_override = md
	_disco.visible = false
	_sezione.add_child(_disco)

	# Il Sole della run del Sole: la stessa tavolozza della stella, intero, a facce.
	_sole.mesh = _poliedro(RAGGIO_DELLA_STELLA, COLORI_DELLA_STELLA, 5)
	_sole.scale = Vector3.ONE * SCALA_DEL_SOLE
	_sole.visible = false
	add_child(_sole)


func _process(delta: float) -> void:
	if not animata:
		return
	# Il Sole gira a ogni fotogramma: e la scena viva della run del Sole (scelta di design, "Isometrica fluida").
	if _accesa and _e_il_sole:
		_sole.rotate_y(GIRO_DEL_SOLE * delta)
		return
	# La sezione avanza a passi, PASSI_AL_SECONDO volte al secondo: ogni passo fa ridisegnare la scena, e tra un
	# passo e l'altro lo schermo resta fermo (R-GEN-320, R-COS-784). La nube dell'innesco gira fluida, a ogni
	# fotogramma; a passi anche lei con l'opzione delle animazioni ridotte (R-GEN-458).
	_dall_ultimo_passo += delta
	if not _accesa:
		if (not RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)
				or _dall_ultimo_passo >= 1.0 / PASSI_AL_SECONDO):
			_perno.rotate_y(VELOCITA * _dall_ultimo_passo)
			_dall_ultimo_passo = 0.0
		return
	if _dall_ultimo_passo >= 1.0 / PASSI_AL_SECONDO:
		_tempo += _dall_ultimo_passo
		_dall_ultimo_passo = 0.0
		_materiale_del_taglio.set_shader_parameter("tempo", _tempo)
		if _disco.visible:
			_materiale_del_disco.set_shader_parameter("tempo", _tempo)


## Dove sta la stella sullo schermo della sua scena: il centro e il raggio in pixel, proiettati dalla
## camera. Servono agli eventi a schermo, che cadono sulla stella o compaiono nel suo nucleo.
func centro_e_raggio_a_schermo() -> Array:
	var centro := _camera.unproject_position(Vector3.ZERO)
	var raggio := RAGGIO_DELLA_STELLA * (SCALA_DEL_SOLE if _e_il_sole and _accesa else 1.0)
	var di_lato := _camera.unproject_position(_camera.global_transform.basis.x * raggio)
	return [centro, centro.distance_to(di_lato)]


## Mostra la nube durante l'innesco, piu grande man mano che si comprime, e la stella in sezione dopo.
func mostra(accesa: bool, quota_dell_innesco: float) -> void:
	_bagliore.visible = false
	if accesa != _accesa or (not accesa and not _nube.visible):
		_accesa = accesa
		_nube.visible = not accesa
	# Accesa: la stella in sezione, o nella run del Sole il Sole intero.
	if _sezione.visible != (accesa and not _e_il_sole):
		_sezione.visible = accesa and not _e_il_sole
	if _sole.visible != (accesa and _e_il_sole):
		_sole.visible = accesa and _e_il_sole
	var scala := 1.0 if accesa else lerpf(1.35, 0.8, clampf(quota_dell_innesco, 0.0, 1.0))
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


## Il tocco sulla stella accesa (logica/tocco.gd): con la Pulsazione la stella si stringe di poco a
## meta di ogni pulsazione, "compressione" da 0 a 1; con troppo calore si gonfia, "gonfiore" sono i
## secondi che restano. La scala cambia solo quando si sposta di piu di un pixel circa, cosi la scena
## non si ridisegna a ogni fotogramma per niente (R-GEN-320).
func mostra_tocco(compressione: float, gonfiore: float) -> void:
	var scala := 1.0 - STRETTA_DELLA_PULSAZIONE * compressione
	if gonfiore > 0.0:
		# Gonfia di un decimo, e nell'ultimo secondo torna com'era.
		scala *= 1.0 + 0.1 * clampf(gonfiore, 0.0, 1.0)
	if absf(_sezione.scale.x - scala) > 0.002 or (scala == 1.0 and _sezione.scale.x != 1.0):
		_sezione.scale = Vector3.ONE * scala


## Passa allo shader gli strati e i fronti di adesso, come li dice la logica
## (SezioneDellaStella.stato): la vista non rifa i conti (R-GEN-327).
func mostra_sezione(stato: Dictionary) -> void:
	# Il colore della pelle lo dice la logica; si cambia solo quando cambia, per non ridisegnare per niente.
	var azzurra: bool = stato.get("superficie", "arancione") == "azzurra"
	if _superficie_azzurra.visible != azzurra:
		_superficie_azzurra.visible = azzurra
		_superficie_arancione.visible = not azzurra
	# Il disco dell'Accrescimento: si vede quando l'Accrescimento produce (forza sopra 0).
	var forza_del_disco: float = stato.get("accrescimento", 0.0)
	if _disco.visible != (forza_del_disco > 0.0):
		_disco.visible = forza_del_disco > 0.0
	if forza_del_disco > 0.0:
		_materiale_del_disco.set_shader_parameter("forza", forza_del_disco)
	var strati: Array = stato["strati"]
	var raggi := PackedFloat32Array([0, 0, 0, 0, 0])
	var colori := PackedColorArray([Color.BLACK, Color.BLACK, Color.BLACK, Color.BLACK, Color.BLACK])
	for i in strati.size():
		raggi[i] = strati[i]["raggio"]
		# Il renderer di compatibilita (quello per il web e i telefoni) disegna i colori dello shader cosi
		# come arrivano: si passano come sono scritti, senza convertirli. Provato sui fotogrammi.
		colori[i] = COLORI_DEGLI_ELEMENTI[strati[i]["elemento"]]
	var fronti: Array = stato["fronti"]
	var f_raggio := PackedFloat32Array([0, 0, 0, 0, 0, 0])
	var f_forza := PackedFloat32Array([0, 0, 0, 0, 0, 0])
	var f_combustibile := PackedColorArray([Color.BLACK, Color.BLACK, Color.BLACK, Color.BLACK,
		Color.BLACK, Color.BLACK])
	var f_cenere := f_combustibile.duplicate()
	for i in fronti.size():
		f_raggio[i] = fronti[i]["raggio"]
		f_forza[i] = fronti[i]["forza"]
		f_combustibile[i] = COLORI_DEGLI_ELEMENTI[fronti[i]["combustibile"]]
		f_cenere[i] = COLORI_DEGLI_ELEMENTI[fronti[i]["cenere"]]
	var m := _materiale_del_taglio
	m.set_shader_parameter("quanti_strati", strati.size())
	m.set_shader_parameter("raggi", raggi)
	m.set_shader_parameter("colori", colori)
	m.set_shader_parameter("quanti_fronti", fronti.size())
	m.set_shader_parameter("fronti_raggio", f_raggio)
	m.set_shader_parameter("fronti_forza", f_forza)
	m.set_shader_parameter("fronti_combustibile", f_combustibile)
	m.set_shader_parameter("fronti_cenere", f_cenere)


# ---------- le forme ----------

## Il materiale di tutte le forme: niente luce, il colore e quello scritto nei vertici.
static func _materiale() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	# Si disegnano tutte e due le facce dei triangoli: cosi non conta in che verso girano i vertici.
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Il colore di una faccia: piu la faccia guarda la luce, piu il colore e chiaro.
static func _colore_della_faccia(normale: Vector3, colori: Array) -> Color:
	var luce := clampf(normale.dot(LUCE.normalized()) * 0.5 + 0.5, 0.0, 0.999)
	return colori[int(luce * colori.size())]


## "centro" e un punto dentro la forma: la normale della faccia deve guardare dalla parte opposta.
static func _triangolo(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, colori: Array,
		centro: Vector3) -> void:
	var normale := (b - a).cross(c - a).normalized()
	if normale.dot((a + b + c) / 3.0 - centro) < 0.0:
		normale = -normale
	st.set_color(_colore_della_faccia(normale, colori))
	st.set_normal(normale)
	for v in [a, b, c]:
		st.add_vertex(v)


## La stella con lo spicchio tolto (R-COS-776). Una sfera a facce, fatta di SPICCHI attorno all'asse
## e FASCE dal polo nord al sud, con i vertici spostati un po' a caso (il "plastico"); mancano gli
## SPICCHI_TOLTI che guardano la camera, tra l'angolo 0 (asse x) e 90 gradi (asse z).
## Restituisce due forme: "superficie", le facce esterne, e "taglio", le due facce piane del taglio,
## che colora lo shader. I bordi del taglio usano gli stessi vertici della superficie, cosi combaciano.
static func _stella_con_lo_spicchio(raggio: float, seme: int, colori: Array) -> Dictionary:
	var caso := RandomNumberGenerator.new()
	caso.seed = seme
	# punti[fascia][spicchio]: fascia 0 e il polo nord, FASCE il polo sud; lo spicchio 0 e l'asse x.
	var punti := []
	for f in FASCE + 1:
		var riga := []
		var theta := PI * f / FASCE
		var r_del_polo := raggio * caso.randf_range(0.95, 1.05)
		for s in SPICCHI + 1:
			var phi := TAU * s / SPICCHI
			var r := r_del_polo if f == 0 or f == FASCE else raggio * caso.randf_range(0.93, 1.06)
			if superficie_morbida:
				r = raggio
			riga.append(Vector3(sin(theta) * cos(phi) * r, cos(theta) * r, sin(theta) * sin(phi) * r))
		# L'ultimo spicchio torna al primo: stesso punto, cosi la sfera si chiude senza fessure.
		riga[SPICCHI] = riga[0]
		punti.append(riga)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f in FASCE:
		for s in range(SPICCHI_TOLTI, SPICCHI):
			var a: Vector3 = punti[f][s]
			var b: Vector3 = punti[f][s + 1]
			var c: Vector3 = punti[f + 1][s]
			var d: Vector3 = punti[f + 1][s + 1]
			if f > 0:
				_triangolo(st, a, b, c, colori, Vector3.ZERO)
			if f < FASCE - 1:
				_triangolo(st, b, d, c, colori, Vector3.ZERO)
	st.set_material(_materiale())
	var superficie := st.commit()

	# Le due facce del taglio: dall'asse al bordo, una fascia alla volta. La prima sta nel piano
	# x-y (spicchio 0) e si vede a destra, la seconda nel piano z-y (spicchio SPICCHI_TOLTI) e si vede
	# a sinistra. Il colore dei vertici dice solo quanto e chiara la faccia: quella di sinistra guarda
	# la luce finta, che arriva da sinistra, e lo shader la fa piu chiara.
	var tg := SurfaceTool.new()
	tg.begin(Mesh.PRIMITIVE_TRIANGLES)
	for bordo in [[0, 0.8], [SPICCHI_TOLTI, 1.0]]:
		var s: int = bordo[0]
		tg.set_color(Color(bordo[1], bordo[1], bordo[1]))
		for f in FASCE:
			var p: Vector3 = punti[f][s]
			var q: Vector3 = punti[f + 1][s]
			var asse_p := Vector3(0, p.y, 0)
			var asse_q := Vector3(0, q.y, 0)
			for v in [asse_p, p, q, asse_p, q, asse_q]:
				tg.add_vertex(v)
	var taglio := tg.commit()
	return {"superficie": superficie, "taglio": taglio}


## Il disco dell'Accrescimento: un anello piatto nel piano dell'equatore (y = 0), tra "dentro" e "fuori", a
## poligoni come la stella (uno spicchio ogni 22,5 gradi). Manca lo spicchio tolto della stella, tra l'angolo 0
## (asse x) e 90 gradi (asse z), cosi il taglio si vede intero e il disco sembra tagliato con la stella.
## Il bordo dentro sta un po' sotto la superficie, che e a facce (e fuori dal Morbido ha i vertici spostati a caso): cosi il disco la tocca
## sempre, e lo shader accende l'anello caldo dove il disco esce dalla stella.
static func _disco_con_lo_spicchio(dentro: float, fuori: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in range(SPICCHI_TOLTI, SPICCHI):
		var a := TAU * s / SPICCHI
		var b := TAU * (s + 1) / SPICCHI
		var da := Vector3(cos(a), 0, sin(a))
		var db := Vector3(cos(b), 0, sin(b))
		for v in [da * dentro, da * fuori, db * fuori, da * dentro, db * fuori, db * dentro]:
			st.add_vertex(v)
	return st.commit()


## Un icosaedro diviso una volta (80 facce), con i vertici spostati un po' a caso: la nube.
static func _poliedro(raggio: float, colori: Array, seme: int) -> ArrayMesh:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var punti := [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var facce := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9],
		[5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6],
		[3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	# Ogni triangolo si divide in quattro con i punti a meta dei lati.
	var meta := {}
	var piu_facce := []
	for f in facce:
		var m := []
		for lato in [[f[0], f[1]], [f[1], f[2]], [f[2], f[0]]]:
			var chiave := "%d-%d" % [mini(lato[0], lato[1]), maxi(lato[0], lato[1])]
			if not meta.has(chiave):
				meta[chiave] = punti.size()
				punti.append((punti[lato[0]] + punti[lato[1]]) / 2.0)
			m.append(meta[chiave])
		piu_facce += [[f[0], m[0], m[2]], [f[1], m[1], m[0]], [f[2], m[2], m[1]], [m[0], m[1], m[2]]]
	var caso := RandomNumberGenerator.new()
	caso.seed = seme
	for i in punti.size():
		var scarto := caso.randf_range(0.9, 1.08)
		punti[i] = punti[i].normalized() * raggio * (1.0 if nube_morbida else scarto)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f in piu_facce:
		_triangolo(st, punti[f[0]], punti[f[2]], punti[f[1]], colori, Vector3.ZERO)
	st.set_material(_materiale())
	return st.commit()



## La run del Sole: la stella accesa e il Sole intero che gira, al posto della stella in sezione.
func mostra_sole(si: bool) -> void:
	_e_il_sole = si
