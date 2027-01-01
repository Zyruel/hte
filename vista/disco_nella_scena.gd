class_name DiscoNellaScena
extends Control
## Il disco del capitolo 5 nella scena della stella (scelta di design "X: disco nella scena", motivo "Vedere i pianeti"):
## un disco visto inclinato attorno alla stella, in due meta. La meta lontana sta dietro la stella (il nodo "dietro",
## sotto la scena 3D), quella vicina davanti (il nodo "davanti", con gli altri disegni della Run). Legge il disco della
## logica (partita.disco) senza rifare i conti (R-GEN-327).
##
## Come appare, dalle fonti (docs/cosmo/02-fatti-capitolo-5.md, verifica del 2026-11-28):
## - nelle immagini di ALMA i dischi giovani sono anelli chiari di polvere separati da solchi scuri, concentrici;
## - il gas arriva piu lontano della polvere, circa il doppio, e il disco e svasato: piu spesso verso il bordo;
## - il gas se ne va dall'interno verso l'esterno: la luce della stella apre un buco al centro che si allarga, e lo
##   svuota in poco tempo rispetto alla vita del disco;
## - la linea della neve divide la parte calda, di roccia, da quella fredda, dove gela il ghiaccio.
## Licenza: la linea della neve sta a circa 3 unita astronomiche e il disco arriva a cento e oltre; il gioco la mette a
## meta del disco, perche le due zone si vedano. I colori della roccia, del ghiaccio e del gas sono quelli del gioco: in
## luce diffusa la polvere e grigia o un po' rossa, molto piu debole della stella. La grandezza dei nuclei segue la
## radice cubica della massa, come una sfera di densita fissa.
##
## E un'immagine ferma: si ridisegna quando un nucleo cresce di un pixel, quando il gas cala di un passo, o quando cambia
## la scena (R-GEN-320).

## Quanto e schiacciato il disco visto inclinato: il semiasse piccolo sul grande.
const SCHIACCIATO := 0.28
## Il gas arriva piu lontano della polvere (circa il doppio): il gioco lo allarga di meta, perche
## resti dentro la scena; ed e svasato, piu spesso verso il bordo.
const GAS_PIU_LARGO := 1.5
const GAS_SVASATO := 1.6
## Il disco va dal bordo della stella, un po' fuori, al suo raggio. Le misure qui sotto sono parti di quel tratto: la
## linea della neve (la Licenza qui sopra), il primo anello, i due nuclei, con l'angolo sull'ellisse nella meta vicina,
## verso i lati, perche non cadano sulla stella: quello freddo, il piu grande, a sinistra, perche a destra in basso c'e il
## compagno con la sua scritta (R-COS-2243).
const BORDO_INTERNO := 1.15
const LINEA_DELLA_NEVE := 0.42
const ANELLI := 9
const NUCLEO_CALDO := [0.2, 0.5]
const NUCLEO_FREDDO := [0.78, 2.6]
## La massa oltre cui un nucleo non si disegna piu grande, in masse terrestri: quella di Giove (R-COS-2407, Licenza: con le
## righe e i nodi del disco la massa arriva ai milioni, e il disegno coprirebbe la stella). Il numero sta nella scheda.
const MASSA_PIU_GRANDE_DA_DISEGNARE := RunDelSole.MASSA_DI_GIOVE
## Sotto questo raggio, in pixel, a un corpo bastano 20 facce.
const RAGGIO_CON_TANTE_FACCE := 9.0
const ORLO_DEI_CORPI := 1.5
## In mezzo giro: le nuvole del gas; per ogni anello le nuvole di polvere e i suoi grani, e quanto un grano e spostato.
const NUVOLE_DEL_GAS := 46
const NUVOLE_DI_UN_ANELLO := 16
const GRANI_DI_UN_ANELLO := 90
const SPARSI_ATTORNO_ALL_ANELLO := 0.035
## Davanti alla stella gli anelli si vedono piu deboli: la stella resta leggibile.
const SULLA_STELLA := 0.35
## I passi del gas: la luce del gas si ridisegna ogni cinquantesimo della sua durata.
const PASSI_DEL_GAS := 50.0

