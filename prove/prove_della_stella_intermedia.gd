extends "res://prove/base_delle_prove.gd"
## Le prove della stella di massa intermedia (prompt 75, sessione 2): la cattura lenta nei conti, la prima run
## contro il simulatore, la fase lunga dopo l'avviso (A-COS-090, 2.4.1), la chiusura, le nane bianche, il tecnezio, l'offline, il salvataggio e la sezione. I
## numeri attesi li scrive il simulatore nel file dei casi (R-GEN-318, A-GEN-088), con tools/cosmo_casi_di_prova.py, e
## qui si leggono con caso("stella_intermedia/cattura_lenta") (la sacca e la produzione a quattro livelli) e
## caso("stella_intermedia/prima_run") (la prima run fino alla chiusura e alla nana rara). Le chiamate del
## simulatore che li danno sono in tools/cosmo/casi_di_prova/stella_intermedia.py.

const CL := preload("res://logica/cattura_lenta.gd")


## Una partita di intermedia con l'acquisto automatico (il nodo Rotazione, R-COS-561), che compra come il
## giocatore simulato (R-COS-759), accesa e pronta a giocare.
func _intermedia_accesa() -> Partita:
	var p := _partita_di_oggi()
	p.classe = Classi.INTERMEDIA
	p.albero.livelli["rotazione"] = 1
	var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP)
	p.avanza(t0)
	p.tieni_premuto(t0)
	return p


# ---------- la cattura lenta nei conti (R-COS-528, R-COS-530) ----------

func prova_dei_conti_della_cattura_lenta() -> void:
	controlla(CL.sacca(0) == 0.0 and CL.produzione(0).is_empty(), "senza livelli niente sacca e niente produzione")
	# I numeri del simulatore: per ogni livello la sacca e cio che esce al secondo, tutti e cinque gli elementi.
	for atteso in caso("stella_intermedia/cattura_lenta"):
		var livello := int(atteso["livello"])
		controlla(vicini(CL.sacca(livello), atteso["sacca"]), "sacca al livello %d: %f" % [livello, CL.sacca(livello)])
		var uscita := CL.produzione(livello)
		var produzione: Dictionary = atteso["produzione"]
		for e in produzione:
			controlla(vicini(uscita.get(e, 0.0), produzione[e], 1e-9),
				"livello %d, %s al secondo: %s invece di %s" % [livello, e, uscita.get(e, 0.0), produzione[e]])
	# Al livello 1 esce soprattutto stronzio, dal livello 15 soprattutto piombo (R-COS-525).
	var primo := _partita_di_oggi()
	primo.classe = Classi.INTERMEDIA
	primo.livelli[CL.INDICE] = 1
	controlla(primo.produzione_degli_elementi(CL.INDICE)[0][0] == "stronzio", "al livello 1 la cattura lenta da soprattutto stronzio")
	primo.livelli[CL.INDICE] = 15
	controlla(primo.produzione_degli_elementi(CL.INDICE)[0][0] == "piombo", "al livello 15 soprattutto piombo")
	controlla(primo.produzione_degli_elementi(CL.INDICE).size() == 5, "e da cinque elementi")


# ---------- le soglie della Tavola contro il simulatore (A-COS-197) ----------

## Ogni soglia della Tavola del prototipo e quella del simulatore (soglie_della_tavola): prima della sessione 9b-12 le
## 15 soglie dell'intermedia e delle porte erano quelle di prima della ritaratura, e nessuna prova le confrontava.
func prova_delle_soglie_della_tavola_contro_il_simulatore() -> void:
	var attese: Dictionary = caso("stella_intermedia/soglie_della_tavola")
	for e in attese:
		controlla(DatiDellaTavola.SOGLIE.has(e), "la soglia di %s c'e nel prototipo" % e)
		controlla(vicini(Tavola.soglia(e), float(attese[e]), 1e-12),
			"soglia di %s: %s invece di %s" % [e, Tavola.soglia(e), attese[e]])
	for e in DatiDellaTavola.SOGLIE:
		controlla(attese.has(e), "la soglia di %s c'e nel simulatore" % e)


