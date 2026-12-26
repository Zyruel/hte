class_name Tavola
extends RefCounted
## La Tavola fino alla Vita: una fila di caselle per numero di protoni, con il livello di ogni
## elemento (R-GEN-069). E logica: dice lo stato di ogni casella e che cosa mostra la sua
## scheda; la vista (vista/schermata_tavola.gd) disegna e basta.
##
## Le regole (docs/02-regole-dei-mondi-tavola-periodica.md e docs/cosmo/03-bilanciamento-tavola-e-album.md):
## - il livello conta il totale prodotto, che spendere non fa scendere e il reset non azzera (R-GEN-065);
##   nel Cosmo il totale e il contatore che riceve gli elementi al reset, per il fattore di resa
##   (R-COS-550): per questo il livello sale al reset, non durante la run (R-COS-756);
## - sotto la soglia il livello e 0; alla soglia e 1, ed e lo strato 2; il livello L chiede L x L volte
##   la soglia (R-GEN-067, R-GEN-242);
## - ogni 5 livelli c'e una tappa (R-GEN-063, R-GEN-237);
## - lo strato 1 si apre alla prima produzione (R-GEN-058).
##
## Tutte le funzioni sono static: la Tavola non ha uno stato suo, legge la partita.

const D := preload("res://logica/dati_della_tavola.gd")
const R := preload("res://logica/regole_capitolo_1.gd")
## Come nel simulatore: un totale che manca la soglia per meno di questa frazione la raggiunge.
const TOLLERANZA_DELLE_SOGLIE := RegoleCapitolo1.TOLLERANZA_DELLE_SOGLIE
const LIVELLI_PER_TAPPA := 5

enum Stato { CHIUSA, SAGOMA, APERTA }


## Il livello di un elemento con questo totale: la parte intera della radice di totale / soglia.
static func livello(totale: NumeroGrande, soglia: float) -> int:
	if soglia <= 0.0 or totale.minore_di(soglia * (1.0 - TOLLERANZA_DELLE_SOGLIE)):
		return 0
	var rapporto := totale.diviso(soglia)
	# Il rapporto puo essere enorme (oltre 10^308): la radice si fa con il logaritmo.
	return maxi(1, floori(pow(10.0, rapporto.log10() / 2.0) + 1e-9))


## Il totale che serve per arrivare al livello L: la soglia per L x L.
static func totale_del_livello(soglia: float, l: int) -> NumeroGrande:
	return NumeroGrande.da(soglia).per(float(l) * float(l))


## La prossima tappa dopo il livello L: 5, 10, 15...
static func prossima_tappa(l: int) -> int:
	return (l / LIVELLI_PER_TAPPA + 1) * LIVELLI_PER_TAPPA


static func totale(partita: Partita, elemento: String) -> NumeroGrande:
	return partita.elementi_totali.get(elemento, NumeroGrande.zero())


static func soglia(elemento: String) -> float:
	return D.SOGLIE.get(elemento, 0.0)


static func livello_di(partita: Partita, elemento: String) -> int:
	if in_copie(elemento):
		return livello(NumeroGrande.da(partita.album.copie_dell_elemento(elemento)), DatiDegliAlbum.COPIE_PER_LO_STRATO_2)
	# Il peso dell'album Pianeti (R-COS-332): ferro, ossigeno, silicio e magnesio contano di piu, anche quelli di prima.
	var peso := Capitolo5.peso_dell_elemento(partita.album, elemento)
	if peso != 1.0:
		return livello(totale(partita, elemento).per(peso), soglia(elemento))
	return livello(totale(partita, elemento), soglia(elemento))


## Vero per gli elementi rari per caso, il cui livello conta le copie e non la quantita (R-COS-165):
## litio, berillio e boro, che arrivano con il Raggio cosmico. Lo strato 2 e alla terza copia, il
## livello L a 3 x L x L copie.
static func in_copie(elemento: String) -> bool:
	return DatiDegliAlbum.ELEMENTI_IN_COPIE.has(elemento)


