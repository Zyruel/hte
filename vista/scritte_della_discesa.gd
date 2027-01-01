class_name ScritteDellaDiscesa
extends Node2D
## Le scritte della discesa dell'albero, sopra i cristalli, in punti della discesa: il numero atomico sulla faccia di ogni
## elemento, e sotto cio che si compra adesso il nome e il prezzo. Gli altri nodi non hanno nome: lo dice la loro scheda, e
## la mappa resta pulita. Qui sta anche l'anello che si allarga attorno al nodo che si apre. I nomi si preparano una volta, e
## si rifanno solo quelli dei nodi che cambiano.

## La grandezza del numero sulla faccia, in raggi del nodo.
const NUMERO := 0.95
## Quanto il nome sta sotto il nodo, e quanto sono staccate le due righe.
const SOTTO_IL_NODO := 6.0
const MARGINE_DAI_LATI := 8.0
## I nomi che al loro posto coprirebbero quello di un vicino, o un nodo: di quanto si spostano, e quanto sono larghi al
## massimo. Una y negativa porta il nome sopra il nodo. Se un nodo si sposta, prova_dei_nomi_che_non_si_toccano dice se
## la tabella va rifatta.
const NOMI_SPOSTATI := {
	"grumo_ricompensa": [Vector2(0, 0), 150.0],
	"grumo_raccolta": [Vector2(0, 0), 150.0],
	"raggio_frequenza": [Vector2(0, 0), 120.0],
	"raggio_raccolta": [Vector2(0, 0), 120.0],
	"raggio_sicuro": [Vector2(0, 20), 200.0],
	"binaria_a_raggi_x": [Vector2(-9, 0), 120.0],
	"supernova_magnetorotazionale": [Vector2(0, -203), 200.0],
	"inviluppo_comune": [Vector2(-10, 0), 200.0],
	"supernova_di_tipo_ia": [Vector2(-40, 0), 150.0],
	"lampo_gamma_e_onda_gravitazionale": [Vector2(-10, 0), 200.0],
	"lampo_raccolta": [Vector2(-9, 0), 120.0],
	"cattura_rapida_di_neutroni": [Vector2(0, 0), 120.0],
	"argento": [Vector2(30, 10), 200.0],
	"spinta_lunga": [Vector2(0, 0), 120.0],
	"buco_nero_supermassiccio_centrale": [Vector2(-10, 0), 120.0],
	"crescita_per_accrescimento": [Vector2(0, 0), 150.0],
	"collisione_nel_disco_di_detriti": [Vector2(40, 0), 200.0],
	"collisione_frequenza": [Vector2(0, 0), 130.0],
	"collisione_raccolta": [Vector2(0, 0), 130.0],
}

var _albero: AlberoDisegnato
## I nomi e i prezzi preparati, {id: disposizione}.
var _nomi: Dictionary = {}
var _anelli := Node2D.new()
var _numeri := FasceDellaDiscesa.new(_disegna_i_numeri, NodiDellaDiscesa.tratto_del_nodo)
## Prima tutti i bordi e poi tutte le lettere: la scheda grafica disegna insieme quelli di seguito.
var _bordi := FasceDellaDiscesa.new(_disegna_i_bordi, NodiDellaDiscesa.tratto_del_nodo)
var _lettere := FasceDellaDiscesa.new(_disegna_le_lettere, NodiDellaDiscesa.tratto_del_nodo)


func _init(albero: AlberoDisegnato) -> void:
	_albero = albero
	_anelli.draw.connect(_disegna_gli_anelli)
	for strato in [_anelli, _numeri, _bordi, _lettere]:
		add_child(strato)


## Prepara i nomi dei nodi "cambiati" (stato, livello, o visti da adesso); toglie quelli dei nodi che non si comprano piu.
func rifai(cambiati: Array) -> void:
	for id in cambiati:
		if _albero.stati.get(id, -1) == AlberoDisegnato.Stato.COMPRABILE:
			_nomi[id] = disposizione(id, nome_sotto(id), prezzo_sotto(_albero.partita, id))
		else:
			_nomi.erase(id)
	_numeri.metti(_albero.visibili.filter(func(id):
		return _albero.stati[id] != AlberoDisegnato.Stato.DA_SCOPRIRE and SolidiDellAlbero.numero(id) > 0), cambiati)
	var con_il_nome := _albero.visibili.filter(func(id): return _nomi.has(id))
	_bordi.metti(con_il_nome, cambiati)
	_lettere.metti(con_il_nome, cambiati)


func ridisegna(ids: Array) -> void:
	_anelli.queue_redraw()
	for strato in [_numeri, _bordi, _lettere]:
		strato.ridisegna(ids)


func in_vista(alto: float, basso: float) -> void:
	for strato in [_numeri, _bordi, _lettere]:
		strato.in_vista(alto, basso)


## Il nome sotto un nodo che si compra; vuoto per un elemento, che ha gia il numero sulla faccia.
static func nome_sotto(id: String) -> String:
	if SolidiDellAlbero.numero(id) > 0:
		return ""
	var testo := Nomi.nodo(String(Albero.nodo_dell_albero(id)["nome"]))
	# "Capitolo 3: Coppie ed esplosioni": sotto il nodo basta il nome.
	return testo.substr(testo.find(": ") + 2) if testo.begins_with("Capitolo ") and ": " in testo else testo


## Quanto costa: un nodo del tronco pronto si prende con 1 di metallicita (R-COS-1849).
static func prezzo_sotto(p: Partita, id: String) -> String:
	return "%s %d" % [IntestazioneDellaRun.SEGNO_DELLA_METALLICITA,
		1 if AlberoDegliElementi.pronto(p.albero, id) else p.albero.costo(id)]


