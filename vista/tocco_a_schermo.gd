class_name ToccoASchermo
extends Control
## Il dito sulla stella accesa, a schermo, con i nodi del Tocco (logica/tocco.gd): il gas che si raccoglie sotto il
## dito, gira e cade sulla stella (R-COS-2157), con la sua scritta (R-COS-2424); con la Compressione del nucleo il
## calore come un arco a blocchi fuori dal cuore, che e la cosa che si scalda (R-COS-2256, R-COS-2162), la scia calda del
## dito e la luce tra gli strati. Le forme le fa disegni_del_tocco.gd; la stella che si gonfia o respira la disegna
## stella_solida.gd, con le luci che questo nodo le chiede. E vista: i numeri li dice la logica, qui si disegnano
## (R-GEN-327).
##
## Non prende i tocchi (MOUSE_FILTER_IGNORE): il dito arriva all'area della stella sotto (interfaccia.gd). Si
## ridisegna solo quando cambia qualcosa che si vede, o mentre del gas si muove (R-GEN-320).

## Le scritte del gas si sommano: tocchi piu vicini di questi secondi fanno una scritta sola.
const SOMMA_DEL_GAS := 0.6
const C_VUOTO := Color("#33456f")
## Le tre zone della barra del calore (R-COS-2142).
const C_GIALLO := Color("#f5c542")
const C_VERDE := Color("#7fd36b")
const C_ROSSO := Color("#ff5a4e")
## Quanto un blocco vuoto va verso il colore del vuoto: la zona si riconosce anche prima di riempirla.
const SPENTO_DEL_BLOCCO := 0.55
## L'arco del calore: quanto e spesso, quanto e lungo nella vista stella e nella vista strati, lo stacco tra due
## blocchi, in punti del disegno.
const SPESSORE_DELL_ARCO := 18.0
const LUNGHEZZA_DELL_ARCO := [320.0, 520.0]
const STACCO_TRA_I_BLOCCHI := 4.0
## Quanto la riga della scritta del bonus sta almeno sopra la barra in basso: le code delle lettere e il contorno.
const STACCO_DALLA_BARRA := 10.0
## Quanti passi dell'anello per radiante: se il dito si muove di meno non si ridisegna.
const PASSI_DELL_ANELLO := 200.0
## Quanto sta sopra il dito la scritta del gas, in punti del gioco.
const SOPRA_IL_DITO := 46.0
## A quanti raggi dal centro sta la scritta sopra la stella gonfia, che e un decimo piu grande.
const SOPRA_LA_STELLA := 1.25
## Un tocco arrivato entro questi secondi da quello di prima ha meno veli, fino a questa parte: tenendo premuto le nubi
## si accavallano e insieme sono gia tante.
const TOCCO_INTERO_DOPO := 0.5
const MENO_VELI := 0.35
## I punti della scia calda: uno ogni tanti radianti, e quanti se ne tengono.
const PASSO_DELLA_SCIA := 0.06
const PUNTI_DELLA_SCIA := 120
## Di quanto il gas che arriva scuote il disco, nelle misure dei disegni: un evento lo scuote di 24 - 30.
const SCOSSA_DEL_GAS := 8.0
const C_GAS := Color("#9fd0ff")
## Con Animazioni ridotte il gas non vola: per questi secondi si accende il bordo della stella dalla parte del dito.
const SECONDI_DEL_LAMPO := 0.3

