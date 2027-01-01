class_name ImmaginiDelleGalassie
extends RefCounted
## Le immagini degli album Galassia e Ragnatela cosmica (da R-COS-2361 a R-COS-1329, R-COS-2359): le galassie, le nubi, gli
## aloni e la ragnatela sono gas e stelle lontane, cioe veli e grani finissimi; hanno le facce solo le poche stelle che si
## vedono da vicino e la sfera del fondo cosmico. Le misure vengono da FormeDelleVoci; i colori da ColoriDegliOggetti.

const VECCHIE := ColoriDegliOggetti.STELLE_VECCHIE
const ARANCIO := ColoriDegliOggetti.STELLE_ARANCIO
const GIOVANI := ColoriDegliOggetti.STELLE_GIOVANI
const ROSA := ColoriDegliOggetti.NUBI_ROSA
const CALDE := ColoriDegliOggetti.STELLE_CALDISSIME
const AZZURRO := Color("#6f86dc")
const SPENTO := Color("#2b3778")
const VIOLA := Color("#a06bd8")
const FILI := ColoriDegliOggetti.GAS_DEI_FILI
const OSCURO := Color("#4a5fae")
## Le curve e i posti che servono anche ai moti (moti_della_galassia.gd, moti_della_ragnatela.gd): le due correnti dell'alone
## di stelle, la scia della nana in arrivo, i due filamenti, la coda della galassia spogliata, e le prime galassie, ognuna
## con la sua grandezza.
const CORRENTI: Array[PackedVector3Array] = [
	[Vector3(-0.25, 1.1, 0.0), Vector3(-0.85, 0.6, 0.2), Vector3(-0.9, -0.3, 0.3), Vector3(-0.2, -0.85, 0.3), Vector3(0.7, -0.75, 0.0)],
	[Vector3(0.95, 0.75, -0.2), Vector3(1.05, 0.1, 0.0), Vector3(0.6, -0.4, 0.2)]]
const SCIA_DELLA_NANA: PackedVector3Array = [Vector3(-0.1, 1.08, -0.4), Vector3(-0.85, 0.75, 0.0), Vector3(-0.92, -0.1, 0.5), Vector3(-0.2, -0.8, 0.6),
	Vector3(0.8, -0.7, 0.2), Vector3(1.12, 0.1, -0.3)]
const CURVA_DEL_FILAMENTO: PackedVector3Array = [Vector3(-1.08, -0.42, 0.0), Vector3(-0.5, 0.12, 0.0), Vector3(0.1, 0.16, 0.0), Vector3(0.6, -0.12, 0.0),
	Vector3(1.08, 0.36, 0.0)]
const CURVA_DEL_GAS: PackedVector3Array = [Vector3(-1.1, -0.3, 0.0), Vector3(-0.35, 0.12, 0.0), Vector3(0.35, -0.06, 0.0), Vector3(1.1, 0.3, 0.0)]
const CODA_DELLA_SPOGLIATA: PackedVector3Array = [Vector3(0.2, -0.1, 0.0), Vector3(-0.3, 0.3, 0.0), Vector3(-0.75, 0.62, 0.0), Vector3(-1.12, 1.0, 0.0)]
const PRIME_GALASSIE := [[Vector3(-0.5, 0.45, 0.0), 0.4], [Vector3(0.5, -0.35, 0.0), 0.5], [Vector3(0.62, 0.68, 0.0), 0.24], [Vector3(-0.62, -0.62, 0.0), 0.28]]

static var _s: Scultura


static func galassia(quale: String) -> Node3D:
	_s = Scultura.new(17 + quale.length() * 41)
	var piano := Scultura.piano()
	_disegni()[quale].call(piano[1])
	return piano[0]


## I disegni di questo file, per nome: quello che FormeDelleVoci chiama "disegno".
static func _disegni() -> Dictionary:
	return {
		"disco_spesso": _disco_spesso, "disco_sottile": _disco_sottile, "barra": _barra,
		"bracci_a_spirale": _bracci_a_spirale, "intera": _intera, "popolazione_iii": _popolazione_iii,
		"popolazione_ii": _popolazione_ii, "popolazione_i": _popolazione_i, "prime_galassie": _prime_galassie,
		"ammasso_globulare": _ammasso_globulare, "ammasso_aperto": _ammasso_aperto,
		"alone_stellare": _alone_stellare, "nana_satellite": _nana_satellite, "nube_molecolare": _nube_molecolare,
		"alone_oscuro": _alone_oscuro, "bolle_di_fermi": _bolle_di_fermi,
		"buco_nero_centrale": _buco_nero_centrale, "nana_in_arrivo": _nana_in_arrivo, "fusione": _fusione,
		"luce_piu_antica": _luce_piu_antica, "filamento": _filamento, "gas_dei_filamenti": _gas_dei_filamenti,
		"bolla_che_si_svuota": _bolla_che_si_svuota, "nostro_gruppo": _nostro_gruppo,
		"galassia_tonda": _galassia_tonda, "nodo_che_brilla": _nodo_che_brilla, "spogliata": _spogliata,
		"grande_attrattore": _grande_attrattore, "laniakea": _laniakea,
		"ammasso_in_collisione": _ammasso_in_collisione, "scontro_tra_nodi": _scontro_tra_nodi,
		"due_galassie_una": _due_galassie_una}


