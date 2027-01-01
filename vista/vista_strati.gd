class_name VistaStrati
extends Control
## Gli acquisti della Run a due viste (R-COS-2427, R-COS-2396, R-COS-2257): la meta destra della stella esce da sinistra, e
## da ogni strato un filo porta alla sua riga, a destra. Una riga per generatore, dall'Accrescimento in dentro, sempre con
## gli stessi posti: in alto il nome e il livello, con la linea che si riempie fino al raddoppio; poi i potenziamenti
## attivi; sotto, a sinistra la pietra dell'elemento che fa con quanto ce n'e e quanto ne arriva al secondo, e a destra,
## tutti in colonna, il bottone con il prezzo o tra quanto si compra. L'ultima riga e del cuore, dove si ferma l'ultimo
## prodotto. Quali generatori ci sono e quali sono accesi lo dice la logica (StratiDellaRun), e qui non si fanno conti
## (R-GEN-327).

const CL := preload("res://logica/cattura_lenta.gd")
## Le misure del disegno, su uno schermo largo 720: dove finisce il filo e comincia la riga, dove il filo si piega.
const INIZIO_DELLA_RIGA := 378.0
const FINE_DEL_FILO := 370.0
const PIEGA_DEL_FILO := 354.0
const SPESSORE_DEL_FILO := 2.8
const RAGGIO_DEL_CAPO := 7.2
const MARGINE_A_DESTRA := 24.0
## La distanza tra due righe, quando ci stanno: con poche, piu larga.
const PASSO_CON_POCHE := 260.0
const PASSO_CON_TANTE := 220.0
## Una riga, dall'alto: il nome e il livello, i potenziamenti, la pietra con la scorta, quanto ne arriva al secondo.
const ALTEZZA_DEL_NOME := 36.0
## La linea che si riempie fino al raddoppio, con lo spazio sopra e sotto.
const ALTEZZA_DELLA_LINEA := 8.0
const ALTEZZA_DEI_POTENZIAMENTI := 28.0
const ALTEZZA_DELLA_SCORTA := 44.0
const ALTEZZA_DEL_PRODOTTO := 28.0
const SOPRA_I_POTENZIAMENTI := ALTEZZA_DEL_NOME + ALTEZZA_DELLA_LINEA
const SOPRA_LA_SCORTA := SOPRA_I_POTENZIAMENTI + ALTEZZA_DEI_POTENZIAMENTI
## Quanto una riga sta sopra il centro della sua pietra, e quanto scende sotto.
const SOPRA_LA_PIETRA := SOPRA_LA_SCORTA + ALTEZZA_DELLA_SCORTA / 2.0
const SOTTO_LA_PIETRA := ALTEZZA_DELLA_SCORTA / 2.0 + ALTEZZA_DEL_PRODOTTO
## Dove sta il centro delle righe, sul disegno, quando ce n'e il posto.
const CENTRO_DELLE_RIGHE := 756.0
## Il bottone, uguale in tutte le righe (R-COS-2427): ci sta il costo piu lungo, "9,99e99" con la sua pietra. E piu basso
## di un dito, e prende il tocco anche fuori dalla sua faccia: a sinistra, sopra, a destra e sotto.
const BOTTONE := Vector2(146.0, 54.0)
const TOCCO_IN_PIU := [8.0, 12.0, MARGINE_A_DESTRA, 14.0]
## Lo spazio tra cio che sta a sinistra e la colonna del bottone.
const STACCO_DALLA_COLONNA := 6.0
## Dove comincia il numero dopo la pietra: li sotto comincia anche quanto ne arriva al secondo.
const DOPO_LA_PIETRA := 55.0
## Quanto scende la prima riga di "quando", per stare a meta della scorta.
const RIENTRO_DEL_QUANDO := 8.0