## Lo strato 1 e aperto se l'elemento e del prologo o se e stato prodotto almeno una volta, e la sua
## casella non aspetta il suo turno: fuori dalla prima run le caselle nuove si mostrano 6 per run (R-COS-559).
static func aperta(partita: Partita, elemento: String) -> bool:
	return partita.album.elemento_visibile(elemento)


## Lo stato della casella (R-GEN-158): chiusa se il suo capitolo non e aperto, sagoma se si puo
## ottenere ma non e ancora arrivata, aperta se ha lo strato 1. Il prototipo arriva al capitolo 2.
static func stato(partita: Partita, casella: Dictionary) -> Stato:
	if aperta(partita, casella["elemento"]):
		return Stato.APERTA
	if casella["capitolo"] > partita.capitolo():
		return Stato.CHIUSA
	return Stato.SAGOMA


## Vero se il nodo dell'elemento e comprato ma l'elemento non e ancora arrivato (R-COS-1892, prompt 133): la sua casella e
## una sagoma, accesa. Un elemento senza nodo nell'albero (il nettunio) non e mai acceso.
static func acceso_dall_albero(partita: Partita, elemento: String) -> bool:
	if aperta(partita, elemento):
		return false
	return Albero.nodo_dell_albero(AlberoDegliElementi.nodo_dell_elemento(elemento)).get("tipo", "") == "Elemento" \
		and AlberoDegliElementi.elemento_aperto(partita.albero, elemento)


## Le caselle della fila, nell'ordine, ognuna con il suo stato e il suo livello.
static func caselle(partita: Partita) -> Array:
	var risultato := []
	for c in D.FILA:
		risultato.append({"protoni": c["protoni"], "elemento": c["elemento"],
			"stato": stato(partita, c), "livello": livello_di(partita, c["elemento"]),
			"in_copie": in_copie(c["elemento"]), "copie": partita.album.copie_dell_elemento(c["elemento"]),
			"acceso": acceso_dall_albero(partita, c["elemento"]),
			"quota": avanzamento(partita, c["elemento"])["quota"]})
	return risultato


## Fin dove arriva il filo chiaro della strada (R-COS-2063): quante pietre di fila, dalla prima, sono arrivate, cioe il
## numero di protoni dell'ultimo elemento prima del primo che manca.
static func senza_mancanze(partita: Partita) -> int:
	var quante := 0
	for c in D.FILA:
		if not aperta(partita, c["elemento"]):
			break
		quante += 1
	return quante


## Confronta la Tavola di adesso con quella vista l'ultima volta (partita.tavola_vista) e tiene in partita.tavola_ultimo
## l'ultimo elemento cambiato, cioe arrivato o salito di livello (R-COS-2065). Se ne cambiano piu insieme, come al reset,
## vince un elemento arrivato su uno salito; tra arrivati l'ultimo arrivato (album.elementi_visti e in ordine di arrivo),
## tra saliti quello con piu protoni. Un elemento arrivato aspetta anche il suo lampo. La chiamano tutte le strade da cui
## arriva un elemento o sale un livello, e la Tavola quando si apre.
static func segna_i_cambiamenti(partita: Partita) -> void:
	var arrivato := ""
	var salito := ""
	var visti := partita.album.elementi_visti
	for c in D.FILA:
		var elemento: String = c["elemento"]
		if not aperta(partita, elemento):
			continue
		var l := livello_di(partita, elemento)
		if not partita.tavola_vista.has(elemento):
			if arrivato == "" or visti.find(elemento) > visti.find(arrivato):
				arrivato = elemento
			if not elemento in partita.elementi_accesi_di_recente:
				partita.elementi_accesi_di_recente.append(elemento)
		elif l > int(partita.tavola_vista[elemento]):
			salito = elemento
		partita.tavola_vista[elemento] = l
	if arrivato != "":
		partita.tavola_ultimo = arrivato
	elif salito != "":
		partita.tavola_ultimo = salito