# ---------- la prima run contro il simulatore ----------

func prova_della_prima_run_contro_il_simulatore() -> void:
	var p := _intermedia_accesa()
	var elio_acceso := -1.0
	for passo in 100000:
		p.compra_da_solo()
		if elio_acceso < 0.0 and p.livelli[2] > 0:
			elio_acceso = p.secondi_di_run
		if p.avviso:
			break
		# Un passo fino al prossimo acquisto o all'avviso, come fa avanza_con_acquisti, uno alla volta.
		p.avanza(p._prossimo_evento(false) * (1.0 + 1e-12) + 1e-9)
	var dal_simulatore: Dictionary = caso("stella_intermedia/prima_run")
	controlla(absf(elio_acceso - dal_simulatore["secondo_dell_elio"]) < 0.01,
		"la fusione dell'elio si accende al secondo %.3f, il simulatore dice %.3f" % [elio_acceso, dal_simulatore["secondo_dell_elio"]])
	controlla(vicini(p.secondi_all_avviso, dal_simulatore["secondo_dell_avviso"], 1e-6),
		"l'avviso dell'intermedia al secondo %.4f, il simulatore dice %.4f" % [p.secondi_all_avviso, dal_simulatore["secondo_dell_avviso"]])
	controlla(vicini(p.quantita_prodotta("carbonio").a_float(), R.SOGLIA_FINE_VITA, 1e-6), "l'avviso scatta a 10.000 di carbonio")
	controlla(p.generatore_acceso(CL.INDICE), "all'avviso si apre la cattura lenta")
	controlla(p.album.copie_di("Carbonio-13") == 0, "prima che la cattura lenta produca, niente carbonio-13")
	# Il primo livello arriva poco dopo l'avviso: nel simulatore 1,15 secondi dopo alla velocita di prima
	# (sec_primo_livello), 1 / 0,19 volte tanto con la fase lunga (A-COS-090), circa 6 secondi.
	p.avanza_con_acquisti(3.0 / CL.VELOCITA_DELLA_FASE_LUNGA)
	controlla(p.livelli[CL.INDICE] >= 1 and p.album.copie_di("Carbonio-13") == 1,
		"quando la cattura lenta comincia a produrre arriva il carbonio-13 (R-COS-016)")
	p.avanza_con_acquisti(5.0)
	controlla(p.album.copie_di("Carbonio-13") == 1, "una copia sola nella run (R-GEN-240)")
	p.avanza_con_acquisti(100000.0, true)
	controlla(p.arrivata_alla_fine(), "l'intermedia arriva alla chiusura")
	controlla(vicini(p.secondi_di_run, dal_simulatore["secondo_della_chiusura"], 1e-6),
		"la chiusura al secondo %.4f, il simulatore dice %.4f" % [p.secondi_di_run, dal_simulatore["secondo_della_chiusura"]])
	controlla(vicini(p.quantita_prodotta("carbonio").a_float(), dal_simulatore["carbonio_alla_chiusura"], 1e-9),
		"alla chiusura %.0f di carbonio, come il simulatore" % dal_simulatore["carbonio_alla_chiusura"])
	controlla(p.livelli[CL.INDICE] == dal_simulatore["livello_della_cattura_lenta"],
		"alla chiusura la cattura lenta e al livello %d, il simulatore dice %d" % [p.livelli[CL.INDICE], dal_simulatore["livello_della_cattura_lenta"]])
	var attesi: Dictionary = dal_simulatore["alla_chiusura"]
	for e in attesi:
		controlla(vicini(p.quantita_prodotta(e).a_float(), attesi[e], 1e-6),
			"%s alla chiusura: %s, il simulatore dice %s" % [e, p.quantita_prodotta(e).a_float(), attesi[e]])
	controlla(p.metallicita_della_formula().a_float() == dal_simulatore["metallicita"],
		"l'intermedia rende %d: la radice quarta dei metalli della chiusura per il coefficiente, per 0,5 (R-COS-1448)" % dal_simulatore["metallicita"])
	controlla(p.venti_della_run() == 0.0, "e niente venti")
	var r := p.fai_reset()
	controlla(vicini(r["elementi_dell_esplosione"].get("tecnezio", NumeroGrande.zero()).a_float(), dal_simulatore["tecnezio"], 1e-6),
		"il tecnezio al reset: %s, il simulatore dice %s" % [r["elementi_dell_esplosione"].get("tecnezio", NumeroGrande.zero()).a_float(),
		dal_simulatore["tecnezio"]])


