class_name ScenariDeiCapitoli
extends RefCounted
## Le scene della discesa dell'albero fuori dalla roccia, dall'esplosione della stella alla ragnatela cosmica: come si vede
## ogni zona quando il suo nodo e aperto. Ogni scena e fatta di parti con un nome, ferme, che un passaggio muove
## (passaggi_della_discesa.gd). I solidi sono a facce (FacceASchermo), il gas e le polveri veli morbidi con i grani
## (VeliDiGas), e lasciano libero il posto dei nodi. Tutto viene da numeri a caso fissi: la scena e sempre la stessa, e si
## costruisce una volta sola, quando serve.
## Licenza: le misure e le distanze sono schiacciate, e una kilonova sola accende tutta la galassia.

## Dove stanno le cose della discesa, in unita del disegno (FormaDellAlbero.SCALA): le scene ferme di questo file e i
## passaggi partono dagli stessi punti.
const CENTRO_DELL_ESPLOSIONE := Vector2(180.0, 1800.0)
const CENTRO_DELLA_KILONOVA := Vector2(180.0, 4262.0)
const STELLE_DI_NEUTRONI: Array[Vector2] = [Vector2(148.0, 4256.0), Vector2(214.0, 4270.0)]
const CENTRO_DELLA_GALASSIA := Vector2(180.0, 5084.0)
const CENTRO_DEL_DISCO := Vector2(180.0, 5640.0)
const CENTRO_DEL_SOLE := Vector2(180.0, 5990.0)
const CASA_NELLA_RAGNATELA := Vector2(146.0, 6508.0)
## Quanto il disco di polvere e la galassia, visti di sbieco, sono alti rispetto a quanto sono larghi.
const SCHIACCIAMENTO_DEL_DISCO := 0.54
const SCHIACCIAMENTO_DELLA_GALASSIA := 0.6
const PENDENZA_DELLA_GALASSIA := -0.42
## Quanto il gas copre la notte: sopra 1 i veli si sommano in nubi piene.
const PIENEZZA_DEL_GAS := 1.6
## La galassia prima che la kilonova la arricchisca: la stessa, al buio.
const GALASSIA_AL_BUIO := ColoriDegliOggetti.GALASSIA_AL_BUIO

## I colori dell'esplosione, dal cuore verso fuori: gli strati cadono nell'ordine in cui stavano.
const STRATI_CHE_VOLANO := [ColoriDegliOggetti.FERRO_NEL_NUMERO, ColoriDegliOggetti.FERRO_NEL_NUMERO, ColoriDegliOggetti.STRATO_DI_OSSIGENO, ColoriDegliOggetti.STRATO_DI_NEON,
	ColoriDegliOggetti.STRATO_DI_CARBONIO, ColoriDegliOggetti.STRATO_DI_ELIO, ColoriDegliOggetti.STRATO_DI_IDROGENO, ColoriDegliOggetti.STRATO_DI_IDROGENO]
## I gusci della stella gialla: mezza larghezza, quanto scendono, il colore.
const GUSCI_DELLA_STELLA_GIALLA := [[250.0, 330.0, ColoriDegliOggetti.STRATO_DI_ELIO], [395.0, 520.0, ColoriDegliOggetti.GUSCIO_ROSA],
	[560.0, 730.0, ColoriDegliOggetti.GUSCIO_VIOLA], [720.0, 900.0, ColoriDegliOggetti.STRATO_DI_IDROGENO]]
## I gusci della kilonova: mezza larghezza, quanto scendono, quanto salgono, quante nuvole, i colori dall'alto in basso.
const GUSCI_DELLA_KILONOVA := [
	[148.0, 452.0, 104.0, 300, [ColoriDegliOggetti.STRATO_DI_NEON, ColoriDegliOggetti.STRATO_DI_CARBONIO, ColoriDegliOggetti.GUSCIO_ROSA, ColoriDegliOggetti.VIOLA_DELLA_KILONOVA]],
	[92.0, 292.0, 66.0, 170, [ColoriDegliOggetti.STRATO_DI_OSSIGENO, ColoriDegliOggetti.STRATO_DI_NEON, ColoriDegliOggetti.STRATO_DI_CARBONIO, ColoriDegliOggetti.GUSCIO_ROSA]],
	[52.0, 150.0, 42.0, 70, [ColoriDegliOggetti.LUCE_CALDA, ColoriDegliOggetti.STRATO_DI_OSSIGENO, ColoriDegliOggetti.STRATO_DI_NEON]]]
