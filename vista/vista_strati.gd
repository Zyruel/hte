class_name VistaStrati
extends Control
## La vista strati della Run a due viste (R-COS-1969 - R-COS-1971): una riga per strato, a meta del suo anello
## (R-COS-1995), l'Accrescimento in cima; la freccia per tornare alla stella; in fondo il cuore. Gli strati sono i
## generatori (R-COS-1959): quali ci sono e quali sono accesi lo dice la logica (StratiDellaRun), e qui non si fanno
## conti (R-GEN-327).

## Quanto sotto la cima della cupola comincia il testo del cuore, in punti del gioco.
const STACCO_DAL_BORDO_DEL_CUORE := 14.0

var ui: Interfaccia
var partita: Partita
var indietro := Button.new()
## Per ogni generatore che ha una riga, per indice: {riga, sinistra, titolo, simboli, prodotto, bottone}.
var righe := {}
## I generatori delle righe, dall'Accrescimento in dentro.
var _ordine: Array = []
var _cuore := VBoxContainer.new()
var _titolo_del_cuore := TestoConTasselli.nuovo("", "TitoloDelCuore", TestoConTasselli.Modo.A_CAPO)
var _frase_del_cuore := TestoConTasselli.nuovo("", "RunDettaglio", TestoConTasselli.Modo.A_CAPO)


func _init(l_interfaccia: Interfaccia) -> void:
	ui = l_interfaccia
	partita = ui.partita
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	indietro.focus_mode = Control.FOCUS_NONE
	for stato in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		indietro.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
	indietro.size = Vector2(Stile.LARGHEZZA_DEL_BOTTONE_INDIETRO, Stile.MISURA_DEL_TOCCO)
	indietro.draw.connect(_disegna_la_freccia)
	indietro.pressed.connect(func(): ui.camera_della_run.vai(0.0))
	indietro.gui_input.connect(func(e): ui.trascina_da_un_bottone(indietro, e))
	add_child(indietro)
	_cuore.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cuore.add_theme_constant_override("separation", Stile.SPAZIO_NEL_CUORE_DEGLI_STRATI)
	for t in [_titolo_del_cuore, _frase_del_cuore]:
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.add_theme_color_override("font_color", Stile.C_FONDO)
		_cuore.add_child(t)
	add_child(_cuore)


## Riscrive le righe e il cuore; le rifa quando cambiano i generatori che si vedono.
func aggiorna() -> void:
	var stato := StratiDellaRun.stato(partita)
	var ordine := [stato["accrescimento"]["k"]]
	for s in stato["strati"]:
		ordine.append(s["k"])
	if ordine != _ordine:
		_rifai_le_righe(ordine)
	var tutte: Array = [stato["accrescimento"]] + stato["strati"]
	for i in tutte.size():
		_aggiorna_la_riga(tutte[i], i)
	_titolo_del_cuore.text = TestoDelCuore.titolo(partita)
	_frase_del_cuore.text = TestoDelCuore.frase(partita)


func _rifai_le_righe(ordine: Array) -> void:
	for k in righe:
		righe[k]["riga"].queue_free()
	righe.clear()
	_ordine = ordine
	for k in ordine:
		_aggiungi_la_riga(k)


