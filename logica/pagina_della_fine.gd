class_name PaginaDellaFine
extends RefCounted
## La pagina della fine della run (da R-COS-2014): che cosa dice, in che ordine e con quali bottoni, dal riepilogo del
## reset. Solo testi e numeri, senza nodi e senza schermo (R-GEN-327): la disegna gioco/vista/fine_della_run.gd, e le
## prove la leggono senza finestra.
##
## Il "contenuto" e un dizionario di testi, numeri semplici ed elenchi: cosi entra nel salvataggio, e riaprendo l'app
## la pagina torna com'era (R-COS-2043). I numeri grandi sono gia scritti come si leggono a schermo.

const R := preload("res://logica/regole_capitolo_1.gd")

## La frase della prima massiccia che muore rossa (R-COS-2110, R-COS-2111).
const FRASE_DELLA_MORTE_ROSSA := "Il gas ha ormai abbastanza metalli: la stella muore rossa."
## Quante caselle ha la fila "che cosa e uscito", con quella che apre Tutta la run (R-COS-2420).
const COSE_NELLA_FILA := 4
## Le stelle del disegno del capitolo 2 (R-COS-2041), dalla piu grande.
const STELLE_DEL_CAPITOLO_2 := [Classi.MOLTO_MASSICCIA, Classi.INTERMEDIA, Classi.NUBE_TROPPO_PICCOLA]
## La frase della pagina di ogni capitolo che si apre (R-COS-2041).
const FRASI_DEI_CAPITOLI := {
	2: "Da adesso scegli la massa di ogni stella. La massa decide come finisce, e che cosa lascia.",
	3: "Le tue stelle non sono più sole. Il compagno si sceglie con la stella, il Banco sta sotto di lei.",
	4: "Ogni stella che muore costruisce la galassia. La sua massa decide quale parte.",
	5: "Attorno a ogni stella resta un disco di gas e polvere. Con il bottone Disco ne fai pianeti.",
	6: "La prossima run si gioca una volta sola: il Sole si accende, non muore, e nasce il nostro sistema.",
	7: "La nostra galassia è piena. Da adesso la massa delle stelle scorre lungo la ragnatela che le unisce tutte.",
	Finale.CAPITOLO: "Si apre Futuro: ogni run porta avanti l'orologio dell'universo, da oggi fino al buio."}
const ORDINALI := ["prima", "seconda", "terza", "quarta"]

## Che cosa vola via nell'esplosione (la tabella "Ogni fine ha il suo moto", da R-COS-2020). "" e per le pagine senza
## esplosione: la chiusura della run del Sole e la nube troppo piccola (R-COS-2044).
const DEBOLE := "debole"
const SUPERNOVA := "supernova"
const COLLASSO := "collasso"
const MAGNETOROTAZIONALE := "magnetorotazionale"
const NEBULOSA := "nebulosa"
## Come si chiama nella pagina ogni resto, e la voce d'album che ne da il disegno; della nana bianca la voce la dice il
## riepilogo, perche ce ne sono di piu tipi.
const NOME_DEL_RESTO := {"stella di neutroni": "Stella di neutroni", "magnetar": "Magnetar", "buco nero": "Buco nero",
	"nana bianca": "Nana bianca"}


## Il reset e gia avvenuto (R-COS-2043): la pagina si scrive nella partita, cosi il salvataggio la tiene. "stella" e
## lo stato del disegno di prima del reset (stato_della_stella).
static func dopo_il_reset(p: Partita, r: Dictionary, stella: Dictionary) -> Dictionary:
	var c := dalla_run_del_sole(p, r) if r.get("run_del_sole", false) else dal_reset(p, r)
	c["stella"] = stella
	# I nodi del tronco che aspettano: la pagina cambia il suo testo quando sono presi, anche dall'albero.
	if not p.tronco_da_prendere().is_empty():
		c["tronco"] = p.tronco_da_prendere()
	if not p.morte_rossa_detta and muore_rossa(stella):
		c["frasi"] = c["frasi"] + [FRASE_DELLA_MORTE_ROSSA]
	p.fine_della_run = c
	return c


## Vero se quella che muore (stato_della_stella) e una stella massiccia rossa.
static func muore_rossa(stella: Dictionary) -> bool:
	var superficie: Dictionary = stella.get("superficie", {})
	return superficie.get("classe", "") == Classi.MASSICCIA and superficie.get("fase") == StellaCheInvecchia.Fase.FINE


## La vista lo dice quando le frasi di quella pagina si vedono: da li la frase della morte rossa e detta, e non
## torna. Una pagina che il giocatore non ha visto, sostituita da un reset fatto da solo, la lascia a quella dopo.
static func frasi_viste(p: Partita, frasi: Array) -> void:
	if FRASE_DELLA_MORTE_ROSSA in frasi:
		p.morte_rossa_detta = true


## Vero se i nodi del tronco che la pagina aspettava sono stati presi altrove: allora il testo dice che cosa fanno
## (R-COS-2421).
static func tronco_preso(p: Partita, c: Dictionary) -> bool:
	if not c.has("tronco") or not p.tronco_da_prendere().is_empty():
		return false
	c["frasi"] = frasi_del_tronco_preso(c["tronco"])
	c.erase("tronco")
	return true


## La pagina da mostrare adesso, o vuota: c'e finche il giocatore non ha cominciato la run nuova. Un tap, o l'innesco
## da solo dell'offline, chiude il momento "al reset" (R-COS-757).
static func da_mostrare(p: Partita) -> Dictionary:
	return p.fine_della_run if p.al_reset else {}


## La pagina com'e nel salvataggio, nella forma che il disegno legge: il JSON porta la fase come numero con la
## virgola, e una pagina scritta prima che la stella invecchiasse dice il colore con una parola sola.
static func aggiornata(c: Dictionary) -> Dictionary:
	if c.is_empty():
		return c
	# Una pagina scritta prima dei disegni ha le righe del capitolo e non la frase (R-COS-2041).
	var capitolo: Dictionary = c.get("capitolo", {})
	if capitolo.has("righe"):
		if capitolo.get("frase", "") == "":
			capitolo["frase"] = FRASI_DEI_CAPITOLI[int(capitolo["numero"])]
			c["tutta"] = c.get("tutta", []) + capitolo["righe"].map(func(riga): return {"tipo": "testo", "testo": riga})
		capitolo.erase("righe")
	c["fila"] = con_l_ultima_casella(c.get("fila", []), not c.get("tutta", []).is_empty())
	var stella: Dictionary = c.get("stella", {})
	if stella.is_empty():
		return c
	var superficie: Variant = stella["superficie"]
	if superficie is String:
		var classi := {"azzurra": Classi.MOLTO_MASSICCIA, "senza_metalli": Classi.PRIME_STELLE}
		superficie = {"classe": classi.get(superficie, Classi.INTERMEDIA), "fase": StellaCheInvecchia.Fase.GIGANTE,
			"verso_la_gigante": 0.0}
		stella["superficie"] = superficie
	superficie["fase"] = int(superficie["fase"])
	return c


