class_name ImmaginiDeiSistemi
extends RefCounted
## Le immagini di cio che sta attorno a una stella (R-COS-1346, da R-COS-2365, e R-COS-2481): i dischi, le fasce, la nube di
## Oort, l'eliosfera, le comete, lo sciame di meteore, i solidi piu antichi; e il Raggio cosmico. La polvere e il gas sono
## veli e grani finissimi, i sassi e i pianeti hanno le facce. Le distanze vengono da FormeDelleVoci.

const LUCE_DELLA_STELLA := ColoriDegliOggetti.STELLA
## I posti che servono anche ai moti (moti_dei_sistemi.gd).
const RAGGIO_DELLA_POLVERE := 0.74
const SEMIASSE_DELLA_FASCIA := 1.13
const QUI_LA_COLLISIONE := Vector3(-0.72, -0.5, 0.35)
const SOLE_NELL_ELIOSFERA := Vector3(-0.42, 0.0, 0.0)
const TESTA_DELLA_COMETA := Vector3(-0.68, 0.6, 0.0)
## Lo sciame di meteore: la strada della cometa, da dove arriva a dov'e, da che parte sta la sua coda di ioni, e verso dove
## cadono i granelli. Ogni striscia: da che punto della strada parte, quanto e gia scesa e quanto e lunga.
const STRADA_DELLO_SCIAME := [Vector3(1.05, 0.3, 0.0), Vector3(0.62, 0.68, 0.0), Vector3(0.0, 0.8, 0.0), Vector3(-0.74, 0.52, 0.0)]
const CODA_DELLO_SCIAME := Vector3(-0.44, 0.34, 0.0)
const CADUTA := Vector3(-0.27, -0.963, 0.0)
const STRISCE := [[0.1, 0.3, 0.42], [0.2, 0.62, 0.62], [0.29, 0.22, 0.34], [0.38, 0.85, 0.7], [0.46, 0.4, 0.5],
	[0.54, 1.05, 0.5], [0.61, 0.24, 0.62], [0.7, 0.72, 0.66], [0.78, 0.3, 0.36], [0.87, 0.55, 0.6]]
## Il punto dove il raggio cosmico colpisce.
const URTO := Vector3(-0.3, 0.1, 0.0)

static var _s: Scultura


static func sistema(quale: String) -> Node3D:
	_s = Scultura.new(11 + quale.length() * 31)
	var piano := Scultura.piano()
	_disegni()[quale].call(piano[1])
	return piano[0]


## I disegni di questo file, per nome: quello che FormeDelleVoci chiama "disegno".
static func _disegni() -> Dictionary:
	return {
		"protoplanetario": _protoplanetario, "detriti": _detriti, "collisione": _collisione,
		"asteroidi": _asteroidi, "kuiper": _kuiper, "nube_di_oort": _nube_di_oort, "eliosfera": _eliosfera,
		"comete": _comete, "sciame_di_meteore": _sciame_di_meteore, "solidi_antichi": _solidi_antichi,
		"raggio_cosmico": _raggio_cosmico}


static func _in_piano(g: Node3D, quanto := -1.05) -> Node3D:
	return Scultura.parte("piano", g, Vector3.ZERO, Vector3(quanto, 0.12, 0.0))


static func _stella(g: Node3D, r: float) -> void:
	_s.corpo(g, r, func(d: Vector3) -> Color:
		return Scultura.tra(LUCE_DELLA_STELLA[3], LUCE_DELLA_STELLA[4], Scultura.macchie(d, 3.0, 2.0)), 0.55, 3).name = "stella"


## I ciuffi di un anello nel piano z = 0, da "dentro" a "fuori"; "colore" e una funzione della distanza.
static func _anello(dentro: float, fuori: float, colore: Callable, quanti: int, raggio: float, spesso := 0.012) -> Array:
	var ciuffi := []
	for _i in quanti:
		var a := _s.a_caso() * TAU
		var q := sqrt(lerpf(dentro * dentro, fuori * fuori, _s.a_caso()))
		ciuffi.append([Vector3(q * cos(a), q * sin(a), spesso * _s.raccolto()), raggio, colore.call(q), a + PI / 2.0])
	return ciuffi


