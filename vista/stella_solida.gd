class_name StellaSolida
extends Node3D
## La stella della Run in 3D (R-COS-1991): una sfera aperta davanti, dentro gli strati a gradini, in fondo il cuore
## che sporge come una cupola, e attorno il disco del gas. Facce piatte con il colore nei vertici, o dato dallo shader
## per cio che cambia vivendo (la superficie e il gas), un caso fisso e niente luci di Godot: il tono di ogni faccia lo
## calcola lo shader dalla sua direzione, perche la stella gira e la luce no.
##
## Una mesh per pezzo (la superficie, ogni strato, ogni gradino, la cupola, il gas), costruite una volta e rifatte solo
## quando cambia il numero degli strati. Ciò che cambia spesso, anche il colore che invecchia e gli spessori, e un
## parametro dello shader: ridisegnare la forma non serve. Chi sta davanti e chi dietro lo decide la profondita della
## scheda grafica.
##
## La camera e sua (una Camera3D dritta, che non si muove): per le due viste e il mezzo si sposta e si gira la stella,
## con i conti di CameraDellaStella (R-COS-2380). Le misure qui sono in punti del disegno divisi per 100.

const UNITA := 0.01
## Quante luci degli eventi gli shader della stella sanno sommare.
const LUCI_DEGLI_EVENTI := 2
## I colori degli strati, dal fuori verso il cuore, e il cuore (R-COS-2385).
const COLORI_DEGLI_STRATI := ColoriDegliOggetti.STRATI_DELLA_RUN
const COLORE_DEL_CUORE := ColoriDegliOggetti.CUORE_VUOTO
const BLU_NOTTE := Color("#0b1120")
const LATI := 44          # gli spicchi degli strati e dei gradini, attorno all'asse dell'apertura
const LATI_FITTI := 36    # quelli della superficie e della cupola
const FASCE_DELLA_PELLE := 11
const FASCE_DELLA_CUPOLA := 4

## Il battito del cuore (R-COS-2224): quanto si gonfia la cupola, quante volte al secondo, e quante da pieno; e il
## tremore della stella con il cuore pieno, in gradi. Numeri scelti a occhio, da confermare.
const BATTITO := 0.02
const BATTITI := 0.6
const BATTITI_DA_PIENO := 1.6
const TREMORE := 0.5
## Il respiro dal verde in su (R-COS-2160): quanto si gonfia e si stringe la stella, e quante volte al secondo. Numeri
## scelti a occhio, da confermare.
const RESPIRO := 0.015
const RESPIRI := 0.5
## Quanti secondi dura il passaggio dal colore e dagli spessori di prima a quelli nuovi (R-COS-2107).
const SECONDI_DEL_PASSAGGIO := 3.0
## Gli spessori si guardano a passi di un cinquecentesimo del raggio dell'apertura, circa un pixel: sotto, il disegno
## non cambia a vista (R-GEN-320). I colori a passi di un livello su 255.
const PASSO_DEGLI_SPESSORI := 0.002
## Il disco del gas svanisce andando agli acquisti, tra questi due punti della camera.
const IL_GAS_SVANISCE := [0.1, 0.7]
const PASSO_DEI_COLORI := 1.0 / 255.0
## Quanti secondi ci mette uno strato nuovo a crescere (R-COS-2411).
const SECONDI_DELLO_STRATO := 1.2
## Un bersaglio che si sposta piu di cosi, in un canale di colore o nello spessore di uno strato, e un salto (una fase
## nuova, l'avviso): il passaggio riparte. Sotto, e la stella che cresce: il bersaglio si sposta e il passaggio continua.
const SALTO_DEL_COLORE := 0.05
const SALTO_DELLO_SPESSORE := 0.02

## Per guardare i fotogrammi (--oscillazione): la stella ferma a un punto dell'oscillazione, da -1 a 1; NAN se no.
static var oscillazione_fissa := NAN

var camera := Camera3D.new()
var _corpo := Node3D.new()
var _pelle: ShaderMaterial

var _strati: Array[ShaderMaterial] = []
var _gradini: Array[ShaderMaterial] = []
var _cuore: ShaderMaterial
var _quanti_strati := 1
## Il disco del gas, figlio della scena e non della stella: non oscilla e non si gonfia con lei (R-COS-2388).
var _disco := DiscoDellaStella.new()
var _stato: Dictionary = {}
## La superficie e cio che la accompagna (superficie, labbro, quattro tinte del gas) e gli spessori degli
## strati: quelli che si vedono adesso, quelli da cui e partito il passaggio e quelli a cui va. Vuoti: nessuna stella.
var _colori := PackedColorArray()
var _colori_da := PackedColorArray()
var _colori_verso := PackedColorArray()
var _spessori := PackedFloat32Array()
var _spessori_da := PackedFloat32Array()
var _spessori_verso := PackedFloat32Array()
var _passato := SECONDI_DEL_PASSAGGIO
## Il numero della run della stella che si vede: una stella nuova prende subito i suoi colori.
var _run := -1
## Quanto e cresciuto lo strato appena nato, da 0 a 1.
var _crescita := 1.0
## La stella che nasce dalla nube (R-COS-2412): da quanti secondi, e la nube com'era a schermo quando si e accesa.
var _nascita := NascitaDellaStella.DURATA
var _nube: MeshInstance3D = null
var _nube_di_partenza := {}
## La camera dell'ultima inquadratura, per i raggi degli strati, e quanto il cuore e gonfio per il battito.
var _camera_t := 0.0
var _battito := 1.0
## Il raggio del cuore di adesso, dagli stessi conti dei raggi degli strati.
var _raggio_del_cuore := 0.0
var _secondi := 0.0
var _inquadratura := {}
## Il punto di fuga e la distanza focale dell'ultima inquadratura, in pixel della finestra.
var _centro_a_schermo := Vector2.ZERO
var _fuoco := 1.0
## Quanto la stella e gonfia per il calore: 1 da ferma.
var _scala_del_tocco := 1.0
var _respira := false
## Quanto l'onda gravitazionale la allunga in largo e la schiaccia in alto adesso.
var _onda := 0.0


