extends "res://prove/base_delle_prove.gd"
## Le prove dei testi delle voci (passo 7b della scaletta del progetto): la riga dello strato 1, la riga di contorno,
## il testo dello strato 2 e l'indizio della sagoma, da logica/testi_degli_album.gd (da R-COS-1034 a R-COS-1061
## per l'album Isotopi, da R-COS-1063 a R-COS-1082 per Destini stellari), con le regole dei testi (da R-GEN-380 a
## R-GEN-386); le righe di contorno degli achievement (R-GEN-389, R-GEN-390, R-COS-1083); e i testi degli elementi
## della Tavola dal prologo al capitolo 3 (sessioni 7b-3, 7b-3b e 7b-3c) e del capitolo 6 (sessione 7b-4).

const DATI_ALBUM := preload("res://logica/dati_degli_album.gd")
const TESTI := preload("res://logica/testi_degli_album.gd")

## Quanto lungo puo essere un testo, in parole: la riga dello strato 1 ne vuole circa 15-20 (R-GEN-380), il
## testo dello strato 2 circa 40 (R-GEN-383). Il margine lascia spazio a una frase che ne ha qualcuna in piu, ma
## ferma un testo che raddoppia.
const PAROLE_DELLA_RIGA := 22
const PAROLE_DEL_TESTO := 50
## Gli album i cui testi sono scritti fino al capitolo 3: le prossime sessioni del passo 7b aggiungono gli altri.
## Con i testi di Galassia (capitolo 4) e Pianeti (capitolo 5), scritti dopo, anche loro (prompt 81).
const ALBUM_CON_I_TESTI := ["Isotopi", "Destini stellari", "Galassia", "Pianeti"]
## L'ultimo capitolo delle voci che la prova guarda: le voci di Galassia sono del capitolo 4, quelle di Pianeti del 5.
const CAPITOLO_DELLE_VOCI_CON_I_TESTI := 5
## L'ultimo capitolo i cui elementi hanno i testi: la sessione 7b-4 lo porta a 6, con gli elementi del capitolo 6
## (promezio, polonio e gli altri delle catene). Nella fila non ci sono elementi dei capitoli 4 e 5.
const CAPITOLO_DEGLI_ELEMENTI_CON_I_TESTI := 6
const DATI_TAVOLA := preload("res://logica/dati_della_tavola.gd")


## Il Banco sta sotto la stella, in basso a sinistra (R-COS-2394), e il disco lo apre il suo bottone (R-COS-2428): chi manda
## il giocatore li lo manda nel posto giusto.
func prova_che_i_testi_mandino_ai_bottoni_della_run() -> void:
	var testi: Array = DATI_ALBUM.VOCI.map(func(v): return String(v.get("istruzione", "")))
	for capitolo in range(2, 8):
		testi.append_array(PaginaDellaFine.righe_del_capitolo(capitolo, Partita.new()))
	controlla(testi.filter(func(t): return "alto a sinistra" in t or "pannello" in t).is_empty(), "nessun posto di prima")
	controlla(testi.filter(func(t): return "bottone Banco" in t and "in basso a sinistra" in t.to_lower()).size() == 3,
		"tre testi dicono dove sta il bottone Banco")
	controlla(testi.any(func(t): return "bottone Disco" in t), "e uno il bottone Disco")


## Ogni voce degli album Isotopi, Destini stellari, Galassia e Pianeti fino al capitolo 5 ha la riga, il testo e
## l'indizio (R-COS-1034 - R-COS-1061, R-COS-1063 - R-COS-1082, e i testi dei capitoli 4 e 5).
func prova_che_le_voci_degli_album_abbiano_i_testi() -> void:
	var senza := []
	for v in DATI_ALBUM.VOCI:
		if v["album"] in ALBUM_CON_I_TESTI and v["capitolo"] <= CAPITOLO_DELLE_VOCI_CON_I_TESTI:
			var t: Dictionary = TESTI.TESTI.get(v["nome"], {})
			if not (t.has("riga") and t.has("testo") and t.has("indizio")):
				senza.append(v["nome"])
	controlla(senza.is_empty(), "le voci di %s fino al capitolo %d hanno riga, testo e indizio: mancano %s" % [
		", ".join(ALBUM_CON_I_TESTI), CAPITOLO_DELLE_VOCI_CON_I_TESTI, senza])


## Ogni voce dei testi esiste negli album: un nome scritto male non darebbe mai il suo testo.
func prova_che_i_testi_siano_di_voci_vere() -> void:
	var nomi := []
	for v in DATI_ALBUM.VOCI:
		nomi.append(v["nome"])
	var sconosciute := []
	for nome in TESTI.TESTI:
		if not nomi.has(nome):
			sconosciute.append(nome)
	controlla(sconosciute.is_empty(), "i testi sono di voci che esistono: %s" % str(sconosciute))


