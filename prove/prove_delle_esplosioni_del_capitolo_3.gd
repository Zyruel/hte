extends "res://prove/base_delle_prove.gd"
## Le prove delle coppie e delle esplosioni del capitolo 3 fuori dal banco (prompt 78, sessione C, versione 2.3.2): la
## binaria a raggi X (R-COS-262, R-COS-045), la Supernova magnetorotazionale con la Magnetar (R-COS-264, R-COS-266,
## R-COS-545, R-COS-568) e il Lampo gamma e onda gravitazionale con il suo nodo (R-COS-340, R-COS-911, R-COS-912,
## R-COS-915, R-COS-917).
##
## I numeri attesi li scrive il simulatore nel file dei casi (R-GEN-318, A-GEN-088), con tools/cosmo_casi_di_prova.py,
## e qui si leggono con caso("esplosioni_del_capitolo_3/magnetorotazionale") (gli elementi di una Supernova
## magnetorotazionale) e caso("esplosioni_del_capitolo_3/lampo_dopo_la_terza") e ".../lampo_dopo_la_quinta" (gli
## elementi di un Lampo: la quota della kilonova del parametro, per la riga dell'ossigeno, degli elementi della kilonova
## che sono nei totali). Le chiamate del simulatore che li danno sono in
## tools/cosmo/casi_di_prova/esplosioni_del_capitolo_3.py.

const E3 := preload("res://logica/esplosioni_del_capitolo_3.gd")
const NANA_CO := Compagno.NANA_CO
const NEUTRONI := Compagno.STELLA_DI_NEUTRONI
const LAMPO := EsplosioniDelCapitolo3.LAMPO


## Una partita al capitolo 3, a metallicita totale "totale", con questi nodi e queste copie, prima del primo tap.
func _al_capitolo_3(totale: float, nodi: Dictionary, copie: Dictionary) -> Partita:
	var p := _partita_con(nodi)
	p.metallicita_totale = NumeroGrande.da(totale)
	p.metallicita_spendibile = NumeroGrande.da(totale)
	p.apri_il_capitolo(3)
	for v in copie:
		p.album.copie[v] = copie[v]
	p.album.caso.seed = 78
	return p


## Il primo tocco della run: da qui la run e partita.
func _primo_tocco(p: Partita) -> void:
	p.tocca()


## Confronta gli elementi del gioco con quelli del simulatore, uno per uno: un elemento che manca nel gioco e una prova
## fallita, non un errore che ferma le prove.
func _uguali_al_simulatore(elementi: Dictionary, attesi: Dictionary, cosa: String) -> void:
	for e in attesi:
		controlla(elementi.has(e) and vicini(elementi[e], attesi[e], 1e-12), "%s: %s %s, il simulatore dice %s" % [
			cosa, e, elementi.get(e, "assente"), attesi[e]])