# ---------- la fase lunga dopo l'avviso (A-COS-090, passo 7c) ----------

## Dopo l'avviso la stella d'intermedia va piu piano: ogni produzione al secondo per la velocita del simulatore, la
## cattura lenta compresa, e cio che vale secondi di produzione (i Grumi). Le quantita restano quelle: la fase dura
## 1 / velocita volte, e vale anche offline. I numeri attesi sono nel caso "stella_intermedia/numeri" e nella prima run.
func prova_della_fase_lunga() -> void:
	var numeri: Dictionary = caso("stella_intermedia/numeri")
	var velocita: float = numeri["velocita_della_fase_lunga"]
	var dal_simulatore: Dictionary = caso("stella_intermedia/prima_run")
	controlla(CL.VELOCITA_DELLA_FASE_LUNGA == velocita, "la velocita della fase lunga e %s, il simulatore dice %s" % [
		CL.VELOCITA_DELLA_FASE_LUNGA, velocita])
	controlla(CL.NEUTRONI_PER_LIVELLO == numeri["neutroni_per_livello"], "i neutroni per livello sono %s, il simulatore dice %s" % [
		CL.NEUTRONI_PER_LIVELLO, numeri["neutroni_per_livello"]])
	# La run fino a poco prima dell'avviso, come la prima run; poi un passo solo che scavalca l'avviso di 100 secondi.
	var p := _intermedia_accesa()
	var oltre := 100.0
	for passo in 100000:
		p.compra_da_solo()
		var attesa: float = p._prossimo_evento(false) * (1.0 + 1e-12) + 1e-9
		var all_avviso: float = p._secondi_fino_all_avviso(1e9)
		if all_avviso <= attesa:
			controlla(p.velocita_della_stella() == 1.0, "prima dell'avviso la stella va alla sua velocita")
			p.avanza(all_avviso + oltre)
			break
		p.avanza(attesa)
	controlla(p.avviso and vicini(p.secondi_all_avviso, dal_simulatore["secondo_dell_avviso"], 1e-6),
		"un passo lungo si ferma all'avviso, al secondo %.4f: il simulatore dice %.4f" % [p.secondi_all_avviso, dal_simulatore["secondo_dell_avviso"]])
	controlla(p.velocita_della_stella() == velocita, "dopo l'avviso la stella va a %s" % p.velocita_della_stella())
	# Il resto del passo e gia alla velocita nuova: il carbonio oltre l'avviso e 100 secondi della produzione lenta.
	controlla(vicini(p.quantita_prodotta("carbonio").a_float(), R.SOGLIA_FINE_VITA + p.produzione_al_secondo(2).a_float() * oltre, 1e-9),
		"dopo l'avviso il passo produce alla velocita della fase lunga: %f di carbonio" % p.quantita_prodotta("carbonio").a_float())
	# Ogni produzione al secondo e quella di prima per la velocita: i generatori, la cattura lenta, il Grumo.
	p.compra_da_solo()
	controlla(p.livelli[CL.INDICE] > 0, "la cattura lenta ha dei livelli")
	var dopo := {"generatori": [], "cattura": p.uscita_della_cattura_lenta(), "grumo": p.idrogeno_del_grumo().a_float()}
	for k in 3:
		dopo["generatori"].append(p.produzione_al_secondo(k).a_float())
	p.avviso = false
	var prima := {"generatori": [], "cattura": p.uscita_della_cattura_lenta(), "grumo": p.idrogeno_del_grumo().a_float()}
	for k in 3:
		prima["generatori"].append(p.produzione_al_secondo(k).a_float())
	p.avviso = true
	for k in 3:
		controlla(vicini(dopo["generatori"][k], prima["generatori"][k] * velocita),
			"%s dopo l'avviso: %s al secondo, prima %s" % [R.GENERATORI[k]["nome"], dopo["generatori"][k], prima["generatori"][k]])
	for e in CL.ELEMENTI:
		controlla(vicini(dopo["cattura"][e], prima["cattura"][e] * velocita), "la cattura lenta da %s alla velocita della fase" % e)
	controlla(vicini(dopo["grumo"], prima["grumo"] * velocita), "un Grumo vale 15 secondi della produzione lenta")
	# Le quantita della fase restano quelle: la chiusura arriva ai secondi della fase lunga del simulatore. Con una run
	# nuova, che compra come il simulatore anche all'avviso (la prima ha aspettato 100 secondi a comprare).
	var r := _intermedia_accesa()
	for passo in 100000:
		r.compra_da_solo()
		if r.avviso:
			break
		r.avanza(r._prossimo_evento(false) * (1.0 + 1e-12) + 1e-9)
	# Nella fase la cattura lenta passa dallo stronzio al piombo: il piombo diventa il primo elemento al secondo con
	# l'acquisto che il simulatore fa nello stesso secondo (A-COS-183).
	var piombo_primo := -1.0
	for passo in 100000:
		r.compra_da_solo()
		var uscita: Array = r.produzione_degli_elementi(CL.INDICE)
		if not uscita.is_empty() and uscita[0][0] == "piombo":
			piombo_primo = r.secondi_di_run
			break
		if r.arrivata_alla_fine():
			break
		r.avanza(r._prossimo_evento(true) * (1.0 + 1e-12) + 1e-9)
	controlla(vicini(piombo_primo, dal_simulatore["secondo_del_piombo_primo"], 1e-6),
		"il piombo diventa il primo al secondo %.2f, il simulatore dice %.2f" % [piombo_primo, dal_simulatore["secondo_del_piombo_primo"]])
	r.avanza_con_acquisti(100000.0, true)
	controlla(vicini(r.secondi_di_run - r.secondi_all_avviso, dal_simulatore["secondi_della_fase_lunga"], 1e-6),
		"la fase lunga dura %.1f secondi, il simulatore dice %.1f" % [r.secondi_di_run - r.secondi_all_avviso,
		dal_simulatore["secondi_della_fase_lunga"]])
	# Offline vale la stessa velocita: con l'assenza che arriva a un secondo dalla chiusura del simulatore la stella non
	# ha chiuso, con due secondi in piu si.
	var q := _intermedia_accesa()
	q.gioca_offline(dal_simulatore["secondo_della_chiusura"] - q.secondi_di_run - 1.0)
	controlla(q.avviso and not q.arrivata_alla_fine(), "offline, un secondo prima della chiusura del simulatore, non ha chiuso")
	q.gioca_offline(2.0)
	controlla(q.arrivata_alla_fine() and vicini(q.quantita_prodotta("carbonio").a_float(), dal_simulatore["carbonio_alla_chiusura"], 1e-9),
		"offline la chiusura arriva con la stessa velocita della fase lunga")
	# Le altre classi non rallentano.
	var m := _partita_di_oggi()
	_gioca_fino_all_avviso(m)
	controlla(m.avviso and m.velocita_della_stella() == 1.0, "la stella massiccia dopo l'avviso non rallenta")


