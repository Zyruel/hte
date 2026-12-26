class_name ToccoASchermo
extends Control
## Il tocco sulla stella accesa, a schermo, con i nodi del Tocco (logica/tocco.gd): sopra la stella le scritte di cio che
## il tocco ha dato; con la Compressione del nucleo il calore ad arco al bordo del cuore, che e la cosa che si
## scalda (R-COS-1976); con la Pulsazione, attorno alla stella, l'anello che si chiude nel momento in tempo. La stella che
## pulsa e si gonfia la disegna stella_solida.gd. E vista: i numeri li dice la logica, qui si disegnano (R-GEN-327).
##
## Non prende i tocchi (MOUSE_FILTER_IGNORE): il dito arriva all'area della stella sotto, che chiama
## Partita.tocca. Si ridisegna solo quando cambia qualcosa che si vede (R-GEN-320).

## Le scritte del gas si sommano: tocchi piu vicini di questi secondi fanno una scritta sola.
const SOMMA_DEL_GAS := 0.6
const C_VUOTO := Color("#33456f")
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
## L'arco del calore: quanto e spesso, quanto e lungo nella vista stella e nella vista strati, in punti del disegno.
const SPESSORE_DELL_ARCO := 14.0
const LUNGHEZZA_DELL_ARCO := [280.0, 500.0]
## Senza la stella in 3D (la run del Sole) il cuore non si vede: l'arco sta dentro il disco, a questa parte del raggio.
const ARCO_SENZA_IL_CUORE := 0.6

var partita: Partita
## Le scritte salgono dal disegno degli eventi, che sa gia farle (EventiASchermo.scritta).
var eventi_a_schermo: EventiASchermo
## L'arco del calore con la stella in 3D, in pixel della scena: centro, raggio e lunghezza li scrive la Run
## (run_a_due_viste.gd), che li muove con la camera.
var centro_dell_arco := Vector2.ZERO
var raggio_dell_arco := 0.0
var lunghezza_dell_arco: float = LUNGHEZZA_DELL_ARCO[0]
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
	# Il gas di un tocco cambia solo con il livello o con il fluoro; il calore a passi di 1 su 100: basta all'occhio.
	# L'anello si muove a ogni fotogramma: conta il suo raggio a pixel interi, e se e in tempo.
	# Il gonfiore a passi di un decimo di secondo, perche l'arco si svuoti; l'arco segue la camera.
	var adesso := [_attivo(), roundi(t.calore), ceili(t.gonfiore * 10.0), roundi(_raggio_dell_anello()), t.in_tempo(),
		roundi(_centro_dell_arco().y), roundi(_raggio_dell_arco()), roundi(eventi_a_schermo.quanto_dentro * 100.0)]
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

func _draw() -> void:
	if not _attivo():
		return
	_disegna_anello()
	if partita.albero.livello("tocco_calore") > 0:
		_disegna_il_calore()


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
## spesso e verde quando il tocco e in tempo. Segue il bordo della stella, e svanisce entrando negli strati, dove la
## stella non si vede intera.
func _disegna_anello() -> void:
	var raggio := _raggio_dell_anello()
	var si_vede := 1.0 - smoothstep(0.0, 0.45, eventi_a_schermo.quanto_dentro if eventi_a_schermo.stella_in_3d else 0.0)
	if raggio <= 0.0 or si_vede <= 0.0:
		return
	var in_tempo := partita.tocco.in_tempo()
	var colore := C_PIENO if in_tempo else Color(C_ANELLO, 0.85)
	colore.a *= si_vede
	draw_arc(eventi_a_schermo.centro, raggio, 0.0, TAU, 72, colore, 6.0 if in_tempo else 3.0, true)


func _centro_dell_arco() -> Vector2:
	return centro_dell_arco if eventi_a_schermo.stella_in_3d else eventi_a_schermo.centro


func _raggio_dell_arco() -> float:
	return raggio_dell_arco if eventi_a_schermo.stella_in_3d else eventi_a_schermo.raggio * ARCO_SENZA_IL_CUORE


## Il calore del nucleo, un arco al bordo del cuore (R-COS-1976): fuori nella vista stella, dentro negli strati. Arancio sotto il segno dove il bonus
## diventa pieno, verde sopra, con la fine rossa; accanto il bonus di adesso ("+8%"). Con la stella gonfia e rosso, dice
## "Gonfia" e si svuota fino alla fine del gonfiore.
func _disegna_il_calore() -> void:
	var raggio := _raggio_dell_arco()
	if raggio <= 0.0:
		return
	var t := partita.tocco
	var gonfia := t.gonfiore > 0.0
	var centro := _centro_dell_arco()
	var lunghezza: float = lunghezza_dell_arco if eventi_a_schermo.stella_in_3d else LUNGHEZZA_DELL_ARCO[0]
	# Con la scala grande lo schermo e piu stretto: l'arco si accorcia, perche la scritta del bonus ci stia accanto.
	lunghezza = minf(lunghezza, get_viewport_rect().size.x - 180.0)
	var ampiezza := minf(lunghezza / raggio, PI)
	var da := -PI / 2.0 - ampiezza / 2.0
	var a := da + ampiezza
	draw_arc(centro, raggio, da, a, 48, Stile.C_OMBRA, SPESSORE_DELL_ARCO + 6.0, true)
	draw_arc(centro, raggio, da, a, 48, C_VUOTO, SPESSORE_DELL_ARCO, true)
	if gonfia:
		draw_arc(centro, raggio, da, da + ampiezza * t.gonfiore / Tocco.SECONDI_DI_GONFIORE, 48, C_GONFIO,
			SPESSORE_DELL_ARCO, true)
	else:
		var quota := t.calore / Tocco.CALORE_MASSIMO
		if quota > 0.0:
			draw_arc(centro, raggio, da, da + ampiezza * quota, 48,
				C_PIENO if t.calore >= Tocco.CALORE_PIENO else C_CALDO, SPESSORE_DELL_ARCO, true)
		# Il segno del bonus pieno e la fine rossa: oltre, la stella si gonfia.
		var segno := Vector2.from_angle(da + ampiezza * Tocco.CALORE_PIENO / Tocco.CALORE_MASSIMO)
		draw_line(centro + segno * (raggio - SPESSORE_DELL_ARCO), centro + segno * (raggio + SPESSORE_DELL_ARCO),
			Stile.C_INCHIOSTRO, 3.0, true)
		draw_arc(centro, raggio, a - 8.0 / raggio, a, 6, C_GONFIO, SPESSORE_DELL_ARCO, true)
	var scritta := "Gonfia" if gonfia else "+%d%%" % roundi((t.fattore_del_calore(partita.albero) - 1.0) * 100.0)
	var font := get_theme_default_font()
	var dove := centro + Vector2.from_angle(a) * raggio + Vector2(14.0, 8.0)
	draw_string_outline(font, dove, scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO, 8, Stile.C_OMBRA)
	draw_string(font, dove, scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO,
		C_GONFIO if gonfia else Stile.C_INCHIOSTRO)
