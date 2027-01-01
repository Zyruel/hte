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
	# La mappa spinta dall'albero (prompt 117): accesa di base, con l'attrazione a mappa ferma.
	controlla(n["mappa_spinta"] and n["attrazione_a_mappa_ferma"], "il simulatore ha la mappa spinta accesa di base")
	controlla(vicini(Ragnatela.PASSO_DEI_NODI, n["passo_dell_attrazione"]), "il passo di Alone in crescita")
	controlla(vicini(Albero.COSTO_DAL_QUARTO, n["costo_dal_quarto"]), "il costo dal quarto livello")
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
	controlla(run.any(func(x): return x["si_apre_il_finale"]), "un reset da Laniakea")
	# La partita va oltre Laniakea, fino a qualche reset a mappa ferma (prompt 117, R-COS-1840): la mappa ferma dalla
	# decade 11, e i nodi accesi continuano a cadere.
	controlla(run[-1]["mappa_ferma"], "la partita arriva alla mappa ferma")
	controlla(run.filter(func(x): return x["mappa_ferma"]).size() >= 5, "almeno cinque reset a mappa ferma")
	var r := Ragnatela.new()
	var finale_aperto := false
	# Una seconda mappa segue la partita fino al primo reset in cui un nodo attira massa da fuori, e quel reset lo fa a
	# mappa ferma: se la partita del frettoloso ferma la mappa quando i vicini sono gia vuoti, la regola si prova lo stesso.
	var q := Ragnatela.new()
	var ferma_con_attrazione := false
	var provata := false
	for k in range(1, run.size()):
		var x: Dictionary = run[k]
		var dove := "run %d" % int(x["run"])
		r.filamento_scelto = -1 if x["filamento"] == null else int(x["filamento"])
		# Il flusso della run e la massa che la stella porta al censimento, anche a mappa ferma: il simulatore la mette a 0
		# solo nel flusso dei filamenti.
		var flusso := float(x["massa_al_censimento"])
		controlla(x["mappa_ferma"] or vicini(flusso, float(x["flusso"]), 1e-9), "%s, il flusso e la massa della stella" % dove)
		var esito := r.al_reset(flusso, x["livelli"], int(x["scontri"]), bool(x["mappa_ferma"]))
		if not provata:
			provata = esito["massa_da_fuori"].values().any(func(m): return float(m) > 0.0)
			q.filamento_scelto = r.filamento_scelto
			var in_q := q.al_reset(flusso, x["livelli"], int(x["scontri"]), provata)
			ferma_con_attrazione = provata and in_q["massa_da_fuori"].values().any(func(m): return float(m) > 0.0)
		if x["mappa_ferma"]:
			controlla(vicini(r.ultimo_flusso, 0.0) and vicini(float(x["flusso"]), 0.0), "%s, a mappa ferma i filamenti non portano massa" % dove)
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
		# Dopo il reset che apre il finale arrivano anche le voci dell'orologio: non sono della mappa.
		if not finale_aperto:
			for v in attese.slice(mie.size()):
				controlla(v in FUORI_DALLA_MAPPA, "%s, la voce %s viene da fuori la mappa" % [dove, v])
		if bool(x["si_apre_il_finale"]):
			finale_aperto = true
		controlla(esito["laniakea"] == bool(x["si_apre_il_finale"]), "%s, Laniakea" % dove)
		# La galassia ellittica al banco, come il giocatore simulato: due galassie a disco del nodo di casa.
		if x["ellittica"]:
			controlla(r.dischi_di_casa_disponibili() >= Ragnatela.COPIE_PER_L_ELLITTICA, "%s, ci sono due galassie di casa" % dove)
			r.dischi_di_casa_consumati += Ragnatela.COPIE_PER_L_ELLITTICA
		controlla(vicini(Capitolo7.bonus_dell_album(int(x["strati_ragnatela"])), float(x["bonus_prossima"])), "%s, il bonus" % dove)
	controlla(r.laniakea, "alla fine Laniakea")
	controlla(ferma_con_attrazione, "a mappa ferma un nodo acceso attira ancora massa da fuori (R-COS-1840)")