var partita: Partita
## Le scritte salgono dal disegno degli eventi, che sa gia farle (EventiASchermo.scritta).
var eventi_a_schermo: EventiASchermo
## L'arco del calore e la stella in 3D, in punti di questo nodo: li scrive la Run (run_a_due_viste.gd), che li muove
## con la camera.
var centro_dell_arco := Vector2.ZERO
var raggio_dell_arco := 0.0
var lunghezza_dell_arco: float = LUNGHEZZA_DELL_ARCO[0]
var centro_della_stella := Vector2.ZERO
var raggio_della_stella := 0.0
## Sotto questa altezza c'e la barra di quanto la stella e fatta: la scritta del bonus sta sopra.
var fondo := INF
## Dove sta il dito, in punti di questo nodo, e se sta portando il gas (R-COS-2155): li scrive interfaccia.gd.
var dito := Vector2.ZERO
var porta_il_gas := false
## I tocchi di gas ancora in volo: {"da" in punti di questo nodo, "eta" secondi, "livello", "seme", "pieno"}
## (DisegniDelTocco.gas).
var gas_in_volo: Array[Dictionary] = []
## I punti della scia calda del dito sul bordo (DisegniDelTocco.scia).
var scia: Array[Dictionary] = []
## Quanto il dito ha girato dall'ultimo punto della scia, e quanti punti ha lasciato: il numero e il seme del prossimo.
var _girato := 0.0
var _punti_lasciati := 0
## Vero mentre il dito sta sul bordo, e l'angolo a cui sta: il giro che fa si vede come un anello (R-COS-2326).
var sul_bordo := false
var _angolo_del_dito := 0.0
## I giri lasciati o chiusi, che si spengono: {"da", "radianti", "eta", "chiuso"}.
var _giri_di_prima: Array[Dictionary] = []
## Da quanti secondi e partita l'onda del respiro.
var _dal_respiro := 0.0
## La parte del gas che passa dietro la stella: sta con quella degli eventi.
var _fondale := Control.new()
var _pittore := PittoreDegliEventi.new()
var _pittore_dietro := PittoreDegliEventi.new()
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
	_fondale.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fondale.draw.connect(_disegna_dietro)
	eventi_a_schermo.dietro.add_child(_fondale)


## Vero se c'e almeno un nodo del Tocco e la stella e accesa: senza, non c'e niente da mostrare. Nella run del Sole
## il Sole non fonde niente, e non si scalda ne si raccoglie gas (R-COS-2152).
func _attivo() -> bool:
	return partita.fase == Partita.Fase.ACCESA and not partita.e_la_run_del_sole and partita.albero.ha_nodi_del_tocco()


func _process(delta: float) -> void:
	_dall_ultimo_gas += delta
	var t := partita.tocco
	# Anche cio che finisce adesso vuole un ultimo disegno, che lo tolga.
	var c_era_il_gas := not gas_in_volo.is_empty()
	var c_era_altro := not scia.is_empty() or _respira_adesso() or not _giri_di_prima.is_empty()
	_avanza_i_moti(delta)
	# Il calore a passi di un decimo di blocco: basta all'occhio. Il gonfiore a passi di un decimo di secondo, perche
	# l'arco si svuoti; l'arco segue la camera, e la luce tra gli strati la stella che oscilla.
	var caldo := t.calore > 0.0 or t.gonfiore > 0.0
	var gira := _si_gira()
	var adesso := [_attivo(), roundi(t.calore * 10.0), ceili(t.gonfiore * 10.0), roundi(centro_dell_arco.y),
		roundi(raggio_dell_arco),
		Vector2i(Vector2(_angolo_del_dito, t.angolo) * PASSI_DELL_ANELLO) if gira else null,
		eventi_a_schermo.camera_della_stella if caldo or gira else {}]
	if adesso != _visto or c_era_il_gas or c_era_altro or not gas_in_volo.is_empty() or not scia.is_empty() or _respira_adesso():
		_visto = adesso.duplicate(true)
		queue_redraw()
	if c_era_il_gas or not gas_in_volo.is_empty():
		_fondale.queue_redraw()


## Vero mentre il dito fa il giro e la stella si puo scaldare: allora si vede l'anello.
func _si_gira() -> bool:
	return sul_bordo and partita.tocco.gonfiore <= 0.0 and partita.si_scalda()


func _avanza_i_moti(delta: float) -> void:
	for g in gas_in_volo:
		g["eta"] += delta
		if porta_il_gas and g["eta"] < DisegniDelTocco.RACCOLTA:
			g["da"] = dito
	gas_in_volo = gas_in_volo.filter(func(g): return g["eta"] < _durata_del_gas() and _attivo())
	for q in scia:
		q["eta"] += delta
	for g in _giri_di_prima:
		g["eta"] += delta
	_giri_di_prima = _giri_di_prima.filter(func(g): return g["eta"] < DisegniDelTocco.VITA_DEL_GIRO and _attivo())
	scia = scia.filter(func(q): return q["eta"] < DisegniDelTocco.VITA_DELLA_SCIA and _attivo())
	# L'onda parte un secondo dopo essere entrati nel verde, e poi ogni cinque (R-COS-2320).
	if _attivo() and partita.tocco.respira(partita.albero) and not _ridotte():
		_dal_respiro += delta
		if _dal_respiro >= DisegniDelTocco.OGNI_RESPIRO:
			_dal_respiro -= DisegniDelTocco.OGNI_RESPIRO
	else:
		_dal_respiro = DisegniDelTocco.OGNI_RESPIRO - 1.0


