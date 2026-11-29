class_name FinestraDelBanco
extends RefCounted
## La finestra del banco delle ricette (R-COS-934): la apre il bottone Banco in alto a sinistra della scena della
## stella, o il bottone Banco del riepilogo del reset. Una riga per ricetta: che cosa consuma, con le copie che si
## hanno; che cosa da, con gli elementi e la metallicita; il bottone Fai. Dopo la ricetta della run (R-COS-664)
## dice "Fatta in questa run". Con Fai la finestra mostra l'esplosione (esplosione_del_banco.gd) e che cosa ha dato.
## Dal capitolo 4 ci sono anche il buco nero centrale e la Fusione con una galassia nana, con la loro scena (R-COS-1323,
## R-COS-1324). E vista: le ricette le fa la logica (logica/banco.gd, R-GEN-327).



## Apre la finestra del banco. "dopo" si chiama quando una ricetta e fatta, perche lo schermo si aggiorni.
## "avanti", se c'e, e il passo dopo il riepilogo del reset (la scelta della stella): la finestra ha il bottone
## Nuova stella, e dopo l'esplosione il bottone Continua lo fa.
static func apri(partita: Partita, finestre: Finestre, dopo: Callable = func(): pass, avanti: Callable = Callable()) -> void:
	var banco := partita.banco
	var righe: Array = [Stile.testo("Banco delle ricette", "Titolo")]
	var sotto := "Due resti dell'album diventano un'esplosione: una ricetta per run."
	if partita.aperto_il_capitolo(4):
		sotto = "Le copie dell'album diventano un'esplosione, un buco nero centrale o una fusione: una ricetta per run."
	if banco.fatta_in_questa_run(partita):
		sotto = "Fatta in questa run: %s. La prossima nella run dopo." % Nomi.voce(banco.ultima_ricetta)
	righe.append(Stile.testo(sotto, "TestoPiccolo"))
	for ricetta in Banco.ricette_visibili(partita):
		righe.append(_riga_della_ricetta(partita, finestre, ricetta, dopo, avanti))
	if avanti.is_valid():
		var nuova := Stile.bottone("Nuova stella")
		nuova.pressed.connect(func():
			finestre.chiudi()
			avanti.call())
		righe.append(nuova)
	finestre.apri(righe, true, 2)


## Il riquadro di una ricetta: nome, stato, che cosa consuma, che cosa da, e il bottone Fai.
static func _riga_della_ricetta(partita: Partita, finestre: Finestre, ricetta: String, dopo: Callable,
		avanti: Callable) -> PanelContainer:
	var banco := partita.banco
	var motivo := banco.motivo(partita, ricetta)
	var stato := "si può fare" if motivo == "" else ("fatta" if banco.fatta_in_questa_run(partita)
		and banco.ultima_ricetta == ricetta else "")
	var p := Stile.riquadro(Nomi.voce(ricetta), stato, true)
	Stile.riga(p, "Consuma: " + _consuma(partita, ricetta))
	Stile.riga(p, "Dà: " + _da(partita, ricetta))
	if motivo != "":
		Stile.riga(p, motivo)
	var fai := Stile.bottone("Fai", true)
	fai.disabled = motivo != ""
	fai.pressed.connect(func():
		var esito := partita.fai_la_ricetta(ricetta)
		if esito.is_empty():
			return
		finestre.chiudi()
		_mostra_l_esplosione(esito, finestre, avanti)
		dopo.call())
	p.get_child(0).add_child(fai)
	return p


## Le copie che la ricetta consuma, con quelle disponibili: "2 copie di Brace di carbonio e ossigeno o Brace di
## ossigeno, neon e magnesio, prima la prima (×3 e ×1)".
static func _consuma(partita: Partita, ricetta: String) -> String:
	var resti := Banco.resti_della_ricetta(ricetta)
	var parti := []
	for v in resti:
		parti.append("%s ×%d" % [Nomi.voce(v), partita.album.disponibili(v)])
	if ricetta == Banco.IA:
		return "%d nane bianche, prima quelle di carbonio e ossigeno. Ne hai: %s." % [Banco.COPIE_PER_RICETTA,
			"; ".join(parti)]
	if ricetta == Banco.ELLITTICA:
		# Solo le galassie a disco del nodo di casa vanno al banco (R-COS-483).
		return "%d copie di %s del nodo di casa. Ne hai %d." % [Banco.copie_della_ricetta(partita, ricetta),
			Nomi.voce(resti[0]), Banco.disponibili_per(partita, ricetta)]
	return "%d copie di %s. Ne hai %d." % [Banco.copie_della_ricetta(partita, ricetta), Nomi.voce(resti[0]),
		partita.album.disponibili(resti[0])]