# ---------- la mappa spinta dall'albero (prompt 117, R-COS-1836 - R-COS-1840) ----------

## Che cosa fanno i sei livelli, contro le funzioni del simulatore: la quota del filamento toccato, le soglie e la galassia
## a disco, l'attrazione da fuori la mappa con Alone in crescita.
func prova_dei_sei_livelli() -> void:
	var righe: Array = caso("capitolo_7/effetti_dei_livelli")
	controlla(righe.size() == 7, "i livelli vanno da 0 a 6")
	for x in righe:
		var l := int(x["livello"])
		var dove := "livello %d" % l
		controlla(vicini(Ragnatela.quota_del_filamento({"flusso_guidato": l}), float(x["quota_del_filamento"])), "%s, la quota del filamento" % dove)
		var soglie := Ragnatela.soglie_dei_nodi({"pozzi_di_materia_oscura": l})
		controlla(vicini(float(soglie[0]) / Ragnatela.SOGLIA_DI_GRUPPO, float(x["soglie"])), "%s, la soglia di gruppo" % dove)
		controlla(vicini(float(soglie[1]) / Ragnatela.SOGLIA_DI_AMMASSO, float(x["soglie"])), "%s, la soglia di ammasso" % dove)
		controlla(vicini(Ragnatela.cala(l), float(x["disco"])), "%s, la galassia a disco" % dove)
		controlla(vicini(Ragnatela.attrazione_per_i_livelli({"alone_in_crescita": l}), float(x["attrazione"])), "%s, l'attrazione" % dove)
	# I livelli sono sei, per i tre nodi e per il nodo nuovo, e costano come dice il simulatore (R-COS-1838).
	for id in ["flusso_guidato", "pozzi_di_materia_oscura", "galassie_che_cadono", "alone_in_crescita"]:
		controlla(Albero.livello_massimo(id) == 6, "%s ha sei livelli" % id)
		controlla(Albero.costi_del_nodo(id) == [52, 103, 207, 311, 467, 701], "%s costa 52, 103, 207, 311, 467 e 701: %s" % [id, Albero.costi_del_nodo(id)])
	# La B del capitolo 7 non cambia con i livelli in piu e con il nodo nuovo (R-COS-1838): i primi tre costi sono quelli di prima.
	var parti := 0
	for p in [1, 2, 4]:
		parti += p
	var base := Albero.base_dei_costi(7)
	controlla(Albero.costi_del_nodo("flusso_guidato").slice(0, 3) == [int(floorf(base + 0.5)), int(floorf(2.0 * base + 0.5)),
		int(floorf(4.0 * base + 0.5))], "i primi tre costi sono 1, 2 e 4 volte la B (%s)" % base)


## Alone in crescita al reset: l'attrazione da fuori la mappa per 1,25 a livello, entro la soglia di ammasso.
func prova_di_alone_in_crescita() -> void:
	var senza := Ragnatela.new()
	senza.massa_dei_nodi["vicino"] = Ragnatela.SOGLIA_DI_GRUPPO * 1.8
	senza.nodi_accesi = ["vicino"]
	var con := Ragnatela.new()
	con.massa_dei_nodi["vicino"] = Ragnatela.SOGLIA_DI_GRUPPO * 1.8
	con.nodi_accesi = ["vicino"]
	var a := senza.al_reset(500.0)
	var b := con.al_reset(500.0, {"alone_in_crescita": 2})
	var da_fuori_a := float(a["massa_da_fuori"]["vicino"])
	var da_fuori_b := float(b["massa_da_fuori"]["vicino"])
	controlla(da_fuori_a > 0.0 and vicini(da_fuori_b, da_fuori_a * 1.5625), "a livello 2 attira 1,25 al quadrato volte di piu: %s e %s" % [da_fuori_a, da_fuori_b])
	# Non oltre la soglia di ammasso.
	var vicino_alla_soglia := Ragnatela.new()
	vicino_alla_soglia.massa_dei_nodi["lontano"] = Ragnatela.SOGLIA_DI_AMMASSO - 10.0
	vicino_alla_soglia.nodi_accesi = ["lontano"]
	vicino_alla_soglia.al_reset(1.0e6, {"alone_in_crescita": 6}, 0, true)
	controlla(vicini(vicino_alla_soglia.ultima_massa_da_fuori["lontano"], 10.0), "l'attrazione si ferma alla soglia di ammasso")
	# Il nodo di casa non attira, con o senza il nodo.
	var casa := Ragnatela.new()
	casa.massa_dei_nodi["casa"] = Ragnatela.SOGLIA_DI_GRUPPO * 1.8
	casa.nodi_accesi = ["casa"]
	casa.al_reset(500.0, {"alone_in_crescita": 3})
	controlla(not casa.ultima_massa_da_fuori.has("casa"), "il nodo di casa non attira massa da fuori")


