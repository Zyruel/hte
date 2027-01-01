class_name Capitolo5
extends RefCounted
## Il capitolo 5, Sistemi planetari, quello che succede fuori dalla run (il disco della run e in disco.gd): quando si
## apre, il disco all'accensione, i pianeti che nascono al reset con le voci rare del disco, il disco protoplanetario
## e il peso dell'album Pianeti. Solo conti, senza nodi di Godot: la partita chiama queste funzioni, nell'ordine del
## simulatore.
##
## Le regole: docs/cosmo/01-design-capitolo-5.md (da R-COS-280 a R-COS-290, da R-COS-593 a R-COS-599 e, per il
## prototipo, da R-COS-1330 a R-COS-1335) e docs/cosmo/01-design-album-altri.md, Pianeti. I numeri sono quelli del
## simulatore (partita_dei_capitoli.py, _capitolo_5_al_reset e peso_dei_pianeti), letti il 2026-11-28.

const D := preload("res://logica/dati_degli_album.gd")

const DISCO_PROTOPLANETARIO := "Disco protoplanetario"
const PIANETA_DI_LAVA := "Pianeta di lava"
const PIANETA_ERRANTE := "Pianeta errante"
const ATTORNO_A_DUE_STELLE := "Pianeta attorno a due stelle"
const ATTORNO_A_UNA_PULSAR := "Pianeta attorno a una pulsar"
## Il peso dell'album Pianeti (R-COS-332, R-COS-371): 1 + strati aperti / 26, fino al tetto 2, sui totali contati di
## ferro, ossigeno, silicio e magnesio nella Tavola, anche quelli di prima (retroattivo).
const ELEMENTI_DEL_PESO := ["ferro", "ossigeno", "silicio", "magnesio"]
const TETTO_DEL_PESO := 2.0
const STRATI_DEL_PESO := 26.0


## Il capitolo 5 si apre al reset (R-COS-239, R-COS-316, R-COS-650): con il capitolo 4 aperto e la metallicita totale
## alla soglia Polvere, contata come quella del capitolo 4.
static func si_apre(capitolo_4_aperto: bool, totale: float) -> bool:
	return capitolo_4_aperto and totale >= Capitolo4.SOGLIA_POLVERE


## All'accensione: il disco c'e nelle run partite con il capitolo 5 aperto (R-COS-593), con la metallicita totale della
## run, il compagno al posto, le righe del disco della Tavola e i nodi del capitolo 5 (da R-COS-978 a R-COS-981).
static func accendi_il_disco(p: Partita) -> void:
	# Il disco c'e solo con il nodo Disco protoplanetario (R-COS-1641).
	if not p.aperto_il_capitolo(5) or not AlberoDegliElementi.aperto(p.albero, AlberoDegliElementi.DISCO):
		p.disco.spegni()
		return
	p.disco.prepara(p.classe, p.metallicita_totale.a_float(), p.quota_del_compagno() > 0.0,
		p.effetti_tavola.get("disco", {}), BonusDegliEventi.effetti_del_disco(p))


## Il peso dell'album Pianeti con questi strati aperti: 1 senza strati.
static func peso_dei_pianeti(strati: int) -> float:
	return minf(TETTO_DEL_PESO, 1.0 + float(strati) / STRATI_DEL_PESO)


## Il moltiplicatore del totale contato di un elemento nella Tavola: il peso per ferro, ossigeno, silicio e magnesio,
## 1 per gli altri.
static func peso_dell_elemento(album: Album, elemento: String) -> float:
	if not elemento in ELEMENTI_DEL_PESO:
		return 1.0
	return peso_dei_pianeti(album.strati_dell_album("Pianeti"))


## Il reset della partita, dopo il capitolo 4 (R-COS-596, R-COS-283, R-COS-289, R-COS-290, R-COS-062): nelle run con il
## disco, un pianeta per zona; con un resto al posto compagno il pianeta attorno a due stelle, con la Pulsar quello
## attorno a una pulsar; un tentativo del pianeta di lava se la zona calda ha dato un pianeta, e del pianeta errante se
## ne e nato almeno uno. Poi l'apertura del capitolo e il disco protoplanetario: la prima copia all'apertura, la copia
## n a n volte la soglia Polvere, una per reset, fino allo strato 2 (A-COS-101). Scrive nel riepilogo "pianeti" (le
## voci del disco) e aggiunge tutte le voci a "voci".
static func al_reset(p: Partita, riepilogo: Dictionary) -> void:
	var date := []
	if p.disco.attivo:
		riepilogo["disco"] = {"massa_calda": p.disco.massa[Disco.CALDA], "massa_fredda": p.disco.massa[Disco.FREDDA],
			"livelli_calda": p.disco.livelli[Disco.CALDA], "livelli_fredda": p.disco.livelli[Disco.FREDDA]}
		var pianeti := p.disco.pianeti()
		for v in pianeti:
			p.album.aggiungi_copia(v)
		date += pianeti
		if not pianeti.is_empty():
			var resto := p.compagno.resto if p.quota_del_compagno() > 0.0 else ""
			if resto == Compagno.PULSAR:
				p.album.aggiungi_copia(ATTORNO_A_UNA_PULSAR)
				date.append(ATTORNO_A_UNA_PULSAR)
			elif resto != "":
				p.album.aggiungi_copia(ATTORNO_A_DUE_STELLE)
				date.append(ATTORNO_A_DUE_STELLE)
			if p.disco.voce[Disco.CALDA] != "" and p.album.tenta(PIANETA_DI_LAVA):
				date.append(PIANETA_DI_LAVA)
			if p.album.tenta(PIANETA_ERRANTE):
				date.append(PIANETA_ERRANTE)
		riepilogo["pianeti"] = date.duplicate()
	# Con l'albero degli elementi anche il nodo Polvere (R-COS-1644); il disco protoplanetario con il suo nodo (R-COS-1641).
	if not p.aperto_il_capitolo(5) and si_apre(p.aperto_il_capitolo(4), p.metallicita_totale.a_float()) \
			and AlberoDegliElementi.apertura_comprata(p.albero, 5):
		p.apri_il_capitolo(5)
	if p.aperto_il_capitolo(5) and AlberoDegliElementi.aperto(p.albero, AlberoDegliElementi.DISCO):
		var copie := p.album.copie_di(DISCO_PROTOPLANETARIO)
		var dovute := Album.copie_a_n_volte_la_soglia(p.metallicita_totale.a_float(), Capitolo4.SOGLIA_POLVERE)
		if copie == 0 or copie < dovute:
			p.album.aggiungi_copia(DISCO_PROTOPLANETARIO)
			date.append(DISCO_PROTOPLANETARIO)
	riepilogo["voci"] += date
