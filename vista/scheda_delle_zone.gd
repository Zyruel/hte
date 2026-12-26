class_name SchedaDelleZone
extends VBoxContainer
## Cio che hanno in comune la scheda Disco del capitolo 5 (scheda_del_disco.gd) e il pannello della run del Sole
## (scheda_della_run_del_sole.gd): in cima la polvere e quanta ne arriva al secondo, sotto il gas, poi una riga per
## zona con il nome e il livello, una riga di testo, la linea a tacche e a destra il bottone che compra con la polvere.
## Chi la estende dice da dove vengono i numeri (_sistema), in che ordine stanno le zone (_le_zone) e quale linea ha
## una zona (_linea), e scrive i suoi testi in aggiorna().

var partita: Partita
## Chiamata dopo un acquisto, perche l'interfaccia si aggiorni tutta.
var dopo_l_acquisto: Callable
## Il selettore del pannello vale anche qui: 1, 10, o 0 per Max (R-GEN-311).
var quanti := 1
var _polvere := Stile.testo("")
var _al_secondo := Stile.testo("", "TestoPiccolo")
var _gas := Stile.testo("", "TestoPiccolo")
var _zone := {}


## Chi fa i conti della scheda: il disco (Disco) o la run del Sole (RunDelSole). Tutti e due hanno costo,
## puo_comprare, quanti_al_massimo e secondi_per_pagare di una zona.
func _sistema() -> RefCounted:
	return null


func _le_zone() -> Array:
	return []


## La linea a tacche di una zona.
func _linea(_zona: String) -> Control:
	return null


## Cio che una scheda ha in piu tra il gas e le zone.
func _sotto_il_gas() -> void:
	pass


func _prepara(la_partita: Partita, dopo: Callable) -> void:
	partita = la_partita
	dopo_l_acquisto = dopo
	add_theme_constant_override("separation", Stile.SPAZIO_NEL_DISCO)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var riga := HBoxContainer.new()
	_polvere.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga.add_child(_polvere)
	_al_secondo.modo = TestoConTasselli.Modo.INTERO
	riga.add_child(_al_secondo)
	add_child(riga)
	add_child(_gas)
	_sotto_il_gas()
	for zona in _le_zone():
		_aggiungi_la_zona(zona)


## Una zona: in alto il nome con il livello e, sotto, la sua riga di testo, con il bottone a destra; sotto ancora la
## linea a tacche, larga tutta la riga, perche i nomi dei gradini ci stiano anche sul telefono.
func _aggiungi_la_zona(zona: String) -> void:
	var riga := VBoxContainer.new()
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_ZONA)
	var sopra := HBoxContainer.new()
	var testi := VBoxContainer.new()
	testi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	testi.add_theme_constant_override("separation", Stile.SPAZIO_NEI_TESTI_DELLA_ZONA)
	var nome := Stile.cella("")
	var info := Stile.testo("", "TestoPiccolo")
	testi.add_child(nome)
	testi.add_child(info)
	sopra.add_child(testi)
	var compra := Stile.bottone_a_due_righe(true)
	BottoneAFacce.vesti(compra, BottoneAFacce.Veste.ARANCIO)
	compra.pressed.connect(func(): _compra(zona))
	sopra.add_child(compra)
	riga.add_child(sopra)
	var linea := _linea(zona)
	riga.add_child(linea)
	add_child(riga)
	_zone[zona] = {"riga": riga, "nome": nome, "linea": linea, "info": info, "bottone": compra}


func _quanti_per(zona: String) -> int:
	return _sistema().quanti_al_massimo(zona) if quanti == 0 else quanti


func _compra(zona: String) -> void:
	partita.compra_zona(zona, _quanti_per(zona))
	if dopo_l_acquisto.is_valid():
		dopo_l_acquisto.call()


func _scrivi_il_nome(zona: String, livello: int) -> void:
	_zone[zona]["nome"].text = "%s · Liv. %d" % ["Zona calda" if zona == Disco.CALDA else "Zona fredda", livello]


## Quanti livelli dice il bottone: almeno 1, anche quando Max non ne puo pagare nessuno. "quanti" e cio che rende
## _quanti_per, che si chiede una volta sola.
static func _da_mostrare(quanti_adesso: int) -> int:
	return maxi(quanti_adesso, 1)


func _costo_scritto(zona: String, mostra: int) -> String:
	return "%s polvere" % _numero(_sistema().costo(zona, mostra))


## Il bottone di una zona che puo comprare: acceso se la polvere basta, se no con l'attesa e la parte gia pagata.
func _scrivi_il_bottone(zona: String, polvere: float) -> void:
	var sistema := _sistema()
	var b: Button = _zone[zona]["bottone"]
	var quanti_adesso := _quanti_per(zona)
	var mostra := _da_mostrare(quanti_adesso)
	var costo := _costo_scritto(zona, mostra)
	b.disabled = quanti_adesso == 0 or not sistema.puo_comprare(zona, mostra)
	if b.disabled:
		var secondi: float = sistema.secondi_per_pagare(zona, mostra)
		var sopra := ("tra " + Interfaccia._durata_breve(secondi)) if not is_inf(secondi) else "+%d" % mostra
		Stile.scrivi_nel_bottone(b, sopra, costo, clampf(polvere / sistema.costo(zona, mostra), 0.0, 1.0))
	else:
		Stile.scrivi_nel_bottone(b, "+%d" % mostra, costo)


## La polvere e le masse sono numeri piccoli: due decimali sotto 1, un decimale sotto 100, poi interi come gli altri
## numeri del gioco.
static func _numero(x: float) -> String:
	if x < 1.0:
		return ("%.2f" % x).replace(".", ",")
	if x < 100.0:
		return Stile.decimale(x)
	return NumeroGrande.da(floorf(x)).testo()