## La run del Sole (scelta di design "X: corpi nel disco", motivo "Vedere il sistema nascere"): ogni corpo fatto compare
## nel disco al suo posto, in ordine di distanza dal Sole come nel Sistema Solare vero. Le distanze medie dal Sole, in
## unita astronomiche, vengono dalla NASA (docs/cosmo/02-fatti-capitolo-6.md, le distanze dal Sole, verifica del
## 2026-11-28): i pianeti e Plutone dal Planetary Fact Sheet, Cerere, Haumea, Makemake ed Eris dalle loro pagine, la
## fascia di Kuiper tra 30 e 50. Licenza: la scala e logaritmica, perche da Mercurio a Eris c'e un fattore 175, e il
## disco del gioco e uno solo; con questa scala la linea della neve, a circa 3 unita astronomiche, cade quasi dove la
## scena la mette gia (una Deduzione di Claude: 0,44 contro 0,42). La fascia degli asteroidi sta dove sta Cerere,
## perche la pagina letta dice solo "tra Marte e Giove"; Theia accanto alla Terra, finche non nasce la Luna; le lune
## accanto al loro pianeta e gli anelli attorno. I colori e il posto sull'orbita sono del gioco.
const DISTANZE_DAL_SOLE := {
	"Mercurio": 0.387, "Venere": 0.723, "Terra": 1.0, "Theia": 1.0, "Marte": 1.524, "Cerere": 2.8,
	"Fascia degli asteroidi": 2.8, "Giove": 5.204, "Saturno": 9.572, "Urano": 19.16, "Nettuno": 30.18,
	"Plutone": 39.48, "Fascia di Kuiper": 40.0, "Haumea": 43.0, "Makemake": 45.8, "Eris": 68.0,
}
## La scala logaritmica delle distanze sul disco: da DISTANZA_AL_BORDO_INTERNO al bordo interno fino a DISTANZA_AL_BORDO
## al bordo esterno, in unita astronomiche.
const DISTANZA_AL_BORDO_INTERNO := 0.3
const DISTANZA_AL_BORDO := 70.0
## Il posto di ogni corpo sulla sua orbita, come angolo sull'ellisse: sparsi con l'angolo d'oro, perche non si coprano.
## Nella run del Sole la scena e vista dall'alto con l'angolo della camera della stella, 32 gradi sopra il piano: il
## disco e schiacciato del seno di 32 gradi, quasi isometrico, e le orbite si leggono (scelta di design "Isometrica
## fluida", motivo "Un sistema vivo"). Il disco e largo quanto la scena permette, perche il Sole e piu piccolo.
const SCHIACCIATO_NEL_SOLE := 0.53
## I corpi girano sulle loro orbite, a ogni fotogramma: il periodo segue la terza legge di Keplero, con il cubo della
## distanza uguale al quadrato del periodo (una Deduzione di Claude dalle distanze della NASA). La scala del tempo e del
## gioco: Mercurio fa un giro in GIRO_DI_MERCURIO secondi, la Terra in circa 33, Nettuno in circa 26 minuti.
const GIRO_DI_MERCURIO := 8.0
## Le lune e gli anelli, con il loro pianeta.
const LUNE := {"Luna": "Terra", "Io": "Giove", "Europa": "Giove", "Ganimede": "Giove", "Titano": "Saturno",
	"Encelado": "Saturno", "Tritone": "Nettuno"}
const ANELLI_DEI_GIGANTI := {"Anelli di Giove": "Giove", "Anelli di Saturno": "Saturno", "Anelli di Urano": "Urano",
	"Anelli di Nettuno": "Nettuno"}
## I colori dei corpi, gli stessi delle loro voci nell'album (R-GEN-520).
const COLORI_DEI_CORPI := ColoriDegliOggetti.PIANETI

var partita: Partita
var eventi_a_schermo: EventiASchermo
## Vero per la meta vicina, davanti alla stella.
var davanti := false
var _visto := []
## I corpi, che sono solidi a facce (R-GEN-560), in pixel della scena.
var _pittore := PittoreDegliEventi.new()
## Il gas e la polvere, in un disegno loro con le misure da cui viene: nella run del Sole i corpi girano a ogni
## fotogramma, e lui sta fermo.
var _veli := Control.new()
var _misure_dei_veli := []


