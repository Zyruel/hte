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
const DURATE := [1.95, 2.2, 2.4, 2.4, 2.0, 2.0, 2.5]
## Quanto, all'inizio del passaggio 1, il nucleo ci mette a crollare prima del lampo, in secondi, e quanto ne resta alla
## fine.
const CROLLO := 0.35
const RESTA_DEL_NUCLEO := 0.1
## L'altezza che la vista porta vicino al suo centro, in unita del disegno: il mezzo di cio che si muove.
const CENTRI := [1840.0, 2550.0, 4065.0, 4990.0, 5600.0, 5980.0, 6700.0]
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
## La polvere che vola in questo fotogramma, raccolta per mandarla in un colpo.
var _punti := PackedVector2Array()
var _colori := PackedColorArray()
var _trama := PackedVector2Array()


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
				return LuciECorpi.tra(k, 0.38, 0.7)
		4:
			if f["da"] == "uranio":
				return LuciECorpi.tra(k, 0.5, 1.0)
		7:
			if f["da"] == "run_del_sole":
				return LuciECorpi.tra(k, 0.55, 1.0)
	return 1.0


# ---------- la coreografia ----------

## Le parti del fondale come sono a "k" del passaggio in corso, da 0 a 1.
func muovi(k: float) -> void:
	match numero:
		1:
			# Il nucleo crolla, sempre piu in fretta, e sparisce sotto il lampo.
			var crolla := LuciECorpi.tra(k, 0.0, CROLLO / DURATE[0])
			_metti("nucleo", 1.0 if crolla < 1.0 else 0.0, attorno(ScenariDeiCapitoli.CENTRO_DELL_ESPLOSIONE,
				Vector2.ONE * lerpf(1.0, RESTA_DEL_NUCLEO, crolla * crolla)))
			# La meta di sotto della stella si stacca e vola via, sempre piu grande e piu chiara; sotto compare il gas degli
			# strati, che si allarga dal centro, con i raggi e il getto che scende. "u" conta da dopo il crollo.
			var centro_dell_esplosione := ScenariDeiCapitoli.CENTRO_DELL_ESPLOSIONE
			var u := dopo_il_crollo(k)
			var via := LuciECorpi.rallenta(LuciECorpi.tra(u, 0.02, 0.5))
			_metti("sotto", 1.0 - LuciECorpi.tra(u, 0.08, 0.4), attorno(centro_dell_esplosione, Vector2.ONE * (1.0 + 0.9 * via)))
			_metti("gas_dell_esplosione", LuciECorpi.tra(u, 0.02, 0.3),
				attorno(centro_dell_esplosione, Vector2.ONE * lerpf(0.12, 1.0, LuciECorpi.rallenta(LuciECorpi.tra(u, 0.02, 0.9)))))
			_metti("raggi", LuciECorpi.tra(u, 0.0, 0.04), attorno(centro_dell_esplosione,
				Vector2.ONE * maxf(0.01, AlberoDisegnato.supera(LuciECorpi.tra(u, 0.0, 0.35))), lerpf(-0.5, 0.0, LuciECorpi.rallenta(u))))
			_metti("getto", LuciECorpi.tra(u, 0.1, 0.16), attorno(centro_dell_esplosione,
				Vector2(1.0, maxf(0.02, LuciECorpi.rallenta(LuciECorpi.tra(u, 0.1, 0.8))))))
		2:
			# Il gas del filone si addensa nella stella gialla, che poi soffia via i suoi gusci.
			var stella := FormaDellAlbero.CENTRO_DELLA_STELLA_GIALLA
			var s := LuciECorpi.tra(k, 0.3, 0.6)
			_metti("stella_gialla", LuciECorpi.tra(k, 0.3, 0.36), attorno(stella, Vector2.ONE * maxf(0.01, AlberoDisegnato.supera(s))))
			_metti("gusci_gialli", LuciECorpi.tra(k, 0.45, 0.8),
				attorno(stella, Vector2.ONE * lerpf(0.3, 1.0, LuciECorpi.rallenta(LuciECorpi.tra(k, 0.45, 1.0)))))
		3:
			# Le due stelle di neutroni arrivano, girano una attorno all'altra e si toccano; il lampo, e i gusci d'oro.
			var gira := LuciECorpi.rallenta(LuciECorpi.tra(k, 0.6, 0.8))
			_metti("stelle_di_neutroni", LuciECorpi.tra(k, 0.6, 0.64), attorno(ScenariDeiCapitoli.CENTRO_DELLA_KILONOVA,
				Vector2.ONE * lerpf(1.35, 1.0, gira), lerpf(-4.0, 0.0, gira)))
			_metti("gusci_della_kilonova", LuciECorpi.tra(k, 0.76, 0.86), attorno(ScenariDeiCapitoli.CENTRO_DELLA_KILONOVA,
				Vector2.ONE * lerpf(0.1, 1.0, LuciECorpi.rallenta(LuciECorpi.tra(k, 0.76, 1.0)))))
			_metti("bracci", LuciECorpi.tra(k, 0.8, 1.0), Transform2D.IDENTITY, ScenariDeiCapitoli.GALASSIA_AL_BUIO)
		4:
			# La polvere d'oro scende nella galassia, che c'e gia al buio, e la accende.
			var c := LuciECorpi.rallenta(LuciECorpi.tra(k, 0.0, 0.5))
			_metti("polvere_d_oro", LuciECorpi.tra(k, 0.0, 0.2), Transform2D(0.0, Vector2(0.0, -200.0 * (1.0 - c))
				* FormaDellAlbero.SCALA))
			_metti("bracci", 1.0, Transform2D.IDENTITY, ScenariDeiCapitoli.GALASSIA_AL_BUIO.lerp(Color.WHITE, LuciECorpi.tra(k, 0.35, 0.85)))
			_metti("cuore_della_galassia", LuciECorpi.tra(k, 0.6, 0.85))
		5:
			# La polvere si avvolge nel disco.
			var d := LuciECorpi.rallenta(LuciECorpi.tra(k, 0.15, 1.0))
			_metti("disco", LuciECorpi.tra(k, 0.15, 0.45), _che_gira(ScenariDeiCapitoli.CENTRO_DEL_DISCO, lerpf(0.15, 1.0, d), lerpf(-2.6, 0.0, d)))
		6:
			# Il centro del disco cade su se stesso e diventa il Sole, con i suoi pianeti.
			_metti("disco", 1.0, _che_gira(ScenariDeiCapitoli.CENTRO_DEL_DISCO, 1.0 - 0.08 * sin(PI * LuciECorpi.tra(k, 0.0, 0.5)), 0.0))
			var sole := ScenariDeiCapitoli.CENTRO_DEL_SOLE
			_metti("sole", LuciECorpi.tra(k, 0.45, 0.5),
				attorno(sole, Vector2.ONE * maxf(0.01, AlberoDisegnato.supera(LuciECorpi.tra(k, 0.45, 0.75)))))
			var p := LuciECorpi.rallenta(LuciECorpi.tra(k, 0.65, 1.0))
			_metti("orbite", LuciECorpi.tra(k, 0.65, 0.9), attorno(sole, Vector2.ONE * lerpf(0.35, 1.0, p)))
			_metti("pianeti", LuciECorpi.tra(k, 0.65, 0.75), attorno(sole, Vector2.ONE * lerpf(0.35, 1.0, p)))
		7:
			# L'inquadratura si allarga: la galassia diventa un punto su un filamento. Lo zoom si accorcia di un fattore uguale
			# a ogni passo, cosi sembra andare sempre alla stessa velocita.
			var e := smoothstep(0.0, 1.0, LuciECorpi.tra(k, 0.0, 0.9))
			_metti("ragnatela", LuciECorpi.tra(k, 0.0, 0.2), attorno(ScenariDeiCapitoli.CASA_NELLA_RAGNATELA, Vector2.ONE * pow(7.0, 1.0 - e)))


