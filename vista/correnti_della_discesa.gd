class_name CorrentiDellaDiscesa
extends Node2D
## I filoni della discesa dell'albero (R-COS-1934): le scie di polvere dei legami lunghi, che scorrono dal nodo di partenza a
## quello d'arrivo, e la polvere da cui comincia ogni filo che se ne stacca (R-COS-2459). Stanno sopra il fondale e sotto i
## legami e i nodi di AlberoDisegnato, in punti della discesa. Ogni filone e un nastro suo lungo la strada, che lo shader riempie di polvere; fuori dallo schermo e nascosto, cosi non costa
## niente. Con le animazioni ridotte (R-COS-1936) la polvere sta ferma.

const SHADER := preload("res://vista/correnti_della_discesa.gdshader")
## Quanto e larga la polvere da ogni lato, in spessori del filone.
const LARGHEZZA := 1.25
const VELOCITA := 34.0
## Quanto e larga la polvere di una diramazione dove e ormai filo, da ogni lato.
const MEZZA_NEL_FILO := 9.0
## Quanto si vede un filone che non e ancora arrivato: il suo nodo d'arrivo e chiuso.
const NON_ANCORA_ARRIVATO := 0.4

var _albero: AlberoDisegnato
var _filoni: Array[Filone] = []
## {id del nodo: la polvere da cui comincia il suo filo}.
var _diramazioni := {}


## Un nastro di polvere: un filone, o l'inizio di un filo staccato.
class Filone extends MeshInstance2D:
	## Quanta strada fa: la sua, e con la coda di chi lo ospita.
	var lunga := 0.0
	var con_la_coda := 0.0
	## Il riquadro di quello che si vede adesso, e i due tra cui si sceglie.
	var riquadro: Rect2
	var riquadro_suo: Rect2
	var riquadro_con_la_coda: Rect2
	## Per una diramazione: quanto e lungo il filo che comincia con lei, e da quale filone esce.
	var di_tutto_il_filo := 0.0
	var della_scia := -1
	var materiale := ShaderMaterial.new()
	## C'e nella mappa: il nodo di partenza del filone e aperto (e, per una diramazione, il suo nodo si vede).
	var esiste := false


func _init(albero: AlberoDisegnato) -> void:
	_albero = albero
	for f in FormaDellAlbero.filoni():
		var mezza: float = f["spessore"] * LARGHEZZA
		var tutta: PackedVector2Array = f["punti"] + f["coda"]
		var filone := _nuovo(nastro(tutta, mezza), mezza)
		filone.lunga = lunghezza(f["punti"])
		filone.con_la_coda = lunghezza(tutta)
		filone.riquadro_suo = riquadro_di(f["punti"]).grow(mezza)
		filone.riquadro_con_la_coda = riquadro_di(tutta).grow(mezza)
		_filoni.append(filone)
	_crea_le_diramazioni()


## Vero se un filone c'e: il suo nodo di partenza si vede ed e aperto (e, per l'uranio, il capitolo 4).
static func c_e(f: Dictionary, albero: AlberoDisegnato) -> bool:
	var a := albero.partita.albero
	return f["da"] in albero.visibili and AlberoDegliElementi.aperto(a, f["da"]) \
		and (f["poi"] == "" or AlberoDegliElementi.aperto(a, f["poi"]))


## Mette ogni filone come la partita: c'e da quando il nodo di partenza e aperto, ed e attenuato finche il nodo d'arrivo e
## chiuso. Chi confluisce in un altro percorre anche la sua coda finche l'altro non c'e.
func aggiorna() -> void:
	var a := _albero.partita.albero
	var velocita := 0.0 if RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE) else VELOCITA
	var dati := FormaDellAlbero.filoni()
	for i in _filoni.size():
		var f: Dictionary = dati[i]
		var filone := _filoni[i]
		filone.esiste = c_e(f, _albero)
		filone.materiale.set_shader_parameter("colore",
			Color(f["colore"], 1.0 if AlberoDegliElementi.aperto(a, f["a"]) else NON_ANCORA_ARRIVATO))
		filone.materiale.set_shader_parameter("velocita", velocita)
		var ospitato: bool = f["ospite"] >= 0 and c_e(dati[f["ospite"]], _albero)
		filone.riquadro = filone.riquadro_suo if ospitato else filone.riquadro_con_la_coda
		filone.materiale.set_shader_parameter("fino",
			(filone.lunga if ospitato else filone.con_la_coda) * _albero.parte_del_filone(i))
	for id: String in _diramazioni:
		var polvere: Filone = _diramazioni[id]
		var scia: Dictionary = dati[polvere.della_scia]
		polvere.esiste = id in _albero.visibili and c_e(scia, _albero)
		polvere.materiale.set_shader_parameter("colore",
			Color(scia["colore"], 1.0 if _albero.acceso(id) else NON_ANCORA_ARRIVATO))
		polvere.materiale.set_shader_parameter("velocita", velocita)
	ridisegna(_diramazioni.keys())
	_nascondi_i_lontani()


