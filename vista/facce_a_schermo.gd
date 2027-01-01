class_name FacceASchermo
extends RefCounted
## Solidi a facce visti di fronte e fermi, con la luce gia calcolata: si modellano in 3D, x a destra, y in giu e z verso
## chi guarda, e ne resta un disegno piatto, che alla scheda grafica costa quanto un'immagine. Li usa la discesa
## dell'albero, dove niente gira. La luce e la stessa delle immagini delle voci (scultura.gdshader): una calda da sinistra
## in alto, una azzurra dal cielo e una viola dal basso.

const LUCE := Vector3(-0.4723, -0.6011, 0.6441)
const CALDA := Vector3(1.0, 0.905, 0.776) * 0.875
const DAL_CIELO := Vector3(0.275, 0.371, 1.0) * 0.557
const DAL_BASSO := Vector3(0.102, 0.042, 0.107) * 0.557

var tavola: PezziDelFondale.Tavolozza
var caso := RandomNumberGenerator.new()


func _init(la_tavola: PezziDelFondale.Tavolozza, seme := 7) -> void:
	tavola = la_tavola
	caso.seed = seme


## Il colore a schermo di una faccia: "normale" in su o in giu e lo stesso, conta quella verso chi guarda. "luce" la fa piu
## chiara o piu scura, "brilla" dice quanto e chiara da sola.
static func illumina(normale: Vector3, colore: Color, luce := 1.0, brilla := 0.0) -> Color:
	var n := normale if normale.z >= 0.0 else -normale
	var c := colore.srgb_to_linear()
	var l := CALDA * maxf(n.dot(LUCE), 0.0) + DAL_BASSO.lerp(DAL_CIELO, 0.5 - n.y * 0.5) + Vector3.ONE * brilla
	return Color(minf(c.r * luce * l.x, 1.0), minf(c.g * luce * l.y, 1.0), minf(c.b * luce * l.z, 1.0)).linear_to_srgb()


## Una faccia, dove cade sullo schermo.
func faccia(a: Vector3, b: Vector3, c: Vector3, colore: Color, luce := 1.0, brilla := 0.0) -> void:
	tavola.aggiungi(illumina((b - a).cross(c - a).normalized(), colore, luce, brilla),
		[Vector2(a.x, a.y), Vector2(b.x, b.y), Vector2(c.x, c.y)])


## Una luce che cambia un poco da una faccia all'altra.
func _varia(quanto: float) -> float:
	return 1.0 - quanto + 2.0 * quanto * caso.randf()


## Un corpo tondo intero, dalla pelle a zolle: il colore e uno, o una funzione della direzione, con y in su.
func corpo(centro: Vector2, raggio: float, colore: Variant, finezza := 5, brilla := 0.12) -> void:
	var zolle := Scultura.zolle(finezza)
	var o := Vector3(centro.x, centro.y, 0.0)
	for i in range(0, zolle.size(), 3):
		var mezzo := (zolle[i] + zolle[i + 1] + zolle[i + 2]).normalized()
		if mezzo.z < -0.05:
			continue
		var p := []
		for k in 3:
			var v := zolle[i + k] * raggio
			p.append(o + Vector3(v.x, -v.y, v.z))
		faccia(p[0], p[1], p[2], colore if colore is Color else colore.call(mezzo), 0.86 + 0.28 * caso.randf(), brilla)


## Un tubo a facce lungo una strada: "largo" e "colore" ricevono a che punto e, da 0 a 1.
func tubo(strada: PackedVector2Array, largo: Callable, colore: Callable, brilla := 0.5, lati := 5) -> void:
	var prima := PackedVector3Array()
	var n := strada.size() - 1
	for i in n + 1:
		var t := float(i) / n
		var q := strada[i]
		var verso := (strada[mini(i + 1, n)] - strada[maxi(i - 1, 0)]).normalized()
		var lato := verso.orthogonal()
		var giro := PackedVector3Array()
		for k in lati:
			var a := (k + (i % 2) * 0.5) / lati * TAU
			var r: float = largo.call(t) * _varia(0.12)
			var p := q + lato * cos(a) * r
			giro.append(Vector3(p.x, p.y, sin(a) * r))
		if i > 0:
			var tinta: Color = colore.call(t)
			for k in lati:
				var h := (k + 1) % lati
				for f: Array in [[prima[k], giro[k], giro[h]], [prima[k], giro[h], prima[h]]]:
					if (f[0].z + f[1].z + f[2].z) > 0.0:
						faccia(f[0], f[1], f[2], tinta, _varia(0.16), brilla)
		prima = giro