## A sinistra un bottone senza lastra con la scorta, i simboli e il prodotto, che apre la scheda del generatore
## (R-COS-1377); a destra il bottone per comprare un livello.
func _aggiungi_la_riga(k: int) -> void:
	var riga := HBoxContainer.new()
	riga.mouse_filter = Control.MOUSE_FILTER_IGNORE
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_RIGA_DEGLI_STRATI)
	var sinistra := Button.new()
	sinistra.focus_mode = Control.FOCUS_NONE
	sinistra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sinistra.clip_contents = true
	for stato in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		sinistra.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
	var testi := VBoxContainer.new()
	testi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	testi.alignment = BoxContainer.ALIGNMENT_CENTER
	testi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	testi.add_theme_constant_override("separation", 0)
	var prima := HBoxContainer.new()
	prima.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prima.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_RIGA_DEGLI_STRATI)
	# L'Accrescimento non ha una scorta sua: il nome. Le fusioni hanno il tassello del combustibile e quanto ne resta.
	var titolo := TestoConTasselli.nuovo("", "TitoloDelloStrato" if k == 0 else "Scorta", TestoConTasselli.Modo.INTERO)
	titolo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	titolo.stacco_dopo_il_tassello = Stile.STACCO_TRA_TASSELLO_E_SCORTA
	var simboli := SimboliDeiPotenziamenti.new([], Stile.LATO_DEL_SIMBOLO_ACCANTO_ALLA_SCORTA)
	prima.add_child(titolo)
	prima.add_child(simboli)
	testi.add_child(prima)
	var prodotto := TestoConTasselli.nuovo("", "RunDettaglio", TestoConTasselli.Modo.TAGLIA)
	prodotto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	testi.add_child(prodotto)
	sinistra.add_child(testi)
	sinistra.pressed.connect(func(): ui.apri_la_scheda(k))
	riga.add_child(sinistra)
	var compra := _bottone_dello_strato()
	compra.pressed.connect(func(): _compra(k))
	riga.add_child(compra)
	for b in [sinistra, compra]:
		b.gui_input.connect(func(e): ui.trascina_da_un_bottone(b, e))
	add_child(riga)
	righe[k] = {"riga": riga, "sinistra": sinistra, "titolo": titolo, "simboli": simboli, "prodotto": prodotto,
		"bottone": compra}


## Il bottone a due righe, ottagonale e a facce, con la parte gia coperta del costo che riempie il suo centro
## (R-COS-1970).
static func _bottone_dello_strato() -> Button:
	var b := Stile.bottone_a_due_righe(true)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	(b.get_meta("sopra") as TestoConTasselli).theme_type_variation = "SopraDelloStrato"
	(b.get_meta("sotto") as TestoConTasselli).theme_type_variation = "CostoDelloStrato"
	BottoneAFacce.vesti(b, BottoneAFacce.Veste.ARANCIO)
	return b


func _aggiorna_la_riga(dati: Dictionary, i: int) -> void:
	var k: int = dati["k"]
	var r: Dictionary = righe[k]
	var g: Dictionary = Partita.dati_del_generatore(k)
	var acceso: bool = dati["acceso"]
	var titolo: TestoConTasselli = r["titolo"]
	titolo.text = Nomi.generatore(k) if k == 0 else "%s %s" % [Nomi.numero(g["paga"]), partita.disponibile(g["paga"]).testo()]
	r["simboli"].tipi = Potenziamenti.simboli(partita, k) if acceso else []
	var prodotto: TestoConTasselli = r["prodotto"]
	if acceso:
		var produzione := partita.produzione_degli_elementi(k)
		# La cattura lenta a livello 0 non produce ancora nessun elemento: la riga resta senza il prodotto.
		var scritta := "" if produzione.is_empty() \
			else "→ %s +%s al secondo" % [Nomi.numero(produzione[0][0]), produzione[0][1].testo()]
		prodotto.modo = TestoConTasselli.Modo.TAGLIA
		prodotto.text = scritta
	else:
		# Uno strato spento e roccia scura, e dice perche (R-COS-1959).
		prodotto.modo = TestoConTasselli.Modo.A_CAPO
		prodotto.text = StratiDellaRun.perche_spento(partita, k)
	# Sugli strati chiari, dal terzo in dentro, l'inchiostro e scuro.
	var inchiostro := Stile.C_SU_STRATO_CHIARO if i > 2 and acceso else Stile.C_INCHIOSTRO
	for t in [titolo, prodotto]:
		Stile.colore(t, "font_color", inchiostro)

	var b: Button = r["bottone"]
	var sopra := "Livello %d" % (partita.livelli[k] + 1)
	var costo := "%s %s" % [partita.costo(k, 1).testo(), Nomi.numero(g["paga"])]
	b.disabled = not acceso or not partita.puo_comprare(k, 1)
	var coperta := 0.0
	if b.disabled and acceso:
		var secondi := partita.secondi_per_pagare(k, 1)
		if not is_inf(secondi):
			sopra = "tra " + Interfaccia._durata_breve(secondi)
		coperta = partita.parte_coperta(k, 1)
	# Scuro sull'oro, chiaro sulle facce blu: anche spento il costo si legge.
	Stile.scrivi_nel_bottone(b, sopra, costo, coperta, Color(0, 0, 0, 0),
		Stile.C_INCHIOSTRO if b.disabled else Stile.C_SU_ACCENTO)


