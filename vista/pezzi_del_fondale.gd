class_name PezziDelFondale
extends RefCounted
## I pezzi a facce piatte del fondale della discesa (R-COS-2133): il caso fissato, le forme (rombi, sfere,
## ellissi a spirale) e la tavolozza in cui si raccolgono i triangoli. Li usano gli strati della stella
## (fondale_della_discesa.gd) e gli scenari dei capitoli (scenari_dei_capitoli.gd). Tutte le misure sono in unita del
## disegno scelto (FormaDellAlbero.SCALA): la tavolozza le porta in punti della discesa.

## Il giro tra due punti di una fila che riempie un tondo senza righe (l'angolo d'oro), in radianti.
const ANGOLO_D_ORO := 2.39996
## Il colore del cielo tra le stelle, verso cui scuriscono le facce in ombra.
const C_OMBRA_DELLE_FACCE := Color("#0b1120")
## I lati di una sfera a facce piatte: i punti di ogni suo anello.
const LATI_DELLA_SFERA := 14


## Una tavolozza: raccoglie triangoli di colori diversi e ne fa una sola forma (ArrayMesh), che la scheda grafica disegna
## in un colpo. In Godot una ArrayMesh si costruisce dando insieme tutti i vertici e il colore di ognuno.
class Tavolozza:
	var vertici := PackedVector2Array()
	var colori := PackedColorArray()
	## Il posto di ogni vertice nella trama dei veli (VeliDiGas): cosi i solidi e il gas stanno nella stessa forma.
	var trama := PackedVector2Array()
	## Da unita del disegno a punti: quella della discesa, o 1 per chi disegna gia in punti (la strada della Tavola).
	var scala := FormaDellAlbero.SCALA

	## Un poligono convesso, diviso a ventaglio dal primo punto.
	func aggiungi(colore: Color, punti: Array) -> void:
		for i in range(1, punti.size() - 1):
			for p: Vector2 in [punti[0], punti[i], punti[i + 1]]:
				vertici.append(p * scala)
				colori.append(colore)
				trama.append(VeliDiGas.PIENO)

	## Una nuvola di gas, larga e alta "raggi" e girata: morbida, con i grani finissimi (VeliDiGas).
	func nuvola(dove: Vector2, raggi: Vector2, giro: float, colore: Color, seme: int) -> void:
		VeliDiGas.aggiungi(dove * scala, Transform2D(giro, raggi * scala, 0.0, Vector2.ZERO), colore, seme, vertici,
			colori, trama)

	## Un grano solo di gas o una stella lontana, tondo e morbido.
	func grano(dove: Vector2, raggio: float, colore: Color) -> void:
		VeliDiGas.aggiungi_un_grano(dove * scala, raggio * scala, colore, vertici, colori, trama)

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
		dati[Mesh.ARRAY_TEX_UV] = trama
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dati)
		return m


## Un numero tra 0 e 1 che dipende solo dal seme: il disegno e sempre lo stesso (R-COS-2340). E il solo del gioco: lo
## usano il fondale, il prologo, la stella e le sue schegge. Lo stesso conto e riscritto nello shader delle schegge
## (schegge_della_stella.gdshader), perche uno shader non puo chiamare una funzione di GDScript.
static func caso(seme: float) -> float:
	var x := sin(seme * 127.1 + 311.7) * 43758.5453
	return x - floorf(x)


## Il punto a distanza r dal centro c, all'angolo a.
static func polo(r: float, a: float, c: Vector2 = FormaDellAlbero.CENTRO_DELLA_STELLA) -> Vector2:
	return c + Vector2(cos(a), sin(a)) * r


## Una linea spezzata con un punto ogni "passo": un tubo o un filo che curva vuole pezzi corti e uguali.
static func a_passi(strada: PackedVector2Array, passo: float) -> PackedVector2Array:
	var punti := PackedVector2Array([strada[0]])
	var resta := passo
	for i in range(1, strada.size()):
		var a := strada[i - 1]
		var b := strada[i]
		while a.distance_to(b) >= resta:
			a = a.move_toward(b, resta)
			punti.append(a)
			resta = passo
		resta -= a.distance_to(b)
	punti.append(strada[-1])
	return punti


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


## Una sfera a facce piatte vista di fronte: anelli di LATI_DELLA_SFERA punti, con la luce finta dall'alto a sinistra.
static func sfera(t: Tavolozza, centro: Vector2, r: float, colore: Color, seme: int = 1, giri: int = 3) -> void:
	var n := LATI_DELLA_SFERA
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


