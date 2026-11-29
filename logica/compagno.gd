class_name Compagno
extends RefCounted
## Il posto "compagno" del capitolo 3 (R-COS-260): accanto alla stella che si gioca c'e un resto dell'album, che
## prende una quota dell'idrogeno prodotto nella run (R-COS-563). Con una nana bianca al posto, l'idrogeno preso si
## accumula su di lei, e ogni volta che arriva alla soglia dell'innesco scatta una nova, che si ripete senza
## consumare la nana bianca (R-COS-260). Ogni nova da una copia della voce Nova, il litio in rapporto all'idrogeno
## preso (R-COS-564) e una copia del berillio-7 con la nana bianca di carbonio e ossigeno (R-COS-270) o del
## sodio-22 con quella di ossigeno, neon e magnesio (R-COS-273).
##
## E logica, senza schermo: Partita lo tiene, gli dice quanto idrogeno ha prodotto la run, e lui conta le novae.
## I numeri vengono dal simulatore (tools/cosmo/simulatore/parametri_dei_capitoli.py, PARAMETRI['capitolo_3'], letti
## il 2026-11-25) e da docs/cosmo/03-bilanciamento.md, sezione Capitolo 3 (R-COS-572); le novae si contano come in
## partita_dei_capitoli.py (_capitolo_3_al_reset), che le conta al reset: qui scattano durante la run, nel momento in
## cui l'idrogeno preso arriva alla soglia, e alla fine della run il conto e lo stesso.

## Le voci dei resti che possono stare al posto (R-COS-933): le due nane bianche e la stella di neutroni. Il buco
## nero non ha un effetto al posto, e non c'e. "Nessuno" e la stringa vuota.
const NANA_CO := "Nana bianca di carbonio e ossigeno"
const NANA_ONEMG := "Nana bianca di ossigeno, neon e magnesio"
const STELLA_DI_NEUTRONI := "Stella di neutroni"
const PULSAR := "Pulsar"
const BUCO_NERO := "Buco nero stellare"
## L'ordine dei tasselli nella scelta, dopo Nessuno.
const RESTI := [NANA_CO, NANA_ONEMG, STELLA_DI_NEUTRONI, PULSAR, BUCO_NERO]
## I resti che al posto fanno qualcosa solo dal capitolo 5: con un pianeta del disco danno il pianeta attorno a una
## pulsar e il pianeta attorno a due stelle (R-COS-283), quindi dal capitolo 5 hanno il loro tassello (R-COS-933).
const DAL_CAPITOLO_5 := [PULSAR, BUCO_NERO]
## I resti che il prototipo gioca al posto: tutti e tre dalla versione 2.3.2 (prompt 78, sessione C). La stella di
## neutroni fa la binaria a raggi X con la stella molto massiccia (R-COS-262; esplosioni_del_capitolo_3.gd).
const NEL_PROTOTIPO := [NANA_CO, NANA_ONEMG, STELLA_DI_NEUTRONI, PULSAR, BUCO_NERO]

## La quota dell'idrogeno prodotto che prende il compagno (R-COS-572, segnaposto del simulatore): quell'idrogeno
## non paga piu l'accrescimento e la fusione dell'idrogeno (R-COS-563).
const QUOTA := 0.1
## L'idrogeno preso per una nova: la soglia dell'innesco (R-COS-563, R-COS-572).
const IDROGENO_PER_NOVA := 200.0
## Il litio di una nova per unita di idrogeno preso (R-COS-564, R-COS-572): con la nana bianca di carbonio e
## ossigeno quello delle novae osservate (F-COS-597), con quella di ossigeno e neon un decimo (F-COS-595).
const LITIO_PER_IDROGENO := {NANA_CO: 1.4e-4, NANA_ONEMG: 1.4e-5}
## La voce isotopo che ogni nova da, secondo la nana bianca (R-COS-012, R-COS-014, R-COS-270, R-COS-273).
const ISOTOPO_DELLA_NOVA := {NANA_CO: "Berillio-7", NANA_ONEMG: "Sodio-22"}
## Che cosa fa ogni resto al posto, in una riga, per la scelta (R-COS-933).
const CHE_COSA_FA := {
	"": "Nessun compagno: la stella tiene tutto il suo idrogeno.",
	NANA_CO: "Prende un decimo del suo idrogeno alla stella e lo brucia in novae che si ripetono: litio e berillio-7.",
	NANA_ONEMG: "Prende un decimo del suo idrogeno alla stella e lo brucia in novae che si ripetono: meno litio, e sodio-22.",
	# Come nel simulatore, ogni resto al posto prende la sua quota d'idrogeno: la stella di neutroni anche con una stella
	# che non e la molto massiccia, e li non da niente (R-COS-262, R-COS-951). Scegliendo un'altra classe il posto torna
	# a Nessuno da solo (Partita.scegli_classe).
	STELLA_DI_NEUTRONI: "Prende un decimo del suo idrogeno alla stella. Con la stella molto massiccia fa la binaria a raggi X; con le altre stelle non dà niente, e se scegli un'altra stella il posto torna a Nessuno.",
	# Dal capitolo 5 (R-COS-283, R-COS-598): con un resto al posto il disco fa un terzo della polvere, e un pianeta del
	# disco diventa il pianeta attorno a una pulsar, con la Pulsar, o attorno a due stelle, con gli altri resti.
	PULSAR: "Prende un decimo del suo idrogeno alla stella. Nel disco del capitolo 5 la polvere scende a un terzo, e ogni pianeta che nasce dà il pianeta attorno a una pulsar.",
	BUCO_NERO: "Prende un decimo del suo idrogeno alla stella. Nel disco del capitolo 5 la polvere scende a un terzo, e ogni pianeta che nasce dà il pianeta attorno a due stelle.",
}

