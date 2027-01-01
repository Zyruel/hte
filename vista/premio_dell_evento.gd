class_name PremioDellEvento
extends Control
## Che cosa ha dato un evento preso, sopra la Run e la barra: la figura della voce, con una scia di grani, vola dal punto
## toccato alla voce della barra in basso dove la cosa sta (Album o Tavola), e sopra la voce sale un riquadro con il suo nome e, se e nuova,
## "nuova!" (R-COS-2401). L'idrogeno del Grumo sale sopra la barra, con il suo tassello (R-COS-2237).
## Non riceve il tocco. Si ridisegna solo mentre c'e un premio a schermo (R-GEN-320).

## I secondi di un premio, e quando la figura arriva e il riquadro compare, in parti di quei secondi.
const DURATA := 2.1
const GRANI_DELLA_SCIA := 70
## La figura che vola, il lampo da cui parte, e quanto la sua strada curva di lato.
const FIGURA := 88.0
const LAMPO := 112.0
const CURVA_DEL_VOLO := 90.0
const VOLO := 0.42
## Il Grumo: la scritta dell'idrogeno comincia quando il gas e gia in viaggio, e dura questi secondi.
const ATTESA_DELL_IDROGENO := 1.15
const DURATA_DELL_IDROGENO := 2.0
## Il riquadro sopra la voce, in pixel: quanto sta sopra il centro della voce, quanto sale, il margine attorno alle
## scritte, il taglio degli angoli e lo spazio tra due riquadri uno sopra l'altro.
const SOPRA_LA_VOCE := 96.0
const SALITA := 16.0
const MARGINE := 18.0
const TAGLIO := 14.0
const SPAZIO_TRA_I_RIQUADRI := 8.0
## Sotto i riquadri, nella vista stella, un rettangolo scuro sopra la barra in basso copre le scritte che stanno li: le
## sue misure in quelle dei disegni, meta di quelle di uno schermo largo 360.
const OMBRA_SOTTO_IL_PREMIO := Vector2(180, 46)
const LARGHEZZA_DEI_DISEGNI := 360.0
const LARGHEZZA_DELLE_SCRITTE := 600.0

var partita: Partita
var eventi: EventiASchermo
var barra: Barra
## I premi a schermo: {"eta", "da" il punto toccato, "voce" della barra, "righe", "colore", "idrogeno"}.
var _premi: Array = []
var _figure := FigureDelleVoci.new()


func _init(la_partita: Partita, gli_eventi: EventiASchermo, la_barra: Barra) -> void:
	partita = la_partita
	eventi = gli_eventi
	barra = la_barra
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	add_child(_figure)
	theme = Stile.tema()
	partita.evento_preso.connect(_mostra)


func _process(delta: float) -> void:
	if _premi.is_empty():
		return
	for premio in _premi:
		premio["eta"] += delta
	for premio in _premi:
		if premio["eta"] >= _durata(premio) and premio.has("figura"):
			premio["figura"].queue_free()
	_premi = _premi.filter(func(q): return q["eta"] < _durata(q))
	if _premi.is_empty():
		_figure.butta()
	# Fuori dalla Run il premio non si vede: sta sopra le altre schermate.
	visible = eventi.is_visible_in_tree()
	queue_redraw()


func _durata(premio: Dictionary) -> float:
	return ATTESA_DELL_IDROGENO + DURATA_DELL_IDROGENO if premio.has("idrogeno") else DURATA


func _mostra(esito: Dictionary) -> void:
	var nome: String = esito["evento"]
	var da := eventi.get_global_position() + eventi.punto_del_premio(nome)
	var colore := _colore(nome)
	if esito.has("idrogeno"):
		# Come nella striscia degli elementi: il numero di protoni, poi quanto (R-COS-786).
		_premi.append({"eta": 0.0, "idrogeno": "%s +%s" % [Nomi.numero("idrogeno"), esito["idrogeno"].testo()]})
	for quale: Dictionary in _riquadri(esito):
		quale.merge({"eta": 0.0, "da": da, "colore": colore})
		if quale.has("figura_di"):
			var figura := _figure.figura("premio " + quale["figura_di"], FormeDelleVoci.della_voce(quale["figura_di"]),
				Vector2.ONE * FIGURA)
			figura.size = figura.custom_minimum_size
			# Si vede solo mentre vola (_disegna_il_volo).
			figura.visible = false
			add_child(figura)
			quale["figura"] = figura
		_premi.append(quale)
	queue_redraw()


