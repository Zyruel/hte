class_name SchermataFuturo
extends Schermata
## Futuro, la schermata dell'orologio delle decadi cosmiche nella barra, dopo la Ragnatela (scelte di design della
## sessione 9b-15: "B: voce nuova della barra" con il motivo "Un posto suo", il nome "Futuro" con il motivo "Dice dove
## va", "Dopo la Ragnatela" con il motivo "Ordine dei capitoli"). E una discesa nel tempo (R-COS-2079): in alto, ferma,
## la testa dice quanti anni ha l'universo, l'era e la linea delle decadi (R-COS-487); sotto, una fascia di roccia per
## orologio, nell'ordine dei tratti (R-COS-511, "2: tutti in fila", motivo "Vedere la strada"), piu una per l'era
## oscura (R-COS-2081). Toccata, una fascia dice le righe intere delle sue tappe e che cosa legge il suo orologio
## (R-COS-2080). Le pagine gia aperte si rileggono dalla fascia della loro decade (R-COS-2083).
##
## La logica sta in finale.gd e testi_del_finale.gd; qui si leggono e non si rifanno i conti (R-GEN-327). Le funzioni
## "testa" e "fasce" mettono in parole cio che la schermata mostra: le prove le leggono senza finestra.

## Mandato quando il giocatore tocca "Rileggi": principale.gd mostra la pagina a tutto schermo.
signal rileggi(nome: String)

## Le figure ferme dei nuclei, come nelle celle degli album.
var _figure := FigureDelleVoci.new()
var _sopra := Label.new()
var _eta := Label.new()
var _esponente := Label.new()
var _unita := Label.new()
var _era := Label.new()
var _nota := Label.new()
var _linea: LineaDelleDecadi
## Le fasce aperte con un tocco, per numero d'ordine.
var _aperte := {}
## Cio che e disegnato: le fasce si rifanno solo quando cambia.
var _disegnato := ""
## Vero se la lista va portata su "adesso" appena e impaginata (all'apertura, R-COS-2081).
var _porta_ad_adesso := false
var _fasce_disegnate: Array[FasciaDiRoccia] = []
var _dati := []


func costruisci() -> void:
	# Come gli album, Futuro non ha il titolo delle altre schermate: la testa e la sua, e le fasce vanno da un bordo
	# all'altro.
	titolo.get_parent().visible = false
	add_theme_stylebox_override("panel", Stile.cielo(Stile.C_SOPRA_LA_STRADA))
	var colonna: VBoxContainer = _scorri.get_parent()
	colonna.add_theme_constant_override("separation", 0)
	corpo.add_theme_constant_override("separation", 0)
	var testa_ := _costruisci_la_testa()
	colonna.add_child(testa_)
	colonna.move_child(testa_, _scorri.get_index())
	add_child(_figure)
	visibility_changed.connect(func():
		if not is_visible_in_tree():
			_butta_le_figure())
	get_viewport().size_changed.connect(_butta_le_figure)


