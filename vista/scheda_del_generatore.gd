class_name SchedaDelGeneratore
extends VBoxContainer
## La scheda del generatore (R-COS-1377, R-COS-1378, R-COS-1379, scelte di design del 2026-11-28): il conto intero del
## numero di un generatore, dalla partenza al totale, con un potenziamento per riga e sotto gli altri elementi. Si
## apre nelle finestre comuni, e si chiude come ogni scheda (R-GEN-579, R-GEN-354): qui c'e solo il
## contenuto che scorre, sotto il titolo e il sottotitolo fermi (R-GEN-580).
##
## I numeri li fa la logica (Potenziamenti.conto, R-GEN-327): qui si scrivono. La scheda resta aperta mentre la run
## va avanti, e la Rotazione intanto compra: aggiorna() riscrive i testi e i numeri che cambiano, e se cambiano le
## righe (il primo raddoppio, il calore che si spegne, la spinta che arriva) la scheda si rifa.

var partita: Partita
var generatore := 0
## Le righe di adesso senza i testi che cambiano, per capire quando rifare la scheda.
var _forma := []
## Le scritte che possono cambiare (nomi, righe sotto, numeri), nell'ordine di _testi_di.
var _scritte: Array = []
## Il sottotitolo, fermo sopra la scheda: il livello cambia quando si compra.
var sottotitolo: TestoConTasselli


func _init(la_partita: Partita, k: int) -> void:
	partita = la_partita
	generatore = k
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", Stile.SPAZIO_NELLA_SCHEDA_DEL_GENERATORE)
	sottotitolo = Stile.testo("", "TestoPiccolo")
	aggiorna()


## Le righe della finestra: il titolo, il sottotitolo fermo, e questa scheda che scorre.
func righe_della_finestra() -> Array:
	return [Stile.testo(Nomi.generatore(generatore), "Titolo"), sottotitolo, self]


func aggiorna() -> void:
	var c := Potenziamenti.conto(partita, generatore)
	var g: Dictionary = Partita.dati_del_generatore(generatore)
	var produce := "" if c["cattura_lenta"] else " · produce " + Nomi.elemento(g["produce"])
	var da_solo := " · si compra da solo" if Automatismi.generatore(partita, generatore) else ""
	sottotitolo.text = "Liv. %d%s%s" % [c["livello"], produce, da_solo]
	var righe := _righe(c)
	# Di una riga contano il simbolo e se ha la riga sotto; di una sezione e di una nota, che ci sono.
	var forma := righe.map(func(r): return [r.keys(), r.get("tipo", ""), r.get("sotto", "") != ""])
	if forma != _forma:
		_forma = forma
		_costruisci(righe)
		return
	var testi := []
	for r in righe:
		testi.append_array(_testi_di(r))
	for i in testi.size():
		if _scritte[i].text != testi[i]:
			_scritte[i].text = testi[i]


## Le righe della scheda, dall'alto: una sezione, una nota, o una riga con il simbolo ("" se non lo ha), il nome, la
## riga sotto e il numero. La costruzione e l'aggiornamento partono tutti e due da qui.
func _righe(c: Dictionary) -> Array:
	var righe := [{"sezione": "Partenza"}]
	if c["cattura_lenta"]:
		righe.append(_una_riga("", "Al livello %d, senza le righe" % c["livello"],
			"la sacca dei neutroni cresce con i livelli", c["partenza"].testo()))
	else:
		righe.append(_una_riga("", "Base, al secondo", "", NumeroGrande.da(c["base"]).testo()))
		righe.append(_una_riga("", "× %d livelli" % c["livello"], "", NumeroGrande.da(c["base"] * c["livello"]).testo()))
		var prossimo := riga_del_raddoppio(c["prossimo_raddoppio"])
		if c["raddoppi"] > 0:
			var volte := "un raddoppio" if c["raddoppi"] == 1 else "%d raddoppi" % c["raddoppi"]
			righe.append(_una_riga("", "%s, %s" % [Stile.fattore(c["fattore_dei_raddoppi"]), volte], prossimo,
				c["partenza"].testo()))
		else:
			righe.append({"nota": prossimo})
	if not c["potenziamenti"].is_empty():
		righe.append({"sezione": "Potenziamenti"})
		for voce in c["potenziamenti"]:
			righe.append(_una_riga(voce["tipo"], voce["nome"], voce["sotto"], Stile.fattore(voce["fattore"])))
	righe.append(_una_riga("", "Totale, al secondo", "", c["totale"].testo()))
	if not c["compagno"].is_empty():
		righe.append(_una_riga(Potenziamenti.COMPAGNO,
			"Il compagno prende il %d%%" % roundi(c["compagno"]["quota"] * 100.0),
			"del %s prodotto: da spendere, al secondo" % Nomi.numero("idrogeno"), c["compagno"]["da_spendere"].testo()))
	if not c["elementi"].is_empty():
		righe.append({"sezione": "Elementi" if c["cattura_lenta"] else "Altri elementi"})
		var prodotto := "" if c["cattura_lenta"] else Nomi.numero(Partita.dati_del_generatore(generatore)["produce"])
		for e in c["elementi"]:
			var sotto := "" if c["cattura_lenta"] else "%s per ogni %s" % [NumeroGrande.da(e["per_unita"]).testo(), prodotto]
			var tipo := ""
			if e["fattore"] != 1.0:
				tipo = Potenziamenti.RIGHE
				var da := " ".join(e["da"].map(func(x): return Nomi.numero(x)))
				var dalle_righe := "%s dalle righe di %s" % [Stile.fattore(e["fattore"]), da]
				sotto = dalle_righe if sotto == "" else sotto + ", " + dalle_righe
			righe.append(_una_riga(tipo, Nomi.elemento(e["elemento"]), sotto, e["al_secondo"].testo()))
	return righe