## Lo stato del disegno della stella, ridotto a cio che il disegno usa (StellaSolida.mostra), prima che il reset lo
## azzeri. Senza gas: nella fine il disco del gas non c'e.
static func stato_della_stella(p: Partita) -> Dictionary:
	var s := StratiDellaRun.stato_del_disegno(p)
	var strati := []
	for riga in s["strati"]:
		strati.append({"acceso": bool(riga["acceso"])})
	return {"strati": strati, "cuore": float(s["cuore"]), "pieno": bool(s["pieno"]), "superficie": s["superficie"], "spessori": s["spessori"],
		"gas": false,
		# Con il compagno o il disco la stella nella Run e piu piccola (R-COS-1985).
		"compagno": p.quota_del_compagno() > 0.0, "disco": p.disco.attivo}


# ---------- il reset di una stella ----------

static func dal_reset(p: Partita, r: Dictionary) -> Dictionary:
	var capitolo := int(r.get("capitolo_nuovo", 0))
	var righe := righe_dei_capitoli_successivi(r, p)
	var c := {
		"tipo": "reset",
		"fine": tipo_della_fine(r),
		"titolo": String(r["nome"]),
		"sotto": _sotto(r),
		"guadagno": "+" + r["metallicita_guadagnata"].testo(),
		"resto": _resto(p, r),
		"frasi": _frasi(r),
		"fila": _fila(p, r),
		"achievement": _achievement_della_pagina(r),
		"strada": strada(p, r["totale_dopo"]),
		# Una riga sola, quella del capitolo piu recente (R-COS-2034); le altre stanno in Tutta la run.
		"riga": "" if righe.is_empty() else righe[0],
		"capitolo": _capitolo(capitolo, p),
		"tutta": _tutta_la_run(p, r, righe.slice(1)),
	}
	return c


## Quale moto ha l'esplosione (da R-COS-2020), dal riepilogo.
static func tipo_della_fine(r: Dictionary) -> String:
	if r.get("classe", "") == Classi.PRIME_STELLE:
		# La quarta delle prime stelle esplode davvero e si chiama Supernova.
		return DEBOLE if r["nome"] == Classi.profilo(Classi.PRIME_STELLE)["nome_del_reset"] else SUPERNOVA
	if r.has("nana_bianca"):
		return NEBULOSA
	if r.has("elementi_della_magnetorotazionale"):
		return MAGNETOROTAZIONALE
	if r["nome"] == "Collasso diretto":
		return COLLASSO
	return SUPERNOVA


static func _sotto(r: Dictionary) -> String:
	if r.get("prima_stella", 0) > 0:
		return "La %s delle prime stelle" % ORDINALI[int(r["prima_stella"]) - 1]
	return String(Classi.profilo(r["classe"])["nome"])


## Che cosa resta al centro e il suo nome (R-COS-2374). "tipo" dice che cosa e, "voce" di quale voce d'album e il disegno,
## "nel_cielo" se il resto si e guadagnato (R-COS-1651). "frase" c'e solo quando non resta niente.
static func _resto(p: Partita, r: Dictionary) -> Dictionary:
	var fine := tipo_della_fine(r)
	if r.get("classe", "") == Classi.PRIME_STELLE and fine != DEBOLE:
		return {"tipo": "", "voce": "", "nome": "", "nel_cielo": false, "frase": "La stella è esplosa tutta, ferro compreso."}
	var tipo: String = "buco nero" if fine in [DEBOLE, COLLASSO] else Classi.profilo(r["classe"])["resto"]
	if fine == MAGNETOROTAZIONALE:
		tipo = "magnetar"
	var lasciato := fine != DEBOLE and _lasciato(p, Classi.profilo(r["classe"])["resto"] if tipo == "magnetar" else tipo)
	var voce := String(r.get("nana_bianca", voce_del_resto(tipo)))
	return {"tipo": tipo, "voce": voce,
		"nome": Nomi.voce(voce) if tipo == "nana bianca" and lasciato else NOME_DEL_RESTO[tipo],
		"nel_cielo": lasciato, "frase": ""}


## La voce d'album che da il disegno di un resto.
static func voce_del_resto(tipo: String) -> String:
	return "Magnetar" if tipo == "magnetar" else Classi.voce_del_resto(tipo)


static func _lasciato(p: Partita, resto: String) -> bool:
	return AlberoDegliElementi.resto_lasciato(p.albero, resto)


## Le due frasi sotto l'esplosione, per le prime stelle (R-COS-2030). La storia intera sta in Tutta la run.
static func _frasi(r: Dictionary) -> Array:
	var stadio := int(r.get("prima_stella", 0))
	if stadio <= 0:
		return []
	return TestiDellAlbero.RIQUADRI_DELLE_PRIME_STELLE[stadio - 1]["frasi"].map(func(f): return Nomi.nel_testo(f))


## La fila "che cosa e uscito" (R-COS-2031, R-COS-2420): prima gli elementi nuovi, poi i processi, poi le voci nuove,
## poi le copie. L'ultima casella apre Tutta la run.
static func _fila(p: Partita, r: Dictionary) -> Array:
	var cose := []
	var nuovi: Array = (r.get("elementi_nuovi", []) as Array).duplicate()
	nuovi.sort_custom(func(a, b): return Nomi.protoni(a) < Nomi.protoni(b))
	for e in nuovi:
		cose.append({"tipo": "elemento", "chiave": String(e), "nome": Nomi.numero(e), "sotto": "nuovo elemento"})
	for processo in r.get("processi_completati", []):
		cose.append({"tipo": "processo", "chiave": String(processo),
			"nome": Nomi.nodo(EffettiDegliElementi.nome_del_processo(processo)), "sotto": "completo"})
	cose.append_array(_voci(p, r.get("voci", [])))
	return con_l_ultima_casella(cose, true)


## L'ultima casella della fila e la sola strada per Tutta la run (R-COS-2420): dice quante cose mancano, o "dettagli" se
## la fila le ha gia tutte. Senza niente da aprire non c'e. Una fila che l'ha gia resta com'e.
static func con_l_ultima_casella(cose: Array, da_aprire: bool) -> Array:
	if not da_aprire or cose.any(func(cosa): return cosa["tipo"] == "altre"):
		return cose
	var mancano := maxi(cose.size() - (COSE_NELLA_FILA - 1), 0)
	var nome := "dettagli" if mancano == 0 else "un'altra" if mancano == 1 else "altre %d" % mancano
	return cose.slice(0, COSE_NELLA_FILA - 1) + [{"tipo": "altre", "chiave": "", "nome": nome, "sotto": ""}]