# ---------- i generatori e l'avviso (R-COS-214, R-COS-216, R-COS-221) ----------

func prova_dei_generatori_dell_intermedia() -> void:
	var p := _intermedia_accesa()
	controlla(p.generatori() == [0, 1, 2, CL.INDICE], "l'intermedia ha accrescimento, idrogeno, elio e cattura lenta")
	controlla(p.prodotto_di_fine_vita() == "carbonio", "la sua fine vita e il carbonio")
	for k in range(3, 7):
		p.livelli[k - 1] = maxi(p.livelli[k - 1], 1)
		controlla(not p.generatore_acceso(k), "la %s non si accende nell'intermedia" % R.GENERATORI[k]["nome"])
	p.livelli[2] = 0
	controlla(not p.generatore_acceso(CL.INDICE), "prima dell'avviso la cattura lenta e chiusa")
	# Il carbonio prodotto prima dell'avviso resta nel nucleo e non paga (R-COS-216).
	p.livelli[2] = 20
	p.avanza(10.0)
	controlla(p.disponibile("carbonio").e_zero(), "prima dell'avviso il carbonio non si spende: %s" % p.disponibile("carbonio").testo())
	p.prodotto["carbonio"] = NumeroGrande.da(10050.0)
	p.avanza(0.0001)
	controlla(p.avviso, "a 10.000 di carbonio arriva l'avviso")
	controlla(vicini(p.disponibile("carbonio").a_float(), p.quantita_prodotta("carbonio").a_float() - 10000.0, 1e-9),
		"dopo l'avviso si spende solo il carbonio oltre i 10.000")
	controlla(p.compra(CL.INDICE, 1) and p.livelli[CL.INDICE] == 1, "il primo livello della cattura lenta costa 15")
	controlla(vicini(p.costo(CL.INDICE, 1).a_float(), 15.0 * 1.15), "il secondo 15 x 1,15")
	# Dopo l'avviso l'intermedia continua a produrre (R-COS-228).
	var carbonio := p.quantita_prodotta("carbonio").a_float()
	p.avanza(60.0)
	controlla(not p.stella_ferma() and p.quantita_prodotta("carbonio").a_float() > carbonio, "dopo l'avviso produce ancora")
	controlla(p.quantita_prodotta("piombo").a_float() > 0.0, "e la cattura lenta da i suoi elementi")
	# Gli elementi in piu della sua fusione dell'elio (R-COS-526).
	var altri: Array = p.produzione_degli_elementi(2).map(func(c): return c[0])
	# Senza il nodo Azoto l'azoto e chiuso, e non esce (R-COS-1440); con il nodo si.
	controlla(altri == ["carbonio", "ossigeno", "fluoro", "sodio"], "la fusione dell'elio dell'intermedia senza l'Azoto: %s" % [altri])
	p.albero.livelli["cno"] = 1
	altri = p.produzione_degli_elementi(2).map(func(c): return c[0])
	controlla(altri == ["carbonio", "ossigeno", "azoto", "fluoro", "sodio"], "la fusione dell'elio dell'intermedia: %s" % [altri])