func _ready() -> void:
	camera.position = Vector3(0, 0, CameraDellaStella.DISTANZA * UNITA)
	add_child(camera)
	add_child(_corpo)

	add_child(_disco)


## Riceve lo stato dalla logica (StratiDellaRun.stato_del_disegno): rifa le forme solo se servono, poi passa i numeri agli shader.
## Un colore o uno spessore nuovo di una stella che si vede gia arriva un poco alla volta, in inquadra.
func mostra(stato: Dictionary) -> void:
	_stato = stato
	var strati: int = stato["strati"].size()
	var da_ridare := strati != _quanti_strati or _corpo.get_child_count() == 0
	if da_ridare:
		# Uno strato in piu della stella che si vede gia: cresce dal bordo del cuore.
		# Se un altro stava ancora crescendo da poco, crescono insieme.
		if strati > _quanti_strati and _corpo.get_child_count() > 0 and stato.get("run", -1) == _run:
			if _crescita >= 0.5:
				_crescita = 0.0
				CameraDellaStella.strati_di_prima = _quanti_strati
		else:
			_crescita = 1.0
		CameraDellaStella.crescita_di_adesso = crescita()
		_quanti_strati = strati
		_costruisci(strati)
		_inquadratura = {}
	var colori := _colori_di(stato)
	var spessori := _spessori_di(stato)
	# Gli elenchi "Packed" assegnati restano lo stesso elenco: quelli che cambiano sono copie.
	if _colori.is_empty() or stato.get("run", -1) != _run:
		_run = stato.get("run", -1)
		_colori = colori.duplicate()
		_colori_verso = colori
		_spessori = spessori.duplicate()
		_spessori_verso = spessori
		_passato = SECONDI_DEL_PASSAGGIO
		da_ridare = true
	elif colori != _colori_verso or spessori != _spessori_verso:
		_cambia_bersaglio(colori, spessori)
		da_ridare = true
	# A bersaglio fermo gli shader hanno gia i loro numeri: ridarli a ogni giro si paga.
	if da_ridare:
		_dipingi()
		_metti_i_raggi()

	for i in _strati.size():
		var riga: Dictionary = stato["strati"][i]
		_scrivi(_strati[i], "spento", 0.0 if riga["acceso"] else 1.0)
	_scrivi(_cuore, "pieno_di_ferro", quanto_di_ferro(stato))


## Il troppo calore: la stella si gonfia di un decimo. Dal verde in su respira (R-COS-2160), se "respira". Si vede
## nella vista stella: avvicinandosi svanisce, perche le righe degli strati stiano ferme.
func mostra_tocco(gonfiore: float, respira := false) -> void:
	_respira = respira
	var scala := 1.0 + 0.1 * clampf(gonfiore, 0.0, 1.0)
	# Solo quando si sposta di circa un pixel, per non ridisegnare per niente (R-GEN-320).
	if absf(_scala_del_tocco - scala) > 0.002 or (scala == 1.0 and _scala_del_tocco != 1.0):
		_scala_del_tocco = scala


## Cio che gli eventi a schermo fanno alla stella (EventiASchermo.effetti_sulla_stella): fino a due luci sulla
## superficie e sul cuore, la scossa e la tinta del disco, e la stella schiacciata dall'onda gravitazionale. "da" e
## l'angolo della scena degli eventi, in pixel della finestra in 3D.
func reagisci(effetti: Dictionary, da: Vector2) -> void:
	_onda = effetti["onda"]
	if sta_nascendo():
		_illumina([_luce_della_nascita(da)], da)
	else:
		_illumina(effetti["luci"], da)
	_scuoti_il_disco(effetti["disco"])


## Il punto dello spazio, alla profondita del centro della stella, che cade in quel punto della finestra in 3D. Non e
## Camera3D.project_position: con il punto di fuga spostato (set_frustum) quella sbaglia di quanto e spostato.
func _nel_mondo(punto: Vector2) -> Vector3:
	var z := _disco.position.z
	var su := (camera.position.z - z) / _fuoco
	return Vector3((punto.x - _centro_a_schermo.x) * su, (_centro_a_schermo.y - punto.y) * su, z)