# ---------- i pezzi ----------

static func _punto() -> Vector3:
	return Vector3(_s.raccolto(), _s.raccolto(), _s.raccolto())


## Il gas o le stelle lontane; "nome" se il moto della voce li muove da soli (moti_delle_voci.gd).
static func _gas(g: Node3D, ciuffi: Array, velo := 0.12, stirati := 1.8, grani := 26, sparsi := 2.0, nome := "") -> void:
	var pezzo := _s.gas(g, ciuffi, grani, 3, sparsi, stirati, velo)
	if nome != "":
		pezzo.name = nome


## Una stella vista da vicino, a facce.
## Le stelle di una figura si chiamano "stella 0", "stella 1" e cosi via.
static func _stella(g: Node3D, dove: Vector3, r: float, colore: Color) -> void:
	var quale := 0
	while g.has_node("stella %d" % quale):
		quale += 1
	_s.corpo(Scultura.parte("stella %d" % quale, g, dove), r, func(d: Vector3) -> Color:
		return Scultura.tra(colore.darkened(0.12), colore.lightened(0.25), Scultura.macchie(d, 2.4, dove.x * 9.0)), 0.45, 3 if r > 0.05 else 1)


## Un disco che si spegne verso il bordo: "scala" e a che raggio la luce cala di e volte, "alto" quanto e spesso.
static func _disco(scala: float, fin_dove: float, alto: float, colore: Callable, quanti: int, raggio := 3.0) -> Array:
	var ciuffi := []
	while ciuffi.size() < quanti:
		var q := -scala * log(maxf(_s.a_caso() * _s.a_caso(), 1e-6))
		if q > fin_dove:
			continue
		var a := _s.a_caso() * TAU
		ciuffi.append([Vector3(q * cos(a), q * sin(a), alto * _s.raccolto()), raggio * (0.85 + 1.1 * q / fin_dove), colore.call(q / fin_dove), a + PI / 2.0])
	return ciuffi


## I bracci a spirale logaritmica, con l'avvolgimento dei dati.
static func _bracci(quanti: int, da: float, fino_a: float, colore: Callable, ciuffi_l_uno: int, largo := 0.045) -> Array:
	var ciuffi := []
	var stretta := tan(deg_to_rad(float(FormeDelleVoci.MISURE_DELLA_GALASSIA["avvolgimento_dei_bracci"]) * 1.35))
	for b in quanti:
		for _i in ciuffi_l_uno:
			var t := _s.a_caso()
			var q := lerpf(da, fino_a, t)
			var a := TAU * b / quanti + log(q / da) / stretta + largo * _s.raccolto() / q
			var dove := q + largo * 0.6 * _s.raccolto()
			ciuffi.append([Vector3(dove * cos(a), dove * sin(a), 0.012 * _s.raccolto()), 1.6 + 1.6 * t, colore.call(t), a + PI / 2.0 - 0.2])
	return ciuffi


static func _barra_di_stelle(lunga: float, colore: Callable, quanti: int) -> Array:
	var ciuffi := []
	for _i in quanti:
		var x := lunga * clampf(0.55 * _s.raccolto(), -1.0, 1.0)
		ciuffi.append([Vector3(x, 0.24 * lunga * _s.raccolto() * (1.0 - 0.5 * absf(x / lunga)), 0.03 * _s.raccolto()).rotated(Vector3.BACK, 0.5),
			2.2, colore.call(absf(x / lunga)), 0.5])
	return ciuffi


## Una nube tonda di stelle, piu fitta in centro.
static func _palla(centro: Vector3, r: float, colore: Callable, quanti: int, raggio := 2.4, stretta := 1.8) -> Array:
	var ciuffi := []
	for _i in quanti:
		var q := pow(_s.a_caso(), stretta)
		ciuffi.append([centro + _s.direzione() * r * q, raggio * (0.8 + 1.4 * q), colore.call(q), null])
	return ciuffi


## I granelli lungo una curva: le correnti di stelle, le code. "quale" e il numero della strada tra quelle dello stesso gas.
static func _corrente(curva: PackedVector3Array, largo: float, colore: Callable, quanti: int, raggio := 1.6, quale := 0) -> Array:
	var ciuffi := []
	for _i in quanti:
		var t := _s.a_caso()
		var qui := Scultura.sulla_curva(curva, t)
		var poi := Scultura.sulla_curva(curva, minf(t + 0.02, 1.0)) - Scultura.sulla_curva(curva, maxf(t - 0.02, 0.0))
		ciuffi.append([qui + _punto() * largo, raggio, Scultura.sulla_strada(colore.call(t), quale, t), atan2(poi.y, poi.x)])
	return ciuffi


static func _vecchie(q: float) -> Color:
	return Scultura.tra(ColoriDegliOggetti.STELLE_DELLA_NANA_IN_ARRIVO, Color("#c9743c"), q * 0.9 + 0.5 * (_s.a_caso() - 0.4))


