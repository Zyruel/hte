extends "res://prove/base_delle_prove.gd"
## Le prove dei conti di base: il numero grande, gli acquisti, il salvataggio, l'offline e le novita.
## Divise da prove.gd il 2026-11-23 (A-GEN-090): il testo delle prove e quello di prima.


# ---------- il numero grande ----------

func prove_del_numero_grande() -> void:
	var n := NumeroGrande.da(45700)
	controlla(vicini(n.mantissa, 4.57) and n.esponente == 4, "45.700 e 4,57 per 10^4")
	var grande := NumeroGrande.da(1e308).piu(1e308)
	controlla(grande.esponente == 308 and vicini(grande.mantissa, 2.0), "1e308 + 1e308 = 2e308")
	controlla(is_inf(grande.a_float()), "2e308 non sta in un float")
	var enorme := NumeroGrande.da(1e300).per(1e300)
	controlla(enorme.esponente == 600 and vicini(enorme.mantissa, 1.0), "1e300 x 1e300 = 1e600")
	controlla(enorme.diviso(1e300).esponente == 300, "1e600 / 1e300 = 1e300")
	controlla(vicini(NumeroGrande.da(10000).potenza(0.25).a_float(), 10.0), "radice quarta di 10.000")
	controlla(enorme.potenza(0.25).esponente == 150, "radice quarta di 1e600 = 1e150")
	controlla(NumeroGrande.da(-5).minore_di(3), "-5 < 3")
	controlla(enorme.confronta(NumeroGrande.da(1e300).per(1e299)) == 1, "1e600 > 1e599")
	controlla(enorme.negato().minore_di(NumeroGrande.da(-1e300)), "-1e600 < -1e300")
	controlla(NumeroGrande.da(5).meno(5).e_zero(), "5 - 5 = 0")
	controlla(NumeroGrande.da(1).piu(1e-30).confronta(1) == 0, "1 + 1e-30: sotto la precisione")
	controlla(NumeroGrande.da(9.999999).per_difetto().a_float() == 9.0, "per difetto di 9,999999")
	var testi := {0.0197: "0,0197", 5.12: "5,12", 45700.0: "45.700", 48100000.0: "4,81e7",
		1234567.0: "1,23e6", 999.0: "999", 12.0: "12", 0.00000197: "1,97e-6"}
	for valore in testi:
		var scritto := NumeroGrande.da(valore).testo()
		controlla(scritto == testi[valore], "testo di %s: %s invece di %s" % [valore, scritto, testi[valore]])
	# Da 1.000 gli interi restano interi (R-GEN-329): 8110 e 8,11 per mille, che in virgola mobile da 8109,999999999999.
	var sbagliati := []
	for intero in range(1000, 100000):
		if NumeroGrande.da(float(intero)).testo().replace(".", "").to_int() != intero:
			sbagliati.append(intero)
	controlla(sbagliati.is_empty(), "gli interi scritti con uno di meno: %d, per esempio %s" % [sbagliati.size(), sbagliati.slice(0, 5)])
	controlla(NumeroGrande.da(8110.0).testo() == "8.110" and NumeroGrande.da(999999.0).testo() == "999.999",
		"8.110 e 999.999: %s, %s" % [NumeroGrande.da(8110.0).testo(), NumeroGrande.da(999999.0).testo()])
	# Un intero torna intero anche come float: da li vengono i "mancano" e la riga verso il capitolo dopo, che troncano.
	var storti := []
	for intero in range(1, 100000):
		if NumeroGrande.da(float(intero)).a_float() != float(intero):
			storti.append(intero)
	controlla(storti.is_empty(), "gli interi che il float non ridà: %d, per esempio %s" % [storti.size(), storti.slice(0, 5)])
	controlla(NumeroGrande.da(1000.5).a_float() > 1000.4 and NumeroGrande.da(8109.9999).a_float() < 8110.0,
		"un numero con la virgola resta con la virgola")
	# Si tronca ancora: non si mostra mai piu di quanto c'e.
	controlla(NumeroGrande.da(1000.5).testo() == "1.000" and NumeroGrande.da(8109.9999).testo() == "8.109",
		"si tronca: %s, %s" % [NumeroGrande.da(1000.5).testo(), NumeroGrande.da(8109.9999).testo()])
	# Anche appena sotto, di piu di quanto sbaglia il float: la soglia di 8110 non e raggiunta, e non si scrive 8.110.
	controlla(NumeroGrande.da(8109.999999999).testo() == "8.109" and NumeroGrande.da(-8110.0).testo() == "-8.110",
		"appena sotto e in negativo: %s, %s" % [NumeroGrande.da(8109.999999999).testo(), NumeroGrande.da(-8110.0).testo()])
	var riletto := NumeroGrande.da_dizionario(JSON.parse_string(JSON.stringify(enorme.a_dizionario(), "", false, true)))
	controlla(riletto.confronta(enorme) == 0, "1e600 passa dal JSON e torna uguale")


