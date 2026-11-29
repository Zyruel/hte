class_name ScenaDelPrologo
extends Control
## La scena di un passo del prologo (R-GEN-425): poligoni piatti con la luce da un lato, come la stella
## (R-GEN-334), disegnati in 2D con _draw. Le sfere sono un icosaedro diviso una volta, girato e proiettato a mano:
## le facce che guardano la camera si colorano con la luce, come quelle della nube in 3D.
##
## La scena va avanti con la barra del passo: "avanzamento" va da 0 a 1 e lo sceglie prologo_a_schermo.gd.
## Si ridisegna a scatti, 15 passi al secondo, come la nube dell'innesco (R-COS-1296): "tempo" cresce a passi.
## Nel passo 5 la nube vera e quella 3D della stella (stella.gd), che principale.gd mette sotto questa scena:
## qui c'e solo la nebbia che le va incontro.

## Il passo di cui si disegna la scena, da 0 a 5.
var passo := 0:
	set(nuovo):
		passo = nuovo
		queue_redraw()
## Quanto e andata avanti la scena del passo, da 0 a 1.
var avanzamento := 0.0:
	set(nuovo):
		if not is_equal_approx(nuovo, avanzamento):
			avanzamento = nuovo
			queue_redraw()
## I secondi della scena, a passi di 1/15: muovono le cose che girano e rimbalzano.
var tempo := 0.0:
	set(nuovo):
		tempo = nuovo
		queue_redraw()

## La luce da un lato, come nella scena della stella (stella.gd).
const LUCE := Vector3(-0.5, 0.8, 0.45)
## I colori: la nube e la stella dalla scena 3D, i nuclei come nella sezione della stella e nelle voci.
const COLORE_DEL_PROTONE := Color("#b8402a")
const OMBRA_DEL_PROTONE := Color("#7a2416")
const COLORE_DEL_NEUTRONE := Color("#a9b4cc")
const OMBRA_DEL_NEUTRONE := Color("#5f6a86")
const COLORE_DELL_ELETTRONE := Color("#9fd8ff")
const OMBRA_DELL_ELETTRONE := Color("#3b6fa0")
const COLORE_DELLA_LUCE := Color("#ffd27a")
const COLORE_DEL_TRATTEGGIO := Color(0.553, 0.608, 0.741, 0.4)

## L'icosaedro diviso una volta: 42 vertici e 80 facce, sulla sfera di raggio 1. Si fa una volta sola.
static var _vertici: Array[Vector3] = []
static var _facce: Array[PackedInt32Array] = []
## Ogni vertice spostato un poco verso fuori o verso dentro, sempre uguale: i bozzi della nube.
static var _bozzi: PackedFloat32Array = PackedFloat32Array()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _vertici.is_empty():
		_costruisci_l_icosfera()


static func _costruisci_l_icosfera() -> void:
	var t := (1.0 + sqrt(5.0)) / 2.0
	for p in [[-1, t, 0], [1, t, 0], [-1, -t, 0], [1, -t, 0], [0, -1, t], [0, 1, t], [0, -1, -t], [0, 1, -t],
			[t, 0, -1], [t, 0, 1], [-t, 0, -1], [-t, 0, 1]]:
		_vertici.append(Vector3(p[0], p[1], p[2]).normalized())
	var facce := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2],
		[10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11],
		[6, 2, 10], [8, 6, 7], [9, 8, 1]]
	# Ogni faccia si divide in quattro: un vertice nuovo a meta di ogni lato, riportato sulla sfera. Il
	# dizionario tiene il vertice di meta di ogni lato, cosi due facce vicine lo usano tutte e due.
	var meta := {}
	var mezzo := func(a: int, b: int) -> int:
		var chiave := Vector2i(mini(a, b), maxi(a, b))
		if not meta.has(chiave):
			meta[chiave] = _vertici.size()
			_vertici.append(((_vertici[a] + _vertici[b]) / 2.0).normalized())
		return meta[chiave]
	for f in facce:
		var ab: int = mezzo.call(f[0], f[1])
		var bc: int = mezzo.call(f[1], f[2])
		var ca: int = mezzo.call(f[2], f[0])
		for nuova in [[f[0], ab, ca], [f[1], bc, ab], [f[2], ca, bc], [ab, bc, ca]]:
			_facce.append(PackedInt32Array(nuova))
	for i in _vertici.size():
		_bozzi.append(1.0 + 0.12 * sin(i * 12.9898) * sin(i * 78.233))


## Un numero tra 0 e 1, sempre lo stesso per lo stesso i: tiene ferme le posizioni delle particelle.
static func caso(i: float) -> float:
	var s := sin(i * 127.1 + 311.7) * 43758.5453
	return s - floor(s)


static func _colore(lista: Array, x: float) -> Color:
	var i := clampi(int(round(x * (lista.size() - 1))), 0, lista.size() - 1)
	return lista[i]