# ---------- il reset: Nebulosa planetaria (R-COS-233, R-COS-738) ----------

func prova_del_reset_dell_intermedia() -> void:
	var p := _partita_di_oggi()
	p.metallicita_totale = NumeroGrande.da(40.0)
	p.al_reset = true
	controlla(p.scegli_classe(Classi.INTERMEDIA), "l'intermedia si sceglie dal capitolo 2")
	p.albero.livelli["rotazione"] = 1
	p.albero.livelli["venti"] = 3
	var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP)
	p.avanza(t0)
	p.tieni_premuto(t0)
	p.avanza_con_acquisti(100000.0, true)
	var r := p.fai_reset()
	var dal_simulatore: Dictionary = caso("stella_intermedia/prima_run")
	controlla(r["nome"] == "Nebulosa planetaria" and r["classe"] == Classi.INTERMEDIA, "il riepilogo si chiama Nebulosa planetaria")
	controlla(r["elemento_della_fine"] == "carbonio" and vicini(r["prodotto_della_fine"].a_float(), dal_simulatore["carbonio_alla_chiusura"], 1e-9),
		"e dice il carbonio prodotto")
	controlla(r["metallicita_dei_venti"] == 0.0, "l'intermedia non ha i venti (R-COS-363)")
	controlla(not r["elementi_della_run"].has("azoto") or vicini(r["elementi_della_run"]["azoto"].a_float(), dal_simulatore["alla_chiusura"]["azoto"], 1e-6),
		"e la Rotazione non le da azoto: solo quello della sua fusione dell'elio")
	controlla(vicini(r["crescita_del_nucleo"], 0.075, 1e-9), "alla chiusura il nucleo e cresciuto del 7,5%%: %f" % r["crescita_del_nucleo"])
	controlla(r["nana_bianca"] == "Nana bianca di carbonio e ossigeno", "alla chiusura la nana bianca e di carbonio e ossigeno")
	for v in ["Nebulosa planetaria", "Nana bianca di carbonio e ossigeno", "Tecnezio-99"]:
		controlla(v in r["voci"], "al reset arriva %s: %s" % [v, r["voci"]])
	# Il carbonio-13 e arrivato prima, durante la run (R-COS-016, A-COS-163): al reset non ne arriva un'altra.
	controlla(not "Carbonio-13" in r["voci"] and p.album.copie_di("Carbonio-13") == 1, "il carbonio-13 e arrivato una volta, nella run")
	controlla(not r["voci"].any(func(v): return v in ["Resto di supernova", "Stella di neutroni", "Nichel-56"]),
		"e nessuna voce della supernova")
	controlla(r["cattura_lenta"].size() == 5 and vicini(r["cattura_lenta"]["piombo"].a_float(), dal_simulatore["alla_chiusura"]["piombo"], 1e-6),
		"il riepilogo ha gli elementi della cattura lenta")
	controlla(p.resti_delle_stelle_chiuse() == ["nana bianca"], "nello sfondo una nana bianca")
	controlla(p.classe == Classi.INTERMEDIA and p.livelli[CL.INDICE] == 0, "la run dopo resta intermedia, con la cattura lenta da capo")
	controlla(p.elementi_totali.has("tecnezio") and p.album.elementi_visti.has("tecnezio"), "il tecnezio entra nella Tavola")
	# Una nebulosa senza cattura lenta: niente tecnezio, ne carbonio-13.
	var q := _intermedia_accesa()
	q.albero.livelli["rotazione"] = 0
	q.prodotto["carbonio"] = NumeroGrande.da(10001.0)
	q.livelli[2] = 1
	q.avanza(0.001)
	var r2 := q.fai_reset()
	controlla(not "Tecnezio-99" in r2["voci"] and r2["elementi_dell_esplosione"].is_empty(), "senza cattura lenta niente tecnezio")
	controlla(q.album.falliti.get("Tecnezio-99", 0) == 1, "e il tecnezio-99 conta un'occasione andata a vuoto")