## Il resto al posto, con il nome della sua voce; "" se il posto e vuoto. Si sceglie con la classe, prima del primo
## tap della run (R-COS-562), e resta per le run dopo (R-COS-267).
var resto := ""
## L'idrogeno preso che sta sulla nana bianca e non ha ancora fatto una nova: passa da una run all'altra, come nel
## simulatore (idrogeno_sul_compagno), anche se il resto cambia.
var idrogeno_accumulato := 0.0
## L'idrogeno preso nella run gia contato: a ogni conto si aggiunge solo quello nuovo.
var preso_nella_run := 0.0
## Le novae di questa run e di tutta la partita, e il litio delle novae di questa run (per il riepilogo).
var novae_della_run := 0
var novae_totali := 0
var litio_della_run := 0.0


## Vero se il resto fa le novae: una nana bianca (R-COS-260).
static func fa_novae(nome: String) -> bool:
	return LITIO_PER_IDROGENO.has(nome)


## La run nuova: i conti della run ripartono, l'idrogeno accumulato resta.
func nuova_run() -> void:
	preso_nella_run = 0.0
	novae_della_run = 0
	litio_della_run = 0.0


## L'idrogeno preso nella run e cresciuto fino a "preso" (quanto la run ha prodotto, per la quota, per la riga
## dell'idrogeno R-COS-168, per il Trasferimento di massa R-COS-974). Con una nana bianca l'idrogeno nuovo si accumula,
## e ogni "soglia" fa una nova: IDROGENO_PER_NOVA, abbassata dal nodo Accensione precoce (R-COS-972).
## Restituisce le novae di questa chiamata, con tutto quello che hanno dato:
## {"novae": quante, "voci": [nomi, una per copia], "litio": quanto}. Vuoto se non ne e scattata nessuna.
func prendi(preso: float, soglia: float = IDROGENO_PER_NOVA) -> Dictionary:
	var nuovo := preso - preso_nella_run
	if nuovo <= 0.0:
		return {}
	preso_nella_run = preso
	if not fa_novae(resto):
		return {}
	idrogeno_accumulato += nuovo
	# Come nel simulatore: per difetto, con un margine minimo per gli arrotondamenti (200 di 200 e una nova).
	var quante := int(floorf(idrogeno_accumulato / soglia + 1e-9))
	if quante <= 0:
		return {}
	idrogeno_accumulato = maxf(idrogeno_accumulato - quante * soglia, 0.0)
	novae_della_run += quante
	novae_totali += quante
	# Il litio di una nova e quello del suo idrogeno: con la soglia piu bassa ogni nova ne da meno, come nel simulatore.
	var litio: float = quante * soglia * LITIO_PER_IDROGENO[resto]
	litio_della_run += litio
	var voci := []
	for i in quante:
		voci.append("Nova")
		voci.append(ISOTOPO_DELLA_NOVA[resto])
	return {"novae": quante, "voci": voci, "litio": litio, "resto": resto}


## Quanto idrogeno manca alla prossima nova, da 0 a 1: la barra sotto il compagno ("Nova: 140 / 200", R-COS-932).
func verso_la_nova(soglia: float = IDROGENO_PER_NOVA) -> float:
	return clampf(idrogeno_accumulato / soglia, 0.0, 1.0)


# ---------- il salvataggio ----------

func a_dizionario() -> Dictionary:
	return {"resto": resto, "idrogeno_accumulato": idrogeno_accumulato, "preso_nella_run": preso_nella_run,
		"novae_della_run": novae_della_run, "novae_totali": novae_totali, "litio_della_run": litio_della_run}


static func da_dizionario(d: Dictionary) -> Compagno:
	var c := Compagno.new()
	c.resto = String(d.get("resto", ""))
	if c.resto != "" and not c.resto in RESTI:
		c.resto = ""
	c.idrogeno_accumulato = float(d.get("idrogeno_accumulato", 0.0))
	c.preso_nella_run = float(d.get("preso_nella_run", 0.0))
	c.novae_della_run = int(d.get("novae_della_run", 0))
	c.novae_totali = int(d.get("novae_totali", 0))
	c.litio_della_run = float(d.get("litio_della_run", 0.0))
	return c