static func _spente(q: float) -> Color:
	return Scultura.tra(Color("#5a5f9c"), SPENTO, q + 0.3 * (_s.a_caso() - 0.5))


static func _colori_dei_bracci(t: float) -> Color:
	var sorte := _s.a_caso()
	if sorte < 0.13:
		return ROSA
	return GIOVANI if sorte < 0.36 else Scultura.tra(AZZURRO, VIOLA, t * 0.9 * _s.a_caso())


static func _di_tre_quarti(g: Node3D, x := -0.95) -> Node3D:
	return Scultura.parte("piano", g, Vector3.ZERO, Vector3(x, 0.22, 0.25))


## La Galassia intera e piccola, per le voci dove sta al centro o accanto.
static func _piccola(g: Node3D, dove: Vector3, r: float, giri: Vector3, vecchia := false, nome := "galassia") -> void:
	var n := Scultura.parte(nome, g, dove, giri)
	n.scale = Vector3.ONE * r
	_gas(n, _disco(0.26, 1.0, 0.04, func(q: float) -> Color: return _vecchie(q) if vecchia else Scultura.tra(ColoriDegliOggetti.STELLE_DELLA_NANA_IN_ARRIVO, AZZURRO, q * 2.4), 170, 5.0)
		+ ([] if vecchia else _bracci(2, 0.22, 0.95, _colori_dei_bracci, 90, 0.07)), 0.16, 1.8, 10)


## Una galassia che si vede solo durante un moto (pezzi_dei_moti.gd).
static func piccola_per_un_moto(g: Node3D, r: float, giri: Vector3, vecchia: bool) -> Node3D:
	_s = Scultura.new(int(r * 100.0) + (7 if vecchia else 3))
	var n := Scultura.nodo(g)
	_piccola(n, Vector3.ZERO, r, giri, vecchia, "@dentro")
	return n


# ---------- la Galassia ----------

## Le lunghezze della Galassia nel riquadro: quante unita per mille anni luce.
static func _scala() -> float:
	return 1.16 / float(FormeDelleVoci.MISURE_DELLA_GALASSIA["raggio_del_disco"])


static func _disco_spesso(g: Node3D) -> void:
	var m := FormeDelleVoci.MISURE_DELLA_GALASSIA
	var n := _di_tre_quarti(g, -1.4)
	_gas(n, _disco(m["scala_del_disco_sottile"] * _scala(), 1.16, 0.012, _spente, 420), 0.1, 1.8, 26, 2.0, "disco")
	_gas(n, _disco(m["scala_del_disco_spesso"] * _scala(), 1.0, m["altezza_del_disco_spesso"] * _scala() * 2.0, _vecchie, 900, 2.8), 0.11, 1.0, 26, 2.0, "vecchie")


static func _disco_sottile(g: Node3D) -> void:
	var m := FormeDelleVoci.MISURE_DELLA_GALASSIA
	var n := _di_tre_quarti(g, -1.3)
	_gas(n, _disco(m["scala_del_disco_sottile"] * _scala() * 1.3, 1.16, m["altezza_del_disco_sottile"] * _scala() * 0.6, func(q: float) -> Color:
		return Scultura.tra(ColoriDegliOggetti.BIANCO_DELLA_GALASSIA, AZZURRO, q * 1.9), 900), 0.12, 1.8, 26, 2.0, "disco")
	_gas(n, _bracci(m["bracci"], 0.2, 1.14, _colori_dei_bracci, 200), 0.1, 1.8, 26, 2.0, "bracci")


static func _barra(g: Node3D) -> void:
	var n := _di_tre_quarti(g)
	var m := FormeDelleVoci.MISURE_DELLA_GALASSIA
	var lunga := float(m["semilunghezza_della_barra"]) * _scala()
	_gas(n, _bracci(m["bracci"], lunga, 1.14, _spente, 210), 0.11, 1.8, 26, 2.0, "bracci")
	_gas(n, _barra_di_stelle(lunga * 1.35, func(q: float) -> Color: return Scultura.tra(ColoriDegliOggetti.LUCE_CALDA, Color("#f0a350"), q), 420), 0.2, 2.2, 32, 2.0, "barra")


static func _bracci_a_spirale(g: Node3D) -> void:
	var m := FormeDelleVoci.MISURE_DELLA_GALASSIA
	var n := _di_tre_quarti(g)
	_gas(n, _disco(0.2, 0.36, 0.03, _spente, 160), 0.1, 1.8, 26, 2.0, "cuore")
	_gas(n, _bracci(m["bracci"], 0.2, 1.14, _colori_dei_bracci, 380), 0.13, 2.0, 30, 2.0, "bracci")


## La galassia a disco della Ragnatela: tutta insieme, con il cuore caldo.
static func _intera(g: Node3D) -> void:
	_s.gas(_di_tre_quarti(g), ImmaginiDeiDestini.spirale(_s, 1500), 28, 3, 2.0, 1.9, 0.13).name = "spirale"