func prova_dei_numeri_del_simulatore() -> void:
	var attesi: Dictionary = caso("esplosioni_del_capitolo_3/magnetorotazionale")
	var mr := E3.elementi_della_magnetorotazionale()
	controlla(mr.size() == attesi.size(), "la Supernova magnetorotazionale da %d elementi, come il simulatore" % mr.size())
	_uguali_al_simulatore(mr, attesi, "la Supernova magnetorotazionale")
	# Il Lampo dopo la terza kilonova, con tutti i suoi 27 elementi nei totali e la riga dell'ossigeno al livello 1
	# (1 + 0,08): un decimo della materia, divisa come la kilonova.
	var terza: Dictionary = caso("esplosioni_del_capitolo_3/lampo_dopo_la_terza")
	var totali := {}
	for e in Banco.elementi_della_kilonova(int(terza["kilonove"])):
		totali[e] = NumeroGrande.da(1.0)
	var lampo := E3.elementi_del_lampo(int(terza["kilonove"]), totali, terza["riga_dell_ossigeno"])
	var attesi_lampo: Dictionary = terza["elementi"]
	controlla(lampo.size() == attesi_lampo.size(), "il Lampo dopo la terza kilonova da i %d elementi aperti, non %d" % [
		attesi_lampo.size(), lampo.size()])
	_uguali_al_simulatore(lampo, attesi_lampo, "il Lampo")
	var somma := 0.0
	for e in lampo:
		somma += lampo[e]
	controlla(vicini(somma, 520.0 * 0.1 * 1.08), "il Lampo porta un decimo della materia di una kilonova, per la riga")
	# Non apre elementi nuovi (R-COS-268): un elemento del gruppo che non e nei totali non arriva, nemmeno l'oro, che e
	# comune (R-COS-129); il plutonio della quinta kilonova si.
	totali.erase("tellurio")
	controlla(not E3.elementi_del_lampo(3, totali, 1.0).has("tellurio"), "il Lampo non apre elementi nuovi")
	var quinta: Dictionary = caso("esplosioni_del_capitolo_3/lampo_dopo_la_quinta")
	var cinque := {}
	for e in Banco.elementi_della_kilonova(int(quinta["kilonove"])):
		cinque[e] = NumeroGrande.da(1.0)
	for e in quinta["fuori_dai_totali"]:
		cinque.erase(e)
	var l5 := E3.elementi_del_lampo(int(quinta["kilonove"]), cinque, quinta["riga_dell_ossigeno"])
	controlla(not l5.has("oro") and l5.size() == quinta["elementi"].size(),
		"il Lampo dopo la quinta kilonova, con l'oro fuori dai totali, ha %d elementi come il simulatore" % l5.size())
	_uguali_al_simulatore(l5, quinta["elementi"], "il Lampo dopo la quinta kilonova, con l'oro fuori dai totali")


## Il riepilogo della Supernova magnetorotazionale dice solo cio che entra nei totali: un elemento chiuso nell'albero non
## arriva (R-COS-1440), e senza nessun elemento aperto la frase non ha un elenco vuoto.
func prova_della_magnetorotazionale_con_elementi_chiusi() -> void:
	var p := _al_capitolo_3(60.0, {}, {})
	p.albero.livelli["europio"] = 0
	var riepilogo := {}
	E3.dopo_il_reset(p, [E3.MAGNETOROTAZIONALE], riepilogo)
	var detti: Dictionary = riepilogo["elementi_della_magnetorotazionale"]
	controlla(not detti.has("europio") and detti.has("oro"), "il riepilogo dice solo gli elementi entrati: %s" % [detti.keys()])
	var senza := Nomi.senza_segni(PaginaDellaFine.frase_della_magnetorotazionale({}))
	controlla(senza.ends_with("magnetar."), "senza elementi la frase non ha l'elenco: %s" % senza)
	var con := Nomi.senza_segni(PaginaDellaFine.frase_della_magnetorotazionale(detti))
	controlla(con.begins_with(senza) and " Nella Tavola: " in con, "con gli elementi li dice dopo: %s" % con)


