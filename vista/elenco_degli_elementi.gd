class_name ElencoDegliElementi
extends VBoxContainer
## La scheda con tutti gli elementi della run (R-COS-773, R-COS-818). Ferme in cima la massa della stella con il segno
## sulla fascia della sua classe (R-COS-2425), gli effetti che agiscono adesso e i titoli delle colonne (R-GEN-344); sotto,
## qui, le righe che scorrono. Si apre nelle finestre comuni, dal bottone nella testata della Run. Legge la partita e non
## fa conti (R-GEN-327).

## Il segno di un elemento il cui effetto agisce in questa run (R-COS-1851).
const SEGNO_DELL_EFFETTO := Nomi.STELLINA
## Quante righe si riscrivono in un passo dell'aggiornamento.
const RIGHE_PER_PASSO := 10

var partita: Partita
var _effetti := VBoxContainer.new()
var _testo_degli_effetti := ""
var _con_effetto: Array = []
## La produzione al secondo di ogni elemento, contata una volta per giro: le righe la leggono da qui.
var _al_secondo := {}
## Cio che resta fermo sopra le righe.
var _in_testa := VBoxContainer.new()
var _massa := Stile.testo("", "TestoPiccolo")
var _fascia := Control.new()
## Il segno sulla fascia, da 0 a 1.
var _posto_nella_fascia := 0.0


func _init(la_partita: Partita) -> void:
	partita = la_partita
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", Stile.SPAZIO_TRA_LE_COLONNE_DELL_ELENCO)
	_in_testa.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_SCHEDA_DEL_FOGLIO)
	_fascia.custom_minimum_size.y = Stile.SEGNO_SULLA_FASCIA.y
	_fascia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fascia.draw.connect(_disegna_la_fascia)
	_effetti.visible = false
	for pezzo in [_massa, _fascia, _effetti, testa()]:
		_in_testa.add_child(pezzo)
	Passi.falli(passi_dell_aggiornamento())


## Le righe della finestra: il titolo, la testa ferma e questo elenco, che scorre.
func righe_della_finestra() -> Array:
	return [Stile.testo("Elementi", "Titolo"), _in_testa, self]


## Riscrive gli effetti e le righe, un gruppo di righe per passo (R-GEN-556). La produzione si conta prima: la leggono
## tutte le righe.
func passi_dell_aggiornamento() -> Array[Callable]:
	var passi: Array[Callable] = [_aggiorna_la_massa, _conta_la_produzione, _aggiorna_gli_effetti_e_le_righe]
	for da in range(0, partita.elementi_della_run().size(), RIGHE_PER_PASSO):
		passi.append(_riscrivi_le_righe.bind(da))
	return passi


func _aggiorna_la_massa() -> void:
	_massa.text = IntestazioneDellaRun.sotto(partita)
	_massa.visible = _massa.text != ""
	_fascia.visible = _massa.visible and partita.classe in Classi.ORDINE and not partita.e_la_run_del_sole
	if _fascia.visible:
		_posto_nella_fascia = Classi.posizione_nella_fascia(partita.classe,
			Censimento.massa(partita.classe, partita.metallicita_totale.a_float()))
		Stile.ridisegna_se_cambia(_fascia, [_posto_nella_fascia])


## La fascia della classe, e il segno d'avorio dove sta la massa.
func _disegna_la_fascia() -> void:
	var segno := Stile.SEGNO_SULLA_FASCIA
	var larga := minf(_fascia.size.x, Stile.FASCIA_DELLA_MASSA.x)
	Stile.disegna_una_barra(_fascia, Rect2(Vector2(0.0, (segno.y - Stile.FASCIA_DELLA_MASSA.y) / 2.0),
		Vector2(larga, Stile.FASCIA_DELLA_MASSA.y)), 1.0, Stile.C_BORDO)
	Stile.disegna_una_barra(_fascia, Rect2(Vector2((larga - segno.x) * _posto_nella_fascia, 0.0), segno), 1.0,
		Stile.C_INCHIOSTRO)


func _conta_la_produzione() -> void:
	_al_secondo = partita.produzioni_al_secondo()


## Con un elemento in piu o in meno le righe si rifanno tutte insieme.
func _aggiorna_gli_effetti_e_le_righe() -> void:
	var voci := EffettiDegliElementi.nella_run(partita)
	_aggiorna_gli_effetti(voci)
	_con_effetto = elementi_con_effetto(voci)
	var elementi := partita.elementi_della_run()
	if get_child_count() != elementi.size():
		Stile.svuota(self)
		for e in elementi:
			add_child(riga(e, _numeri_di(e), e in _con_effetto))


func _numeri_di(e: String) -> Array:
	return [partita.disponibile(e), _al_secondo.get(e, NumeroGrande.zero()), partita.quantita_prodotta(e)]


## Le righe ci sono gia: cambiano solo i testi, senza costruirne di nuove per leggerli.
func _riscrivi_le_righe(da: int) -> void:
	var elementi := partita.elementi_della_run()
	if get_child_count() != elementi.size():
		return
	for i in range(da, mini(da + RIGHE_PER_PASSO, elementi.size())):
		var testi := testi_della_riga(elementi[i], _numeri_di(elementi[i]), elementi[i] in _con_effetto)
		var celle: Node = get_child(i)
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
	var testi := [Nomi.elemento(elemento) + (TestoConTasselli.CODA if con_il_segno else "")]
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
