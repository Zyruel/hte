class_name Eventi
extends RefCounted
## Gli eventi a schermo dei capitoli dall'1 al 6: quando compaiono, quanto restano, se si sono presi o persi.
## E logica, senza schermo: la partita lo fa avanzare e gli chiede che cosa c'e a schermo; la vista
## (vista/eventi_a_schermo.gd) disegna ogni evento dove la logica dice che e arrivato, e quando il
## dito lo tocca chiama Partita.tocca_evento. Le ricompense le da la partita.
##
## Le regole (docs/cosmo/01-design.md, Eventi a schermo; docs/02-regole-dei-mondi.md, Eventi a schermo):
## - un evento e qualcosa da tappare e niente di piu (R-COS-334);
## - compare solo quando esistono le sue condizioni fisiche (R-COS-335): il Grumo di gas in caduta
##   nel capitolo 1, Berillio-8 durante la fusione dell'elio, il Raggio cosmico dopo la prima supernova
##   (R-COS-336, R-COS-337, R-COS-338); le condizioni le controlla la partita;
## - l'evento entra in gioco da solo, e nell'albero si comprano frequenza e raccolta automatica
##   (R-COS-345, R-COS-346).
##
## I numeri (ogni quanto, quanto resta a schermo) nessuna regola li dice: sono Proposta del 2026-11-22,
## in docs/cosmo/03-bilanciamento.md, sezione Eventi a schermo.

## I tre eventi. "intervallo" e l'attesa tra due comparse, scelta a caso tra i due numeri, in secondi;
## "a_schermo" quanti secondi resta l'evento prima di sparire (o di arrivare, per il Grumo).
## Berillio-8 resta a schermo un istante, che si allunga a ogni occasione mancata: e la sua garanzia
## (R-COS-021); "allungo" e il passo, "a_schermo_massimo" il tetto.
const DATI := {
	"Grumo di gas in caduta": {"codice": "R-COS-336", "intervallo": [30.0, 60.0], "a_schermo": 6.0},
	"Berillio-8": {"codice": "R-COS-337", "intervallo": [60.0, 120.0], "a_schermo": 0.5,
		"allungo": 0.25, "a_schermo_massimo": 3.0},
	"Raggio cosmico": {"codice": "R-COS-338", "intervallo": [60.0, 120.0], "a_schermo": 1.5},
	# Il Brillamento di nana rossa (R-COS-339), dal capitolo 2: raro per caso come Berillio-8 (R-COS-644), un
	# lampo breve che si allunga a ogni occasione mancata. Gli stessi numeri di Berillio-8 (R-COS-883, Proposta).
	"Brillamento di nana rossa": {"codice": "R-COS-339", "intervallo": [60.0, 120.0], "a_schermo": 0.5,
		"allungo": 0.25, "a_schermo_massimo": 3.0},
	# Il Lampo gamma e onda gravitazionale (R-COS-340), dal capitolo 3: non ha un'attesa, compare dopo ogni kilonova
	# (R-COS-911), quando la partita dice che ce n'e uno che aspetta. Raro per caso come Berillio-8 (R-COS-645), con
	# i suoi numeri a schermo (R-COS-917). L'intervallo e la pausa tra due Lampi che aspettano insieme, perche si
	# vedano uno alla volta: un secondo (R-COS-950, Proposta).
	"Lampo gamma e onda gravitazionale": {"codice": "R-COS-340", "intervallo": [1.0, 1.0], "a_schermo": 0.5,
		"allungo": 0.25, "a_schermo_massimo": 3.0},
	# La Galassia nana in arrivo (R-COS-341), dal capitolo 4: rara per caso come Berillio-8 (R-COS-646), con i suoi
	# numeri (R-COS-917, PARAMETRI['eventi']['galassia_nana'] del simulatore): attesa da 60 a 120 secondi.
	"Galassia nana in arrivo": {"codice": "R-COS-341", "intervallo": [60.0, 120.0], "a_schermo": 0.5,
		"allungo": 0.25, "a_schermo_massimo": 3.0},
	# La Collisione nel disco di detriti (R-COS-342), dal capitolo 5, a gas finito: rara per caso come Berillio-8
	# (R-COS-647), con i suoi numeri (R-COS-899, PARAMETRI['eventi']['collisione'] del simulatore).
	"Collisione nel disco di detriti": {"codice": "R-COS-342", "intervallo": [60.0, 120.0], "a_schermo": 0.5,
		"allungo": 0.25, "a_schermo_massimo": 3.0},
	# Lo Sciame di meteore (R-COS-343), dal capitolo 6, nelle run dopo la run del Sole con la Terra nell'album: raro per
	# caso come Berillio-8 (R-COS-648), con i suoi numeri (R-COS-917, PARAMETRI['eventi']['sciame'] del simulatore).
	"Sciame di meteore": {"codice": "R-COS-343", "intervallo": [60.0, 120.0], "a_schermo": 0.5,
		"allungo": 0.25, "a_schermo_massimo": 3.0},
	# Lo Scontro tra ammassi (R-COS-344), dal capitolo 7, nelle run che cominciano con un nodo ammasso sulla mappa: raro
	# per caso come Berillio-8 (R-COS-649), con i suoi numeri (R-COS-899, PARAMETRI['eventi']['scontro'] del simulatore).
	"Scontro tra ammassi": {"codice": "R-COS-344", "intervallo": [60.0, 120.0], "a_schermo": 0.5,
		"allungo": 0.25, "a_schermo_massimo": 3.0},
}
## L'ordine in cui si guardano e si disegnano.
const NOMI := ["Grumo di gas in caduta", "Berillio-8", "Raggio cosmico", "Brillamento di nana rossa",
	"Lampo gamma e onda gravitazionale", "Galassia nana in arrivo", "Collisione nel disco di detriti",
	"Sciame di meteore", "Scontro tra ammassi"]