## I riquadri di un esito: {"voce" della barra, "righe" [nome, seconda riga o ""], "nuova"}.
func _riquadri(esito: Dictionary) -> Array:
	var nome: String = esito["evento"]
	var riquadri: Array = []
	for voce: String in esito["voci"]:
		var nuova := partita.album.copie_di(voce) == 1
		# La voce dell'evento presa di nuovo non e una cosa nuova da dire.
		if voce == nome and not nuova:
			continue
		riquadri.append({"voce": "Tavola" if voce.begins_with("Elementi:") else "Album",
			"righe": [_nome_della_voce(voce), "nuova!" if nuova else ""], "nuova": nuova})
		if not voce.begins_with("Elementi:"):
			riquadri[-1]["figura_di"] = voce
	var frammenti := {}
	for e in esito["frammenti"]:
		frammenti[e] = frammenti.get(e, 0) + 1
	for e in frammenti:
		riquadri.append({"voce": "Tavola", "nuova": false,
			"righe": ["%s +%d %s" % [Nomi.numero(e), frammenti[e], "copia" if frammenti[e] == 1 else "copie"], ""]})
	if riquadri.is_empty() and not esito.has("idrogeno"):
		riquadri.append({"voce": "Album", "righe": [Nomi.voce(nome), ""], "nuova": false})
	# La polvere della Collisione e gli achievement dei tocchi stanno nella seconda riga del primo riquadro.
	var altro: Array = []
	if esito.has("polvere"):
		altro.append("Polvere +%s" % SchedaDelleZone.numero(esito["polvere"]))
	for a in esito.get("achievement", []):
		altro.append("★ %d tocchi: %s" % [partita.achievement.tocchi.get(nome, 0), premio_breve(a)])
	if not altro.is_empty():
		if riquadri.is_empty():
			riquadri.append({"voce": "Album", "righe": [Nomi.voce(nome), ""], "nuova": false})
		var righe: Array = riquadri[0]["righe"]
		if righe[1] != "":
			altro.push_front(righe[1])
		righe[1] = "\n".join(altro)
	return riquadri


## Il premio di un achievement degli eventi, in breve: il bonus per sempre (R-GEN-549).
static func premio_breve(a: Dictionary) -> String:
	var cosa := BonusDegliEventi.cosa_della_voce(a["evento"])
	var breve: String = {BonusDegliEventi.ACCRESCIMENTO: "accrescimento", BonusDegliEventi.FRAMMENTI: "frammenti",
		BonusDegliEventi.FUSIONE_ELIO: Nomi.generatore_breve(2)}.get(cosa, "")
	return "+%d%% %s" % [roundi(BonusDegliEventi.VALORE * 100.0), breve]


static func _nome_della_voce(voce: String) -> String:
	if voce.begins_with("Elementi:"):
		return Nomi.elemento(voce.trim_prefix("Elementi:"))
	return Nomi.voce(voce)


static func _colore(nome: String) -> Color:
	return {MotiDegliEventi.GRUMO: ColoriDegliOggetti.GAS_DEL_GRUMO[3],
		MotiDegliEventi.BERILLIO: ColoriDegliOggetti.NUCLEO_NELL_EVENTO,
		MotiDegliEventi.RAGGIO: ColoriDegliOggetti.RAGGIO_DELL_EVENTO,
		MotiDegliEventi.BRILLAMENTO: ColoriDegliOggetti.BRILLAMENTO_DI_NANA_ROSSA,
		MotiDegliEventi.LAMPO: ColoriDegliOggetti.LAMPO_GAMMA,
		MotiDegliEventi.GALASSIA: ColoriDegliOggetti.STELLE_DELLA_NANA_IN_ARRIVO,
		MotiDegliEventi.COLLISIONE: ColoriDegliOggetti.POLVERE_ILLUMINATA,
		MotiDegliEventi.SCIAME: ColoriDegliOggetti.CODA_DELLA_SCIA,
		MotiDegliEventi.SCONTRO: ColoriDegliOggetti.GAS_DELL_AMMASSO}.get(nome, Stile.C_ACCENTO)


# ---------- il disegno ----------