func prova_della_binaria() -> void:
	# La stella di neutroni si mette al posto dalla 2.3.2.
	var p := _al_capitolo_3(60.0, {}, {NEUTRONI: 1, "Buco nero stellare": 1})
	controlla(p.puo_scegliere_il_compagno(NEUTRONI), "la stella di neutroni si mette al posto")
	p.scegli_classe(Classi.MOLTO_MASSICCIA)
	p.scegli_compagno(NEUTRONI)
	controlla(E3.binaria(p), "la molto massiccia con la stella di neutroni al posto e la binaria a raggi X")
	controlla(p.quota_del_compagno() == Compagno.QUOTA, "la stella di neutroni prende la sua quota d'idrogeno")
	var nova := [0]
	p.nova.connect(func(_e): nova[0] += 1)
	_gioca_fino_all_avviso(p)
	controlla(nova[0] == 0 and p.compagno.novae_della_run == 0, "la stella di neutroni non fa novae")
	var r := p.fai_reset()
	controlla(E3.BINARIA in r["voci"] and p.album.copie_di(E3.BINARIA) == 1, "al reset arriva la binaria a raggi X")
	controlla(p.compagno.resto == NEUTRONI and p.classe == Classi.MOLTO_MASSICCIA, "compagno e classe restano per la run dopo")
	# Una seconda run: un'altra copia, una a run.
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	controlla(p.album.copie_di(E3.BINARIA) == 2, "una copia della binaria a ogni run")
	# Con la stella massiccia la stella di neutroni prende idrogeno e non da la binaria (proposta di Claude).
	var m := _al_capitolo_3(60.0, {}, {NEUTRONI: 1})
	m.scegli_compagno(NEUTRONI)
	controlla(not E3.binaria(m) and m.quota_del_compagno() == Compagno.QUOTA, "con la massiccia niente binaria, ma la quota si")
	_gioca_fino_all_avviso(m)
	var rm := m.fai_reset()
	controlla(not E3.BINARIA in rm["voci"], "il reset della massiccia non da la binaria")
	# Una molto massiccia senza la stella di neutroni conta un'occasione andata a vuoto, per la sagoma (R-GEN-160).
	var senza := _al_capitolo_3(60.0, {}, {NANA_CO: 1, "Buco nero stellare": 1})
	senza.scegli_classe(Classi.MOLTO_MASSICCIA)
	senza.scegli_compagno(NANA_CO)
	_gioca_fino_all_avviso(senza)
	senza.fai_reset()
	controlla(senza.album.copie_di(E3.BINARIA) == 0 and senza.album.falliti.get(E3.BINARIA, 0) == 1,
		"senza la stella di neutroni la binaria non arriva, e conta un'occasione a vuoto")


func prova_della_magnetorotazionale() -> void:
	controlla(vicini(Album.new().probabilita(E3.MAGNETOROTAZIONALE), 0.005), "la partenza della Supernova magnetorotazionale e 0,5%")
	# Senza il nodo Rotazione nessun tentativo (R-COS-264).
	var senza := _al_capitolo_3(60.0, {}, {})
	controlla(not E3.magnetorotazionale_possibile(senza), "senza il nodo Rotazione non puo uscire")
	_gioca_fino_all_avviso(senza)
	senza.fai_reset()
	controlla(senza.album.falliti.get(E3.MAGNETOROTAZIONALE, 0) == 0, "senza il nodo Rotazione nessun tentativo")
	# Prima del capitolo 3 nemmeno con il nodo.
	var prima := _partita_con({"rotazione": 1})
	controlla(not E3.magnetorotazionale_possibile(prima), "prima del capitolo 3 non puo uscire")
	_gioca_fino_all_avviso(prima)
	prima.fai_reset()
	controlla(prima.album.falliti.get(E3.MAGNETOROTAZIONALE, 0) == 0, "prima del capitolo 3 nessun tentativo")
	# Con il nodo, un tentativo a reset di massiccia; con la garanzia piena arriva.
	var p := _al_capitolo_3(60.0, {"rotazione": 1}, {})
	controlla(E3.magnetorotazionale_possibile(p), "dal capitolo 3, con il nodo Rotazione, puo uscire")
	p.album.falliti[E3.MAGNETOROTAZIONALE] = 20
	p.album.falliti["Magnetar"] = 7
	var europio_prima: float = p.elementi_totali.get("europio", NumeroGrande.zero()).a_float()
	var magnetar_prima := p.album.copie_di("Magnetar")
	_gioca_fino_all_avviso(p)
	var r := p.fai_reset()
	controlla(E3.MAGNETOROTAZIONALE in r["voci"] and p.album.copie_di(E3.MAGNETOROTAZIONALE) == 1,
		"con la garanzia piena arriva la Supernova magnetorotazionale")
	controlla(r["nome"] == E3.MAGNETOROTAZIONALE, "il riepilogo prende il suo nome")
	controlla(p.album.copie_di("Magnetar") >= magnetar_prima + 1 and p.album.falliti.get("Magnetar", 0) == 0,
		"da anche una copia della Magnetar, e la garanzia della Magnetar riparte (R-GEN-308)")
	var della_magnetorotazionale: Dictionary = caso("esplosioni_del_capitolo_3/magnetorotazionale")
	controlla(vicini(p.elementi_totali["europio"].a_float() - europio_prima, della_magnetorotazionale["europio"])
		and vicini(p.elementi_totali["oro"].a_float(), della_magnetorotazionale["oro"])
		and vicini(p.elementi_totali["uranio"].a_float(), della_magnetorotazionale["uranio"]),
		"i suoi elementi nei totali, senza il fattore di resa")
	controlla(p.album.elemento_visibile("oro") or "Elementi:oro" in p.album.coda, "l'oro ha la sua casella nella Tavola")
	controlla(p.album.falliti.get(E3.MAGNETOROTAZIONALE, 0) == 0, "la garanzia riparte dopo la copia")
	# La molto massiccia non la da.
	var mm := _al_capitolo_3(60.0, {"rotazione": 1}, {"Buco nero stellare": 1})
	mm.scegli_classe(Classi.MOLTO_MASSICCIA)
	controlla(not E3.magnetorotazionale_possibile(mm), "la stella molto massiccia non da la Supernova magnetorotazionale")


