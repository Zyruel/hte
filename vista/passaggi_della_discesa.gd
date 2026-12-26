class_name PassaggiDellaDiscesa
extends Node2D
## I sette passaggi della discesa (R-COS-1935): comprare il nodo che apre un livello fa partire la sua
## animazione, da 1 a 2,5 secondi, e la vista ci scorre da sola. Qui sta la coreografia di ognuno: muove le parti del
## fondale (FondaleDellaDiscesa.parte) e disegna sopra cio che vola solo durante il passaggio. Quando parte e quando
## finisce lo decide AlberoDisegnato. Sta sopra le correnti e sotto le gallerie e i nodi, in punti della discesa; le
## misure scritte qui sono in unita del disegno scelto (FormaDellAlbero.SCALA), come in scenari_dei_capitoli.gd.
##
## I passaggi sono numerati da 1 a 7, nell'ordine in cui si scende: 1 la stella esplode, 2 una stella piu piccola, 3 due
## stelle di neutroni nella spirale, 4 l'oro arricchisce la galassia, 5 la polvere si avvolge nel disco, 6 il centro si
## accende, 7 ci si allontana.
## Licenza: nel passaggio 4 una kilonova sola accende tutta la galassia; nel 7 le distanze sono schiacciate.

## Quanto dura ognuno, in secondi.
const DURATE := [1.6, 2.2, 2.4, 2.4, 2.0, 2.0, 2.5]
## L'altezza che la vista porta vicino al suo centro, in unita del disegno: il mezzo di cio che si muove.
const CENTRI := [1950.0, 2640.0, 4070.0, 4940.0, 5420.0, 5890.0, 6640.0]
## A che altezza del riquadro sta quel centro (0 in cima, 1 in fondo).
const ALTEZZA_DEL_CENTRO := 0.45
## Dopo quanti secondi il passaggio comincia anche se la vista non e ancora arrivata.
const ARRIVO_PIU_LUNGO := 0.8

## Il passaggio in corso, da 1 a 7; 0 nessuno.
var numero := 0
## Vero mentre la vista scorre verso il passaggio, che non e ancora cominciato.
var in_arrivo := false
var tempo := 0.0
## Con le animazioni ridotte o con gli sfondi semplici (R-COS-1936) la vista salta al passaggio, e lo scenario e gia
## finito.
var subito := false
var _coda: Array = []
var _arrivo := 0.0
var _fondale: FondaleDellaDiscesa


func _init(fondale: FondaleDellaDiscesa) -> void:
	_fondale = fondale


func in_corso() -> bool:
	return numero != 0


## Il passaggio a che punto e, da 0 (non ancora cominciato) a 1.
func quota() -> float:
	if numero == 0 or subito:
		return 1.0
	return clampf(tempo / DURATE[numero - 1], 0.0, 1.0)


## L'altezza della discesa da portare al centro, in punti del gioco.
func centro() -> float:
	return CENTRI[numero - 1] * FormaDellAlbero.SCALA


## Mette in fila dei passaggi e passa al primo: poi si chiama "prepara", quando il fondale e rifatto.
func avvia(numeri: Array) -> void:
	_coda = numeri.duplicate()
	prossimo()


## Passa al passaggio dopo; falso se non ce ne sono piu.
func prossimo() -> bool:
	if _coda.is_empty():
		numero = 0
		return false
	numero = _coda.pop_front()
	tempo = 0.0
	in_arrivo = true
	_arrivo = 0.0
	return true


## L'ultimo passaggio della fila, quello dove la vista resta se si saltano tutti.
func ultimo() -> int:
	return _coda[-1] if not _coda.is_empty() else numero


## Mette le parti del fondale all'inizio del passaggio.
func prepara() -> void:
	muovi(quota())
	queue_redraw()


## La vista si sta avvicinando: "arrivata" vero quando e al suo posto.
func arriva(delta: float, arrivata: bool) -> void:
	_arrivo += delta
	if arrivata or _arrivo >= ARRIVO_PIU_LUNGO:
		in_arrivo = false


## Porta avanti il passaggio; vero quando e finito.
func avanza(delta: float) -> bool:
	tempo += delta
	muovi(quota())
	queue_redraw()
	return subito or tempo >= DURATE[numero - 1]


func azzera() -> void:
	numero = 0
	_coda.clear()
	in_arrivo = false
	tempo = 0.0
	queue_redraw()


