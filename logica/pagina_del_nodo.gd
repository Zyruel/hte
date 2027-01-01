class_name PaginaDelNodo
extends RefCounted
## Il foglio di un nodo dell'albero degli elementi (da R-COS-2336): che cosa dice, in che ordine e con quale bottone. Solo
## testi e numeri, senza nodi e senza schermo (R-GEN-327): lo disegna gioco/vista/scheda_del_nodo.gd, e le prove lo
## leggono senza finestra. I testi sono gia scritti come si leggono a schermo, con i nomi di Nomi e i tasselli.
##
## Dall'alto: che cosa fa, in grande (con il numero di adesso e quello di dopo, se e un numero), il perche in una frase,
## che cosa manca (solo se manca), quanti nodi ci sono sotto ancora al buio, il processo, il bottone. Poi, scorrendo, le
## altre righe: la condizione, dove arriva, che cosa da alla stella dopo, il prezzo in elementi.

## La veste del bottone: arancio se compra, blu se per ora non si puo, "completo" la spunta del livello massimo.
const ARANCIO := "arancio"
const BLU := "blu"
const COMPLETO := "completo"

## Le parole per i piccoli numeri di "quanti nodi ci sono sotto".
const PAROLE := ["zero", "un", "due", "tre", "quattro", "cinque", "sei", "sette", "otto", "nove", "dieci"]

## Il titolo dei nodi senza numeri, quando la frase del loro effetto e troppo lunga per stare in grande in due righe. Un
## nodo che non e qui ha per titolo la sua frase. Con i nomi umani: li cambia Nomi.
const TITOLI := {
	"raggio_cosmico": "Toccalo: litio, berillio e boro",
	"berillio_8": "Toccalo: la sua voce nell'album",
	"brillamento_di_nana_rossa": "Toccalo quando passa",
	"lampo_gamma_e_onda_gravitazionale": "Toccalo: altri elementi",
	"galassia_nana_in_arrivo": "Toccala quando passa",
	"collisione_nel_disco_di_detriti": "Toccala: polvere per il disco",
	"sciame_di_meteore": "Toccalo: ti dà la sua voce",
	"scontro_tra_ammassi": "Toccalo: il tuo ammasso cresce",
	"nube_troppo_piccola": "Apre la nube troppo piccola",
	"stelle_di_popolazione_iii": "Quattro run di stelle senza metalli",
	"raffreddamento_del_gas": "Apre due scelte nuove",
	"riga_del_neon": "Apre la riga del neon nella Tavola",
	"polvere": "Apre il capitolo 5",
	"supernova_da_collasso": "Apre i rami dell'esplosione",
	"stella_di_massa_intermedia": "Apre la stella di massa intermedia",
	"nana_bianca_di_carbonio_e_ossigeno": "La stella intermedia lascia una nana bianca",
	"cattura_lenta_di_neutroni": "Dopo l'avviso la stella fa elementi pesanti",
	"cattura_auto": "La cattura lenta si compra da sola",
	"reset_auto": "La supernova parte da sola",
	"stella_dopo": "La stella dopo parte da sola",
	"stella_di_neutroni": "Resta una stella di neutroni",
	"stella_molto_massiccia": "Apre la stella molto massiccia",
	"buco_nero_stellare": "Resta un buco nero",
	"capitolo_3_coppie_ed_esplosioni": "Apre il capitolo 3",
	"posto_compagno": "Un resto accanto alla stella",
	"nova": "La nana bianca fa le novae",
	"binaria_a_raggi_x": "Apre la binaria a raggi X",
	"supernova_magnetorotazionale": "A volte la stella lascia una magnetar",
	"banco_delle_ricette": "Apre il banco delle ricette",
	"inviluppo_comune": "Due ricette per run",
	"supernova_di_tipo_ia": "Apre la supernova di tipo Ia",
	"kilonova": "Apre la kilonova",
	"cattura_rapida_di_neutroni": "La kilonova dà i pesanti che hai aperto",
	"capitolo_4_generazioni_e_galassia": "Apre il capitolo 4",
	"censimento_galattico": "Le voci dell'album Galassia",
	"buco_nero_supermassiccio_centrale": "Al banco fai il buco nero centrale",
	"fusione_con_una_galassia_nana": "La stella produce di più",
	"spinta_lunga": "Ogni Fusione vale di più",
	"disco_protoplanetario": "Dopo l'accensione crescono i pianeti",
	"run_del_sole": "Apre il capitolo 6",
	"capitolo_7_oltre_la_galassia": "Apre il capitolo 7",
	"galassia_ellittica": "Apre la galassia ellittica",
	"finale_espansione_continua": "Apre il finale",
}

