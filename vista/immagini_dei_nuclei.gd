class_name ImmaginiDeiNuclei
extends RefCounted
## La famiglia Nucleo (R-COS-1300): gli elementi e gli isotopi, un nucleo di protoni e neutroni (R-COS-1302).

## Le tavolozze: sei toni dal lato in ombra a quello in piena luce, come quelle della stella. I protoni rosso mattone
## e i neutroni grigio chiaro, come nel prologo e in Futuro (R-GEN-531). La Licenza di R-COS-1302 dice per intero che
## cosa e inventato: le palline, i loro posti, quali sono protoni, i colori, la forma tonda.
const PROTONI := ColoriDegliOggetti.TAVOLOZZA_DEL_PROTONE
const NEUTRONI := ColoriDegliOggetti.TAVOLOZZA_DEL_NEUTRONE
## Il raggio di una pallina nelle misure del reticolo, dove due vicine distano 1: un filo piu di mezzo, si toccano.
const RAGGIO_DELLA_PALLINA := 0.52


## Il reticolo dei posti dei nucleoni, dal centro in fuori: si calcola una volta sola e serve a ogni nucleo.
static var _posti_dei_nucleoni: Array = []

## Un nucleo: Z protoni e N neutroni stretti in una palla. Le palline stanno nei posti di un reticolo in cui ogni
## pallina ne tocca dodici, presi dal centro in fuori, cosi il nucleo ha la stessa densita grande o piccolo, come
## i nuclei veri, e il suo raggio cresce con la radice cubica dei nucleoni (R-COS-1302, F-COS-1353).
## Le palline hanno sempre la stessa misura: il nucleo di MASSA_PIU_GRANDE riempie il riquadro. Quali sono protoni
## lo sceglie un caso fisso, cosi lo stesso nucleo e sempre uguale.
## Le palline sono due MultiMesh, una dei protoni e una dei neutroni: la stessa sfera ripetuta in tanti posti. Ognuna
## ha la sua MultiMesh degli orli: quattro sole chiamate di disegno anche per i 244 nucleoni del plutonio.
static func nucleo(z: int, n: int) -> Node3D:
	var a := z + n
	var posti := _posti(a)
	var raggio_del_piu_grande := _raggio_del_nucleo(FormeDelleVoci.MASSA_PIU_GRANDE)
	var scala := ImmagineDellaVoce.RAGGIO_DELLA_CORNICE / raggio_del_piu_grande
	var baricentro := Vector3.ZERO
	for i in a:
		baricentro += posti[i]
	baricentro /= a
	var caso := RandomNumberGenerator.new()
	caso.seed = a * 1000 + z
	var chi := []
	for i in a:
		chi.append(i < z)
	for i in range(a - 1, 0, -1):
		var j := caso.randi_range(0, i)
		var t: bool = chi[i]
		chi[i] = chi[j]
		chi[j] = t
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var raggio_della_pallina := RAGGIO_DELLA_PALLINA * scala
	for protone in [true, false]:
		var quanti := z if protone else n
		if quanti == 0:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		PezziDelleImmagini.sfera(st, Vector3.ZERO, raggio_della_pallina, PROTONI if protone else NEUTRONI, 1, 7, 0.05)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = PezziDelleImmagini.chiudi(st)
		mm.instance_count = quanti
		var palline := []
		for i in a:
			if chi[i] == protone:
				var dove: Vector3 = (posti[i] - baricentro) * scala
				mm.set_instance_transform(palline.size(), Transform3D(Basis.IDENTITY, dove))
				palline.append([dove, raggio_della_pallina])
		var istanze := MultiMeshInstance3D.new()
		istanze.multimesh = mm
		gira.add_child(istanze)
		# L'orlo scuro sta dentro le palline che cerchia, cosi gira con loro. Il rosso dei protoni (R-GEN-531) sulla
		# fascia rossa degli album si leggerebbe poco: cambia il bordo, non il colore.
		PezziDelleImmagini.metti_il_bordo(istanze, palline, Stile.C_ORLO_DEI_NUCLEONI,
			Stile.PALLINA_DEL_NUCLEO_CON_L_ORLO)
	return radice


## I primi "quanti" posti del reticolo, dal centro in fuori. Un piccolo spostamento fisso del centro rompe i pari
## merito, cosi il nucleo non viene troppo simmetrico.
static func _posti(quanti: int) -> Array:
	if _posti_dei_nucleoni.is_empty():
		var lato := 6
		var centro_finto := Vector3(0.13, 0.07, 0.11)
		var tutti := []
		for i in range(-lato, lato + 1):
			for j in range(-lato, lato + 1):
				for k in range(-lato, lato + 1):
					if (i + j + k) % 2 == 0:
						var p := Vector3(i, j, k) / sqrt(2.0)
						tutti.append([p.distance_squared_to(centro_finto), p])
		tutti.sort_custom(func(x, y): return x[0] < y[0])
		for t in tutti:
			_posti_dei_nucleoni.append(t[1])
	return _posti_dei_nucleoni.slice(0, quanti)


## Il raggio, nelle misure del reticolo (una pallina larga 1), del nucleo con "a" nucleoni: dal suo baricentro alla
## pallina piu lontana, piu la pallina con il suo orlo, cosi nel giro l'orlo non esce dal riquadro.
static func _raggio_del_nucleo(a: int) -> float:
	var posti := _posti(a)
	var baricentro := Vector3.ZERO
	for p in posti:
		baricentro += p
	baricentro /= a
	var r := 0.0
	for p in posti:
		r = maxf(r, p.distance_to(baricentro))
	return r + RAGGIO_DELLA_PALLINA * Stile.PALLINA_DEL_NUCLEO_CON_L_ORLO
