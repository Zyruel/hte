class_name PezziDelleImmagini
extends RefCounted
## I pezzi comuni delle immagini delle voci d'album (R-GEN-407), che servono a piu famiglie: la luce finta, il
## materiale, la sfera a facce piatte e lo spicchio tolto, il cono, le stelle di uno sciame, i toni di un colore.
## Ogni famiglia ha il suo file (vedi immagine_della_voce.gd); qui ci sono solo funzioni, senza nodi sullo schermo.

## Da dove arriva la luce finta: la stessa della stella, dall'alto, da sinistra e un po' da davanti.
const LUCE := Vector3(-0.5, 0.8, 0.45)
## Messo (set_meta) su un pezzo che per la sua regola esce dal riquadro (la scia di un raggio che entra da fuori,
## R-COS-801; la coda dell'eliosfera, R-COS-1372; la stella del Grumo di gas, R-COS-1436): l'inquadratura non lo conta, e
## il soggetto non si rimpicciolisce per farlo stare.
const PUO_USCIRE := "puo_uscire"

## Il carattere Morbido (R-COS-1675): le sfere lisce, con i vertici tutti alla stessa distanza dal centro,
## come la sfera dell'elemento nell'albero, invece che scabre. Lo accende ImmagineDellaVoce.modello solo mentre
## costruisce una voce di una famiglia Morbido, e lo rispegne subito: le altre famiglie restano come sono.
static var morbido := false


## Una mesh fatta da "st", messa dentro "padre".
static func aggiungi(padre: Node3D, st: SurfaceTool) -> MeshInstance3D:
	var pezzo := MeshInstance3D.new()
	pezzo.mesh = chiudi(st)
	padre.add_child(pezzo)
	return pezzo


## Un punto del riquadro: "x" verso destra e "y" verso l'alto sullo schermo, "dietro" lontano dalla camera.
static func sullo_schermo(x: float, y: float, dietro: float) -> Vector3:
	var alto := deg_to_rad(32.0)
	var lato := deg_to_rad(45.0)
	var verso := Vector3(sin(lato) * cos(alto), sin(alto), cos(lato) * cos(alto))
	var destra := Vector3(cos(lato), 0.0, -sin(lato))
	return destra * x + verso.cross(destra).normalized() * y - verso * dietro


## Le stelle di uno sciame, ognuna [posto, misura, colore]: una MultiMesh per colore, cioe la stessa pallina a facce
## ripetuta in tanti posti, con una sola chiamata di disegno per colore anche per centinaia di stelle (F-GEN-139).
static func metti_le_stelle(padre: Node3D, stelle: Array) -> void:
	var per_colore := {}
	for s in stelle:
		var chiave: String = (s[2] as Color).to_html()
		if not per_colore.has(chiave):
			per_colore[chiave] = []
		per_colore[chiave].append(s)
	for chiave in per_colore:
		var gruppo: Array = per_colore[chiave]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		sfera(st, Vector3.ZERO, 1.0, toni(gruppo[0][2]), 1, 11, 0.06)
		_ripeti(padre, chiudi(st), gruppo, 1.0)


## Il bordo di palline il cui colore sul fondo si legge poco, come quelle della materia oscura: dietro a ognuna una
## pallina un poco piu grande, "di_quanto" volte, del colore del bordo, di cui si disegnano solo le facce che guardano
## dall'altra parte: di lei si vede un filo attorno alla pallina.
static func metti_il_bordo(padre: Node3D, palline: Array, colore: Color, di_quanto: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	sfera(st, Vector3.ZERO, 1.0, [colore], 1, 11, 0.06)
	var mesh := chiudi(st)
	(mesh.surface_get_material(0) as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_FRONT
	_ripeti(padre, mesh, palline, di_quanto)


## La stessa forma in tanti posti, ognuno con la sua misura, in una sola chiamata di disegno.
static func _ripeti(padre: Node3D, mesh: Mesh, palline: Array, di_quanto: float) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = palline.size()
	for i in palline.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * float(palline[i][1]) * di_quanto),
			palline[i][0]))
	var istanze := MultiMeshInstance3D.new()
	istanze.multimesh = mm
	padre.add_child(istanze)


## Sei toni di un colore, dal lato in ombra a quello in piena luce, come le tavolozze scritte a mano: il colore
## dato e il tono delle facce in piena luce.
static func toni(colore: Color) -> Array:
	return [colore.darkened(0.62), colore.darkened(0.46), colore.darkened(0.28), colore, colore.lightened(0.2),
		colore.lightened(0.42)]


## Il colore di una parte spenta, che dice solo dov'e la voce: quasi quello della lastra della scheda, appena
## tinto del suo. Una parte spenta non sta mai davanti a una accesa, se no sembrerebbe sporco.
static func spento(colore: Color) -> Color:
	return colore.lerp(Stile.C_PANNELLO, 0.72)


