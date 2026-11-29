class_name SezioneDellaStella
extends RefCounted
## La stella in sezione (R-COS-775 - R-COS-779): quali strati si vedono, quanto sono grandi e dove
## bruciano le fusioni. E logica: dice i numeri, non disegna. La vista (vista/stella.gd) li legge.
##
## Le proporzioni vengono dai dati. La stella massiccia: Laplace e altri 2021, tabella 1, stella singola
## di 20 masse solari al collasso (F-COS-722). La stella molto massiccia (prompt 75): Heger e Woosley
## 2010, tabella 3, stella di 30 masse solari senza metalli al presupernova, che tiene tutto l'inviluppo di
## idrogeno (i fatti nuovi del prompt 75 in docs/cosmo/02-fatti-e-fonti.md). Nella sezione l'area di ogni
## strato e la sua massa, quindi il raggio del bordo esterno di uno strato e la radice della massa che
## racchiude (F-COS-726, R-COS-777).
## La stella di massa intermedia (prompt 75, sessione 2): Cristallo e altri 2009, tabella 3, stella di 2 masse
## solari a metallicita 0,0001 all'inizio del primo pulso termico, quando si apre la cattura lenta: 1,98 masse
## solari in tutto, 0,634 di nucleo senza idrogeno. Sopra il nucleo di carbonio e ossigeno c'e la zona sottile
## ricca di elio, tra i due gusci, grossa circa quanto la zona convettiva del pulso, 0,0183: il nucleo di carbonio
## e ossigeno e il resto, 0,616 (una Deduzione). Sopra, l'inviluppo di idrogeno, due terzi della massa.
##
## RefCounted e il tipo base degli oggetti che si liberano da soli quando nessuno li usa piu:
## questo file non ha nodi, quindi non sta nell'albero della scena.

const R := preload("res://logica/regole_capitolo_1.gd")

## Masse racchiuse dai bordi esterni degli strati, in masse solari, per classe: la massa al collasso, il
## nucleo di elio, il nucleo di carbonio e ossigeno, il nucleo di silicio, il nucleo di ferro.
## La massiccia da F-COS-722; la molto massiccia dalla tabella 3 di Heger e Woosley 2010 (30 masse solari:
## nucleo di elio 9,95, nucleo C/O 8,24, la colonna "O shell" 1,76, che si legge come il bordo del
## silicio, e il nucleo di ferro 1,50; senza perdita di massa, la massa al collasso e quella iniziale).
const MASSE_RACCHIUSE := {
	"massiccia": [11.66, 7.59, 5.67, 1.96, 1.63],
	"molto_massiccia": [30.0, 9.95, 8.24, 1.76, 1.50],
}
## L'intermedia ha tre strati: la massa totale, il nucleo senza idrogeno (il bordo della zona dell'elio) e il
## nucleo di carbonio e ossigeno, che nella sezione ha il colore dello strato ricco di ossigeno.
const MASSE_DELL_INTERMEDIA := [1.98, 0.634, 0.634 - 0.0183]
## Dove brucia la cattura lenta nella zona tra i gusci, da 0 (bordo del nucleo) a 1 (bordo dell'idrogeno): la
## sacca nasce negli strati piu alti della zona (F-COS-565). La posizione la sceglie il gioco.
const FRONTE_DELLA_CATTURA := 0.7
## Licenza di R-COS-777: uno strato piu sottile di un ventesimo del raggio si disegna spesso un ventesimo.
const SPESSORE_MINIMO := 0.05

## Gli strati, dal piu esterno: il nome e l'elemento che lo riempie (per il colore, nella vista).
const IDROGENO := "idrogeno"
const ELIO := "elio"
const OSSIGENO := "ossigeno"
const SILICIO := "silicio"
const FERRO := "ferro"

## Dove stanno i fronti del carbonio e del neon dentro lo strato ricco di ossigeno, da 0 (bordo del
## silicio) a 1 (bordo dell'elio). Licenza di R-COS-779: la posizione la sceglie il gioco.
const FRONTE_DEL_CARBONIO := 0.7
const FRONTE_DEL_NEON := 0.35