static func _popolazione_iii(g: Node3D) -> void:
	var nebbia := []
	for q in [[Vector3(-0.42, 0.3, 0.0), 0.44], [Vector3(0.6, 0.62, -0.3), 0.26], [Vector3(0.5, -0.42, 0.1), 0.36], [Vector3(-0.55, -0.72, -0.2), 0.2]]:
		nebbia.append_array(_palla(q[0], float(q[1]) * 1.9, func(t: float) -> Color: return Scultura.tra(CALDE, SPENTO, t), 130, 4.6, 0.8))
		_stella(g, q[0], q[1], ColoriDegliOggetti.STELLA_CALDISSIMA.lightened(0.15))
	_gas(g, nebbia, 0.09, 1.0, 12, 2.0, "nebbia")


static func _popolazione_ii(g: Node3D) -> void:
	_piccola(g, Vector3.ZERO, 0.5, Vector3(-1.2, 0.2, 0.2), true)
	_gas(g, _palla(Vector3.ZERO, 1.15, _vecchie, 520, 2.2, 1.1), 0.03, 1.0, 9, 3.0, "alone")
	for i in 22:
		_stella(g, _s.direzione() * (0.35 + 0.75 * _s.a_caso()), 0.025 + 0.03 * pow(_s.a_caso(), 2.0), ARANCIO if i % 3 else ColoriDegliOggetti.GIGANTE_ROSSA)


static func _popolazione_i(g: Node3D) -> void:
	var n := _di_tre_quarti(g, -1.1)
	_gas(n, _disco(0.4, 1.15, 0.03, func(q: float) -> Color: return Scultura.tra(ColoriDegliOggetti.BIANCO_DELLA_GALASSIA, AZZURRO, q * 1.6), 600), 0.09, 1.8, 26, 2.0, "disco")
	_gas(n, _palla(Vector3(0.6, 0.35, 0.0), 0.16, func(_q: float) -> Color: return ROSA, 60) + _palla(Vector3(-0.55, -0.5, 0.0), 0.2,
		func(_q: float) -> Color: return ROSA, 70), 0.18, 1.8, 26, 2.0, "nidi")
	for i in 34:
		var a := _s.a_caso() * TAU
		var q := 0.25 + 0.8 * sqrt(_s.a_caso())
		_stella(n, Vector3(q * cos(a), q * sin(a), 0.05), 0.02 + 0.045 * pow(_s.a_caso(), 2.0), [CALDE, GIOVANI, ColoriDegliOggetti.BIANCO_DELLA_GALASSIA][i % 3])


static func _prime_galassie(g: Node3D) -> void:
	var quale := 0
	for q in PRIME_GALASSIE:
		var ciuffi := []
		for _k in 6:
			var grumo: Vector3 = q[0] + Vector3(_s.raccolto(), _s.raccolto(), 0.0) * float(q[1]) * 0.36
			ciuffi.append_array(_palla(grumo, float(q[1]) * 0.55, func(t: float) -> Color:
				return ROSA if _s.a_caso() < 0.1 else Scultura.tra(Color("#dfe6ff"), AZZURRO, t * 1.5), 60, 2.2))
		_gas(g, ciuffi, 0.13, 1.2, 26, 2.0, "galassia %d" % quale)
		quale += 1


static func _ammasso_globulare(g: Node3D) -> void:
	_gas(g, _palla(Vector3.ZERO, 1.12, _vecchie, 1100, 1.6, 2.1), 0.05, 1.0, 14, 2.4, "palla")
	for i in 46:
		var q := pow(_s.a_caso(), 1.4)
		_stella(g, _s.direzione() * q, 0.02 + 0.03 * pow(_s.a_caso(), 3.0), [VECCHIE, ARANCIO, ColoriDegliOggetti.GIGANTE_ROSSA, ColoriDegliOggetti.BIANCO_DELLA_GALASSIA][i % 4])


static func _ammasso_aperto(g: Node3D) -> void:
	_gas(g, _palla(Vector3.ZERO, 1.0, func(q: float) -> Color: return Scultura.tra(AZZURRO, SPENTO, q), 260, 5.0, 0.8), 0.06, 1.8, 14, 2.0, "nube")
	for i in 30:
		var grande := i < 9
		var d := _s.direzione() * (0.2 + 0.72 * _s.a_caso())
		_stella(g, d, 0.09 + 0.06 * _s.a_caso() if grande else 0.025 + 0.03 * _s.a_caso(), GIOVANI if grande or i % 3 else ColoriDegliOggetti.BIANCO_DELLA_GALASSIA)


static func _alone_stellare(g: Node3D) -> void:
	_piccola(g, Vector3.ZERO, 0.46, Vector3(-1.2, 0.2, 0.2))
	_gas(g, _palla(Vector3.ZERO, 1.16, _vecchie, 420, 2.0, 1.0), 0.03, 1.0, 8, 3.2, "alone")
	_gas(g, _corrente(CORRENTI[0],
		0.03, func(_t: float) -> Color: return VECCHIE, 260)
		+ _corrente(CORRENTI[1], 0.035, func(_t: float) -> Color: return ARANCIO, 130, 1.6, 1), 0.12, 2.4, 26, 2.0, "correnti")


