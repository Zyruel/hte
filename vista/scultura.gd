class_name Scultura
extends RefCounted
## Gli attrezzi con cui si modellano le immagini delle voci (R-GEN-407): i solidi a facce piccole, dal colore che cambia da
## una zona all'altra, e il gas, fatto di veli morbidi e di grani finissimi. Il gas non ha mai facce: le facce sono dei
## solidi. Le misure sono quelle del disegno: x a destra, y in su, z verso chi guarda, e la cornice va da -1,3 a 1,3.
## Il caso e fisso, dal seme: la stessa voce viene sempre uguale.

const CORNICE := 1.3
const DEL_SOLIDO := preload("res://vista/scultura.gdshader")
const DEL_GAS := preload("res://vista/polvere.gdshader")
const DEL_SOLIDO_IN_MOTO := preload("res://vista/scultura_in_moto.gdshader")
const DEL_GAS_IN_MOTO := preload("res://vista/polvere_in_moto.gdshader")
## La luce delle immagini, da sinistra in alto e da davanti: la stessa dello shader.
const LUCE := Vector3(-0.4723, 0.6011, 0.6441)
## Le parti della cornice in cui il gas scrive le sue misure.
const PARTI := 138.0

## Le zolle gia spezzate, per finezza e irregolarita: sono uguali per ogni corpo.
static var _zolle := {}
static var _rumore: FastNoiseLite
static var _materiale_del_solido: ShaderMaterial
static var _materiale_del_gas: ShaderMaterial

## Le facce raccolte, tre punti e tre colori ognuna.
var punti := PackedVector3Array()
var colori := PackedColorArray()
var caso := RandomNumberGenerator.new()
## Per ogni punto raccolto, il centro del suo sasso e un numero a caso, se il pezzo e fatto di tanti sassi sciolti: a riposo
## non servono, e il moto li muove uno per uno (moto_dei_solidi.gdshaderinc).
var centri := PackedVector2Array()
var altri_centri := PackedVector2Array()


func _init(seme := 5) -> void:
	caso.seed = seme


## Un numero a caso tra 0 e 1, e uno raccolto attorno allo zero.
func a_caso() -> float:
	return caso.randf()


func raccolto() -> float:
	return (caso.randf() + caso.randf() + caso.randf() + caso.randf() - 2.0) * 0.95


## Una direzione a caso, tutte ugualmente probabili.
func direzione() -> Vector3:
	return PezziDelleImmagini.direzione(caso)


## Una faccia: il colore, quanto e piu chiara o piu scura, e quanto brilla da sola.
func faccia(a: Vector3, b: Vector3, c: Vector3, colore: Color, luce := 1.0, brilla := 0.0) -> void:
	var k := pow(luce, 1.0 / 2.2)
	var tinta := Color(minf(colore.r * k, 1.0), minf(colore.g * k, 1.0), minf(colore.b * k, 1.0), brilla)
	punti.append_array([a, b, c])
	colori.append_array([tinta, tinta, tinta])


## Chiude le facce raccolte in un pezzo dentro "padre", e ricomincia da capo per il prossimo.
func in_un_pezzo(padre: Node3D) -> MeshInstance3D:
	var dati := []
	dati.resize(Mesh.ARRAY_MAX)
	dati[Mesh.ARRAY_VERTEX] = punti
	dati[Mesh.ARRAY_COLOR] = colori
	if centri.size() == punti.size():
		dati[Mesh.ARRAY_TEX_UV] = centri
		dati[Mesh.ARRAY_TEX_UV2] = altri_centri
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dati)
	mesh.surface_set_material(0, materiale_del_solido())
	var pezzo := MeshInstance3D.new()
	pezzo.mesh = mesh
	padre.add_child(pezzo)
	punti = PackedVector3Array()
	colori = PackedColorArray()
	centri = PackedVector2Array()
	altri_centri = PackedVector2Array()
	return pezzo


