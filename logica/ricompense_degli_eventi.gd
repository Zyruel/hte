class_name RicompenseDegliEventi
extends RefCounted
## Gli eventi a schermo dalla parte della partita (R-COS-336 - R-COS-338, R-COS-741): le condizioni di ogni evento,
## il tempo che li fa comparire e sparire, il tocco e le ricompense. Quando compaiono e quanto restano lo dice
## eventi.gd; qui c'e che cosa danno alla partita. Spostato da partita.gd il 2026-11-27 (sessione 9b-3 della
## scaletta), quando partita.gd stava per superare gli 80 KB (R-GEN-365, A-GEN-099, scelta di design: "Spazio per i
## capitoli"): il testo delle funzioni e quello di prima, con "p." davanti a cio che e della partita.
##
## Sono funzioni "static", come quelle di offline.gd: non hanno uno stato loro. La partita tiene le funzioni con i
## nomi di prima (condizioni_degli_eventi, avanza_eventi, tocca_evento, idrogeno_del_grumo), che chiamano queste:
## la vista e le prove non cambiano. Da qui si chiamano anche alcune funzioni della partita con il trattino basso
## davanti (_comprimi, _aggiungi): in GDScript il trattino dice "di uso interno", non chiude la funzione, e restano
## nella partita perche le usa anche la run.

## L'idrogeno minimo di un Grumo di gas in caduta, e quanti secondi di produzione d'idrogeno vale
## (segnaposto, Proposta). All'innesco i 20 di idrogeno sono un decimo della soglia.
const GRUMO_MINIMO := 20.0
const GRUMO_SECONDI := 15.0
## L'evento del capitolo 4 e la voce che ogni tocco da in piu (R-COS-913).
const GALASSIA_NANA := "Galassia nana in arrivo"
## L'evento del capitolo 5 e la voce comune che ogni tocco da in piu (R-COS-896, R-COS-063).
const COLLISIONE := "Collisione nel disco di detriti"
const DISCO_DI_DETRITI := "Disco di detriti"
## L'evento del capitolo 6 e le voci che porta (R-COS-914): il primo tocco da le Comete (R-COS-295); con le Comete e i
## quattro giganti nell'album arriva la nube di Oort (R-COS-296).
const SCIAME := "Sciame di meteore"
const COMETE := "Comete"
const NUBE_DI_OORT := "Nube di Oort"
const TERRA := "Terra"
const GIGANTI := ["Giove", "Saturno", "Urano", "Nettuno"]
## L'evento del capitolo 7 (R-COS-344, R-COS-897).
const SCONTRO := Ragnatela.SCONTRO


