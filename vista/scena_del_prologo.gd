class_name ScenaDelPrologo
extends Control
## La scena di un passo del prologo (R-GEN-425), disegnata in 2D con _draw. I solidi hanno le facce e la luce da un lato
## come la stella (R-GEN-334); il gas e la luce sono morbidi (VeliDiGas, LuciECorpi).
##
## La scena va avanti con la barra del passo: "avanzamento" va da 0 a 1 e lo sceglie prologo_a_schermo.gd; "tempo" muove
## le cose che girano e rimbalzano anche a barra ferma. Le misure sono quelle dei disegni di riferimento, larghi 360: "_u"
## le porta sullo schermo.
## Nel passo 5 la nube vera e quella 3D della stella (stella.gd), che principale.gd mette sotto questa scena:
## qui c'e solo il gas che le va incontro.

## Il passo di cui si disegna la scena, da 0 a 5.
var passo := 0:
	set(nuovo):
		passo = nuovo
		queue_redraw()
## Quanto e andata avanti la scena del passo, da 0 a 1.
var avanzamento := 0.0:
	set(nuovo):
		if not is_equal_approx(nuovo, avanzamento):
			avanzamento = nuovo
			queue_redraw()
## I secondi della scena: muovono le cose che girano e rimbalzano.
var tempo := 0.0:
	set(nuovo):
		tempo = nuovo
		queue_redraw()

const COLORE_DEL_PROTONE := ColoriDegliOggetti.PROTONE
const COLORE_DEL_NEUTRONE := ColoriDegliOggetti.NEUTRONE
const COLORE_DELLA_LUCE := ColoriDegliOggetti.LUCE_DEL_GAS_CALDO
const COLORE_DEL_TRATTEGGIO := Color("#6a78b4")
const COLORE_DELLE_STELLE := ColoriDegliOggetti.PRIME_LUCI
## Meta della larghezza dei disegni di riferimento, per il raggio della scena (Stile.RAGGIO_DELLA_SCENA_DEL_PROLOGO).
const RAGGIO_NEI_DISEGNI := 151.0
## Il piano dell'inflazione: quanti punti per lato, quanto sono lontani, e i suoi colori, dal caldo dell'inizio al piano
## disteso (scuri nelle valli, chiari sulle cime).
const PUNTI_DEL_PIANO := 18
const PASSO_DEL_PIANO := Vector2(20.0, 18.5)
const PIANO_CALDO := ColoriDegliOggetti.SPAZIO_CALDO
const PIANO_DISTESO := ColoriDegliOggetti.SPAZIO_DISTESO
## I nuclei del passo 3, [dove, protoni, neutroni], e i protoni rimasti soli. Licenza di R-GEN-425: il deuterio e il litio
## sono molti piu di quelli veri, e i protoni soli meno.
const NUCLEI := [[Vector2(-85, -100), 2, 2], [Vector2(85, -55), 2, 2], [Vector2(-60, 110), 2, 2], [Vector2(75, 135), 2, 2],
	[Vector2(-125, 20), 1, 1], [Vector2(5, 45), 3, 4]]
const PROTONI_SOLI := [Vector2(0, -170), Vector2(140, -160), Vector2(-150, -15), Vector2(-20, 190), Vector2(150, 50),
	Vector2(-140, 190), Vector2(10, -85), Vector2(140, 210), Vector2(-160, -170), Vector2(35, -20), Vector2(-75, 25)]
const RAGGIO_DI_UN_NUCLEONE := 13.0
## La luce del passo 4: quanti lampi, quanti rimbalzi ha la strada di ognuno, e quanti grani la sua scia.
const LAMPI := 26
const RIMBALZI := 14
const GRANI_DELLA_SCIA := 11
## Le nuvole che si raccolgono nel passo 5.
const NUVOLE_CHE_CADONO := 130

