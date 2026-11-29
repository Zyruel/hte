extends "res://prove/base_delle_prove.gd"
## Le prove del capitolo 3 (prompt 78, sessione A, versione 2.3.0): l'apertura a metallicita totale 40 con i tre resti
## (R-COS-930), il compagno scelto con la classe (R-COS-562, R-COS-933), la quota d'idrogeno che prende (R-COS-563) e le
## novae della nana bianca, con le voci Nova, Berillio-7 e Sodio-22 e il litio (R-COS-564, R-COS-270, R-COS-273).
##
## I numeri attesi li scrive il simulatore nel file dei casi (R-GEN-318, A-GEN-088), con tools/cosmo_casi_di_prova.py,
## e qui si leggono con caso("capitolo_3/run_con_il_compagno"): per ogni run con il compagno l'avviso e l'idrogeno
## prodotto fino all'avviso, e il secondo della prima nova. Le chiamate del simulatore che li danno sono in
## tools/cosmo/casi_di_prova/capitolo_3.py. Le novae si contano come in partita_dei_capitoli.py: l'idrogeno preso,
## diviso 200, per difetto.

const NANA_CO := Compagno.NANA_CO
const NANA_ONEMG := Compagno.NANA_ONEMG


## Una partita al capitolo 2, a metallicita totale "totale", con una copia delle voci date, prima del primo tap.
func _al_capitolo_2(totale: float, voci: Array) -> Partita:
	var p := Partita.new()
	p.metallicita_totale = NumeroGrande.da(totale)
	p.metallicita_spendibile = NumeroGrande.da(totale)
	for v in voci:
		p.album.copie[v] = 1
	return p


## Gioca una run di stella massiccia accesa fino all'avviso, come il giocatore simulato, e la resetta.
func _run_fino_al_reset(p: Partita) -> Dictionary:
	_gioca_fino_all_avviso(p)
	return p.fai_reset()


func prova_dell_apertura() -> void:
	controlla(Classi.SOGLIA_DEL_CAPITOLO_3 == 40.0, "la soglia del capitolo 3 e 40 (R-COS-930)")
	var resti := ["Stella di neutroni", "Buco nero stellare", NANA_CO]
	# Con i tre resti e la soglia, il reset apre il capitolo 3 e il riepilogo lo annuncia (R-COS-744).
	var p := _al_capitolo_2(40.0, resti)
	controlla(p.capitolo() == 2, "prima del reset il capitolo e il 2")
	var r := _run_fino_al_reset(p)
	controlla(p.capitolo() == 3 and r["capitolo_nuovo"] == 3, "il reset con i tre resti a 40 apre il capitolo 3")
	# Senza il buco nero no, anche sopra la soglia; la nana di ossigeno, neon e magnesio vale come nana bianca.
	var senza := _al_capitolo_2(60.0, ["Stella di neutroni", NANA_CO])
	_run_fino_al_reset(senza)
	controlla(senza.capitolo() == 2, "senza il buco nero il capitolo 3 non si apre")
	var con_la_rara := _al_capitolo_2(40.0, ["Stella di neutroni", "Buco nero stellare", NANA_ONEMG])
	_run_fino_al_reset(con_la_rara)
	controlla(con_la_rara.capitolo() == 3, "la nana bianca di ossigeno, neon e magnesio vale per la nana bianca")
	# Una partita salvata prima della 2.3.0 che ha gia tutto si apre al capitolo 3 quando si carica.
	var vecchia := _al_capitolo_2(45.0, resti).a_dizionario()
	vecchia.erase("capitolo_aperto")
	controlla(Partita.da_dizionario(vecchia).capitolo() == 3, "una partita di prima con i tre resti si carica al capitolo 3")
	# Aperto, resta aperto anche se le copie spariscono (il banco le consumera, sessione B).
	p.album.copie[NANA_CO] = 0
	controlla(p.capitolo() == 3, "il capitolo 3 resta aperto")


