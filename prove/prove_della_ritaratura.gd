extends "res://prove/base_delle_prove.gd"
## Le prove della ritaratura completa nel prototipo (R-COS-1015): i nodi degli eventi a
## dieci livelli (R-COS-1008 - R-COS-1011), i tre nodi di capitolo del capitolo 3 (R-COS-970, R-COS-1001, R-COS-1002),
## l'offline con le ore della Nana rossa e il tetto 1/23 (R-COS-987, R-COS-1020), la scorta di ferro alla tavola
## (R-COS-996) e la conversione dei salvataggi di prima della 2.4.0. I numeri attesi li scrive il simulatore nel file
## dei casi (A-GEN-088): caso("ritaratura/..."), con le chiamate in tools/cosmo/casi_di_prova/ritaratura.py.


# ---------- i costi (R-COS-1002, R-COS-1009) ----------

## Dal passo 7c il simulatore scrive i costi gia all'intero piu vicino, come li arrotonda il gioco (R-COS-1002,
## R-COS-1009, A-COS-188): si confrontano cosi come sono. Dal JSON arrivano come float (5.0): si guarda che siano interi,
## e si confrontano come interi.
func prova_dei_costi() -> void:
	var costi: Dictionary = caso("ritaratura/costi")
	for id in costi:
		var attesi := []
		for c in costi[id]:
			controlla(c == floorf(c), "il simulatore scrive il costo di %s intero: %s" % [id, c])
			attesi.append(int(c))
		controlla(Albero.costi_del_nodo(id) == attesi, "costi di %s: %s, il simulatore dice %s" % [
			id, Albero.costi_del_nodo(id), attesi])
	controlla(Albero.livello_massimo("grumo_raccolta") == 10 and Albero.livello_massimo("accensione_precoce") == 3
		and Albero.livello_massimo("inviluppo_comune") == 1, "dieci livelli per gli eventi, tre e uno per il capitolo 3")
	# Il costo del prossimo livello sale con il livello, e al massimo non c'e piu.
	var a := Albero.new()
	a.livelli["grumo_raccolta"] = 3
	controlla(a.costo("grumo_raccolta") == Albero.costi_del_nodo("grumo_raccolta")[3], "il quarto livello costa il quarto costo")
	a.livelli["grumo_raccolta"] = 10
	controlla(a.costo("grumo_raccolta") == -1, "al livello 10 la raccolta e completa")


# ---------- gli effetti dei nodi degli eventi (R-COS-1008, R-COS-1011) ----------

func prova_degli_effetti_dei_nodi_degli_eventi() -> void:
	var effetti: Dictionary = caso("ritaratura/effetti")
	var a := Albero.new()
	for livello in 11:
		a.livelli["raggio_frequenza"] = livello
		a.livelli["grumo_ricompensa"] = livello
		controlla(vicini(a.fattore_frequenza("Raggio cosmico"), effetti["attesa_per_livello"][livello], 1e-12),
			"frequenza al livello %d: attesa per %f, il simulatore dice %f" % [livello, a.fattore_frequenza("Raggio cosmico"),
			effetti["attesa_per_livello"][livello]])
		controlla(vicini(a.fattore_grumo(), effetti["gas_del_grumo_per_livello"][livello], 1e-12),
			"Grumi piu grossi al livello %d: per %f, il simulatore dice %f" % [livello, a.fattore_grumo(),
			effetti["gas_del_grumo_per_livello"][livello]])
	controlla(Tocco.SECONDI_DI_GAS.size() == effetti["secondi_di_gas"].size() and Tocco.SECONDI_DI_GAS.size() == Albero.livello_massimo("tocco_gas"),
		"la Pioggia di gas ha gli stessi livelli nel gioco e nel simulatore: %d e %d" % [Tocco.SECONDI_DI_GAS.size(), effetti["secondi_di_gas"].size()])
	for i in effetti["secondi_di_gas"].size():
		controlla(Tocco.SECONDI_DI_GAS[i] == effetti["secondi_di_gas"][i], "Pioggia di gas al livello %d: %s secondi, il simulatore dice %s" % [
			i + 1, Tocco.SECONDI_DI_GAS[i], effetti["secondi_di_gas"][i]])


# ---------- la raccolta automatica a turno (R-COS-1010) ----------

