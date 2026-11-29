class_name NubeTroppoPiccola
extends RefCounted
## La nube troppo piccola (R-COS-224, R-COS-252): una run che non comincia. Si sceglie in Scegli la stella,
## sotto le classi; si tocca come la nube dell'innesco, pochi secondi; poi un bagliore di deuterio, e la
## fusione dell'idrogeno non parte. Arriva una copia della Nana bruna; non c'e reset e non c'e metallicita.
## Dopo si torna a Scegli la stella, con la classe di prima (scelta di design del 2026-11-23, prompt 75: "Tap
## sulla nube", con il motivo "lo dice la regola": R-COS-881).
##
## E logica, senza schermo: la partita la tiene mentre si gioca e la fa avanzare; la vista la disegna.
## I numeri (quanto idrogeno serve, quanto dura il bagliore) sono Proposta, R-COS-885.

## L'idrogeno che la nube piccola prende prima del bagliore: un quinto della soglia dell'innesco, cioe 40
## tocchi, 10 secondi a tenere premuto (4 tocchi al secondo, R-COS-211). Numero del prototipo.
const IDROGENO_DEL_BAGLIORE := 40.0
## Quanti secondi dura il bagliore di deuterio, prima che la nube si spenga. Numero del prototipo.
const SECONDI_DEL_BAGLIORE := 3.0

enum Fase { NUBE, BAGLIORE, SPENTA }

var fase: Fase = Fase.NUBE
## L'idrogeno compresso dai tocchi.
var idrogeno := 0.0
## Da quanti secondi brilla il deuterio.
var secondi_del_bagliore := 0.0


## Un tocco o un pezzo di pressione: "quanto" e l'idrogeno che entra. Alla soglia parte il bagliore, e la
## nube non prende piu niente: la fusione dell'idrogeno non parte.
func tocca(quanto: float) -> void:
	if fase != Fase.NUBE:
		return
	idrogeno = minf(idrogeno + quanto, IDROGENO_DEL_BAGLIORE)
	if idrogeno >= IDROGENO_DEL_BAGLIORE:
		fase = Fase.BAGLIORE


## Fa passare il tempo. Restituisce vero nell'istante in cui il bagliore finisce e la nube si spegne.
func avanza(secondi: float) -> bool:
	if fase != Fase.BAGLIORE:
		return false
	secondi_del_bagliore += secondi
	if secondi_del_bagliore >= SECONDI_DEL_BAGLIORE:
		fase = Fase.SPENTA
		return true
	return false


## Quanto e compressa la nube, da 0 a 1: la vista la stringe.
func quota() -> float:
	return idrogeno / IDROGENO_DEL_BAGLIORE


## Quanto brilla il deuterio, da 0 a 1: sale in fretta e si spegne piano.
func luce_del_bagliore() -> float:
	if fase != Fase.BAGLIORE:
		return 0.0
	var t := secondi_del_bagliore / SECONDI_DEL_BAGLIORE
	return minf(1.0, t * 6.0) * (1.0 - t)
