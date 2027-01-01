extends "res://prove/base_delle_prove.gd"
## Le prove degli achievement degli eventi tappati, del bonus per sempre e degli eventi senza garanzia.
##
## Le regole provate:
## - contano solo i tocchi del dito, non la raccolta automatica;
## - Berillio-8 e il Raggio cosmico hanno gli achievement a 5, 10 e 20 tocchi, il Grumo a 10, 25, 50 e 100;
## - ogni achievement, e lo strato 2 della voce di un evento, danno il 10% in piu alla cosa abbinata (R-GEN-549,
##   R-COS-2188), dalla run dopo e per sempre;
## - il tempo a schermo e sempre quello (R-GEN-551), e il nodo della raccolta prende ogni evento (R-COS-2178);
## - le voci rare del Raggio non hanno garanzia: 5%, alzato dai suoi due nodi (R-COS-2186);
## - un salvataggio con la raccolta a dieci livelli si apre, con il rimborso (R-COS-2185).

const GRUMO := "Grumo di gas in caduta"


## Mette un evento a schermo senza aspettarlo: le prove degli eventi aspettano gia la comparsa vera.
func _a_schermo(p: Partita, nome: String) -> void:
	var s: Dictionary = p.eventi.stato[nome]
	s["visibile"] = true
	s["trascorso"] = 0.0
	s["durata"] = 1.0


## Tocca un evento "volte" volte e restituisce gli achievement arrivati, tutti insieme.
func _tocca(p: Partita, nome: String, volte: int) -> Array:
	var arrivati := []
	for i in volte:
		_a_schermo(p, nome)
		arrivati += p.tocca_evento(nome)["achievement"]
	return arrivati


func _accesa() -> Partita:
	var p := _partita_di_oggi()
	p.eventi.caso.seed = 7
	p.album.caso.seed = 7
	p.tieni_premuto(50.0)
	return p


func prova_dei_numeri_dal_simulatore() -> void:
	var c: Dictionary = caso("ritaratura/eventi_senza_garanzia")
	controlla(vicini(BonusDegliEventi.VALORE, c["bonus_per_sempre"]), "il bonus per sempre vale quanto nel simulatore")
	controlla(vicini(Albero.PROBABILITA_DEL_RAGGIO, c["partenza_rare"])
		and vicini(Albero.FORTUNA_PER_LIVELLO, c["fortuna_per_livello"]), "il Raggio: la partenza e il passo dei nodi")
	for id in c["soglie"]:
		controlla(int(Albero.nodo_dell_albero(id).get("metallicita_totale", 0)) == int(c["soglie"][id]),
			"%s si apre a %d di metallicita totale" % [id, c["soglie"][id]])
	for chiave in c["abbinamenti"]:
		var coppia: Array = c["abbinamenti"][chiave]
		controlla(BonusDegliEventi.ABBINAMENTI.get(coppia[0], "") == coppia[1], "%s potenzia %s" % [coppia[0], coppia[1]])
	controlla(c["abbinamenti"].size() == BonusDegliEventi.ABBINAMENTI.size(), "un abbinamento per evento, e nessun altro")
	for chiave in c["tocchi_per_l_achievement"]:
		var evento: String = c["abbinamenti"][chiave][0]
		var attesi: Array = c["tocchi_per_l_achievement"][chiave].map(func(n): return int(n))
		controlla(Achievement.TOCCHI_DEGLI_EVENTI[evento] == attesi, "i tocchi degli achievement di %s: %s" % [evento, attesi])


func prova_delle_soglie() -> void:
	var a := Achievement.new()
	var arrivati_a := []
	for i in 100:
		for x in a.al_tocco(GRUMO):
			arrivati_a.append(a.tocchi[GRUMO])
	controlla(arrivati_a == [10, 25, 50, 100], "gli achievement del Grumo arrivano a 10, 25, 50 e 100 tocchi: %s" % str(arrivati_a))
	for evento in ["Berillio-8", "Raggio cosmico"]:
		var arrivati := []
		for i in 30:
			for x in a.al_tocco(evento):
				arrivati.append(a.tocchi[evento])
		controlla(arrivati == [5, 10, 20], "gli achievement di %s arrivano a 5, 10 e 20 tocchi: %s" % [evento, str(arrivati)])