func prova_della_lunghezza() -> void:
	var lunghe := []
	var tutti := TESTI.TESTI.duplicate()
	tutti.merge(TestiDegliElementi.ELEMENTI)
	for nome in tutti:
		var t: Dictionary = tutti[nome]
		if t["riga"].split(" ", false).size() > PAROLE_DELLA_RIGA or t["testo"].split(" ", false).size() > PAROLE_DEL_TESTO:
			lunghe.append(nome)
	controlla(lunghe.is_empty(), "riga e testo stanno nelle loro lunghezze (R-GEN-380, R-GEN-383): %s" % str(lunghe))


## Dopo Nomi.nel_testo nessun elemento resta con il nome umano: diventa il numero nel tassello (R-COS-789). Vale
## anche per le righe di contorno degli achievement.
func prova_che_nessun_elemento_resti_con_il_nome_umano() -> void:
	var parola := RegEx.create_from_string("[A-Za-zàèéìòù]+")
	var scritte := {}
	for nome in TESTI.TESTI:
		for campo in TESTI.TESTI[nome]:
			scritte["%s (%s)" % [nome, campo]] = TESTI.TESTI[nome][campo]
	for elemento in TestiDegliElementi.ELEMENTI:
		for campo in TestiDegliElementi.ELEMENTI[elemento]:
			scritte["elemento %s (%s)" % [elemento, campo]] = TestiDegliElementi.ELEMENTI[elemento][campo]
	for chiave in TESTI.CONTORNI_DEGLI_ACHIEVEMENT:
		scritte["achievement %s" % chiave] = TESTI.CONTORNI_DEGLI_ACHIEVEMENT[chiave]
	var rimasti := []
	for dove in scritte:
		for m in parola.search_all(Nomi.nel_testo(scritte[dove])):
			if Nomi.protoni(m.get_string()) > 0:
				rimasti.append("%s: %s" % [dove, m.get_string()])
	controlla(rimasti.is_empty(), "nei testi nessun elemento resta con il nome umano: %s" % str(rimasti))
	# Le istruzioni delle voci che mancano, con il pianeta Mercurio che non e l'elemento.
	var album := Album.new()
	rimasti = []
	for v in DatiDegliAlbum.VOCI:
		var detta := Nomi.istruzione(album.istruzione(v["nome"]))
		for m in parola.search_all(detta):
			if Nomi.protoni(m.get_string()) > 0:
				rimasti.append("%s: %s" % [v["nome"], m.get_string()])
	controlla(rimasti.is_empty(), "nelle istruzioni nessun elemento resta con il nome umano: %s" % str(rimasti))
	# Nessuna nomina un'altra voce con il nome umano (R-GEN-150): "Sole" resta, e il nome della run.
	rimasti = []
	for v in DatiDegliAlbum.VOCI:
		var detta := Nomi.istruzione(album.istruzione(v["nome"]))
		for altra in DatiDegliAlbum.VOCI:
			if altra["album"] in ["Sistema Solare", "Galassia"] and altra["nome"] != "Sole" and Nomi.voce(altra["nome"]) != altra["nome"] \
					and RegEx.create_from_string("\\b%s\\b" % altra["nome"]).search(detta) != null:
				rimasti.append("%s: %s" % [v["nome"], altra["nome"]])
		# Un nome sbagliato tra < e > finirebbe a schermo com'e scritto.
		for citata in RegEx.create_from_string("<([^>]+)>").search_all(album.istruzione(v["nome"])):
			if not Nomi.VOCI.has(citata.get_string(1)):
				rimasti.append("%s: %s non e una voce" % [v["nome"], citata.get_string(1)])
		if "<" in detta or "Pulsar" in detta:
			rimasti.append("%s: %s" % [v["nome"], detta])
	controlla(rimasti.is_empty(), "nelle istruzioni nessuna voce citata con il nome umano: %s" % str(rimasti))
	var di_venere := Nomi.istruzione(album.istruzione("Venere"))
	controlla("dopo \"%s\":" % Nomi.voce("Mercurio") in di_venere and not "{80}" in di_venere, "il pianeta resta un pianeta: %s" % di_venere)
	controlla(Nomi.nel_testo("come torio e uranio") == "come {90} e {92}", "torio e uranio diventano il tassello")
	controlla(Nomi.nel_testo("Cosa? Elio si sta evolvendo!") == "Cosa? {2} si sta evolvendo!",
		"l'elio con la maiuscola diventa il tassello")


## La sagoma prende l'indizio nuovo; una voce senza testi tiene il suo (R-GEN-384).
func prova_dell_indizio() -> void:
	var album := Album.new()
	controlla(Album.indizio_di(album.dati_della_voce("Carbonio-12")) == TESTI.TESTI["Carbonio-12"]["indizio"],
		"il Carbonio-12 ha l'indizio nuovo")
	controlla(Album.indizio_di(album.dati_della_voce("Pulsar")) == TESTI.TESTI["Pulsar"]["indizio"],
		"la Pulsar ha l'indizio nuovo")
	# Una voce che ha ancora l'indizio dei dati e non ha i testi: la prima che si trova.
	var senza_testi := {}
	for v in DATI_ALBUM.VOCI:
		if v.has("indizio") and not TESTI.TESTI.has(v["nome"]):
			senza_testi = v
			break
	if not senza_testi.is_empty():
		controlla(Album.indizio_di(senza_testi) == senza_testi["indizio"], "%s, senza testi, tiene il suo indizio" % senza_testi["nome"])
		controlla(Album.testi_di(senza_testi["nome"]).is_empty(), "una voce senza testi non ne ha")
	# Le voci di Destini stellari con i testi non hanno piu l'indizio vecchio nei dati: ne resta uno solo.
	var doppi := []
	for v in DATI_ALBUM.VOCI:
		if v.has("indizio") and TESTI.TESTI.has(v["nome"]) and v["album"] == "Destini stellari":
			doppi.append(v["nome"])
	controlla(doppi.is_empty(), "nessuna voce di Destini stellari tiene l'indizio vecchio: %s" % str(doppi))


