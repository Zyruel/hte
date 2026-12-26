class_name Scala
extends RefCounted
## La scala del gioco. Oggi e nascosta (R-GEN-495, scelta di design: "per ora"): il gioco sta al 100 per cento
## per tutti, e la finestra dell'ingranaggio non ha la sua sezione. Il codice resta per poterla rimettere: IN_GIOCO
## a true, e si cambiano le due prove di prove_dello_schermo.gd che la aspettano nascosta. La scelta che qualcuno
## aveva gia salvato non si legge e non si cancella.
##
## Con la scala in gioco chi legge male ingrandisce tutto, scritte e bottoni, dalla finestra dell'ingranaggio; chi
## trova il gioco troppo grande lo rimpicciolisce. Quattro gradini. Godot non legge la grandezza del testo scelta
## nelle impostazioni del telefono (F-GEN-098), quindi la scelta si fa qui.
##
## Come funziona. La finestra principale del gioco (get_tree().root) ha una proprieta,
## content_scale_factor, che moltiplica la scala che lo schermo da gia (F-GEN-097): a 1,3 ogni cosa
## e grande 1,3 volte, e lo schermo del gioco, che era largo 720 punti, ne conta 720 / 1,3, circa 554.
## Le schermate si dispongono da sole sullo spazio che resta, come su un telefono piu stretto.
##
## La scelta resta come la si lascia, anche alla partita dopo: sta in un file a parte, come il
## contatore della modalita debug, perche e del telefono e non della partita.

## Vero se il giocatore puo scegliere la scala (R-GEN-495: oggi no).
const IN_GIOCO := false
## I gradini, in per cento (scelte di design): 80 per chi trova grande il 100. A 80 si rimpicciolisce
## tutto, anche il minimo delle lettere (R-GEN-346), che scende a circa 9 sp: lo sceglie il giocatore.
const GRADINI: Array[int] = [80, 100, 115, 130]
const FILE := "user://scala.txt"


## Il gradino con cui parte il gioco: 100 con la scala nascosta, qualunque cosa dica il file; altrimenti quello
## salvato, o 100 se non c'e (o se il file dice un numero che non e un gradino). "file" e "in_gioco" li cambiano le
## prove, che non toccano il file vero.
static func salvata(file := FILE, in_gioco := IN_GIOCO) -> int:
	if not in_gioco or not FileAccess.file_exists(file):
		return 100
	var f := FileAccess.open(file, FileAccess.READ)
	if f == null:
		return 100
	var per_cento := f.get_as_text().strip_edges().to_int()
	return per_cento if GRADINI.has(per_cento) else 100


## Salva un gradino: a 100 il file si toglie, come quando non si e mai scelto niente.
static func salva(per_cento: int) -> void:
	if per_cento == 100:
		if FileAccess.file_exists(FILE):
			DirAccess.remove_absolute(FILE)
		return
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f:
		f.store_string("%d\n" % per_cento)


## Ingrandisce il gioco di quel gradino. "finestra" e get_tree().root.
static func applica(finestra: Window, per_cento: int) -> void:
	finestra.content_scale_factor = per_cento / 100.0


## Il gradino di adesso, letto dalla finestra.
static func attuale(finestra: Window) -> int:
	return roundi(finestra.content_scale_factor * 100.0)
