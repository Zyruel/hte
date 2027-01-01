class_name NodiDellaDiscesa
extends FasceDellaDiscesa
## I cristalli dei nodi dell'albero (SolidiDellAlbero), in punti della discesa. Nella roccia lo scavo attorno lo ha gia la
## roccia; nel vuoto un nodo ha un'ombra a facce che lo stacca dal gas. Durante un'animazione il nodo cambia misura e si
## accende.

## I lati dell'ombra.
const LATI_DELL_OMBRA := 10
## Quanto spazio prende un nodo sopra e sotto il suo centro, con il nome e quando balza.
const INTORNO_A_UN_NODO := 170.0
## L'alone della stella di neutroni, in raggi suoi, e quanto copre.
const ALONE_DELLA_STELLA_DI_NEUTRONI := 3.2
const LUCE_DELLA_STELLA_DI_NEUTRONI := 0.55
## Il suo bordo scuro, in raggi suoi: sottile, perche l'alone si veda subito attorno.
const BORDO_DELLA_STELLA_DI_NEUTRONI := 1.1

var _albero: AlberoDisegnato


func _init(albero: AlberoDisegnato) -> void:
	super(_disegna_i_nodi, tratto_del_nodo)
	_albero = albero


## Da che altezza a che altezza arriva un nodo, con il nome sotto: largo, perche serve solo a sapere se e vicino allo
## schermo.
static func tratto_del_nodo(id: String) -> Vector2:
	var y: float = FormaDellAlbero.posizioni()[id].y
	return Vector2(y - INTORNO_A_UN_NODO, y + INTORNO_A_UN_NODO)


func _disegna_i_nodi(su: CanvasItem, voci: Array) -> void:
	for id: String in voci:
		var misura := _albero.misura_del_nodo(id)
		if misura > 0.0:
			disegna(su, id, _albero.stati[id], FormaDellAlbero.posizioni()[id],
				FormaDellAlbero.raggio_del_nodo(id) * misura, _albero.bagliore_del_nodo(id), _nel_vuoto(id),
				not _albero.prima_del_lampo())


## Vero se attorno al nodo non c'e roccia: quello che apre la stella la perde quando la stella esplode.
## I nodi che stavano nel nucleo la perdono anche loro, ma non hanno l'ombra: dietro c'e solo il cielo scuro.
func _nel_vuoto(id: String) -> bool:
	return not FormaDellAlbero.nella_roccia(id) or (id == FormaDellAlbero.NODO_CHE_APRE_LA_STELLA
		and _albero.stati[id] == AlberoDisegnato.Stato.APERTO)


## Un nodo di raggio "r" centrato in "dove"; "bagliore" lo schiarisce, da 0 a 1. "esplosa" come in SolidiDellAlbero.forma.
static func disegna(su: CanvasItem, id: String, stato: int, dove: Vector2, r: float, bagliore := 0.0,
		con_l_ombra := false, esplosa := true) -> void:
	if con_l_ombra:
		var ombra := FormaDellAlbero.OMBRA_NEL_VUOTO
		if esplosa and SolidiDellAlbero.e_la_stella_di_neutroni(id, stato):
			LuciECorpi.alone(su, dove, r * ALONE_DELLA_STELLA_DI_NEUTRONI,
				Color(ColoriDegliOggetti.STELLA_DI_NEUTRONI_CHIARA, LUCE_DELLA_STELLA_DI_NEUTRONI))
			ombra = BORDO_DELLA_STELLA_DI_NEUTRONI
		var giro := PackedVector2Array()
		for i in LATI_DELL_OMBRA:
			giro.append(dove + Vector2.from_angle(i / float(LATI_DELL_OMBRA) * TAU) * r * ombra)
		su.draw_colored_polygon(giro, Stile.C_OMBRA_DEL_NODO)
	var luce := 1.0 + bagliore * 1.5
	su.draw_mesh(SolidiDellAlbero.forma(id, stato, esplosa), null,
		Transform2D(0.0, Vector2.ONE * r / SolidiDellAlbero.RAGGIO, 0.0, dove), Color(luce, luce, luce))
