extends RefCounted
## La base dei file di prove per tema (A-GEN-090): ogni file "prove_....gd" la eredita con
##     extends "res://prove/base_delle_prove.gd"
## e cosi ha tutto quello che e scritto qui come se fosse scritto in lui. Il lanciatore, prove.gd, crea ogni
## file con .new(self) e chiama la sua "esegui".
##
## Qui stanno "controlla" e "vicini", che passano la chiamata al lanciatore (il conto delle prove e uno solo),
## e il giocatore simulato che usano piu temi. Le funzioni sono quelle che stavano in prove.gd, spostate
## identiche il 2026-11-23.

const R := preload("res://logica/regole_capitolo_1.gd")

## Il lanciatore, prove.gd: tiene il conto. Senza tipo, perche e uno script che estende SceneTree e qui serve
## solo chiamarne le funzioni.
var prove


## _init e la funzione che Godot chiama quando l'oggetto nasce, con gli argomenti di .new(...).
func _init(principale) -> void:
	prove = principale


## Le prove del file, trovate da sole (prompt 81): ogni funzione che si chiama "prova_..." o "prove_..." e non vuole
## argomenti, nell'ordine in cui e scritta nel file. Fino al prompt 81 ogni file le elencava a mano qui, e una
## funzione scritta e non aggiunta all'elenco non girava mai, senza che niente fallisse. Una funzione d'aiuto che non e
## una prova si chiama senza quel prefisso (per esempio con il trattino basso davanti, "_partita_con").
func esegui() -> void:
	for nome in funzioni_di_prova():
		# call chiama una funzione dell'oggetto dato il suo nome. await aspetta la fine di una prova che a sua volta
		# aspetta dei fotogrammi (prove_delle_schermate_impaginate.gd); le altre vanno avanti subito.
		await call(nome)


## I nomi delle prove del file. get_script() e lo script del file di prove, e get_script_method_list() le sue
## funzioni, con quelle che eredita da questa base: per ognuna un dizionario con "name" e "args", nell'ordine in cui
## sono scritte.
func funzioni_di_prova() -> Array:
	var nomi := []
	for funzione in get_script().get_script_method_list():
		var nome: String = funzione["name"]
		if (nome.begins_with("prova_") or nome.begins_with("prove_")) and funzione["args"].is_empty() and not nome in nomi:
			nomi.append(nome)
	return nomi


func controlla(vero: bool, cosa: String) -> void:
	prove.controlla(vero, cosa)


func vicini(a: float, b: float, tolleranza_relativa: float = 1e-9) -> bool:
	return prove.vicini(a, b, tolleranza_relativa)


## Fa girare "prova" aspettando errori del motore che contengono "testo", e dice quanti sono: non contano come
## falliti (la sentinella del lanciatore, A-GEN-098). Gli altri errori contano come sempre.
func con_errori_attesi(prova: Callable, testo: String) -> int:
	return prove.con_errori_attesi(prova, testo)


# ---------- i casi scritti dal simulatore (R-GEN-318, A-GEN-088) ----------

## I numeri attesi delle prove contro il simulatore non sono copiati a mano: li scrive il simulatore, con
## tools/cosmo_casi_di_prova.py, in questo file, e le prove li leggono con caso(). Quando il bilanciamento cambia si
## rigenera il file e si lanciano le prove: dove il gioco non segue piu il simulatore, una prova fallisce.
const FILE_DEI_CASI := "res://prove/casi_dal_simulatore.json"

## Il contenuto del file, letto una volta sola per tutti i file di prove. "static var" e una variabile della classe,
## non del singolo oggetto: tutti i file di prove ereditano questa base, e la condividono.
static var _casi = null


## Un caso del file: "tema/nome", e se serve "tema/nome/parte". Il tema e il file di prove (contro_il_simulatore,
## capitolo_2, ...), il nome e il caso. I numeri del JSON arrivano tutti come float: un intero si confronta lo
## stesso con ==, perche 15 == 15.0 in GDScript e vero.
func caso(percorso: String):
	if _casi == null:
		# FileAccess.get_file_as_string legge un file intero; JSON.parse_string lo trasforma in dizionari e liste.
		_casi = JSON.parse_string(FileAccess.get_file_as_string(FILE_DEI_CASI))
		if _casi == null:
			controlla(false, "il file dei casi %s non si legge: rigeneralo con python tools/cosmo_casi_di_prova.py" % FILE_DEI_CASI)
			_casi = {"casi": {}}
	var dato = _casi["casi"]
	for parte in percorso.split("/"):
		if not (dato is Dictionary and dato.has(parte)):
			controlla(false, "nel file dei casi non c'e \"%s\": rigeneralo con python tools/cosmo_casi_di_prova.py" % percorso)
			return null
		dato = dato[parte]
	return dato