var _in_vista := Rect2()


## Quanta se ne vede mentre il filo cresce, per i nodi che si stanno animando.
func ridisegna(ids: Array) -> void:
	for id: String in ids:
		if _diramazioni.has(id):
			var polvere: Filone = _diramazioni[id]
			polvere.materiale.set_shader_parameter("fino",
				minf(polvere.lunga, polvere.di_tutto_il_filo * _albero.parte_della_linea(id)))


## La polvere sopra l'inizio di ogni filo che si stacca: parte larga come la scia e si stringe dentro il filo.
func _crea_le_diramazioni() -> void:
	for id: String in FormaDellAlbero.STACCHI:
		var i := FormaDellAlbero.filone_dello_stacco(id)
		var strada := LegamiDellaDiscesa.strada_del_filo(id)
		var di_tutto := lunghezza(strada)
		var pezzo := LegamiDellaDiscesa.taglia(strada, LegamiDellaDiscesa.quanto_sfuma(id) / di_tutto)
		var mezza: float = FormaDellAlbero.filoni()[i]["spessore"] * LARGHEZZA
		var polvere := _nuovo(nastro(pezzo, mezza, MEZZA_NEL_FILO), mezza)
		polvere.lunga = lunghezza(pezzo)
		polvere.di_tutto_il_filo = di_tutto
		polvere.della_scia = i
		polvere.riquadro = riquadro_di(pezzo).grow(mezza)
		polvere.materiale.set_shader_parameter("muore_da", polvere.lunga * 0.65)
		polvere.materiale.set_shader_parameter("muore_a", polvere.lunga)
		_diramazioni[id] = polvere


## Un nastro di polvere nella mappa, ancora nascosto.
func _nuovo(mesh: ArrayMesh, mezza: float) -> Filone:
	var filone := Filone.new()
	filone.materiale.shader = SHADER
	filone.materiale.set_shader_parameter("mezza_larghezza", mezza)
	filone.material = filone.materiale
	filone.mesh = mesh
	filone.visible = false
	add_child(filone)
	return filone


## Quali filoni si vedono: quelli che ci sono e toccano il rettangolo della discesa che e a schermo.
func in_vista(rettangolo: Rect2) -> void:
	_in_vista = rettangolo
	_nascondi_i_lontani()


func _nascondi_i_lontani() -> void:
	for filone: Filone in _filoni + _diramazioni.values():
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


## Un nastro largo 2 "mezza" lungo una linea spezzata, per lo shader della polvere: ogni vertice sa quanta strada c'e
## dall'inizio (UV.x) e quanto e lontano dall'asse (UV.y). In Godot le UV sono due numeri che ogni vertice porta con se,
## e la scheda grafica li calcola per ogni punto in mezzo.
static func nastro(punti: PackedVector2Array, mezza: float, mezza_in_fondo := -1.0) -> ArrayMesh:
	var strada := PackedVector2Array([punti[0]])
	for p in punti:
		if p.distance_to(strada[-1]) > 0.01:
			strada.append(p)
	var vertici := PackedVector2Array()
	var uv := PackedVector2Array()
	var fatta := 0.0
	var di_tutta := lunghezza(strada)
	for i in strada.size():
		var verso := Vector2.ZERO
		if i > 0:
			verso += (strada[i] - strada[i - 1]).normalized()
			fatta += strada[i].distance_to(strada[i - 1])
		if i + 1 < strada.size():
			verso += (strada[i + 1] - strada[i]).normalized()
		# Se si stringe, la UV resta quella: la polvere si addensa invece di essere tagliata.
		var larga := mezza if mezza_in_fondo < 0.0 else lerpf(mezza, mezza_in_fondo, fatta / di_tutta)
		var lato := verso.normalized().orthogonal() * larga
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