## Le condizioni fisiche di ogni evento adesso (R-COS-335):
## - il Grumo di gas in caduta dal primo tocco della run: la nube o la stella crescono raccogliendo gas;
## - Berillio-8 con la fusione dell'elio accesa (R-COS-337), perche nasce da due nuclei di elio;
## - il Raggio cosmico dopo la prima supernova (R-COS-338), perche i raggi cosmici li accelerano i
##   resti di supernova, con la stella accesa.
static func condizioni(p: Partita) -> Dictionary:
	var partita_iniziata := p.fase == Partita.Fase.ACCESA or p.idrogeno_dei_tap > 0.0
	# La stella ferma aspetta il reset: niente eventi (Proposta, prompt 75).
	if p.stella_ferma():
		var nessuno := {}
		for nome in Eventi.NOMI:
			nessuno[nome] = false
		return nessuno
	var condizioni := {
		"Grumo di gas in caduta": partita_iniziata,
		"Berillio-8": p.fase == Partita.Fase.ACCESA and p.livelli[2] > 0,
		"Raggio cosmico": p.fase == Partita.Fase.ACCESA and p.primo_reset_fatto(),
		# Con la nana rossa nell'album (R-COS-339), con la stella accesa di qualunque classe: le nane rosse giovani della
		# galassia brillano anche mentre si gioca un'altra stella. Il capitolo 2 lo chiede il suo nodo (dal capitolo 2),
		# come nel simulatore: con l'albero degli elementi il capitolo 2 si apre con il nodo di una stella.
		"Brillamento di nana rossa": p.fase == Partita.Fase.ACCESA and p.album.copie_di("Nana rossa") > 0,
		# Il capitolo 3: dopo ogni kilonova (R-COS-340, esplosioni_del_capitolo_3.gd).
		EsplosioniDelCapitolo3.LAMPO: EsplosioniDelCapitolo3.lampo_possibile(p),
		# Il capitolo 4: sulla stella accesa di ogni classe, fino alla chiusura, dal capitolo 4 (R-COS-913). Finche
		# l'orologio delle decadi non e nel prototipo, compare sempre: il limite della decade 11 (R-COS-928) arriva con lui.
		GALASSIA_NANA: p.fase == Partita.Fase.ACCESA and p.aperto_il_capitolo(4),
		# Il capitolo 5: nelle run con il disco, quando il suo gas e finito (R-COS-342, R-COS-896), sulla stella accesa
		# di ogni classe, fino alla chiusura; la stella ferma all'avviso non ha eventi, qui sopra (R-COS-860).
		COLLISIONE: p.fase == Partita.Fase.ACCESA and p.disco.attivo and p.disco.gas_finito(),
		# Il capitolo 6: nelle run dopo la run del Sole, con la Terra nell'album (R-COS-343, R-COS-914), sulla stella
		# accesa di ogni classe, fino alla chiusura, come nel simulatore (R-COS-919). Nella run del Sole gli eventi della
		# stella non compaiono (R-COS-1349): li ferma Partita.avanza_eventi.
		SCIAME: p.fase == Partita.Fase.ACCESA and p.sole_fatto and not p.e_la_run_del_sole \
			and p.album.copie_di(TERRA) > 0,
		# Il capitolo 7: nelle run che cominciano con almeno un nodo ammasso sulla mappa, sulla stella accesa di ogni
		# classe, fino alla chiusura (R-COS-897). La mappa cambia solo al reset, quindi gli ammassi di adesso sono quelli
		# dell'inizio della run. Dalla decade 11 i filamenti sono fermi, ma lo Scontro torna sulla mappa che ha un
		# ammasso e spinge gli ammassi con il flusso della run (R-COS-1837, prompt 117).
		SCONTRO: p.fase == Partita.Fase.ACCESA and p.aperto_il_capitolo(7) \
			and not p.ragnatela.ammassi(Capitolo7.livelli_dei_nodi(p)).is_empty(),
	}
	# Un evento il cui nodo non e comprato non compare (R-COS-1451).
	for nome in condizioni:
		condizioni[nome] = condizioni[nome] and AlberoDegliElementi.evento_comprato(p.albero, nome)
	return condizioni


## Fa passare "secondi" per gli eventi. Lo chiama la vista solo con la Run davanti e senza finestre
## aperte: fuori dalla Run e offline gli eventi non compaiono (Proposta). Un evento che finisce senza
## tocco e perso, o con il nodo della raccolta automatica arriva lo stesso (R-COS-2178). Restituisce gli esiti delle
## raccolte automatiche.
static func avanza(p: Partita, secondi: float) -> Array:
	var adesso := condizioni(p)
	var raccolti := []
	# Un evento a schermo che ha perso le sue condizioni (la stella si ferma) sparisce; con il nodo arriva (R-COS-2178).
	for nome in Eventi.NOMI:
		if not adesso[nome]:
			if p.eventi.visibile(nome) and p.albero.raccoglie(nome):
				raccolti.append(_raccolto(p, nome))
			p.eventi.togli(nome, p.albero)
	for nome in p.eventi.avanza(secondi, adesso, p.albero):
		if p.albero.raccoglie(nome):
			raccolti.append(_raccolto(p, nome))
		else:
			p.album.evento_mancato(nome)
			if nome == EsplosioniDelCapitolo3.LAMPO:
				EsplosioniDelCapitolo3.lampo_mancato(p)
	return raccolti


## Il tocco su un evento a schermo. Restituisce che cosa ha dato, o un dizionario vuoto se l'evento
## non era a schermo (per esempio era appena sparito). Il tocco del dito conta per gli achievement degli
## eventi; la raccolta automatica no (scelta di design del 2026-11-23): "esito" ha anche "achievement",
## quelli arrivati con questo tocco.
static func tocca(p: Partita, nome: String) -> Dictionary:
	if not p.eventi.prendi(nome, p.albero):
		return {}
	var esito := ricompensa(p, nome)
	esito["achievement"] = _achievement_del_tocco(p, nome)
	p.evento_preso.emit(esito)
	return esito


## Conta il tocco e restituisce gli achievement che arrivano. Il loro premio e il bonus per sempre, che si ricava dai
## tocchi contati (bonus_degli_eventi.gd) e vale dalla run dopo (R-COS-2216).
static func _achievement_del_tocco(p: Partita, nome: String) -> Array:
	var arrivati := p.achievement.al_tocco(nome)
	p.achievement_della_run.append_array(arrivati)
	return arrivati