## Le fasce del disco di polvere, tra un solco e l'altro, in parti del raggio, e quante nuvole ha ognuna.
const RAGGIO_DEL_DISCO := 200.0
const FASCE_DEL_DISCO := [[0.1, 0.3, 90], [0.35, 0.52, 130], [0.58, 0.76, 170], [0.82, 1.02, 210]]
const COLORI_DEL_DISCO := [ColoriDegliOggetti.LUCE_CALDA, ColoriDegliOggetti.STRATO_DI_OSSIGENO, ColoriDegliOggetti.STRATO_DI_NEON, ColoriDegliOggetti.STRATO_DI_CARBONIO, ColoriDegliOggetti.POLVERE_BRUNA,
	ColoriDegliOggetti.POLVERE_VIOLA, ColoriDegliOggetti.STRATO_DI_IDROGENO]
## I pianeti attorno al Sole: posto, raggio, e la voce che ha la stessa pelle.
const PIANETI := [[Vector2(262, 6096), 7.0, "Mercurio"], [Vector2(96, 6160), 11.0, "Venere"],
	[Vector2(54, 6236), 30.0, "Terra"], [Vector2(98, 6262), 7.0, "Luna"], [Vector2(258, 6250), 10.0, "Marte"],
	[Vector2(92, 6400), 38.0, "Giove"], [Vector2(238, 6420), 24.0, "Saturno"], [Vector2(330, 6446), 13.0, "Urano"]]
## La ragnatela: i nodi, e quali un filamento unisce.
const NODI_DEI_FILI: Array[Vector2] = [Vector2(96, 6500), Vector2(146, 6508), Vector2(300, 6560), Vector2(30, 6600),
	Vector2(180, 6560), Vector2(340, 6680), Vector2(20, 6860), Vector2(120, 6760), Vector2(250, 6756), Vector2(330, 6980),
	Vector2(60, 6990), Vector2(190, 6880), Vector2(210, 7030), Vector2(340, 6820), Vector2(300, 7050)]
const FILI: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 4), Vector2i(4, 2), Vector2i(0, 3), Vector2i(3, 7), Vector2i(4, 7),
	Vector2i(4, 8), Vector2i(2, 5), Vector2i(5, 8), Vector2i(7, 11), Vector2i(8, 11), Vector2i(8, 13), Vector2i(3, 6),
	Vector2i(6, 10), Vector2i(7, 10), Vector2i(10, 12), Vector2i(11, 12), Vector2i(11, 9), Vector2i(13, 9), Vector2i(12, 14),
	Vector2i(9, 14)]

## Le parti gia costruite, {nome: ArrayMesh}, e i nodi divisi per altezza, per sapere in fretta se uno e vicino.
static var _fatte := {}
static var _nodi_per_altezza := {}

var t := PezziDelFondale.Tavolozza.new()
var caso := RandomNumberGenerator.new()


## Una parte, costruita la prima volta che serve. Il nome e quello del metodo che la fa.
static func parte(nome: String) -> ArrayMesh:
	if not _fatte.has(nome):
		var s := ScenariDeiCapitoli.new()
		s.caso.seed = hash(nome)
		s._le_parti()[nome].call()
		_fatte[nome] = s.t.forma()
	return _fatte[nome]


## Le parti che ci sono, per nome.
func _le_parti() -> Dictionary:
	return {
		"cielo": _cielo, "protuberanze": _protuberanze, "gas_dell_esplosione": _gas_dell_esplosione,
		"raggi": _raggi, "getto": _getto, "gusci_gialli": _gusci_gialli,
		"gusci_della_kilonova": _gusci_della_kilonova, "stelle_di_neutroni": _stelle_di_neutroni,
		"polvere_d_oro": _polvere_d_oro, "bracci": _bracci, "cuore_della_galassia": _cuore_della_galassia,
		"disco": _disco, "orbite": _orbite, "sole": _sole, "pianeti": _pianeti, "ragnatela": _ragnatela}


