class_name ScritteDellaDiscesa
extends Node2D
## Le scritte della discesa (prompt 138, R-COS-1929), sopra i solidi di AlberoDisegnato, in punti della discesa: il numero
## atomico sulla faccia di ogni elemento, il nome sotto ogni nodo, il titolo di ogni zona con la sua riga, e l'anello verde
## del nodo che si apre. Si disegnano a mano, con TextParagraph, perche il nome di un elemento e un tassello
## (TestoConTasselli, R-COS-816). I nomi si preparano una volta, quando cambiano i nodi.

## La grandezza del numero atomico sulla faccia di un solido.
const CARATTERE_DEL_NUMERO := 26
## Lo spazio ai lati di un nome, per il bordo attorno alle sue lettere.
const MARGINE_DEL_RIQUADRO := 6.0

var _albero: AlberoDisegnato
## I nomi preparati, {id: disposizione}, e i titoli, uno per zona.
var _nomi: Dictionary = {}
var _titoli: Array = []


func _init(albero: AlberoDisegnato) -> void:
	_albero = albero


## Prepara i nomi e i titoli di cio che si vede adesso.
func rifai() -> void:
	_nomi.clear()
	for id in _albero.visibili:
		var testo := testo_del_nome(_albero.partita.albero, id, _albero.stati[id])
		if testo != "":
			_nomi[id] = disposizione_del_nome(id, testo)
	_titoli.clear()
	for i in ZoneDellAlbero.ZONE.size():
		if not ZoneDellAlbero.ZONE[i].get("senza_titolo", false):
			_titoli.append(disposizione_del_titolo(_albero.partita.albero, i, _albero.accese[i]))


## Il posto del nome sotto un nodo, con il bordo delle sue lettere, in punti della discesa; vuoto se non ne ha.
func riquadro_del_nome(id: String) -> Rect2:
	var tutto := Rect2()
	for r: Rect2 in _nomi.get(id, {}).get("righe", []):
		var con_il_fondo := r.grow_individual(MARGINE_DEL_RIQUADRO, 0.0, MARGINE_DEL_RIQUADRO, 0.0)
		tutto = con_il_fondo if not tutto.has_area() else tutto.merge(con_il_fondo)
	return tutto


## Il nome sotto un nodo; vuoto se non ne ha: un nodo da scoprire (R-COS-1443), uno nella pioggia della Cattura rapida
## (R-COS-1929), un elemento il cui nome e solo il suo numero, che e gia sulla faccia. Il nodo di un processo aperto dice
## anche il suo conto.
static func testo_del_nome(a: Albero, id: String, stato: int) -> String:
	if stato == AlberoDisegnato.Stato.DA_SCOPRIRE or FormaDellAlbero.nella_pioggia(id):
		return ""
	var nodo := Albero.nodo_dell_albero(id)
	var testo := Nomi.nodo(String(nodo["nome"]))
	if nodo["tipo"] == "Elemento" and Nomi.solo_un_tassello(testo):
		return ""
	# "Capitolo 3: Coppie ed esplosioni": sotto il nodo basta il nome, il capitolo lo dice il titolo della zona.
	if testo.begins_with("Capitolo ") and ": " in testo:
		testo = testo.substr(testo.find(": ") + 2)
	if id in EffettiDegliElementi.NODI_DEI_PROCESSI and AlberoDegliElementi.aperto(a, id):
		testo += " " + ZoneDellAlbero.conto_del_processo(a, id)
	return testo


## Come si mette il nome sotto un nodo: il paragrafo gia a capo, dove si disegna ("dove") e il riquadro di ogni riga.
## Il nome sta sotto la cavita, al centro del nodo, e non esce dai lati della discesa.
static func disposizione_del_nome(id: String, testo: String) -> Dictionary:
	var p: Vector2 = FormaDellAlbero.posizioni()[id]
	var larga := larghezza_del_nome(id)
	var paragrafo := TextParagraph.new()
	var tasselli := TestoConTasselli.componi(paragrafo, testo, Stile.carattere_del_testo(), Stile.CARATTERE_PICCOLO,
		TestoConTasselli.Modo.A_CAPO, HORIZONTAL_ALIGNMENT_CENTER)
	paragrafo.width = larga
	var dove := Vector2(clampf(p.x - larga / 2.0, 2.0, FormaDellAlbero.LARGHEZZA - 2.0 - larga),
		p.y + FormaDellAlbero.raggio_della_cavita(id))
	return {"paragrafo": paragrafo, "tasselli": tasselli, "dove": dove, "righe": righe_del_paragrafo(paragrafo, dove)}


