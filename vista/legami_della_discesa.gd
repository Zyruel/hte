class_name LegamiDellaDiscesa
extends Node2D
## I legami della discesa (prompt 138, R-COS-1933, R-COS-1934), sotto i nodi di AlberoDisegnato, in punti della discesa.
## Le gallerie scure da un nodo al suo genitore, con un filo chiaro dentro verso un nodo aperto, a puntini verso uno
## chiuso, dorato e piu spesso nel tronco; sopra, le linee tratteggiate delle seconde vie del nodo con la scheda aperta
## (R-COS-1444, R-COS-1628). I filoni, le correnti dei legami lunghi, stanno sotto, in correnti_della_discesa.gd.

## Sopra questa altezza della discesa le gallerie sono scavate nella stella, piu larghe e piu scure.
const FONDO_DELLA_STELLA := 3800.0

var _albero: AlberoDisegnato


func _init(albero: AlberoDisegnato) -> void:
	_albero = albero


func _draw() -> void:
	_disegna_le_gallerie()
	_disegna_le_seconde_vie()


func _disegna_le_gallerie() -> void:
	var a := _albero.partita.albero
	var tronco := FormaDellAlbero.tronco()
	var gallerie := []
	for id in _albero.visibili:
		var l := FormaDellAlbero.legame(id)
		if l.is_empty() or l["tipo"] == "filone":
			continue
		var g := String(Albero.nodo_dell_albero(id).get("genitore", ""))
		if l["tipo"] == "galleria" and not g in _albero.visibili:
			continue
		var punti: PackedVector2Array = taglia(l["punti"], _albero.parte_della_linea(id))
		if punti.size() < 2:
			continue
		gallerie.append([id, punti, l["tipo"] == "galleria" and punti[0].y < FONDO_DELLA_STELLA
			and FormaDellAlbero.posizioni()[id].y < FONDO_DELLA_STELLA])
	# Prima tutte le gallerie, poi tutti i fili: un filo non resta coperto dalla galleria di un altro.
	for g in gallerie:
		if g[2]:
			draw_polyline(g[1], Stile.C_GALLERIA_NELLA_STELLA, 30.0, true)
		else:
			draw_polyline(g[1], Stile.C_GALLERIA_FUORI, 18.0, true)
	var dorati := []
	for g in gallerie:
		if not AlberoDegliElementi.aperto(a, g[0]):
			draw_multiline(trattini(g[1], [2.0, 12.0]), Stile.C_FILO_CHIUSO, 4.0)
		elif g[0] in tronco:
			dorati.append(g[1])
		else:
			draw_polyline(g[1], Stile.C_FILO_APERTO, 4.0, true)
	for punti in dorati:
		draw_polyline(punti, Stile.C_ORO_DELL_ALBERO, 9.0, true)


func _disegna_le_seconde_vie() -> void:
	var posizioni := FormaDellAlbero.posizioni()
	for l in seconde_vie(_albero.nodo_della_scheda, _albero.visibili):
		# Con il bordo scuro si vede anche dove corre accanto a una galleria.
		var tratti := trattini(PackedVector2Array([posizioni[l[0]], posizioni[l[1]]]),
			[Stile.TRATTO_DELLE_LINEE_TRATTEGGIATE * 2.0, Stile.TRATTO_DELLE_LINEE_TRATTEGGIATE * 1.5])
		draw_multiline(tratti, Stile.C_CAVITA_DELL_ALBERO, 12.0)
		draw_multiline(tratti, Stile.C_SECONDA_VIA, 6.0)


## Le linee tratteggiate da disegnare: quelle del nodo con la scheda aperta, se tutti e due i loro nodi si vedono; nessuna
## con la scheda chiusa.
static func seconde_vie(nodo: String, visibili: Array) -> Array:
	return AlberoDegliElementi.LINEE_TRATTEGGIATE.filter(
		func(l): return nodo in l and l[0] in visibili and l[1] in visibili)


## Una linea spezzata divisa in trattini: "disegno" e il pieno e il vuoto, a turno. Rende i punti a coppie, come li vuole
## draw_multiline.
static func trattini(punti: PackedVector2Array, disegno: Array) -> PackedVector2Array:
	var coppie := PackedVector2Array()
	var quale := 0
	var resta: float = disegno[0]
	for i in range(1, punti.size()):
		var da := punti[i - 1]
		var lunga := da.distance_to(punti[i])
		if lunga <= 0.0:
			continue
		var verso := (punti[i] - da) / lunga
		var fatto := 0.0
		while fatto < lunga:
			var passo := minf(resta, lunga - fatto)
			if quale % 2 == 0:
				coppie.append(da + verso * fatto)
				coppie.append(da + verso * (fatto + passo))
			fatto += passo
			resta -= passo
			if resta <= 0.0001:
				quale += 1
				resta = disegno[quale % disegno.size()]
	return coppie


## I primi punti di una linea spezzata, fino a "parte" della sua lunghezza (da 0 a 1).
static func taglia(punti: PackedVector2Array, parte: float) -> PackedVector2Array:
	if parte >= 1.0 or punti.size() < 2:
		return punti
	if parte <= 0.0:
		return PackedVector2Array()
	var lunga := 0.0
	for i in range(1, punti.size()):
		lunga += punti[i - 1].distance_to(punti[i])
	var resta := lunga * parte
	var tagliati := PackedVector2Array([punti[0]])
	for i in range(1, punti.size()):
		var d := punti[i - 1].distance_to(punti[i])
		if d >= resta:
			tagliati.append(punti[i - 1].lerp(punti[i], resta / maxf(d, 0.0001)))
			return tagliati
		resta -= d
		tagliati.append(punti[i])
	return tagliati