# ---------- gli attrezzi ----------

func _a_caso(da: float, fino_a: float) -> float:
	return caso.randf_range(da, fino_a)


## Vero se a meno di "quanto" c'e un nodo.
static func _vicino(p: Vector2, quanto: float) -> bool:
	const PASSO := 100.0
	if _nodi_per_altezza.is_empty():
		for posto: Vector2 in FormaDellAlbero.posizioni().values():
			var chiave := floori(posto.y / FormaDellAlbero.SCALA / PASSO)
			_nodi_per_altezza.get_or_add(chiave, []).append(posto / FormaDellAlbero.SCALA)
	var qui := floori(p.y / PASSO)
	for chiave in [qui - 1, qui, qui + 1]:
		for posto: Vector2 in _nodi_per_altezza.get(chiave, []):
			if posto.distance_to(p) < quanto:
				return true
	return false


## Una nuvola lunga e larga "misura" e girata, che lascia libero il posto dei nodi.
func _nube(p: Vector2, misura: Vector2, giro: float, colore: Color, velo: float, libero := 24.0) -> void:
	if p.x > -30.0 and p.x < 390.0 and not _vicino(p, libero):
		t.nuvola(p, misura * _a_caso(0.9, 1.45), giro, Color(colore, minf(velo * PIENEZZA_DEL_GAS, 0.8)), caso.randi())


## Grani sparsi attorno a un punto.
func _grani(p: Vector2, largo: float, quanti: int, colore: Color) -> void:
	for _i in quanti:
		var dove := p + Vector2.from_angle(_a_caso(0.0, TAU)) * largo * sqrt(caso.randf())
		t.grano(dove, _a_caso(0.5, 1.3), Color(colore.lerp(Color.WHITE, 0.3 * caso.randf()), _a_caso(0.35, 0.9)))


# ---------- il cielo e la stella ----------

## Le stelle lontane, da cima a fondo, tranne davanti alla roccia.
func _cielo() -> void:
	var colori := [ColoriDegliOggetti.STELLE_GIOVANI, ColoriDegliOggetti.LUCE_CALDA, ColoriDegliOggetti.FERRO_NEL_NUMERO]
	for i in 1100:
		var p := Vector2(_a_caso(0.0, 360.0), _a_caso(0.0, FormaDellAlbero.ALTEZZA / FormaDellAlbero.SCALA))
		if p.distance_to(FormaDellAlbero.CENTRO_DELLA_STELLA) > 1542.0 or p.y > 1775.0:
			t.grano(p, 0.75 + 1.5 * pow(caso.randf(), 3.0), Color(colori[i % 3], _a_caso(0.5, 1.0)))


## I due archi di gas che escono dal bordo della stella.
func _protuberanze() -> void:
	var a := FacceASchermo.new(t)
	for arco: Vector2 in [Vector2(60, 34), Vector2(300, 46)]:
		var y := FormaDellAlbero.CENTRO_DELLA_STELLA.y - sqrt(1540.0 * 1540.0 - pow(arco.x - 180.0, 2.0)) + 6.0
		for k: float in [0.66, 1.0]:
			var strada := PackedVector2Array()
			for i in 25:
				var f := PI * i / 24.0
				strada.append(Vector2(arco.x + arco.y * k * 0.8 * cos(f), y - arco.y * k * 1.25 * sin(f)))
			a.tubo(strada, func(u: float) -> float: return 3.4 - 1.6 * sin(u * PI),
				func(u: float) -> Color: return ColoriDegliOggetti.STRATO_DI_IDROGENO.lerp(ColoriDegliOggetti.STELLE_GIOVANI, sin(u * PI)), 0.4)


# ---------- l'esplosione ----------

