extends SceneTree
## Fa i due file della roccia della discesa dell'albero (RocciaScavata): la stella grande e la stella gialla. Si lancia
## quando cambia il posto di un nodo, la strada di una galleria o di un filone, uno strato o un suo colore
## (prova_della_roccia_scavata lo dice):
##   godot --headless --path gioco -s res://prova_a_mano/scava_la_roccia.gd
## Le facce sono triangoli irregolari, piu fitti lungo i bordi degli strati, attorno ai nodi e lungo le gallerie, cosi uno
## scavo ha l'orlo spezzato. Ogni faccia ha tre colori gia in luce: la luce si calcola qui una volta, e non sul telefono.
## Le misure sono in unita del disegno (FormaDellAlbero.SCALA); il caso e fisso.

const DOVE := "res://immagini/%s.res"
## I numeri da cui vengono i due file: servono solo alla prova, e il gioco pubblico non li porta.
const DOVE_I_NUMERI := "res://prova_a_mano/numeri_della_roccia.dat"
const LATI := Vector2(-30.0, 390.0)
## Quanto e ripido il rilievo, quanto e profondo uno scavo.
const PROFONDO := 16.0
const C_FONDO_DELLO_SCAVO := Color("#0b0f22")

var _caso := RandomNumberGenerator.new()
var _strati: Array
var _centro: Vector2
var _y: Vector2
var _passo: float
var _rilievo: float
var _brilla: float
var _nodi: Array
var _vie: Array
var _punti: PackedVector2Array


func _init() -> void:
	for stella in stelle():
		_scava.callv(stella)
	FileAccess.open(DOVE_I_NUMERI, FileAccess.WRITE).store_var(da_cui_viene_adesso())
	quit()


## Le due stelle: il nome del file, il centro, gli strati con raggio e colore, da dove a dove, il passo dei triangoli, il
## rilievo e quanto le facce brillano.
static func stelle() -> Array:
	var c := ColoriDegliOggetti
	return [["roccia_della_stella", FormaDellAlbero.CENTRO_DELLA_STELLA, [[1540.0, c.STRATO_DI_IDROGENO],
		[1130.0, c.STRATO_DI_ELIO], [880.0, c.STRATO_DI_CARBONIO], [620.0, c.STRATO_DI_NEON],
		[370.0, c.STRATO_DI_SILICIO], [170.0, c.FERRO_NEL_NUMERO]], Vector2(150.0, 2440.0), 26.0, 13.0, 0.1],
		["roccia_della_stella_gialla", FormaDellAlbero.CENTRO_DELLA_STELLA_GIALLA,
		[[FormaDellAlbero.RAGGIO_DELLA_STELLA_GIALLA, c.STELLA_GIALLA_DELLA_DISCESA]], Vector2(2440.0, 2810.0), 21.0,
		10.0, 0.2]]


## Quanto due numeri di partenza possono essere lontani e contare come uguali: l'ultima cifra di seno e coseno cambia da
## un sistema all'altro. Resta sotto un passo di colore, che e 0,0039.
const TOLLERANZA := 0.002


## I numeri da cui vengono i due file della roccia.
static func numeri_dei_file() -> PackedFloat32Array:
	return FileAccess.open(DOVE_I_NUMERI, FileAccess.READ).get_var()


## Vero se quei numeri sono quelli di adesso.
static func e_aggiornata(numeri: PackedFloat32Array) -> bool:
	var adesso := da_cui_viene_adesso()
	if adesso.size() != numeri.size():
		return false
	for i in adesso.size():
		if absf(adesso[i] - numeri[i]) > TOLLERANZA:
			return false
	return true