# ---------- gli acquisti ----------

func prove_degli_acquisti() -> void:
	var p := Partita.new()
	controlla(not p.puo_fare_reset(), "niente reset prima dell'accensione")
	p.tieni_premuto(49.0)
	controlla(p.fase == Partita.Fase.INNESCO, "a 196 tap la stella e spenta")
	p.tieni_premuto(1.0)
	controlla(p.fase == Partita.Fase.ACCESA, "a 200 tap la stella si accende")
	controlla(p.generatore_acceso(1) and not p.generatore_acceso(2), "la fusione dell'elio aspetta quella dell'idrogeno")
	# Con 200 di idrogeno: livelli dell'accrescimento a 20, 23, 26,45, 30,42, 34,98 ... (crescita 1,15)
	var massimo := p.quanti_al_massimo(0)
	var copia := Partita.da_dizionario(p.a_dizionario())
	var uno_alla_volta := 0
	while copia.compra(0, 1):
		uno_alla_volta += 1
	controlla(massimo == uno_alla_volta, "Max compra %d livelli, uno alla volta %d" % [massimo, uno_alla_volta])
	controlla(vicini(p.costo(0, 3).a_float(), 20.0 + 23.0 + 26.45), "il costo di 3 livelli e la somma dei tre")
	controlla(not p.compra(0, 50), "50 livelli non si comprano con 200 di idrogeno")


# ---------- il salvataggio ----------

## Vero se due dati letti dal JSON sono uguali, con i numeri uguali a meno di un miliardesimo di
## milionesimo: le chiavi, i testi e la forma devono essere identici.
func _uguali_nei_numeri(a, b) -> bool:
	if (a is float or a is int) and (b is float or b is int):
		return vicini(float(a), float(b), 1e-12)
	if typeof(a) != typeof(b):
		return false
	if a is Dictionary:
		return a.size() == b.size() and a.keys().all(func(k): return b.has(k) and _uguali_nei_numeri(a[k], b[k]))
	if a is Array:
		if a.size() != b.size():
			return false
		for i in a.size():
			if not _uguali_nei_numeri(a[i], b[i]):
				return false
		return true
	return a == b

func prova_del_salvataggio() -> void:
	var p := Partita.new()
	p.tieni_premuto(60.0)
	p.compra(0, 3)
	p.compra(1, 2)
	p.avanza(123.0)
	var testo := JSON.stringify(p.a_dizionario(), "", false, true)
	var riletta := Partita.da_dizionario(JSON.parse_string(testo))
	# Il lettore JSON di Godot puo sbagliare l'ultima cifra di un numero con la virgola (visto con il prompt 67): i numeri
	# si confrontano fino alla penultima cifra, il resto deve tornare identico.
	controlla(_uguali_nei_numeri(JSON.parse_string(testo),
		JSON.parse_string(JSON.stringify(riletta.a_dizionario(), "", false, true))),
		"la partita passa dal JSON e torna uguale")
	controlla(riletta.livelli[0] == 3 and riletta.fase == Partita.Fase.ACCESA, "livelli e fase riletti")


# ---------- l'offline ----------

func prova_dell_offline() -> void:
	var p := Partita.new()
	p.tieni_premuto(50.0)
	p.compra(0, 2)
	p.compra(1, 2)
	var idrogeno_al_secondo := p.produzione_al_secondo(0).a_float()
	var elio_al_secondo := p.produzione_al_secondo(1).a_float()
	var un_ora := p.applica_assenza(3600.0)
	var attesi := 3600.0 * p.album.fattore_offline()
	controlla(vicini(p.album.fattore_offline(), caso("ritaratura/offline/passo_per_strato") * 4.0),
		"alla partenza il fattore offline viene dalle 4 voci del prologo: 4 strati (R-COS-1020)")
	controlla(vicini(un_ora["guadagni"]["elio"].a_float(), elio_al_secondo * attesi),
		"un'ora offline: elio = produzione x 3600 x fattore")
	controlla(vicini(un_ora["guadagni"]["idrogeno"].a_float(), idrogeno_al_secondo * attesi),
		"un'ora offline: idrogeno = produzione x 3600 x fattore")
	controlla(p.livelli[0] == 2, "offline non si compra (senza il nodo Rotazione)")
	var dieci_ore := p.applica_assenza(36000.0)
	# Senza copie della Nana rossa contano le ore della partenza (R-COS-987): il primo caso del simulatore.
	var ore_senza_nana_rossa: float = caso("ritaratura/offline/ore_che_contano")[0][1]
	controlla(vicini(dieci_ore["secondi_contati"], ore_senza_nana_rossa * 3600.0),
		"di 10 ore ne contano %s, senza la Nana rossa" % ore_senza_nana_rossa)
	var spenta := Partita.new()
	controlla(spenta.applica_assenza(3600.0).is_empty(), "offline durante l'innesco non succede niente")