## Segna la Tavola di adesso come gia vista, senza cambiare l'ultimo e senza lampi: per un salvataggio di prima, che
## non la ha.
static func ricorda_la_tavola(partita: Partita) -> void:
	var ultimo := partita.tavola_ultimo
	var lampi := partita.elementi_accesi_di_recente.duplicate()
	segna_i_cambiamenti(partita)
	partita.tavola_ultimo = ultimo
	partita.elementi_accesi_di_recente = lampi


## Cio che la Tavola dice in alto dell'elemento scelto (R-COS-2065): il titolo (il soprannome, solo se l'elemento e
## arrivato), la riga sotto, la quota della barra (meno di 0: senza barra) e se ha la scheda (un elemento di un capitolo
## non ancora aperto non la ha, R-GEN-158).
static func in_alto(partita: Partita, elemento: String) -> Dictionary:
	var casella := {}
	for c in D.FILA:
		if c["elemento"] == elemento:
			casella = c
	var s := stato(partita, casella)
	var d := {"elemento": elemento, "protoni": casella["protoni"], "stato": s, "quota": -1.0,
		"ha_la_scheda": s != Stato.CHIUSA}
	if s == Stato.APERTA:
		var soprannome := Nomi.soprannome(elemento)
		d["titolo"] = soprannome.left(1).to_upper() + soprannome.substr(1)
		if in_copie(elemento):
			var copie := partita.album.copie_dell_elemento(elemento)
			d["riga"] = "1 copia" if copie == 1 else "%d copie" % copie
		else:
			d["riga"] = "Livello %d" % livello_di(partita, elemento)
		if in_copie(elemento) or soglia(elemento) > 0.0:
			d["quota"] = avanzamento(partita, elemento)["quota"]
	else:
		d["titolo"] = "Ancora al buio"
		if s == Stato.SAGOMA:
			d["riga"] = "Il suo nodo è comprato: non è ancora arrivato" if acceso_dall_albero(partita, elemento) \
				else "Non è ancora arrivato"
		elif casella["capitolo"] == D.CAPITOLO_DELLA_TECNICA:
			d["riga"] = "Arriva in un mondo più avanti"
		else:
			d["riga"] = "Arriva con il capitolo %d" % casella["capitolo"]
	return d


## Il nome di un elemento nel Cosmo: il numero di protoni piu il soprannome (R-COS-158).
static func nome(elemento: String) -> String:
	return Nomi.elemento(elemento)


## I testi di un elemento (passo 7b della scaletta): la riga e il contorno dello strato 1, il testo dello strato 2
## e l'indizio della sagoma (da R-GEN-380 a R-GEN-384), con i nomi umani: la vista li fa passare da
## Nomi.nel_testo. Vuoto per un elemento i cui testi non sono ancora scritti: la scheda non ne mostra le righe
## (R-GEN-356).
static func testi(elemento: String) -> Dictionary:
	return TestiDegliElementi.ELEMENTI.get(elemento, {})


## Come si ottiene l'elemento, per lo strato 1: la fusione che lo produce, la cattura lenta o il reset. Con "breve" una riga
## sola sulla strada principale, per la scheda del nodo nell'albero (prompt 131).
static func come_si_ottiene(elemento: String, breve := false) -> String:
	var testo := _come_si_ottiene(elemento, breve)
	if breve:
		return testo
	# Lo stronzio e le seconde vie della cattura rapida arrivano anche con ogni kilonova (R-COS-567).
	if elemento in Banco.SEMPRE:
		testo += " Poi anche con ogni kilonova, al banco."
	# Dal capitolo 3 le righe di Trasformazione danno un elemento anche da un altro (R-COS-668, da R-COS-681).
	var da := RigheDellaTavola.chi_lo_trasforma(elemento)
	if da != "":
		testo += " Poi anche dalla riga di %s, quando è accesa." % Nomi.elemento(da)
	return testo