var ui: Interfaccia
var partita: Partita
var indietro := Button.new()
## Per ogni generatore che ha una riga, per indice: {riga, nome, potenziamenti, livello,
## titolo, prodotto, quando, bottone, spento}; la cattura lenta ha anche "interruttore".
var righe := {}
## Cio che e arrivato mentre il giocatore era via, per elemento: finche non e vuoto le righe dicono quello, e non si
## compra (mentre_eri_via.gd).
var arrivati := {}:
	set(nuovi):
		arrivati = nuovi
		_posto = []
## I generatori delle righe, dall'Accrescimento in dentro.
var _ordine: Array = []
var _fili := Control.new()
var _lampo := LampoDellAcquisto.new()
## Dove vanno i fili, [punto sulla stella, altezza della riga, quanto si vede], e il posto con cui sono stati contati.
var _capi: Array = []
## Dove stava ogni riga, per generatore: con uno strato nuovo le altre scivolano da li (R-COS-2411).
var _altezze := {}
var _altezze_di_prima := {}
var _posto: Array = []


func _init(l_interfaccia: Interfaccia) -> void:
	ui = l_interfaccia
	partita = ui.partita
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fili.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fili.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fili.draw.connect(_disegna_i_fili)
	add_child(_fili)
	add_child(_lampo)
	Stile.senza_lastra(indietro)
	indietro.size = Vector2(Stile.LARGHEZZA_DEL_BOTTONE_INDIETRO, Stile.ALTEZZA_DEL_BOTTONE_IN_FONDO)
	indietro.draw.connect(_disegna_il_ritorno)
	indietro.pressed.connect(func(): ui.camera_della_run.vai(0.0))
	indietro.gui_input.connect(func(e): ui.trascina_da_un_bottone(indietro, e))
	add_child(indietro)


## Riscrive le righe; le rifa quando cambiano i generatori che si vedono.
func aggiorna() -> void:
	Passi.falli(passi_dell_aggiornamento())


## Lo stesso lavoro diviso, un passo per riga, per farne poco a ogni fotogramma (R-GEN-556).
func passi_dell_aggiornamento() -> Array[Callable]:
	var passi: Array[Callable] = [_controlla_le_righe]
	for i in StratiDellaRun.strati_visibili(partita).size() + 1:
		passi.append(_aggiorna_la_riga.bind(i))
	return passi


func _controlla_le_righe() -> void:
	var ordine := [0] + StratiDellaRun.strati_visibili(partita)
	if ordine != _ordine:
		_rifai_le_righe(ordine)


func _rifai_le_righe(ordine: Array) -> void:
	for k in righe:
		ui.lascia_il_dito_di(righe[k]["riga"])
		righe[k]["riga"].queue_free()
	righe.clear()
	_altezze_di_prima = _altezze.duplicate()
	_ordine = ordine
	_posto = []
	for k in ordine:
		_aggiungi_la_riga(k)