## La luce di un punto dello schermo, portata nel mondo 3D alla profondita del centro della stella.
func _illumina(luci: Array, da: Vector2) -> void:
	var profondita := camera.position.z - _disco.position.z
	for i in LUCI_DEGLI_EVENTI:
		var posto := Vector4.ZERO
		var tinta := Vector4.ZERO
		if i < luci.size() and camera.is_inside_tree():
			var luce: Dictionary = luci[i]
			var dove: Vector2 = da + luce["dove"]
			var centro := _nel_mondo(dove)
			var largo := _nel_mondo(dove + Vector2(luce["r"], 0.0)).x - centro.x
			posto = Vector4(centro.x, centro.y, largo, luce["a"])
			var colore: Color = luce["tinta"]
			tinta = Vector4(colore.r, colore.g, colore.b, profondita)
		for m: ShaderMaterial in [_pelle, _cuore] + _strati:
			_scrivi(m, "luce_%d" % i, posto)
			_scrivi(m, "tinta_%d" % i, tinta)


func _scuoti_il_disco(disco: Dictionary) -> void:
	_disco.scrivi("mossa", int(disco.get("mossa", MotiDegliEventi.Mossa.NIENTE)))
	if disco.is_empty():
		_disco.scrivi("forza", 0.0)
		return
	for nome: String in ["numeri", "forza", "angolo", "largo", "trema"]:
		_disco.scrivi(nome, disco[nome])
	_disco.scrivi("tinta_dell_evento", in_vettore(disco["tinta"]))


## Mette la stella dove la vuole la camera, per uno schermo largo e alto "misura". Con "fotogramma" i secondi passati,
## fa avanzare l'oscillazione; con "ferma" (animazioni ridotte, R-GEN-458) la stella non oscilla.
## Ferma, non tocca niente se non cambia niente, cosi la scena non si ridisegna per niente.
func inquadra(dove: CameraDellaStella, misura: Vector2, fotogramma: float, ferma: bool, girata := NAN) -> void:
	_avanza_la_crescita(fotogramma, ferma)
	_avanza_la_nascita(fotogramma, ferma)
	_avanza_il_passaggio(fotogramma, ferma)
	# La stella e il disco si muovono a ogni fotogramma, non a scatti (R-COS-2431); con "ferma" il tempo non passa.
	if not ferma:
		_secondi += fotogramma
	var respiro := 1.0
	if _respira and not ferma:
		respiro += RESPIRO * sin(_secondi * TAU * RESPIRI)
	var tocco := lerpf(_scala_del_tocco * respiro, 1.0, clampf(dove.posizione, 0.0, 1.0))
	if sta_nascendo():
		tocco *= maxf(NascitaDellaStella.stella(_nascita), 0.001)
	var oscillazione := 0.0 if ferma else CameraDellaStella.oscillazione(_secondi)
	if not is_nan(oscillazione_fissa):
		oscillazione = oscillazione_fissa * deg_to_rad(CameraDellaStella.OSCILLAZIONE)
	# La fine della run tiene la stella girata com'era quando e morta.
	if not is_nan(girata):
		oscillazione = girata
	# Con il cuore pieno la stella trema appena (R-COS-2224). Le scritte no: non stanno nel solido.
	var pieno: bool = _stato.get("pieno", false)
	if pieno and not ferma:
		oscillazione += deg_to_rad(TREMORE) * sin(_secondi * 41.0)
	var nuova := {"t": dove.posizione, "osc": oscillazione, "misura": misura, "strati": _quanti_strati, "tocco": tocco, "onda": _onda,
		"crescita": _crescita, "nascita": _nascita, "gas": _stato.get("gas", false),
		"lontana": Vector2(CameraDellaStella.x_nella_vista_stella, CameraDellaStella.raggio_nella_vista_stella)}
	if _disco.visible:
		_disco.scrivi("secondi", _secondi)
	_batti_il_cuore(pieno, ferma)
	if nuova == _inquadratura or misura.x <= 0.0 or misura.y <= 0.0:
		return
	_inquadratura = nuova
	_camera_t = dove.posizione
	_metti_i_raggi()
	var p := CameraDellaStella.parametri(dove.posizione, oscillazione)
	var su := misura.x / CameraDellaStella.LARGHEZZA
	var base := CameraDellaStella.base(p)
	# La stretta e il gonfiore sono attorno al centro della sfera.
	var centro_della_sfera := Vector3(0, 0, -CameraDellaStella.CENTRO_DELLA_SFERA
		* CameraDellaStella.APERTURA)
	_corpo.transform = Transform3D(Basis.from_scale(Vector3(1.0 + _onda, 1.0 - _onda, 1.0))
		* base.scaled(Vector3.ONE * tocco),
		base * ((centro_della_sfera * (1.0 - tocco) + Vector3(0, 0, p["spinta"])) * UNITA))
	# Il disco sta attorno al centro della sfera come la vede la camera a stella non girata; il suo piano e gia inclinato
	# verso chi guarda (gas_della_stella.gdshader), e non gira con lei: girato due volte uscirebbe dallo schermo.
	var fermo := CameraDellaStella.base(CameraDellaStella.parametri(dove.posizione))
	_disco.transform = Transform3D(Basis.IDENTITY, fermo * ((centro_della_sfera + Vector3(0, 0, p["spinta"])) * UNITA))
	# Una camera con il punto di fuga fuori dal centro dello schermo (un "frustum" spostato): l'asse della stella
	# cade dove dice il disegno, con la stessa prospettiva in tutte le posizioni.
	var vicino := 1.0
	var fuoco: float = CameraDellaStella.DISTANZA * p["scala"] * su
	var centro: Vector2 = p["centro"] * su
	_centro_a_schermo = centro
	_fuoco = fuoco
	camera.set_frustum(misura.y * vicino / fuoco, Vector2(-(centro.x - misura.x / 2.0), centro.y - misura.y / 2.0)
		* (vicino / fuoco), vicino, 300.0)
	_posa_la_nube(centro)
	var gas := 1.0 - smoothstep(IL_GAS_SVANISCE[0], IL_GAS_SVANISCE[1], dove.posizione) if _stato.get("gas", false) else 0.0
	gas *= NascitaDellaStella.scritte(_nascita)
	_disco.scrivi("quanto_si_vede", gas)
	_disco.visible = gas > 0.0