static func _una_riga(tipo: String, nome: String, sotto: String, numero: String) -> Dictionary:
	return {"tipo": tipo, "nome": nome, "sotto": sotto, "numero": numero}


## I testi che una riga mette a schermo, nell'ordine in cui la scheda li scrive. Il titolo di una sezione non cambia.
static func _testi_di(r: Dictionary) -> Array:
	if r.has("sezione"):
		return []
	if r.has("nota"):
		return [r["nota"]]
	return [r["nome"], r["numero"]] if r["sotto"] == "" else [r["nome"], r["sotto"], r["numero"]]


## Ogni quanto raddoppia il generatore e a che livello arriva il prossimo raddoppio: "al 50", "all'800".
static func riga_del_raddoppio(prossimo: int) -> String:
	return "Raddoppia ogni %d livelli: il prossimo %s%d" % [
		Partita.R.LIVELLI_PER_RADDOPPIO, Nomi.davanti_al_numero("al", str(prossimo)), prossimo]


func _costruisci(righe: Array) -> void:
	Stile.svuota(self)
	_scritte.clear()
	for r in righe:
		if r.has("sezione"):
			add_child(Stile.sezione(r["sezione"]))
		elif r.has("nota"):
			_nota(r["nota"])
		else:
			_riga(r["tipo"], r["nome"], r["sotto"], r["numero"])


## Una riga della scheda: il simbolo (o lo spazio del simbolo, perche i nomi stiano in colonna), il nome a Testo con
## sotto una riga a Piccolo, del colore che il foglio da alle righe piccole, e a destra la cella del numero a Piccolo,
## larga fissa (R-GEN-344, R-GEN-347).
func _riga(tipo: String, nome: String, sotto: String, quanto: String) -> void:
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_SCHEDA_DEL_GENERATORE)
	var simbolo := SimboliDeiPotenziamenti.new([tipo] if tipo != "" else [])
	var posto := Control.new()
	posto.custom_minimum_size.x = 2.0 * Stile.LATO_DEL_SIMBOLO
	posto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	posto.add_child(simbolo)
	simbolo.position.y = Stile.DISCESA_DEL_SIMBOLO_NELLA_SCHEDA
	riga.add_child(posto)
	var testi := VBoxContainer.new()
	testi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	testi.add_theme_constant_override("separation", 0)
	var scritta := Stile.testo(nome)
	testi.add_child(scritta)
	_scritte.append(scritta)
	if sotto != "":
		var s := Stile.testo(sotto, "TestoPiccolo")
		testi.add_child(s)
		_scritte.append(s)
	riga.add_child(testi)
	var numero := Stile.cella_di_numero(quanto, "TestoPiccolo",
		Stile.larghezza_della_colonna(Stile.CAMPIONE_DEL_NUMERO, Stile.CARATTERE_PICCOLO))
	numero.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	riga.add_child(numero)
	add_child(riga)
	_scritte.append(numero)


## Una nota senza numero, come il prossimo raddoppio quando non ce n'e ancora stato uno.
func _nota(testo: String) -> void:
	var n := Stile.testo(testo, "TestoPiccolo")
	add_child(n)
	_scritte.append(n)