## Cio da cui viene la roccia: i nodi con la loro cavita, le gallerie, i filoni, gli strati e i colori, in fila.
static func da_cui_viene_adesso() -> PackedFloat32Array:
	var tutto: Array = [stelle(), PROFONDO, C_FONDO_DELLO_SCAVO, FormaDellAlbero.filoni().map(func(f): return f["punti"])]
	for id: String in FormaDellAlbero.posizioni():
		tutto.append([id, FormaDellAlbero.posizioni()[id], FormaDellAlbero.raggio_del_nodo(id),
			FormaDellAlbero.raggio_della_cavita(id),
			FormaDellAlbero.legame(id).get("punti", PackedVector2Array())])
	var numeri := PackedFloat32Array()
	_metti_in_fila(tutto, numeri)
	return numeri


static func _metti_in_fila(cosa: Variant, numeri: PackedFloat32Array) -> void:
	match typeof(cosa):
		TYPE_FLOAT, TYPE_INT:
			numeri.append(cosa)
		TYPE_STRING:
			# Un float a 32 bit tiene esatti gli interi fino a 2^24.
			numeri.append(cosa.hash() % 65536)
		TYPE_VECTOR2:
			numeri.append_array([cosa.x, cosa.y])
		TYPE_COLOR:
			numeri.append_array([cosa.r, cosa.g, cosa.b, cosa.a])
		TYPE_ARRAY, TYPE_PACKED_VECTOR2_ARRAY:
			numeri.append(cosa.size())
			for pezzo in cosa:
				_metti_in_fila(pezzo, numeri)
		_:
			push_error("scava_la_roccia: un tipo che non si sa mettere in fila, %s" % type_string(typeof(cosa)))


func _tra(a: float, b: float) -> float:
	return a + (b - a) * _caso.randf()


func _scava(nome: String, centro: Vector2, strati: Array, y: Vector2, passo: float, rilievo: float,
		brilla: float) -> void:
	_caso.seed = 77
	_centro = centro
	_strati = strati
	_y = y
	_passo = passo
	_rilievo = rilievo
	_brilla = brilla
	_raccogli()
	_semina()
	var dati := _facce()
	var errore := ResourceSaver.save(dati, DOVE % nome, ResourceSaver.FLAG_COMPRESS)
	print("%s: %d facce, errore %d" % [nome, dati.strato.size(), errore])


## I nodi, le gallerie e i filoni che scavano questa stella, con il loro nome.
func _raccogli() -> void:
	_nodi = []
	_vie = []
	var grande := _strati.size() > 1
	var sta_dentro := func(p: Vector2) -> bool:
		return p.y < 1880.0 if grande else p.distance_to(_centro) < _strati[0][0] + 14.0
	var posizioni := FormaDellAlbero.posizioni()
	for id: String in posizioni:
		var p: Vector2 = posizioni[id] / FormaDellAlbero.SCALA
		if FormaDellAlbero.nella_roccia(id) and sta_dentro.call(p):
			_nodi.append({"nome": id, "p": p, "r": FormaDellAlbero.raggio_della_cavita(id) / FormaDellAlbero.SCALA})
		_aggiungi_la_via("via:" + id, FormaDellAlbero.legame(id), sta_dentro)
	var filoni := FormaDellAlbero.filoni()
	for i in filoni.size():
		_aggiungi_la_via("filone:%d" % i, {"tipo": "", "punti": filoni[i]["punti"]}, sta_dentro)


func _aggiungi_la_via(nome: String, legame: Dictionary, sta_dentro: Callable) -> void:
	# Un filone e anche il legame del suo nodo: scava una volta sola, con il nome del filone.
	if legame.is_empty() or legame["tipo"] == "filone":
		return
	var strada := PackedVector2Array()
	for p: Vector2 in PezziDelFondale.a_passi(legame["punti"], 12.0 * FormaDellAlbero.SCALA):
		if sta_dentro.call(p / FormaDellAlbero.SCALA):
			strada.append(p / FormaDellAlbero.SCALA)
	if strada.size() < 2:
		return
	# I rami dell'esplosione partono dal vuoto sotto la stella, non dalla roccia.
	if _strati.size() > 1 and strada[0].y > 1780.0:
		return
	var riquadro := Rect2(strada[0], Vector2.ZERO)
	for p in strada:
		riquadro = riquadro.expand(p)
	_vie.append({"nome": nome, "strada": strada, "riquadro": riquadro.grow(20.0)})


