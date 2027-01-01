extends "res://prove/base_delle_prove.gd"
## Le prove dei quattro nodi nuovi dei capitoli dal 3 al 6 (prompt 127, R-COS-1862 - R-COS-1867): Esplosioni ricche, Gas
## riciclato, Disco massiccio e Polvere della zona fredda contro il simulatore. I numeri attesi li scrive il simulatore
## (tools/cosmo/casi_di_prova/nodi_nuovi.py), e qui si leggono con caso("nodi_nuovi/..."). La partita intera del
## frettoloso, con i nodi comprati dal giocatore simulato, e confrontata nelle prove dei capitoli e dell'albero degli
## elementi: i casi di quei file si rigiocano con i nodi accesi di base.

## Quanti secondi dall'accensione parte la run del Sole nei casi del simulatore (T0_DEL_SOLE di nodi_nuovi.py): il simulatore
## conta dal secondo 20, il gioco dall'accensione, e i tempi si confrontano con questa differenza.
const T0_DEL_SOLE := 20.0


func _albero(nodi: Dictionary) -> Albero:
	var a := Albero.new()
	for id in nodi:
		a.livelli[id] = int(nodi[id])
	return a


# ---------- i numeri ----------

## La forma dei quattro nodi: nome, capitolo, tre livelli, i costi extra (R-COS-1866), il passo e le soglie dei tratti.
func prova_dei_numeri_dei_nodi_nuovi() -> void:
	var n: Dictionary = caso("nodi_nuovi/numeri")
	controlla(vicini(Albero.PASSO_DEI_NODI_DI_CAPITOLO, float(n["passo"])), "il passo e 1,25 come per gli altri nodi di capitolo")
	controlla(vicini(Classi.SOGLIA_DEL_CAPITOLO_4, float(n["soglia_capitolo_4"])), "la soglia del capitolo 4, dove finisce Esplosioni ricche")
	controlla(vicini(Capitolo4.SOGLIA_POLVERE, float(n["soglia_capitolo_5"])), "la soglia Polvere, dove finisce Gas riciclato")
	for id in n["nodi"]:
		var x: Dictionary = n["nodi"][id]
		var dati := Albero.dati_del_nodo(id)
		controlla(not dati.is_empty() and dati["nome"] == x["nome"], "%s c'e, con il suo nome" % id)
		controlla(int(dati.get("dal_capitolo", 0)) == int(x["dal_capitolo"]), "%s c'e dal capitolo %d" % [id, int(x["dal_capitolo"])])
		controlla(Albero.livello_massimo(id) == int(x["livelli"]), "%s ha %d livelli" % [id, int(x["livelli"])])
		var attesi: Array = x["costi"]
		var nostri := Albero.costi_del_nodo(id)
		controlla(nostri.size() == attesi.size(), "%s ha i costi del simulatore" % id)
		for i in mini(nostri.size(), attesi.size()):
			controlla(int(nostri[i]) == int(attesi[i]), "%s, livello %d: costa %d come nel simulatore (R-COS-1866)" % [id, i + 1, int(attesi[i])])
		# La riga dell'albero, con il codice della regola e il nodo del capitolo come genitore.
		var riga := Albero.nodo_dell_albero(id)
		controlla(not riga.is_empty() and int(riga.get("acquisti", 1)) == int(x["livelli"]), "%s e una riga dell'albero, con tanti acquisti quanti livelli" % id)
		controlla(String(riga.get("codice", "")).begins_with("R-COS-18"), "%s ha il codice della sua regola" % id)
	# La B degli altri nodi non cambia (i quattro nodi sono extra, come Alone in crescita, R-COS-1866): lo dicono i costi dei nodi
	# di prima, che le prove dei capitoli 5 e 6 confrontano con il simulatore.
	for id in ["linea_della_neve", "nebulosa_massiccia"]:
		controlla(Albero.costi_del_nodo(id)[0] == Albero._al_intero(Albero.base_dei_costi(5)), "%s costa la B, senza i nodi nuovi" % id)


# ---------- Esplosioni ricche e Gas riciclato ----------

