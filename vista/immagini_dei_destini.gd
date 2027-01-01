class_name ImmaginiDeiDestini
extends RefCounted
## Le immagini dei Destini stellari (R-COS-2359): i corpi interi, a facce piccole come la pelle della stella della Run, e
## il gas a veli e grani. La sezione resta solo della stella della Run. Sono qui anche i tre oggetti che stanno sugli
## album: la Terra, il sistema di un sole e la galassia con i suoi filamenti. I colori e le forme sono una Licenza di
## gioco: seguono i fatti dove ci sono (che cosa e caldo, che cosa gira, da dove esce il gas), non una foto.

const AZZURRO := ColoriDegliOggetti.STRATO_DI_IDROGENO
const ROSSO := ColoriDegliOggetti.STRATO_DI_ELIO
const ARANCIO := ColoriDegliOggetti.STRATO_DI_CARBONIO
const AMBRA := ColoriDegliOggetti.STRATO_DI_NEON
const ORO := ColoriDegliOggetti.STRATO_DI_OSSIGENO
const FERRO := ColoriDegliOggetti.FERRO_NEL_NUMERO
const LUCE := ColoriDegliOggetti.LUCE_CALDA
const VIOLA := ColoriDegliOggetti.CATTURA_RAPIDA
const BIANCO := Color("#e4eaff")
const AZZURRO_CHIARO := Color("#8ea3f2")
## L'asse su cui stanno le calotte calde di una stella di neutroni.
const ASSE_DEI_NEUTRONI := Vector3(0.42, 0.8, 0.42)
## La strada del gas dalla compagna alla stella piccola, nella binaria.
const PONTE: PackedVector3Array = [Vector3(0.1, -0.03, 0.0), Vector3(0.42, -0.2, 0.12), Vector3(0.78, -0.24, 0.2), Vector3(1.04, -0.4, 0.28)]

static var _s: Scultura


## Il modello di un destino: "quale" e il nome del suo disegno, cioe della sua funzione qui sotto.
static func destino(quale: String) -> Node3D:
	_s = Scultura.new(5 + quale.length() * 37)
	var piano := Scultura.piano()
	_disegni()[quale].call(piano[1])
	return piano[0]


## I disegni di questo file, per nome: quello che FormeDelleVoci chiama "disegno".
static func _disegni() -> Dictionary:
	return {
		"resto": _resto, "neutroni": _neutroni, "pulsar": _pulsar, "magnetar": _magnetar, "grumo": _grumo,
		"bruna": _bruna, "rossa": _rossa, "brace_di_carbonio": _brace_di_carbonio,
		"brace_di_ossigeno": _brace_di_ossigeno, "brace_di_elio": _brace_di_elio, "brace_spenta": _brace_spenta,
		"velo": _velo, "pozzo": _pozzo, "pozzo_muto": _pozzo_muto, "evapora": _evapora, "sfuriata": _sfuriata,
		"nova": _nova, "esplode": _esplode, "kilonova": _kilonova, "binaria": _binaria, "lampo": _lampo,
		"magnetorotazionale": _magnetorotazionale, "terra": _terra, "sistema": _sistema, "galassia": _galassia,
		"rete": _rete}


## Un pezzo che si vede solo mentre l'oggetto si muove (moti_dei_destini.gd): la stella di prima, il gas che cade, l'onda.
## Ha il suo caso, e la figura ferma non cambia.
static func pezzo_del_moto(quale: String, padre: Node3D) -> Node3D:
	_s = Scultura.new(7 + quale.length() * 53)
	var g := Scultura.parte("moto " + quale, padre)
	match quale:
		"nana":
			_brace(g, 0.42, [Color("#ffc48a"), Color("#ffe9b8")], 7.0, 0.45)
		"azzurra":
			_stella_azzurra(g, 0.8)
		"gemella piccola", "compagna":
			_neutroni_grande(g, 0.13)
		"spruzzo":
			var ciuffi := []
			while ciuffi.size() < 1300:
				var d := _s.direzione()
				if Scultura.cresta(d, 2.2, 5.0) < 0.5 * (0.4 + _s.a_caso()):
					ciuffi.append([d * pow(_s.a_caso(), 0.45), 2.8, Scultura.tra(LUCE, AZZURRO_CHIARO, _s.a_caso()), atan2(d.y, d.x)])
			_s.gas(g, ciuffi, 22, 3, 1.8, 2.4, 0.13)
		"boccone":
			_boccone(g, LUCE, ROSSO)
		"idrogeno":
			_boccone(g, AZZURRO_CHIARO, AZZURRO)
		"onda":
			_piano_di_grani(g)
	return g


