class_name Potenziamenti
extends RefCounted
## I potenziamenti di un generatore: cio che moltiplica la sua produzione, o le toglie l'idrogeno da spendere come il
## compagno. Servono alla scheda del generatore (R-COS-1377, R-COS-1378, R-COS-1379) e ai simboli accanto al nome
## (R-COS-1380, R-COS-1381), scelte di design del 2026-11-28.
##
## Qui c'e il conto, non la vista (R-GEN-327): la scheda mostra i numeri di conto(), e i simboli i tipi di simboli().
## conto() rifa la produzione con gli stessi passi di Partita.produzione_al_secondo, uno per uno e nello stesso ordine,
## cosi il totale della scheda e il numero della riga del generatore: una prova lo controlla
## (prove_dei_potenziamenti.gd). Se produzione_al_secondo cambia, cambia anche qui.

## I tipi di potenziamento, nell'ordine della scheda e dei simboli (la tabella di R-COS-1381). Ogni tipo ha la sua
## icona a Lastre in vista/icone.gd e il suo colore in vista/stile.gd.
const CLASSE := "classe"
const DESTINI := "destini"
const CNO := "cno"
const CALORE := "calore"
const SPINTA := "spinta"
const FASE_LUNGA := "fase_lunga"
const RIGHE := "righe"
const COMPAGNO := "compagno"
const ORDINE := [CLASSE, DESTINI, CNO, CALORE, SPINTA, FASE_LUNGA, RIGHE, COMPAGNO]


## Il conto della scheda del generatore k, come un dizionario:
## - "livello": il livello del generatore;
## - "cattura_lenta": vero per la cattura lenta, che non ha base e raddoppi (R-COS-1379);
## - "base", "raddoppi", "fattore_dei_raddoppi", "prossimo_raddoppio": la partenza delle fusioni, la base al secondo
##   per un livello, quante volte ha raddoppiato, per quanto, e a quale livello raddoppia ancora;
## - "partenza": la produzione prima dei potenziamenti (NumeroGrande);
## - "potenziamenti": una lista di {"tipo", "nome", "sotto", "fattore"}, uno per ogni potenziamento con un fattore
##   diverso da 1, nell'ordine di ORDINE; "nome" e "sotto" sono le parole della scheda, con i nomi umani;
## - "totale": la produzione al secondo, la partenza per tutti i fattori (NumeroGrande);
## - "compagno": {} senza compagno; con il compagno sull'accrescimento {"quota", "da_spendere"}, la parte
##   dell'idrogeno prodotto che prende e quanto ne resta da spendere al secondo (R-COS-563);
## - "elementi": gli altri elementi, una lista di {"elemento", "per_unita", "fattore", "da", "al_secondo"}: quanto ne
##   esce per ogni unita del prodotto, il fattore delle righe della Tavola che lo alzano, gli elementi di quelle
##   righe, quanto al secondo. Per la cattura lenta sono tutti i suoi elementi, dal piu abbondante, e "per_unita" e 0.
static func conto(p: Partita, k: int) -> Dictionary:
	if k == Partita.CL.INDICE:
		return _conto_della_cattura_lenta(p)
	var g: Dictionary = Partita.R.GENERATORI[k]
	var livello: int = p.livelli[k]
	var raddoppi: int = livello / Partita.R.LIVELLI_PER_RADDOPPIO
	var fattore_dei_raddoppi := pow(Partita.R.FATTORE_DI_RADDOPPIO, raddoppi)
	var partenza := NumeroGrande.da(g["produzione_base"] * livello).per(fattore_dei_raddoppi)
	var lista := []
	# La classe: tutti i generatori della catena (R-COS-363). La stella massiccia, x1, non ha la riga.
	var classe: float = Classi.profilo(p.classe)["produzione"]
	_aggiungi(lista, CLASSE, Classi.PROFILI[p.classe]["nome"], "la classe della run", classe)
	# Destini stellari: solo l'accrescimento, dalla run dopo ogni strato (R-COS-539).
	if k == 0:
		_aggiungi(lista, DESTINI, "Destini stellari", "album, dalla run dopo ogni strato", p.album.accrescimento)
	# Il Ciclo CNO: solo la fusione dell'idrogeno (R-COS-317).
	if k == 1:
		_aggiungi(lista, CNO, "Ciclo CNO, liv. %d" % p.albero.livello("cno"), "nodo dell'albero, per sempre",
			p.albero.fattore_cno())
	# Il calore del nucleo: le fusioni, con la Compressione del nucleo (R-COS-807); e quello di adesso.
	if k >= 1:
		_aggiungi(lista, CALORE, "Calore del nucleo", "Compressione del nucleo, finché il nucleo è caldo",
			p.tocco.fattore_del_calore(p.albero))
	# La spinta della Fusione con una galassia nana: tutti i generatori della stella (R-COS-916).
	_aggiungi(lista, SPINTA, "Spinta della Fusione", "dal banco, " + durata_della_spinta(p),
		p.banco.fattore_della_spinta())
	# La fase lunga dell'intermedia, dopo l'avviso (R-COS-1024).
	_aggiungi(lista, FASE_LUNGA, "Fase lunga", "dopo l'avviso la stella va più piano", p.velocita_della_stella())
	var totale := partenza
	for voce in lista:
		totale = totale.per(voce["fattore"])
	var compagno := {}
	if k == 0 and p.quota_del_compagno() > 0.0:
		compagno = {"quota": p.quota_del_compagno(), "da_spendere": totale.per(p.idrogeno_libero())}
	return {"livello": livello, "cattura_lenta": false, "base": float(g["produzione_base"]), "raddoppi": raddoppi,
		"fattore_dei_raddoppi": fattore_dei_raddoppi,
		"prossimo_raddoppio": (raddoppi + 1) * Partita.R.LIVELLI_PER_RADDOPPIO,
		"partenza": partenza, "potenziamenti": lista, "totale": totale, "compagno": compagno,
		"elementi": _altri_elementi(p, k, totale)}