## I nodi il cui titolo dice gia tutto: la frase dell'effetto non si ripete sotto (R-GEN-469).
const DETTI_DAL_TITOLO := ["nana_bianca_di_carbonio_e_ossigeno", "reset_auto", "cattura_lenta_di_neutroni", "cattura_auto",
	"capitolo_3_coppie_ed_esplosioni", "capitolo_4_generazioni_e_galassia", "capitolo_7_oltre_la_galassia",
	"cattura_rapida_di_neutroni", "censimento_galattico", "disco_protoplanetario"]

## Gli eventi il cui titolo dice che cosa si prende: la riga sotto aggiunge solo cio che il titolo non dice, invece di
## ripetere la frase intera (R-GEN-469).
const RIGHE_DEGLI_EVENTI := {
	"raggio_cosmico": "Quando passa. Ti dà anche la sua voce.",
	"berillio_8": "Quando passa.",
	"lampo_gamma_e_onda_gravitazionale": "Dopo una kilonova. Ti dà anche la sua voce.",
	"collisione_nel_disco_di_detriti": "Quando passa. Ti dà anche la sua voce.",
	"sciame_di_meteore": "Quando passa. La prima volta anche [voce:Comete].",
	"scontro_tra_ammassi": "Quando passa: cresce al reset, e ti dà la sua voce.",
}

## I nodi con i numeri, quelli dei potenziamenti: [il titolo, che cosa dice il numero]. I nodi degli eventi hanno per
## titolo il loro nome, e il numero dice l'attesa, il gas o quanti arrivano da soli (_misura_dell_evento).
const NUMERICI := {
	# Il titolo del Ciclo CNO prende il nome del generatore che aiuta (_nodo_con_i_numeri).
	"cno": ["", ""],
	"arricchimento": ["La run parte già avanti", "livelli comprati in partenza"],
	"rotazione": ["Azoto, e la stella compra da sola", "generatori che si comprano da soli"],
	"innesco": ["Ogni tocco sulla nube vale di più", "valore di un tocco"],
	"venti": ["I venti portano metallicità", "metallicità al minuto"],
	"tocco_gas": ["Ogni tocco fa cadere il gas", "secondi di gas a tocco"],
	"tocco_calore": ["Scorrere alza le fusioni", "spinta massima"],
	"tocco_innesco": ["Il bonus pieno arriva prima", "blocchi di giallo"],
	"tocco_termostato": ["Più spazio prima del gonfiore", "blocchi di rosso"],
	"tocco_trattenuto": ["Il calore si perde più piano", "secondi per perdere un blocco"],
	"tocco_mano": ["Ogni swipe riempie di più", "blocchi a swipe"],
	"accensione_precoce": ["Le novae partono prima", "idrogeno per una nova"],
	"trasferimento_di_massa": ["Più idrogeno al compagno", "idrogeno al compagno"],
	"stelle_in_ammassi": ["Più massa al censimento", "massa di ogni stella"],
	"crescita_per_accrescimento": ["Il buco nero centrale costa meno", "buchi neri stellari che consuma"],
	"esplosioni_ricche": ["Più metallicità nel capitolo 3", "metallicità di ogni run"],
	"gas_riciclato": ["Più metallicità nel capitolo 4", "metallicità di ogni run"],
	"disco_massiccio": ["Più polvere dal disco", "polvere al secondo"],
	"polvere_della_zona_fredda": ["Più polvere nella zona fredda", "polvere nella zona fredda"],
	"linea_della_neve": ["I nuclei freddi crescono di più", "crescita nella zona fredda"],
	"accrescimento_di_ciottoli": ["I nuclei crescono di più", "crescita dei nuclei"],
	"ambiente_tranquillo": ["Il gas del disco dura di più", "durata del gas"],
	"compagna_larga": ["Il disco tiene più polvere", "polvere tenuta"],
	"nebulosa_massiccia": ["Più polvere nella run del Sole", "polvere del disco"],
	"giove_che_migra": ["Più polvere nella zona calda", "polvere nella zona calda"],
	"flusso_guidato": ["Il filamento toccato porta di più", "parte del flusso"],
	"pozzi_di_materia_oscura": ["Soglie della mappa più basse", "soglie"],
	"galassie_che_cadono": ["Le galassie a disco arrivano prima", "massa a cui arriva una copia"],
	"alone_in_crescita": ["I nodi accesi attirano di più", "massa attirata"],
}