## Le voci degli album arrivate con il reset, una volta ciascuna: prima quelle nuove, poi le copie. Nuova se le copie
## nell'album sono tutte di adesso.
static func _voci(p: Partita, arrivate: Array) -> Array:
	var quante := {}
	for v in arrivate:
		var nome := String(v).trim_suffix(" (dai venti)")
		quante[nome] = quante.get(nome, 0) + 1
	var nuove := []
	var copie := []
	for nome in quante:
		var ora := p.album.copie_di(nome)
		if ora <= quante[nome]:
			nuove.append({"tipo": "voce", "chiave": nome, "nome": Nomi.voce(nome), "sotto": "nell'album"})
		else:
			copie.append({"tipo": "copia", "chiave": nome, "nome": Nomi.voce(nome), "sotto": "×%d nell'album" % ora})
	return nuove + copie


## La riga dell'achievement (R-COS-2032): il primo, con il contorno; il premio si dice qui solo se e metallicita.
static func _achievement_della_pagina(r: Dictionary) -> Dictionary:
	var arrivati: Array = r.get("achievement", [])
	if arrivati.is_empty():
		return {}
	var a: Dictionary = arrivati[0]
	return {"nome": Nomi.achievement(a["nome"]),
		"premio": premio_dell_achievement(a) if a.has("metallicita") else "",
		"contorno": _contorno(a), "altri": arrivati.size() - 1}


static func _contorno(a: Dictionary) -> String:
	return Nomi.nel_testo(String(TestiDegliAlbum.CONTORNI_DEGLI_ACHIEVEMENT.get(a["nome"], "")))


## Il premio di un achievement in parole (R-COS-548, R-COS-770).
static func premio_dell_achievement(a: Dictionary) -> String:
	if a.has("metallicita"):
		return "+%s di metallicità spendibile" % a["metallicita"].testo()
	if a.has("evento"):
		# Gli achievement dei tocchi sugli eventi: il bonus per sempre (R-GEN-549).
		return "+%d%% %s, dalla run dopo e per sempre" % [roundi(BonusDegliEventi.VALORE * 100.0),
			BonusDegliEventi.a_che_cosa(BonusDegliEventi.cosa_della_voce(a["evento"]))]
	if a.has("copie"):
		return "una copia in più di " + "; ".join(a["copie"].map(func(v): return Nomi.voce(v)))
	if a.has("album"):
		# Un album al 100% (R-COS-1084): il premio e cosmetico e non e ancora deciso (scelta di design della 9b-16).
		return "tutte le voci dell'album %s. Il suo premio arriva nel gioco più avanti" % a["album"]
	# Un gruppo di risorse (R-COS-2306).
	return "+%d%% alla %s, per sempre" % [roundi(Achievement.BONUS_DEL_GRUPPO * 100.0),
		Nomi.generatore_breve(int(a.get("generatore", 2)))]


## Le righe dei capitoli dal 4 in poi (R-COS-2034), dalla piu recente: orologio, ragnatela, decadimento, disco,
## galassia, censimento.
static func righe_dei_capitoli_successivi(r: Dictionary, p: Partita) -> Array:
	var righe := []
	if r.has("finale") and not r["finale"].get("si_apre", false):
		var orologio := riga_dell_orologio(r["finale"])
		if orologio != "":
			righe.append(orologio)
	if r.has("ragnatela"):
		righe.append(riga_della_ragnatela(r["ragnatela"]))
	if r.has("decadimento"):
		righe.append("Il Sistema Solare ha %s. Dal decadimento, nella Tavola: %s." % [
			eta_in_parole(float(r["eta_della_pagina"])), elementi_in_fila(r["decadimento"])])
	if r.has("disco"):
		var disco: Dictionary = r["disco"]
		var nati: Array = r.get("pianeti", [])
		righe.append("Il disco: nuclei di %s e %s masse terrestri. %s" % [_massa(disco["massa_calda"]),
			_massa(disco["massa_fredda"]), ("Pianeti nati: " + ", ".join(nati.map(func(v): return Nomi.voce(v))) + ".")
			if not nati.is_empty() else "Nessun pianeta: un nucleo nasce pianeta al suo primo gradino."])
	if not r.get("galassia", {}).is_empty():
		righe.append(riga_della_galassia(r["galassia"]))
	# Dal capitolo 4: dove e andata la stella nel censimento galattico (R-COS-1312).
	if p.capitolo() >= 4 and not r.get("censimento", {}).is_empty():
		var c: Dictionary = r["censimento"]
		righe.append("Censimento galattico: %s masse solari %s %s, da %s a %s." % [_decimale(c["massa"]),
			"alla parte" if c["parte"] == "ammassi_e_alone" else "al", Censimento.PARTI[c["parte"]]["nome"],
			_decimale(c["prima"]), _decimale(c["dopo"])])
	return righe


## La pagina del capitolo che si apre (R-COS-2041), o vuota.
static func _capitolo(n: int, p: Partita) -> Dictionary:
	if n == 0:
		return {}
	var finale := n == Finale.CAPITOLO
	return {"numero": n,
		# Nel disegno del capitolo 2 la stella non ancora comprata e spenta (R-COS-2463).
		"stelle": STELLE_DEL_CAPITOLO_2.filter(p.classe_aperta) if n == 2 else [],
		"sopra": "Si apre il finale" if finale else "Si apre il capitolo %d" % n,
		"nome": Classi.NOMI_DEI_CAPITOLI[n],
		# Una frase; il resto lo dice il disegno (scene_dei_capitoli.gd), e le righe stanno in Tutta la run.
		"frase": FRASI_DEI_CAPITOLI[n]}


