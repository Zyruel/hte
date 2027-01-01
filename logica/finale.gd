class_name Finale
extends RefCounted
## Il finale, Espansione continua: l'orologio delle decadi cosmiche (R-COS-306). Solo conti, senza nodi di Godot: il
## capitolo 7 (capitolo_7.gd) lo chiama al reset, dopo la mappa, nell'ordine del simulatore
## (partita_dei_capitoli.py, _capitolo_7_al_reset: prima la mappa con Laniakea, poi l'orologio, poi lo strato 2 delle
## voci uniche).
##
## Le regole: docs/cosmo/01-design-capitolo-7-e-finale.md, sezione Finale (R-COS-306, R-COS-486, R-COS-510 -
## R-COS-513, R-COS-624 - R-COS-626, R-COS-638, R-COS-1837, le tappe da R-COS-406 a R-COS-414 con R-COS-515 e
## R-COS-516) e, per il prototipo, la sezione "Il finale nel prototipo". I numeri sono quelli del simulatore
## (parametri_dei_capitoli.py, capitolo_7), letti il 2026-11-28: le prove li confrontano con il caso
## "finale/numeri".
##
## Come avanza (R-COS-624): ogni orologio radioattivo conta cio che il suo elemento ha prodotto da quando l'orologio e
## entrato nel suo tratto, e lo legge sulla scala della Tavola (la radice di totale / soglia, R-GEN-242), con la soglia
## dell'elemento per il fattore degli orologi. La quota dell'isotopo moltiplica sia il totale sia la soglia, quindi non
## cambia il ritmo: qui non si moltiplica nessuna delle due. Al livello k l'orologio esce dalla decade di entrata piu k
## meno 1, fino alla fine del tratto; poi entra nel tratto dopo. Il Grande Freddo arriva quando l'orologio esce dalla
## decade 100 (R-COS-625): l'orologio si ferma all'era oscura, e il momento a schermo (lo spegnimento, la pagina
## dell'era oscura e la pagina finale, R-COS-425, R-COS-488) lo fa la vista, una volta sola.