## La prima comparsa di una run arriva prima dell'intervallo intero: dopo un terzo dell'attesa.
const PRIMA_ATTESA := 1.0 / 3.0

## Lo stato di ogni evento, per nome:
##   "attesa": i secondi che mancano alla prossima comparsa;
##   "visibile": vero se l'evento e a schermo adesso;
##   "trascorso", "durata": da quanti secondi e a schermo e quanti ne restera in tutto;
##   "variante": un numero a caso tra 0 e 1, fisso per tutta la comparsa: la vista lo usa per
##     scegliere da dove entra il Grumo o dove passa il Raggio, cosi il disegno non salta;
##   "non_toccati": quanti eventi sono finiti senza tocco dall'inizio della partita: la raccolta automatica a
##     livelli li raccoglie a turno (R-COS-1010). Il reset non lo azzera. Un salvataggio di prima parte da 0.
var stato: Dictionary = {}
## Il caso: le prove gli danno un seme fisso.
var caso := RandomNumberGenerator.new()


func _init() -> void:
	caso.randomize()
	for nome in NOMI:
		stato[nome] = {"attesa": 0.0, "visibile": false, "trascorso": 0.0, "durata": 0.0, "variante": 0.0,
			"non_toccati": 0}
	nuova_run(Albero.new())


## A inizio run gli eventi ripartono: nessuno a schermo, la prima comparsa dopo un terzo dell'attesa.
func nuova_run(albero: Albero) -> void:
	for nome in NOMI:
		var s: Dictionary = stato[nome]
		s["visibile"] = false
		s["attesa"] = _attesa(nome, albero) * PRIMA_ATTESA


## L'attesa fino alla prossima comparsa: a caso nell'intervallo, accorciata dal nodo della frequenza.
func _attesa(nome: String, albero: Albero) -> float:
	var intervallo: Array = DATI[nome]["intervallo"]
	# Il sodio, il berillio e l'argon della stella dopo (R-COS-1787, R-COS-1759, R-COS-1762) accorciano l'attesa.
	return (caso.randf_range(intervallo[0], intervallo[1]) * albero.fattore_frequenza(nome)
		* EffettiDegliElementi.fattore_dell_attesa(albero, nome))