func _gas_dell_esplosione() -> void:
	for _i in 900:
		var p := Vector2(_a_caso(-20.0, 380.0), 1800.0 + 600.0 * pow(caso.randf(), 0.85))
		if Scultura.macchie(Vector3(p.x / 75.0, p.y / 75.0, 3.0), 1.0, 4.0) < 0.44:
			continue
		var q := p.distance_to(CENTRO_DELL_ESPLOSIONE)
		_nube(p, Vector2(22.0, 18.0), _a_caso(0.0, TAU),
			Scultura.lungo(STRATI_CHE_VOLANO, (q - 20.0) / 700.0 + _a_caso(-0.045, 0.045)), 0.34, 30.0)


func _raggi() -> void:
	var a := FacceASchermo.new(t)
	for i in 46:
		var verso := Vector2.from_angle(i / 46.0 * TAU + _a_caso(0.0, 0.1))
		var lungo := _a_caso(36.0, 86.0)
		var strada := PackedVector2Array()
		for r: float in [38.0, (38.0 + lungo) / 1.3, lungo + 38.0]:
			strada.append(CENTRO_DELL_ESPLOSIONE + verso * r)
		a.tubo(strada, func(u: float) -> float: return 3.2 * (1.0 - u) + 0.3,
			func(u: float) -> Color: return ColoriDegliOggetti.LUCE_CALDA.lerp(ColoriDegliOggetti.STRATO_DI_OSSIGENO, u), 0.65, 4)


## Il getto di materia che scende dall'esplosione e a cui sono attaccati i suoi nodi.
func _getto() -> void:
	FacceASchermo.new(t).tubo(PezziDelFondale.a_passi(PackedVector2Array([Vector2(180, 1822), Vector2(180, 1960),
		Vector2(178, 2110), Vector2(180, 2236)]), 5.0), func(u: float) -> float: return 6.5 * (1.0 - u) + 2.0,
		func(u: float) -> Color: return Scultura.lungo([ColoriDegliOggetti.LUCE_CALDA, ColoriDegliOggetti.STRATO_DI_OSSIGENO, ColoriDegliOggetti.STRATO_DI_NEON,
			ColoriDegliOggetti.STRATO_DI_ELIO], u))


# ---------- i capitoli ----------

## I gusci di gas che una stella come il Sole soffia via alla fine, uno dentro l'altro.
func _gusci_gialli() -> void:
	for g: Array in GUSCI_DELLA_STELLA_GIALLA:
		for _i in 150:
			var f := PI * _a_caso(0.02, 0.98)
			var p := FormaDellAlbero.CENTRO_DELLA_STELLA_GIALLA + Vector2(-g[0] * cos(f) + _a_caso(-10.0, 10.0),
				g[1] * sin(f) + _a_caso(-15.0, 15.0))
			_nube(p, Vector2(26.0, 14.0), -f + PI / 2.0,
				(g[2] as Color).lerp(ColoriDegliOggetti.STRATO_DI_NEON, 0.3 * caso.randf()), 0.3, 22.0)


func _gusci_della_kilonova() -> void:
	for g: Array in GUSCI_DELLA_KILONOVA:
		for _i in int(g[3]):
			var f := caso.randf() * TAU
			var alto := sin(f)
			var p := CENTRO_DELLA_KILONOVA + Vector2(-g[0] * cos(f) + _a_caso(-8.0, 8.0),
				(g[1] if alto > 0.0 else g[2]) * alto + _a_caso(-9.0, 9.0))
			var lungo := Vector2(g[0] * sin(f), (g[1] if alto > 0.0 else g[2]) * cos(f)).angle()
			_nube(p, Vector2(25.0, 19.0), lungo, Scultura.lungo(g[4], maxf(alto, 0.0) * 0.95 + _a_caso(-0.06, 0.06)),
				0.36, 0.0)


func _stelle_di_neutroni() -> void:
	var a := FacceASchermo.new(t)
	for p in STELLE_DI_NEUTRONI:
		a.corpo(p, 40.0, ImmaginiDeiDestini.crosta_di_neutroni, 7, 0.2)