## Le forme che non cambiano si fanno una volta sola.
static var _tratti := PackedVector3Array()
static var _palla: ArrayMesh
static var _nebbia: ArrayMesh
static var _strade: Array[PackedVector2Array] = []
static var _alture: Array[PackedFloat32Array] = []

## Da un punto dei disegni a uno dello schermo, e il centro della scena.
var _u := 1.0
var _centro := Vector2.ZERO
## Il "tempo" di quando la luce si e liberata: da li ogni lampo va dritto. Infinito finche rimbalza.
var _libera_da := INF


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _tratti.is_empty():
		_prepara()


static func _prepara() -> void:
	var caso := RandomNumberGenerator.new()
	caso.seed = 40
	# Un tratto su due dei lati delle facce davanti di una sfera, e solo per un pezzo: il contorno che non si chiude.
	var zolle := Scultura.zolle(3)
	for i in range(0, zolle.size(), 3):
		if (zolle[i] + zolle[i + 1] + zolle[i + 2]).z < 0.3:
			continue
		for k in 3:
			if caso.randf() < 0.5:
				_tratti.append(zolle[i + k])
				_tratti.append(zolle[i + k].lerp(zolle[i + (k + 1) % 3], 0.6))
	# La palla del Big Bang e la nebbia: bianche, il colore lo da chi le disegna.
	var palla := PezziDelFondale.Tavolozza.new()
	palla.scala = 1.0
	for i in 260:
		var verso := i * PezziDelFondale.ANGOLO_D_ORO
		var q := sqrt((i + 0.5) / 260.0) * (0.92 + 0.16 * Scultura.macchie(Vector3(cos(verso), sin(verso), 0.0), 1.6, 6.0))
		var chiaro := 0.62 + 0.6 * Scultura.macchie(Vector3(cos(verso) * q, sin(verso) * q, 0.0), 2.4, 3.0)
		palla.nuvola(Vector2.from_angle(verso) * q * 100.0, Vector2.ONE * caso.randf_range(15.0, 25.0), caso.randf() * TAU,
			Color(minf(chiaro, 1.0), minf(chiaro, 1.0), minf(chiaro, 1.0), 0.62), caso.randi())
	_palla = palla.forma()
	var nebbia := PezziDelFondale.Tavolozza.new()
	nebbia.scala = 1.0
	for i in 120:
		var grande := caso.randf_range(14.0, 34.0)
		nebbia.nuvola(Vector2(caso.randf_range(-190.0, 190.0), caso.randf_range(-250.0, 250.0)), Vector2.ONE * grande,
			caso.randf() * TAU, Color(1.0, 1.0, 1.0, caso.randf_range(0.25, 0.6)), caso.randi())
	_nebbia = nebbia.forma()
	for i in LAMPI:
		var strada := PackedVector2Array([Vector2(caso.randf_range(-100.0, 100.0), caso.randf_range(-125.0, 125.0))])
		var a := caso.randf() * TAU
		for k in RIMBALZI:
			a += 1.2 + 2.4 * caso.randf()
			strada.append(strada[-1] + Vector2.from_angle(a) * 34.0)
		_strade.append(strada)
	# Le alture del piano dell'inflazione appena nato, fitte, e disteso, larghe.
	for fitto in [1.55, 0.9]:
		var alture := PackedFloat32Array()
		for i in PUNTI_DEL_PIANO * PUNTI_DEL_PIANO:
			var p := _nel_piano(i) / 42.0 * float(fitto)
			alture.append(Scultura.macchie(Vector3(p.x, p.y, fitto), 1.0, 3.0) - 0.5)
		_alture.append(alture)


## Il punto numero "i" del piano dell'inflazione, visto dall'alto.
static func _nel_piano(i: int) -> Vector2:
	var riga := i / PUNTI_DEL_PIANO
	var mezzo := (PUNTI_DEL_PIANO - 1) / 2.0
	return Vector2(i % PUNTI_DEL_PIANO - mezzo + (riga % 2) * 0.5, riga - mezzo) * PASSO_DEL_PIANO