## I sassi: solidi piccoli a otto facce, ognuno [posto, raggio, colore].
static func _sassi(g: Node3D, sassi: Array, nome := "sassi") -> void:
	for q in sassi:
		_s.sasso(q[0], q[1], q[2])
	_s.in_un_pezzo(g).name = nome


static func _orbita(piano: Node3D, raggio: float) -> void:
	_s.anello(piano, raggio - 0.005, raggio + 0.005, Color("#6f7aa6"), 64, 0.3)


## Il disco giovane come HL Tau: gli anelli di polvere con i loro solchi, caldi dentro e freddi fuori, e il gas, largo
## circa il doppio, appena un velo.
static func _protoplanetario(g: Node3D) -> void:
	var m := FormeDelleVoci.MISURE_DEI_PIANETI
	var piano := _in_piano(g)
	var polvere := RAGGIO_DELLA_POLVERE
	var scala := polvere / float(m["raggio_della_polvere"])
	var fila := [ColoriDegliOggetti.CUORE_DEL_DISCO, Color("#f0a350"), Color("#c96f3a"), Color("#8f5a78"), Color("#5f74c4")]
	_s.gas(piano, _anello(0.7, 1.2, func(q: float) -> Color:
		return Scultura.tra(Color("#4d62b0"), Color("#26356e"), (q - 0.7) / 0.5), 420, 4.6, 0.02), 14, 3, 2.0, 1.8, 0.08).name = "gas"
	var solchi: Array = m["solchi"]
	var dentro := 0.13
	var polveri := Scultura.parte("polvere", piano)
	for k in solchi.size() + 1:
		var fuori: float = float(solchi[k]) * scala - 0.02 if k < solchi.size() else polvere
		if fuori > dentro:
			_s.gas(polveri, _anello(dentro, fuori, func(q: float) -> Color:
				return Scultura.lungo(fila, q / polvere + 0.1 * (_s.a_caso() - 0.5)), int(2600 * (fuori * fuori - dentro * dentro)) + 90,
				1.2), 22, 3, 1.2, 2.2, 0.16)
		if k < solchi.size():
			dentro = float(solchi[k]) * scala + 0.02
	_stella(g, 0.11)


## La fascia di detriti come quella di Fomalhaut: stretta, un po' allungata, con la stella in un fuoco.
static func _detriti(g: Node3D) -> void:
	var m := FormeDelleVoci.MISURE_DEI_PIANETI
	var piano := _in_piano(g, -1.0)
	var a := SEMIASSE_DELLA_FASCIA
	var e := float(m["eccentricita_della_fascia"])
	var largo := a * float(m["larghezza_della_fascia"]) / float(m["raggio_della_fascia"])
	var ciuffi := []
	for _i in 900:
		var t := _s.a_caso() * TAU
		var q := a + largo * 0.38 * _s.raccolto()
		ciuffi.append([Vector3(q * cos(t) - a * e, q * sqrt(1.0 - e * e) * sin(t), 0.014 * _s.raccolto()), 1.5,
			Scultura.tra(ColoriDegliOggetti.POLVERE_DEL_DISCO, Color("#7d92d8"), _s.a_caso()), t + PI / 2.0])
	_s.gas(piano, ciuffi, 24, 3, 1.7, 2.2, 0.13).name = "fascia"
	_stella(g, 0.13)


## La Collisione: sulla fascia due corpi si sbriciolano, e la nube di polvere si allarga (F-COS-1476).
static func _collisione(g: Node3D) -> void:
	_detriti(g)
	var qui := QUI_LA_COLLISIONE
	var nube := []
	for _i in 420:
		var d := _s.direzione() * pow(_s.a_caso(), 0.7) * 0.44
		nube.append([qui + d, 2.8, Scultura.tra(Color("#ffe2b0"), Color("#8ea3f2"), d.length() * 2.6), atan2(d.y, d.x)])
	_s.gas(g, nube, 26, 3, 1.8, 1.8, 0.12).name = "nube"
	var schegge := []
	for _i in 46:
		var d := _s.direzione()
		schegge.append([qui + Vector3(d.x, d.y, absf(d.z)) * (0.16 + 0.32 * _s.a_caso()), 0.012 + 0.03 * pow(_s.a_caso(), 2.0),
			ColoriDegliOggetti.ASTEROIDI[_s.caso.randi() % 4]])
	_sassi(g, schegge, "schegge")
	var quale := 0
	for q in [[Vector3(-0.09, 0.05, 0.2), 0.13], [Vector3(0.1, -0.05, 0.22), 0.1]]:
		quale += 1
		_s.corpo(Scultura.parte("corpo %d" % (quale - 1), g, qui + q[0]), q[1], func(d: Vector3) -> Color:
			return Color("#ffb04f") if Scultura.cresta(d, 2.4, 4.0) < 0.16 else ColoriDegliOggetti.PELLI["roccia"][int(4.0 * Scultura.macchie(d, 3.0)) % 4],
			0.3, 3, 0.9)