## Un dizionario di numeri del file dei casi con i valori interi: i livelli della tavola e le copie sono interi nel
## gioco, ma dal JSON arrivano come float (6.0); un conto come "copie x livello x livello" deve restare intero.
func interi(numeri: Dictionary) -> Dictionary:
	var risultato := {}
	for chiave in numeri:
		risultato[chiave] = int(numeri[chiave])
	return risultato


## Tutte le scritte che un nodo e i suoi figli mostrano.
func _scritte(nodo: Node) -> String:
	var parti := PackedStringArray()
	for n in [nodo] + nodo.find_children("*", "Control", true, false):
		if "text" in n:
			parti.append(String(n.text))
	return "\n".join(parti)


## Lascia passare dei fotogrammi: la prova si ferma finche il motore non li ha fatti.
func _aspetta(quanti: int = 3) -> void:
	for i in quanti:
		await prove.process_frame


# ---------- il giocatore simulato, come quello del simulatore ----------

## L'idrogeno che prende il compagno non entra nella cassa (R-COS-563): senza compagno idrogeno_libero() e 1.
func _cassa(p: Partita, k: int) -> float:
	if k < 2:
		return p.quantita_prodotta("idrogeno").a_float() * p.idrogeno_libero() * 0.5
	# La scorta di un achievement paga come il prodotto (R-COS-548).
	var paga: String = R.GENERATORI[k]["paga"]
	return p.quantita_prodotta(paga).a_float() + p.scorta.get(paga, NumeroGrande.zero()).a_float()


func _entrata(p: Partita, k: int) -> float:
	if k < 2:
		return p.produzione_al_secondo(0).a_float() * p.idrogeno_libero() * 0.5
	var elemento: String = R.GENERATORI[k]["paga"]
	# Un elemento chiuso nell'albero degli elementi non entra (R-COS-1440).
	if not AlberoDegliElementi.elemento_aperto(p.albero, elemento):
		return 0.0
	var somma := 0.0
	for j in R.GENERATORI.size():
		var g: Dictionary = R.GENERATORI[j]
		var al_secondo := p.produzione_al_secondo(j).a_float()
		if g["produce"] == elemento:
			somma += al_secondo
		somma += al_secondo * g["in_piu"].get(elemento, 0.0)
	return somma


func _compra_come_il_simulatore(p: Partita) -> void:
	for k in R.GENERATORI.size():
		while p.generatore_acceso(k):
			var serve: float = p.speso_dal_generatore[k].piu(p.costo(k, 1)).a_float()
			if serve > _cassa(p, k) * (1.0 + 1e-12) + 1e-9 or not p.compra(k, 1):
				break


func _prossimo_evento(p: Partita) -> float:
	var attesa := INF
	for k in R.GENERATORI.size():
		var entrata := _entrata(p, k)
		if p.generatore_acceso(k) and entrata > 0.0:
			var manca: float = p.speso_dal_generatore[k].piu(p.costo(k, 1)).a_float() - _cassa(p, k)
			attesa = minf(attesa, manca / entrata)
	# L'avviso: il ferro, o nelle run delle prime stelle l'elemento del loro strato (R-COS-1630).
	var verso_la_fine := p.produzione_verso_la_fine().a_float()
	if verso_la_fine > 0.0 and (p.classe == Classi.PRIME_STELLE or p.prodotto_di_fine_vita() == "ferro"):
		attesa = minf(attesa, (p.soglia_di_fine_vita() - p.quantita_prodotta(p.prodotto_di_fine_vita()).a_float())
			/ verso_la_fine)
	# Un soffio in piu, perche gli arrotondamenti non lascino l'acquisto a un pelo dalla cassa.
	return maxf(attesa, 0.0) * (1.0 + 1e-12) + 1e-9


## Apre tutti i nodi nuovi dell'albero degli elementi (prompt 91 e 96): gli elementi, gli eventi, le classi, le
## meccaniche e le aperture, come un giocatore che li ha comprati tutti; i nodi di oggi restano come sono. Le prove delle
## regole dei capitoli lo usano per giocare la stella massiccia di oggi, con i suoi elementi e i suoi eventi: e quello che
## fa il simulatore nei loro casi (Partita con solo_massiccia, apri_tutti_i_nodi_nuovi). I blocchi dell'albero li guardano
## le prove dell'albero (prove_dell_albero_degli_elementi.gd). La run si prepara di nuovo.
## Con "totale" apre solo i nodi che un giocatore arrivato a quella metallicita totale puo avere: non quelli con una soglia
## piu alta, non quelli del capitolo 2 sotto la sua soglia, e non i loro discendenti. Cosi una prova del capitolo 1 resta
## nel capitolo 1, che con l'albero finisce quando si compra la prima delle due stelle (R-COS-2456).
func _apri_l_albero(p: Partita, totale: float = INF) -> void:
	for n in Albero.NODI_DELL_ALBERO:
		var id: String = n["id"]
		if Albero.di_oggi(id) or _troppo_presto(id, totale):
			continue
		p.albero.livelli[id] = maxi(1, p.albero.livello(id))
	# Gli effetti degli elementi sulla stella dopo (R-COS-1678): accesi solo nei file i cui casi il simulatore gioca con gli
	# elementi aperti (_con_gli_effetti). Gli altri casi hanno nodi senza elementi, e li' gli effetti non ci sono.
	p.albero.effetti_accesi = _con_gli_effetti()
	p._nuova_run()