## La condizione dei nodi con i numeri, che il numero in grande non dice. Quelli con un numero nella frase sono in
## _condizione.
const CONDIZIONI := {
	"venti": "Fino a metà di quella del reset.",
	"accensione_precoce": "E ce ne sono di più per run.",
	"trasferimento_di_massa": "La stella non ne perde di più.",
	"linea_della_neve": "Con la stessa polvere.",
	"nebulosa_massiccia": "La run del Sole è anche più corta.",
	"giove_che_migra": "Nella run del Sole, dopo i giganti.",
	"polvere_della_zona_fredda": "Nella run del Sole, fino all'ultimo gigante.",
	"sciame_raccolta": "La prima volta arriva anche [voce:Comete].",
}

## I titoli dei nodi degli eventi a un livello solo, per la loro "scala" in Albero.NODI.
const TITOLI_DI_UN_LIVELLO := {"raccolta": "Arriva anche senza tocco", "sicuro": "Ogni volta una voce rara"}

## Il titolo degli elementi il cui numero non sta in una famiglia: [il titolo, che cosa dice il numero].
const ELEMENTI_CON_UN_NUMERO := {
	"zolfo": ["Innesco con meno idrogeno", "idrogeno che serve all'innesco"],
	"fosforo": ["Venti stellari più forti", "metallicità al minuto dei venti"],
	"cloro": ["I venti contano prima", "contano dal secondo"],
	"fluoro": ["Più gas a ogni tocco", "secondi di gas di un tocco"],
	"nichel": ["Il bonus pieno arriva prima", "blocchi di giallo"],
	"boro": ["Il calore si perde più piano", "secondi per perdere un blocco"],
}

## Gli elementi il cui ruolo dice che un effetto non c'e: la frase non si scrive (R-GEN-469).
const SENZA_EFFETTO := ["idrogeno", "elio", "neon"]


## Che cosa mostra il foglio del nodo "id". Le chiavi: "nome" (vuoto se non si sa, se e il titolo o se il nodo e un
## elemento), "titolo", "misura"
## e "valori" (nessuno, uno o due: adesso e dopo), "livello" e "livelli" (0 se il nodo ne ha uno solo), "perche",
## "requisiti" ([testo, c'e], solo se ne manca uno e il nodo non e completo), "al_buio", "processo", "altre" (le righe
## sotto), "bottone" (vuoto se il nodo non si compra) e "senza_bottone" (perche).
static func di(p: Partita, id: String) -> Dictionary:
	var n := Albero.nodo_dell_albero(id)
	var noto := p.nodo_noto(id)
	var massimo := Albero.livello_massimo(id)
	var d := {"id": id, "noto": noto, "nome": "", "titolo": "Ancora da scoprire", "misura": "", "valori": [],
		"livello": p.albero.livello(id), "livelli": massimo if massimo > 1 else 0, "perche": "", "requisiti": [],
		"al_buio": quanti_al_buio(p, id), "processo": "", "altre": [], "bottone": bottone(p, id), "senza_bottone": ""}
	if d["bottone"].is_empty():
		d["senza_bottone"] = _perche_senza_bottone(p, id)
	var requisiti := p.requisiti_del_nodo(id)
	if p.albero.livello(id) < massimo and requisiti.any(func(r): return not bool(r[1])):
		d["requisiti"] = requisiti.map(func(r): return [_requisito(String(r[0])), bool(r[1])])
	if noto:
		var elemento := "azoto" if id == "cno" else id
		_che_cosa_fa(p, id, d)
		# Il nome di un elemento e il suo numero, che la pietra porta gia sopra il foglio: non si ripete.
		var nome := Nomi.nodo(String(n["nome"]))
		if nome != d["titolo"] and n["tipo"] != "Elemento":
			d["nome"] = nome
		var perche := Nomi.nel_testo(TestiDellAlbero.perche(id))
		if perche.trim_suffix(".") != d["titolo"]:
			d["perche"] = perche
		if n["tipo"] == "Elemento":
			d["processo"] = _processo(p, elemento)
	# La Rotazione dice quale generatore apre il livello dopo (R-COS-2277).
	if noto and id == "rotazione" and p.albero.livello(id) < massimo:
		d["altre"].append("Con il prossimo livello si compra da solo: %s." % Nomi.generatore(p.albero.livello(id)))
	var prezzo := _riga_del_prezzo(p, id)
	if prezzo != "":
		d["altre"].push_front(prezzo)
	return d


