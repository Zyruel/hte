class_name SchermataRagnatela
extends Schermata
## La Ragnatela, la schermata della mappa del capitolo 7 nella barra, accanto alla Run (scelta di design della sessione
## 9b-12, "Un posto del gioco"). E la mappa a tutto schermo (R-COS-2085): in alto quanti filamenti sono accesi e quanto
## e scorso nell'ultimo reset, in mezzo la mappa (mappa_della_ragnatela.gd) su un fondo di materia a facce, in basso una
## fascia di roccia che parla di cio che si e toccato (R-COS-2087, R-COS-2088), senza finestre. Il filamento si tocca
## quando si vuole e vale dal prossimo reset ("Scelta con calma", R-COS-478). Legge la logica (ragnatela.gd,
## capitolo_7.gd) e non rifa i conti (R-GEN-327). Le funzioni "testa" e "fascia_di" mettono in parole cio che la
## schermata mostra: le prove le leggono senza finestra.

## Il testo della Ragnatela dopo la decade 11 (R-COS-1860, proposta di Claude, scelta di design del 2026-12-19, prompt 117):
## i filamenti sono fermi, ma i nodi accesi continuano a cadere (R-COS-1837).
const TESTO_A_MAPPA_FERMA := "I filamenti sono fermi dalla decade 11: le galassie fuori dal nostro gruppo sono uscite dall'orizzonte, e non c'è più un filamento da toccare. I nodi già accesi continuano a cadere gli uni sugli altri a ogni reset. Restano il nostro gruppo e le voci nell'album."

## Il nodo toccato, di cui parla la fascia; "" e il filamento scelto.
var nodo_scelto := ""
var _mappa: MappaDellaRagnatela
var _filamenti_accesi := Label.new()
var _finale := Label.new()
var _flusso := Label.new()
var _fascia: FasciaDiRoccia
## Cio che e disegnato: la mappa e la fascia si rifanno solo quando cambiano.
var _disegnata := ""
var _scritta := ""


func costruisci() -> void:
	# Come Futuro, la Ragnatela non ha il titolo delle altre schermate: la testa e la sua, e la mappa riempie lo schermo.
	titolo.get_parent().visible = false
	add_theme_stylebox_override("panel", Stile.cielo(Stile.C_SOPRA_LA_STRADA))
	var fondo := FondoDiMateria.new()
	add_child(fondo)
	move_child(fondo, 0)
	var colonna: VBoxContainer = _scorri.get_parent()
	colonna.add_theme_constant_override("separation", 0)
	corpo.add_theme_constant_override("separation", 0)
	corpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	corpo.add_child(_costruisci_la_testa())
	_mappa = MappaDellaRagnatela.new(partita)
	_mappa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mappa.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mappa.filamento_toccato.connect(func(i: int):
		nodo_scelto = ""
		# Dalla decade 11 i filamenti sono fermi e non c'e piu la scelta del filamento (R-COS-1837).
		if not partita.finale.mappa_ferma():
			partita.ragnatela.tocca(i)
		aggiorna())
	_mappa.nodo_toccato.connect(scegli_il_nodo)
	corpo.add_child(_mappa)
	_fascia = FasciaDiRoccia.new(Stile.C_FASCIA_DELLA_RAGNATELA, 21)
	corpo.add_child(_fascia)


func _costruisci_la_testa() -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", Stile.MARGINE_DELLA_TESTA_DEL_FUTURO)
	m.add_theme_constant_override("margin_right", Stile.MARGINE_DELLA_TESTA_DEL_FUTURO)
	m.add_theme_constant_override("margin_top", Stile.MARGINE_SOPRA_LA_TESTA_DEL_FUTURO)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_FILA_DEL_FUTURO)
	m.add_child(riga)
	var sinistra := VBoxContainer.new()
	sinistra.add_theme_constant_override("separation", 0)
	sinistra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_filamenti_accesi.theme_type_variation = "Titolo"
	# Chiaro e non arancio: l'arancio qui dice il filamento scelto, e nel gioco che cosa si compra.
	_filamenti_accesi.add_theme_color_override("font_color", Stile.C_INCHIOSTRO)
	_filamenti_accesi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sinistra.add_child(_filamenti_accesi)
	_finale.add_theme_color_override("font_color", Stile.C_RIGA_DELLA_FINE)
	_finale.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sinistra.add_child(_finale)
	riga.add_child(sinistra)
	var destra := VBoxContainer.new()
	destra.add_theme_constant_override("separation", 0)
	_flusso.add_theme_font_override("font", Stile.carattere_dei_numeri())
	_flusso.add_theme_font_size_override("font_size", Stile.CARATTERE_TITOLO)
	_flusso.add_theme_color_override("font_color", Stile.C_GUADAGNO)
	_flusso.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	destra.add_child(_flusso)
	var nome := Label.new()
	nome.text = "masse solari\nnell'ultimo reset"
	nome.theme_type_variation = "TestoPiccolo"
	nome.add_theme_color_override("font_color", Stile.C_RIGA_DELLA_FINE)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	destra.add_child(nome)
	riga.add_child(destra)
	return m


