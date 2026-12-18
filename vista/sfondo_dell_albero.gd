class_name SfondoDellAlbero
extends ColorRect
## Lo sfondo della galassia dell'albero (R-COS-1668), che si accende man mano che si aprono i nodi (R-COS-1669): sta
## sotto i nodi e le linee di AlberoDisegnato, e lo disegna lo shader sfondo_dell_albero.gdshader.
##
## Qui si preparano due immagini piccole, nel rettangolo della galassia, che lo shader legge:
## - la forma, una volta sola: i legami dell'albero intero sfumati, stretti (i bracci) e larghi (il loro alone). Cosi lo
##   sfondo segue la forma della galassia (R-COS-1653), felci comprese, e un nodo che compare non la cambia;
## - la luce, quando cambiano i nodi che si vedono: una macchia attorno a ogni nodo, piena per un nodo aperto, piu
##   debole per uno noto, una penombra per uno da scoprire (R-COS-1443).
## Le immagini sono piccole (un punto ogni PASSO punti della galassia) e lo shader le stira: sfumate come sono, non si
## vede.

## Punti della galassia per ogni punto delle immagini.
const PASSO := 8.0
## Il margine attorno alla galassia, perche l'alone dei bracci del bordo non sia tagliato.
const MARGINE := 320.0
## Le sfumature, in punti delle immagini: tre passate di una media su un quadrato di questo raggio fanno quasi una
## campana (una gaussiana).
const SFUMA_I_BRACCI := 2
const SFUMA_L_ALONE := 7
const SFUMA_LA_LUCE := 6
## Quanta luce da un nodo: aperto, noto o comprabile, da scoprire.
const LUCE_APERTO := 1.0
const LUCE_NOTO := 0.5
const LUCE_DA_SCOPRIRE := 0.25

## La forma si prepara una volta per tutte le schermate: e la stessa per ogni partita.
static var _forma: ImageTexture
static var _rettangolo := Rect2()

var _luce: ImageTexture
## Lo shader dello sfondo: resta pronto anche quando non si usa, con gli sfondi semplici.
var _materiale: ShaderMaterial
var _immagine_della_luce: Image


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Dietro al _draw() del genitore: le linee e i nodi stanno sopra.
	show_behind_parent = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var m := ShaderMaterial.new()
	m.shader = load("res://vista/sfondo_dell_albero.gdshader")
	_materiale = m
	material = m
	color = Stile.C_FONDO_DELLA_GALASSIA
	_prepara_la_forma()
	m.set_shader_parameter("forma", _forma)
	m.set_shader_parameter("origine", _rettangolo.position)
	m.set_shader_parameter("estensione", _rettangolo.size)
	var t := FormaDellAlbero.tronco()
	var p := FormaDellAlbero.posizioni()
	m.set_shader_parameter("barra_da", p[t[0]].x)
	m.set_shader_parameter("barra_a", p[t[-1]].x)
	m.set_shader_parameter("buio", Stile.BUIO_DELLA_GALASSIA)
	m.set_shader_parameter("c_fondo", Stile.C_FONDO_DELLA_GALASSIA)
	m.set_shader_parameter("c_nucleo", Stile.C_NUCLEO_DELLA_GALASSIA)
	m.set_shader_parameter("c_braccio", Stile.C_BRACCIO_DELLA_GALASSIA)
	m.set_shader_parameter("c_alone", Stile.C_ALONE_DELLA_GALASSIA)
	m.set_shader_parameter("c_polvere", Stile.C_POLVERE_DELLA_GALASSIA)
	m.set_shader_parameter("c_nebulosa", Stile.C_NEBULOSA_DELLA_GALASSIA)


## Lo zoom e il centro della mappa: lo shader porta ogni punto dello schermo nella galassia come fa AlberoDisegnato.
func inquadra(zoom: float, centro: Vector2, schiaccia: float = 1.0) -> void:
	_scegli_lo_sfondo()
	var m := _materiale
	m.set_shader_parameter("schiaccia", schiaccia)
	m.set_shader_parameter("misura", size)
	m.set_shader_parameter("zoom", zoom)
	m.set_shader_parameter("centro", centro)