## Il gas che cade a spirale verso il centro del suo piano: un arco sottile, dal bordo in dentro.
static func _boccone(g: Node3D, chiaro: Color, scuro: Color) -> void:
	var ciuffi := []
	for _i in 420:
		var t := _s.a_caso()
		var a := 0.4 + 1.5 * t
		var q := 1.34 - 0.1 * t + 0.045 * _s.raccolto()
		ciuffi.append([Vector3(q * cos(a), q * sin(a), 0.02 * _s.raccolto()), 2.4, Scultura.tra(chiaro, scuro, _s.a_caso()),
			a + PI / 2.0])
	_s.gas(g, ciuffi, 26, 3, 1.7, 2.4, 0.2)


## Il piano di grani su cui corre l'onda gravitazionale.
static func _piano_di_grani(g: Node3D) -> void:
	var ciuffi := []
	for _i in 2600:
		var q := 1.3 * sqrt(_s.a_caso())
		var a := _s.a_caso() * TAU
		ciuffi.append([Vector3(q * cos(a), q * sin(a), 0.0), 2.2, Scultura.tra(AZZURRO_CHIARO, VIOLA, q / 1.3), a])
	_s.gas(g, ciuffi, 14, 2, 2.0, 1.0, 0.24)


## La crosta di una stella di neutroni, a zolle azzurre e viola.
static func crosta_di_neutroni(d: Vector3) -> Color:
	return Scultura.lungo(ColoriDegliOggetti.CROSTA_DI_NEUTRONI,
		(Scultura.macchie(d, 1.9, 7.0) - 0.25) * 1.9)


## La crosta con le due calotte calde sull'asse.
static func pelle_di_neutroni(d: Vector3, asse := ASSE_DEI_NEUTRONI.normalized()) -> Color:
	var polo := absf(d.dot(asse))
	return Scultura.tra(crosta_di_neutroni(d), Color("#fff0cc"), (polo - 0.8) / 0.12) if polo > 0.8 \
		else crosta_di_neutroni(d)


## Il corpo di una stella di neutroni: crosta chiara a zolle azzurre e viola, due calotte calde sull'asse, e se serve le
## crepe accese.
static func _neutroni_grande(g: Node3D, raggio: float, crepe := false, verso := ASSE_DEI_NEUTRONI) -> void:
	var asse := verso.normalized()
	_s.corpo(g, raggio, func(d: Vector3) -> Color:
		if crepe:
			var c := Scultura.cresta(d, 2.1, 3.0)
			if c < 0.2:
				return Scultura.tra(Color("#ffe2b0"), crosta_di_neutroni(d), c / 0.2)
		return pelle_di_neutroni(d, asse),
		0.2, 8 if raggio > 0.6 else 5).name = "stella"


## Una brace: un cristallo a facce grandi con le vene del suo elemento.
static func _brace(g: Node3D, raggio: float, vene: Array, altrove: float, brilla := 0.3, finezza := 4,
		base := Color("#f4f6ff"), ombra := Color("#b4c0ee"), forte := 0.9) -> void:
	_s.corpo(g, raggio, func(d: Vector3) -> Color:
		var v := Scultura.macchie(d, 1.5, altrove)
		var b := Scultura.tra(base, ombra, Scultura.macchie(d, 2.6, 31.0) * 1.8 - 0.4)
		return Scultura.tra(b, vene[0], minf(forte, (v - 0.5) * 7.0)) if v > 0.5 \
			else Scultura.tra(b, vene[1], minf(forte, (0.47 - v) * 6.0)), brilla, finezza, 0.95).name = "stella"