## Il foglio Tutta la run (R-COS-2419, R-COS-2029, R-COS-2035, R-COS-2036): tutto cio che il riepilogo di prima diceva
## e la pagina non mostra. Una lista di blocchi, ognuno con il suo "tipo".
static func _tutta_la_run(p: Partita, r: Dictionary, altre_righe: Array) -> Array:
	var fine_vita: String = r["elemento_della_fine"]
	var righe := [["Run", str(int(r["numero_run"]))],
		["Vita della stella", durata(r["minuti"])],
		["%s prodotto" % Nomi.numero(fine_vita), r["prodotto_della_fine"].testo()]]
	if r.has("crescita_del_nucleo"):
		righe.append(["Nucleo cresciuto", "%s%%" % _decimale(r["crescita_del_nucleo"] * 100.0)])
	righe.append(["Metallicità guadagnata", "+" + r["metallicita_guadagnata"].testo()])
	if r["metallicita_dei_venti"] > 0.0:
		righe.append(["di cui dai venti", str(int(r["metallicita_dei_venti"]))])
	# I metalli trattenuti dell'album Galassia (R-COS-585, R-COS-1312).
	if r.get("metalli_trattenuti", 1.0) > 1.0:
		righe.append(["Metalli trattenuti", "×" + _decimale(r["metalli_trattenuti"])])
	righe.append(["Metallicità totale", "%s → %s" % [r["totale_prima"].testo(), r["totale_dopo"].testo()]])
	righe.append(["Da spendere", "%s → %s" % [r["spendibile_prima"].testo(), r["spendibile_dopo"].testo()]])
	var blocchi := [{"tipo": "righe", "righe": righe}]
	var testo := func(frase: String): blocchi.append({"tipo": "testo", "testo": frase})

	var stadio := int(r.get("prima_stella", 0))
	if stadio > 0:
		var t: Dictionary = TestiDellAlbero.RIQUADRI_DELLE_PRIME_STELLE[stadio - 1]
		blocchi.append({"tipo": "titolo", "testo": t["titolo"]})
		testo.call(Nomi.nel_testo(t["testo"]))
	for riga in righe_del_capitolo(int(r.get("capitolo_nuovo", 0)), p):
		testo.call(riga)
	for riga in altre_righe:
		testo.call(riga)
	# La run dopo e la run del Sole (R-COS-2285): la stella non si sceglie.
	if r.get("prossima_run_del_sole", false):
		testo.call("La prossima run è la run del Sole: si gioca una volta sola, con la stella di massa intermedia.")
	# Il compagno della run e le sue novae (R-COS-563, R-COS-564).
	if r.get("compagno", "") != "":
		testo.call(frase_del_compagno(r))
	# La ricetta del banco della run, e il pacchetto della Ia che entra con il reset (R-COS-934).
	if r.get("ricetta", "") != "":
		var del_banco := "Al banco in questa run: %s." % Nomi.voce(r["ricetta"])
		if r.get("pacchetto_della_ia", 0) > 0:
			del_banco += " Il suo pacchetto entra ora: metallicità +%d." % r["pacchetto_della_ia"]
		testo.call(del_banco)
	# Il bonus delle Fusioni con una galassia nana preso con questa run (R-COS-2308).
	if r.get("bonus_delle_fusioni", 0.0) > 0.0:
		# Il Sole non ha generatori: il bonus conta nelle run di stella dopo (R-COS-2305).
		testo.call("Le Fusioni con una galassia nana: %sla stella produce il %s%% in più, per sempre." % [
			"dopo la run del Sole " if r.get("prossima_run_del_sole", false) else "",
			_decimale(r["bonus_delle_fusioni"] * 100.0).trim_suffix(",0")])
	# La nebulosa planetaria: la nana bianca che resta e la cattura lenta della run.
	if r.has("nana_bianca"):
		testo.call("Resta: %s." % Nomi.voce(r["nana_bianca"]))
		if not r["cattura_lenta"].is_empty():
			blocchi.append(_tabella("La cattura lenta ha dato:", "Quantità", r["cattura_lenta"]))
	# La Supernova magnetorotazionale (R-COS-264, R-COS-568).
	if r.has("elementi_della_magnetorotazionale"):
		testo.call(frase_della_magnetorotazionale(r["elementi_della_magnetorotazionale"]))
	if not r["elementi_dell_esplosione"].is_empty():
		blocchi.append(_tabella("Arriva con la nebulosa:" if r.has("nana_bianca") else "Arrivano con l'esplosione:",
			"Quantità", r["elementi_dell_esplosione"]))
	# Cio che le righe della tavola hanno dato in piu (R-COS-771).
	if not r.get("dalle_righe", {}).is_empty():
		blocchi.append(_tabella("In più dalle righe della tavola:", "In più", r["dalle_righe"]))
	# La fila della pagina ne tiene tre: qui ci sono tutti (R-COS-2420).
	var nuovi: Array = (r.get("elementi_nuovi", []) as Array).duplicate()
	if not nuovi.is_empty():
		nuovi.sort_custom(func(a, b): return Nomi.protoni(a) < Nomi.protoni(b))
		testo.call("Elementi nuovi: " + ", ".join(nuovi.map(func(e): return Nomi.numero(e))) + ".")
	var completati: Array = r.get("processi_completati", [])
	if not completati.is_empty():
		testo.call("Processi completati: " + "; ".join(completati.map(func(c):
			return Nomi.nodo(EffettiDegliElementi.nome_del_processo(c)))) + ".")
	var voci: Array = r.get("voci", [])
	if not voci.is_empty():
		# Le voci si separano con il punto e virgola: nei nomi degli isotopi c'e gia la virgola ("6, massa 12").
		testo.call("Negli album: " + "; ".join(voci.map(func(v): return Nomi.voce(v))) + ".")
	for a in r.get("achievement", []):
		blocchi.append({"tipo": "achievement", "testo": "Achievement · %s: %s." % [Nomi.achievement(a["nome"]),
			premio_dell_achievement(a)], "contorno": _contorno(a)})
	return blocchi


static func _tabella(titolo: String, testa: String, elementi: Dictionary) -> Dictionary:
	var righe := []
	for e in R.elementi_in_ordine():
		if elementi.has(e):
			righe.append([String(e), elementi[e].testo()])
	return {"tipo": "tabella", "testo": titolo, "testa": testa, "righe": righe}


# ---------- le pagine senza esplosione (R-COS-2044) ----------

## La chiusura della run del Sole (R-COS-612): la durata, i corpi nati, la galassia, la Vita e la strada.
static func dalla_run_del_sole(p: Partita, r: Dictionary) -> Dictionary:
	var righe := [["Run", str(int(r["numero_run"]))], ["Durata", durata(r["minuti"])]]
	if r["completata"]:
		righe.append(["Completata dopo", durata(r["minuti_al_completamento"])])
	var tutta := [{"tipo": "righe", "righe": righe}]
	var testo := func(frase: String): tutta.append({"tipo": "testo", "testo": frase})
	if not r.get("corpi", []).is_empty():
		testo.call("Negli album: " + "; ".join(r["corpi"].map(func(v): return Nomi.voce(v))) + ".")
	if not r.get("galassia", {}).is_empty():
		testo.call(riga_della_galassia(r["galassia"]))
	# Le catene di decadimento alla chiusura, e la pagina fissa se la run e andata avanti dopo il completamento.
	if not r.get("catene", {}).is_empty():
		testo.call("Le catene di uranio e torio, e il potassio: nella Tavola %s." % elementi_in_fila(r["catene"]))
	if not r.get("decadimento", {}).is_empty():
		testo.call("Dopo il completamento il Sistema Solare ha %s. Dal decadimento, nella Tavola: %s." % [
			eta_in_parole(float(r["eta_della_pagina"])), elementi_in_fila(r["decadimento"])])
	var frasi := ["Il Sistema Solare è nato: resta così, e non si azzera più.", "La chiusura non dà metallicità."]
	var vita := ""
	if r.get("vita", false):
		vita = "Il Sistema Solare e gli elementi della biologia ci sono: qui si aprirebbe la Vita, il mondo dopo il Cosmo. Nel gioco arriva più avanti."
	return {"tipo": "sole", "fine": "", "titolo": "Run del Sole", "sotto": "Il Sistema Solare", "guadagno": "",
		"resto": {"tipo": "", "nel_cielo": false, "frase": ""}, "disegno": "Sole", "frasi": frasi,
		"fila": con_l_ultima_casella(_voci(p, r.get("corpi", [])), true), "achievement": {},
		"strada": strada(p, r["totale_dopo"]), "riga": vita, "capitolo": {}, "tutta": tutta}