## Dalla decade 11 (R-COS-1837, R-COS-1840): i filamenti non portano massa e la materia non scorre, ma un nodo acceso
## continua ad attirare da fuori la mappa, e lo Scontro tra ammassi spinge ancora gli ammassi.
func prova_della_mappa_ferma() -> void:
	var r := Ragnatela.new()
	r.massa_dei_nodi["vicino"] = Ragnatela.SOGLIA_DI_GRUPPO * 1.8
	r.massa_dei_nodi["lontano"] = Ragnatela.SOGLIA_DI_GRUPPO * 2.9
	r.nodi_accesi = ["vicino", "lontano"]
	var prima := r.massa_dei_nodi.duplicate()
	var esito := r.al_reset(500.0, {}, 0, true)
	controlla(vicini(r.materia_scorsa, 0.0), "a mappa ferma non scorre materia")
	controlla(vicini(r.ultimo_flusso, 0.0), "a mappa ferma i filamenti non portano massa")
	for n in ["vicino", "lontano"]:
		controlla(float(esito["massa_da_fuori"][n]) > 0.0 and vicini(r.massa_dei_nodi[n], float(prima[n]) + float(esito["massa_da_fuori"][n])),
			"%s: solo la massa da fuori" % n)
	controlla(vicini(r.massa_dei_nodi["casa"], 0.0) and vicini(r.massa_dei_nodi["convergenza"], 0.0), "i nodi non accesi non ricevono niente")
	# Lo Scontro spinge gli ammassi con il flusso della run, anche a mappa ferma.
	var scontro := Ragnatela.new()
	scontro.massa_dei_nodi["vicino"] = Ragnatela.SOGLIA_DI_AMMASSO
	var dopo := scontro.al_reset(100.0, {}, 2, true)
	controlla(vicini(scontro.massa_dei_nodi["vicino"], Ragnatela.SOGLIA_DI_AMMASSO + 200.0 * Ragnatela.SPINTA_DELLO_SCONTRO), "lo Scontro spinge l'ammasso di 2 flussi")
	controlla(Ragnatela.SCONTRO in dopo["voci_date"], "le voci dello Scontro arrivano")
	# Nel capitolo 7 della partita, con la decade 11 il reset fa comunque il suo conto.
	var p := _partita_con_il_sole()
	p.apri_il_capitolo(7)
	p.finale.aperto = true
	p.finale.decade = Finale.MAPPA_FERMA_DALLA
	controlla(p.finale.mappa_ferma(), "dalla decade 11 la mappa e ferma")
	p.ragnatela.massa_dei_nodi["vicino"] = Ragnatela.SOGLIA_DI_GRUPPO * 1.8
	p.ragnatela.nodi_accesi = ["vicino"]
	p.ragnatela.filamento_scelto = 1
	var riepilogo := {"voci": []}
	Capitolo7.al_reset(p, riepilogo, 300.0)
	controlla(riepilogo.has("ragnatela") and float(riepilogo["ragnatela"]["massa_da_fuori"]["vicino"]) > 0.0, "il reset del capitolo 7 c'e anche a mappa ferma")
	controlla(vicini(p.ragnatela.materia_scorsa, 0.0), "e non fa scorrere materia")
	# La pagina della fine dice solo cio che succede: niente materia scorsa e niente filamento, anche se uno era stato
	# toccato prima (R-COS-1837, R-COS-1859).
	var riga := PaginaDellaFine.riga_della_ragnatela(riepilogo["ragnatela"])
	controlla(not "scorse" in riga and not "sul filamento" in riga and "i filamenti sono fermi" in riga
		and "sui nodi già accesi" in riga.to_lower(), "a mappa ferma la riga della mappa: %s" % riga)
	var senza_nodi := PaginaDellaFine.riga_della_ragnatela({"mappa_ferma": true, "flusso": 300.0, "filamento": 1,
		"voci": [], "massa_da_fuori": {}})
	controlla(senza_nodi == "La ragnatela: i filamenti sono fermi.", "senza nodi che attirano: %s" % senza_nodi)
	var futuro := " ".join(PaginaDellaFine.righe_del_capitolo(Finale.CAPITOLO))
	controlla(not "mappa della Ragnatela è ferma" in futuro and "i filamenti della Ragnatela sono fermi" in futuro,
		"la pagina di Futuro dice che si fermano i filamenti, non la mappa: %s" % futuro)
	# E lo Scontro compare ancora sulla mappa che ha un ammasso.
	var q := _partita_del_capitolo_7(true)
	q.finale.aperto = true
	q.finale.decade = Finale.MAPPA_FERMA_DALLA
	controlla(q.condizioni_degli_eventi()[Ragnatela.SCONTRO], "dalla decade 11 lo Scontro compare, con un ammasso (R-COS-1837)")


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


