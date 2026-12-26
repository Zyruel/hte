class_name FondaleDellaDiscesa
extends Node2D
## Il fondale della discesa (prompt 138, R-COS-1925, R-COS-1938): il cielo con le sue stelle, i cinque strati della stella di
## roccia a facce piatte, la meta di sotto della stella finche non esplode, le schegge quando e esplosa, e sopra tutto gli
## scenari dei capitoli (scenari_dei_capitoli.gd). Sta sotto i legami e i nodi di AlberoDisegnato, in punti della discesa:
## scorrere lo sposta, senza ridisegnarlo. Si rifa solo quando cambia quali zone sono accese.
## Il cielo lo disegna lui; il resto e diviso in parti, ognuna un nodo suo con un nome, nell'ordine in cui si disegnano:
## cosi un passaggio (passaggi_della_discesa.gd) muove, ingrandisce o fa comparire una parte senza rifare niente.
## Licenza: gli strati non sono in scala, e sono la cipolla dei libri; dal capitolo 2 la profondita e l'ordine del gioco.

## Il colore del cielo.
const C_CIELO := Color("#070b16")
## Il colore verso cui vanno le zone spente.
const C_SPENTO := Color("#121a2f")
## I colori delle schegge, dal nucleo verso fuori.
const C_SCHEGGE := [ColoriDegliOggetti.FERRO, ColoriDegliOggetti.STRATO_DI_SILICIO, ColoriDegliOggetti.STRATO_DI_CARBONIO,
	ColoriDegliOggetti.STRATO_DI_ELIO, ColoriDegliOggetti.STRATO_DI_IDROGENO]

## Le stelle del cielo, e le parti del fondale di adesso per nome.
var _cielo := ArrayMesh.new()
var _parti: Dictionary = {}
var _chiave := ""


## Si rifa se sono cambiate le zone accese (una per zona di ZoneDellAlbero) o il passaggio in corso, da 1 a 7 (0 nessuno):
## durante un passaggio restano anche le cose che alla fine spariscono, per esempio la galassia spenta sotto quella accesa.
func accendi(accese: Array, passaggio: int = 0) -> void:
	var chiave := str(accese) + str(passaggio)
	if chiave == _chiave:
		return
	_chiave = chiave
	_costruisci(accese, passaggio)
	queue_redraw()


## La parte con quel nome, o niente se adesso non c'e.
func parte(nome: String) -> MeshInstance2D:
	return _parti.get(nome)


## I nomi delle parti di adesso, nell'ordine in cui si disegnano.
func nomi_delle_parti() -> Array:
	return _parti.keys()


## Quanti vertici ha il fondale di adesso, per le prove.
func vertici() -> int:
	var tutti := _vertici_di(_cielo)
	for p: MeshInstance2D in _parti.values():
		tutti += _vertici_di(p.mesh)
	return tutti


static func _vertici_di(m: ArrayMesh) -> int:
	return 0 if m.get_surface_count() == 0 else m.surface_get_array_len(0)


func _draw() -> void:
	if _cielo.get_surface_count() > 0:
		draw_mesh(_cielo, null)


func _costruisci(accese: Array, passaggio: int) -> void:
	for p: MeshInstance2D in _parti.values():
		remove_child(p)
		p.free()
	_parti.clear()
	var cielo := PezziDelFondale.Tavolozza.new()
	_stelle_del_cielo(cielo)
	_cielo = cielo.forma()
	var parti := []
	# La stella si apre e la prima zona sotto gli strati.
	var esplosa: bool = accese[ZoneDellAlbero.STRATI]
	if esplosa:
		_schegge(_nuova(parti, "schegge"))
	# Finche non esplode, sotto il nucleo si vede l'altra meta della stella, chiusa e piu scura: da quando il giocatore
	# arriva al silicio. Durante l'esplosione c'e ancora, finche non si rompe.
	if (not esplosa or passaggio == 1) and accese[3]:
		var meta := _nuova(parti, "meta_chiusa")
		for i in range(2, 4):
			_strato(meta, i, Color(ZoneDellAlbero.ZONE[i]["colore"]).lerp(C_SPENTO, 0.45), 90 + i, true)
	var strati := _nuova(parti, "strati")
	for i in ZoneDellAlbero.STRATI:
		var colore: Color = ZoneDellAlbero.ZONE[i]["colore"]
		if not accese[i]:
			colore = colore.lerp(C_SPENTO, 0.87)
		if i < ZoneDellAlbero.STRATI - 1:
			_strato(strati, i, colore, 11 * (i + 1), false)
		else:
			PezziDelFondale.sfera(strati, FormaDellAlbero.CENTRO_DELLA_STELLA, 172.0, colore, 5, 4)
	ScenariDeiCapitoli.aggiungi(parti, accese, passaggio)
	for coppia in parti:
		var p := MeshInstance2D.new()
		p.name = coppia[0]
		p.mesh = coppia[1].forma()
		add_child(p)
		_parti[coppia[0]] = p


static func _nuova(parti: Array, nome: String) -> PezziDelFondale.Tavolozza:
	var t := PezziDelFondale.Tavolozza.new()
	parti.append([nome, t])
	return t


