class_name EsplosioneDelBanco
extends Control
## L'esplosione di una ricetta del banco (R-COS-261), disegnata al centro del Banco al posto dei due corpi, senza un
## fondo suo (R-COS-2129), dal momento in cui si toccano: la spirale l'ha gia fatta la pagina. E vista: la ricetta
## la fa la logica (logica/banco.gd), qui si disegna (R-GEN-327).
##
## Come appaiono, dalle fonti (docs/cosmo/02-fatti-capitolo-3.md, verifica del 2026-11-25):
## - la Ia: due nane bianche girano a spirale e si avvicinano; la piu leggera si sfalda sulla piu massiccia e la
##   detonazione brucia la stella in pochi secondi, senza lasciare niente. La luce sale in circa 18-20 giorni e cala di
##   circa 3 magnitudini nel primo mese; al massimo e blu (B-V circa 0), un mese dopo molto piu rossa (B-V circa 1,1).
##   Il resto, ai raggi X, e quasi sferico, a grumi, con un bordo sottile (Tycho, SN 1006);
## - la kilonova: due stelle di neutroni girano a spirale e si fondono; la materia esce a 0,1-0,3 volte la luce, piu
##   veloce di quella di una Ia; il bagliore parte blu e in pochi giorni diventa rosso e infrarosso, perche i lantanidi
##   fermano la luce blu. Nel modello di riferimento la parte blu esce verso i poli e la rossa nel piano dell'orbita.
##   E circa 20 volte piu debole di una Ia (Deduzione dalle due luminosita).
## Licenze: il gioco stringe in pochi secondi la luce (giorni e settimane) e il resto (secoli); i colori a occhio sono una
## resa degli indici di colore, e il rosso della kilonova e in gran parte infrarosso, invisibile.
## E disegna le ricette che non esplodono (R-COS-1324, R-COS-439): i due corpi finiscono di girare uno dentro l'altro, il
## gas si avvolge attorno, e ne esce la figura dell'album:
## - il buco nero supermassiccio centrale: i semi, piccoli buchi neri con un anello di luce piegata, cadono verso il centro
##   (R-COS-651, F-COS-282), poi il gas, che lo fa crescere piu dei semi (F-COS-1222); alla fine partono i brillamenti dal
##   bordo del disco (F-COS-285), infrarossi nel vero e rossi qui (Licenza);
## - la Fusione con una galassia nana: la nana si allunga in una scia, l'alone stellare (F-COS-284, F-COS-1372), e lungo il
##   disco si accendono nodi azzurri di stelle nuove (F-COS-1224);
## - la galassia ellittica: due dischi che si mescolano, e resta un ovale liscio di stelle vecchie, senza bracci
##   (F-COS-188, F-COS-1338).
##
## Il gas e fatto di nuvole morbide (VeliDiGas) in forme preparate una volta: a ogni fotogramma cambiano solo misura, giro
## e tinta.

const DURATA := 3.4
## La Ia dal massimo a un mese dopo: bianca azzurra, poi gialla, poi arancione (resa degli indici di colore).
const C_IA := ColoriDegliOggetti.SUPERNOVA_IA
## Gli elementi del resto della Ia, a grumi, dal bordo al centro.
const C_RESTO_DELLA_IA := [ColoriDegliOggetti.STRATO_DI_OSSIGENO, ColoriDegliOggetti.STRATO_DI_NEON,
	ColoriDegliOggetti.STRATO_DI_CARBONIO, ColoriDegliOggetti.STRATO_DI_ELIO, ColoriDegliOggetti.CENERE_DELLA_NOVA]