func _draw() -> void:
	_centro = Vector2(size.x / 2.0, size.y * Stile.CENTRO_DELLA_SCENA_DEL_PROLOGO)
	# Sul telefono, in verticale, conta la larghezza; in una finestra larga, come il browser del PC, l'altezza: la
	# scena resta nella meta alta, sopra il testo.
	_u = minf(size.x, size.y * 0.5) * Stile.RAGGIO_DELLA_SCENA_DEL_PROLOGO / RAGGIO_NEI_DISEGNI
	for i in 46:
		draw_circle(Vector2(PezziDelFondale.caso(i) * size.x, PezziDelFondale.caso(i + 60) * size.y),
			1.0 + 1.2 * PezziDelFondale.caso(i + 9), COLORE_DELLE_STELLE)
	match passo:
		0: _il_prima()
		1: _inflazione()
		2: _big_bang_caldo()
		3: _primi_tre_minuti()
		4: _trecentottantamila_anni()
		_: _la_nube()


func _dove(p: Vector2) -> Vector2:
	return _centro + p * _u


## Passo 0: il contorno a tratti di una sfera che non si riempie, come uno strato chiuso dell'album: la domanda aperta, non
## il niente (R-GEN-033).
func _il_prima() -> void:
	var angolo := sin(tempo * 1.4) * 0.05
	var r := 110.0 * (1.0 + 0.03 * sin(tempo * 1.4))
	var punti := PackedVector2Array()
	for v in _tratti:
		punti.append(_dove(Vector2(v.x * cos(angolo) + v.z * sin(angolo), -v.y) * r))
	draw_multiline(punti, COLORE_DEL_TRATTEGGIO, 2.0)


## Passo 1: un piano a facce, piccolissimo e increspato, che si gonfia in un attimo e si distende.
func _inflazione() -> void:
	var grande := 0.03 if avanzamento < 0.02 else pow(30.0, minf(1.0, avanzamento * 1.05) - 1.0)
	var alto := lerpf(170.0, 95.0, grande)
	var n := PUNTI_DEL_PIANO
	var spazio := PackedVector3Array()
	for i in n * n:
		var p := _nel_piano(i)
		var onda := 0.05 * sin(tempo * 1.1 + i * 0.7) * grande
		spazio.append(Vector3(p.x, p.y, (lerpf(_alture[0][i], _alture[1][i], grande) + onda) * alto))
	var tinta_bassa := Scultura.tra(Scultura.tra(PIANO_CALDO[0], PIANO_CALDO[1], LuciECorpi.tra(avanzamento, 0.1, 0.6)),
		PIANO_DISTESO[0], LuciECorpi.tra(avanzamento, 0.3, 0.9))
	var tinta_alta := Scultura.tra(PIANO_CALDO[0], PIANO_DISTESO[1], LuciECorpi.tra(avanzamento, 0.3, 0.9))
	var punti := PackedVector2Array()
	var colori := PackedColorArray()
	# Le facce si mandano dalla riga piu lontana a quella piu vicina, cosi quelle davanti coprono quelle dietro.
	for riga in n - 1:
		for j in n - 1:
			var i := riga * n + j
			var quattro := [i, i + 1, i + n, i + n + 1]
			var facce := [[0, 1, 2], [1, 3, 2]] if riga % 2 == 0 else [[0, 1, 3], [0, 3, 2]]
			# Il bordo del piano e frastagliato.
			if _nel_piano(i).length() > 158.0 + 26.0 * (PezziDelFondale.caso(i) - 0.5):
				continue
			for f in facce:
				var a := spazio[quattro[f[0]]]
				var b := spazio[quattro[f[1]]]
				var c := spazio[quattro[f[2]]]
				var normale := (b - a).cross(c - a).normalized()
				var luce := 0.72 + 0.5 * absf(normale.z) * clampf(0.55 - normale.x * 0.5 - normale.y * 0.3, 0.0, 1.0)
				var tinta := tinta_bassa.lerp(tinta_alta, clampf(0.5 + (a.z + b.z + c.z) / 3.0 / 42.0, 0.0, 1.0)) * luce
				tinta.a = 1.0
				for q: Vector3 in [a, b, c]:
					# Visto a 3/4: la profondita si accorcia, l'altezza sale.
					punti.append(_dove(Vector2(q.x, q.y * 0.54 - q.z * 0.84) * grande * 1.15))
					colori.append(tinta)
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), PackedInt32Array(range(punti.size())), punti, colori)


