class_name StellaSolida
extends Node3D
## La stella della Run in 3D (R-COS-1991): una sfera aperta davanti, dentro gli strati a gradini, in fondo il cuore
## che sporge come una cupola, e attorno il disco del gas. Facce piatte con il colore nei vertici, o dato dallo shader
## per cio che cambia vivendo (la superficie e il gas), un caso fisso e niente luci di Godot: il tono di ogni faccia lo calcola lo shader dalla sua direzione, perche la stella gira e la
## luce no.
##
## Una mesh per pezzo (la superficie, ogni strato, ogni gradino, la cupola, il gas), costruite una volta e rifatte solo
## quando cambia il numero degli strati. Ciò che cambia spesso, anche il colore che invecchia e gli spessori, e un
## parametro dello shader: ridisegnare la forma non serve. Chi sta davanti e chi dietro lo decide la profondita della
## scheda grafica.
##
## La camera e sua (una Camera3D dritta, che non si muove): per le due viste e il mezzo si sposta e si gira la stella,
## con i conti di CameraDellaStella (R-COS-1992). Le misure qui sono in punti del disegno divisi per 100.

const UNITA := 0.01
## I colori degli strati, dal fuori verso il cuore, e il cuore (R-COS-2090).
const COLORI_DEGLI_STRATI := ColoriDegliOggetti.STRATI_DELLA_RUN
const COLORE_DEL_CUORE := ColoriDegliOggetti.CUORE_VUOTO
const BLU_NOTTE := Color("#0b1120")
const LATI := 44          # gli spicchi degli strati e dei gradini, attorno all'asse dell'apertura
const LATI_FITTI := 22    # quelli della superficie e della cupola
const FASCE_DELLA_PELLE := 6
const FASCE_DELLA_CUPOLA := 4
const SCAGLIE := 230
## Meta della larghezza che si vede nella vista strati, per l'angolo del gradino.
const MEZZO_SCHERMO := 360.0
## Quante volte al secondo avanzano l'oscillazione e la pulsazione della stella ferma: come la stella di prima, per
## non ridisegnare di piu (R-GEN-320). Con la camera in movimento si ridisegna a ogni fotogramma.
const PASSI_AL_SECONDO := 15.0
## Il battito del cuore (R-COS-2091): quanto si gonfia la cupola, quante volte al secondo, e quante da pieno; e il
## tremore della stella con il cuore pieno, in gradi. Numeri scelti a occhio, da confermare.
const BATTITO := 0.02
const BATTITI := 0.6
const BATTITI_DA_PIENO := 1.6
const TREMORE := 0.5
## Quanti secondi dura il passaggio dal colore e dagli spessori di prima a quelli nuovi (R-COS-2107).
const SECONDI_DEL_PASSAGGIO := 3.0
## Gli spessori si guardano a passi di un cinquecentesimo del raggio dell'apertura, circa un pixel: sotto, il disegno
## non cambia a vista (R-GEN-320). I colori a passi di un livello su 255.
const PASSO_DEGLI_SPESSORI := 0.002
const PASSO_DEI_COLORI := 1.0 / 255.0
## Un bersaglio che si sposta piu di cosi, in un canale di colore o nello spessore di uno strato, e un salto (una fase
## nuova, l'avviso): il passaggio riparte. Sotto, e la stella che cresce: il bersaglio si sposta e il passaggio continua.
const SALTO_DEL_COLORE := 0.05
const SALTO_DELLO_SPESSORE := 0.02

## Per guardare i fotogrammi (--oscillazione): la stella ferma a un punto dell'oscillazione, da -1 a 1; NAN se no.
static var oscillazione_fissa := NAN

var camera := Camera3D.new()
var _corpo := Node3D.new()
var _pelle: ShaderMaterial
var _gas: ShaderMaterial
var _strati: Array[ShaderMaterial] = []
var _gradini: Array[ShaderMaterial] = []
var _cuore: ShaderMaterial
var _quanti_strati := 1
var _stato: Dictionary = {}
## La superficie e cio che la accompagna (superficie, labbro, parete, quattro tinte del gas) e gli spessori degli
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
## La camera dell'ultima inquadratura, per i raggi degli strati, e quanto il cuore e gonfio per il battito.
var _camera_t := 0.0
var _battito := 1.0
var _secondi := 0.0
var _dall_ultimo_passo := 0.0
var _inquadratura := {}
## Quanto la stella e stretta dalla Pulsazione o gonfia per il calore: 1 da ferma.
var _scala_del_tocco := 1.0