## Gli altri elementi della fusione k, con le righe di Quota della Tavola (R-COS-535): gli stessi numeri di
## Partita.produzione_degli_elementi, con in piu il rapporto e da quali righe viene il fattore.
static func _altri_elementi(p: Partita, k: int, totale: NumeroGrande) -> Array:
	var quota := p._quota_nella_run()
	var altri := p.in_piu(k)
	var risultato := []
	for elemento in altri:
		# Un elemento chiuso nell'albero degli elementi non esce, e la scheda non lo dice (R-COS-1440).
		if not AlberoDegliElementi.elemento_aperto(p.albero, elemento):
			continue
		var f: float = quota.get(elemento, 1.0)
		risultato.append({"elemento": elemento, "per_unita": float(altri[elemento]), "fattore": f,
			"da": _righe_su(p, elemento, ["run", "run_intermedia"]) if f != 1.0 else [],
			"al_secondo": totale.per(altri[elemento] * f)})
	return risultato


## Gli elementi delle righe della Tavola accese che alzano "elemento" nei posti "dove": per dire "dall'azoto".
static func _righe_su(p: Partita, elemento: String, dove: Array) -> Array:
	var accese: Dictionary = p.effetti_tavola.get("righe", {})
	var intermedia := Classi.finale(p.classe) == Classi.CATTURA_LENTA
	var da := []
	for riga in RigheDellaTavola.RIGHE:
		if not riga["dove"] in dove or not elemento in riga["tocca"]:
			continue
		if riga["dove"] == "run_intermedia" and not intermedia:
			continue
		if float(accese.get(riga["codice"], 1.0)) != 1.0 and not riga["aiuta"] in da:
			da.append(riga["aiuta"])
	return da


