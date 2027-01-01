class_name ImmaginiDeiNuclei
extends RefCounted
## La famiglia Nucleo (R-COS-2359): gli elementi e gli isotopi, un nucleo di protoni e neutroni (R-COS-2410), palline a
## facce strette l'una nell'altra.

## I protoni rosso mattone e i neutroni grigio chiaro, come nel prologo e in Futuro (R-GEN-531). La Licenza di R-COS-2410
## dice per intero che cosa e inventato: le palline, i loro posti, quali sono protoni, i colori, la forma tonda.
const PROTONI := ColoriDegliOggetti.PROTONE_IN_LUCE
const NEUTRONI := ColoriDegliOggetti.NEUTRONE_IN_LUCE
## Il raggio di una pallina nelle misure del reticolo, dove due vicine distano 1: piu di mezzo, si stringono.
const RAGGIO_DELLA_PALLINA := 0.65
## Il raggio del nucleo nella cornice della figura.
const GRANDE := 1.12

## Il reticolo dei posti dei nucleoni, dal centro in fuori: si calcola una volta sola e serve a ogni nucleo.
static var _posti_dei_nucleoni: Array = []
## I nuclei gia disposti, per numero di protoni e di neutroni: il moto di un nucleo rilegge i posti della sua figura.
static var _gia_disposti := {}


## Un nucleo: Z protoni e N neutroni stretti in una palla. Le palline stanno nei posti di un reticolo in cui ogni pallina ne
## tocca dodici, presi dal centro in fuori e spostati un poco. Il nucleo riempie la sua figura; chi lo mostra accanto ad
## altri gli da la misura giusta (misura_accanto_agli_altri). I protoni si scelgono lontani l'uno dall'altro, cosi i due
## colori si mescolano. Le palline sono una MultiMesh: la stessa sfera ripetuta e girata in tanti posti.
static func nucleo(z: int, n: int) -> Node3D:
	var a := z + n
	var s := Scultura.new(a * 1000 + z)
	var disposte := _disponi(s, z, a)
	_gia_disposti[Vector2i(z, n)] = disposte
	var posti: Array = disposte[0]
	var fin_dove: float = disposte[1]
	var protoni: Dictionary = disposte[2]
	var piano := Scultura.piano(GRANDE / fin_dove)
	var zolle := Scultura.zolle(2, 0.0)
	for i in range(0, zolle.size(), 3):
		s.faccia(zolle[i] * RAGGIO_DELLA_PALLINA, zolle[i + 1] * RAGGIO_DELLA_PALLINA, zolle[i + 2] * RAGGIO_DELLA_PALLINA,
			Color.WHITE, 0.8 + 0.2 * s.a_caso())
	var pallina := s.in_un_pezzo(piano[1])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = pallina.mesh
	pallina.free()
	mm.instance_count = a
	for i in a:
		var dove: Vector3 = posti[i]
		mm.set_instance_transform(i, Transform3D(Basis(s.direzione(), s.a_caso() * TAU), dove))
		# Le palline verso la luce sono piu chiare, quelle dietro piu scure: il nucleo si legge tondo.
		mm.set_instance_color(i, colore_di_una_pallina(protoni.has(i), 1.0 if a < 3 else luce_nel_nucleo(dove, fin_dove)))
	var istanze := MultiMeshInstance3D.new()
	istanze.name = "palline"
	istanze.multimesh = mm
	piano[1].add_child(istanze)
	return piano[0]


static func luce_nel_nucleo(dove: Vector3, fin_dove: float) -> float:
	return 0.62 + 0.5 * maxf(0.0, 0.5 + 0.7 * dove.dot(Scultura.LUCE) / fin_dove)


static func colore_di_una_pallina(protone: bool, luce: float) -> Color:
	var k := pow(luce, 1.0 / 2.2)
	var colore: Color = PROTONI if protone else NEUTRONI
	return Color(minf(colore.r * k, 1.0), minf(colore.g * k, 1.0), minf(colore.b * k, 1.0))


