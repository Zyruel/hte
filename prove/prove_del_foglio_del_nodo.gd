extends "res://prove/base_delle_prove.gd"
## Il foglio di un nodo dell'albero (R-COS-2011 - R-COS-2013, PaginaDelNodo): tutti i nodi passano da qui, a ogni livello.
## Che cosa fa, in grande, sta in due righe anche alla scala del 130%, e nessuna frase dice un effetto che non c'e.

## La larghezza del testo nel foglio al 130%: la schermata larga 720 punti divisa per la scala, meno i margini del foglio.
const LARGHEZZA_AL_130 := 720.0 / 1.3 - 2.0 * SchedaNellAlbero.MARGINE
## Parole che dicono che un effetto non c'e: non si scrivono (R-GEN-469).
const EFFETTI_CHE_NON_CI_SONO := ["non conta", "non raffredda", "non ha effetto", "nessun effetto"]


## Il numero di righe di un testo alla grandezza del titolo, nella larghezza del foglio al 130%.
func _righe(testo: String) -> int:
	var paragrafo := TextParagraph.new()
	TestoConTasselli.componi(paragrafo, testo, Stile.carattere_dei_titoli(), Stile.CARATTERE_DEL_TITOLO_DEL_NODO,
		TestoConTasselli.Modo.A_CAPO, HORIZONTAL_ALIGNMENT_CENTER)
	paragrafo.width = LARGHEZZA_AL_130
	return paragrafo.get_line_count()


## Una partita con tutto l'albero aperto, o con niente: nessun nodo manca di una prova per i suoi requisiti.
func _partita_del_foglio(livello_al_massimo: bool) -> Partita:
	var p := Partita.new()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(1e9)
	p.metallicita_totale = NumeroGrande.da(1e9)
	if livello_al_massimo:
		for n in Albero.NODI_DELL_ALBERO:
			p.albero.livelli[n["id"]] = maxi(1, Albero.livello_massimo(n["id"]))
	return p


## I testi di un foglio: tutto cio che il foglio scrive, tranne il bottone.
func _testi_di(d: Dictionary) -> Array:
	var testi := [d["nome"], d["titolo"], d["misura"], d["perche"], d["processo"], d["senza_bottone"]]
	testi.append_array(d["altre"])
	testi.append_array(d["valori"])
	return testi


func _controlla_un_foglio(d: Dictionary, quale: String, lunghi: Array, assenti: Array) -> void:
	if d["titolo"] == "" or _righe(d["titolo"]) > 2:
		lunghi.append("%s: %s" % [quale, d["titolo"]])
	for t in _testi_di(d):
		for parola in EFFETTI_CHE_NON_CI_SONO:
			if parola in String(t):
				assenti.append("%s: %s" % [quale, t])


## Che cosa fa ogni nodo, a ogni livello, anche quelli di cui non si sa ancora il nome: la parte del foglio che lo dice,
## con l'albero tutto aperto e il nodo al livello dato.
func prova_di_che_cosa_fa_ogni_nodo_a_ogni_livello() -> void:
	var lunghi := []
	var assenti := []
	var vuoti := []
	for n in Albero.NODI_DELL_ALBERO:
		var id: String = n["id"]
		var p := _partita_del_foglio(true)
		for l in Albero.livello_massimo(id) + 1:
			p.albero.livelli[id] = l
			var d := {"id": id, "nome": "", "titolo": "", "misura": "", "valori": [], "perche": "", "processo": "",
				"senza_bottone": "", "altre": []}
			PaginaDelNodo._che_cosa_fa(p, id, d)
			_controlla_un_foglio(d, "%s al livello %d" % [id, l], lunghi, assenti)
			if d["valori"].size() > 2 or d["valori"].any(func(v): return String(v) == ""):
				vuoti.append("%s al livello %d: %s" % [id, l, d["valori"]])
	controlla(lunghi.is_empty(), "che cosa fa sta in due righe al 130%%: %s" % [lunghi])
	controlla(assenti.is_empty(), "nessuna frase dice un effetto che non c'e: %s" % [assenti])
	controlla(vuoti.is_empty(), "i numeri in grande ci sono, adesso e al piu uno dopo: %s" % [vuoti])


## Il foglio intero di ogni nodo, in una partita appena cominciata e in una con tutto l'albero: titolo in due righe, un
## bottone o la ragione per cui non c'e.
func prova_del_foglio_intero_di_ogni_nodo() -> void:
	var lunghi := []
	var assenti := []
	var senza_bottone := []
	for p in [_partita_del_foglio(false), _partita_del_foglio(true)]:
		for n in Albero.NODI_DELL_ALBERO:
			var d := PaginaDelNodo.di(p, n["id"])
			_controlla_un_foglio(d, n["id"], lunghi, assenti)
			if d["bottone"].is_empty() and d["senza_bottone"] == "":
				senza_bottone.append(n["id"])
	controlla(lunghi.is_empty(), "il titolo di ogni foglio sta in due righe al 130%%: %s" % [lunghi])
	controlla(assenti.is_empty(), "nessun foglio dice un effetto che non c'e: %s" % [assenti])
	controlla(senza_bottone.is_empty(), "ogni foglio ha il bottone o dice perche non c'e: %s" % [senza_bottone])


## I nodi sotto un nodo mai preso si contano, senza i nomi (R-COS-2012).
func prova_dei_nodi_al_buio() -> void:
	var p := _partita_del_foglio(false)
	var figli := Albero.NODI_DELL_ALBERO.filter(func(n): return n.get("genitore", "") == "neon")
	controlla(PaginaDelNodo.quanti_al_buio(p, "neon") == figli.size() and figli.size() > 1,
		"il Neon mai preso ha tutti i suoi figli al buio: %d" % PaginaDelNodo.quanti_al_buio(p, "neon"))
	controlla(PaginaDelNodo.frase_al_buio(6) == "Sotto, ancora al buio, sei nodi" and PaginaDelNodo.frase_al_buio(1).ends_with("un nodo"),
		"la frase dice quanti: %s" % PaginaDelNodo.frase_al_buio(6))
	p.albero.livelli["neon"] = 1
	controlla(PaginaDelNodo.quanti_al_buio(p, "neon") == 0, "un nodo gia preso non li conta")


## Il bottone: compra solo al reset; se non si puo e blu e dice che cosa manca; al massimo "Completo".
func prova_del_bottone_del_foglio() -> void:
	var p := Partita.new()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(1e6)
	var b := PaginaDelNodo.bottone(p, "innesco")
	controlla(b["veste"] == PaginaDelNodo.ARANCIO and b["acceso"] and b["scritta"] == "Livello 1"
		and b["sotto"].begins_with("costa %d, ne hai " % p.albero.costo("innesco")), "al reset compra il livello 1: %s" % b)
	p.metallicita_spendibile = NumeroGrande.zero()
	b = PaginaDelNodo.bottone(p, "innesco")
	controlla(b["veste"] == PaginaDelNodo.BLU and not b["acceso"] and b["sotto"].begins_with("mancano"),
		"senza metallicita e blu e dice quanto manca: %s" % b)
	b = PaginaDelNodo.bottone(p, "rotazione")
	controlla(not b["acceso"] and b["sotto"].begins_with("ti manc"), "senza requisiti dice quante cose mancano: %s" % b)
	p.albero.livelli["innesco"] = Albero.livello_massimo("innesco")
	controlla(PaginaDelNodo.bottone(p, "innesco")["veste"] == PaginaDelNodo.COMPLETO, "al massimo e Completo")
	controlla(PaginaDelNodo.bottone(p, "carbonio").is_empty(), "un nodo del tronco non si compra")