## Lo strato nuovo cresce a ogni fotogramma, non a passi: sposta tutta la stella.
func _avanza_la_crescita(secondi: float, ferma: bool) -> void:
	if _crescita >= 1.0:
		return
	_crescita = 1.0 if ferma else minf(_crescita + secondi / SECONDI_DELLO_STRATO, 1.0)
	for i in range(CameraDellaStella.strati_di_prima, _strati.size()):
		_scrivi(_strati[i], "nasce", 1.0 - _crescita)


## Quanto e cresciuto lo strato nuovo, con una curva dolce: lo leggono i conti di scritte e tocchi.
func crescita() -> float:
	return smoothstep(0.0, 1.0, _crescita)


# ---------- la nascita dalla nube ----------

## La stella si accende: parte dalla nube che si vede, con il centro e il raggio in pixel della finestra in 3D, la mesh e
## come e girata verso la camera.
func nasci(nube: Mesh, centro: Vector2, raggio: float, girata: Basis) -> void:
	_nascita = 0.0
	_nube_di_partenza = {"centro": centro, "raggio": raggio, "girata": girata}
	if _nube == null:
		_nube = MeshInstance3D.new()
		add_child(_nube)
	_nube.mesh = nube
	# Un materiale suo: quello della mesh serve ancora alla nube della run dopo.
	_nube.material_override = nube.surface_get_material(0).duplicate()
	_nube.visible = false


func sta_nascendo() -> bool:
	return _nascita < NascitaDellaStella.DURATA


## Da quanti secondi la stella nasce; da quando e nata, la durata intera.
func nascita() -> float:
	return _nascita


func _avanza_la_nascita(secondi: float, ferma: bool) -> void:
	if not sta_nascendo():
		return
	_nascita = NascitaDellaStella.DURATA if ferma else minf(_nascita + secondi, NascitaDellaStella.DURATA)
	_nube.visible = sta_nascendo()
	if not sta_nascendo():
		finisci_la_nascita()


## La stella e quella di sempre: a fine nascita, o quando la run finisce prima.
func finisci_la_nascita() -> void:
	_nascita = NascitaDellaStella.DURATA
	if _nube != null:
		_nube.queue_free()
		_nube = null


## La nube va dal suo posto a quello della stella mentre si stringe; poi e il gas che si allarga attorno a lei.
func _posa_la_nube(centro: Vector2) -> void:
	if not sta_nascendo():
		return
	var parte := clampf(_nascita / NascitaDellaStella.STRETTA, 0.0, 1.0)
	var dove: Vector2 = _nube_di_partenza["centro"].lerp(centro, smoothstep(0.0, 1.0, parte))
	var da := _nel_mondo(dove)
	var un_raggio := _nel_mondo(dove + Vector2(_nube_di_partenza["raggio"], 0.0)).x - da.x
	var scala := un_raggio / Stella.RAGGIO_DELLA_NUBE * NascitaDellaStella.nube(_nascita)
	_nube.transform = Transform3D((_nube_di_partenza["girata"] as Basis).scaled(Vector3.ONE * scala), da)
	var m := _nube.material_override as ShaderMaterial
	_scrivi(m, "calore", NascitaDellaStella.calore(_nascita))
	_scrivi(m, "quanto_si_vede", NascitaDellaStella.gas(_nascita))


