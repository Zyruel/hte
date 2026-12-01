extends "res://prove/base_delle_prove.gd"
## Le prove degli achievement degli eventi tappati (prompt 68, scelte di design del 2026-11-23, Proposta).
## Stanno in un file a parte, come tutte le prove dal 2026-11-23 (A-GEN-090): le lancia prove.gd, dal suo elenco, e
## usano il suo "controlla" e il suo "vicini", cosi il conto delle prove riuscite e uno solo.
##
## Le regole provate:
## - contano solo i tocchi del dito, non la raccolta automatica;
## - Berillio-8 e il Raggio cosmico a 5, 10 e 20 tocchi: ogni achievement aggiunge un passo alla garanzia
##   dell'evento, che resta, sommato a quello dello strato 2 della voce (R-GEN-180, R-COS-797);
## - il Grumo di gas in caduta a 10, 25, 50 e 100 tocchi: alla run dopo una scorta d'idrogeno pari
##   all'idrogeno di tanti Grumi quanti l'achievement festeggia, misurato al tocco.

## Dal prompt 81 eredita da base_delle_prove.gd, come gli altri file: la base ha "prove", il lanciatore, e l'esegui che
## trova da sola le funzioni di prova.


## Mette un evento a schermo senza aspettarlo: le prove degli eventi aspettano gia la comparsa vera.
func _a_schermo(p: Partita, nome: String) -> void:
	var s: Dictionary = p.eventi.stato[nome]
	s["visibile"] = true
	s["trascorso"] = 0.0
	s["durata"] = 1.0


## Tocca un evento "volte" volte e restituisce gli achievement arrivati, tutti insieme.
func _tocca(p: Partita, nome: String, volte: int) -> Array:
	var arrivati := []
	for i in volte:
		_a_schermo(p, nome)
		arrivati += p.tocca_evento(nome)["achievement"]
	return arrivati


func _accesa() -> Partita:
	var p := _partita_di_oggi()
	p.eventi.caso.seed = 7
	p.album.caso.seed = 7
	p.tieni_premuto(50.0)
	return p


func prova_delle_soglie() -> void:
	var a := Achievement.new()
	var arrivati_a := []
	for i in 100:
		for x in a.al_tocco("Grumo di gas in caduta", NumeroGrande.da(20)):
			arrivati_a.append(a.tocchi["Grumo di gas in caduta"])
	prove.controlla(arrivati_a == [10, 25, 50, 100], "gli achievement del Grumo arrivano a 10, 25, 50 e 100 tocchi: %s" % str(arrivati_a))
	for evento in ["Berillio-8", "Raggio cosmico"]:
		var arrivati := []
		for i in 30:
			for x in a.al_tocco(evento):
				arrivati.append(a.tocchi[evento])
		prove.controlla(arrivati == [5, 10, 20], "gli achievement di %s arrivano a 5, 10 e 20 tocchi: %s" % [evento, str(arrivati)])
	prove.controlla(a.passi_in_piu() == {"Berillio-8": 3, "Raggio cosmico": 3},
		"tre achievement, tre passi in piu per evento; il Grumo non ha passi: %s" % str(a.passi_in_piu()))
	var b := Achievement.new()
	for i in 9:
		b.al_tocco("Grumo di gas in caduta", NumeroGrande.da(30))
	var decimo: Array = b.al_tocco("Grumo di gas in caduta", NumeroGrande.da(30))
	prove.controlla(decimo.size() == 1 and prove.vicini(decimo[0]["idrogeno"].a_float(), 300.0),
		"al 10° Grumo la scorta e l'idrogeno di 10 Grumi come l'ultimo: 10 x 30 = 300")