## Le tre voci rare la cui sagoma diceva da che cosa dipendono lo dicono ancora, dopo da dove vengono (R-COS-1062).
func prova_degli_indizi_delle_voci_rare() -> void:
	var dipende := {
		"Pulsar": "dipende dall'orientamento del fascio.",
		"Nana bianca di ossigeno, neon e magnesio": "dipende da quanto è cresciuto il nucleo.",
		"Collasso diretto, senza supernova": "dipende dalla massa esatta della stella.",
	}
	for nome in dipende:
		var indizio: String = TESTI.TESTI[nome]["indizio"]
		controlla(indizio.ends_with(dipende[nome]) and indizio.length() > dipende[nome].length() + 10,
			"%s: da dove viene, poi da che cosa dipende (%s)" % [nome, indizio])


## Ogni achievement che il gioco puo dare ha la sua riga di contorno, una per scalino (R-GEN-390), e ogni riga e di
## un achievement vero: le chiavi sono i nomi con cui achievement.gd li salva.
func prova_dei_contorni_degli_achievement() -> void:
	var chiavi := []
	for n in Achievement.NUMERI_DI_RESET:
		chiavi.append("%d reset" % n)
	var gruppi := Achievement.gruppi_di_risorse()
	for k in gruppi:
		chiavi.append("Gruppo di risorse: " + String(RegoleCapitolo1.GENERATORI[k]["nome"]).to_lower())
	for gruppo in Achievement.GRUPPI_DI_VOCI:
		chiavi.append("Gruppo di voci: " + gruppo)
	for evento in Achievement.TOCCHI_DEGLI_EVENTI:
		for quanti in Achievement.TOCCHI_DEGLI_EVENTI[evento]:
			chiavi.append(Achievement.nome_dell_evento(evento, quanti))
	for nome_album in Achievement.ALBUM_AL_100:
		chiavi.append(Achievement.nome_dell_album_al_100(nome_album))
	var senza := chiavi.filter(func(c): return String(TESTI.CONTORNI_DEGLI_ACHIEVEMENT.get(c, "")) == "")
	controlla(senza.is_empty(), "ogni achievement ha la sua riga di contorno: mancano %s" % str(senza))
	var in_piu := TESTI.CONTORNI_DEGLI_ACHIEVEMENT.keys().filter(func(c): return not c in chiavi)
	controlla(in_piu.is_empty(), "ogni riga di contorno e di un achievement vero: %s" % str(in_piu))
	# Righe diverse: ogni scalino ha la sua (R-GEN-390).
	var righe := {}
	for c in TESTI.CONTORNI_DEGLI_ACHIEVEMENT.values():
		righe[c] = true
	controlla(righe.size() == TESTI.CONTORNI_DEGLI_ACHIEVEMENT.size(), "le righe di contorno sono tutte diverse")


