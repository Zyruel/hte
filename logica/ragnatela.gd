class_name Ragnatela
extends RefCounted
## La ragnatela del capitolo 7, Oltre la galassia (R-COS-302): la mappa fissa con quattro nodi, cinque filamenti e due
## vuoti, e quello che le succede a ogni reset. Solo conti, senza nodi di Godot: la partita la tiene (capitolo_7.gd la
## chiama al reset), la vista (vista/schermata_ragnatela.gd) la legge e la disegna.
##
## Le regole (docs/cosmo/01-design-capitolo-7-e-finale.md e docs/cosmo/03-bilanciamento.md, Capitolo 7 e finale):
## - la mappa: il nodo di casa al bordo, il nodo vicino, il nodo lontano e il nodo di convergenza; i filamenti uniscono
##   solo nodi vicini; il primo vuoto sta tra casa, vicino e lontano, il secondo tra vicino, lontano e convergenza
##   (R-COS-432, R-COS-479, R-COS-480);
## - a ogni reset scorre sulla mappa quanto il censimento galattico e cresciuto nella run (R-COS-481): il filamento
##   toccato ne porta la quota grande, gli altri si dividono il resto, e prima del primo tocco i cinque filamenti hanno
##   parti uguali (R-COS-478, R-COS-631);
## - il flusso di un filamento va ai suoi due nodi in proporzione alla massa gia arrivata a ognuno piu una base, una
##   soglia di gruppo (R-COS-1026, R-COS-1031); un nodo acceso fuori casa che non e ancora un ammasso attira massa da
##   fuori la mappa, dal reset dopo quello in cui si accende, fino alla soglia di ammasso (R-COS-1027, R-COS-1028,
##   R-COS-1032);
## - un nodo si accende alla soglia di gruppo, un filamento con i suoi due nodi accesi (R-COS-618); il nodo di casa
##   non diventa un ammasso (R-COS-437), gli altri alla soglia di ammasso, 30 soglie di gruppo (R-COS-620, R-COS-1030);
## - le voci: Gruppo Locale con il nodo di casa, Grande Attrattore con il nodo di convergenza e i suoi due filamenti
##   (R-COS-619), una Galassia a disco ogni mezza soglia di gruppo arrivata a un nodo, spogliata del gas in un ammasso
##   (R-COS-621, R-COS-440), Vuoto, Gas diffuso tra le galassie e Ammasso di galassie a n volte la loro soglia
##   (R-COS-622), un Filamento per filamento acceso, Laniakea con tutti i filamenti accesi (R-COS-242);
## - le pareti di un vuoto si accendono con i suoi tre filamenti (R-COS-507), si vedono e basta (R-COS-509).
## I nodi del capitolo 7 dell'albero, Flusso guidato, Pozzi di materia oscura e Galassie che cadono (R-COS-984 -
## R-COS-986), e lo Scontro tra ammassi (R-COS-304) entrano nel gioco con la sessione 9b-13: qui i conti li sanno gia
## fare, con i livelli e gli scontri che la partita passa (oggi zero).
## La mappa spinta dall'albero (prompt 117, R-COS-1836 - R-COS-1840, Deciso per ora): i tre nodi hanno sei livelli, e
## Alone in crescita moltiplica per 1,25 a livello la massa che un nodo acceso fuori casa attira da fuori la mappa. Dalla
## decade 11 i filamenti non portano piu massa (R-COS-1837), ma i nodi accesi continuano a cadere verso la soglia di
## ammasso, e lo Scontro tra ammassi spinge ancora gli ammassi: lo dice "mappa_ferma" di al_reset.
##
## I numeri sono quelli del simulatore (tools/cosmo/simulatore/partita_dei_capitoli.py, _capitolo_7_al_reset, con la
## ritaratura: PARAMETRI['ritaratura']['numeri']), letti il 2026-11-28 (sessione 9b-12); le prove li confrontano con i
## casi che il simulatore scrive (prove/prove_del_capitolo_7.gd, caso("capitolo_7/numeri")).

