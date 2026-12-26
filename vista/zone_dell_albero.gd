class_name ZoneDellAlbero
extends RefCounted
## Le zone della discesa (prompt 138, R-COS-1938, R-COS-2089): i cinque strati della stella, fino al ferro, La stella si apre e
## le zone dei capitoli dal 2 al 7. Ognuna comincia a un'altezza, ha il suo colore e si accende quando il giocatore apre il
## nodo che la apre; finche e spenta se ne vedono appena i toni. Qui stanno i dati delle zone e i loro testi: le forme le
## disegna il fondale (fondale_della_discesa.gd).

## Per ogni zona, dall'alto: il nome, la cima e il raggio dello strato in unita del disegno (FormaDellAlbero.SCALA; il raggio
## e 0 per le zone sotto la stella), il colore, la riga sotto il titolo, il nodo che la accende. "titolo" e l'altezza del
## titolo, per le zone che non lo mettono sotto la cima dello strato; "fondo" vero: il titolo ha un riquadro scuro, perche
## sotto c'e il disegno del capitolo; il Ferro non ha titolo, e troppo piccolo.
const ZONE := [
	{"id": "idrogeno", "nome": "Idrogeno", "y": 180.0, "raggio": 1540.0, "colore": ColoriDegliOggetti.STRATO_DI_IDROGENO,
		"sotto": "Big Bang e fusione", "apre": "idrogeno"},
	{"id": "elio", "nome": "Elio", "y": 590.0, "raggio": 1130.0, "colore": ColoriDegliOggetti.STRATO_DI_ELIO,
		"sotto": "C'è dal prologo", "apre": "elio"},
	{"id": "carbonio_e_ossigeno", "nome": "Carbonio e ossigeno", "y": 840.0, "raggio": 880.0, "colore": ColoriDegliOggetti.STRATO_DI_CARBONIO,
		"sotto": "Esce con le prime due supernove deboli", "apre": "ossigeno", "testo_scuro": true},
	{"id": "silicio", "nome": "Silicio", "y": 1350.0, "raggio": 370.0, "colore": ColoriDegliOggetti.STRATO_DI_SILICIO,
		"sotto": "Esce con la terza", "apre": "silicio", "testo_scuro": true},
	{"id": "ferro", "nome": "Ferro", "y": 1550.0, "raggio": 170.0, "colore": ColoriDegliOggetti.FERRO, "sotto": "",
		"apre": "ferro", "senza_titolo": true},
	{"id": "stella_aperta", "nome": "La stella si apre", "y": 1890.0, "raggio": 0.0, "colore": Color("#ff6a4a"),
		"sotto": "La quarta esplode davvero", "apre": "supernova_da_collasso", "titolo": 1916.0, "fondo": true},
	{"id": "capitolo_2", "nome": "Destini stellari", "y": 2540.0, "raggio": 0.0, "colore": Color("#ffd75e"),
		"sotto": "Capitolo 2", "apre": "stella_di_massa_intermedia", "titolo": 2566.0},
	{"id": "capitolo_3", "nome": "Coppie ed esplosioni", "y": 3750.0, "raggio": 0.0, "colore": Color("#9cbdff"),
		"sotto": "Capitolo 3", "apre": "capitolo_3_coppie_ed_esplosioni", "titolo": 3772.0},
	{"id": "capitolo_4", "nome": "Generazioni e galassia", "y": 4840.0, "raggio": 0.0, "colore": Color("#d2b2ff"),
		"sotto": "Capitolo 4", "apre": "capitolo_4_generazioni_e_galassia", "titolo": 4866.0},
	{"id": "capitolo_5", "nome": "Sistemi planetari", "y": 5350.0, "raggio": 0.0, "colore": Color("#e8a35c"),
		"sotto": "Capitolo 5", "apre": "polvere", "titolo": 5376.0},
	{"id": "capitolo_6", "nome": "Sistema Solare e Terra", "y": 5850.0, "raggio": 0.0, "colore": Color("#ffcf5a"),
		"sotto": "Capitolo 6", "apre": "run_del_sole", "titolo": 5872.0, "fondo": true},
	{"id": "capitolo_7", "nome": "Oltre la galassia", "y": 6540.0, "raggio": 0.0, "colore": Color("#8f7be0"),
		"sotto": "Capitolo 7", "apre": "capitolo_7_oltre_la_galassia", "titolo": 6564.0, "fondo": true},
]
## Il numero delle zone dentro la stella: i cinque strati. Si chiamano per nome anche da spente, perche il giocatore sa di che
## cosa e fatta la stella; le zone sotto, da spente, dicono solo che c'e dell'altro.
const STRATI := 5
## Il nome e la riga di una zona che il giocatore non conosce ancora (R-COS-1938).
const NOME_DA_SCOPRIRE := "Più in là"
const SOTTO_DA_SCOPRIRE := "Non ci sei ancora arrivato"

static var _zona_di := {}


## La cima di una zona in punti della discesa.
static func cima(i: int) -> float:
	return float(ZONE[i]["y"]) * FormaDellAlbero.SCALA


## Il fondo di una zona: la cima di quella dopo, o il fondo della discesa.
static func fondo(i: int) -> float:
	return cima(i + 1) if i + 1 < ZONE.size() else FormaDellAlbero.ALTEZZA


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


## Quali zone sono accese, una per zona: quelle con il nodo che le apre aperto. "tutte" vero, per le prove: tutte.
static func accese(a: Albero, tutte: bool = false) -> Array:
	return ZONE.map(func(z): return tutte or AlberoDegliElementi.aperto(a, z["apre"]))


## Il nome di una zona a schermo.
static func nome(i: int, accesa: bool) -> String:
	return Nomi.nel_testo(ZONE[i]["nome"] if accesa or i < STRATI else NOME_DA_SCOPRIRE)


## La riga sotto il titolo di una zona. Sotto l'Idrogeno c'e anche il conto di Big Bang e fusione (R-COS-1929), che da
## completo conta due volte (R-COS-1887).
static func riga_sotto(a: Albero, i: int, accesa: bool) -> String:
	if not accesa and i >= STRATI:
		return SOTTO_DA_SCOPRIRE
	var riga := Nomi.nel_testo(ZONE[i]["sotto"])
	if i == 0:
		var processo := EffettiDegliElementi.PROCESSO_DI_PARTENZA
		riga += " " + conto_del_processo(a, processo)
		if EffettiDegliElementi.processo_completo(a, processo):
			riga += " · conta due volte"
	return riga


## Il conto di un processo, "3/23": gli elementi aperti su quelli del processo (R-COS-1887).
static func conto_del_processo(a: Albero, processo: String) -> String:
	return "%d/%d" % [EffettiDegliElementi.aperti_del_processo(a, processo),
		EffettiDegliElementi.elementi_del_processo(processo).size()]