func _draw() -> void:
	var centro := Vector2(size.x / 2.0, size.y * Stile.CENTRO_DELLA_SCENA_DEL_PROLOGO)
	# Sul telefono, in verticale, conta la larghezza; in una finestra larga, come il browser del PC, l'altezza: la
	# scena resta nella meta alta, sopra il testo.
	var raggio := minf(size.x, size.y * 0.5) * Stile.RAGGIO_DELLA_SCENA_DEL_PROLOGO
	match passo:
		0: _il_prima(centro, raggio)
		1: _inflazione(centro, raggio)
		2: _big_bang_caldo(centro, raggio)
		3: _primi_tre_minuti(centro, raggio)
		4: _trecentottantamila_anni(centro, raggio)
		_: _la_nube(centro, raggio)


## Passo 0: il contorno tratteggiato di una sfera che non si riempie, come uno strato chiuso dell'album: la
## domanda aperta, non il niente (R-GEN-033).
func _il_prima(centro: Vector2, raggio: float) -> void:
	var r := raggio * 0.55
	var angolo := tempo * 0.15
	var punti := _vertici.map(func(v: Vector3) -> Vector2:
		var x := v.x * cos(angolo) + v.z * sin(angolo)
		return centro + Vector2(x, -v.y) * r)
	for i in _facce.size():
		if i % 3 != 0:
			continue
		var f := _facce[i]
		for k in 3:
			draw_dashed_line(punti[f[k]], punti[f[(k + 1) % 3]], COLORE_DEL_TRATTEGGIO, 2.0, 8.0)


## Passo 1: un piano a triangoli visto a 3/4 che si allarga, con le increspature che si stirano.
func _inflazione(centro: Vector2, raggio: float) -> void:
	var quanto := 0.15 + 2.2 * avanzamento
	var lati := 9
	var punto := func(i: int, j: int) -> Vector2:
		var u := (i - lati / 2.0) / lati * quanto
		var v := (j - lati / 2.0) / lati * quanto
		var onda := 0.06 * sin(i * 1.7 + j * 2.3 + tempo) * (1.0 - avanzamento * 0.5)
		return centro + Vector2((u - v) * raggio * 0.9, (u + v) * raggio * 0.45 - onda * raggio)
	for i in lati:
		for j in lati:
			var a: Vector2 = punto.call(i, j)
			var b: Vector2 = punto.call(i + 1, j)
			var c: Vector2 = punto.call(i, j + 1)
			var d: Vector2 = punto.call(i + 1, j + 1)
			var luce := 0.35 + 0.25 * caso(i * 31 + j)
			draw_colored_polygon(PackedVector2Array([a, b, d]), _colore(Stella.COLORI_DELLA_NUBE, luce))
			draw_colored_polygon(PackedVector2Array([a, d, c]), _colore(Stella.COLORI_DELLA_NUBE, luce + 0.15))


## Passo 2: una palla caldissima piena di particelle, che si allarga e si fa piu rossa raffreddandosi.
func _big_bang_caldo(centro: Vector2, raggio: float) -> void:
	var r := raggio * (0.45 + 0.35 * avanzamento)
	var colori := Stella.COLORI_DELLA_STELLA.slice(0, Stella.COLORI_DELLA_STELLA.size() - int(round(avanzamento * 0.45 * 3.0)))
	_sfera(centro, r, tempo * 0.3, colori, 0.05)
	for i in 60:
		var angolo := caso(i) * TAU + tempo * (0.4 + caso(i + 9))
		var distanza := r * (0.3 + 0.9 * caso(i + 3)) * (1.0 + 0.2 * sin(tempo + i))
		var dove := centro + Vector2(cos(angolo), sin(angolo) * 0.8) * distanza
		pallina(dove, 5.0, Color("#fff1b8") if i % 2 else Color("#ffd27a"), Color("#e0562b"))


## Passo 3: protoni e neutroni che si legano in nuclei di elio, accanto a protoni rimasti soli, qualche deuterio e
## un litio. Licenza di R-GEN-425: i deuteri e il litio sono molti piu di quelli veri, e i protoni soli meno.
func _primi_tre_minuti(centro: Vector2, raggio: float) -> void:
	# Le particelle di ogni nucleo: 4 per l'elio-4, 2 per il deuterio, 7 per il litio-7, 1 per un protone solo.
	var nuclei := []
	for i in 12:
		nuclei.append(4)
	for i in 3:
		nuclei.append(2)
	nuclei.append(7)
	for i in 22:
		nuclei.append(1)
	for i in nuclei.size():
		var casa := centro + Vector2((caso(i) - 0.5) * raggio * 2.0, (caso(i + 40) - 0.5) * raggio * 1.7)
		var quante: int = nuclei[i]
		# I nuclei si legano a tempi diversi, mentre la barra si riempie.
		var unione := clampf(avanzamento * 1.6 - caso(i + 5) * 0.6, 0.0, 1.0)
		for k in quante:
			var angolo := float(k) / quante * TAU + i + tempo * 0.6 * (1.0 - unione)
			var sparso := (40.0 * (1.0 - unione) + 9.0) if quante > 1 else 0.0
			var dove := casa + Vector2(cos(angolo), sin(angolo)) * sparso
			if quante == 1:
				dove += Vector2(sin(tempo * 0.7 + i), cos(tempo * 0.5 + i)) * 10.0
			# Nel litio-7 tre protoni e quattro neutroni; negli altri un protone e un neutrone a turno.
			var protone := k < 3 if quante == 7 else k % 2 == 0
			pallina(dove, 9.0, COLORE_DEL_PROTONE if protone else COLORE_DEL_NEUTRONE,
				OMBRA_DEL_PROTONE if protone else OMBRA_DEL_NEUTRONE)