## La riga e un bottone senza lastra che apre la scheda del generatore (R-COS-1377), con dentro i suoi pezzi: dove stanno
## lo dice _posa_la_riga.
func _aggiungi_la_riga(k: int) -> void:
	var riga := Button.new()
	Stile.senza_lastra(riga)
	riga.pressed.connect(func(): ui.apri_la_scheda(k))
	riga.gui_input.connect(func(e): ui.trascina_da_un_bottone(riga, e))
	var nome := TestoConTasselli.nuovo(Nomi.generatore_breve(k), "NomeDelloStrato", TestoConTasselli.Modo.INTERO)
	nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	riga.add_child(nome)
	var potenziamenti := PotenziamentiDelloStrato.new()
	riga.add_child(potenziamenti)
	var livello := LivelloDelloStrato.new()
	riga.add_child(livello)
	var titolo := TestoConTasselli.nuovo("", "Scorta", TestoConTasselli.Modo.INTERO)
	titolo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	titolo.stacco_dopo_il_tassello = Stile.STACCO_TRA_TASSELLO_E_SCORTA
	riga.add_child(titolo)
	var prodotto := TestoConTasselli.nuovo("", "NellaRiga", TestoConTasselli.Modo.INTERO)
	prodotto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	riga.add_child(prodotto)
	var quando := TestoConTasselli.nuovo("", "NellaRiga", TestoConTasselli.Modo.A_CAPO)
	quando.mouse_filter = Control.MOUSE_FILTER_IGNORE
	riga.add_child(quando)
	# La cattura lenta si accende e si spegne nella sua riga (R-COS-2409).
	var interruttore: Interruttore = null
	if k == CL.INDICE:
		interruttore = Interruttore.new(partita, "cattura_auto", "auto", true)
		interruttore.gui_input.connect(func(e): ui.trascina_da_un_bottone(interruttore, e))
		riga.add_child(interruttore)
	var compra := _bottone_dello_strato()
	compra.pressed.connect(func(): _compra(k))
	compra.gui_input.connect(func(e): ui.trascina_da_un_bottone(compra, e))
	riga.add_child(compra)
	add_child(riga)
	righe[k] = {"riga": riga, "nome": nome, "potenziamenti": potenziamenti, "livello": livello, "titolo": titolo,
		"prodotto": prodotto, "quando": quando, "bottone": compra, "interruttore": interruttore, "spento": false}


## Un bottone che si tocca anche un poco fuori dalla sua faccia.
class BottoneDelPrezzo extends Button:
	func _has_point(punto: Vector2) -> bool:
		return Rect2(Vector2.ZERO, size).grow_individual(TOCCO_IN_PIU[0], TOCCO_IN_PIU[1], TOCCO_IN_PIU[2],
			TOCCO_IN_PIU[3]).has_point(punto)


## Il bottone con il solo prezzo (R-COS-2396).
static func _bottone_dello_strato() -> Button:
	var b := BottoneDelPrezzo.new()
	b.focus_mode = Control.FOCUS_NONE
	BottoneAFacce.vesti(b, BottoneAFacce.Veste.ARANCIO)
	var prezzo := TestoConTasselli.nuovo("", "CostoDelloStrato", TestoConTasselli.Modo.INTERO)
	prezzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prezzo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	prezzo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prezzo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prezzo.add_theme_color_override("font_color", Stile.C_SU_ACCENTO)
	b.add_child(prezzo)
	b.set_meta("prezzo", prezzo)
	return b


## L'elemento di una riga: quello che il generatore fa. Vuoto per la cattura lenta che non ha ancora fatto niente.
func _elemento_della_riga(k: int) -> String:
	if k != CL.INDICE:
		return Partita.dati_del_generatore(k)["produce"]
	var produzione := partita.produzione_degli_elementi(k)
	return "" if produzione.is_empty() else String(produzione[0][0])