## Un sasso sciolto: un solido piccolo a otto facce, che il moto puo spostare da solo.
func sasso(p: Vector3, r: float, colore: Color) -> void:
	var x := Vector3(r * (0.7 + 0.6 * a_caso()), 0.0, 0.0)
	var y := Vector3(0.0, r * (0.7 + 0.6 * a_caso()), 0.0)
	var z := Vector3(0.0, 0.0, r)
	var sorte := fposmod(sin(p.dot(Vector3(127.1, 311.7, 74.7))) * 43758.5, 1.0)
	for f in [[x, y, z], [y, -x, z], [-x, -y, z], [-y, x, z], [y, x, -z], [-x, y, -z], [-y, -x, -z], [x, -y, -z]]:
		faccia(p + f[0], p + f[1], p + f[2], colore, 0.8 + 0.4 * a_caso(), 0.15)
		for _k in 3:
			centri.append(Vector2(p.x, p.y))
			altri_centri.append(Vector2(p.z, sorte))


static func materiale_del_solido() -> ShaderMaterial:
	if _materiale_del_solido == null:
		_materiale_del_solido = ShaderMaterial.new()
		_materiale_del_solido.shader = DEL_SOLIDO
	return _materiale_del_solido


## Il rumore a macchie tra 0 e 1 in un punto: due misure, una sopra l'altra. "altrove" ne prende un altro pezzo.
static func macchie(p: Vector3, fitto: float, altrove := 0.0) -> float:
	if _rumore == null:
		_rumore = FastNoiseLite.new()
		_rumore.noise_type = FastNoiseLite.TYPE_VALUE
		_rumore.fractal_type = FastNoiseLite.FRACTAL_NONE
		_rumore.frequency = 1.0
	var spinta := Vector3(altrove + 50.0, altrove * 1.7 + 50.0, 50.0 - altrove)
	var altra := spinta + Vector3(9.0, 15.3, -9.0)
	return 0.5 + 0.325 * _rumore.get_noise_3dv(p * fitto + spinta) + 0.175 * _rumore.get_noise_3dv(p * fitto * 2.1 + altra)


## Quanto un punto e lontano da una cresta del rumore: 0 sulla cresta. Fa i filamenti e le crepe.
static func cresta(p: Vector3, fitto: float, altrove := 0.0) -> float:
	return absf(macchie(p, fitto, altrove) - 0.5) * 2.0


## Un colore tra due, mescolati come si mescola la luce.
static func tra(a: Color, b: Color, quanto: float) -> Color:
	return a.srgb_to_linear().lerp(b.srgb_to_linear(), clampf(quanto, 0.0, 1.0)).linear_to_srgb()


## Il colore a "quanto" lungo una fila di colori.
static func lungo(fila: Array, quanto: float) -> Color:
	var t := clampf(quanto, 0.0, 0.9999) * (fila.size() - 1)
	return tra(fila[int(t)], fila[int(t) + 1], t - int(t))


## Le zolle di una sfera di raggio 1: triangoli irregolari come sulla pelle della stella, tre punti ognuno. "finezza" e in
## quante parti si divide ogni lato dell'icosaedro, "storte" di quanto i punti si spostano.
static func zolle(finezza: int, storte := 0.35) -> PackedVector3Array:
	var chiave := "%d %.2f" % [finezza, storte]
	if _zolle.has(chiave):
		return _zolle[chiave]
	var solido := PezziDelleImmagini.icosaedro(0)
	var fatte := PackedVector3Array()
	var di_quanto := 1.05 / finezza * storte
	for f: Array in solido[1]:
		var a: Vector3 = solido[0][f[0]].normalized()
		var b: Vector3 = solido[0][f[1]].normalized()
		var c: Vector3 = solido[0][f[2]].normalized()
		var righe := []
		for i in finezza + 1:
			var riga := PackedVector3Array()
			for j in finezza - i + 1:
				var p := (a + (b - a) * (float(i) / finezza) + (c - a) * (float(j) / finezza)).normalized()
				riga.append((p + _storto(p) * di_quanto).normalized())
			righe.append(riga)
		for i in finezza:
			for j in finezza - i:
				fatte.append_array([righe[i][j], righe[i + 1][j], righe[i][j + 1]])
				if j < finezza - i - 1:
					fatte.append_array([righe[i + 1][j], righe[i + 1][j + 1], righe[i][j + 1]])
	_zolle[chiave] = fatte
	return fatte