## La nube troppo piccola che si spegne (R-COS-224): che cosa e successo e che cosa e arrivato. Non e un reset, e non
## si salva: chiusa l'app si e gia alla scelta.
static func dalla_nube(p: Partita) -> Dictionary:
	var copie := p.album.copie_di("Nana bruna")
	return {"tipo": "nube", "fine": "", "titolo": Classi.NUBE["nome"], "sotto": "", "guadagno": "",
		"resto": {"tipo": "", "nel_cielo": false, "frase": ""}, "disegno": "Nana bruna",
		"frasi": [Nomi.nel_testo("Il Deuterio ha brillato per un attimo, ma la nube è troppo piccola: la fusione dell'idrogeno non è partita."), "Niente reset e niente metallicità."],
		"fila": [{"tipo": "voce" if copie <= 1 else "copia", "chiave": "Nana bruna", "nome": Nomi.voce("Nana bruna"),
			"sotto": "nell'album" if copie <= 1 else "×%d nell'album" % copie}],
		"achievement": {}, "strada": {}, "riga": "", "capitolo": {}, "tutta": [], "stella": {}}


# ---------- i bottoni ----------

## I bottoni della pagina, adesso (R-COS-2421, R-COS-2422): cambiano quando il giocatore prende il tronco o compra.
## Ognuno: {"azione", "testo", "sotto", "veste" ("arancio", "avorio" o "blu"), "pallino"}.
static func bottoni(p: Partita, c: Dictionary) -> Array:
	if c.get("tipo", "") == "nube":
		return [_bottone("nuova", "Scegli la stella", "avorio")]
	var tronco := p.tronco_da_prendere()
	# Con un nodo del tronco da prendere il bottone principale e uno solo (R-COS-2421): la stella nuova aspetta il tronco
	# (R-COS-1768). Se la metallicita non bastasse, i bottoni restano quelli di sempre, e il primo tap della run nuova
	# prende il tronco (R-COS-1769): cosi la partita non resta ferma.
	if not tronco.is_empty() and p.puo_prendere_il_tronco():
		return [_bottone("albero", "Guarda l'albero", "blu"),
			_bottone("tronco", _nome_del_bottone_del_tronco(tronco), "arancio",
				"costa %s, ne hai %s" % [str(p.costo_del_tronco()), p.metallicita_spendibile.testo()])]
	var comprabile := qualcosa_da_comprare(p)
	var albero := _bottone("albero", "Spendi nell'albero", "avorio" if comprabile else "blu",
		"hai %s di metallicità" % p.metallicita_spendibile.testo())
	var nuova := _bottone("nuova", "Run del Sole" if p.e_la_run_del_sole else "Nuova stella",
		"blu" if comprabile else "avorio")
	# I posti sono fissi, l'albero a sinistra e la stella nuova a destra: il principale lo dice il colore.
	var bottoni_ := [albero, nuova]
	# Dal capitolo 3 il banco sta accanto a Nuova stella: una ricetta fatta qui e della run nuova (R-COS-934).
	if Banco.aperto(p):
		var banco := _bottone("banco", "Banco", "blu")
		banco["pallino"] = p.banco.una_si_puo_fare(p)
		bottoni_.insert(1, banco)
	return bottoni_


static func _bottone(azione: String, testo: String, veste: String, sotto: String = "") -> Dictionary:
	return {"azione": azione, "testo": testo, "sotto": sotto, "veste": veste, "pallino": false}


static func _nome_del_bottone_del_tronco(ids: Array) -> String:
	var stadio := AlberoDegliElementi.APERTI_DALLE_PRIME_STELLE.find(ids)
	if stadio >= 0:
		return Nomi.nel_testo(TestiDellAlbero.RIQUADRI_DELLE_PRIME_STELLE[stadio]["bottone"])
	return "Prendi " + " e ".join(ids.map(func(id): return Nomi.nel_testo(TestiDellAlbero.CON_L_ARTICOLO.get(id, id))))


static func qualcosa_da_comprare(p: Partita) -> bool:
	for n in Albero.NODI_DELL_ALBERO:
		if p.puo_comprare_nodo(n["id"]):
			return true
	return false


## Il testo dopo il tocco sul tronco (R-COS-1844): la spunta e il ruolo vero degli elementi presi (R-COS-1712).
static func frasi_del_tronco_preso(presi: Array) -> Array:
	if presi.is_empty():
		return []
	var nomi := presi.map(func(id): return Nomi.nel_testo(TestiDellAlbero.CON_L_ARTICOLO.get(id, id)))
	var ruoli := []
	for id in presi:
		var ruolo := TestiDellAlbero.ruolo(id)
		if ruolo != "":
			ruoli.append(Nomi.nel_testo(ruolo))
	var titolo := "✓ Preso: %s." % " e ".join(nomi)
	return [titolo] if ruoli.is_empty() else [titolo, " ".join(ruoli)]


# ---------- la strada verso il capitolo dopo (R-COS-738, R-COS-2033) ----------