static func _asteroidi(g: Node3D) -> void:
	_fascia(g, true)


static func _kuiper(g: Node3D) -> void:
	_fascia(g, false)


## Una fascia del Sistema Solare (R-COS-1371): il Sole, le orbite dei pianeti vicini con i pianeti, e i sassi alle distanze
## dei dati: la fascia degli asteroidi con le lacune di Kirkwood, quella di Kuiper piu fitta nella parte classica, con i
## plutini. Licenza: il Sole, i pianeti e i sassi sono molto piu grandi del vero.
static func _fascia(g: Node3D, asteroidi: bool) -> void:
	var m := FormeDelleVoci.MISURE_DEL_SISTEMA_SOLARE
	var piano := _in_piano(g, -0.95)
	var scala := 1.16 / float(m["orbite"]["Giove"] if asteroidi else m["fascia_di_kuiper"][1])
	var angolo := 2.2
	for p in (["Terra", "Marte", "Giove"] if asteroidi else ["Saturno", "Urano", "Nettuno"]):
		var o := float(m["orbite"][p]) * scala
		_orbita(piano, o)
		angolo += 1.9
		_s.corpo(Scultura.parte(p, piano, Vector3(cos(angolo), sin(angolo), 0.0) * o), 0.075 if p == "Giove" else 0.05,
			ColoriDegliOggetti.PIANETI[p], 0.15, 2)
	var sassi := []
	var colori: Array = ColoriDegliOggetti.ASTEROIDI if asteroidi else ColoriDegliOggetti.KUIPER
	while sassi.size() < 900:
		var a: float
		var inclinato := 0.035
		if asteroidi:
			a = lerpf(m["fascia_degli_asteroidi"][0], m["fascia_degli_asteroidi"][1], _s.a_caso())
			if m["lacune_di_kirkwood"].any(func(l): return absf(a - float(l)) < float(m["mezza_lacuna"])):
				continue
		else:
			var x := _s.a_caso()
			if x < 0.55:
				a = lerpf(m["fascia_classica"][0], m["fascia_classica"][1], _s.a_caso())
			elif x < 0.75:
				a = float(m["plutini"]) + 0.4 * _s.raccolto()
				inclinato = 0.08
			else:
				a = lerpf(m["fascia_di_kuiper"][0], m["fascia_di_kuiper"][1], _s.a_caso())
				inclinato = 0.12
		var t := _s.a_caso() * TAU
		var q := a * scala
		sassi.append([Vector3(q * cos(t), q * sin(t), inclinato * q * _s.raccolto()), 0.006 + 0.016 * pow(_s.a_caso(), 4.0),
			(colori[_s.caso.randi() % colori.size()] as Color).lightened(0.12)])
	_sassi(piano, sassi)
	_stella(g, 0.13 if asteroidi else 0.09)


## La nube di Oort (R-COS-2366): quasi tonda fuori, e dentro il disco piu fitto dei modelli; il Sole un punto.
static func _nube_di_oort(g: Node3D) -> void:
	var ciuffi := []
	for _i in 900:
		ciuffi.append([_s.direzione() * (1.14 - 0.5 * pow(_s.a_caso(), 2.2)), 3.4,
			Scultura.tra(Color("#3f539c"), ColoriDegliOggetti.COMETE_DI_OORT, pow(_s.a_caso(), 2.0)), null])
	_s.gas(g, ciuffi, 16, 2, 2.2, 1.0, 0.075).name = "guscio"
	_s.gas(_in_piano(g, -1.1), _anello(0.06, 0.52, func(q: float) -> Color:
		return Scultura.tra(ColoriDegliOggetti.COMETE_DI_OORT, Color("#5f77d2"), q / 0.52), 420, 2.4, 0.05), 16, 3, 1.8, 1.4, 0.09).name = "disco"
	_stella(g, 0.05)