func prova_del_lampo() -> void:
	var p := _al_capitolo_3(60.0, {}, {NEUTRONI: 2})
	controlla(Albero.new().fattore_frequenza(LAMPO) == 1.0, "il Lampo non ha il nodo della frequenza")
	controlla(vicini(Eventi.durata_a_schermo(LAMPO), 0.5) and vicini(Eventi.durata_a_schermo(LAMPO, 4), 1.5)
		and vicini(Eventi.durata_a_schermo(LAMPO, 20), 3.0), "a schermo 0,5 secondi, 0,25 in piu a ogni mancato, fino a 3")
	controlla(not p.condizioni_degli_eventi()[LAMPO], "senza kilonove nessun Lampo")
	# La kilonova dal riepilogo, prima del primo tap: il Lampo aspetta che la run parta.
	p.fai_la_ricetta(Banco.KILONOVA)
	controlla(p.banco.lampi_in_attesa == 1, "ogni kilonova mette in attesa un Lampo")
	controlla(not p.condizioni_degli_eventi()[LAMPO], "prima del primo tocco della run il Lampo aspetta")
	_primo_tocco(p)
	controlla(p.condizioni_degli_eventi()[LAMPO], "dal primo tocco il Lampo puo comparire")
	p.avanza_eventi(0.5)
	controlla(p.eventi.visibile(LAMPO), "il Lampo compare dopo un attimo, senza attesa lunga")
	var visti := []
	p.evento_preso.connect(func(e): visti.append(e))
	var esito := p.tocca_evento(LAMPO)
	controlla(not esito.is_empty() and visti.size() == 1, "il tocco prende il Lampo, e la partita lo dice")
	controlla(p.album.copie_di(LAMPO) == 1 and LAMPO in esito["voci"], "una copia della voce del Lampo")
	controlla(p.banco.lampi_in_attesa == 0 and not p.condizioni_degli_eventi()[LAMPO], "preso, il Lampo esce dall'attesa")
	var attesi := Banco.elementi_della_kilonova(1)
	controlla(esito["elementi"].size() == attesi.size(), "il Lampo da gli elementi della prima kilonova")
	controlla(vicini(esito["elementi"]["selenio"].a_float(), attesi["selenio"] * 0.1), "un decimo del selenio della kilonova")
	# Non compare sulla stella ferma all'avviso (R-COS-911): la molto massiccia si ferma.
	var mm := _al_capitolo_3(60.0, {}, {NEUTRONI: 2, "Buco nero stellare": 1})
	mm.scegli_classe(Classi.MOLTO_MASSICCIA)
	_gioca_fino_all_avviso(mm)
	mm.fai_la_ricetta(Banco.KILONOVA)
	controlla(mm.stella_ferma() and not mm.condizioni_degli_eventi()[LAMPO], "sulla stella ferma il Lampo aspetta")
	mm.fai_reset()
	controlla(mm.banco.lampi_in_attesa == 1, "e passa alla run dopo")
	# Due Lampi in attesa compaiono uno alla volta, con un secondo tra l'uno e l'altro.
	var due := _al_capitolo_3(60.0, {}, {})
	due.banco.lampi_in_attesa = 2
	_primo_tocco(due)
	due.avanza_eventi(0.5)
	due.tocca_evento(LAMPO)
	due.avanza_eventi(0.5)
	controlla(not due.eventi.visibile(LAMPO), "tra due Lampi passa un secondo")
	due.avanza_eventi(0.6)
	controlla(due.eventi.visibile(LAMPO), "poi compare il secondo")
	# Il nodo c'e dal capitolo 3.
	var cap2 := _partita_con({})
	controlla(not cap2.nodo_visibile("lampo_raccolta") and due.nodo_visibile("lampo_raccolta"), "il nodo Lampi raccolti dal capitolo 3")


