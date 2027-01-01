extends "res://prove/base_delle_prove.gd"
## Le prove delle righe della tavola del capitolo 2 (prompt 75, sessione 3): le righe della stella di massa
## intermedia e della cattura lenta, le porte dei picchi, la riga del neon con il suo filo, il tecnezio con la
## riga del molibdeno, e quello che dice la scheda di una riga. I numeri attesi li scrive il simulatore nel file dei
## casi (R-GEN-318, A-GEN-088), con tools/cosmo_casi_di_prova.py, e qui si leggono con
## caso("righe_del_capitolo_2/effetti") (le righe accese con i livelli della prova, le porte, la riga del neon),
## caso("righe_del_capitolo_2/intermedia_con_le_righe") e caso("righe_del_capitolo_2/filo_del_neon"). Le chiamate del
## simulatore che li danno sono in tools/cosmo/casi_di_prova/righe_del_capitolo_2.py.

const CL := preload("res://logica/cattura_lenta.gd")


## I totali che danno questi livelli: la soglia per L x L, appena sopra (R-GEN-242).
func _totali(livelli: Dictionary) -> Dictionary:
	var totali := {}
	for e in livelli:
		totali[e] = NumeroGrande.da(Tavola.soglia(e) * livelli[e] * livelli[e] * 1.0001)
	return totali


## I livelli della tavola delle prove degli effetti e della run di intermedia: accendono le righe dell'intermedia e
## della cattura lenta, e la porta dello zirconio alla tappa 1. Stanno nel file dei casi, come i numeri attesi, perche
## gioco e simulatore partano dagli stessi livelli.
func _livelli_intermedia() -> Dictionary:
	return interi(caso("righe_del_capitolo_2/effetti/livelli"))


# ---------- gli effetti (R-COS-535, R-COS-674, R-COS-675) ----------

func prova_degli_effetti() -> void:
	var dal_simulatore: Dictionary = caso("righe_del_capitolo_2/effetti")
	var e := RigheDellaTavola.effetti(_livelli_intermedia())
	# Le righe accese dal simulatore; le altre valgono 1.
	var attese: Dictionary = dal_simulatore["righe"]
	for codice in e["righe"]:
		var atteso: float = attese.get(codice, 1.0)
		controlla(vicini(e["righe"][codice], atteso, 1e-12),
			"riga %s: per %f, il simulatore dice %f" % [codice, e["righe"][codice], atteso])
	var cl: Dictionary = e["cattura_lenta"]
	controlla(vicini(cl["semi"], dal_simulatore["semi"]) and vicini(cl["neutroni"], dal_simulatore["neutroni"]),
		"semi per %f e neutroni per %f, come il simulatore" % [cl["semi"], cl["neutroni"]])
	var quote: Dictionary = dal_simulatore["quota"]
	for el in quote:
		controlla(vicini(cl["quota"].get(el, 1.0), quote[el]), "quota della cattura lenta su %s: %f" % [el, cl["quota"].get(el, 1.0)])
	controlla(cl["aperti"] == dal_simulatore["aperti"], "la porta dello zirconio alla tappa 1 apre niobio, molibdeno e rutenio: %s" % [cl["aperti"]])
	# Prima della tappa: lo zirconio al livello 4 non apre la porta, e le righe della porta valgono 1 (R-COS-675).
	var sotto: Dictionary = dal_simulatore["zirconio_sotto_la_tappa"]
	var prima := _livelli_intermedia()
	prima["zirconio"] = int(sotto["livello"])
	var e2 := RigheDellaTavola.effetti(prima)
	controlla(e2["cattura_lenta"]["aperti"] == sotto["aperti"], "al livello 4 la porta resta chiusa")
	controlla(e2["righe"]["R-COS-461"] == sotto["righe"]["R-COS-461"] and e2["righe"]["R-COS-199"] == sotto["righe"]["R-COS-199"],
		"e le righe del niobio e dello zirconio sul niobio aspettano")
	controlla(vicini(e2["righe"]["R-COS-184"], sotto["righe"]["R-COS-184"]),
		"la riga dello zirconio sul bario no: %f al livello 4" % e2["righe"]["R-COS-184"])
	# Le porte del bario e del piombo.
	var porte: Dictionary = dal_simulatore["porte"]
	var tutte := interi(porte["livelli"])
	var aperte := RigheDellaTavola.porte_aperte(tutte)
	controlla(aperte.size() == porte["aperte"], "con lo zirconio a 10, il bario a 15 e il piombo a 5 tutte e sei le porte sono aperte")
	var aperti: Array = RigheDellaTavola.effetti(tutte)["cattura_lenta"]["aperti"]
	controlla(aperti.size() == porte["aperti"].size() and "bismuto" in aperti and "tallio" in aperti,
		"e la cattura lenta da %d elementi in piu, come il simulatore" % aperti.size())
	# La riga del neon vuole lo stronzio nella Tavola (R-COS-177).
	var riga_del_neon: Dictionary = dal_simulatore["riga_del_neon"]
	var neon := interi(riga_del_neon["livelli"])
	controlla(RigheDellaTavola.effetti(neon, [])["filo"] == riga_del_neon["senza_lo_stronzio"], "senza lo stronzio nella Tavola il filo del neon e spento")
	controlla(vicini(RigheDellaTavola.effetti(neon, ["stronzio"])["filo"], riga_del_neon["con_lo_stronzio"]),
		"con lo stronzio vale %f" % riga_del_neon["con_lo_stronzio"])