## L'eliosfera (R-COS-2366): la bolla del vento del Sole, con il naso a sinistra verso il gas che arriva e la coda dalla
## parte opposta, e dentro lo shock di terminazione. Licenza: la forma della coda e discussa (F-COS-1735).
static func _eliosfera(g: Node3D) -> void:
	var m := FormeDelleVoci.MISURE_DEL_SISTEMA_SOLARE
	var naso := 0.62
	var shock := naso * float(m["shock_di_terminazione"]) / float(m["eliopausa"])
	var sole := SOLE_NELL_ELIOSFERA
	var fuori := []
	for _i in 900:
		var d := _s.direzione()
		var lungo := 1.0 + 1.55 * pow(maxf(d.x, 0.0), 1.3)
		fuori.append([sole + Vector3(d.x * lungo, d.y * 1.12, d.z) * naso, 3.4, Scultura.tra(ColoriDegliOggetti.ELIOPAUSA,
			Color("#8ea3f2") if d.x < 0.0 else Color("#26356e"), absf(d.x)), atan2(d.x, -d.y)])
	_s.gas(g, fuori, 14, 3, 1.9, 2.4, 0.07).name = "bolla"
	var dentro := []
	for _i in 420:
		var d := _s.direzione()
		dentro.append([sole + d * shock * Vector3(1.05, 1.0, 1.0), 2.4, Scultura.tra(ColoriDegliOggetti.SHOCK_DI_TERMINAZIONE,
			Color("#b98cff"), _s.a_caso()), atan2(d.x, -d.y)])
	_s.gas(g, dentro, 12, 2, 1.8, 1.8, 0.05).name = "shock"
	var piano := Scultura.nodo(g, sole, Vector3(-1.05, 0.12, 0.0))
	for r in [0.09, 0.15, 0.21]:
		_orbita(piano, r)
	_stella(Scultura.nodo(g, sole), 0.05)


## Una cometa (R-COS-2481): il nucleo scuro nella chioma, la coda di polvere curva e bianco giallastra, quella di ioni
## dritta e azzurra (F-COS-1731).
static func _comete(g: Node3D) -> void:
	var testa := TESTA_DELLA_COMETA
	var ciuffi := []
	for _i in 520:
		var t := pow(_s.a_caso(), 0.8)
		var qui := coda_di_polvere(t)
		var largo := 0.05 + 0.2 * t
		ciuffi.append([qui + Vector3(_s.raccolto(), _s.raccolto(), _s.raccolto()) * largo, 2.2 + 2.6 * t,
			Scultura.sulla_strada(Scultura.tra(ColoriDegliOggetti.CODA_DI_POLVERE, ColoriDegliOggetti.FONDO_DELLA_CODA_DI_POLVERE, t * 1.1), 0, t), -0.55 - 0.3 * (0.5 - t)])
	for _i in 420:
		var t := pow(_s.a_caso(), 0.8)
		ciuffi.append([coda_di_ioni(t) + Vector3(0.0, _s.raccolto() * (0.012 + 0.035 * t), 0.0), 1.2 + 1.2 * t,
			Scultura.sulla_strada(Scultura.tra(ColoriDegliOggetti.CODA_DI_IONI, ColoriDegliOggetti.FONDO_DELLA_CODA_DI_IONI, t), 1, t), -0.21])
	for _i in 160:
		var d := _s.direzione() * pow(_s.a_caso(), 1.3) * 0.3
		ciuffi.append([testa + d, 2.8, Scultura.sulla_strada(Scultura.tra(ColoriDegliOggetti.CHIOMA, Color("#8ea3f2"), d.length() * 3.0), 2, d.length() * 3.0), null])
	_s.gas(g, ciuffi, 24, 3, 1.6, 2.0, 0.12).name = "code"
	_s.corpo(Scultura.parte("nucleo", g, testa + Vector3(0.0, 0.0, 0.3)), 0.12, func(d: Vector3) -> Color:
		return ColoriDegliOggetti.NUCLEO_DELLA_COMETA.lightened(0.25 * Scultura.macchie(d, 3.0)), 0.05, 3, 0.9,
		func(d: Vector3) -> float: return 0.75 + 0.6 * Scultura.macchie(d, 1.4, 8.0))


