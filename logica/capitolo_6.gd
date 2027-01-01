class_name Capitolo6
extends RefCounted
## Il capitolo 6, Sistema Solare e Terra, quello che succede fuori dalla run del Sole (la run e in run_del_sole.gd):
## quando si apre, quando parte la run del Sole, l'accensione, le voci dei corpi, la chiusura e la Vita. Solo conti,
## senza nodi di Godot: la partita chiama queste funzioni, nell'ordine del simulatore.
##
## Le regole: docs/cosmo/01-design.md, Capitolo 6 (da R-COS-291 a R-COS-301, R-COS-2285, da R-COS-607 a R-COS-615, R-COS-669 -
## R-COS-671, R-COS-721 e, per il prototipo, le regole della sezione "Il capitolo 6 nel prototipo"), R-COS-284 e
## R-COS-309 (la Vita). I numeri sono quelli del simulatore (partita_dei_capitoli.py, deve_giocare_il_sole,
## prepara_sole, _chiudi_sole, _luna_e_vita, e l'apertura in _capitolo_5_al_reset).
##
## Le catene del decadimento e la pagina fissa alla chiusura stanno in pagina_fissa.gd.

## Le voci comuni dell'album Pianeti che aprono il capitolo 6 (R-COS-284): cinque qualsiasi delle sette.
const VOCI_COMUNI_DEI_PIANETI := ["Disco protoplanetario", "Disco di detriti", "Pianeta terrestre", "Super-Terra",
	"Mini-Nettuno", "Nettuniano", "Gigante gassoso"]
const VOCI_PER_IL_CAPITOLO_6 := 5
## Le voci comuni dell'album Sistema Solare che aprono la Vita, con Theia (R-COS-309, R-COS-310), e i sei elementi
## della biologia allo strato 1.
const VOCI_DELLA_VITA := ["Sole", "Mercurio", "Venere", "Terra", "Marte", "Giove", "Saturno", "Urano", "Nettuno",
	"Theia", "Luna", "Fascia degli asteroidi", "Cerere", "Fascia di Kuiper", "Plutone"]
const ELEMENTI_DELLA_VITA := ["carbonio", "idrogeno", "azoto", "ossigeno", "fosforo", "zolfo"]
## Le quattro voci Isotopi della run del Sole (A-COS-166), all'accensione: l'uranio-238, il torio-232 e il cloro-36 con il
## loro elemento nella Tavola (R-COS-018, R-COS-019, R-COS-653); il potassio-40 con la riga del potassio accesa, letta
## all'inizio della run (R-COS-020, R-COS-195). Chi manca all'accensione arriva dopo, al primo reset in cui la sua
## condizione c'e: la run del Sole si gioca una volta sola, e nessuna voce si perde. Simulatore: PARAMETRI['capitolo_6'], 'isotopi_del_sole_con_l_elemento'
## e 'isotopi_del_sole_con_la_riga'.
const ISOTOPI_CON_L_ELEMENTO := {"Uranio-238": "uranio", "Torio-232": "torio", "Cloro-36": "cloro"}
const ISOTOPI_CON_LA_RIGA := {"Potassio-40": "R-COS-195"}
## Quelle che crescono fino allo strato 2 con il totale del loro elemento: la copia n a n volte il totale dell'arrivo, una
## per reset (R-COS-903). Il torio-232 no: arriva allo strato 2 con il suo orologio del finale (R-COS-907), nel capitolo 7.
const ISOTOPI_NELLO_STRATO_2 := {"Uranio-238": "uranio", "Potassio-40": "potassio", "Cloro-36": "cloro"}
## Lo strato 2 dell'album Sistema Solare (R-COS-991): quando la polvere dei dischi dalla run del Sole in poi arriva a tre
## volte quella della chiusura della run del Sole. Lo Sciame di meteore, la voce di un evento, ha le sue copie (R-COS-648).
const VOLTE_PER_LO_STRATO_2 := 3.0
const SENZA_STRATO_2_DALLA_POLVERE := ["Sciame di meteore"]
## Un soffio di tolleranza nei confronti con le soglie, come nel simulatore: quella di tutta la logica.
const TOLLERANZA := RegoleCapitolo1.TOLLERANZA


