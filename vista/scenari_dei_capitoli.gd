class_name ScenariDeiCapitoli
extends RefCounted
## Gli scenari delle zone dei capitoli, dal 2 al 7 (R-COS-1935): come si vede ogni zona quando il suo nodo e
## aperto, a facce piatte, ferma, divisa in parti che i passaggi muovono (passaggi_della_discesa.gd). Ogni capitolo
## nasce dalla materia di quello prima: le ceneri che si addensano in una stella piu piccola, le due stelle di neutroni
## nella spirale, l'oro che arricchisce la galassia, il disco, il Sole, e poi la galassia come un punto sulla ragnatela.
## La galassia e la casa del Sole si intravedono gia spente prima di aprirsi.
## Licenza: le misure e le distanze sono schiacciate, e una kilonova sola accende tutta la galassia.

const _STRATI := ZoneDellAlbero.STRATI
## Dove stanno le cose della discesa, in unita del disegno (FormaDellAlbero.SCALA): il disegno fermo di questo file e le
## animazioni di passaggi_della_discesa.gd partono dagli stessi punti.
const CENTRO_DELLA_STELLA_GIALLA := Vector2(180.0, 2716.0)
const CENTRO_DELLA_SPIRALE := Vector2(216.0, 4180.0)
const CENTRO_DELLA_PRIMA_SFERA := Vector2(110.0, 4161.0)
const CENTRO_DELLA_SECONDA_SFERA := Vector2(321.0, 4199.0)
const CENTRO_DEI_BRACCI := Vector2(180.0, 5086.0)
const CUORE_DELLA_GALASSIA := Vector2(180.0, 5082.0)
const CIMA_DELLE_CODE := Vector2(180.0, 5140.0)
const CENTRO_DEL_DISCO := Vector2(180.0, 5572.0)
## Il disco visto di sbieco: quanto e alto rispetto a quanto e largo.
const SCHIACCIAMENTO_DEL_DISCO := 0.42
const CIMA_DELL_IMBUTO := Vector2(180.0, 5640.0)
const CENTRO_DEL_SOLE := Vector2(180.0, 5986.0)
const SOLE_NELLA_CASA := Vector2(146.0, 6508.0)
## I colori dei bracci spenti della galassia.
const C_BRACCI_SPENTI := ColoriDegliOggetti.BRACCI_SPENTI


## Aggiunge a "parti" gli scenari delle zone accese (una per zona di ZoneDellAlbero), ognuno nella sua parte, [nome,
## tavolozza], nell'ordine in cui si disegnano. "passaggio" e quello in corso, da 1 a 7 (0 nessuno): durante il suo
## passaggio resta anche cio che alla fine e coperto o sparisce.
static func aggiungi(parti: Array, accese: Array, passaggio: int = 0) -> void:
	var cap := func(n: int) -> bool: return accese[_STRATI + n - 1]
	if cap.call(2):
		_stella_piu_piccola(parti)
	if cap.call(3):
		_spirale(parti)
	if cap.call(3) and (not cap.call(4) or passaggio == 4):
		var spenta := _nuova(parti, "bracci_spenti")
		_bracci(spenta, func(i: int, _o: float) -> Color: return C_BRACCI_SPENTI[i % 2])
		PezziDelFondale.sfera(spenta, CUORE_DELLA_GALASSIA, 36.0, ColoriDegliOggetti.CUORE_SPENTO, 9)
	if cap.call(4):
		_galassia(parti)
	if cap.call(5):
		_disco(parti)
	if cap.call(6):
		_sole(parti)
	if cap.call(6) and (not cap.call(7) or passaggio == 7):
		_casa_nostra(_nuova(parti, "casa_spenta"), ColoriDegliOggetti.CASA_SPENTA, ColoriDegliOggetti.CUORE_DELLA_CASA_SPENTA,
			ColoriDegliOggetti.SOLE.darkened(ColoriDegliOggetti.LUCE_DEL_SOLE_SPENTO))
	if cap.call(7):
		_ragnatela(_nuova(parti, "ragnatela"))


static func _nuova(parti: Array, nome: String) -> PezziDelFondale.Tavolozza:
	var t := PezziDelFondale.Tavolozza.new()
	parti.append([nome, t])
	return t


static func _rombo_in(t: PezziDelFondale.Tavolozza, colore: Color, p: Vector3, scala: float = 1.0, h: float = 1.0) -> void:
	t.aggiungi(colore, PezziDelFondale.rombo(p.x, p.y, p.z * scala, h))