func _draw() -> void:
	var qui := get_global_position()
	# Per ogni voce, dove comincia l'ultimo riquadro disegnato: il seguente gli sta sopra.
	var cime := {}
	var ombra := ombra_sotto_il_premio()
	if ombra.size.y > 0.0:
		draw_rect(ombra, Color(Stile.C_OMBRA, _forza_dell_ombra()))
	for premio: Dictionary in _premi:
		if premio.has("idrogeno"):
			_disegna_l_idrogeno(premio)
			continue
		var voce := barra.centro_della_voce(premio["voce"])
		# Senza la voce nella barra il riquadro sale dal punto toccato, senza schegge.
		var meta: Vector2 = voce - qui if voce.is_finite() else premio["da"] - qui
		if voce.is_finite():
			_disegna_il_volo(premio, premio["da"] - qui, meta)
		if _forza(premio) <= 0.0:
			continue
		var posto := riquadro_di(premio, meta, cime.get(premio["voce"], INF))
		cime[premio["voce"]] = posto.position.y
		_disegna_il_riquadro(premio, posto)


## Dove sta il premio mentre vola, con "e" da 0 a 1: scende dal punto toccato alla voce della barra, con una curva.
static func sulla_strada(da: Vector2, meta: Vector2, e: float) -> Vector2:
	return da.lerp(meta, e) + Vector2(CURVA_DEL_VOLO * sin(e * PI), 0.0)


## La scia di grani dietro il premio che vola, e il lampo nel punto toccato.
func _disegna_il_volo(premio: Dictionary, da: Vector2, meta: Vector2) -> void:
	var p: float = premio["eta"] / DURATA
	var colore: Color = premio["colore"]
	LuciECorpi.raggi(self, da, LAMPO, LuciECorpi.tra(p, 0.0, 0.2), LuciECorpi.LUCE_CALDA, colore, 30)
	var figura: TextureRect = premio.get("figura")
	if figura != null:
		var e := smoothstep(0.0, 1.0, p / VOLO)
		figura.visible = p < VOLO
		figura.scale = Vector2.ONE * lerpf(1.0, 0.6, e)
		figura.position = sulla_strada(da, meta, e) - figura.size * figura.scale / 2.0
	var punti := PackedVector2Array()
	var colori := PackedColorArray()
	var trama := PackedVector2Array()
	for i in GRANI_DELLA_SCIA:
		var q := p / VOLO - i * 0.006
		if q <= 0.0 or q >= 1.0:
			continue
		var sparso := Vector2(PezziDelFondale.caso(i) - 0.5, PezziDelFondale.caso(i + 50) - 0.5) * (6.0 + i * 0.25)
		VeliDiGas.aggiungi_un_grano(sulla_strada(da, meta, smoothstep(0.0, 1.0, q)) + sparso,
			5.0 * (1.0 - float(i) / GRANI_DELLA_SCIA) + 1.0, Color(colore.lightened(0.3 if i % 3 else 0.7), 0.9),
			punti, colori, trama)
	if not punti.is_empty():
		VeliDiGas.manda(self, punti, colori, trama)


## Quanto si vede il riquadro di un premio adesso.
func _forza(premio: Dictionary) -> float:
	var p: float = premio["eta"] / DURATA
	return smoothstep(0.38, 0.46, p) * (1.0 - smoothstep(0.86, 1.0, p))


func _forza_dell_ombra() -> float:
	var forza := 0.0
	for premio: Dictionary in _premi:
		if not premio.has("idrogeno"):
			forza = maxf(forza, _forza(premio))
	return forza


## Il rettangolo scuro sopra la barra in basso, nella vista stella con un riquadro a schermo; senza, e vuoto.
func ombra_sotto_il_premio() -> Rect2:
	if _forza_dell_ombra() <= 0.0 or eventi.quanto_dentro >= EventiASchermo.META_DELLA_CORSA and eventi.stella_in_3d:
		return Rect2()
	var misura := OMBRA_SOTTO_IL_PREMIO * size.x / LARGHEZZA_DEI_DISEGNI
	var fondo := barra.get_global_position().y - get_global_position().y
	return Rect2((size.x - misura.x) / 2.0, fondo - misura.y, misura.x, misura.y)