func prova_del_bonus_dalla_run_dopo() -> void:
	var p := _accesa()
	p.livelli[2] = 1
	var elio := p.produzione_al_secondo(2).a_float()
	var arrivati := _tocca(p, "Berillio-8", 5)
	controlla(arrivati.size() == 1, "al 5° Berillio-8 arriva l'achievement")
	controlla(vicini(BonusDegliEventi.quota_presa(p, BonusDegliEventi.FUSIONE_ELIO), 0.2),
		"lo strato 2 della voce (3 copie) e un achievement: il 20% preso")
	controlla(BonusDegliEventi.quota(p, BonusDegliEventi.FUSIONE_ELIO) == 0.0 and vicini(p.produzione_al_secondo(2).a_float(), elio),
		"nella run in cui si prende non cambia niente")
	p.fai_reset()
	controlla(vicini(BonusDegliEventi.quota(p, BonusDegliEventi.FUSIONE_ELIO), 0.2), "dalla run dopo vale")
	p.tieni_premuto(50.0)
	p.livelli[2] = 1
	var con := p.produzione_al_secondo(2).a_float()
	p.bonus_della_run = {}
	controlla(vicini(con, p.produzione_al_secondo(2).a_float() * 1.2), "la fusione dell'elio con il 20% in piu")
	# Il Grumo e la Galassia nana si sommano all'album Destini stellari (R-GEN-554).
	p.bonus_della_run = {BonusDegliEventi.ACCRESCIMENTO: 0.2, BonusDegliEventi.IDROGENO_IN_ARRIVO: 0.1}
	controlla(vicini(BonusDegliEventi.accrescimento(p), p.album.accrescimento + 0.3), "i bonus sull'accrescimento si sommano")
	p.bonus_della_run = {BonusDegliEventi.POLVERE: 0.1, BonusDegliEventi.ZONE_DEL_DISCO: 0.2}
	var disco := BonusDegliEventi.effetti_del_disco(p)
	controlla(vicini(disco["disco"], 1.1) and vicini(disco["fredda"], 1.2) and vicini(disco["calda"], 1.2),
		"la polvere e le zone del disco: %s" % str(disco))


func prova_del_bonus_delle_voci_rare() -> void:
	var p := _accesa()
	for voce in BonusDegliEventi.VOCI_DEL_RAGGIO_CON_BONUS:
		controlla(BonusDegliEventi.cosa_della_voce(voce) == BonusDegliEventi.FRAMMENTI, "%s potenzia i frammenti" % voce)
	p.album.copie["Elementi:boro"] = 3
	controlla(vicini(BonusDegliEventi.quota_presa(p, BonusDegliEventi.FRAMMENTI), 0.1),
		"lo strato 2 di una voce rara del Raggio vale il 10% sui frammenti")
	_tocca(p, "Raggio cosmico", 5)
	controlla(BonusDegliEventi.quota_presa(p, BonusDegliEventi.FRAMMENTI) >= 0.3 - 1e-9,
		"piu lo strato 2 della voce del Raggio e il suo achievement")


func prova_del_tempo_a_schermo_senza_garanzia() -> void:
	var p := _accesa()
	p.livelli[2] = 1
	for i in 5:
		_a_schermo(p, "Berillio-8")
		p.eventi.stato["Berillio-8"]["trascorso"] = 100.0
		p.avanza_eventi(0.1)
	controlla(p.album.falliti.get("Berillio-8", 0) == 5 and p.album.copie_di("Berillio-8") == 0,
		"cinque Berillio-8 mancati e persi, contati per la sagoma")
	p.eventi.stato["Berillio-8"]["attesa"] = 0.0
	p.avanza_eventi(Eventi.PAUSA_TRA_DUE_EVENTI)
	controlla(p.eventi.visibile("Berillio-8") and p.eventi.stato["Berillio-8"]["durata"] == 3.0,
		"dopo cinque mancati resta a schermo 3 secondi, come il primo")
	for nome in Eventi.NOMI:
		controlla(Eventi.durata_a_schermo(nome) == (6.0 if nome == GRUMO else 3.0), "il tempo a schermo di " + nome)


