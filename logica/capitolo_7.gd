class_name Capitolo7
extends RefCounted
## Il capitolo 7, Oltre la galassia, quello che succede al reset fuori dalla mappa (la mappa e in ragnatela.gd): quando
## si apre, il flusso della run, le voci nell'album, lo strato 2 delle voci uniche e il bonus dell'album Ragnatela
## cosmica. Solo conti, senza nodi di Godot: la partita (reset_della_partita.gd) chiama al_reset dopo il capitolo 6,
## nell'ordine del simulatore (partita.py: _luna_e_vita, poi _capitolo_7_al_reset, poi gli achievement).
##
## Le regole: docs/cosmo/01-design-capitolo-7-e-finale.md (R-COS-302 - R-COS-305, R-COS-432 - R-COS-440, R-COS-477 -
## R-COS-485, R-COS-507 - R-COS-509, R-COS-618 - R-COS-623, R-COS-1026 - R-COS-1029), R-COS-906 (lo strato 2 delle voci
## uniche), R-COS-242 (Laniakea), e per il prototipo le regole della sezione "Il capitolo 7 nel prototipo" di
## docs/cosmo/01-design.md. I numeri sono quelli del simulatore (partita_dei_capitoli.py, _capitolo_7_al_reset;
## partita_delle_voci_uniche.py, _voci_uniche_del_censimento).
##
## Il finale (l'orologio delle decadi, R-COS-306, finale.gd): Laniakea lo apre, e dalla decade 11
## i filamenti sono fermi, ma i nodi accesi continuano a cadere (R-COS-1837). Lo Scontro tra
## ammassi e i tre nodi del capitolo stanno piu sotto.

## La soglia del totale del censimento galattico che apre il capitolo, con la run del Sole completata (R-COS-303,
## R-COS-1033).
const SOGLIA_DEL_CENSIMENTO := 3960.0
## La voce del completamento della run del Sole, che il capitolo chiede (R-COS-303).
const ELIOSFERA := "Eliosfera"
const FONDO_COSMICO := "Fondo cosmico"
## Le voci uniche della Ragnatela cosmica: ricevono la copia n a n volte il totale del censimento del reset in cui sono
## arrivate (R-COS-906, PARAMETRI['album']['voci_del_censimento']).
const VOCI_DEL_CENSIMENTO := ["Fondo cosmico", "Gruppo Locale", "Grande Attrattore", "Laniakea"]
## Il bonus dell'album (R-COS-632): il tetto e il numero di strati che lo danno.
const TETTO_DEL_BONUS := 2.0
const STRATI_DEL_BONUS := 26.0
const ALBUM := "Ragnatela cosmica"
const TOLLERANZA := RegoleCapitolo1.TOLLERANZA


## Il totale del censimento galattico: le tre parti sommate (R-COS-303).
static func totale_del_censimento(p: Partita) -> float:
	var somma := 0.0
	for parte in p.censimento.contatori:
		somma += float(p.censimento.contatori[parte])
	return somma


## Il capitolo 7 si apre al reset (R-COS-303): con la run del Sole completata e il totale del censimento alla soglia.
static func si_apre(p: Partita) -> bool:
	if p.aperto_il_capitolo(7) or p.album.copie_di(ELIOSFERA) < 1:
		return false
	return totale_del_censimento(p) >= SOGLIA_DEL_CENSIMENTO * (1.0 - TOLLERANZA)


## Le voci che lo Scontro tra ammassi da nel tocco (R-COS-897): la sua e l'Ammasso in collisione.
const VOCI_DEL_TOCCO_DELLO_SCONTRO := [Ragnatela.SCONTRO, Ragnatela.AMMASSO_IN_COLLISIONE]


## I livelli dei nodi del capitolo 7 dell'albero (R-COS-984 - R-COS-986; Alone in crescita,
## R-COS-1839).
static func livelli_dei_nodi(p: Partita) -> Dictionary:
	var livelli := {}
	for chiave in ["flusso_guidato", "pozzi_di_materia_oscura", "galassie_che_cadono", "alone_in_crescita"]:
		livelli[chiave] = int(p.albero.livelli.get(chiave, 0))
	return livelli


## Il fattore del bonus dell'album sulla massa che la stella porta al censimento: quello in vigore nella run (R-COS-623).
static func fattore_del_censimento(p: Partita) -> float:
	return p.ragnatela.bonus