## Le schegge di carbonio e ossigeno seguono il filone, si addensano e diventano la stella piu piccola.
static func _stella_piu_piccola(parti: Array) -> void:
	var t := _nuova(parti, "ceneri")
	var ceneri := [ColoriDegliOggetti.STRATO_DI_CARBONIO, ColoriDegliOggetti.STRATO_DI_ELIO, ColoriDegliOggetti.STRATO_DI_NEON,
		ColoriDegliOggetti.STRATO_DI_IDROGENO]
	for i in 74:
		var k := i / 74.0
		var a := i * 2.4
		var r := 30.0 + (1.0 - k) * 210.0
		var x := 180.0 + cos(a) * r * 0.8
		var y := 2716.0 - (1.0 - k) * 215.0 + sin(a) * r * 0.3 * k
		t.aggiungi((ceneri[i % 4] as Color).lerp(FondaleDellaDiscesa.C_CIELO, 0.12 + (1.0 - k) * 0.3),
			PezziDelFondale.rombo(x, y, 2.5 + PezziDelFondale.caso(i) * 6.5, 0.8 + PezziDelFondale.caso(i + 5) * 0.6))
	t = _nuova(parti, "stella_gialla")
	PezziDelFondale.sfera(t, CENTRO_DELLA_STELLA_GIALLA, 96.0, ColoriDegliOggetti.STELLA_GIALLA_DELLA_DISCESA, 3, 4)
	PezziDelFondale.sfera(t, Vector2(322, 2650), 18.0, ColoriDegliOggetti.STELLA_PICCOLA_DELLA_DISCESA, 8)


## I resti dei capitoli 1 e 2 si trovano e girano uno attorno all'altro, poi cade la pioggia d'oro.
static func _spirale(parti: Array) -> void:
	var t := _nuova(parti, "spirale_onde")
	for p: Vector3 in PezziDelFondale.onda(CENTRO_DELLA_SPIRALE, Vector2(112, 62), PI * 0.1, PI * 3.1, 60, 1.0, 7.0, 2.2):
		_rombo_in(t, ColoriDegliOggetti.ONDA_GRAVITAZIONALE.darkened(0.3), p)
	for p: Vector3 in PezziDelFondale.onda(CENTRO_DELLA_SPIRALE, Vector2(112, 62), PI * 1.1, PI * 4.1, 60, 1.0, 7.0, 2.2):
		_rombo_in(t, ColoriDegliOggetti.ONDA_GRAVITAZIONALE, p)
	t = _nuova(parti, "spirale_sfere")
	PezziDelFondale.sfera(t, CENTRO_DELLA_PRIMA_SFERA, 15.0, ColoriDegliOggetti.STELLA_DI_NEUTRONI, 4)
	PezziDelFondale.sfera(t, CENTRO_DELLA_SECONDA_SFERA, 14.0, ColoriDegliOggetti.STELLA_DI_NEUTRONI, 6)
	t = _nuova(parti, "pioggia")
	for i in 90:
		var x := 14.0 + PezziDelFondale.caso(i + 20) * 332.0
		var y := 4330.0 + pow(PezziDelFondale.caso(i + 60), 0.8) * 440.0
		var h := 6.0 + PezziDelFondale.caso(i) * 22.0
		t.aggiungi(ColoriDegliOggetti.PIOGGIA_D_ORO[0 if PezziDelFondale.caso(i + 4) > 0.5 else 1],
			[Vector2(x - 1.2, y), Vector2(x, y - h), Vector2(x + 1.2, y), Vector2(x, y + 4.0)])


## I due bracci della galassia, con il colore di ogni punto dato da "colore_del_punto(i, o)".
static func _bracci(t: PezziDelFondale.Tavolozza, colore_del_punto: Callable) -> void:
	for o: float in [0.0, PI]:
		var punti := punti_del_braccio(o)
		for i in punti.size():
			var p: Vector3 = punti[i]
			var e := (PezziDelFondale.caso(i + o) - 0.5) * 14.0
			t.aggiungi(colore_del_punto.call(i, o), PezziDelFondale.rombo(p.x + e, p.y + e * 0.5,
				p.z * (0.6 + PezziDelFondale.caso(i + 9) * 0.5), 0.55))


## I punti di uno dei due bracci della galassia, quello che parte dall'angolo "o".
static func punti_del_braccio(o: float) -> Array:
	return PezziDelFondale.onda(CENTRO_DEI_BRACCI, Vector2(200, 92), o, o + PI * 2.3, 54, 5.0, 19.0, 1.9)