## Vero mentre l'onda del respiro si vede.
func _respira_adesso() -> bool:
	return _dal_respiro < DisegniDelTocco.VITA_DEL_RESPIRO


static func _ridotte() -> bool:
	return RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)


static func _durata_del_gas() -> float:
	return SECONDI_DEL_LAMPO if _ridotte() else DisegniDelTocco.VITA_DEL_GAS


# ---------- le scritte ----------

## Che cosa ha dato un tocco o un giro: il gas (sommato con i tocchi vicini), che parte dal dito, o il giro chiuso.
func _mostra_esito(esito: Dictionary) -> void:
	if esito.get("swipe", 0) > 0:
		_giri_di_prima.append({"da": _angolo_del_dito, "radianti": TAU, "eta": 0.0, "chiuso": true})
	if esito.has("idrogeno"):
		if _dall_ultimo_gas > SOMMA_DEL_GAS:
			_gas_sommato = NumeroGrande.zero()
		_gas_sommato = _gas_sommato.piu(esito["idrogeno"])
		gas_in_volo.append({"da": dito, "eta": 0.0, "livello": partita.albero.livello("tocco_gas"),
			"seme": randi() % 50, "pieno": clampf(_dall_ultimo_gas / TOCCO_INTERO_DOPO, MENO_VELI, 1.0)})
		_dall_ultimo_gas = 0.0
		# Con il numero nella pietra: il nome umano nel Cosmo non si dice (R-GEN-085).
		eventi_a_schermo.scritta("+%s %s" % [_gas_sommato.testo(), Nomi.numero("idrogeno")],
			dito + position - eventi_a_schermo.position - Vector2(0.0, SOPRA_IL_DITO), "gas",
			Stile.CARATTERE_TITOLO)


## "Troppo calore: aspetta" sopra la stella gonfia, nel nero, finche non si e raffreddata (R-COS-2424). Entrando negli
## strati svanisce: li c'e la scritta accanto all'arco.
func _disegna_troppo_calore() -> void:
	var quanto := 1.0 - eventi_a_schermo.quanto_dentro
	if partita.tocco.gonfiore <= 0.0 or quanto <= 0.0 or raggio_della_stella <= 0.0:
		return
	var font := get_theme_default_font()
	var testo := "Troppo calore: aspetta"
	var larga := font.get_string_size(testo, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_TITOLO).x
	var dove := centro_della_stella - Vector2(larga / 2.0, raggio_della_stella * SOPRA_LA_STELLA)
	draw_string_outline(font, dove, testo, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_TITOLO, 8, Color(Stile.C_OMBRA, quanto))
	draw_string(font, dove, testo, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_TITOLO,
		Color(C_ROSSO.lerp(Color.WHITE, 0.35), quanto))


## Il dito scende sul bordo, all'angolo "a".
func comincia_il_giro(a: float) -> void:
	sul_bordo = true
	_angolo_del_dito = a


## Il dito si alza: cio che resta del giro si spegne.
func lascia_il_giro() -> void:
	sul_bordo = false
	var fatto := partita.tocco.angolo
	if absf(fatto) > 0.05:
		_giri_di_prima.append({"da": _angolo_del_dito - fatto, "radianti": fatto, "eta": 0.0, "chiuso": false})


