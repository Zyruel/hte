class_name Offline
extends RefCounted
## L'offline e il tempo con gli acquisti automatici: quanto conta un'assenza, e le run che si giocano da sole. Spostato
## da partita.gd il 2026-11-26 (sessione 7.4 della scaletta), quando partita.gd stava per superare gli 80 KB
## (R-GEN-365, scelta di design): il testo delle funzioni e quello di prima, con "p." davanti a cio che e della partita.
##
## Sono funzioni "static": non hanno uno stato loro, lavorano sulla partita che ricevono. La partita tiene le funzioni
## con i nomi di prima (applica_assenza, gioca_offline, avanza_con_acquisti), che chiamano queste: la vista e le prove
## non cambiano.

const R := preload("res://logica/regole_capitolo_1.gd")
const CL := preload("res://logica/cattura_lenta.gd")


# ---------- il tempo con gli acquisti automatici ----------

## Quanto c'e nella cassa del generatore k per l'acquisto automatico (R-COS-759): l'idrogeno prodotto
## si divide a meta tra accrescimento e fusione dell'idrogeno; gli altri usano tutto il loro elemento,
## con la scorta del litio.
## La cattura lenta ha nella cassa il carbonio prodotto dopo l'avviso, senza scorta, come nel simulatore.
static func cassa_automatica(p: Partita, k: int) -> NumeroGrande:
	if k == CL.INDICE:
		return p.carbonio_dopo_l_avviso()
	var g: Dictionary = R.GENERATORI[k]
	# La scorta paga come il prodotto: anche quella d'idrogeno di un salvataggio di prima,
	# che si divide a meta come l'idrogeno prodotto.
	if k < 2:
		# L'idrogeno che prende il compagno non entra nella cassa (R-COS-563), come nel simulatore.
		return p.quantita_prodotta("idrogeno").per(p.idrogeno_libero()).piu(p.scorta.get("idrogeno", NumeroGrande.zero())).per(0.5)
	return p.quantita_prodotta(g["paga"]).piu(p.scorta.get(g["paga"], NumeroGrande.zero()))


## Quanto entra al secondo nella cassa del generatore k: la produzione dell'elemento che lo paga.
static func entrata_automatica(p: Partita, k: int) -> float:
	var elemento: String = p.dati_del_generatore(k)["paga"]
	var somma := 0.0
	for j in p.generatori():
		if p.livelli[j] == 0:
			continue
		for coppia in p.produzione_degli_elementi(j):
			if coppia[0] == elemento:
				somma += coppia[1].a_float()
	return somma * (0.5 * p.idrogeno_libero() if k < 2 else 1.0)


## Fra quanti secondi succede la prossima cosa: un generatore che l'acquisto automatico puo comprare
## o, se "fino_alla_fine", il punto di fine della classe (l'avviso, o la chiusura dell'intermedia). INF se non
## succede niente. Per l'intermedia anche l'avviso e un evento, perche apre la cattura lenta.
static func prossimo_evento(p: Partita, fino_alla_fine: bool) -> float:
	var attesa := INF
	# La run del Sole: il prossimo corpo (per chiudere la run all'ultimo, R-COS-612) e, con l'acquisto automatico,
	# il prossimo acquisto della zona che riceve la polvere (R-COS-615).
	if p.e_la_run_del_sole and p.fase == Partita.Fase.ACCESA:
		attesa = p.run_del_sole.secondi_al_prossimo_corpo()
		if Automatismi.zone(p):
			attesa = minf(attesa, p.run_del_sole.secondi_al_prossimo_acquisto())
		return attesa
	# Le zone del disco del capitolo 5 (R-COS-599) e i generatori: un acquisto si aspetta solo se poi si fa da solo, con
	# le stesse condizioni di compra_da_solo.
	if Automatismi.zone(p):
		attesa = p.disco.secondi_al_prossimo_acquisto()
	for k in p.generatori():
		if not p.generatore_acceso(k) or not Automatismi.generatore(p, k):
			continue
		var entrata := entrata_automatica(p, k)
		if entrata <= 0.0:
			continue
		var manca: float = p.speso_dal_generatore[k].piu(p.costo(k, 1)).meno(cassa_automatica(p, k)).a_float()
		# Il livello si compra anche solo se c'e abbastanza elemento da spendere: dopo acquisti fatti a mano
		# (l'idrogeno speso tutto dall'accrescimento) la parte del generatore puo bastare e il disponibile no.
		# Il disponibile cresce con tutta la produzione dell'elemento, non con la meta.
		var paga: String = p.dati_del_generatore(k)["paga"]
		var manca_disponibile: float = p.costo(k, 1).meno(p.disponibile(paga)).a_float()
		var entrata_piena := entrata * (2.0 if k < 2 else 1.0)
		attesa = minf(attesa, maxf(maxf(manca, 0.0) / entrata, maxf(manca_disponibile, 0.0) / entrata_piena))
	var al_secondo := p.produzione_verso_la_fine().a_float()
	if al_secondo > 0.0:
		var adesso := p.quantita_prodotta(p.prodotto_di_fine_vita()).a_float()
		if fino_alla_fine and not p.arrivata_alla_fine():
			attesa = minf(attesa, maxf(p.punto_di_fine() - adesso, 0.0) / al_secondo)
		if not p.avviso and Classi.finale(p.classe) == Classi.CATTURA_LENTA and Automatismi.generatore(p, CL.INDICE):
			attesa = minf(attesa, maxf(R.SOGLIA_FINE_VITA - adesso, 0.0) / al_secondo)
	return attesa