static func _come_si_ottiene(elemento: String, breve: bool) -> String:
	var testo_cl := ""
	if elemento == "litio":
		if breve:
			return "C'è dal prologo, poi lo porta il Raggio cosmico."
		return "Dal prologo, e poi a frammenti con il Raggio cosmico, dopo la prima supernova; dal capitolo 3 anche una copia a ogni nova."
	if elemento in D.DEL_PROLOGO:
		return "C'è dal prologo." if breve else "Dal prologo."
	# Gli elementi della cattura rapida arrivano con la kilonova del banco (banco.gd, R-COS-567), oro e platino
	# compresi (R-COS-129).
	for i in Banco.GRUPPI.size():
		if elemento in Banco.GRUPPI[i]:
			if breve:
				return "Lo porta la kilonova al banco, dalla numero %d." % (i + 1)
			return "Arriva con la kilonova, al banco: dalla kilonova %d in poi." % (i + 1)
	if in_copie(elemento):
		if breve:
			return "Lo porta il Raggio cosmico, dopo la prima supernova."
		return "Arriva per caso con il Raggio cosmico, che spezza i nuclei, dopo la prima supernova; poi ogni Raggio ne porta frammenti."
	var fusioni := []
	for g in R.GENERATORI:
		if g["produce"] == elemento or g["in_piu"].has(elemento):
			if g["nome"] != "Accrescimento":
				fusioni.append(Nomi.generatore(R.GENERATORI.find(g)))
	# Gli elementi in piu della fusione dell'elio della stella di massa intermedia (R-COS-526).
	var dell_intermedia: Dictionary = Classi.profilo(Classi.INTERMEDIA)["in_piu"].get(Partita.FUSIONE_DELL_ELIO, {})
	if dell_intermedia.has(elemento) and fusioni.is_empty():
		fusioni.append(Nomi.generatore(Partita.FUSIONE_DELL_ELIO) + " della stella di massa intermedia")
	if not fusioni.is_empty():
		if breve:
			return "Da ora lo %s la %s." % ["produce" if fusioni.size() == 1 else "producono", " e la ".join(fusioni)]
		var testo := "Nasce con " + " e con ".join(fusioni) + "."
		if elemento == "azoto":
			testo += " Nelle stelle massicce arriva con il nodo Rotazione."
		return testo
	if R.AL_RESET.has(elemento):
		return "Arriva al reset, con la supernova." if breve else "Arriva con la supernova, al reset."
	if elemento in CatturaLenta.ELEMENTI:
		if breve:
			return "Lo produce la stella di massa intermedia, dopo l'avviso di fine vita."
		testo_cl = "Nasce con la cattura lenta di neutroni della stella di massa intermedia, dopo l'avviso di fine vita."
		if elemento == "stronzio":
			testo_cl += " Poi anche con il filo della riga di %s, al reset della stella massiccia." % Nomi.elemento("neon")
		return testo_cl
	# Gli elementi del filo del neon (R-COS-177) e quelli delle porte dei picchi (R-COS-151).
	if RigheDellaTavola.FILO_DEL_NEON["senza_rotazione"].has(elemento):
		if breve:
			return "Con la riga del neon accesa, arriva al reset della stella massiccia."
		return "Arriva al reset della stella massiccia con il filo della riga di %s, quando la riga è accesa e %s è nella Tavola." % [
			Nomi.elemento("neon"), Nomi.elemento("stronzio")]
	for porta in RigheDellaTavola.PORTE:
		if elemento in porta["apre"]:
			if breve:
				return "Lo produce la stella di massa intermedia, quando %s arriva al livello %d." % [
					Nomi.elemento(porta["picco"]), int(porta["tappa"]) * LIVELLI_PER_TAPPA]
			return "Nasce con la cattura lenta della stella di massa intermedia, quando %s arriva al livello %d e apre la sua porta." % [
				Nomi.elemento(porta["picco"]), int(porta["tappa"]) * LIVELLI_PER_TAPPA]
	if elemento == "tecnezio":
		if breve:
			return "Arriva quando la stella di massa intermedia perde gli strati esterni, con la cattura lenta partita."
		return "Arriva quando la stella di massa intermedia perde gli strati esterni, se la cattura lenta è partita."
	# Gli elementi del decadimento arrivano con la run del Sole (R-COS-148, R-COS-150, R-COS-614) e crescono con le catene
	# alla chiusura e poi sulla pagina fissa (pagina_fissa.gd, R-COS-721).
	if elemento in PaginaFissa.ELEMENTI_DEL_DECADIMENTO:
		if breve:
			# Il promezio nasce solo dall'uranio che si spezza, non dal torio.
			return "Arriva con la run del Sole, %s." % ("dall'uranio" if elemento == "promezio" else "da uranio e torio")
		if elemento == "promezio":
			return "Arriva all'accensione della run del Sole, con uranio e torio nella Tavola: nasce quando l'uranio si spezza da solo. Cresce alla chiusura e poi sulla pagina fissa, a ogni run."
		return "Arriva all'accensione della run del Sole, con uranio e torio nella Tavola: nasce nelle loro catene di decadimento. Cresce alla chiusura e poi sulla pagina fissa, a ogni run."
	# Gli elementi che il Cosmo non da li fa la Tecnica (R-COS-134).
	for c in D.FILA:
		if c["elemento"] == elemento and c["capitolo"] == D.CAPITOLO_DELLA_TECNICA:
			return "Il Cosmo non lo dà: arriva in un mondo più avanti."
		if c["elemento"] == elemento and c["capitolo"] > 3:
			return "Arriva nel capitolo %d: nel gioco arriva più avanti." % c["capitolo"]
	return ""


