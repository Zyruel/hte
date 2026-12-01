extends "res://prove/base_delle_prove.gd"
## Le prove del capitolo 7, Oltre la galassia (sessione 9b-12): i numeri della mappa contro il simulatore, la partita
## del frettoloso a sessioni dall'apertura a Laniakea rifatta reset per reset con la logica del prototipo
## (ragnatela.gd), l'apertura, lo strato 2 delle voci uniche, il bonus dell'album, la galassia ellittica al banco, le voci
## e i testi, il salvataggio. I numeri attesi li scrive il simulatore (tools/cosmo/casi_di_prova/capitolo_7.py), e qui si
## leggono con caso("capitolo_7/...").

## Le voci che il reset del simulatore da fuori dalla mappa: la ricetta, l'apertura, il finale (9b-15) e lo strato 2
## delle voci uniche (capitolo_7.gd).
const FUORI_DALLA_MAPPA := ["Galassia ellittica", "Fondo cosmico", "Torio-232", "Galassia nata dalla fusione",
	"Gruppo Locale", "Grande Attrattore", "Laniakea"]


# ---------- i numeri ----------

func prova_dei_numeri_della_mappa() -> void:
	var n: Dictionary = caso("capitolo_7/numeri")
	controlla(vicini(Capitolo7.SOGLIA_DEL_CENSIMENTO, n["soglia_censimento"]), "la soglia del censimento")
	controlla(vicini(Ragnatela.SOGLIA_DI_GRUPPO, n["soglia_gruppo"]), "la soglia di gruppo")
	controlla(vicini(Ragnatela.SOGLIA_DI_AMMASSO, n["soglia_ammasso"]), "la soglia di ammasso")
	controlla(n["gravita_attiva"], "il simulatore ha la gravita della mappa accesa")
	controlla(vicini(Ragnatela.ESPONENTE_DELL_ATTRAZIONE, n["esponente"]), "l'esponente dell'attrazione")
	controlla(vicini(Ragnatela.COEFFICIENTE_DELL_ATTRAZIONE, n["coefficiente"]), "il coefficiente dell'attrazione")
	controlla(vicini(Ragnatela.BASE_IN_SOGLIE, n["base_in_soglie"]), "la base della proporzione")
	controlla(vicini(Ragnatela.QUOTA_SCELTA, n["quota_scelta"]), "la quota del filamento toccato")
	controlla(vicini(Ragnatela.VUOTO_PER_GRUPPO, n["vuoto_per_gruppo"]), "la soglia del Vuoto")
	controlla(vicini(Ragnatela.GAS_DIFFUSO_PER_GRUPPO, n["gas_diffuso_per_gruppo"]), "la soglia del Gas diffuso")
	controlla(vicini(Ragnatela.DISCO_PER_GRUPPO, n["disco_per_gruppo"]), "la galassia a disco")
	controlla(Ragnatela.VUOTI.size() == int(n["vuoti"]), "i due vuoti")
	controlla(Ragnatela.NODI == n["nodi"], "i quattro nodi")
	controlla(Ragnatela.FILAMENTI == n["filamenti"], "i cinque filamenti")
	controlla(vicini(Capitolo7.TETTO_DEL_BONUS, n["tetto_ragnatela"]), "il tetto del bonus")
	controlla(vicini(Capitolo7.STRATI_DEL_BONUS, n["strati_ragnatela"]), "gli strati del bonus")
	controlla(Ragnatela.COPIE_PER_L_ELLITTICA == int(n["copie_per_ellittica"]), "le copie dell'ellittica")
	controlla(Capitolo7.VOCI_DEL_CENSIMENTO == n["voci_del_censimento"], "le voci uniche")
	controlla(vicini(Ragnatela.PASSO_DEI_NODI, n["passo_dei_nodi"]), "il passo dei nodi")
	controlla(vicini(Ragnatela.SPINTA_DELLO_SCONTRO, n["spinta_dello_scontro_in_flussi"]), "la spinta dello scontro")
	# Le voci dell'album sono quelle del simulatore, con lo Scontro tra ammassi.
	var nell_album: Array = DatiDegliAlbum.VOCI.filter(func(v): return v["album"] == "Ragnatela cosmica").map(func(v): return v["nome"])
	for v in n["voci"]:
		controlla(v in nell_album, "la voce %s e nell'album" % v)
	controlla(nell_album.size() == n["voci"].size() + 1 and "Scontro tra ammassi" in nell_album, "14 voci, con lo Scontro")