func prova_della_scelta_del_compagno() -> void:
	var p := _al_capitolo_2(40.0, ["Stella di neutroni", "Buco nero stellare", NANA_CO])
	controlla(not p.scegli_compagno(NANA_CO), "nel capitolo 2 il compagno non si sceglie")
	p.apri_il_capitolo(3)
	controlla(p.scegli_compagno(NANA_CO) and p.compagno.resto == NANA_CO, "dal capitolo 3 la nana bianca va al posto")
	controlla(not p.scegli_compagno(NANA_ONEMG), "una voce senza copie non va al posto")
	# La stella di neutroni va al posto dalla 2.3.2 (sessione C, la binaria a raggi X).
	controlla(p.scegli_compagno("Stella di neutroni") and p.compagno.resto == "Stella di neutroni",
		"la stella di neutroni va al posto")
	p.scegli_compagno(NANA_CO)
	controlla(not p.scegli_compagno("Buco nero stellare"), "il buco nero non ha un posto (R-COS-933)")
	controlla(p.quota_del_compagno() == 0.1 and vicini(p.idrogeno_libero(), 0.9), "il compagno prende il 10% dell'idrogeno")
	# Dopo il primo tap la run e partita: il compagno resta quello (R-COS-562).
	p.tocca()
	controlla(not p.scegli_compagno(""), "a run partita il compagno non cambia")
	# Il compagno resta per le run dopo (R-COS-267).
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	controlla(p.compagno.resto == NANA_CO, "dopo il reset il compagno resta al suo posto")
	controlla(p.scegli_compagno("") and p.quota_del_compagno() == 0.0, "Nessuno: la stella tiene tutto il suo idrogeno")


## R-COS-951 (scelta di design del 2026-11-25): scegliendo una classe che non e la molto massiccia, la stella di
## neutroni lascia il posto, che torna a Nessuno; le nane bianche restano, e la si puo rimettere con ogni classe.
func prova_della_stella_di_neutroni_che_torna_a_nessuno() -> void:
	var p := _al_capitolo_2(40.0, ["Stella di neutroni", "Buco nero stellare", NANA_CO])
	p.apri_il_capitolo(3)
	controlla(p.scegli_classe(Classi.MOLTO_MASSICCIA) and p.scegli_compagno("Stella di neutroni"),
		"la stella di neutroni va al posto con la molto massiccia")
	controlla(p.scegli_classe(Classi.MOLTO_MASSICCIA) and p.compagno.resto == "Stella di neutroni",
		"con la molto massiccia la stella di neutroni resta al posto")
	controlla(p.scegli_classe(Classi.MASSICCIA) and p.compagno.resto == "" and p.quota_del_compagno() == 0.0,
		"scegliendo la massiccia il posto torna a Nessuno")
	controlla(p.scegli_compagno("Stella di neutroni") and p.compagno.resto == "Stella di neutroni",
		"con la massiccia la stella di neutroni si puo rimettere")
	controlla(p.scegli_classe(Classi.INTERMEDIA) and p.compagno.resto == "",
		"scegliendo l'intermedia il posto torna a Nessuno")
	p.scegli_compagno(NANA_CO)
	controlla(p.scegli_classe(Classi.MASSICCIA) and p.compagno.resto == NANA_CO, "la nana bianca resta al posto")