## La kilonova: la parte blu verso i poli, la rossa nel piano dell'orbita, che si fa cupa.
const C_KILONOVA_BLU := ColoriDegliOggetti.KILONOVA_BLU
const C_KILONOVA_ROSSA := ColoriDegliOggetti.KILONOVA_ROSSA
const C_KILONOVA_CUPA := ColoriDegliOggetti.KILONOVA_CUPA
const C_OMBRA_DEL_BUCO := ColoriDegliOggetti.BUCO_NERO
const C_ANELLO_DI_LUCE := ColoriDegliOggetti.ANELLO_DEL_BUCO_NERO
const C_BRILLAMENTO := ColoriDegliOggetti.BRILLAMENTO_DEL_BUCO_NERO
const C_STELLE_GIOVANI := ColoriDegliOggetti.STELLE_GIOVANI
const C_NUBI_ROSA := ColoriDegliOggetti.NUBI_ROSA
## Di che cosa e fatto il gas che si avvolge, in ognuna delle ricette che non esplodono.
const GAS_CHE_SI_AVVOLGE := {
	Banco.BUCO_NERO_CENTRALE: [ColoriDegliOggetti.GAS_DEL_BUCO_NERO[2], ColoriDegliOggetti.GAS_DEL_BUCO_NERO[3],
		ColoriDegliOggetti.GAS_DEL_BUCO_NERO[4]],
	Banco.FUSIONE: [ColoriDegliOggetti.STELLE_VECCHIE, ColoriDegliOggetti.BIANCO_DELLA_GALASSIA,
		ColoriDegliOggetti.STELLE_GIOVANI],
	Banco.ELLITTICA: [ColoriDegliOggetti.STELLE_VECCHIE, ColoriDegliOggetti.STELLE_VECCHIE,
		ColoriDegliOggetti.STELLE_GIOVANI]}
const SEMI := 10
## Il raggio con cui si preparano le forme del gas.
const RAGGIO_DEL_GAS := 100.0

## La scena e finita, e resta ferma.
signal conclusa

## Il nome della ricetta, uno di quelli di Banco (Banco.IA, Banco.KILONOVA...).
var ricetta := ""
var _eta := 0.0
var _corpi: Array[Texture2D] = []
## Le forme del gas di questa ricetta, e la figura dell'album di cio che ne esce (nelle ricette che non esplodono).
var _gas: Array[ArrayMesh] = []
var _nato: ImmagineDellaVoce


