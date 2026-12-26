class_name StradaDellaTavola
extends Control
## La Tavola disegnata come una strada che scende (R-COS-2062, R-COS-2063): una pietra per elemento in ordine di protoni,
## cinque per riga a serpentina, sui terreni della stella. Lo stato di ogni pietra lo dice la logica (Tavola.caselle);
## qui si disegna soltanto.
##
## Il terreno con la strada e le pietre sono due ArrayMesh, cioe due forme fatte di tanti triangoli colorati che la
## scheda grafica disegna in un colpo ciascuna (PezziDelFondale.Tavolozza): si rifanno solo quando cambia qualcosa.
## Sopra stanno i numeri, poi l'anello dell'elemento scelto. A ogni pietra corrisponde un bottone senza disegno, che e il
## suo bersaglio: non manda niente alla scheda grafica, e dentro una lista lascia scorrere (Stile.lascia_scorrere).

## Mandato dal tocco di una pietra.
signal toccata(elemento: String)

const TESTO_DEL_FERRO := "Il %s è tra i più stretti: nel cuore delle grandi stelle la fusione finisce qui"

var _caselle: Array = []
## Quante pietre di fila, dalla prima, sono arrivate: fin li arriva il filo chiaro.
var _filo := 0
var _scelto := 0
## Cio che il disegno mostrava l'ultima volta: le forme si rifanno solo se cambia.
var _firma := ""
var _terreno: ArrayMesh
var _pietre: ArrayMesh
var _bottoni: Array = []
var _anello := Control.new()
var _ferro := TestoConTasselli.nuovo("", "SopraDelloStrato")
var _in_fondo := TestoConTasselli.nuovo("Dal 95 in poi: mondi dopo", "TestoPiccolo")


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom_minimum_size.y = altezza()
	for i in Tavola.D.FILA.size():
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		for stato in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
		var elemento: String = Tavola.D.FILA[i]["elemento"]
		b.pressed.connect(func(): toccata.emit(elemento))
		add_child(b)
		_bottoni.append(b)
	for t in [_ferro, _in_fondo]:
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(t)
	_ferro.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ferro.add_theme_color_override("font_color", Stile.C_SCRITTA_SUL_FERRO)
	_ferro.text = TESTO_DEL_FERRO % Nomi.in_tassello("26")
	_anello.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_anello.draw.connect(func():
		_anello.draw_arc(Vector2.ZERO, Stile.RAGGIO_DELL_ANELLO, 0.0, TAU, 40, Color.WHITE, Stile.SPESSORE_DELL_ANELLO, true))
	add_child(_anello)
	resized.connect(_disponi)


## Dove sta la pietra numero i (da 0) in una strada larga cosi.
static func posizione(i: int, larghezza: float) -> Vector2:
	var riga := i / Stile.PIETRE_PER_RIGA
	var k := i % Stile.PIETRE_PER_RIGA
	# Il margine e dato allo schermo del gioco largo quanto dice project.godot, e si stringe con lui.
	var margine := Stile.MARGINE_DELLA_STRADA * larghezza \
		/ float(ProjectSettings.get_setting("display/window/size/viewport_width"))
	var colonna := Stile.PIETRE_PER_RIGA - 1 - k if riga % 2 == 1 else k
	var x := margine + colonna * (larghezza - 2.0 * margine) / (Stile.PIETRE_PER_RIGA - 1)
	var y := Stile.INIZIO_DELLA_STRADA + riga * Stile.PASSO_DELLA_STRADA + sin(k * 1.7 + riga) * Stile.ONDA_DELLA_STRADA
	if riga >= _riga_del_ferro():
		y += Stile.SPAZIO_DELLA_FASCIA_DEL_FERRO
	return Vector2(x, y)


## La riga del ferro, da 0: la quinta dopo le prime, dal 26 al 30.
static func _riga_del_ferro() -> int:
	return Stile.C_TERRENI_DELLA_TAVOLA.size()


## L'altezza di tutta la strada, con la riga in fondo.
static func altezza() -> float:
	var righe := (Tavola.D.FILA.size() - 1) / Stile.PIETRE_PER_RIGA
	return Stile.INIZIO_DELLA_STRADA * 2.0 + righe * Stile.PASSO_DELLA_STRADA + Stile.SPAZIO_DELLA_FASCIA_DEL_FERRO \
		+ Stile.CODA_DELLA_STRADA


