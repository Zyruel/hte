class_name PezziDelleImmagini
extends RefCounted
## I pezzi comuni delle immagini delle voci d'album (R-GEN-407): da dove arriva la luce finta, da dove guarda la camera, il
## solido di partenza delle sfere a facce. Ogni famiglia ha il suo file (vedi immagine_della_voce.gd); qui ci sono solo
## funzioni, senza nodi sullo schermo.

## Da dove arriva la luce finta: la stessa della stella, dall'alto, da sinistra e un po' da davanti.
const LUCE := Vector3(-0.5, 0.8, 0.45)
## Messo (set_meta) su un pezzo che per la sua regola esce dal riquadro (la scia di un raggio che entra da fuori,
## R-COS-801; la coda dell'eliosfera, R-COS-2366; la stella del Grumo di gas, R-COS-2360): l'inquadratura non lo conta, e
## il soggetto non si rimpicciolisce per farlo stare.
const PUO_USCIRE := "puo_uscire"


## Un punto del riquadro: "x" verso destra e "y" verso l'alto sullo schermo, "dietro" lontano dalla camera.
static func sullo_schermo(x: float, y: float, dietro: float) -> Vector3:
	var alto := deg_to_rad(32.0)
	var lato := deg_to_rad(45.0)
	var verso := Vector3(sin(lato) * cos(alto), sin(alto), cos(lato) * cos(alto))
	var destra := Vector3(cos(lato), 0.0, -sin(lato))
	return destra * x + verso.cross(destra).normalized() * y - verso * dietro


## Una direzione a caso, con tutte le direzioni ugualmente probabili.
static func direzione(caso: RandomNumberGenerator) -> Vector3:
	var z := caso.randf_range(-1.0, 1.0)
	var t := caso.randf_range(0.0, TAU)
	var s := sqrt(1.0 - z * z)
	return Vector3(s * cos(t), z, s * sin(t))

## Il solido di partenza di tutte le sfere a facce in 3D, quello della nube, delle immagini, dell'albero e del prologo:
## un icosaedro con ogni faccia divisa in quattro "volte" volte. Ritorna [punti, facce], nuovi a ogni chiamata: i punti
## sono ancora da portare sulla sfera, ogni faccia ha i tre indici dei suoi punti nell'ordine del disegno.
static func icosaedro(volte: int) -> Array:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var punti := [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var facce := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9],
		[5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6],
		[3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	# Ogni triangolo si divide in quattro con i punti a meta dei lati. Il dizionario tiene il punto di meta di ogni lato,
	# cosi due facce vicine usano lo stesso.
	for _v in volte:
		var meta := {}
		var nuove := []
		for f in facce:
			var m := []
			for l in [[f[0], f[1]], [f[1], f[2]], [f[2], f[0]]]:
				var chiave := "%d-%d" % [mini(l[0], l[1]), maxi(l[0], l[1])]
				if not meta.has(chiave):
					meta[chiave] = punti.size()
					punti.append((punti[l[0]] + punti[l[1]]) / 2.0)
				m.append(meta[chiave])
			nuove += [[f[0], m[0], m[2]], [f[1], m[1], m[0]], [f[2], m[2], m[1]], [m[0], m[1], m[2]]]
		facce = nuove
	return [punti, facce]


## Le facce di una sfera a facce piatte, ognuna [a, b, c, mezzo, normale], con i vertici nell'ordine del disegno.
static func facce_della_sfera(raggio: float, volte: int, seme: int, scarto: float, giro: float = 0.0,
		assi: Vector3 = Vector3.ONE) -> Array:
	var solido := icosaedro(volte)
	var punti: Array = solido[0]
	var facce: Array = solido[1]
	var caso := RandomNumberGenerator.new()
	caso.seed = seme
	for i in punti.size():
		punti[i] = (punti[i].normalized() * raggio * caso.randf_range(1.0 - scarto, 1.0 + scarto) * assi).rotated(
			Vector3.UP, giro)
	var tutte := []
	for f in facce:
		var a: Vector3 = punti[f[0]]
		var b: Vector3 = punti[f[2]]
		var c: Vector3 = punti[f[1]]
		var mezzo := (a + b + c) / 3.0
		var normale := (b - a).cross(c - a).normalized()
		if normale.dot(mezzo) < 0.0:
			normale = -normale
		tutte.append([a, b, c, mezzo, normale])
	return tutte


## Da dove guarda la camera: lo stesso verso di sullo_schermo, dal centro del riquadro verso la camera.
static func verso_la_camera() -> Vector3:
	return Vector3(sin(deg_to_rad(45.0)) * cos(deg_to_rad(32.0)), sin(deg_to_rad(32.0)),
		cos(deg_to_rad(45.0)) * cos(deg_to_rad(32.0)))