## La soglia di gruppo, in masse solari del censimento (R-COS-618, R-COS-1033).
const SOGLIA_DI_GRUPPO := 12500.0
## La soglia di gruppo dei salvataggi che non la dicono.
const SOGLIA_SE_NON_E_SCRITTA := 2750.0
## La soglia di ammasso: 30 soglie di gruppo, come i dati (R-COS-1030).
const AMMASSI_PER_GRUPPO := 30.0
const SOGLIA_DI_AMMASSO := SOGLIA_DI_GRUPPO * AMMASSI_PER_GRUPPO
## La gravita della mappa (R-COS-1026, R-COS-1027, R-COS-1031, R-COS-1032): la base della proporzione in soglie di
## gruppo, l'esponente della crescita di un alone (Fakhouri, Ma e Boylan-Kolchin 2010) e il coefficiente tarato.
const BASE_IN_SOGLIE := 1.0
const ESPONENTE_DELL_ATTRAZIONE := 1.1
const COEFFICIENTE_DELL_ATTRAZIONE := 6.0
## La quota del flusso del filamento toccato (R-COS-478, R-COS-631, segnaposto).
const QUOTA_SCELTA := 0.5
## Le voci di traguardo sulla materia scorsa, in soglie di gruppo, e la galassia a disco in parti della soglia di gruppo
## arrivate a un nodo (R-COS-631, segnaposto).
const VUOTO_PER_GRUPPO := 2.0
const GAS_DIFFUSO_PER_GRUPPO := 4.0
const DISCO_PER_GRUPPO := 0.5
## Il passo dei nodi di capitolo (R-COS-1001): un nodo che cala una soglia o una parte la moltiplica per 1/1,25 a
## livello. Lo stesso passo, per 1,25 a livello, e quello di Alone in crescita sull'attrazione da fuori (R-COS-1839).
const PASSO_DEI_NODI := 1.25
## La spinta di uno Scontro tra ammassi, in flussi della run (R-COS-304, PARAMETRI['eventi']['scontro']).
const SPINTA_DELLO_SCONTRO := 1.0
## Le galassie a disco del nodo di casa che la galassia ellittica consuma al banco (R-COS-439).
const COPIE_PER_L_ELLITTICA := 2

## I nodi, nell'ordine del simulatore, con il loro nome a schermo (R-COS-479).
const NODI := ["casa", "vicino", "lontano", "convergenza"]
const NOMI_DEI_NODI := {"casa": "Nodo di casa", "vicino": "Nodo vicino", "lontano": "Nodo lontano",
	"convergenza": "Nodo di convergenza"}
## I filamenti: i due nodi che uniscono, solo nodi vicini (R-COS-480).
const FILAMENTI := [["casa", "vicino"], ["casa", "lontano"], ["vicino", "lontano"], ["vicino", "convergenza"],
	["lontano", "convergenza"]]
## I due vuoti, con i tre filamenti che li chiudono (R-COS-480, R-COS-507).
const VUOTI := [[0, 1, 2], [2, 3, 4]]

const GRUPPO_LOCALE := "Gruppo Locale"
const GRANDE_ATTRATTORE := "Grande Attrattore"
const LANIAKEA := "Laniakea"
const FILAMENTO := "Filamento"
const GALASSIA_A_DISCO := "Galassia a disco"
const GALASSIA_SPOGLIATA := "Galassia a disco spogliata del gas"
const VUOTO := "Vuoto"
const GAS_DIFFUSO := "Gas diffuso tra le galassie"
const AMMASSO := "Ammasso di galassie"
const SCONTRO := "Scontro tra ammassi"
const AMMASSO_IN_COLLISIONE := "Ammasso in collisione"

## Un soffio di tolleranza nei confronti con le soglie: quella di tutta la logica.
const TOLLERANZA := RegoleCapitolo1.TOLLERANZA