# ---------- la partita del frettoloso ----------

func prova_della_partita_del_frettoloso() -> void:
	var run: Array = caso("capitolo_7/partita_del_frettoloso")
	controlla(run.size() > 20, "il frettoloso gioca il capitolo 7: %d reset" % run.size())
	controlla(run[0]["si_apre_il_capitolo_7"], "il primo reset apre il capitolo")
	controlla(run[-1]["si_apre_il_finale"], "l'ultimo da Laniakea")
	var r := Ragnatela.new()
	for k in range(1, run.size()):
		var x: Dictionary = run[k]
		var dove := "run %d" % int(x["run"])
		r.filamento_scelto = -1 if x["filamento"] == null else int(x["filamento"])
		var esito := r.al_reset(float(x["flusso"]), x["livelli"], int(x["scontri"]))
		for nodo in Ragnatela.NODI:
			controlla(vicini(r.massa_dei_nodi[nodo], float(x["massa_dei_nodi"][nodo]), 1e-9),
				"%s, massa del %s: %s invece di %s" % [dove, nodo, r.massa_dei_nodi[nodo], x["massa_dei_nodi"][nodo]])
			controlla(r.dischi_dei_nodi[nodo] == int(x["dischi_dei_nodi"][nodo]), "%s, galassie a disco del %s" % [dove, nodo])
			controlla(vicini(float(esito["massa_da_fuori"].get(nodo, 0.0)), float(x["massa_da_fuori"].get(nodo, 0.0)), 1e-9),
				"%s, massa da fuori del %s" % [dove, nodo])
		var accesi := r.nodi_accesi.duplicate()
		accesi.sort()
		controlla(accesi == x["nodi_accesi"], "%s, nodi accesi %s" % [dove, accesi])
		var fil := r.filamenti_accesi.duplicate()
		fil.sort()
		controlla(fil == x["filamenti_accesi"].map(func(i): return int(i)), "%s, filamenti accesi %s" % [dove, fil])
		controlla(vicini(r.materia_scorsa, float(x["materia_scorsa"])), "%s, materia scorsa" % dove)
		var attese: Array = x["voci_date"]
		var mie: Array = esito["voci_date"]
		controlla(attese.slice(0, mie.size()) == mie, "%s, voci della mappa %s invece di %s" % [dove, mie, attese])
		for v in attese.slice(mie.size()):
			controlla(v in FUORI_DALLA_MAPPA, "%s, la voce %s viene da fuori la mappa" % [dove, v])
		controlla(esito["laniakea"] == bool(x["si_apre_il_finale"]), "%s, Laniakea" % dove)
		# La galassia ellittica al banco, come il giocatore simulato: due galassie a disco del nodo di casa.
		if x["ellittica"]:
			controlla(r.dischi_di_casa_disponibili() >= Ragnatela.COPIE_PER_L_ELLITTICA, "%s, ci sono due galassie di casa" % dove)
			r.dischi_di_casa_consumati += Ragnatela.COPIE_PER_L_ELLITTICA
		controlla(vicini(Capitolo7.bonus_dell_album(int(x["strati_ragnatela"])), float(x["bonus_prossima"])), "%s, il bonus" % dove)
	controlla(r.laniakea, "alla fine Laniakea")


# ---------- l'apertura e il reset nella partita ----------

func _partita_con_il_sole() -> Partita:
	var p := _partita_di_oggi()
	p.prologo.fatto = true
	for n in range(3, 7):
		p.apri_il_capitolo(n)
	p.sole_fatto = true
	p.album.aggiungi_copia(Capitolo7.ELIOSFERA)
	return p


