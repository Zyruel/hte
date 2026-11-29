class_name SchermataAlbero
extends Schermata
## L'albero del Cosmo come lista in due parti: i nodi che si comprano e quelli che si aprono con la
## metallicita totale (R-COS-739). In cima la metallicita spendibile adesso e quella dopo il reset
## (R-COS-836). Durante la run si guarda: al posto del bottone un riquadro spento dice il costo e se
## dopo il reset basta (R-COS-837); dal riepilogo si compra (R-COS-838), e in fondo c'e Nuova stella
## (R-COS-746). Un nodo al massimo ha la spunta (R-COS-839), il livello si vede a pallini (R-COS-840).
## Se si puo comprare e quanto manca lo dice la logica (Partita): qui si disegna.

## Mandato da Nuova stella: principale.gd torna alla Run, dove la run nuova parte con il primo tap.
signal nuova_stella

## Il verde di "ok al reset" e l'arancio chiaro di "mancano 5".
const C_BASTA := Color("#5fd0c4")
const C_MANCA := Color("#ffb36b")

var _spiegazione := Label.new()
var _righe: Dictionary = {}        # per ogni nodo: i suoi pezzi
var _soglie: Array = []            # per ogni soglia: Label
var _gruppi: Dictionary = {}       # per ogni gruppo: il titolo della sua sezione, e i nodi che ha
var _nuova_stella := Button.new()
var _spendibile := Label.new()
var _dopo := Label.new()
var _riquadro_dopo := PanelContainer.new()


func costruisci() -> void:
	titolo.text = "Albero del Cosmo"
	corpo.add_child(_due_riquadri())
	_spiegazione.theme_type_variation = "TestoPiccolo"
	_spiegazione.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	corpo.add_child(_spiegazione)
	corpo.add_child(Stile.sezione("Si comprano"))
	var gruppo := ""
	for n in Albero.NODI:
		# I potenziamenti degli eventi stanno sotto Eventi (R-COS-745).
		# I nodi di capitolo stanno in un gruppo per capitolo, con il titolo del capitolo (R-COS-988).
		if n.get("gruppo", "") != gruppo:
			gruppo = n["gruppo"]
			var titolo_del_gruppo := Stile.sezione(gruppo)
			corpo.add_child(titolo_del_gruppo)
			_gruppi[gruppo] = {"titolo": titolo_del_gruppo, "nodi": []}
		# I primi nodi non hanno un gruppo, e nemmeno un titolo loro.
		if _gruppi.has(gruppo):
			_gruppi[gruppo]["nodi"].append(n["id"])
		corpo.add_child(_riga_del_nodo(n))
	corpo.add_child(Stile.sezione("Si aprono con la metallicità totale"))
	for s in Albero.SOGLIE:
		var p := Stile.riquadro(s["nome"], "soglia %d" % int(s["soglia"]), true)
		Stile.riga(p, s["effetto"])
		var stato := Stile.testo("", "TestoPiccolo")
		p.get_child(0).add_child(stato)
		corpo.add_child(p)
		_soglie.append(stato)
	_nuova_stella = Stile.bottone("Nuova stella")
	_nuova_stella.pressed.connect(func(): nuova_stella.emit())
	corpo.add_child(_nuova_stella)


## I due riquadri in cima: la spendibile adesso e quella dopo il reset, con il bordo verde (R-COS-836).
func _due_riquadri() -> HBoxContainer:
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", 12)
	var primo := _riquadro("Spendibile ora", _spendibile, Stile.lastra(Stile.C_PANNELLO, Stile.C_OMBRA, 8))
	riga.add_child(primo)
	var bordo := Stile.lastra(Stile.C_PANNELLO, Stile.C_OMBRA, 8)
	bordo.set_border_width_all(2)
	bordo.border_color = C_BASTA
	_riquadro_dopo = _riquadro("Dopo il reset", _dopo, bordo)
	_dopo.add_theme_color_override("font_color", C_BASTA)
	riga.add_child(_riquadro_dopo)
	return riga


func _riquadro(nome: String, valore: Label, lastra: StyleBoxFlat) -> PanelContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", lastra)
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", 0)
	var n := Label.new()
	n.text = nome
	n.theme_type_variation = "TestoPiccolo"
	colonna.add_child(n)
	valore.add_theme_font_size_override("font_size", Stile.CARATTERE_TITOLO)
	colonna.add_child(valore)
	p.add_child(colonna)
	return p