# ---------- una run di intermedia con le righe, contro il simulatore ----------

## La prima run di intermedia senza albero, chiusa al 7,5%, con le righe accese da _livelli_intermedia(): la
## cattura lenta ha i semi, i neutroni e le quote delle righe e da anche niobio, molibdeno e rutenio; l'azoto e il
## fluoro hanno le quote dell'intermedia; dal fluoro arriva neon; il tecnezio ha la quota del molibdeno.
func prova_dell_intermedia_con_le_righe() -> void:
	var dal_simulatore: Dictionary = caso("righe_del_capitolo_2/intermedia_con_le_righe")
	var p := _partita_di_oggi()
	p.elementi_totali = _totali(_livelli_intermedia())
	p.classe = Classi.INTERMEDIA
	p.albero.livelli["rotazione"] = 7   # tutti i generatori si comprano da soli (R-COS-2277)
	p.albero.livelli["cattura_auto"] = 1
	# Il nodo Azoto apre l'azoto, che la riga del carbonio alza (R-COS-1453, R-COS-172).
	p.albero.livelli["cno"] = 1
	p._nuova_run()
	var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP)
	p.avanza(t0)
	p.tieni_premuto(t0)
	p.avanza_con_acquisti(100000.0, true)
	controlla(vicini(p.secondi_di_run, dal_simulatore["secondo_della_chiusura"], 1e-6),
		"le righe non cambiano la durata della run: chiusura al secondo %.4f, il simulatore dice %.4f" % [
		p.secondi_di_run, dal_simulatore["secondo_della_chiusura"]])
	controlla(p.livelli[CL.INDICE] == dal_simulatore["livello_della_cattura_lenta"],
		"la cattura lenta e al livello %d, come senza righe" % p.livelli[CL.INDICE])
	var attesi: Dictionary = dal_simulatore["alla_chiusura"]
	for e in attesi:
		controlla(vicini(p.quantita_prodotta(e).a_float(), attesi[e], 1e-6),
			"%s alla chiusura: %s, il simulatore dice %s" % [e, p.quantita_prodotta(e).a_float(), attesi[e]])
	var r := p.fai_reset()
	var nebulosa: Dictionary = r["elementi_dell_esplosione"]
	controlla(vicini(nebulosa.get("tecnezio", NumeroGrande.zero()).a_float(), dal_simulatore["tecnezio"], 1e-6),
		"il tecnezio con la riga del molibdeno: %s, il simulatore dice %s" % [
		nebulosa.get("tecnezio", NumeroGrande.zero()).a_float(), dal_simulatore["tecnezio"]])
	controlla(vicini(nebulosa.get("neon", NumeroGrande.zero()).a_float(), dal_simulatore["neon"], 1e-6),
		"il neon dal fluoro (R-COS-176): %s, il simulatore dice %s" % [nebulosa.get("neon", NumeroGrande.zero()).a_float(), dal_simulatore["neon"]])
	controlla(r["cattura_lenta"].has("niobio") and r["cattura_lenta"].has("rutenio"), "il riepilogo ha anche gli elementi della porta")
	controlla(r["dalle_righe"].has("ittrio") and r["dalle_righe"].has("tecnezio"), "e cio che le righe hanno dato in piu")
	for e in ["niobio", "molibdeno", "rutenio"]:
		controlla(p.album.elementi_visti.has(e) or p.album.coda.has(e), "%s entra nella Tavola" % e)


# ---------- la riga del neon e il suo filo (R-COS-177, R-COS-538) ----------

