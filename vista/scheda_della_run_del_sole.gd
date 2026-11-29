class_name SchedaDellaRunDelSole
extends VBoxContainer
## Il pannello della run del Sole, dopo l'accensione (scelta di design "Solo il Disco", motivo "Conta solo il disco"): la
## scheda Stella sparisce, perche il Sole non fonde niente (R-COS-607), e resta il disco guidato. In cima la polvere della
## zona che la riceve e quanta ne arriva al secondo, e il gas, che dura finche c'e un gigante da costruire (R-COS-610);
## poi una riga per zona, come la scheda Disco del capitolo 5: il nome e il livello, la fila dei corpi a tacche
## (LineaDellaFila), il corpo di adesso con la massa del nucleo su quella del corpo, e il bottone con il costo in polvere.
## La zona che non riceve la polvere ha il bottone spento, con il perche (R-COS-608). A run completata lo dice il
## riquadro dell'avviso, sopra la scena, con il bottone che chiude la run (R-COS-612). Legge la logica (partita.run_del_sole) senza rifare i conti (R-GEN-327).

var partita: Partita
var dopo_l_acquisto: Callable
var _polvere := Stile.testo("")
var _al_secondo := Stile.testo("", "TestoPiccolo")
var _gas := Stile.testo("", "TestoPiccolo")
var _zone := {}
var quanti := 1


static func nuova(la_partita: Partita, dopo: Callable) -> SchedaDellaRunDelSole:
	var s := SchedaDellaRunDelSole.new()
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
	for zona in RunDelSole.ZONE:
		_aggiungi_la_zona(zona)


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
	var linea := LineaDellaFila.nuova(zona)
	riga.add_child(linea)
	add_child(riga)
	_zone[zona] = {"nome": nome, "linea": linea, "info": info, "bottone": compra}


func _quanti_per(zona: String) -> int:
	return partita.run_del_sole.quanti_al_massimo(zona) if quanti == 0 else quanti


func _compra(zona: String) -> void:
	partita.compra_zona(zona, _quanti_per(zona))
	if dopo_l_acquisto.is_valid():
		dopo_l_acquisto.call()


func aggiorna(quanti_: int) -> void:
	quanti = quanti_
	var r := partita.run_del_sole
	if not r.attiva:
		return
	var attiva := r.zona_attiva()
	_polvere.text = "Polvere %s" % SchedaDelDisco._numero(r.polvere_disponibile(attiva))
	_al_secondo.text = "+%s al secondo" % _piccolo(r.polvere_al_secondo_adesso())
	_gas.text = ("Gas: c'è finché resta un gigante da costruire; la polvere va alla zona fredda." if not r.gas_finito()
		else "Gas finito: i giganti sono fatti, la polvere va alla zona calda.")
	for zona in _zone:
		var z: Dictionary = _zone[zona]
		z["nome"].text = "%s · Liv. %d" % ["Zona calda" if zona == RunDelSole.CALDA else "Zona fredda", r.livelli[zona]]
		var c := r.corpo_di_adesso(zona)
		var fatti := r.corpi_fatti(zona)
		var parte := 0.0
		if c.is_empty():
			z["info"].text = "Fila finita: %d corpi" % fatti
		else:
			parte = float(c["massa_del_nucleo"]) / float(c["massa_del_corpo"])
			z["info"].text = "Adesso: %s · %s di %s masse terrestri" % [Nomi.voce(c["nome"]),
				SchedaDelDisco._numero(floorf(float(c["massa_del_nucleo"]) * 1000.0) / 1000.0),
				SchedaDelDisco._numero(float(c["massa_del_corpo"]))]
		z["linea"].mostra(fatti, parte)
		var b: Button = z["bottone"]
		var mostra := maxi(_quanti_per(zona), 1)
		var costo := "%s polvere" % SchedaDelDisco._numero(r.costo(zona, mostra))
		if zona != attiva:
			b.disabled = true
			var perche := "dopo i giganti" if zona == RunDelSole.CALDA else "giganti fatti"
			Stile.scrivi_nel_bottone(b, perche, costo, 0.0)
			continue
		b.disabled = not r.puo_comprare(zona, mostra) or _quanti_per(zona) == 0
		if b.disabled:
			var secondi := r.secondi_per_pagare(zona, mostra)
			var sopra := ("tra " + Interfaccia._durata_breve(secondi)) if not is_inf(secondi) else "+%d" % mostra
			Stile.scrivi_nel_bottone(b, sopra, costo, clampf(r.polvere_disponibile(zona) / r.costo(zona, mostra), 0.0, 1.0))
		else:
			Stile.scrivi_nel_bottone(b, "+%d" % mostra, costo)


## La polvere al secondo del Sole e un numero molto piccolo, circa un millesimo: sotto un centesimo con tre cifre
## significative, perche "0,00" direbbe che non arriva niente.
static func _piccolo(x: float) -> String:
	if x <= 0.0 or x >= 0.01:
		return SchedaDelDisco._numero(x)
	var cifre := clampi(2 - floori(log(x) / log(10.0)), 3, 8)
	return (("%." + str(cifre) + "f") % x).replace(".", ",")
