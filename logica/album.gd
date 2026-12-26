class_name Album
extends RefCounted
## Gli album del Cosmo nel prototipo: le copie di ogni voce, la garanzia delle voci rare e i bonus.
## E logica, non schermo. La partita lo chiama quando produce e al reset; la vista
## (vista/schermata_album.gd) legge lo stato.
##
## Le regole (docs/02-regole-dei-mondi.md, Collezioni e album; docs/cosmo/01-design.md, Album):
## - una voce riceve una copia ogni volta che la sua via scatta; lo strato 1 arriva con la prima,
##   lo strato 2 con la terza (R-GEN-240);
## - i quattro isotopi del prologo arrivano una volta sola: le copie dopo la prima arrivano quando il loro
##   elemento sale di livello nella Tavola (R-COS-903, R-COS-905);
## - copie ottenute e copie disponibili sono due conti; senza crafting restano uguali (R-GEN-244);
## - una voce rara per caso ha la garanzia: la probabilita parte dalla partenza e sale di un passo a
##   ogni tentativo fallito, fino al 100%; dopo una copia torna alla partenza (R-GEN-169, R-GEN-170,
##   R-GEN-307);
## - un album si apre con la sua prima voce (R-COS-755).

const D := preload("res://logica/dati_degli_album.gd")
## Lo strato 2 delle voci, uscito da dati_degli_album.gd (A-COS-195).
const S2 := preload("res://logica/dati_dello_strato_2.gd")
## La condizione del reset della quarta run delle prime stelle, la prima supernova vera (R-COS-1445): da le voci della
## supernova, come la stella molto massiccia (R-COS-028, scelta di design del prompt 93, motivo "Ogni supernova ha il suo
## resto"). Non e il nome di una voce.
const PRIMA_SUPERNOVA := "prima supernova"

## Le copie ottenute di ogni voce, per nome. Non scendono mai.
var copie: Dictionary = {}
## Le copie che il banco delle ricette ha consumato, per nome (R-GEN-244, R-COS-261): le disponibili sono le
## ottenute meno queste. Gli strati e i bonus contano le ottenute.
var consumate: Dictionary = {}
## I tentativi andati a vuoto di ogni voce rara, dall'ultima copia: il contatore della garanzia,
## che il reset non azzera (R-GEN-170).
var falliti: Dictionary = {}
## Le voci "elemento" che hanno gia avuto la copia in questa run: una copia a run.
var della_run: Array = []
## Il moltiplicatore dell'accrescimento per la run in corso: il bonus di Destini stellari, calcolato
## al reset e valido dalla run dopo (R-COS-539).
var accrescimento := 1.0
## Le caselle nuove che aspettano il loro turno per mostrarsi (R-COS-559, R-GEN-243), in ordine di arrivo:
## il nome di una voce, o "Elementi:" con il nome dell'elemento per una casella della Tavola. Finche
## aspetta, la casella resta una sagoma, ma la voce ha gia le sue copie e conta per i bonus, come nel
## simulatore, dove la coda misura solo quando le caselle si mostrano (R-COS-767).
var coda: Array = []
## Quante caselle della coda si sono mostrate in questa run: al massimo 3.
var mostrate_nella_run := 0
## Vero nella prima run del capitolo 1: le caselle si mostrano tutte, a ondate (R-GEN-241).
var prima_run := true
## Gli elementi che hanno gia la loro casella nella Tavola, mostrata o in coda.
var elementi_visti: Array = ["idrogeno", "elio", "litio"]
## I passi in piu sulla garanzia degli eventi che danno gli achievement dei tocchi: {evento: passi}. Li
## scrive la partita da Achievement.passi_in_piu(), che li salva: qui non si salvano.
var passi_degli_achievement: Dictionary = {}
## Il caso: un generatore di numeri a caso. Le prove gli danno un seme fisso, cosi danno sempre lo
## stesso risultato.
var caso := RandomNumberGenerator.new()