## La massa arrivata a ogni nodo, in masse solari.
var massa_dei_nodi := {"casa": 0.0, "vicino": 0.0, "lontano": 0.0, "convergenza": 0.0}
## I nodi e i filamenti accesi (i filamenti per indice in FILAMENTI).
var nodi_accesi: Array = []
var filamenti_accesi: Array = []
## Il filamento toccato, che porta la quota grande (R-COS-478): -1 finche il giocatore non ne tocca uno.
var filamento_scelto := -1
## La materia scorsa sulla mappa dall'apertura: fa crescere i vuoti (R-COS-484) e da Vuoto e Gas diffuso.
var materia_scorsa := 0.0
## Le galassie a disco arrivate a ogni nodo (R-COS-483), e quelle del nodo di casa gia consumate dal banco.
var dischi_dei_nodi := {"casa": 0, "vicino": 0, "lontano": 0, "convergenza": 0}
var dischi_di_casa_consumati := 0
## Le copie gia date delle voci di traguardo che crescono (Vuoto, Gas diffuso, Ammasso di galassie).
var traguardi_dati := {}
## L'ultimo reset: il flusso, la massa da fuori la mappa nodo per nodo, il flusso di ogni filamento e quanto ne e
## andato a ogni nodo. Le schede lo mostrano (R-COS-485).
var ultimo_flusso := 0.0
var ultima_massa_da_fuori := {}
var ultimi_flussi_dei_filamenti: Array = []
## Laniakea e arrivata: il capitolo 7 e chiuso e si apre il finale (R-COS-242), che entra nel gioco con la 9b-15.
var laniakea := false
## Il bonus dell'album Ragnatela cosmica in vigore nella run (R-COS-623, R-COS-632): moltiplica la massa che la stella
## porta al censimento. Si conta al reset e vale dalla run dopo.
var bonus := 1.0
## Il totale del censimento galattico del reset in cui ognuna delle voci uniche e arrivata: la copia n arriva a n volte
## quel totale (R-COS-906).
var censimento_all_arrivo := {}
## Gli Scontri tra ammassi presi o raccolti nella run (R-COS-897): al reset danno la spinta agli ammassi, poi tornano a 0.
## Le loro voci arrivano gia nel tocco (sessione 9b-13). Un salvataggio di prima parte da 0.
var scontri_della_run := 0


## Il moltiplicatore di un nodo che cala (R-COS-1001): 0,8 alla L; 1 a livello 0.
static func cala(livello: int) -> float:
	return pow(PASSO_DEI_NODI, -livello) if livello > 0 else 1.0


## Alone in crescita (R-COS-1839): il moltiplicatore della massa che un nodo acceso fuori casa attira da fuori la mappa,
## 1,25 a livello; 1 a livello 0.
static func attrazione_per_i_livelli(livelli: Dictionary) -> float:
	return pow(PASSO_DEI_NODI, int(livelli.get("alone_in_crescita", 0)))


## Le soglie di gruppo e di ammasso di un nodo, con Pozzi di materia oscura (R-COS-985, R-COS-1006).
static func soglie_dei_nodi(livelli: Dictionary) -> Array:
	var f := cala(int(livelli.get("pozzi_di_materia_oscura", 0)))
	return [SOGLIA_DI_GRUPPO * f, SOGLIA_DI_AMMASSO * f]


## La quota del filamento toccato, con Flusso guidato (R-COS-984): la parte degli altri per 0,8 a livello.
static func quota_del_filamento(livelli: Dictionary) -> float:
	var f := cala(int(livelli.get("flusso_guidato", 0)))
	return 1.0 - (1.0 - QUOTA_SCELTA) * f


## Le parti del flusso di un filamento ai suoi due nodi, in proporzione alla massa piu la base (R-COS-1026).
static func parti_del_filamento(massa_a: float, massa_b: float, base: float) -> Array:
	var a := massa_a + base
	var b := massa_b + base
	if a + b <= 0.0:
		return [0.5, 0.5]
	return [a / (a + b), b / (a + b)]


## La massa che un nodo acceso fuori casa attira da fuori la mappa in un reset (R-COS-1027, R-COS-1032): il coefficiente
## per il flusso della run per (massa / soglia di gruppo del nodo) alla 1,1, fino alla soglia di ammasso.
static func attrazione_da_fuori(flusso: float, massa: float, soglia_gruppo: float, soglia_ammasso: float) -> float:
	if massa >= soglia_ammasso or soglia_gruppo <= 0.0:
		return 0.0
	var attratta := COEFFICIENTE_DELL_ATTRAZIONE * flusso * pow(massa / soglia_gruppo, ESPONENTE_DELL_ATTRAZIONE)
	return minf(attratta, soglia_ammasso - massa)


