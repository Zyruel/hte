class_name Censimento
extends RefCounted
## Il censimento galattico del capitolo 4 (R-COS-274): ogni stella che muore aggiunge la sua massa a una delle
## tre parti della galassia, quella che la sua classe nutre, e le voci dell'album Galassia arrivano come traguardi
## sul contatore della loro parte. E logica, senza nodi: la vista (vista/schermata_album.gd) la legge e la disegna.
##
## Le regole (docs/cosmo/01-design-capitolo-4.md e docs/cosmo/03-bilanciamento.md, sezione Capitolo 4):
## - il contatore di una parte conta la massa con cui la stella e nata (R-COS-580): la stella massiccia e la stella
##   molto massiccia crescono con la metallicita totale dentro la loro fascia (R-COS-550), l'intermedia vale 2 masse
##   solari; contano tutte le stelle dalla prima run, anche prima del capitolo 4 (R-COS-1305);
## - la soglia di una parte e la massa di due stelle della sua classe, alla massa piu grande (R-COS-587): 50, 4 e
##   80; la voce numero k arriva a k volte la soglia della parte, la copia n a n volte la soglia della voce, fino
##   alla terza, lo strato 2 (R-COS-581);
## - a ogni reset ogni parte da al massimo una copia, la piu bassa tra quelle guadagnate e non ancora date
##   (R-COS-582).
## I numeri sono quelli del simulatore (tools/cosmo/simulatore/, PARAMETRI_DEL_CAPITOLO_4): le prove li confrontano
## con i casi che il simulatore scrive (prove/prove_del_capitolo_4.gd, R-GEN-372).

const R := preload("res://logica/regole_capitolo_1.gd")

## La massa della stella di massa intermedia nel censimento, la stella dei dati del capitolo 2 (R-COS-580).
const MASSA_INTERMEDIA := 2.0
## Quante stelle della sua classe fanno la soglia di una parte (R-COS-587).
const STELLE_PER_SOGLIA := 2.0
## Un soffio di tolleranza nei confronti con le soglie, come nel simulatore: una somma di masse con i decimali non deve
## mancare la soglia per l'ultima cifra. E quella di tutta la logica.
const TOLLERANZA := RegoleCapitolo1.TOLLERANZA

## Le tre parti, nell'ordine dello schermo, con la classe che le nutre e le voci nell'ordine in cui arrivano
## (R-COS-274, R-COS-581): il disco spesso prima del disco sottile, come nella Via Lattea.
const PARTI := {
	"disco": {"nome": "Disco", "classe": Classi.MASSICCIA,
		"voci": ["Disco spesso", "Disco sottile", "Bracci a spirale", "Ammasso aperto", "Barra centrale"]},
	"ammassi_e_alone": {"nome": "Ammassi e alone", "classe": Classi.INTERMEDIA,
		"voci": ["Ammasso globulare", "Prime galassie", "Alone di materia oscura"]},
	"centro": {"nome": "Centro", "classe": Classi.MOLTO_MASSICCIA, "voci": ["Bolle di Fermi"]},
}

## Il contatore di ogni parte, in masse solari.
var contatori := {"disco": 0.0, "ammassi_e_alone": 0.0, "centro": 0.0}


## La parte che una classe nutre, o "" (la nube troppo piccola non nutre niente: nessuna stella muore).
static func parte_della_classe(classe: String) -> String:
	for parte in PARTI:
		if PARTI[parte]["classe"] == classe:
			return parte
	return ""


## La massa con cui nasce una stella della classe, con questa metallicita totale (R-COS-550, R-COS-580): sale in
## linea retta dalla piu piccola della fascia, a metallicita 0, alla piu grande, poi resta li. L'intermedia ha la sua
## massa fissa.
static func massa(classe: String, totale: float) -> float:
	var fascia := Classi.fascia(classe)
	if fascia.is_empty():
		return MASSA_INTERMEDIA
	var quota := clampf(totale / R.TOTALE_ALLA_MASSA_PIU_GRANDE, 0.0, 1.0)
	return float(fascia[0]) + (float(fascia[1]) - float(fascia[0])) * quota


