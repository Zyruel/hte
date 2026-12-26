class_name StratiDellaRun
extends RefCounted
## Che cosa mostra la stella della Run in 3D adesso (R-COS-1959): quali strati ci sono, quali sono accesi e si possono
## comprare, quanto manca al raddoppio di ognuno (R-COS-1996) e quanto e pieno il cuore (R-COS-1972). Solo conti: la
## vista (stella_solida.gd) li disegna.


## Vero se il generatore k ha la sua riga, e quindi il suo strato: acceso, oppure il prossimo della catena, quello
## che si vede spento perche quello prima ha un livello; l'accrescimento e la prima fusione ci sono sempre.
static func visibile(partita: Partita, k: int) -> bool:
	return (partita.generatore_acceso(k) or (k > 0 and partita.livelli[Partita.generatore_prima_di(k)] > 0)
		or k < 2)


## Lo stato di adesso:
##   "accrescimento": la riga dell'Accrescimento, fuori dalla superficie;
##   "strati": le fusioni visibili, dal fuori verso il cuore;
##   ogni riga e {"k", "acceso", "comprabile", "fronte"}: il fronte e la parte gia fatta verso il prossimo
##   raddoppio, da 0 a 1;
##   "cuore": quanto e pieno, da 0 a 1; "pieno": l'avviso di fine vita e arrivato; "ferma": la stella molto massiccia
##   ferma all'avviso (R-COS-862);
##   "gas": vero se il disco dell'Accrescimento si vede.
static func stato(partita: Partita) -> Dictionary:
	var strati := []
	for k in strati_visibili(partita):
		strati.append(_riga(partita, k))
	return {"accrescimento": _riga(partita, 0), "strati": strati,
		"cuore": quota_del_cuore(partita), "pieno": partita.avviso, "ferma": partita.stella_ferma(),
		# Il disco del capitolo 5 prende il posto del disco del gas (R-COS-1985).
		"gas": partita.livelli[0] > 0 and not partita.stella_ferma() and not partita.disco.attivo}


## Quanto e pieno il cuore, da 0 a 1.
static func quota_del_cuore(partita: Partita) -> float:
	var quota := partita.quantita_prodotta(partita.prodotto_di_fine_vita()).a_float() / partita.soglia_di_fine_vita()
	return clampf(quota, 0.0, 1.0)


## Lo stato che serve a disegnare la stella: quello di stato(), piu com'e invecchiata adesso ("superficie" e
## "spessori", da StellaCheInvecchia) e "run", il numero della run, perche il disegno di una stella nuova non parta
## dai colori di quella di prima. Sta a parte perche le righe degli strati non lo usano, e il conto si paga.
static func stato_del_disegno(partita: Partita) -> Dictionary:
	var s := stato(partita)
	s["superficie"] = StellaCheInvecchia.superficie(partita)
	s["spessori"] = StellaCheInvecchia.spessori(partita, s["strati"].map(func(riga: Dictionary) -> int: return riga["k"]))
	s["run"] = partita.numero_run
	return s


## Quanti generatori visibili possono comprare un livello adesso: la freccia in fondo alla vista stella (R-COS-1968).
static func acquisti_pronti(partita: Partita) -> int:
	var quanti := 0
	for k in partita.generatori():
		if visibile(partita, k) and partita.puo_comprare(k, 1):
			quanti += 1
	return quanti


## Che cosa dice un generatore visibile e non ancora acceso (R-COS-1959).
static func perche_spento(partita: Partita, k: int) -> String:
	# La stella molto massiccia ferma all'avviso (R-COS-228): i generatori non producono piu.
	if partita.stella_ferma():
		return "Fermo: la stella aspetta la fine"
	if partita.fase != Partita.Fase.ACCESA:
		return "Si accende con la stella"
	# La cattura lenta si apre all'avviso, e si paga con il carbonio prodotto dopo (R-COS-214, R-COS-216).
	if k == Partita.CL.INDICE:
		return "Si apre all'avviso di fine vita, con il %s prodotto dopo" % Nomi.numero("carbonio")
	return "Si accende con la fase prima"


## Gli elementi che pagano i generatori della classe (R-COS-774, R-COS-1967), quando la run ne ha prodotto o ne ha una
## scorta (del litio, R-COS-819, o degli achievement): le scorte sotto la stella. Il carbonio dell'intermedia entra con la
## cattura lenta, all'avviso: prima non si spende (R-COS-216).
static func scorte(partita: Partita) -> Array:
	var elementi := []
	for k in partita.generatori():
		var paga: String = Partita.dati_del_generatore(k)["paga"]
		if k == Partita.CL.INDICE and not partita.generatore_acceso(k):
			continue
		if not paga in elementi and (partita.prodotto.has(paga) or partita.scorta.has(paga)):
			elementi.append(paga)
	return elementi


## I generatori che hanno uno strato a schermo (le fusioni e la cattura lenta), dal fuori verso il cuore.
static func strati_visibili(partita: Partita) -> Array:
	return partita.generatori().filter(func(k): return k > 0 and visibile(partita, k))


static func _riga(partita: Partita, k: int) -> Dictionary:
	var fatti := partita.livelli[k] % RegoleCapitolo1.LIVELLI_PER_RADDOPPIO
	return {"k": k, "acceso": partita.generatore_acceso(k), "comprabile": partita.puo_comprare(k, 1),
		"fronte": 0.0 if partita.stella_ferma() else float(fatti) / RegoleCapitolo1.LIVELLI_PER_RADDOPPIO}