func _costruisci_la_testa() -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", Stile.MARGINE_DELLA_TESTA_DEL_FUTURO)
	m.add_theme_constant_override("margin_right", Stile.MARGINE_DELLA_TESTA_DEL_FUTURO)
	m.add_theme_constant_override("margin_top", Stile.MARGINE_SOPRA_LA_TESTA_DEL_FUTURO)
	m.add_theme_constant_override("margin_bottom", Stile.MARGINE_SOTTO_LA_TESTA_DEL_FUTURO)
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", 0)
	m.add_child(colonna)
	_sopra.add_theme_color_override("font_color", Stile.C_RIGA_DELLA_FINE)
	colonna.add_child(_sopra)
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", 0)
	_eta.add_theme_font_override("font", Stile.carattere_dei_numeri())
	_eta.add_theme_font_size_override("font_size", Stile.CARATTERE_DELL_ETA)
	_eta.add_theme_color_override("font_color", Stile.C_GUADAGNO)
	riga.add_child(_eta)
	# L'esponente e un testo a se, piu piccolo e in alto: le cifre in apice del carattere a passo fisso stanno larghe.
	_esponente.add_theme_font_override("font", Stile.carattere_dei_numeri())
	_esponente.add_theme_font_size_override("font_size", Stile.CARATTERE_DI_ANNI)
	_esponente.add_theme_color_override("font_color", Stile.C_GUADAGNO)
	_esponente.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	riga.add_child(_esponente)
	riga.add_child(Stile.spazio_di_lato(Stile.SPAZIO_PRIMA_DI_ANNI))
	_unita.add_theme_font_override("font", Stile.carattere_dei_numeri())
	_unita.add_theme_font_size_override("font_size", Stile.CARATTERE_DI_ANNI)
	_unita.add_theme_color_override("font_color", Stile.C_GUADAGNO)
	_unita.size_flags_vertical = Control.SIZE_SHRINK_END
	riga.add_child(_unita)
	colonna.add_child(riga)
	_era.add_theme_font_size_override("font_size", Stile.CARATTERE_TITOLO)
	colonna.add_child(_era)
	_nota.theme_type_variation = "TestoPiccolo"
	_nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	colonna.add_child(_nota)
	_linea = LineaDelleDecadi.nuova()
	colonna.add_child(Stile.spazio(Stile.SPAZIO_SOPRA_LA_LINEA_DELLE_DECADI))
	colonna.add_child(_linea)
	return m


func aggiorna() -> void:
	var f := partita.finale
	var t := testa(f)
	_sopra.text = t["sopra"]
	_eta.text = "10"
	_esponente.text = str(t["esponente"])
	_unita.text = t["unita"]
	_era.text = t["era"]
	_nota.text = t["nota"]
	_nota.visible = t["nota"] != ""
	_linea.mostra(f.decade, f.aperto)
	var dati := fasce(partita)
	var impronta := JSON.stringify(dati) + str(_aperte.keys())
	if impronta == _disegnato:
		return
	_disegnato = impronta
	_dati = dati
	Stile.svuota(corpo)
	_fasce_disegnate.clear()
	for i in dati.size():
		var b := _fascia(dati[i], i)
		_fasce_disegnate.append(b)
		corpo.add_child(b)


func _butta_le_figure() -> void:
	_figure.butta()
	_disegnato = ""


## All'apertura la schermata va su adesso (R-COS-2081); dopo il Grande Freddo in fondo (R-COS-2084). principale.gd la
## chiama quando la schermata si mostra.
func torna_in_cima() -> void:
	# Si richiudono subito: si scorre su adesso con le fasce gia alla loro altezza.
	if not _aperte.is_empty():
		_aperte.clear()
		aggiorna()
	_porta_ad_adesso = true


## Per le prove a mano (--scorri-schermata): scorre dove si dice, e non torna su adesso.
func scorri_a(pixel: int) -> void:
	_porta_ad_adesso = false
	_scorri.scroll_vertical = pixel


func _process(_delta: float) -> void:
	if not _porta_ad_adesso or _fasce_disegnate.is_empty() or not _scorri.is_visible_in_tree():
		return
	# Prima che Godot abbia impaginato la lista non si sa dove stanno le fasce.
	var ultima: Control = _fasce_disegnate.back()
	if ultima.size.y <= 0.0 or corpo.size.y < ultima.position.y + ultima.size.y - 1.0:
		return
	var dove := int(corpo.size.y)
	if not partita.finale.grande_freddo:
		for i in _dati.size():
			if _dati[i]["stato"] == "adesso":
				dove = maxi(0, int(_fasce_disegnate[i].position.y) - Stile.SOPRA_ADESSO_NEL_FUTURO)
	var barra := _scorri.get_v_scroll_bar()
	if barra.max_value - barra.page < minf(dove, corpo.size.y - _scorri.size.y) - 1.0:
		return
	_scorri.scroll_vertical = dove
	_porta_ad_adesso = false