func prova_del_filo_del_neon() -> void:
	var dal_simulatore: Dictionary = caso("righe_del_capitolo_2/filo_del_neon")
	var livelli := interi(dal_simulatore["livelli"])
	var p := _partita_di_oggi()
	p.elementi_totali = _totali(livelli)
	p._nuova_run()
	controlla(vicini(p.effetti_tavola["righe"]["R-COS-177"], 1.16), "con lo stronzio nella Tavola la riga del neon e accesa")
	_gioca_fino_all_avviso(p)
	controlla(p.filo_del_neon_acceso(), "e al reset della massiccia agisce")
	var ferro := p.quantita_prodotta("ferro").a_float()
	var r := p.fai_reset()
	var esplosione: Dictionary = r["elementi_dell_esplosione"]
	# Il simulatore, con 10.000 di ferro: il filo per 1,16 e le quote delle righe sul filo. Lo zinco ha anche
	# quello dell'esplosione. Il prototipo arriva all'avviso con il ferro appena sopra 10.000: si scala.
	var attesi: Dictionary = dal_simulatore["per_diecimila_di_ferro"]
	for e in attesi:
		var atteso: float = attesi[e] * ferro / 10000.0
		controlla(vicini(esplosione.get(e, NumeroGrande.zero()).a_float(), atteso, 1e-6),
			"%s dal filo del neon: %s, il simulatore dice %s" % [e, esplosione.get(e, NumeroGrande.zero()).a_float(), atteso])
	controlla(vicini(esplosione["zinco"].a_float(), dal_simulatore["zinco"] * ferro / 10000.0, 1e-6),
		"lo zinco dell'esplosione piu quello del filo: %s" % esplosione["zinco"].a_float())
	controlla("Neon-22" in r["voci"], "con la riga del neon accesa arriva il Neon-22 (R-COS-017): %s" % [r["voci"]])
	# Con il nodo Rotazione il filo e quello della stella che ruota: il rame del simulatore con la Rotazione.
	var q := _partita_di_oggi()
	q.elementi_totali = _totali(livelli)
	q.albero.livelli["rotazione"] = 7
	q._nuova_run()
	_gioca_fino_all_avviso(q)
	var ferro_q := q.quantita_prodotta("ferro").a_float()
	var r2 := q.fai_reset()
	controlla(vicini(r2["elementi_dell_esplosione"]["rame"].a_float(), dal_simulatore["rame_con_la_rotazione"] * ferro_q / 10000.0, 1e-6),
		"con la Rotazione il filo ruota: rame %s" % r2["elementi_dell_esplosione"]["rame"].a_float())
	# Senza lo stronzio nella Tavola niente filo e niente Neon-22.
	var s := _partita_di_oggi()
	var senza := livelli.duplicate()
	senza.erase("stronzio")
	s.elementi_totali = _totali(senza)
	s._nuova_run()
	_gioca_fino_all_avviso(s)
	var r3 := s.fai_reset()
	controlla(not r3["elementi_dell_esplosione"].has("rame") and not "Neon-22" in r3["voci"],
		"senza lo stronzio niente filo e niente Neon-22")


# ---------- le schede delle righe ----------

func prova_delle_schede_delle_righe() -> void:
	var p := _partita_di_oggi()
	p.metallicita_totale = NumeroGrande.da(40.0)
	p.elementi_totali = _totali({"zirconio": 4, "niobio": 1, "carbonio": 3})
	p._nuova_run()
	var zr := Tavola.righe(p, "zirconio")
	controlla(zr[0]["accanto"] == "×1,32" and zr[0]["quando"] == "", "la riga dello zirconio sul bario e accesa: %s" % [zr[0]])
	controlla(zr[1]["quando"].begins_with("Si accende alla prima tappa"), "quella sul niobio aspetta la tappa: %s" % zr[1]["quando"])
	controlla(Tavola.righe(p, "niobio")[0]["quando"].begins_with("Agisce quando"), "quella del niobio aspetta la porta")
	controlla(Tavola.righe(p, "neon")[0]["quando"].begins_with("Si accende quando"), "quella del neon aspetta lo stronzio")
	controlla(Tavola.righe(p, "rutenio")[0]["quando"].begins_with("Spenta fino al capitolo 3"), "quella del rutenio e del capitolo 3")
	controlla(Tavola.righe(p, "carbonio")[1]["quando"].begins_with("Si accende alla prima tappa"), "quella del carbonio sui neutroni aspetta la tappa")
	controlla(Tavola.righe(p, "lantanio").is_empty(), "il lantanio non aiuta nessuno (R-COS-472)")
	for e in ["rame", "gallio", "niobio", "bismuto", "tallio"]:
		controlla(Tavola.come_si_ottiene(e) != "", "la scheda dice come si ottiene %s" % e)
		controlla(Tavola.soglia(e) > 0.0, "%s ha la sua soglia" % e)
