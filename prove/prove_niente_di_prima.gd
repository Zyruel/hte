extends "res://prove/base_delle_prove.gd"
## Nessuna schermata tiene l'aspetto di prima (R-GEN-562): un riquadro piatto, pieno o con il bordo, non sta ne nel
## tema ne su un controllo di una schermata aperta, e nessuno ne disegna uno a mano. Le prove guardano per categoria,
## cosi fermano anche un pezzo nuovo.
##
## IL LIMITE: cio che e disegnato a mano si riconosce solo dai segni di PIATTI_A_MANO, nel testo dei file della vista.
## Un rettangolo pieno fatto con "draw_colored_polygon" (o con "draw_polygon", una maglia, RenderingServer) passa: cosi
## si disegna anche la roccia, e la prova non sa distinguerli. Quelli li ferma chi guarda i fotogrammi.

const Aggiornamento := preload("res://prove/prove_dell_aggiornamento.gd")

## I tipi del tema di Godot che il nostro lascia com'erano: controlli da editor, che un gioco sul telefono non usa, e la
## leva da pollice, che non e un riquadro.
const NON_VESTITI := ["GraphEdit", "GraphEditMinimap", "GraphNode", "GraphFrame", "ColorPresetButton",
	"VirtualJoystick"]

## Cio che a mano puo disegnare un rettangolo piatto, e dove nel gioco lo fa: "quanti, perche". Nessuno di questi e il
## fondo di un riquadro. Un caso in piu si aggiunge solo se non lo e; uno in meno si toglie.
const PIATTI_A_MANO := ["StyleBoxFlat.new", "ColorRect.new", "extends ColorRect", "draw_rect("]
const AMMESSI := {
	"stile.gd": [1, "il cielo di una schermata intera"],
	"albero_disegnato.gd": [1, "il cielo della discesa"],
	"barra_della_vita.gd": [2, "la linea di quanto la stella e fatta"],
	"livello_dello_strato.gd": [2, "la linea verso il prossimo raddoppio"],
	"casella_con_anello.gd": [1, "il trattino di \"Nessuno\""],
	"finestre.gd": [1, "il cielo di una pagina"],
	"tocco_fuori.gd": [1, "il velo sotto una scheda aperta"],
	"eventi_a_schermo.gd": [1, "il cielo che si scurisce con il Berillio-8"],
	"fine_della_run.gd": [2, "il buio che scende sulla stella; il velo della pagina di un capitolo"],
	"grande_freddo_a_schermo.gd": [1, "la scena si spegne"],
	"linea_del_censimento.gd": [3, "una linea a tacche"],
	"linea_del_nucleo.gd": [3, "una linea a tacche"],
	"linea_della_fila.gd": [3, "una linea a tacche"],
	"linea_delle_decadi.gd": [2, "la linea delle ere"],
	"pagina_dell_orologio.gd": [1, "il velo a tutto schermo"],
	"principale.gd": [1, "la fascia nera in alto (R-GEN-337)"],
	"premio_dell_evento.gd": [1, "l'ombra sotto il riquadro del premio, sopra la barra"],
	"prologo_a_schermo.gd": [1, "il velo sotto il testo, che sfuma"],
	"scheda_del_nodo.gd": [1, "le tacche dei livelli"],
	"schermata_albero.gd": [2, "il buio dietro la testa e i bottoni, che sfuma"],
	"sfondo_galassia.gd": [3, "il cielo"],
}


func prova_il_tema_non_ha_riquadri_piatti() -> void:
	var tema := Stile.tema()
	var piatti := []
	for tipo in tema.get_stylebox_type_list():
		for nome in tema.get_stylebox_list(tipo):
			if _disegna_piatto(tema.get_stylebox(nome, tipo)):
				piatti.append("%s %s" % [tipo, nome])
	controlla(piatti.is_empty(), "il tema non ha riquadri piatti: %s" % [piatti])
	controlla(tema.get_stylebox("panel", "PanelContainer") is StyleBoxEmpty, "un pannello nuovo nasce senza fondo")