## Un requisito a parole. Il nodo di un evento ha un nome suo, e nella Run l'evento si chiama come la sua voce: si dicono
## tutti e due (R-COS-2433).
static func _requisito(testo: String) -> String:
	var a_schermo := Nomi.voce(testo) if AlberoDegliElementi.NODI_DEGLI_EVENTI.has(testo) else testo
	return Nomi.nel_testo(testo) if a_schermo == testo else "%s (%s)" % [Nomi.nodo(testo), a_schermo]


## Il titolo, il numero in grande e le righe sotto di un nodo di cui si sa il nome.
static func _che_cosa_fa(p: Partita, id: String, d: Dictionary) -> void:
	var n := Albero.nodo_dell_albero(id)
	var dati := Albero.dati_del_nodo(id)
	# Un nodo di un evento ha un numero solo se e la frequenza, i Grumi o la fortuna: la raccolta e Raggio sicuro hanno un
	# livello solo, e il loro titolo dice tutto.
	if dati.get("scala", "") in ["frequenza", "fortuna"] or NUMERICI.has(id):
		_nodo_con_i_numeri(p, id, dati, d)
	elif n["tipo"] == "Elemento":
		_elemento(p, id, d)
	elif dati.get("scala", "") in TITOLI_DI_UN_LIVELLO:
		# Quale evento lo dice il nome del nodo, sotto il titolo.
		d["titolo"] = TITOLI_DI_UN_LIVELLO[dati["scala"]]
		_aggiungi_se_c_e(d, Nomi.effetto_del_nodo(CONDIZIONI.get(id, "")))
	else:
		var effetto := Nomi.effetto_del_nodo(TestiDellAlbero.effetto_del_nodo(id, p.albero.livello(id), p.albero)
			if Albero.di_oggi(id) else TestiDellAlbero.effetto(id))
		# Il capitolo 2 lo apre la prima delle due stelle: la scheda dell'altra, dopo, non lo promette piu.
		if id in AlberoDegliElementi.NODI_DEL_CAPITOLO_2 and p.capitolo() < 2:
			effetto = effetto.trim_suffix(".") + "; apre il capitolo 2."
		if TITOLI.has(id):
			d["titolo"] = Nomi.effetto_del_nodo(TITOLI[id])
			if RIGHE_DEGLI_EVENTI.has(id):
				d["altre"].append(Nomi.effetto_del_nodo(RIGHE_DEGLI_EVENTI[id]))
			elif not id in DETTI_DAL_TITOLO:
				d["altre"].append(_senza_il_titolo(effetto, d["titolo"]))
		else:
			d["titolo"] = effetto.trim_suffix(".")


## La frase dell'effetto senza le parole che il titolo ha gia detto (R-GEN-469): quando comincia con il titolo resta il
## seguito, quando finisce con il titolo resta l'inizio; le altre restano come sono.
static func _senza_il_titolo(frase: String, titolo: String) -> String:
	for segno in [": ", ", "]:
		if frase.begins_with(titolo + segno):
			var seguito := frase.substr((titolo + segno).length())
			return seguito.left(1).to_upper() + seguito.substr(1)
		var coda: String = segno + titolo.to_lower() + "."
		if frase.to_lower().ends_with(coda):
			return frase.left(frase.length() - coda.length()) + "."
	return frase


static func _nodo_con_i_numeri(p: Partita, id: String, dati: Dictionary, d: Dictionary) -> void:
	if dati.has("evento"):
		d["titolo"] = Nomi.nodo(String(dati["nome"]))
		d["misura"] = _misura_dell_evento(id, dati)
	else:
		d["titolo"] = ("La %s produce di più" % Nomi.generatore_breve(1)) if id == "cno" else Nomi.nel_testo(NUMERICI[id][0])
		d["misura"] = Nomi.nel_testo(NUMERICI[id][1])
	var l := p.albero.livello(id)
	var adesso: String = TestiDellAlbero.numeri_dell_effetto(id, l, p.albero)["ora"]
	d["valori"] = [adesso]
	if l < Albero.livello_massimo(id):
		d["valori"].append(String(TestiDellAlbero.numeri_dell_effetto(id, l + 1, p.albero)["ora"]))
	var condizione := _condizione(p, id)
	if condizione != "":
		d["altre"].append(condizione)