func prova_della_raccolta_che_non_conta() -> void:
	var p := _accesa()
	p.livelli[2] = 1
	p.albero.livelli["berillio_raccolta"] = 1
	var raccolti := 0
	for i in 6:
		_a_schermo(p, "Berillio-8")
		raccolti += p.avanza_eventi(1.5).size()
	controlla(raccolti == 6 and p.achievement.tocchi.get("Berillio-8", 0) == 0 and p.album.copie_di("Berillio-8") == 6,
		"con il nodo ogni Berillio-8 non toccato arriva: 6 copie, ma nessun tocco contato")
	controlla(p.achievement_della_run.is_empty(), "la raccolta automatica non da achievement")


func prova_della_collisione_al_reset() -> void:
	var p := _accesa()
	p.albero.livelli["collisione_raccolta"] = 1
	_a_schermo(p, RicompenseDegliEventi.COLLISIONE)
	p.fai_reset()
	controlla(p.album.copie_di(RicompenseDegliEventi.COLLISIONE) == 1 and p.album.copie_di("Disco di detriti") == 1,
		"la Collisione a schermo al reset, con il nodo, conta come copia")
	controlla(p.disco.polvere_delle_collisioni == 0.0, "senza polvere")


func prova_dei_nodi_del_raggio() -> void:
	var a := Albero.new()
	controlla(vicini(a.probabilita_del_raggio(), 0.05), "senza nodi il 5%")
	a.livelli["raggio_fortuna"] = 3
	controlla(vicini(a.probabilita_del_raggio(), 0.35), "tre livelli di Raggi fortunati: 35%")
	a.livelli["raggio_fortuna"] = 5
	controlla(vicini(a.probabilita_del_raggio(), 0.55), "cinque livelli: 55%")
	a.livelli["raggio_sicuro"] = 1
	controlla(a.probabilita_del_raggio() == 1.0, "Raggio sicuro: certa")
	var p := _accesa()
	var rare := DatiDegliAlbum.VOCI_DEL_RAGGIO
	for i in rare.size():
		controlla(p.album.tentativo_del_raggio(1.0) != "", "con la probabilita piena arriva una voce che manca")
	controlla(rare.all(func(n): return p.album.copie_di(n) == 1), "ognuna una volta")
	var q := _accesa()
	for i in 40:
		q.album.tentativo_del_raggio(0.0)
	controlla(rare.all(func(n): return q.album.copie_di(n) == 0), "senza garanzia: i tentativi a vuoto non portano niente")


func prova_del_salvataggio() -> void:
	var p := _accesa()
	p.livelli[2] = 1
	_tocca(p, "Berillio-8", 5)
	p.fai_reset()
	_tocca(p, GRUMO, 10)
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario())))
	controlla(riletta.achievement.tocchi == {"Berillio-8": 5, GRUMO: 10}, "i tocchi passano dal salvataggio")
	controlla(riletta.bonus_della_run == p.bonus_della_run and riletta.achievement_della_run.size() == 1,
		"il bonus della run e gli achievement della run passano dal salvataggio: %s" % str(riletta.bonus_della_run))