## Una direzione a caso, con tutte le direzioni ugualmente probabili.
static func direzione(caso: RandomNumberGenerator) -> Vector3:
	var z := caso.randf_range(-1.0, 1.0)
	var t := caso.randf_range(0.0, TAU)
	var s := sqrt(1.0 - z * z)
	return Vector3(s * cos(t), z, s * sin(t))

## Il materiale di tutte le forme: niente luce, il colore e quello scritto nei vertici, come nella stella.
static func chiudi(st: SurfaceTool) -> ArrayMesh:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(m)
	return st.commit()


## Il tono della faccia: quanto guarda la luce, di serie la luce finta; i pianeti vicini alla stella hanno la sua.
static func colore_della_faccia(normale: Vector3, colori: Array, luce_da: Vector3 = LUCE) -> Color:
	var luce := clampf(normale.dot(luce_da.normalized()) * 0.5 + 0.5, 0.0, 0.999)
	return colori[int(luce * colori.size())]


## Una sfera a facce piatte: un icosaedro diviso "volte" volte, con i vertici spostati un po' a caso (il
## "plastico"). Con "spicchio" mancano le facce che guardano la camera (x e z positivi); "giro" fa girare la sfera
## attorno all'asse verticale prima di togliere lo spicchio, che cosi resta davanti. "assi" la stira in un
## ellissoide (la barra, le bolle, i grumi della nube).
static func sfera(st: SurfaceTool, centro: Vector3, raggio: float, colori: Array, volte: int, seme: int,
		scarto: float, spicchio: bool = false, giro: float = 0.0, assi: Vector3 = Vector3.ONE) -> void:
	# Nel Morbido si toglie anche la faccia con il mezzo proprio sul piano del taglio (la soglia appena sotto lo zero):
	# nella sfera liscia ce ne sono, a cavallo del taglio, e lo coprirebbero. Fuori dal Morbido la soglia resta zero, e
	# le immagini di prima non cambiano.
	var soglia := -0.0001 if morbido else 0.0
	for f in facce_della_sfera(raggio, volte, seme, scarto, giro, assi):
		if spicchio and f[3].x > soglia and f[3].z > soglia:
			continue
		st.set_color(colore_della_faccia(f[4], colori))
		for v in [f[0], f[1], f[2]]:
			st.add_vertex(v + centro)