## Di quanto si sposta un punto della sfera: lo stesso per tutte le zolle che lo toccano.
static func _storto(p: Vector3) -> Vector3:
	var q := (p * 500.0).round() / 50.0
	return Vector3(fposmod(sin(q.x * 127.1 + q.y * 311.7 + q.z * 74.7) * 43758.5, 1.0),
		fposmod(sin(q.x * 269.5 + q.y * 183.3 + q.z * 246.1) * 23421.6, 1.0),
		fposmod(sin(q.x * 113.5 + q.y * 271.9 + q.z * 124.6) * 35412.9, 1.0)) - Vector3.ONE * 0.5


## Un corpo intero. "colore" e un Color o una funzione che lo da per ogni direzione; "alto" una funzione che da quanto la
## superficie si alza o si abbassa.
func corpo(padre: Node3D, raggio: float, colore: Variant, brilla := 0.12, finezza := 6, storte := 0.35,
		alto := Callable()) -> MeshInstance3D:
	var z := zolle(finezza, storte)
	var tinta: Color = Color.WHITE if colore is Callable else colore
	for i in range(0, z.size(), 3):
		if colore is Callable:
			tinta = colore.call((z[i] + z[i + 1] + z[i + 2]).normalized())
		var posti := [z[i] * raggio, z[i + 1] * raggio, z[i + 2] * raggio]
		if alto.is_valid():
			for k in 3:
				posti[k] *= float(alto.call(z[i + k]))
		faccia(posti[0], posti[1], posti[2], tinta, 0.86 + 0.28 * a_caso(), brilla)
	return in_un_pezzo(padre)


## Un giro di punti attorno all'asse z.
static func giro(raggio: float, z: float, quanti: int, girato := 0.0) -> PackedVector3Array:
	var p := PackedVector3Array()
	for i in quanti:
		var a := (i + girato) / quanti * TAU
		p.append(Vector3(raggio * cos(a), raggio * sin(a), z))
	return p


## La striscia tra due giri. "tinta" riceve il mezzo della faccia, se e una funzione.
func cuci(prima: PackedVector3Array, dopo: PackedVector3Array, tinta: Variant, brilla: float, cambia := 0.15) -> void:
	var n := prima.size()
	for i in n:
		var j := (i + 1) % n
		for f in [[prima[i], dopo[i], dopo[j]], [prima[i], dopo[j], prima[j]]]:
			var colore: Color = tinta.call((f[0] + f[1] + f[2]) / 3.0) if tinta is Callable else tinta
			faccia(f[0], f[1], f[2], colore, 1.0 - cambia + 2.0 * cambia * a_caso(), brilla)


## Un anello piatto e sottile.
func anello(padre: Node3D, dentro: float, fuori: float, tinta: Variant, quanti := 44, brilla := 0.7) -> MeshInstance3D:
	cuci(giro(dentro, 0.0, quanti), giro(fuori, 0.0, quanti, 0.5), tinta, brilla)
	return in_un_pezzo(padre)


## Un tubo lungo i punti dati: "largo" e "tinta" sono funzioni di quanto si e andati avanti, da 0 a 1.
func tubo(padre: Node3D, lungo_i: PackedVector3Array, largo: Callable, tinta: Callable, pezzi := 26, lati := 5,
		brilla := 0.45) -> MeshInstance3D:
	var lato := Vector3.ZERO
	var prima := PackedVector3Array()
	for i in pezzi + 1:
		var t := float(i) / pezzi
		var qui := sulla_curva(lungo_i, t)
		var avanti := (sulla_curva(lungo_i, minf(t + 0.01, 1.0)) - sulla_curva(lungo_i, maxf(t - 0.01, 0.0))).normalized()
		if i == 0:
			lato = avanti.cross(Vector3(0.3, 0.2, 1.0)).normalized()
		lato = (lato - avanti * lato.dot(avanti)).normalized()
		var altro := avanti.cross(lato)
		var bordo := PackedVector3Array()
		for k in lati:
			var a := (k + (i % 2) / 2.0) / lati * TAU
			bordo.append(qui + (lato * cos(a) + altro * sin(a)) * float(largo.call(t)) * (0.88 + 0.24 * a_caso()))
		if i > 0:
			cuci(prima, bordo, tinta.call(t), brilla)
		prima = bordo
	return in_un_pezzo(padre)