static func _nana_rossa(g: Node3D, raggio: float) -> void:
	var toni := ColoriDegliOggetti.STELLA_NANA_ROSSA
	_s.corpo(g, raggio, func(d: Vector3) -> Color:
		var v := Scultura.macchie(d, 2.3, 4.0)
		if v < 0.3:
			return toni[0]
		return toni[3] if v > 0.63 else Scultura.tra(toni[1], toni[2], v * 1.6 - 0.3), 0.16, 7).name = "stella"


static func _stella_azzurra(g: Node3D, raggio: float, alto := Callable()) -> void:
	_s.corpo(g, raggio, func(d: Vector3) -> Color:
		return Scultura.tra(Color("#5f77d2"), AZZURRO_CHIARO, Scultura.macchie(d, 2.2, 1.0) * 1.9 - 0.45), 0.14, 7, 0.35, alto).name = "stella"


static func _buio(g: Node3D, raggio: float) -> void:
	_s.corpo(g, raggio, ColoriDegliOggetti.BUCO_NERO, 0.0, 6).name = "buio"


## Due getti opposti lungo l'asse storto delle immagini.
static func _due_getti(g: Node3D, fin_dove: float, largo: float, vicino: Color, lontano: Color, da: float,
		a_lancia := false) -> void:
	var asse := Scultura.asse(g)
	asse.name = "getti"
	_s.getto(asse, fin_dove, largo, vicino, lontano, da, a_lancia)
	_s.getto(Scultura.nodo(asse, Vector3.ZERO, Vector3(PI, 0.0, 0.0)), fin_dove, largo, vicino, lontano, da, a_lancia)


## Un guscio di gas a filamenti: si addensa dove passa una cresta del rumore.
static func _guscio(g: Node3D, raggio: float, colore: Callable, quanti: int, altrove: float, grana: float,
		velo: float) -> MultiMeshInstance3D:
	var ciuffi := []
	for _i in 60000:
		if ciuffi.size() >= quanti:
			break
		var d := _s.direzione()
		if Scultura.cresta(d, 1.7, altrove) > 0.22 * (0.5 + _s.a_caso()):
			continue
		var q := raggio * (1.0 + 0.24 * (Scultura.macchie(d, 2.2, 9.0) - 0.5) + 0.02 * _s.raccolto())
		ciuffi.append([d * q, grana, colore.call(d), null])
	return _s.gas(g, ciuffi, 26, 3, 2.0, 2.0, velo)


static func _resto(g: Node3D) -> void:
	for guscio in [[1.06, 1300, 5.0, 2.6, 0.12, AZZURRO, Color("#a4b4fa"), 3.0],
			[0.84, 900, 12.0, 2.4, 0.15, ROSSO, ARANCIO, 8.0], [0.55, 600, 21.0, 2.4, 0.17, AMBRA, ORO, 8.0]]:
		var gas := _guscio(g, guscio[0], func(d: Vector3) -> Color:
			return Scultura.tra(guscio[5], guscio[6], Scultura.macchie(d, 2.0, guscio[7]) * 1.7 - 0.35), guscio[1], guscio[2],
			guscio[3], guscio[4])
		gas.name = "guscio %d" % (gas.get_index() + 1)
	_neutroni_grande(g, 0.17)


static func _neutroni(g: Node3D) -> void:
	_neutroni_grande(g, 1.08)


static func _pulsar(g: Node3D) -> void:
	var dentro := Scultura.parte("dentro", g)
	dentro.scale = Vector3.ONE * 0.88
	_due_getti(dentro, 1.42, 0.36, Color("#fff6dc"), ORO, 0.45)
	_neutroni_grande(dentro, 0.62, false, Vector3(0.5, 0.82, 0.3))