## La pioggia d'oro cade nel gas della galassia, che c'e gia, e la accende.
static func _galassia(parti: Array) -> void:
	var t := _nuova(parti, "pioggia_oro")
	for j in 22:
		var x0 := 10.0 + j * 16.2
		var lato := -1.0 if x0 < 180.0 else 1.0
		var x1 := 180.0 + lato * (190.0 - absf(x0 - 180.0) * 0.25)
		var y1 := 5060.0 + PezziDelFondale.caso(j) * 50.0
		for i in 13:
			var k := (i + PezziDelFondale.caso(j * 20 + i) * 0.8) / 13.0
			var x := x0 + (x1 - x0) * k * k
			var y := 4740.0 + (y1 - 4740.0) * k
			var oro: Color = ColoriDegliOggetti.PIOGGIA_D_ORO[2 if PezziDelFondale.caso(i + j) > 0.5 else 1]
			t.aggiungi(oro.lerp(ColoriDegliOggetti.BRACCI_NELLA_DISCESA[2], k * 0.85),
				PezziDelFondale.rombo(x, y, 1.4 + k * 3.4, 1.8 - k))
	t = _nuova(parti, "galassia")
	var viola := ColoriDegliOggetti.BRACCI_NELLA_DISCESA
	_bracci(t, func(i: int, o: float) -> Color:
		if PezziDelFondale.caso(i * 5 + o + 2.0) > 0.8:
			return ColoriDegliOggetti.ORO_DEI_BRACCI
		return viola[mini(3, floori(PezziDelFondale.caso(i * 3 + o) * 3.6))])
	PezziDelFondale.sfera(t, CUORE_DELLA_GALASSIA, 36.0, ColoriDegliOggetti.CUORE_NELLA_DISCESA, 9)


## La coda di un braccio scende, porta la polvere e si avvolge nel disco.
static func _disco(parti: Array) -> void:
	var t := _nuova(parti, "code")
	for i in 90:
		var k := i / 90.0
		var x := 350.0 - sin(k * PI) * 26.0 - (1.0 - k) * 40.0 + (PezziDelFondale.caso(i) - 0.5) * 26.0
		var y := CIMA_DELLE_CODE.y + k * 420.0
		t.aggiungi(ColoriDegliOggetti.BRACCI_NELLA_DISCESA[2].lerp(ColoriDegliOggetti.ANELLI_DI_POLVERE[1], k),
			PezziDelFondale.rombo(x, y, 3.0 + PezziDelFondale.caso(i + 3) * 6.0, 0.7))
		var x2 := 10.0 + sin(k * PI) * 24.0 + (PezziDelFondale.caso(i + 200) - 0.5) * 24.0
		t.aggiungi(ColoriDegliOggetti.BRACCI_NELLA_DISCESA[1].lerp(ColoriDegliOggetti.ANELLI_DI_POLVERE[0], k),
			PezziDelFondale.rombo(x2, y + 10.0, 3.0 + PezziDelFondale.caso(i + 33) * 6.0, 0.7))
	t = _nuova(parti, "disco")
	var tinte := ColoriDegliOggetti.ANELLI_DI_POLVERE
	var anelli := [[188.0, tinte[0]], [160.0, tinte[1]], [128.0, tinte[2]], [100.0, tinte[3]], [72.0, tinte[4]],
		[46.0, tinte[5]]]
	for g in anelli.size():
		var fuori: float = anelli[g][0]
		var colore: Color = anelli[g][1]
		var dentro := fuori - 21.0
		var q := func(r: float, a: float) -> Vector2: return Vector2(CENTRO_DEL_DISCO.x + r * cos(a), CENTRO_DEL_DISCO.y + r * SCHIACCIAMENTO_DEL_DISCO * sin(a))
		for i in 26:
			var a := i / 26.0 * TAU
			var b := (i + 1) / 26.0 * TAU
			var l := PezziDelFondale.caso(g * 40 + i)
			var verso := Color.WHITE if l > 0.5 else PezziDelFondale.C_OMBRA_DELLE_FACCE
			t.aggiungi(colore.lerp(verso, roundf(l * 4.0) / 4.0 * 0.2),
				[q.call(fuori, a), q.call(fuori, b), q.call(dentro, b), q.call(dentro, a)])
	PezziDelFondale.sfera(t, Vector2(180, 5560), 26.0, ColoriDegliOggetti.CUORE_DEL_DISCO, 12)


