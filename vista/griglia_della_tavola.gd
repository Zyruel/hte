class_name GrigliaDellaTavola
extends Control
## La Tavola disegnata come un campo di pietre (R-COS-2355, R-COS-2356): una pietra per elemento in ordine di protoni,
## nove per riga, a colonne sfalsate, del colore della strada da cui l'elemento viene. Sta tutta in uno schermo. Chi manca
## e chi e chiuso ha una pietra spenta. Lo stato di ogni pietra lo dice la logica (Tavola.caselle); qui si disegna
## soltanto. A ogni pietra corrisponde un bottone senza disegno, che e il suo bersaglio.

## Mandato dal tocco di una pietra.
signal toccata(elemento: String)

## Le misure del disegno, su uno schermo largo 720.
const PER_RIGA := 9
const PRIMA := Vector2(64.0, 74.0)
const PASSO := Vector2(74.0, 83.0)
const SFALSATA := 20.0
const LARGA := 86.0
const LARGA_CHIUSA := 80.0
const ALTA := 0.94
const MARGINE_IN_FONDO := 8.0
## Il giro attorno alla pietra scelta, in parti della sua misura, e quanto e spesso.
const GIRO := [Vector2(-0.27, -0.56), Vector2(0.27, -0.56), Vector2(0.57, 0.0), Vector2(0.27, 0.56), Vector2(-0.27, 0.56),
	Vector2(-0.57, 0.0)]
const GRANDE_IL_GIRO := Vector2(92.0, 86.0)
const SPESSORE_DEL_GIRO := 6.0

var _caselle: Array = []
var _scelto := 0
## Cio che il disegno mostrava l'ultima volta: si ridisegna solo se cambia.
var _firma := ""
var _bottoni: Array = []
var _anello := Control.new()
var _in_fondo := TestoConTasselli.nuovo("dal 95 in poi, altri mondi", "TestoPiccolo")


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom_minimum_size.y = altezza()
	for c: Dictionary in Tavola.D.FILA:
		var b := Button.new()
		Stile.senza_lastra(b)
		b.pressed.connect(func(): toccata.emit(c["elemento"]))
		add_child(b)
		_bottoni.append(b)
	_in_fondo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_in_fondo)
	_anello.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_anello.draw.connect(_disegna_l_anello)
	add_child(_anello)
	resized.connect(_disponi)


## Dove sta il centro della pietra numero i (da 0) in una griglia larga cosi.
static func posizione(i: int, larghezza: float) -> Vector2:
	var colonna := i % PER_RIGA
	return Vector2((PRIMA.x + colonna * PASSO.x) * larghezza / 720.0,
		PRIMA.y + (i / PER_RIGA) * PASSO.y + (SFALSATA if colonna % 2 else -SFALSATA))


static func altezza() -> float:
	return PRIMA.y + ((Tavola.D.FILA.size() - 1) / PER_RIGA) * PASSO.y + SFALSATA + LARGA * ALTA / 2.0 + MARGINE_IN_FONDO


## Le pietre di adesso (Tavola.caselle).
func mostra(caselle: Array) -> void:
	var firma := ""
	for c in caselle:
		firma += "%d%d" % [c["stato"], int(c["acceso"])]
	_caselle = caselle
	if firma != _firma:
		_firma = firma
		queue_redraw()


## Sposta l'anello sull'elemento scelto.
func scegli(elemento: String) -> void:
	_scelto = maxi(_posto_di(elemento), 0)
	_anello.position = posizione(_scelto, size.x)


static func _posto_di(elemento: String) -> int:
	return Tavola.D.FILA.find_custom(func(c): return c["elemento"] == elemento)


## Un lampo di luce sulla pietra di un elemento, che si spegne in un secondo (R-COS-1892).
func lampo(elemento: String) -> void:
	var i := _posto_di(elemento)
	if i < 0:
		return
	var luce := Control.new()
	luce.mouse_filter = Control.MOUSE_FILTER_IGNORE
	luce.position = posizione(i, size.x)
	luce.draw.connect(func(): luce.draw_colored_polygon(_giro(Vector2(LARGA, LARGA * ALTA)), Color(Stile.C_INCHIOSTRO, 0.9)))
	add_child(luce)
	var sfuma := luce.create_tween()
	sfuma.tween_property(luce, "modulate:a", 0.0, 1.0)
	sfuma.tween_callback(luce.queue_free)


func _disponi() -> void:
	if size.x <= 0.0:
		return
	var bersaglio := Vector2(PASSO.x * size.x / 720.0, PASSO.y)
	for i in _bottoni.size():
		var b: Button = _bottoni[i]
		b.position = posizione(i, size.x) - bersaglio / 2.0
		b.size = bersaglio
	var ultima := posizione(Tavola.D.FILA.size(), size.x)
	_in_fondo.position = Vector2(ultima.x - LARGA / 4.0, posizione(Tavola.D.FILA.size() - 1, size.x).y - PASSO.y / 2.0)
	_in_fondo.size = Vector2(size.x - _in_fondo.position.x, PASSO.y)
	_anello.position = posizione(_scelto, size.x)
	queue_redraw()


static func _giro(misura: Vector2) -> PackedVector2Array:
	var punti := PackedVector2Array()
	for p: Vector2 in GIRO:
		punti.append(p * misura)
	return punti


func _disegna_l_anello() -> void:
	var giro := _giro(GRANDE_IL_GIRO)
	giro.append(giro[0])
	_anello.draw_polyline(giro, Stile.C_INCHIOSTRO, SPESSORE_DEL_GIRO, true)


func _draw() -> void:
	var font := Stile.carattere_dei_numeri()
	for i in _caselle.size():
		var c: Dictionary = _caselle[i]
		var qui := posizione(i, size.x)
		var larga := LARGA
		var pietra := ColoriDegliOggetti.colore_dell_elemento(c["protoni"])
		var numero := Stile.colore_del_numero(pietra)
		if c["stato"] == Tavola.Stato.SAGOMA:
			pietra = Stile.C_PIETRA_CHE_MANCA
			numero = Stile.C_NUMERO_SULLA_PIETRA_CHE_MANCA
		elif c["stato"] == Tavola.Stato.CHIUSA:
			larga = LARGA_CHIUSA
			pietra = Stile.C_PIETRA_CHIUSA
			numero = Stile.C_NUMERO_SULLA_PIETRA_CHIUSA
		var misura := Vector2(larga, larga * ALTA)
		Stile.disegna_la_pietra(self, Rect2(qui - misura / 2.0, misura), pietra)
		var scritta := str(c["protoni"])
		var grande := Stile.CARATTERE_DELLA_PIETRA
		var largo := font.get_string_size(scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, grande).x
		draw_string(font, qui + Vector2(-largo / 2.0, grande * 0.35), scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, grande, numero)
	# Il nodo comprato e l'elemento non ancora prodotto: il bordo d'accento (R-COS-1892), sopra le pietre vicine.
	for i in _caselle.size():
		if _caselle[i]["acceso"]:
			var bordo := Transform2D(0.0, posizione(i, size.x)) * _giro(Vector2(LARGA, LARGA * ALTA))
			bordo.append(bordo[0])
			draw_polyline(bordo, Stile.C_ACCENTO, SPESSORE_DEL_GIRO * 0.7, true)