## Una riga della lista: a sinistra il nome, il livello e l'effetto; a destra il bottone, o il riquadro
## spento durante la run, o la spunta.
func _riga_del_nodo(n: Dictionary) -> HBoxContainer:
	var riga := HBoxContainer.new()
	var testi := VBoxContainer.new()
	testi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	testi.add_theme_constant_override("separation", 4)
	testi.add_child(Stile.testo(Nomi.nodo(n["nome"])))
	var livello := HBoxContainer.new()
	var pallini := Stile.pallini(0, Albero.livello_massimo(n["id"]))
	pallini.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	livello.add_child(pallini)
	var quanti := Label.new()
	quanti.theme_type_variation = "TestoPiccolo"
	livello.add_child(quanti)
	testi.add_child(livello)
	var info := Stile.testo("", "TestoPiccolo")
	testi.add_child(info)
	riga.add_child(testi)
	var b := Stile.bottone_a_due_righe(true)
	var id: String = n["id"]
	b.pressed.connect(func():
		partita.compra_nodo(id)
		aggiorna())
	riga.add_child(b)
	var fatto := Stile.riquadro_del_bottone(true)
	Stile.scrivi_nel_bottone(fatto, "Completo", "", -1.0)
	fatto.get_meta("sopra").add_theme_color_override("font_color", C_BASTA)
	riga.add_child(fatto)
	_righe[id] = {"riga": riga, "info": info, "bottone": b, "fatto": fatto, "pallini": pallini, "quanti": quanti}
	return riga


func aggiorna() -> void:
	accanto_al_titolo.text = ""
	_spendibile.text = partita.metallicita_spendibile.testo()
	_dopo.text = partita.metallicita_dopo_il_reset().testo()
	_riquadro_dopo.visible = not partita.al_reset
	_spiegazione.text = "Dal riepilogo della supernova: i nodi si comprano adesso, prima del primo tap." \
		if partita.al_reset else "Durante la run l'albero si guarda: i nodi si comprano al reset."
	for n in Albero.NODI:
		var id: String = n["id"]
		var r: Dictionary = _righe[id]
		# Un nodo di un capitolo non ancora aperto non c'e nella lista (i nodi del Brillamento, dal capitolo 2).
		r["riga"].visible = partita.nodo_visibile(id)
		if not r["riga"].visible:
			continue
		var l := partita.albero.livello(id)
		var massimo := Albero.livello_massimo(id)
		# Il livello a pallini, con "2 di 3"; un nodo di un livello solo lo dice a parole (R-COS-840).
		r["pallini"].visible = massimo > 1
		Stile.cambia_pallini(r["pallini"], l, massimo)
		r["quanti"].text = ("%d di %d" % [l, massimo]) if massimo > 1 else ("Comprato" if l > 0 else "Una volta sola")
		var aperto := "" if partita.nodo_aperto(id) else "Si compra da metallicità totale %d · " % int(n["soglia_totale"])
		r["info"].text = aperto + Nomi.effetto_del_nodo(Albero.effetto_del_nodo(id))
		var b: Button = r["bottone"]
		var c := partita.albero.costo(id)
		var completo := c < 0
		b.visible = not completo
		r["fatto"].visible = completo
		if completo:
			continue
		var mancano := partita.mancano_per_il_nodo(id)
		if not partita.nodo_aperto(id):
			# Un nodo con una soglia di metallicita totale, come la Pulsazione: prima non si compra (R-COS-814).
			b.disabled = true
			Stile.scrivi_nel_bottone(b, str(c), "totale %d" % int(n["soglia_totale"]))
		elif not partita.al_reset:
			# Durante la run il costo e l'esito rispetto alla metallicita dopo il reset (R-COS-837).
			b.disabled = true
			Stile.scrivi_nel_bottone(b, str(c), "ok al reset" if mancano == 0 else "mancano %d" % mancano,
				-1.0, C_BASTA if mancano == 0 else C_MANCA)
		elif partita.puo_comprare_nodo(id):
			b.disabled = false
			Stile.scrivi_nel_bottone(b, "Compra", str(c))
		else:
			# Dal riepilogo, se la spendibile non basta (R-COS-838).
			b.disabled = true
			Stile.scrivi_nel_bottone(b, str(c), "mancano %d" % mancano, -1.0, C_MANCA)
	# Il titolo di un gruppo si vede quando si vede almeno un suo nodo: il gruppo di un capitolo c'e da quando il
	# capitolo si apre (R-COS-988), e prima non nomina il capitolo.
	for gruppo in _gruppi:
		_gruppi[gruppo]["titolo"].visible = _gruppi[gruppo]["nodi"].any(func(id): return partita.nodo_visibile(id))
	var totale := partita.metallicita_totale.a_float()
	for i in Albero.SOGLIE.size():
		var soglia: float = Albero.SOGLIE[i]["soglia"]
		# Dalla 2.10.0 solo "Raggiunta": quello che le due soglie aprono, l'intermedia e il capitolo 5, e nel prototipo.
		_soglie[i].text = "Raggiunta." if totale >= soglia else "Metallicità totale %s su %d." % [
			partita.metallicita_totale.testo(), int(soglia)]
	_nuova_stella.visible = partita.al_reset