## Con l'opzione degli sfondi semplici (R-GEN-458) lo sfondo e il colore pieno del fondo della galassia, senza shader:
## la scheda grafica non fa piu i conti per ogni punto dello schermo. Si guarda a ogni inquadratura, cosi un cambio
## nella finestra dell'ingranaggio vale gia alla prossima volta che si apre l'albero.
func _scegli_lo_sfondo() -> void:
	var semplice := RisparmioEnergetico.accesa(RisparmioEnergetico.SFONDI_SEMPLICI)
	var voluto: Material = null if semplice else _materiale
	if material != voluto:
		material = voluto


## La luce dei nodi che si vedono, con il loro stato (gli stati di AlberoDisegnato). "piano" vero: la luce nuova arriva
## piano, con mescola (prompt 103); falso: subito.
func accendi(visibili: Array, stati: Dictionary, piano: bool = false) -> void:
	var l := int(_rettangolo.size.x / PASSO)
	var a := int(_rettangolo.size.y / PASSO)
	var dati := PackedFloat32Array()
	dati.resize(l * a)
	var posizioni := FormaDellAlbero.posizioni()
	for id in visibili:
		var quanta := LUCE_DA_SCOPRIRE
		match stati.get(id, AlberoDisegnato.Stato.DA_SCOPRIRE):
			AlberoDisegnato.Stato.APERTO:
				quanta = LUCE_APERTO
			AlberoDisegnato.Stato.NOTO, AlberoDisegnato.Stato.COMPRABILE:
				quanta = LUCE_NOTO
		var q := _nell_immagine(posizioni[id])
		var i := q.y * l + q.x
		dati[i] = maxf(dati[i], quanta)
	_sfuma(dati, l, a, SFUMA_LA_LUCE)
	# La macchia di un nodo solo, sfumata, ha il centro basso: la si riporta al suo valore, e dove le macchie di piu nodi
	# si sommano la luce resta piena.
	var picco := _picco(SFUMA_LA_LUCE)
	for i in dati.size():
		dati[i] = minf(dati[i] / picco, 1.0)
	_immagine_della_luce = _immagine(dati, l, a)
	var prima := _luce
	_luce = ImageTexture.create_from_image(_immagine_della_luce)
	var m := _materiale
	m.set_shader_parameter("luce", _luce)
	m.set_shader_parameter("luce_prima", prima if piano and prima != null else _luce)
	mescola(0.0 if piano and prima != null else 1.0)


## Quanto si e passati dalla luce di prima a quella di adesso, da 0 a 1.
func mescola(quanto: float) -> void:
	_materiale.set_shader_parameter("mescola", quanto)


## Quanta luce c'e in un punto della galassia, da 0 a 1: per le prove.
func luce_in(punto: Vector2) -> float:
	var q := _nell_immagine(punto)
	return _immagine_della_luce.get_pixel(q.x, q.y).r


## Quanto e forte il braccio in un punto della galassia, da 0 a 1: per le prove.
static func braccio_in(punto: Vector2) -> float:
	_prepara_la_forma()
	var q := _nell_immagine(punto)
	return _forma.get_image().get_pixel(q.x, q.y).r


## La forma: i legami dell'albero intero, la barra compresa, tracciati punto per punto e sfumati.
static func _prepara_la_forma() -> void:
	if _forma != null:
		return
	_rettangolo = FormaDellAlbero.rettangolo().grow(MARGINE)
	var l := int(_rettangolo.size.x / PASSO)
	var a := int(_rettangolo.size.y / PASSO)
	var tracce := PackedFloat32Array()
	tracce.resize(l * a)
	var posizioni := FormaDellAlbero.posizioni()
	for n in Albero.NODI_DELL_ALBERO:
		var id: String = n["id"]
		var g: String = n.get("genitore", "")
		_traccia(tracce, l, [posizioni[id]])
		if g == "":
			continue
		var percorso := FormaDellAlbero.percorso(id)
		_traccia(tracce, l, Array(percorso) if not percorso.is_empty() else [posizioni[g], posizioni[id]])
	var bracci := tracce.duplicate()
	_sfuma(bracci, l, a, SFUMA_I_BRACCI)
	var alone := tracce
	_sfuma(alone, l, a, SFUMA_L_ALONE)
	_normalizza(bracci)
	_normalizza(alone)
	var immagine := Image.create(l, a, false, Image.FORMAT_RGBA8)
	for y in a:
		for x in l:
			var i := y * l + x
			immagine.set_pixel(x, y, Color(bracci[i], alone[i], 0.0, 1.0))
	_forma = ImageTexture.create_from_image(immagine)