func prova_dei_salvataggi_di_prima() -> void:
	var p := _partita_di_oggi()
	p.albero.livelli["berillio_raccolta"] = 3
	p.albero.livelli["grumo_raccolta"] = 10
	p.idrogeno_alla_run_dopo = NumeroGrande.da(300.0)
	var vecchio := p.a_dizionario()
	for chiave in ["raccolta_a_un_livello", "bonus_della_run"]:
		vecchio.erase(chiave)
	vecchio["eventi"]["stato"]["Berillio-8"]["non_toccati"] = 7
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(vecchio)))
	var costi := Albero.costi_di_prima_della_raccolta("berillio_raccolta")
	controlla(riletta.albero.livello("berillio_raccolta") == 0 and vicini(riletta.metallicita_spendibile.a_float(),
		p.metallicita_spendibile.a_float() + costi[0] + costi[1] + costi[2]),
		"la raccolta a tre livelli torna spendibile: %s" % riletta.metallicita_spendibile.testo())
	controlla(riletta.albero.livello("grumo_raccolta") == 1, "chi aveva il livello 10 ha il nodo, senza pagarlo")
	var di_nuovo := Partita.da_dizionario(JSON.parse_string(JSON.stringify(riletta.a_dizionario())))
	controlla(vicini(di_nuovo.metallicita_spendibile.a_float(), riletta.metallicita_spendibile.a_float())
		and di_nuovo.albero.livello("grumo_raccolta") == 1, "il rimborso si fa una volta sola")
	# La scorta che il Grumo aveva gia promesso arriva ancora, al reset.
	riletta.tieni_premuto(50.0)
	riletta.fai_reset()
	controlla(vicini(riletta.scorta["idrogeno"].a_float(), 300.0) and riletta.idrogeno_alla_run_dopo.e_zero(),
		"la scorta gia guadagnata si consegna una volta")


# ---------- ogni collegamento del bonus con la partita ----------

## Il valore con il bonus "cosa" diviso quello senza. "partita" ne prepara una nuova, "leggi" ne legge un numero.
func _rapporto(partita: Callable, leggi: Callable, cosa: String, quota: float) -> float:
	var senza: float = leggi.call(partita.call())
	var p: Partita = partita.call()
	p.bonus_della_run = {cosa: quota}
	return float(leggi.call(p)) / senza if senza != 0.0 else INF


func _con_i_generatori() -> Partita:
	var p := _accesa()
	p.livelli[0] = 1
	p.livelli[1] = 1
	return p


func _al_disco() -> Partita:
	var p := _partita_di_oggi()
	p.metallicita_totale = NumeroGrande.da(Capitolo4.SOGLIA_POLVERE * 3.0)
	p.apri_il_capitolo(5)
	return p


func prova_del_bonus_sui_generatori() -> void:
	var accrescimento := func(p: Partita): return p.produzione_al_secondo(0).a_float()
	var idrogeno := func(p: Partita): return p.produzione_al_secondo(1).a_float()
	var base: float = _con_i_generatori().album.accrescimento
	controlla(vicini(_rapporto(_con_i_generatori, accrescimento, BonusDegliEventi.ACCRESCIMENTO, 0.5),
		(base + 0.5) / base), "l'accrescimento della stella ha il bonus del Grumo")
	controlla(vicini(_rapporto(_con_i_generatori, idrogeno, BonusDegliEventi.FUSIONE_IDROGENO, 0.5), 1.5),
		"la fusione dell'idrogeno ha il bonus del Brillamento")


func prova_del_bonus_sui_frammenti() -> void:
	var partita := func():
		var p := _accesa()
		p.album.copie["Elementi:litio"] = 1
		return p
	var quanti := func(p: Partita): return RicompenseDegliEventi._frammenti_del_raggio(p).size()
	controlla(vicini(_rapporto(partita, quanti, BonusDegliEventi.FRAMMENTI, 1.0), 2.0),
		"con il 100% in piu un Raggio da due frammenti invece di uno")