## Un anello piatto visto di sbieco, a fasce di colori dal dentro al fuori: "schiacciato" e quanto si vede alto rispetto a
## largo, "giro" quanto pende. "davanti" vero solo la meta di sotto, che passa davanti al corpo; falso solo quella di sopra.
func anello(centro: Vector2, dentro: float, fuori: float, colori: Array, schiacciato: float, giro: float,
		davanti: bool, brilla := 0.4) -> void:
	const PASSI := 20
	var da := 0.0 if davanti else PI
	for j in colori.size():
		var r0 := lerpf(dentro, fuori, float(j) / colori.size())
		var r1 := lerpf(dentro, fuori, float(j + 1) / colori.size())
		for i in PASSI:
			var punti := []
			for coppia: Vector2 in [Vector2(r0, i), Vector2(r1, i), Vector2(r1, i + 1), Vector2(r0, i + 1)]:
				var a := da + PI * coppia.y / PASSI
				punti.append(centro + (Vector2(cos(a), sin(a) * schiacciato) * coppia.x).rotated(giro))
			tavola.aggiungi(illumina(Vector3(0.0, -0.8, 0.6), colori[j], _varia(0.1), brilla), punti)


# ---------- i cristalli dei nodi ----------

## Il cristallo di un nodo di raggio "r" attorno allo zero, nella forma del suo tipo.
func cristallo(tipo: String, r: float, colore: Color, brilla: float) -> void:
	match tipo:
		"Elemento":
			_pietra_esagonale(r, colore, brilla)
		"Classe":
			_stella(r, colore, brilla)
		"Potenziamento":
			_solido(_piramide(r * 1.02, r * 1.75), Vector3(0.42, 0.5, 0.0), colore, brilla)
		"Evento":
			_solido(_ottaedro(r * 1.12), Vector3(0.35, 0.45, 0.0), colore, brilla)
		"Ricetta":
			_solido(_cubo(r * 1.45), Vector3(0.35, 0.45, 0.0), colore, brilla)
		"Apertura":
			_solido(_ciambella(r * 0.95, r * 0.3), Vector3(0.35, 0.45, 0.1), colore, brilla)
		_:
			_solido(_dodecaedro(r * 1.02), Vector3(0.35, 0.45, 0.0), colore, brilla)


## La pietra a sei lati degli elementi, come nella Tavola: il bordo tagliato e la faccia piatta davanti.
func _pietra_esagonale(r: float, colore: Color, brilla: float) -> void:
	var punto := func(i: int, quanto: float, z: float) -> Vector3:
		var a := i * PI / 3.0
		return Vector3(cos(a) * quanto * r, sin(a) * quanto * r * 0.97, z)
	for i in 6:
		var a: Vector3 = punto.call(i, 1.12, 0.0)
		var b: Vector3 = punto.call(i + 1, 1.12, 0.0)
		var c: Vector3 = punto.call(i + 1, 0.74, r * 0.4)
		var d: Vector3 = punto.call(i, 0.74, r * 0.4)
		faccia(a, b, c, colore, 1.0, brilla)
		faccia(a, c, d, colore, 1.0, brilla)
	for i in range(1, 5):
		faccia(punto.call(0, 0.74, r), punto.call(i, 0.74, r), punto.call(i + 1, 0.74, r), colore, 1.0, brilla)


func _stella(r: float, colore: Color, brilla: float) -> void:
	for i in 8:
		var p := []
		for k in [i, i + 1]:
			var v := Vector2.from_angle(k * PI / 4.0 - PI / 2.0) * r * (0.5 if k % 2 else 1.35)
			p.append(Vector3(v.x, v.y, 0.0))
		faccia(p[0], p[1], Vector3(0.0, 0.0, r * 0.7), colore, 1.0, brilla)


