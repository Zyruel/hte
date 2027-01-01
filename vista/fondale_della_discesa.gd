class_name FondaleDellaDiscesa
extends Node2D
## Il fondale della discesa dell'albero (R-COS-1925): il cielo, la stella di roccia a strati con i suoi scavi, e sotto le
## scene dei capitoli (ScenariDeiCapitoli). Sta sotto i legami e i nodi di AlberoDisegnato, in punti della discesa: scorrere
## lo sposta, senza ridisegnarlo. Ogni parte e un nodo suo con un nome, nell'ordine in cui si disegnano: si vede quando la
## sua zona e accesa, e un passaggio (passaggi_della_discesa.gd) la muove senza rifare niente.
## Licenza: gli strati non sono in scala, e sono la cipolla dei libri; dal capitolo 2 la profondita e l'ordine del gioco.

## Il colore del cielo, e quello verso cui vanno le zone spente.
const C_CIELO := Stile.C_FONDO
const C_SPENTO := Color("#0d1328")
const STELLA := preload("res://immagini/roccia_della_stella.res")
const STELLA_GIALLA := preload("res://immagini/roccia_della_stella_gialla.res")
## A quale zona appartiene ogni strato della roccia: il guscio dell'ossigeno e del neon sta in due strati.
const ZONA_DI_UNO_STRATO := [0, 1, 2, 2, 3, 4]
## Le parti, dal fondo verso chi guarda: il nome e il capitolo da cui si vedono. 0 sempre, 1 quando la stella e esplosa.
const PARTI := [["cielo", 0], ["gas_dell_esplosione", 1], ["stella", 0], ["protuberanze", 0], ["raggi", 1], ["getto", 1],
	["gusci_gialli", 2], ["stella_gialla", 2], ["gusci_della_kilonova", 3], ["stelle_di_neutroni", 3], ["polvere_d_oro", 4],
	["bracci", 3], ["cuore_della_galassia", 4], ["disco", 5], ["orbite", 6], ["sole", 6], ["pianeti", 6], ["ragnatela", 7]]

var _parti: Dictionary = {}
var _stella := RocciaDellaDiscesa.new(STELLA)
var _gialla := RocciaDellaDiscesa.new(STELLA_GIALLA)


func _init() -> void:
	for p in PARTI:
		var nodo: Node2D
		match p[0]:
			"stella":
				nodo = _stella
			"stella_gialla":
				nodo = _gialla
			_:
				nodo = MeshInstance2D.new()
				nodo.texture = VeliDiGas.TRAMA
		nodo.name = p[0]
		nodo.visible = false
		add_child(nodo)
		_parti[p[0]] = nodo


## Mostra le parti delle zone accese (una per zona di ZoneDellAlbero), ferme al loro posto. "passaggio" e quello in corso,
## da 1 a 7 (0 nessuno): durante l'esplosione c'e ancora la meta di sotto della stella.
func accendi(accese: Array, passaggio: int = 0) -> void:
	for p in PARTI:
		var nodo: Node2D = _parti[p[0]]
		var si_vede: bool = p[1] == 0 or accese[ZoneDellAlbero.STRATI + p[1] - 1]
		if si_vede and nodo is MeshInstance2D and nodo.mesh == null:
			nodo.mesh = ScenariDeiCapitoli.parte(p[0])
		nodo.visible = si_vede
		nodo.transform = Transform2D.IDENTITY
		nodo.modulate = Color.WHITE
	if not accese[ZoneDellAlbero.STRATI + 3]:
		_parti["bracci"].modulate = ScenariDeiCapitoli.GALASSIA_AL_BUIO
	_stella.sotto.visible = not accese[ZoneDellAlbero.STRATI] or passaggio == 1
	_stella.sotto.transform = Transform2D.IDENTITY
	_stella.sotto.modulate = Color.WHITE
	_stella.nucleo.visible = _stella.sotto.visible
	_stella.nucleo.transform = Transform2D.IDENTITY
	_stella.nucleo.modulate = Color.WHITE


## Gli scavi nella roccia: di chi (RocciaDellaDiscesa.metti), e attorno a quali nodi la roccia e arancio, e le
## zone accese (ZoneDellAlbero).
func scava(scavati: Dictionary, accesi: Dictionary, accese: Array) -> void:
	_stella.metti(scavati, accesi, ZONA_DI_UNO_STRATO.map(func(z): return accese[z]))
	_gialla.metti(scavati, accesi, [true])


## La parte con quel nome, o niente se adesso non si vede. "sotto" e la meta di sotto della stella,
## "nucleo" il ferro.
func parte(nome: String) -> Node2D:
	if nome == "sotto":
		return _stella.sotto
	if nome == "nucleo":
		return _stella.nucleo
	var p: Node2D = _parti.get(nome)
	return p if p != null and p.visible else null


## Della roccia si disegna solo cio che e vicino allo schermo.
func in_vista(alto: float, basso: float) -> void:
	_stella.in_vista(alto, basso)
	_gialla.in_vista(alto, basso)