## I generatori delle fusioni (indici di R.GENERATORI) con il combustibile e la cenere del loro fronte.
const FUSIONE_IDROGENO := 1
const FUSIONE_ELIO := 2
const FUSIONE_CARBONIO := 3
const FUSIONE_NEON := 4
const FUSIONE_OSSIGENO := 5
const FUSIONE_SILICIO := 6


## I raggi dei bordi esterni degli strati, da 0 a 1 (la superficie), con lo spessore minimo:
## {idrogeno: 1, elio: ..., ossigeno: ..., silicio: ..., ferro: ...}. Il ferro qui e il nucleo intero,
## alla sua massa finale. Una classe senza proporzioni sue usa quelle della massiccia.
static func raggi_finali(classe: String = "massiccia") -> Dictionary:
	if classe == Classi.INTERMEDIA:
		return _raggi_dell_intermedia()
	var masse: Array = MASSE_RACCHIUSE.get(classe, MASSE_RACCHIUSE["massiccia"])
	var raggi := []
	for m in masse:
		raggi.append(sqrt(m / masse[0]))
	# Lo spessore minimo si da dal centro verso fuori: uno strato troppo sottile spinge fuori quelli sopra.
	for i in range(raggi.size() - 1, 0, -1):
		if raggi[i - 1] - raggi[i] < SPESSORE_MINIMO:
			raggi[i - 1] = raggi[i] + SPESSORE_MINIMO
	# Poi tutto si riporta tra 0 e 1, con la superficie a 1.
	var superficie: float = raggi[0]
	var nomi := [IDROGENO, ELIO, OSSIGENO, SILICIO, FERRO]
	var risultato := {}
	for i in nomi.size():
		risultato[nomi[i]] = raggi[i] / superficie
	return risultato


## I raggi dell'intermedia: {idrogeno: 1, elio: ..., ossigeno: ...}, con lo spessore minimo per la zona
## dell'elio, che e sottile (la Licenza di R-COS-777).
static func _raggi_dell_intermedia() -> Dictionary:
	var m: Array = MASSE_DELL_INTERMEDIA
	var nucleo := sqrt(m[2] / m[0])
	var elio := maxf(sqrt(m[1] / m[0]), nucleo + SPESSORE_MINIMO)
	return {IDROGENO: 1.0, ELIO: elio, OSSIGENO: nucleo}


## Quanto del nucleo di ferro c'e, da 0 a 1: il ferro prodotto nella run fino all'avviso di fine vita
## (R-COS-778, R-COS-228). Dopo l'avviso il nucleo resta intero.
static func quota_del_ferro(partita: Partita) -> float:
	var ferro := partita.quantita_prodotta("ferro")
	if ferro.almeno(R.SOGLIA_FINE_VITA):
		return 1.0
	return clampf(ferro.a_float() / R.SOGLIA_FINE_VITA, 0.0, 1.0)


## Lo stato della sezione adesso, per la vista:
##   "strati": dal piu esterno, ognuno {"elemento", "raggio"} (raggio del bordo esterno, da 0 a 1);
##   "fronti": ognuno {"generatore", "raggio", "forza", "combustibile", "cenere"}; la forza va da 0 a 1;
##   "superficie": "azzurra" o "arancione", il colore della pelle della stella (superficie(), sotto).
## Uno strato compare quando la fusione che lo fa e accesa, cioe ha almeno un livello (R-COS-778).
static func stato(partita: Partita) -> Dictionary:
	var s := _stato_senza_superficie(partita)
	s["superficie"] = superficie(partita.classe)
	s["accrescimento"] = forza_dell_accrescimento(partita)
	return s