func _init() -> void:
	caso.randomize()
	# La fine del prologo da le quattro voci di Isotopi (R-COS-002): il prototipo parte da li.
	for v in D.VOCI:
		if v["via"] == "prologo":
			copie[v["nome"]] = 1
	# Anche il litio della Tavola ha la sua prima copia dalla fine del prologo (R-COS-165).
	copie[D.ELEMENTI_IN_COPIE["litio"]["nome"]] = 1


func copie_di(nome: String) -> int:
	return copie.get(nome, 0)


## Le copie disponibili di una voce: le ottenute meno quelle che il banco ha consumato (R-GEN-244).
func disponibili(nome: String) -> int:
	return copie_di(nome) - int(consumate.get(nome, 0))


## Il banco consuma "quante" copie disponibili di una voce (R-COS-261).
func consuma(nome: String, quante: int) -> void:
	consumate[nome] = int(consumate.get(nome, 0)) + mini(quante, disponibili(nome))


## Gli strati aperti di una voce: uno con la prima copia, uno con lo strato 2 (alla terza).
func strati_di(nome: String) -> int:
	var c := copie_di(nome)
	return int(c >= 1) + int(c >= D.COPIE_PER_LO_STRATO_2)


func strati_dell_album(album: String) -> int:
	var somma := 0
	for v in D.VOCI:
		if v["album"] == album:
			somma += strati_di(v["nome"])
	return somma


## Un album e aperto se ha almeno una voce (R-COS-755). Elementi e aperto dalla fine del prologo.
func aperto(album: String) -> bool:
	if album == "Elementi":
		return true
	for v in D.VOCI:
		if v["album"] == album and copie_di(v["nome"]) > 0:
			return true
	return false


func voci_dell_album(album: String) -> Array:
	return D.VOCI.filter(func(v): return v["album"] == album)


func dati_della_voce(nome: String) -> Dictionary:
	for v in D.VOCI:
		if v["nome"] == nome:
			return v
	for elemento in D.ELEMENTI_IN_COPIE:
		if D.ELEMENTI_IN_COPIE[elemento]["nome"] == nome:
			return D.ELEMENTI_IN_COPIE[elemento]
	return {}


## Le copie di un elemento raro per caso (litio, berillio, boro): il suo livello le conta (R-COS-165).
func copie_dell_elemento(elemento: String) -> int:
	return copie_di("Elementi:" + elemento)


## Una voce si vede nell'album se ha almeno una copia e non aspetta in coda.
func visibile(nome: String) -> bool:
	return copie_di(nome) > 0 and not nome in coda


## Un elemento si vede nella Tavola se ha la sua casella e non aspetta in coda.
func elemento_visibile(elemento: String) -> bool:
	return elemento in elementi_visti and not ("Elementi:" + elemento) in coda


## Una casella nuova: nella prima run si mostra subito; dopo entra in coda, e la coda si svuota
## fino a 6 caselle per run (R-COS-559, D.CASELLE_PER_RUN). Ogni run e un turno: le caselle in coda escono quando la
## run porta una casella nuova, o al reset.
func _casella_nuova(chiave: String) -> void:
	if prima_run:
		return
	coda.append(chiave)
	_svuota_la_coda()


func _svuota_la_coda() -> void:
	while not coda.is_empty() and mostrate_nella_run < D.CASELLE_PER_RUN:
		coda.pop_front()
		mostrate_nella_run += 1


## Un elemento prodotto per la prima volta: la sua casella della Tavola (R-GEN-058).
func elemento_nuovo(elemento: String) -> void:
	if elemento in elementi_visti:
		return
	elementi_visti.append(elemento)
	_casella_nuova("Elementi:" + elemento)