## La larghezza del nome di un nodo: quella di serie, o meno se un altro nodo sta alla stessa altezza cosi vicino che i due
## nomi si coprirebbero; allora ognuno va a capo prima.
static func larghezza_del_nome(id: String) -> float:
	var posizioni := FormaDellAlbero.posizioni()
	var p: Vector2 = posizioni[id]
	var larga := Stile.LARGHEZZA_DEL_NOME_NELL_ALBERO
	for altro in posizioni:
		var d: Vector2 = posizioni[altro] - p
		if altro != id and absf(d.y) < Stile.CARATTERE_PICCOLO:
			larga = minf(larga, absf(d.x) - 2.0 * MARGINE_DEL_RIQUADRO)
	return larga


## Il riquadro di ogni riga di un paragrafo disegnato in "dove".
static func righe_del_paragrafo(paragrafo: TextParagraph, dove: Vector2) -> Array:
	var righe := []
	var y := dove.y
	for i in paragrafo.get_line_count():
		var misura := paragrafo.get_line_size(i)
		var larga := paragrafo.get_line_width(i)
		var x := dove.x
		if paragrafo.alignment == HORIZONTAL_ALIGNMENT_CENTER:
			x += (paragrafo.width - larga) / 2.0
		righe.append(Rect2(x, y, larga, misura.y))
		y += misura.y
	return righe


## Come si mette il titolo di una zona: il nome grande e sotto la sua riga, a sinistra in cima alla zona. Dentro la stella
## scende sotto il bordo curvo del suo strato.
static func disposizione_del_titolo(a: Albero, i: int, accesa: bool) -> Dictionary:
	var z: Dictionary = ZoneDellAlbero.ZONE[i]
	var scala := FormaDellAlbero.SCALA
	var y: float = z.get("titolo", -1.0)
	if y < 0.0:
		var r: float = z["raggio"]
		var freccia := r - sqrt(r * r - 150.0 * 150.0) if r > 0.0 and i < ZoneDellAlbero.STRATI - 1 else 0.0
		y = float(z["y"]) + freccia + 12.0
	var dove := Vector2((34.0 if i > 2 else 14.0) * scala, y * scala)
	var larga := FormaDellAlbero.LARGHEZZA - dove.x - 2.0 * MARGINE_DEL_RIQUADRO
	var colore := Color("#a3b0d0")
	if accesa:
		colore = Stile.C_SU_STRATO_CHIARO if z.get("testo_scuro", false) else Color.WHITE
	var pezzi := []
	var qui := dove
	for coppia in [[ZoneDellAlbero.nome(i, accesa), Stile.carattere_dei_titoli(), Stile.CARATTERE_TITOLO],
			[ZoneDellAlbero.riga_sotto(a, i, accesa), Stile.carattere_del_testo(), Stile.CARATTERE_TESTO]]:
		var paragrafo := TextParagraph.new()
		var tasselli := TestoConTasselli.componi(paragrafo, coppia[0], coppia[1], coppia[2], TestoConTasselli.Modo.A_CAPO,
			HORIZONTAL_ALIGNMENT_LEFT)
		paragrafo.width = larga
		pezzi.append({"paragrafo": paragrafo, "tasselli": tasselli, "dove": qui, "font": coppia[1], "grandezza": coppia[2]})
		qui.y += paragrafo.get_size().y
	return {"pezzi": pezzi, "colore": colore, "fondo": z.get("fondo", false)}


func _draw() -> void:
	_disegna_gli_anelli()
	_disegna_i_numeri()
	_disegna_le_scritte()