static func _nana_satellite(g: Node3D) -> void:
	var n := Scultura.parte("nana", g, Vector3.ZERO, Vector3(-0.4, 0.2, -0.35))
	_gas(n, _palla(Vector3.ZERO, 1.05, func(q: float) -> Color: return Scultura.tra(ColoriDegliOggetti.BIANCO_DELLA_GALASSIA, AZZURRO, q * 1.5), 560, 3.0, 1.5)
		+ _barra_di_stelle(0.62, func(_q: float) -> Color: return VECCHIE, 260), 0.1, 1.6, 26, 2.0, "stelle")
	_gas(n, _palla(Vector3(0.52, 0.28, 0.1), 0.2, func(q: float) -> Color: return Scultura.tra(Color("#ffd0dc"), ColoriDegliOggetti.TARANTOLA, q * 2.0), 170, 2.0), 0.22, 1.4, 26, 2.0, "tarantola")
	_gas(n, _palla(Vector3(-0.45, 0.4, 0.1), 0.1, func(_q: float) -> Color: return ROSA, 40, 1.8), 0.2, 1.8, 26, 2.0, "nido")


static func _nube_molecolare(g: Node3D) -> void:
	var fila := [Color("#8d6a70"), Color("#6a4c5c"), Color("#4a3f66"), Color("#36456a")]
	var ciuffi := _corrente([Vector3(-1.05, 0.55, 0.0), Vector3(-0.45, 0.3, 0.0), Vector3(0.1, 0.05, 0.0), Vector3(0.6, -0.42, 0.0), Vector3(1.05, -0.5, 0.0)],
		0.17, func(_t: float) -> Color: return Scultura.lungo(fila, _s.a_caso()), 900, 4.6)
	_gas(g, ciuffi.filter(func(c): return Scultura.macchie(c[0], 2.6, 3.0) > 0.4), 0.16, 1.7, 20, 2.0, "nube")
	var quale := 0
	for q in [[Vector3(-0.3, 0.22, 0.3), 0.16], [Vector3(0.3, -0.16, 0.3), 0.12]]:
		_gas(g, _palla(q[0], q[1], func(t: float) -> Color: return Scultura.tra(Color("#ffe0e8"), ROSA, t * 2.0), 70, 2.0), 0.22, 1.8, 26, 2.0, "nido %d" % quale)
		quale += 1
		_stella(g, q[0] + Vector3(0.0, 0.0, 0.2), 0.045, GIOVANI)


## La materia oscura non si vede: un velo blu scuro, sempre piu rado, con la Galassia piccola nel mezzo (R-GEN-533).
static func _alone_oscuro(g: Node3D) -> void:
	_gas(g, _palla(Vector3.ZERO, 1.2, func(q: float) -> Color: return Scultura.tra(OSCURO, Color("#1f2a5c"), q), 900, 6.0, 0.8), 0.06, 1.0, 9, 2.4, "alone")
	_piccola(g, Vector3.ZERO, 0.17, Vector3(-1.1, 0.2, 0.2))


static func _bolle_di_fermi(g: Node3D) -> void:
	var alta := float(FormeDelleVoci.MISURE_DELLA_GALASSIA["altezza_delle_bolle"]) * _scala() * 1.7
	var bolle := []
	for verso in [1.0, -1.0]:
		for _i in 420:
			var d := _s.direzione()
			var largo: float = 0.42 * alta * (0.85 + 0.25 * d.y * verso)
			bolle.append([Vector3(d.x * largo, verso * alta * 0.52 + d.y * alta * 0.5, d.z * largo), 3.0,
				Scultura.tra(ColoriDegliOggetti.BOLLE_DI_FERMI, Color("#8a4fd0"), _s.a_caso() * 0.9), atan2(d.x, -d.y)])
	_gas(g, bolle, 0.08, 1.9, 16, 2.0, "bolle")
	var n := Scultura.parte("piano", g, Vector3.ZERO, Vector3(-1.46, 0.0, 0.0))
	_gas(n, _disco(0.34, 1.18, 0.02, func(q: float) -> Color: return Scultura.tra(ColoriDegliOggetti.STELLE_DELLA_NANA_IN_ARRIVO, AZZURRO, q * 1.8), 700, 2.4), 0.13, 1.8, 26, 2.0, "disco")


## Le orbite delle stelle attorno al buco nero centrale: quanto sono grandi, quanto allungate, come girate, e dove sta la
## stella nella figura ferma (l'angolo dal punto piu vicino).
const ORBITE_DEL_CENTRO := [[0.95, 0.8, Vector3(-0.7, 0.3, 0.4), 2.6], [0.8, 0.6, Vector3(-1.1, 0.2, 2.2), 1.9],
	[0.72, 0.72, Vector3(0.6, 0.5, 4.1), 3.6], [0.9, 0.45, Vector3(-0.3, -0.7, 5.3), 2.9]]