## Il mezzo delle due code a "t" (da 0 a 1) della loro lunghezza, dalla testa in fuori.
static func coda_di_polvere(t: float) -> Vector3:
	return TESTA_DELLA_COMETA.lerp(Vector3(1.12, -0.42, 0.0), t) + Vector3(-0.22, -0.34, 0.0) * sin(t * PI * 0.8) * 1.1


static func coda_di_ioni(t: float) -> Vector3:
	return TESTA_DELLA_COMETA.lerp(Vector3(1.2, 0.2, 0.0), t)


## Lo Sciame di meteore (R-COS-2481), come l'evento (R-COS-2233): una cometa passa e lascia una scia di polvere, e i
## granelli cadono in strisce parallele che si accendono.
static func _sciame_di_meteore(g: Node3D) -> void:
	var polvere := []
	for _i in 620:
		var t := pow(_s.a_caso(), 0.8)
		var largo := lerpf(0.13, 0.035, t)
		polvere.append([sulla_strada_dello_sciame(t) + Vector3(_s.raccolto(), _s.raccolto(), _s.raccolto()) * largo, lerpf(2.6, 1.7, t),
			Scultura.sulla_strada(Scultura.tra(ColoriDegliOggetti.FONDO_DELLA_CODA_DI_POLVERE, ColoriDegliOggetti.CODA_DI_POLVERE, 0.25 + 0.75 * t), 0, t), null])
	_s.gas(g, polvere, 20, 3, 1.7, 1.6, 0.13).name = "polvere"
	var ciuffi := []
	var inclinate := atan2(CADUTA.y, CADUTA.x)
	for k in STRISCE.size():
		var capi := striscia(k)
		for _i in 90:
			var t := pow(_s.a_caso(), 0.7)
			ciuffi.append([capi[0].lerp(capi[1], t) + Vector3(0.006 * _s.raccolto(), 0.0, 0.0), 0.7 + 1.0 * t,
				Scultura.sulla_strada(Scultura.tra(ColoriDegliOggetti.FONDO_DELLA_CODA_DI_POLVERE, ColoriDegliOggetti.CODA_DELLA_SCIA, t), k, t), inclinate])
	_s.gas(g, ciuffi, 12, 3, 1.4, 3.2, 0.16).name = "scie"
	for k in STRISCE.size():
		_sassi(g, [[striscia(k)[1], 0.024, ColoriDegliOggetti.METEORA]], "testa %d" % k)
	_cometa_dello_sciame(Scultura.parte("cometa", g, sulla_strada_dello_sciame(1.0)))


## La cometa che passa: il nucleo scuro, la chioma, e la coda di ioni dalla parte opposta alla stella, che sta sotto.
static func _cometa_dello_sciame(g: Node3D) -> void:
	var ciuffi := []
	for _i in 190:
		var t := pow(_s.a_caso(), 0.8)
		ciuffi.append([CODA_DELLO_SCIAME * t + Vector3(0.0, _s.raccolto() * (0.02 + 0.03 * t), 0.0), 1.1 + 0.8 * t,
			Scultura.tra(ColoriDegliOggetti.CODA_DI_IONI, ColoriDegliOggetti.FONDO_DELLA_CODA_DI_IONI, t), atan2(CODA_DELLO_SCIAME.y, CODA_DELLO_SCIAME.x)])
	for _i in 130:
		var d := _s.direzione() * pow(_s.a_caso(), 1.3) * 0.24
		ciuffi.append([d, 2.4, Scultura.tra(ColoriDegliOggetti.CHIOMA, ColoriDegliOggetti.CODA_DI_POLVERE, d.length() * 4.0), null])
	_s.gas(g, ciuffi, 22, 3, 1.6, 2.0, 0.13)
	_s.corpo(Scultura.nodo(g, Vector3(0.0, 0.0, 0.3)), 0.095, func(d: Vector3) -> Color:
		return ColoriDegliOggetti.NUCLEO_DELLA_COMETA.lightened(0.25 * Scultura.macchie(d, 3.0)), 0.05, 3, 0.9,
		func(d: Vector3) -> float: return 0.75 + 0.6 * Scultura.macchie(d, 1.4, 8.0))


## Dov'e la cometa dello sciame a "t" (da 0 a 1) della sua strada.
static func sulla_strada_dello_sciame(t: float) -> Vector3:
	return Scultura.sulla_curva(PackedVector3Array(STRADA_DELLO_SCIAME), t)