## Il moltiplicatore della metallicita della run, per ogni livello e ogni metallicita totale, dentro e fuori dal tratto.
func prova_del_fattore_della_resa() -> void:
	for r in caso("nodi_nuovi/resa_dei_livelli"):
		for l in r["livelli"]:
			var a := _albero({r["nodo"]: int(l["livello"])})
			var dove := "%s a livello %d, con totale %s" % [r["nodo"], int(l["livello"]), r["totale"]]
			controlla(vicini(a.fattore_della_resa_dei_nodi(float(r["totale"])), float(l["moltiplicatore"])), "%s, il moltiplicatore" % dove)
	# I due nodi insieme non si sommano: stanno in tratti diversi.
	var tutti_e_due := _albero({"esplosioni_ricche": 2, "gas_riciclato": 2})
	controlla(vicini(tutti_e_due.fattore_della_resa_dei_nodi(100.0), 1.5625), "sotto la soglia del capitolo 4 vale Esplosioni ricche")
	controlla(vicini(tutti_e_due.fattore_della_resa_dei_nodi(1000.0), 1.5625), "tra le due soglie vale Gas riciclato")
	controlla(vicini(tutti_e_due.fattore_della_resa_dei_nodi(Capitolo4.SOGLIA_POLVERE), 1.0), "oltre la soglia Polvere non vale nessuno dei due")
	controlla(vicini(Albero.new().fattore_della_resa_dei_nodi(100.0), 1.0), "senza i nodi il fattore e 1")


## La scheda del fosforo e quella del ferro dicono la metallicita al minuto che i venti danno davvero, con il fattore
## di Esplosioni ricche, come il reset: il nodo dei venti al livello 1, con metallicita totale 0.
func prova_dei_venti_nella_scheda_con_la_resa() -> void:
	var p := Partita.new()
	p.albero.livelli["venti"] = 1
	p.albero.livelli["esplosioni_ricche"] = 2
	var prima := NumeroGrande.da(Albero.VENTI_AL_MINUTO * 1.5625).testo()
	var dopo := NumeroGrande.da(Albero.VENTI_AL_MINUTO * 2.0 * 1.5625).testo()
	for elemento in ["fosforo", "ferro"]:
		var c := EffettiDegliElementi.coppia(p, elemento)
		controlla(c.get("prima", "") == prima and c.get("dopo", "") == dopo,
			"la scheda del %s conta Esplosioni ricche: %s invece di %s e %s" % [elemento, c, prima, dopo])
	# Il foglio del nodo dice invece il numero del nodo da solo.
	var con: Dictionary = TestiDellAlbero.numeri_dell_effetto("venti", 1, p.albero)
	p.albero.livelli.erase("esplosioni_ricche")
	var senza: Dictionary = TestiDellAlbero.numeri_dell_effetto("venti", 1, p.albero)
	controlla(con == senza, "il foglio del nodo Venti non cambia con Esplosioni ricche: %s e %s" % [con, senza])


# ---------- Disco massiccio e Polvere della zona fredda ----------

## Il disco e la run del Sole con il nodo a ogni livello, contro il simulatore: la polvere al secondo, i secondi dell'ultimo
## gigante e della Terra.
func prova_del_disco_e_della_run_del_sole() -> void:
	for r in caso("nodi_nuovi/disco_dei_livelli"):
		var effetto := "disco" if r["nodo"] == "disco_massiccio" else "zona_fredda"
		for l in r["livelli"]:
			var nodi := {r["nodo"]: int(l["livello"])}
			var ef := _albero(nodi).effetti_del_disco()
			var dove := "%s a livello %d" % [r["nodo"], int(l["livello"])]
			controlla(vicini(float(ef.get(effetto, 1.0)), float(l["moltiplicatore"])), "%s, il moltiplicatore" % dove)
			var disco := Disco.new()
			disco.prepara(Classi.MASSICCIA, float(r["totale_del_disco"]), false, {}, ef)
			controlla(vicini(disco.polvere_al_secondo, float(l["polvere_al_secondo_del_disco"])), "%s, la polvere al secondo del disco" % dove)
			var sole := RunDelSole.new()
			sole.prepara(float(r["totale_del_sole"]), {}, ef)
			controlla(vicini(sole.polvere_al_secondo, float(l["polvere_al_secondo_del_sole"])), "%s, la polvere al secondo della run del Sole" % dove)
			_gioca_la_run_del_sole(sole, float(l["completata"]) - T0_DEL_SOLE + 1.0)
			controlla(vicini(sole.fine_dei_giganti, float(l["fine_giganti"]) - T0_DEL_SOLE, 1e-7),
				"%s, l'ultimo gigante al secondo del simulatore (%f, %f)" % [dove, sole.fine_dei_giganti, float(l["fine_giganti"]) - T0_DEL_SOLE])
			controlla(sole.fatti.has("Terra") and vicini(float(sole.fatti["Terra"]), float(l["terra"]) - T0_DEL_SOLE, 1e-7),
				"%s, la Terra al secondo del simulatore" % dove)
			controlla(vicini(sole.completata_al, float(l["completata"]) - T0_DEL_SOLE, 1e-7), "%s, il completamento" % dove)