## Le pietre di adesso (Tavola.caselle) e fin dove arriva il filo chiaro.
func mostra(caselle: Array, filo: int) -> void:
	var firma := str(filo)
	for c in caselle:
		firma += "|%d%d%d" % [c["stato"], int(c["acceso"]), roundi(float(c["quota"]) * Stile.BARRA_DELLA_PIETRA.x)]
	_caselle = caselle
	_filo = filo
	if firma == _firma:
		return
	_firma = firma
	_rifai()


## Sposta l'anello sull'elemento scelto.
func scegli(elemento: String) -> void:
	for i in Tavola.D.FILA.size():
		if Tavola.D.FILA[i]["elemento"] == elemento:
			_scelto = i
	_anello.position = posizione(_scelto, size.x)


## Un lampo di luce sulla pietra di un elemento, che si spegne in un secondo (R-COS-1892).
func lampo(elemento: String) -> void:
	for i in Tavola.D.FILA.size():
		if Tavola.D.FILA[i]["elemento"] != elemento:
			continue
		var luce := Control.new()
		luce.mouse_filter = Control.MOUSE_FILTER_IGNORE
		luce.position = posizione(i, size.x)
		luce.draw.connect(func():
			luce.draw_circle(Vector2.ZERO, Stile.LARGHEZZA_DELLA_PIETRA_ARRIVATA / 2.0, Color(Stile.C_FILO_DELLA_STRADA, 0.9)))
		add_child(luce)
		var sfuma := luce.create_tween()
		sfuma.tween_property(luce, "modulate:a", 0.0, 1.0)
		sfuma.tween_callback(luce.queue_free)


## La larghezza e cambiata (la scala del gioco, lo schermo): i bersagli e le scritte si spostano, le forme si rifanno.
func _disponi() -> void:
	if size.x <= 0.0:
		return
	var colonna := (posizione(1, size.x).x - posizione(0, size.x).x)
	var bersaglio := Vector2(minf(Stile.BERSAGLIO_DELLA_PIETRA.x, colonna), Stile.BERSAGLIO_DELLA_PIETRA.y)
	for i in _bottoni.size():
		var b: Button = _bottoni[i]
		b.position = posizione(i, size.x) - bersaglio / 2.0
		b.size = bersaglio
	# La scritta del ferro sta in mezzo tra la riga sopra la fascia e la sua prima, e tra i due margini della strada,
	# senza arrivare al tratto che scende a destra dal 25 al 26.
	var ferro := Stile.INIZIO_DELLA_STRADA + (_riga_del_ferro() - 0.5) * Stile.PASSO_DELLA_STRADA \
		+ Stile.SPAZIO_DELLA_FASCIA_DEL_FERRO / 2.0
	var lato := posizione(0, size.x).x + Stile.SPESSORE_DELLA_STRADA / 2.0 + Stile.SPAZIO_TRA_SCRITTA_E_STRADA
	_ferro.position = Vector2(lato, ferro - Stile.ALTEZZA_DELLA_SCRITTA_DEL_FERRO / 2.0)
	# Due volte: la prima da la larghezza, e il testo si rimanda a capo; solo allora l'altezza puo scendere fino a
	# quella voluta. Alla prima il testo, largo ancora niente, chiede un'altezza di una lettera per riga.
	for i in 2:
		_ferro.size = Vector2(size.x - 2.0 * lato, Stile.ALTEZZA_DELLA_SCRITTA_DEL_FERRO)
	_in_fondo.position = Vector2(0.0, altezza() - Stile.ALTEZZA_DELLA_RIGA_IN_FONDO)
	_in_fondo.size = Vector2(size.x, Stile.ALTEZZA_DELLA_RIGA_IN_FONDO)
	_anello.position = posizione(_scelto, size.x)
	_rifai()


func _rifai() -> void:
	if size.x <= 0.0 or _caselle.is_empty():
		return
	_terreno = _forma_del_terreno()
	_pietre = _forma_delle_pietre()
	queue_redraw()


func _draw() -> void:
	if _terreno == null:
		return
	draw_mesh(_terreno, null)
	draw_mesh(_pietre, null)
	# I numeri, scritti sulle pietre senza tassello (R-COS-2063).
	var font := Stile.carattere_dei_numeri()
	for i in _caselle.size():
		var c: Dictionary = _caselle[i]
		var grande := Stile.CARATTERE_DELLA_PIETRA
		var colore := Stile.C_NUMERO_SULLA_PIETRA_ARRIVATA
		if c["stato"] == Tavola.Stato.SAGOMA:
			colore = Stile.C_NUMERO_SULLA_PIETRA_CHE_MANCA
		elif c["stato"] == Tavola.Stato.CHIUSA:
			grande = Stile.CARATTERE_DELLA_PIETRA_CHIUSA
			colore = Stile.C_NUMERO_SULLA_PIETRA_CHIUSA
		var scritta := str(c["protoni"])
		var largo := font.get_string_size(scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, grande).x
		draw_string(font, posizione(i, size.x) + Vector2(-largo / 2.0, grande * 0.35), scritta, HORIZONTAL_ALIGNMENT_LEFT,
			-1, grande, colore)


