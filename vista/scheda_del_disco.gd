class_name SchedaDelDisco
extends SchedaDelleZone
## La scheda Disco del pannello dei generatori (capitolo 5, scelta di design "A: due schede", motivo "Spazio per i
## nuclei"): la polvere del disco e quanta ne arriva al secondo, il gas che resta con la sua barra, e le due zone come
## righe di generatore, con il nome e il livello, la linea a tacche del nucleo (LineaDelNucleo), la massa e il pianeta
## che nascerebbe adesso, e a destra il bottone per comprare, con il costo in polvere (R-COS-593, R-COS-833, R-COS-834).
## Legge la logica (partita.disco, disco.gd) senza rifare i conti (R-GEN-327). Prima dell'accensione dice che il disco
## nasce con la stella. Cio che ha in comune con la run del Sole sta in scheda_delle_zone.gd.

var _barra_del_gas := Control.new()
var _prima := Stile.testo("Il disco nasce quando la stella si accende: dalla sua polvere crescono i nuclei dei pianeti.")


static func nuova(la_partita: Partita, dopo: Callable) -> SchedaDelDisco:
	var s := SchedaDelDisco.new()
	s._prepara(la_partita, dopo)
	return s


## Le righe della finestra: il titolo e questa scheda, che scorre.
func righe_della_finestra() -> Array:
	return [Stile.testo("Disco", "Titolo"), self]


func _sistema() -> RefCounted:
	return partita.disco


func _le_zone() -> Array:
	return Disco.ZONE


func _linea(zona: String) -> Control:
	return LineaDelNucleo.nuova(zona)


func _sotto_il_gas() -> void:
	_barra_del_gas.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DELLA_BARRA_DEL_GAS)
	_barra_del_gas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barra_del_gas.draw.connect(_disegna_la_barra_del_gas)
	add_child(_barra_del_gas)
	add_child(_prima)


func aggiorna(quanti_ := 1) -> void:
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
	_polvere.text = "Polvere %s" % numero(d.polvere_disponibile())
	_al_secondo.text = "+%s al secondo" % numero(d.polvere_al_secondo)
	_gas.text = ("Gas: %s" % _durata(d.gas_che_resta())) if not d.gas_finito() \
		else "Gas finito: la zona fredda cresce solo verso il %s." % Nomi.voce(Disco.MONDO_OCEANICO).to_lower()
	Stile.ridisegna_se_cambia(_barra_del_gas, [d.fine_del_gas, d.gas_che_resta()])
	for zona in _zone:
		var z: Dictionary = _zone[zona]
		_scrivi_il_nome(zona, d.livelli[zona])
		z["linea"].mostra(d.massa[zona], d.voce[zona], d.gas_finito())
		var pianeta: String = Nomi.voce(d.voce[zona]) if d.voce[zona] != "" else "nessun pianeta"
		# La massa per difetto: "1,00" solo quando il nucleo e davvero arrivato al gradino.
		z["info"].text = "Nucleo %s masse terrestri · al reset: %s" % [numero(floorf(d.massa[zona] * 100.0) / 100.0), pianeta]
		_scrivi_il_bottone(zona, d.polvere_disponibile())


func _disegna_la_barra_del_gas() -> void:
	var d := partita.disco
	Stile.disegna_una_barra(_barra_del_gas, Rect2(Vector2.ZERO, _barra_del_gas.size),
		d.gas_che_resta() / d.fine_del_gas if d.fine_del_gas > 0.0 else 0.0, Stile.C_GAS, Stile.C_STRADA)


## Il gas che resta, in minuti e secondi: "1:20".
static func _durata(secondi: float) -> String:
	var s := ceili(secondi)
	return "%d:%02d" % [s / 60, s % 60]