func prova_del_passo_di_berillio() -> void:
	var p := _accesa()
	p.livelli[2] = 1
	var arrivati := _tocca(p, "Berillio-8", 4)
	prove.controlla(arrivati.is_empty() and p.album.passi_della_garanzia("Berillio-8") == 2,
		"4 Berillio-8: nessun achievement; lo strato 2 della voce (3 copie) vale un passo in piu")
	arrivati = _tocca(p, "Berillio-8", 1)
	prove.controlla(arrivati.size() == 1 and arrivati[0].get("passo", false),
		"al 5° Berillio-8 arriva l'achievement, con il passo")
	prove.controlla(p.album.passi_della_garanzia("Berillio-8") == 3, "il passo vale subito: 1 + 1 dello strato 2 + 1")
	# Due occasioni mancate: 0,5 s piu 2 x 0,25 x 3 passi = 2 s.
	p.album.falliti["Berillio-8"] = 2
	prove.controlla(p.condizioni_degli_eventi()["Berillio-8"] and prove.vicini(Eventi.durata_a_schermo("Berillio-8", 2,
		p.album.passi_della_garanzia("Berillio-8")), 2.0), "con tre passi due mancate portano Berillio-8 a 2 secondi")
	_tocca(p, "Berillio-8", 15)
	prove.controlla(p.album.passi_della_garanzia("Berillio-8") == 5 and p.achievement.tocchi["Berillio-8"] == 20,
		"a 20 tocchi tre achievement: 5 passi con lo strato 2")
	p.album.falliti["Berillio-8"] = 1
	prove.controlla(prove.vicini(Eventi.durata_a_schermo("Berillio-8", 1, 5), 1.75)
		and prove.vicini(Eventi.durata_a_schermo("Berillio-8", 3, 5), 3.0), "il tetto di 3 secondi resta")
	# I passi non toccano le altre voci.
	prove.controlla(p.album.passi_della_garanzia("Grumo di gas in caduta") == 1,
		"il Grumo non ha passi in piu")


func prova_del_passo_del_raggio() -> void:
	var p := _accesa()
	p.fai_reset()
	p.tieni_premuto(50.0)
	# Senza copie della voce Raggio cosmico la garanzia delle sue voci rare ha un passo solo.
	var voce: String = DatiDegliAlbum.VOCI_DEL_RAGGIO[0]
	p.album.falliti[voce] = 2
	prove.controlla(prove.vicini(p.album.probabilita(voce), 0.15), "partenza 5%, due fallimenti da 5%: 15%")
	p.achievement.tocchi["Raggio cosmico"] = 4
	p.album.copie["Raggio cosmico"] = 0
	_a_schermo(p, "Raggio cosmico")
	var e := p.tocca_evento("Raggio cosmico")
	prove.controlla(e["achievement"].size() == 1 and p.album.passi_della_garanzia(voce) == 2,
		"al 5° Raggio l'achievement: le sue voci rare hanno un passo in piu")
	if p.album.copie_di(voce) == 0:
		p.album.falliti[voce] = 2
		prove.controlla(prove.vicini(p.album.probabilita(voce), 0.25), "con due passi: 5% + 2 x 2 x 5% = 25%")
	# Le voci rare della supernova non hanno passi in piu.
	var della_supernova := ""
	for v in DatiDegliAlbum.VOCI:
		if v["via"] == "rara":
			della_supernova = v["nome"]
			break
	prove.controlla(p.album.passi_della_garanzia(della_supernova) == 1, "la garanzia della supernova non cambia")


func prova_della_raccolta_che_non_conta() -> void:
	var p := _accesa()
	p.livelli[2] = 1
	p.albero.livelli["berillio_raccolta"] = 10
	var raccolti := 0
	for i in 6:
		_a_schermo(p, "Berillio-8")
		raccolti += p.avanza_eventi(1.5).size()
	prove.controlla(raccolti == 6 and p.achievement.tocchi.get("Berillio-8", 0) == 0
		and p.album.copie_di("Berillio-8") == 6, "6 Berillio-8 raccolti da soli: 6 copie, ma nessun tocco contato")
	prove.controlla(p.achievement_della_run.is_empty(), "la raccolta automatica non da achievement")


