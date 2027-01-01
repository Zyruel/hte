class_name TestiDelleSchede
extends RefCounted
## Cio che gli album e la scheda di una voce dicono e che non sta nei dati di una voce: l'ordine degli album dal piu
## piccolo al piu grande (R-COS-2346, R-COS-2349), il bonus di un album in una riga
## (R-COS-2350), come e arrivata una voce, da dove viene una che manca (R-COS-2354). La vista li scrive com'escono da qui.

## Gli album nell'ordine dell'elenco: da cio che e piu piccolo, un nucleo, a cio che e piu grande.
const DAL_PIU_PICCOLO := ["Isotopi", "Destini stellari", "Pianeti", "Sistema Solare", "Galassia", "Ragnatela cosmica"]
## Quante lettere stanno accanto a un oggetto senza andare a capo o uscire.
const PAROLE_ACCANTO_ALL_OGGETTO := 28
## Le poche parole sotto la sagoma di una voce che manca: da dove viene, per la sua via.
const DA_DOVE_VIENE := {"prologo": "il prologo", "elemento": "la produzione", "produzione": "la produzione",
	"reset": "fine di una stella", "condizione": "fine di una stella", "rara": "rara", "disco_raro": "rara",
	"evento": "un evento", "traguardo": "un traguardo", "soglia": "un traguardo", "innesco_mancato": "una nube piccola",
	"nova": "una nova", "banco": "al banco", "censimento": "il censimento", "disco": "il disco", "sole": "la run del Sole",
	"ragnatela": "la ragnatela", "finale": "il finale", "non_esiste": "non esiste ancora"}


## Il valore del bonus di un album adesso, in tempo di gioco (R-COS-842); "" se l'album non ne ha uno da dire. I numeri
## li da la logica.
static func bonus_in_breve(partita: Partita, album: String) -> String:
	match album:
		"Isotopi":
			return "un'ora via vale %s di run" % durata(partita.album.secondi_di_run_per_ora_via())
		"Destini stellari":
			return "accrescimento ×%s dalla run dopo" % _fattore(partita.album.bonus_destini())
		"Galassia":
			# I metalli trattenuti con gli strati di adesso, che valgono dal reset dopo (R-COS-585, R-COS-1315).
			return "metalli trattenuti: metallicità del reset ×%s" % _fattore(Capitolo4.metalli_trattenuti(
				partita.album.strati_dell_album("Galassia")))
		"Pianeti":
			# Il peso vale subito, anche su cio che e gia prodotto (R-COS-332). Gli elementi sono quelli che usa il conto.
			var numeri := Capitolo5.ELEMENTI_DEL_PESO.map(func(e): return Nomi.numero(e))
			return "nella Tavola %s e %s contano ×%s" % [", ".join(numeri.slice(0, -1)), numeri[-1],
				_fattore(Capitolo5.peso_dei_pianeti(partita.album.strati_dell_album("Pianeti")))]
		"Ragnatela cosmica":
			# Con gli strati di adesso, che valgono dalla run dopo (R-COS-623).
			return "nel censimento galattico ogni stella pesa ×%s dalla run dopo" % _fattore(Capitolo7.bonus_dell_album(
				partita.album.strati_dell_album("Ragnatela cosmica")))
	# Il bonus del Sistema Solare non ha ancora un valore (R-COS-329).
	return ""


## Cio che si scrive accanto all'oggetto della scheda (R-GEN-567): la massa e quanto e largo, con "circa" se lo sono; "" se
## la voce non lo dice o lo dice con una frase lunga. "dati" e l'elenco [campo, valore, numero] della voce.
static func accanto_all_oggetto(dati: Array) -> Dictionary:
	var detto := {"massa": "", "quanto_e_largo": ""}
	for d in dati:
		var diviso := Album.spezza_il_numero(d[1], d[2])
		if diviso.is_empty():
			continue
		var numero := String(diviso[0]).replace("Circa ", "circa ")
		if d[0] == "Massa":
			# Dopo il numero c'e l'unita, e poi una spiegazione che qui non serve.
			var unita := String(diviso[1])
			for segno in [";", ",", ":"]:
				unita = unita.get_slice(segno, 0)
			if numero.length() + unita.length() < PAROLE_ACCANTO_ALL_OGGETTO:
				detto["massa"] = Nomi.nel_testo("%s %s" % [numero, unita]).strip_edges()
		elif d[0] == "Dimensione" and (numero.ends_with("km") or numero.ends_with("anni luce")) \
				and numero.length() < PAROLE_ACCANTO_ALL_OGGETTO:
			detto["quanto_e_largo"] = numero
	return detto