func prova_della_raccolta_a_turno() -> void:
	var dal_simulatore: Dictionary = caso("ritaratura/raccolta_a_turno")
	var a := Albero.new()
	for i in dal_simulatore["raccolti"].size():
		var livello: int = i + 1
		a.livelli["berillio_raccolta"] = livello
		var nel_gioco := []
		for numero in dal_simulatore["raccolti"][i].size():
			nel_gioco.append(1 if a.raccoglie("Berillio-8", numero) else 0)
		var attesi := []
		for r in dal_simulatore["raccolti"][i]:
			attesi.append(int(r))
		controlla(nel_gioco == attesi, "raccolta al livello %d: %s, il simulatore dice %s" % [livello, nel_gioco, attesi])
	a.livelli["berillio_raccolta"] = 0
	controlla(not a.raccoglie("Berillio-8", 0) and a.livello_della_raccolta("Berillio-8") == 0, "senza il nodo non raccoglie")
	# Nella partita: con la raccolta al livello 5, su dieci Berillio-8 non toccati ne arrivano cinque, a turno, e il
	# conto continua da una run all'altra e passa dal salvataggio.
	var p := _partita_con({"berillio_raccolta": 5})
	p.tieni_premuto(50.0)
	p.livelli[2] = 1
	var raccolti := 0
	var mancati_prima: int = p.album.falliti.get("Berillio-8", 0)
	for volta in 10:
		_fai_finire(p, "Berillio-8")
		for esito in p.avanza_eventi(0.0001):
			if esito["evento"] == "Berillio-8":
				raccolti += 1
	controlla(raccolti == 5, "su dieci Berillio-8 non toccati, al livello 5 ne arrivano 5: %d" % raccolti)
	controlla(p.eventi.stato["Berillio-8"]["non_toccati"] == 10, "il conto dei non toccati e 10")
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario())))
	controlla(riletta.eventi.stato["Berillio-8"]["non_toccati"] == 10, "il conto dei non toccati passa dal salvataggio")
	controlla(p.album.falliti.get("Berillio-8", 0) >= mancati_prima, "gli altri cinque sono occasioni mancate")


## Mette l'evento a schermo e lo fa arrivare alla fine del suo tempo, senza tocco.
func _fai_finire(p: Partita, nome: String) -> void:
	var s: Dictionary = p.eventi.stato[nome]
	s["visibile"] = true
	s["trascorso"] = 0.0
	s["durata"] = 0.00005


# ---------- i nodi del capitolo 3 (R-COS-972, R-COS-973, R-COS-974) ----------

func prova_dei_nodi_del_capitolo_3() -> void:
	var effetti: Dictionary = caso("ritaratura/effetti")
	var a := Albero.new()
	for livello in 4:
		a.livelli["accensione_precoce"] = livello
		a.livelli["trasferimento_di_massa"] = livello
		controlla(vicini(a.soglia_della_nova(Compagno.IDROGENO_PER_NOVA), effetti["soglia_della_nova"][livello], 1e-12),
			"Accensione precoce %d: la nova a %f, il simulatore dice %f" % [livello, a.soglia_della_nova(Compagno.IDROGENO_PER_NOVA),
			effetti["soglia_della_nova"][livello]])
		controlla(vicini(a.fattore_del_trasferimento(), effetti["idrogeno_al_compagno"][livello], 1e-12),
			"Trasferimento di massa %d: per %f, il simulatore dice %f" % [livello, a.fattore_del_trasferimento(),
			effetti["idrogeno_al_compagno"][livello]])
	for livello in 2:
		a.livelli["inviluppo_comune"] = livello
		controlla(a.ricette_per_run() == effetti["ricette_per_run"][livello], "Inviluppo comune %d: %d ricette per run" % [
			livello, a.ricette_per_run()])
	# I nodi del capitolo 3 non ci sono prima del capitolo 3: non si vedono e non si comprano.
	var p := _partita_di_oggi()
	controlla(not p.nodo_visibile("accensione_precoce") and not p.nodo_visibile("inviluppo_comune"),
		"prima del capitolo 3 i suoi nodi non si vedono")
	# Il compagno con l'Accensione precoce al livello 3: la nova scatta a 102,4 di idrogeno, e da il litio di 102,4.
	var c := Compagno.new()
	c.resto = Compagno.NANA_CO
	var soglia: float = effetti["soglia_della_nova"][3]
	var esito := c.prendi(soglia * 2.5, soglia)
	controlla(esito["novae"] == 2 and vicini(c.idrogeno_accumulato, soglia * 0.5, 1e-9),
		"con la soglia %.1f, 2,5 soglie di idrogeno fanno 2 novae e ne resta mezza" % soglia)
	controlla(vicini(esito["litio"], 2.0 * soglia * Compagno.LITIO_PER_IDROGENO[Compagno.NANA_CO], 1e-12),
		"il litio delle novae e quello del loro idrogeno")
	controlla(vicini(c.verso_la_nova(soglia), 0.5, 1e-9), "la barra della nova e a meta")
	# Due ricette per run con Inviluppo comune: la seconda si puo fare, la terza no.
	var b := _partita_con({"inviluppo_comune": 1})
	b.apri_il_capitolo(3)
	b.album.copie[Compagno.STELLA_DI_NEUTRONI] = 6
	b.album.copie[Compagno.NANA_CO] = 4
	b.metallicita_totale = NumeroGrande.da(200.0)
	controlla(b.fai_la_ricetta(Banco.KILONOVA).size() > 0, "la prima ricetta della run")
	controlla(b.puo_fare_la_ricetta(Banco.IA) and b.fai_la_ricetta(Banco.IA).size() > 0, "con Inviluppo comune la seconda")
	controlla(not b.puo_fare_la_ricetta(Banco.KILONOVA) and b.banco.fatta_in_questa_run(b), "la terza no")
	var senza := _partita_con({})
	senza.apri_il_capitolo(3)
	senza.album.copie[Compagno.STELLA_DI_NEUTRONI] = 6
	senza.fai_la_ricetta(Banco.KILONOVA)
	controlla(not senza.puo_fare_la_ricetta(Banco.KILONOVA), "senza il nodo una ricetta per run")