## Traccia una linea spezzata nelle tracce, un punto ogni passo dell'immagine. Un punto gia tracciato non si somma: le
## linee che passano tutte nello stesso posto (lungo la barra) non diventano piu forti.
static func _traccia(tracce: PackedFloat32Array, l: int, punti: Array) -> void:
	if punti.size() == 1:
		var q := _nell_immagine(punti[0])
		tracce[q.y * l + q.x] = 1.0
		return
	for k in range(1, punti.size()):
		var da: Vector2 = punti[k - 1]
		var a: Vector2 = punti[k]
		var passi := maxi(int(da.distance_to(a) / PASSO), 1)
		for s in passi + 1:
			var q := _nell_immagine(da.lerp(a, float(s) / passi))
			tracce[q.y * l + q.x] = 1.0


static func _nell_immagine(punto: Vector2) -> Vector2i:
	var q := ((punto - _rettangolo.position) / PASSO).floor()
	var l := int(_rettangolo.size.x / PASSO)
	var a := int(_rettangolo.size.y / PASSO)
	return Vector2i(clampi(int(q.x), 0, l - 1), clampi(int(q.y), 0, a - 1))


## Tre passate di media su un quadrato, per righe e per colonne: con le somme che scorrono costa poco anche in GDScript.
static func _sfuma(dati: PackedFloat32Array, l: int, a: int, raggio: int) -> void:
	var largo := 2 * raggio + 1
	var riga := PackedFloat32Array()
	for passata in 3:
		riga.resize(l)
		for y in a:
			var somma := 0.0
			for x in range(-raggio, raggio + 1):
				somma += dati[y * l + x] if x >= 0 and x < l else 0.0
			for x in l:
				riga[x] = somma / largo
				var esce := x - raggio
				var entra := x + raggio + 1
				somma += (dati[y * l + entra] if entra < l else 0.0) - (dati[y * l + esce] if esce >= 0 else 0.0)
			for x in l:
				dati[y * l + x] = riga[x]
		riga.resize(a)
		for x in l:
			var somma := 0.0
			for y in range(-raggio, raggio + 1):
				somma += dati[y * l + x] if y >= 0 and y < a else 0.0
			for y in a:
				riga[y] = somma / largo
				var esce := y - raggio
				var entra := y + raggio + 1
				somma += (dati[entra * l + x] if entra < a else 0.0) - (dati[esce * l + x] if esce >= 0 else 0.0)
			for y in a:
				dati[y * l + x] = riga[y]


## Il centro della macchia di un punto solo, dopo la sfumatura.
static func _picco(raggio: int) -> float:
	var lato := 6 * raggio + 3
	var d := PackedFloat32Array()
	d.resize(lato * lato)
	d[(lato / 2) * lato + lato / 2] = 1.0
	_sfuma(d, lato, lato, raggio)
	return d[(lato / 2) * lato + lato / 2]


## Porta i valori tra 0 e 1, con il piu alto a 1; la radice alza le parti deboli, perche l'alone si veda anche lontano.
static func _normalizza(dati: PackedFloat32Array) -> void:
	var massimo := 0.0
	for v in dati:
		massimo = maxf(massimo, v)
	if massimo <= 0.0:
		return
	for i in dati.size():
		dati[i] = sqrt(dati[i] / massimo)


static func _immagine(dati: PackedFloat32Array, l: int, a: int) -> Image:
	var bytes := PackedByteArray()
	bytes.resize(l * a)
	for i in dati.size():
		bytes[i] = int(clampf(dati[i], 0.0, 1.0) * 255.0)
	return Image.create_from_data(l, a, false, Image.FORMAT_L8, bytes)