static func _magnetar(g: Node3D) -> void:
	var campo := Scultura.nodo(g, Vector3.ZERO, Vector3(0.42, 0.2, -0.5))
	campo.name = "campo"
	for i in 7:
		var linea := PackedVector3Array()
		for q in 17:
			var t := 0.16 + q / 16.0 * (PI - 0.32)
			var r := 1.2 * pow(sin(t), 2.0)
			linea.append(Vector3(r * sin(t), r * cos(t) * 1.15, 0.0))
		_s.tubo(Scultura.nodo(campo, Vector3.ZERO, Vector3(0.0, i / 7.0 * TAU, 0.0)), linea,
			func(t: float) -> float: return 0.018 + 0.028 * sin(t * PI),
			func(t: float) -> Color: return Scultura.tra(Color("#d8ccff"), VIOLA, sin(t * PI)))
	_neutroni_grande(g, 0.5, true)


static func _grumo(g: Node3D) -> void:
	var dentro := Scultura.nodo(g)
	dentro.scale = Vector3.ONE * 0.93
	_s.disco_di_gas(Scultura.parte("disco", dentro, Vector3.ZERO, Vector3(-1.18, 0.16, 0.0)), 0.78, 1.24,
		[ARANCIO, ROSSO, Color("#7a3a52"), Color("#46508f")])
	_stella_azzurra(dentro, 0.62)
	var ciuffi := []
	for _i in 420:
		var t := _s.a_caso()
		var largo := 0.27 * pow(1.0 - t, 0.6) + 0.05
		var dove := Vector3(-0.98 + 0.75 * t + 0.08 * sin(t * 9.0) + largo * _s.raccolto() * 0.6,
			1.0 - 0.62 * t + largo * _s.raccolto() * 0.5, 0.8)
		ciuffi.append([dove, 2.6 * (1.0 - 0.4 * t), Scultura.tra(Color("#7f93ec"), Color("#e6ecff"),
			Scultura.macchie(Vector3(t * 4.0, _s.a_caso(), 0.0), 2.0, 3.0) * 1.8 - 0.3), null])
	_s.gas(dentro, ciuffi, 34, 3, 2.1, 1.6, 0.17).name = "grumo"


static func _bruna(g: Node3D) -> void:
	var toni := ColoriDegliOggetti.STELLA_NANA_BRUNA
	var fasce := [toni[1], toni[3], toni[0], toni[4]]
	_s.corpo(Scultura.nodo(g, Vector3.ZERO, Vector3(0.32, 0.0, -0.35)), 1.02, func(d: Vector3) -> Color:
		return fasce[posmod(floori(d.y * 4.6 + 0.9 * (Scultura.macchie(d, 2.4, 2.0) - 0.5)), 4)], 0.07, 10, 0.45).name = "stella"


static func _rossa(g: Node3D) -> void:
	_nana_rossa(g, 1.06)


static func _brace_di_carbonio(g: Node3D) -> void:
	_brace(g, 1.02, [Color("#ffc48a"), Color("#ffe9b8")], 7.0)


static func _brace_di_ossigeno(g: Node3D) -> void:
	_brace(g, 1.02, [Color("#ffdc8c"), Color("#8c9ad6")], 11.0)


static func _brace_di_elio(g: Node3D) -> void:
	_brace(g, 1.02, [Color("#ff9a7a"), Color("#ffe2cf")], 5.0, 0.3, 4, Color("#fff6ea"), Color("#f0c4b4"))


static func _brace_spenta(g: Node3D) -> void:
	_brace(g, 1.02, [Color("#7a4a5c"), Color("#56619c")], 7.0, 0.04, 4, Color("#4a558c"), Color("#2f3866"), 0.75)


