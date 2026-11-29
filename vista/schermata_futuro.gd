class_name SchermataFuturo
extends Schermata
## Futuro, la schermata dell'orologio delle decadi cosmiche nella barra, dopo la Ragnatela (scelte di design della
## sessione 9b-15: "B: voce nuova della barra" con il motivo "Un posto suo", il nome "Futuro" con il motivo "Dice dove
## va", "Dopo la Ragnatela" con il motivo "Ordine dei capitoli"). In cima la decade e l'eta dell'universo; poi la linea
## delle decadi con le ere e le tappe (R-COS-487), dove una tacca toccata mostra le righe delle sue tappe (R-COS-1265);
## sotto, tutti gli orologi in fila ("2: tutti in fila", motivo "Vedere la strada", A-COS-181), e le pagine gia aperte
## da rileggere. Legge la logica (finale.gd, testi_del_finale.gd) e non rifa i conti (R-GEN-327).

## Mandato quando il giocatore tocca una pagina da rileggere: principale.gd la mostra a tutto schermo.
signal rileggi(nome: String)

var _testa := Label.new()
var _linea: LineaDelleDecadi
var _tappe := VBoxContainer.new()
var _orologi := VBoxContainer.new()
var _pagine := VBoxContainer.new()
var _decade_delle_tappe := -1
## Cio che e disegnato: la fila si rifa solo quando l'orologio cambia, le tacche ogni volta.
var _disegnato := ""


func costruisci() -> void:
	titolo.text = "Futuro"
	_testa.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	corpo.add_child(_testa)
	_linea = LineaDelleDecadi.nuova()
	_linea.tappa_toccata.connect(func(d: int):
		_decade_delle_tappe = d
		_rifai_le_tappe())
	corpo.add_child(_linea)
	corpo.add_child(_tappe)
	corpo.add_child(Stile.sezione("Orologi"))
	corpo.add_child(_orologi)
	corpo.add_child(Stile.sezione("Pagine"))
	corpo.add_child(_pagine)


func aggiorna() -> void:
	var f := partita.finale
	_testa.text = testo_della_testa(f)
	_linea.mostra(f.decade, f.aperto)
	var impronta := JSON.stringify(f.a_dizionario()) + str(roundi(f.verso_la_decade_dopo(partita) * 100.0))
	if impronta == _disegnato:
		return
	_disegnato = impronta
	if _decade_delle_tappe < 0:
		_decade_delle_tappe = f.decade
	_rifai_le_tappe()
	Stile.svuota(_orologi)
	for r in righe_degli_orologi(partita):
		_orologi.add_child(_riquadro_dell_orologio(r))
	Stile.svuota(_pagine)
	for nome in pagine_aperte(f):
		var b := Stile.bottone(nome)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func(): rileggi.emit(nome))
		_pagine.add_child(b)


## La riga in cima: la decade, l'eta dell'universo e l'era.
static func testo_della_testa(f: Finale) -> String:
	if f.grande_freddo:
		# Dopo il Grande Freddo l'orologio e fermo all'era oscura (R-COS-488): la decade 101 e "oltre la 100".
		return "Oltre la decade 100 · l'universo ha più di 10¹⁰⁰ anni · L'era oscura. L'orologio è fermo: è arrivato il Grande Freddo. Il Cosmo resta giocabile, e niente si è perso."
	return "Decade %d · l'universo ha %s · %s. L'orologio avanza al reset, con ciò che la Tavola produce: le run restano quelle di sempre." % [
		f.decade, Finale.eta_della_decade(f.decade), Finale.era_della_decade(f.decade)]


## Le pagine gia aperte, in ordine: quelle con la decade raggiunta (R-COS-1264), l'era oscura con il Grande Freddo e,
## quando il momento e stato visto, la pagina finale.
static func pagine_aperte(f: Finale) -> Array:
	if not f.aperto:
		return []
	var pagine := TestiDelFinale.PAGINE.keys().filter(func(n): return int(TestiDelFinale.PAGINE[n]["decade"]) <= f.decade)
	if f.grande_freddo_visto:
		pagine.append(TestiDelFinale.PAGINA_FINALE["nome"])
	return pagine