func prova_del_bonus_sulla_kilonova_e_sul_lampo() -> void:
	var al_banco := func():
		var p := _partita_di_oggi()
		p.apri_il_capitolo(3)
		p.album.copie[Compagno.STELLA_DI_NEUTRONI] = 2
		return p
	var kilonova := func(p: Partita): return p.banco.fai(p, Banco.KILONOVA)["elementi"]["selenio"].a_float()
	controlla(vicini(_rapporto(al_banco, kilonova, BonusDegliEventi.CATTURA_RAPIDA, 0.5), 1.5),
		"la materia di una kilonova al banco ha il bonus del Lampo")
	var con_un_lampo := func():
		var p := _partita_di_oggi()
		p.banco.kilonove_totali = 1
		p.banco.lampi_in_attesa = 1
		p.elementi_totali["selenio"] = NumeroGrande.da(1.0)
		return p
	var lampo := func(p: Partita):
		var esito := {}
		EsplosioniDelCapitolo3.ricompensa_del_lampo(p, esito)
		return esito["elementi"]["selenio"].a_float()
	controlla(vicini(_rapporto(con_un_lampo, lampo, BonusDegliEventi.CATTURA_RAPIDA, 0.5), 1.5),
		"la materia di un Lampo ha il bonus del Lampo")


func prova_del_bonus_sul_disco() -> void:
	var disco := func(chiave: String):
		return func(p: Partita):
			Capitolo5.accendi_il_disco(p)
			return p.disco.polvere_al_secondo if chiave == "" else float(p.disco.massa_in_piu[chiave])
	var del_sole := func(chiave: String):
		return func(p: Partita):
			p.e_la_run_del_sole = true
			Capitolo6.accendi(p)
			return p.run_del_sole.polvere_al_secondo if chiave == "" else float(p.run_del_sole.massa_in_piu[chiave])
	for coppia in [["nel disco", disco], ["nella run del Sole", del_sole]]:
		controlla(vicini(_rapporto(_al_disco, coppia[1].call(""), BonusDegliEventi.POLVERE, 0.5), 1.5),
			"%s la polvere ha il bonus della Collisione" % coppia[0])
		for zona in Disco.ZONE:
			controlla(vicini(_rapporto(_al_disco, coppia[1].call(zona), BonusDegliEventi.ZONE_DEL_DISCO, 0.5), 1.5),
				"%s la zona %s ha il bonus dello Sciame" % [coppia[0], zona])


func prova_del_bonus_sulla_spinta() -> void:
	# La massa del nodo vicino dopo il reset del capitolo 7, con "scontri" Scontri e il bonus "quota".
	var massa := func(scontri: int, quota: float) -> float:
		var p := _partita_di_oggi()
		for n in range(3, 8):
			p.apri_il_capitolo(n)
		p.ragnatela.massa_dei_nodi["vicino"] = Ragnatela.SOGLIA_DI_AMMASSO
		p.ragnatela.scontri_della_run = scontri
		p.bonus_della_run = {BonusDegliEventi.SPINTA: quota}
		Capitolo7.al_reset(p, {"voci": []}, 100.0)
		return float(p.ragnatela.massa_dei_nodi["vicino"])
	var ferma: float = massa.call(0, 0.0)
	var senza: float = massa.call(1, 0.0) - ferma
	var con: float = massa.call(1, 0.5) - ferma
	controlla(senza > 0.0 and vicini(con, senza * 1.5), "la spinta dello Scontro ha il suo bonus: %s e %s" % [senza, con])


# ---------- con il nodo un evento arriva sempre (R-COS-2178) ----------

## Il reset con "evento" a schermo, con il suo nodo o senza: {partita, riepilogo}.
func _reset_con_a_schermo(evento: String, con_il_nodo: bool) -> Dictionary:
	var p := _accesa()
	p.livelli[2] = 1
	p.banco.kilonove_totali = 1
	p.banco.lampi_in_attesa = 1
	p.elementi_totali["selenio"] = NumeroGrande.da(1.0)
	p.albero.livelli["raggio_sicuro"] = 1
	if con_il_nodo:
		p.albero.livelli[Albero.NODI_DEGLI_EVENTI[evento]["raccolta"]] = 1
	_a_schermo(p, evento)
	var riepilogo := p.fai_reset()
	return {"partita": p, "riepilogo": riepilogo}