## Il dito che scalda e passato dall'angolo "da" per "radianti" lungo il bordo della stella: lascia la sua scia.
func lascia_la_scia(da: float, radianti: float) -> void:
	_angolo_del_dito = da + radianti
	if partita.tocco.gonfiore > 0.0 or _ridotte():
		return
	if scia.is_empty():
		_girato = PASSO_DELLA_SCIA
	_girato += absf(radianti)
	var quanti := int(_girato / PASSO_DELLA_SCIA)
	_girato -= quanti * PASSO_DELLA_SCIA
	for i in quanti:
		_punti_lasciati += 1
		scia.append({"a": da + radianti * (i + 1) / quanti, "eta": 0.0, "verso": signf(radianti), "seme": _punti_lasciati})
	if scia.size() > PUNTI_DELLA_SCIA:
		scia = scia.slice(-PUNTI_DELLA_SCIA)


# ---------- la stella e il disco ----------

## Aggiunge agli effetti degli eventi sulla stella (EventiASchermo.effetti_sulla_stella) la luce del gas che arriva, e
## il disco acceso li dove cade; il calore, la luce sotto il dito e il rosso della stella gonfia. Un evento che gia
## muove il disco se lo tiene.
func aggiungi_alla_stella(effetti: Dictionary) -> void:
	var fuori := 1.0 - eventi_a_schermo.quanto_dentro
	var t := partita.tocco
	if gas_in_volo.is_empty() and scia.is_empty() and t.calore <= 0.0 and t.gonfiore <= 0.0:
		return
	if not _attivo() or fuori <= 0.0:
		return
	var luci: Array = []
	var scala := raggio_della_stella / PittoreDegliEventi.RAGGIO_DELLA_STELLA
	eventi_a_schermo.prepara_alla_stella(_pittore)
	var stella := _stella(_pittore)
	for g in gas_in_volo:
		var k := 0.0 if _ridotte() else DisegniDelTocco.forza_dell_arrivo(g["eta"])
		if k <= 0.02:
			continue
		var a := DisegniDelTocco.angolo_dell_arrivo(_pittore.dai_disegni(g["da"]), g["eta"], stella)
		luci.append({"tinta": ColoriDegliOggetti.CODA_DELLA_SCIA, "a": 0.85 * k, "r": (110.0 + 6.0 * int(g["livello"])) * scala,
			"dove": centro_della_stella + Vector2(cos(a), sin(a) * PittoreDegliEventi.SCHIACCIATO) * raggio_della_stella})
		if effetti["disco"].is_empty() or k * fuori > float(effetti["disco"].get("del_tocco", INF)):
			var dall_arrivo: float = g["eta"] - DisegniDelTocco.RACCOLTA - DisegniDelTocco.CADUTA * DisegniDelTocco.ARRIVO
			effetti["disco"] = {"mossa": MotiDegliEventi.Mossa.URTO, "forza": k * fuori,
				"numeri": Vector4(a, dall_arrivo, SCOSSA_DEL_GAS * fuori, 1.7),
				"tinta": ColoriDegliOggetti.CODA_DELLA_SCIA, "angolo": a, "largo": 0.6, "trema": 0.0, "del_tocco": k * fuori}
	if t.gonfiore > 0.0:
		luci.append({"tinta": C_ROSSO, "dove": centro_della_stella, "r": 230.0 * scala, "a": 0.45})
	elif t.calore > 0.0:
		luci.append({"tinta": ColoriDegliOggetti.CALORE_DEL_DITO[0], "dove": centro_dell_arco,
			"r": (90.0 + 11.0 * t.calore) * scala, "a": 0.55 * t.calore / Tocco.BLOCCHI_DEL_CALORE})
	if not scia.is_empty():
		luci.append({"tinta": ColoriDegliOggetti.CALORE_DEL_DITO[1], "r": 95.0 * scala, "a": 0.85 * maxf(0.0, 1.0 - scia[-1]["eta"] * 2.5),
			"dove": centro_della_stella + Vector2.from_angle(scia[-1]["a"]) * raggio_della_stella * 0.92})
	for luce: Dictionary in luci:
		luce["a"] *= fuori
		if luce["a"] > 0.01:
			effetti["luci"].append(luce)
	effetti["luci"].sort_custom(func(x, y): return x["a"] > y["a"])


## Dove sta la stella nelle misure dei disegni, per DisegniDelTocco.
func _stella(p: PittoreDegliEventi) -> Dictionary:
	return {"centro": p.dai_disegni(centro_della_stella), "raggio": raggio_della_stella / p.scala,
		"dentro": eventi_a_schermo.quanto_dentro, "piano": Vector2(PittoreDegliEventi.SCHIACCIATO, PittoreDegliEventi.INCLINATO)
		if p.disco_dei_pianeti == Vector2.ZERO else Vector2(DiscoNellaScena.SCHIACCIATO, 0.0)}