func _ready() -> void:
	camera.position = Vector3(0, 0, CameraDellaStella.DISTANZA * UNITA)
	add_child(camera)
	add_child(_corpo)


## Riceve lo stato dalla logica (StratiDellaRun.stato_del_disegno): rifa le forme solo se servono, poi passa i numeri agli shader.
## Un colore o uno spessore nuovo di una stella che si vede gia arriva un poco alla volta, in inquadra.
func mostra(stato: Dictionary) -> void:
	_stato = stato
	var strati: int = stato["strati"].size()
	var da_ridare := strati != _quanti_strati or _corpo.get_child_count() == 0
	if da_ridare:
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
	var righe: Array = [stato["accrescimento"]] + stato["strati"]
	for i in _gradini.size():
		_scrivi(_gradini[i], "fronte", righe[i]["fronte"])
	for i in _strati.size():
		var riga: Dictionary = stato["strati"][i]
		_scrivi(_strati[i], "spento", 0.0 if riga["acceso"] else 1.0)
	_scrivi(_cuore, "pieno_di_ferro", quanto_di_ferro(stato))


## La Pulsazione e il troppo calore, come sulla stella di prima (Stella.mostra_tocco): la stella si stringe a meta di
## ogni pulsazione e si gonfia di un decimo col troppo calore. Si vede nella vista stella: avvicinandosi svanisce,
## perche le righe degli strati stiano ferme.
func mostra_tocco(compressione: float, gonfiore: float) -> void:
	var scala := ((1.0 - Stella.STRETTA_DELLA_PULSAZIONE * compressione)
		* (1.0 + 0.1 * clampf(gonfiore, 0.0, 1.0)))
	# Solo quando si sposta di circa un pixel, per non ridisegnare per niente (R-GEN-320).
	if absf(_scala_del_tocco - scala) > 0.002 or (scala == 1.0 and _scala_del_tocco != 1.0):
		_scala_del_tocco = scala