## Gli orologi, in ordine (R-COS-510, R-COS-511): la voce dell'album Isotopi, l'elemento che leggono, la quota
## dell'isotopo nell'elemento naturale (la scheda la mostra), il tratto di decadi. Il protone legge il totale
## dell'idrogeno; i buchi neri le copie ottenute della voce Buco nero stellare, sulla soglia di una copia.
const OROLOGI := [
	{"voce": "Torio-232", "elemento": "torio", "quota": 0.9998, "da": 10, "a": 10},
	{"voce": "Samario-147", "elemento": "samario", "quota": 0.15, "da": 11, "a": 13},
	{"voce": "Indio-115", "elemento": "indio", "quota": 0.95719, "da": 14, "a": 14},
	{"voce": "Neodimio-144", "elemento": "neodimio", "quota": 0.23798, "da": 15, "a": 16},
	{"voce": "Vanadio-50", "elemento": "vanadio", "quota": 0.0025, "da": 17, "a": 17},
	{"voce": "Tungsteno-180", "elemento": "tungsteno", "quota": 0.0012, "da": 18, "a": 18},
	{"voce": "Bismuto-209", "elemento": "bismuto", "quota": 1.0, "da": 19, "a": 19},
	{"voce": "Tellurio-130", "elemento": "tellurio", "quota": 0.3408, "da": 20, "a": 20},
	{"voce": "Xeno-136", "elemento": "xeno", "quota": 0.08857, "da": 21, "a": 21},
	{"voce": "Xeno-124", "elemento": "xeno", "quota": 0.00095, "da": 22, "a": 23},
	{"voce": "Tellurio-128", "elemento": "tellurio", "quota": 0.3174, "da": 24, "a": 36},
	{"voce": "", "nome": "protone", "elemento": "idrogeno", "quota": 1.0, "da": 37, "a": 67},
	{"voce": "", "nome": "buco nero", "copie": "Buco nero stellare", "soglia_copie": 1, "da": 68, "a": 100},
]
## Un livello piu alto di ogni tratto, per i totali che non stanno nei numeri interi (_livello).
const LIVELLO_MOLTO_ALTO := 1000
## Il fattore sulla soglia degli undici orologi radioattivi, non del protone e dei buchi neri (R-COS-638).
const FATTORE_DEGLI_OROLOGI := 7.5
## Il fattore dei salvataggi che non lo dicono.
const FATTORE_SE_NON_E_SCRITTO := 4.2
## Le tappe che danno una voce dell'album Destini stellari (R-COS-410, R-COS-516, R-COS-413).
const VOCI_DELLE_DECADI := {13: "Nana bianca di elio", 17: "Nana nera", 98: "Buco nero che evapora"}
## La galassia nata dalla fusione (R-COS-407, R-COS-626): un tentativo alla partenza con il 50%, certa alla decade 11.
const FUSIONE := "Galassia nata dalla fusione"
const PARTENZA_DELLA_FUSIONE := 0.5
const FUSIONE_CERTA_DALLA := 11
## La voce del protone (R-COS-497): arriva quando l'orologio entra nel suo tratto.
const VOCE_DEL_PROTONE := "Idrogeno-1"
## L'orologio esce dalla decade 100: il Grande Freddo (R-COS-625).
const GRANDE_FREDDO := 101
## Dalla decade 11 i filamenti sono fermi (R-COS-1837).
const MAPPA_FERMA_DALLA := 11
## Le pagine dell'orologio (R-COS-1264): la decade in cui si aprono. L'era oscura non e qui: si apre nel momento del
## Grande Freddo, sul nero dello spegnimento, e non dopo il riepilogo come le altre.
const PAGINE := {10: "L'era delle stelle", 14: "Le ultime stelle", 15: "L'era degenere", 38: "L'era dei buchi neri"}
## Le ere come fasce della linea (R-COS-487): dove cominciano. L'era oscura comincia oltre la decade 100.
const ERE := [["L'era delle stelle", 10], ["L'era degenere", 15], ["L'era dei buchi neri", 38], ["L'era oscura", 101]]

## Il numero del finale nel codice: a schermo si chiama Finale, Espansione continua (R-COS-242).
const CAPITOLO := 8

## Il finale e aperto: Laniakea e arrivata (R-COS-242).
var aperto := false
## Lo stato dell'orologio, come nel simulatore: l'orologio che misura (indice in OROLOGI), il prossimo da guardare, la
## decade in cui il tratto e entrato, la fine del tratto (cresce se un orologio dopo e saltato), la decade di adesso e
## il valore da cui il tratto conta.
var indice := 0
var prossimo := 1
var entrata := 10
var fine := 10
var decade := 10
var inizio := NumeroGrande.zero()
## Il fattore con cui e cominciato il tratto di adesso: un tratto cominciato prima di un cambio del fattore va avanti con
## il suo, perche con quello nuovo l'orologio resterebbe fermo finche la produzione non recupera.
var fattore_del_tratto := FATTORE_DEGLI_OROLOGI
## Gli orologi saltati perche il loro elemento non era ancora prodotto (R-COS-511): continua quello di prima.
var continuati: Array = []
var grande_freddo := false
## Il momento del Grande Freddo e stato visto fino alla pagina finale (R-COS-425, R-COS-488): si vede una volta sola. Una
## partita gia oltre il Grande Freddo che non lo ha visto (della 2.20.0, o chiusa a meta del momento) lo vede alla
## prossima apertura.
var grande_freddo_visto := false
## La decade in cui ogni voce dell'orologio e arrivata, per il suo strato 2 (A-COS-101).
var decade_all_arrivo := {}
## Le pagine da mostrare a tutto schermo dopo il riepilogo (scelta di design "X: a tutto schermo"), in ordine.
var pagine_da_mostrare: Array = []