func _init(la_partita: Partita, eventi: EventiASchermo, la_meta_davanti: bool) -> void:
	partita = la_partita
	eventi_a_schermo = eventi
	davanti = la_meta_davanti
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veli.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veli.show_behind_parent = true
	_veli.draw.connect(_disegna_i_veli)
	add_child(_veli)


func _c_e() -> bool:
	return (partita.disco.attivo or _nel_sole()) and partita.fase == Partita.Fase.ACCESA


func _schiacciato() -> float:
	return SCHIACCIATO_NEL_SOLE if _nel_sole() else SCHIACCIATO


func _nel_sole() -> bool:
	return partita.e_la_run_del_sole and partita.run_del_sole.attiva


## La massa del nucleo di una zona da disegnare: nel capitolo 5 quella del disco, nella run del Sole quella del corpo
## che il nucleo sta facendo.
func _massa_del_nucleo(zona: String) -> float:
	if _nel_sole():
		var c := partita.run_del_sole.corpo_di_adesso(zona)
		return 0.0 if c.is_empty() else float(c["massa_del_nucleo"])
	return partita.disco.massa[zona]


## Quanto gas resta, da 0 a 1: nella run del Sole tutto finche c'e un gigante da costruire, poi niente (R-COS-610).
func _gas_che_resta() -> float:
	if _nel_sole():
		return 0.0 if partita.run_del_sole.gas_finito() else 1.0
	return partita.disco.gas_che_resta() / maxf(partita.disco.fine_del_gas, 1.0)


func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	# Entrando negli strati il disco svanisce, come il disco del gas.
	modulate.a = 1.0 - smoothstep(0.0, 0.45, eventi_a_schermo.quanto_dentro if eventi_a_schermo.stella_in_3d else 0.0)
	# Compare quando la stella ha finito di nascere (R-COS-2412).
	modulate.a *= eventi_a_schermo.nascita
	# Nella run del Sole la scena e viva: si ridisegna a ogni fotogramma, perche i corpi girano.
	if _c_e() and _nel_sole():
		queue_redraw()
		return
	var d := partita.disco
	var adesso := [_c_e(), eventi_a_schermo.centro, eventi_a_schermo.raggio, size]
	if _c_e():
		adesso += [roundi(raggio_del_nucleo(_massa_del_nucleo(Disco.CALDA))), roundi(raggio_del_nucleo(_massa_del_nucleo(Disco.FREDDA))),
			floori(_gas_che_resta() * PASSI_DEL_GAS)]
		if _nel_sole():
			adesso.append(partita.run_del_sole.fatti.size())
	if adesso != _visto:
		_visto = adesso
		queue_redraw()


## Il raggio del disegno di un nucleo, in pixel: la radice cubica della massa, fino a quella di Giove; un seme piccolo
## prima di 0,02.
static func raggio_del_nucleo(massa: float) -> float:
	return 2.5 + 3.4 * pow(minf(massa, MASSA_PIU_GRANDE_DA_DISEGNARE), 1.0 / 3.0) if massa > 0.0 else 0.0


## Un corpo del disco: un solido a facce con l'orlo scuro.
func _corpo(dove: Vector2, raggio: float, colore: Color, seme: int) -> void:
	_pittore.solido(dove, raggio, colore, {"seme": seme, "orlo": ORLO_DEI_CORPI, "rx": 0.5, "ry": seme * 0.7,
		"grande": raggio >= RAGGIO_CON_TANTE_FACCE})


