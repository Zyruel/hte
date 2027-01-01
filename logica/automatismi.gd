class_name Automatismi
extends RefCounted
## Cio che il gioco fa da solo, comprato un pezzo alla volta (R-COS-2271): la Rotazione, un generatore a livello; la
## Cattura lenta automatica; il Reset automatico; la Stella dopo automatica. Gli ultimi tre hanno un interruttore
## (R-COS-2273), che sta nella partita (automatismi_spenti) e nel salvataggio.
##
## Sono funzioni "static", come quelle di offline.gd: non hanno uno stato loro, lavorano sulla partita che ricevono.

const CL := preload("res://logica/cattura_lenta.gd")

const NODI_CON_INTERRUTTORE := ["cattura_auto", "reset_auto", "stella_dopo"]
## Con il giocatore presente la run nuova aspetta questi secondi prima di partire da sola (R-COS-2275).
const SECONDI_DI_ATTESA := 5.0


## Vero se il nodo e comprato e il suo interruttore non e spento (R-COS-2274).
static func acceso(p: Partita, id: String) -> bool:
	return p.albero.livello(id) > 0 and not id in p.automatismi_spenti


static func interruttore(p: Partita, id: String, si: bool) -> void:
	if not id in NODI_CON_INTERRUTTORE:
		return
	if si:
		p.automatismi_spenti.erase(id)
	elif not id in p.automatismi_spenti:
		p.automatismi_spenti.append(id)
	if not acceso(p, "stella_dopo"):
		ferma_la_partenza(p)


## Vero se i livelli del generatore k si comprano da soli: i primi tanti quanti sono i livelli della Rotazione
## (R-COS-2277), la cattura lenta con il suo nodo (R-COS-2278).
static func generatore(p: Partita, k: int) -> bool:
	return acceso(p, "cattura_auto") if k == CL.INDICE else k < p.albero.livello("rotazione")


## Le zone del disco e la run del Sole comprano da sole solo con la Rotazione al massimo (R-COS-2266).
static func zone(p: Partita) -> bool:
	return p.albero.livello("rotazione") >= Albero.livello_massimo("rotazione")


## Vero se offline le run ripartono una dopo l'altra (R-COS-2270): servono il Reset automatico e la Stella dopo,
## accesi tutti e due.
static func riparte_offline(p: Partita) -> bool:
	return acceso(p, "reset_auto") and acceso(p, "stella_dopo")


# ---------- la Stella dopo automatica con il giocatore presente (R-COS-2275) ----------

## Dopo un reset fatto con il giocatore presente parte l'attesa. Offline la run nuova la fa partire offline.gd.
static func dopo_il_reset(p: Partita) -> void:
	if not p.in_assenza and acceso(p, "stella_dopo"):
		p.partenza_automatica = SECONDI_DI_ATTESA


## Il tocco che ferma la partenza (R-COS-2282): la run nuova resta del giocatore.
static func ferma_la_partenza(p: Partita) -> void:
	p.partenza_automatica = -1.0


## Passano "secondi" con il giocatore presente. Finita l'attesa, la partita tiene premuta la nube come farebbe il dito,
## fino all'accensione. La classe e quella dell'ultima run (R-COS-2276), perche nessuno la cambia.
static func avanza_la_partenza(p: Partita, secondi: float) -> void:
	if p.partenza_automatica < 0.0:
		return
	# La stella accesa a mano, o la nube troppo piccola scelta nel frattempo: non c'e piu niente da far partire.
	if p.fase != Partita.Fase.INNESCO or p.nube_piccola != null or not acceso(p, "stella_dopo"):
		ferma_la_partenza(p)
		return
	var resto := secondi - p.partenza_automatica
	p.partenza_automatica = maxf(-resto, 0.0)
	if resto > 0.0:
		p.tieni_premuto(resto)
		if p.fase == Partita.Fase.ACCESA:
			ferma_la_partenza(p)


# ---------- i salvataggi di prima (R-COS-2279, R-COS-2288) ----------

## Chi aveva la Rotazione comprava tutto da solo: riceve tutti i suoi livelli e la Cattura lenta automatica. Chi aveva
## il Reset automatico faceva le run una dopo l'altra: riceve la Stella dopo. Nessuno perde un automatismo.
static func dai_a_chi_li_aveva(a: Albero) -> void:
	if a.livello("rotazione") > 0:
		a.livelli["rotazione"] = Albero.livello_massimo("rotazione")
		a.livelli["cattura_auto"] = 1
	if a.livello("reset_auto") > 0:
		a.livelli["stella_dopo"] = 1