## I posti delle palline di un nucleo: per ognuna dove sta e se e un protone. Servono ai suoi moti (moti_dei_nuclei.gd).
static func posti_e_protoni(z: int, n: int) -> Array:
	var chi := Vector2i(z, n)
	if not _gia_disposti.has(chi):
		_gia_disposti[chi] = _disponi(Scultura.new((z + n) * 1000 + z), z, z + n)
	var disposte: Array = _gia_disposti[chi]
	return [disposte[0], range(z + n).map(func(i: int) -> bool: return disposte[2].has(i)), disposte[1]]


## Dove stanno le palline di un nucleo, fin dove arriva dal suo centro, e quali sono protoni.
static func _disponi(s: Scultura, z: int, a: int) -> Array:
	var posti := []
	for p: Vector3 in _posti(a):
		posti.append(p + s.direzione() * 0.11)
	if a == 2:
		posti = [Vector3(0.21, -0.36, 0.13), Vector3(-0.21, 0.36, -0.13)]
	var baricentro := Vector3.ZERO
	for p: Vector3 in posti:
		baricentro += p / a
	var fin_dove := 0.0
	for i in a:
		posti[i] -= baricentro
		fin_dove = maxf(fin_dove, posti[i].length() + RAGGIO_DELLA_PALLINA)
	return [posti, fin_dove, _protoni(posti, z)]


## Il punto dell'immagine, in parti del suo lato, dove si tocca un protone e quello dove si tocca un neutrone: tra quelli
## davanti, i piu a destra, uno in alto e uno in basso.
static func dove_si_toccano(z: int, n: int) -> Array:
	var disposte := _disponi(Scultura.new((z + n) * 1000 + z), z, z + n)
	var scelti := [Vector2.ONE * 0.5, Vector2.ONE * 0.5]
	var quanto := [-1000.0, -1000.0]
	for i in z + n:
		var p: Vector3 = disposte[0][i] / float(disposte[1])
		var tipo := 0 if disposte[2].has(i) else 1
		var vale := p.z * 1.6 + p.x * 0.7 + p.y * (0.5 if tipo == 1 else -0.5)
		if vale > quanto[tipo]:
			quanto[tipo] = vale
			var sopra := p + Vector3(0.3, 0.0, 0.0) * RAGGIO_DELLA_PALLINA / float(disposte[1])
			scelti[tipo] = Vector2(0.5, 0.5) + Vector2(sopra.x, -sopra.y) * GRANDE / Scultura.CORNICE / 2.0
	return scelti


## Quanto e largo un nucleo accanto agli altri, da 0 a 1: cresce con la radice cubica dei nucleoni, come i nuclei veri
## (F-COS-1353), ma il piu piccolo resta leggibile (Licenza).
static func misura_accanto_agli_altri(nucleoni: int) -> float:
	return minf(1.0, 0.44 + 0.56 * pow(nucleoni / 60.0, 1.0 / 3.0))


## Quali posti sono dei protoni: il primo il piu vicino a chi guarda, poi ogni volta il piu lontano da quelli gia scelti.
static func _protoni(posti: Array, z: int) -> Dictionary:
	var scelti := {}
	var lontani := []
	for p: Vector3 in posti:
		lontani.append(1000.0 + p.z)
	for _k in z:
		var quale := 0
		for i in posti.size():
			if not scelti.has(i) and (scelti.has(quale) or lontani[i] > lontani[quale]):
				quale = i
		scelti[quale] = true
		for i in posti.size():
			lontani[i] = minf(lontani[i], posti[i].distance_to(posti[quale]))
	return scelti


## I primi "quanti" posti del reticolo, dal centro in fuori. Un piccolo spostamento fisso del centro rompe i pari
## merito, cosi il nucleo non viene troppo simmetrico.
static func _posti(quanti: int) -> Array:
	if _posti_dei_nucleoni.is_empty():
		var lato := 6
		var centro_finto := Vector3(0.13, 0.07, 0.11)
		var tutti := []
		for i in range(-lato, lato + 1):
			for j in range(-lato, lato + 1):
				for k in range(-lato, lato + 1):
					if (i + j + k) % 2 == 0:
						var p := Vector3(i, j, k) / sqrt(2.0)
						tutti.append([p.distance_squared_to(centro_finto), p])
		tutti.sort_custom(func(x, y): return x[0] < y[0])
		for t in tutti:
			_posti_dei_nucleoni.append(t[1])
	return _posti_dei_nucleoni.slice(0, quanti)