## Le occasioni andate a vuoto di una voce, per la sua sagoma (R-GEN-160): per le voci rare per caso
## i tentativi falliti; per le altre i reset da quando la casella si e aperta, cioe dall'inizio del
## capitolo 1 ("reset_fatti"). Per le voci degli eventi le occasioni mancate: gli eventi finiti senza un
## tocco, e per le voci rare del Raggio cosmico i tentativi falliti.
func tentativi_a_vuoto(nome: String, reset_fatti: int) -> int:
	var v := dati_della_voce(nome)
	match v.get("via", ""):
		"rara", "condizione", "disco_raro":
			return falliti.get(nome, 0)
		"evento":
			# Le voci di un evento contano le occasioni mancate dell'evento; la Galassia nana satellite, che arriva con
			# la Galassia nana in arrivo, conta le sue. Le voci rare del Raggio cosmico contano i loro tentativi.
			return falliti.get(nome if v.has("partenza") else String(v["evento"]), 0)
		"reset", "elemento", "produzione", "traguardo", "innesco_mancato", "nova", "banco", "censimento", "soglia", "disco", "sole", "ragnatela":
			return reset_fatti
	return 0


## Vero quando la sagoma mostra l'istruzione esplicita: dopo 3 tentativi a vuoto (R-GEN-159). Da
## quel momento si vede anche il contatore della garanzia (R-GEN-170).
func istruzione_visibile(nome: String, reset_fatti: int) -> bool:
	return copie_di(nome) == 0 and tentativi_a_vuoto(nome, reset_fatti) >= D.TENTATIVI_PER_L_ISTRUZIONE


## L'istruzione esplicita di una sagoma, generata dai dati della voce: la via e la condizione (R-GEN-160).
func istruzione(nome: String) -> String:
	var v := dati_della_voce(nome)
	match v.get("via", ""):
		"rara":
			var testo := "Arriva per caso con la fine della %s." % _nome_della_classe(v)
			if v.get("venti", false):
				testo += " Con il nodo Venti stellari ha un tentativo anche all'avviso di fine vita."
			if v.has("serve"):
				testo += " Dal capitolo 3, solo con il nodo Rotazione comprato: la stella deve girare veloce."
			return testo
		"reset":
			if v.get("anche_dalla_molto_massiccia", false):
				return "Arriva con la supernova della stella massiccia o della stella molto massiccia."
			if v.get("classe", Classi.MASSICCIA) == Classi.INTERMEDIA:
				return "Arriva quando la stella di massa intermedia perde gli strati esterni."
			return "Arriva con la supernova della %s." % _nome_della_classe(v)
		"condizione", "produzione", "traguardo", "innesco_mancato", "nova", "banco", "censimento", "soglia", "disco", "disco_raro", "sole", "ragnatela", "finale":
			return v.get("istruzione", "")
		"elemento":
			return "Arriva la prima volta che la run produce %s." % Nomi.elemento(v["elemento"])
		"evento":
			if v.has("partenza"):
				return "Arriva per caso toccando il Raggio cosmico, che attraversa la stella dopo la prima supernova."
			match v["evento"]:
				"Grumo di gas in caduta":
					return "Tocca il grumo di gas che cade verso la stella, prima che arrivi."
				"Berillio-8":
					return "Con la fusione dell'elio accesa, tocca il lampo nel nucleo della stella: dura un istante, e ogni volta che lo manchi dura un po' di più."
				"Raggio cosmico":
					return "Dopo la prima supernova, tocca il raggio che attraversa la stella dritto e veloce."
				"Brillamento di nana rossa":
					return "Con la nana rossa nell'album, tocca il lampo di una piccola stella rossa lontana: dura un istante, e ogni volta che lo manchi dura un po' di più."
				"Lampo gamma e onda gravitazionale":
					return "Dopo ogni kilonova del banco, tocca il lampo dello scontro lontano: dura un istante, e ogni volta che lo manchi dura un po' di più."
				"Galassia nana in arrivo":
					return "Dal capitolo 4, con la stella accesa, tocca la piccola galassia che passa lontano, poco sotto la fascia della galassia, vicino al centro: dura un istante, e ogni volta che la manchi dura un po' di più."
				"Collisione nel disco di detriti":
					return "Dal capitolo 5, quando il gas del disco è finito, tocca la nube di polvere che si accende sul disco: dura un istante, e ogni volta che la manchi dura un po' di più."
				"Sciame di meteore":
					return "Dopo la run del Sole, con la stella accesa, tocca le stelle cadenti che partono da un punto del cielo, nello sfondo: durano un istante, e ogni volta che le manchi durano un po' di più."
	return ""