func _draw() -> void:
	_veli.visible = _c_e()
	if not _c_e():
		return
	var c := eventi_a_schermo.centro
	var r := eventi_a_schermo.raggio
	var rx := semiasse(r, size.x) if not _nel_sole() else semiasse_del_sole(size, r)
	var ry := rx * _schiacciato()
	var dentro_del_disco := r * BORDO_INTERNO
	# Un raggio nel disco: f da 0 (il bordo interno) a 1 (il bordo esterno).
	var al := func(f: float) -> float: return lerpf(dentro_del_disco, rx, f)
	# La meta lontana sono gli angoli da PI a 2 PI (sopra il centro), quella vicina da 0 a PI.
	var a0 := 0.0 if davanti else PI
	var a1 := a0 + PI
	var misure := [c, r, rx, floori(_gas_che_resta() * PASSI_DEL_GAS), _nel_sole()]
	if misure != _misure_dei_veli:
		_misure_dei_veli = misure
		_veli.queue_redraw()
	# La linea della neve, tratteggiata.
	var neve: float = al.call(LINEA_DELLA_NEVE)
	_arco(c, neve, neve * _schiacciato(), a0, a1, Color(Stile.C_INCHIOSTRO, 0.35), 1.5, true, r)
	if _nel_sole():
		_disegna_i_corpi(c, r, al)
	if not davanti:
		return
	# I due nuclei, nella meta vicina: la grandezza segue la massa, il colore la zona.
	for zona in Disco.ZONE:
		var dove: Array = NUCLEO_CALDO if zona == Disco.CALDA else NUCLEO_FREDDO
		var raggio := raggio_del_nucleo(_massa_del_nucleo(zona))
		if raggio <= 0.0:
			continue
		var raggio_del_posto: float = al.call(dove[0])
		var p := c + Vector2(cos(dove[1]) * raggio_del_posto, sin(dove[1]) * raggio_del_posto * _schiacciato())
		_corpo(p, raggio, Stile.C_ROCCIA if zona == Disco.CALDA else Stile.C_GHIACCIO, 1 if zona == Disco.CALDA else 2)
	_pittore.manda(self)


## Il semiasse grande del disco, in pixel, dal raggio della stella e dalla larghezza della scena: il disco circonda la
## stella e resta nella scena, largo fino a tre volte e mezza la stella. Con la stella grande della vista stella conta la
## larghezza: il bordo esterno resta dentro lo schermo.
static func semiasse(raggio_della_stella: float, larghezza: float) -> float:
	return minf(maxf(raggio_della_stella * 1.8, minf(larghezza * 0.47, raggio_della_stella * 3.5)), larghezza * 0.48)


## Il semiasse grande nella run del Sole: largo quanto la scena permette, e basso abbastanza da starci anche in
## altezza, con il foglio del disco alto e il testo grande; non dentro la stella.
static func semiasse_del_sole(scena: Vector2, raggio_della_stella: float) -> float:
	return maxf(minf(scena.x * 0.47, scena.y * 0.5 / SCHIACCIATO_NEL_SOLE), raggio_della_stella * 1.8)


## Un punto del disco nella scena: "f" da 0 (il bordo interno) a 1 (il bordo esterno), "angolo" sull'ellisse, da 0 a PI
## nella meta vicina. Lo usa anche la Collisione nel disco di detriti (eventi_a_schermo.gd), che compare sul disco.
static func punto(c: Vector2, raggio_della_stella: float, larghezza: float, f: float, angolo: float) -> Vector2:
	var raggio_x := lerpf(raggio_della_stella * BORDO_INTERNO, semiasse(raggio_della_stella, larghezza), f)
	return c + Vector2(cos(angolo) * raggio_x, sin(angolo) * raggio_x * SCHIACCIATO)


## Un arco di ellisse da a0 ad a1, pieno o tratteggiato. Nella meta vicina i pezzi che passano davanti alla stella,
## dentro il cerchio di raggio "stella", si disegnano piu deboli.
func _arco(c: Vector2, rx: float, ry: float, a0: float, a1: float, colore: Color, spessore: float, tratteggio := false,
		stella := 0.0) -> void:
	var punti := PackedVector2Array()
	var n := 64
	for i in n + 1:
		var a := lerpf(a0, a1, float(i) / n)
		punti.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	for i in range(0, n, 2 if tratteggio else 1):
		var meta := (punti[i] + punti[i + 1]) / 2.0
		var debole := davanti and meta.distance_to(c) < stella
		draw_line(punti[i], punti[i + 1], Color(colore, colore.a * (SULLA_STELLA if debole else 1.0)), spessore, true)


