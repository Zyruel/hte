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
## verso i lati, perche non cadano sulla stella.
const BORDO_INTERNO := 1.15
const LINEA_DELLA_NEVE := 0.42
const ANELLI := 9
const NUCLEO_CALDO := [0.2, 2.65]
const NUCLEO_FREDDO := [0.78, 0.45]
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
const ANGOLO_D_ORO := 2.39996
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


func _init(la_partita: Partita, eventi: EventiASchermo, la_meta_davanti: bool) -> void:
	partita = la_partita
	eventi_a_schermo = eventi
	davanti = la_meta_davanti
	mouse_filter = Control.MOUSE_FILTER_IGNORE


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
	self_modulate.a = 1.0 - smoothstep(0.0, 0.45, eventi_a_schermo.quanto_dentro if eventi_a_schermo.stella_in_3d else 0.0)
	# Nella run del Sole la scena e viva: si ridisegna a ogni fotogramma, perche i corpi girano.
	if _c_e() and _nel_sole():
		queue_redraw()
		return
	var d := partita.disco
	var adesso := [_c_e(), eventi_a_schermo.centro, eventi_a_schermo.raggio, size]
	if _c_e():
		adesso += [roundi(_raggio_del_nucleo(_massa_del_nucleo(Disco.CALDA))), roundi(_raggio_del_nucleo(_massa_del_nucleo(Disco.FREDDA))),
			floori(_gas_che_resta() * PASSI_DEL_GAS)]
		if _nel_sole():
			adesso.append(partita.run_del_sole.fatti.size())
	if adesso != _visto:
		_visto = adesso
		queue_redraw()


## Il raggio del disegno di un nucleo, in pixel: la radice cubica della massa; un seme piccolo prima di 0,02.
static func _raggio_del_nucleo(massa: float) -> float:
	return 2.5 + 3.4 * pow(maxf(massa, 0.0), 1.0 / 3.0) if massa > 0.0 else 0.0


func _draw() -> void:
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
	# Il gas: un anello largo e svasato, che si svuota dall'interno verso l'esterno mentre finisce.
	var resta := _gas_che_resta()
	if resta > 0.0:
		var dentro := lerpf(r * 1.05, rx * GAS_PIU_LARGO, 1.0 - resta)
		var fuori := rx * GAS_PIU_LARGO
		_anello(c, dentro, dentro * _schiacciato() * lerpf(1.0, GAS_SVASATO, dentro / fuori), fuori, fuori * _schiacciato() * GAS_SVASATO,
			a0, a1, Color(Stile.C_GAS, 0.10 + 0.12 * resta))
	# Gli anelli di polvere, con i solchi tra uno e l'altro: di roccia dentro la linea della neve, di ghiaccio fuori.
	for i in ANELLI:
		var f := float(i) / float(ANELLI - 1)
		var colore := Stile.C_GHIACCIO if f > LINEA_DELLA_NEVE else Stile.C_ROCCIA
		var spessore := 3.0 if i % 3 != 1 else 5.0
		var raggio_x: float = al.call(f)
		_arco(c, raggio_x, raggio_x * _schiacciato(), a0, a1, Color(colore, 0.55 - 0.035 * i), spessore, false, r)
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
		var raggio := _raggio_del_nucleo(_massa_del_nucleo(zona))
		if raggio <= 0.0:
			continue
		var raggio_del_posto: float = al.call(dove[0])
		var p := c + Vector2(cos(dove[1]) * raggio_del_posto, sin(dove[1]) * raggio_del_posto * _schiacciato())
		draw_circle(p, raggio + 2.0, Color(Stile.C_OMBRA, 0.5))
		draw_circle(p, raggio, Stile.C_ROCCIA if zona == Disco.CALDA else Stile.C_GHIACCIO)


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


## Un mezzo anello pieno tra due ellissi, da a0 ad a1.
func _anello(c: Vector2, rx0: float, ry0: float, rx1: float, ry1: float, a0: float, a1: float, colore: Color) -> void:
	var punti := PackedVector2Array()
	var n := 40
	for i in n + 1:
		var a := lerpf(a0, a1, float(i) / n)
		punti.append(c + Vector2(cos(a) * rx1, sin(a) * ry1))
	for i in range(n, -1, -1):
		var a := lerpf(a0, a1, float(i) / n)
		punti.append(c + Vector2(cos(a) * rx0, sin(a) * ry0))
	draw_colored_polygon(punti, colore)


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
		var angolo := fposmod(k * ANGOLO_D_ORO + TAU * adesso / periodo, TAU)
		if nome == "Theia":
			angolo = fposmod(posti.get("angolo_della_terra", 3 * ANGOLO_D_ORO) + 0.35, TAU)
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
		var raggio := _raggio_del_nucleo(fila[nome][1])
		draw_circle(p, raggio + 1.5, Color(Stile.C_OMBRA, 0.5))
		var tinta: Color = COLORI_DEI_CORPI.get(nome, Stile.C_ROCCIA if fila[nome][0] == RunDelSole.CALDA else Stile.C_GHIACCIO)
		draw_circle(p, raggio, tinta)
	for anello in ANELLI_DEI_GIGANTI:
		var pianeta: String = ANELLI_DEI_GIGANTI[anello]
		if not s.fatti.has(anello) or not posti.has(pianeta) or (posti[pianeta].y >= c.y) != davanti:
			continue
		var rp := _raggio_del_nucleo(fila[pianeta][1]) * 1.7
		draw_arc(posti[pianeta], rp, 0.0, TAU, 32, Color(Stile.C_INCHIOSTRO, 0.55), 1.5, true)
	var lune_attorno := {}
	for luna in LUNE:
		var pianeta: String = LUNE[luna]
		if not s.fatti.has(luna) or not posti.has(pianeta) or (posti[pianeta].y >= c.y) != davanti:
			continue
		var n: int = lune_attorno.get(pianeta, 0)
		lune_attorno[pianeta] = n + 1
		var lontano := _raggio_del_nucleo(fila[pianeta][1]) + 5.0 + 3.0 * n
		var a := -0.6 - 0.7 * n
		draw_circle(posti[pianeta] + Vector2(cos(a), sin(a)) * lontano, 1.8, Stile.C_INCHIOSTRO)
