class_name CorrentiDellaDiscesa
extends Node2D
## I filoni della discesa (prompt 138, R-COS-1933, R-COS-1934): le correnti di materia dei legami lunghi, con i grani
## chiari che scorrono. Stanno sopra il fondale e sotto le gallerie, i nodi e i nomi di AlberoDisegnato, in punti della
## discesa. Ogni filone e un nodo suo: il letto scuro e il corpo si disegnano una volta, i grani li muove uno shader su
## un nastro lungo la strada, e un filone fuori dallo schermo e nascosto, cosi non costa niente.
## Con le animazioni ridotte (R-COS-1936) i grani stanno fermi, disegnati insieme al corpo.

const SHADER := preload("res://vista/correnti_della_discesa.gdshader")
## I trattini dei grani di un filone, pieno e vuoto a turno, per i filoni pari e dispari.
const GRANI := [[8.0, 36.0, 2.0, 42.0], [2.0, 20.0, 10.0, 56.0]]

var _albero: AlberoDisegnato
var _filoni: Array[Filone] = []


## Un filone solo.
class Filone extends Node2D:
	var punti: PackedVector2Array
	var lunga := 0.0
	var spesso := 0.0
	var colore: Color
	var disegno: Array
	var riquadro: Rect2
	var grani := MeshInstance2D.new()
	var materiale := ShaderMaterial.new()
	## C'e nella mappa (il nodo di partenza e aperto), e il nodo d'arrivo e aperto.
	var esiste := false
	var giunto := false
	var fermi := false
	## Quanta parte della strada si vede, da 0 a 1: meno di 1 solo mentre un passaggio lo disegna.
	var parte := 1.0

	func _draw() -> void:
		var strada := LegamiDellaDiscesa.taglia(punti, parte)
		if strada.size() < 2:
			return
		draw_polyline(strada, Stile.C_CAVITA_DELL_ALBERO, spesso + 12.0, true)
		draw_polyline(strada, colore if giunto else colore.lerp(Stile.C_CAVITA_DELL_ALBERO, 0.5), spesso, true)
		if fermi:
			draw_multiline(LegamiDellaDiscesa.trattini(strada, disegno), colore_dei_grani(), larghezza_dei_grani())

	func colore_dei_grani() -> Color:
		return Color.WHITE if giunto else colore

	func larghezza_dei_grani() -> float:
		return maxf(3.2, spesso * 0.42)


func _init(albero: AlberoDisegnato) -> void:
	_albero = albero
	var i := 0
	for f in FormaDellAlbero.filoni():
		var filone := Filone.new()
		filone.punti = f["punti"]
		filone.spesso = f["spessore"]
		filone.colore = f["colore"]
		filone.disegno = GRANI[i % 2]
		filone.lunga = lunghezza(filone.punti)
		filone.riquadro = riquadro_di(filone.punti).grow(filone.spesso + 12.0)
		filone.materiale.shader = SHADER
		var d: Array = filone.disegno
		filone.materiale.set_shader_parameter("disegno", Vector4(d[0], d[1], d[2], d[3]))
		filone.materiale.set_shader_parameter("mezza_larghezza", filone.larghezza_dei_grani() / 2.0)
		filone.grani.mesh = nastro(filone.punti, filone.larghezza_dei_grani() / 2.0 + 1.0)
		filone.grani.material = filone.materiale
		filone.add_child(filone.grani)
		filone.visible = false
		add_child(filone)
		_filoni.append(filone)
		i += 1


## Mette ogni filone come la partita: c'e da quando il nodo di partenza e aperto (e, per l'uranio, il capitolo 4), ed e
## attenuato finche il nodo d'arrivo e chiuso. Si ridisegna solo cio che cambia.
func aggiorna() -> void:
	var a := _albero.partita.albero
	var fermi := RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)
	var dati := FormaDellAlbero.filoni()
	for i in _filoni.size():
		var f: Dictionary = dati[i]
		var filone := _filoni[i]
		var esiste: bool = f["da"] in _albero.visibili and AlberoDegliElementi.aperto(a, f["da"]) \
			and (f["poi"] == "" or AlberoDegliElementi.aperto(a, f["poi"]))
		var giunto := AlberoDegliElementi.aperto(a, f["a"])
		var parte := _albero.parte_del_filone(i)
		if giunto != filone.giunto or fermi != filone.fermi or parte != filone.parte or esiste != filone.esiste:
			filone.queue_redraw()
		filone.esiste = esiste
		filone.giunto = giunto
		filone.fermi = fermi
		filone.parte = parte
		filone.grani.visible = not fermi
		filone.materiale.set_shader_parameter("colore", filone.colore_dei_grani())
		filone.materiale.set_shader_parameter("fino", filone.lunga * parte)
	_nascondi_i_lontani()


var _in_vista := Rect2()


## Quali filoni si vedono: quelli che ci sono e toccano il rettangolo della discesa che e a schermo.
func in_vista(rettangolo: Rect2) -> void:
	_in_vista = rettangolo
	_nascondi_i_lontani()


func _nascondi_i_lontani() -> void:
	for filone in _filoni:
		filone.visible = filone.esiste and (not _in_vista.has_area() or _in_vista.intersects(filone.riquadro))


## Quanti filoni si vedono adesso, per le prove.
func a_schermo() -> int:
	return _filoni.filter(func(f): return f.visible).size()


static func lunghezza(punti: PackedVector2Array) -> float:
	var lunga := 0.0
	for i in range(1, punti.size()):
		lunga += punti[i - 1].distance_to(punti[i])
	return lunga


static func riquadro_di(punti: PackedVector2Array) -> Rect2:
	var r := Rect2(punti[0], Vector2.ZERO)
	for p in punti:
		r = r.expand(p)
	return r


## Un nastro largo 2 "mezza" lungo una linea spezzata, per lo shader dei grani: ogni vertice sa quanta strada c'e
## dall'inizio (UV.x) e quanto e lontano dall'asse (UV.y). In Godot le UV sono due numeri che ogni vertice porta con se,
## e la scheda grafica li calcola per ogni punto in mezzo.
static func nastro(punti: PackedVector2Array, mezza: float) -> ArrayMesh:
	var strada := PackedVector2Array([punti[0]])
	for p in punti:
		if p.distance_to(strada[-1]) > 0.01:
			strada.append(p)
	var vertici := PackedVector2Array()
	var uv := PackedVector2Array()
	var fatta := 0.0
	for i in strada.size():
		var verso := Vector2.ZERO
		if i > 0:
			verso += (strada[i] - strada[i - 1]).normalized()
			fatta += strada[i].distance_to(strada[i - 1])
		if i + 1 < strada.size():
			verso += (strada[i + 1] - strada[i]).normalized()
		var lato := verso.normalized().orthogonal() * mezza
		vertici.append(strada[i] + lato)
		uv.append(Vector2(fatta, mezza))
		vertici.append(strada[i] - lato)
		uv.append(Vector2(fatta, -mezza))
	var indici := PackedInt32Array()
	for i in strada.size() - 1:
		var k := i * 2
		indici.append_array(PackedInt32Array([k, k + 1, k + 2, k + 1, k + 3, k + 2]))
	var dati := []
	dati.resize(Mesh.ARRAY_MAX)
	dati[Mesh.ARRAY_VERTEX] = vertici
	dati[Mesh.ARRAY_TEX_UV] = uv
	dati[Mesh.ARRAY_INDEX] = indici
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dati)
	return m