## La decade dell'orologio all'inizio di un reset ferma i filamenti? (R-COS-1837: la run che porta l'orologio alla decade
## 11 li fa ancora scorrere, quelle dopo no; i nodi accesi continuano a cadere.)
func mappa_ferma() -> bool:
	return aperto and decade >= MAPPA_FERMA_DALLA


## Il momento del Grande Freddo aspetta di essere visto.
func momento_da_mostrare() -> bool:
	return grande_freddo and not grande_freddo_visto


## I numeri della pagina finale (R-COS-1266): gli elementi nella Tavola, le voci negli album, le generazioni di stelle
## (i reset fatti, come negli achievement, R-COS-1083) e gli achievement ottenuti. La vista li scrive.
static func numeri_della_pagina_finale(p: Partita) -> Dictionary:
	var elementi := 0
	for c in DatiDellaTavola.FILA:
		if Tavola.aperta(p, String(c["elemento"])):
			elementi += 1
	var voci := 0
	for v in DatiDegliAlbum.VOCI:
		if p.album.copie_di(String(v["nome"])) > 0:
			voci += 1
	return {"elementi": elementi, "elementi_tutti": DatiDellaTavola.FILA.size(), "voci": voci,
		"voci_tutte": DatiDegliAlbum.VOCI.size(), "generazioni": p.numero_run - 1,
		"achievement": p.achievement.fatti.size()}


func orologio() -> Dictionary:
	return OROLOGI[indice]


## Il nome dell'orologio di adesso: la voce, o "protone" e "buco nero".
static func nome_dell_orologio(o: Dictionary) -> String:
	return String(o["voce"]) if String(o["voce"]) != "" else String(o["nome"])


## Le voci che arrivano con l'orologio: gli orologi radioattivi, l'idrogeno-1, le tappe e la galassia nata dalla
## fusione (partita_delle_voci_uniche.py, voci_dell_orologio).
static func voci_dell_orologio() -> Array:
	var voci := []
	for o in OROLOGI:
		if String(o["voce"]) != "":
			voci.append(o["voce"])
	voci.append(VOCE_DEL_PROTONE)
	voci += VOCI_DELLE_DECADI.values()
	voci.append(FUSIONE)
	return voci


func _inizio_di(p: Partita, o: Dictionary) -> NumeroGrande:
	if o.has("copie"):
		return NumeroGrande.da(p.album.copie_di(String(o["copie"])))
	return Tavola.totale(p, String(o["elemento"]))


func _prodotto(p: Partita, o: Dictionary) -> bool:
	return o.has("copie") or not Tavola.totale(p, String(o["elemento"])).e_zero()


## Il livello dell'orologio o da quando il suo tratto ha cominciato a contare (R-COS-624).
func _livello(p: Partita, o: Dictionary) -> int:
	if o.has("copie"):
		var copie := NumeroGrande.da(p.album.copie_di(String(o["copie"]))).meno(inizio)
		return Tavola.livello(copie, float(o["soglia_copie"]))
	var soglia := Tavola.soglia(String(o["elemento"]))
	if soglia <= 0.0:
		return 0
	var fattore := fattore_del_tratto if String(o["voce"]) != "" else 1.0
	var letto := Tavola.totale(p, String(o["elemento"])).meno(inizio)
	# Oltre 10^18 volte la soglia il livello non sta in un numero intero; un tratto ha al massimo 33 decadi, quindi
	# basta dire "molto": l'orologio si ferma comunque alla fine del tratto.
	if not letto.e_zero() and letto.diviso(soglia * fattore).log10() > 18.0:
		return LIVELLO_MOLTO_ALTO
	return Tavola.livello(letto, soglia * fattore)


