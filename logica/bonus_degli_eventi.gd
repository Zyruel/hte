class_name BonusDegliEventi
extends RefCounted
## Il bonus per sempre degli eventi a schermo (R-GEN-549, R-COS-2188): lo strato 2 della voce di un evento, e ogni
## achievement dei suoi tocchi, danno il 10% in piu alla cosa abbinata all'evento (R-COS-2212), sommati tra loro e ai
## bonus degli strati degli album (R-GEN-554). Entra con la run che comincia dopo averlo preso, e resta per sempre,
## come il bonus degli strati degli album. Le voci rare del Raggio cosmico seguono le altre (R-COS-2214): lo strato 2
## di ognuna, sui frammenti (R-COS-2215).
##
## E logica: la partita chiede quanto vale il bonus di una cosa, la vista chiede le parole. Cio che si e preso si ricava
## dalle copie dell'album e dai tocchi contati dagli achievement; la partita tiene la fotografia della run che gioca
## (bonus_della_run). Come il simulatore (PARAMETRI['eventi']).

const VALORE := 0.1

# Le cose che un bonus potenzia.
const ACCRESCIMENTO := "accrescimento"
const FUSIONE_IDROGENO := "fusione_idrogeno"
const FUSIONE_ELIO := "fusione_elio"
const FRAMMENTI := "frammenti"
const CATTURA_RAPIDA := "cattura_rapida"
const IDROGENO_IN_ARRIVO := "idrogeno_in_arrivo"
const POLVERE := "polvere"
const ZONE_DEL_DISCO := "zone_del_disco"
const SPINTA := "spinta"

## Che cosa potenzia la voce di ogni evento (da R-COS-2189 a R-COS-2197). La voce ha il nome dell'evento.
const ABBINAMENTI := {
	"Grumo di gas in caduta": ACCRESCIMENTO,
	"Berillio-8": FUSIONE_ELIO,
	"Raggio cosmico": FRAMMENTI,
	"Brillamento di nana rossa": FUSIONE_IDROGENO,
	"Lampo gamma e onda gravitazionale": CATTURA_RAPIDA,
	"Galassia nana in arrivo": IDROGENO_IN_ARRIVO,
	"Collisione nel disco di detriti": POLVERE,
	"Sciame di meteore": ZONE_DEL_DISCO,
	"Scontro tra ammassi": SPINTA,
}
## Le voci rare del Raggio cosmico (R-COS-349), con il litio, che arriva anche con i frammenti.
const VOCI_DEL_RAGGIO_CON_BONUS := ["Elementi:litio"] + DatiDegliAlbum.VOCI_DEL_RAGGIO


## La cosa che il bonus di una voce potenzia, o "" se la voce non ne da.
static func cosa_della_voce(voce: String) -> String:
	if voce in VOCI_DEL_RAGGIO_CON_BONUS:
		return FRAMMENTI
	return ABBINAMENTI.get(voce, "")


## Vero se la scheda di una voce mostra il blocco del bonus. Non lo mostra per i quattro isotopi della spallazione, che
## oggi non arrivano allo strato 2 (A-COS-329), ne per il litio prima che il Raggio cosmico possa comparire.
static func si_mostra(p: Partita, voce: String) -> bool:
	if cosa_della_voce(voce) == "" or (voce in DatiDegliAlbum.VOCI_DEL_RAGGIO and not voce.begins_with("Elementi:")):
		return false
	return voce != "Elementi:litio" or p.primo_reset_fatto()


## Quanto in piu ha la cosa in questa run. 0 senza.
static func quota(p: Partita, cosa: String) -> float:
	return float(p.bonus_della_run.get(cosa, 0.0))


## La fotografia che una run si porta dietro: {cosa: quanto in piu}, solo le cose con un bonus.
static func di_adesso(p: Partita) -> Dictionary:
	var quote := {}
	for cosa in ABBINAMENTI.values():
		var piu := quota_presa(p, cosa)
		if piu > 0.0:
			quote[cosa] = piu
	return quote


## Quanto si e preso finora per la cosa: 0,1 per ogni strato 2 e per ogni achievement, sommati. Vale dalla run dopo.
static func quota_presa(p: Partita, cosa: String) -> float:
	var passi := 0
	for evento in ABBINAMENTI:
		if ABBINAMENTI[evento] != cosa:
			continue
		if p.album.strati_di(evento) >= 2:
			passi += 1
		# I tocchi che contano per gli achievement.
		var tocchi: int = p.achievement.tocchi.get(evento, 0)
		for n in Achievement.TOCCHI_DEGLI_EVENTI.get(evento, []):
			if tocchi >= n:
				passi += 1
	if cosa == FRAMMENTI:
		for voce in VOCI_DEL_RAGGIO_CON_BONUS:
			if p.album.strati_di(voce) >= 2:
				passi += 1
	return VALORE * passi


## Per quanto si moltiplica la cosa: 1 senza bonus.
static func fattore(p: Partita, cosa: String) -> float:
	return 1.0 + quota(p, cosa)


## Quanto in piu hanno le voci degli eventi sulla fusione k: solo quella dell'idrogeno (1) e dell'elio (2) ne hanno.
static func sulla_fusione(p: Partita, k: int) -> float:
	if k == 1:
		return quota(p, FUSIONE_IDROGENO)
	if k == 2:
		return quota(p, FUSIONE_ELIO)
	return 0.0


## Il moltiplicatore dell'accrescimento: quello dell'album Destini stellari, piu il Grumo e la Galassia nana, che si
## sommano (R-GEN-554).
static func accrescimento(p: Partita) -> float:
	return p.album.accrescimento + quota(p, ACCRESCIMENTO) + quota(p, IDROGENO_IN_ARRIVO)


## Gli effetti sul disco dei nodi, con la polvere della Collisione (R-COS-2195) e le due zone dello Sciame (R-COS-2196).
static func effetti_del_disco(p: Partita) -> Dictionary:
	var effetti := p.albero.effetti_del_disco()
	for coppia in [[POLVERE, ["disco"]], [ZONE_DEL_DISCO, ["fredda", "calda"]]]:
		var piu := quota(p, coppia[0])
		if piu > 0.0:
			for chiave in coppia[1]:
				effetti[chiave] = float(effetti.get(chiave, 1.0)) * (1.0 + piu)
	return effetti


## A che cosa va il bonus, in parole, da mettere dopo "+10%": "alla fusione dell'elio". Con i nomi del gioco.
static func a_che_cosa(cosa: String) -> String:
	match cosa:
		ACCRESCIMENTO:
			return "all'accrescimento"
		FUSIONE_IDROGENO:
			return "alla %s" % Nomi.generatore_breve(1)
		FUSIONE_ELIO:
			return "alla %s" % Nomi.generatore_breve(2)
		FRAMMENTI:
			return "ai frammenti dei Raggi cosmici"
		CATTURA_RAPIDA:
			return "alla materia delle kilonove e dei loro lampi"
		IDROGENO_IN_ARRIVO:
			return "all'%s in arrivo" % Nomi.elemento("idrogeno")
		POLVERE:
			return "alla polvere del disco"
		ZONE_DEL_DISCO:
			return "alla crescita dei nuclei nel disco"
		SPINTA:
			return "alla spinta che uno scontro dà agli ammassi"
	return ""