## L'anello verde che si allarga attorno al nodo che si apre (prompt 103).
func _disegna_gli_anelli() -> void:
	if _albero.tempo >= AlberoDisegnato.DURATA_DELL_ANELLO:
		return
	var k := _albero.tempo / AlberoDisegnato.DURATA_DELL_ANELLO
	var raggio := Stile.MISURA_DEI_SOLIDI_DELL_ALBERO
	for id in _albero.animazioni:
		if _albero.animazioni[id]["tipo"] == "apre":
			draw_arc(FormaDellAlbero.posizioni()[id], raggio * lerpf(1.0, 3.4, sqrt(k)), 0.0, TAU, 48,
				Color(Stile.C_SCOPERTA_DELL_ALBERO, 0.9 * (1.0 - k)), maxf(2.0, 7.0 * (1.0 - k * 0.6)), true)


## Il numero atomico sulla faccia davanti di ogni elemento, del colore che si legge sul colore del suo stato.
func _disegna_i_numeri() -> void:
	var font := Stile.carattere_dei_numeri()
	var posizioni := FormaDellAlbero.posizioni()
	for id in _albero.visibili:
		var stato: int = _albero.stati[id]
		var nodo := Albero.nodo_dell_albero(id)
		if (stato == AlberoDisegnato.Stato.DA_SCOPRIRE or nodo["tipo"] != "Elemento" or _albero.misura_del_nodo(id) < 0.6
				or id in _albero.spenti):
			continue
		var z := Nomi.protoni(String(nodo["nome"]))
		if z <= 0:
			continue
		var colore := Stile.C_NUMERO_SUL_NODO_NOTO
		if stato == AlberoDisegnato.Stato.APERTO:
			colore = Stile.C_NUMERO_SUL_NODO_APERTO
		elif stato == AlberoDisegnato.Stato.COMPRABILE:
			colore = Stile.C_NUMERO_SUL_NODO_DA_COMPRARE
		var testo := str(z)
		var largo := font.get_string_size(testo, HORIZONTAL_ALIGNMENT_LEFT, -1, CARATTERE_DEL_NUMERO).x
		var p: Vector2 = posizioni[id]
		draw_string(font, p + Vector2(-largo / 2.0, CARATTERE_DEL_NUMERO * 0.35), testo, HORIZONTAL_ALIGNMENT_LEFT, -1,
			CARATTERE_DEL_NUMERO, colore)


## I nomi sotto i nodi e i titoli delle zone stanno sopra i fili senza un riquadro: li stacca il bordo attorno alle
## lettere, del colore del fondo. Prima tutti i bordi e poi tutte le lettere: la scheda grafica disegna insieme quelli di
## seguito, e alternati il fotogramma dell'albero pieno costava un sesto in piu.
func _disegna_le_scritte() -> void:
	var scritte := []
	for id in _nomi:
		if _albero.misura_del_nodo(id) < 0.6 or id in _albero.spenti:
			continue
		var colore := Stile.C_NOME_DEL_NODO_DA_COMPRARE if _albero.stati[id] == AlberoDisegnato.Stato.COMPRABILE \
			else Stile.C_INCHIOSTRO
		scritte.append(_nomi[id].merged({"font": Stile.carattere_del_testo(), "grandezza": Stile.CARATTERE_PICCOLO,
			"colore": colore, "bordo": Stile.C_CAVITA_DELL_ALBERO}))
	for t in _titoli:
		for pezzo: Dictionary in t["pezzi"]:
			scritte.append(pezzo.merged({"colore": t["colore"],
				"bordo": FondaleDellaDiscesa.C_CIELO if t["fondo"] else Color.TRANSPARENT}))
	for s in scritte:
		if s["bordo"].a > 0.0:
			TestoConTasselli.disegna_il_bordo(self, s["paragrafo"], s["tasselli"], s["dove"], s["font"], s["grandezza"],
				Stile.CONTORNO_DEL_NOME, s["bordo"])
	for s in scritte:
		TestoConTasselli.disegna(self, s["paragrafo"], s["tasselli"], s["dove"], s["colore"], s["font"], s["grandezza"])