## Al reset, dopo il capitolo 6. "flusso" e la massa che la stella della run ha portato al censimento, con il bonus
## (R-COS-481); gli Scontri tra ammassi presi nella run li conta la ragnatela (R-COS-897): danno la
## spinta agli ammassi, e le loro voci sono gia arrivate nel tocco, come le Comete dello Sciame (R-COS-914), mentre il
## simulatore le conta qui. Scrive nel riepilogo "ragnatela" e aggiunge le voci a "voci".
static func al_reset(p: Partita, riepilogo: Dictionary, flusso: float) -> void:
	var r := p.ragnatela
	var voci := []
	var esito := {}
	var scontri := r.scontri_della_run
	r.scontri_della_run = 0
	# Dalla decade 11 la mappa e "ferma" nei filamenti. Conta la decade all'inizio del reset, come nel simulatore. Con la
	# mappa spinta dall'albero (R-COS-1837, R-COS-1840) il reset del capitolo 7 c'e anche allora: i filamenti non portano
	# massa, ma i nodi accesi continuano ad attirare da fuori la mappa e lo Scontro spinge gli ammassi, con il flusso della
	# run. Il giocatore non sceglie piu un filamento (la vista non lo lascia scegliere).
	var mappa_ferma := p.finale.mappa_ferma()
	if p.aperto_il_capitolo(7):
		esito = r.al_reset(flusso, livelli_dei_nodi(p), scontri, mappa_ferma,
			BonusDegliEventi.fattore(p, BonusDegliEventi.SPINTA))
		for v in esito["copie"]:
			if v in VOCI_DEL_TOCCO_DELLO_SCONTRO:
				continue
			for i in int(esito["copie"][v]):
				p.album.aggiungi_copia(v)
				voci.append(v)
		riepilogo["ragnatela"] = {"flusso": flusso, "filamento": r.filamento_scelto, "voci": esito["voci_date"],
			"laniakea": esito["laniakea"], "massa_da_fuori": esito["massa_da_fuori"], "scontri": scontri,
			"spinta_dello_scontro": esito["spinta_dello_scontro"],
			"nodi_accesi": r.nodi_accesi.duplicate(), "filamenti_accesi": r.filamenti_accesi.duplicate(),
			"mappa_ferma": mappa_ferma}
	# Con l'albero degli elementi anche il nodo del capitolo (R-COS-1644).
	if si_apre(p) and AlberoDegliElementi.apertura_comprata(p.albero, 7):
		p.apri_il_capitolo(7)
		p.album.aggiungi_copia(FONDO_COSMICO)
		voci.append(FONDO_COSMICO)
		riepilogo["si_apre_il_capitolo_7"] = true
	voci += al_reset_del_finale(p, riepilogo, bool(esito.get("laniakea", false)), mappa_ferma)
	voci += voci_uniche_verso_lo_strato_2(p)
	voci += p.finale.voci_uniche_verso_lo_strato_2(p)
	r.bonus = bonus_dell_album(p.album.strati_dell_album(ALBUM))
	riepilogo["voci"] += voci


## Lo strato 2 delle voci uniche (R-COS-906): la copia n a n volte il totale del censimento del reset in cui la voce e
## arrivata, una per reset. Il totale di quel reset si segna quando la voce c'e e non e ancora segnato.
static func voci_uniche_verso_lo_strato_2(p: Partita) -> Array:
	var r := p.ragnatela
	var totale := totale_del_censimento(p)
	var date := []
	for v in VOCI_DEL_CENSIMENTO:
		var copie := p.album.copie_di(v)
		if copie < 1:
			continue
		if not r.censimento_all_arrivo.has(v):
			r.censimento_all_arrivo[v] = totale
			continue
		var base: float = r.censimento_all_arrivo[v]
		if base <= 0.0:
			continue
		var dovute := mini(floori(totale / (base * (1.0 - TOLLERANZA))), DatiDegliAlbum.COPIE_PER_LO_STRATO_2)
		if copie < dovute:
			p.album.aggiungi_copia(v)
			date.append(v)
	return date


## Il bonus dell'album Ragnatela cosmica (R-COS-623, R-COS-632): 1 piu 1/26 per strato aperto, fino a 2.
static func bonus_dell_album(strati: int) -> float:
	return minf(TETTO_DEL_BONUS, 1.0 + float(strati) / STRATI_DEL_BONUS)


## Il finale al reset (finale.gd): Laniakea arrivata ora lo apre, con il tentativo della galassia nata dalla fusione al
## 50% (R-COS-626); se era gia aperto, l'orologio avanza. Una partita di prima della 2.20.0 con Laniakea gia arrivata
## apre il finale al primo reset (regola del prototipo). Scrive nel riepilogo "finale".
static func al_reset_del_finale(p: Partita, riepilogo: Dictionary, laniakea_ora: bool, mappa_ferma: bool) -> Array:
	var f := p.finale
	if not p.aperto_il_capitolo(7):
		return []
	var voci := []
	var esito := {"si_apre": false, "decadi_passate": []}
	if not f.aperto:
		# Con l'albero degli elementi il finale si apre con il suo nodo (R-COS-1644): Laniakea aspetta.
		if not (laniakea_ora or p.ragnatela.laniakea) or not AlberoDegliElementi.apertura_comprata(p.albero, Finale.CAPITOLO):
			return []
		voci = f.apri(p, p.album.caso.randf() < Finale.PARTENZA_DELLA_FUSIONE)
		esito["si_apre"] = true
	elif not f.grande_freddo:
		var avanzato := f.avanza(p)
		voci = avanzato["voci"]
		esito["decadi_passate"] = avanzato["decadi_passate"]
	esito["decade"] = f.decade
	esito["orologio"] = Finale.nome_dell_orologio(f.orologio())
	esito["mappa_ferma"] = mappa_ferma
	esito["grande_freddo"] = f.grande_freddo
	riepilogo["finale"] = esito
	return voci