static func _misura_dell_evento(id: String, dati: Dictionary) -> String:
	if dati["scala"] == "fortuna":
		return "probabilità di una voce rara"
	return "gas di ogni grumo" if id == "grumo_ricompensa" else "attesa tra una volta e l'altra"


## La condizione di un nodo con i numeri, con il valore di adesso e quello del livello dopo quando ha un numero suo.
static func _condizione(p: Partita, id: String) -> String:
	match id:
		"innesco":
			var l := p.albero.livello(id)
			var secondi: String = TestiDellAlbero.numeri_dell_effetto(id, l, p.albero)["secondi"]
			if l < Albero.livello_massimo(id):
				secondi += " " + Nomi.livello_dopo(TestiDellAlbero.numeri_dell_effetto(id, l + 1, p.albero)["secondi"])
			return "L'innesco dura %s secondi." % secondi
		"tocco_gas":
			return "Tenendo premuto ne fa %s al secondo, senza limite." % TestiDellAlbero._cifra(RegoleCapitolo1.TAP_AL_SECONDO)
		"tocco_calore":
			return "Nel rosso il bonus si perde per %s secondi." % TestiDellAlbero._cifra(Tocco.ATTESA_DEL_ROSSO)
	return Nomi.effetto_del_nodo(CONDIZIONI.get(id, ""))


## Un elemento: che cosa accende, se e del tronco; il numero che sposta nella stella dopo, se ne ha uno; se no dove
## arriva.
static func _elemento(p: Partita, id: String, d: Dictionary) -> void:
	var elemento := "azoto" if id == "cno" else id
	var dove := Nomi.nel_testo(TestiDellAlbero.effetto(id))
	var dopo := Nomi.nel_testo(TestiDellAlbero.nella_stella_dopo(id, p))
	if elemento in SENZA_EFFETTO:
		dopo = ""
	var k := AlberoDegliElementi.ACCENDE.find(elemento)
	if k >= 0 or elemento == "ossigeno":
		# L'effetto di questi e il generatore che accendono, e il titolo lo dice.
		if k == 0:
			d["titolo"] = "Accende l'accrescimento"
		elif k > 0:
			d["titolo"] = "Accende la %s" % Nomi.generatore_breve(k)
		else:
			d["titolo"] = "La %s fa anche %s" % [Nomi.generatore_breve(2), Nomi.numero("ossigeno")]
		_aggiungi_se_c_e(d, dopo)
		return

	var coppia := EffettiDegliElementi.coppia(p, elemento)
	var condizione := ""
	if ELEMENTI_CON_UN_NUMERO.has(elemento):
		d["titolo"] = Nomi.nel_testo(ELEMENTI_CON_UN_NUMERO[elemento][0])
		d["misura"] = Nomi.nel_testo(ELEMENTI_CON_UN_NUMERO[elemento][1])
		if elemento == "fluoro":
			condizione = "Con Pioggia di gas al livello %d." % maxi(p.albero.livello("tocco_gas"), 1)
		elif elemento == "boro":
			condizione = "Con Compressione del nucleo."
		elif elemento == "cloro":
			condizione = "Con Venti stellari."
	elif EffettiDegliElementi.ATTESE.has(elemento):
		d["titolo"] = "%s più spesso" % Nomi.voce(EffettiDegliElementi.ATTESE[elemento][0])
		d["misura"] = "attesa, in secondi"
	elif EffettiDegliElementi.PESI_DELLA_POLVERE.has(elemento):
		d["titolo"] = "La stella intermedia dà più metalli"
		d["misura"] = "quota di metallicità"
	elif elemento == "potassio":
		var copie := EffettiDegliElementi.copie_del_potassio(p.albero)
		d["titolo"] = "%s copie in più di %s" % [_in_parole(copie).capitalize(), Nomi.voce("Nana bruna")]
		# La frase di prima ripeterebbe il titolo: resta solo da dove arrivano le copie.
		_aggiungi_se_c_e(d, Nomi.nel_testo("Con la nube troppo piccola."))
		_aggiungi_se_c_e(d, dove)
		return
	elif EffettiDegliElementi.ha_un_seme(elemento):
		var resta: String = EffettiDegliElementi.SEMI_CHE_DECADONO.get(elemento, elemento)
		# Chi parte, e con quanto, lo dice la frase sotto: in grande sta che cosa si ha.
		d["titolo"] = "Si parte con un po' di %s" % Nomi.numero(resta)
		_aggiungi_se_c_e(d, dopo)
		_aggiungi_se_c_e(d, dove)
		return
	else:
		# Un elemento senza un numero suo (il litio, l'indio): il titolo dice dove arriva.
		d["titolo"] = dove.trim_suffix(".")
		_aggiungi_se_c_e(d, dopo)
		return

	if coppia.is_empty():
		# Il numero non si sa ancora (i venti senza il loro nodo): la frase dice il guadagno e la condizione.
		d["misura"] = ""
		_aggiungi_se_c_e(d, dopo)
	else:
		# Il prima e il dopo, con il nodo chiuso o aperto (R-COS-1850).
		d["valori"] = [coppia["prima"], coppia["dopo"]]
		_aggiungi_se_c_e(d, Nomi.nel_testo(condizione))
	_aggiungi_se_c_e(d, dove)