# ---------- le novita dopo un aggiornamento ----------

func prove_delle_novita() -> void:
	controlla(Novita.confronta("0.10", "0.9") == 1, "due versioni fuori dall'elenco si confrontano come numeri: la 0.10 dopo la 0.9")
	controlla(Novita.confronta("0.2", "0.2.0") == 0, "0.2 e 0.2.0 sono la stessa versione")
	controlla(Novita.confronta("2.4.10", "2.4.9") == 1, "nell'elenco la 2.4.10 viene dopo la 2.4.9")
	controlla(Novita.da_mostrare("", "0.2").is_empty(), "alla prima installazione non si mostra niente")
	controlla(Novita.da_mostrare("0.2", "0.2").is_empty(), "senza aggiornamento non si mostra niente")
	var dalla_01 := Novita.da_mostrare("0.1", "0.2")
	controlla(dalla_01.size() == 1 and dalla_01[0]["versione"] == "prototipo 0.2",
		"dalla 0.1 alla 0.2 si mostra la 0.2, che nell'elenco e il prototipo 0.2")
	controlla(Novita.da_mostrare("0.1", "0.3").size() == 2, "due versioni saltate: si mostrano tutte e due")
	controlla(Novita.da_mostrare("0.1", "0.1").is_empty(), "una voce piu nuova del gioco non si mostra")
	# La numerazione riparte dopo la 2.23.0 (R-GEN-445, R-GEN-447): l'ordine e quello dell'elenco.
	controlla(Novita.confronta("1.0.0-alpha.1", "2.23.0") == 1, "la 1.0.0-alpha.1 viene dopo la 2.23.0")
	controlla(Novita.confronta("9.9.9", "1.0.0-alpha.1") == 1, "una versione fuori dall'elenco viene da un gioco piu nuovo")
	var dalla_2_22 := Novita.da_mostrare("2.22.0", "1.0.0-alpha.1")
	controlla(dalla_2_22.size() == 2 and dalla_2_22[0]["versione"] == "1.0.0-alpha.1"
		and dalla_2_22[1]["versione"] == "prototipo 2.23.0",
		"chi aggiorna dalla 2.22.0 alla 1.0.0-alpha.1 vede la 1.0.0-alpha.1 e il prototipo 2.23.0")
	controlla(Novita.titolo("prototipo 2.23.0") == "Prototipo 2.23.0" and Novita.titolo("1.0.0-alpha.1") == "Versione 1.0.0-alpha.1",
		"le versioni di prima si chiamano prototipo (R-GEN-446)")
	var vecchie := 0
	for v in Novita.VERSIONI:
		if String(v["versione"]).begins_with(Novita.PROTOTIPO):
			vecchie += 1
	controlla(Novita.posizione("prototipo 2.23.0") == Novita.VERSIONI.size() - vecchie and Novita.posizione("0.1") == Novita.VERSIONI.size() - 1,
		"le versioni del prototipo stanno tutte in fondo, dalla 2.23.0 alla 0.1")
	var attuale: String = ProjectSettings.get_setting("application/config/version", "")
	controlla(Novita.VERSIONI[0]["versione"] == attuale,
		"la prima voce delle novita (%s) e la versione di project.godot (%s)" % [Novita.VERSIONI[0]["versione"], attuale])
	# Anche il nome della versione dell'APK, nel preset Android, e quello di project.godot: Android lo mostra nelle
	# informazioni dell'app. La versione 2.4.12 era uscita con 2.4.11 (sessione scaletta-passo-9a-4).
	var preset := ConfigFile.new()
	var letto := preset.load("res://export_presets.cfg")
	var nome_android := ""
	for sezione in preset.get_sections():
		if sezione.ends_with(".options") and preset.has_section_key(sezione, "version/name"):
			nome_android = str(preset.get_value(sezione, "version/name"))
	controlla(letto == OK and nome_android == attuale,
		"il nome della versione dell'APK (%s) e la versione di project.godot (%s)" % [nome_android, attuale])