## Al reset ogni evento a schermo con il nodo della raccolta arriva lo stesso (R-COS-2178). Il reset lo chiama prima dei
## suoi conti: cio che arriva entra nella run che si chiude, anche l'idrogeno del Grumo, che conta tra i suoi elementi.
## La Collisione nel disco di detriti fa eccezione per la polvere: il disco si chiude, e arrivano solo le due voci.
static func raccogli_al_reset(p: Partita) -> void:
	for nome in Eventi.NOMI:
		if not p.eventi.visibile(nome) or not p.albero.raccoglie(nome):
			continue
		p.eventi.togli(nome, p.albero)
		if nome == COLLISIONE:
			p.album.evento_preso(COLLISIONE)
			p.album.aggiungi_copia(DISCO_DI_DETRITI)
		else:
			_raccolto(p, nome)


## Un evento raccolto dal nodo: tutta la sua ricompensa, senza tocco contato.
static func _raccolto(p: Partita, nome: String) -> Dictionary:
	var esito := ricompensa(p, nome)
	esito["da_solo"] = true
	p.evento_preso.emit(esito)
	return esito


## La ricompensa di un evento preso. "esito" dice che cosa e arrivato:
## {"evento", "idrogeno" (NumeroGrande, solo il Grumo), "voci" (Array), "frammenti" (Array di elementi), "polvere"
## (float, solo la Collisione nel disco di detriti)}.
static func ricompensa(p: Partita, nome: String) -> Dictionary:
	var esito := {"evento": nome, "voci": p.album.evento_preso(nome), "frammenti": []}
	match nome:
		"Grumo di gas in caduta":
			var idrogeno := idrogeno_del_grumo(p)
			esito["idrogeno"] = idrogeno
			if p.fase == Partita.Fase.INNESCO:
				p._comprimi(idrogeno.a_float())
			else:
				p._aggiungi("idrogeno", idrogeno)
		"Raggio cosmico":
			var arrivata := p.album.tentativo_del_raggio(p.albero.probabilita_del_raggio())
			if arrivata != "":
				esito["voci"].append(arrivata)
			esito["frammenti"] = _frammenti_del_raggio(p)
		"Brillamento di nana rossa":
			# Il tocco da la scheda dell'evento e copie della voce nana rossa: un evento fa cadere solo voci
			# prodotte da quel fenomeno (R-COS-256). Una copia per tocco (Proposta, prompt 75).
			p.album.aggiungi_copia("Nana rossa")
			esito["voci"].append("Nana rossa")
		EsplosioniDelCapitolo3.LAMPO:
			EsplosioniDelCapitolo3.ricompensa_del_lampo(p, esito)
		GALASSIA_NANA:
			# Ogni tocco da la voce dell'evento e una copia della Galassia nana satellite, che la Fusione consuma
			# (R-COS-913, R-COS-276).
			p.album.aggiungi_copia(Banco.GALASSIA_NANA_SATELLITE)
			esito["voci"].append(Banco.GALASSIA_NANA_SATELLITE)
		COLLISIONE:
			# Ogni tocco da la voce dell'evento, una copia del Disco di detriti e la polvere che il disco fa in 15 secondi
			# (R-COS-896, R-COS-1342): entra nella polvere del disco, che l'acquisto automatico divide tra le zone (R-COS-2266).
			p.album.aggiungi_copia(DISCO_DI_DETRITI)
			esito["voci"].append(DISCO_DI_DETRITI)
			esito["polvere"] = p.disco.polvere_della_collisione()
		SCIAME:
			esito["voci"].append_array(voci_dello_sciame(p))
		SCONTRO:
			# Ogni tocco da la voce dell'evento e una copia dell'Ammasso in collisione (R-COS-897); la spinta all'ammasso,
			# un flusso della run, arriva al reset, quando si sa il flusso: la ragnatela conta gli scontri.
			p.album.aggiungi_copia(Ragnatela.AMMASSO_IN_COLLISIONE)
			esito["voci"].append(Ragnatela.AMMASSO_IN_COLLISIONE)
			p.ragnatela.scontri_della_run += 1
	return esito


## Le voci che lo Sciame di meteore porta oltre la sua (R-COS-914): al primo tocco, preso o raccolto, le Comete, una copia
## sola come ogni voce del Sistema Solare (R-COS-295, R-COS-430); poi, con le Comete e i quattro giganti nell'album, la
## nube di Oort (R-COS-296). Nel prototipo arrivano nel tocco, come le voci della run del Sole nel momento in cui nascono
## (R-COS-1351); il simulatore le conta al reset della stessa run. I giganti ci sono gia dalla run del Sole, quindi la
## nube di Oort arriva insieme alle Comete. Restituisce le voci arrivate.
static func voci_dello_sciame(p: Partita) -> Array:
	var arrivate := []
	if p.album.copie_di(COMETE) == 0:
		p.album.aggiungi_copia(COMETE)
		arrivate.append(COMETE)
	if p.album.copie_di(COMETE) > 0 and p.album.copie_di(NUBE_DI_OORT) == 0 \
			and GIGANTI.all(func(g): return p.album.copie_di(g) > 0):
		p.album.aggiungi_copia(NUBE_DI_OORT)
		arrivate.append(NUBE_DI_OORT)
	return arrivate