## Le righe di effetto nel Cosmo, con lo stato di ognuna in parole. Una riga si accende allo strato 2 (sotto
## lo strato 2 il livello e 0 e la riga non fa niente, R-GEN-238); una riga di un capitolo non ancora aperto e
## spenta, e i livelli intanto si accumulano (R-GEN-077). Le righe del capitolo 2 hanno anche le loro condizioni:
## la prima tappa (R-COS-535), la porta del picco (R-COS-675), lo stronzio nella Tavola per la riga del neon
## (R-COS-177). Il moltiplicatore e quello dei livelli di adesso, che salgono solo al reset: e quello della run.
## Le righe del capitolo 1 che toccano il litio, il berillio, il boro e i frammenti del Raggio cosmico le
## calcola la partita, non RigheDellaTavola: per loro conta solo il livello.
static func righe(partita: Partita, elemento: String) -> Array:
	var livelli := {}
	for e in RigheDellaTavola.elementi_da_leggere():
		livelli[e] = livello_di(partita, e)
	livelli[elemento] = livello_di(partita, elemento)
	var risultato := []
	for riga in D.RIGHE.get(elemento, []):
		var quando := ""
		# Quanto moltiplica adesso, da dire accanto a cio che moltiplica (R-GEN-500); "" se la riga non moltiplica.
		var accanto := ""
		var logica := RigheDellaTavola.riga_di(elemento, riga["codice"])
		if riga["capitolo"] > partita.capitolo():
			quando = "Spenta fino al capitolo %d: i livelli si accumulano già." % riga["capitolo"]
			if riga.get("alla_tappa", false):
				quando = "Spenta fino al capitolo %d, poi dalla prima tappa." % riga["capitolo"]
		elif riga.get("non_nel_prototipo", false) or (riga["capitolo"] > 1 and logica.is_empty()):
			quando = "Nel prototipo non agisce ancora."
		elif logica.has("kilonova") and partita.banco.kilonove_totali < int(logica["kilonova"]):
			quando = "Si accende con la kilonova %d, al banco." % int(logica["kilonova"])
		elif logica.has("porta") and not RigheDellaTavola.porta_aperta(livelli, logica["porta"][0], int(logica["porta"][1])):
			quando = "Agisce quando %s arriva al livello %d: lì si apre la porta del suo picco." % [
				Nomi.elemento(logica["porta"][0]), int(logica["porta"][1]) * LIVELLI_PER_TAPPA]
		elif logica.has("serve_nell_album") and not partita.elementi_totali.has(logica["serve_nell_album"]):
			quando = "Si accende quando %s è nella Tavola." % Nomi.elemento(logica["serve_nell_album"])
		elif logica.has("tappa") and livelli.get(elemento, 0) < LIVELLI_PER_TAPPA * int(logica["tappa"]):
			quando = "Si accende alla prima tappa, al livello %d." % (LIVELLI_PER_TAPPA * int(logica["tappa"]))
		elif livelli.get(elemento, 0) == 0:
			quando = "Si accende allo strato 2."
		elif riga.get("scorta_d_elio", false):
			quando = _quando_della_scorta(partita, RigheDellaTavola.moltiplicatore(livelli[elemento]))
		else:
			var m := RigheDellaTavola.moltiplicatore(livelli[elemento])
			if not logica.is_empty():
				m = RigheDellaTavola.moltiplicatore_della_riga(logica, livelli)
			# Una riga della run del Sole prima della chiusura non agisce ancora: il numero senza "adesso".
			var ferma: bool = logica.get("dove", "") == "sole" and not partita.sole_fatto
			accanto = "%s×%s" % ["" if ferma else "adesso ", NumeroGrande.da(m).testo()]
			if m >= RigheDellaTavola.TETTO:
				accanto += ", al tetto"
			# Le righe della run del Sole agiscono alla sua chiusura e poi sulla pagina fissa (R-COS-720, R-COS-721).
			if logica.get("dove", "") == "sole":
				quando = "Agisce sulla pagina fissa, a ogni reset." if partita.sole_fatto else "Agisce alla chiusura della run del Sole, poi sulla pagina fissa."
		# "quando" esce con i nomi del gioco (R-COS-789): la riga del litio nomina la scorta d'elio.
		risultato.append({"codice": riga["codice"], "aiuta": riga["aiuta"], "accanto": accanto, "quando": Nomi.nel_testo(quando)})
	return risultato