## L'Accrescimento non ha un fronte dentro la stella (R-COS-779 vale per le fusioni): nella sezione e un disco
## di gas sull'equatore, fuori dalla stella, che porta granelli a un anello caldo sulla superficie (Proposta,
## sessione 4b del passo 4). Le stelle massicce che si formano accrescono da un disco sull'equatore, con i poli
## sgombri, e arrivano a bruciare idrogeno mentre accrescono ancora; dove il gas tocca la stella, un anello
## all'equatore, e un'Ipotesi (i fatti sono in docs/cosmo/02-fatti-e-fonti.md, "Accrescimento").
## La forza va da 0 a 1 come quella dei fronti: il logaritmo di quanto produce l'Accrescimento, diviso per
## quello del generatore che produce di piu. 0 vuol dire niente disco: l'Accrescimento senza livelli, o la
## stella ferma all'avviso (R-COS-862), che non accresce piu. Non scende sotto 0,15, come i fronti.
static func forza_dell_accrescimento(partita: Partita) -> float:
	if partita.livelli[0] <= 0 or partita.stella_ferma():
		return 0.0
	var indici := [0, FUSIONE_IDROGENO, FUSIONE_ELIO, FUSIONE_CARBONIO, FUSIONE_NEON, FUSIONE_OSSIGENO,
		FUSIONE_SILICIO]
	if partita.classe == Classi.INTERMEDIA:
		indici = [0, FUSIONE_IDROGENO, FUSIONE_ELIO, Partita.CL.INDICE]
	var massimo := 0.0
	for k in indici:
		if partita.livelli[k] > 0:
			massimo = maxf(massimo, partita.produzione_al_secondo(k).piu(1.0).log10())
	var mia := partita.produzione_al_secondo(0).piu(1.0).log10()
	var forza := mia / massimo if massimo > 0.0 else 1.0
	return clampf(forza, 0.15, 1.0)


## Il colore della superficie della stella, per classe (R-COS-890, Proposta). La molto massiccia del gioco
## non ruota, come i modelli della sua sezione, e a [Fe/H] circa -3 un modello senza rotazione finisce da
## supergigante blu, fra circa 19.000 e 21.000 K (Sibony e altri 2024, F-COS-895, F-COS-1041): azzurra.
## La massiccia e l'intermedia restano con la tavolozza arancione di sempre.
static func superficie(classe: String) -> String:
	return "azzurra" if classe == Classi.MOLTO_MASSICCIA else "arancione"