## Un salvataggio con un'altra soglia di gruppo tiene la sua mappa in soglie: il nodo acceso resta sopra la soglia, e al
## reset dopo non arrivano di nuovo le copie gia date.
func prova_del_salvataggio_con_un_altra_soglia() -> void:
	var r := Ragnatela.new()
	r.al_reset(Ragnatela.SOGLIA_DI_GRUPPO * 9.0)
	controlla(not r.nodi_accesi.is_empty() and r.traguardi_dati.has(Ragnatela.VUOTO), "la mappa di prova ha un nodo acceso e un vuoto")
	var d: Dictionary = JSON.parse_string(JSON.stringify(r.a_dizionario()))
	var scala := Ragnatela.SOGLIA_SE_NON_E_SCRITTA / Ragnatela.SOGLIA_DI_GRUPPO
	d.erase("soglia_di_gruppo")
	d["materia_scorsa"] *= scala
	for n in d["massa_dei_nodi"]:
		d["massa_dei_nodi"][n] *= scala
	var q := Ragnatela.da_dizionario(d)
	controlla(Ragnatela.NODI.all(func(n): return vicini(q.massa_dei_nodi[n], r.massa_dei_nodi[n])) and vicini(q.materia_scorsa, r.materia_scorsa),
		"le masse di un salvataggio di prima si riportano alla soglia di oggi")
	var flusso := Ragnatela.SOGLIA_DI_GRUPPO * 0.3
	controlla(q.al_reset(flusso)["voci_date"] == r.al_reset(flusso)["voci_date"] and q.nodi_accesi == r.nodi_accesi,
		"dopo il reset seguente ha le stesse voci e gli stessi nodi accesi di chi non ha cambiato soglia")
	var una_volta := Ragnatela.da_dizionario(d)
	var ancora := Ragnatela.da_dizionario(una_volta.a_dizionario())
	controlla(vicini(ancora.materia_scorsa, una_volta.materia_scorsa), "salvato di nuovo non si riscala una seconda volta")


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
	controlla(vicini(d["a_schermo"], s["a_schermo"]), "il tempo a schermo")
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
	# E la riga della fine dice quanto ha spinto (R-COS-1859), anche a mappa ferma e senza nodi che attirano.
	var frase := "ha portato 100 masse solari ai nodi che brillano."
	controlla(PaginaDellaFine.riga_della_ragnatela(riepilogo["ragnatela"]).contains(frase), "la riga dice la spinta")
	var ferma: Dictionary = riepilogo["ragnatela"].duplicate()
	ferma.merge({"mappa_ferma": true, "massa_da_fuori": {}, "voci": []}, true)
	var riga := PaginaDellaFine.riga_della_ragnatela(ferma)
	controlla(riga == "La ragnatela: i filamenti sono fermi. Lo Scontro tra nodi " + frase, "a mappa ferma: %s" % riga)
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