## I due capi della striscia "k" dello sciame: dove si accende, e dove arriva la testa.
static func striscia(k: int) -> Array[Vector3]:
	var q: Array = STRISCE[k]
	var da := sulla_strada_dello_sciame(q[0]) + CADUTA * float(q[1])
	return [da, da + CADUTA * float(q[2])]


## I solidi piu antichi (F-COS-1736): un pezzo di meteorite come quello di Allende, scuro, con le inclusioni bianche e rosa
## e le condrule tonde.
static func _solidi_antichi(g: Node3D) -> void:
	var dentro := []
	for i in 90:
		dentro.append([_s.direzione(), 0.07 + 0.13 * pow(_s.a_caso(), 2.0),
			ColoriDegliOggetti.INCLUSIONI[i % 3] if i % 5 < 2 else ColoriDegliOggetti.CONDRULE[i % 3]])
	_s.corpo(Scultura.parte("meteorite", g, Vector3.ZERO, Vector3(0.2, 0.3, 0.35)), 1.0, func(d: Vector3) -> Color:
		for c in dentro:
			if d.dot(c[0]) > 0.95 and d.angle_to(c[0]) < c[1] * (0.75 + 0.5 * Scultura.macchie(d, 5.0, 3.0)):
				return c[2]
		return Scultura.tra(ColoriDegliOggetti.CROSTA_DEL_METEORITE, ColoriDegliOggetti.MATRICE, Scultura.macchie(d, 2.0, 7.0) * 1.6 - 0.3),
		0.08, 11, 0.6, func(d: Vector3) -> float: return (0.86 + 0.42 * Scultura.macchie(d, 1.1, 19.0)) * (1.0 - 0.16 * absf(d.y)))


## Il Raggio cosmico (R-COS-642): un protone velocissimo spezza un nucleo di carbonio-12, ed escono un nucleo di boro-10,
## due protoni e un neutrone, ognuno con la sua scia. Licenza: quali pezzi escono lo sceglie il gioco, tra quelli possibili.
static func _raggio_cosmico(g: Node3D) -> void:
	var urto := URTO
	var ciuffi := []
	var scie := [[Vector3(-1.24, 0.42, 0.0), urto, Color("#e4eaff")]]
	for q in [[Vector3(0.5, -0.36, 0.0), 5, 5], [Vector3(0.16, 0.92, 0.0), 1, 0], [Vector3(1.08, 0.44, 0.0), 1, 0],
			[Vector3(-0.36, -0.94, 0.0), 0, 1]]:
		scie.append([urto, q[0], Color("#ffd27a")])
		var pezzo := Scultura.parte("pezzo %d" % (scie.size() - 2), g, q[0])
		for i in int(q[1]) + int(q[2]):
			var d := _s.direzione() * (0.0 if q[1] + q[2] == 1 else 0.15)
			_s.corpo(Scultura.nodo(pezzo, d), 0.09, ColoriDegliOggetti.PROTONE if i < q[1] else ColoriDegliOggetti.NEUTRONE, 0.12, 2)
	for k in scie.size():
		var scia: Array = scie[k]
		var da: Vector3 = scia[0]
		var fino_a: Vector3 = scia[1]
		for _i in 130:
			var t := pow(_s.a_caso(), 0.6)
			ciuffi.append([da.lerp(fino_a, t), 0.8 + 0.8 * t, Scultura.sulla_strada(Scultura.tra(Color("#3a4aa0"), scia[2], t), k, t), atan2(fino_a.y - da.y, fino_a.x - da.x)])
	for _i in 120:
		var d := _s.direzione() * pow(_s.a_caso(), 1.5) * 0.24
		ciuffi.append([urto + d, 1.8, Scultura.sulla_strada(Scultura.tra(ColoriDegliOggetti.LUCE_CALDA, Color("#ff9b5a"), d.length() * 4.0), scie.size(), d.length()), atan2(d.y, d.x)])
	_s.gas(g, ciuffi, 14, 3, 1.5, 2.8, 0.15).name = "scie"
	_s.corpo(Scultura.parte("raggio", g, urto + Vector3(-0.3, 0.1, 0.1)), 0.09, ColoriDegliOggetti.PROTONE, 0.2, 2)