## Il nodo toccato: la fascia parla di lui (R-COS-2087).
func scegli_il_nodo(nodo: String) -> void:
	nodo_scelto = nodo
	aggiorna()


## Il gesto indietro (R-GEN-354): dal nodo si torna al filamento.
func indietro() -> bool:
	if nodo_scelto == "":
		return false
	nodo_scelto = ""
	aggiorna()
	return true


## Alla riapertura dalla barra la fascia parla del filamento.
func torna_in_cima() -> void:
	super()
	nodo_scelto = ""
	aggiorna()


func aggiorna() -> void:
	var t := testa(partita)
	_filamenti_accesi.text = t["filamenti"]
	_finale.text = t["finale"]
	_finale.visible = t["finale"] != ""
	_flusso.text = t["flusso"]
	# Il numero va via con la sua etichetta.
	(_flusso.get_parent() as Control).visible = t["flusso"] != ""
	var impronta := JSON.stringify(partita.ragnatela.a_dizionario()) + nodo_scelto
	if impronta != _disegnata:
		_disegnata = impronta
		_mappa.nodo_scelto = nodo_scelto
		_mappa.queue_redraw()
	var parole := fascia_di(partita, nodo_scelto)
	var scritta := JSON.stringify(parole)
	if scritta != _scritta:
		_scritta = scritta
		_riempi_la_fascia(parole)


# ---------- cio che si mostra ----------

## La testa: {"filamenti", "finale", "flusso"}. Dalla decade 11 non parla piu del finale ne del flusso, che e fermo.
static func testa(p: Partita) -> Dictionary:
	var r := p.ragnatela
	var finale := "Con tutti e cinque si apre il finale"
	if r.laniakea:
		finale = "È il nostro bacino: il finale è in Futuro"
	var flusso := _masse(r.ultimo_flusso)
	if p.finale.mappa_ferma():
		finale = ""
		flusso = ""
	var accesi := r.filamenti_accesi.size()
	return {"filamenti": "%d filament%s su %d" % [accesi, "o acceso" if accesi == 1 else "i accesi",
		Ragnatela.FILAMENTI.size()], "finale": finale, "flusso": flusso}


## La fascia in basso: {"titolo", "sotto", "flussi": [[massa, "a chi"], ...] o [], "barra": quota o -1, "sinistra",
## "destra", "righe": [testo, ...]}. "nodo" e il nodo toccato, o "" per il filamento scelto.
static func fascia_di(p: Partita, nodo: String) -> Dictionary:
	var r := p.ragnatela
	var f := {"titolo": "", "sotto": "", "flussi": [], "barra": -1.0, "sinistra": "", "destra": "", "righe": []}
	if nodo != "":
		return _fascia_del_nodo(f, p, nodo)
	if p.finale.mappa_ferma():
		f["righe"] = [TESTO_A_MAPPA_FERMA]
		return f
	var i := r.filamento_scelto
	# La parte del filamento scelto, che Flusso guidato alza oltre la meta (R-COS-478).
	var quota := Ragnatela.quota_del_filamento(Capitolo7.livelli_dei_nodi(p))
	var cento := roundi(quota * 100.0)
	# "l'80%", "l'11%": davanti a otto e undici l'articolo si apostrofa.
	var articolo := "l'" if str(cento).begins_with("8") or cento == 11 else "il "
	var parte := "metà" if is_equal_approx(quota, Ragnatela.QUOTA_SCELTA) else "%s%d%%" % [articolo, cento]
	if i < 0:
		f["titolo"] = "Nessun filamento scelto"
		f["sotto"] = "Tocca un filamento: dal prossimo reset porta %s del flusso, e gli altri quattro si dividono il resto. Finché non ne tocchi uno, le parti sono uguali." % parte
		return f
	var a: String = Ragnatela.FILAMENTI[i][0]
	var b: String = Ragnatela.FILAMENTI[i][1]
	f["titolo"] = "Tra %s e %s" % [_nome_corto(a).to_lower(), _nome_corto(b).to_lower()]
	f["sotto"] = "Porta %s di ciò che scorre a ogni reset" % parte
	if i < r.ultimi_flussi_dei_filamenti.size():
		var flusso: Dictionary = r.ultimi_flussi_dei_filamenti[i]
		f["flussi"] = [["+" + _masse(float(flusso.get(a, 0.0))), _verso(a)],
			["+" + _masse(float(flusso.get(b, 0.0))), _verso(b)]]
	# Di che cosa e fatto il flusso (R-COS-436, R-COS-2088): i dati di F-COS-183, a parole.
	f["righe"] = ["Quasi tutta materia oscura, con il gas a circa dieci volte le stelle, che sono la parte piccola."]
	return f