## La strada verso il capitolo dopo quello aperto, per la riga della pagina: la frase intera (che il tocco mostra), una
## barra se manca un numero ({"ora", "serve"}) o un posto per ogni cosa se mancano delle cose (vero se c'e gia).
static func strada(p: Partita, totale: NumeroGrande) -> Dictionary:
	var t := totale.a_float()
	var s := {"titolo": "", "frase": frase_della_strada(p, totale), "ora": 0.0, "serve": 0.0, "posti": []}
	if p.aperto_il_capitolo(7):
		s["titolo"] = "Finale"
		if not p.finale.grande_freddo and not p.finale.aperto and not p.ragnatela.laniakea:
			for i in Ragnatela.FILAMENTI.size():
				s["posti"].append(i < p.ragnatela.filamenti_accesi.size())
		return s
	var capitolo := p.capitolo()
	s["titolo"] = "Al capitolo %d" % (capitolo + 1)
	if capitolo >= 6:
		if not p.sole_fatto:
			s["posti"] = [false]
		else:
			_barra(s, Capitolo7.totale_del_censimento(p), Capitolo7.SOGLIA_DEL_CENSIMENTO)
	elif capitolo >= 5:
		var voci := Capitolo6.voci_comuni_dei_pianeti(p.album)
		for i in Capitolo6.VOCI_PER_IL_CAPITOLO_6:
			s["posti"].append(i < voci)
		for e in ["uranio", "torio"]:
			s["posti"].append(not p.elementi_totali.get(e, NumeroGrande.zero()).e_zero())
	elif capitolo >= 4:
		_barra(s, t, Capitolo4.SOGLIA_POLVERE)
	elif capitolo >= 3:
		if p.banco.kilonove_totali <= 0:
			s["posti"] = [false]
		else:
			_barra(s, t, Classi.SOGLIA_DEL_CAPITOLO_4)
	elif capitolo >= 2:
		var mancano := Classi.resti_che_mancano(p.album).size()
		if mancano > 0:
			# I tre resti del capitolo 3 (R-COS-254).
			for i in 3:
				s["posti"].append(i < 3 - mancano)
		elif Classi.metallicita_che_manca(Classi.SOGLIA_DEL_CAPITOLO_3, t) > 0:
			_barra(s, t, Classi.SOGLIA_DEL_CAPITOLO_3)
	else:
		_barra(s, t, Classi.SOGLIA_DEL_CAPITOLO_2)
	return s


static func _barra(s: Dictionary, ora: float, serve: float) -> void:
	s["ora"] = minf(ora, serve)
	s["serve"] = serve


## La strada verso il capitolo dopo quello aperto, in una frase (R-COS-738): nel capitolo 1 la soglia del capitolo 2;
## nel 2 i tre resti nell'album e la soglia del capitolo 3 (R-COS-254, R-COS-930); nel 3 la prima kilonova e la soglia
## del capitolo 4 (R-COS-238, R-COS-570).
static func frase_della_strada(p: Partita, totale: NumeroGrande) -> String:
	var t := totale.a_float()
	# Dal capitolo 7 la strada verso il finale: tutti i filamenti accesi danno Laniakea (R-COS-242); dopo il Grande
	# Freddo l'orologio resta fermo (R-COS-488).
	if p.aperto_il_capitolo(7):
		var r := p.ragnatela
		if p.finale.grande_freddo:
			return "Il finale: l'orologio è fermo all'era oscura, dopo il Grande Freddo. Il Cosmo resta giocabile, e niente si è perso."
		if p.finale.aperto:
			return "Il finale: l'orologio è alla decade %d. Il Grande Freddo arriva quando esce dalla decade 100." % p.finale.decade
		if r.laniakea:
			return "Il finale, l'orologio delle decadi cosmiche: si apre al prossimo reset."
		return "Finale: con tutti i cinque filamenti accesi arriva Laniakea, il nostro bacino. Ne sono accesi %d." % r.filamenti_accesi.size()
	# Dal capitolo 6 la strada verso il capitolo 7 (R-COS-241, R-COS-303): la run del Sole completata e il censimento
	# galattico alla soglia.
	if p.capitolo() >= 6:
		var sole := "la run del Sole è fatta" if p.sole_fatto else "prima la run del Sole"
		return "Capitolo 7, Oltre la galassia: %s, e il censimento galattico a %s masse solari; ne ha %s." % [sole,
			NumeroGrande.da(Capitolo7.SOGLIA_DEL_CENSIMENTO).testo(), NumeroGrande.da(Capitolo7.totale_del_censimento(p)).testo()]
	# Dal capitolo 5 la strada verso il capitolo 6 (R-COS-284): 5 delle 7 voci comuni dell'album Pianeti, e uranio e
	# torio nella Tavola.
	if p.capitolo() >= 5:
		return "Capitolo 6, Sistema Solare e Terra: %d delle %d voci comuni dell'album Pianeti (ne hai %d), e %s e %s nella Tavola." % [
			Capitolo6.VOCI_PER_IL_CAPITOLO_6, Capitolo6.VOCI_COMUNI_DEI_PIANETI.size(),
			Capitolo6.voci_comuni_dei_pianeti(p.album), Nomi.elemento("uranio"), Nomi.elemento("torio")]
	# Dal capitolo 4 la soglia del capitolo 5, la Polvere (R-COS-1311).
	if p.capitolo() >= 4:
		var alla_polvere := Classi.metallicita_che_manca(Capitolo4.SOGLIA_POLVERE, t)
		var mancano_alla_polvere := ", ne mancano %d" % alla_polvere if alla_polvere > 0 else ""
		return "Capitolo 5, Sistemi planetari: alla metallicità totale %d%s." % [
			int(Capitolo4.SOGLIA_POLVERE), mancano_alla_polvere]
	if p.capitolo() >= 3:
		var kilonova := "la prima kilonova è fatta" if p.banco.kilonove_totali > 0 else "con la prima kilonova, al banco"
		return "Capitolo 4, Generazioni e galassia: %s, e alla metallicità totale %d." % [
			kilonova, int(Classi.SOGLIA_DEL_CAPITOLO_4)]
	if p.capitolo() < 2:
		# Con l'albero degli elementi il capitolo 2 si apre con il nodo della prima stella comprata (R-COS-2456).
		return "Capitolo 2, Destini stellari: con %s o %s nell'albero, dalla metallicità totale %d." % [
			Nomi.nodo("Stella di massa intermedia"), Nomi.nodo("Stella molto massiccia"), int(Classi.SOGLIA_DEL_CAPITOLO_2)]
	var mancano: Array = Classi.resti_che_mancano(p.album).map(func(v): return Nomi.voce(v))
	var parti := []
	if not mancano.is_empty():
		parti.append("nell'album mancano " + ", ".join(mancano))
	var al_capitolo_3 := Classi.metallicita_che_manca(Classi.SOGLIA_DEL_CAPITOLO_3, t)
	if al_capitolo_3 > 0:
		parti.append("alla metallicità totale %d ne mancano %d" % [int(Classi.SOGLIA_DEL_CAPITOLO_3), al_capitolo_3])
	if parti.is_empty():
		return "Capitolo 3, Coppie ed esplosioni: la strada è fatta, si apre al prossimo reset."
	return "Capitolo 3, Coppie ed esplosioni: " + "; ".join(parti) + "."


# ---------- le righe dei capitoli che si aprono (R-COS-744) ----------