## Ogni elemento della Tavola fino al capitolo dei testi scritti ha la riga, il testo e l'indizio; ogni testo e di
## un elemento della fila; la scheda della Tavola li da alla vista (Tavola.testi), e un elemento senza testi non ne ha.
func prova_dei_testi_degli_elementi() -> void:
	var senza := []
	var fila := []
	for c in DATI_TAVOLA.FILA:
		fila.append(c["elemento"])
		if c["capitolo"] <= CAPITOLO_DEGLI_ELEMENTI_CON_I_TESTI:
			var t: Dictionary = TestiDegliElementi.ELEMENTI.get(c["elemento"], {})
			if not (t.has("riga") and t.has("testo") and t.has("indizio")):
				senza.append(c["elemento"])
	controlla(senza.is_empty(), "gli elementi fino al capitolo %d hanno riga, testo e indizio: mancano %s" % [
		CAPITOLO_DEGLI_ELEMENTI_CON_I_TESTI, str(senza)])
	var sconosciuti := TestiDegliElementi.ELEMENTI.keys().filter(func(e): return not e in fila)
	controlla(sconosciuti.is_empty(), "i testi sono di elementi della fila: %s" % str(sconosciuti))
	controlla(TestiDegliElementi.ELEMENTI.size() == 93, "i testi dal prologo al capitolo 3 e del capitolo 6 sono 93: %d" % TestiDegliElementi.ELEMENTI.size())
	controlla(Tavola.testi("mercurio")["contorno"] == "È tardi, è tardi, è tardi!", "la Tavola da i testi del mercurio")
	controlla(not Tavola.testi("bismuto").has("contorno"), "il bismuto non ha la riga di contorno")
	controlla(Tavola.testi("ferro")["contorno"] == "Fin qui, e non oltre!", "la Tavola da i testi del ferro")
	controlla(Tavola.testi("torio")["contorno"] == "Ne resterà soltanto uno.", "la Tavola da i testi del torio")
	controlla(not Tavola.testi("plutonio").has("contorno"), "il plutonio non ha la riga di contorno: ce l'ha il plutonio-244")
	controlla(Tavola.testi("astato")["contorno"] == "Carpe diem. Anzi, carpe secundum.", "la Tavola da i testi dell'astato")
	controlla(Tavola.testi("attinio")["contorno"] == "Sliding Doors, versione nucleare.", "la Tavola da i testi dell'attinio")
	controlla(not Tavola.testi("promezio").has("contorno"), "il promezio, del capitolo 6, non ha la riga di contorno")
	# Un elemento del capitolo 6 nel prototipo e una sagoma: la scheda chiusa ha lo stesso il suo indizio.
	controlla(Tavola.scheda(Partita.new(), "radon")["testi"]["indizio"] == TestiDegliElementi.ELEMENTI["radon"]["indizio"],
		"la sagoma del radon ha il suo indizio")
	var partita := Partita.new()
	controlla(Tavola.scheda(partita, "idrogeno")["testi"]["riga"] == TestiDegliElementi.ELEMENTI["idrogeno"]["riga"],
		"la scheda dell'idrogeno ha la sua riga")
	# Nel testo nessun nome di elemento al plurale, che Nomi.nel_testo non riconosce e lascerebbe con il nome umano.
	var plurali := []
	var parola := RegEx.create_from_string("[A-Za-zàèéìòù]+")
	for elemento in TestiDegliElementi.ELEMENTI:
		for campo in TestiDegliElementi.ELEMENTI[elemento]:
			for m in parola.search_all(String(TestiDegliElementi.ELEMENTI[elemento][campo]).to_lower()):
				var w := m.get_string()
				for e in fila:
					# Le parole corte ("nei" accanto a "neon") non sono plurali di un elemento.
					if w != e and w.length() > 4 and (w == e.left(-1) + "i" or w == e.left(-2) + "i"):
						plurali.append("%s: %s" % [elemento, w])
	controlla(plurali.is_empty(), "nessun elemento al plurale nei testi: %s" % str(plurali))


# ---------- i numeri negli effetti dei nodi (prompt 81, R-COS-1667) ----------

## Il valore al livello dopo di un testo, senza il segno: "produce ×3,38 ⟦(×5,06)⟧." da "(×5,06)"; vuoto se non c'e.
func _dopo_nel_testo(testo: String) -> String:
	for p in Nomi.pezzi(testo):
		if p.get("dopo", false):
			return p["testo"]
	return ""


## Un nodo con piu livelli dice, a ogni livello, il valore di adesso e, tra i segni del livello dopo, quello del livello
## dopo; al livello massimo il solo valore di adesso (R-COS-1667). Il valore dopo e il valore di adesso del livello
## dopo, cosi il giocatore vede sempre lo stesso numero quando compra. Un nodo a un livello solo non ha il segno.
## Nessun effetto resta con un segno "{nome}" senza numero: resterebbe scritto a schermo.
func prova_dei_livelli_negli_effetti_dei_nodi() -> void:
	var segno := RegEx.create_from_string("[{][a-z_]+[}]")
	for n in Albero.NODI:
		var id: String = n["id"]
		var massimo := Albero.livello_massimo(id)
		for l in massimo + 1:
			var testo := TestiDellAlbero.effetto_del_nodo(id, l)
			controlla(segno.search(testo) == null, "%s al livello %d non ha segni senza numero: \"%s\"" % [id, l, testo])
			var dopo := _dopo_nel_testo(testo)
			if massimo == 1 or l == massimo:
				controlla(dopo == "", "%s al livello %d non dice un livello dopo: \"%s\"" % [id, l, testo])
				continue
			var ora_dopo: String = TestiDellAlbero.numeri_dell_effetto(id, l + 1)["ora"]
			controlla(dopo == "(%s)" % ora_dopo and ("%s %s" % [TestiDellAlbero.numeri_dell_effetto(id, l)["ora"],
				Nomi.livello_dopo(ora_dopo)]) in testo, "%s al livello %d dice adesso e dopo: \"%s\"" % [id, l, testo])