## La fascia della Ragnatela dice tutto cio che diceva la finestra del nodo, per ogni nodo in ogni stato (R-COS-2087),
## con le soglie dell'albero: "Pozzi di materia oscura" le abbassa anche a schermo.
func prova_della_fascia_dei_nodi() -> void:
	for livello in [0, 3]:
		var p := _partita_del_capitolo_7(true)
		p.albero.livelli["pozzi_di_materia_oscura"] = livello
		var r := p.ragnatela
		r.nodi_accesi = ["casa", "vicino", "lontano"]
		r.massa_dei_nodi["lontano"] = Ragnatela.SOGLIA_DI_GRUPPO * 1.1
		r.ultima_massa_da_fuori = {"lontano": 632.0}
		r.dischi_dei_nodi["lontano"] = 2
		var livelli := Capitolo7.livelli_dei_nodi(p)
		var soglie := Ragnatela.soglie_dei_nodi(livelli)
		for n in Ragnatela.NODI:
			var fascia := SchermataRagnatela.fascia_di(p, n)
			controlla(String(fascia["titolo"]).begins_with(Ragnatela.NOMI_DEI_NODI[n]), "%s: il titolo e il nodo" % n)
			# La massa arrivata, le galassie a disco e, con una soglia davanti, quale e quanto manca.
			var tutto := " ".join([fascia["sotto"], fascia["sinistra"], fascia["destra"]] + fascia["righe"])
			var massa: float = r.massa_dei_nodi[n]
			var detti := [NumeroGrande.da(massa).testo(), "a disco arrivate qui: %d" % r.dischi_dei_nodi[n]]
			if fascia["barra"] >= 0.0:
				var soglia := float(soglie[1 if n in r.nodi_accesi else 0])
				detti += [NumeroGrande.da(soglia).testo(), "ne mancano %s" % NumeroGrande.da(soglia - massa).testo()]
			if n == "casa":
				detti += ["galassia ellittica", "resta un gruppo"]
			elif n == "lontano":
				detti.append("632")
			for parte in detti:
				controlla(parte in tutto, "%s, livello %d: la fascia dice \"%s\": %s" % [n, livello, parte, tutto])
		var lontano := SchermataRagnatela.fascia_di(p, "lontano")
		controlla(lontano["titolo"] == "Nodo lontano, un gruppo" and "ammasso" in lontano["sotto"]
			and vicini(lontano["barra"], r.massa_dei_nodi["lontano"] / float(soglie[1])), "livello %d: la barra va verso la soglia di ammasso" % livello)
		var convergenza := SchermataRagnatela.fascia_di(p, "convergenza")
		controlla(convergenza["sotto"].begins_with("Si accende a %s" % NumeroGrande.da(float(soglie[0])).testo()),
			"livello %d: un nodo spento va verso la soglia di gruppo" % livello)
		controlla(SchermataRagnatela.fascia_di(p, "casa")["barra"] < 0.0, "la casa accesa non ha una soglia dopo")
		var ammasso := SchermataRagnatela.fascia_di(p, "vicino")
		controlla(ammasso["barra"] < 0.0 and "raggi X" in ammasso["righe"].back(), "l'ammasso dice il suo gas caldo")