## La luce bianca della stella appena accesa, come quella di un evento: copre tutta la stella e si spegne.
func _luce_della_nascita(da: Vector2) -> Dictionary:
	var su: float = _inquadratura["misura"].x / CameraDellaStella.LARGHEZZA if not _inquadratura.is_empty() else 1.0
	var c := CameraDellaStella.centro_e_raggio(_camera_t, _quanti_strati)
	return {"dove": c[0] * su - da, "r": float(c[1]) * su * 1.7 * maxf(NascitaDellaStella.stella(_nascita), 0.3),
		"a": 1.05 * NascitaDellaStella.luce(_nascita),
		"tinta": ColoriDegliOggetti.LUCE_DEL_GAS_CALDO}


## Il cuore batte: la cupola si gonfia appena, e piu in fretta quando e pieno (R-COS-2224). Ferma con le animazioni
## ridotte.
func _batti_il_cuore(pieno: bool, ferma: bool) -> void:
	var cupola := _corpo.get_node_or_null("Cuore") as MeshInstance3D
	if cupola == null:
		return
	var battito := 0.0 if ferma else maxf(0.0, sin(_secondi * TAU * (BATTITI_DA_PIENO if pieno else BATTITI)))
	var nuovo := 1.0 + BATTITO * battito * battito
	if nuovo != _battito:
		_battito = nuovo
		_posa_il_cuore()


## La cupola e grande quanto il cuore di adesso, per il battito: cresce attorno al centro della sua base.
func _posa_il_cuore() -> void:
	var cupola := _corpo.get_node_or_null("Cuore") as MeshInstance3D
	var grande := _battito * _raggio_del_cuore / CameraDellaStella.RAGGIO_DEL_CUORE
	var centro := Vector3(0, 0, -_quanti_strati * CameraDellaStella.PASSO * UNITA)
	var nuova := Transform3D(Basis.from_scale(Vector3.ONE * grande), centro * (1.0 - grande))
	if cupola != null and not cupola.transform.is_equal_approx(nuova):
		cupola.transform = nuova


## Quanto il cuore ha gia preso il colore del ferro (R-COS-2385): cresce mentre si riempie, ed e quasi tutto quando e
## pieno. Lo usano la stella e le sue schegge.
static func quanto_di_ferro(stato: Dictionary) -> float:
	return 0.9 if stato["pieno"] else float(stato["cuore"]) * 0.6


## Il colore del cuore di quello stato, senza luci ne ombre: per le schegge e per il bordo delle scritte.
static func colore_del_cuore(stato: Dictionary) -> Color:
	return COLORE_DEL_CUORE.lerp(ColoriDegliOggetti.FERRO, quanto_di_ferro(stato))


static func _scrivi(m: ShaderMaterial, nome: String, valore: Variant) -> void:
	if m != null and m.get_shader_parameter(nome) != valore:
		m.set_shader_parameter(nome, valore)


# ---------- la stella che invecchia ----------

## I colori di quello stato, nell'ordine di _colori.
static func _colori_di(stato: Dictionary) -> PackedColorArray:
	var c := ColoriDegliOggetti.colori_della_run(stato["superficie"])
	var colori := PackedColorArray([c["superficie"], c["labbro"]] + c["gas"])
	for k in colori.size():
		colori[k] = Color(snappedf(colori[k].r, PASSO_DEI_COLORI), snappedf(colori[k].g, PASSO_DEI_COLORI),
			snappedf(colori[k].b, PASSO_DEI_COLORI))
	return colori


## Gli spessori degli strati di quello stato, senza il cuore, che e cio che resta; vuoti se non li dice.
static func _spessori_di(stato: Dictionary) -> PackedFloat32Array:
	var spessori := PackedFloat32Array()
	for quanto: float in stato.get("spessori", {}).get("strati", []):
		spessori.append(snappedf(quanto, PASSO_DEGLI_SPESSORI))
	return spessori


## La stella che si vede va verso colori e spessori nuovi. Un salto fa ripartire i 3 secondi; la crescita di ogni
## momento no, altrimenti il passaggio non finirebbe mai.
func _cambia_bersaglio(colori: PackedColorArray, spessori: PackedFloat32Array) -> void:
	if _e_un_salto(colori, spessori):
		# Uno strato appena nato parte da un filo e cresce.
		if not _spessori.is_empty():
			_spessori.resize(spessori.size())
		_colori_da = _colori.duplicate()
		_spessori_da = _spessori.duplicate()
		_passato = 0.0
	_colori_verso = colori
	_spessori_verso = spessori
	if _passato >= SECONDI_DEL_PASSAGGIO:
		_colori = colori.duplicate()
		_spessori = spessori.duplicate()


func _e_un_salto(colori: PackedColorArray, spessori: PackedFloat32Array) -> bool:
	if spessori.size() != _spessori_verso.size():
		return true
	for k in colori.size():
		var d := colori[k] - _colori_verso[k]
		if maxf(absf(d.r), maxf(absf(d.g), absf(d.b))) > SALTO_DEL_COLORE:
			return true
	for k in spessori.size():
		if absf(spessori[k] - _spessori_verso[k]) > SALTO_DELLO_SPESSORE:
			return true
	return false


## Colori e spessori che si vedono adesso, per chi deve ripartire da qui: la fine della run, che li tiene nella sua
## pagina, e percio in una forma che il salvataggio rilegge.
func aspetto_di_adesso() -> Dictionary:
	var colori := []
	for colore in _colori:
		colori.append(colore.to_html(false))
	return {"colori": colori, "spessori": Array(_spessori)}


