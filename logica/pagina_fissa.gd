class_name PaginaFissa
extends RefCounted
## La pagina fissa della run del Sole: le catene di decadimento alla chiusura e il decadimento che continua dopo, a ogni
## run, sulla scala del tempo del Sistema Solare. Solo conti, senza stato: lo stato (la scorta e l'eta) sta nella
## partita, e la partita chiama queste funzioni alla chiusura della run del Sole (capitolo_6.gd) e a ogni reset dopo
## (reset_della_partita.gd), nell'ordine del simulatore.
##
## Le regole: R-COS-717, R-COS-720, R-COS-721, R-COS-722, R-COS-724, da R-COS-961 a R-COS-964 e R-COS-966 in
## docs/cosmo/03-bilanciamento-tavola-e-album.md; le righe da R-COS-706 a R-COS-716 e da R-COS-992 a R-COS-995 in
## docs/cosmo/01-design-album-elementi.md, che stanno in righe_della_tavola.gd con il posto "sole". I numeri sono quelli
## del simulatore (modello_della_tavola.py: catene_del_sole, scorta_della_pagina, parti_alla_nascita, frazione_decaduta,
## eta_della_pagina_dopo, decadimento_della_pagina_tra; partita_dei_capitoli.py, _chiudi_sole), letti il 2026-11-28
## (sessione 9b-9 della scaletta del progetto).
##
## In parole: la pagina fissa tiene una scorta delle teste delle catene, plutonio, uranio, torio, e del potassio, il loro
## totale prodotto all'inizio della run del Sole, la materia da cui nasce il Sistema Solare. Dopo non riceve altro e cala.
## Un secondo di run vale ANNI_AL_SECONDO anni del Sistema Solare, e in un tratto di anni ogni testa perde la parte che i
## suoi isotopi veri perdono in quegli anni, con i loro tempi di dimezzamento. Cio che decade scende lungo le catene,
## riga dopo riga, fino al piombo: gli elementi a meta catena non hanno una scorta, passano avanti subito cio che
## ricevono, perche vivono da secondi a millenni contro i miliardi di anni delle teste.

## Le teste della pagina, nell'ordine del simulatore (teste_della_pagina): quelle da cui parte una riga della run del Sole e
## che non sono elementi del decadimento.
const TESTE := ["potassio", "plutonio", "uranio", "torio"]
## Gli elementi del decadimento (R-COS-148, R-COS-150): arrivano nella Tavola all'accensione della run del Sole, se uranio
## e torio ci sono gia (R-COS-614), e non hanno una quantita loro (R-COS-722).
const ELEMENTI_DEL_DECADIMENTO := ["polonio", "astato", "radon", "francio", "radio", "attinio", "protoattinio", "promezio"]
## Gli anni del Sistema Solare in un secondo di run (R-COS-962, R-COS-1033), tarati con il test del simulatore.
const ANNI_AL_SECONDO := 180000.0
## L'eta di oggi del Sistema Solare: l'eta dei solidi piu antichi, 4.567,2 milioni di anni (F-COS-179).
const ETA_DEL_SISTEMA_SOLARE := 4.5672e9
## Per ogni testa: [parte dell'elemento oggi, tempo di dimezzamento in anni] dei suoi isotopi che decadono; la parte e
## -1 dove l'elemento e tutto quell'isotopo. Plutonio-244 81,3 milioni di anni (F-COS-1093); uranio-238 4,468 miliardi e
## il 99,2742%, uranio-235 704 milioni e lo 0,7204% (F-COS-1152); torio-232 14,0 miliardi, tutto il torio (F-COS-1151,
## F-COS-122); potassio-40 1,248 miliardi, lo 0,0117% del potassio (F-COS-122, F-COS-379).
const ISOTOPI := {
	"plutonio": [[-1.0, 8.13e7]],
	"uranio": [[0.992742, 4.468e9], [0.007204, 7.04e8]],
	"torio": [[-1.0, 1.40e10]],
	"potassio": [[0.000117, 1.248e9]],
}


## Le righe della run del Sole accese, dagli effetti della tavola letti all'inizio della run: [[chi aiuta, elemento,
## moltiplicatore]].
static func trasformazioni(effetti_tavola: Dictionary) -> Array:
	return effetti_tavola.get("trasformazioni_sole", [])