# ---------- cio che si mostra ----------

## La testa: {"sopra", "esponente" (l'eta e 10 alla decade), "unita", "era", "nota"}.
static func testa(f: Finale) -> Dictionary:
	if f.grande_freddo:
		# Dopo il Grande Freddo l'orologio e fermo all'era oscura (R-COS-488): la decade 101 e "oltre la 100".
		return {"sopra": "Oltre", "esponente": 100, "unita": "anni",
			"era": Finale.era_della_decade(f.decade),
			"nota": "L'orologio è fermo: è arrivato il Grande Freddo. Il Cosmo resta giocabile, e niente si è perso."}
	return {"sopra": "L'universo ha", "esponente": f.decade, "unita": "anni",
		"era": Finale.era_della_decade(f.decade), "nota": ""}


## Le pagine gia aperte, in ordine: quelle con la decade raggiunta (R-COS-1264), l'era oscura con il Grande Freddo e,
## quando il momento e stato visto, la pagina finale.
static func pagine_aperte(f: Finale) -> Array:
	if not f.aperto:
		return []
	var pagine := TestiDelFinale.PAGINE.keys().filter(func(n): return int(TestiDelFinale.PAGINE[n]["decade"]) <= f.decade)
	if f.grande_freddo_visto:
		pagine.append(TestiDelFinale.PAGINA_FINALE["nome"])
	return pagine


## Le fasce, dall'alto: una per orologio e una per l'era oscura. Ogni fascia: {"tipo" ("isotopo", "protone",
## "buco nero" o "oscura"), "voce", "nome", "da", "a", "tratto", "stato", "spenta", "titoli": [{"nome", "rileggi"}], "tappe": [{"decade", "nome", "riga"}], "sopra" (cio che
## l'orologio di adesso dice sempre), "dettagli" (cio che si legge toccando), "saltato", "verso"}.
static func fasce(p: Partita) -> Array:
	var f := p.finale
	var aperte := pagine_aperte(f)
	var fatte := []
	var orologi := righe_degli_orologi(p)
	for i in Finale.OROLOGI.size():
		var o: Dictionary = Finale.OROLOGI[i]
		var r: Dictionary = orologi[i]
		var tipo := "isotopo"
		if o.has("copie"):
			tipo = "buco nero"
		elif String(o["voce"]) == "":
			tipo = "protone"
		var b := {"tipo": tipo, "voce": String(o["voce"]), "nome": r["nome"], "da": int(o["da"]), "a": int(o["a"]),
			"tratto": _tratto(o).replace("decad", "Decad"), "stato": r["stato"], "spenta": int(o["da"]) > f.decade,
			"sopra": [], "dettagli": [], "saltato": "", "verso": r["verso"]}
		match String(r["stato"]):
			"adesso":
				b["sopra"] = [r["righe"][0]]
				b["dettagli"] = [r["righe"][1]]
			"saltato":
				b["saltato"] = r["righe"][0]
			"fatto":
				b["dettagli"] = [_che_cosa_fa(o), _che_cosa_legge(p, o, false)]
		fatte.append(b)
	fatte.append({"tipo": "oscura", "voce": "", "nome": "era oscura", "da": Finale.GRANDE_FREDDO, "a": Finale.GRANDE_FREDDO,
		"tratto": "Oltre la decade 100", "stato": "oscura", "spenta": not f.grande_freddo, "sopra": [],
		"dettagli": [], "saltato": "", "verso": 0.0})
	for b in fatte:
		b["titoli"] = _titoli(b, aperte)
		b["tappe"] = []
		for t in TestiDelFinale.tappe_raggiunte(f.decade):
			var d := int(t["decade"])
			if d >= int(b["da"]) and d <= int(b["a"]):
				b["tappe"].append({"decade": d, "nome": Nomi.nel_testo(String(t["tappa"])),
					"riga": Nomi.nel_testo(String(t["riga"]))})
	return fatte