func _da_una_via(p: Vector2, via: Dictionary) -> float:
	if not via["riquadro"].has_point(p):
		return INF
	var minimo := INF
	for i in via["strada"].size() - 1:
		minimo = minf(minimo, p.distance_to(Geometry2D.get_closest_point_to_segment(p, via["strada"][i],
			via["strada"][i + 1])))
	return minimo


func _dalle_vie(p: Vector2) -> float:
	return _vie.reduce(func(m, v): return minf(m, _da_una_via(p, v)), INF)


func _dai_nodi(p: Vector2) -> float:
	return _nodi.reduce(func(m, n): return minf(m, p.distance_to(n["p"]) - n["r"]), INF)


func _strato_di(p: Vector2) -> int:
	var quale := 0
	for k in _strati.size():
		if p.distance_to(_centro) < _strati[k][0]:
			quale = k
	return quale


func _metti(p: Vector2) -> void:
	if p.x > LATI.x and p.x < LATI.y and p.y > _y.x and p.y < _y.y and p.distance_to(_centro) <= _strati[0][0] + 0.5:
		_punti.append(p)


## I punti dei triangoli: due file lungo ogni bordo, due giri attorno a ogni nodo, quattro file lungo ogni galleria, e il
## resto a griglia, mosso.
func _semina() -> void:
	_punti = PackedVector2Array()
	for strato in _strati:
		for dentro: float in [0.0, 7.0]:
			var r: float = strato[0] - dentro
			var quanti := ceili(TAU * r / (24.0 if r > 300.0 else 15.0))
			for i in quanti:
				_metti(_centro + Vector2.from_angle((i + (0.5 if dentro else 0.0)) / quanti * TAU) * r)
	for n in _nodi:
		for fuori: float in [0.0, 9.0]:
			for i in 11:
				var a := (i + (0.5 if fuori else 0.0) + 0.3 * _caso.randf()) / 11.0 * TAU
				_metti(n["p"] + Vector2.from_angle(a) * (n["r"] + fuori + 2.5 * (_caso.randf() - 0.5)))
		_metti(n["p"])
	for v in _vie:
		var strada: PackedVector2Array = v["strada"]
		for i in range(1, strada.size()):
			var lato := (strada[i] - strada[i - 1]).normalized().orthogonal()
			for e: float in [-13.0, -6.0, 6.0, 13.0]:
				var p := strada[i] + lato * e + Vector2(_tra(-1.25, 1.25), _tra(-1.25, 1.25))
				if _dai_nodi(p) > 1.0:
					_metti(p)
	var riga := 0
	var y := _y.x
	while y < _y.y:
		var x := LATI.x
		while x < LATI.y:
			var p := Vector2(x + _tra(-0.4, 0.4) * _passo + (riga % 2) * _passo / 2.0, y + _tra(-0.4, 0.4) * _passo)
			var dal_centro := p.distance_to(_centro)
			if _dalle_vie(p) >= 18.0 and _dai_nodi(p) >= 13.0 \
					and not _strati.any(func(s): return absf(dal_centro - s[0]) < 10.0):
				_metti(p)
			x += _passo
		y += _passo * 0.86
		riga += 1