## Le facce di un solido, tre punti l'una e con y in su, girate e messe dalla piu lontana alla piu vicina: quelle che
## guardano dall'altra parte non si disegnano.
func _solido(punti: PackedVector3Array, giri: Vector3, colore: Color, brilla: float) -> void:
	var gira := Basis.from_euler(giri, EULER_ORDER_XYZ)
	var facce := []
	for i in range(0, punti.size(), 3):
		var f := []
		for k in 3:
			var v := gira * punti[i + k]
			f.append(Vector3(v.x, -v.y, v.z))
		# Viste da fuori le facce sono scritte in senso antiorario; con y in giu il verso si inverte.
		if (f[1] - f[0]).cross(f[2] - f[0]).z < 0.0:
			facce.append(f)
	facce.sort_custom(func(a, b): return a[0].z + a[1].z + a[2].z < b[0].z + b[1].z + b[2].z)
	for f in facce:
		faccia(f[0], f[1], f[2], colore, 1.0, brilla)


## Aggiunge una faccia convessa, girata verso fuori rispetto a "dentro".
static func _a_ventaglio(punti: PackedVector3Array, giro: Array, dentro := Vector3.ZERO) -> void:
	var verso_fuori: bool = (giro[1] - giro[0]).cross(giro[2] - giro[0]).dot(giro[0] - dentro) > 0.0
	for i in range(1, giro.size() - 1):
		punti.append_array([giro[0], giro[i], giro[i + 1]] if verso_fuori else [giro[0], giro[i + 1], giro[i]])


static func _piramide(largo: float, alto: float) -> PackedVector3Array:
	var punti := PackedVector3Array()
	var base := []
	for i in 4:
		base.append(Vector3(sin(i * PI / 2.0) * largo, -alto / 2.0, cos(i * PI / 2.0) * largo))
	for i in 4:
		_a_ventaglio(punti, [Vector3(0.0, alto / 2.0, 0.0), base[i], base[(i + 1) % 4]])
	_a_ventaglio(punti, base)
	return punti


static func _ottaedro(r: float) -> PackedVector3Array:
	var punti := PackedVector3Array()
	for x: float in [r, -r]:
		for y: float in [r, -r]:
			for z: float in [r, -r]:
				_a_ventaglio(punti, [Vector3(x, 0, 0), Vector3(0, y, 0), Vector3(0, 0, z)])
	return punti


static func _cubo(lato: float) -> PackedVector3Array:
	var punti := PackedVector3Array()
	var h := lato / 2.0
	for asse in 3:
		for segno: float in [h, -h]:
			var giro := []
			for angolo: Vector2 in [Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)]:
				var v := Vector3.ZERO
				v[asse] = segno
				v[(asse + 1) % 3] = angolo.x
				v[(asse + 2) % 3] = angolo.y
				giro.append(v)
			_a_ventaglio(punti, giro)
	return punti


static func _dodecaedro(r: float) -> PackedVector3Array:
	var punti := PackedVector3Array()
	var solido := PezziDelleImmagini.icosaedro(0)
	# Attorno a ogni vertice dell'icosaedro, i centri delle sue cinque facce fanno una faccia del dodecaedro.
	for v in solido[0].size():
		var asse: Vector3 = (solido[0][v] as Vector3).normalized()
		var lato := asse.cross(Vector3.UP if absf(asse.y) < 0.9 else Vector3.RIGHT).normalized()
		var giro: Array = solido[1].filter(func(f): return v in f).map(func(f):
			return ((solido[0][f[0]] + solido[0][f[1]] + solido[0][f[2]]) as Vector3).normalized() * r)
		giro.sort_custom(func(a, b): return atan2(a.dot(asse.cross(lato)), a.dot(lato)) < atan2(b.dot(asse.cross(lato)), b.dot(lato)))
		_a_ventaglio(punti, giro)
	return punti


static func _ciambella(grande: float, spessa: float) -> PackedVector3Array:
	const GIRI := 9
	const SEZIONE := 5
	var punto := func(i: int, j: int) -> Vector3:
		var a := TAU * i / GIRI
		var b := TAU * j / SEZIONE
		return Vector3(cos(a), sin(a), 0.0) * (grande + spessa * cos(b)) + Vector3(0.0, 0.0, spessa * sin(b))
	var punti := PackedVector3Array()
	for i in GIRI:
		var a := TAU * (i + 0.5) / GIRI
		var dentro := Vector3(cos(a), sin(a), 0.0) * grande
		for j in SEZIONE:
			_a_ventaglio(punti, [punto.call(i, j), punto.call(i + 1, j), punto.call(i + 1, j + 1)], dentro)
			_a_ventaglio(punti, [punto.call(i, j), punto.call(i + 1, j + 1), punto.call(i, j + 1)], dentro)
	return punti