static func _aggiungi_se_c_e(d: Dictionary, frase: String) -> void:
	if frase != "" and frase.trim_suffix(".") != d["titolo"]:
		d["altre"].append(frase)


## Quanti figli di un nodo mai preso non si vedono ancora (R-COS-2337): senza i nomi.
static func quanti_al_buio(p: Partita, id: String) -> int:
	if p.albero.livello(id) > 0:
		return 0
	var quanti := 0
	for n in Albero.NODI_DELL_ALBERO:
		if n.get("genitore", "") == id and not p.nodo_visibile(n["id"]):
			quanti += 1
	return quanti


static func frase_al_buio(quanti: int) -> String:
	return "Sotto, ancora al buio, %s" % ("un nodo" if quanti == 1 else "%s nodi" % _in_parole(quanti))


static func _in_parole(quanti: int) -> String:
	return PAROLE[quanti] if quanti < PAROLE.size() else str(quanti)


## Il processo di un elemento con il suo conto, in piccolo (R-COS-1891).
static func _processo(p: Partita, elemento: String) -> String:
	var processo := EffettiDegliElementi.processo_dell_elemento(elemento)
	if processo == "":
		return ""
	var aperti := EffettiDegliElementi.aperti_del_processo(p.albero, processo)
	var tutti := EffettiDegliElementi.elementi_del_processo(processo).size()
	var riga := "%s, %d elementi su %d" % [Nomi.nodo(EffettiDegliElementi.nome_del_processo(processo)), aperti, tutti]
	if aperti == tutti:
		return "%s %s: ognuno conta due volte" % [EffettiDegliElementi.SEGNO_DEL_PROCESSO_COMPLETO, riga]
	return riga


## Il bottone in fondo al foglio: {"veste", "scritta", "sotto", "acceso"}, o vuoto per un nodo che non si compra (del
## tronco, e non pronto). Il bottone compra solo al reset (R-COS-446): se ora non si puo e blu e dice che cosa manca
## (R-COS-837, R-COS-838); al livello massimo la spunta "Completo" (R-COS-839).
static func bottone(p: Partita, id: String) -> Dictionary:
	var n := Albero.nodo_dell_albero(id)
	# Un nodo del tronco pronto si prende con un tocco, pagando 1 di metallicita (R-COS-1677, R-COS-1849).
	if AlberoDegliElementi.pronto(p.albero, id):
		var prezzo := p.costo_del_tronco([id])
		if p.puo_prendere_il_tronco([id]):
			return _bottone(ARANCIO, _prezzo(prezzo), "", true)
		var manca := "ok al reset" if p.metallicita_spendibile.almeno(prezzo) \
				else "mancano %d" % ceili(prezzo - p.metallicita_spendibile.a_float())
		return _bottone(BLU, _prezzo(prezzo), manca, false)
	# Un nodo del tronco non si compra: si apre giocando (R-COS-1449).
	if n.get("aperto_dall_inizio", false) or n.get("si_apre_giocando", false):
		return {}
	var c := p.albero.costo(id)
	if c < 0:
		return _bottone(COMPLETO, "Completo", "", false)
	if p.puo_comprare_nodo(id):
		return _bottone(ARANCIO, _prezzo(c), "", true)
	return _bottone(BLU, _prezzo(c), _che_cosa_manca(p, id), false)