# ---------- il disegno ----------

func _draw() -> void:
	if not _attivo():
		return
	var p := _pittore
	eventi_a_schermo.prepara_alla_stella(p)
	if partita.albero.livello("tocco_calore") > 0:
		_disegna_la_stella_calda(p)
	_disegna_il_gas(p, false)
	p.manda(self)
	if partita.albero.livello("tocco_calore") > 0:
		_disegna_il_calore()
		_disegna_troppo_calore()


func _disegna_dietro() -> void:
	if not _attivo():
		return
	eventi_a_schermo.prepara_alla_stella(_pittore_dietro)
	_disegna_il_gas(_pittore_dietro, true)
	_pittore_dietro.manda(_fondale)


## Il gas si raccoglie sotto il dito, gira sul piano del disco e cade sulla stella (R-COS-2157). Mentre il dito lo
## porta, la nube che si raccoglie lo segue. Con Animazioni ridotte si accende solo il bordo della stella.
func _disegna_il_gas(p: PittoreDegliEventi, dietro: bool) -> void:
	var stella := _stella(p)
	for g in gas_in_volo:
		if not _ridotte():
			var tocco := g.duplicate()
			tocco["da"] = p.dai_disegni(g["da"])
			DisegniDelTocco.gas(p, tocco, stella, dietro)
		elif not dietro:
			var a: float = (g["da"] - centro_della_stella).angle()
			draw_arc(centro_della_stella, raggio_della_stella, a - 0.25, a + 0.25, 16, C_GAS, SPESSORE_DELL_ARCO * 0.5, true)


## Il calore sulla stella: la luce tra gli strati, che sale dal cuore verso fuori, l'onda del respiro e la scia calda
## sotto il dito. Con la stella gonfia la luce e rossa, e si spegne con l'attesa.
func _disegna_la_stella_calda(p: PittoreDegliEventi) -> void:
	var t := partita.tocco
	if t.calore > 0.0 or t.gonfiore > 0.0:
		var anelli := eventi_a_schermo.anelli(p)
		if t.gonfiore > 0.0:
			DisegniDelTocco.fessure(p, anelli, t.gonfiore / Tocco.ATTESA_DEL_ROSSO, C_ROSSO, 0.8)
		else:
			var quanto := t.calore / float(Tocco.barra(partita.albero)["giallo"])
			DisegniDelTocco.fessure(p, anelli, quanto, ColoriDegliOggetti.CALORE_DEL_DITO[0], 0.35 + 0.3 * clampf(quanto - 1.0, 0.0, 1.0))
		if _respira_adesso():
			DisegniDelTocco.respiro(p, _dal_respiro, anelli, _stella(p))
	var stella := _stella(p)
	for g in _giri_di_prima:
		DisegniDelTocco.giro(p, stella, g["da"], g["radianti"], g["eta"], g["chiuso"], not _ridotte())
	if _si_gira():
		DisegniDelTocco.strada_del_giro(p, stella)
		DisegniDelTocco.giro(p, stella, _angolo_del_dito - t.angolo, t.angolo)
	DisegniDelTocco.scia(p, scia, stella)


## Dove sta la scritta del bonus, per un arco che finisce in "fine", con la barra in basso che comincia a "fondo":
## accanto all'estremo; se li finirebbe sotto la barra (R-GEN-485), sopra, e a destra dell'estremo per non coprire i blocchi.
static func posto_della_scritta(fine: Vector2, fondo: float) -> Vector2:
	var accanto := fine + Vector2(14.0, 8.0)
	if accanto.y + STACCO_DALLA_BARRA <= fondo:
		return accanto
	return Vector2(fine.x, minf(fine.y - SPESSORE_DELL_ARCO, fondo - STACCO_DALLA_BARRA))


## Il posto del bonus del calore per un arco che finisce in "fine": sopra la barra in basso di adesso.
func posto_del_bonus(fine: Vector2) -> Vector2:
	return posto_della_scritta(fine, minf(fondo, get_viewport_rect().size.y - Barra.ALTEZZA - position.y))