## Le stelline del cielo: poche in cima, sopra l'Idrogeno, e molte sotto la stella.
static func _stelle_del_cielo(t: PezziDelFondale.Tavolozza) -> void:
	for i in 26:
		t.aggiungi(ColoriDegliOggetti.STELLE_LONTANE, PezziDelFondale.rombo(PezziDelFondale.caso(i + 1) * 360.0,
			PezziDelFondale.caso(i + 90) * 158.0, 1.0 + PezziDelFondale.caso(i + 40) * 1.6))
	for i in 330:
		var y := 2100.0 + PezziDelFondale.caso(i + 300) * 4940.0
		var colore := ColoriDegliOggetti.STELLE_LONTANE if PezziDelFondale.caso(i) > 0.7 \
			else ColoriDegliOggetti.STELLE_LONTANE_DEBOLI
		t.aggiungi(colore, PezziDelFondale.rombo(PezziDelFondale.caso(i + 501) * 360.0, y,
			0.9 + PezziDelFondale.caso(i + 7) * 1.5))


## Lo strato i della stella, tra il suo raggio e quello dello strato dopo: quadri tra due archi, ognuno tagliato in due
## triangoli con un tono suo. "sotto" vero: la meta di sotto della stella.
static func _strato(t: PezziDelFondale.Tavolozza, i: int, colore: Color, seme: int, sotto: bool) -> void:
	var fuori: float = ZoneDellAlbero.ZONE[i]["raggio"]
	var dentro: float = ZoneDellAlbero.ZONE[i + 1]["raggio"]
	var perno := PI / 2.0 if sotto else -PI / 2.0
	var mezzo := asin(minf(1.0, 205.0 / dentro)) + 0.02
	var passi := maxi(5, roundi(2.0 * mezzo * fuori / 74.0))
	var file := maxi(1, roundi((fuori - dentro) / 118.0))
	# Il punto della fila f, al passo j: le file di dentro e di fuori stanno sul cerchio, quelle in mezzo sono mosse.
	var punto := func(f: int, j: int) -> Vector2:
		var r := dentro + (fuori - dentro) * f / file
		var sul_bordo := f == 0 or f == file
		var sposta := 0.0 if sul_bordo else (PezziDelFondale.caso(seme + f * 13 + j) - 0.5) * 0.6
		var a := perno - mezzo + 2.0 * mezzo * (j + sposta) / passi
		return PezziDelFondale.polo(r if sul_bordo else r + (PezziDelFondale.caso(seme + f * 5 + j * 3) - 0.5) * 40.0, a)
	for f in file:
		for j in passi:
			var a: Vector2 = punto.call(f, j)
			var b: Vector2 = punto.call(f, j + 1)
			var c: Vector2 = punto.call(f + 1, j + 1)
			var d: Vector2 = punto.call(f + 1, j)
			var facce := [[a, b, c], [a, c, d]] if PezziDelFondale.caso(seme + j * 17 + f * 71) > 0.5 \
				else [[a, b, d], [b, c, d]]
			for k in facce.size():
				var x: float = (facce[k][0].x + facce[k][1].x + facce[k][2].x) / 3.0
				var v := roundf(((FormaDellAlbero.CENTRO_DELLA_STELLA.x - x) / 420.0
					+ (PezziDelFondale.caso(seme + j * 3 + f * 11 + k * 5) - 0.5) * 0.8) * 5.0) / 5.0
				t.aggiungi(colore.lerp(Stile.C_LUCE_DEL_TERRENO, v * 0.3) if v > 0.0
					else colore.lerp(PezziDelFondale.C_OMBRA_DELLE_FACCE, -v * 0.36), facce[k])


## La meta di sotto della stella esplosa: schegge dei cinque colori, sempre piu piccole e spente allontanandosi.
static func _schegge(t: PezziDelFondale.Tavolozza) -> void:
	var n := 0
	for g in 6:
		var distanza := 214.0 + g * 88.0
		var quante := 9 + g * 3
		for i in quante:
			n += 1
			var a := PI * (0.04 + 0.92 * (i + 0.5) / quante) + (PezziDelFondale.caso(n) - 0.5) * 0.12
			var c := PezziDelFondale.polo(distanza + (PezziDelFondale.caso(n * 3) - 0.5) * 60.0, a)
			if c.x < -50.0 or c.x > 410.0:
				continue
			var s := (48.0 - g * 6.2) * (0.6 + PezziDelFondale.caso(n * 7) * 0.7)
			var giro := a + (PezziDelFondale.caso(n * 5) - 0.5) * 0.9
			var quale := g + (0 if PezziDelFondale.caso(n * 11) > 0.6 else 1) - (1 if PezziDelFondale.caso(n * 13) > 0.8 else 0)
			var colore: Color = C_SCHEGGE[clampi(quale, 0, C_SCHEGGE.size() - 1)]
			var vertici := []
			for p: Vector2 in [Vector2(1.25, 0.0), Vector2(0.35, 0.62), Vector2(-0.8, 0.44), Vector2(-0.95, -0.38),
					Vector2(0.25, -0.66)]:
				vertici.append(c + p.rotated(giro) * s)
			var punta := c - Vector2(s * 0.12, s * 0.15)
			var sfuma := maxf(0.0, (g - 2) * 0.13)
			for k in vertici.size():
				var p: Vector2 = vertici[k]
				var q: Vector2 = vertici[(k + 1) % vertici.size()]
				var verso := (p + q) / 2.0 - c
				var luce := (-verso.x * 0.5 - verso.y * 0.8) / s
				var tono := colore.lerp(Color.WHITE, 0.22) if luce > 0.1 else (colore if luce > -0.25
					else colore.lerp(PezziDelFondale.C_OMBRA_DELLE_FACCE, 0.42))
				t.aggiungi(tono.lerp(C_CIELO, sfuma), [p, q, punta])