func _facce() -> RocciaScavata:
	var d := RocciaScavata.new()
	d.ultimo_strato = _strati.size() - 1
	var alti := PackedFloat32Array()
	var scavati := PackedFloat32Array()
	for p in _punti:
		var alto := (_caso.randf() - 0.5) * _rilievo + _strato_di(p) * 9.0
		alti.append(alto)
		scavati.append(alto - (PROFONDO if _dai_nodi(p) < 4.0 or _dalle_vie(p) < 9.0 else 0.0))
		d.punti.append(p * FormaDellAlbero.SCALA)
	for chi in _nodi + _vie:
		d.nomi.append(chi["nome"])
	d.da_chi.append(0)
	d.da_quale_luce.append(0)
	var t := Geometry2D.triangulate_delaunay(_punti)
	for i in range(0, t.size(), 3):
		var tre := [t[i], t[i + 1], t[i + 2]]
		var mezzo := (_punti[tre[0]] + _punti[tre[1]] + _punti[tre[2]]) / 3.0
		if mezzo.distance_to(_centro) <= _strati[0][0]:
			_una_faccia(d, tre, mezzo, alti, scavati)
	return d


func _una_faccia(d: RocciaScavata, tre: Array, mezzo: Vector2, alti: PackedFloat32Array,
		scavati: PackedFloat32Array) -> void:
	var strato := _strato_di(mezzo)
	d.facce.append_array(PackedInt32Array(tre))
	d.strato.append(strato)
	d.di_sotto.append(int(_strati.size() > 1 and mezzo.y > orlo_rotto(mezzo.x)))
	var normale := func(z: PackedFloat32Array) -> Vector3:
		var v := tre.map(func(k): return Vector3(_punti[k].x, _punti[k].y, z[k]))
		var n: Vector3 = (v[1] - v[0]).cross(v[2] - v[0]).normalized()
		return n if n.z > 0.0 else -n
	var intera: Vector3 = normale.call(alti)
	var scavata: Vector3 = normale.call(scavati)
	# Il bordo di uno strato prende luce, il resto cambia un poco da un punto all'altro.
	var sul_bordo: bool = mezzo.distance_to(_centro) > _strati[strato][0] - 7.5
	var luce := (1.5 if sul_bordo else 0.74 + 0.4 * Scultura.macchie(Vector3(mezzo.x / 90.0, mezzo.y / 90.0, strato), 1.0,
		3.0)) * _tra(0.88, 1.12)
	var colore: Color = _strati[strato][1]
	for tinta: Color in [FacceASchermo.illumina(intera, colore, luce, _brilla),
			FacceASchermo.illumina(scavata, colore, luce * 0.5, _brilla),
			FacceASchermo.illumina(scavata, C_FONDO_DELLO_SCAVO, 1.0, _brilla)]:
		d.colori.append(tinta.to_rgba32())
	d.arancio.append(FacceASchermo.illumina(scavata, Stile.C_ACCENTO, luce, _brilla).to_rgba32())
	for i in _nodi.size():
		var lontano: float = mezzo.distance_to(_nodi[i]["p"]) - _nodi[i]["r"]
		if lontano < 9.5:
			d.chi_scava.append(i)
			d.quanto_scava.append(2 if lontano < 0.0 else 1)
		var dal_nodo: float = mezzo.distance_to(_nodi[i]["p"])
		if lontano > -2.0 and dal_nodo < 58.0:
			d.chi_illumina.append(i)
			d.quanto_illumina.append(0.9 * pow(clampf(1.0 - (dal_nodo - 25.0) / 33.0, 0.0, 1.0), 0.8))
	for i in _vie.size():
		var lontano := _da_una_via(mezzo, _vie[i])
		if lontano < 13.0:
			d.chi_scava.append(_nodi.size() + i)
			d.quanto_scava.append(2 if lontano < 6.0 else 1)
	d.da_chi.append(d.chi_scava.size())
	d.da_quale_luce.append(d.chi_illumina.size())


## Dove la stella si rompe quando esplode: sopra questa altezza la roccia resta, sotto vola via.
static func orlo_rotto(x: float) -> float:
	return 1775.0 + 70.0 * Scultura.macchie(Vector3(x / 60.0, 1.0, 2.0), 1.0, 3.0) - absf(x - 180.0) * 0.12