## Il nome della classe che da la voce, minuscolo, per le istruzioni: "stella massiccia".
static func _nome_della_classe(v: Dictionary) -> String:
	return String(Classi.profilo(v.get("classe", Classi.MASSICCIA))["nome"]).to_lower()


## La probabilita di una voce rara al prossimo tentativo: partenza piu un passo per ogni fallimento.
## Le voci rare del Raggio cosmico hanno il passo doppio quando la voce dell'evento ha lo strato 2: la
## scheda dell'evento agisce solo sulla garanzia (R-GEN-192; il raddoppio e una Proposta).
func probabilita(nome: String) -> float:
	var v := dati_della_voce(nome)
	var p: float = v["partenza"] + passo_della_garanzia(v) * passi_della_garanzia(nome) * falliti.get(nome, 0)
	# Con il passo calcolato, (1 - partenza) / 19 x 19 puo dare 0,9999999999999999 invece di 1: un soffio sotto 1
	# vale 1, perche la voce arrivi davvero per certa.
	return 1.0 if p >= 1.0 - 1e-12 else p


## Il passo della garanzia di una voce: quanto sale la probabilita a ogni tentativo a vuoto. Le voci rare del reset (la
## via "rara") lo hanno dalla partenza, perche arrivino per certo al tentativo D.TENTATIVI_DELLA_CERTEZZA (A-COS-054):
## al tentativo 20 ci sono stati 19 tentativi a vuoto, e partenza + passo x 19 deve fare 1. Le voci del Raggio cosmico
## e degli elementi hanno il passo scritto nei dati. "static" perche non legge niente dell'album: solo la voce.
static func passo_della_garanzia(v: Dictionary) -> float:
	# Anche le voci rare per caso del disco del capitolo 5, il pianeta di lava e il pianeta errante (R-COS-600, R-COS-601).
	if v.get("via", "") in ["rara", "disco_raro"]:
		return (1.0 - float(v["partenza"])) / (D.TENTATIVI_DELLA_CERTEZZA - 1)
	return v["passo"]


## Quanti passi vale un'occasione mancata per la garanzia di una voce. Per una voce di un evento (o una
## voce rara che un evento fa cadere): uno, piu uno se la scheda dell'evento ha lo strato 2 (R-COS-797),
## piu uno per ogni achievement dei tocchi dell'evento (R-GEN-180). Per le altre voci 1.
func passi_della_garanzia(nome: String) -> int:
	var evento := ""
	if nome in D.VOCI_DEL_RAGGIO:
		evento = "Raggio cosmico"
	else:
		evento = dati_della_voce(nome).get("evento", "")
	if evento == "":
		return 1
	return 1 + (1 if strati_di(evento) >= 2 else 0) + int(passi_degli_achievement.get(evento, 0))


# ---------- quando le vie scattano ----------

## Durante la run: una voce con la via "produzione" riceve la copia la prima volta che la sua produzione parte,
## una copia a run (R-GEN-240): il carbonio-13 quando la cattura lenta comincia a produrre (R-COS-016). La chiama la
## partita, che sa quando quella produzione parte. Vero se la copia e arrivata adesso.
func produzione_partita(nome: String) -> bool:
	if nome in della_run:
		return false
	della_run.append(nome)
	_dai_copia(nome)
	return true


## Durante la run: una voce "elemento" riceve la copia la prima volta che la run produce il suo
## elemento. Restituisce le voci nuove di questa chiamata.
func dopo_la_produzione(prodotto: Dictionary) -> Array:
	var nuove := []
	for v in D.VOCI:
		if v["via"] == "elemento" and not v["nome"] in della_run and prodotto.has(v["elemento"]):
			della_run.append(v["nome"])
			_dai_copia(v["nome"])
			nuove.append(v["nome"])
	return nuove


