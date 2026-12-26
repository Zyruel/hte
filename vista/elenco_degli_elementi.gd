class_name ElencoDegliElementi
extends VBoxContainer
## L'elenco di tutti gli elementi della run (R-COS-773, R-COS-818): in cima gli effetti che agiscono adesso, poi i titoli
## delle colonne, fermi (R-GEN-344), e le righe che scorrono. Lo aprono le scorte sotto la stella. Legge la partita e non
## fa conti (R-GEN-327).

## Il segno di un elemento il cui effetto agisce in questa run (R-COS-1851).
const SEGNO_DELL_EFFETTO := "✦"

var partita: Partita
var _effetti := VBoxContainer.new()
var _testo_degli_effetti := ""
var _scorri := ScrollContainer.new()
var _griglia := GridContainer.new()


func _init(la_partita: Partita) -> void:
	partita = la_partita
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_griglia.columns = 1
	_griglia.add_theme_constant_override("h_separation", Stile.SPAZIO_TRA_LE_COLONNE_DELL_ELENCO)
	_griglia.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scorri.add_child(_griglia)
	_scorri.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_effetti.visible = false
	add_child(_effetti)
	add_child(testa())
	add_child(_scorri)


## Quanto sono alte le righe che scorrono.
func alta_la_lista(punti: float) -> void:
	_scorri.custom_minimum_size.y = punti


## Quanto sono alte tutte le righe, e quanto quello che sta sopra di loro: per un foglio alto quanto l'elenco.
func altezza_delle_righe() -> float:
	return _griglia.get_combined_minimum_size().y


func altezza_sopra_le_righe() -> float:
	return get_combined_minimum_size().y - _scorri.get_combined_minimum_size().y


## Scorre l'elenco di tanti punti (per le prove a mano).
func scorri(punti: int) -> void:
	_scorri.scroll_vertical = punti


## Riscrive le righe; "voci" sono gli effetti degli elementi che agiscono in questa run (EffettiDegliElementi.nella_run).
func aggiorna(voci: Array) -> void:
	_aggiorna_gli_effetti(voci)
	var con_effetto := elementi_con_effetto(voci)
	var elementi := partita.elementi_della_run()
	var numeri_di := func(e: String) -> Array:
		return [partita.disponibile(e), partita.produzione_al_secondo_di(e), partita.quantita_prodotta(e)]
	if _griglia.get_child_count() != elementi.size():
		Stile.svuota(_griglia)
		for e in elementi:
			_griglia.add_child(riga(e, numeri_di.call(e), e in con_effetto))
		return
	# Le righe ci sono gia: cambiano solo i testi, senza costruirne di nuove per leggerli.
	for i in elementi.size():
		var testi := testi_della_riga(elementi[i], numeri_di.call(elementi[i]), elementi[i] in con_effetto)
		var celle: Node = _griglia.get_child(i)
		for j in testi.size():
			celle.get_child(j).text = testi[j]


## Il blocco degli effetti in cima si rifa solo quando il testo cambia, non a ogni fotogramma.
func _aggiorna_gli_effetti(voci: Array) -> void:
	var intere := []
	for v in voci:
		intere.append(Nomi.nel_testo(v["riga"]))
	_effetti.visible = not voci.is_empty()
	var tutto := "\n".join(intere)
	if tutto == _testo_degli_effetti:
		return
	_testo_degli_effetti = tutto
	Stile.svuota(_effetti)
	for r in intere:
		_effetti.add_child(Stile.testo(r, "TestoPiccolo"))


## Gli elementi che portano uno degli effetti di "voci".
static func elementi_con_effetto(voci: Array) -> Array:
	var elementi := []
	for v in voci:
		for e in v["elementi"]:
			if not e in elementi:
				elementi.append(e)
	return elementi


## Una riga di un elenco: il nome intero a sinistra e i numeri a destra, nelle colonne della tabella (R-COS-786,
## R-GEN-344). "numeri" sono i NumeroGrande delle colonne, nell'ordine della testa.
static func riga(elemento: String, numeri: Array, con_il_segno: bool = false) -> Control:
	var testi := testi_della_riga(elemento, numeri, con_il_segno)
	var r := HBoxContainer.new()
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(Stile.cella(testi[0], "", 2.4))
	for i in range(1, testi.size()):
		r.add_child(Stile.cella(testi[i], "", 1.0, true))
	return r


## I testi delle celle di una riga, nell'ordine: chi l'ha gia cambia solo quelli.
static func testi_della_riga(elemento: String, numeri: Array, con_il_segno: bool = false) -> Array:
	var testi := [Nomi.elemento(elemento) + (" " + SEGNO_DELL_EFFETTO if con_il_segno else "")]
	for n in numeri:
		testi.append(n.testo())
	return testi


## La testa di una tabella di elementi: i titoli delle colonne, allo stesso posto delle celle. L'elenco della run ha
## anche il disponibile, quanto si puo ancora spendere, come le scorte: i costi dei generatori si confrontano con lui. Il
## prodotto resta in fondo, come informazione (scelta di design).
static func testa(numeri: Array = ["Disponibile", "Al secondo", "Prodotto"]) -> Control:
	var r := HBoxContainer.new()
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(Stile.cella("Elemento", "TestoPiccolo", 2.4))
	for titolo_della_colonna in numeri:
		r.add_child(Stile.cella(titolo_della_colonna, "TestoPiccolo", 1.0, true, false))
	return r
