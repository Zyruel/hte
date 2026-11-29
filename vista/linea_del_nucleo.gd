class_name LineaDelNucleo
extends Control
## La linea a tacche del nucleo di una zona del disco (capitolo 5, scelta di design "1: linea a tacche", motivo
## "Vedere la strada"): una tacca per ogni gradino della zona, con il nome del pianeta sotto, chiara quando il nucleo
## ci e arrivato; la linea si riempie del colore della zona fino alla massa del nucleo. La scala e logaritmica, in
## masse terrestri, perche i gradini vanno da 1 a 95 (Stile.SCALA_DEL_NUCLEO). A gas finito i gradini con il gas che il
## nucleo non ha raggiunto sono barrati, e al gradino 2 resta il mondo oceanico (R-COS-288, R-COS-594).
## I gradini, la massa e il pianeta li da la logica (disco.gd): qui si disegna. I nomi a schermo passano da Nomi.

var zona := Disco.CALDA
var massa := 0.0
var voce := ""
var gas_finito := false


static func nuova(zona_: String) -> LineaDelNucleo:
	var l := LineaDelNucleo.new()
	l.zona = zona_
	l.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DELLA_LINEA_DEL_NUCLEO)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Cambia lo stato e ridisegna solo se e cambiato qualcosa: la massa cresce a ogni fotogramma, ma la linea si muove di
## un pixel ogni tanto, e un disegno in meno e consumo in meno (R-GEN-320).
func mostra(massa_: float, voce_: String, gas_finito_: bool) -> void:
	var x_prima := _x(massa)
	if voce_ == voce and gas_finito_ == gas_finito and absf(_x(massa_) - x_prima) < 0.5:
		massa = massa_
		return
	massa = massa_
	voce = voce_
	gas_finito = gas_finito_
	queue_redraw()


## Dove sta una massa sulla linea, in pixel: logaritmica tra gli estremi della scala della zona.
func _x(m: float) -> float:
	var scala: Array = Stile.SCALA_DEL_NUCLEO[zona]
	var a := log(float(scala[0]))
	var b := log(float(scala[1]))
	return size.x * clampf((log(maxf(m, 1e-6)) - a) / (b - a), 0.0, 1.0)


## Il gradino raggiunto: per la zona calda quelli sotto la massa; per la fredda quelli fino alla voce del nucleo,
## perche dopo il gas la massa cresce ma i gradini con il gas non arrivano piu.
func _raggiunto(i: int) -> bool:
	var gradini: Array = Disco.GRADINI[zona]
	if zona == Disco.CALDA:
		return massa >= float(gradini[i][0])
	var nomi := gradini.map(func(g): return g[1])
	var dove := nomi.find(Disco.GIGANTE_GASSOSO if voce == Disco.GIOVE_CALDO else voce)
	return dove >= i


func _draw() -> void:
	var gradini: Array = Disco.GRADINI[zona]
	var colore := Stile.C_ROCCIA if zona == Disco.CALDA else Stile.C_GHIACCIO
	var y := 14.0
	var spessore := Stile.SPESSORE_DELLA_LINEA_DEL_NUCLEO
	draw_rect(Rect2(0, y - spessore / 2.0, size.x, spessore), Stile.C_FONDO)
	draw_rect(Rect2(0, y - spessore / 2.0, _x(massa), spessore), colore)
	var font := get_theme_default_font()
	var corpo := Stile.CARATTERE_MINIMO
	var etichette := []
	for i in gradini.size():
		var m: float = gradini[i][0]
		var preso := _raggiunto(i)
		var nome: String = Nomi.voce(gradini[i][1])
		var barrato := false
		if zona == Disco.FREDDA and gas_finito and not preso:
			if i == 0:
				# Il gradino 2 a gas finito e quello del mondo oceanico.
				nome = Nomi.voce(Disco.MONDO_OCEANICO)
				preso = voce == Disco.MONDO_OCEANICO
			else:
				barrato = true
		var x := clampf(_x(m), 1.5, size.x - 1.5)
		draw_rect(Rect2(x - 1.5, y - Stile.ALTEZZA_DELLA_TACCA / 2.0, 3.0, Stile.ALTEZZA_DELLA_TACCA),
			Stile.C_INCHIOSTRO if preso else Stile.C_SPENTO)
		etichette.append({"x": x, "nome": nome, "preso": preso, "barrato": barrato,
			"largo": font.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x})
	# I nomi sotto le tacche, centrati, senza uscire dal controllo e senza toccarsi. Se in una fila non ci stanno, vanno
	# su due file sfalsate: i gradini pari nella prima, i dispari nella seconda.
	var file := 1
	var inizio := _metti_in_fila(etichette, range(etichette.size()))
	if inizio.is_empty():
		file = 2
		var pari := range(0, etichette.size(), 2)
		var dispari := range(1, etichette.size(), 2)
		var primi := _metti_in_fila(etichette, pari, true)
		var secondi := _metti_in_fila(etichette, dispari, true)
		inizio = []
		inizio.resize(etichette.size())
		for k in pari.size():
			inizio[pari[k]] = primi[k]
		for k in dispari.size():
			inizio[dispari[k]] = secondi[k]
	for i in etichette.size():
		var e: Dictionary = etichette[i]
		var c := Stile.C_INCHIOSTRO if e["preso"] else Stile.C_SPENTO
		var base := y + Stile.ALTEZZA_DELLA_TACCA / 2.0 + corpo + 2.0 + (float(i % 2) * (corpo + 4.0) if file == 2 else 0.0)
		draw_string(font, Vector2(inizio[i], base), e["nome"], HORIZONTAL_ALIGNMENT_LEFT, -1, corpo, c)
		if e["barrato"]:
			var meta := base - corpo * 0.32
			draw_line(Vector2(inizio[i], meta), Vector2(inizio[i] + float(e["largo"]), meta), c, 2.0)


## Mette in fila i nomi delle tacche "quali" (indici in "etichette"): ognuno centrato sotto la sua tacca, spostato a
## destra se tocca il precedente, poi tutti a sinistra quanto serve se l'ultimo esce. Restituisce dove comincia ogni
## nome; vuoto se non ci stanno, a meno di "per_forza", che li lascia come vengono.
func _metti_in_fila(etichette: Array, quali: Array, per_forza := false) -> Array:
	var spazio := 12.0
	var inizio := []
	var fine_prima := -INF
	for i in quali:
		var e: Dictionary = etichette[i]
		var x0 := clampf(float(e["x"]) - float(e["largo"]) / 2.0, 0.0, maxf(0.0, size.x - float(e["largo"])))
		x0 = maxf(x0, fine_prima + spazio)
		inizio.append(x0)
		fine_prima = x0 + float(e["largo"])
	var limite := size.x
	for k in range(inizio.size() - 1, -1, -1):
		inizio[k] = minf(float(inizio[k]), limite - float(etichette[quali[k]]["largo"]))
		limite = float(inizio[k]) - spazio
	if not per_forza and not inizio.is_empty() and float(inizio[0]) < 0.0:
		return []
	if per_forza and not inizio.is_empty():
		inizio[0] = maxf(float(inizio[0]), 0.0)
	return inizio
