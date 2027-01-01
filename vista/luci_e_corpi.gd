class_name LuciECorpi
extends RefCounted
## Le luci e i corpi che tornano in piu scene disegnate in due dimensioni: l'alone, il lampo a raggi, e la sfera a facce.
## Le facce sono solo dei solidi: una luce e sempre morbida, senza bordo.

## Il raggio a cui si fa una sfera: a schermo la porta alla sua misura la scala di chi la disegna.
const RAGGIO_DI_UNA_SFERA := 100.0
## I raggi di un lampo: quanti, quanto sono larghi alla base in parti della lunghezza, e quanto girano mentre si allungano.
const RAGGI := 64
const LARGO_UN_RAGGIO := 0.012
const GIRO_DEI_RAGGI := 0.25
const LUCE_CALDA := ColoriDegliOggetti.LUCE_DI_UN_LAMPO
const ORO_DEI_RAGGI := ColoriDegliOggetti.STRATO_DI_OSSIGENO

static var _luce: GradientTexture2D
static var _sfere := {}


## Quanto e passato, da 0 a 1, tra "a" e "b".
static func tra(k: float, a: float, b: float) -> float:
	return clampf((k - a) / (b - a), 0.0, 1.0)


## Parte in fretta e rallenta (in inglese "ease out").
static func rallenta(k: float) -> float:
	return 1.0 - pow(1.0 - k, 3.0)


## Una luce tonda che svanisce verso il bordo.
static func alone(tela: CanvasItem, dove: Vector2, raggio: float, colore: Color) -> void:
	if _luce == null:
		_luce = GradientTexture2D.new()
		_luce.fill = GradientTexture2D.FILL_RADIAL
		_luce.fill_from = Vector2(0.5, 0.5)
		_luce.fill_to = Vector2(1.0, 0.5)
		_luce.width = 128
		_luce.height = 128
		_luce.gradient = Gradient.new()
		_luce.gradient.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
		_luce.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.7), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0)])
	tela.draw_texture_rect(_luce, Rect2(dove - Vector2.ONE * raggio, Vector2.ONE * raggio * 2.0), false, colore)


## Il lampo di un'esplosione: raggi sottili e appuntiti che escono dal centro e poi si ritirano, con il suo alone. "k" va
## da 0 a 1; fuori non c'e niente da disegnare.
static func raggi(tela: CanvasItem, dove: Vector2, lungo: float, k: float, vicino := LUCE_CALDA, lontano := ORO_DEI_RAGGI,
		quanti := RAGGI) -> void:
	if k <= 0.0 or k >= 1.0:
		return
	var forza := sin(PI * sqrt(k)) * 1.1
	alone(tela, dove, lungo * 0.62 * forza, Color(vicino, 0.8 * minf(1.0, forza)))
	var punti := PackedVector2Array()
	var colori := PackedColorArray()
	for i in quanti:
		var a := (i + PezziDelFondale.caso(i) * 0.6) / quanti * TAU + k * GIRO_DEI_RAGGI
		var verso := Vector2.from_angle(a)
		var fin_dove := lungo * (0.55 + 0.55 * PezziDelFondale.caso(i + 31)) * forza
		var base := dove + verso * fin_dove * 0.01
		var lato := verso.orthogonal() * maxf(1.0, lungo * LARGO_UN_RAGGIO * forza)
		punti.append_array([base + lato, base - lato, dove + verso * fin_dove])
		colori.append_array([vicino, vicino, lontano])
	RenderingServer.canvas_item_add_triangle_array(tela.get_canvas_item(), PackedInt32Array(range(punti.size())), punti,
		colori)
	alone(tela, dove, lungo * 0.2 * forza, Color.WHITE)


## Una sfera a facce, come i corpi solidi di tutto il gioco. Di ogni colore se ne fa una sola, e la si riusa.
static func sfera(tela: CanvasItem, dove: Vector2, raggio: float, colore: Color, giro := 0.0) -> void:
	if not _sfere.has(colore):
		_sfere[colore] = corpo(colore)
	tela.draw_mesh(_sfere[colore], null, Transform2D(giro, Vector2.ONE * raggio / RAGGIO_DI_UNA_SFERA, 0.0, dove))


## La forma di un corpo tondo a facce, di raggio RAGGIO_DI_UNA_SFERA: il colore e uno, o una funzione della direzione.
static func corpo(colore: Variant, finezza := 3, brilla := 0.3) -> ArrayMesh:
	var t := PezziDelFondale.Tavolozza.new()
	t.scala = 1.0
	FacceASchermo.new(t).corpo(Vector2.ZERO, RAGGIO_DI_UNA_SFERA, colore, finezza, brilla)
	return t.forma()
