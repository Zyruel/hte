class_name ToccoASchermo
extends Control
## Il tocco sulla stella accesa, a schermo, con i nodi del Tocco (logica/tocco.gd): in una fascia in
## fondo alla scena della stella la riserva di gas (dieci pallini) e la barra del calore del nucleo; sopra
## la stella le scritte di cio che il tocco ha dato; con la Pulsazione, attorno alla stella, l'anello che si
## chiude nel momento in tempo. La stella che pulsa e si gonfia la disegna stella.gd. E vista: i numeri li dice la logica, qui si disegnano (R-GEN-327).
##
## Non prende i tocchi (MOUSE_FILTER_IGNORE): il dito arriva all'area della stella sotto, che chiama
## Partita.tocca. Si ridisegna solo quando cambia qualcosa che si vede (R-GEN-320).

## Le scritte del gas si sommano: tocchi piu vicini di questi secondi fanno una scritta sola.
const SOMMA_DEL_GAS := 0.6
const C_VUOTO := Color("#33456f")
const C_GAS := Color("#8d9bbd")
const C_CALDO := Color("#ff9a3c")
## Verde quando il calore da il bonus pieno: la zona giusta.
const C_PIENO := Color("#7fd36b")
const C_GONFIO := Color("#ff5a4e")
## L'anello della Pulsazione: chiaro mentre si chiude, verde come il calore pieno quando il tocco e in tempo.
const C_ANELLO := Color("#c9d6ff")
## Quanti secondi prima del momento piu stretto compare l'anello: abbastanza per vederlo arrivare, come
## nei giochi a ritmo, e meno della meta di una pulsazione, cosi non resta sempre a schermo.
const ANTICIPO_DELL_ANELLO := 1.5
## Quanto e largo l'anello quando compare, in raggi della stella stretta.
const LARGHEZZA_DI_PARTENZA := 1.8

var partita: Partita
## Le scritte salgono dal disegno degli eventi, che sa gia farle (EventiASchermo.scritta).
var eventi_a_schermo: EventiASchermo
## Quello che si vede adesso: se cambia, si ridisegna.
var _visto := []
## Il gas dei tocchi vicini, sommato in una scritta, e da quanto e arrivato l'ultimo.
var _gas_sommato := NumeroGrande.zero()
var _dall_ultimo_gas := 99.0


func _init(la_partita: Partita, eventi: EventiASchermo) -> void:
	partita = la_partita
	eventi_a_schermo = eventi


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	partita.stella_toccata.connect(_mostra_esito)


## Vero se c'e almeno un nodo del Tocco e la stella e accesa: senza, non c'e niente da mostrare.
func _attivo() -> bool:
	return partita.fase == Partita.Fase.ACCESA and partita.albero.ha_nodi_del_tocco()


func _process(delta: float) -> void:
	_dall_ultimo_gas += delta
	var t := partita.tocco
	# La riserva si vede a tocchi interi; il calore a passi di 1 su 100: basta all'occhio.
	# L'anello si muove a ogni fotogramma: conta il suo raggio a pixel interi, e se e in tempo.
	var adesso := [_attivo(), floori(t.riserva), roundi(t.calore), t.gonfiore > 0.0,
		roundi(_raggio_dell_anello()), t.in_tempo()]
	if adesso != _visto:
		_visto = adesso
		queue_redraw()


# ---------- le scritte ----------

## Che cosa ha dato un tocco, sopra la stella: il gas (sommato con i tocchi vicini), la pulsazione in
## tempo con le fusioni, la stella che si gonfia.
func _mostra_esito(esito: Dictionary) -> void:
	var sopra := eventi_a_schermo.centro - Vector2(0.0, eventi_a_schermo.raggio * 0.7)
	if esito.has("idrogeno"):
		if _dall_ultimo_gas > SOMMA_DEL_GAS:
			_gas_sommato = NumeroGrande.zero()
		_gas_sommato = _gas_sommato.piu(esito["idrogeno"])
		_dall_ultimo_gas = 0.0
		# Come nella striscia degli elementi: il numero di protoni, poi quanto (R-COS-786).
		eventi_a_schermo.scritta("%s +%s" % [Nomi.numero("idrogeno"), _gas_sommato.testo()],
			sopra + Vector2(-140.0, 0.0), "gas")
	match esito["pulsazione"]:
		"in tempo":
			var parti := ["In tempo!"]
			for elemento in esito["fusioni"]:
				parti.append("%s +%s" % [Nomi.numero(elemento), esito["fusioni"][elemento].testo()])
			eventi_a_schermo.scritta("\n".join(parti), sopra + Vector2(140.0, 0.0), "pulsazione")
		"fuori tempo":
			eventi_a_schermo.scritta("fuori tempo", sopra + Vector2(140.0, 0.0), "pulsazione")
	if esito["gonfia"]:
		eventi_a_schermo.scritta("Troppo calore: la stella si gonfia", sopra, "gonfia")


# ---------- il disegno ----------

## L'altezza della fascia in fondo alla scena della stella (R-COS-835).
const ALTEZZA_DELLA_FASCIA := 64.0