# ---------- la nana bianca di ossigeno, neon e magnesio (R-COS-253, R-COS-527) ----------

func prova_della_nana_rara() -> void:
	var p := _intermedia_accesa()
	p.avanza_con_acquisti(100000.0, true)
	controlla(p.nana_bianca() == "Nana bianca di carbonio e ossigeno", "alla chiusura no")
	# Chi gioca puo andare oltre la chiusura: la stella continua (R-COS-228).
	var dal_simulatore: Dictionary = caso("stella_intermedia/prima_run")
	var soglia: float = dal_simulatore["secondo_della_nana_rara"]
	p.avanza_con_acquisti(soglia - p.secondi_di_run - 0.01)
	controlla(p.nana_bianca() == "Nana bianca di carbonio e ossigeno", "un attimo prima della soglia ancora no")
	p.avanza_con_acquisti(0.02)
	controlla(p.nana_bianca() == "Nana bianca di ossigeno, neon e magnesio",
		"al secondo %.2f del simulatore il nucleo e cresciuto 1,9 volte: %f" % [soglia, p.quantita_prodotta("carbonio").a_float() / R.SOGLIA_FINE_VITA])
	controlla(p.livelli[CL.INDICE] == dal_simulatore["livello_alla_nana_rara"],
		"e la cattura lenta e al livello %d, il simulatore dice %d" % [p.livelli[CL.INDICE], dal_simulatore["livello_alla_nana_rara"]])
	var r := p.fai_reset()
	controlla("Nana bianca di ossigeno, neon e magnesio" in r["voci"] and not "Nana bianca di carbonio e ossigeno" in r["voci"],
		"il reset da la nana rara, e non l'altra")
	controlla(p.album.falliti.get("Nana bianca di carbonio e ossigeno", 0) == 1, "che conta un'occasione andata a vuoto")