## La riga al posto i, dall'Accrescimento in dentro. Tra un passo e l'altro le righe possono essere diventate di meno.
func _aggiorna_la_riga(i: int) -> void:
	if i >= _ordine.size():
		return
	var k: int = _ordine[i]
	var r: Dictionary = righe[k]
	var acceso := partita.generatore_acceso(k)
	var elemento := _elemento_della_riga(k)
	var titolo: TestoConTasselli = r["titolo"]
	if not arrivati.is_empty():
		_scrivi_cio_che_e_arrivato(k, elemento)
		return
	r["potenziamenti"].visible = acceso
	r["livello"].visible = acceso
	if acceso:
		_scrivi_il_livello(k)
		r["potenziamenti"].mostra(Potenziamenti.attivi(partita, k), r["livello"].largo_del_raddoppio())
	if elemento == "":
		titolo.text = ""
	else:
		# Il prodotto dell'ultimo generatore resta nel cuore e non si spende: si dice quanto se n'e fatto.
		var quanto := partita.quantita_prodotta(elemento) if i == _ordine.size() - 1 else partita.disponibile(elemento)
		titolo.text = "%s %s" % [Nomi.numero(elemento), quanto.testo()]
	var compra: Button = r["bottone"]
	var si_compra := acceso and partita.puo_comprare(k, 1)
	if r["interruttore"] != null:
		r["interruttore"].aggiorna(acceso)
	var al_secondo := ""
	var quando := ""
	if acceso:
		var produzione := partita.produzione_degli_elementi(k)
		if not produzione.is_empty() and not produzione[0][1].e_zero():
			al_secondo = "+%s/s" % produzione[0][1].testo()
		if not si_compra:
			var secondi := partita.secondi_per_pagare(k, 1)
			if not is_inf(secondi):
				quando = "tra " + Interfaccia._durata_breve(secondi)
	else:
		# Uno strato spento dice perche (R-COS-1959).
		quando = StratiDellaRun.perche_spento(partita, k)
	r["prodotto"].text = al_secondo
	r["quando"].visible = not si_compra
	r["quando"].horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if acceso else HORIZONTAL_ALIGNMENT_LEFT
	if r["spento"] == acceso:
		r["spento"] = not acceso
		_posto = []
	r["quando"].text = quando
	Stile.colore(r["nome"], "font_color", Stile.C_INCHIOSTRO if acceso else Stile.C_SPENTO)
	Stile.colore(titolo, "font_color", Stile.C_INCHIOSTRO if acceso else Stile.C_SPENTO)
	compra.disabled = not si_compra
	compra.visible = si_compra
	if si_compra:
		var prezzo: TestoConTasselli = compra.get_meta("prezzo")
		prezzo.text = "%s %s" % [partita.costo(k, 1).testo(), Nomi.numero(Partita.dati_del_generatore(k)["paga"])]


## Il livello del generatore k e quanto manca al prossimo raddoppio; la cattura lenta non raddoppia.
func _scrivi_il_livello(k: int) -> void:
	var raddoppio := Potenziamenti.raddoppio(partita, k)
	righe[k]["livello"].mostra(partita.livelli[k], raddoppio["prossimo"], raddoppio["quota"],
		Automatismi.generatore(partita, k))


## La riga dopo un'assenza: la pietra e quanto n'e arrivato; sotto, gli altri elementi che lo stesso generatore ha fatto
## e che non hanno una riga loro.
func _scrivi_cio_che_e_arrivato(k: int, elemento: String) -> void:
	var r: Dictionary = righe[k]
	var quanto: NumeroGrande = arrivati.get(elemento, NumeroGrande.da(0.0))
	r["titolo"].text = "%s +%s" % [Nomi.numero(elemento), quanto.testo()] if elemento != "" else ""
	Stile.colore(r["titolo"], "font_color", Stile.C_SPENTO if quanto.e_zero() else Stile.C_INCHIOSTRO)
	r["potenziamenti"].visible = false
	r["livello"].visible = false
	r["prodotto"].text = ""
	r["quando"].visible = true
	r["quando"].horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	r["quando"].text = "\n".join(_senza_riga(k).map(func(e: String) -> String:
		return "%s +%s" % [Nomi.numero(e), arrivati[e].testo()]))
	r["bottone"].visible = false


## Gli elementi arrivati senza una riga loro che si dicono nella riga del generatore k: quelli che fa lui; quelli che
## adesso non fa nessuno stanno nella riga del cuore.
func _senza_riga(k: int) -> Array:
	var con_la_riga := _ordine.map(_elemento_della_riga)
	return arrivati.keys().filter(func(e: String) -> bool:
		if e in con_la_riga or arrivati[e].e_zero():
			return false
		for altro in _ordine:
			if partita.fa_l_elemento(altro, e):
				return altro == k
		return k == _ordine[-1])


func _compra(k: int) -> void:
	if partita.compra(k, 1):
		_fai_partire_il_lampo(k)
	# La riga toccata risponde subito, il resto nei fotogrammi dopo: chi compra in fretta tocca molte volte al secondo.
	_aggiorna_la_riga(_ordine.find(k))
	ui.giro_chiesto.emit()


