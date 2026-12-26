class_name NodiDellaDiscesa
extends Node2D
## Le cavita dei nodi (prompt 138, R-COS-1928), sotto i solidi di AlberoDisegnato, in punti della discesa: un foro scuro
## nella roccia, con il bordo del colore della classe di stella che paga il nodo (R-COS-1899, R-COS-1900), l'arco del
## livello per un nodo con piu acquisti, e dietro i processi completi una raggiera dorata (R-COS-1929).

## Lo spessore del bordo della cavita e dell'arco del livello.
const SPESSORE := 6.0
## Il raggio dell'arco del livello, per un nodo di misura normale.
const RAGGIO_DELL_ARCO := 48.0
## La raggiera: quanti raggi, dove cominciano e fin dove arrivano, a turno.
const RAGGI := 20
const INIZIO_DEI_RAGGI := 50.0
const PUNTA_LUNGA := 94.0
const PUNTA_CORTA := 76.0

var _albero: AlberoDisegnato


func _init(albero: AlberoDisegnato) -> void:
	_albero = albero


func _draw() -> void:
	var a := _albero.partita.albero
	var posizioni := FormaDellAlbero.posizioni()
	for id in _albero.visibili:
		var misura := _albero.misura_del_nodo(id)
		if misura <= 0.0:
			continue
		var p: Vector2 = posizioni[id]
		var stato: int = _albero.stati[id]
		var grande := FormaDellAlbero.ingrandimento(id) * misura
		var spento: bool = id in _albero.spenti
		if not spento and ha_la_raggiera(a, id):
			_disegna_la_raggiera(p, grande)
		var r := FormaDellAlbero.raggio_della_cavita(id) * misura
		draw_circle(p, r, Stile.C_CAVITA_DELL_ALBERO)
		# Un nodo sotto la pietra del foglio resta un foro scuro (R-COS-2066).
		if spento or stato == AlberoDisegnato.Stato.DA_SCOPRIRE:
			continue
		var classe := Albero.classe_del_prezzo(id)
		if classe != "":
			draw_arc(p, r, 0.0, TAU, 40, Stile.C_CLASSE_NELL_ALBERO[classe], SPESSORE, true)
		var massimo := Albero.livello_massimo(id)
		var livello := a.livello(id)
		if massimo > 1 and livello > 0:
			draw_arc(p, RAGGIO_DELL_ARCO * grande, -PI / 2.0, -PI / 2.0 + TAU * minf(1.0, float(livello) / massimo), 40,
				Stile.C_SECONDO, SPESSORE, true)


## Ha la raggiera dorata un processo completo (R-COS-1929): il suo nodo aperto e tutti i suoi elementi aperti.
static func ha_la_raggiera(a: Albero, id: String) -> bool:
	return id in EffettiDegliElementi.NODI_DEI_PROCESSI and AlberoDegliElementi.aperto(a, id) \
		and EffettiDegliElementi.processo_completo(a, id)


func _disegna_la_raggiera(p: Vector2, grande: float) -> void:
	for i in RAGGI:
		var angolo := float(i) / RAGGI * TAU
		var punta := PUNTA_CORTA if i % 2 else PUNTA_LUNGA
		draw_colored_polygon(PackedVector2Array([
			p + Vector2.from_angle(angolo - 0.07) * INIZIO_DEI_RAGGI * grande,
			p + Vector2.from_angle(angolo) * punta * grande,
			p + Vector2.from_angle(angolo + 0.07) * INIZIO_DEI_RAGGI * grande]), Stile.C_ORO_DELL_ALBERO)