## Laniakea e arrivata: l'orologio parte alla decade 10, con la voce del torio-232 e il tentativo della galassia nata
## dalla fusione. "fusione_riuscita" lo decide chi chiama (il caso, o le prove). Restituisce le voci date.
func apri(p: Partita, fusione_riuscita: bool) -> Array:
	aperto = true
	# Nel codice il finale e il capitolo 8 (R-COS-242): l'album mette le sue voci sotto "Finale".
	p.apri_il_capitolo(CAPITOLO)
	var o: Dictionary = OROLOGI[0]
	indice = 0
	prossimo = 1
	entrata = int(o["da"])
	fine = int(o["a"])
	decade = entrata
	inizio = _inizio_di(p, o)
	fattore_del_tratto = FATTORE_DEGLI_OROLOGI
	var voci := [String(o["voce"])]
	p.album.aggiungi_copia(String(o["voce"]))
	if fusione_riuscita:
		p.album.aggiungi_copia(FUSIONE)
		voci.append(FUSIONE)
	pagine_da_mostrare.append(PAGINE[10])
	return voci


## L'orologio dopo un reset (R-COS-511, R-COS-624, partita_dei_capitoli.py, _avanza_orologio). Restituisce
## {"decadi_passate", "voci"}.
func avanza(p: Partita) -> Dictionary:
	var passate := []
	var voci := []
	while not grande_freddo:
		var o: Dictionary = OROLOGI[indice]
		var nuova := mini(fine + 1, entrata + _livello(p, o))
		for d in range(decade + 1, nuova + 1):
			passate.append(d)
			voci += _tappa(p, d)
		decade = maxi(decade, nuova)
		if decade >= GRANDE_FREDDO:
			grande_freddo = true
			break
		if decade <= fine or prossimo >= OROLOGI.size():
			break
		var dopo: Dictionary = OROLOGI[prossimo]
		prossimo += 1
		if not _prodotto(p, dopo):
			fine = int(dopo["a"])
			continuati.append(nome_dell_orologio(dopo))
			continue
		indice = prossimo - 1
		entrata = int(dopo["da"])
		fine = int(dopo["a"])
		inizio = _inizio_di(p, dopo)
		fattore_del_tratto = FATTORE_DEGLI_OROLOGI
		var voce := String(dopo["voce"])
		if voce == "" and dopo.get("nome", "") == "protone":
			voce = VOCE_DEL_PROTONE
		if voce != "":
			p.album.aggiungi_copia(voce)
			voci.append(voce)
	return {"decadi_passate": passate, "voci": voci}


## Cio che arriva quando l'orologio entra nella decade d: la voce della tappa, la galassia nata dalla fusione se non e
## ancora arrivata (certa alla decade 11) e la pagina della decade.
func _tappa(p: Partita, d: int) -> Array:
	var voci := []
	if VOCI_DELLE_DECADI.has(d):
		p.album.aggiungi_copia(VOCI_DELLE_DECADI[d])
		voci.append(VOCI_DELLE_DECADI[d])
	if d >= FUSIONE_CERTA_DALLA and p.album.copie_di(FUSIONE) == 0:
		p.album.aggiungi_copia(FUSIONE)
		voci.append(FUSIONE)
	if PAGINE.has(d):
		pagine_da_mostrare.append(PAGINE[d])
	return voci


## Lo strato 2 delle voci dell'orologio (A-COS-101; partita_delle_voci_uniche.py, _voci_uniche_dell_orologio): la copia
## n quando l'orologio e n - 1 decadi dopo quella del reset in cui la voce e arrivata, una per reset, fino allo strato 2.
func voci_uniche_verso_lo_strato_2(p: Partita) -> Array:
	var date := []
	if not aperto:
		return date
	for v in voci_dell_orologio():
		var copie := p.album.copie_di(v)
		if copie < 1:
			continue
		if not decade_all_arrivo.has(v):
			decade_all_arrivo[v] = decade
			continue
		var dovute := mini(1 + decade - int(decade_all_arrivo[v]), DatiDegliAlbum.COPIE_PER_LO_STRATO_2)
		if copie < dovute:
			p.album.aggiungi_copia(v)
			date.append(v)
	return date


