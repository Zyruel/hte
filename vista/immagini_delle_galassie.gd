class_name ImmaginiDelleGalassie
extends RefCounted
## La famiglia Disco di galassia (R-COS-1300, R-COS-1325), e i pezzi delle galassie che usano anche le altre famiglie:
## i colori delle stelle e delle nubi dello sfondo, la galassia piccola, il disco piatto, i punti di un disco.

## I colori delle voci della Galassia: gli stessi dello sfondo della Run (sfondo_galassia.gd, R-COS-1310), dai fatti
## dello sfondo (F-COS-1362, F-COS-1368) e dello strato 2. Il giallo e l'arancio delle stelle vecchie sono una
## Deduzione dalle loro stelle, come nello sfondo; l'azzurro caldissimo e quello della nana bianca (F-COS-1219).
const C_STELLE_VECCHIE := ColoriDegliOggetti.STELLE_VECCHIE
const C_STELLE_ARANCIO := ColoriDegliOggetti.STELLE_ARANCIO
const C_BIANCO_DELLA_GALASSIA := ColoriDegliOggetti.BIANCO_DELLA_GALASSIA
const C_STELLE_GIOVANI := ColoriDegliOggetti.STELLE_GIOVANI
const C_STELLE_CALDISSIME := ColoriDegliOggetti.STELLE_CALDISSIME
const C_NUBI_ROSA := ColoriDegliOggetti.NUBI_ROSA
## Il raggio del disco della galassia nel riquadro: il disco di stelle, largo circa 100.000 anni luce.
const RAGGIO_DEL_DISCO := 2.2

## Il disco della Galassia visto a 3/4, con la parte della voce accesa e le altre spente, cosi si vede dove sta
## (R-COS-1300, famiglia Disco di galassia). Le proporzioni vengono da FormeDelleVoci.MISURE_DELLA_GALASSIA: il
## disco sottile e una lastra piatta, il disco spesso uno strato di stelle vecchie tre volte piu alto, la barra un
## ellissoide di stelle vecchie che attraversa il centro, i bracci quattro spirali di stelle giovani. Le proporzioni
## sono quelle vere, anche se la barra resta piccola (scelta di design: fedele ai dati).
static func disco_di_galassia(forma: Dictionary) -> Node3D:
	var m := FormeDelleVoci.MISURE_DELLA_GALASSIA
	var parte: String = forma["parte"]
	var scala := RAGGIO_DEL_DISCO / float(m["raggio_del_disco"])
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var caso := RandomNumberGenerator.new()
	caso.seed = 404
	# La parte della voce ha i suoi colori, le altre quelli spenti, quasi del colore della lastra. I bracci stanno nel
	# disco sottile: nella sua voce si accendono anche loro, senza i nodi.
	# Le due voci della Ragnatela cosmica sono una galassia intera: il disco di stelle ha tutto acceso; il disco spento ha
	# perso il gas, e i bracci e il disco hanno solo stelle vecchie, gialle e arancio, senza nodi azzurri e rosa.
	var intera := parte in ["intera", "spenta"]
	var tinte := func(colori: Array, p: String) -> Array:
		if parte == "spenta":
			return colori.map(func(c): return (c as Color).lerp(C_STELLE_ARANCIO, 0.45))
		return colori if intera or p == parte or (p == "bracci" and parte == "disco_sottile") else colori.map(func(c): return PezziDelleImmagini.spento(c))
	# Il disco sottile, e sopra i bracci.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_disco_piatto(st, RAGGIO_DEL_DISCO, tinte.call(_colori_del_disco(), "disco_sottile"), 5,
		float(m["altezza_del_disco_sottile"]) * scala)
	var nodi := []
	_bracci(st, nodi, caso, int(m["bracci"]), float(m["avvolgimento_dei_bracci"]), parte in ["bracci", "intera"],
		tinte.call([C_STELLE_GIOVANI], "bracci")[0])
	PezziDelleImmagini.aggiungi(gira, st)
	PezziDelleImmagini.metti_le_stelle(gira, nodi)
	# Nella voce del disco sottile la barra spenta starebbe davanti al disco acceso: non c'e.
	if parte != "disco_sottile":
		# La barra, con il rigonfiamento a nocciolina che ne e la parte interna (F-COS-1297): un ellissoide di stelle
		# vecchie, vista dall'alto lunga circa il doppio della sua larghezza e alta un quarto della lunghezza, girata di
		# traverso (le scale del rigonfiamento, strato 2 della barra).
		var semi := float(m["semilunghezza_della_barra"]) * scala
		var bs := SurfaceTool.new()
		bs.begin(Mesh.PRIMITIVE_TRIANGLES)
		PezziDelleImmagini.sfera(bs, Vector3.ZERO, semi, tinte.call(PezziDelleImmagini.toni(C_STELLE_ARANCIO.lerp(C_STELLE_VECCHIE, 0.4)), "barra"), 2, 21,
			0.05, false, 0.0, Vector3(1.0, 0.27, 0.48))
		var barra := PezziDelleImmagini.aggiungi(gira, bs)
		barra.rotation.y = deg_to_rad(-25.0)
	if parte == "spenta":
		_coda_di_gas(gira, caso, forma)
	if parte == "disco_spesso":
		# Le stelle vecchie del disco spesso: piu raccolte verso il centro del disco sottile, e alte tre volte tanto.
		# Solo nella sua voce: spente, centinaia di stelle scure coprirebbero le altre parti come polvere.
		var h := float(m["altezza_del_disco_spesso"]) * scala
		var stelle := []
		for i in 320:
			var p := punto_nel_disco(caso, float(m["scala_del_disco_spesso"]) * scala, RAGGIO_DEL_DISCO * 0.95, h)
			stelle.append([p, caso.randf_range(0.045, 0.075), C_STELLE_VECCHIE if caso.randf() < 0.6
				else C_STELLE_ARANCIO])
		PezziDelleImmagini.metti_le_stelle(gira, stelle)
	return radice