# ---------- offline e Reset automatico (R-COS-555, R-COS-556) ----------

func prova_dell_offline_dell_intermedia() -> void:
	# Il carbonio della chiusura, dal simulatore.
	var chiusura: float = caso("stella_intermedia/prima_run/carbonio_alla_chiusura")
	var p := _intermedia_accesa()
	var esito := p.gioca_offline(5000.0)
	controlla(p.arrivata_alla_fine() and esito["supernove"].is_empty(), "offline l'intermedia arriva alla chiusura e aspetta")
	controlla(vicini(p.quantita_prodotta("carbonio").a_float(), chiusura, 1e-9),
		"si ferma al carbonio della chiusura: %f" % p.quantita_prodotta("carbonio").a_float())
	controlla(vicini(p.secondi_di_run, 50.0 + 5000.0, 1e-9), "il tempo offline passa tutto")
	# Online, chi gioca va oltre: la stella non si ferma alla chiusura.
	p.avanza(60.0)
	controlla(p.quantita_prodotta("carbonio").a_float() > chiusura, "online la stella continua oltre la chiusura")
	controlla(not p.reset_automatico_pronto(), "senza il nodo il reset automatico non c'e")
	# Con il Reset automatico resetta alla chiusura, e la run dopo resta intermedia.
	# Il tempo offline basta a due run intere, innesco compreso: con la fase lunga una run dura di piu (A-COS-090).
	var q := _intermedia_accesa()
	q.albero.livelli["reset_auto"] = 1
	var chiusura_della_run: float = caso("stella_intermedia/prima_run/secondo_della_chiusura")
	var due_run := 2.0 * (50.0 + chiusura_della_run) + 100.0
	var e2 := q.gioca_offline(due_run)
	controlla(e2["supernove"].size() >= 2 and q.classe == Classi.INTERMEDIA,
		"con il Reset automatico: %d nebulose, la classe resta" % e2["supernove"].size())
	controlla(e2["supernove"].all(func(s): return s["nome"] == "Nebulosa planetaria" and vicini(s["prodotto_della_fine"].a_float(), chiusura, 1e-9)),
		"ogni reset automatico e alla chiusura")


# ---------- il salvataggio ----------

func prova_del_salvataggio_dell_intermedia() -> void:
	var p := _intermedia_accesa()
	p.avanza_con_acquisti(100000.0, true)
	var d: Dictionary = JSON.parse_string(JSON.stringify(p.a_dizionario()))
	var q := Partita.da_dizionario(d)
	controlla(q.classe == Classi.INTERMEDIA and q.livelli[CL.INDICE] == caso("stella_intermedia/prima_run/livello_della_cattura_lenta")
		and q.avviso, "il salvataggio tiene la classe e la cattura lenta")
	controlla(vicini(q.disponibile("carbonio").a_float(), p.disponibile("carbonio").a_float()), "e il carbonio da spendere")
	# Un salvataggio di prima della 2.2.1 ha sette livelli: la cattura lenta parte da zero.
	d["livelli"] = d["livelli"].slice(0, 7)
	var v := Partita.da_dizionario(d)
	controlla(v.livelli.size() == 8 and v.livelli[CL.INDICE] == 0, "un salvataggio con sette livelli si legge")


# ---------- la sezione ----------

func prova_della_sezione_dell_intermedia() -> void:
	var r := SezioneDellaStella.raggi_finali("intermedia")
	controlla(r["idrogeno"] == 1.0 and r["elio"] > r["ossigeno"], "l'intermedia ha l'inviluppo e la zona dell'elio sopra il nucleo")
	# Cristallo e altri 2009, tabella 3: 1,98 masse solari, nucleo senza idrogeno 0,634, zona del pulso 0,0183.
	controlla(vicini(r["ossigeno"], sqrt((0.634 - 0.0183) / 1.98), 1e-9), "il nucleo di carbonio e ossigeno: %f" % r["ossigeno"])
	controlla(vicini(r["elio"], r["ossigeno"] + SezioneDellaStella.SPESSORE_MINIMO), "la zona dell'elio allo spessore minimo")
	var p := _intermedia_accesa()
	p.avanza_con_acquisti(100000.0, true)
	var stato := SezioneDellaStella.stato(p)
	var strati: Array = stato["strati"].map(func(s): return s["elemento"])
	controlla(strati == ["idrogeno", "elio", "ossigeno"], "nell'intermedia gli strati sono idrogeno, elio e il nucleo: %s" % [strati])
	var fronti: Array = stato["fronti"].map(func(f): return f["generatore"])
	controlla(CL.INDICE in fronti, "la cattura lenta brucia nella zona tra i gusci: %s" % [fronti])