func _metti(nome: String, alfa: float, dove := Transform2D.IDENTITY, tinta := Color.WHITE) -> void:
	var p := _fondale.parte(nome)
	if p != null:
		p.modulate = Color(tinta, tinta.a * alfa)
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


## Quanta parte del passaggio 1 e passata dopo il crollo del nucleo, da 0 a 1.
static func dopo_il_crollo(k: float) -> float:
	return LuciECorpi.tra(k, CROLLO / DURATE[0], 1.0)


## Vero solo nel passaggio 1, finche il nucleo crolla e il lampo non arriva.
func prima_del_lampo() -> bool:
	return numero == 1 and not subito and dopo_il_crollo(quota()) <= 0.0


# ---------- cio che vola durante il passaggio ----------

func _draw() -> void:
	if numero == 0 or subito:
		return
	# Godot scarta le forme fuori dallo schermo senza contare il loro spostamento (FasceDellaDiscesa).
	RenderingServer.canvas_item_set_custom_rect(get_canvas_item(), true, Rect2(Vector2.ZERO,
		Vector2(FormaDellAlbero.LARGHEZZA, FormaDellAlbero.ALTEZZA)))
	_punti.clear()
	_colori.clear()
	_trama.clear()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * FormaDellAlbero.SCALA)
	var k := quota()
	match numero:
		1:
			_disegna_l_esplosione(dopo_il_crollo(k))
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
	if not _punti.is_empty():
		VeliDiGas.manda(self, _punti, _colori, _trama)