## La nebulosa planetaria: due coppe di gas, calde vicino alla brace e azzurre lontano.
static func _velo(g: Node3D) -> void:
	var dentro := Scultura.nodo(g)
	dentro.scale = Vector3.ONE * 0.82
	var ciuffi := []
	for i in 1700:
		var s := 1.0 if i % 2 else -1.0
		var t := pow(_s.a_caso(), 0.85)
		var r := (0.3 + 0.62 * pow(sin(t * PI * 0.62), 1.2)) * (1.0 + 0.03 * _s.raccolto())
		var a := _s.a_caso() * TAU
		if Scultura.cresta(Vector3(cos(a), t * 2.2, sin(a)), 1.5, s * 4.0) > 0.55 * (1.0 - t * 0.55) + 0.1:
			continue
		ciuffi.append([Vector3(r * cos(a), r * sin(a), s * (0.02 + 1.12 * t)), 2.8,
			Scultura.lungo([Color("#ffd98a"), AMBRA, ROSSO, AZZURRO, AZZURRO_CHIARO], t + 0.2 * (_s.a_caso() - 0.5)), null])
	_s.gas(Scultura.asse(dentro, -1.05, -0.5), ciuffi, 28, 3, 2.0, 2.0, 0.15).name = "gas"
	_brace(Scultura.nodo(dentro, Vector3(0.0, 0.0, 1.2)), 0.17, [Color("#ffc48a"), Color("#ffe9b8")], 2.0, 0.6, 3)


## Il buco nero con il suo disco di gas, anche per il buco nero al centro della Galassia.
static func pozzo(s: Scultura, g: Node3D) -> void:
	_s = s
	_pozzo(g)


static func _pozzo(g: Node3D) -> void:
	_s.disco_di_gas(Scultura.parte("disco", g, Vector3.ZERO, Vector3(-1.27, 0.2, 0.0)), 0.56, 1.27,
		[LUCE, ORO, AMBRA, ROSSO, ColoriDegliOggetti.GAS_DEL_BUCO_NERO[0]], 1200, 0.3)
	_buio(g, 0.46)
	_s.anello(Scultura.nodo(g, Vector3(0.0, 0.0, -0.02)), 0.49, 0.56, func(_p: Vector3) -> Color:
		return Scultura.tra(LUCE, ORO, _s.a_caso() * 0.8), 40, 0.6).name = "anello"


## Il collasso senza esplosione: il gas scende a imbuto verso il buio.
static func _pozzo_muto(g: Node3D) -> void:
	_s.disco_di_gas(Scultura.parte("disco", g, Vector3.ZERO, Vector3(-0.82, 0.18, 0.0)), 0.34, 1.27,
		[LUCE, ORO, ARANCIO, ROSSO, AZZURRO, AZZURRO, AZZURRO_CHIARO], 1400, 0.24, 2.6, 0.015,
		func(r: float) -> float: return -0.2 / r + 0.2)
	_buio(Scultura.nodo(g, Vector3(0.0, -0.2, -0.3)), 0.3)


static func _evapora(g: Node3D) -> void:
	_buio(g, 0.62)
	_s.anello(g, 0.62, 0.67, BIANCO).name = "anello"
	var ciuffi := []
	for i in 1500:
		var d := _s.direzione()
		var l := 0.66 + 0.62 * pow(_s.a_caso(), 1.6)
		if Scultura.cresta(d, 2.4, 4.0) > 0.4 or d.z > 0.0 and Vector2(d.x, d.y).length() * l < 0.68:
			continue
		ciuffi.append([d * l, 2.6 * (1.5 - l), Scultura.tra(BIANCO, AZZURRO if i % 3 else LUCE, 0.6), atan2(d.y, d.x)])
	_s.gas(g, ciuffi, 22, 3, 1.7, 3.0, 0.12).name = "gas"


