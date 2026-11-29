class_name SchedaDelDisco
extends VBoxContainer
## La scheda Disco del pannello dei generatori (capitolo 5, scelta di design "A: due schede", motivo "Spazio per i
## nuclei"): la polvere del disco e quanta ne arriva al secondo, il gas che resta con la sua barra, e le due zone come
## righe di generatore, con il nome e il livello, la linea a tacche del nucleo (LineaDelNucleo), la massa e il pianeta
## che nascerebbe adesso, e a destra il bottone per comprare, con il costo in polvere (R-COS-593, R-COS-833, R-COS-834).
## Legge la logica (partita.disco, disco.gd) senza rifare i conti (R-GEN-327). Prima dell'accensione dice che il disco
## nasce con la stella.

var partita: Partita
## Chiamata dopo un acquisto, perche l'interfaccia si aggiorni tutta.
var dopo_l_acquisto: Callable
var _polvere := Stile.testo("")
var _al_secondo := Stile.testo("", "TestoPiccolo")
var _gas := Stile.testo("", "TestoPiccolo")
var _barra_del_gas := Control.new()
var _prima := Stile.testo("Il disco nasce quando la stella si accende: dalla sua polvere crescono i nuclei dei pianeti.")
var _zone := {}


static func nuova(la_partita: Partita, dopo: Callable) -> SchedaDelDisco:
	var s := SchedaDelDisco.new()
	s.partita = la_partita
	s.dopo_l_acquisto = dopo
	s._costruisci()
	return s


func _costruisci() -> void:
	add_theme_constant_override("separation", Stile.SPAZIO_NEL_DISCO)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var riga := HBoxContainer.new()
	_polvere.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga.add_child(_polvere)
	_al_secondo.modo = TestoConTasselli.Modo.INTERO
	riga.add_child(_al_secondo)
	add_child(riga)
	add_child(_gas)
	_barra_del_gas.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DELLA_BARRA_DEL_GAS)
	_barra_del_gas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barra_del_gas.draw.connect(_disegna_la_barra_del_gas)
	add_child(_barra_del_gas)
	add_child(_prima)
	for zona in Disco.ZONE:
		_aggiungi_la_zona(zona)


## Una zona: in alto il nome con il livello e, sotto, la massa e il pianeta, con il bottone a destra; sotto ancora la
## linea a tacche, larga tutta la riga, perche i nomi dei gradini ci stiano anche sul telefono.
func _aggiungi_la_zona(zona: String) -> void:
	var riga := VBoxContainer.new()
	riga.add_theme_constant_override("separation", 4)
	var sopra := HBoxContainer.new()
	var testi := VBoxContainer.new()
	testi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	testi.add_theme_constant_override("separation", 2)
	var nome := Stile.cella("")
	var info := Stile.testo("", "TestoPiccolo")
	testi.add_child(nome)
	testi.add_child(info)
	sopra.add_child(testi)
	var compra := Stile.bottone_a_due_righe(true)
	compra.pressed.connect(func(): _compra(zona))
	sopra.add_child(compra)
	riga.add_child(sopra)
	var linea := LineaDelNucleo.nuova(zona)
	riga.add_child(linea)
	add_child(riga)
	_zone[zona] = {"riga": riga, "nome": nome, "linea": linea, "info": info, "bottone": compra}


## Il selettore del pannello vale anche qui: 1, 10, o 0 per Max (R-GEN-311).
var quanti := 1


func _quanti_per(zona: String) -> int:
	return partita.disco.quanti_al_massimo(zona) if quanti == 0 else quanti


func _compra(zona: String) -> void:
	partita.compra_zona(zona, _quanti_per(zona))
	if dopo_l_acquisto.is_valid():
		dopo_l_acquisto.call()


func aggiorna(quanti_: int) -> void:
	quanti = quanti_
	var d := partita.disco
	var acceso := d.attivo and partita.fase == Partita.Fase.ACCESA
	_prima.visible = not acceso
	for nodo in [_polvere.get_parent(), _gas, _barra_del_gas]:
		nodo.visible = acceso
	for zona in _zone:
		_zone[zona]["riga"].visible = acceso
	if not acceso:
		return
	_polvere.text = "Polvere %s" % _numero(d.polvere_disponibile())
	_al_secondo.text = "+%s al secondo" % _numero(d.polvere_al_secondo)
	_gas.text = ("Gas: %s" % _durata(d.gas_che_resta())) if not d.gas_finito() \
		else "Gas finito: la zona fredda cresce solo verso il %s." % Nomi.voce(Disco.MONDO_OCEANICO).to_lower()
	_barra_del_gas.queue_redraw()
	for zona in _zone:
		var z: Dictionary = _zone[zona]
		z["nome"].text = "%s · Liv. %d" % ["Zona calda" if zona == Disco.CALDA else "Zona fredda", d.livelli[zona]]
		z["linea"].mostra(d.massa[zona], d.voce[zona], d.gas_finito())
		var pianeta: String = Nomi.voce(d.voce[zona]) if d.voce[zona] != "" else "nessun pianeta"
		# La massa per difetto: "1,00" solo quando il nucleo e davvero arrivato al gradino.
		z["info"].text = "Nucleo %s masse terrestri · al reset: %s" % [_numero(floorf(d.massa[zona] * 100.0) / 100.0), pianeta]
		var mostra := maxi(_quanti_per(zona), 1)
		var costo := "%s polvere" % _numero(d.costo(zona, mostra))
		var b: Button = z["bottone"]
		b.disabled = not d.puo_comprare(zona, mostra) or _quanti_per(zona) == 0
		if b.disabled:
			var secondi := d.secondi_per_pagare(zona, mostra)
			var sopra := ("tra " + Interfaccia._durata_breve(secondi)) if not is_inf(secondi) else "+%d" % mostra
			Stile.scrivi_nel_bottone(b, sopra, costo, clampf(d.polvere_disponibile() / d.costo(zona, mostra), 0.0, 1.0))
		else:
			Stile.scrivi_nel_bottone(b, "+%d" % mostra, costo)


func _disegna_la_barra_del_gas() -> void:
	var d := partita.disco
	var w := _barra_del_gas.size.x
	var h := _barra_del_gas.size.y
	_barra_del_gas.draw_rect(Rect2(0, 0, w, h), Stile.C_FONDO)
	if d.fine_del_gas > 0.0:
		_barra_del_gas.draw_rect(Rect2(0, 0, w * d.gas_che_resta() / d.fine_del_gas, h), Stile.C_GAS)


## La polvere e le masse sono numeri piccoli: due decimali sotto 1, un decimale sotto 100, poi interi come gli altri
## numeri del gioco.
static func _numero(x: float) -> String:
	if x < 1.0:
		return ("%.2f" % x).replace(".", ",")
	if x < 100.0:
		return Stile.decimale(x)
	return NumeroGrande.da(floorf(x)).testo()


## Il gas che resta, in minuti e secondi: "1:20".
static func _durata(secondi: float) -> String:
	var s := ceili(secondi)
	return "%d:%02d" % [s / 60, s % 60]