# ---------- la Tavola oltre lo zinco, i nomi e le istruzioni (R-COS-764, R-GEN-159) ----------

func prova_della_tavola_e_dei_nomi() -> void:
	# Nel capitolo 1: l'albero di un giocatore sotto la soglia del capitolo 2 (_apri_l_albero).
	var p := Partita.new()
	_apri_l_albero(p, 0.0)
	var caselle := Tavola.caselle(p)
	# Dalla 2.3.3 la fila arriva al plutonio, il 94 (R-COS-960).
	controlla(caselle.size() == 94 and caselle[-1]["elemento"] == "plutonio", "la fila arriva al plutonio, il 94")
	var stato_di := func(elemento: String) -> int:
		for c in Tavola.caselle(p):
			if c["elemento"] == elemento:
				return c["stato"]
		return -1
	controlla(stato_di.call("piombo") == Tavola.Stato.CHIUSA, "nel capitolo 1 il piombo e chiuso")
	# Il capitolo 2 si apre con il nodo Stella molto massiccia (R-COS-1450).
	p.metallicita_totale = NumeroGrande.da(40.0)
	_apri_l_albero(p)
	controlla(stato_di.call("piombo") == Tavola.Stato.SAGOMA and stato_di.call("tecnezio") == Tavola.Stato.SAGOMA,
		"nel capitolo 2 piombo e tecnezio sono sagome")
	controlla(stato_di.call("selenio") == Tavola.Stato.CHIUSA and stato_di.call("oro") == Tavola.Stato.CHIUSA,
		"selenio e oro, del capitolo 3, restano chiusi")
	controlla(Nomi.elemento("piombo") == "{82} il capolinea" and Nomi.elemento("stronzio") == "{38} il primo picco",
		"i soprannomi oltre lo zinco: %s" % Nomi.elemento("piombo"))
	controlla(Nomi.generatore(CL.INDICE) == "Cattura lenta di neutroni", "la cattura lenta tiene il suo nome")
	controlla("cattura lenta" in Tavola.come_si_ottiene("bario"), "il bario nasce con la cattura lenta")
	controlla("intermedia" in Tavola.come_si_ottiene("fluoro"), "il fluoro con la stella di massa intermedia: %s" % Tavola.come_si_ottiene("fluoro"))
	controlla("Rotazione" in Tavola.come_si_ottiene("azoto") and "intermedia" in Tavola.come_si_ottiene("azoto"),
		"l'azoto da tutte e due le strade: %s" % Tavola.come_si_ottiene("azoto"))
	controlla(Tavola.soglia("tecnezio") > 0.0 and Tavola.soglia("piombo") > 0.0, "gli elementi dell'intermedia hanno la soglia")
	# La sagoma della nana rara dice da che cosa dipende, non la soglia (scelta di design del 2026-11-23): dalla
	# 2.4.3 dopo da dove viene la voce (R-COS-1062).
	var rara := "Nana bianca di ossigeno, neon e magnesio"
	controlla(Album.indizio_di(p.album.dati_della_voce(rara)).ends_with("dipende da quanto è cresciuto il nucleo."),
		"l'indizio della nana rara: %s" % Album.indizio_di(p.album.dati_della_voce(rara)))
	controlla(not "1,9" in p.album.istruzione(rara), "l'istruzione non dice la soglia: %s" % p.album.istruzione(rara))
	controlla("molto massiccia" in p.album.istruzione("Resto di supernova"), "il Resto di supernova arriva anche dalla molto massiccia")