## Al reset di una stella della classe "classe": le voci del reset di quella classe ricevono una copia,
## le sue rare tirano a sorte con la garanzia (la stella di neutroni e la pulsar dalla massiccia, il buco
## nero e il collasso diretto dalla molto massiccia). Poi si calcola il bonus di Destini stellari per la run
## dopo. Restituisce le voci ricevute, per il riepilogo.
## "condizioni" sono le voci della classe che arrivano per una condizione della run, che decide la partita:
## per l'intermedia la nana bianca, quella rara se il nucleo e cresciuto abbastanza (R-COS-253), e il
## carbonio-13 e il tecnezio-99 se la cattura lenta e partita (R-COS-016, R-COS-258). Una voce con la via
## "condizione" che non e tra loro conta un'occasione andata a vuoto, per la sua sagoma.
## La stella molto massiccia da anche le voci della supernova, il Resto di supernova e la luce della
## supernova, tranne quando arriva il Collasso diretto, che non ha supernova (A-COS-162, F-COS-253, F-COS-254). Le stesse
## voci le da la quarta run delle prime stelle, la prima supernova vera, con la condizione PRIMA_SUPERNOVA (R-COS-028).
func al_reset(classe: String = Classi.MASSICCIA, condizioni: Array = [], senza: Array = []) -> Array:
	var ricevute := []
	var collasso := false
	for v in D.VOCI:
		# "senza": le voci che questo reset non da, come il resto senza il suo nodo dell'albero (R-COS-1651).
		if v["nome"] in senza:
			continue
		# Una voce puo venire da piu classi: il Neon-22 dalla massiccia e dalla molto massiccia.
		if not classe in v.get("classi", [v.get("classe", Classi.MASSICCIA)]):
			continue
		match v["via"]:
			"reset":
				_dai_copia(v["nome"])
				ricevute.append(v["nome"])
			"rara":
				# Una voce rara con una condizione in piu fa il tentativo solo se la run ce l'ha: la Supernova
				# magnetorotazionale dal capitolo 3 e con il nodo Rotazione (R-COS-264), che dice la partita.
				if v.has("serve") and not v["nome"] in condizioni:
					continue
				if tenta(v["nome"]):
					ricevute.append(v["nome"])
					collasso = collasso or v["nome"] == D.COLLASSO_DIRETTO
					if v["nome"] == D.MAGNETOROTAZIONALE:
						# Da anche una copia della Magnetar (R-COS-266). La garanzia e una per voce: la copia arrivata da
						# un'altra via la fa ripartire dalla partenza (R-GEN-308), come nel simulatore.
						falliti[D.MAGNETAR] = 0
						_dai_copia(D.MAGNETAR)
						ricevute.append(D.MAGNETAR)
			"condizione":
				if v["nome"] in condizioni:
					falliti[v["nome"]] = 0
					_dai_copia(v["nome"])
					ricevute.append(v["nome"])
				else:
					falliti[v["nome"]] = falliti.get(v["nome"], 0) + 1
	if (classe == Classi.MOLTO_MASSICCIA and not collasso) or PRIMA_SUPERNOVA in condizioni:
		for v in D.VOCI:
			if v.get("anche_dalla_molto_massiccia", false):
				_dai_copia(v["nome"])
				ricevute.append(v["nome"])
	della_run.clear()
	accrescimento = bonus_destini()
	# Il turno di questa run per le caselle in coda; poi la run dopo ne mostra altre 6. Con la
	# prima supernova finisce la prima run, l'eccezione di R-GEN-241.
	_svuota_la_coda()
	mostrate_nella_run = 0
	prima_run = false
	return ricevute


