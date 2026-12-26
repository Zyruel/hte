class_name ElencoDelleNovita
extends VBoxContainer
## Le novita di piu versioni nel foglio delle Novita (R-GEN-542): una versione alla volta e aperta, la piu recente
## all'apertura; le altre stanno chiuse, con la loro data, e un tocco ne apre una.

## Si e aperta un'altra versione e l'altezza e cambiata: chi ha il foglio lo rimisura, e tiene in vista la testa
## toccata, che chiudendo la versione di sopra sale.
signal cambiata(testa: Button)

## La testa di ogni versione, da toccare, e le sue voci, nell'ordine delle versioni.
var teste: Array[Button] = []
var voci: Array[VBoxContainer] = []


## "versioni" sono quelle di Novita.VERSIONI: versione, data e voci.
func _init(versioni: Array) -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", Stile.SPAZIO_NELLA_FINESTRA)
	for v in versioni:
		var testa := Finestre.riga_del_foglio("%s · %s" % [Novita.titolo(v["versione"]), v["data"]])
		var corpo := VBoxContainer.new()
		corpo.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_FINESTRA)
		for voce in v["voci"]:
			corpo.add_child(Stile.testo("• " + Nomi.nel_testo(voce)))
		testa.draw.connect(func(): Stile.disegna_la_punta(testa, corpo.visible))
		testa.pressed.connect(apri.bind(teste.size()))
		teste.append(testa)
		voci.append(corpo)
		add_child(testa)
		add_child(corpo)
	_mostra(0)


## Apre la versione "quale" e chiude le altre; toccata quella gia aperta non succede niente.
func apri(quale: int) -> void:
	if voci[quale].visible:
		return
	_mostra(quale)
	cambiata.emit(teste[quale])


func _mostra(quale: int) -> void:
	for i in voci.size():
		voci[i].visible = i == quale
		teste[i].queue_redraw()