## Passo 2: una palla caldissima che esce da un lampo, si allarga e, raffreddandosi, passa dall'azzurro al bianco e
## all'arancio (R-GEN-536).
func _big_bang_caldo() -> void:
	var quanto := LuciECorpi.rallenta(avanzamento)
	var r := lerpf(30.0, 150.0, quanto) * _u
	var tinta := ColoriDegliOggetti.colore_del_big_bang(avanzamento)
	LuciECorpi.alone(self, _centro, r * 1.7, Color(tinta, 0.35))
	for verso in [1.0, -1.0]:
		draw_mesh(_palla, VeliDiGas.TRAMA, Transform2D(tempo * 0.09 * verso, Vector2.ONE * r / 100.0, 0.0, _centro),
			Color(tinta, 0.75))
	LuciECorpi.alone(self, _centro, r * lerpf(1.1, 0.6, quanto), Color(Color.WHITE, 0.85 * (1.0 - quanto)))
	LuciECorpi.raggi(self, _centro, 210.0 * _u, LuciECorpi.tra(avanzamento, -0.12, 0.3), Color.WHITE,
		ColoriDegliOggetti.colore_del_big_bang(0.0))


## Passo 3: protoni e neutroni che si legano in nuclei, ognuno a suo tempo e con un piccolo lampo, accanto a protoni rimasti
## soli (R-GEN-425).
func _primi_tre_minuti() -> void:
	for i in PROTONI_SOLI.size():
		_nucleone(PROTONI_SOLI[i] + Vector2(sin(tempo * 1.4 + i), cos(tempo * (1.4 if i % 2 else -1.4) + i)) * 14.0, true)
	for j in NUCLEI.size():
		var nucleo: Array = NUCLEI[j]
		var quanti: int = nucleo[1] + nucleo[2]
		var inizio := 0.06 + j * 0.09
		var k := smoothstep(inizio, inizio + 0.32, avanzamento)
		var legato := LuciECorpi.tra(avanzamento, inizio + 0.28, inizio + 0.46)
		for i in quanti:
			var via := PezziDelFondale.caso(i + j * 9) * TAU + tempo * 0.45
			var sparso := Vector2.from_angle(via) * (80.0 + 50.0 * PezziDelFondale.caso(i + j * 9 + 50))
			var a := float(i) / quanti * TAU - PI / 2.0
			var insieme := Vector2(cos(a), sin(a)) * (RAGGIO_DI_UN_NUCLEONE * (0.5 if quanti == 2 else 0.88 + 0.06 * quanti))
			# Protoni e neutroni si alternano finche ce ne sono.
			var protone := i % 2 == 1 and i / 2 < int(nucleo[1])
			_nucleone(nucleo[0] + sparso.lerp(insieme, k), protone, 1.0 + 0.25 * sin(PI * legato))
		LuciECorpi.raggi(self, _dove(nucleo[0]), 46.0 * _u, legato, LuciECorpi.LUCE_CALDA, LuciECorpi.ORO_DEI_RAGGI, 24)


func _nucleone(dove: Vector2, protone: bool, scala := 1.0) -> void:
	LuciECorpi.sfera(self, _dove(dove), RAGGIO_DI_UN_NUCLEONE * _u * scala,
		COLORE_DEL_PROTONE if protone else COLORE_DEL_NEUTRONE)