func _disegna_l_esplosione(k: float) -> void:
	var c := ScenariDeiCapitoli.CENTRO_DELL_ESPLOSIONE
	_lampo(c, LuciECorpi.tra(k, 0.0, 0.5), 520.0)
	_lampo(c, LuciECorpi.tra(k, 0.0, 0.35), 170.0, ColoriDegliOggetti.LAMPO_DI_SUPERNOVA)
	# I pezzi della roccia, con i colori degli strati.
	var via := LuciECorpi.rallenta(LuciECorpi.tra(k, 0.02, 0.8))
	var resta := 1.0 - LuciECorpi.tra(k, 0.45, 0.85)
	if via <= 0.0 or resta <= 0.0:
		return
	for i in 90:
		var angolo := PI * (i + 0.5) / 90.0 + (PezziDelFondale.caso(i) - 0.5) * 0.2
		var p := c + Vector2.from_angle(angolo) * lerpf(60.0, 380.0 + PezziDelFondale.caso(i + 3) * 260.0, via)
		_scheggia(p, 4.0 + PezziDelFondale.caso(i + 9) * 13.0, PezziDelFondale.caso(i + 5) * TAU + via * 3.0,
			Color(ScenariDeiCapitoli.STRATI_CHE_VOLANO[i % ScenariDeiCapitoli.STRATI_CHE_VOLANO.size()], resta), i)


## Il gas arriva lungo il filone nella stella gialla.
func _disegna_le_ceneri(k: float) -> void:
	var strada := filone("raffreddamento_del_gas", "stella_di_massa_intermedia")
	for i in 60:
		var attesa := i / 60.0 * 0.3
		var u := LuciECorpi.tra(k, attesa, attesa + 0.3)
		if u <= 0.0 or u >= 1.0:
			continue
		var p := punto_lungo(strada, lerpf(0.55, 1.0, u)) \
			+ Vector2(PezziDelFondale.caso(i) - 0.5, PezziDelFondale.caso(i + 7) - 0.5) * 30.0
		_polvere(p, 8.0 + PezziDelFondale.caso(i + 2) * 10.0,
			ScenariDeiCapitoli.STRATI_CHE_VOLANO[3 + i % 4], sin(PI * u))


func _disegna_le_sfere_che_arrivano(k: float) -> void:
	var porta := Vector2(180.0, 3858.0)
	# La stella di neutroni, il buco nero e la nana bianca, ognuno sul suo filone, fino alla porta.
	var arriva := LuciECorpi.tra(k, 0.0, 0.38)
	if arriva > 0.0 and arriva < 1.0:
		for da in ["stella_di_neutroni", "buco_nero_stellare", "nana_bianca_di_carbonio_e_ossigeno"]:
			var strada := filone(da, "capitolo_3_coppie_ed_esplosioni")
			var dove := punto_lungo(strada, lerpf(0.6, 1.0, arriva))
			if da == "buco_nero_stellare":
				_buco_nero(dove, 11.0)
			else:
				_sfera(dove, 11.0, ColoriDegliOggetti.STELLA_DI_NEUTRONI if da == "stella_di_neutroni"
					else ColoriDegliOggetti.NANA_BIANCA)
	_lampo(porta, LuciECorpi.tra(k, 0.34, 0.56), 90.0)
	# Ne escono due, sui due filoni che il passaggio disegna, fino alle due sfere della spirale.
	var esce := LuciECorpi.tra(k, 0.38, 0.7)
	if esce > 0.0 and esce < 1.0:
		for f in FormaDellAlbero.filoni():
			if f["da"] == "capitolo_3_coppie_ed_esplosioni":
				_sfera(punto_lungo(f["punti"], esce) / FormaDellAlbero.SCALA, 12.0, ColoriDegliOggetti.STELLA_DI_NEUTRONI)
	_lampo(ScenariDeiCapitoli.CENTRO_DELLA_KILONOVA, LuciECorpi.tra(k, 0.74, 1.0), 190.0, ColoriDegliOggetti.LAMPO_DELLA_KILONOVA)


## La polvere d'oro accende i bracci, una macchia alla volta.
func _disegna_le_macchie_d_oro(k: float) -> void:
	for i in 40:
		var inizio := 0.35 + PezziDelFondale.caso(i) * 0.45
		var u := LuciECorpi.tra(k, inizio, inizio + 0.2)
		if u > 0.0 and u < 1.0:
			_polvere(ScenariDeiCapitoli.nel_braccio(i % 2, i / 40.0), 14.0 + 16.0 * sin(PI * u), ColoriDegliOggetti.CUORE_DEL_DISCO,
				sin(PI * u))