## Che cosa dice la riga accesa del litio (R-COS-821): quale parte del prossimo livello della Fusione
## dell'elio paga la scorta all'accensione (il moltiplicatore meno 1: 8% al livello 1) e, se la stella
## si e gia accesa, quanto elio ha dato in questa run.
static func _quando_della_scorta(partita: Partita, m: float) -> String:
	var fusione := Nomi.generatore(Partita.FUSIONE_DELL_ELIO)
	# Senza articolo: "l'8%" ma "il 16%", e il numero cambia con il livello.
	var quando := "Accesa: quando la stella si accende, una scorta d'elio pari a %d%% del prossimo livello di %s." % [roundi((m - 1.0) * 100.0), fusione]
	if m >= RigheDellaTavola.TETTO:
		quando = "Accesa, al tetto: quando la stella si accende, un livello intero di %s." % fusione
	if not partita.elio_dal_litio.e_zero():
		quando += " In questa run %s +%s." % [Nomi.numero("elio"), partita.elio_dal_litio.testo()]
	return quando


## Tutto cio che la scheda di un elemento mostra (R-COS-750), gia calcolato.
static func scheda(partita: Partita, elemento: String) -> Dictionary:
	var d := _scheda(partita, elemento)
	d["con_la_run"] = avanzamento(partita, elemento)["con_la_run"]
	return d


## Quanta strada verso il prossimo traguardo, da 0 a 1: la barra della casella (R-COS-845) e quella
## della scheda (R-COS-846). "con_la_run" conta anche cio che la run ha prodotto, che entra nel totale
## al reset (R-COS-761): nella scheda e la parte piu chiara. Litio, berillio e boro contano le copie
## (R-COS-165), che arrivano subito: per loro le due quote sono uguali.
static func avanzamento(partita: Partita, elemento: String) -> Dictionary:
	var l := livello_di(partita, elemento)
	if in_copie(elemento):
		var meta_c := 1 if l == 0 else prossima_tappa(l)
		var servono := int(DatiDegliAlbum.COPIE_PER_LO_STRATO_2) * meta_c * meta_c
		var q := clampf(float(partita.album.copie_dell_elemento(elemento)) / servono, 0.0, 1.0)
		return {"quota": q, "con_la_run": q}
	var s := soglia(elemento)
	if s <= 0.0:
		return {"quota": 0.0, "con_la_run": 0.0}
	var serve := totale_del_livello(s, 1 if l == 0 else prossima_tappa(l))
	var t := totale(partita, elemento)
	return {"quota": clampf(t.diviso(serve).a_float(), 0.0, 1.0),
		"con_la_run": clampf(t.piu(partita.quantita_prodotta(elemento)).diviso(serve).a_float(), 0.0, 1.0)}