func prova_dell_apertura() -> void:
	var p := _partita_con_il_sole()
	p.censimento.contatori["disco"] = Capitolo7.SOGLIA_DEL_CENSIMENTO - 1.0
	controlla(not Capitolo7.si_apre(p), "sotto la soglia del censimento non si apre")
	p.censimento.contatori["centro"] = 1.0
	controlla(Capitolo7.si_apre(p), "alla soglia del censimento si apre")
	var senza_sole := _partita_di_oggi()
	senza_sole.censimento.contatori["disco"] = 2.0 * Capitolo7.SOGLIA_DEL_CENSIMENTO
	controlla(not Capitolo7.si_apre(senza_sole), "senza la run del Sole completata no")
	var riepilogo := {"voci": []}
	Capitolo7.al_reset(p, riepilogo, 50.0)
	controlla(p.aperto_il_capitolo(7) and p.capitolo() == 7, "il reset apre il capitolo 7")
	controlla("Fondo cosmico" in riepilogo["voci"] and p.album.copie_di("Fondo cosmico") == 1, "con il Fondo cosmico")
	controlla(not riepilogo.has("ragnatela"), "nel reset che apre il capitolo la mappa non scorre")
	controlla(p.ragnatela.massa_dei_nodi["casa"] == 0.0, "la mappa e ancora vuota")
	# Il reset dopo: scorre quanto la stella ha portato al censimento, a parti uguali senza tocco.
	var dopo := {"voci": []}
	Capitolo7.al_reset(p, dopo, 100.0)
	controlla(dopo.has("ragnatela") and vicini(p.ragnatela.materia_scorsa, 100.0), "il reset dopo fa scorrere 100")
	var somma := 0.0
	for n in Ragnatela.NODI:
		somma += p.ragnatela.massa_dei_nodi[n]
	controlla(vicini(somma, 100.0), "tutta la massa arriva ai nodi")
	# Ogni filamento porta 20 e, con due nodi vuoti, ne da meta a ognuno: la casa e la convergenza hanno due filamenti,
	# il vicino e il lontano tre.
	controlla(vicini(p.ragnatela.massa_dei_nodi["casa"], 20.0) and vicini(p.ragnatela.massa_dei_nodi["vicino"], 30.0)
		and vicini(p.ragnatela.massa_dei_nodi["convergenza"], 20.0), "senza tocco parti uguali: 20, 30, 30 e 20")


func prova_del_tocco_e_della_quota() -> void:
	var r := Ragnatela.new()
	r.tocca(2)
	r.al_reset(100.0)
	controlla(r.filamento_scelto == 2, "il filamento toccato resta")
	controlla(vicini(r.ultimi_flussi_dei_filamenti[2]["flusso"], 50.0), "il toccato porta meta")
	controlla(vicini(r.ultimi_flussi_dei_filamenti[0]["flusso"], 12.5), "gli altri un ottavo")
	r.tocca(9)
	controlla(r.filamento_scelto == 2, "un filamento che non c'e non cambia la scelta")
	controlla(vicini(Ragnatela.quota_del_filamento({"flusso_guidato": 1}), 0.6), "Flusso guidato a livello 1: 0,6")


func prova_dello_strato_2_delle_voci_uniche() -> void:
	var p := _partita_con_il_sole()
	p.censimento.contatori["disco"] = Capitolo7.SOGLIA_DEL_CENSIMENTO
	Capitolo7.al_reset(p, {"voci": []}, 0.0)
	controlla(vicini(p.ragnatela.censimento_all_arrivo.get("Fondo cosmico", 0.0), Capitolo7.SOGLIA_DEL_CENSIMENTO), "il totale all'arrivo si segna")
	p.censimento.contatori["disco"] = 2.0 * Capitolo7.SOGLIA_DEL_CENSIMENTO
	var riepilogo := {"voci": []}
	Capitolo7.al_reset(p, riepilogo, 0.0)
	controlla(p.album.copie_di("Fondo cosmico") == 2 and "Fondo cosmico" in riepilogo["voci"], "a due volte il totale la seconda copia")
	p.censimento.contatori["disco"] = 10.0 * Capitolo7.SOGLIA_DEL_CENSIMENTO
	Capitolo7.al_reset(p, {"voci": []}, 0.0)
	Capitolo7.al_reset(p, {"voci": []}, 0.0)
	controlla(p.album.copie_di("Fondo cosmico") == 3, "fino alla terza, lo strato 2, una per reset")


