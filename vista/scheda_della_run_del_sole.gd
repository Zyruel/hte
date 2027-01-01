class_name SchedaDellaRunDelSole
extends SchedaDelleZone
## Il pannello della run del Sole, dopo l'accensione (scelta di design "Solo il Disco", motivo "Conta solo il disco"): la
## scheda Stella sparisce, perche il Sole non fonde niente (R-COS-607), e resta il disco guidato. In cima la polvere della
## zona che la riceve e quanta ne arriva al secondo, e il gas, che dura finche c'e un gigante da costruire (R-COS-610);
## poi una riga per zona, come la scheda Disco del capitolo 5: il nome e il livello, la fila dei corpi a tacche
## (LineaDellaFila), il corpo di adesso con la massa del nucleo su quella del corpo, e il bottone con il costo in polvere.
## La zona che non riceve la polvere ha il bottone spento, con il perche (R-COS-608). A run completata lo dice
## l'avviso del foglio (foglio_del_sole.gd), con il bottone quando ci sono tutti i corpi (R-COS-612). Legge la logica
## (partita.run_del_sole) senza rifare i conti (R-GEN-327). Cio che ha in comune con la scheda Disco sta in
## scheda_delle_zone.gd.


static func nuova(la_partita: Partita, dopo: Callable) -> SchedaDellaRunDelSole:
	var s := SchedaDellaRunDelSole.new()
	s._prepara(la_partita, dopo)
	return s


func _sistema() -> RefCounted:
	return partita.run_del_sole


func _le_zone() -> Array:
	return RunDelSole.ZONE


func _linea(zona: String) -> Control:
	return LineaDellaFila.nuova(zona)


func aggiorna(quanti_: int) -> void:
	quanti = quanti_
	var r := partita.run_del_sole
	if not r.attiva:
		return
	var attiva := r.zona_attiva()
	_polvere.text = "Polvere %s" % numero(r.polvere_disponibile(attiva))
	_al_secondo.text = "+%s al secondo" % _piccolo(r.polvere_al_secondo_adesso())
	_gas.text = ("Gas: c'è finché resta un gigante da costruire; la polvere va alla zona fredda." if not r.gas_finito()
		else "Gas finito: i giganti sono fatti, la polvere va alla zona calda.")
	for zona in _zone:
		var z: Dictionary = _zone[zona]
		_scrivi_il_nome(zona, r.livelli[zona])
		var c := r.corpo_di_adesso(zona)
		var fatti := r.corpi_fatti(zona)
		var parte := 0.0
		if c.is_empty():
			z["info"].text = "Fila finita: %d corpi" % fatti
		else:
			parte = float(c["massa_del_nucleo"]) / float(c["massa_del_corpo"])
			var m: float = c["massa_del_corpo"]
			z["info"].text = "Adesso: %s · %s di %s masse terrestri" % [Nomi.voce(c["nome"]),
				massa_scritta(c["massa_del_nucleo"], m), massa_scritta(m, m)]
		z["linea"].mostra(fatti, parte)
		if zona != attiva:
			var b: Button = z["bottone"]
			b.disabled = true
			var perche := "poi" if zona == RunDelSole.CALDA else "finita"
			Stile.scrivi_nel_bottone(b, perche, _costo_scritto(zona, _da_mostrare(_quanti_per(zona))), 0.0)
			continue
		_scrivi_il_bottone(zona, r.polvere_disponibile(zona))


## La massa di un nucleo con i decimali che servono al suo corpo: almeno tre cifre significative e un decimale, perche
## le lune e i pianeti nani pesano pochi centesimi o millesimi della Terra e Giove 317,8. Si taglia e non si arrotonda: il
## nucleo non arriva alla massa del corpo prima che il corpo sia fatto.
static func massa_scritta(x: float, del_corpo: float) -> String:
	var cifre := clampi(2 - floori(log(del_corpo) / log(10.0) + 1e-9), 3 if del_corpo < 1.0 else 1, 8)
	var unita := pow(10.0, cifre)
	return (("%." + str(cifre) + "f") % (floorf(x * unita + 1e-6) / unita)).replace(".", ",")


## La polvere al secondo del Sole e un numero molto piccolo: sotto un centesimo con tre cifre
## significative, perche "0,00" direbbe che non arriva niente.
static func _piccolo(x: float) -> String:
	if x <= 0.0 or x >= 0.01:
		return numero(x)
	var cifre := clampi(2 - floori(log(x) / log(10.0)), 3, 8)
	return (("%." + str(cifre) + "f") % x).replace(".", ",")