## Che cosa porta il capitolo "n", riga per riga: stanno in Tutta la run, e dal 3 anche nell'annuncio
## dell'albero. Le stelle del capitolo 2 si comprano una per una: "p" serve a dire solo quelle comprate.
static func righe_del_capitolo(n: int, p: Partita = null) -> Array:
	match n:
		2:
			var righe := ["A ogni nuova stella scegli la sua massa: la massa decide come finisce e che cosa lascia."]
			var stelle := {
				Classi.MOLTO_MASSICCIA: "Si apre la stella molto massiccia: uno sprint che lascia un buco nero.",
				Classi.INTERMEDIA: "Si apre la stella di massa intermedia: una run lenta che lascia una nana bianca e, con la cattura lenta di neutroni, elementi nuovi.",
				Classi.NUBE_TROPPO_PICCOLA: "Tra le stelle da scegliere c'è anche la nube troppo piccola: non si accende, e lascia una nana bruna."}
			for classe in stelle:
				if p.classe_aperta(classe):
					righe.append(stelle[classe])
			return righe
		3:
			# Il posto "compagno" e le novae (R-COS-260), il banco, la binaria a raggi X, la Supernova
			# magnetorotazionale e il Lampo gamma (R-COS-941).
			return [Nomi.nel_testo("Accanto alla stella c'è un posto per un compagno: un resto dell'album, che prende un decimo del suo idrogeno."),
				Nomi.nel_testo("Una nana bianca al posto lo brucia in novae che si ripetono, e non si consuma: ogni nova lascia litio, con una sua copia, e una voce nuova."),
				"Il compagno si sceglie in Scegli la stella, insieme alla stella.",
				"In basso a sinistra, sotto la stella, c'è il bottone Banco: due stelle di neutroni fanno una kilonova, e dalla metallicità totale %d due nane bianche fanno una supernova di tipo Ia. Una ricetta per run." % int(Banco.SOGLIA_DELLA_IA),
				"Una stella di neutroni accanto alla stella molto massiccia le prende gas: è la binaria a raggi X.",
				"Con il nodo Rotazione la stella massiccia può finire, per caso, in una supernova magnetorotazionale, che lascia una magnetar.",
				"Dopo ogni kilonova passa un lampo gamma con la sua onda gravitazionale: toccalo."]
		4:
			return ["Le stelle che muoiono costruiscono la galassia, in tre parti: il Disco lo nutre la stella massiccia, Ammassi e alone la stella di massa intermedia, il Centro la stella molto massiccia.",
				"Il censimento galattico le conta dalla prima stella: sta in cima all'album Galassia, che si apre ora, e ogni parte dà le sue voci.",
				"Alle soglie della metallicità totale arrivano le stelle povere e poi quelle ricche di metalli.",
				"Ogni strato dell'album Galassia trattiene più metalli: il reset dà più metallicità.",
				Nomi.nel_testo("A ogni reset di una stella che non è di massa intermedia, le stelle piccole della galassia fanno la loro cattura lenta: stronzio, ittrio, zirconio, bario e piombo nella Tavola."),
				"Al banco: il buco nero centrale, con tanti buchi neri della stella molto massiccia, e la fusione con una piccola galassia, che fa produrre di più la stella, per sempre.",
				"Lontano, sotto la fascia della galassia, passa a volte una piccola galassia in arrivo: toccala. Ogni tocco dà una piccola galassia in orbita, per la fusione.",
				"Nell'albero ci sono i nodi del capitolo 4."]
		5:
			return ["Quando la stella si accende resta un disco di gas e polvere: la polvere cresce con la metallicità totale.",
				"In basso a destra, sotto la stella, c'è il bottone Disco: la zona calda e la zona fredda si comprano con la polvere, e fanno crescere il nucleo di un pianeta.",
				"Il gas del disco finisce presto: i pianeti di gas crescono solo finché c'è. Attorno alla stella di massa intermedia dura di più.",
				"Al reset ogni zona dà il pianeta del gradino più alto raggiunto dal suo nucleo. L'album Pianeti si apre ora.",
				"Con un resto al posto del compagno il disco fa meno polvere, ma i suoi pianeti girano attorno a due stelle. Ora anche la pulsar e il buco nero possono stare al posto.",
				Nomi.nel_testo("Ogni strato dell'album Pianeti pesa di più ferro, ossigeno, silicio e magnesio nella Tavola."),
				"Quando il gas è finito, sul disco si accende a volte una nube di polvere: è uno scontro nel disco. Toccala. Dà polvere e un disco di polvere e ghiaccio.",
				"Nell'albero ci sono i nodi del capitolo 5."]
		6:
			return ["La prossima run è la run del Sole: una run sola, guidata, in cui nasce il nostro sistema. Il Sole si accende e non muore.",
				"Conta solo il disco: prima la polvere va alla zona fredda, che costruisce i quattro giganti, poi alla zona calda, che costruisce i pianeti di roccia.",
				"Ogni zona fa i suoi corpi in fila: quando il nucleo arriva alla massa di un corpo, il corpo nasce e il nucleo riparte.",
				"Dopo la Terra, dallo scontro con il pianeta che la precede nasce la Luna. L'album Sistema Solare si apre con il Sole.",
				"Quando il sistema è completo la run si chiude, senza metallicità, e si torna alle stelle di sempre.",
				"Nell'albero ci sono i nodi del capitolo 6: si comprano prima della run del Sole."]
		7:
			return ["La galassia è piena. Nella barra c'è la Ragnatela: la mappa della materia attorno a noi, già tracciata, debole, dai semi della luce più antica.",
				"A ogni reset scorre sulla mappa la massa che la stella porta al censimento galattico. Tocca un filamento: dal reset dopo porta metà del flusso.",
				"I nodi nutriti si accendono, poi i filamenti tra loro; i vuoti si allargano da soli. Il nodo di casa è il nostro gruppo, gli altri possono diventare ammassi.",
				"Lungo i filamenti arrivano galassie a disco: due del nodo di casa, al banco, fanno una galassia ellittica.",
				"Ogni strato dell'album Ragnatela cosmica fa pesare di più ogni stella nel censimento."]
		Finale.CAPITOLO:
			# Laniakea apre l'orologio delle decadi cosmiche (R-COS-242, R-COS-306).
			return ["Laniakea è completa. Nella barra c'è Futuro: l'orologio delle decadi cosmiche, che porta l'universo da oggi, 10¹⁰ anni, verso il futuro.",
				"L'orologio avanza al reset con i decadimenti radioattivi: ogni orologio è un isotopo sempre più lento, e legge il totale del suo elemento nella Tavola.",
				"Le run restano quelle di sempre, e sono loro a farlo avanzare. Dalla decade 11 i filamenti della Ragnatela sono fermi: i nodi già accesi continuano a cadere gli uni sugli altri."]
	return []


# ---------- le righe dei conti ----------

