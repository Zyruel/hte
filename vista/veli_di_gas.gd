class_name VeliDiGas
extends RefCounted
## Il gas e le polveri del gioco: nuvole morbide con sopra grani finissimi, mai facce, che sono dei solidi. Una nuvola e
## un quadrato con una casella della trama (immagini/veli.png, la fa tools/hte_veli.py) tinto del suo colore. Costa due
## triangoli, e sta nello stesso comando dei solidi disegnati prima e dopo: chi non ha trama usa la casella piena.

const TRAMA := preload("res://immagini/veli.png")
## Le caselle della trama, per riga e per colonna: le prime sei sono nuvole, poi un grano, l'ultima e piena.
const COLONNE := 4
const RIGHE := 2
const NUVOLE := 6
const GRANO := 6
const PIENO := Vector2(0.875, 0.75)
## Quanto il quadrato e piu grande del raggio che si chiede: la nuvola svanisce prima del bordo.
const QUANTO_SBORDA := 1.35
## Quanto la nuvola e piu chiara dalla parte della luce, a sinistra in alto, e piu scura dall'altra.
const PIU_CHIARA := 0.22
const PIU_SCURA := 0.18
const ANGOLI: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
const VERSO_LA_LUCE := Vector2(-0.63, -0.78)
const TRIANGOLI: Array[int] = [0, 1, 2, 0, 2, 3]


## Aggiunge una nuvola centrata in "dove": "forma" porta il quadrato da -1 a 1 alla sua misura e al suo giro.
static func aggiungi(dove: Vector2, forma: Transform2D, colore: Color, seme: int, punti: PackedVector2Array,
		colori: PackedColorArray, trama: PackedVector2Array) -> void:
	_casella(posmod(seme, NUVOLE), dove, forma, colore, punti, colori, trama)


## Aggiunge un grano solo, tondo e morbido, di quel raggio.
static func aggiungi_un_grano(dove: Vector2, raggio: float, colore: Color, punti: PackedVector2Array,
		colori: PackedColorArray, trama: PackedVector2Array) -> void:
	_casella(GRANO, dove, Transform2D(Vector2(raggio, 0.0), Vector2(0.0, raggio), Vector2.ZERO), colore, punti, colori,
		trama)


static func _casella(casella: int, dove: Vector2, forma: Transform2D, colore: Color, punti: PackedVector2Array,
		colori: PackedColorArray, trama: PackedVector2Array) -> void:
	for i in TRIANGOLI:
		var posto := forma.basis_xform(ANGOLI[i])
		var luce := posto.normalized().dot(VERSO_LA_LUCE)
		var tinta := colore.lightened(luce * PIU_CHIARA) if luce > 0.0 else colore.darkened(-luce * PIU_SCURA)
		tinta.a = colore.a
		punti.append(dove + posto)
		colori.append(tinta)
		trama.append(nella_trama(casella, ANGOLI[i]))


## Il posto nella trama di un angolo di una casella.
static func nella_trama(casella: int, angolo: Vector2) -> Vector2:
	return (Vector2(casella % COLONNE, casella / COLONNE) + (angolo * 0.99 + Vector2.ONE) / 2.0) / Vector2(COLONNE, RIGHE)


## Manda i triangoli raccolti alla scheda grafica, in un comando solo.
static func manda(tela: CanvasItem, punti: PackedVector2Array, colori: PackedColorArray, trama: PackedVector2Array) -> void:
	RenderingServer.canvas_item_add_triangle_array(tela.get_canvas_item(), PackedInt32Array(range(punti.size())), punti,
		colori, trama, PackedInt32Array(), PackedFloat32Array(), TRAMA.get_rid())