## I titoli di una fascia: il nome di ogni era che comincia nel suo tratto e di ogni pagina aperta nel suo tratto, con
## "rileggi" il nome della pagina da riaprire, o "" se non e ancora aperta (R-COS-2083).
static func _titoli(b: Dictionary, aperte: Array) -> Array:
	var nomi := []
	for e in Finale.ERE:
		if int(e[1]) >= int(b["da"]) and int(e[1]) <= int(b["a"]):
			nomi.append(String(e[0]))
	for n in TestiDelFinale.PAGINE:
		var d := int(TestiDelFinale.PAGINE[n]["decade"])
		if d >= int(b["da"]) and d <= int(b["a"]) and n in aperte and not n in nomi:
			nomi.append(n)
	if b["stato"] == "oscura" and TestiDelFinale.PAGINA_FINALE["nome"] in aperte:
		nomi.append(TestiDelFinale.PAGINA_FINALE["nome"])
	return nomi.map(func(n): return {"nome": n, "rileggi": n if n in aperte else ""})


## Una riga per orologio, nell'ordine dei tratti (R-COS-511): {"nome", "tratto", "stato", "righe", "verso"}. Lo stato e
## "fatto", "saltato" (l'elemento non era ancora prodotto, e ha continuato quello di prima), "adesso" o "dopo". Le prove
## le leggono.
static func righe_degli_orologi(p: Partita) -> Array:
	var f := p.finale
	var righe := []
	for i in Finale.OROLOGI.size():
		var o: Dictionary = Finale.OROLOGI[i]
		var nome := Finale.nome_dell_orologio(o)
		var r := {"nome": _nome_a_schermo(o), "tratto": _tratto(o), "righe": [], "verso": 0.0}
		if nome in f.continuati:
			r["stato"] = "saltato"
			r["righe"].append("Saltato: quando l'orologio è arrivato qui, %s non era ancora nella Tavola. Ha continuato l'orologio di prima." % Tavola.nome(String(o["elemento"])).to_lower())
		elif i < f.indice or f.grande_freddo:
			r["stato"] = "fatto"
		elif i == f.indice:
			r["stato"] = "adesso"
			r["righe"] = [_che_cosa_fa(o), _che_cosa_legge(p, o, true)]
			r["verso"] = f.verso_la_decade_dopo(p)
		else:
			r["stato"] = "dopo"
		righe.append(r)
	return righe


static func _nome_a_schermo(o: Dictionary) -> String:
	if String(o["voce"]) != "":
		return Nomi.nel_testo(String(o["voce"]))
	return "Protone" if o["nome"] == "protone" else "Buchi neri"


static func _tratto(o: Dictionary) -> String:
	if int(o["da"]) == int(o["a"]):
		return "decade %d" % int(o["da"])
	return "decadi %d-%d" % [int(o["da"]), int(o["a"])]


## Che cosa fa un orologio: il tempo di dimezzamento (lo strato 2 della sua voce), o che cosa succede al protone e ai
## buchi neri.
static func _che_cosa_fa(o: Dictionary) -> String:
	if o.has("copie"):
		return "Evaporano: il tempo cresce con il cubo della massa."
	if String(o["voce"]) == "":
		return "Se decade, ci mette più di 10³⁴ anni."
	var dati: Dictionary = DatiDelloStrato2.DATI_DELLO_STRATO_2.get(String(o["voce"]), {})
	if dati.has("Tempo di dimezzamento"):
		return "Si dimezza in %s." % dati["Tempo di dimezzamento"]
	return ""