## Fa passare "secondi" di run con l'acquisto automatico, se c'e, senza passi fissi: tra due acquisti la
## produzione e costante, quindi si salta da un acquisto al prossimo (R-COS-356). Con "fino_alla_fine" si
## ferma al punto di fine della classe: l'avviso di fine vita, o la chiusura dell'intermedia. Restituisce i
## secondi usati.
static func avanza_con_acquisti(p: Partita, secondi: float, fino_alla_fine: bool = false) -> float:
	var usati := 0.0
	# Un limite di sicurezza: una run ha qualche migliaio di acquisti, non di piu.
	for passo in 200000:
		p.compra_da_solo()
		if fino_alla_fine and p.arrivata_alla_fine():
			break
		var resto := secondi - usati
		if resto <= 0.0:
			break
		var attesa := prossimo_evento(p, fino_alla_fine)
		# Un soffio in piu, perche gli arrotondamenti non lascino l'acquisto a un pelo dalla cassa.
		attesa = attesa * (1.0 + 1e-12) + 1e-9
		var passo_di_tempo := minf(resto, attesa)
		p.avanza(passo_di_tempo)
		usati += passo_di_tempo
	return usati


# ---------- l'offline (R-COS-2286, R-GEN-319) ----------

## Le ore che contano di un'assenza che comincia adesso (R-COS-987, R-COS-1020): 2 ore, piu 0,023 ore per ogni copia
## della Nana rossa nell'album, fino a 24. Le nane rosse vivono piu di ogni altra stella, e il gioco legge la loro vita
## lunga come il tempo che conta offline (la Licenza di R-COS-987).
static func ore_che_contano(p: Partita) -> float:
	return minf(R.ORE_OFFLINE_MASSIME,
		R.ORE_OFFLINE_DI_PARTENZA + R.ORE_OFFLINE_PER_NANA_ROSSA * p.album.copie_di("Nana rossa"))


## Il giocatore e stato via per "secondi_via". Le ore che contano hanno un tetto (ore_che_contano), e valgono secondi
## di run per il fattore offline, il bonus dell'album Isotopi: un passo per ogni strato aperto (R-COS-2286).
## Restituisce cio che serve a dire al giocatore che cosa e successo.
static func applica_assenza(p: Partita, secondi_via: float) -> Dictionary:
	if secondi_via <= 0.0:
		return {}
	if p.fase != Partita.Fase.ACCESA and not Automatismi.riparte_offline(p):
		# Senza la Stella dopo automatica e il Reset automatico l'innesco aspetta il giocatore.
		return {}
	# Le ore che contano si leggono all'inizio dell'assenza, con l'album di quando il giocatore e uscito.
	var ore := ore_che_contano(p)
	var contati := minf(secondi_via, ore * 3600.0)
	var fattore := p.album.fattore_offline()
	var esito := gioca_offline(p, contati * fattore)
	esito.merge({"secondi_via": secondi_via, "secondi_contati": contati, "ore_che_contano": ore,
		"secondi_di_run": contati * fattore, "fattore": fattore})
	return esito