## Il punto a "t" (da 0 a 1) di una curva morbida che passa per tutti i punti.
static func sulla_curva(p: PackedVector3Array, t: float) -> Vector3:
	var x := t * (p.size() - 1)
	var i := mini(int(x), p.size() - 2)
	return p[i].cubic_interpolate(p[i + 1], p[maxi(i - 1, 0)], p[mini(i + 2, p.size() - 1)], x - i)


## Un getto lungo l'asse z, che si apre; "a_lancia" si richiude in punta.
func getto(padre: Node3D, fin_dove: float, largo: float, da_vicino: Color, da_lontano: Color, da := 0.15,
		a_lancia := false) -> MeshInstance3D:
	var prima := PackedVector3Array()
	for i in 7:
		var t := i / 6.0
		var forma := pow(t, 1.15) * (sin(minf(1.0, t * 1.02) * PI * 0.93 + 0.12) * 1.3 if a_lancia else 1.0)
		var bordo := giro(0.035 + largo * forma, da + (fin_dove - da) * t, 9, (i % 2) / 2.0)
		if i > 0:
			cuci(prima, bordo, tra(da_vicino, da_lontano, t), 0.62)
		prima = bordo
	cuci(prima, giro(0.0, fin_dove * (1.05 if a_lancia else 0.9), 9), da_lontano if a_lancia else da_vicino, 0.62)
	return in_un_pezzo(padre)


## Un nodo vuoto dentro "padre", girato e spostato: prima attorno a z, poi a y, poi a x.
static func nodo(padre: Node3D, dove := Vector3.ZERO, giri := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.transform = Transform3D(Basis(Vector3.RIGHT, giri.x) * Basis(Vector3.UP, giri.y) * Basis(Vector3.BACK, giri.z), dove)
	padre.add_child(n)
	return n


## Un nodo con il suo nome: una parte che il moto della voce puo muovere (moti_delle_voci.gd).
static func parte(nome: String, padre: Node3D, dove := Vector3.ZERO, giri := Vector3.ZERO) -> Node3D:
	var n := nodo(padre, dove, giri)
	n.name = nome
	return n


## Il nodo di cio che sta lungo un asse storto: l'asse z del suo dentro va in alto, inclinato.
static func asse(padre: Node3D, x := -1.25, z := -0.55) -> Node3D:
	var n := Node3D.new()
	n.transform.basis = Basis(Vector3.BACK, z) * Basis(Vector3.RIGHT, x)
	padre.add_child(n)
	return n


## Il colore di un ciuffo nato lungo una strada: nell'alfa, che non si vede, il numero della strada e quanto e avanti.
static func sulla_strada(colore: Color, quale: int, t: float) -> Color:
	return Color(colore, quale + clampf(t, 0.0, 0.99))


## Il gas: "ciuffi" e un elenco di [posto, raggio, colore, verso] (il verso e un angolo, o null se non ce l'ha). "grani"
## quanti ne ha ogni ciuffo, "veli" quanti; "sparsi" quanto si allargano, "stirati" quanto di piu nel loro verso; "velo"
## quanto si vedono i veli e "gonfio" quanto sono grandi.
func gas(padre: Node3D, ciuffi: Array, grani := 28, veli := 3, sparsi := 2.0, stirati := 1.0, velo := 0.14,
		gonfio := 6.0) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = _ciuffo(grani, veli, gonfio)
	mm.instance_count = ciuffi.size()
	var forza := velo * 1.5 / sqrt(maxf(veli, 1.0))
	for i in ciuffi.size():
		var c: Array = ciuffi[i]
		var r: float = c[1]
		var a: float = c[3] if c[3] != null else a_caso() * PI
		var largo := r * sparsi / PARTI * (1.0 if caso.randf() < 0.5 else -1.0)
		var alto := r * sparsi / PARTI * (1.0 if caso.randf() < 0.5 else -1.0)
		var fondo := r / PARTI
		mm.set_instance_transform(i, Transform3D(Vector3(cos(a), sin(a), 0.0) * largo * stirati,
			Vector3(-sin(a), cos(a), 0.0) * alto, Vector3(0.0, 0.0, fondo), c[0]))
		mm.set_instance_color(i, c[2])
		mm.set_instance_custom_data(i, Color(r, a_caso(), forza, fondo))
	var pezzo := MultiMeshInstance3D.new()
	pezzo.multimesh = mm
	pezzo.material_override = _del_gas()
	padre.add_child(pezzo)
	return pezzo


static func _del_gas() -> ShaderMaterial:
	if _materiale_del_gas == null:
		_materiale_del_gas = ShaderMaterial.new()
		_materiale_del_gas.shader = DEL_GAS
	return _materiale_del_gas


## I punti di un ciuffo, prima i veli e poi i grani, sparsi attorno al suo centro.
func _ciuffo(grani: int, veli: int, gonfio: float) -> ArrayMesh:
	var dove := PackedVector3Array()
	var misure := PackedVector2Array()
	var che := PackedVector2Array()
	for j in grani + veli:
		var e_un_velo := j < veli
		dove.append(Vector3(raccolto(), raccolto(), raccolto()) * (0.62 if e_un_velo else 1.0))
		if e_un_velo:
			misure.append(Vector2(gonfio * (0.45 + 0.75 * a_caso()), 0.2 + 1.5 * pow(a_caso(), 1.8)))
			che.append(Vector2(1.0, 1.0))
		else:
			misure.append(Vector2(0.95 * (0.55 + 1.5 * pow(a_caso(), 4.0)), 0.8 * (0.25 + 0.75 * pow(a_caso(), 1.5))))
			che.append(Vector2(0.0, 0.8 + 0.55 * a_caso()))
	var dati := []
	dati.resize(Mesh.ARRAY_MAX)
	dati[Mesh.ARRAY_VERTEX] = dove
	dati[Mesh.ARRAY_TEX_UV] = misure
	dati[Mesh.ARRAY_TEX_UV2] = che
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, dati)
	return mesh