## Le catene della run del Sole (R-COS-720), nell'ordine delle catene, dalla testa al piombo (R-COS-719): una riga agisce
## dopo tutte quelle che danno il suo elemento. L'elemento che aiuta e il suo totale ("totali") piu cio che le righe prima
## nella catena gli hanno dato. Chi aiuta "torio<uranio" (R-COS-993) agisce solo su cio che le righe dell'uranio danno al
## torio, e aspetta solo l'uranio. Restituisce {elemento: quanto ne danno le righe}. E Modello.catene_del_sole del
## simulatore: i conti sono lineari.
static func catene(totali: Dictionary, righe: Array) -> Dictionary:
	var chi_da := {}
	var ordine := []
	for t in righe:
		var aiuta: String = t[0]
		if not chi_da.has(t[1]):
			chi_da[t[1]] = []
		if not aiuta in chi_da[t[1]]:
			chi_da[t[1]].append(aiuta)
		if not aiuta in ordine:
			ordine.append(aiuta)
		if "<" in aiuta:
			if not chi_da.has(aiuta):
				chi_da[aiuta] = []
			var da := aiuta.split("<")[1]
			if not da in chi_da[aiuta]:
				chi_da[aiuta].append(da)
	var fatti := []
	var dati := {}
	# Quanto le righe di un elemento hanno dato a un altro: "uranio>torio".
	var da_chi := {}
	while not ordine.is_empty():
		var pronto := ""
		for x in ordine:
			var aspetta := false
			for y in chi_da.get(x, []):
				if y != x and not y in fatti:
					aspetta = true
					break
			if not aspetta:
				pronto = x
				break
		# Un giro nelle catene non c'e: se ci fosse, la riga resterebbe ferma e il gioco lo direbbe nelle prove.
		assert(pronto != "", "le catene del Sole hanno un giro")
		if pronto == "":
			break
		ordine.erase(pronto)
		var quanto := 0.0
		if "<" in pronto:
			var parti := pronto.split("<")
			quanto = float(da_chi.get(parti[1] + ">" + parti[0], 0.0))
		else:
			quanto = float(totali.get(pronto, 0.0)) + float(dati.get(pronto, 0.0))
		for t in righe:
			if t[0] == pronto:
				var dato: float = quanto * (float(t[2]) - 1.0)
				dati[t[1]] = float(dati.get(t[1], 0.0)) + dato
				var chiave: String = pronto + ">" + t[1]
				da_chi[chiave] = float(da_chi.get(chiave, 0.0)) + dato
		fatti.append(pronto)
	return dati


## I totali di adesso delle teste e degli elementi delle catene, in numeri con la virgola: sono quantita piccole (il
## potassio arriva a qualche migliaio), che le catene contano come il simulatore.
static func totali_delle_catene(elementi_totali: Dictionary, righe: Array) -> Dictionary:
	var totali := {}
	for t in righe:
		var e: String = t[0].split("<")[0]
		if elementi_totali.has(e):
			totali[e] = elementi_totali[e].a_float()
	return totali


## La scorta della pagina fissa (R-COS-724): il totale prodotto delle teste all'inizio della run del Sole, solo quelle che
## ci sono.
static func scorta(elementi_totali: Dictionary) -> Dictionary:
	var s := {}
	for e in TESTE:
		if elementi_totali.has(e) and elementi_totali[e].a_float() > 0.0:
			s[e] = elementi_totali[e].a_float()
	return s


## Le parti alla nascita del Sistema Solare degli isotopi che decadono (R-COS-963): [[parte, tempo di dimezzamento]]. La
## parte di oggi si porta indietro dell'eta del Sistema Solare, 2^(eta/T) volte; gli isotopi stabili dell'elemento sono
## cio che manca a 1 oggi, com'erano; poi si divide per il totale di allora. L'uranio non ha isotopi stabili: il resto,
## l'uranio-234, e un anello della catena. E una deduzione dai fatti letti, come nel simulatore.
static func parti_alla_nascita(elemento: String) -> Array:
	var isotopi: Array = ISOTOPI.get(elemento, [])
	if isotopi.is_empty():
		return []
	if isotopi.all(func(i): return float(i[0]) < 0.0):
		return isotopi.map(func(i): return [1.0, float(i[1])])
	var allora := []
	var somma_oggi := 0.0
	for i in isotopi:
		allora.append(float(i[0]) * pow(2.0, ETA_DEL_SISTEMA_SOLARE / float(i[1])))
		somma_oggi += float(i[0])
	var stabili := 0.0 if elemento == "uranio" else maxf(0.0, 1.0 - somma_oggi)
	var totale := stabili
	for a in allora:
		totale += a
	var parti := []
	for k in isotopi.size():
		parti.append([allora[k] / totale, float(isotopi[k][1])])
	return parti


