class_name ZoneDellAlbero
extends RefCounted
## Le zone della discesa dell'albero (R-COS-2340): i cinque strati della stella, fino al cuore di ferro, la stella che si
## apre e i capitoli dal 2 al 7. Ognuna comincia a un'altezza e si accende quando il giocatore apre il nodo che la apre
## (i Destini stellari con la prima delle due stelle). Il
## nome si legge in testa mentre si scorre; le forme le disegna il fondale (fondale_della_discesa.gd).

## Per ogni zona, dall'alto: il nome, la cima in unita del disegno (FormaDellAlbero.SCALA) e "apre", il nodo che la
## accende; per i Destini stellari e il nome con cui si salva il passaggio (AlberoDegliElementi.passaggio_aperto).
const ZONE := [
	{"id": "idrogeno", "nome": "Strato di idrogeno", "y": 180.0, "apre": "idrogeno"},
	{"id": "elio", "nome": "Strato di elio", "y": 590.0, "apre": "elio"},
	{"id": "carbonio_e_ossigeno", "nome": "Strato di carbonio e ossigeno", "y": 840.0, "apre": "ossigeno"},
	{"id": "silicio", "nome": "Strato di silicio", "y": 1350.0, "apre": "silicio"},
	{"id": "ferro", "nome": "Il cuore", "y": 1550.0, "apre": "ferro"},
	{"id": "stella_aperta", "nome": "La stella si apre", "y": 1890.0, "apre": "supernova_da_collasso"},
	{"id": "capitolo_2", "nome": "Destini stellari", "y": 2310.0, "apre": "stella_di_massa_intermedia"},
	{"id": "capitolo_3", "nome": "Coppie ed esplosioni", "y": 3750.0, "apre": "capitolo_3_coppie_ed_esplosioni"},
	{"id": "capitolo_4", "nome": "Generazioni e galassia", "y": 4840.0, "apre": "capitolo_4_generazioni_e_galassia"},
	{"id": "capitolo_5", "nome": "Sistemi planetari", "y": 5350.0, "apre": "polvere"},
	{"id": "capitolo_6", "nome": "Sistema Solare e Terra", "y": 5850.0, "apre": "run_del_sole"},
	{"id": "capitolo_7", "nome": "Oltre la galassia", "y": 6540.0, "apre": "capitolo_7_oltre_la_galassia"},
]
## Il numero delle zone dentro la stella: i cinque strati. Si chiamano per nome anche da spente, perche il giocatore sa di
## che cosa e fatta la stella; le zone sotto, da spente, dicono solo che c'e dell'altro.
const STRATI := 5
## Il nome di una zona che il giocatore non conosce ancora (R-COS-2133).
const NOME_DA_SCOPRIRE := "Più in là"

static var _zona_di := {}


## La cima di una zona in punti della discesa.
static func cima(i: int) -> float:
	return float(ZONE[i]["y"]) * FormaDellAlbero.SCALA


## La zona a un'altezza della discesa: sopra la prima, la prima.
static func zona_a(y: float) -> int:
	for i in range(ZONE.size() - 1, -1, -1):
		if y >= cima(i):
			return i
	return 0


## La zona di un nodo: quella all'altezza dove sta.
static func zona_del_nodo(id: String) -> int:
	if not _zona_di.has(id):
		_zona_di[id] = zona_a(FormaDellAlbero.posizioni()[id].y)
	return _zona_di[id]


## Quali zone sono accese, una per zona: quelle con il nodo che le apre aperto, e i Destini stellari con la prima delle
## due stelle. "tutte" vero, per le prove: tutte.
static func accese(a: Albero, tutte: bool = false) -> Array:
	return ZONE.map(func(z): return tutte or AlberoDegliElementi.passaggio_aperto(a, z["apre"]))


## Il nome di una zona a schermo.
static func nome(i: int, accesa: bool) -> String:
	return Nomi.nel_testo(ZONE[i]["nome"] if accesa or i < STRATI else NOME_DA_SCOPRIRE)