## "corpi" sono le figure dei due corpi che si toccano.
func _init(quale: String, corpi: Array[Texture2D] = []) -> void:
	ricetta = quale
	_corpi = corpi
	custom_minimum_size = Vector2(0, Stile.ALTEZZA_DELL_ESPLOSIONE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	match ricetta:
		Banco.IA:
			_gas = [_palla(C_IA.slice(0, 1), 7), _palla(C_RESTO_DELLA_IA, 7)]
		Banco.KILONOVA:
			_gas = [_palla([C_KILONOVA_ROSSA, C_KILONOVA_ROSSA, C_KILONOVA_CUPA], 3), _palla([C_KILONOVA_BLU], 5)]
		_:
			_gas = [_spirale(GAS_CHE_SI_AVVOLGE[ricetta])]
			_nato = ImmagineDellaVoce.new(FormeDelleVoci.della_voce(ricetta))
			_nato.modulate.a = 0.0
			add_child(_nato)


## Una palla di gas a grumi, quasi tonda: ogni nuvola prende il colore dal rumore, cosi i colori stanno a chiazze.
static func _palla(colori: Array, seme: int) -> ArrayMesh:
	var caso := RandomNumberGenerator.new()
	caso.seed = seme
	var t := PezziDelFondale.Tavolozza.new()
	t.scala = 1.0
	for i in 230:
		var d := GasInVolo.sulla_sfera(i, 230)
		var q := Scultura.macchie(d, 2.7, seme)
		var r := RAGGIO_DEL_GAS * (0.62 + 0.95 * (q - 0.12))
		var tinta: Color = colori[0] if colori.size() == 1 else Scultura.lungo(colori, clampf((q - 0.24) * 2.0, 0.0, 1.0))
		tinta.a = 0.4 + 0.35 * maxf(0.0, d.z)
		t.nuvola(Vector2(d.x, d.y) * r, Vector2.ONE * caso.randf_range(16.0, 28.0), caso.randf() * TAU, tinta, caso.randi())
	return t.forma()


## Il gas a spirale, due bracci larghi che si sfilacciano verso fuori, visti di fronte.
static func _spirale(colori: Array) -> ArrayMesh:
	var caso := RandomNumberGenerator.new()
	caso.seed = 11
	var t := PezziDelFondale.Tavolozza.new()
	t.scala = 1.0
	for i in 190:
		var q := sqrt(caso.randf())
		var a := (i % 2) * PI + q * 4.4 + caso.randfn(0.0, 0.32)
		var tinta := Scultura.lungo(colori, clampf(1.0 - q + 0.2 * caso.randf(), 0.0, 1.0))
		tinta.a = lerpf(0.75, 0.3, q)
		t.nuvola(Vector2.from_angle(a) * q * RAGGIO_DEL_GAS, Vector2.ONE * lerpf(12.0, 20.0, q) * caso.randf_range(0.7, 1.3),
			caso.randf() * TAU, tinta, caso.randi())
	return t.forma()


## Vero quando l'animazione e finita: resta il resto fermo.
func finita() -> bool:
	return _eta >= DURATA


func _process(delta: float) -> void:
	if finita():
		return
	_eta = minf(_eta + delta, DURATA)
	queue_redraw()
	if finita():
		set_process(false)
		conclusa.emit()


func _draw() -> void:
	var centro := size / 2.0
	var lato := minf(size.x, size.y) * 0.5
	var k := _eta / DURATA
	match ricetta:
		Banco.IA:
			_disegna_la_ia(centro, lato, k)
		Banco.KILONOVA:
			_disegna_la_kilonova(centro, lato, k)
		_:
			_disegna_una_fusione(centro, lato, k)


func _metti_il_gas(quale: int, centro: Vector2, raggi: Vector2, giro: float, tinta: Color) -> void:
	draw_mesh(_gas[quale], VeliDiGas.TRAMA, Transform2D(giro, raggi / RAGGIO_DEL_GAS, 0.0, centro), tinta)


## La palla di fuoco si gonfia e riempie la scena: parte bianca azzurra e, raffreddandosi, mostra gli elementi a grumi.
func _disegna_la_ia(centro: Vector2, lato: float, k: float) -> void:
	var via := LuciECorpi.rallenta(k)
	var raggi := Vector2.ONE * lato * lerpf(0.12, 0.76, via)
	var freddo := smoothstep(0.16, 0.5, k)
	_metti_il_gas(1, centro, raggi, 0.0, Color(1.0, 1.0, 1.0, freddo))
	_metti_il_gas(0, centro, raggi, 0.0, Color(1.0, 1.0, 1.0, 1.0 - freddo))
	LuciECorpi.raggi(self, centro, lato * 1.35, LuciECorpi.tra(k, -0.04, 0.42), Color.WHITE, C_IA[0])


## La kilonova: un lampo piu piccolo; la materia esce in fretta, rossa nel piano dell'orbita e blu verso i poli, e la parte
## blu si spegne per prima.
func _disegna_la_kilonova(centro: Vector2, lato: float, k: float) -> void:
	var via := LuciECorpi.rallenta(minf(1.0, k * 1.25))
	var largo := lato * lerpf(0.1, 1.0, via)
	var blu := 1.0 - smoothstep(0.2, 0.62, k)
	for verso in [-1.0, 1.0]:
		_metti_il_gas(1, centro + Vector2(0.0, verso * largo * 0.42), Vector2(largo * 0.42, largo * 0.55), verso * 0.2,
			Color(1.0, 1.0, 1.0, blu))
	_metti_il_gas(0, centro, Vector2(largo, largo * 0.42), 0.0, Color.WHITE.lerp(ColoriDegliOggetti.GAS_CHE_SI_RAFFREDDA, smoothstep(0.5, 1.0, k)))
	LuciECorpi.alone(self, centro, lato * 0.34, Color(ColoriDegliOggetti.STELLA_DI_NEUTRONI, 0.8 - 0.4 * k))
	LuciECorpi.raggi(self, centro, lato * 0.85, LuciECorpi.tra(k, -0.04, 0.34), Color.WHITE, C_KILONOVA_BLU)


## Le ricette che non esplodono: i due corpi si sciolgono girando, il gas si avvolge e al centro nasce cio che resta.
func _disegna_una_fusione(centro: Vector2, lato: float, k: float) -> void:
	var gira := k * 5.0
	var gas := smoothstep(0.0, 0.25, k) * (1.0 - smoothstep(0.62, 0.95, k))
	var largo := lato * lerpf(1.15, 0.5, smoothstep(0.1, 0.9, k))
	draw_set_transform(centro, 0.0, Vector2(1.0, 0.62))
	draw_mesh(_gas[0], VeliDiGas.TRAMA, Transform2D(gira, Vector2.ONE * largo / RAGGIO_DEL_GAS, 0.0, Vector2.ZERO),
		Color(1.0, 1.0, 1.0, gas))
	draw_set_transform(Vector2.ZERO)
	# I due corpi, da dove si sono toccati fino a perdersi nel mezzo.
	var resta := 1.0 - smoothstep(0.12, 0.4, k)
	for i in _corpi.size():
		var verso := Vector2.from_angle(Stile.ANGOLO_DEI_CORPI + Stile.GIRO_DELLA_SPIRALE + k * 9.0 + i * PI)
		var dove := centro + verso * Vector2(1.0, 0.62) * Stile.DISTANZA_AL_TOCCO * (1.0 - smoothstep(0.0, 0.4, k))
		var grande := Vector2.ONE * Stile.CORPO_DEL_BANCO * lerpf(0.55, 1.0, resta)
		draw_texture_rect(_corpi[i], Rect2(dove - grande / 2.0, grande), false, Color(1.0, 1.0, 1.0, resta))
	if ricetta == Banco.BUCO_NERO_CENTRALE:
		_disegna_i_semi(centro, lato, k)
	LuciECorpi.alone(self, centro, lato * 0.7, Color(LuciECorpi.LUCE_CALDA, 0.75 * sin(PI * LuciECorpi.tra(k, 0.2, 0.7))))
	var nasce := smoothstep(0.42, 0.78, k)
	_nato.size = Vector2.ONE * lato * 1.9
	_nato.pivot_offset = _nato.size / 2.0
	_nato.position = centro - _nato.size / 2.0
	_nato.scale = Vector2.ONE * lerpf(0.45, 1.0, LuciECorpi.rallenta(LuciECorpi.tra(k, 0.4, 0.95)))
	_nato.modulate.a = nasce
	if ricetta == Banco.BUCO_NERO_CENTRALE:
		# Un brillamento dal bordo del disco: una luce breve.
		var lampo := LuciECorpi.tra(k, 0.8, 1.0)
		LuciECorpi.alone(self, centro + Vector2(0.42, -0.1) * lato, lato * 0.3, Color(C_BRILLAMENTO, 0.9 * sin(PI * lampo)))
	elif ricetta == Banco.FUSIONE:
		for i in 9:
			var luce := sin(PI * LuciECorpi.tra(k, 0.66 + i * 0.02, 0.84 + i * 0.02))
			var dove := centro + Vector2(PezziDelFondale.caso(i) - 0.5, (PezziDelFondale.caso(i + 20) - 0.5) * 0.5) * lato
			LuciECorpi.alone(self, dove, lato * 0.09, Color(C_NUBI_ROSA if i % 3 == 0 else C_STELLE_GIOVANI, luce))


## I semi del buco nero: ombre piccole con il loro anello di luce piegata, che cadono a spirale.
func _disegna_i_semi(centro: Vector2, lato: float, k: float) -> void:
	for i in SEMI:
		var cade := LuciECorpi.tra(k, 0.0, 0.22 + 0.03 * i)
		if cade >= 1.0:
			continue
		var angolo := float(i) * TAU / SEMI + cade * 5.0
		var dove := centro + Vector2(cos(angolo), sin(angolo) * 0.62) * lato * lerpf(0.95, 0.08, cade * cade)
		var luce := minf(1.0, cade * 6.0)
		LuciECorpi.alone(self, dove, lato * 0.09, Color(C_ANELLO_DI_LUCE, 0.7 * luce))
		draw_circle(dove, lato * 0.026, C_OMBRA_DEL_BUCO)
		draw_arc(dove, lato * 0.03, 0.0, TAU, 24, Color(C_ANELLO_DI_LUCE, luce), 2.0, true)