static func _fascia_del_nodo(f: Dictionary, p: Partita, nodo: String) -> Dictionary:
	var r := p.ragnatela
	var livelli := Capitolo7.livelli_dei_nodi(p)
	var soglie := Ragnatela.soglie_dei_nodi(livelli)
	var massa: float = r.massa_dei_nodi[nodo]
	var acceso: bool = nodo in r.nodi_accesi
	var ammasso := r.e_un_ammasso(nodo, livelli)
	var stato := "un ammasso" if ammasso else ("un gruppo" if acceso else "spento")
	f["titolo"] = "%s, %s" % [Ragnatela.NOMI_DEI_NODI[nodo], stato]
	# Con una soglia davanti: quale, la barra, e sotto quanta massa e arrivata e quanta manca. Senza, la massa arrivata.
	var soglia := 0.0
	if not acceso:
		soglia = float(soglie[0])
		f["sotto"] = "Si accende a %s masse solari." % _masse(soglia)
	elif nodo != "casa" and not ammasso:
		soglia = float(soglie[1])
		f["sotto"] = "Diventa un ammasso a %s masse solari." % _masse(soglia)
	else:
		f["sotto"] = "%s masse solari arrivate." % _masse(massa)
	if soglia > 0.0:
		f["barra"] = clampf(massa / soglia, 0.0, 1.0)
		f["sinistra"] = "%s arrivate" % _masse(massa)
		f["destra"] = "ne mancano %s" % _masse(maxf(0.0, soglia - massa))
	var righe := []
	var dischi: int = r.dischi_dei_nodi[nodo]
	if nodo == "casa":
		righe.append("Galassie a disco arrivate qui: %d; al banco ne restano %d per la galassia ellittica." % [dischi,
			r.dischi_di_casa_disponibili()])
		righe.append("Il nodo di casa resta un gruppo, il nostro: non diventa un ammasso, e non attira massa da fuori la mappa.")
	else:
		righe.append("Galassie a disco arrivate qui: %d. Restano nel nodo: al banco vanno solo quelle di casa." % dischi)
		var da_fuori := float(r.ultima_massa_da_fuori.get(nodo, 0.0))
		if da_fuori > 0.0:
			righe.append("Nell'ultimo reset ha attirato %s masse solari da fuori la mappa, come un alone che cresce." % _masse(da_fuori))
	if ammasso:
		righe.append("Il suo gas si è scaldato e brilla in raggi X, e tiene gli elementi pesanti usciti dalle galassie. Una galassia a disco che arriva qui perde il suo gas.")
	f["righe"] = righe
	return f


static func _masse(x: float) -> String:
	return NumeroGrande.da(x).testo()


## Il nome di un nodo senza "Nodo": "Casa", "Vicino", "Lontano", "Convergenza".
static func _nome_corto(nodo: String) -> String:
	return String(Ragnatela.NOMI_DEI_NODI[nodo]).trim_prefix("Nodo di ").trim_prefix("Nodo ").capitalize()


static func _verso(nodo: String) -> String:
	return {"casa": "a casa", "vicino": "al vicino", "lontano": "al lontano", "convergenza": "alla convergenza"}[nodo]


# ---------- il disegno ----------