func prova_della_scorta_del_grumo() -> void:
	var p := _accesa()
	var arrivati := []
	var ultimo := NumeroGrande.zero()
	for i in 10:
		_a_schermo(p, "Grumo di gas in caduta")
		var e := p.tocca_evento("Grumo di gas in caduta")
		arrivati += e["achievement"]
		ultimo = e["idrogeno"]
	prove.controlla(arrivati.size() == 1 and prove.vicini(arrivati[0]["idrogeno"].a_float(), ultimo.a_float() * 10.0),
		"al 10° Grumo la scorta e l'idrogeno di 10 Grumi come il decimo: %s" % ultimo.per(10).testo())
	prove.controlla(p.scorta.get("idrogeno", NumeroGrande.zero()).e_zero(), "la scorta non vale nella run del tocco")
	var attesa := p.idrogeno_alla_run_dopo.a_float()
	var r := p.fai_reset()
	var nomi: Array = r["achievement"].map(func(a): return a["nome"])
	prove.controlla("Grumo di gas in caduta: 10 tocchi" in nomi, "il riepilogo del reset ricorda l'achievement: %s" % str(nomi))
	prove.controlla(prove.vicini(p.scorta["idrogeno"].a_float(), attesa) and p.idrogeno_alla_run_dopo.e_zero(),
		"alla run dopo la scorta d'idrogeno c'e, e non si ripete")
	prove.controlla(p.achievement_della_run.is_empty(), "la run nuova non ha achievement dei tocchi")
	p.tieni_premuto(50.0)
	prove.controlla(prove.vicini(p.disponibile("idrogeno").a_float(), p.quantita_prodotta("idrogeno").a_float() + attesa),
		"la scorta d'idrogeno si spende come il prodotto")
	prove.controlla(prove.vicini(p._cassa_automatica(0).a_float(),
		(p.quantita_prodotta("idrogeno").a_float() + attesa) * 0.5),
		"con l'acquisto automatico la scorta d'idrogeno si divide a meta, come l'idrogeno prodotto")
	p.fai_reset()
	prove.controlla(not p.scorta.has("idrogeno"), "la scorta d'idrogeno vale per una run sola")


func prova_del_salvataggio() -> void:
	var p := _accesa()
	p.livelli[2] = 1
	_tocca(p, "Berillio-8", 5)
	_tocca(p, "Grumo di gas in caduta", 10)
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario())))
	prove.controlla(riletta.achievement.tocchi == {"Berillio-8": 5, "Grumo di gas in caduta": 10},
		"i tocchi passano dal salvataggio: %s" % str(riletta.achievement.tocchi))
	prove.controlla(riletta.album.passi_della_garanzia("Berillio-8") == p.album.passi_della_garanzia("Berillio-8"),
		"il passo dell'achievement passa dal salvataggio")
	prove.controlla(prove.vicini(riletta.idrogeno_alla_run_dopo.a_float(), p.idrogeno_alla_run_dopo.a_float())
		and riletta.achievement_della_run.size() == 2
		and riletta.achievement_della_run[1]["idrogeno"] is NumeroGrande,
		"la scorta in attesa e gli achievement della run passano dal salvataggio")
	# Un salvataggio di prima della 2.0.2: niente tocchi, niente scorta in attesa.
	var vecchio := p.a_dizionario()
	vecchio["achievement"].erase("tocchi")
	vecchio.erase("idrogeno_alla_run_dopo")
	vecchio.erase("achievement_della_run")
	var dal_vecchio := Partita.da_dizionario(JSON.parse_string(JSON.stringify(vecchio)))
	prove.controlla(dal_vecchio.achievement.tocchi.is_empty() and dal_vecchio.idrogeno_alla_run_dopo.e_zero(),
		"un salvataggio di prima degli achievement degli eventi si legge, con i tocchi a zero")