## Il buco nero centrale (R-COS-1328): l'ombra con il suo gas, e le stelle che le girano vicino su orbite molto allungate,
## con il buco nero in un fuoco. Licenza: le orbite vere sono migliaia di volte piu larghe dell'ombra.
static func _buco_nero_centrale(g: Node3D) -> void:
	var piccolo := Scultura.parte("buco", g)
	piccolo.scale = Vector3.ONE * 0.42
	ImmaginiDeiDestini.pozzo(_s, piccolo)
	var quale := 0
	for o in ORBITE_DEL_CENTRO:
		var a: float = o[0]
		var e: float = o[1]
		var n := Scultura.parte("orbita %d" % quale, g, Vector3.ZERO, o[2])
		quale += 1
		var dove := func(nu: float) -> Vector3: return Vector3(cos(nu), sin(nu), 0.0) * a * 0.72 * (1.0 - e * e) / (1.0 + e * cos(nu))
		var dentro := PackedVector3Array()
		var fuori := PackedVector3Array()
		for i in 72:
			var p: Vector3 = dove.call(TAU * i / 72.0)
			dentro.append(p * (1.0 - 0.005 / p.length()))
			fuori.append(p * (1.0 + 0.005 / p.length()))
		_s.cuci(dentro, fuori, Color("#6f7aa6"), 0.4)
		_s.in_un_pezzo(n)
		_stella(n, dove.call(o[3]), 0.06, CALDE)
		n.get_node("stella 0").name = "astro %d" % (quale - 1)


## Una galassia nana che la Galassia si sta portando via, con la sua corrente di stelle.
static func _nana_in_arrivo(g: Node3D) -> void:
	_piccola(g, Vector3(0.12, -0.05, 0.0), 0.72, Vector3(-1.1, 0.2, 0.25))
	_gas(g, _corrente(SCIA_DELLA_NANA,
		0.03, func(t: float) -> Color: return Scultura.tra(ColoriDegliOggetti.STELLE_DELLA_NANA_IN_ARRIVO, Color("#c98f5a"), absf(t - 0.35) * 1.5), 520), 0.12, 2.4, 26, 2.0, "scia")
	_gas(g, _palla(Vector3(-0.93, 0.12, 0.5), 0.2, func(_q: float) -> Color: return ColoriDegliOggetti.STELLE_DELLA_NANA_IN_ARRIVO, 150, 2.0), 0.18, 1.8, 26, 2.0, "nana")


static func _fusione(g: Node3D) -> void:
	_piccola(g, Vector3(-0.16, -0.12, 0.0), 0.86, Vector3(-1.0, 0.2, 0.25))
	_gas(g, _palla(Vector3(0.42, 0.36, 0.3), 0.36, _vecchie, 260, 2.2)
		+ _corrente([Vector3(0.42, 0.36, 0.3), Vector3(0.8, 0.72, 0.2), Vector3(0.6, 1.05, 0.0), Vector3(0.0, 1.1, 0.0)], 0.04, _vecchie, 160, 1.6, 1)
		+ _corrente([Vector3(0.42, 0.36, 0.3), Vector3(0.1, 0.1, 0.3), Vector3(-0.35, -0.2, 0.3)], 0.05, func(_t: float) -> Color: return ROSA, 90), 0.14, 1.8, 26, 2.0, "scie")


# ---------- la Ragnatela ----------

## La luce piu antica (R-COS-649): la sfera del cielo con le macchie calde e fredde delle mappe, in falsi colori.
static func _luce_piu_antica(g: Node3D) -> void:
	_s.corpo(g, 1.12, func(d: Vector3) -> Color:
		return Scultura.lungo(ColoriDegliOggetti.FONDO_COSMICO, (0.6 * Scultura.macchie(d, 3.4, 4.0) + 0.4 * Scultura.macchie(d, 8.0, 9.0) - 0.27) * 2.1),
		0.25, 15, 0.45).name = "cielo"


static func _nodi_e_fili(g: Node3D, nodi: Array, fili: Array, velo := 0.15) -> void:
	_gas(g, ImmaginiDeiDestini.rete_di_gas(_s, nodi, fili), velo, 1.8, 26, 1.9, "fili")


## Le galassie, punti piccoli e chiari, sparse attorno a un posto o lungo una curva.
static func _galassie(g: Node3D, dove: Array, colore: Color, nome := "galassie") -> void:
	var ciuffi := []
	for p in dove:
		for _i in 5:
			ciuffi.append([p + _punto() * 0.012, 1.1, colore, _s.a_caso() * PI])
	_gas(g, ciuffi, 0.3, 1.6, 8, 1.4, nome)


static func _filamento(g: Node3D) -> void:
	var curva := CURVA_DEL_FILAMENTO
	_gas(g, _corrente(curva, 0.06, func(_t: float) -> Color: return Scultura.tra(VIOLA, FILI, _s.a_caso() * 1.4), 620, 3.0), 0.13, 2.0, 26, 2.0, "gas")
	var dove := []
	for _i in 70:
		dove.append(Scultura.sulla_curva(curva, _s.a_caso()) + _punto() * 0.05)
	for fine in [curva[0], curva[-1]]:
		for _i in 26:
			dove.append(fine + _punto() * 0.09)
	_galassie(g, dove, ColoriDegliOggetti.NODO_DEI_FILI)