## Il compagno della run e le sue novae (R-COS-563, R-COS-564).
static func frase_del_compagno(r: Dictionary) -> String:
	var frase := "Il compagno, %s: " % Nomi.voce(r["compagno"])
	if r["compagno"] == Compagno.STELLA_DI_NEUTRONI:
		# La stella di neutroni non fa novae: con la molto massiccia fa la binaria a raggi X (R-COS-262).
		return frase + ("binaria a raggi X in questa run." if EsplosioniDelCapitolo3.BINARIA in r.get("voci", [])
			else "ha preso gas senza binaria: la binaria a raggi X chiede la stella molto massiccia.")
	if r["novae"] == 0:
		return frase + "nessuna nova in questa run."
	return frase + "%s in questa run, %s +%s, +%d %s." % ["una nova" if r["novae"] == 1 else "%d novae" % r["novae"],
		Nomi.numero("litio"), NumeroGrande.da(r["litio_delle_novae"]).testo(), r["novae"],
		"copia" if r["novae"] == 1 else "copie"]


## La riga dell'orologio nel riepilogo di un reset in cui e avanzato: le decadi passate e l'orologio di adesso. Vuota
## se non e passata nessuna decade.
static func riga_dell_orologio(f: Dictionary) -> String:
	var passate: Array = f.get("decadi_passate", [])
	if passate.is_empty():
		return ""
	var testo := "L'orologio delle decadi è alla decade %d: l'universo ha %s." % [int(f["decade"]), Finale.eta_della_decade(int(f["decade"]))]
	if f.get("grande_freddo", false):
		testo += " È uscito dalla decade 100: è il Grande Freddo."
	elif String(f["orologio"]) in ["protone", "buco nero"]:
		testo += " Lo misura %s." % ("il protone" if f["orologio"] == "protone" else "l'evaporazione dei buchi neri")
	else:
		testo += " Lo misura %s." % Nomi.nel_testo(String(f["orologio"]))
	return testo


## La riga della mappa nel riepilogo: quanto e scorso, su quale filamento, che cosa si e acceso. A mappa ferma (dalla
## decade 11) i filamenti non portano niente, e la riga dice solo quanto e caduto sui nodi gia accesi (R-COS-1837). Con uno
## Scontro preso dice anche quanta massa ha spinto sugli ammassi (R-COS-304).
static func riga_della_ragnatela(g: Dictionary) -> String:
	var testo := "La ragnatela: sono scorse %s masse solari" % NumeroGrande.da(float(g["flusso"])).testo()
	if g.get("mappa_ferma", false):
		testo = "La ragnatela: i filamenti sono fermi."
		var da_fuori := 0.0
		for massa in (g["massa_da_fuori"] as Dictionary).values():
			da_fuori += float(massa)
		if da_fuori > 0.0:
			testo += " Sui nodi già accesi sono cadute %s masse solari da fuori la mappa." % NumeroGrande.da(da_fuori).testo()
	else:
		if int(g["filamento"]) >= 0:
			var f: Array = Ragnatela.FILAMENTI[int(g["filamento"])]
			testo += ", metà sul filamento %s · %s" % [String(Ragnatela.NOMI_DEI_NODI[f[0]]).trim_prefix("Nodo "),
				String(Ragnatela.NOMI_DEI_NODI[f[1]]).trim_prefix("Nodo ")]
		testo += "."
	# Una fine salvata da una versione di prima non ha la spinta.
	var spinta := float(g.get("spinta_dello_scontro", 0.0))
	if spinta > 0.0:
		testo += " Lo %s ha portato %s masse solari ai nodi che brillano." % [Nomi.voce(Ragnatela.SCONTRO), NumeroGrande.da(spinta).testo()]
	var accese: Array = (g["voci"] as Array).filter(func(v): return v in [Ragnatela.GRUPPO_LOCALE, Ragnatela.FILAMENTO,
		Ragnatela.GRANDE_ATTRATTORE, Ragnatela.AMMASSO, Ragnatela.LANIAKEA])
	if not accese.is_empty():
		testo += " Nuovo sulla mappa: %s." % ", ".join(accese.map(func(v): return Nomi.voce(v)))
	return testo


## La riga della galassia (R-COS-1312), anche in quella della run del Sole: che cosa ha dato la sua cattura lenta,
## elemento per elemento. Vuota se non ha dato niente, perche i suoi elementi sono tutti ancora chiusi.
static func riga_della_galassia(g: Dictionary) -> String:
	if g.is_empty():
		return ""
	var in_ordine: Array = g.keys()
	in_ordine.sort_custom(func(a, b): return Nomi.protoni(a) < Nomi.protoni(b))
	return ("La galassia: le stelle piccole delle generazioni hanno arricchito il gas. Nella Tavola: "
		+ ", ".join(in_ordine.map(func(e): return "%s +%s" % [Nomi.numero(e), g[e].testo()])) + ".")


## La frase della supernova magnetorotazionale, con gli elementi che ha portato nei totali; senza elenco se sono tutti
## ancora chiusi.
static func frase_della_magnetorotazionale(mr: Dictionary) -> String:
	var frase := "La stella girava veloce: la supernova magnetorotazionale ha lanciato due getti e lasciato una magnetar."
	if mr.is_empty():
		return frase
	var in_ordine: Array = mr.keys()
	in_ordine.sort_custom(func(a, b): return Nomi.protoni(a) < Nomi.protoni(b))
	return frase + " Nella Tavola: " + ", ".join(in_ordine.map(func(e): return "%s +%s" % [Nomi.numero(e), mr[e].testo()])) + "."


## Gli elementi e le quantita di un dizionario, in ordine di protoni: "radio +0,04, radon +0,02".
static func elementi_in_fila(d: Dictionary) -> String:
	var in_ordine: Array = d.keys()
	in_ordine.sort_custom(func(a, b): return Nomi.protoni(a) < Nomi.protoni(b))
	return ", ".join(in_ordine.map(func(e): return "%s +%s" % [Nomi.numero(e), NumeroGrande.da(d[e]).testo()]))


## L'eta del Sistema Solare in parole: "17,6 milioni di anni", "1,2 miliardi di anni".
static func eta_in_parole(anni: float) -> String:
	if anni >= 1e9:
		return "%s miliardi di anni" % _decimale(anni / 1e9)
	if anni >= 1e6:
		return "%s milioni di anni" % _decimale(anni / 1e6)
	return "%s anni" % _decimale(anni)


## Quanto e durata una run: in minuti, e da due ore in su in ore, perche quella del Sole dura giorni.
static func durata(minuti: float) -> String:
	return "%s minuti" % _decimale(minuti) if minuti < 120.0 else "%s ore" % _decimale(minuti / 60.0)


static func _decimale(x: float) -> String:
	return ("%.1f" % x).replace(".", ",")


## La massa di un nucleo del disco, come nella sua scheda: due cifre sotto 1, una fino a 100.
static func _massa(x: float) -> String:
	if x < 1.0:
		return ("%.2f" % x).replace(".", ",")
	if x < 100.0:
		return _decimale(x)
	return NumeroGrande.da(floorf(x)).testo()