func _disegna_la_polvere_che_si_avvolge(k: float) -> void:
	for i in 60:
		var attesa := PezziDelFondale.caso(i + 40) * 0.45
		var u := LuciECorpi.tra(k, attesa, attesa + 0.5)
		if u > 0.0 and u < 1.0:
			_polvere(ScenariDeiCapitoli.nel_disco(PezziDelFondale.caso(i) * TAU + u * 3.6, lerpf(1.25, 0.18, u)),
				8.0 + PezziDelFondale.caso(i + 5) * 9.0, Scultura.lungo(ScenariDeiCapitoli.COLORI_DEL_DISCO, 1.0 - u), sin(PI * u))


func _disegna_l_imbuto(k: float) -> void:
	for i in 50:
		var attesa := PezziDelFondale.caso(i + 60) * 0.3
		var u := LuciECorpi.tra(k, attesa, attesa + 0.3)
		if u <= 0.0 or u >= 1.0:
			continue
		var x0 := 180.0 + (PezziDelFondale.caso(i + 80) - 0.5) * 260.0
		_polvere(Vector2(lerpf(x0, 180.0, u * u), lerpf(5640.0, 5970.0, u)), 9.0 + PezziDelFondale.caso(i) * 9.0,
			ColoriDegliOggetti.STRATO_DI_NEON.lerp(ColoriDegliOggetti.CUORE_DEL_DISCO, u), sin(PI * u))
	_lampo(ScenariDeiCapitoli.CENTRO_DEL_SOLE, LuciECorpi.tra(k, 0.45, 0.8), 180.0, ColoriDegliOggetti.CUORE_DEL_DISCO)


## Uno sbuffo di polvere, morbido (VeliDiGas).
func _polvere(dove: Vector2, raggio: float, colore: Color, alfa: float) -> void:
	VeliDiGas.aggiungi(dove, Transform2D(0.0, Vector2.ONE * raggio, 0.0, Vector2.ZERO), Color(colore, 0.6 * alfa),
		int(raggio * 7.0), _punti, _colori, _trama)


## Un lampo che si allarga fino a "raggio" e sparisce, con "u" da 0 a 1; fuori da li non si disegna.
func _lampo(dove: Vector2, u: float, raggio: float, colore: Color = Color.WHITE) -> void:
	if u > 0.0 and u < 1.0:
		LuciECorpi.alone(self, dove, lerpf(raggio * 0.3, raggio * 1.25, LuciECorpi.rallenta(u)), Color(colore, 1.0 - u))


## Una sfera piccola a facce, con il suo alone.
func _sfera(dove: Vector2, raggio: float, colore: Color) -> void:
	LuciECorpi.alone(self, dove, raggio * 3.0, Color(colore, 0.5))
	LuciECorpi.sfera(self, dove, raggio, colore)


## Il buco nero non ha un colore suo da mostrare: l'ombra nera con il suo orlo di luce, e l'alone dell'orlo al posto
## di quello delle sfere.
func _buco_nero(dove: Vector2, raggio: float) -> void:
	LuciECorpi.alone(self, dove, raggio * 3.0, Color(ColoriDegliOggetti.ORLO_DEL_BUCO_NERO, 0.5))
	draw_circle(dove, raggio, ColoriDegliOggetti.BUCO_NERO)
	draw_arc(dove, raggio, 0.0, TAU, 24, ColoriDegliOggetti.ORLO_DEL_BUCO_NERO, 2.5, true)


## Un pezzo di roccia: una scheggia a quattro punte, sempre diversa, con una faccia in luce e una in ombra.
func _scheggia(dove: Vector2, misura: float, giro: float, colore: Color, seme: int) -> void:
	var punte := PackedVector2Array()
	for i in 4:
		punte.append(dove + Vector2.from_angle(giro + i * PI / 2.0) * misura * (0.6 + 0.8 * PezziDelFondale.caso(seme + i * 17)))
	draw_colored_polygon(PackedVector2Array([punte[0], punte[1], punte[2]]), Color(colore.lightened(0.18), colore.a))
	draw_colored_polygon(PackedVector2Array([punte[0], punte[2], punte[3]]), Color(colore.darkened(0.3), colore.a))


## La strada di un filone fino al suo arrivo (anche il tratto che fa dentro un altro), in unita del disegno.
static func filone(da: String, a: String) -> PackedVector2Array:
	for f in FormaDellAlbero.filoni():
		if f["da"] == da and f["a"] == a:
			var punti: PackedVector2Array = f["punti"] + f["coda"]
			return Transform2D(0.0, Vector2.ONE / FormaDellAlbero.SCALA, 0.0, Vector2.ZERO) * punti
	return PackedVector2Array()


## Il punto a "parte" (da 0 a 1) della lunghezza di una linea spezzata, nella stessa unita dei suoi punti.
static func punto_lungo(punti: PackedVector2Array, parte: float) -> Vector2:
	if punti.is_empty():
		return Vector2.ZERO
	var tagliati := LegamiDellaDiscesa.taglia(punti, maxf(parte, 0.0001))
	return tagliati[-1]