## La stella com'era a schermo quando e morta (R-COS-2099), anche a meta di un passaggio: l'aspetto di un'altra stella
## solida, fermo. Con un numero di strati diverso non e la stessa stella, e resta quella di mostra().
func mostra_come_era(aspetto: Dictionary) -> void:
	var colori: Array = aspetto.get("colori", [])
	var spessori: Array = aspetto.get("spessori", [])
	if colori.size() != _colori.size() or spessori.size() != _quanti_strati:
		return
	_colori = PackedColorArray(colori.map(func(c: String) -> Color: return Color(c)))
	_colori_verso = _colori
	_spessori = PackedFloat32Array(spessori)
	_spessori_verso = _spessori
	_passato = SECONDI_DEL_PASSAGGIO
	_dipingi()
	_metti_i_raggi()


## Porta avanti il passaggio di "secondi"; con "ferma" (animazioni ridotte) e subito alla fine.
func _avanza_il_passaggio(secondi: float, ferma: bool) -> void:
	if _passato >= SECONDI_DEL_PASSAGGIO:
		return
	_passato = SECONDI_DEL_PASSAGGIO if ferma else minf(_passato + secondi, SECONDI_DEL_PASSAGGIO)
	var quota := _passato / SECONDI_DEL_PASSAGGIO
	for k in _colori.size():
		_colori[k] = _colori_da[k].lerp(_colori_verso[k], quota)
	for k in _spessori.size():
		_spessori[k] = lerpf(_spessori_da[k], _spessori_verso[k], quota)
	_dipingi()
	_metti_i_raggi()


## Da agli shader i colori di adesso: la superficie con il suo labbro e il gas.
func _dipingi() -> void:
	_scrivi(_pelle, "colore_pieno", in_vettore(_colori[0]))
	_scrivi(_pelle, "colore_del_labbro", in_vettore(_colori[1]))
	_scrivi(_gradini[0], "colore_del_lato", in_vettore(_colori[1].lerp(Color.WHITE, 0.12)))
	_disco.scrivi("colori", PackedVector3Array([in_vettore(_colori[2]), in_vettore(_colori[3]),
		in_vettore(_colori[4]), in_vettore(_colori[5])]))


static func in_vettore(colore: Color) -> Vector3:
	return Vector3(colore.r, colore.g, colore.b)


## Da a ogni gradino e a ogni strato i suoi raggi, per gli spessori e la camera di adesso, e posa il cuore.
func _metti_i_raggi() -> void:
	var raggi := CameraDellaStella.bordi(_camera_t, _quanti_strati, _spessori, crescita())
	for i in _gradini.size():
		_scrivi(_gradini[i], "raggio_fuori", raggi[i] * UNITA)
		_scrivi(_gradini[i], "raggio_dentro", raggi[i] * UNITA)
	for i in _strati.size():
		_scrivi(_strati[i], "raggio_fuori", raggi[i] * UNITA)
		_scrivi(_strati[i], "raggio_dentro", raggi[i + 1] * UNITA)
	_raggio_del_cuore = raggi[_quanti_strati]
	_posa_il_cuore()


## Gli spessori degli strati che si vedono adesso: li leggono i conti di scritte e tocchi.
func spessori() -> PackedFloat32Array:
	return _spessori


## Dove lo shader mette un vertice di uno strato o di un gradino: "parte" va dal cerchio di fuori (0) a quello di
## dentro (1). Lo stesso conto di vertex() in stella_solida.gdshader, per le schegge.
static func al_suo_raggio(vertice: Vector3, parte: float, fuori: float, dentro: float) -> Vector3:
	var in_piano := Vector2(vertice.x, vertice.y)
	in_piano *= lerpf(fuori, dentro, parte) / maxf(in_piano.length(), 0.0001)
	return Vector3(in_piano.x, in_piano.y, vertice.z)


# ---------- le forme ----------