## Vero se i casi del file sono giocati dal simulatore con gli elementi aperti, e quindi con i loro effetti sulla stella
## dopo (R-COS-1678): il file lo dice ridefinendo questa funzione. Di base no.
func _con_gli_effetti() -> bool:
	return false


## Vero se il nodo, o uno dei suoi antenati, chiede piu metallicita totale di "totale", o il capitolo 2 sotto la sua
## soglia. Si guardano tutti gli antenati, perche nella tabella un figlio puo venire prima del genitore.
func _troppo_presto(id: String, totale: float) -> bool:
	var n := Albero.nodo_dell_albero(id)
	while not n.is_empty():
		if float(n.get("metallicita_totale", 0)) > totale \
				or (int(n.get("dal_capitolo", 0)) == 2 and totale < Classi.SOGLIA_DEL_CAPITOLO_2):
			return true
		n = Albero.nodo_dell_albero(n.get("genitore", ""))
	return false


## Apre i fratelli che vengono prima del nodo nell'ordine dei figli (R-COS-1676), come un giocatore che li ha gia
## comprati: le prove di una regola che non e l'ordine dei figli comprano poi il nodo da solo.
func _apri_i_fratelli_prima(p: Partita, id: String) -> void:
	for x in AlberoDegliElementi.fratelli_prima(id):
		p.albero.livelli[x] = maxi(1, p.albero.livello(x))


## Apre lo strato della supernova debole numero "stadio" come fa il giocatore: lo rende pronto e lo prende con il tocco
## (R-COS-1677).
func _apri_lo_strato(a: Albero, stadio: int) -> void:
	AlberoDegliElementi.rendi_pronto_lo_strato(a, stadio)
	AlberoDegliElementi.prendi_i_pronti(a)


## Una partita nuova con l'albero tutto aperto (_apri_l_albero).
func _partita_di_oggi() -> Partita:
	var p := Partita.new()
	_apri_l_albero(p)
	return p


## Una partita con i nodi dati, all'inizio della run, e l'albero tutto aperto (_apri_l_albero): i livelli
## si mettono a mano, come se fossero comprati.
func _partita_con(nodi: Dictionary) -> Partita:
	var p := _partita_di_oggi()
	for id in nodi:
		p.albero.livelli[id] = nodi[id]
	p._nuova_run()
	return p


## Gioca una run come il giocatore simulato fino all'avviso; "da_solo" usa l'acquisto automatico della
## partita invece di quello delle prove. Restituisce il secondo dell'avviso.
func _gioca_fino_all_avviso(p: Partita, da_solo: bool = false) -> float:
	var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * p.albero.idrogeno_per_tap(R.IDROGENO_PER_TAP))
	p.avanza(t0)
	p.tieni_premuto(t0)
	for passo in 100000:
		if da_solo:
			p.compra_da_solo()
		else:
			_compra_come_il_simulatore(p)
		if p.avviso:
			break
		p.avanza(_prossimo_evento(p))
	return p.secondi_di_run


## Gioca come il giocatore simulato fino al secondo di run "fino", senza passarlo: prima nelle prove del capitolo 3,
## dal prompt 96 anche in quelle dell'albero degli elementi.
func _gioca_fino_a(p: Partita, fino: float) -> void:
	if p.fase == Partita.Fase.INNESCO:
		var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * p.albero.idrogeno_per_tap(R.IDROGENO_PER_TAP))
		p.avanza(t0)
		p.tieni_premuto(t0)
	for passo in 100000:
		_compra_come_il_simulatore(p)
		var resto := fino - p.secondi_di_run
		if resto <= 0.0:
			break
		p.avanza(minf(_prossimo_evento(p), resto))


## Le finestre comuni vuote, nella scena: chi le chiede le libera.
func _finestre_nuove() -> Finestre:
	var finestre := Finestre.new()
	prove.root.add_child(finestre)
	return finestre