## Quanti secondi resta a schermo l'evento alla prossima comparsa. Per Berillio-8 si allunga a ogni
## occasione mancata (R-COS-021): "mancati" e il contatore della garanzia della sua voce, "passi" quanti
## passi vale ogni occasione (2 con lo strato 2 della voce, R-GEN-192).
static func durata_a_schermo(nome: String, mancati: int = 0, passi: int = 1) -> float:
	var d: Dictionary = DATI[nome]
	var durata: float = d["a_schermo"]
	if d.has("allungo"):
		durata = minf(d["a_schermo_massimo"], durata + d["allungo"] * mancati * passi)
	return durata


## Passano "secondi" con la Run davanti. "possibili" dice, per nome, se le condizioni dell'evento ci
## sono adesso; "durate" quanto restera a schermo alla prossima comparsa. Restituisce gli eventi che
## sono finiti senza essere toccati: la partita li conta come occasioni mancate, o li raccoglie da
## sola con il nodo della raccolta automatica.
func avanza(secondi: float, possibili: Dictionary, durate: Dictionary, albero: Albero) -> Array:
	var finiti := []
	for nome in NOMI:
		var s: Dictionary = stato[nome]
		if s["visibile"]:
			s["trascorso"] += secondi
			if s["trascorso"] >= s["durata"]:
				s["visibile"] = false
				s["attesa"] = _attesa(nome, albero)
				finiti.append(nome)
			continue
		if not possibili.get(nome, false):
			# Senza le condizioni l'evento non aspetta: il suo orologio e fermo.
			continue
		s["attesa"] -= secondi
		if s["attesa"] <= 0.0:
			s["visibile"] = true
			s["trascorso"] = 0.0
			s["durata"] = durate.get(nome, durata_a_schermo(nome))
			s["variante"] = caso.randf()
	return finiti


## Un evento che non ha piu le sue condizioni sparisce subito (per esempio al reset).
func togli(nome: String, albero: Albero) -> void:
	var s: Dictionary = stato[nome]
	if s["visibile"]:
		s["visibile"] = false
		s["attesa"] = _attesa(nome, albero)


func visibile(nome: String) -> bool:
	return stato[nome]["visibile"]


## A che punto e l'evento: 0 quando compare, 1 quando sparisce. La vista ci mette la posizione.
func avanzamento(nome: String) -> float:
	var s: Dictionary = stato[nome]
	if not s["visibile"] or s["durata"] <= 0.0:
		return 0.0
	return clampf(s["trascorso"] / s["durata"], 0.0, 1.0)


func variante(nome: String) -> float:
	return stato[nome]["variante"]


## Conta un evento finito senza tocco e restituisce il suo numero, da 0, dall'inizio della partita (R-COS-1010).
func conta_il_non_toccato(nome: String) -> int:
	var numero := int(stato[nome]["non_toccati"])
	stato[nome]["non_toccati"] = numero + 1
	return numero


## Il tocco: vero se l'evento era a schermo. L'evento sparisce e riparte la sua attesa.
func prendi(nome: String, albero: Albero) -> bool:
	if not visibile(nome):
		return false
	togli(nome, albero)
	return true


# ---------- il salvataggio ----------

func a_dizionario() -> Dictionary:
	return {"stato": stato.duplicate(true)}


static func da_dizionario(d: Dictionary) -> Eventi:
	var e := Eventi.new()
	var salvato: Dictionary = d.get("stato", {})
	for nome in NOMI:
		if salvato.has(nome):
			for chiave in e.stato[nome]:
				if salvato[nome].has(chiave):
					e.stato[nome][chiave] = salvato[nome][chiave]
	return e