## La parte della scorta di un elemento che decade tra l'eta "da" e l'eta "a" del Sistema Solare, in anni: la somma sugli
## isotopi della parte alla nascita per (2^(-da/T) - 2^(-a/T)).
static func frazione_decaduta(elemento: String, da: float, a: float) -> float:
	if a <= da:
		return 0.0
	var f := 0.0
	for p in parti_alla_nascita(elemento):
		f += float(p[0]) * (pow(2.0, -da / float(p[1])) - pow(2.0, -a / float(p[1])))
	return f


## L'eta del Sistema Solare alla fine di una run di "secondi" di run che comincia all'eta "eta": avanza con la scala ma
## prima del finale non supera oggi (R-COS-962). Il finale (R-COS-964) e il capitolo 7, che il prototipo non ha ancora.
static func eta_dopo(eta: float, secondi: float) -> float:
	return maxf(eta, minf(ETA_DEL_SISTEMA_SOLARE, eta + secondi * ANNI_AL_SECONDO))


## Cio che il decadimento da tra l'eta "da" e l'eta "a" (R-COS-721, R-COS-961): ogni testa della scorta per la sua
## frazione decaduta, poi le righe della run del Sole nell'ordine delle catene. {elemento: quanto}, solo sopra zero.
static func decadimento_tra(scorta_della_pagina: Dictionary, righe: Array, da: float, a: float) -> Dictionary:
	if a <= da or scorta_della_pagina.is_empty() or righe.is_empty():
		return {}
	var decadute := {}
	for e in scorta_della_pagina:
		var q: float = float(scorta_della_pagina[e]) * frazione_decaduta(e, da, a)
		if q > 0.0:
			decadute[e] = q
	var dati := catene(decadute, righe)
	var risultato := {}
	for e in dati:
		if dati[e] > 0.0:
			risultato[e] = dati[e]
	return risultato


## Aggiunge ai totali della partita cio che le catene o il decadimento danno, e apre le caselle degli elementi nuovi.
## Restituisce le stesse quantita in NumeroGrande, per il riepilogo.
static func aggiungi(p: Partita, dati: Dictionary) -> Dictionary:
	var dati_grandi := {}
	for e in dati:
		# La catena si blocca anche fuori dalla run (R-COS-1645): un elemento chiuso nell'albero non arriva.
		if not AlberoDegliElementi.elemento_aperto(p.albero, e):
			continue
		var q := NumeroGrande.da(dati[e])
		p._aggiungi_al_totale(e, q)
		p.album.elemento_nuovo(e)
		dati_grandi[e] = q
	return dati_grandi


## Alla chiusura della run del Sole (R-COS-720, R-COS-721, simulatore: _chiudi_sole). Le catene, una volta, sui totali
## dell'inizio della run, con le righe lette all'inizio; poi la scorta della pagina, presa dagli stessi totali, prima di
## aggiungere quello che le catene danno; poi il decadimento a tempo dal completamento alla chiusura, se la run e
## completata: l'eta del Sistema Solare parte da zero al completamento. Restituisce {"catene", "decadimento"} in
## NumeroGrande, per il riepilogo.
static func alla_chiusura_del_sole(p: Partita, secondi_dopo_il_completamento: float) -> Dictionary:
	var righe := trasformazioni(p.effetti_tavola)
	var dalle_catene := catene(totali_delle_catene(p.elementi_totali, righe), righe)
	p.pagina_fissa = scorta(p.elementi_totali)
	p.eta_della_pagina = eta_dopo(0.0, maxf(0.0, secondi_dopo_il_completamento))
	var decadimento := decadimento_tra(p.pagina_fissa, righe, 0.0, p.eta_della_pagina)
	var solo_sopra_zero := {}
	for e in dalle_catene:
		if dalle_catene[e] > 0.0:
			solo_sopra_zero[e] = dalle_catene[e]
	return {"catene": aggiungi(p, solo_sopra_zero), "decadimento": aggiungi(p, decadimento)}


## Al reset di una run dopo la run del Sole (R-COS-721, simulatore: la fine di gioca_run): l'eta avanza per i secondi
## della run, e la pagina da cio che decade in quel tratto, con le righe e i livelli dell'inizio della run. Non e
## produzione della stella: non ha il fattore di resa. Vuoto prima della run del Sole.
static func al_reset(p: Partita, secondi_di_run: float) -> Dictionary:
	if p.pagina_fissa.is_empty():
		return {}
	var prima := p.eta_della_pagina
	p.eta_della_pagina = eta_dopo(prima, secondi_di_run)
	return aggiungi(p, decadimento_tra(p.pagina_fissa, trasformazioni(p.effetti_tavola), prima, p.eta_della_pagina))