## La soglia di una parte (R-COS-587): due stelle della sua classe alla massa piu grande della fascia.
static func soglia(parte: String) -> float:
	var fascia := Classi.fascia(PARTI[parte]["classe"])
	return STELLE_PER_SOGLIA * (float(fascia[1]) if not fascia.is_empty() else MASSA_INTERMEDIA)


## Le tacche di una parte, dalla piu bassa: una per copia di ogni voce, fino alla terza (R-COS-581). Ogni tacca e
## {"soglia", "voce", "copia"}; a pari soglia viene prima la voce che sta prima, come nel simulatore.
static func tacche(parte: String) -> Array:
	var lista := []
	var s := soglia(parte)
	var voci: Array = PARTI[parte]["voci"]
	for k in voci.size():
		# Fino alla terza copia, quella che apre lo strato 2 (R-GEN-240): oltre, il censimento non da altre copie.
		for n in range(1, DatiDegliAlbum.COPIE_PER_LO_STRATO_2 + 1):
			lista.append({"soglia": n * (k + 1) * s, "voce": voci[k], "copia": n, "ordine": k})
	lista.sort_custom(func(a, b): return a["soglia"] < b["soglia"] or (a["soglia"] == b["soglia"] and a["ordine"] < b["ordine"]))
	return lista


## La stella di una run muore: la sua massa va alla parte della sua classe, con la metallicita totale di prima del
## reset (R-COS-580). Restituisce {"parte", "massa", "prima", "dopo"}, o {} per la nube troppo piccola.
func aggiungi(classe: String, totale_prima: float, fattore: float = 1.0) -> Dictionary:
	var parte := parte_della_classe(classe)
	if parte == "":
		return {}
	# "fattore": il nodo Stelle in ammassi, che fa portare piu massa a ogni stella (R-COS-975).
	var m := massa(classe, totale_prima) * fattore
	var prima: float = contatori[parte]
	contatori[parte] = prima + m
	return {"parte": parte, "massa": m, "prima": prima, "dopo": contatori[parte]}


## La prossima copia di una parte, la tacca piu bassa che il giocatore non ha ancora: {"soglia", "voce", "copia",
## "guadagnata"}, o {} quando tutte le voci sono allo strato 2. "copie_di" da le copie di una voce (l'album).
func prossima(parte: String, copie_di: Callable) -> Dictionary:
	for t in tacche(parte):
		if int(copie_di.call(t["voce"])) < int(t["copia"]):
			var r: Dictionary = t.duplicate()
			r["guadagnata"] = contatori[parte] >= float(t["soglia"]) * (1.0 - TOLLERANZA)
			return r
	return {}


## Al reset, dal capitolo 4: ogni parte da al massimo una copia, la piu bassa tra le guadagnate e non ancora date
## (R-COS-582). Restituisce le voci, nell'ordine delle parti, perche l'album dia loro la copia.
func voci_al_reset(copie_di: Callable) -> Array:
	var date := []
	for parte in PARTI:
		var p := prossima(parte, copie_di)
		if not p.is_empty() and p["guadagnata"]:
			date.append(p["voce"])
	return date


## Il censimento di una partita salvata prima che entrasse nel prototipo (R-COS-1306): ogni resto dello sfondo, uno
## per reset (R-COS-849), vale la massa piu piccola della fascia della sua classe, cioe la massa a metallicita 0.
## Cosi la ricostruzione non da mai piu massa di quella guadagnata.
static func dai_resti(resti: Array) -> Censimento:
	var c := Censimento.new()
	for resto in resti:
		for classe in Classi.ORDINE:
			if Classi.profilo(classe)["resto"] == resto:
				c.aggiungi(classe, 0.0)
	return c


func a_dizionario() -> Dictionary:
	return {"contatori": contatori.duplicate()}


static func da_dizionario(d: Dictionary) -> Censimento:
	var c := Censimento.new()
	for parte in c.contatori:
		c.contatori[parte] = float(d.get("contatori", {}).get(parte, 0.0))
	return c