## I numeri degli effetti vengono dalle costanti e dalle funzioni della logica: prima la Riserva di gas diceva 1, 2 o 3
## secondi mentre tocco.gd ne dava 3, 6 e 9 (R-COS-1011). Qui alcuni livelli contati a mano dalle costanti, come li
## legge il giocatore: il Ciclo CNO al livello 3 e 1,5 alla terza, 3,375, non 1,5 per 3 (la domanda di design che ha
## portato a R-COS-1667).
func prova_dei_numeri_negli_effetti_dei_nodi() -> void:
	var casi := [
		["cno", 3, "Fusione dell'idrogeno produce ×3,38 " + Nomi.livello_dopo("×5,06") + "."],
		["cno", 0, "Fusione dell'idrogeno produce ×1 " + Nomi.livello_dopo("×1,5") + "."],
		["cno", 5, "Fusione dell'idrogeno produce ×7,59."],
		# L'innesco dura la soglia divisa per i tap al secondo e per l'idrogeno di un tap: 200 / (4 x 1) secondi.
		["innesco", 0, "Ogni tap vale ×1 " + Nomi.livello_dopo("×2") + ": l'innesco dura 50 " + Nomi.livello_dopo("25") + " secondi."],
		["innesco", 2, "Ogni tap vale ×4 " + Nomi.livello_dopo("×8") + ": l'innesco dura 12,5 " + Nomi.livello_dopo("6,25") + " secondi."],
		# L'Arricchimento: la somma dei livelli di partenza, 5 + 5 + 2 e 10 + 10 + 4 + 2.
		["arricchimento", 1, "La run parte con livelli già comprati: 12 " + Nomi.livello_dopo("26") + "."],
		["tocco_gas", 1, "di 3 " + Nomi.livello_dopo("6") + " secondi"],
		["tocco_calore", 0, "fino a +0% " + Nomi.livello_dopo("+10%") + ";"],
		["tocco_trattenuto", 3, "ogni 15 secondi"],
		["grumo_raccolta", 1, "arriva anche senza tocco"],
		["raggio_fortuna", 2, "con probabilità 25% " + Nomi.livello_dopo("35%")],
		["grumo_ricompensa", 2, "gas ×1,3 " + Nomi.livello_dopo("×1,45") + "."],
		["berillio_frequenza", 10, "attesa ×0,512."],
		["accensione_precoce", 2, "con 128 " + Nomi.livello_dopo("102,4") + " d'idrogeno"],
		["crescita_per_accrescimento", 1, "consuma 23 " + Nomi.livello_dopo("21") + " buchi neri"],
		["compagna_larga", 0, "tiene il 34% " + Nomi.livello_dopo("56%") + " della polvere"],
		["compagna_larga", 3, "tiene il 100% della polvere"],
		["flusso_guidato", 0, "porta il 50% " + Nomi.livello_dopo("60%") + " del flusso"],
		["pozzi_di_materia_oscura", 1, "sono ×0,8 " + Nomi.livello_dopo("×0,64") + "."],
		["linea_della_neve", 3, "cresce ×1,95, con la stessa polvere"],
	]
	for c in casi:
		var testo := TestiDellAlbero.effetto_del_nodo(c[0], c[1])
		controlla(String(c[2]) in testo, "%s al livello %d dice \"%s\": \"%s\"" % [c[0], c[1], c[2], testo])
	# La Pioggia di gas dice che i tocchi non finiscono e quanti ne fa il dito che tiene premuto, e non parla di riserva.
	var gas := TestiDellAlbero.effetto_del_nodo("tocco_gas", 1)
	controlla(("ne fa %d al secondo" % int(RegoleCapitolo1.TAP_AL_SECONDO)) in gas and "senza limite" in gas and not "riserva" in gas.to_lower(),
		"la Pioggia di gas dice i tocchi al secondo e che non finiscono: \"%s\"" % gas)
	controlla("di 30" in TestiDellAlbero.effetto_del_nodo("tocco_gas", 10) and "Pioggia di gas" == String(Albero.dati_del_nodo("tocco_gas")["nome"]),
		"al livello 10 la Pioggia di gas dice 30 secondi")
	# A schermo il segno del livello dopo diventa un pezzo a parte, che la vista scrive in celeste; senza segni resta il
	# testo tra parentesi.
	controlla(Nomi.senza_segni(TestiDellAlbero.effetto_del_nodo("cno", 3)) == "Fusione dell'idrogeno produce ×3,38 (×5,06).",
		"senza i segni il livello dopo resta tra parentesi")