static func _sfuriata(g: Node3D) -> void:
	var dentro := Scultura.nodo(g)
	dentro.scale = Vector3.ONE * 0.9
	_nana_rossa(Scultura.nodo(dentro, Vector3(0.2, -0.22, 0.0)), 0.84)
	var archi := Scultura.parte("archi", dentro, Vector3(-0.33, 0.32, 0.25), Vector3(0.25, 0.5, 0.78))
	var quali := [[0.62, 0.05, LUCE], [0.44, 0.05, ORO], [0.27, 0.045, LUCE]]
	for i in 3:
		var alto: float = quali[i][0]
		var arco := PackedVector3Array()
		for k in 13:
			var t := k / 12.0 * PI
			arco.append(Vector3((0.16 + 0.272 * alto) * cos(t) * (1.0 + 0.4 * sin(t)), alto * sin(t) - 0.06, (i - 1) * 0.1))
		_s.tubo(archi, arco, func(t: float) -> float: return quali[i][1] * (1.25 - 0.6 * sin(t * PI)),
			func(t: float) -> Color: return Scultura.tra(Color("#ff8a45"), quali[i][2], sin(t * PI) * 1.3), 26, 6, 0.55).name = "arco %d" % i
	var ciuffi := []
	for i in 90:
		var l := 0.35 + 0.95 * _s.a_caso()
		ciuffi.append([Vector3(-0.42 - l * 0.62 + 0.1 * _s.raccolto(), 0.42 + l * 0.62 + 0.1 * _s.raccolto(), 0.3), 2.0,
			ORO if i % 2 else AMBRA, null])
	_s.gas(dentro, ciuffi, 12, 1, 2.0, 1.0, 0.12).name = "gas"


static func _nova(g: Node3D) -> void:
	var ciuffi := []
	for _i in 4200:
		var d := _s.direzione()
		var l := 0.42 + 0.8 * pow(_s.a_caso(), 0.8)
		var w := Scultura.macchie(d, 2.6, 8.0)
		if w < 0.44 or l > 0.42 + 1.2 * w or d.z > 0.75 and l < 0.9:
			continue
		ciuffi.append([d * l, 2.5, Scultura.lungo([LUCE, ORO, AMBRA, ROSSO, Color("#a06ab0")], (l - 0.42) * 1.35),
			atan2(d.y, d.x)])
	_s.gas(g, ciuffi, 18, 3, 1.6, 2.8, 0.085).name = "gas"
	_brace(g, 0.4, [Color("#ffc48a"), Color("#ffe9b8")], 7.0, 0.45)


static func _esplode(g: Node3D) -> void:
	var ciuffi := []
	for _i in 5200:
		var d := _s.direzione()
		if d.z < -0.3 or ciuffi.size() >= 2600:
			continue
		var c := Scultura.macchie(d, 2.7, 6.0)
		var q := (0.62 + 0.95 * (c - 0.12)) * 0.98 * (0.55 + 0.45 * pow(_s.a_caso(), 0.35))
		ciuffi.append([d * q, 3.0, Scultura.lungo([LUCE, Color("#ffe08a"), ORO, AMBRA, ARANCIO, ROSSO, Color("#7d8198"), FERRO],
			(c - 0.24) * 2.0 + 0.1 * (_s.a_caso() - 0.5)), atan2(d.y, d.x)])
	ciuffi.sort_custom(func(a, b): return a[0].z < b[0].z)
	_s.gas(g, ciuffi, 16, 3, 1.7, 1.8, 0.2).name = "gas"


static func _kilonova(g: Node3D) -> void:
	var ciuffi := []
	for i in 1500:
		var t := pow(_s.a_caso(), 0.8)
		var a := (i % 2) * PI + t * 3.7
		var r := 0.34 + 0.86 * t + 0.096 * pow(1.0 - t, 0.7) * _s.raccolto() + 0.02 * _s.raccolto()
		ciuffi.append([Vector3(r * cos(a), r * sin(a), 0.04 * _s.raccolto()), 3.0 - 1.2 * t,
			Scultura.lungo([LUCE, ORO, AMBRA, ROSSO, Color("#7a3a7c")], t + 0.12 * (_s.a_caso() - 0.5)), a + 1.8])
	_s.gas(Scultura.nodo(g, Vector3.ZERO, Vector3(-0.85, 0.2, 0.1)), ciuffi, 26, 3, 1.8, 2.4, 0.17).name = "gas"
	_neutroni_grande(Scultura.parte("una", g, Vector3(-0.27, 0.17, 0.35)), 0.38)
	_neutroni_grande(Scultura.parte("altra", g, Vector3(0.29, -0.13, 0.5)), 0.38)