func prova_del_bonus_dell_album() -> void:
	controlla(Capitolo7.bonus_dell_album(0) == 1.0, "senza strati 1")
	controlla(vicini(Capitolo7.bonus_dell_album(13), 1.5), "13 strati: 1,5")
	controlla(Capitolo7.bonus_dell_album(40) == 2.0, "il tetto e 2")
	var p := _partita_con_il_sole()
	p.ragnatela.bonus = 1.5
	p.classe = Classi.MASSICCIA
	var riepilogo := {"voci": [], "totale_prima": NumeroGrande.da(0.0)}
	Capitolo4.al_reset(p, riepilogo)
	controlla(vicini(float(riepilogo["censimento"]["massa"]), Censimento.massa(Classi.MASSICCIA, 0.0) * 1.5),
		"il bonus fa pesare di piu la stella nel censimento")


func prova_della_galassia_ellittica_al_banco() -> void:
	var p := _partita_con_il_sole()
	controlla(not Banco.ELLITTICA in Banco.ricette_visibili(p), "prima del capitolo 7 non c'e")
	p.apri_il_capitolo(7)
	controlla(Banco.ELLITTICA in Banco.ricette_visibili(p), "dal capitolo 7 c'e")
	# Tre galassie a disco nell'album, ma una sola nel nodo di casa: non si fa.
	for i in 3:
		p.album.aggiungi_copia("Galassia a disco")
	p.ragnatela.dischi_dei_nodi["casa"] = 1
	controlla(not p.banco.puo_fare(p, Banco.ELLITTICA), "servono due galassie del nodo di casa")
	p.ragnatela.dischi_dei_nodi["casa"] = 2
	var esito := p.fai_la_ricetta(Banco.ELLITTICA)
	controlla(not esito.is_empty() and p.album.copie_di("Galassia ellittica") == 1, "la ricetta da la galassia ellittica")
	controlla(p.album.disponibili("Galassia a disco") == 1, "consuma due galassie a disco")
	controlla(p.ragnatela.dischi_di_casa_disponibili() == 0, "e le segna consumate nel nodo di casa")


func prova_delle_voci_e_dei_testi() -> void:
	for v in DatiDegliAlbum.VOCI.filter(func(v): return v["album"] == "Ragnatela cosmica"):
		var t: Dictionary = TestiDegliAlbum.TESTI.get(v["nome"], {})
		controlla(t.has("riga") and t.has("testo") and t.has("indizio"), "i testi di %s" % v["nome"])
		controlla(Nomi.voce(v["nome"]) != v["nome"], "il nome descrittivo di %s" % v["nome"])
	controlla(TestiDegliAlbum.TESTI["Vuoto"]["contorno"] == "Il Nulla avanza.", "la riga di contorno del Vuoto")
	controlla(not TestiDegliAlbum.TESTI["Filamento"].has("contorno"), "il Filamento non ha la riga di contorno")


func prova_del_salvataggio() -> void:
	var r := Ragnatela.new()
	r.tocca(3)
	r.al_reset(4000.0)
	r.al_reset(9000.0)
	r.bonus = 1.25
	r.censimento_all_arrivo["Fondo cosmico"] = 8200.0
	var copia := Ragnatela.da_dizionario(JSON.parse_string(JSON.stringify(r.a_dizionario())))
	controlla(JSON.stringify(copia.a_dizionario()) == JSON.stringify(r.a_dizionario()), "la ragnatela torna uguale dal salvataggio")
	var vuota := Ragnatela.da_dizionario({})
	controlla(vuota.filamento_scelto == -1 and vuota.bonus == 1.0, "un salvataggio di prima ha la mappa vuota")


# ---------- lo Scontro tra ammassi e i nodi del capitolo 7 (sessione 9b-13) ----------

func prova_dei_costi_dei_nodi_del_capitolo_7() -> void:
	var dati: Dictionary = caso("capitolo_7/nodi_e_evento")
	for id in dati["costi"]:
		var costi: Array = dati["costi"][id]
		controlla(Albero.costi_del_nodo(id) == costi.map(func(c): return int(c)),
			"i costi di %s sono quelli del simulatore (R-COS-1002, R-COS-1009)" % id)
		controlla(int(Albero.dati_del_nodo(id)["dal_capitolo"]) == 7, "%s c'e dal capitolo 7" % id)
	controlla(Albero.NODI_DEGLI_EVENTI["Scontro tra ammassi"] == {"frequenza": "scontro_frequenza",
		"raccolta": "scontro_raccolta"}, "i due nodi dello Scontro sono quelli dell'evento (R-COS-898)")