## I numeri dell'effetto di un nodo tengono conto degli elementi comprati, se si passa l'albero della partita (revisione
## della versione 1.0.0-alpha.3): lo zolfo accorcia l'innesco, il fluoro allunga il gas di ogni tocco, il fosforo alza i
## venti. Senza l'albero il testo resta quello del solo nodo.
func prova_dei_numeri_dei_nodi_con_gli_elementi_comprati() -> void:
	var a := Albero.new()
	var innesco := Nomi.senza_segni(TestiDellAlbero.effetto_del_nodo("innesco", 1, a))
	var gas := Nomi.senza_segni(TestiDellAlbero.effetto_del_nodo("tocco_gas", 1, a))
	var venti := Nomi.senza_segni(TestiDellAlbero.effetto_del_nodo("venti", 1, a))
	a.livelli["zolfo"] = 1
	a.livelli["fluoro"] = 1
	a.livelli["fosforo"] = 1
	var innesco_con := Nomi.senza_segni(TestiDellAlbero.effetto_del_nodo("innesco", 1, a))
	var gas_con := Nomi.senza_segni(TestiDellAlbero.effetto_del_nodo("tocco_gas", 1, a))
	var venti_con := Nomi.senza_segni(TestiDellAlbero.effetto_del_nodo("venti", 1, a))
	controlla("dura 25 " in innesco and "dura 12,5 " in innesco_con,
		"lo zolfo accorcia l'innesco da 25 a 12,5 secondi: \"%s\" e \"%s\"" % [innesco, innesco_con])
	controlla(gas != gas_con, "il fluoro cambia i secondi di gas: \"%s\" e \"%s\"" % [gas, gas_con])
	controlla(venti != venti_con, "il fosforo cambia i venti: \"%s\" e \"%s\"" % [venti, venti_con])
	# Senza l'albero della partita, e con l'albero senza elementi, il testo e lo stesso.
	controlla(Nomi.senza_segni(TestiDellAlbero.effetto_del_nodo("innesco", 1)) == innesco,
		"senza l'albero della partita il testo e quello del solo nodo")
	# L'albero della partita non cambia: il conto lavora su una copia.
	controlla(a.livello("innesco") == 0, "il conto dei numeri non scrive nell'albero della partita")


## I fatti corretti dal prompt 82 il 2026-11-28 (A-COS-199), copiati parola per parola dai documenti: il diametro
## della stella di neutroni misurato da NICER (F-COS-777, F-COS-781, F-COS-1112, F-COS-1122, R-COS-1064), il
## potassio-40 per cattura di neutroni (F-COS-1693) e il manganese dalle Ia (F-COS-871). La magnetar e nella
## prova dopo.
func prova_dei_fatti_corretti_il_2026_11_28() -> void:
	var dati: Dictionary = DatiDelloStrato2.DATI_DELLO_STRATO_2
	controlla(dati["Stella di neutroni"]["Dimensione"] == "Circa 25 km di diametro"
		and dati["Pulsar"]["Dimensione"] == "Circa 25 km di diametro",
		"la stella di neutroni e la pulsar hanno circa 25 km di diametro (F-COS-777, F-COS-781)")
	controlla(dati["Binaria a raggi X"]["Dimensione"] == "La compagna è larga circa 30 volte il Sole; la stella di neutroni, di circa 25 km, le gira attorno a circa due volte il suo raggio, in pochi giorni",
		"la stella di neutroni della binaria a raggi X ha circa 25 km (F-COS-1112)")
	controlla(dati["Lampo gamma e onda gravitazionale"]["Dimensione"] == "Due stelle di circa 25 km, a 400 km l'una dall'altra cento secondi prima di toccarsi; il getto del lampo è largo pochi gradi",
		"le due stelle del lampo gamma hanno circa 25 km (F-COS-1122)")
	controlla(dati["Potassio-40"]["Dove nasce"] == "Nelle stelle massicce, per cattura di neutroni sul potassio-39, prima e durante la supernova; lo sparge la loro supernova",
		"il potassio-40 nasce per cattura di neutroni (F-COS-1693)")
	controlla(DATI_TAVOLA.DATI_DELLO_STRATO_2["manganese"][1] == "Dalla fusione incompleta del silicio nelle supernove; circa tre quarti da quelle di tipo Ia",
		"il manganese viene per circa tre quarti dalle Ia (F-COS-871)")
	controlla(TESTI.TESTI["Stella di neutroni"]["riga"] == "Il nucleo di una stella massiccia, schiacciato in una sfera di circa venticinque chilometri più pesante del Sole.",
		"la riga della stella di neutroni dice venticinque chilometri (R-COS-1064)")


## Il diametro della magnetar, ricontrollato il 2026-11-28 (A-COS-200) e il 2026-12-02 (A-COS-204): nessuna
## magnetar ha un raggio misurato, e le stime dai modelli non sono d'accordo. Il dato e un'Ipotesi, e una riga
## su un'Ipotesi lo dice nel testo (R-GEN-357): "Forse", e il perche (F-COS-785, F-COS-1116).
func prova_del_diametro_della_magnetar() -> void:
	var dati: Dictionary = DatiDelloStrato2.DATI_DELLO_STRATO_2
	controlla(dati["Magnetar"]["Dimensione"].begins_with("Forse circa 25 km di diametro"),
		"la magnetar ha forse circa 25 km di diametro, come le altre stelle di neutroni (F-COS-785)")
	controlla(dati["Magnetar"]["Dimensione"].contains("nessuna è stata misurata"),
		"la riga della magnetar dice che il suo raggio non e misurato: e un'Ipotesi (R-GEN-357)")
	controlla(dati["Supernova magnetorotazionale"]["Dimensione"].ends_with("; al centro resta una magnetar di circa 25 km"),
		"la magnetar della supernova magnetorotazionale ha circa 25 km (F-COS-1116)")