## Un disco di gas nel piano z = 0, dal colore di dentro a quello di fuori. "fuori_dal_piano" da quanto si alza a ogni
## raggio, "avvolto" quanto le sue zone vuote girano a spirale.
func disco_di_gas(padre: Node3D, dentro: float, fuori: float, fila: Array, quanti := 900, velo := 0.2, avvolto := 0.5,
		spesso := 0.015, fuori_dal_piano := Callable()) -> void:
	var veli := []
	var grani := []
	while veli.size() < quanti:
		_nel_disco(veli, dentro, fuori, 0.0, 2.6, fila, avvolto, spesso, fuori_dal_piano)
	while grani.size() < 2600:
		_nel_disco(grani, dentro, fuori, 0.012, 1.0, fila, avvolto, spesso, fuori_dal_piano)
	gas(padre, veli, 0, 3, 1.4, 2.6, velo)
	gas(padre, grani, 7, 0, 3.4, 1.6, 0.0)


func _nel_disco(ciuffi: Array, dentro: float, fuori: float, sfumato: float, raggio: float, fila: Array, avvolto: float,
		spesso: float, fuori_dal_piano: Callable) -> void:
	var q := dentro + (fuori - dentro) * sqrt(a_caso()) * (0.97 + 0.03 * a_caso()) + sfumato * raccolto()
	var a := a_caso() * TAU
	var x := q * cos(a)
	var y := q * sin(a)
	if macchie(Vector3(q * 7.0 + atan2(y, x) * avvolto, 1.0, 2.0), 1.6, 3.0) <= 0.26 + 0.2 * a_caso():
		return
	var z := spesso * raccolto() + (float(fuori_dal_piano.call(q)) if fuori_dal_piano.is_valid() else 0.0)
	ciuffi.append([Vector3(x, y, z), raggio, lungo(fila, (q - dentro) / (fuori - dentro) + 0.14 * (a_caso() - 0.5)),
		a + PI / 2.0])


## Il nodo in cui si modella, messo davanti alla camera delle immagini: "gira" e la parte che gira al tocco. Restituisce
## [radice, gira].
static func piano(grande := 1.0) -> Array:
	var radice := Node3D.new()
	var destra := PezziDelleImmagini.sullo_schermo(1.0, 0.0, 0.0)
	var su := PezziDelleImmagini.sullo_schermo(0.0, 1.0, 0.0)
	var quanto := ImmagineDellaVoce.RAGGIO_DELLA_CORNICE / CORNICE * grande
	radice.transform.basis = Basis(destra * quanto, su * quanto, PezziDelleImmagini.verso_la_camera() * quanto)
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	return [radice, gira]