## Un tentativo di una voce rara per caso, con la sua garanzia (R-GEN-170): vero se arriva la copia.
## La garanzia e una per voce, qualunque via faccia il tentativo (R-GEN-308).
func tenta(nome: String) -> bool:
	# randf() da un numero a caso tra 0 e 1: e minore della probabilita con quella probabilita.
	if caso.randf() < probabilita(nome):
		falliti[nome] = 0
		_dai_copia(nome)
		return true
	falliti[nome] = falliti.get(nome, 0) + 1
	return false


## All'avviso di fine vita di una stella con il nodo Venti stellari: le voci con la via dei venti fanno
## il loro tentativo (R-COS-641, R-COS-766). Restituisce quelle arrivate.
func tentativi_dei_venti() -> Array:
	var arrivate := []
	for v in D.VOCI:
		if v.get("venti", false) and tenta(v["nome"]):
			arrivate.append(v["nome"])
	return arrivate


func _dai_copia(nome: String) -> void:
	if copie_di(nome) == 0:
		if nome.begins_with("Elementi:"):
			# Un elemento raro: la sua casella della Tavola, come per gli elementi prodotti.
			elemento_nuovo(nome.trim_prefix("Elementi:"))
		else:
			_casella_nuova(nome)
	copie[nome] = copie_di(nome) + 1


# ---------- gli eventi a schermo ----------

## Un tocco su un evento: la sua voce riceve una copia (R-GEN-191), e il contatore delle occasioni
## mancate riparte (R-GEN-307). Restituisce le voci ricevute.
func evento_preso(evento: String) -> Array:
	falliti[evento] = 0
	_dai_copia(evento)
	return [evento]


## Un evento finito senza tocco: un'occasione mancata per la sua voce. Serve alla sagoma (R-GEN-159) e,
## per Berillio-8, alla sua garanzia: resta a schermo piu a lungo (R-COS-021).
func evento_mancato(evento: String) -> void:
	falliti[evento] = falliti.get(evento, 0) + 1


## Il tentativo di un tocco del Raggio cosmico: una sola voce rara, a caso tra quelle che mancano, con
## la sua garanzia (R-COS-349, R-GEN-192). Restituisce la voce arrivata, o "" se non e arrivata niente.
func tentativo_del_raggio() -> String:
	var mancanti: Array = D.VOCI_DEL_RAGGIO.filter(func(n): return copie_di(n) == 0)
	if mancanti.is_empty():
		return ""
	var nome: String = mancanti[caso.randi_range(0, mancanti.size() - 1)]
	return nome if tenta(nome) else ""


## Una copia di un elemento raro, che arriva con i frammenti del Raggio cosmico (R-COS-165). Un elemento
## raro che arriva cosi la prima volta fa ripartire la sua garanzia (R-GEN-308).
func copia_dell_elemento(elemento: String) -> void:
	var nome := "Elementi:" + elemento
	if copie_di(nome) == 0:
		falliti[nome] = 0
	_dai_copia(nome)


## Una copia data da fuori dalle vie della voce: il premio di un achievement (R-COS-548), o un traguardo
## della metallicita totale (la Nana rossa, R-COS-033).
func aggiungi_copia(nome: String) -> void:
	_dai_copia(nome)


## Al reset, lo strato 2 dei quattro isotopi del prologo con la grandezza che cresce (R-COS-903, R-COS-905):
## l'isotopo riceve la copia n quando il suo elemento arriva al livello n - 1 della Tavola (il deuterio con
## l'idrogeno, l'elio-3 e l'elio-4 con l'elio, il litio-7 con il litio, il cui livello conta le copie), al
## massimo una copia per voce a ogni reset e fino alla terza, lo strato 2. "livello_di" e una funzione che
## da il livello di un elemento: la passa la partita, che sa i totali, cosi l'album non legge la Tavola.
## La partita la chiama dopo gli achievement, come il simulatore (partita_delle_voci_uniche.py).
## Restituisce le voci ricevute, per il riepilogo.
func isotopi_del_prologo(livello_di: Callable) -> Array:
	var ricevute := []
	for v in D.VOCI:
		if v["via"] != "prologo":
			continue
		var dovute := mini(copie_del_prologo_al_livello(int(livello_di.call(v["elemento_della_tavola"]))),
			D.COPIE_PER_LO_STRATO_2)
		var c := copie_di(v["nome"])
		# Le copie che mancano arrivano una per reset: se l'elemento salta due livelli, la seconda aspetta.
		if c >= 1 and c < dovute:
			_dai_copia(v["nome"])
			ricevute.append(v["nome"])
	return ricevute