## Il calore del nucleo, un arco di blocchi appena fuori dal cuore nelle due viste (R-COS-2256, R-COS-2162). Ogni blocco ha il colore della sua zona, spento da vuoto (R-COS-2142); accanto il bonus di
## adesso ("+8%"). Con la stella gonfia i blocchi sono rossi e si svuotano fino alla fine dell'attesa, con "Gonfia".
func _disegna_il_calore() -> void:
	var raggio := raggio_dell_arco
	if raggio <= 0.0:
		return
	var t := partita.tocco
	var gonfia := t.gonfiore > 0.0
	var centro := centro_dell_arco
	# Con la scala grande lo schermo e piu stretto: l'arco si accorcia, perche la scritta del bonus ci stia accanto.
	var lunghezza := minf(lunghezza_dell_arco, get_viewport_rect().size.x - 180.0)
	var ampiezza := minf(lunghezza / raggio, PI)
	var da := -PI / 2.0 - ampiezza / 2.0
	var a := da + ampiezza
	var b := Tocco.barra(partita.albero)
	var blocchi := int(Tocco.BLOCCHI_DEL_CALORE)
	var pieni := t.gonfiore / Tocco.ATTESA_DEL_ROSSO * blocchi if gonfia else t.calore
	var passo := ampiezza / blocchi
	var stacco := STACCO_TRA_I_BLOCCHI / raggio
	# In punti di questo nodo, non nelle misure dei disegni.
	_pittore.origine = Vector2.ZERO
	_pittore.scala = 1.0
	for i in blocchi:
		var colore := C_GIALLO if i < float(b["giallo"]) else (C_VERDE if i < float(b["cima"]) else C_ROSSO)
		if gonfia:
			colore = C_ROSSO
		var inizio := da + passo * i + stacco / 2.0
		var largo := passo - stacco
		DisegniDelTocco.blocco(_pittore, centro, raggio, inizio, inizio + largo, SPESSORE_DELL_ARCO / 2.0,
			colore.lerp(C_VUOTO, SPENTO_DEL_BLOCCO))
		var quanto := clampf(pieni - i, 0.0, 1.0)
		# Il giro che si sta facendo: quanto riempira, chiaro sopra il vuoto.
		var col_giro := clampf(pieni + t.parte_del_giro() * float(b["swipe"]) - i, 0.0, 1.0)
		if not gonfia and col_giro > quanto + 0.04:
			DisegniDelTocco.blocco(_pittore, centro, raggio, inizio, inizio + largo * col_giro, SPESSORE_DELL_ARCO / 2.0,
				colore.lerp(ColoriDegliOggetti.CALORE_DEL_DITO[1], 0.6))
		if quanto > 0.04:
			DisegniDelTocco.blocco(_pittore, centro, raggio, inizio, inizio + largo * quanto,
				SPESSORE_DELL_ARCO / 2.0 + 2.0, colore)
	_pittore.manda(self)
	# A freddo il bonus non c'e, e non si scrive.
	var bonus := roundi((t.fattore_del_calore(partita.albero) - 1.0) * 100.0)
	if bonus <= 0 and not gonfia:
		return
	var scritta := "Gonfia" if gonfia else "+%d%%" % bonus
	var font := get_theme_default_font()
	# Grande nella vista stella, piccola negli strati, dove sta tra i bottoni e la barra.
	var grande := roundi(lerpf(Stile.CARATTERE_DELLE_SCORTE, Stile.CARATTERE_PICCOLO, eventi_a_schermo.quanto_dentro))
	# Bianca, e verde a bonus pieno: rossa sulla stella rossa non si leggerebbe.
	var colore_del_bonus := Stile.C_INCHIOSTRO
	if not gonfia and t.calore >= float(b["giallo"]):
		colore_del_bonus = C_VERDE.lerp(Color.WHITE, 0.4)
	var dove := posto_del_bonus(centro + Vector2.from_angle(a) * raggio)
	draw_string_outline(font, dove, scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, grande, 8, Stile.C_OMBRA)
	draw_string(font, dove, scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, grande, colore_del_bonus)