## Quanta parte di un filone si vede: meno di 1 per quelli che il passaggio sta disegnando.
func parte_del_filone(i: int) -> float:
	var k := quota()
	var f: Dictionary = FormaDellAlbero.filoni()[i]
	match numero:
		3:
			if f["da"] == "capitolo_3_coppie_ed_esplosioni":
				return tra(k, 0.38, 0.7)
		4:
			if f["da"] == "uranio":
				return tra(k, 0.5, 1.0)
		7:
			if f["da"] == "run_del_sole":
				return tra(k, 0.55, 1.0)
	return 1.0


# ---------- la coreografia ----------

## Le parti del fondale come sono a "k" del passaggio in corso, da 0 a 1.
func muovi(k: float) -> void:
	match numero:
		1:
			# Il lampo, e la meta chiusa si rompe nelle schegge, che partono dal nucleo.
			var centro_della_stella := FormaDellAlbero.CENTRO_DELLA_STELLA
			_metti("meta_chiusa", 1.0 - tra(k, 0.06, 0.16), attorno(centro_della_stella,
				Vector2.ONE * (1.0 + 0.04 * tra(k, 0.0, 0.1))))
			_metti("schegge", tra(k, 0.1, 0.18), attorno(centro_della_stella,
				Vector2.ONE * lerpf(0.18, 1.0, rallenta(tra(k, 0.1, 0.85)))))
		2:
			# Le ceneri arrivano dal filone, si addensano e diventano la stella gialla.
			var e := rallenta(tra(k, 0.2, 0.7))
			var stella := ScenariDeiCapitoli.CENTRO_DELLA_STELLA_GIALLA
			_metti("ceneri", tra(k, 0.2, 0.45), attorno(stella, Vector2.ONE * lerpf(1.8, 1.0, e), lerpf(-1.1, 0.0, e)))
			var s := tra(k, 0.55, 0.95)
			_metti("stella_gialla", tra(k, 0.55, 0.62), attorno(stella,
				Vector2.ONE * maxf(0.01, AlberoDisegnato._supera(s))))
		3:
			# La spirale si forma attorno alla porta, poi comincia a cadere la pioggia.
			var e := rallenta(tra(k, 0.5, 0.85))
			_metti("spirale_onde", tra(k, 0.5, 0.6), attorno(ScenariDeiCapitoli.CENTRO_DELLA_SPIRALE,
				Vector2.ONE * lerpf(0.05, 1.0, e), lerpf(-2.0, 0.0, e)))
			_metti("spirale_sfere", tra(k, 0.66, 0.72))
			var p := rallenta(tra(k, 0.72, 1.0))
			_metti("pioggia", p, Transform2D(0.0, Vector2(0.0, -90.0 * (1.0 - p)) * FormaDellAlbero.SCALA))
		4:
			# La pioggia d'oro cade nella galassia, che c'e gia spenta, e la accende.
			var c := rallenta(tra(k, 0.0, 0.5))
			_metti("pioggia_oro", tra(k, 0.0, 0.15), Transform2D(0.0, Vector2(0.0, -200.0 * (1.0 - c))
				* FormaDellAlbero.SCALA))
			_metti("galassia", tra(k, 0.35, 0.85))
		5:
			# Le code dei bracci scendono e si avvolgono nel disco.
			var scende := rallenta(tra(k, 0.0, 0.55))
			_metti("code", tra(k, 0.0, 0.1), attorno(ScenariDeiCapitoli.CIMA_DELLE_CODE, Vector2(1.0, maxf(0.02, scende))))
			var d := rallenta(tra(k, 0.3, 1.0))
			_metti("disco", tra(k, 0.3, 0.45), _che_gira(ScenariDeiCapitoli.CENTRO_DEL_DISCO, lerpf(0.15, 1.0, d), lerpf(-2.6, 0.0, d)))
		6:
			# Il centro del disco cade su se stesso in un imbuto e diventa il Sole, con i suoi pianeti.
			_metti("disco", 1.0, _che_gira(ScenariDeiCapitoli.CENTRO_DEL_DISCO, 1.0 - 0.08 * sin(PI * tra(k, 0.0, 0.5)), 0.0))
			var scende := rallenta(tra(k, 0.0, 0.5))
			_metti("imbuto", tra(k, 0.0, 0.1), attorno(ScenariDeiCapitoli.CIMA_DELL_IMBUTO, Vector2(1.0, maxf(0.02, scende))))
			var sole := ScenariDeiCapitoli.CENTRO_DEL_SOLE
			var s := tra(k, 0.45, 0.75)
			_metti("sole", tra(k, 0.45, 0.5), attorno(sole, Vector2.ONE * maxf(0.01, AlberoDisegnato._supera(s))))
			var p := rallenta(tra(k, 0.65, 1.0))
			_metti("pianeti", tra(k, 0.65, 0.75), attorno(sole, Vector2.ONE * lerpf(0.35, 1.0, p)))
			_metti("casa_spenta", tra(k, 0.8, 1.0))
		7:
			# L'inquadratura si allarga dal Sole: un puntino nel disco, la galassia un punto su un filamento. Lo zoom si
			# accorcia di un fattore uguale a ogni passo, cosi sembra andare sempre alla stessa velocita.
			var e := smoothstep(0.0, 1.0, tra(k, 0.0, 0.9))
			_metti("ragnatela", tra(k, 0.0, 0.2), attorno(ScenariDeiCapitoli.SOLE_NELLA_CASA, Vector2.ONE * pow(7.0, 1.0 - e)))
			_metti("casa_spenta", 1.0 - tra(k, 0.0, 0.15))