## Mette la stella dove la vuole la camera, per uno schermo largo e alto "misura". Con "fotogramma" i secondi passati,
## fa avanzare l'oscillazione e la pulsazione; con "ferma" (animazioni ridotte, R-GEN-458) la stella non oscilla.
## Non tocca niente se non cambia niente, cosi la scena non si ridisegna per niente.
func inquadra(dove: CameraDellaStella, misura: Vector2, fotogramma: float, ferma: bool, girata := NAN) -> void:
	_dall_ultimo_passo += fotogramma
	var tocco := lerpf(_scala_del_tocco, 1.0, dove.posizione)
	var passo := _dall_ultimo_passo >= 1.0 / PASSI_AL_SECONDO
	if passo:
		_secondi += _dall_ultimo_passo
		_avanza_il_passaggio(_dall_ultimo_passo, ferma)
		_dall_ultimo_passo = 0.0
	elif not _inquadratura.is_empty() and _inquadratura["misura"] == misura and _inquadratura["t"] == dove.posizione \
			and _inquadratura["tocco"] == tocco and _inquadratura["lontana"] == Vector2(CameraDellaStella.x_nella_vista_stella,
			CameraDellaStella.raggio_nella_vista_stella):
		return
	var oscillazione := 0.0 if ferma else CameraDellaStella.oscillazione(_secondi)
	if not is_nan(oscillazione_fissa):
		oscillazione = oscillazione_fissa * deg_to_rad(CameraDellaStella.OSCILLAZIONE)
	# La fine della run tiene la stella girata com'era quando e morta.
	if not is_nan(girata):
		oscillazione = girata
	# Con il cuore pieno la stella trema appena (R-COS-2091). Le scritte no: non stanno nel solido.
	var pieno: bool = _stato.get("pieno", false)
	if pieno and not ferma:
		oscillazione += deg_to_rad(TREMORE) * sin(_secondi * 41.0)
	var nuova := {"t": dove.posizione, "osc": oscillazione, "misura": misura, "strati": _quanti_strati, "tocco": tocco,
		"lontana": Vector2(CameraDellaStella.x_nella_vista_stella, CameraDellaStella.raggio_nella_vista_stella)}
	if passo:
		_anima_la_pulsazione(ferma)
		_batti_il_cuore(pieno, ferma)
	if nuova == _inquadratura or misura.x <= 0.0 or misura.y <= 0.0:
		return
	_inquadratura = nuova
	_camera_t = dove.posizione
	_metti_i_raggi()
	var p := CameraDellaStella.parametri(dove.posizione, _quanti_strati, oscillazione)
	var su := misura.x / CameraDellaStella.LARGHEZZA
	var base := CameraDellaStella.base(p)
	# La stretta e il gonfiore sono attorno al centro della sfera.
	var centro_della_sfera := Vector3(0, 0, -CameraDellaStella.CENTRO_DELLA_SFERA
		* CameraDellaStella.raggio_dell_apertura(_quanti_strati))
	_corpo.transform = Transform3D(base.scaled(Vector3.ONE * tocco),
		base * ((centro_della_sfera * (1.0 - tocco) + Vector3(0, 0, p["spinta"])) * UNITA))
	# Una camera con il punto di fuga fuori dal centro dello schermo (un "frustum" spostato): l'asse della stella
	# cade dove dice il disegno, con la stessa prospettiva in tutte le posizioni.
	var vicino := 1.0
	var fuoco: float = CameraDellaStella.DISTANZA * p["scala"] * su
	var centro: Vector2 = p["centro"] * su
	camera.set_frustum(misura.y * vicino / fuoco, Vector2(-(centro.x - misura.x / 2.0), centro.y - misura.y / 2.0)
		* (vicino / fuoco), vicino, 300.0)
	var dentro := smoothstep(0.55, 0.65, dove.posizione)
	for m in _gradini:
		_scrivi(m, "dentro", dentro)
	for m in _strati:
		_scrivi(m, "dentro", minf(dove.posizione, 1.0))
	_scrivi(_pelle, "quanto_si_vede", clampf((0.8 - dove.posizione) / 0.3, 0.0, 1.0))
	_scrivi(_gas, "quanto_si_vede", maxf(0.0, 1.0 - dove.posizione * 2.2) if _stato.get("gas", false) else 0.0)
	_corpo.get_node("Superficie").visible = dove.posizione < 0.8
	_corpo.get_node("Gas").visible = dove.posizione < 0.45 and _stato.get("gas", false)


## Il cuore batte: la cupola si gonfia appena, e piu in fretta quando e pieno (R-COS-2091). Ferma con le animazioni
## ridotte.
func _batti_il_cuore(pieno: bool, ferma: bool) -> void:
	var cupola := _corpo.get_node_or_null("Cuore") as MeshInstance3D
	if cupola == null:
		return
	var battito := 0.0 if ferma else maxf(0.0, sin(_secondi * TAU * (BATTITI_DA_PIENO if pieno else BATTITI)))
	_battito = 1.0 + BATTITO * battito * battito
	_posa_il_cuore()


## La cupola e grande quanto il cuore di adesso, per il battito: cresce attorno al centro della sua base.
func _posa_il_cuore() -> void:
	var cupola := _corpo.get_node_or_null("Cuore") as MeshInstance3D
	var grande := (_battito * CameraDellaStella.bordi(_camera_t, _quanti_strati, _spessori)[_quanti_strati]
		/ CameraDellaStella.RAGGIO_DEL_CUORE)
	var centro := Vector3(0, 0, -_quanti_strati * CameraDellaStella.PASSO * UNITA)
	var nuova := Transform3D(Basis.from_scale(Vector3.ONE * grande), centro * (1.0 - grande))
	if cupola != null and not cupola.transform.is_equal_approx(nuova):
		cupola.transform = nuova


func _anima_la_pulsazione(ferma: bool) -> void:
	var quanto := 1.0 if ferma else 0.5 + 0.5 * sin(_secondi / 0.29)
	for i in _strati.size():
		var comprabile: bool = _stato["strati"][i]["comprabile"]
		_scrivi(_strati[i], "pulsa", quanto if comprabile else 0.0)