## Dal bottone al filo della riga, e lungo il filo fino allo strato.
func _fai_partire_il_lampo(k: int) -> void:
	var i := _ordine.find(k)
	if i >= _capi.size():
		return
	var compra: Button = righe[k]["bottone"]
	var su := ui.punto_del_disegno()
	var y: float = _capi[i][1]
	_lampo.parti(k, PackedVector2Array([compra.position + righe[k]["riga"].position + compra.size / 2.0,
		Vector2(FINE_DEL_FILO * su, y), Vector2(PIEGA_DEL_FILO * su, y), _capi[i][0]]))


## La punta e "Stella", in basso a sinistra: si torna alla stella intera.
func _disegna_il_ritorno() -> void:
	var mezzo := indietro.size.y / 2.0
	indietro.draw_polyline(PackedVector2Array([Vector2(18.0, mezzo - 14.0), Vector2(4.0, mezzo), Vector2(18.0, mezzo + 14.0)]),
		Stile.C_INCHIOSTRO, 4.8, true)
	indietro.draw_string(Stile.carattere_dei_numeri(), Vector2(36.0, mezzo + Stile.CARATTERE_TESTO * 0.35), "Stella",
		HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_TESTO, Stile.C_INCHIOSTRO)


func _disegna_i_fili() -> void:
	var su := ui.punto_del_disegno()
	for capo: Array in _capi:
		var dove: Vector2 = capo[0]
		var y: float = capo[1]
		var tinta := Color(Stile.C_INCHIOSTRO, capo[2])
		_fili.draw_polyline(PackedVector2Array([dove, Vector2(PIEGA_DEL_FILO * su, y), Vector2(FINE_DEL_FILO * su, y)]),
			tinta, SPESSORE_DEL_FILO, true)
		_fili.draw_circle(dove, RAGGIO_DEL_CAPO, tinta, true, -1.0, true)


## I centri delle pietre di "quante" righe tra "cima" e "fondo" dello schermo: attorno a "centro" se c'e posto, se no piu
## vicine tra loro.
static func altezze_delle_righe(quante: int, cima: float, fondo: float, centro: float) -> PackedFloat32Array:
	var passo := PASSO_CON_POCHE if quante <= 3 else PASSO_CON_TANTE
	var prima := cima + SOPRA_LA_PIETRA
	var ultima := maxf(fondo - SOTTO_LA_PIETRA, prima)
	passo = minf(passo, (ultima - prima) / maxi(quante - 1, 1))
	var tutto := passo * (quante - 1)
	var da := clampf(centro - tutto / 2.0, prima, ultima - tutto)
	var altezze := PackedFloat32Array()
	for i in quante:
		altezze.append(da + i * passo)
	return altezze


## Segue la camera: la vista compare entrando. "su" porta i punti del disegno sullo schermo; le righe stanno tra "cima"
## e "fondo".
func segui(t: float, strati: int, su: float, cima: float, fondo: float) -> void:
	var quanto := smoothstep(0.65, 1.0, t)
	modulate.a = quanto
	visible = quanto > 0.01
	if not visible or _ordine.is_empty():
		return
	var crescita := CameraDellaStella.crescita_di_adesso
	var posto := [strati, su, cima, fondo, _ordine.size(), crescita]
	if posto == _posto:
		return
	_posto = posto
	var larga := get_viewport().get_visible_rect().size.x - INIZIO_DELLA_RIGA * su - MARGINE_A_DESTRA
	var altezze := altezze_delle_righe(_ordine.size(), cima, fondo - _alto_l_interruttore(), CENTRO_DELLE_RIGHE * su)
	_capi.clear()
	for i in _ordine.size():
		var k: int = _ordine[i]
		var punto := CameraDellaStella.punto_della_riga(i, strati)
		var y := altezze[i]
		var si_vede := 1.0
		if crescita < 1.0:
			var prima := CameraDellaStella.strati_di_prima
			if i <= prima:
				punto = CameraDellaStella.punto_della_riga(i, prima).lerp(punto, crescita)
			else:
				si_vede = crescita
			y = lerpf(_altezze_di_prima.get(k, y), y, crescita)
		_altezze[k] = y
		_capi.append([punto * su, y, si_vede])
		righe[k]["riga"].modulate.a = si_vede
		_posa_la_riga(righe[k], Vector2(INIZIO_DELLA_RIGA * su, y), larga)
	_fili.queue_redraw()
	indietro.position = Vector2(Stile.MARGINE_DELLA_RUN, fondo - indietro.size.y)