## Tre frasi troppo nette o incoerenti corrette il 2026-12-24: il ferro non dice piu che fonderlo non da energia, perche
## un nucleo di elio aggiunto al ferro ne libera ancora (F-COS-1949); un filamento e largo "di solito" fino a una ventina
## di milioni di anni luce, con pochi piu larghi (F-COS-1747).
func prova_dei_fatti_corretti_il_2026_12_24() -> void:
	var ferro: String = Tavola.testi("ferro")["riga"]
	controlla(not ferro.contains("non dà più energia") and ferro.contains("la fusione finisce qui"),
		"il ferro: la fusione nelle grandi stelle finisce li, non che fonderlo non dia energia (R-COS-1110): " + ferro)
	var dati: Dictionary = DatiDelloStrato2.DATI_DELLO_STRATO_2
	controlla(dati["Filamento"]["Quanto è grande"].contains("largo di solito fino a una ventina di milioni"),
		"il filamento e largo di solito fino a una ventina di milioni di anni luce (F-COS-1747)")


## Un corpo del Sistema Solare che dice la distanza in chilometri e poi in unita astronomiche dice la stessa distanza:
## la seconda e la prima divisa per 149,598 milioni di km, arrotondata alle cifre scritte. Nettuno diceva 4.515 milioni
## di km e 30,1 unita, prese da due tabelle diverse (F-COS-1681).
func prova_che_le_distanze_in_due_unita_tornino() -> void:
	var forma := RegEx.create_from_string("^([\\d.,]+) milioni di km(?: in media)?, ([\\d,]+) unità astronomiche")
	var storte := []
	var quante := 0
	for voce: String in DatiDelloStrato2.DATI_DELLO_STRATO_2:
		var trovato := forma.search(String(DatiDelloStrato2.DATI_DELLO_STRATO_2[voce].get("Distanza dal Sole", "")))
		if trovato == null:
			continue
		quante += 1
		var km := trovato.get_string(1).replace(".", "").replace(",", ".").to_float()
		var scritte := trovato.get_string(2)
		var cifre := scritte.get_slice(",", 1).length() if "," in scritte else 0
		if not is_equal_approx(snappedf(km / 149.598, pow(10.0, -cifre)), scritte.replace(",", ".").to_float()):
			storte.append("%s: %.3f, scritto %s" % [voce, km / 149.598, scritte])
	controlla(quante >= 7 and storte.is_empty(), "le distanze in due unita tornano: %d corpi, storte %s" % [quante, storte])


## Dove il nome di un elemento diventa un numero, l'articolo e la preposizione davanti seguono il numero letto: davanti a
## uno, otto, undici e agli ottanta si elide ("l'8", "dall'83"), davanti agli altri no ("il 16", "dal 51"). "d'" diventa
## "di". Vale anche per un testo composto con il tassello gia fatto, perche il conto sta in Nomi.pezzi.
func prova_degli_articoli_davanti_ai_tasselli() -> void:
	var casi := [
		["dall'antimonio che decade", "dal 51 che decade"],
		["nasce dallo iodio", "nasce dal 53"],
		["più pesante del bismuto", "più pesante dell'83"],
		["200 d'idrogeno", "200 di 1"],
		["L'ossigeno, con il carbonio", "L'8, con il 6"],
		["Lo zolfo e l'idrogeno", "Il 16 e l'1"],
		["Dello zinco e del torio", "Del 30 e del 90"],
		["il sodio, nel sodio, al sodio, sul sodio", "l'11, nell'11, all'11, sull'11"],
		["uno zolfo ed elio", "un 16 e 2"],
		["ad argon ed ossigeno", "a 18 ed 8"],
		["la quota del Carbonio-12", "la quota del 6, massa 12"],
		["l'universo e il disco", "l'universo e il disco"],
	]
	for c in casi:
		var t := Nomi.senza_segni(Nomi.nel_testo(c[0]))
		controlla(t == c[1], "\"%s\" si legge \"%s\": \"%s\"" % [c[0], c[1], t])
	# Un testo composto nel codice, senza passare da nel_testo: conta lo stesso.
	controlla(Nomi.senza_segni("Il %s ha brillato" % Nomi.numero("mercurio")) == "L'80 ha brillato",
		"l'articolo si aggiusta anche davanti a un tassello messo dal codice: %s" % Nomi.senza_segni("Il %s ha brillato" % Nomi.numero("mercurio")))