## Che cosa legge un orologio, con i numeri, pesato con la quota dell'isotopo (R-COS-512). "adesso" sceglie il tempo del
## verbo.
static func _che_cosa_legge(p: Partita, o: Dictionary, adesso: bool) -> String:
	var letto := Finale.letto_dall_orologio(p, o).testo()
	var verbo := "Legge" if adesso else "Leggeva"
	# A un orologio gia fatto il numero e quello di oggi, non quello che ha letto allora: si dice.
	if not adesso:
		letto = "oggi " + letto
	if o.has("copie"):
		return "%s le copie di %s nell'album: %s." % [verbo, Nomi.nel_testo("Buco nero stellare").to_lower(), letto]
	if String(o["voce"]) == "":
		return "%s tutto %s della Tavola: %s." % [verbo, Tavola.nome("idrogeno").to_lower(), letto]
	var quota := ("%s" % snappedf(float(o["quota"]) * 100.0, 0.001)).replace(".", ",")
	return "%s %s della Tavola, per la quota dell'isotopo, il %s%%: %s." % [
		verbo, Tavola.nome(String(o["elemento"])).to_lower(), quota, letto]


# ---------- il disegno ----------

## Una fascia di roccia con la colonna del nucleo a sinistra e le parole a destra.
func _fascia(b: Dictionary, i: int) -> FasciaDiRoccia:
	var colore: Color = Stile.C_FASCE_DEL_FUTURO[i]
	if b["spenta"]:
		colore = colore.lerp(Stile.C_FASCIA_SPENTA, Stile.QUOTA_DELLA_FASCIA_SPENTA)
	var inchiostro: Color = Stile.C_INCHIOSTRO
	if b["spenta"]:
		inchiostro = Stile.C_INCHIOSTRO_SULLA_FASCIA_SPENTA
	elif i == 0:
		# La prima fascia e chiara: ci vuole l'inchiostro scuro.
		inchiostro = Stile.C_SU_ACCENTO
	var fascia := FasciaDiRoccia.new(colore, i * 9 + 3)
	fascia.add_theme_constant_override("margin_left", int(Stile.MARGINE_DELLA_RUN))
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_FILA_DEL_FUTURO)
	fascia.dentro.add_child(riga)
	var colonna := ColonnaDelTempo.new(b, colore, partita.finale)
	riga.add_child(colonna)
	if b["stato"] != "oscura":
		_metti_il_nucleo(colonna, b, inchiostro)
	var testi := VBoxContainer.new()
	testi.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_FASCIA)
	testi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga.add_child(testi)
	var bottoni: Array[Button] = []
	for t in b["titoli"]:
		bottoni.append_array(_metti_il_titolo(testi, t, inchiostro))
	testi.add_child(_scritta(b["tratto"], inchiostro, "", true))
	var aperta: bool = _aperte.has(i)
	if b["stato"] == "adesso":
		if b["sopra"][0] != "":
			testi.add_child(_scritta(b["sopra"][0], inchiostro))
		testi.add_child(Stile.barra_a_punte(float(b["verso"]), Stile.BARRA_DEL_FUTURO, Stile.C_TEMPO_FATTO,
			Stile.C_STRADA, false))
		testi.add_child(_scritta("Verso la decade %d, con tutto ciò che la Tavola produce" % (partita.finale.decade + 1),
			inchiostro, "TestoPiccolo"))
	if b["saltato"] != "":
		testi.add_child(_scritta(b["saltato"], inchiostro, "TestoPiccolo"))
	for t in b["tappe"]:
		if aperta:
			testi.add_child(_scritta(t["nome"], inchiostro, "", true))
			testi.add_child(_scritta(t["riga"], inchiostro, "TestoPiccolo"))
		else:
			# La tappa di un'era ha il nome del titolo sopra di lei: la sua riga dice di piu (R-COS-2081).
			var di_un_era: bool = Finale.ERE.any(func(e): return int(e[1]) == int(t["decade"]) and int(e[1]) != 10)
			testi.add_child(_scritta(t["riga"] if di_un_era else t["nome"], inchiostro))
	if aperta:
		for riga_ in b["dettagli"]:
			if riga_ != "":
				testi.add_child(_scritta(riga_, inchiostro, "TestoPiccolo"))
	if not b["spenta"] and (not b["tappe"].is_empty() or not b["dettagli"].is_empty()):
		fascia.gui_input.connect(_sulla_fascia.bind(fascia, i, bottoni))
	return fascia