## Quanto il cuore ha gia preso il colore del ferro (R-COS-2090): cresce mentre si riempie, ed e quasi tutto quando e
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
	var colori := PackedColorArray([c["superficie"], c["labbro"], c["parete"]] + c["gas"])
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


## Da agli shader i colori di adesso: la superficie con il suo labbro, la parete del labbro e il gas.
func _dipingi() -> void:
	_scrivi(_pelle, "colore_pieno", in_vettore(_colori[0]))
	_scrivi(_pelle, "colore_del_labbro", in_vettore(_colori[1]))
	_scrivi(_gradini[0], "colore_del_lato", in_vettore(_colori[2]))
	_scrivi(_gas, "colori", PackedVector3Array([in_vettore(_colori[3]), in_vettore(_colori[4]),
		in_vettore(_colori[5]), in_vettore(_colori[6])]))


static func in_vettore(colore: Color) -> Vector3:
	return Vector3(colore.r, colore.g, colore.b)


## Da a ogni gradino e a ogni strato i suoi raggi, per gli spessori e la camera di adesso, e posa il cuore.
func _metti_i_raggi() -> void:
	var raggi := CameraDellaStella.bordi(_camera_t, _quanti_strati, _spessori)
	for i in _gradini.size():
		_scrivi(_gradini[i], "raggio_fuori", raggi[i] * UNITA)
		_scrivi(_gradini[i], "raggio_dentro", raggi[i] * UNITA)
	for i in _strati.size():
		_scrivi(_strati[i], "raggio_fuori", raggi[i] * UNITA)
		_scrivi(_strati[i], "raggio_dentro", raggi[i + 1] * UNITA)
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
	var apertura := CameraDellaStella.raggio_dell_apertura(strati)
	var alto := CameraDellaStella.altezza_dello_strato(strati)
	var passo := CameraDellaStella.PASSO
	var angolo := asin(minf(1.0, MEZZO_SCHERMO / apertura))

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
		m.set_shader_parameter("apertura_angolare", angolo)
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
	var ferro := ColoriDegliOggetti.FERRO
	_cuore.set_shader_parameter("colore_del_ferro", in_vettore(ferro))
	_aggiungi("Cuore", cupola, _cuore)

	_costruisci_il_gas(apertura, sfera, indietro)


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


## Il disco del gas: scaglie in un anello inclinato attorno al centro della sfera, meta dietro e meta davanti.
func _costruisci_il_gas(apertura: float, sfera: float, indietro: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in SCAGLIE:
		var a := PezziDelFondale.caso(i + 400) * TAU
		var d := sfera * (1.1 + PezziDelFondale.caso(i + 430) * 0.4)
		var giu := sin(a) * d * 0.66 + cos(a) * d * 0.1 + (PezziDelFondale.caso(i + 445) - 0.5) * apertura * 0.05
		var centro := Vector3(cos(a) * d, -giu, sin(a) * d - indietro) * UNITA
		var grande := apertura * (0.03 + PezziDelFondale.caso(i + 460) * 0.055) * UNITA
		var angoli := [Vector2(-1, 0), Vector2(0, -1), Vector2(1, 0), Vector2(0, 1)]
		for k in [0, 1, 2, 0, 2, 3]:
			st.set_uv(angoli[k])
			# Quanto e grande la scaglia, e quale delle quattro tinte del gas ha.
			st.set_uv2(Vector2(grande, i % 4))
			st.add_vertex(centro)
	_gas = _materiale("res://vista/gas_della_stella.gdshader")
	_gas.render_priority = 1
	var scaglie := _aggiungi("Gas", st, _gas)
	# I vertici stanno nei centri, e la scheda grafica li allarga dopo: il riquadro che Godot usa per decidere se il
	# pezzo e in vista va allargato a mano.
	scaglie.extra_cull_margin = apertura * 0.2 * UNITA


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


## I pezzi del solido, ognuno con la sua mesh e il suo nome ("Superficie", "Gradino0", "Strato1", "Cuore", "Gas"): la
## fine della run li rompe nelle loro facce (schegge_della_stella.gd).
func pezzi() -> Array:
	return _corpo.get_children()


## Dove sta nel mondo 3D, adesso, un punto del solido dato in punti del disegno.
func punto_nel_mondo(punto: Vector3) -> Vector3:
	return _corpo.transform * (punto * UNITA)