func _metti(nome: String, alfa: float, dove: Transform2D = Transform2D.IDENTITY) -> void:
	var p := _fondale.parte(nome)
	if p != null:
		p.modulate.a = alfa
		p.transform = dove


## Una trasformazione che ingrandisce e gira attorno a un perno, in unita del disegno. Una Transform2D di Godot dice dove
## finisce ogni punto; moltiplicate, si applicano da destra a sinistra: si porta il perno nell'origine, si ingrandisce e
## si gira, si rimette il perno al suo posto.
static func attorno(perno: Vector2, scala: Vector2, giro: float = 0.0) -> Transform2D:
	var p := perno * FormaDellAlbero.SCALA
	return Transform2D(0.0, p) * Transform2D(giro, scala, 0.0, Vector2.ZERO) * Transform2D(0.0, -p)


## Il disco visto di sbieco che gira: si raddrizza in un cerchio, si gira, e si schiaccia di nuovo.
static func _che_gira(perno: Vector2, scala: float, giro: float) -> Transform2D:
	var p := perno * FormaDellAlbero.SCALA
	return Transform2D(0.0, p) * Transform2D(0.0, Vector2(scala, scala * ScenariDeiCapitoli.SCHIACCIAMENTO_DEL_DISCO), 0.0, Vector2.ZERO) \
		* Transform2D(giro, Vector2.ZERO) * Transform2D(0.0, Vector2(1.0, 1.0 / ScenariDeiCapitoli.SCHIACCIAMENTO_DEL_DISCO), 0.0, Vector2.ZERO) \
		* Transform2D(0.0, -p)


## Quanta strada da "a" a "b" ha fatto "k": 0 prima di a, 1 dopo b.
static func tra(k: float, a: float, b: float) -> float:
	return clampf((k - a) / (b - a), 0.0, 1.0)


## Parte in fretta e rallenta (in inglese "ease out").
static func rallenta(k: float) -> float:
	return 1.0 - pow(1.0 - k, 3.0)


# ---------- cio che vola durante il passaggio ----------

func _draw() -> void:
	if numero == 0 or subito:
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * FormaDellAlbero.SCALA)
	var k := quota()
	match numero:
		1:
			_disegna_l_esplosione(k)
		2:
			_disegna_le_ceneri(k)
		3:
			_disegna_le_sfere_che_arrivano(k)
		4:
			_disegna_le_macchie_d_oro(k)
		5:
			_disegna_la_polvere_che_si_avvolge(k)
		6:
			_disegna_l_imbuto(k)