func _rifai_le_tappe() -> void:
	Stile.svuota(_tappe)
	for t in TestiDelFinale.TAPPE:
		if int(t["decade"]) != _decade_delle_tappe:
			continue
		var p := Stile.riquadro(String(t["tappa"]), "decade %d" % int(t["decade"]), true)
		Stile.riga(p, Nomi.nel_testo(String(t["riga"])))
		_tappe.add_child(p)


## Una riga per orologio, nell'ordine dei tratti (R-COS-511): {"nome", "tratto", "stato", "righe", "verso"}. Lo stato e
## "fatto", "saltato" (l'elemento non era ancora prodotto, e ha continuato quello di prima), "adesso" o "dopo". Le prove
## le leggono.
static func righe_degli_orologi(p: Partita) -> Array:
	var f := p.finale
	var righe := []
	for i in Finale.OROLOGI.size():
		var o: Dictionary = Finale.OROLOGI[i]
		var nome := Finale.nome_dell_orologio(o)
		var r := {"nome": _nome_a_schermo(o), "tratto": _tratto(o), "righe": [], "verso": 0.0}
		if nome in f.continuati:
			r["stato"] = "saltato"
			r["righe"].append("Saltato: quando l'orologio è arrivato qui, %s non era ancora nella Tavola. Ha continuato l'orologio di prima." % Tavola.nome(String(o["elemento"])).to_lower())
		elif i < f.indice or f.grande_freddo:
			r["stato"] = "fatto"
		elif i == f.indice:
			r["stato"] = "adesso"
			r["righe"] = _righe_di_adesso(p, o)
			r["verso"] = f.verso_la_decade_dopo(p)
		else:
			r["stato"] = "dopo"
		righe.append(r)
	return righe


static func _nome_a_schermo(o: Dictionary) -> String:
	if String(o["voce"]) != "":
		return Nomi.nel_testo(String(o["voce"]))
	return "Protone" if o["nome"] == "protone" else "Buchi neri"


static func _tratto(o: Dictionary) -> String:
	if int(o["da"]) == int(o["a"]):
		return "decade %d" % int(o["da"])
	return "decadi %d-%d" % [int(o["da"]), int(o["a"])]


## Le righe dell'orologio di adesso: il tempo di dimezzamento (lo strato 2 della sua voce) e cio che legge, pesato con
## la quota dell'isotopo (R-COS-512).
static func _righe_di_adesso(p: Partita, o: Dictionary) -> Array:
	var righe := []
	var letto := p.finale.letto_pesato(p).testo()
	if o.has("copie"):
		righe.append("Evaporano: il tempo cresce con il cubo della massa. Legge le copie di %s nell'album: %s." % [
			Nomi.nel_testo("Buco nero stellare").to_lower(), letto])
		return righe
	if String(o["voce"]) == "":
		righe.append("Se decade, ci mette più di 10³⁴ anni. Legge tutto %s della Tavola: %s." % [
			Tavola.nome("idrogeno").to_lower(), letto])
		return righe
	var dati: Dictionary = DatiDelloStrato2.DATI_DELLO_STRATO_2.get(String(o["voce"]), {})
	if dati.has("Tempo di dimezzamento"):
		righe.append("Si dimezza in %s." % dati["Tempo di dimezzamento"])
	var quota := ("%s" % snappedf(float(o["quota"]) * 100.0, 0.001)).replace(".", ",")
	righe.append("Legge %s della Tavola, per la quota dell'isotopo, il %s%%: %s." % [
		Tavola.nome(String(o["elemento"])).to_lower(), quota, letto])
	return righe


func _riquadro_dell_orologio(r: Dictionary) -> PanelContainer:
	var accanto: String = {"fatto": "fatto", "saltato": "saltato", "adesso": "adesso", "dopo": ""}[r["stato"]]
	var p := Stile.riquadro("%s · %s" % [r["nome"], r["tratto"]], accanto, r["stato"] != "dopo")
	for t in r["righe"]:
		Stile.riga(p, t)
	if r["stato"] == "adesso":
		p.get_child(0).add_child(Stile.barra_sottile(float(r["verso"])))
		Stile.riga(p, "Verso la decade %d." % (partita.finale.decade + 1))
	return p