## Gioca una run del Sole come il giocatore simulato, senza pause: la zona attiva compra appena puo; si avanza di evento in
## evento, un acquisto o un corpo.
func _gioca_la_run_del_sole(r: RunDelSole, fino: float) -> void:
	for passo in 100000:
		r.compra_da_solo()
		if r.secondi >= fino:
			break
		var attesa := minf(r.secondi_al_prossimo_corpo(), r.secondi_al_prossimo_acquisto())
		attesa = minf(attesa * (1.0 + 1e-12) + 1e-9, fino - r.secondi)
		r.avanza(maxf(attesa, 1e-9))


## La polvere della zona fredda vale solo fino all'ultimo gigante (R-COS-1865): dopo, la zona calda riceve la polvere di prima.
func prova_della_polvere_fino_ai_giganti() -> void:
	var r := RunDelSole.new()
	r.prepara(6000.0, {}, _albero({"polvere_della_zona_fredda": 2}).effetti_del_disco())
	controlla(vicini(r.polvere_al_secondo_adesso(), r.polvere_al_secondo * 1.5625), "prima dei giganti la polvere e per 1,25 al quadrato")
	r.fine_dei_giganti = 100.0
	controlla(vicini(r.polvere_al_secondo_adesso(), r.polvere_al_secondo), "dopo i giganti la polvere e quella di prima")


# ---------- il salvataggio e i testi ----------

## Un salvataggio di prima, senza i nodi, si legge ancora: i quattro nodi sono a livello 0, e non si pagano da soli. La run del
## Sole di prima, senza il fattore della zona fredda, vale 1.
func prova_del_salvataggio_di_prima() -> void:
	var a := Albero.da_dizionario({"livelli": {"linea_della_neve": 1}, "pronti": []})
	for id in ["esplosioni_ricche", "gas_riciclato", "disco_massiccio", "polvere_della_zona_fredda"]:
		controlla(a.livello(id) == 0, "%s e a livello 0 in un salvataggio di prima" % id)
	controlla(vicini(a.fattore_della_resa_dei_nodi(100.0), 1.0) and not a.effetti_del_disco().has("disco")
		and not a.effetti_del_disco().has("zona_fredda"), "senza i nodi nessun effetto cambia")
	var vecchia := RunDelSole.new()
	vecchia.prepara(6000.0, {})
	var d := vecchia.a_dizionario()
	d.erase("polvere_fino_ai_giganti")
	var letta := RunDelSole.da_dizionario(d)
	controlla(vicini(letta.polvere_fino_ai_giganti, 1.0), "una run del Sole salvata prima del nodo si legge con il fattore 1")
	var di_nuovo := RunDelSole.da_dizionario(RunDelSole.new().a_dizionario())
	controlla(vicini(di_nuovo.polvere_fino_ai_giganti, 1.0), "il fattore passa dal salvataggio")
	var con_il_nodo := RunDelSole.new()
	con_il_nodo.prepara(6000.0, {}, _albero({"polvere_della_zona_fredda": 3}).effetti_del_disco())
	var riletta := RunDelSole.da_dizionario(con_il_nodo.a_dizionario())
	controlla(vicini(riletta.polvere_fino_ai_giganti, 1.953125), "il fattore del nodo passa dal salvataggio")


## I testi dei quattro nodi: il testo breve e il testo con il numero di adesso, senza segnaposto rimasti.
func prova_dei_testi_dei_nodi_nuovi() -> void:
	for id in ["esplosioni_ricche", "gas_riciclato", "disco_massiccio", "polvere_della_zona_fredda"]:
		controlla(TestiDellAlbero.perche(id) == "", "%s non ha un perche, che ripeterebbe l'effetto" % id)
		var testo := TestiDellAlbero.effetto_del_nodo(id, 2)
		controlla(testo != "" and not testo.contains("{ora}") and testo.contains("×"), "%s ha il testo dell'effetto con il numero: %s" % [id, testo])
