class_name LegamiDellaDiscesa
extends Node2D
## I legami dell'albero (R-COS-2345), sotto i nodi di AlberoDisegnato, in punti della discesa: un filo da un nodo al suo
## genitore, avorio verso un nodo aperto o che si compra, blu spento verso uno chiuso; quello che si stacca da un filone
## parte dal colore della scia e sfuma nel suo (R-COS-2459). Il tronco, dall'Idrogeno alla supernova, e una corda d'oro a
## facce. Lo scavo attorno al filo e nella roccia (RocciaDellaDiscesa). I nodi attaccati al
## getto dell'esplosione hanno solo l'ultimo pezzo del filo, e gli elementi in fila su un guscio della kilonova nessuno: il
## guscio dice gia che stanno insieme. Sopra, le linee tratteggiate delle seconde vie del nodo con la scheda aperta
## (R-COS-1444, R-COS-1628). I filoni, i legami lunghi, stanno sotto, in correnti_della_discesa.gd.

const SPESSORE_DEL_FILO := 6.0
const RAGGIO_DELLA_CORDA := 6.4
## Ogni quanti punti la corda ha un giro di facce.
const PASSO_DELLA_CORDA := 11.0
## Quanto e lungo il filo che si stacca dal getto dell'esplosione, in altezza.
const STACCO_DAL_GETTO := 120.0
## Quanta strada di un filo staccato da un filone passa dal colore della scia al suo.
const SFUMATURA_DALLA_SCIA := 130.0

static var _corde := {}

var _albero: AlberoDisegnato
## Prima i fili, poi la corda del tronco, in cima le seconde vie.
var _fili := FasceDellaDiscesa.new(_disegna_i_fili, _tratto_del_legame)
var _tronco := FasceDellaDiscesa.new(_disegna_il_tronco, _tratto_del_legame)
var _seconde := Node2D.new()


func _init(albero: AlberoDisegnato) -> void:
	_albero = albero
	_seconde.draw.connect(_disegna_le_seconde_vie)
	for strato in [_fili, _tronco, _seconde]:
		add_child(strato)


## I legami dei nodi che si vedono; "cambiati" i nodi che hanno cambiato stato, livello o aspetto.
func rifai(cambiati: Array) -> void:
	var tronco := FormaDellAlbero.tronco()
	var con_il_legame := _albero.visibili.filter(func(id):
		var l := FormaDellAlbero.legame(id)
		if l.is_empty() or l["tipo"] in ["filone", "guscio"]:
			return false
		return l["tipo"] != "galleria" or String(Albero.nodo_dell_albero(id).get("genitore", "")) in _albero.visibili)
	var nel_tronco := func(id): return id in tronco and _albero.acceso(id)
	_fili.metti(con_il_legame.filter(func(id): return not nel_tronco.call(id)), cambiati)
	_tronco.metti(con_il_legame.filter(nel_tronco), cambiati)
	_seconde.queue_redraw()


func ridisegna(ids: Array) -> void:
	for strato in [_fili, _tronco]:
		strato.ridisegna(ids)


func ridisegna_le_seconde_vie() -> void:
	_seconde.queue_redraw()


func in_vista(alto: float, basso: float) -> void:
	for strato in [_fili, _tronco]:
		strato.in_vista(alto, basso)


static func _tratto_del_legame(id: String) -> Vector2:
	var tratto := Vector2(INF, -INF)
	for p: Vector2 in FormaDellAlbero.legame(id)["punti"]:
		tratto = Vector2(minf(tratto.x, p.y), maxf(tratto.y, p.y))
	return tratto + Vector2(-RAGGIO_DELLA_CORDA, RAGGIO_DELLA_CORDA)


## I punti del filo di un nodo, quanti se ne vedono adesso.
func _punti(id: String) -> PackedVector2Array:
	return taglia(strada_del_filo(id), _albero.parte_della_linea(id))


## La strada del filo di un nodo: tutto il legame, o solo l'ultimo pezzo se parte dal getto dell'esplosione.
static func strada_del_filo(id: String) -> PackedVector2Array:
	var punti: PackedVector2Array = FormaDellAlbero.legame(id)["punti"]
	if not _dal_getto(id):
		return punti
	var da := FormaDellAlbero.posizioni()[id].y - STACCO_DAL_GETTO as float
	return PackedVector2Array(Array(PezziDelFondale.a_passi(punti, 6.0)).filter(func(p): return p.y > da))