## Il capitolo 6 si apre al reset (R-COS-240, R-COS-284, R-COS-650): con il capitolo 5 aperto, uranio e torio
## nell'album Elementi e cinque delle sette voci comuni dell'album Pianeti.
static func si_apre(p: Partita) -> bool:
	if not p.aperto_il_capitolo(5) or p.aperto_il_capitolo(6):
		return false
	if not (p.elementi_totali.has("uranio") and p.elementi_totali.has("torio")):
		return false
	if p.elementi_totali["uranio"].e_zero() or p.elementi_totali["torio"].e_zero():
		return false
	return voci_comuni_dei_pianeti(p.album) >= VOCI_PER_IL_CAPITOLO_6


static func voci_comuni_dei_pianeti(album: Album) -> int:
	return VOCI_COMUNI_DEI_PIANETI.filter(func(v): return album.copie_di(v) >= 1).size()


## Al reset, dopo il capitolo 5: lo strato 2 dell'album Sistema Solare con la polvere del disco della run (R-COS-991), poi
## l'apertura del capitolo.
static func al_reset(p: Partita, riepilogo: Dictionary) -> void:
	var strato_2 := strato_2_dalla_polvere(p)
	if not strato_2.is_empty():
		riepilogo["strato_2_del_sistema_solare"] = strato_2
		riepilogo["voci"] += strato_2
	# Con l'albero degli elementi anche il nodo Run del Sole (R-COS-1644).
	if si_apre(p) and AlberoDegliElementi.apertura_comprata(p.albero, 6):
		p.apri_il_capitolo(6)


## Dopo il reset, con la run nuova gia preparata: se il capitolo 6 e aperto e la run del Sole non e ancora giocata, la
## run nuova e la run del Sole (R-COS-2285). Offline la Stella dopo automatica non la avvia: continua con le run della classe
## di prima, e la run del Sole parte al primo reset in cui il giocatore c'e. La classe e quella intermedia (R-COS-291);
## la classe di prima torna dopo la chiusura, e il resto al posto "compagno" resta dov'e, fermo (R-COS-608).
static func dopo_il_reset(p: Partita, riepilogo: Dictionary) -> void:
	if not p.aperto_il_capitolo(6) or p.sole_fatto or p.e_la_run_del_sole or p.in_assenza:
		return
	p.e_la_run_del_sole = true
	p.classe_prima_del_sole = p.classe
	p.classe = Classi.INTERMEDIA
	p._nuova_run()
	riepilogo["prossima_run_del_sole"] = true


## All'accensione della run del Sole (R-COS-607, R-COS-608): niente disco del capitolo 5, la run del Sole con la
## metallicita totale, le righe del disco della Tavola e i nodi dei capitoli 5 e 6; il Sole e i solidi piu antichi.
static func accendi(p: Partita) -> void:
	if not p.e_la_run_del_sole:
		p.run_del_sole.spegni()
		return
	p.disco.spegni()
	p.run_del_sole.prepara(p.metallicita_totale.a_float(), p.effetti_tavola.get("disco", {}),
		BonusDegliEventi.effetti_del_disco(p))
	dai_le_voci(p)
	# Gli elementi del decadimento arrivano nella Tavola, senza una quantita loro, se uranio e torio ci sono (R-COS-614,
	# R-COS-722): crescono con le catene e con la pagina fissa.
	if _nella_tavola(p, "uranio") and _nella_tavola(p, "torio"):
		# Un elemento chiuso nell'albero degli elementi non arriva (R-COS-1645).
		for e in PaginaFissa.ELEMENTI_DEL_DECADIMENTO:
			if AlberoDegliElementi.elemento_aperto(p.albero, e):
				p.album.elemento_nuovo(e)
	isotopi_all_accensione(p)


static func _nella_tavola(p: Partita, elemento: String) -> bool:
	return p.elementi_totali.has(elemento) and not p.elementi_totali[elemento].e_zero()


## Le voci Isotopi della run del Sole all'accensione (A-COS-166), con i totali dell'inizio della run. Restituisce le voci
## arrivate.
static func isotopi_all_accensione(p: Partita) -> Array:
	var nuove := _isotopi_che_arrivano(p)
	p.voci_della_run_del_sole += nuove
	return nuove


## Le stesse voci al reset di una run normale: prima le copie verso lo strato 2 di chi c'e gia, poi chi mancava alla run
## del Sole e adesso ha la sua condizione. Cosi chi arriva adesso non prende due copie nello stesso reset. Restituisce le
## voci che hanno preso una copia.
static func isotopi_al_reset(p: Partita) -> Array:
	var date := isotopi_verso_lo_strato_2(p)
	if p.sole_fatto:
		date += _isotopi_che_arrivano(p)
	return date