func _riempi_la_fascia(parole: Dictionary) -> void:
	var dentro := _fascia.dentro
	Stile.svuota(dentro)
	if parole["titolo"] != "":
		var titolo_ := Stile.testo(parole["titolo"], "Titolo")
		titolo_.add_theme_color_override("font_color", Stile.C_INCHIOSTRO)
		dentro.add_child(titolo_)
	if parole["sotto"] != "":
		dentro.add_child(Stile.testo(parole["sotto"], "SullaRoccia"))
	if not parole["flussi"].is_empty():
		var nell_ultimo := Stile.testo("Nell'ultimo reset ha dato", "PiccoloSullaRoccia")
		dentro.add_child(nell_ultimo)
		var riga := HBoxContainer.new()
		riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_FILA_DEL_FUTURO)
		riga.add_child(_numero(parole["flussi"][0], HORIZONTAL_ALIGNMENT_LEFT))
		riga.add_child(FrecciaDelFlusso.new())
		riga.add_child(_numero(parole["flussi"][1], HORIZONTAL_ALIGNMENT_RIGHT))
		dentro.add_child(riga)
	if parole["barra"] >= 0.0:
		dentro.add_child(Stile.barra_a_punte(float(parole["barra"]), Stile.BARRA_DELLA_RAGNATELA, Stile.C_TEMPO_FATTO,
			Stile.C_STRADA, false))
		var numeri := HBoxContainer.new()
		for n in [[parole["sinistra"], HORIZONTAL_ALIGNMENT_LEFT], [parole["destra"], HORIZONTAL_ALIGNMENT_RIGHT]]:
			var t := Stile.testo(n[0], "SullaRoccia")
			t.add_theme_font_override("font", Stile.carattere_dei_numeri())
			t.horizontal_alignment = n[1]
			t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			numeri.add_child(t)
		dentro.add_child(numeri)
	# A mappa ferma il testo e la sola cosa della fascia, e si legge come il resto.
	for riga in parole["righe"]:
		dentro.add_child(Stile.testo(riga, "SullaRoccia" if riga == TESTO_A_MAPPA_FERMA else "PiccoloSullaRoccia"))


## Un numero grande con sotto a chi va.
func _numero(voce: Array, lato: HorizontalAlignment) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 0)
	var n := Label.new()
	n.text = voce[0]
	n.add_theme_font_override("font", Stile.carattere_dei_numeri())
	n.add_theme_font_size_override("font_size", Stile.CARATTERE_DEL_NUMERO_DEL_DATO)
	n.horizontal_alignment = lato
	c.add_child(n)
	var nome := Label.new()
	nome.text = voce[1]
	nome.theme_type_variation = "PiccoloSullaRoccia"
	nome.horizontal_alignment = lato
	c.add_child(nome)
	return c


## La freccia a due punte tra i due numeri: cio che scorre sul filamento va ai due nodi.
class FrecciaDelFlusso extends Control:
	func _init() -> void:
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		custom_minimum_size = Vector2(0, Stile.FRECCIA_DEL_FLUSSO.y)
		mouse_filter = Control.MOUSE_FILTER_IGNORE


	func _draw() -> void:
		var w := size.x
		var h := size.y
		var punta := Stile.FRECCIA_DEL_FLUSSO.x
		var asta := h * 0.18
		draw_colored_polygon(PackedVector2Array([Vector2(0, h / 2.0), Vector2(punta, 0),
			Vector2(punta, h / 2.0 - asta), Vector2(w - punta, h / 2.0 - asta), Vector2(w - punta, 0),
			Vector2(w, h / 2.0), Vector2(w - punta, h), Vector2(w - punta, h / 2.0 + asta),
			Vector2(punta, h / 2.0 + asta), Vector2(punta, h)]), Stile.C_FILAMENTO_SCELTO[0])


## La materia del fondo: fasce a facce blu petrolio, da un bordo all'altro (R-COS-2086).
class FondoDiMateria extends Control:
	var _forma: ArrayMesh
	var _misura := Vector2.ZERO


	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)


	func _draw() -> void:
		if size.x <= 0.0 or size.y <= 0.0:
			return
		if _forma == null or _misura != size:
			_misura = size
			var t := PezziDelFondale.Tavolozza.new()
			t.scala = 1.0
			var fasce := Stile.FASCE_DEL_FONDO_DI_MATERIA
			for i in fasce:
				var alta := size.y / fasce
				StradaDellaTavola.fascia(t, size.x, i * alta, (i + 1) * alta,
					Stile.C_MATERIA_IN_ALTO.lerp(Stile.C_MATERIA_IN_BASSO, float(i) / (fasce - 1)), i * 5 + 2)
			_forma = t.forma()
		draw_mesh(_forma, null)