static func _dal_getto(id: String) -> bool:
	return Albero.nodo_dell_albero(id).get("genitore", "") == FormaDellAlbero.NODO_CHE_APRE_LA_STELLA


## Quanta strada all'inizio di un filo staccato passa dalla polvere della scia al filo: un filo corto ne lascia una parte.
static func quanto_sfuma(id: String) -> float:
	return minf(SFUMATURA_DALLA_SCIA, CorrentiDellaDiscesa.lunghezza(strada_del_filo(id)) * 0.75)


## Il colore di ogni punto del filo di un nodo: quello del suo stato. Un filo che si stacca da un filone invece affiora
## dalla polvere della scia (CorrentiDellaDiscesa): all'inizio non si vede, e prende corpo passando dal colore di lei al suo.
func colori_del_filo(id: String, punti: PackedVector2Array) -> PackedColorArray:
	var i := FormaDellAlbero.filone_dello_stacco(id)
	var ha_la_scia := i >= 0 and CorrentiDellaDiscesa.c_e(FormaDellAlbero.filoni()[i], _albero)
	var colore := Stile.C_FILO_CHIUSO
	if _albero.acceso(id):
		colore = ColoriDegliOggetti.STRATO_DI_NEON if _dal_getto(id) and not ha_la_scia else Stile.C_FILO_APERTO
	var colori := PackedColorArray()
	colori.resize(punti.size())
	colori.fill(colore)
	if not ha_la_scia:
		return colori
	var scia: Color = FormaDellAlbero.filoni()[i]["colore"]
	var sfuma := quanto_sfuma(id)
	var fatta := 0.0
	for k in punti.size():
		if k > 0:
			fatta += punti[k - 1].distance_to(punti[k])
		colori[k] = Color(scia.lerp(colore, smoothstep(sfuma * 0.5, sfuma, fatta)), smoothstep(sfuma * 0.55, sfuma, fatta))
	return colori


func _disegna_i_fili(su: CanvasItem, ids: Array) -> void:
	for id: String in ids:
		var punti := _punti(id)
		if punti.size() < 2:
			continue
		su.draw_polyline_colors(punti, colori_del_filo(id, punti), SPESSORE_DEL_FILO, true)


func _disegna_il_tronco(su: CanvasItem, ids: Array) -> void:
	for id: String in ids:
		# Mentre cresce e un filo, la corda si modella una volta sola.
		if _albero.parte_della_linea(id) >= 1.0:
			su.draw_mesh(corda(id), null)
		elif _punti(id).size() >= 2:
			su.draw_polyline(_punti(id), ColoriDegliOggetti.STRATO_DI_OSSIGENO, RAGGIO_DELLA_CORDA * 2.0, true)


## La corda d'oro del tronco fino a un nodo.
static func corda(id: String) -> ArrayMesh:
	if not _corde.has(id):
		var t := PezziDelFondale.Tavolozza.new()
		t.scala = 1.0
		FacceASchermo.new(t).tubo(PezziDelFondale.a_passi(strada_del_filo(id), PASSO_DELLA_CORDA),
			func(_u: float) -> float: return RAGGIO_DELLA_CORDA,
			func(_u: float) -> Color: return ColoriDegliOggetti.STRATO_DI_OSSIGENO)
		_corde[id] = t.forma()
	return _corde[id]


func _disegna_le_seconde_vie() -> void:
	var posizioni := FormaDellAlbero.posizioni()
	for l in seconde_vie(_albero.nodo_della_scheda, _albero.visibili):
		# Con il bordo scuro si vede anche sopra la roccia chiara.
		var tratti := trattini(PackedVector2Array([posizioni[l[0]], posizioni[l[1]]]),
			[Stile.TRATTO_DELLE_LINEE_TRATTEGGIATE * 2.0, Stile.TRATTO_DELLE_LINEE_TRATTEGGIATE * 1.5])
		_seconde.draw_multiline(tratti, Stile.C_NOTTE, 12.0)
		_seconde.draw_multiline(tratti, Stile.C_SECONDA_VIA, 6.0)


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