func _costruisci(strati: int) -> void:
	for figlio in _corpo.get_children():
		_corpo.remove_child(figlio)
		figlio.queue_free()
	_strati.clear()
	_gradini.clear()
	var apertura := CameraDellaStella.APERTURA
	var alto := CameraDellaStella.altezza_dello_strato(strati)
	var passo := CameraDellaStella.PASSO

	# La superficie: dalla nuca al bordo dell'apertura, con i vertici tutti sulla sfera (R-GEN-452), e il labbro.
	var sfera := CameraDellaStella.SFERA * apertura
	var indietro := CameraDellaStella.CENTRO_DELLA_SFERA * apertura
	var bordo := asin(apertura * 1.02 / sfera)
	var pelle := SurfaceTool.new()
	pelle.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f in FASCE_DELLA_PELLE:
		var a0 := PI - (PI - bordo) * f / FASCE_DELLA_PELLE
		var a1 := PI - (PI - bordo) * (f + 1) / FASCE_DELLA_PELLE
		# Il colore della superficie lo da lo shader: nei vertici il bianco non conta.
		_giro(pelle, sfera * sin(a0) + 0.01, sfera * cos(a0) - indietro, sfera * sin(a1), sfera * cos(a1) - indietro,
			Color.WHITE, 70 + f * 9, LATI_FITTI, 0.1 if f > 0 else 0.0, 0.1 if f < FASCE_DELLA_PELLE - 1 else 0.0,
			false, 700 + f, 701 + f)
	_giro(pelle, sfera * sin(bordo), sfera * cos(bordo) - indietro, apertura, 0.0, Color.WHITE, 140, LATI_FITTI,
		0.0, 0.0, false, 0, 0, Vector2.ONE)
	_pelle = _materiale("res://vista/stella_solida_pelle.gdshader")
	_aggiungi("Superficie", pelle, _pelle)

	# I gradini (il labbro dell'apertura e le pareti tra uno strato e l'altro) e gli strati.
	for i in strati + 1:
		var z0 := -(i - 1) * passo if i > 0 else 26.0
		var raggio := apertura - i * alto
		var parete := SurfaceTool.new()
		parete.begin(Mesh.PRIMITIVE_TRIANGLES)
		_giro(parete, raggio, z0, raggio, -i * passo, BLU_NOTTE, 9, LATI, 0.0, 0.0, true)
		var m := _materiale("res://vista/stella_solida.gdshader")
		m.set_shader_parameter("tipo", 1)

		# Il lato del primo gradino e la parete del labbro: il colore gli arriva con la superficie.
		if i > 0:
			var lato := (COLORI_DEGLI_STRATI[mini(i, 6) - 1] as Color).lerp(BLU_NOTTE, 0.45)
			m.set_shader_parameter("colore_del_lato", in_vettore(lato))
		_gradini.append(m)
		# Lo shader sposta i vertici al raggio di adesso: il riquadro che Godot usa per scartare va allargato.
		_aggiungi("Gradino%d" % i, parete, m).extra_cull_margin = apertura * UNITA
		if i == strati:
			break
		var anello := SurfaceTool.new()
		anello.begin(Mesh.PRIMITIVE_TRIANGLES)
		var colore: Color = COLORI_DEGLI_STRATI[mini(i, 5)]
		var meta := raggio - alto / 2.0
		_giro(anello, raggio, -i * passo, meta, -i * passo, colore, 200 + i * 20, LATI, 0.0, 0.05, false, 0, 900 + i,
			Vector2(0.0, 0.5))
		_giro(anello, meta, -i * passo, raggio - alto, -i * passo, colore, 210 + i * 20, LATI, 0.05, 0.0, false, 900 + i,
			0, Vector2(0.5, 1.0))
		var ms := _materiale("res://vista/stella_solida.gdshader")
		ms.set_shader_parameter("tipo", 0)
		_strati.append(ms)
		_aggiungi("Strato%d" % (i + 1), anello, ms).extra_cull_margin = apertura * UNITA

	# Il cuore, una calotta di sfera che sporge dal fondo. Il suo bordo e un poco piu largo della parete attorno,
	# cosi tra i due poligoni, con un numero di lati diverso, non restano fessure.
	var cuore := CameraDellaStella.RAGGIO_DEL_CUORE
	var sporge := CameraDellaStella.SPORGENZA_DEL_CUORE
	var fondo := -strati * passo
	var curva := (cuore * cuore + sporge * sporge) / (2.0 * sporge)
	var apre := asin(minf(1.0, cuore / curva))
	var cupola := SurfaceTool.new()
	cupola.begin(Mesh.PRIMITIVE_TRIANGLES)
	var largo := 1.0 / cos(PI / LATI_FITTI)
	for f in FASCE_DELLA_CUPOLA:
		var b0 := apre * (1.0 - float(f) / FASCE_DELLA_CUPOLA)
		var b1 := apre * (1.0 - float(f + 1) / FASCE_DELLA_CUPOLA)
		_giro(cupola, curva * sin(b0) * (largo if f == 0 else 1.0), fondo + curva * cos(b0) - curva + sporge,
			maxf(0.01, curva * sin(b1)), fondo + curva * cos(b1) - curva + sporge, COLORE_DEL_CUORE, 400 + f * 13,
			LATI_FITTI, 0.1 if f > 0 else 0.0, 0.1 if f < FASCE_DELLA_CUPOLA - 1 else 0.0, false, 800 + f, 801 + f)
	_cuore = _materiale("res://vista/stella_solida.gdshader")
	_cuore.set_shader_parameter("tipo", 2)
	_cuore.set_shader_parameter("raggio_del_cuore", cuore * UNITA)
	var ferro := ColoriDegliOggetti.FERRO
	_cuore.set_shader_parameter("colore_del_ferro", in_vettore(ferro))
	_aggiungi("Cuore", cupola, _cuore)

	_disco.costruisci(sfera * UNITA)


