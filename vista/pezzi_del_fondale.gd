class_name PezziDelFondale
extends RefCounted
## I pezzi a facce piatte del fondale della discesa (R-COS-1938): il caso fissato, le forme (rombi, sfere,
## ellissi a spirale) e la tavolozza in cui si raccolgono i triangoli. Li usano gli strati della stella
## (fondale_della_discesa.gd) e gli scenari dei capitoli (scenari_dei_capitoli.gd). Tutte le misure sono in unita del
## disegno scelto (FormaDellAlbero.SCALA): la tavolozza le porta in punti della discesa.

## Il colore del cielo tra le stelle, verso cui scuriscono le facce in ombra.
const C_OMBRA_DELLE_FACCE := Color("#0b1120")


## Una tavolozza: raccoglie triangoli di colori diversi e ne fa una sola forma (ArrayMesh), che la scheda grafica disegna
## in un colpo. In Godot una ArrayMesh si costruisce dando insieme tutti i vertici e il colore di ognuno.
class Tavolozza:
	var vertici := PackedVector2Array()
	var colori := PackedColorArray()
	## Da unita del disegno a punti: quella della discesa, o 1 per chi disegna gia in punti (la strada della Tavola).
	var scala := FormaDellAlbero.SCALA

	## Un poligono convesso, diviso a ventaglio dal primo punto.
	func aggiungi(colore: Color, punti: Array) -> void:
		for i in range(1, punti.size() - 1):
			for p: Vector2 in [punti[0], punti[i], punti[i + 1]]:
				vertici.append(p * scala)
				colori.append(colore)

	## Un tratto largo "spesso" tra due punti, come due triangoli.
	func tratto(colore: Color, a: Vector2, b: Vector2, spesso: float) -> void:
		var lato := (b - a).orthogonal().normalized() * spesso / 2.0
		aggiungi(colore, [a + lato, b + lato, b - lato, a - lato])

	func forma() -> ArrayMesh:
		var m := ArrayMesh.new()
		if vertici.is_empty():
			return m
		var dati := []
		dati.resize(Mesh.ARRAY_MAX)
		dati[Mesh.ARRAY_VERTEX] = vertici
		dati[Mesh.ARRAY_COLOR] = colori
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dati)
		return m


## Un numero tra 0 e 1 che dipende solo dal seme: il disegno e sempre lo stesso (R-COS-2089). E il solo del gioco: lo
## usano il fondale, il prologo, la stella e le sue schegge. Lo stesso conto e riscritto nello shader delle schegge
## (schegge_della_stella.gdshader), perche uno shader non puo chiamare una funzione di GDScript.
static func caso(seme: float) -> float:
	var x := sin(seme * 127.1 + 311.7) * 43758.5453
	return x - floorf(x)


## Il punto a distanza r dal centro c, all'angolo a.
static func polo(r: float, a: float, c: Vector2 = FormaDellAlbero.CENTRO_DELLA_STELLA) -> Vector2:
	return c + Vector2(cos(a), sin(a)) * r


## Un rombo di centro (x, y), largo 2 s e alto 2 s h.
static func rombo(x: float, y: float, s: float, h: float = 1.0) -> Array:
	return [Vector2(x - s, y), Vector2(x, y - s * h), Vector2(x + s, y), Vector2(x, y + s * h)]


## I punti lungo un arco di ellisse, da a0 ad a1, con la misura che va da s0 a s1; "giro" diverso da zero lo avvolge a
## spirale verso il centro. Ogni punto e (x, y, misura).
static func onda(c: Vector2, raggi: Vector2, a0: float, a1: float, quanti: int, s0: float, s1: float,
		giro: float = 0.0) -> Array:
	var punti := []
	for i in quanti:
		var t := float(i) / (quanti - 1)
		var a := a0 + (a1 - a0) * t
		var k := exp(giro * (t - 1.0)) if giro != 0.0 else 1.0
		punti.append(Vector3(c.x + cos(a) * raggi.x * k, c.y + sin(a) * raggi.y * k, s0 + (s1 - s0) * t))
	return punti


## Una sfera a facce piatte vista di fronte: anelli di 14 punti, con la luce finta dall'alto a sinistra.
static func sfera(t: Tavolozza, centro: Vector2, r: float, colore: Color, seme: int = 1, giri: int = 3) -> void:
	var n := 14
	var prima := []
	var giro_di_prima := 0
	for g in range(giri, -1, -1):
		var anello := []
		var rr := r * sin((float(g) / giri) * PI / 2.0)
		var c := centro - Vector2(r * 0.12, r * 0.14) * (1.0 - float(g) / giri)
		for i in n:
			anello.append(polo(rr, (i + (g % 2) * 0.5) / n * TAU, c))
		if not prima.is_empty():
			for i in n:
				var h := (i + 1) % n
				var facce: Array
				if giro_di_prima % 2:
					facce = [[prima[i], prima[h], anello[h]], [prima[i], anello[i], anello[h]]]
				else:
					facce = [[prima[i], prima[h], anello[i]], [prima[h], anello[i], anello[h]]]
				for j in facce.size():
					var f: Array = facce[j]
					var mezzo: Vector2 = (f[0] + f[1] + f[2]) / 3.0 - centro
					var luce := (-mezzo.x * 0.55 - mezzo.y * 0.8) / r + (caso(seme + i * 7 + g * 31 + j) - 0.5) * 0.22
					var q := roundf(clampf(luce * 1.25, -1.0, 1.0) * 4.0) / 4.0
					t.aggiungi(colore.lerp(Color.WHITE, q * 0.42) if q > 0.0
						else colore.lerp(C_OMBRA_DELLE_FACCE, -q * 0.55), f)
		prima = anello
		giro_di_prima = g