## La polvere d'oro che scende dalla kilonova alla galassia.
func _polvere_d_oro() -> void:
	for _i in 150:
		var giu := caso.randf()
		var p := Vector2(180.0 + _a_caso(-0.5, 0.5) * (60.0 + 230.0 * giu), 4700.0 + 250.0 * giu)
		_nube(p, Vector2(13.0, 16.0), 0.0, ColoriDegliOggetti.STRATO_DI_OSSIGENO.lerp(ColoriDegliOggetti.VIOLA_DELLA_KILONOVA, giu * 0.7 + 0.3 * caso.randf()),
			0.2)


## Il posto a "angolo" e "raggio" nel disco inclinato della galassia.
static func nella_galassia(angolo: float, raggio: float) -> Vector2:
	return CENTRO_DELLA_GALASSIA + Vector2(raggio * cos(angolo), raggio * sin(angolo) * SCHIACCIAMENTO_DELLA_GALASSIA) \
		.rotated(PENDENZA_DELLA_GALASSIA)


## Un punto di uno dei due bracci (0 o 1), a "u" dal cuore verso fuori.
static func nel_braccio(quale: int, u: float) -> Vector2:
	return nella_galassia(quale * PI + u * 6.6, 38.0 + 232.0 * u)


func _bracci() -> void:
	for quale in 2:
		for i in 330:
			var u := i / 330.0
			var p := nella_galassia(quale * PI + u * 6.6 + _a_caso(-0.12, 0.12),
				38.0 + 232.0 * u + _a_caso(-0.5, 0.5) * (18.0 + 30.0 * u))
			var tinta := ColoriDegliOggetti.STRATO_DI_IDROGENO
			if u < 0.2:
				tinta = ColoriDegliOggetti.CUORE_DEL_DISCO
			elif caso.randf() < 0.14:
				tinta = ColoriDegliOggetti.NUBI_ROSA
			elif caso.randf() < 0.3:
				tinta = ColoriDegliOggetti.STELLE_GIOVANI
			_nube(p, Vector2(20.0, 16.0) * (1.1 - 0.4 * u), caso.randf() * TAU, tinta, 0.4, 19.0)
			if i % 3 == 0:
				_grani(p, 12.0, 3, tinta)
	for _i in 60:
		var p := nella_galassia(caso.randf() * TAU, 52.0 * pow(caso.randf(), 0.6))
		_nube(p, Vector2(16.0, 13.0), caso.randf() * TAU, ColoriDegliOggetti.LUCE_CALDA.lerp(ColoriDegliOggetti.CUORE_DEL_DISCO, caso.randf()), 0.36, 0.0)


## Il buco nero al centro, con il suo anello di luce.
func _cuore_della_galassia() -> void:
	var c := FormaDellAlbero.posizioni()["buco_nero_supermassiccio_centrale"] as Vector2 / FormaDellAlbero.SCALA
	var a := FacceASchermo.new(t)
	t.aggiungi(ColoriDegliOggetti.BUCO_NERO, range(28).map(func(i): return c + Vector2.from_angle(i / 28.0 * TAU) * 34.0))
	for davanti in [true, false]:
		a.anello(c, 33.0, 40.0, [ColoriDegliOggetti.LUCE_CALDA, ColoriDegliOggetti.STRATO_DI_OSSIGENO], 1.0, 0.0, davanti, 0.7)


## Il posto a "angolo" e "raggio" (in parti di RAGGIO_DEL_DISCO) nel disco di polvere.
static func nel_disco(angolo: float, raggio: float) -> Vector2:
	return CENTRO_DEL_DISCO + Vector2(cos(angolo), sin(angolo) * SCHIACCIAMENTO_DEL_DISCO).rotated(-0.12) \
		* raggio * RAGGIO_DEL_DISCO