## Un moltiplicatore con due cifre e la virgola, "1,15".
static func _fattore(f: float) -> String:
	return ("%.2f" % f).replace(".", ",")


## Una durata in minuti e secondi, "1 min 56 s".
static func durata(secondi: float) -> String:
	var s := roundi(secondi)
	if s < 60:
		return "%d s" % s
	return "%d min %d s" % [s / 60, s % 60] if s % 60 != 0 else "%d min" % (s / 60)


## Come e arrivata una voce, nello strato 1 della sua scheda.
static func come_e_arrivata(v: Dictionary) -> String:
	# La classe che da la voce: la massiccia, o la molto massiccia per il buco nero e il collasso diretto.
	var classe := String(Classi.profilo(v.get("classe", Classi.MASSICCIA))["nome"]).to_lower()
	var come := {"prologo": "Ottenuta alla fine del prologo.", "elemento": "Ottenuta con la prima produzione del suo elemento, una copia a run.",
		"reset": "Ottenuta con la supernova della %s." % classe, "rara": "Ottenuta per caso con la fine della %s." % classe}
	var testo: String = come.get(v["via"], "")
	# L'intermedia non ha una supernova: perde gli strati esterni (R-COS-233).
	if v["via"] == "reset" and v.get("classe", "") == Classi.INTERMEDIA:
		testo = "Ottenuta con la nebulosa planetaria della stella di massa intermedia."
	# Le voci della supernova arrivano anche dalla stella molto massiccia (A-COS-162).
	if v.get("anche_dalla_molto_massiccia", false):
		testo = "Ottenuta con la supernova della stella massiccia o della stella molto massiccia."
	if v.has("arrivo"):
		testo = v["arrivo"]
	# Le Comete hanno la via dell'evento ma una copia sola: dicono come sono arrivate con "arrivo".
	if v["via"] == "evento" and not v.has("arrivo"):
		testo = ("Ottenuta per caso toccando il Raggio cosmico." if v.has("partenza")
			else "Ottenuta toccando l'evento a schermo, una copia a ogni tocco.")
	if v.get("venti", false):
		testo = "Ottenuta per caso, con la supernova della stella massiccia o con i suoi venti."
	# Le frasi scritte nei dati nominano gli elementi per esteso: a schermo hanno il numero nel tassello (R-COS-789).
	return Nomi.nel_testo(testo)


## Le voci dei capitoli che un album ha e non mostra: quelle dei capitoli non ancora aperti, tutte insieme
## (R-COS-2351), e per ogni capitolo aperto quelle che il gioco non ha ancora, [capitolo, quante] (R-COS-2351).
static func voci_che_arrivano(partita: Partita, album: String) -> Dictionary:
	var chiuse := 0
	var dopo := {}
	for chiuso in DatiDegliAlbum.VOCI_DEI_CAPITOLI_CHIUSI.get(album, []):
		var numero := int(chiuso[0].trim_prefix("Capitolo ")) if chiuso[0].begins_with("Capitolo ") else Finale.CAPITOLO
		if numero > partita.capitolo():
			chiuse += int(chiuso[1])
			continue
		var nel_gioco := DatiDegliAlbum.VOCI.filter(func(v): return v["album"] == album and v["capitolo"] == numero).size()
		if int(chiuso[1]) > nel_gioco:
			dopo[numero] = int(chiuso[1]) - nel_gioco
	return {"chiuse": chiuse, "dopo": dopo}