## Passo 4: la luce rimbalza tra gli elettroni liberi; poi gli atomi si formano e la luce parte dritta. Resta la
## nebbia buia.
func _trecentottantamila_anni(centro: Vector2, raggio: float) -> void:
	var libera := minf(1.0, avanzamento * 1.4)
	for i in 70:
		var dove := centro + Vector2((caso(i) - 0.5) * raggio * 2.4, (caso(i + 70) - 0.5) * raggio * 2.6)
		_esagono(dove, 30.0 + 24.0 * caso(i + 3), _colore(Stella.COLORI_DELLA_NUBE, 0.1 + 0.2 * caso(i)))
	for i in 24:
		var casa := centro + Vector2((caso(i + 200) - 0.5) * raggio * 2.0, (caso(i + 300) - 0.5) * raggio * 2.0)
		if libera < 1.0:
			var a := tempo * 2.0 + i * 1.3
			pallina(casa + Vector2(cos(a * 3.0), sin(a * 2.0)) * 10.0, 4.5, COLORE_DELL_ELETTRONE, OMBRA_DELL_ELETTRONE)
		var zig := (1.0 - libera) * 18.0
		var lungo := 18.0 + libera * 110.0
		var corsa := fmod(tempo * 70.0 * (0.5 + libera) + i * 37.0, 220.0)
		var luce := COLORE_DELLA_LUCE
		luce.a = 0.9 - 0.5 * libera
		draw_line(casa + Vector2(corsa, sin(i) * zig), casa + Vector2(corsa + lungo, -sin(i + corsa) * zig), luce, 3.0)


## Passo 5: la nebbia che si raccoglie, dove era piu densa, nella nube dell'innesco. La nube e quella 3D della
## stella, sotto: qui la nebbia le va incontro e svanisce arrivando.
func _la_nube(centro: Vector2, raggio: float) -> void:
	var raccolta := minf(1.0, avanzamento * 1.2)
	for i in 40:
		var angolo := caso(i) * TAU
		var distanza := raggio * (0.7 + 0.8 * caso(i + 9)) * (1.0 - 0.75 * raccolta)
		var colore := _colore(Stella.COLORI_DELLA_NUBE, 0.2 + 0.2 * caso(i))
		colore.a = 1.0 - 0.8 * raccolta
		_esagono(centro + Vector2(cos(angolo), sin(angolo) * 0.8) * distanza, (22.0 + 18.0 * caso(i + 2)) * (1.0 - 0.5 * raccolta), colore)


## Una sfera a poligoni piatti: le facce che guardano la camera, dalla piu lontana alla piu vicina, con il colore
## della lista scelto dalla luce. "bozzi" sposta i vertici come la nube (0 e una sfera liscia).
func _sfera(centro: Vector2, r: float, angolo: float, colori: Array, bozzi: float) -> void:
	var inclinazione := 0.35
	var girati: Array[Vector3] = []
	for i in _vertici.size():
		var v := _vertici[i] * (1.0 + (_bozzi[i] - 1.0) * bozzi / 0.12)
		v = Vector3(v.x * cos(angolo) + v.z * sin(angolo), v.y, -v.x * sin(angolo) + v.z * cos(angolo))
		v = Vector3(v.x, v.y * cos(inclinazione) - v.z * sin(inclinazione), v.y * sin(inclinazione) + v.z * cos(inclinazione))
		girati.append(v)
	var luce := LUCE.normalized()
	var davanti := []
	for f in _facce:
		var a := girati[f[0]]
		var b := girati[f[1]]
		var c := girati[f[2]]
		var normale := (b - a).cross(c - a).normalized()
		if normale.z > 0.0:
			davanti.append([(a.z + b.z + c.z) / 3.0, f, maxf(0.0, normale.dot(luce))])
	davanti.sort_custom(func(x, y): return x[0] < y[0])
	for d in davanti:
		var f: PackedInt32Array = d[1]
		var punti := PackedVector2Array()
		for i in f:
			punti.append(centro + Vector2(girati[i].x, -girati[i].y) * r)
		draw_colored_polygon(punti, _colore(colori, 0.15 + 0.85 * d[2]))


## Una pallina del Plastico: un esagono in ombra e, poco sopra, uno piu piccolo in luce.
func pallina(dove: Vector2, r: float, chiaro: Color, scuro: Color) -> void:
	_esagono(dove + Vector2(0.0, r * 0.12), r, scuro)
	_esagono(dove - Vector2(r * 0.08, r * 0.06), r * 0.82, chiaro)


func _esagono(dove: Vector2, r: float, colore: Color) -> void:
	var punti := PackedVector2Array()
	for i in 6:
		var a := PI / 6.0 + i * PI / 3.0
		punti.append(dove + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(punti, colore)