## Il solido di partenza di tutte le sfere a facce in 3D, quello della nube, delle immagini, dell'albero e del prologo:
## un icosaedro con ogni faccia divisa in quattro "volte" volte. Ritorna [punti, facce], nuovi a ogni chiamata: i punti
## sono ancora da portare sulla sfera, ogni faccia ha i tre indici dei suoi punti nell'ordine del disegno.
static func icosaedro(volte: int) -> Array:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var punti := [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var facce := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9],
		[5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6],
		[3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	# Ogni triangolo si divide in quattro con i punti a meta dei lati. Il dizionario tiene il punto di meta di ogni lato,
	# cosi due facce vicine usano lo stesso.
	for _v in volte:
		var meta := {}
		var nuove := []
		for f in facce:
			var m := []
			for l in [[f[0], f[1]], [f[1], f[2]], [f[2], f[0]]]:
				var chiave := "%d-%d" % [mini(l[0], l[1]), maxi(l[0], l[1])]
				if not meta.has(chiave):
					meta[chiave] = punti.size()
					punti.append((punti[l[0]] + punti[l[1]]) / 2.0)
				m.append(meta[chiave])
			nuove += [[f[0], m[0], m[2]], [f[1], m[1], m[0]], [f[2], m[2], m[1]], [m[0], m[1], m[2]]]
		facce = nuove
	return [punti, facce]


## Le facce di una sfera a facce piatte, ognuna [a, b, c, mezzo, normale], con i vertici nell'ordine del disegno.
static func facce_della_sfera(raggio: float, volte: int, seme: int, scarto: float, giro: float = 0.0,
		assi: Vector3 = Vector3.ONE) -> Array:
	var solido := icosaedro(volte)
	var punti: Array = solido[0]
	var facce: Array = solido[1]
	if morbido:
		scarto = 0.0
	var caso := RandomNumberGenerator.new()
	caso.seed = seme
	for i in punti.size():
		punti[i] = (punti[i].normalized() * raggio * caso.randf_range(1.0 - scarto, 1.0 + scarto) * assi).rotated(
			Vector3.UP, giro)
	var tutte := []
	for f in facce:
		var a: Vector3 = punti[f[0]]
		var b: Vector3 = punti[f[2]]
		var c: Vector3 = punti[f[1]]
		var mezzo := (a + b + c) / 3.0
		var normale := (b - a).cross(c - a).normalized()
		if normale.dot(mezzo) < 0.0:
			normale = -normale
		tutte.append([a, b, c, mezzo, normale])
	return tutte


## Le due facce piane dello spicchio tolto, come nella stella in sezione (R-COS-776): mezzi dischi nel piano x-y
## (z = 0, x positivo) e nel piano z-y (x = 0, z positivo). Dentro la materia del corpo, al bordo un anello sottile
## della pelle. La faccia di sinistra guarda la luce finta ed e piu chiara, come nella stella.
static func taglio(st: SurfaceTool, raggio: float, dentro: Array, pelle: Array) -> void:
	var pezzi := 12
	var bordo := 0.93
	for faccia in [[Vector3(1, 0, 0), 2], [Vector3(0, 0, 1), 4]]:
		var verso: Vector3 = faccia[0]
		var tono: int = faccia[1]
		for i in pezzi:
			var a := -PI / 2.0 + PI * i / pezzi
			var b := -PI / 2.0 + PI * (i + 1) / pezzi
			var pa := verso * cos(a) + Vector3.UP * sin(a)
			var pb := verso * cos(b) + Vector3.UP * sin(b)
			st.set_color(dentro[tono])
			for v in [Vector3.ZERO, pa * raggio * bordo, pb * raggio * bordo]:
				st.add_vertex(v)
			st.set_color(pelle[tono])
			for v in [pa * raggio * bordo, pa * raggio * 0.99, pb * raggio * 0.99, pa * raggio * bordo, pb * raggio * 0.99,
					pb * raggio * bordo]:
				st.add_vertex(v)


## Da dove guarda la camera: lo stesso verso di sullo_schermo, dal centro del riquadro verso la camera.
static func verso_la_camera() -> Vector3:
	return Vector3(sin(deg_to_rad(45.0)) * cos(deg_to_rad(32.0)), sin(deg_to_rad(32.0)),
		cos(deg_to_rad(45.0)) * cos(deg_to_rad(32.0)))


## Una linea sottile per i punti dati, larga "largo": una striscia di triangoli girata verso la camera, cosi si vede
## sempre della stessa larghezza (le linee del campo della magnetar, le orbite storte).
static func linea(st: SurfaceTool, punti: Array, largo: float, colore: Color) -> void:
	var camera := verso_la_camera()
	st.set_color(colore)
	for i in punti.size() - 1:
		var a: Vector3 = punti[i]
		var b: Vector3 = punti[i + 1]
		var di_lato := (b - a).cross(camera).normalized() * largo * 0.5
		for v in [a - di_lato, a + di_lato, b + di_lato, a - di_lato, b + di_lato, b - di_lato]:
			st.add_vertex(v)


## Un disco pieno girato verso la camera, di raggio "r", con il centro in "centro" e "dietro" lontano dalla camera:
## un alone di luce, fatto di dischi uno sull'altro.
static func disco_verso_la_camera(st: SurfaceTool, centro: Vector3, r: float, dietro: float, colore: Color) -> void:
	st.set_color(colore)
	var pezzi := 36
	var su := sullo_schermo(0.0, 1.0, 0.0)
	var destra := sullo_schermo(1.0, 0.0, 0.0)
	var indietro := sullo_schermo(0.0, 0.0, dietro)
	for i in pezzi:
		var a := TAU * i / pezzi
		var b := TAU * (i + 1) / pezzi
		for v in [Vector3.ZERO, (destra * cos(a) + su * sin(a)) * r, (destra * cos(b) + su * sin(b)) * r]:
			st.add_vertex(centro + v + indietro)


## Un cono a facce piatte, dalla punta "da" alla base "a", largo "apertura" alla base: un fascio di luce.
static func cono(st: SurfaceTool, da: Vector3, a: Vector3, apertura: float, colore: Color) -> void:
	var asse := (a - da).normalized()
	var u := asse.cross(Vector3(0, 0, 1)).normalized()
	if u.length() < 0.1:
		u = asse.cross(Vector3(1, 0, 0)).normalized()
	var w := asse.cross(u)
	var spicchi := 10
	for s in spicchi:
		var p := a + (u * cos(TAU * s / spicchi) + w * sin(TAU * s / spicchi)) * apertura
		var q := a + (u * cos(TAU * (s + 1) / spicchi) + w * sin(TAU * (s + 1) / spicchi)) * apertura
		var luce := 0.75 + 0.25 * cos(TAU * (s + 0.5) / spicchi)
		st.set_color(Color(colore.r * luce, colore.g * luce, colore.b * luce))
		for v in [da, p, q]:
			st.add_vertex(v)