## Un anello di facce tra il cerchio di raggio "ra" alla profondita "za" e quello "rb" a "zb", in "lati" spicchi.
## "scarto_a" e "scarto_b" spostano a caso gli spigoli lungo il cerchio; con "intero" ogni spicchio ha un tono solo.
## Lo spostamento dipende dal cerchio ("cerchio_a", "cerchio_b"), non dall'anello: i due anelli ai lati di un cerchio
## lo spostano allo stesso modo, altrimenti tra loro restano fessure. "parti" va in UV2.x, per il cerchio a e il b: a
## che parte dello strato sta il vertice, o se e del labbro.
static func _giro(st: SurfaceTool, ra: float, za: float, rb: float, zb: float, colore: Color, seme: int, lati: int,
		scarto_a := 0.0, scarto_b := 0.0, intero := false, cerchio_a := 0, cerchio_b := 0, parti := Vector2.ZERO) -> void:
	for i in lati:
		var punto := func(r: float, z: float, k: int, scarto: float, cerchio: int) -> Vector3:
			var a := float(k % lati) / lati * TAU - TAU / 4.0
			if scarto > 0.0:
				a += (PezziDelFondale.caso(cerchio * 97 + k % lati * 3) - 0.5) * scarto
			return Vector3(r * cos(a), -r * sin(a), z) * UNITA
		var p: Vector3 = punto.call(ra, za, i, scarto_a, cerchio_a)
		var q: Vector3 = punto.call(ra, za, i + 1, scarto_a, cerchio_a)
		var s: Vector3 = punto.call(rb, zb, i + 1, scarto_b, cerchio_b)
		var t: Vector3 = punto.call(rb, zb, i, scarto_b, cerchio_b)
		# I due triangoli dello spicchio, come indici di p, q, s, t: i primi due stanno sul cerchio a.
		var triangoli := [[0, 1, 2], [0, 2, 3]]
		if not intero and PezziDelFondale.caso(seme + i * 7) <= 0.5:
			triangoli = [[0, 1, 3], [1, 2, 3]]
		for j in triangoli.size():
			var tono := (PezziDelFondale.caso(seme + i * 5 + (0 if intero else j) * 11) - 0.5) * 0.3
			_triangolo(st, [p, q, s, t], triangoli[j], colore, tono, parti)


static func _triangolo(st: SurfaceTool, angoli: Array, tre: Array, colore: Color, tono: float,
		parti: Vector2) -> void:
	var normale: Vector3 = (angoli[tre[1]] - angoli[tre[0]]).cross(angoli[tre[2]] - angoli[tre[0]])
	# Un triangolo schiacciato in una linea (al polo della superficie) non ha direzione: non si disegna.
	if normale.length_squared() < 1e-10:
		return
	st.set_color(colore)
	st.set_normal(normale.normalized())
	st.set_uv(Vector2(tono, 0))
	for k: int in tre:
		st.set_uv2(Vector2(parti.x if k < 2 else parti.y, 0))
		st.add_vertex(angoli[k])


static func _materiale(percorso: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(percorso)
	return m


func _aggiungi(nome: String, st: SurfaceTool, materiale: ShaderMaterial) -> MeshInstance3D:
	var pezzo := MeshInstance3D.new()
	pezzo.name = nome
	pezzo.mesh = st.commit()
	pezzo.material_override = materiale
	_corpo.add_child(pezzo)
	return pezzo


## Il centro e il raggio della stella sullo schermo, con la camera di adesso: per il tocco, gli eventi e la
## Pulsazione.
func centro_e_raggio_a_schermo(dove: CameraDellaStella, misura: Vector2) -> Array:
	var su := misura.x / CameraDellaStella.LARGHEZZA
	var c := CameraDellaStella.centro_e_raggio(dove.posizione, _quanti_strati)
	return [c[0] * su, c[1] * su]


func quanti_strati() -> int:
	return _quanti_strati


## Di quanto e girata adesso, in radianti: la fine della run comincia da li.
func oscillazione_di_adesso() -> float:
	return float(_inquadratura.get("osc", 0.0))


## Quanto la stella e gonfia o stretta adesso, per il calore e il respiro: 1 da ferma.
func gonfia_di_adesso() -> float:
	return float(_inquadratura.get("tocco", 1.0))


## I pezzi del solido, ognuno con la sua mesh e il suo nome ("Superficie", "Gradino0", "Strato1", "Cuore", "Gas"): la
## fine della run li rompe nelle loro facce (schegge_della_stella.gd).
func pezzi() -> Array:
	return _corpo.get_children() + ([_disco] if _disco.mesh != null else [])


## I colori della stella di adesso, da fuori verso il cuore, e fin dove arriva ognuno, da 0 al centro a 1 in superficie:
## la superficie, gli strati e il cuore.
func colori_da_fuori() -> Array:
	var n := quanti_strati()
	var fila := [[_colori[0], 1.0]]
	for i in n:
		fila.append([COLORI_DEGLI_STRATI[mini(i, 5)], 0.86 - 0.62 * i / n])
	return fila


## Dove sta nel mondo 3D, adesso, un punto del solido dato in punti del disegno.
func punto_nel_mondo(punto: Vector3) -> Vector3:
	return _corpo.transform * (punto * UNITA)