static func _stato_senza_superficie(partita: Partita) -> Dictionary:
	if partita.classe == Classi.INTERMEDIA:
		return _stato_dell_intermedia(partita)
	var raggi := raggi_finali(partita.classe)
	var accesa := func(k: int) -> bool: return partita.livelli[k] > 0
	var strati := [{"elemento": IDROGENO, "raggio": 1.0}]
	if accesa.call(FUSIONE_IDROGENO):
		strati.append({"elemento": ELIO, "raggio": raggi[ELIO]})
	if accesa.call(FUSIONE_ELIO):
		strati.append({"elemento": OSSIGENO, "raggio": raggi[OSSIGENO]})
	if accesa.call(FUSIONE_OSSIGENO):
		strati.append({"elemento": SILICIO, "raggio": raggi[SILICIO]})
	# Il nucleo di ferro cresce in massa: il suo raggio e la radice della quota (R-COS-778).
	var raggio_del_ferro := 0.0
	if accesa.call(FUSIONE_SILICIO):
		raggio_del_ferro = raggi[FERRO] * sqrt(quota_del_ferro(partita))
		if raggio_del_ferro > 0.0:
			strati.append({"elemento": FERRO, "raggio": raggio_del_ferro})

	# I fronti: dove brucia ogni fusione accesa (R-COS-779).
	var dentro_ossigeno := func(quota: float) -> float:
		return lerpf(raggi[SILICIO], raggi[OSSIGENO], quota)
	# Per ogni fusione: il generatore, il raggio del fronte, il combustibile e il prodotto della catena
	# (la cenere che prendono i granelli quando passano il fronte).
	var posti := [
		[FUSIONE_IDROGENO, raggi[ELIO], "idrogeno", "elio"],
		[FUSIONE_ELIO, raggi[OSSIGENO], "elio", "carbonio"],
		[FUSIONE_CARBONIO, dentro_ossigeno.call(FRONTE_DEL_CARBONIO), "carbonio", "neon"],
		[FUSIONE_NEON, dentro_ossigeno.call(FRONTE_DEL_NEON), "neon", "ossigeno"],
		[FUSIONE_OSSIGENO, raggi[SILICIO], "ossigeno", "silicio"],
		[FUSIONE_SILICIO, raggio_del_ferro, "silicio", "ferro"],
	]
	# La forza di un fronte: quanto produce il suo generatore, in scala logaritmica, rispetto al
	# fronte che produce di piu. Proposta del prototipo: la regola dice solo "piu forte quanto piu produce".
	var produzioni := {}
	var massimo := 0.0
	for p in posti:
		if accesa.call(p[0]):
			# log10 del numero grande: funziona anche oltre 10^308, dove i float si fermano.
			var l := partita.produzione_al_secondo(p[0]).piu(1.0).log10()
			produzioni[p[0]] = l
			massimo = maxf(massimo, l)
	var fronti := []
	# La stella ferma all'avviso (la molto massiccia, R-COS-228) non brucia piu: niente fronti.
	if partita.stella_ferma():
		return {"strati": strati, "fronti": fronti}
	for p in posti:
		# Il fronte del silicio aspetta che il nucleo di ferro abbia un raggio.
		if not produzioni.has(p[0]) or p[1] <= 0.0:
			continue
		var forza: float = produzioni[p[0]] / massimo if massimo > 0.0 else 1.0
		fronti.append({"generatore": p[0], "raggio": p[1], "forza": clampf(forza, 0.15, 1.0),
			"combustibile": p[2], "cenere": p[3]})
	return {"strati": strati, "fronti": fronti}


## Lo stato della sezione dell'intermedia (Proposta, prompt 75): l'elio compare con la fusione dell'idrogeno, il
## nucleo di carbonio e ossigeno con la fusione dell'elio. I fronti: la fusione dell'idrogeno al bordo tra l'elio
## e l'idrogeno, quella dell'elio al bordo del nucleo, la cattura lenta dentro la zona dell'elio, dove nasce la
## sacca (F-COS-565). La forza si calcola come per le altre classi.
static func _stato_dell_intermedia(partita: Partita) -> Dictionary:
	var raggi := raggi_finali(Classi.INTERMEDIA)
	var accesa := func(k: int) -> bool: return partita.livelli[k] > 0
	var strati := [{"elemento": IDROGENO, "raggio": 1.0}]
	if accesa.call(FUSIONE_IDROGENO):
		strati.append({"elemento": ELIO, "raggio": raggi[ELIO]})
	if accesa.call(FUSIONE_ELIO):
		strati.append({"elemento": OSSIGENO, "raggio": raggi[OSSIGENO]})
	var cattura := Partita.CL.INDICE
	var posti := [
		[FUSIONE_IDROGENO, raggi[ELIO], "idrogeno", "elio"],
		[FUSIONE_ELIO, raggi[OSSIGENO], "elio", "carbonio"],
		[cattura, lerpf(raggi[OSSIGENO], raggi[ELIO], FRONTE_DELLA_CATTURA), "carbonio", "piombo"],
	]
	var produzioni := {}
	var massimo := 0.0
	for p in posti:
		if accesa.call(p[0]):
			var l := partita.produzione_al_secondo(p[0]).piu(1.0).log10()
			produzioni[p[0]] = l
			massimo = maxf(massimo, l)
	var fronti := []
	for p in posti:
		if not produzioni.has(p[0]):
			continue
		var forza: float = produzioni[p[0]] / massimo if massimo > 0.0 else 1.0
		fronti.append({"generatore": p[0], "raggio": p[1], "forza": clampf(forza, 0.15, 1.0),
			"combustibile": p[2], "cenere": p[3]})
	return {"strati": strati, "fronti": fronti}