func _forma_del_terreno() -> ArrayMesh:
	var t := PezziDelFondale.Tavolozza.new()
	t.scala = 1.0
	var passo := Stile.PASSO_DELLA_STRADA
	var righe := (Tavola.D.FILA.size() - 1) / Stile.PIETRE_PER_RIGA + 1
	var del_ferro := _riga_del_ferro()
	for riga in righe:
		var cima := riga * passo + 8.0 + (Stile.SPAZIO_DELLA_FASCIA_DEL_FERRO if riga > del_ferro else 0.0)
		var fondo := (riga + 1) * passo + 8.0 + (Stile.SPAZIO_DELLA_FASCIA_DEL_FERRO if riga >= del_ferro else 0.0)
		if riga == 0:
			cima = -16.0
		if riga == righe - 1:
			fondo = altezza()
		var colore: Color
		if riga < del_ferro:
			colore = Stile.C_TERRENI_DELLA_TAVOLA[riga]
		elif riga == del_ferro:
			colore = Stile.C_TERRENO_DEL_FERRO
		else:
			colore = Stile.C_ROCCIA_DELLA_PRIMA_RIGA.lerp(Stile.C_ROCCIA_DELL_ULTIMA_RIGA,
				float(riga - del_ferro - 1) / maxf(1.0, righe - del_ferro - 2))
		fascia(t, size.x, cima, fondo, colore, riga * 7 + 2)
	# La strada, e sopra il filo chiaro fin dove non manca niente.
	_linea(t, _caselle.size(), Stile.SPESSORE_DELLA_STRADA, Stile.C_STRADA)
	_linea(t, _filo, Stile.SPESSORE_DEL_FILO, Stile.C_FILO_DELLA_STRADA)
	return t.forma()


## La strada per le prime "quante" pietre: un tratto da ognuna alla dopo, con un tondo dove si piega.
func _linea(t: PezziDelFondale.Tavolozza, quante: int, spesso: float, colore: Color) -> void:
	for i in range(1, quante):
		var a := posizione(i - 1, size.x)
		var b := posizione(i, size.x)
		t.tratto(colore, a, b, spesso)
		t.aggiungi(colore, _tondo(b, spesso / 2.0, 8))


## Una fascia di terreno a facce, larga "w", con il bordo di sopra spezzato; la luce viene da sinistra. La usano anche
## le fasce degli album e della scheda (fascia_di_roccia.gd).
static func fascia(t: PezziDelFondale.Tavolozza, w: float, y0: float, y1: float, colore: Color, seme: int) -> void:
	var largo := Stile.FACCIA_DEL_TERRENO.x
	var onda := Stile.ONDA_DEL_TERRENO
	var n := ceili(w / largo)
	var file := maxi(1, roundi((y1 - y0) / Stile.FACCIA_DEL_TERRENO.y))
	var punto := func(f: int, i: int) -> Vector2:
		var x := i * largo
		if f > 0 and f < file and i > 0 and i < n:
			x += (PezziDelFondale.caso(seme + f * 9 + i) - 0.5) * Stile.MOSSA_DELLE_FACCE.x
		var y := y0 + (y1 - y0) * f / file
		if f == 0:
			y += (PezziDelFondale.caso(seme * 3 + i) - 0.5) * 2.0 * onda
		elif f < file:
			y += (PezziDelFondale.caso(seme + f * 5 + i * 3) - 0.5) * Stile.MOSSA_DELLE_FACCE.y
		else:
			y += onda + Stile.CODA_DELLA_FASCIA
		return Vector2(x, y)
	for f in file:
		for i in n:
			var a: Vector2 = punto.call(f, i)
			var b: Vector2 = punto.call(f, i + 1)
			var c: Vector2 = punto.call(f + 1, i + 1)
			var d: Vector2 = punto.call(f + 1, i)
			var facce: Array = [[a, b, c], [a, c, d]] if PezziDelFondale.caso(seme + f * 3 + i) > 0.5 \
				else [[a, b, d], [b, c, d]]
			for j in 2:
				var k: Array = facce[j]
				var mezzo: float = (k[0].x + k[1].x + k[2].x) / 3.0
				var v := roundf(((w / 2.0 - mezzo) / w * 0.9
					+ (PezziDelFondale.caso(seme + f * 17 + i * 3 + j) - 0.5) * 0.7) * 5.0) / 5.0
				var tinta := colore.lerp(Stile.C_LUCE_DEL_TERRENO, minf(1.0, v) * 0.2) if v > 0.0 \
					else colore.lerp(Stile.C_STRADA, minf(1.0, -v) * 0.34)
				t.aggiungi(tinta, k)