## I colori del disco sottile dal centro al bordo: il giallo delle stelle vecchie al centro, poi il bianco caldo della
## Galassia (F-COS-1368), che verso il bordo prende un po' dell'azzurro delle stelle giovani (F-COS-1362).
static func _colori_del_disco() -> Array:
	return [C_STELLE_VECCHIE, C_STELLE_VECCHIE.lerp(C_BIANCO_DELLA_GALASSIA, 0.6), C_BIANCO_DELLA_GALASSIA,
		C_BIANCO_DELLA_GALASSIA, C_BIANCO_DELLA_GALASSIA.lerp(C_STELLE_GIOVANI, 0.3),
		C_BIANCO_DELLA_GALASSIA.lerp(C_STELLE_GIOVANI, 0.5)]


## I bracci a spirale: "quanti" spirali logaritmiche dalla fine della barra al bordo, con l'angolo di avvolgimento
## dei dati, fatte di strisce azzurre di stelle giovani appena sopra il disco, con nodi azzurri e rosa, gli ammassi
## giovani e le nubi di idrogeno acceso (F-COS-1362). Spenti, i nodi non ci sono.
static func _bracci(st: SurfaceTool, stelle: Array, caso: RandomNumberGenerator, quanti: int, avvolgimento: float,
		accesi: bool, colore: Color) -> void:
	var k := tan(deg_to_rad(avvolgimento))
	var da := RAGGIO_DEL_DISCO * 0.2
	var a_fine := log(RAGGIO_DEL_DISCO * 0.97 / da) / k
	var passi := 60
	for b in quanti:
		var fase := TAU * b / quanti
		for i in passi:
			var t1 := a_fine * i / passi
			var t2 := a_fine * (i + 1) / passi
			var r1 := da * exp(k * t1)
			var r2 := da * exp(k * t2)
			var l1 := 0.05 + 0.06 * r1 / RAGGIO_DEL_DISCO
			var l2 := 0.05 + 0.06 * r2 / RAGGIO_DEL_DISCO
			var p1 := Vector3(cos(t1 + fase), 0, sin(t1 + fase))
			var p2 := Vector3(cos(t2 + fase), 0, sin(t2 + fase))
			var su := Vector3(0, 0.012, 0)
			st.set_color(colore.darkened(caso.randf_range(0.0, 0.18)))
			for v in [p1 * (r1 - l1), p1 * (r1 + l1), p2 * (r2 + l2), p1 * (r1 - l1), p2 * (r2 + l2), p2 * (r2 - l2)]:
				st.add_vertex(v + su)
			if accesi and caso.randf() < 0.45:
				var c := C_NUBI_ROSA if caso.randf() < 0.3 else C_STELLE_GIOVANI.lightened(0.15)
				var p := p1 * (r1 + caso.randf_range(-l1, l1)) + Vector3(0, 0.03, 0)
				stelle.append([p, caso.randf_range(0.05, 0.085), c])

## Una galassia piccola, per le voci che stanno attorno a lei: il disco piatto e il rigonfiamento giallo al centro.
## Spenta, ha i colori quasi della lastra: e solo il posto della voce.
static func galassia_piccola(padre: Node3D, raggio: float, spenta: bool) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var colori := _colori_del_disco()
	var centro := PezziDelleImmagini.toni(C_STELLE_VECCHIE)
	if spenta:
		colori = colori.map(func(c): return PezziDelleImmagini.spento(c))
		centro = centro.map(func(c): return PezziDelleImmagini.spento(c))
	_disco_piatto(st, raggio, colori, 9, maxf(0.012, raggio * 0.012))
	PezziDelleImmagini.sfera(st, Vector3.ZERO, raggio * 0.22, centro, 1, 17, 0.04, false, 0.0, Vector3(1.0, 0.55, 1.0))
	PezziDelleImmagini.aggiungi(padre, st)