## Come si mettono il nome e il prezzo sotto un nodo: i paragrafi gia a capo e dove si disegnano, al centro del nodo e
## dentro i lati della discesa.
static func disposizione(id: String, nome: String, prezzo: String) -> Dictionary:
	var p: Vector2 = FormaDellAlbero.posizioni()[id]
	var spostato: Array = NOMI_SPOSTATI.get(id, [Vector2.ZERO, Stile.LARGHEZZA_DEL_NOME_NELL_ALBERO])
	var larga: float = spostato[1]
	var dove := Vector2(p.x - larga / 2.0, p.y + FormaDellAlbero.raggio_del_nodo(id) + SOTTO_IL_NODO)
	var piu_larga := 0.0
	var pezzi := []
	for riga in [[nome, Stile.C_INCHIOSTRO, Stile.CARATTERE_DEL_NOME_NELL_ALBERO],
			[prezzo, Stile.C_PREZZO_NELL_ALBERO, Stile.CARATTERE_DEL_PREZZO_NELL_ALBERO]]:
		if riga[0] == "":
			continue
		var paragrafo := TextParagraph.new()
		var tasselli := TestoConTasselli.componi(paragrafo, riga[0], Stile.carattere_dei_titoli(), riga[2],
			TestoConTasselli.Modo.A_CAPO, HORIZONTAL_ALIGNMENT_CENTER)
		paragrafo.width = larga
		paragrafo.line_spacing = -Stile.RIGHE_STRETTE_NELL_ALBERO
		pezzi.append({"paragrafo": paragrafo, "tasselli": tasselli, "dove": dove, "colore": riga[1], "grandezza": riga[2]})
		for i in paragrafo.get_line_count():
			piu_larga = maxf(piu_larga, paragrafo.get_line_width(i))
		dove.y += paragrafo.get_size().y - Stile.RIGHE_STRETTE_NELL_ALBERO
	# Dentro i lati conta il testo, non il suo riquadro.
	var mezza := piu_larga / 2.0 + MARGINE_DAI_LATI
	var di_quanto := Vector2(clampf(p.x, mezza, FormaDellAlbero.LARGHEZZA - mezza) - p.x, 0.0) + (spostato[0] as Vector2)
	for pezzo in pezzi:
		pezzo["dove"] += di_quanto
	return {"pezzi": pezzi, "fondo": dove.y + di_quanto.y}


## L'anello che si allarga attorno al nodo che si apre.
func _disegna_gli_anelli() -> void:
	if _albero.tempo >= AlberoDisegnato.DURATA_DELL_ANELLO:
		return
	var k := _albero.tempo / AlberoDisegnato.DURATA_DELL_ANELLO
	for id in _albero.animazioni:
		if _albero.animazioni[id]["tipo"] == "apre":
			_anelli.draw_arc(FormaDellAlbero.posizioni()[id], FormaDellAlbero.raggio_del_nodo(id) * lerpf(1.0, 3.4, sqrt(k)),
				0.0, TAU, 48, Color(Stile.C_SCOPERTA_DELL_ALBERO, 0.9 * (1.0 - k)), maxf(2.0, 7.0 * (1.0 - k * 0.6)), true)


func _disegna_i_numeri(su: CanvasItem, ids: Array) -> void:
	for id: String in ids:
		if _si_legge(id):
			disegna_il_numero(su, id, _albero.stati[id], FormaDellAlbero.posizioni()[id], FormaDellAlbero.raggio_del_nodo(id))


## Il numero atomico sulla faccia di un nodo di raggio "r", del colore che si legge sulla sua pietra.
static func disegna_il_numero(su: CanvasItem, id: String, stato: int, dove: Vector2, r: float) -> void:
	var grande := roundi(r * NUMERO)
	var testo := str(SolidiDellAlbero.numero(id))
	var colore := Stile.C_NUMERO_SUL_NODO_CHIUSO if stato == AlberoDisegnato.Stato.NOTO \
		else Stile.colore_del_numero(SolidiDellAlbero.colore_del_nodo(id, stato))
	var font := Stile.carattere_dei_numeri()
	var largo := font.get_string_size(testo, HORIZONTAL_ALIGNMENT_LEFT, -1, grande).x
	su.draw_string(font, dove + Vector2(-largo / 2.0, grande * 0.36), testo, HORIZONTAL_ALIGNMENT_LEFT, -1, grande, colore)


## Falso mentre il nodo e ancora piccolo, comparendo.
func _si_legge(id: String) -> bool:
	return _albero.misura_del_nodo(id) >= 0.6


func _disegna_i_bordi(su: CanvasItem, ids: Array) -> void:
	for id: String in ids.filter(_si_legge):
		for s: Dictionary in _nomi[id]["pezzi"]:
			TestoConTasselli.disegna_il_bordo(su, s["paragrafo"], s["tasselli"], s["dove"], Stile.carattere_dei_titoli(),
				s["grandezza"], Stile.CONTORNO_DEL_NOME, Color(Stile.C_NOTTE, 0.75))


func _disegna_le_lettere(su: CanvasItem, ids: Array) -> void:
	for id: String in ids.filter(_si_legge):
		for s: Dictionary in _nomi[id]["pezzi"]:
			TestoConTasselli.disegna(su, s["paragrafo"], s["tasselli"], s["dove"], s["colore"], Stile.carattere_dei_titoli(),
				s["grandezza"])