## Offline passano "secondi_di_run" secondi di run. Che cosa succede dipende dai nodi:
## - senza Reset automatico la run continua: la stella massiccia arriva all'avviso e continua a produrre
##   il suo ultimo elemento (R-COS-2286); la molto massiccia si ferma all'avviso, l'intermedia alla chiusura
##   (R-COS-555);
## - con il Reset automatico resetta all'avviso, l'intermedia alla chiusura; con la sola Rotazione e lui si chiude
##   una stella e poi si aspetta il giocatore. Con anche la Stella dopo automatica ogni run nuova parte da sola,
##   innesco compreso (R-COS-2270); i nodi non si comprano, la metallicita spendibile si accumula;
## - si compra da solo cio che ha il suo automatismo, il resto resta con i livelli che ha (R-COS-2271).
## Restituisce i riepiloghi delle supernove offline e gli elementi guadagnati nella run in corso.
static func gioca_offline(p: Partita, secondi_di_run: float) -> Dictionary:
	var supernove := []
	var avviso_prima := p.avviso
	var numero_prima := p.numero_run
	var novae_prima := p.compagno.novae_totali
	var prima := {}
	for elemento in p.prodotto:
		prima[elemento] = p.quantita_prodotta(elemento)
	# La run del Sole di adesso: l'assenza la puo chiudere, e i corpi e la polvere restano in questo oggetto.
	# Se aspetta ancora l'innesco, prima dell'assenza non c'era niente: l'accensione riparte da zero (RunDelSole.prepara).
	var sole: RunDelSole = p.run_del_sole if p.e_la_run_del_sole else null
	var gia_acceso := sole != null and p.fase == Partita.Fase.ACCESA
	var corpi_prima: Array = sole.fatti.keys() if gia_acceso else []
	var polvere_prima := sole.polvere_in_tutto() if gia_acceso else 0.0
	var rimasti := secondi_di_run
	# Un reset fatto offline non avvia la run del Sole (R-COS-2285): parte al primo reset in cui il giocatore c'e.
	p.in_assenza = true
	# Un limite di sicurezza: un'assenza di 24 ore al fattore piu alto vale un'ora di run, poche run.
	for giro in 10000:
		if rimasti <= 1e-9:
			break
		if p.fase == Partita.Fase.INNESCO:
			if not Automatismi.riparte_offline(p):
				break
			# L'innesco da solo, come il giocatore che tiene premuta la nube: 4 tap al secondo (R-COS-211).
			var serve := (p.soglia_di_innesco() - p.idrogeno_dei_tap) / (R.TAP_AL_SECONDO * p.albero.idrogeno_per_tap(R.IDROGENO_PER_TAP))
			var t := minf(rimasti, maxf(serve, 0.0) * (1.0 + 1e-12) + 1e-9)
			p.avanza(t)
			p.tieni_premuto(t)
			rimasti -= t
			continue
		if Automatismi.acceso(p, "reset_auto"):
			rimasti -= avanza_con_acquisti(p, rimasti, true)
			if p.arrivata_alla_fine():
				var r := p.fai_reset()
				# Con la Stella dopo il banco fa da solo le ricette della run nuova, se ci sono le copie: una per run, due con
				# Inviluppo comune (R-COS-2268, R-COS-664, R-COS-973). "ricetta_offline" e la prima, "ricette_offline" tutte.
				var ricette := []
				for i in (p.banco.ricette_per_run(p) if Automatismi.acceso(p, "stella_dopo") else 0):
					var fatta := p.banco.fai_da_solo(p)
					if fatta.is_empty():
						break
					ricette.append(fatta)
				r["ricette_offline"] = ricette
				r["ricetta_offline"] = ricette[0] if not ricette.is_empty() else {}
				if not ricette.is_empty():
					p.aggiorna_righe()
				supernove.append(r)
			continue
		# La run del Sole senza il Reset automatico: il disco va avanti con il fattore offline, anche dopo il completamento,
		# e aspetta il giocatore per la chiusura (R-COS-615).
		if p.e_la_run_del_sole:
			rimasti -= avanza_con_acquisti(p, rimasti, false)
			continue
		# Senza il Reset automatico la stella molto massiccia si ferma all'avviso, l'intermedia alla chiusura, e
		# aspettano il giocatore (R-COS-555): il resto dell'assenza passa senza produzione.
		if Classi.finale(p.classe) != Classi.NORMALE and p.arrivata_alla_fine():
			p.secondi_di_run += rimasti
			break
		rimasti -= avanza_con_acquisti(p, rimasti, Classi.finale(p.classe) != Classi.NORMALE)
	p.in_assenza = false
	var guadagni := {}
	for elemento in p.prodotto:
		guadagni[elemento] = p.quantita_prodotta(elemento).meno(prima.get(elemento, NumeroGrande.zero())) \
			if p.numero_run == numero_prima else NumeroGrande.zero()
	var metallicita := NumeroGrande.zero()
	for r in supernove:
		metallicita = metallicita.piu(r["metallicita_guadagnata"])
	return {"guadagni": guadagni, "supernove": supernove, "metallicita_offline": metallicita,
		"novae": p.compagno.novae_totali - novae_prima,
		"sole": {} if sole == null or sole.fatti.is_empty() else {"polvere": sole.polvere_in_tutto() - polvere_prima,
			"corpi": sole.fatti.keys().filter(func(corpo): return not corpo in corpi_prima)},
		"avviso_arrivato": p.avviso and (not avviso_prima or not supernove.is_empty())}