## La scheda della cattura lenta (R-COS-1379): la partenza e cio che da al suo livello senza le righe; poi le righe
## sulla sacca (i semi e i neutroni), le righe sugli elementi (Quota, Trasformazione, le porte) e la fase lunga, ognuna
## con il fattore che da al totale. I fattori delle righe sono rapporti tra due conti di CatturaLenta.produzione, cosi
## la partenza per i fattori fa il totale anche se la sacca non cresce in linea retta con i neutroni.
static func _conto_della_cattura_lenta(p: Partita) -> Dictionary:
	var livello: int = p.livelli[Partita.CL.INDICE]
	var righe: Dictionary = p.effetti_tavola.get("cattura_lenta", {})
	var senza := _somma(Partita.CL.produzione(livello, {}))
	var sacca := _somma(Partita.CL.produzione(livello,
		{"semi": righe.get("semi", 1.0), "neutroni": righe.get("neutroni", 1.0)}))
	var con_tutte := _somma(Partita.CL.produzione(livello, righe))
	var lista := []
	if senza > 0.0:
		_aggiungi(lista, RIGHE, "Righe della Tavola sulla sacca", "i semi e i neutroni, per sempre", sacca / senza)
	if sacca > 0.0:
		_aggiungi(lista, RIGHE, "Righe della Tavola sugli elementi", "Quota, Trasformazione e porte, per sempre",
			con_tutte / sacca)
	_aggiungi(lista, FASE_LUNGA, "Fase lunga", "dopo l'avviso la stella va più piano", p.velocita_della_stella())
	var totale := NumeroGrande.da(senza)
	for voce in lista:
		totale = totale.per(voce["fattore"])
	var quota: Dictionary = righe.get("quota", {})
	var elementi := []
	for coppia in p.produzione_degli_elementi(Partita.CL.INDICE):
		var f: float = quota.get(coppia[0], 1.0)
		elementi.append({"elemento": coppia[0], "per_unita": 0.0, "fattore": f,
			"da": _righe_su(p, coppia[0], ["cattura_lenta"]) if f != 1.0 else [], "al_secondo": coppia[1]})
	return {"livello": livello, "cattura_lenta": true, "base": 0.0, "raddoppi": 0, "fattore_dei_raddoppi": 1.0,
		"prossimo_raddoppio": 0, "partenza": NumeroGrande.da(senza), "potenziamenti": lista, "totale": totale,
		"compagno": {}, "elementi": elementi}


## I tipi dei simboli accanto al nome del generatore k (R-COS-1380): un simbolo per ogni potenziamento che agisce
## adesso, nell'ordine di ORDINE, una volta sola per tipo; le righe della Tavola anche quando alzano solo un altro
## elemento; il compagno quando prende l'idrogeno.
static func simboli(p: Partita, k: int) -> Array:
	var c := conto(p, k)
	var tipi := []
	for voce in c["potenziamenti"]:
		if not voce["tipo"] in tipi:
			tipi.append(voce["tipo"])
	for e in c["elementi"]:
		if e["fattore"] != 1.0 and not RIGHE in tipi:
			tipi.append(RIGHE)
	if not c["compagno"].is_empty():
		tipi.append(COMPAGNO)
	tipi.sort_custom(func(a, b): return ORDINE.find(a) < ORDINE.find(b))
	return tipi


## Quanto dura la spinta che agisce, per la scheda: "questa run", "questa run e la prossima" con una Fusione o con
## Spinta lunga che la prolunga (R-COS-977, R-COS-1007). Vuoto se la spinta non agisce.
static func durata_della_spinta(p: Partita) -> String:
	if not p.banco.spinta_della_run:
		return ""
	return "questa run e la prossima" if p.banco.spinta_in_attesa > 0 else "questa run"


static func _aggiungi(lista: Array, tipo: String, nome: String, sotto: String, fattore: float) -> void:
	if fattore != 1.0:
		lista.append({"tipo": tipo, "nome": nome, "sotto": sotto, "fattore": fattore})


static func _somma(uscita: Dictionary) -> float:
	var s := 0.0
	for e in uscita:
		s += uscita[e]
	return s