## Quanto posto chiede sotto l'ultima riga l'interruttore della cattura lenta.
func _alto_l_interruttore() -> float:
	var interruttore: Interruttore = righe[CL.INDICE]["interruttore"] if righe.has(CL.INDICE) else null
	return interruttore.custom_minimum_size.y if interruttore != null and interruttore.visible else 0.0


## Mette i pezzi di una riga, dall'alto in basso, con la pietra centrata su "dove". I posti non dipendono dai testi, cosi
## un numero che cresce non sposta niente.
func _posa_la_riga(r: Dictionary, dove: Vector2, larga: float) -> void:
	var riga: Button = r["riga"]
	riga.position = dove - Vector2(0.0, SOPRA_LA_PIETRA)
	riga.size = Vector2(larga, SOPRA_LA_PIETRA + SOTTO_LA_PIETRA)
	var colonna := larga - BOTTONE.x
	r["nome"].size = Vector2(larga, ALTEZZA_DEL_NOME)
	r["livello"].size = Vector2(larga, SOPRA_LA_SCORTA)
	r["potenziamenti"].position = Vector2(0.0, SOPRA_I_POTENZIAMENTI)
	r["potenziamenti"].size = Vector2(larga, ALTEZZA_DEI_POTENZIAMENTI)
	# Il "+" di un'assenza prende tutta la riga e anche il margine: li non c'e altro a destra.
	var via := not arrivati.is_empty()
	r["titolo"].position = Vector2(0.0, SOPRA_LA_SCORTA)
	r["titolo"].size = Vector2(larga + MARGINE_A_DESTRA if via else colonna - STACCO_DALLA_COLONNA, ALTEZZA_DELLA_SCORTA)
	var sotto := SOPRA_LA_SCORTA + ALTEZZA_DELLA_SCORTA
	r["prodotto"].position = Vector2(DOPO_LA_PIETRA, sotto)
	r["prodotto"].size = Vector2(colonna - DOPO_LA_PIETRA, ALTEZZA_DEL_PRODOTTO)
	# Accanto alla scorta il bottone, o al suo posto tra quanto si compra; il perche di una riga spenta sta sotto il nome.
	r["bottone"].size = BOTTONE
	r["bottone"].position = Vector2(colonna, SOPRA_LA_SCORTA + (ALTEZZA_DELLA_SCORTA + ALTEZZA_DEL_PRODOTTO - BOTTONE.y) / 2.0)
	if via:
		r["quando"].position = Vector2(0.0, sotto)
	elif r["spento"]:
		r["quando"].position = Vector2(0.0, SOPRA_I_POTENZIAMENTI)
	else:
		r["quando"].position = Vector2(colonna, SOPRA_LA_SCORTA + RIENTRO_DEL_QUANDO)
	r["quando"].size = Vector2(BOTTONE.x if not via and not r["spento"] else larga, 0.0)
	var interruttore: Interruttore = r["interruttore"]
	if interruttore != null:
		interruttore.size = interruttore.custom_minimum_size
		interruttore.position = Vector2(larga - interruttore.size.x, riga.size.y)