## Una barra a punta: un esagono largo e alto "misura", con l'angolo in alto a sinistra in "da".
static func esagono(da: Vector2, misura: Vector2) -> Array:
	var punta := misura.y / 2.0
	return [da + Vector2(punta, 0), da + Vector2(misura.x - punta, 0), da + Vector2(misura.x, punta),
		da + Vector2(misura.x - punta, misura.y), da + Vector2(punta, misura.y), da + Vector2(0, punta)]


## Una pietra a facce piatte vista di fronte, con la luce da sinistra in alto (R-GEN-560): "lati" punti per giro e
## "file" giri attorno a un punto alto a sinistra. Il seme fissa il disegno.
static func pietra(t: Tavolozza, centro: Vector2, r: float, colore: Color, seme: int, lati: int,
		file: int) -> void:
	var punto := func(f: int, i: int) -> Vector2:
		if f == 0:
			return centro - Vector2(r * 0.22, r * 0.25)
		var n := i % lati
		var mosso := (caso(seme + f * 7 + n) - 0.5) * 0.6 if f < file else 0.0
		return centro + Vector2.from_angle((n + mosso + f * 0.5) / lati * TAU) * (r * f / file)
	for f in file:
		for i in lati:
			var facce: Array
			if f == 0:
				facce = [[punto.call(0, 0), punto.call(1, i), punto.call(1, i + 1)]]
			else:
				facce = [[punto.call(f, i), punto.call(f, i + 1), punto.call(f + 1, i)],
					[punto.call(f, i + 1), punto.call(f + 1, i + 1), punto.call(f + 1, i)]]
			for j in facce.size():
				var k: Array = facce[j]
				var mezzo: Vector2 = (k[0] + k[1] + k[2]) / 3.0 - centro
				var v := roundf((-(mezzo.x * 0.7 + mezzo.y * 0.8) / r
					+ (caso(seme + f * 31 + i * 5 + j) - 0.5) * 0.35) * 5.0) / 5.0
				var tinta := colore.lerp(Stile.C_LUCE_DELLE_PIETRE, minf(1.0, v) * 0.5) if v > 0.0 \
					else colore.lerp(Stile.C_STRADA, minf(1.0, -v) * 0.55)
				t.aggiungi(tinta, k)


## Una fascia di terreno a facce, larga "w", con il bordo di sopra spezzato; la luce viene da sinistra. 
static func fascia(t: Tavolozza, w: float, y0: float, y1: float, colore: Color, seme: int) -> void:
	var largo := Stile.FACCIA_DEL_TERRENO.x
	var onda := Stile.ONDA_DEL_TERRENO
	var n := ceili(w / largo)
	var file := maxi(1, roundi((y1 - y0) / Stile.FACCIA_DEL_TERRENO.y))
	var punto := func(f: int, i: int) -> Vector2:
		var x := i * largo
		if f > 0 and f < file and i > 0 and i < n:
			x += (caso(seme + f * 9 + i) - 0.5) * Stile.MOSSA_DELLE_FACCE.x
		var y := y0 + (y1 - y0) * f / file
		if f == 0:
			y += (caso(seme * 3 + i) - 0.5) * 2.0 * onda
		elif f < file:
			y += (caso(seme + f * 5 + i * 3) - 0.5) * Stile.MOSSA_DELLE_FACCE.y
		else:
			y += onda + Stile.CODA_DELLA_FASCIA
		return Vector2(x, y)
	for f in file:
		for i in n:
			var a: Vector2 = punto.call(f, i)
			var b: Vector2 = punto.call(f, i + 1)
			var c: Vector2 = punto.call(f + 1, i + 1)
			var d: Vector2 = punto.call(f + 1, i)
			var facce: Array = [[a, b, c], [a, c, d]] if caso(seme + f * 3 + i) > 0.5 \
				else [[a, b, d], [b, c, d]]
			for j in 2:
				var k: Array = facce[j]
				var mezzo: float = (k[0].x + k[1].x + k[2].x) / 3.0
				var v := roundf(((w / 2.0 - mezzo) / w * 0.9
					+ (caso(seme + f * 17 + i * 3 + j) - 0.5) * 0.7) * 5.0) / 5.0
				var tinta := colore.lerp(Stile.C_LUCE_DEL_TERRENO, minf(1.0, v) * 0.2) if v > 0.0 \
					else colore.lerp(Stile.C_STRADA, minf(1.0, -v) * 0.34)
				t.aggiungi(tinta, k)