func prova_dei_numeri_dello_scontro() -> void:
	var s: Dictionary = caso("capitolo_7/nodi_e_evento")["scontro"]
	var d: Dictionary = Eventi.DATI[Ragnatela.SCONTRO]
	controlla(vicini(d["intervallo"][0], s["attesa"][0]) and vicini(d["intervallo"][1], s["attesa"][1]), "l'attesa")
	controlla(vicini(d["a_schermo"], s["a_schermo"]) and vicini(d["allungo"], s["allungo"])
		and vicini(d["a_schermo_massimo"], s["a_schermo_massimo"]), "il tempo a schermo e la garanzia (R-COS-899)")
	controlla(vicini(Ragnatela.SPINTA_DELLO_SCONTRO, s["spinta_in_flussi"]), "la spinta, un flusso della run")
	controlla(Ragnatela.SCONTRO in Eventi.NOMI, "lo Scontro e tra gli eventi")


## Una partita a capitolo 7 aperto con la stella accesa e, se "con_ammasso", il nodo vicino gia ammasso.
func _partita_del_capitolo_7(con_ammasso: bool) -> Partita:
	var p := _partita_con_il_sole()
	p.apri_il_capitolo(7)
	p.fase = Partita.Fase.ACCESA
	if con_ammasso:
		p.ragnatela.massa_dei_nodi["vicino"] = Ragnatela.SOGLIA_DI_AMMASSO
	return p


func prova_delle_condizioni_dello_scontro() -> void:
	controlla(not _partita_del_capitolo_7(false).condizioni_degli_eventi()[Ragnatela.SCONTRO],
		"senza un nodo ammasso sulla mappa lo Scontro non compare (R-COS-897)")
	controlla(_partita_del_capitolo_7(true).condizioni_degli_eventi()[Ragnatela.SCONTRO],
		"con un nodo ammasso e la stella accesa compare")
	var prima := _partita_del_capitolo_7(true)
	prima.capitolo_aperto = 6
	controlla(not prima.condizioni_degli_eventi()[Ragnatela.SCONTRO], "prima del capitolo 7 no")
	# Pozzi di materia oscura abbassa la soglia di ammasso: un nodo a 0,8 della soglia diventa ammasso (R-COS-985).
	var pozzi := _partita_del_capitolo_7(false)
	pozzi.ragnatela.massa_dei_nodi["lontano"] = 0.8 * Ragnatela.SOGLIA_DI_AMMASSO
	controlla(not pozzi.condizioni_degli_eventi()[Ragnatela.SCONTRO], "a 0,8 della soglia senza il nodo no")
	pozzi.albero.livelli["pozzi_di_materia_oscura"] = 1
	controlla(pozzi.condizioni_degli_eventi()[Ragnatela.SCONTRO], "con Pozzi di materia oscura a livello 1 si")