# ---------- l'offline (R-COS-987, R-COS-1020) ----------

func prova_dell_offline() -> void:
	var offline: Dictionary = caso("ritaratura/offline")
	controlla(vicini(DatiDegliAlbum.TETTO_OFFLINE, offline["tetto_del_fattore"], 1e-12),
		"il tetto del fattore offline: %f, il simulatore dice %f" % [DatiDegliAlbum.TETTO_OFFLINE, offline["tetto_del_fattore"]])
	controlla(vicini(DatiDegliAlbum.PASSO_OFFLINE, offline["passo_per_strato"], 1e-12),
		"il passo per strato: %f, il simulatore dice %f" % [DatiDegliAlbum.PASSO_OFFLINE, offline["passo_per_strato"]])
	var p := _partita_di_oggi()
	for coppia in offline["ore_che_contano"]:
		p.album.copie["Nana rossa"] = int(coppia[0])
		controlla(vicini(p.ore_offline_che_contano(), coppia[1], 1e-12), "con %d copie della Nana rossa contano %f ore, il simulatore dice %f" % [
			coppia[0], p.ore_offline_che_contano(), coppia[1]])
	# Un'assenza di 10 ore senza Nana rossa: ne contano 2; con 300 copie quelle del simulatore (8,9).
	var ore_con_300 := -1.0
	for coppia in offline["ore_che_contano"]:
		if int(coppia[0]) == 300:
			ore_con_300 = coppia[1]
	var q := _partita_con({})
	q.tieni_premuto(50.0)
	var esito := q.applica_assenza(36000.0)
	controlla(vicini(esito["secondi_contati"], 2.0 * 3600.0, 1e-12), "senza Nana rossa di 10 ore ne contano 2")
	var r := _partita_con({})
	r.album.copie["Nana rossa"] = 300
	r.tieni_premuto(50.0)
	controlla(vicini(r.applica_assenza(36000.0)["secondi_contati"], ore_con_300 * 3600.0, 1e-9),
		"con 300 copie ne contano %s, come il simulatore" % ore_con_300)


# ---------- i salvataggi ----------

## Dall'albero degli elementi (R-COS-1454) un salvataggio di prima non si converte: la conversione della 2.4.0, che
## rimborsava i nodi degli eventi, non c'e piu, e le prove dei salvataggi di prima sono in
## prove_dell_albero_degli_elementi.gd. Qui resta: un salvataggio di oggi si rilegge com'e.
func prova_della_conversione_dei_salvataggi() -> void:
	var nuova := _partita_con({"grumo_frequenza": 2})
	nuova.metallicita_spendibile = NumeroGrande.da(7.0)
	var di_nuovo := Partita.da_dizionario(JSON.parse_string(JSON.stringify(nuova.a_dizionario())))
	controlla(di_nuovo.albero.livello("grumo_frequenza") == 2 and vicini(di_nuovo.metallicita_spendibile.a_float(), 7.0),
		"un salvataggio della 2.4.0 non cambia")