## Quante copie vale un isotopo del prologo quando il suo elemento e al livello L: una dalla fine del
## prologo, piu una per livello (R-COS-905). La scheda lo usa al contrario: la copia n chiede il livello n - 1.
static func copie_del_prologo_al_livello(livello: int) -> int:
	return 1 + maxi(0, livello)


## Il contrario di copie_del_prologo_al_livello: il livello dell'elemento a cui arriva la copia n di un isotopo del
## prologo, n - 1 (R-COS-905). La scheda della voce lo scrive.
static func livello_per_la_copia_del_prologo(copia: int) -> int:
	return copia - 1


## Le copie che una voce deve avere quando "quanto" vale n volte la sua soglia: la copia n a n volte la soglia, fino
## allo strato 2 (R-GEN-240). Lo usano le voci dei capitoli 4, 5 e 6 (la Nube molecolare e le Popolazioni, il Disco
## protoplanetario, gli isotopi del Sole), come il simulatore: la tolleranza fa che una somma con i decimali non manchi
## la soglia per l'ultima cifra.
static func copie_a_n_volte_la_soglia(quanto: float, soglia: float) -> int:
	return mini(floori(quanto / (soglia * (1.0 - RegoleCapitolo1.TOLLERANZA))), D.COPIE_PER_LO_STRATO_2)


## L'innesco mancato della nube troppo piccola (R-COS-224): una copia della Nana bruna.
func innesco_mancato() -> void:
	_dai_copia("Nana bruna")


# ---------- i bonus ----------

## Il bonus di Destini stellari di adesso: vale dalla run dopo (R-COS-539, R-COS-547).
func bonus_destini() -> float:
	return minf(D.TETTO_DESTINI,
		1.0 + (D.TETTO_DESTINI - 1.0) / D.STRATI_DESTINI * strati_dell_album("Destini stellari"))


## Il fattore del guadagno offline, il bonus di Isotopi (R-COS-551, R-COS-1020).
func fattore_offline() -> float:
	return minf(D.TETTO_OFFLINE, D.PASSO_OFFLINE * strati_dell_album("Isotopi"))


## Il bonus di Isotopi detto in tempo di gioco (R-COS-842): quanti secondi di run vale un'ora via.
func secondi_di_run_per_ora_via() -> float:
	return fattore_offline() * 3600.0


## I protoni e i neutroni di un isotopo, contati dal suo nome e dal suo elemento: il primo dato dello
## strato 2 dell'album Isotopi, che il gioco sa gia senza una fonte (R-GEN-356). Vuoto se la voce non e
## un isotopo con il numero di massa nel nome.
static func protoni_e_neutroni(voce: Dictionary) -> Array:
	var elemento: String = voce.get("elemento_della_tavola", "")
	if elemento == "" or voce.get("album", "") != "Isotopi":
		return []
	var pm := Nomi.protoni_e_massa(voce["nome"])
	if pm.is_empty():
		return []
	return [pm[0], pm[1] - pm[0]]


## I campi dello strato 2 di una voce: i suoi, se ne ha (il Raggio cosmico), se no quelli del suo album.
static func campi_dello_strato_2(voce: Dictionary) -> Array:
	var D := preload("res://logica/dati_degli_album.gd")
	if S2.CAMPI_DI_UNA_VOCE.has(voce["nome"]):
		return S2.CAMPI_DI_UNA_VOCE[voce["nome"]]
	return S2.CAMPI_DELLO_STRATO_2.get(voce.get("album", ""), [])