## I dati dello strato 2 di un elemento, nell'ordine dei campi: coppie [campo, valore], con i valori scritti
## con i nomi umani (la vista li fa passare da Nomi.nel_testo). Un elemento senza dati non ne ha: la riga di
## un dato che il gioco non ha non c'e (R-GEN-356).
static func dati_dello_strato_2(elemento: String) -> Array:
	var valori: Array = D.DATI_DELLO_STRATO_2.get(elemento, [])
	var risultato := []
	for i in mini(valori.size(), D.CAMPI_DELLO_STRATO_2.size()):
		# Un campo vuoto e un dato che il gioco non ha, o che poggia su un fatto Da verificare: non ha la riga.
		if str(valori[i]) != "":
			risultato.append([D.CAMPI_DELLO_STRATO_2[i], valori[i]])
	return risultato


## Il numero che un dato di un elemento scrive in grande (R-GEN-493), l'inizio del suo valore; "" se il dato e una
## frase. Dove finisce il numero lo dicono i dati, campo per campo (FINE_DEL_NUMERO).
static func numero_del_dato(campo: String, valore: String) -> String:
	var fine := valore.length()
	for segno in D.FINE_DEL_NUMERO.get(campo, []):
		var dove := valore.find(segno)
		if dove >= 0:
			fine = mini(fine, dove)
	if fine == valore.length():
		return ""
	var testa := valore.substr(0, fine)
	return testa if RegEx.create_from_string("\\d").search(testa) != null else ""


static func _scheda(partita: Partita, elemento: String) -> Dictionary:
	var s := soglia(elemento)
	var t := totale(partita, elemento)
	# Il livello di litio, berillio e boro conta le copie, non il totale (R-COS-795): livello_di lo sa.
	var l := livello_di(partita, elemento)
	var d := {"elemento": elemento, "nome": nome(elemento), "aperta": aperta(partita, elemento),
		"livello": l, "strato_2": l >= 1, "totale": t, "soglia": s,
		"nella_run": partita.quantita_prodotta(elemento), "come": come_si_ottiene(elemento),
		"righe": righe(partita, elemento), "dati_2": dati_dello_strato_2(elemento), "testi": testi(elemento)}
	if in_copie(elemento):
		# Litio, berillio e boro contano le copie (R-COS-165): la barra va verso la prossima meta in copie.
		var copie := partita.album.copie_dell_elemento(elemento)
		var meta_c := 1 if l == 0 else prossima_tappa(l)
		var servono := int(DatiDegliAlbum.COPIE_PER_LO_STRATO_2) * meta_c * meta_c
		d["copie"] = copie
		d["meta"] = meta_c
		d["quota"] = clampf(float(copie) / servono, 0.0, 1.0)
		if l == 0:
			d["obiettivo"] = "Lo strato 2 arriva alla copia %d: ne hai %d." % [servono, copie]
		else:
			d["obiettivo"] = "La prossima tappa è il livello %d, alla copia %d: ne hai %d." % [meta_c, servono, copie]
		return d
	if s <= 0.0:
		# Un elemento che nessuna run produce non ha una scala.
		d["obiettivo"] = ""
		d["quota"] = 0.0
		return d
	# La barra va verso il prossimo traguardo: lo strato 2 (il livello 1), poi la prossima tappa.
	var meta := 1 if l == 0 else prossima_tappa(l)
	var serve := totale_del_livello(s, meta)
	d["meta"] = meta
	d["serve"] = serve
	d["quota"] = clampf(t.diviso(serve).a_float(), 0.0, 1.0)
	if l == 0:
		d["obiettivo"] = "Lo strato 2 arriva a un totale di %s." % serve.testo()
	else:
		d["obiettivo"] = "La prossima tappa è il livello %d, a un totale di %s." % [meta, serve.testo()]
	return d