## L'idrogeno che darebbe adesso un Grumo di gas in caduta: 15 secondi della produzione d'idrogeno,
## almeno 20, per il nodo della ricompensa (R-COS-336; numeri segnaposto, Proposta).
static func idrogeno_del_grumo(p: Partita) -> NumeroGrande:
	var al_secondo := p.produzione_al_secondo_di("idrogeno") if p.fase == Partita.Fase.ACCESA else NumeroGrande.zero()
	var base := al_secondo.per(GRUMO_SECONDI)
	if base.minore_di(GRUMO_MINIMO):
		base = NumeroGrande.da(GRUMO_MINIMO)
	return base.per(p.albero.fattore_grumo())


## I frammenti di un Raggio cosmico, in copie, perche il livello di litio, berillio e boro conta le copie
## (R-COS-165; scelta di design del 2026-11-22). Ogni tocco da un frammento, una copia di uno dei tre
## elementi gia ottenuti, a caso con i pesi della spallazione: 12 il litio, 1 il berillio, 17 il boro
## (R-COS-795). Le righe della tavola li aumentano, ognuna con la probabilita pari al suo
## moltiplicatore meno 1:
## - la riga dell'ossigeno (R-COS-175, R-COS-189): un frammento in piu;
## - la riga del berillio (R-COS-170): un frammento di berillio da anche una copia di litio;
## - la riga del boro (R-COS-171): un frammento di boro da anche una copia di berillio.
## Restituisce gli elementi arrivati, uno per copia.
static func _frammenti_del_raggio(p: Partita) -> Array:
	# I frammenti attesi: uno, piu la riga dell'ossigeno, per il bonus per sempre (R-COS-2191). La parte dopo la virgola
	# e la probabilita di uno in piu.
	var attesi := (1.0 + _probabilita_della_riga(p, "ossigeno")) * BonusDegliEventi.fattore(p, BonusDegliEventi.FRAMMENTI)
	var quanti := int(floorf(attesi))
	if p.album.caso.randf() < attesi - quanti:
		quanti += 1
	var arrivati := []
	for i in quanti:
		var ottenuti: Array = ["litio", "berillio", "boro"].filter(
			func(e): return p.album.copie_dell_elemento(e) > 0 and AlberoDegliElementi.elemento_aperto(p.albero, e))
		var elemento: String = elemento_del_frammento(p, ottenuti)
		p.album.copia_dell_elemento(elemento)
		arrivati.append(elemento)
		var figlio: String = {"berillio": "litio", "boro": "berillio"}.get(elemento, "")
		if figlio != "" and p.album.caso.randf() < _probabilita_della_riga(p, elemento):
			p.album.copia_dell_elemento(figlio)
			arrivati.append(figlio)
	# Le copie nuove cambiano la Tavola (R-COS-2358).
	Tavola.segna_i_cambiamenti(p)
	return arrivati


## Sceglie l'elemento di un frammento tra quelli gia ottenuti, con i pesi della spallazione
## (DatiDegliAlbum.PESI_DEL_FRAMMENTO). rand_weighted di Godot restituisce un indice a caso, ognuno con
## probabilita pari al suo peso diviso la somma dei pesi: con litio e boro soli, il litio esce 12 volte
## su 29.
static func elemento_del_frammento(p: Partita, ottenuti: Array) -> String:
	var pesi := PackedFloat32Array()
	for e in ottenuti:
		pesi.append(DatiDegliAlbum.PESI_DEL_FRAMMENTO[e])
	return ottenuti[p.album.caso.rand_weighted(pesi)]


## La probabilita di una copia in piu da una riga: il moltiplicatore della riga meno 1 (al tetto, 1).
## L'ossigeno conta la quantita, con i totali dell'ultimo reset; berillio e boro le copie di adesso.
static func _probabilita_della_riga(p: Partita, elemento: String) -> float:
	var l := 0
	if Tavola.in_copie(elemento):
		l = Tavola.livello(NumeroGrande.da(p.album.copie_dell_elemento(elemento)), DatiDegliAlbum.COPIE_PER_LO_STRATO_2)
	else:
		l = Tavola.livello(p.elementi_totali.get(elemento, NumeroGrande.zero()), Tavola.soglia(elemento))
	return RigheDellaTavola.moltiplicatore(l) - 1.0