## Ogni stile che il tema di Godot disegna, chiesto a un controllo nuovo di quella classe che ha il nostro: se torna un
## riquadro piatto, il nostro tema lo lascia passare.
func prova_un_controllo_nuovo_non_prende_i_riquadri_di_godot() -> void:
	var tema := Stile.tema()
	var di_godot := ThemeDB.get_default_theme()
	var piatti := []
	var guardati := 0
	for tipo in di_godot.get_stylebox_type_list():
		if tipo in NON_VESTITI:
			continue
		var classe: String = tipo if ClassDB.class_exists(tipo) else String(di_godot.get_type_variation_base(tipo))
		var nodo: Node = ClassDB.instantiate(classe) if classe != "" else null
		if nodo != null:
			nodo.set("theme", tema)
			if classe != tipo:
				nodo.set("theme_type_variation", tipo)
			# Il tema si cerca solo da dentro la scena; una finestra di Godot non si deve aprire.
			if nodo is Window:
				(nodo as Window).visible = false
			prove.root.add_child(nodo)
		for nome in di_godot.get_stylebox_list(tipo):
			guardati += 1
			# Un tipo che non e una classe e non ne ha una sotto si cerca nel tema per nome.
			var stile: StyleBox = nodo.call("get_theme_stylebox", nome) if nodo != null \
				else (tema.get_stylebox(nome, tipo) if tema.has_stylebox(nome, tipo) else di_godot.get_stylebox(nome, tipo))
			if _disegna_piatto(stile):
				piatti.append("%s %s" % [tipo, nome])
		if nodo != null:
			nodo.free()
	controlla(guardati > 50 and piatti.is_empty(), "nessun controllo nuovo prende un riquadro di Godot: %s" % [piatti])


func prova_nessuna_schermata_ha_un_riquadro_piatto() -> void:
	var aiuti = Aggiornamento.new(prove)
	var prima: Array = aiuti._prepara_la_finestra()
	var costruttori: Dictionary = aiuti._costruttori()
	for nome in ["Scegli la stella", "Novità", "Impostazioni", "Mentre eri via", "Importa"]:
		costruttori[nome] = costruttori["Run stella"]
	for nome in costruttori:
		var s: Control = await aiuti._monta(costruttori[nome], aiuti._partita_per(nome), nome)
		var guardati := _tutti(s)
		if s is Interfaccia:
			guardati.append_array(_tutti(s.finestre))
		_controlla_i_controlli(nome, guardati)
		_controlla_i_nomi(nome, guardati)
		await aiuti._chiudi(s)
	# Le schermate che non vengono dalla barra: la barra, il prologo, la fine della run e la pagina dell'orologio.
	var p: Partita = aiuti._partita_ricca(3)
	var barra := Barra.new(p)
	var prologo := PrologoASchermo.new(Prologo.gia_fatto(true))
	var orologio := PaginaDellOrologio.new()
	var finestre := Finestre.new()
	prove.root.add_child(finestre)
	var ui := Interfaccia.new(p, finestre)
	var sfondo := SfondoGalassia.new()
	var fine := FineDellaRun.new(ui, sfondo)
	for pezzo in [barra, prologo, orologio, ui, sfondo, fine]:
		prove.root.add_child(pezzo)
	fine.mostra(PaginaDellaFine.dalla_nube(p), false)
	fine.apri_il_foglio()
	await aiuti._aspetta(5)
	controlla(finestre.aperta(), "Tutta la run si e aperta")
	for coppia in [["Barra", barra], ["Prologo", prologo], ["Orologio", orologio], ["Fine della run", fine]]:
		_controlla_i_controlli(coppia[0], _tutti(coppia[1]))
		_controlla_i_nomi(coppia[0], _tutti(coppia[1]))
	for pezzo in [fine, sfondo, ui, finestre, orologio, prologo, barra]:
		pezzo.free()
	aiuti._rimetti_la_finestra(prima)


func prova_nessuno_disegna_un_riquadro_piatto_a_mano() -> void:
	var trovati := {}
	for file in DirAccess.get_files_at("res://vista"):
		if not file.ends_with(".gd"):
			continue
		for riga in FileAccess.get_file_as_string("res://vista/" + file).split("\n"):
			if riga.strip_edges().begins_with("#"):
				continue
			for segno in PIATTI_A_MANO:
				if segno in riga:
					trovati[file] = int(trovati.get(file, 0)) + riga.count(segno)
	for file in trovati:
		var ammessi: int = AMMESSI.get(file, [0])[0]
		controlla(trovati[file] == ammessi, "%s ha %d disegni che possono fare un riquadro piatto, ammessi %d" %
			[file, trovati[file], ammessi])
	for file in AMMESSI:
		controlla(trovati.has(file), "%s non ne ha piu: si toglie dall'elenco" % file)