## Il gas diffuso: largo e quasi trasparente, tra due nodi.
static func _gas_dei_filamenti(g: Node3D) -> void:
	var curva := CURVA_DEL_GAS
	_gas(g, _corrente(curva, 0.2, func(_t: float) -> Color: return Scultura.tra(FILI, Color("#2f7a9c"), _s.a_caso()), 820, 5.0), 0.12, 2.2, 12, 2.0, "gas")
	_galassie(g, [curva[0], curva[-1], curva[0] + Vector3(0.1, 0.1, 0.0), curva[-1] - Vector3(0.12, 0.02, 0.0)], ColoriDegliOggetti.NODO_DEI_FILI)


## Il vuoto: la bolla che si svuota, con le galassie spinte sulle pareti.
static func _bolla_che_si_svuota(g: Node3D) -> void:
	var ciuffi := []
	while ciuffi.size() < 1000:
		var d := _s.direzione()
		if Scultura.cresta(d, 1.9, 6.0) > 0.12 + 0.3 * _s.a_caso():
			continue
		ciuffi.append([d * (1.08 + 0.04 * _s.raccolto()), 2.6, Scultura.tra(VIOLA, FILI, _s.a_caso() * 1.5), atan2(d.x, -d.y)])
	_gas(g, ciuffi, 0.09, 1.9, 26, 2.0, "pareti")
	var dove := []
	for i in range(0, ciuffi.size(), 14):
		dove.append(ciuffi[i][0])
	_galassie(g, dove, ColoriDegliOggetti.NODO_DEI_FILI)


## Il nostro gruppo: le due galassie grandi, ingrandite (Licenza), e le piccole attorno.
static func _nostro_gruppo(g: Node3D) -> void:
	_piccola(g, Vector3(-0.56, -0.34, 0.0), 0.44, Vector3(-0.9, 0.3, 0.2), false, "la nostra")
	_piccola(g, Vector3(0.5, 0.36, 0.0), 0.62, Vector3(-1.15, 0.2, 0.7), false, "la vicina")
	for i in 16:
		var centro := Vector3(-0.56, -0.34, 0.0) if i % 2 else Vector3(0.5, 0.36, 0.0)
		_gas(g, _palla(centro + _s.direzione() * (0.35 + 0.4 * _s.a_caso()), 0.05, func(_q: float) -> Color: return VECCHIE, 14, 1.4), 0.16, 1.0, 26, 2.0, "piccola %d" % i)


## Una galassia ellittica E3: tonda e appena schiacciata, di stelle vecchie.
static func _galassia_tonda(g: Node3D) -> void:
	var n := Scultura.parte("piano", g, Vector3.ZERO, Vector3(0.0, 0.0, 0.35))
	n.scale = Vector3(1.0, 1.0 - float(FormeDelleVoci.MISURE_DELLA_RAGNATELA["schiacciamento_della_tonda"]), 1.0)
	_gas(n, _palla(Vector3.ZERO, 1.16, _vecchie, 1100, 3.4, 1.5), 0.1, 1.0, 22, 2.0, "stelle")


## L'ammasso: le galassie, e tra loro il gas caldo che brilla nei raggi X.
static func _nodo_che_brilla(g: Node3D) -> void:
	_gas(g, _palla(Vector3.ZERO, 0.95, func(q: float) -> Color: return Scultura.tra(ColoriDegliOggetti.GAS_DELL_AMMASSO, Color("#5a3a9c"), q * 1.2), 620, 5.4, 1.0), 0.09, 1.0, 12, 2.0, "gas")
	_gas(g, _palla(Vector3.ZERO, 0.2, _vecchie, 160, 2.0), 0.2, 1.0, 26, 2.0, "centro")
	for i in 30:
		var d := _s.direzione() * (0.2 + 0.92 * pow(_s.a_caso(), 0.8))
		_gas(Scultura.parte("galassia %d" % i, g, d, Vector3(_s.a_caso(), _s.a_caso(), _s.a_caso() * 3.0)), _disco(0.03, 0.085, 0.008, _vecchie if i % 4 else func(_q: float) -> Color: return GIOVANI, 16, 1.5), 0.24, 1.4)


## La galassia che ha perso il gas: il disco di stelle vecchie, e la coda di gas acceso dietro.
static func _spogliata(g: Node3D) -> void:
	var n := Scultura.parte("galassia", g, Vector3(0.36, -0.3, 0.0), Vector3(-0.95, 0.22, 0.25))
	_gas(n, _disco(0.2, 0.74, 0.02, _vecchie, 620, 2.6), 0.13)
	_gas(g, _corrente(CODA_DELLA_SPOGLIATA, 0.13,
		func(t: float) -> Color: return Scultura.tra(ROSA, Color("#8a4fd0"), t + 0.3 * (_s.a_caso() - 0.5)), 520, 3.4), 0.1, 2.6, 26, 2.0, "coda")


## Il nodo verso cui cade tutto: i fili che convergono, sempre piu chiari.
static func _grande_attrattore(g: Node3D) -> void:
	var nodi := [Vector3.ZERO]
	var fili := []
	for k in 7:
		var a := TAU * k / 7.0 + 0.3
		nodi.append(Vector3(cos(a), sin(a) * 0.95, 0.0) * (1.0 + 0.14 * (k % 2)))
		fili.append([k + 1, 0])
	_nodi_e_fili(g, nodi, fili, 0.12)
	_gas(g, _palla(Vector3.ZERO, 0.4, func(q: float) -> Color: return Scultura.tra(Color("#fff0d2"), Color("#e8894a"), q * 1.6), 420, 2.8), 0.16, 1.8, 26, 2.0, "nodo")