static func _multipli(valore: float, soglia: float) -> int:
	return floori(valore / soglia + 1e-9) if soglia > 0.0 else 0


## Vero se il nodo e un ammasso: fuori casa, alla soglia di ammasso del nodo.
func e_un_ammasso(nodo: String, livelli: Dictionary = {}) -> bool:
	return nodo != "casa" and massa_dei_nodi[nodo] >= float(soglie_dei_nodi(livelli)[1]) * (1.0 - TOLLERANZA)


## I nodi ammasso di adesso.
func ammassi(livelli: Dictionary = {}) -> Array:
	return NODI.filter(func(n): return e_un_ammasso(n, livelli))


## Vero se il vuoto i ha le pareti accese: i suoi tre filamenti sono accesi (R-COS-507).
func pareti_accese(vuoto: int) -> bool:
	return VUOTI[vuoto].all(func(f): return f in filamenti_accesi)


## Il giocatore tocca un filamento: porta la quota grande dal prossimo reset (R-COS-478). Dalla decade 11 i filamenti
## sono fermi (R-COS-1837) e il tocco non arriva qui: lo ferma la schermata.
func tocca(filamento: int) -> void:
	if filamento >= 0 and filamento < FILAMENTI.size():
		filamento_scelto = filamento


## Le galassie a disco del nodo di casa che il banco puo usare (R-COS-483).
func dischi_di_casa_disponibili() -> int:
	return dischi_dei_nodi["casa"] - dischi_di_casa_consumati