func _disegna_l_esplosione(k: float) -> void:
	var c := FormaDellAlbero.CENTRO_DELLA_STELLA
	var f := tra(k, 0.06, 0.55)
	if f > 0.0 and f < 1.0:
		draw_circle(c, lerpf(40.0, 540.0, rallenta(f)), Color(1.0, 1.0, 1.0, 0.7 * (1.0 - f)))
		draw_circle(c, lerpf(150.0, 40.0, f), Color(ColoriDegliOggetti.LAMPO_DI_SUPERNOVA, 1.0 - f))
	var via := rallenta(tra(k, 0.1, 0.8))
	var resta := 1.0 - tra(k, 0.55, 0.9)
	if via <= 0.0 or resta <= 0.0:
		return
	for i in 40:
		var angolo := PI * (i + 0.5) / 40.0 + (PezziDelFondale.caso(i) - 0.5) * 0.2
		var p := c + Vector2.from_angle(angolo) * lerpf(60.0, 380.0 + PezziDelFondale.caso(i + 3) * 260.0, via)
		_rombo(p, 3.0 + PezziDelFondale.caso(i + 9) * 6.0,
			Color(FondaleDellaDiscesa.C_SCHEGGE[i % FondaleDellaDiscesa.C_SCHEGGE.size()], resta).lightened(0.25))


func _disegna_le_ceneri(k: float) -> void:
	var colori := [ColoriDegliOggetti.STRATO_DI_CARBONIO, ColoriDegliOggetti.STRATO_DI_ELIO, ColoriDegliOggetti.STRATO_DI_NEON,
		ColoriDegliOggetti.STRATO_DI_IDROGENO]
	var strada := filone("raffreddamento_del_gas", "stella_di_massa_intermedia")
	for i in 40:
		var attesa := i / 40.0 * 0.4
		var u := tra(k, attesa, attesa + 0.4)
		if u <= 0.0 or u >= 1.0:
			continue
		var p := punto_lungo(strada, lerpf(0.55, 1.0, u)) \
			+ Vector2(PezziDelFondale.caso(i) - 0.5, PezziDelFondale.caso(i + 7) - 0.5) * 24.0
		_rombo(p, 3.0 + PezziDelFondale.caso(i + 2) * 5.0, colori[i % 4])


func _disegna_le_sfere_che_arrivano(k: float) -> void:
	var porta := Vector2(180.0, 3858.0)
	# La stella di neutroni, il buco nero e la nana bianca, ognuno sul suo filone, fino alla porta.
	var arriva := tra(k, 0.0, 0.38)
	if arriva > 0.0 and arriva < 1.0:
		for da in ["stella_di_neutroni", "buco_nero_stellare", "nana_bianca_di_carbonio_e_ossigeno"]:
			var strada := filone(da, "capitolo_3_coppie_ed_esplosioni")
			var dove := punto_lungo(strada, lerpf(0.6, 1.0, arriva))
			if da == "buco_nero_stellare":
				_buco_nero(dove, 11.0)
			else:
				_sfera(dove, 11.0, ColoriDegliOggetti.STELLA_DI_NEUTRONI if da == "stella_di_neutroni"
					else ColoriDegliOggetti.NANA_BIANCA)
	_lampo(porta, tra(k, 0.34, 0.56), 90.0)
	# Ne escono due, sui due filoni che il passaggio disegna, fino alle due sfere della spirale.
	var esce := tra(k, 0.38, 0.7)
	if esce > 0.0 and esce < 1.0:
		for f in FormaDellAlbero.filoni():
			if f["da"] == "capitolo_3_coppie_ed_esplosioni":
				_sfera(punto_lungo(f["punti"], esce) / FormaDellAlbero.SCALA, 12.0, ColoriDegliOggetti.STELLA_DI_NEUTRONI)
	_lampo(ScenariDeiCapitoli.CENTRO_DELLA_PRIMA_SFERA, tra(k, 0.68, 0.88), 44.0)
	_lampo(ScenariDeiCapitoli.CENTRO_DELLA_SECONDA_SFERA, tra(k, 0.68, 0.88), 44.0)
	_lampo(ScenariDeiCapitoli.CENTRO_DELLA_SPIRALE, tra(k, 0.72, 1.0), 110.0, ColoriDegliOggetti.LAMPO_DELLA_KILONOVA)


func _disegna_le_macchie_d_oro(k: float) -> void:
	for o: float in [0.0, PI]:
		var punti := ScenariDeiCapitoli.punti_del_braccio(o)
		for i in range(3, punti.size(), 4):
			var inizio := 0.35 + PezziDelFondale.caso(i + o) * 0.45
			var u := tra(k, inizio, inizio + 0.2)
			if u > 0.0 and u < 1.0:
				_rombo(Vector2(punti[i].x, punti[i].y), 4.0 + 9.0 * sin(PI * u), Color(ColoriDegliOggetti.MACCHIE_D_ORO, sin(PI * u)))


