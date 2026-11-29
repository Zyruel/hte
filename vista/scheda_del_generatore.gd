class_name SchedaDelGeneratore
extends VBoxContainer
## La scheda del generatore (R-COS-1377, R-COS-1378, R-COS-1379, scelte di design del 2026-11-28): il conto intero del
## numero di un generatore, dalla partenza al totale, con un potenziamento per riga e sotto gli altri elementi. Si
## apre nelle finestre comuni, con la X, il tocco fuori e il gesto indietro (R-GEN-338, R-GEN-354): qui c'e solo il
## contenuto che scorre, sotto il titolo e il sottotitolo fermi (R-GEN-339).
##
## I numeri li fa la logica (Potenziamenti.conto, R-GEN-327): qui si scrivono. La scheda resta aperta mentre la run
## va avanti, e aggiorna() riscrive i numeri; se cambiano le righe (il calore che si spegne, la spinta che arriva)
## la scheda si rifa.

var partita: Partita
var generatore := 0
## Le righe di adesso, per capire quando rifare la scheda: i tipi dei potenziamenti e quanti elementi.
var _forma := []
## Le celle dei numeri, nell'ordine in cui la scheda le scrive.
var _numeri: Array = []
## Il sottotitolo, fermo sopra la scheda: il livello cambia quando si compra.
var sottotitolo: TestoConTasselli


func _init(la_partita: Partita, k: int) -> void:
	partita = la_partita
	generatore = k
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 10)
	sottotitolo = Stile.testo("", "TestoPiccolo")
	sottotitolo.add_theme_color_override("font_color", Stile.C_SPENTO)
	aggiorna()


## Le righe della finestra: il titolo con la X, il sottotitolo fermo, e questa scheda che scorre.
func righe_della_finestra() -> Array:
	return [Stile.testo(Nomi.generatore(generatore), "Titolo"), sottotitolo, self]


func aggiorna() -> void:
	var c := Potenziamenti.conto(partita, generatore)
	var g: Dictionary = Partita.dati_del_generatore(generatore)
	var produce := "" if c["cattura_lenta"] else " · produce " + Nomi.elemento(g["produce"])
	sottotitolo.text = "Liv. %d%s" % [c["livello"], produce]
	var forma := [c["potenziamenti"].map(func(v): return v["tipo"]), c["elementi"].size(), c["compagno"].is_empty()]
	if forma != _forma:
		_forma = forma
		_costruisci(c)
	var valori := _valori(c)
	for i in mini(valori.size(), _numeri.size()):
		if _numeri[i].text != valori[i]:
			_numeri[i].text = valori[i]


## I numeri della scheda, nello stesso ordine delle celle di _costruisci.
func _valori(c: Dictionary) -> Array:
	var v := []
	if c["cattura_lenta"]:
		v.append(c["partenza"].testo())
	else:
		v.append(NumeroGrande.da(c["base"]).testo())
		v.append(NumeroGrande.da(c["base"] * c["livello"]).testo())
		if c["raddoppi"] > 0:
			v.append(c["partenza"].testo())
	for voce in c["potenziamenti"]:
		v.append(Stile.fattore(voce["fattore"]))
	v.append(c["totale"].testo())
	if not c["compagno"].is_empty():
		v.append(c["compagno"]["da_spendere"].testo())
	for e in c["elementi"]:
		v.append(e["al_secondo"].testo())
	return v


func _costruisci(c: Dictionary) -> void:
	Stile.svuota(self)
	_numeri.clear()
	add_child(Stile.sezione("Partenza"))
	if c["cattura_lenta"]:
		_riga("", "Al livello %d, senza le righe" % c["livello"], "la sacca dei neutroni cresce con i livelli")
	else:
		_riga("", "Base, al secondo", "")
		_riga("", "× %d livelli" % c["livello"], "")
		var prossimo := "Raddoppia ogni %d livelli: il prossimo al %d" % [Partita.R.LIVELLI_PER_RADDOPPIO, c["prossimo_raddoppio"]]
		if c["raddoppi"] > 0:
			var volte := "un raddoppio" if c["raddoppi"] == 1 else "%d raddoppi" % c["raddoppi"]
			_riga("", "%s, %s" % [Stile.fattore(c["fattore_dei_raddoppi"]), volte], prossimo)
		else:
			_nota(prossimo)
	if not c["potenziamenti"].is_empty():
		add_child(Stile.sezione("Potenziamenti"))
		for voce in c["potenziamenti"]:
			_riga(voce["tipo"], voce["nome"], voce["sotto"])
	_riga("", "Totale, al secondo", "")
	if not c["compagno"].is_empty():
		_riga(Potenziamenti.COMPAGNO, "Il compagno prende il %d%%" % roundi(c["compagno"]["quota"] * 100.0),
			"del %s prodotto: da spendere, al secondo" % Nomi.numero("idrogeno"))
	if not c["elementi"].is_empty():
		add_child(Stile.sezione("Elementi" if c["cattura_lenta"] else "Altri elementi"))
		var prodotto := "" if c["cattura_lenta"] else Nomi.numero(Partita.dati_del_generatore(generatore)["produce"])
		for e in c["elementi"]:
			var sotto := "" if c["cattura_lenta"] else "%s per ogni %s" % [NumeroGrande.da(e["per_unita"]).testo(), prodotto]
			var tipo := ""
			if e["fattore"] != 1.0:
				tipo = Potenziamenti.RIGHE
				var da := " ".join(e["da"].map(func(x): return Nomi.numero(x)))
				var righe := "%s dalle righe di %s" % [Stile.fattore(e["fattore"]), da]
				sotto = righe if sotto == "" else sotto + ", " + righe
			_riga(tipo, Nomi.elemento(e["elemento"]), sotto)


## Una riga della scheda: il simbolo (o lo spazio del simbolo, perche i nomi stiano in colonna), il nome a Testo con
## sotto una riga a Piccolo e spenta, e a destra la cella del numero a Piccolo, larga fissa (R-GEN-344, R-GEN-347).
func _riga(tipo: String, nome: String, sotto: String) -> void:
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", 10)
	var simbolo := SimboliDeiPotenziamenti.new([tipo] if tipo != "" else [])
	var posto := Control.new()
	posto.custom_minimum_size.x = 2.0 * Stile.LATO_DEL_SIMBOLO
	posto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	posto.add_child(simbolo)
	simbolo.position.y = 2.0
	riga.add_child(posto)
	var testi := VBoxContainer.new()
	testi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	testi.add_theme_constant_override("separation", 0)
	testi.add_child(Stile.testo(nome))
	if sotto != "":
		var s := Stile.testo(sotto, "TestoPiccolo")
		s.add_theme_color_override("font_color", Stile.C_SPENTO)
		testi.add_child(s)
	riga.add_child(testi)
	var numero := Stile.cella_di_numero("", "TestoPiccolo",
		Stile.larghezza_della_colonna(Stile.CAMPIONE_DEL_NUMERO, Stile.CARATTERE_PICCOLO))
	numero.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	riga.add_child(numero)
	add_child(riga)
	_numeri.append(numero)


## Una nota senza numero, come il prossimo raddoppio quando non ce n'e ancora stato uno.
func _nota(testo: String) -> void:
	var n := Stile.testo(testo, "TestoPiccolo")
	n.add_theme_color_override("font_color", Stile.C_SPENTO)
	add_child(n)