## Da la prima copia alle voci che non ci sono e hanno la loro condizione; per quelle che crescono fino allo strato 2 segna
## il totale del loro elemento.
static func _isotopi_che_arrivano(p: Partita) -> Array:
	var date := []
	for v in ISOTOPI_CON_L_ELEMENTO:
		if _nella_tavola(p, ISOTOPI_CON_L_ELEMENTO[v]):
			date.append(v)
	var righe: Dictionary = p.effetti_tavola.get("righe", {})
	for v in ISOTOPI_CON_LA_RIGA:
		if float(righe.get(ISOTOPI_CON_LA_RIGA[v], 1.0)) != 1.0:
			date.append(v)
	var nuove := []
	for v in date:
		if p.album.copie_di(v) > 0:
			continue
		p.album.aggiungi_copia(v)
		nuove.append(v)
		if ISOTOPI_NELLO_STRATO_2.has(v):
			p.isotopi_del_sole_all_arrivo[v] = p.elementi_totali.get(ISOTOPI_NELLO_STRATO_2[v], NumeroGrande.zero()).a_float()
	return nuove


## Lo strato 2 delle voci Isotopi della run del Sole (A-COS-166, R-COS-903), al reset di una run normale: la copia n
## quando il totale del loro elemento arriva a n volte quello dell'arrivo, al massimo una per voce a ogni reset, fino allo
## strato 2. Il simulatore lo fa dopo gli achievement, con i totali di dopo il reset. Restituisce le voci che hanno preso
## una copia.
static func isotopi_verso_lo_strato_2(p: Partita) -> Array:
	var date := []
	for v in p.isotopi_del_sole_all_arrivo:
		var arrivo: float = p.isotopi_del_sole_all_arrivo[v]
		var copie := p.album.copie_di(v)
		if arrivo <= 0.0 or copie < 1:
			continue
		var adesso: float = p.elementi_totali.get(ISOTOPI_NELLO_STRATO_2[v], NumeroGrande.zero()).a_float()
		var dovute := Album.copie_a_n_volte_la_soglia(adesso, arrivo)
		if copie < dovute:
			p.album.aggiungi_copia(v)
			date.append(v)
	return date


## La polvere del disco di una run dopo la run del Sole (R-COS-991), al reset: quella del disco della run, con le
## Collisioni nel disco di detriti, per il fattore della polvere della run del Sole e per il nodo Nebulosa massiccia
## (R-COS-1004, R-COS-1015), come nel simulatore (_capitolo_5_al_reset). Poi, a tre volte la polvere della chiusura, ogni
## voce dell'album Sistema Solare che c'e e non ha lo strato 2 lo prende, senza copie in piu: nel prototipo arriva alle
## copie dello strato 2. Restituisce le voci che lo prendono adesso.
static func strato_2_dalla_polvere(p: Partita) -> Array:
	if p.polvere_della_chiusura_del_sole < 0.0:
		return []
	if p.disco.attivo:
		var della_run := (p.disco.polvere_al_secondo * p.disco.secondi + p.disco.polvere_delle_collisioni) \
			* RunDelSole.FATTORE_DELLA_POLVERE
		della_run *= float(p.albero.effetti_del_disco().get("sole", 1.0))
		p.polvere_dal_sole += della_run
	return strato_2_se_e_ora(p)


## Le voci dell'album Sistema Solare che prendono lo strato 2 adesso, se la polvere ci e arrivata (R-COS-991).
static func strato_2_se_e_ora(p: Partita) -> Array:
	var base := p.polvere_della_chiusura_del_sole
	if base <= 0.0 or p.polvere_dal_sole < base * VOLTE_PER_LO_STRATO_2 * (1.0 - TOLLERANZA):
		return []
	var prese := []
	for v in p.album.voci_dell_album("Sistema Solare"):
		var nome: String = v["nome"]
		if nome in SENZA_STRATO_2_DALLA_POLVERE:
			continue
		var c := p.album.copie_di(nome)
		while c >= 1 and c < DatiDegliAlbum.COPIE_PER_LO_STRATO_2:
			p.album.aggiungi_copia(nome)
			c += 1
			if not nome in prese:
				prese.append(nome)
	return prese


## La run del Sole avanza con la run: i corpi fatti danno la loro voce, una copia sola (R-COS-430).
static func avanza(p: Partita, secondi: float) -> void:
	p.run_del_sole.avanza(secondi)
	dai_le_voci(p)