func _disco() -> void:
	for f: Array in FASCE_DEL_DISCO:
		for i in int(f[2]):
			var r := _a_caso(f[0] + 0.03, f[1] - 0.03)
			var angolo: float = (i + caso.randf()) / f[2] * TAU
			var tinta := Scultura.lungo(COLORI_DEL_DISCO, r - 0.08 + _a_caso(-0.06, 0.06))
			var lungo := nel_disco(angolo + 0.05, r) - nel_disco(angolo - 0.05, r)
			t.nuvola(nel_disco(angolo, r), Vector2(15.0, 7.0), lungo.angle(), Color(tinta, 0.62), caso.randi())
			for _k in 5:
				t.grano(nel_disco(angolo + _a_caso(-0.1, 0.1), _a_caso(f[0], f[1])), _a_caso(0.5, 1.1),
					Color(tinta.lightened(0.25), _a_caso(0.4, 0.9)))
	var a := FacceASchermo.new(t)
	for p: Array in [[Vector2(70, 5610), 8.0, ColoriDegliOggetti.PIANETI["Marte"]], [Vector2(262, 5622), 11.0, ColoriDegliOggetti.PIANETI["Giove"]],
			[Vector2(150, 5716), 7.0, ColoriDegliOggetti.PIANETI["Urano"]], [Vector2(330, 5706), 9.0, ColoriDegliOggetti.STRATO_DI_IDROGENO]]:
		a.corpo(p[0], p[1], p[2], 3)


func _orbite() -> void:
	for q: float in [104.0, 150.0, 214.0, 290.0]:
		var prima := Vector2.INF
		for i in 61:
			var f := 0.02 + i / 60.0 * (PI - 0.04)
			var p := Vector2(180.0 + q * cos(f), 6010.0 + q * 0.93 * sin(f))
			if prima.is_finite():
				t.tratto(Stile.C_ORBITA_NELL_ALBERO, prima, p, 1.3)
			prima = p


func _sole() -> void:
	FacceASchermo.new(t).corpo(CENTRO_DEL_SOLE, 92.0,
		func(d: Vector3) -> Color: return ImmaginiDeiCorpi.pelle_del_sole(d).lerp(ColoriDegliOggetti.STELLA_GIALLA_DELLA_DISCESA, 0.4),
		8, 0.42)


func _pianeti() -> void:
	var a := FacceASchermo.new(t)
	for p: Array in PIANETI:
		var saturno: bool = p[2] == "Saturno"
		if saturno:
			a.anello(p[0], 33.0, 48.0, [ColoriDegliOggetti.ANELLI["Saturno"], ColoriDegliOggetti.SATURNO], 0.42, 0.28, false, 0.3)
		var tinta := ImmaginiDeiCorpi.tinta(FormeDelleVoci.FORME_DEL_SISTEMA_SOLARE[p[2]])
		# Le fasce pendono come l'asse del pianeta.
		var pende := Basis.from_euler(Vector3(-0.3, 0.0, 0.3))
		a.corpo(p[0], p[1], func(d: Vector3) -> Color: return tinta.call(pende * d), 7 if p[1] > 20.0 else 4)
		if saturno:
			a.anello(p[0], 33.0, 48.0, [ColoriDegliOggetti.ANELLI["Saturno"], ColoriDegliOggetti.SATURNO], 0.42, 0.28, true, 0.3)


func _ragnatela() -> void:
	for f in FILI:
		var da := NODI_DEI_FILI[f.x]
		var a := NODI_DEI_FILI[f.y]
		var passi := int(da.distance_to(a) / 7.0)
		for i in passi:
			var u := float(i) / passi
			var p := da.lerp(a, u) + Vector2(sin(u * PI) * 10.0 * sin(f.x * 3.0 + f.y), 0.0) \
				+ Vector2(_a_caso(-3.5, 3.5), _a_caso(-3.5, 3.5))
			_nube(p, Vector2(13.0, 7.0), (a - da).angle(),
				ColoriDegliOggetti.FILI_NELL_ALBERO[0].lerp(ColoriDegliOggetti.FILI_NELL_ALBERO[2 if i % 5 == 0 else 1], 0.8 * caso.randf()), 0.36, 20.0)
	for nodo in NODI_DEI_FILI:
		for _i in 9:
			var p := nodo + Vector2.from_angle(caso.randf() * TAU) * 11.0 * caso.randf()
			_nube(p, Vector2(11.0, 10.0), 0.0, ColoriDegliOggetti.NODI_NELL_ALBERO[0].lerp(ColoriDegliOggetti.NODI_NELL_ALBERO[1], caso.randf()), 0.34, 20.0)
		_grani(nodo, 14.0, 12, ColoriDegliOggetti.NODI_NELL_ALBERO[0])