## Passo 4: la luce rimbalza nella nebbia di elettroni liberi; poi gli atomi si formano, la nebbia si fa buia e la luce parte
## dritta.
func _trecentottantamila_anni() -> void:
	var freddo := smoothstep(0.42, 0.65, avanzamento)
	draw_mesh(_nebbia, VeliDiGas.TRAMA, Transform2D(0.0, Vector2.ONE * _u, 0.0, _centro),
		Scultura.tra(ColoriDegliOggetti.STRATO_DI_CARBONIO, ColoriDegliOggetti.NUBE[1], freddo))
	if avanzamento < 0.5:
		_libera_da = INF
	elif _libera_da == INF:
		_libera_da = tempo
	var punti := PackedVector2Array()
	var colori := PackedColorArray()
	var trama := PackedVector2Array()
	for j in LAMPI:
		var via := Vector2.from_angle(j * TAU / LAMPI)
		for i in GRANI_DELLA_SCIA:
			var quando := minf(tempo, _libera_da) if i == 0 else minf(tempo - i * 0.026, _libera_da)
			var dove := _lungo_la_strada(_strade[j], pingpong(quando * 0.34 + PezziDelFondale.caso(j), 1.0))
			dove += via * 560.0 * maxf(0.0, LuciECorpi.tra(avanzamento, 0.5, 0.97) - i * 0.011)
			VeliDiGas.aggiungi_un_grano(_dove(dove), 4.0 * _u * (1.0 - i / 15.0), Color(COLORE_DELLA_LUCE, 1.0 - i / 13.0), punti,
				colori, trama)
	VeliDiGas.manda(self, punti, colori, trama)


static func _lungo_la_strada(strada: PackedVector2Array, parte: float) -> Vector2:
	var t := clampf(parte, 0.0, 0.9999) * (strada.size() - 1)
	return strada[int(t)].lerp(strada[int(t) + 1], t - int(t))


## Passo 5: il gas sparso ovunque che si raccoglie, dove era piu denso, nella nube dell'innesco. La nube e quella 3D della
## stella, sotto: qui il gas le va incontro e svanisce arrivando.
func _la_nube() -> void:
	var punti := PackedVector2Array()
	var colori := PackedColorArray()
	var trama := PackedVector2Array()
	var resta := 1.0 - quanto_si_vede_la_nube()
	for i in NUVOLE_CHE_CADONO:
		var attesa := PezziDelFondale.caso(i + 7) * 0.25
		var k := smoothstep(attesa, attesa + 0.62, avanzamento)
		var da := Vector2(PezziDelFondale.caso(i) - 0.5, PezziDelFondale.caso(i + 200) - 0.5) * Vector2(440.0, 620.0)
		var a := i * PezziDelFondale.ANGOLO_D_ORO + tempo * 0.12
		var verso := Vector2.from_angle(a) * 112.0 * sqrt((i + 0.5) / NUVOLE_CHE_CADONO)
		var grande := lerpf(30.0, 40.0, k) * (0.7 + 0.6 * PezziDelFondale.caso(i + 90)) * _u
		var tinta: Color = ColoriDegliOggetti.GAS_DELLA_NUBE[i % ColoriDegliOggetti.GAS_DELLA_NUBE.size()]
		tinta.a = lerpf(0.3, 0.75, k) * resta
		VeliDiGas.aggiungi(_dove(da.lerp(verso, k)), Transform2D(a * 3.0, Vector2.ONE * grande, 0.0, Vector2.ZERO), tinta, i, punti,
			colori, trama)
	VeliDiGas.manda(self, punti, colori, trama)


## Quanto si vede, nel passo 5, la nube 3D che prende il posto del gas raccolto: da 0 a 1.
func quanto_si_vede_la_nube() -> float:
	return smoothstep(0.72, 0.98, avanzamento) if passo == 5 else 0.0