## La compagna si allunga verso la stella piccola, e il suo gas le cade attorno.
static func _binaria(g: Node3D) -> void:
	var coppia := Scultura.parte("coppia", g)
	var verso := Vector3(0.8, -0.58, 0.1).normalized()
	_stella_azzurra(Scultura.parte("compagna", coppia, Vector3(-0.52, 0.4, -0.2)), 0.66,
		func(d: Vector3) -> float: return 1.0 + 0.42 * pow(maxf(0.0, d.dot(verso)), 7.0))
	_s.disco_di_gas(Scultura.parte("disco", coppia, Vector3(0.66, -0.52, 0.2), Vector3(-1.0, 0.25, 0.0)), 0.1, 0.52,
		[LUCE, ORO, AMBRA, ROSSO], 500, 0.26)
	_neutroni_grande(Scultura.parte("piccola", coppia, Vector3(0.66, -0.52, 0.3)), 0.1)
	var ciuffi := []
	for _i in 360:
		var t := _s.a_caso()
		var largo := 0.05 * (1.0 - t) + 0.02
		ciuffi.append([Scultura.sulla_curva(PONTE, t) + Vector3(largo * _s.raccolto(), largo * _s.raccolto(), 0.3), 2.2,
			Scultura.tra(AZZURRO, ORO, t), -0.4])
	_s.gas(coppia, ciuffi, 26, 3, 1.5, 2.0, 0.24).name = "ponte"


static func _lampo(g: Node3D) -> void:
	_due_getti(g, 1.4, 0.13, Color.WHITE, LUCE, 0.1, true)
	var disco := Scultura.asse(g)
	disco.name = "disco"
	_s.disco_di_gas(disco, 0.2, 0.98, [LUCE, ORO, AMBRA, ROSSO, VIOLA], 1200, 0.22, 0.5, 0.09)
	_s.corpo(g, 0.2, LUCE, 0.6, 3, 0.35, func(d: Vector3) -> float: return 1.0 + 0.25 * (Scultura.macchie(d, 4.0) - 0.5)).name = "cuore"


static func _magnetorotazionale(g: Node3D) -> void:
	var ciuffi := []
	for _i in 6000:
		if ciuffi.size() >= 2200:
			break
		var d := _s.direzione()
		var c := Scultura.macchie(d, 2.6, 8.0)
		var q := 0.66 * (0.5 + 0.95 * (c - 0.1)) * (0.72 + 0.85 * pow(absf(d.y), 1.5)) * (0.55 + 0.55 * pow(_s.a_caso(), 0.4))
		ciuffi.append([d * q, 2.6, Scultura.lungo([LUCE, ORO, AMBRA, ARANCIO, ROSSO, Color("#6a4fae"), AZZURRO],
			(c - 0.24) * 2.0 + 0.1 * (_s.a_caso() - 0.5)), null])
	_s.gas(Scultura.asse(g), ciuffi, 18, 3, 1.8, 1.8, 0.16).name = "gas"
	_due_getti(g, 1.5, 0.17, Color("#efe6ff"), VIOLA, 0.3, true)


static func _terra(g: Node3D) -> void:
	ImmaginiDeiCorpi.pelle(_s, Scultura.nodo(g, Vector3.ZERO, Vector3(0.3, 0.4, -0.35)), ImmaginiDeiCorpi.RAGGIO,
		FormeDelleVoci.FORME_DEL_SISTEMA_SOLARE["Terra"])