## La fascia scura in fondo alla scena, larga quanto lo schermo, con la riserva di gas e la barra del
## calore (R-COS-835): niente disegnato sopra la stella.
func _draw() -> void:
	if not _attivo():
		return
	var t := partita.tocco
	_disegna_anello()
	var font := get_theme_default_font()
	var cima := size.y - ALTEZZA_DELLA_FASCIA
	draw_rect(Rect2(0.0, cima, size.x, ALTEZZA_DELLA_FASCIA), Color(Stile.C_BARRA, 0.88))
	var mezzo := cima + ALTEZZA_DELLA_FASCIA / 2.0
	var x := 20.0
	if partita.albero.livello("tocco_gas") > 0:
		x = _scrivi(font, "Gas", x, mezzo, Stile.C_SPENTO) + 12.0
		# Dieci pallini: pieni i tocchi della riserva.
		for i in int(Tocco.RISERVA_MASSIMA):
			var c := C_GAS if i < floori(t.riserva) else C_VUOTO
			draw_circle(Vector2(x + 8.0 + i * 21.0, mezzo), 8.0, c)
		x += 21.0 * Tocco.RISERVA_MASSIMA + 20.0
	if partita.albero.livello("tocco_calore") > 0:
		_disegna_calore(font, x, mezzo)


## Il raggio dell'anello della Pulsazione, in pixel della scena; 0 se non si vede. L'anello compare
## ANTICIPO_DELL_ANELLO secondi prima del momento piu stretto, largo, e si chiude a velocita costante fino al
## bordo della stella stretta, che tocca proprio in quel momento; resta sul bordo finche il tocco e in tempo,
## poi sparisce. Non c'e quando la pulsazione ha gia avuto il suo tocco: conta solo il primo.
func _raggio_dell_anello() -> float:
	var t := partita.tocco
	if partita.fase != Partita.Fase.ACCESA or partita.albero.livello("tocco_pulsazione") <= 0 or t.pulsazione_usata:
		return 0.0
	var mancano := t.secondi_al_momento_giusto()
	if mancano > ANTICIPO_DELL_ANELLO or mancano < -Tocco.FINESTRA:
		return 0.0
	var bordo := eventi_a_schermo.raggio * (1.0 - Stella.STRETTA_DELLA_PULSAZIONE)
	var quota := clampf(mancano / ANTICIPO_DELL_ANELLO, 0.0, 1.0)
	return bordo * (1.0 + (LARGHEZZA_DI_PARTENZA - 1.0) * quota)


## L'anello che si chiude attorno alla stella, con la Pulsazione: sottile e chiaro mentre arriva, piu
## spesso e verde quando il tocco e in tempo.
func _disegna_anello() -> void:
	var raggio := _raggio_dell_anello()
	if raggio <= 0.0:
		return
	var in_tempo := partita.tocco.in_tempo()
	draw_arc(eventi_a_schermo.centro, raggio, 0.0, TAU, 72, C_PIENO if in_tempo else Color(C_ANELLO, 0.85),
		6.0 if in_tempo else 3.0, true)


## Scrive un testo piccolo centrato in altezza su "mezzo"; restituisce dove finisce.
func _scrivi(font: Font, testo: String, x: float, mezzo: float, colore: Color) -> float:
	var misura := font.get_string_size(testo, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO)
	draw_string(font, Vector2(x, mezzo + misura.y * 0.3), testo, HORIZONTAL_ALIGNMENT_LEFT, -1,
		Stile.CARATTERE_PICCOLO, colore)
	return x + misura.x


## La barra del calore: piena da sinistra, con un segno dove il bonus diventa pieno; rossa e vuota
## mentre la stella e gonfia. A destra il bonus di adesso, "+8%" (R-COS-835).
func _disegna_calore(font: Font, x: float, mezzo: float) -> void:
	var t := partita.tocco
	var gonfia := t.gonfiore > 0.0
	x = _scrivi(font, "Gonfia" if gonfia else "Calore", x, mezzo, C_GONFIO if gonfia else Stile.C_SPENTO) + 12.0
	# Il bonus: il fattore del calore che la logica da alle fusioni, scritto in per cento.
	var bonus := "+%d%%" % roundi((t.fattore_del_calore(partita.albero) - 1.0) * 100.0)
	var larga_bonus := font.get_string_size("+30%", HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO).x
	var larga := maxf(size.x - x - larga_bonus - 36.0, 40.0)
	var alta := 16.0
	var dove := Vector2(x, mezzo - alta / 2.0)
	draw_rect(Rect2(dove, Vector2(larga, alta)), C_VUOTO)
	if gonfia:
		# Mentre e gonfia la barra si svuota in rosso: quanto manca alla fine del gonfiore.
		draw_rect(Rect2(dove, Vector2(larga * t.gonfiore / Tocco.SECONDI_DI_GONFIORE, alta)), C_GONFIO)
	else:
		var quota := t.calore / Tocco.CALORE_MASSIMO
		draw_rect(Rect2(dove, Vector2(larga * quota, alta)), C_PIENO if t.calore >= Tocco.CALORE_PIENO else C_CALDO)
		# Il segno del bonus pieno e la fine rossa: oltre, la stella si gonfia.
		var segno := larga * Tocco.CALORE_PIENO / Tocco.CALORE_MASSIMO
		draw_line(dove + Vector2(segno, -3.0), dove + Vector2(segno, alta + 3.0), Stile.C_INCHIOSTRO, 2.0)
		draw_rect(Rect2(dove + Vector2(larga - 6.0, 0.0), Vector2(6.0, alta)), C_GONFIO)
	_scrivi(font, bonus, x + larga + 14.0, mezzo, Stile.C_INCHIOSTRO)