## Laniakea: i fili del nostro bacino, il suo bordo, e la Galassia vicino al bordo.
static func _laniakea(g: Node3D) -> void:
	var n := Scultura.parte("piano", g, Vector3.ZERO, Vector3(-0.35, 0.1, 0.0))
	var bordo := PackedVector3Array()
	for k in 72:
		var a := TAU * k / 72.0
		bordo.append(Vector3(cos(a) * 1.12, sin(a) * 0.98, 0.0) * (0.93 + 0.09 * sin(a * 3.0 + 1.0) + 0.05 * sin(a * 5.0)))
	var nodi := [Vector3(0.12, 0.02, 0.0)]
	var fili := []
	for k in 9:
		nodi.append(bordo[k * 8] * 0.84)
		fili.append([k + 1, 0])
	_nodi_e_fili(n, nodi, fili, 0.11)
	var luce := PackedVector3Array()
	for p in bordo:
		luce.append(p * 1.016)
	_s.cuci(bordo, luce, ColoriDegliOggetti.STRATO_DI_CARBONIO.lightened(0.15), 0.6)
	_s.in_un_pezzo(n).name = "bordo"
	var casa := deg_to_rad(float(FormeDelleVoci.MISURE_DELLA_RAGNATELA["angolo_della_casa"]))
	_stella(n, Vector3(cos(casa) * 0.92, sin(casa) * 0.8, 0.1), 0.05, Color("#fff0d2"))


## L'ammasso in collisione: la massa, blu, e gia passata oltre; il gas, rosa, e rimasto indietro con la sua onda d'urto.
static func _ammasso_in_collisione(g: Node3D) -> void:
	_due_ammassi(g, 0.66)


static func _scontro_tra_nodi(g: Node3D) -> void:
	_due_ammassi(g, 0.26)


static func _due_ammassi(g: Node3D, lontani: float) -> void:
	var piccolo := float(FormeDelleVoci.MISURE_DELLA_RAGNATELA["alone_piccolo_sul_grande"])
	for q in [[-lontani, 0.56], [lontani, 0.56 * piccolo + 0.1]]:
		var quale := "grande" if q[0] < 0.0 else "piccolo"
		var centro := Vector3(q[0], 0.0, 0.0)
		_gas(g, _palla(centro, q[1], func(t: float) -> Color: return Scultura.tra(Color("#6f86dc"), SPENTO, t), 420, 4.4, 0.8), 0.09, 1.0, 14, 2.0, "alone " + quale)
		var dove := []
		for _i in 26:
			dove.append(centro + _s.direzione() * float(q[1]) * 0.75 * pow(_s.a_caso(), 0.8))
		_galassie(g, dove, ColoriDegliOggetti.GALASSIE_DELL_AMMASSO, "galassie " + quale)
	var rosa := func(t: float) -> Color: return Scultura.tra(Color("#ffd0ea"), ColoriDegliOggetti.GAS_DELL_AMMASSO.darkened(0.1), t * 1.4)
	_gas(g, _palla(Vector3(-lontani * 0.4, 0.0, 0.2), 0.34, rosa, 260, 3.2) + _palla(Vector3(lontani * 0.42, 0.0, 0.2), 0.2, rosa, 150, 2.6), 0.14, 1.4, 26, 2.0, "gas")
	# L'onda d'urto ad arco davanti al gas del piccolo.
	var arco := []
	for i in 9:
		var a := lerpf(-1.0, 1.0, i / 8.0)
		arco.append(Vector3(lontani * 0.42 - 0.12 + 0.42 * cos(a), 0.42 * sin(a), 0.2))
	_gas(g, _corrente(arco, 0.008, rosa, 160, 1.4), 0.2, 2.6, 26, 2.0, "urto")


## La galassia nata da due: una sola nube tonda, con le code e i gusci della fusione.
static func _due_galassie_una(g: Node3D) -> void:
	_gas(g, _palla(Vector3.ZERO, 0.72, _vecchie, 620, 3.0, 1.4), 0.12, 1.0, 26, 2.0, "palla")
	_gas(g, _corrente([Vector3(-0.3, 0.3, 0.0), Vector3(-0.85, 0.5, 0.0), Vector3(-1.08, 0.0, 0.0), Vector3(-0.85, -0.6, 0.0)], 0.05, _vecchie, 210)
		+ _corrente([Vector3(0.3, -0.3, 0.0), Vector3(0.8, -0.62, 0.0), Vector3(1.1, -0.1, 0.0), Vector3(0.95, 0.6, 0.0)], 0.05, _vecchie, 210, 1.6, 1)
		+ _corrente([Vector3(-0.5, -0.62, 0.0), Vector3(0.0, -0.86, 0.0), Vector3(0.5, -0.74, 0.0)], 0.02, _vecchie, 110, 1.6, 2), 0.12, 2.2, 26, 2.0, "gusci")