static func _sistema(g: Node3D) -> void:
	var piano := Scultura.nodo(g, Vector3.ZERO, Vector3(-1.05, 0.15, 0.0))
	for o in [[0.42, 0.6, 0.07, Color("#e2553a")], [0.62, 3.6, 0.09, AZZURRO_CHIARO], [0.86, 5.3, 0.17, Color("#e8b27a")],
			[1.14, 2.2, 0.12, Color("#6fb8c8")]]:
		_s.anello(piano, o[0], o[0] + 0.022, Color("#8a93b8"), 48, 0.2)
		_s.corpo(Scultura.nodo(piano, Vector3(o[0] * cos(o[1]), o[0] * sin(o[1]), 0.0)), o[2], o[3], 0.1, 2)
	_s.corpo(g, 0.27, Color("#ffb04a"), 0.4, 3)


static func _galassia(g: Node3D) -> void:
	_s.gas(Scultura.nodo(g, Vector3.ZERO, Vector3(-0.95, 0.25, 0.3)), spirale(_s, 1500), 28, 3, 2.0, 1.9, 0.13)


## I ciuffi di una galassia a spirale, nel piano z = 0: il centro caldo, i due bracci, il gas tra uno e l'altro.
static func spirale(s: Scultura, quanti: int) -> Array:
	var ciuffi := []
	for i in quanti:
		var f := float(i) / quanti
		var u := s.a_caso()
		var a := s.a_caso() * TAU
		var q := 0.24 * pow(s.a_caso(), 0.7)
		var r := 2.6
		var colore := Scultura.tra(Color("#ffd98a"), LUCE, s.a_caso() * 0.6)
		if f >= 0.82:
			q = 0.3 + 0.95 * s.a_caso()
			r = 5.0
			colore = Scultura.tra(Color("#3a4aa0"), VIOLA, s.a_caso() * 0.5)
		elif f >= 0.16:
			q = 0.2 + u + 0.04 * s.raccolto()
			a = (i % 2) * PI + u * 5.4 + 0.17 * s.raccolto()
			r = 2.4 + 1.6 * u
			var sorte := s.a_caso()
			colore = Color("#e0709a") if sorte < 0.13 else (Color("#dfe6ff") if sorte < 0.24 \
				else Scultura.tra(AZZURRO, AZZURRO_CHIARO, s.a_caso()))
		ciuffi.append([Vector3(q * cos(a), q * sin(a), 0.02 * s.raccolto()), r, colore, a + 1.9])
	return ciuffi


static func _rete(g: Node3D) -> void:
	var nodi := [Vector3(-1.0, -0.5, 0.0), Vector3(-0.3, 0.1, 0.0), Vector3(0.25, -0.6, 0.0), Vector3(0.45, 0.55, 0.0),
		Vector3(1.05, 0.0, 0.0), Vector3(-0.55, 0.85, 0.0)]
	_s.gas(g, rete_di_gas(_s, nodi, [[0, 1], [1, 2], [1, 3], [3, 4], [2, 4], [1, 5]]), 30, 3, 1.9, 1.8, 0.16)


## I ciuffi di una rete: i filamenti che ondeggiano tra un nodo e l'altro, e i nodi piu chiari.
static func rete_di_gas(s: Scultura, nodi: Array, fili: Array) -> Array:
	var ciuffi := []
	for filo in fili:
		var da: Vector3 = nodi[filo[0]]
		var fino_a: Vector3 = nodi[filo[1]]
		var verso := atan2(fino_a.y - da.y, fino_a.x - da.x)
		for _i in 130:
			var t := s.a_caso()
			var onda := 0.05 * sin(t * TAU + filo[0])
			ciuffi.append([da.lerp(fino_a, t) + Vector3(-onda * sin(verso) + 0.02 * s.raccolto(),
				onda * cos(verso) + 0.02 * s.raccolto(), 0.0), 1.9,
				Scultura.tra(Color("#7a5fd0"), Color("#4fb3b0"), s.a_caso() * 1.4), verso])
	for p: Vector3 in nodi:
		for _i in 60:
			ciuffi.append([p + Vector3(0.055 * s.raccolto(), 0.055 * s.raccolto(), 0.05), 2.6,
				Scultura.tra(Color("#bff0e4"), Color("#b795f0"), s.a_caso()), s.a_caso() * 6.0])
	return ciuffi