func _compra(k: int) -> void:
	partita.compra(k, 1)
	ui.aggiorna()


## La freccia sopra l'Accrescimento, verso il basso, come il dito che trascina per tornare alla stella (scelta di design).
func _disegna_la_freccia() -> void:
	var mezzo := indietro.size / 2.0
	indietro.draw_polyline(PackedVector2Array([mezzo + Vector2(-22.0, -8.0), mezzo + Vector2(0.0, 8.0),
		mezzo + Vector2(22.0, -8.0)]), Stile.C_FRECCIA, 6.0, true)


## Quanto si vede il testo del cuore, da 0 a 1.
func attenua_il_cuore(quanto: float) -> void:
	_cuore.modulate.a = quanto


## Quanto e alto il testo del cuore, in punti del gioco.
func alto_del_cuore() -> float:
	_cuore.size.x = get_viewport().get_visible_rect().size.x - 2.0 * Stile.MARGINE_DELLA_RUN
	return _cuore.get_combined_minimum_size().y


## La cima della cupola nella vista strati, in punti del disegno.
static func cima_della_cupola(t: float, strati: int) -> float:
	var p := CameraDellaStella.parametri(t, strati)
	var raggio := CameraDellaStella.bordi(t, strati)[strati]
	return CameraDellaStella.proietta(Vector3(0, raggio, -strati * CameraDellaStella.PASSO), p)["punto"].y


## Segue la camera: ogni riga a meta del suo anello, al posto che da la proiezione (R-COS-1995), e la vista compare
## entrando. "su" porta i punti del disegno sullo schermo; cio che sale sopra "sotto_l_intestazione" non si vede.
func segui(t: float, strati: int, su: float, sotto_l_intestazione: float) -> void:
	var quanto := smoothstep(0.65, 1.0, minf(t, 1.0))
	modulate.a = quanto
	visible = quanto > 0.01
	if not visible:
		return
	var larghezza := get_viewport().get_visible_rect().size.x
	var bottone := minf(Stile.LARGHEZZA_DEL_BOTTONE_DELLO_STRATO, larghezza * Stile.PARTE_DEL_BOTTONE_DELLO_STRATO)
	var raggi := CameraDellaStella.bordi(t, strati)
	for i in _ordine.size():
		var r: Dictionary = righe[_ordine[i]]
		var riga: HBoxContainer = r["riga"]
		r["bottone"].custom_minimum_size = Vector2(bottone, Stile.ALTEZZA_DEL_BOTTONE_DELLO_STRATO)
		var centro := CameraDellaStella.posto_dello_strato(i, t, strati, raggi).y * su
		var alta := Stile.ALTEZZA_DEL_BOTTONE_DELLO_STRATO
		riga.position = Vector2(Stile.MARGINE_DELLA_RUN, centro - alta / 2.0)
		riga.size = Vector2(larghezza - 2.0 * Stile.MARGINE_DELLA_RUN, alta)
		# Scendendo oltre gli strati, una riga che salirebbe sopra l'intestazione sparisce.
		riga.visible = t <= 1.0 or riga.position.y >= sotto_l_intestazione - 8.0
		if i == 0:
			indietro.position = Vector2((larghezza - indietro.size.x) / 2.0, riga.position.y - indietro.size.y)
			indietro.visible = indietro.position.y >= sotto_l_intestazione - 8.0
	var alto := alto_del_cuore()
	_cuore.size = Vector2(larghezza - 2.0 * Stile.MARGINE_DELLA_RUN, alto)
	_cuore.position = Vector2(Stile.MARGINE_DELLA_RUN, cima_della_cupola(t, strati) * su + STACCO_DAL_BORDO_DEL_CUORE)