func _forma_delle_pietre() -> ArrayMesh:
	var t := PezziDelFondale.Tavolozza.new()
	t.scala = 1.0
	for i in _caselle.size():
		var c: Dictionary = _caselle[i]
		var qui := posizione(i, size.x)
		if c["stato"] != Tavola.Stato.APERTA:
			var manca: bool = c["stato"] == Tavola.Stato.SAGOMA
			var raggio := (Stile.LARGHEZZA_DELLA_PIETRA_CHE_MANCA if manca else Stile.LARGHEZZA_DELLA_PIETRA_CHIUSA) / 2.0
			pietra(t, qui, raggio, Stile.C_PIETRA_CHE_MANCA if manca else Stile.C_PIETRA_CHIUSA, c["protoni"], 8, 2)
			# Il nodo comprato e l'elemento non ancora prodotto: il bordo d'accento (R-COS-1892).
			if c["acceso"]:
				var giro := _tondo(qui, raggio + Stile.STACCO_DEL_BORDO_ACCESO, 24)
				for k in giro.size():
					t.tratto(Stile.C_ACCENTO, giro[k], giro[(k + 1) % giro.size()], Stile.SPESSORE_DELL_ANELLO)
			continue
		pietra(t, qui, Stile.LARGHEZZA_DELLA_PIETRA_ARRIVATA / 2.0, Stile.C_PIETRA_ARRIVATA, c["protoni"], 9, 3)
		var da := qui + Vector2(-Stile.BARRA_DELLA_PIETRA.x / 2.0, Stile.DISCESA_DELLA_BARRA)
		t.aggiungi(Stile.C_STRADA, esagono(da, Stile.BARRA_DELLA_PIETRA))
		var quota := clampf(float(c["quota"]), 0.0, 1.0)
		var pieno := Stile.PIENO_MINIMO_DELLA_BARRA + (Stile.BARRA_DELLA_PIETRA.x - Stile.PIENO_MINIMO_DELLA_BARRA) * quota
		t.aggiungi(Stile.C_FILO_DELLA_STRADA, esagono(da, Vector2(pieno, Stile.BARRA_DELLA_PIETRA.y)))
	return t.forma()


## Una barra a punta: un esagono largo e alto "misura", con l'angolo in alto a sinistra in "da".
static func esagono(da: Vector2, misura: Vector2) -> Array:
	var punta := misura.y / 2.0
	return [da + Vector2(punta, 0), da + Vector2(misura.x - punta, 0), da + Vector2(misura.x, punta),
		da + Vector2(misura.x - punta, misura.y), da + Vector2(punta, misura.y), da + Vector2(0, punta)]


static func _tondo(centro: Vector2, raggio: float, lati: int) -> Array:
	var punti := []
	for i in lati:
		punti.append(centro + Vector2.from_angle(TAU * i / lati) * raggio)
	return punti


## Una pietra a facce piatte vista di fronte, con la luce da sinistra in alto (R-GEN-475): "lati" punti per giro e
## "file" giri attorno a un punto alto a sinistra. Il seme fissa il disegno.
static func pietra(t: PezziDelFondale.Tavolozza, centro: Vector2, r: float, colore: Color, seme: int, lati: int,
		file: int) -> void:
	var punto := func(f: int, i: int) -> Vector2:
		if f == 0:
			return centro - Vector2(r * 0.22, r * 0.25)
		var n := i % lati
		var mosso := (PezziDelFondale.caso(seme + f * 7 + n) - 0.5) * 0.6 if f < file else 0.0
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
					+ (PezziDelFondale.caso(seme + f * 31 + i * 5 + j) - 0.5) * 0.35) * 5.0) / 5.0
				var tinta := colore.lerp(Stile.C_LUCE_DELLE_PIETRE, minf(1.0, v) * 0.5) if v > 0.0 \
					else colore.lerp(Stile.C_STRADA, minf(1.0, -v) * 0.55)
				t.aggiungi(tinta, k)