## La prima run con la nana bianca di carbonio e ossigeno, contro il simulatore: l'avviso arriva piu tardi, perche il
## compagno prende il 10% dell'idrogeno, e le novae sono l'idrogeno preso diviso 200.
func prova_della_run_con_il_compagno() -> void:
	var dal_simulatore: Dictionary = caso("capitolo_3/run_con_il_compagno")
	# Per ogni run della massiccia: [cno, innesco, arricchimento, secondo dell'avviso, idrogeno della run].
	var casi := []
	for run in dal_simulatore["massiccia"]:
		casi.append([int(run["nodi"][0]), int(run["nodi"][1]), int(run["nodi"][2]), run["secondo_dell_avviso"], run["idrogeno"]])
	for atteso in casi:
		var p := _partita_con({"cno": atteso[0], "innesco": atteso[1], "arricchimento": atteso[2]})
		p.metallicita_totale = NumeroGrande.da(40.0)
		p.apri_il_capitolo(3)
		p.album.copie[NANA_CO] = 1
		p.scegli_compagno(NANA_CO)
		var novae_viste := [0]
		p.nova.connect(func(esito): novae_viste[0] += esito["novae"])
		var secondi := _gioca_fino_all_avviso(p)
		controlla(vicini(secondi, atteso[3], 1e-6), "con il compagno (CNO %d, innesco %d, arricchimento %d) l'avviso al secondo %.4f, il simulatore dice %.4f" % [
			atteso[0], atteso[1], atteso[2], secondi, atteso[3]])
		var idrogeno := p.quantita_prodotta("idrogeno").a_float()
		controlla(vicini(idrogeno, atteso[4], 1e-6), "idrogeno della run %.3f, il simulatore dice %.3f" % [idrogeno, atteso[4]])
		var attese := int(floorf(atteso[4] * 0.1 / 200.0))
		controlla(p.compagno.novae_della_run == attese and novae_viste[0] == attese,
			"%d novae nella run, il simulatore ne conta %d" % [p.compagno.novae_della_run, attese])
		controlla(vicini(p.compagno.idrogeno_accumulato, atteso[4] * 0.1 - attese * 200.0, 1e-6),
			"l'idrogeno sulla nana bianca che aspetta la prossima nova")
		controlla(p.album.copie_di("Nova") == attese + 0 and p.album.copie_di("Berillio-7") == attese,
			"una Nova e un berillio-7 a ogni nova")
		controlla(p.album.copie_di("Sodio-22") == 0, "la nana di carbonio e ossigeno non da il sodio-22")
		controlla(vicini(p.elementi_totali["litio"].a_float(), attese * 200.0 * 1.4e-4, 1e-9),
			"il litio delle novae: 1,4 × 10⁻⁴ per unita di idrogeno preso")
		# Il disponibile dell'idrogeno e il 90% del prodotto, piu la scorta, meno lo speso.
		var speso: float = p.speso.get("idrogeno", NumeroGrande.zero()).a_float()
		controlla(vicini(p.disponibile("idrogeno").a_float(), idrogeno * 0.9 - speso, 1e-9), "il disponibile senza la parte del compagno")
		var r := p.fai_reset()
		controlla(r["novae"] == attese and r["compagno"] == NANA_CO, "il riepilogo dice le novae della run")
		controlla(p.compagno.novae_della_run == 0 and p.compagno.novae_totali == attese, "la run nuova riparte da zero novae")
	# La stella molto massiccia con il compagno: la sua prima run, senza albero.
	var molto_massiccia: Dictionary = dal_simulatore["molto_massiccia"]
	var mm := _partita_con({})
	mm.classe = Classi.MOLTO_MASSICCIA
	mm._nuova_run()
	mm.metallicita_totale = NumeroGrande.da(40.0)
	mm.apri_il_capitolo(3)
	mm.album.copie[NANA_CO] = 1
	mm.scegli_compagno(NANA_CO)
	var sec_mm := _gioca_fino_all_avviso(mm)
	controlla(vicini(sec_mm, molto_massiccia["secondo_dell_avviso"], 1e-6),
		"la molto massiccia con il compagno: avviso al secondo %.4f, il simulatore dice %.4f" % [sec_mm, molto_massiccia["secondo_dell_avviso"]])
	# Le novae dall'idrogeno della run di molto massiccia del simulatore (prima del 2026-11-26 la prova usava quello della
	# massiccia, che nel simulatore e uguale).
	controlla(mm.compagno.novae_della_run == int(floorf(molto_massiccia["idrogeno"] * 0.1 / 200.0)), "e le sue novae come nel simulatore")
	# La prima nova: quando l'idrogeno prodotto arriva a 2.000, al secondo del simulatore.
	var prima_nova: float = dal_simulatore["secondo_della_prima_nova"]
	var q := _partita_con({})
	q.metallicita_totale = NumeroGrande.da(40.0)
	q.apri_il_capitolo(3)
	q.album.copie[NANA_CO] = 1
	q.scegli_compagno(NANA_CO)
	_gioca_fino_a(q, prima_nova - 0.01)
	controlla(q.compagno.novae_totali == 0, "un attimo prima del secondo %.2f nessuna nova" % prima_nova)
	_gioca_fino_a(q, prima_nova + 0.01)
	controlla(q.compagno.novae_totali == 1, "al secondo %.2f la prima nova, come nel simulatore" % prima_nova)