## Un disco piatto a facce, anelli di spicchi, con un colore per anello dal centro al bordo e un piccolo rilievo,
## sempre lo stesso: il plastico. Al bordo una fascia alta "spessore", cosi si vede che e una lastra.
static func _disco_piatto(st: SurfaceTool, raggio: float, colori: Array, seme: int, spessore: float) -> void:
	var caso := RandomNumberGenerator.new()
	caso.seed = seme
	var anelli := colori.size()
	var spicchi := 36
	var rilievo := func(r: float, a: float) -> float:
		return spessore * 0.6 * sin(a * 3.0 + r * 4.0) * (r / raggio)
	for i in anelli:
		var r1 := raggio * float(i) / anelli
		var r2 := raggio * float(i + 1) / anelli
		for s in spicchi:
			var a := TAU * s / spicchi
			var b := TAU * (s + 1) / spicchi
			st.set_color((colori[i] as Color).darkened(caso.randf_range(0.0, 0.14)))
			var p1 := Vector3(cos(a) * r1, rilievo.call(r1, a), sin(a) * r1)
			var p2 := Vector3(cos(a) * r2, rilievo.call(r2, a), sin(a) * r2)
			var p3 := Vector3(cos(b) * r2, rilievo.call(r2, b), sin(b) * r2)
			var p4 := Vector3(cos(b) * r1, rilievo.call(r1, b), sin(b) * r1)
			for v in [p1, p2, p3, p1, p3, p4]:
				st.add_vertex(v)
	var bordo: Color = (colori[anelli - 1] as Color).darkened(0.35)
	for s in spicchi:
		var a := TAU * s / spicchi
		var b := TAU * (s + 1) / spicchi
		var pa := Vector3(cos(a) * raggio, rilievo.call(raggio, a), sin(a) * raggio)
		var pb := Vector3(cos(b) * raggio, rilievo.call(raggio, b), sin(b) * raggio)
		var giu := Vector3(0, -spessore, 0)
		st.set_color(bordo)
		for v in [pa, pb, pb + giu, pa, pb + giu, pa + giu]:
			st.add_vertex(v)


## Un punto a caso in un disco che si fa piu rado verso il bordo, come i dischi delle galassie (la densita cala come
## un esponenziale con la distanza "scala"), e sopra e sotto il piano fino a qualche volta "altezza". La somma di due
## numeri a caso esponenziali da proprio la distanza dal centro di un disco cosi.
static func punto_nel_disco(caso: RandomNumberGenerator, scala: float, fino: float, altezza: float) -> Vector3:
	var r := fino + 1.0
	while r > fino:
		r = -scala * log(caso.randf_range(0.0001, 1.0) * caso.randf_range(0.0001, 1.0))
	var t := caso.randf_range(0.0, TAU)
	var z := -altezza * log(caso.randf_range(0.0001, 1.0)) * (1.0 if caso.randf() < 0.5 else -1.0)
	return Vector3(r * cos(t), z, r * sin(t))


## La coda del disco spento (R-COS-104): il gas strappato dal gas caldo dell'ammasso resta dietro la galassia che corre,
## come la coda di una cometa, lunga quanto dice "coda_sul_disco" (MISURE_DELLA_RAGNATELA), con qualche stella azzurra
## nata nella coda, come nelle galassie medusa. Il gas ha il colore che "coda" sceglie: "rosa" e l'idrogeno acceso, come
## nelle immagini nella luce rossa dell'idrogeno; "azzurra" e il gas caldo dei raggi X, nei falsi colori dei telescopi.
static func _coda_di_gas(padre: Node3D, caso: RandomNumberGenerator, forma: Dictionary) -> void:
	var lunga := RAGGIO_DEL_DISCO * float(FormeDelleVoci.MISURE_DELLA_RAGNATELA["coda_sul_disco"])
	var colore := C_NUBI_ROSA if forma.get("coda", "rosa") == "rosa" else ColoriDegliOggetti.CODA_NEI_RAGGI_X
	var verso := Vector3(-1.0, 0.25, 0.6).normalized()
	var stelle := []
	for i in 360:
		var t := pow(caso.randf(), 0.8)
		var largo := RAGGIO_DEL_DISCO * (0.35 + 0.45 * t)
		var p := verso * (RAGGIO_DEL_DISCO * 0.4 + lunga * t) + Vector3(caso.randfn(0.0, largo * 0.35),
			caso.randfn(0.0, largo * 0.12), caso.randfn(0.0, largo * 0.35))
		stelle.append([p, caso.randf_range(0.03, 0.06) * (1.0 - 0.4 * t), colore.darkened(0.15 + 0.4 * t)])
	for i in 14:
		var p := verso * (RAGGIO_DEL_DISCO * 0.6 + lunga * caso.randf_range(0.1, 0.7)) + Vector3(caso.randfn(0.0, 0.15),
			caso.randfn(0.0, 0.06), caso.randfn(0.0, 0.15))
		stelle.append([p, 0.06, C_STELLE_GIOVANI.lightened(0.15)])
	PezziDelleImmagini.metti_le_stelle(padre, stelle)