func prova_del_lampo_mancato_e_raccolto() -> void:
	# Mancato: esce dall'attesa, e conta un'occasione mancata, che allunga il prossimo (R-COS-021).
	var p := _al_capitolo_3(60.0, {}, {})
	p.banco.lampi_in_attesa = 1
	_primo_tocco(p)
	p.avanza_eventi(0.5)
	controlla(p.eventi.visibile(LAMPO), "il Lampo e a schermo")
	p.avanza_eventi(0.6)
	controlla(not p.eventi.visibile(LAMPO) and p.banco.lampi_in_attesa == 0 and p.album.copie_di(LAMPO) == 0,
		"mancato, il Lampo e perso")
	controlla(p.album.falliti.get(LAMPO, 0) == 1, "e conta un'occasione mancata")
	controlla(vicini(Eventi.durata_a_schermo(LAMPO, p.album.falliti.get(LAMPO, 0), p.album.passi_della_garanzia(LAMPO)), 0.75),
		"il prossimo resta a schermo 0,75 secondi")
	# Con il nodo Lampi raccolti arriva lo stesso, con tutta la ricompensa (R-COS-793).
	var q := _al_capitolo_3(60.0, {"lampo_raccolta": 10}, {})
	q.banco.kilonove_totali = 1
	q.banco.lampi_in_attesa = 1
	q.elementi_totali["selenio"] = NumeroGrande.da(1.0)
	_primo_tocco(q)
	q.avanza_eventi(0.5)
	var raccolti := q.avanza_eventi(0.6)
	controlla(raccolti.size() == 1 and q.album.copie_di(LAMPO) == 1 and q.banco.lampi_in_attesa == 0,
		"con il nodo il Lampo si raccoglie da solo")
	controlla(vicini(q.elementi_totali["selenio"].a_float(), 1.0 + Banco.elementi_della_kilonova(1)["selenio"] * 0.1),
		"con i suoi elementi")


func prova_del_lampo_offline_e_del_salvataggio() -> void:
	# Offline, con il Reset automatico, il banco fa la kilonova e il Lampo aspetta il giocatore (R-COS-911).
	var p := _partita_con({"rotazione": 1, "reset_auto": 1})
	p.metallicita_totale = NumeroGrande.da(60.0)
	p.metallicita_spendibile = NumeroGrande.da(60.0)
	p.apri_il_capitolo(3)
	p.album.copie[NEUTRONI] = 2
	p.album.caso.seed = 78
	p.gioca_offline(1200.0)
	controlla(p.banco.kilonove_totali >= 1 and p.banco.lampi_in_attesa == p.banco.kilonove_totali,
		"offline le kilonove mettono in attesa i loro Lampi")
	var d: Dictionary = JSON.parse_string(JSON.stringify(p.a_dizionario()))
	var c := Partita.da_dizionario(d)
	controlla(c.banco.lampi_in_attesa == p.banco.lampi_in_attesa, "i Lampi in attesa si salvano")
	# Una partita salvata con la 2.3.1 non ha i Lampi: quelli delle sue kilonove compaiono adesso.
	var vecchia := p.a_dizionario()
	vecchia["banco"].erase("lampi_in_attesa")
	vecchia["banco"]["kilonove_totali"] = 3
	controlla(Partita.da_dizionario(vecchia).banco.lampi_in_attesa == 3, "una partita della 2.3.1 ritrova i Lampi delle sue kilonove")
	vecchia["eventi"]["stato"].erase(LAMPO)
	controlla(Partita.da_dizionario(vecchia).eventi.stato.has(LAMPO), "e il Lampo negli eventi")