func prova_del_tocco_e_della_spinta_dello_scontro() -> void:
	var p := _partita_del_capitolo_7(true)
	p.eventi.stato[Ragnatela.SCONTRO]["visibile"] = true
	var esito := p.tocca_evento(Ragnatela.SCONTRO)
	controlla(esito["voci"] == [Ragnatela.SCONTRO, Ragnatela.AMMASSO_IN_COLLISIONE]
		and p.album.copie_di(Ragnatela.SCONTRO) == 1 and p.album.copie_di(Ragnatela.AMMASSO_IN_COLLISIONE) == 1,
		"il tocco da la voce e una copia dell'Ammasso in collisione (R-COS-897)")
	controlla(p.ragnatela.scontri_della_run == 1, "la ragnatela conta lo scontro")
	# Al reset: la spinta, un flusso, va all'ammasso; le voci non arrivano una seconda volta.
	var prima: float = p.ragnatela.massa_dei_nodi["vicino"]
	var riepilogo := {"voci": []}
	Capitolo7.al_reset(p, riepilogo, 100.0)
	var r := p.ragnatela
	var dal_flusso: float = r.ultimi_flussi_dei_filamenti[0]["vicino"] + r.ultimi_flussi_dei_filamenti[2]["vicino"] \
		+ r.ultimi_flussi_dei_filamenti[3]["vicino"]
	controlla(vicini(r.massa_dei_nodi["vicino"], prima + dal_flusso + 100.0), "l'ammasso riceve in piu un flusso intero")
	controlla(p.album.copie_di(Ragnatela.SCONTRO) == 1 and p.album.copie_di(Ragnatela.AMMASSO_IN_COLLISIONE) == 1
		and not (Ragnatela.SCONTRO in riepilogo["voci"]), "le voci dello Scontro non arrivano di nuovo al reset")
	controlla(riepilogo["ragnatela"]["scontri"] == 1 and r.scontri_della_run == 0, "il riepilogo lo dice, e il conto torna a 0")
	# Senza scontri nella run, niente spinta.
	var senza := _partita_del_capitolo_7(true)
	Capitolo7.al_reset(senza, {"voci": []}, 100.0)
	controlla(vicini(senza.ragnatela.massa_dei_nodi["vicino"], prima + dal_flusso), "senza scontri niente spinta")


func prova_del_salvataggio_degli_scontri() -> void:
	var r := Ragnatela.new()
	r.scontri_della_run = 3
	controlla(Ragnatela.da_dizionario(JSON.parse_string(JSON.stringify(r.a_dizionario()))).scontri_della_run == 3,
		"gli scontri della run restano nel salvataggio")
	controlla(Ragnatela.da_dizionario({}).scontri_della_run == 0, "un salvataggio di prima parte da 0")


func prova_degli_effetti_dei_nodi_del_capitolo_7() -> void:
	# Flusso guidato (R-COS-984): al livello 3 il filamento toccato porta 0,744 del flusso.
	controlla(abs(Ragnatela.quota_del_filamento({"flusso_guidato": 3}) - 0.744) < 0.001, "Flusso guidato 3: 0,744")
	# Pozzi di materia oscura (R-COS-985): le due soglie a 0,512 al livello 3.
	var soglie := Ragnatela.soglie_dei_nodi({"pozzi_di_materia_oscura": 3})
	controlla(vicini(soglie[0], 0.512 * Ragnatela.SOGLIA_DI_GRUPPO) and vicini(soglie[1], 0.512 * Ragnatela.SOGLIA_DI_AMMASSO),
		"Pozzi di materia oscura 3: le soglie a 0,512")
	var p := _partita_del_capitolo_7(false)
	p.albero.livelli["galassie_che_cadono"] = 2
	controlla(Capitolo7.livelli_dei_nodi(p)["galassie_che_cadono"] == 2, "i livelli vengono dall'albero")


## Lo strato 2 delle 14 voci della Ragnatela cosmica (R-COS-1396, sessione scaletta-passo-9b-14): i quattro campi
## dell'album, ogni voce con i suoi dati, e senza la riga i campi che hanno solo un dato Deduzione o Da verificare.
func prova_dei_dati_dello_strato_2() -> void:
	var dati := preload("res://logica/dati_dello_strato_2.gd")
	var campi: Array = dati.CAMPI_DELLO_STRATO_2["Ragnatela cosmica"]
	controlla(campi == ["Quando nasce", "Quanto è grande", "Di cosa è fatta", "Legata o si espande"], "i quattro campi")
	var album := preload("res://logica/dati_degli_album.gd")
	for v in album.VOCI:
		if v["album"] != "Ragnatela cosmica":
			continue
		var d: Dictionary = dati.DATI_DELLO_STRATO_2.get(v["nome"], {})
		controlla(d.size() >= 2, "%s ha lo strato 2 (%d campi)" % [v["nome"], d.size()])
		for k in d:
			controlla(k in campi, "%s: il campo %s e dell'album" % [v["nome"], k])
	controlla(not dati.DATI_DELLO_STRATO_2["Gruppo Locale"].has("Quando nasce"), "il quando nasce del gruppo manca")
	controlla(not dati.DATI_DELLO_STRATO_2["Fondo cosmico"].has("Legata o si espande"), "la Deduzione non va a schermo")