## Il reset di una run partita a capitolo 7 aperto (R-COS-435, R-COS-481): scorre il flusso, i nodi attirano da fuori,
## gli scontri spingono gli ammassi, poi le galassie a disco, i nodi e i filamenti accesi, le voci di traguardo e
## Laniakea, nell'ordine del simulatore. "livelli" sono i livelli dei quattro nodi del capitolo 7, "scontri" gli Scontri
## tra ammassi presi nella run. Con "mappa_ferma" (dalla decade 11, R-COS-1837) i filamenti non portano massa e non scorre
## materia scorsa, ma i nodi accesi continuano ad attirare da fuori la mappa e lo Scontro spinge gli ammassi, con il
## flusso della run (R-COS-1840, il prompt 117 come il simulatore: attrazione_a_mappa_ferma). Restituisce
## {"voci_date": [nomi, uno per volta che arrivano, come il simulatore], "copie": {voce: quante}, "laniakea": vero se
## arriva ora, "massa_da_fuori": {nodo: massa}, "spinta_dello_scontro": la massa che gli Scontri danno agli ammassi}.
func al_reset(flusso: float, livelli: Dictionary = {}, scontri: int = 0, mappa_ferma: bool = false, fattore_spinta := 1.0) -> Dictionary:
	var voci_date := []
	var copie := {}
	var da := func(voce: String, quante: int = 1) -> void:
		voci_date.append(voce)
		copie[voce] = int(copie.get(voce, 0)) + quante
	var n_fil := FILAMENTI.size()
	var q := quota_del_filamento(livelli)
	var soglie := soglie_dei_nodi(livelli)
	var G_nodo: float = soglie[0]
	var soglia_ammasso: float = soglie[1]
	var ammassi_prima := NODI.filter(func(n): return n != "casa" and massa_dei_nodi[n] >= soglia_ammasso * (1.0 - TOLLERANZA))
	var massa_prima := massa_dei_nodi.duplicate()
	var base := BASE_IN_SOGLIE * G_nodo
	ultimi_flussi_dei_filamenti = []
	# A mappa ferma i filamenti non portano massa: il flusso che scorre e 0, ma quello della run resta per l'attrazione e
	# per lo Scontro (come il simulatore: flusso e flusso_fuori).
	var flusso_dei_filamenti := 0.0 if mappa_ferma else flusso
	for i in n_fil:
		var a: String = FILAMENTI[i][0]
		var b: String = FILAMENTI[i][1]
		var quota := flusso_dei_filamenti / n_fil
		if filamento_scelto >= 0:
			quota = flusso_dei_filamenti * q if i == filamento_scelto else flusso_dei_filamenti * (1.0 - q) / (n_fil - 1)
		var parti := parti_del_filamento(massa_prima[a], massa_prima[b], base)
		massa_dei_nodi[a] += quota * parti[0]
		massa_dei_nodi[b] += quota * parti[1]
		ultimi_flussi_dei_filamenti.append({"flusso": quota, a: quota * parti[0], b: quota * parti[1]})
	materia_scorsa += flusso_dei_filamenti
	ultimo_flusso = flusso_dei_filamenti
	var da_fuori := {}
	# Alone in crescita (R-COS-1839): l'attrazione per 1,25 a livello, entro la stessa soglia di ammasso.
	var piu := attrazione_per_i_livelli(livelli)
	for n in NODI:
		if n != "casa" and n in nodi_accesi:
			da_fuori[n] = attrazione_da_fuori(flusso, massa_dei_nodi[n], G_nodo, soglia_ammasso)
			if piu != 1.0:
				da_fuori[n] = minf(da_fuori[n] * piu, maxf(0.0, soglia_ammasso - massa_dei_nodi[n]))
			massa_dei_nodi[n] += da_fuori[n]
	ultima_massa_da_fuori = da_fuori
	var spinta := 0.0 if ammassi_prima.is_empty() else flusso * SPINTA_DELLO_SCONTRO * scontri * fattore_spinta
	if scontri > 0 and not ammassi_prima.is_empty():
		for n in ammassi_prima:
			massa_dei_nodi[n] += spinta / ammassi_prima.size()
		da.call(SCONTRO, scontri)
		da.call(AMMASSO_IN_COLLISIONE, scontri)
	# Le galassie a disco: una copia ogni mezza soglia di gruppo arrivata al nodo, spogliata in un ammasso (R-COS-621);
	# con Galassie che cadono una copia chiede meno massa (R-COS-986).
	var passo_disco := SOGLIA_DI_GRUPPO * DISCO_PER_GRUPPO * cala(int(livelli.get("galassie_che_cadono", 0)))
	for n in NODI:
		var ora := _multipli(massa_dei_nodi[n], passo_disco)
		var nuove: int = ora - int(dischi_dei_nodi[n])
		dischi_dei_nodi[n] = ora
		if nuove > 0:
			da.call(GALASSIA_SPOGLIATA if n in ammassi_prima else GALASSIA_A_DISCO, nuove)
	for n in NODI:
		if not n in nodi_accesi and massa_dei_nodi[n] >= G_nodo * (1.0 - TOLLERANZA):
			nodi_accesi.append(n)
			if n == "casa":
				da.call(GRUPPO_LOCALE)
	for i in n_fil:
		if not i in filamenti_accesi and FILAMENTI[i][0] in nodi_accesi and FILAMENTI[i][1] in nodi_accesi:
			filamenti_accesi.append(i)
			da.call(FILAMENTO)
	if not traguardi_dati.has(GRANDE_ATTRATTORE) and "convergenza" in nodi_accesi and 3 in filamenti_accesi and 4 in filamenti_accesi:
		traguardi_dati[GRANDE_ATTRATTORE] = 1
		da.call(GRANDE_ATTRATTORE)
	# Le voci di traguardo su una grandezza che cresce: la copia n a n volte la soglia (R-COS-622). Ogni vuoto da le sue.
	var ammassi_contati := 0
	for n in NODI:
		if n != "casa":
			ammassi_contati += _multipli(massa_dei_nodi[n], soglia_ammasso)
	var dovute := {
		VUOTO: VUOTI.size() * _multipli(materia_scorsa, SOGLIA_DI_GRUPPO * VUOTO_PER_GRUPPO),
		GAS_DIFFUSO: _multipli(materia_scorsa, SOGLIA_DI_GRUPPO * GAS_DIFFUSO_PER_GRUPPO),
		AMMASSO: ammassi_contati,
	}
	for voce in [VUOTO, GAS_DIFFUSO, AMMASSO]:
		var nuove: int = int(dovute[voce]) - int(traguardi_dati.get(voce, 0))
		if nuove > 0:
			traguardi_dati[voce] = dovute[voce]
			da.call(voce, nuove)
	var arriva_laniakea := filamenti_accesi.size() == n_fil and not laniakea
	if arriva_laniakea:
		laniakea = true
		da.call(LANIAKEA)
	return {"voci_date": voci_date, "copie": copie, "laniakea": arriva_laniakea, "massa_da_fuori": da_fuori, "spinta_dello_scontro": spinta}