## La fascia del filamento (R-COS-2088): senza scelta dice di toccarne uno; scelto, i due nodi e quanto ha dato; a mappa
## ferma il testo di R-COS-1860, e il nodo si legge ancora. La testa dice quanti filamenti e il finale.
func prova_della_fascia_del_filamento() -> void:
	var p := _partita_del_capitolo_7(false)
	var r := p.ragnatela
	controlla("Tocca un filamento" in SchermataRagnatela.fascia_di(p, "")["sotto"], "senza scelta dice di toccarne uno")
	controlla(SchermataRagnatela.testa(p)["finale"] == "Con tutti accesi si apre il finale", "la testa dice del finale")
	r.tocca(0)
	r.al_reset(600.0)
	var fascia := SchermataRagnatela.fascia_di(p, "")
	controlla(fascia["titolo"] == "Tra casa e vicino" and "metà" in fascia["sotto"], "il filamento scelto, con la sua quota")
	controlla(fascia["flussi"].size() == 2 and fascia["flussi"][0][1] == "a casa" and fascia["flussi"][1][1] == "al vicino",
		"quanto ha dato a uno e all'altro: %s" % [fascia["flussi"]])
	# Flusso guidato alza la parte del filamento scelto, e la fascia la dice.
	p.albero.livelli["flusso_guidato"] = 1
	controlla("Porta il 60%" in SchermataRagnatela.fascia_di(p, "")["sotto"], "con Flusso guidato la quota e il 60 per cento")
	p.albero.livelli["flusso_guidato"] = 4
	controlla("Porta l'80%" in SchermataRagnatela.fascia_di(p, "")["sotto"], "davanti a 80 l'articolo si apostrofa")
	p.albero.livelli.erase("flusso_guidato")
	controlla(SchermataRagnatela.testa(p)["flusso"] == NumeroGrande.da(r.ultimo_flusso).testo(), "la testa dice il flusso")
	r.laniakea = true
	controlla("Futuro" in SchermataRagnatela.testa(p)["finale"], "con tutti e cinque il finale e in Futuro")
	p.finale.aperto = true
	p.finale.decade = Finale.MAPPA_FERMA_DALLA
	controlla(SchermataRagnatela.testa(p)["finale"] == "", "dalla decade 11 la testa non parla del finale")
	controlla(SchermataRagnatela.testa(p)["flusso"] == "", "a mappa ferma la testa non dice un flusso")
	controlla(SchermataRagnatela.fascia_di(p, "")["righe"][0] == SchermataRagnatela.TESTO_A_MAPPA_FERMA,
		"dalla decade 11 la fascia dice che i filamenti sono fermi")
	controlla(SchermataRagnatela.fascia_di(p, "vicino")["titolo"].begins_with("Nodo vicino"), "a mappa ferma il nodo si legge ancora")


## Il tocco sulla mappa cerca prima un nodo e poi un filamento; il gesto indietro torna dal nodo al filamento.
func prova_del_tocco_sulla_mappa() -> void:
	var p := _partita_del_capitolo_7(false)
	var s := SchermataRagnatela.new(p)
	# Nella scena la schermata si costruisce da se.
	prove.root.add_child(s)
	var mappa := s._mappa
	mappa.size = Vector2(720.0, 1000.0)
	var nodi := []
	var filamenti := []
	mappa.nodo_toccato.connect(func(n): nodi.append(n))
	mappa.filamento_toccato.connect(func(i): filamenti.append(i))
	for dove in [mappa.punto("vicino") + Vector2(30, 0), mappa.punto("casa").lerp(mappa.punto("lontano"), 0.5)]:
		var clic := InputEventMouseButton.new()
		clic.button_index = MOUSE_BUTTON_LEFT
		clic.pressed = true
		clic.position = dove
		mappa._gui_input(clic)
	controlla(nodi == ["vicino"] and filamenti == [1], "il nodo vicino, poi il filamento tra casa e lontano: %s %s" % [nodi, filamenti])
	controlla(s.nodo_scelto == "" and p.ragnatela.filamento_scelto == 1, "toccato il filamento la fascia torna a lui")
	s.scegli_il_nodo("lontano")
	controlla(s.indietro() and s.nodo_scelto == "" and not s.indietro(), "indietro torna al filamento, poi niente")
	s.free()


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