## Che cosa da la ricetta: gli elementi e la metallicita della Ia; per la kilonova la materia della cattura rapida,
## il gruppo che apre la prossima e il plutonio-244.
static func _da(partita: Partita, ricetta: String) -> String:
	if ricetta == Banco.IA:
		var elementi := Banco.elementi_della_ia(partita.effetti_tavola.get("quota_ia", {}))
		var parti := []
		for e in ["ferro", "nichel", "manganese", "cromo"]:
			parti.append("%s %s" % [Nomi.numero(e), NumeroGrande.da(elementi[e]).testo()])
		return "%s; metallicità totale e spendibile +%d." % [", ".join(parti), Banco.pacchetto_della_ia()]
	if ricetta == Banco.BUCO_NERO_CENTRALE:
		return "%s nell'album." % Nomi.voce(Banco.BUCO_NERO_CENTRALE)
	if ricetta == Banco.ELLITTICA:
		return "%s nell'album." % Nomi.voce(Banco.ELLITTICA)
	if ricetta == Banco.FUSIONE:
		var run := "della run dopo" if partita.albero.run_della_spinta() == 1 else "delle due run dopo"
		return "%s e %s nell'album; la spinta, ×%s alla produzione %s." % [Nomi.voce(Banco.FUSIONE),
			Nomi.voce(Banco.ALONE_STELLARE), Stile.decimale(Banco.SPINTA), run]
	var prossima := partita.banco.kilonove_totali + 1
	var testo := "%s di materia della cattura rapida, divisa tra gli elementi aperti" % \
		NumeroGrande.da(Banco.MATERIA_DELLA_KILONOVA).testo()
	var gruppo := Banco.gruppo_della_kilonova(prossima)
	if not gruppo.is_empty():
		testo += "; la kilonova %d apre %s" % [prossima, ", ".join(gruppo.map(func(e): return Nomi.numero(e)))]
	testo += "."
	if prossima >= Banco.GRUPPI.size():
		testo += " " + Nomi.voce(Banco.PLUTONIO_244) + " nell'album."
	return testo


## Dopo Fai: l'esplosione, poi che cosa ha dato.
static func _mostra_l_esplosione(esito: Dictionary, finestre: Finestre, avanti: Callable = Callable()) -> void:
	var ricetta: String = esito["ricetta"]
	var righe: Array = [Stile.testo(Nomi.voce(ricetta), "Titolo"), EsplosioneDelBanco.new(ricetta)]
	var consumate := []
	for v in esito["consumate"]:
		consumate.append("%s ×%d" % [Nomi.voce(v), esito["consumate"][v]])
	righe.append(Stile.testo("Consumate: %s." % "; ".join(consumate), "TestoPiccolo"))
	if ricetta == Banco.IA:
		var pacchetto := "Metallicità totale e spendibile +%d" % esito["pacchetto"]
		pacchetto += ", al reset di questa run." if esito["pacchetto_al_reset"] else "."
		righe.append(Stile.testo(pacchetto))
	elif ricetta == Banco.FUSIONE:
		righe.append(Stile.testo(testo_della_spinta(esito)))
	elif ricetta == Banco.KILONOVA:
		if not esito["gruppo"].is_empty():
			righe.append(Stile.testo("Elementi nuovi: %s." % ", ".join(esito["gruppo"].map(func(e): return Nomi.elemento(e)))))
		# Il Lampo gamma e onda gravitazionale della kilonova compare dopo, nella run (R-COS-340, R-COS-911).
		righe.append(Stile.testo("Nella run arriva il suo lampo gamma, con l'onda gravitazionale: dura un istante, toccalo.", "TestoPiccolo"))
	var elementi: Dictionary = esito["elementi"]
	if not elementi.is_empty():
		# In ordine di protoni, come nella Tavola.
		var in_ordine: Array = elementi.keys()
		in_ordine.sort_custom(func(a, b): return Nomi.protoni(a) < Nomi.protoni(b))
		var parti := []
		for e in in_ordine:
			parti.append("%s +%s" % [Nomi.numero(e), elementi[e].testo()])
		righe.append(Stile.testo("Nella Tavola: " + ", ".join(parti) + ".", "TestoPiccolo"))
	righe.append(Stile.testo("Negli album: " + "; ".join(esito["voci"].map(func(v): return Nomi.voce(v))) + "."))
	var chiudi := Stile.bottone("Continua" if avanti.is_valid() else "Chiudi")
	chiudi.pressed.connect(func():
		finestre.chiudi()
		if avanti.is_valid():
			avanti.call())
	righe.append(chiudi)
	finestre.apri(righe, true, 1)


## Da quale run vale la spinta della Fusione appena fatta (R-COS-1317, R-COS-1323): fatta prima che la run parta, vale
## gia per lei.
static func testo_della_spinta(esito: Dictionary) -> String:
	var x := "×" + Stile.decimale(float(esito["spinta"]))
	var da := "dalla run che sta per partire" if esito["spinta_da_questa_run"] else "dalla run dopo"
	if int(esito["run_della_spinta"]) > 1:
		return "La spinta: tutti i generatori della stella producono %s per due run, %s." % [x, da]
	return "La spinta: tutti i generatori della stella producono %s per una run, %s." % [x, da]