## Il posto del riquadro di un premio sopra "voce": mai oltre i bordi ai lati, e sopra "cima", dove comincia il riquadro
## di prima sulla stessa voce.
func riquadro_di(premio: Dictionary, voce: Vector2, cima: float) -> Rect2:
	var righe: Array = premio["righe"]
	var sopra := _componi(righe[0], Stile.CARATTERE_TESTO)
	var largo: float = _larga(sopra)
	var alto: float = sopra["paragrafo"].get_size().y
	if righe[1] != "":
		var sotto := _componi(righe[1], Stile.CARATTERE_PICCOLO)
		largo = maxf(largo, _larga(sotto))
		alto += sotto["paragrafo"].get_size().y
	var meta := largo / 2.0 + MARGINE
	var x := clampf(voce.x, meta, maxf(meta, size.x - meta))
	var y := voce.y - SOPRA_LA_VOCE - SALITA * smoothstep(0.4, 0.7, premio["eta"] / DURATA) - alto / 2.0
	y = minf(y - MARGINE / 2.0, cima - SPAZIO_TRA_I_RIQUADRI - alto - MARGINE)
	return Rect2(x - meta, y, meta * 2.0, alto + MARGINE)


func _disegna_il_riquadro(premio: Dictionary, r: Rect2) -> void:
	var a := _forza(premio)
	var righe: Array = premio["righe"]
	var sopra := _componi(righe[0], Stile.CARATTERE_TESTO)
	var sotto: Dictionary = _componi(righe[1], Stile.CARATTERE_PICCOLO) if righe[1] != "" else {}
	var x := r.get_center().x
	var y := r.position.y + MARGINE / 2.0
	_disegna_il_pannello(r, a)
	_scrivi(sopra, Vector2(x, y), Color(Stile.C_NOTTE, a))
	if not sotto.is_empty():
		_scrivi(sotto, Vector2(x, y + sopra["paragrafo"].get_size().y), Color(Stile.C_NOTTE.lightened(0.2), a))


## La lastra del riquadro: avorio, con gli angoli tagliati.
func _disegna_il_pannello(r: Rect2, a: float) -> void:
	draw_colored_polygon(StileDiPietra.ottagono(r, TAGLIO), Color(Stile.C_INCHIOSTRO, a))


func _disegna_l_idrogeno(premio: Dictionary) -> void:
	var p: float = (premio["eta"] - ATTESA_DELL_IDROGENO) / DURATA_DELL_IDROGENO
	var a := smoothstep(0.0, 0.12, p) * (1.0 - smoothstep(0.8, 1.0, p))
	if a <= 0.0:
		return
	var scena := eventi.get_global_position() - get_global_position()
	var y := scena.y + minf(eventi.size.y, eventi.fondo_delle_scritte) - 90.0 - 28.0 * smoothstep(0.0, 0.6, p)
	var scritte := _componi(premio["idrogeno"], Stile.CARATTERE_TESTO)
	var colore := Color(Stile.C_INCHIOSTRO, a)
	TestoConTasselli.disegna(self, scritte["paragrafo"], scritte["tasselli"],
		Vector2(scena.x + eventi.size.x / 2.0 - LARGHEZZA_DELLE_SCRITTE / 2.0, y), colore, get_theme_default_font(),
		Stile.CARATTERE_TESTO, 8, Color(Stile.C_OMBRA, a))


func _componi(testo: String, dimensione: int) -> Dictionary:
	var paragrafo := TextParagraph.new()
	var tasselli := TestoConTasselli.componi(paragrafo, testo, get_theme_default_font(), dimensione,
		TestoConTasselli.Modo.A_CAPO, HORIZONTAL_ALIGNMENT_CENTER)
	paragrafo.width = LARGHEZZA_DELLE_SCRITTE
	return {"paragrafo": paragrafo, "tasselli": tasselli, "dimensione": dimensione}


static func _larga(scritte: Dictionary) -> float:
	var paragrafo: TextParagraph = scritte["paragrafo"]
	var larga := 0.0
	for i in paragrafo.get_line_count():
		larga = maxf(larga, paragrafo.get_line_width(i))
	return larga


## "dove" e il mezzo del bordo di sopra.
func _scrivi(scritte: Dictionary, dove: Vector2, colore: Color) -> void:
	TestoConTasselli.disegna(self, scritte["paragrafo"], scritte["tasselli"],
		dove - Vector2(LARGHEZZA_DELLE_SCRITTE / 2.0, 0.0), colore, get_theme_default_font(), scritte["dimensione"])