## Il centro del disco cade su se stesso e si accende: e il Sole, con i suoi pianeti.
static func _sole(parti: Array) -> void:
	var t := _nuova(parti, "imbuto")
	var polveri := ColoriDegliOggetti.POLVERE_CHE_SI_AVVOLGE
	for i in 120:
		var k := PezziDelFondale.caso(i + 900)
		var largo := 118.0 * pow(1.0 - k, 1.6) + 12.0
		var x := 180.0 + (PezziDelFondale.caso(i + 950) - 0.5) * 2.0 * largo
		var y := CIMA_DELL_IMBUTO.y + k * 290.0
		t.aggiungi((polveri[i % 3] as Color).lerp(ColoriDegliOggetti.ORO_DELL_IMBUTO, k * 0.8),
			PezziDelFondale.rombo(x, y, 2.0 + PezziDelFondale.caso(i) * 5.0, 1.0 + k))
	t = _nuova(parti, "sole")
	PezziDelFondale.sfera(t, CENTRO_DEL_SOLE, 74.0, ColoriDegliOggetti.SOLE, 15, 4)
	t = _nuova(parti, "pianeti")
	var pianeti := [[24.0, 6236.0, 9.0, ColoriDegliOggetti.MERCURIO], [326.0, 6226.0, 13.0, ColoriDegliOggetti.TERRA],
		[50.0, 6310.0, 24.0, ColoriDegliOggetti.GIOVE], [306.0, 6340.0, 19.0, ColoriDegliOggetti.SATURNO],
		[62.0, 6430.0, 13.0, ColoriDegliOggetti.URANO], [310.0, 6448.0, 13.0, ColoriDegliOggetti.NETTUNO]]
	for i in pianeti.size():
		PezziDelFondale.sfera(t, Vector2(pianeti[i][0], pianeti[i][1]), pianeti[i][2], pianeti[i][3], 30 + i)


## La galassia di casa, piccola, con il Sole a meta del disco.
static func _casa_nostra(t: PezziDelFondale.Tavolozza, colori: Array, cuore: Color, sole: Color) -> void:
	for o: float in [0.0, PI]:
		var punti := PezziDelFondale.onda(Vector2(180, 6500), Vector2(92, 30), o, o + PI * 2.3, 46, 2.0, 9.0, 1.8)
		for i in punti.size():
			_rombo_in(t, colori[i % 3], punti[i], 1.0, 0.5)
	PezziDelFondale.sfera(t, Vector2(180, 6499), 13.0, cuore, 9)
	PezziDelFondale.sfera(t, SOLE_NELLA_CASA, 7.0, sole, 3)


## Ci si allontana: la galassia e un punto su un filamento della ragnatela, e il gas scorre dai filamenti verso di lei.
static func _ragnatela(t: PezziDelFondale.Tavolozza) -> void:
	var nodi: Array[Vector2] = []
	for i in 46:
		nodi.append(Vector2(PezziDelFondale.caso(i + 700) * 380.0 - 10.0, 6610.0 + PezziDelFondale.caso(i + 800) * 440.0))
	var filo := ColoriDegliOggetti.FILO_DI_GAS_NELLA_DISCESA
	for i in nodi.size():
		var vicini := range(nodi.size())
		vicini.sort_custom(func(a, b): return nodi[i].distance_squared_to(nodi[a]) < nodi[i].distance_squared_to(nodi[b]))
		for j: int in vicini.slice(1, 4):
			if j > i:
				t.tratto(filo, nodi[i], nodi[j], 3.0)
		if nodi[i].y < 6730.0:
			# Il filamento che porta il gas alla galassia di casa: una curva fino al nodo.
			var controllo := Vector2(180.0 + (nodi[i].x - 180.0) * 0.3, nodi[i].y - 40.0)
			var prima := Vector2(180, 6500)
			for k in range(1, 13):
				var u := k / 12.0
				var dopo := Vector2(180, 6500).lerp(controllo, u).lerp(controllo.lerp(nodi[i], u), u)
				t.tratto(filo, prima, dopo, 3.0)
				prima = dopo
	var viola := ColoriDegliOggetti.NODI_NELLA_DISCESA
	for i in nodi.size():
		t.aggiungi(viola[i % 3], PezziDelFondale.rombo(nodi[i].x, nodi[i].y, 4.0 + PezziDelFondale.caso(i) * 8.0))
	_casa_nostra(t, ColoriDegliOggetti.CASA_NELLA_DISCESA, ColoriDegliOggetti.CUORE_NELLA_DISCESA, ColoriDegliOggetti.SOLE)