func _disegna_la_polvere_che_si_avvolge(k: float) -> void:
	for i in 48:
		var attesa := PezziDelFondale.caso(i + 40) * 0.45
		var u := tra(k, attesa, attesa + 0.5)
		if u <= 0.0 or u >= 1.0:
			continue
		var r := lerpf(240.0, 36.0, u)
		var a := PezziDelFondale.caso(i) * TAU + u * 3.6
		var p := Vector2(ScenariDeiCapitoli.CENTRO_DEL_DISCO.x + r * cos(a),
			ScenariDeiCapitoli.CENTRO_DEL_DISCO.y + r * ScenariDeiCapitoli.SCHIACCIAMENTO_DEL_DISCO * sin(a))
		_rombo(p, 2.5 + PezziDelFondale.caso(i + 5) * 4.0, ColoriDegliOggetti.LAMPO_DELL_IMBUTO.lerp(ColoriDegliOggetti.POLVERE_CHE_SI_AVVOLGE[2], u), 0.7)


func _disegna_l_imbuto(k: float) -> void:
	for i in 36:
		var attesa := PezziDelFondale.caso(i + 60) * 0.3
		var u := tra(k, attesa, attesa + 0.3)
		if u <= 0.0 or u >= 1.0:
			continue
		var x0 := 180.0 + (PezziDelFondale.caso(i + 80) - 0.5) * 260.0
		var p := Vector2(lerpf(x0, 180.0, u * u), lerpf(5590.0, 5970.0, u))
		_rombo(p, 2.5 + PezziDelFondale.caso(i) * 4.0, ColoriDegliOggetti.POLVERE_CHE_SI_AVVOLGE[2].lerp(ColoriDegliOggetti.ORO_DELL_IMBUTO, u), 1.0 + u)
	_lampo(ScenariDeiCapitoli.CENTRO_DEL_SOLE, tra(k, 0.45, 0.8), 160.0, ColoriDegliOggetti.LAMPO_DELL_IMBUTO)


## Un lampo che si allarga fino a "raggio" e sparisce, con "u" da 0 a 1; fuori da li non si disegna.
func _lampo(dove: Vector2, u: float, raggio: float, colore: Color = Color.WHITE) -> void:
	if u > 0.0 and u < 1.0:
		draw_circle(dove, lerpf(raggio * 0.2, raggio, rallenta(u)), Color(colore, 0.75 * (1.0 - u)))


## Una sfera piccola con il suo alone.
func _sfera(dove: Vector2, raggio: float, colore: Color) -> void:
	draw_circle(dove, raggio * 1.8, Color(colore, 0.25))
	draw_circle(dove, raggio, colore)
	draw_circle(dove - Vector2(raggio, raggio) * 0.3, raggio * 0.4, colore.lightened(0.6))


## Il buco nero non ha un colore suo da mostrare: l'ombra nera con il suo orlo di luce, e l'alone dell'orlo al posto
## di quello delle sfere.
func _buco_nero(dove: Vector2, raggio: float) -> void:
	draw_circle(dove, raggio * 1.8, Color(ColoriDegliOggetti.ORLO_DEL_BUCO_NERO, 0.25))
	draw_circle(dove, raggio, ColoriDegliOggetti.BUCO_NERO)
	draw_arc(dove, raggio, 0.0, TAU, 24, ColoriDegliOggetti.ORLO_DEL_BUCO_NERO, 2.5, true)


func _rombo(dove: Vector2, misura: float, colore: Color, alto: float = 1.0) -> void:
	draw_colored_polygon(PackedVector2Array(PezziDelFondale.rombo(dove.x, dove.y, misura, alto)), colore)


## La strada di un filone, in unita del disegno.
static func filone(da: String, a: String) -> PackedVector2Array:
	for f in FormaDellAlbero.filoni():
		if f["da"] == da and f["a"] == a:
			var punti: PackedVector2Array = f["punti"]
			return Transform2D(0.0, Vector2.ONE / FormaDellAlbero.SCALA, 0.0, Vector2.ZERO) * punti
	return PackedVector2Array()


## Il punto a "parte" (da 0 a 1) della lunghezza di una linea spezzata, nella stessa unita dei suoi punti.
static func punto_lungo(punti: PackedVector2Array, parte: float) -> Vector2:
	if punti.is_empty():
		return Vector2.ZERO
	var tagliati := LegamiDellaDiscesa.taglia(punti, maxf(parte, 0.0001))
	return tagliati[-1]