# ---------- i pezzi ----------

## Il nodo e tutto cio che ha sotto, anche i pezzi interni di Godot (le barre di scorrimento) e quelli nascosti.
func _tutti(nodo: Node) -> Array:
	var nodi := [nodo]
	for figlio in nodo.get_children(true):
		nodi.append_array(_tutti(figlio))
	return nodi


func _controlla_i_controlli(dove: String, nodi: Array) -> void:
	var trovati := []
	for nodo in nodi:
		if nodo is ColorRect and nodo.size.x < prove.root.get_visible_rect().size.x - 1.0:
			trovati.append("%s: un ColorRect che non copre lo schermo" % nodo.get_path())
		if not nodo is Control:
			continue
		var c: Control = nodo
		# Il suggerimento e il menu di un campo prendono lo stile dal tema di chi li apre.
		if c.tooltip_text != "" and _disegna_piatto(c.get_theme_stylebox("panel", "TooltipPanel")):
			trovati.append("%s: il suggerimento" % c.get_path())
		if c is TextEdit and _disegna_piatto((c as TextEdit).get_menu().get_theme_stylebox("panel")):
			trovati.append("%s: il menu del campo" % c.get_path())
		# Un bottone "flat" non disegna nessuno stile.
		if c is Button and (c as Button).flat:
			continue
		for nome in _stili_di(c.get_class()):
			var stile := c.get_theme_stylebox(nome)
			if _disegna_piatto(stile) and not _e_il_cielo(stile, c):
				trovati.append("%s (%s): %s" % [c.get_path(), c.get_class(), nome])
	# Una schermata che non si e montata avrebbe un nodo solo, e passerebbe senza aver guardato niente.
	controlla(nodi.size() > 3 and trovati.is_empty(), "\"%s\" non ha riquadri piatti: %s" % [dove, trovati.slice(0, 6)])


## I nomi degli stili che una classe disegna, secondo il tema di Godot: i suoi e quelli delle classi da cui viene.
func _stili_di(classe: String) -> Array:
	var nomi := []
	var k := classe
	while k != "":
		for nome in ThemeDB.get_default_theme().get_stylebox_list(k):
			if not nome in nomi:
				nomi.append(nome)
		k = ClassDB.get_parent_class(k)
	return nomi


## Vero se lo stile e un riquadro piatto che si vede: pieno, con il bordo o con l'ombra.
func _disegna_piatto(stile: StyleBox) -> bool:
	var s := stile as StyleBoxFlat
	if s == null:
		return false
	var bordo := s.border_width_left + s.border_width_top + s.border_width_right + s.border_width_bottom
	return (s.draw_center and s.bg_color.a > 0.0) or (bordo > 0 and s.border_color.a > 0.0) \
		or (s.shadow_size > 0 and s.shadow_color.a > 0.0)


## Il solo riquadro piatto ammesso: il cielo che e il fondo di una schermata intera. Su un pezzo di una schermata (la
## barra, un foglio), anche largo quanto lei, e un riquadro di prima.
func _e_il_cielo(stile: StyleBox, c: Control) -> bool:
	return stile.has_meta("cielo") and c is Schermata


## Nel Cosmo un elemento si chiama con il suo numero nella pietra e con il soprannome, mai con il nome degli umani
## (R-GEN-085): si guardano le scritte di ogni pezzo, visibile o no.
func _controlla_i_nomi(dove: String, nodi: Array) -> void:
	var umani := RegEx.create_from_string("(?i)(?<![\\p{L}])(%s)(?![\\p{L}])" % "|".join(Nomi.D.FILA.map(func(c: Dictionary) -> String: return c["elemento"]) + ["deuterio"]))
	var trovati := []
	for nodo in nodi:
		for proprieta in ["text", "testo_corto"]:
			var testo = nodo.get(proprieta)
			var nome := umani.search(testo) if testo is String else null
			if nome != null and not (nodo is TextEdit) and not testo in trovati:
				trovati.append(testo)
	controlla(trovati.is_empty(), "\"%s\" non dice i nomi degli umani: %s" % [dove, trovati])