## Un titolo (l'era o la pagina), con "Rileggi" a destra se la pagina e aperta. Restituisce il bottone, se c'e.
func _metti_il_titolo(testi: VBoxContainer, t: Dictionary, inchiostro: Color) -> Array[Button]:
	var riga := HBoxContainer.new()
	var nome := _scritta(t["nome"], inchiostro, "Titolo")
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nome.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	riga.add_child(nome)
	var bottoni: Array[Button] = []
	if t["rileggi"] != "":
		var b := Button.new()
		b.text = "Rileggi"
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(Stile.MISURA_DEL_TOCCO, Stile.MISURA_DEL_TOCCO)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for stato in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
		for colore in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(colore, inchiostro)
		b.add_theme_font_size_override("font_size", Stile.CARATTERE_PICCOLO)
		# La sottolineatura dice che si tocca: un bottone di solo testo non la disegna da se.
		b.draw.connect(func():
			var largo := b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
				Stile.CARATTERE_PICCOLO).x
			var y := b.size.y / 2.0 + Stile.CARATTERE_PICCOLO * 0.6
			b.draw_line(Vector2((b.size.x - largo) / 2.0, y), Vector2((b.size.x + largo) / 2.0, y), inchiostro, 2.0))
		var pagina: String = t["rileggi"]
		b.pressed.connect(func(): rileggi.emit(pagina))
		riga.add_child(b)
		bottoni.append(b)
	testi.add_child(riga)
	return bottoni


func _scritta(testo_: String, inchiostro: Color, variante: String = "", dei_numeri: bool = false) -> TestoConTasselli:
	var t := Stile.testo(testo_, variante)
	t.add_theme_color_override("font_color", inchiostro)
	if dei_numeri:
		t.add_theme_font_override("font", Stile.carattere_dei_numeri())
	return t


## Il nucleo dell'orologio di una fascia e il suo tassello. Il nucleo fatto e fatto di pochi grani sparsi, disegnati
## dalla colonna; il protone e i buchi neri hanno la loro figura, sempre; gli altri sono il nucleo vero della voce,
## grande adesso e scuro se deve ancora venire (R-COS-2081).
func _metti_il_nucleo(colonna: ColonnaDelTempo, b: Dictionary, inchiostro: Color) -> void:
	var adesso: bool = b["stato"] == "adesso"
	var lato := Stile.LATO_DEL_NUCLEO_DI_ADESSO if adesso else Stile.LATO_DEL_NUCLEO
	var scuro: bool = b["stato"] in ["dopo", "saltato"]
	var sotto := colonna.centro + lato / 2.0 + Stile.STACCO_DEL_TASSELLO_DEL_NUCLEO
	if b["voce"] != "" and b["stato"] != "fatto":
		var figura := _figure.figura(b["voce"], FormeDelleVoci.della_voce(b["voce"]), Vector2(lato, lato))
		figura.position = Vector2(Stile.LARGHEZZA_DELLA_COLONNA_DEI_NUCLEI / 2.0 - lato / 2.0, colonna.centro - lato / 2.0)
		figura.size = Vector2(lato, lato)
		if scuro:
			figura.material = FigureDelleVoci.materiale_spento(Stile.C_NUCLEO_DA_VENIRE)
		colonna.add_child(figura)
	var scritta: String = b["nome"] if b["voce"] == "" else Nomi.nel_testo(b["voce"])
	var tassello := TestoConTasselli.nuovo(scritta, "TestoPiccolo", TestoConTasselli.Modo.INTERO)
	tassello.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tassello.position = Vector2(0, sotto)
	tassello.size = Vector2(Stile.LARGHEZZA_DELLA_COLONNA_DEI_NUCLEI, Stile.ALTEZZA_DEL_TASSELLO_DEL_NUCLEO)
	if b["voce"] == "":
		tassello.add_theme_color_override("font_color", inchiostro)
		# Il nome del protone e dei buchi neri sta sulla strada: il bordo attorno alle lettere, del colore della fascia, la
		# copre dietro di lui senza un riquadro.
		tassello.contorno = Stile.CONTORNO_DEL_NOME
		tassello.colore_del_contorno = colonna._colore
	elif scuro or b["spenta"]:
		tassello.modulate = Stile.C_TASSELLO_DA_VENIRE
	colonna.add_child(tassello)
	colonna.custom_minimum_size.y = maxf(colonna.custom_minimum_size.y, sotto + Stile.ALTEZZA_DEL_TASSELLO_DEL_NUCLEO)