## Il gas e gli anelli di polvere, nella meta che si disegna: nuvole morbide e grani finissimi, mai facce.
func _disegna_i_veli() -> void:
	var punti := PackedVector2Array()
	var colori := PackedColorArray()
	var trama := PackedVector2Array()
	var c: Vector2 = _misure_dei_veli[0]
	var r: float = _misure_dei_veli[1]
	var rx: float = _misure_dei_veli[2]
	var sch := _schiacciato()
	var inizio := 0.0 if davanti else PI
	var sulla_stella := func(p: Vector2) -> float: return SULLA_STELLA if davanti and p.distance_to(c) < r else 1.0
	# Il gas arriva piu lontano della polvere, e svasato, e si svuota dall'interno verso l'esterno mentre finisce.
	var resta := _gas_che_resta()
	for i in NUVOLE_DEL_GAS if resta > 0.0 else 0:
		var f := maxf(PezziDelFondale.caso(i + 11), 1.0 - resta)
		var lontano := lerpf(r * BORDO_INTERNO, rx * GAS_PIU_LARGO, f)
		var a := inizio + PI * (i + PezziDelFondale.caso(i + 3)) / NUVOLE_DEL_GAS
		var dove := c + Vector2(cos(a), sin(a) * sch * lerpf(1.0, GAS_SVASATO, f)) * lontano
		var grande := lerpf(0.16, 0.34, f) * rx
		VeliDiGas.aggiungi(dove, Transform2D(0.0, Vector2(grande, grande * sch * 1.4), 0.0, Vector2.ZERO),
			Color(Stile.C_GAS, (0.16 + 0.12 * resta) * (1.0 - 0.6 * f) * sulla_stella.call(dove)), i, punti, colori, trama)
	# Gli anelli di polvere, con i solchi tra uno e l'altro: di roccia dentro la linea della neve, di ghiaccio fuori.
	for j in ANELLI:
		var f := float(j) / float(ANELLI - 1)
		var colore := Stile.C_GHIACCIO if f > LINEA_DELLA_NEVE else Stile.C_ROCCIA
		var forza := 0.8 - 0.05 * j
		for i in NUVOLE_DI_UN_ANELLO:
			var a := inizio + PI * (i + PezziDelFondale.caso(i + j * 40)) / NUVOLE_DI_UN_ANELLO
			var dove := c + Vector2(cos(a), sin(a) * sch) * lerpf(r * BORDO_INTERNO, rx, f)
			var lungo := Vector2(-sin(a), cos(a) * sch) * rx * 0.13
			VeliDiGas.aggiungi(dove, Transform2D(lungo, lungo.orthogonal() * 0.22, Vector2.ZERO),
				Color(colore, 0.34 * forza * sulla_stella.call(dove)), i + j, punti, colori, trama)
		for i in GRANI_DI_UN_ANELLO:
			var a := inizio + PI * PezziDelFondale.caso(i + j * 100 + 500)
			var sparso := (PezziDelFondale.caso(i + j * 100 + 7) - 0.5) * SPARSI_ATTORNO_ALL_ANELLO * 2.0
			var dove := c + Vector2(cos(a), sin(a) * sch) * lerpf(r * BORDO_INTERNO, rx, f + sparso)
			VeliDiGas.aggiungi_un_grano(dove, 1.2 + 1.8 * PezziDelFondale.caso(i + j), Color(colore.lightened(0.25),
				forza * (0.35 + 0.6 * PezziDelFondale.caso(i + j * 7)) * sulla_stella.call(dove)), punti, colori, trama)
	VeliDiGas.manda(_veli, punti, colori, trama)


## Il posto di un corpo sul disco, da 0 (il bordo interno) a 1 (il bordo esterno): la scala logaritmica delle distanze.
static func posto_sul_disco(distanza: float) -> float:
	return clampf(log(distanza / DISTANZA_AL_BORDO_INTERNO) / log(DISTANZA_AL_BORDO / DISTANZA_AL_BORDO_INTERNO), 0.0, 1.0)