## Quanto ha fatto l'orologio di adesso verso la decade dopo, da 0 a 1, per le tacche della fila: il livello della
## Tavola e una radice, quindi la frazione e quella della radice tra il livello e il successivo.
func verso_la_decade_dopo(p: Partita) -> float:
	if not aperto or grande_freddo:
		return 0.0
	var o: Dictionary = OROLOGI[indice]
	var soglia: float
	var letto: NumeroGrande
	if o.has("copie"):
		soglia = float(o["soglia_copie"])
		letto = NumeroGrande.da(p.album.copie_di(String(o["copie"]))).meno(inizio)
	else:
		soglia = Tavola.soglia(String(o["elemento"]))
		if String(o["voce"]) != "":
			soglia *= fattore_del_tratto
		letto = Tavola.totale(p, String(o["elemento"])).meno(inizio)
	if soglia <= 0.0 or letto.e_zero():
		return 0.0
	var radice := pow(10.0, letto.diviso(soglia).log10() / 2.0)
	# al livello L l'orologio e alla decade entrata + L: la decade dopo arriva al livello L + 1
	var livello := float(decade - entrata)
	return clampf(radice - livello, 0.0, 1.0)


## Cio che un orologio legge, pesato con la quota dell'isotopo (R-COS-512), anche se e gia fatto: la fascia di Futuro
## lo dice quando la si tocca (R-COS-2080).
static func letto_dall_orologio(p: Partita, o: Dictionary) -> NumeroGrande:
	if o.has("copie"):
		return NumeroGrande.da(p.album.copie_di(String(o["copie"])))
	return Tavola.totale(p, String(o["elemento"])).per(float(o["quota"]))


## L'eta dell'universo a una decade, a parole: 10 con l'esponente in apice ("10¹⁵ anni").
static func eta_della_decade(d: int) -> String:
	var apici := "⁰¹²³⁴⁵⁶⁷⁸⁹"
	var esponente := ""
	for c in str(d):
		esponente += apici[int(c)]
	return "10%s anni" % esponente


## L'era di una decade (R-COS-487).
static func era_della_decade(d: int) -> String:
	var nome := String(ERE[0][0])
	for e in ERE:
		if d >= int(e[1]):
			nome = String(e[0])
	return nome


func a_dizionario() -> Dictionary:
	return {"aperto": aperto, "indice": indice, "prossimo": prossimo, "entrata": entrata, "fine": fine,
		"decade": decade, "inizio": inizio.a_dizionario(), "fattore_del_tratto": fattore_del_tratto, "continuati": continuati.duplicate(),
		"grande_freddo": grande_freddo, "grande_freddo_visto": grande_freddo_visto, "decade_all_arrivo": decade_all_arrivo.duplicate(),
		"pagine_da_mostrare": pagine_da_mostrare.duplicate()}


static func da_dizionario(d: Dictionary) -> Finale:
	var f := Finale.new()
	f.aperto = bool(d.get("aperto", false))
	f.indice = int(d.get("indice", 0))
	f.prossimo = int(d.get("prossimo", 1))
	f.entrata = int(d.get("entrata", 10))
	f.fine = int(d.get("fine", 10))
	f.decade = int(d.get("decade", 10))
	if d.has("inizio"):
		f.inizio = NumeroGrande.da_dizionario(d["inizio"])
	f.fattore_del_tratto = float(d.get("fattore_del_tratto", FATTORE_SE_NON_E_SCRITTO))
	f.continuati = Array(d.get("continuati", [])).map(func(x): return String(x))
	f.grande_freddo = bool(d.get("grande_freddo", false))
	# Una partita della 2.20.0 gia oltre il Grande Freddo non ha la chiave: non lo ha visto, e lo vede ora.
	f.grande_freddo_visto = bool(d.get("grande_freddo_visto", false))
	for k in d.get("decade_all_arrivo", {}):
		f.decade_all_arrivo[String(k)] = int(d["decade_all_arrivo"][k])
	f.pagine_da_mostrare = Array(d.get("pagine_da_mostrare", [])).map(func(x): return String(x))
	return f