func prova_che_al_reset_il_nodo_raccolga_ogni_evento() -> void:
	for nome in Eventi.NOMI:
		var con: Partita = _reset_con_a_schermo(nome, true)["partita"]
		var senza: Partita = _reset_con_a_schermo(nome, false)["partita"]
		controlla(con.album.copie_di(nome) == 1 and senza.album.copie_di(nome) == 0,
			"al reset, con il nodo, arriva %s; senza no" % nome)
		controlla(con.achievement.tocchi.get(nome, 0) == 0, "%s raccolto non conta come tocco" % nome)


func prova_delle_ricompense_raccolte_al_reset() -> void:
	var con := _reset_con_a_schermo(GRUMO, true)
	var senza := _reset_con_a_schermo(GRUMO, false)
	controlla(con["riepilogo"]["elementi_della_run"]["idrogeno"].a_float()
		> senza["riepilogo"]["elementi_della_run"]["idrogeno"].a_float(),
		"l'idrogeno del Grumo entra nella run che si chiude")
	var raggio: Partita = _reset_con_a_schermo("Raggio cosmico", true)["partita"]
	controlla(DatiDegliAlbum.VOCI_DEL_RAGGIO.any(func(v): return raggio.album.copie_di(v) == 1),
		"il Raggio raccolto prova le sue voci rare")
	var nana: Partita = _reset_con_a_schermo("Brillamento di nana rossa", false)["partita"]
	var nana_con: Partita = _reset_con_a_schermo("Brillamento di nana rossa", true)["partita"]
	controlla(nana_con.album.copie_di("Nana rossa") == nana.album.copie_di("Nana rossa") + 1, "il Brillamento da la Nana rossa")
	var lampo: Partita = _reset_con_a_schermo(EsplosioniDelCapitolo3.LAMPO, true)["partita"]
	controlla(lampo.banco.lampi_in_attesa == 0 and lampo.elementi_totali["selenio"].a_float() > 1.0,
		"il Lampo esce dall'attesa, con i suoi elementi")
	for coppia in [[RicompenseDegliEventi.GALASSIA_NANA, Banco.GALASSIA_NANA_SATELLITE],
			[RicompenseDegliEventi.SCIAME, RicompenseDegliEventi.COMETE],
			[RicompenseDegliEventi.SCONTRO, Ragnatela.AMMASSO_IN_COLLISIONE]]:
		var p: Partita = _reset_con_a_schermo(coppia[0], true)["partita"]
		controlla(p.album.copie_di(coppia[1]) == 1, "%s raccolto da anche %s" % coppia)


func prova_che_la_stella_ferma_non_tolga_l_evento_raccolto() -> void:
	for con_il_nodo in [true, false]:
		var p := _accesa()
		p.classe = Classi.MOLTO_MASSICCIA
		if con_il_nodo:
			p.albero.livelli["grumo_raccolta"] = 1
		_a_schermo(p, GRUMO)
		p.avviso = true
		var raccolti := p.avanza_eventi(0.1)
		controlla(not p.eventi.visibile(GRUMO) and raccolti.size() == int(con_il_nodo)
			and p.album.copie_di(GRUMO) == int(con_il_nodo),
			"sulla stella ferma il Grumo a schermo %s" % ("arriva con il nodo" if con_il_nodo else "sparisce senza"))


func prova_del_blocco_del_bonus_nelle_schede() -> void:
	var p := _partita_di_oggi()
	controlla(not BonusDegliEventi.si_mostra(p, "Elementi:litio"), "il litio prima della prima supernova non ha il blocco")
	p.numero_run = 2
	for voce in ["Elementi:litio", "Elementi:berillio", "Elementi:boro", "Berillio-8"]:
		controlla(BonusDegliEventi.si_mostra(p, voce), "%s mostra il blocco" % voce)
	for voce in ["Litio-6", "Berillio-9", "Boro-10", "Boro-11"]:
		controlla(not BonusDegliEventi.si_mostra(p, voce), "%s non lo mostra" % voce)