## Quanto si allarga ogni vuoto, in parti della mappa da 0 a 1, per il disegno: cresce con la materia scorsa
## (R-COS-484), piano, fino a riempire lo spazio tra i suoi filamenti. La forma della crescita e un disegno di gioco.
func apertura_dei_vuoti() -> float:
	var s := materia_scorsa / (SOGLIA_DI_GRUPPO * VUOTO_PER_GRUPPO * 4.0)
	return clampf(s / (1.0 + s), 0.0, 1.0)


# ---------- il salvataggio ----------

func a_dizionario() -> Dictionary:
	return {"soglia_di_gruppo": SOGLIA_DI_GRUPPO, "massa_dei_nodi": massa_dei_nodi.duplicate(), "nodi_accesi": nodi_accesi.duplicate(),
		"filamenti_accesi": filamenti_accesi.duplicate(), "filamento_scelto": filamento_scelto,
		"materia_scorsa": materia_scorsa, "dischi_dei_nodi": dischi_dei_nodi.duplicate(),
		"dischi_di_casa_consumati": dischi_di_casa_consumati, "traguardi_dati": traguardi_dati.duplicate(),
		"ultimo_flusso": ultimo_flusso, "ultima_massa_da_fuori": ultima_massa_da_fuori.duplicate(),
		"ultimi_flussi_dei_filamenti": ultimi_flussi_dei_filamenti.duplicate(true), "laniakea": laniakea,
		"bonus": bonus, "censimento_all_arrivo": censimento_all_arrivo.duplicate(),
		"scontri_della_run": scontri_della_run}


static func da_dizionario(d: Dictionary) -> Ragnatela:
	var r := Ragnatela.new()
	var m: Dictionary = d.get("massa_dei_nodi", {})
	# Le masse contano in soglie di gruppo: se il salvataggio ne aveva un'altra si riportano a quella di oggi. Senza, un nodo
	# gia acceso tornerebbe sotto la sua soglia e le copie gia date arriverebbero due volte.
	var in_soglie_di_oggi := SOGLIA_DI_GRUPPO / maxf(1.0, float(d.get("soglia_di_gruppo", SOGLIA_SE_NON_E_SCRITTA)))
	for n in NODI:
		r.massa_dei_nodi[n] = float(m.get(n, 0.0)) * in_soglie_di_oggi
		r.dischi_dei_nodi[n] = int(d.get("dischi_dei_nodi", {}).get(n, 0))
	# JSON salva i numeri come float: gli indici dei filamenti tornano interi.
	r.nodi_accesi = Array(d.get("nodi_accesi", [])).map(func(x): return String(x))
	r.filamenti_accesi = Array(d.get("filamenti_accesi", [])).map(func(x): return int(x))
	r.filamento_scelto = int(d.get("filamento_scelto", -1))
	r.materia_scorsa = float(d.get("materia_scorsa", 0.0)) * in_soglie_di_oggi
	r.dischi_di_casa_consumati = int(d.get("dischi_di_casa_consumati", 0))
	for k in d.get("traguardi_dati", {}):
		r.traguardi_dati[String(k)] = int(d["traguardi_dati"][k])
	r.ultimo_flusso = float(d.get("ultimo_flusso", 0.0))
	r.scontri_della_run = int(d.get("scontri_della_run", 0))
	for k in d.get("ultima_massa_da_fuori", {}):
		r.ultima_massa_da_fuori[String(k)] = float(d["ultima_massa_da_fuori"][k])
	r.ultimi_flussi_dei_filamenti = Array(d.get("ultimi_flussi_dei_filamenti", []))
	r.laniakea = bool(d.get("laniakea", false))
	r.bonus = float(d.get("bonus", 1.0))
	for k in d.get("censimento_all_arrivo", {}):
		r.censimento_all_arrivo[String(k)] = float(d["censimento_all_arrivo"][k])
	return r