## Il prezzo sul bottone: la stellina della metallicita e quanta ne vuole.
static func _prezzo(quanto: int) -> String:
	return "%s %d" % [Nomi.STELLINA, quanto]


static func _bottone(veste: String, scritta: String, sotto: String, acceso: bool) -> Dictionary:
	return {"veste": veste, "scritta": scritta, "sotto": sotto, "acceso": acceso}


## Perche il nodo non si compra adesso, in poche parole.
static func _che_cosa_manca(p: Partita, id: String) -> String:
	if not p.nodo_aperto(id):
		if AlberoDegliElementi.comprabile(p, id, false):
			# I requisiti ci sono e manca solo l'elemento del prezzo (R-COS-1897): la metallicita puo bastare gia.
			return "serve %s" % nome_dell_elemento(Albero.prezzo_in_elementi(id)[0])
		var mancanti := p.requisiti_del_nodo(id).filter(func(r): return not bool(r[1])).size()
		return "ti manca una cosa" if mancanti <= 1 else "ti mancano %s cose" % _in_parole(mancanti)
	var mancano := p.mancano_per_il_nodo(id)
	# La chiusura della run del Sole non compra nodi (R-COS-612): anche li si compra al reset dopo.
	if not p.al_reset or p.chiusura_del_sole:
		if mancano > 0:
			return "mancano %d" % mancano
		return "ok al reset dopo la chiusura" if not p.al_reset and p.e_la_run_del_sole else "ok al reset"
	if mancano > 0:
		return "mancano %d" % mancano
	# La metallicita basta e il nodo non si compra: di solito c'e un nodo del tronco da prendere prima (R-COS-1842).
	return "" if p.tronco_da_prendere().is_empty() else "prima i pronti"


static func _perche_senza_bottone(p: Partita, id: String) -> String:
	if Albero.nodo_dell_albero(id).get("aperto_dall_inizio", false):
		return "Aperto dall'inizio."
	return "Aperto giocando." if AlberoDegliElementi.aperto(p.albero, id) else "Si apre giocando, con le prime stelle."


## La riga dell'elemento che il prossimo acquisto di un nodo chiede, con quanto ne ha la partita (R-COS-1894, R-COS-1902);
## la metallicità la dice il bottone. Vuota se il nodo non lo chiede o e al massimo.
static func _riga_del_prezzo(p: Partita, id: String) -> String:
	var prezzo := Albero.prezzo_in_elementi(id)
	if prezzo.is_empty() or p.albero.costo(id) < 0:
		return ""
	# Cio che hai si scrive per difetto: con poco meno del prezzo il foglio non dice di averne quanto serve.
	return "Costa anche %s di %s (ne hai %s)." % [quantita(float(prezzo[1])), nome_dell_elemento(prezzo[0]),
		quantita(maxf(AlberoDegliElementi.elementi_che_restano(p, prezzo[0]), 0.0), true)]


static func nome_dell_elemento(elemento: String) -> String:
	var n := Albero.nodo_dell_albero(elemento)
	return Nomi.nodo(String(n["nome"])) if not n.is_empty() else elemento


## Una quantita di elementi con due cifre significative, con la virgola: 11, 1,1, 0,034, 0,00017. Gli zeri dopo la
## virgola si tolgono. "per_difetto" taglia invece di arrotondare.
static func quantita(x: float, per_difetto := false) -> String:
	if x <= 0.0:
		return "0"
	var decimali := 0
	if x < 100.0:
		decimali = 1 if x >= 10.0 else (2 if x >= 1.0 else 1 - int(floorf(log(x) / log(10.0))))
	var scala := pow(10.0, decimali)
	if per_difetto:
		# Il margine e quello di prezzo_pagabile: un numero che per i conti basta non perde l'ultima cifra.
		x = floorf(x * scala * (1.0 + 1e-9)) / scala
	else:
		# Il mezzo va in su ovunque: "%.0f" lo decide il sistema, e tra Windows e Linux cambia.
		x = roundf(x * scala) / scala
	var testo := ("%." + str(decimali) + "f") % x
	if "." in testo:
		testo = testo.rstrip("0").rstrip(".")
	return testo.replace(".", ",")