## Le copie delle voci arrivate nella run del Sole, nell'ordine in cui sono arrivate. La Luna consuma Theia, al banco
## (R-COS-613, R-GEN-244): Theia resta nell'album, con le copie ottenute, ma non e piu disponibile.
static func dai_le_voci(p: Partita) -> Array:
	var date := []
	for v in p.run_del_sole.prendi_le_voci_nuove():
		if p.album.copie_di(v) > 0:
			continue
		p.album.aggiungi_copia(v)
		date.append(v)
		if v == RunDelSole.LUNA:
			p.album.consuma(RunDelSole.THEIA, 1)
	p.voci_della_run_del_sole += date
	return date


## La chiusura della run del Sole (R-COS-292, R-COS-612): non da metallicita e non compra nodi. Le voci sono gia
## arrivate durante la run; alla chiusura la galassia da la sua parte della cattura lenta, come a ogni reset di una run
## che non e di stella intermedia (R-COS-728, 'nella_run_del_sole' del simulatore), con le porte dell'inizio della run.
## Poi si torna alle run normali, con la classe di prima. Restituisce cio che serve al riepilogo.
static func chiudi(p: Partita) -> Dictionary:
	var r := p.run_del_sole
	var riepilogo := {
		"run_del_sole": true,
		"nome": "Run del Sole",
		"classe": Classi.INTERMEDIA,
		"numero_run": p.numero_run,
		"minuti": p.secondi_di_run / 60.0,
		"completata": r.completata(),
		"minuti_al_completamento": (p.secondi_all_accensione + r.completata_al) / 60.0 if r.completata() else -1.0,
		"corpi": p.voci_della_run_del_sole.duplicate(),
		"metallicita_guadagnata": NumeroGrande.zero(),
		"totale_prima": p.metallicita_totale,
		"spendibile_prima": p.metallicita_spendibile,
		"totale_dopo": p.metallicita_totale,
		"spendibile_dopo": p.metallicita_spendibile,
		"voci": [],
		"achievement": [],
		"capitolo_nuovo": 0,
	}
	# Le catene e la pagina fissa (pagina_fissa.gd, R-COS-720, R-COS-721): i secondi dal completamento alla chiusura.
	var dopo := p.secondi_di_run - (p.secondi_all_accensione + r.completata_al) if r.completata() else 0.0
	var pagina := PaginaFissa.alla_chiusura_del_sole(p, dopo)
	riepilogo["catene"] = pagina["catene"]
	riepilogo["decadimento"] = pagina["decadimento"]
	riepilogo["eta_della_pagina"] = p.eta_della_pagina
	# La polvere della run del Sole fino alla chiusura: la base dello strato 2 dell'album (R-COS-991).
	p.polvere_della_chiusura_del_sole = r.polvere_al_secondo * maxf(0.0, p.secondi_di_run - p.secondi_all_accensione)
	p.polvere_dal_sole = p.polvere_della_chiusura_del_sole
	if p.aperto_il_capitolo(4):
		riepilogo["galassia"] = AlberoDegliElementi.solo_aperti(p.albero,
			Capitolo4.cattura_lenta_della_galassia(p.effetti_tavola.get("porte", [])))
		for elemento in riepilogo["galassia"]:
			p._aggiungi_al_totale(elemento, riepilogo["galassia"][elemento])
		for elemento in p.elementi_totali:
			p.album.elemento_nuovo(elemento)
	riepilogo["vita"] = vita_aperta(p)
	p.sole_fatto = true
	p.e_la_run_del_sole = false
	p.run_del_sole.spegni()
	p.classe = p.classe_prima_del_sole
	p.voci_della_run_del_sole = []
	p.numero_run += 1
	p._nuova_run()
	p.al_reset = true
	p.chiusura_del_sole = true
	# Anche la chiusura della run del Sole e un reset per la Tavola (R-COS-2358).
	Tavola.segna_i_cambiamenti(p)
	return riepilogo


## La Vita si apre quando l'album Sistema Solare ha tutte le sue voci comuni, Theia compresa, e l'album Elementi i sei
## elementi della biologia (R-COS-309, R-COS-310). Nel prototipo la Vita non c'e ancora: il riepilogo lo dice.
static func vita_aperta(p: Partita) -> bool:
	for v in VOCI_DELLA_VITA:
		if p.album.copie_di(v) < 1:
			return false
	for e in ELEMENTI_DELLA_VITA:
		if not p.elementi_totali.has(e) or p.elementi_totali[e].e_zero():
			return false
	return true