## I corpi fatti della run del Sole, ognuno nella sua meta del disco: i pianeti e i pianeti nani come palline, grandi con
## la radice cubica della massa come i nuclei; le due fasce come archi punteggiati; le lune accanto al loro pianeta, gli
## anelli attorno.
func _disegna_i_corpi(c: Vector2, r: float, al: Callable) -> void:
	var s := partita.run_del_sole
	var fila := {}
	for zona in RunDelSole.ZONE:
		for corpo in RunDelSole.FILA[zona]:
			fila[corpo[0]] = [zona, float(corpo[1])]
	var posti := {}
	var k := 0
	var adesso := Time.get_ticks_msec() / 1000.0
	var sch := _schiacciato()
	for nome in DISTANZE_DAL_SOLE:
		k += 1
		var a_ua: float = DISTANZE_DAL_SOLE[nome]
		var periodo := GIRO_DI_MERCURIO * pow(a_ua / DISTANZE_DAL_SOLE["Mercurio"], 1.5)
		var angolo := fposmod(k * PezziDelFondale.ANGOLO_D_ORO + TAU * adesso / periodo, TAU)
		if nome == "Theia":
			angolo = fposmod(posti.get("angolo_della_terra", 3 * PezziDelFondale.ANGOLO_D_ORO) + 0.35, TAU)
		if nome == "Terra":
			posti["angolo_della_terra"] = angolo
		var raggio_x: float = al.call(posto_sul_disco(a_ua))
		var p := c + Vector2(cos(angolo) * raggio_x, sin(angolo) * raggio_x * sch)
		posti[nome] = p
		if not s.fatti.has(nome) or (nome == "Theia" and s.fatti.has(RunDelSole.LUNA)):
			continue
		var vicino := angolo < PI
		if nome.begins_with("Fascia"):
			# Una fascia: un arco punteggiato lungo la sua orbita, nella meta che si disegna.
			var colore := Stile.C_ROCCIA if fila[nome][0] == RunDelSole.CALDA else Stile.C_GHIACCIO
			var a0 := 0.0 if davanti else PI
			for i in 28:
				var a := a0 + PI * (float(i) + 0.5) / 28.0
				draw_circle(c + Vector2(cos(a) * raggio_x, sin(a) * raggio_x * sch), 1.6, Color(colore, 0.8))
			continue
		# L'orbita del corpo, sottile, nella meta che si disegna: si legge dove gira.
		if not nome in ["Theia"]:
			_arco(c, raggio_x, raggio_x * sch, 0.0 if davanti else PI, PI if davanti else TAU, Color(Stile.C_INCHIOSTRO, 0.12), 1.0)
		if vicino != davanti:
			continue
		var raggio := raggio_del_nucleo(fila[nome][1])
		var tinta: Color = COLORI_DEI_CORPI.get(nome, Stile.C_ROCCIA if fila[nome][0] == RunDelSole.CALDA else Stile.C_GHIACCIO)
		_corpo(p, raggio, tinta, k)
	_pittore.manda(self)
	for anello in ANELLI_DEI_GIGANTI:
		var pianeta: String = ANELLI_DEI_GIGANTI[anello]
		if not s.fatti.has(anello) or not posti.has(pianeta) or (posti[pianeta].y >= c.y) != davanti:
			continue
		var rp := raggio_del_nucleo(fila[pianeta][1]) * 1.7
		draw_arc(posti[pianeta], rp, 0.0, TAU, 32, Color(Stile.C_INCHIOSTRO, 0.55), 1.5, true)
	var lune_attorno := {}
	for luna in LUNE:
		var pianeta: String = LUNE[luna]
		if not s.fatti.has(luna) or not posti.has(pianeta) or (posti[pianeta].y >= c.y) != davanti:
			continue
		var n: int = lune_attorno.get(pianeta, 0)
		lune_attorno[pianeta] = n + 1
		var lontano := raggio_del_nucleo(fila[pianeta][1]) + 5.0 + 3.0 * n
		var a := -0.6 - 0.7 * n
		draw_circle(posti[pianeta] + Vector2(cos(a), sin(a)) * lontano, 1.8, Stile.C_INCHIOSTRO)