## Gioca come il giocatore simulato fino al secondo di run "fino", senza passarlo.
func _gioca_fino_a(p: Partita, fino: float) -> void:
	if p.fase == Partita.Fase.INNESCO:
		var t0 := R.SOGLIA_DI_INNESCO / (R.TAP_AL_SECONDO * p.albero.idrogeno_per_tap(R.IDROGENO_PER_TAP))
		p.avanza(t0)
		p.tieni_premuto(t0)
	for passo in 100000:
		_compra_come_il_simulatore(p)
		var resto := fino - p.secondi_di_run
		if resto <= 0.0:
			break
		p.avanza(minf(_prossimo_evento(p), resto))


func prova_della_nana_rara() -> void:
	var p := _partita_con({})
	p.metallicita_totale = NumeroGrande.da(40.0)
	p.apri_il_capitolo(3)
	p.album.copie[NANA_ONEMG] = 1
	controlla(p.scegli_compagno(NANA_ONEMG), "la nana di ossigeno, neon e magnesio va al posto")
	_gioca_fino_all_avviso(p)
	var novae := p.compagno.novae_della_run
	# Le novae della prima run di massiccia senza albero, dall'idrogeno del simulatore.
	var attese := int(floorf(caso("capitolo_3/run_con_il_compagno/massiccia")[0]["idrogeno"] * 0.1 / 200.0))
	controlla(novae == attese and p.album.copie_di("Sodio-22") == novae and p.album.copie_di("Berillio-7") == 0,
		"la nana rara da il sodio-22 a ogni nova, non il berillio-7")
	controlla(vicini(p.elementi_totali["litio"].a_float(), novae * 200.0 * 1.4e-5, 1e-9), "con la nana rara un decimo del litio")


## La riga dell'idrogeno (R-COS-168) moltiplica l'idrogeno che arriva al compagno, senza toglierne di piu alla stella:
## al tetto, il doppio delle novae e la stessa run.
func prova_della_riga_dell_idrogeno() -> void:
	var p := _partita_con({})
	p.metallicita_totale = NumeroGrande.da(40.0)
	p.apri_il_capitolo(3)
	p.album.copie[NANA_CO] = 1
	p.scegli_compagno(NANA_CO)
	# Tanto idrogeno nella Tavola da portare la riga al tetto: le righe si rileggono a ogni run nuova.
	p.elementi_totali["idrogeno"] = NumeroGrande.da(1e12)
	p._nuova_run()
	var m: float = p.effetti_tavola["righe"]["R-COS-168"]
	controlla(m == RigheDellaTavola.TETTO, "con tanto idrogeno la riga dell'idrogeno e al tetto: per %s" % m)
	var secondi := _gioca_fino_all_avviso(p)
	# La prima run di massiccia senza albero con il compagno, nel simulatore senza la riga.
	var senza_riga: Dictionary = caso("capitolo_3/run_con_il_compagno/massiccia")[0]
	controlla(vicini(secondi, senza_riga["secondo_dell_avviso"], 1e-6), "la riga non cambia la run della stella")
	controlla(p.compagno.novae_della_run == int(floorf(senza_riga["idrogeno"] * 0.1 * 2.0 / 200.0)),
		"la riga dell'idrogeno al tetto raddoppia l'idrogeno preso: %d novae" % p.compagno.novae_della_run)


func prova_dell_offline_e_del_salvataggio() -> void:
	# Offline con il Reset automatico e la Rotazione le run intere vanno avanti, e le novae anche.
	var p := _partita_con({"reset_auto": 1, "rotazione": 1})
	p.metallicita_totale = NumeroGrande.da(40.0)
	p.apri_il_capitolo(3)
	p.album.copie[NANA_CO] = 1
	p.scegli_compagno(NANA_CO)
	var esito := p.gioca_offline(3000.0)
	controlla(esito["supernove"].size() >= 1 and esito["novae"] > 0 and esito["novae"] == p.compagno.novae_totali,
		"offline le novae continuano: %d, con %d reset" % [esito["novae"], esito["supernove"].size()])
	# Il salvataggio tiene il compagno, l'idrogeno che aspetta la nova e il capitolo aperto.
	var copia := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario())))
	controlla(copia.compagno.resto == NANA_CO and copia.capitolo() == 3, "il compagno e il capitolo 3 si salvano")
	controlla(vicini(copia.compagno.idrogeno_accumulato, p.compagno.idrogeno_accumulato), "l'idrogeno sulla nana bianca si salva")
	controlla(copia.compagno.novae_totali == p.compagno.novae_totali, "le novae fatte si salvano")