## Un tocco su una fascia la apre o la richiude: si riconosce dal dito che si alza dove si e posato, perche lo stesso
## gesto trascinato scorre la lista.
func _sulla_fascia(evento: InputEvent, fascia: Control, i: int, bottoni: Array[Button]) -> void:
	if not (evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT):
		return
	if evento.pressed:
		fascia.set_meta("premuto", evento.global_position)
		return
	if not fascia.has_meta("premuto"):
		return
	var da: Vector2 = fascia.get_meta("premuto")
	fascia.remove_meta("premuto")
	if da.distance_to(evento.global_position) > Stile.SPOSTAMENTO_DEL_TOCCO:
		return
	for b in bottoni:
		if b.get_global_rect().has_point(evento.global_position):
			return
	if _aperte.has(i):
		_aperte.erase(i)
	else:
		_aperte[i] = true
	aggiorna()


## La colonna a sinistra di una fascia: la strada del tempo, chiara fino ad adesso, e i nuclei che non sono figure (i
## grani di quelli fatti, i pezzi che lascia quello di adesso, il protone e il buco nero).
class ColonnaDelTempo extends Control:
	## Dove sta il nucleo nella colonna, dal suo bordo di sopra.
	var centro := 0.0
	var _b: Dictionary
	var _colore: Color
	## "piena": la strada e chiara per tutta la fascia; "nucleo": fino al nucleo; "": spenta.
	var _accesa := ""
	## La strada finisce al nucleo di questa fascia.
	var _finisce := false
	## Le cose a facce della colonna: la forma resta qui, perche la scheda grafica la legge dopo "_draw".
	var _forma: ArrayMesh


	func _init(b: Dictionary, colore: Color, f: Finale) -> void:
		_b = b
		_colore = colore
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var adesso: bool = b["stato"] == "adesso"
		centro = Stile.CENTRO_DEL_NUCLEO_DI_ADESSO if adesso else Stile.CENTRO_DEL_NUCLEO
		var alta := Stile.ALTEZZA_DELLA_COLONNA_DI_ADESSO if adesso else Stile.ALTEZZA_DELLA_COLONNA
		if int(b["a"]) - int(b["da"]) > Stile.DECADI_DI_UN_TRATTO_LUNGO:
			alta = maxf(alta, Stile.ALTEZZA_DELLA_COLONNA_LUNGA)
		custom_minimum_size = Vector2(Stile.LARGHEZZA_DELLA_COLONNA_DEI_NUCLEI,
			alta if b["stato"] != "oscura" else 0.0)
		if f.grande_freddo:
			_accesa = "nucleo" if b["stato"] == "oscura" else "piena"
		elif f.decade > int(b["a"]):
			_accesa = "piena"
		elif f.decade >= int(b["da"]):
			_accesa = "nucleo"
		# La strada finisce ai buchi neri; dopo il Grande Freddo arriva fino al titolo dell'era oscura.
		_finisce = b["tipo"] == "buco nero" and not f.grande_freddo
		if b["tipo"] == "oscura":
			centro = Stile.CENTRO_DEL_NUCLEO / 2.0
			_finisce = true


	func _ready() -> void:
		resized.connect(queue_redraw)


	func _draw() -> void:
		var x := Stile.LARGHEZZA_DELLA_COLONNA_DEI_NUCLEI / 2.0
		var da := -float(Stile.MARGINE_SOPRA_NELLA_FASCIA) - Stile.ONDA_DEL_TERRENO - 4.0
		var a := size.y + Stile.MARGINE_SOTTO_NELLA_FASCIA
		var vuota: bool = _b["stato"] == "oscura" and _accesa == ""
		if not vuota:
			var fino := centro if _finisce else a
			draw_line(Vector2(x, da), Vector2(x, fino), Stile.C_STRADA, Stile.LARGHEZZA_DELLA_STRADA_DEL_TEMPO)
			if _accesa != "":
				draw_line(Vector2(x, da), Vector2(x, centro if _accesa == "nucleo" else fino), Stile.C_TEMPO_FATTO,
					Stile.LARGHEZZA_DEL_TEMPO_FATTO)
		if _b["stato"] == "oscura":
			return
		var t := PezziDelFondale.Tavolozza.new()
		t.scala = 1.0
		var qui := Vector2(x, centro)
		var seme := int(_b["da"])
		var acceso: bool = not _b["spenta"] and _b["stato"] != "saltato"
		if _b["tipo"] == "buco nero":
			_cerchio(t, qui, Stile.RAGGIO_DEL_BUCO_NERO_NEL_TEMPO, Stile.C_ORLO_DEL_BUCO_NERO if acceso
				else Stile.C_ORLO_DEL_BUCO_NERO_SPENTO)
			_cerchio(t, qui, Stile.RAGGIO_DEL_BUCO_NERO_NEL_TEMPO - Stile.SPESSORE_DELL_ORLO_DEL_BUCO_NERO,
				Stile.C_SOPRA_LA_STRADA)
		elif _b["tipo"] == "protone":
			_grano(t, qui, Stile.RAGGIO_DEL_PROTONE_DI_ADESSO if _b["stato"] == "adesso" else Stile.RAGGIO_DEL_PROTONE,
				Stile.C_PROTONE if acceso else Stile.C_PROTONE_SPENTO, 4)
		elif _b["stato"] == "fatto":
			for k in Stile.GRANI_DI_UN_NUCLEO_FATTO.size():
				_grano(t, qui + Stile.GRANI_DI_UN_NUCLEO_FATTO[k], Stile.RAGGIO_DI_UN_GRANO_DEL_TEMPO,
					Stile.C_NEUTRONE_NEL_TEMPO if k % 2 else Stile.C_PROTONE, k + seme, 2)
		if _b["stato"] == "adesso":
			for k in Stile.PEZZI_DEL_NUCLEO_DI_ADESSO.size():
				_grano(t, qui + Stile.PEZZI_DEL_NUCLEO_DI_ADESSO[k], Stile.RAGGIO_DI_UN_PEZZO_DEL_NUCLEO,
					Stile.C_NEUTRONE_NEL_TEMPO if k % 2 else Stile.C_PROTONE, k + 1, 2)
		_forma = t.forma()
		if _forma.get_surface_count() > 0:
			draw_mesh(_forma, null)


	## Un protone, un neutrone o un nucleo di idrogeno: la sfera a facce con il suo orlo scuro, perche il rosso
	## mattone del protone (R-GEN-531) sulle fasce rosse si leggerebbe poco: cambia il bordo, non il colore.
	static func _grano(t: PezziDelFondale.Tavolozza, dove: Vector2, raggio: float, colore: Color, seme: int,
			giri: int = 3) -> void:
		_cerchio(t, dove, raggio + Stile.ORLO_DEI_GRANI_DEL_TEMPO, Stile.C_ORLO_DEI_NUCLEONI)
		PezziDelFondale.sfera(t, dove, raggio, colore, seme, giri)


	static func _cerchio(t: PezziDelFondale.Tavolozza, c: Vector2, r: float, colore: Color) -> void:
		var punti := []
		for i in Stile.LATI_DEI_CERCHI_NEL_TEMPO:
			punti.append(c + Vector2.from_angle(TAU * i / Stile.LATI_DEI_CERCHI_NEL_TEMPO) * r)
		t.aggiungi(colore, punti)