## I dati dello strato 2 di una voce, nell'ordine dei campi del suo album: coppie [campo, valore], con i
## valori scritti con i nomi umani (la vista li fa passare da Nomi.nel_testo). Ci sono solo i campi che
## hanno un fatto: un campo senza valore non ha la sua riga (R-GEN-356, R-GEN-357).
## I testi di una voce, da testi_degli_album.gd: "riga" dello strato 1, "contorno" con l'allusione,
## "testo" dello strato 2 e "indizio" della sagoma. Una voce i cui testi non sono ancora scritti da un
## dizionario vuoto, e la scheda non mostra le loro righe (R-GEN-356).
static func testi_di(nome: String) -> Dictionary:
	var T := preload("res://logica/testi_degli_album.gd")
	return T.TESTI.get(nome, {})


## L'indizio della sagoma (R-GEN-159): quello scritto apposta nei testi, o quello che la voce porta nei suoi
## dati finche i suoi testi non ci sono. Vuoto se non ne ha nessuno.
static func indizio_di(voce: Dictionary) -> String:
	return String(testi_di(voce["nome"]).get("indizio", voce.get("indizio", "")))


static func dati_dello_strato_2(voce: Dictionary) -> Array:
	var D := preload("res://logica/dati_degli_album.gd")
	# Le voci con un numero da scrivere in grande le dice DatiDelloStrato2.NUMERI (numero_del_dato).
	var risultato := []
	var valori: Dictionary = S2.DATI_DELLO_STRATO_2.get(voce["nome"], {})
	for campo in campi_dello_strato_2(voce):
		if campo == "Protoni e neutroni":
			var pn := protoni_e_neutroni(voce)
			if not pn.is_empty():
				risultato.append([campo, "%d e %d" % [pn[0], pn[1]]])
		elif valori.has(campo):
			risultato.append([campo, valori[campo]])
	return risultato


## Il numero che un dato di una voce scrive in grande (R-GEN-493), l'inizio del suo valore; "" se il dato e una frase.
static func numero_del_dato(voce: String, campo: String) -> String:
	return S2.NUMERI.get(voce, {}).get(campo, "")


## Un valore diviso nel numero in grande e nel resto della frase, senza il segno che li univa. Senza numero: [].
static func spezza_il_numero(valore: String, numero: String) -> Array:
	if numero == "" or not valore.begins_with(numero):
		return []
	return [numero, valore.substr(numero.length()).lstrip(" ,;:")]


# ---------- il salvataggio ----------

func a_dizionario() -> Dictionary:
	return {"copie": copie.duplicate(), "falliti": falliti.duplicate(),
		"della_run": della_run.duplicate(), "accrescimento": accrescimento, "coda": coda.duplicate(),
		"mostrate_nella_run": mostrate_nella_run, "prima_run": prima_run, "elementi_visti": elementi_visti.duplicate(),
		"consumate": consumate.duplicate()}


static func da_dizionario(d: Dictionary) -> Album:
	var a := Album.new()
	for nome in d.get("copie", {}):
		a.copie[nome] = int(d["copie"][nome])
	for nome in d.get("falliti", {}):
		a.falliti[nome] = int(d["falliti"][nome])
	for nome in d.get("consumate", {}):
		a.consumate[nome] = int(d["consumate"][nome])
	a.della_run = Array(d.get("della_run", []))
	a.accrescimento = float(d.get("accrescimento", 1.0))
	a.coda = Array(d.get("coda", []))
	a.mostrate_nella_run = int(d.get("mostrate_nella_run", 0))
	# Un salvataggio di prima della 0.6 non ha questi campi: Partita.da_dizionario li ricava dalla partita.
	a.prima_run = bool(d.get("prima_run", true))
	if d.has("elementi_visti"):
		a.elementi_visti = Array(d["elementi_visti"])
	return a