## Lo stesso davanti a un numero che il codice scrive senza tassello e senza percento: la data di un codice di
## salvataggio, i secondi del cloro, il livello del prossimo raddoppio.
func prova_degli_articoli_davanti_ai_numeri_scritti_dal_codice() -> void:
	for c in [["il", "8", "l'"], ["il", "25", "il "], ["dal", "1,2", "dall'"], ["dal", "12,5", "dal "], ["al", "800", "all'"],
			["dal", "11000", "dall'"], ["il", "1000", "il "]]:
		var forma := Nomi.davanti_al_numero(c[0], c[1])
		controlla(forma == c[2], "davanti a %s \"%s\" si scrive \"%s\": \"%s\"" % [c[1], c[0], c[2], forma])
	var p := _partita_di_oggi()
	p.secondi_all_accensione = 80.0
	var cloro := EffettiDegliElementi.prima_e_dopo(p, "cloro")
	controlla(cloro.ends_with("invece che dall'80."), "i secondi del cloro: %s" % cloro)
	var raddoppio := SchedaDelGeneratore.riga_del_raddoppio(800)
	controlla(raddoppio.ends_with("il prossimo all'800"), "il livello del raddoppio: %s" % raddoppio)
	controlla(SchedaDelGeneratore.riga_del_raddoppio(50).ends_with("il prossimo al 50"), "davanti a 50 resta \"al\"")
	# A mezzogiorno UTC il giorno e lo stesso in quasi ogni fuso. Il primo del mese si legge "il primo".
	for c in [[8, "Codice fatto l'08/12/2026"], [1, "Codice fatto il 01/12/2026"], [23, "Codice fatto il 23/12/2026"]]:
		var istante := Time.get_unix_time_from_datetime_dict({"year": 2026, "month": 12, "day": c[0], "hour": 12, "minute": 0,
			"second": 0})
		var riga := Interfaccia.riga_del_codice(istante, "1.0")
		controlla(riga.begins_with(c[1]) and riga.ends_with(", con la versione 1.0."), "la data del codice: %s" % riga)


## I testi degli album che dicono una soglia tarata la dicono uguale a quella che il gioco usa: una taratura che cambia le
## costanti e non i testi manderebbe il giocatore a un numero a cui la voce non arriva.
func prova_delle_soglie_nei_testi_degli_album() -> void:
	var gruppo := Ragnatela.SOGLIA_DI_GRUPPO
	var attese := {
		"Nube molecolare": Classi.SOGLIA_DEL_CAPITOLO_4,
		"Stelle di Popolazione III": Classi.SOGLIA_DEL_CAPITOLO_4,
		"Stelle di Popolazione II": Capitolo4.soglia_della_popolazione_2(),
		"Stelle di Popolazione I": Capitolo4.SOGLIA_POLVERE,
		"Disco protoplanetario": Capitolo4.SOGLIA_POLVERE,
		"Vuoto": gruppo * Ragnatela.VUOTO_PER_GRUPPO,
		"Gruppo Locale": gruppo,
		"Galassia a disco": gruppo * Ragnatela.DISCO_PER_GRUPPO,
		"Ammasso di galassie": Ragnatela.SOGLIA_DI_AMMASSO,
		"Gas diffuso tra le galassie": gruppo * Ragnatela.GAS_DIFFUSO_PER_GRUPPO,
	}
	# Un numero di tre cifre o piu, con i punti delle migliaia: quelli piccoli sono i capitoli.
	var numeri := RegEx.create_from_string("[0-9][0-9.]*[0-9]{2}")
	var guardate := 0
	var tutti := ""
	for v in DatiDegliAlbum.VOCI:
		var testo := String(v.get("istruzione", "")) + " " + String(v.get("arrivo", ""))
		tutti += testo
		if not attese.has(v["nome"]):
			continue
		guardate += 1
		var atteso := NumeroGrande.da(floorf(float(attese[v["nome"]]))).testo()
		var scritti := numeri.search_all(testo).map(func(m): return m.get_string())
		controlla(not scritti.is_empty() and scritti.all(func(n): return n == atteso), "%s dice %s, ma la soglia e %s" % [v["nome"], scritti, atteso])
	controlla(guardate == attese.size(), "tutte le voci con una soglia tarata sono nell'album: %d su %d" % [guardate, attese.size()])
	controlla(("censimento galattico a %s masse solari" % NumeroGrande.da(Capitolo7.SOGLIA_DEL_CENSIMENTO).testo()) in tutti,
		"la soglia del censimento nei testi")


## Lo stesso davanti a una percentuale, che si legge come il suo numero: "l'80%", "il 30%", "l'1,5%" e, davanti a zero,
## "lo 0,5%". Il mille si legge con una consonante ("il 1.000%"), undicimila e ottocento con una vocale.
func prova_degli_articoli_davanti_alle_percentuali() -> void:
	var casi := [
		["cresciuto del 80%", "cresciuto dell'80%"],
		["cresciuto del 8,5%", "cresciuto dell'8,5%"],
		["rendono il 11% in più", "rendono l'11% in più"],
		["dal 1% al 85%", "dall'1% all'85%"],
		["il 0,5% del totale", "lo 0,5% del totale"],
		["del 0% nel 0,012%", "dello 0% nello 0,012%"],
		["Il 800% e il 11.000%", "L'800% e l'11.000%"],
		["il 1.000%, il 18%, il 111%, il 100%, il 1.000.000%", "il 1.000%, il 18%, il 111%, il 100%, il 1.000.000%"],
		["l'30%, dell'50%, lo 2%", "il 30%, del 50%, il 2%"],
		["circa l'1,3% e lo 0,012% e l'85%", "circa l'1,3% e lo 0,012% e l'85%"],
		["il 8-15%", "l'8-15%"],
		["il 8 senza percento", "il 8 senza percento"],
	]
	for c in casi:
		var t := Nomi.senza_segni(c[0])
		controlla(t == c[1], "\"%s\" si legge \"%s\": \"%s\"" % [c[0], c[1], t])
