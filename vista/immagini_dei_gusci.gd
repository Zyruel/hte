class_name ImmaginiDeiGusci
extends RefCounted
## La famiglia Guscio e nube (R-COS-1300): la nebulosa planetaria (R-COS-1303), la nube molecolare, l'alone di
## materia oscura e le bolle di Fermi (R-COS-1327); del Sistema Solare (sessione 9b-11) la nube di Oort e l'eliosfera.

## I due gusci della nebulosa planetaria: fuori il rosso dell'idrogeno e dell'azoto, dentro il verde azzurro
## dell'ossigeno (F-COS-1356, F-COS-1357).
const GUSCIO_FUORI := [Color("#4a1a2a"), Color("#6e2638"), Color("#94344a"), Color("#bc4a5e"),
	Color("#d8707e"), Color("#efa0a8")]
const GUSCIO_DENTRO := [Color("#174a4a"), Color("#226a66"), Color("#2f8c84"), Color("#43b0a4"),
	Color("#5fd0c4"), Color("#9ae8de")]
const C_BOLLE := Color("#ff8f6b")
## La polvere e il gas freddo della nube molecolare: scuri e appena caldi, come le nubi che nascondono le stelle.
const C_POLVERE := Color("#4a3c44")
## Il guscio dell'alone di materia oscura: quasi il colore della lastra, perche non si vede; dentro, piu scuro.
const ALONE_OSCURO := [Color("#1a233c"), Color("#1f2945"), Color("#24304f"), Color("#2a375a"),
	Color("#313f66"), Color("#3a4a75")]
const ALONE_OSCURO_DENTRO := [Color("#070a14"), Color("#090d19"), Color("#0b1120"), Color("#0e1526"),
	Color("#11192d"), Color("#141c31")]


## Una nebulosa planetaria: la nana bianca calda al centro e due gusci di gas attorno, con lo spicchio tolto che
## guarda la camera, come la stella in sezione (R-COS-776). Nel giro le facce dei gusci girano e lo spicchio resta
## davanti.
static func nebulosa(angolo: float) -> Node3D:
	var radice := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 0.32, ImmaginiDeiCorpi.TAVOLOZZE["nana_bianca"], 1, 2, 0.04)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 2.2, GUSCIO_FUORI, 2, 9, 0.07, true, angolo)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 1.5, GUSCIO_DENTRO, 2, 4, 0.08, true, angolo)
	var tutto := MeshInstance3D.new()
	tutto.mesh = PezziDelleImmagini.chiudi(st)
	radice.add_child(tutto)
	return radice


## La nube molecolare: grumi scuri di gas e polvere lungo un filamento, come le nubi che nascondono le stelle in luce
## visibile (F-COS-1361); nel grumo piu denso nascono stelle nuove, azzurre, con il rosa dell'idrogeno acceso.
static func nube_molecolare(angolo: float) -> Node3D:
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.rotation.y = angolo
	radice.add_child(gira)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var caso := RandomNumberGenerator.new()
	caso.seed = 1183
	var grumi := 9
	var piu_denso := Vector3.ZERO
	for i in grumi:
		var t := float(i) / (grumi - 1)
		var centro := Vector3(lerpf(-1.75, 1.75, t), 0.45 * sin(t * PI * 1.4) - 0.2, 0.45 * cos(t * 2.6) - 0.1)
		var r := (0.42 + 0.38 * sin(t * PI)) * caso.randf_range(0.85, 1.1)
		var assi := Vector3(caso.randf_range(1.1, 1.4), caso.randf_range(0.7, 0.9), caso.randf_range(0.8, 1.0))
		PezziDelleImmagini.sfera(st, centro, r, PezziDelleImmagini.toni(C_POLVERE), 1, 30 + i, 0.14, false, 0.0, assi)
		if i == 4:
			piu_denso = centro
	var nube := MeshInstance3D.new()
	nube.mesh = PezziDelleImmagini.chiudi(st)
	gira.add_child(nube)
	var stelle := []
	for i in 7:
		var p := piu_denso + Vector3(caso.randfn(0.3, 0.3), caso.randfn(0.5, 0.15), caso.randfn(0.35, 0.3))
		stelle.append([p, caso.randf_range(0.06, 0.1), ImmaginiDelleGalassie.C_STELLE_GIOVANI.lightened(0.2)])
	for i in 2:
		stelle.append([piu_denso + Vector3(0.5 - 0.3 * i, 0.45, 0.45 + 0.2 * i), 0.12, ImmaginiDelleGalassie.C_NUBI_ROSA])
	PezziDelleImmagini.metti_le_stelle(gira, stelle)
	return radice


## L'alone di materia oscura: non si vede, e il disegno lo dice con un guscio a facce quasi del colore della lastra,
## aperto davanti come la stella in sezione (R-COS-776), con dentro la galassia: piccola quanto lo e davvero, perche il
## raggio dell'alone e circa 18 volte quello del disco (F-COS-1428). L'interno del guscio e piu scuro, cosi l'apertura
## si legge e la galassia si vede (scelta di design). Licenza: l'alone non e un guscio vuoto; il gioco lo apre per
## mostrare la galassia dentro.
static func alone_oscuro(angolo: float) -> Node3D:
	var m := FormeDelleVoci.MISURE_DELLA_GALASSIA
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.rotation.y = angolo
	radice.add_child(gira)
	var raggio := ImmaginiDelleGalassie.RAGGIO_DEL_DISCO
	ImmaginiDelleGalassie.galassia_piccola(gira, raggio * float(m["raggio_del_disco"]) / float(m["raggio_dell_alone_oscuro"]), false)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, raggio, ALONE_OSCURO, 2, 56, 0.04, true, angolo)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, raggio * 0.97, ALONE_OSCURO_DENTRO, 2, 56, 0.04, true, angolo)
	PezziDelleImmagini.aggiungi(radice, st)
	return radice


## Le bolle di Fermi: la galassia quasi di taglio, come la fascia dello sfondo, e due bolle sopra e sotto il centro,
## alte quanto dicono i dati rispetto al disco (F-COS-151). Licenza: sono raggi gamma, che l'occhio non vede, e il
## gioco le disegna del colore delle bolle dello sfondo (R-COS-1310).
static func bolle_di_fermi(angolo: float) -> Node3D:
	var m := FormeDelleVoci.MISURE_DELLA_GALASSIA
	var radice := Node3D.new()
	# Quasi di taglio, come la fascia dello sfondo: l'asse della galassia si piega verso la camera finche il disco la
	# vede appena 6 gradi da sopra.
	var verso_la_camera := Vector3(sin(deg_to_rad(45.0)) * cos(deg_to_rad(32.0)), sin(deg_to_rad(32.0)),
		cos(deg_to_rad(45.0)) * cos(deg_to_rad(32.0)))
	var asse := (Vector3.UP - verso_la_camera * (Vector3.UP.dot(verso_la_camera) - sin(deg_to_rad(6.0)))).normalized()
	radice.basis = Basis(Vector3.UP.cross(asse).normalized(), Vector3.UP.angle_to(asse))
	var gira := Node3D.new()
	gira.rotation.y = angolo
	radice.add_child(gira)
	var raggio := ImmaginiDelleGalassie.RAGGIO_DEL_DISCO * 0.95
	ImmaginiDelleGalassie.galassia_piccola(gira, raggio, false)
	var alte := raggio * float(m["altezza_delle_bolle"]) / float(m["raggio_del_disco"])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for verso in [1.0, -1.0]:
		PezziDelleImmagini.sfera(st, Vector3(0, verso * alte * 0.5, 0), alte * 0.5, PezziDelleImmagini.toni(C_BOLLE), 2, 77 if verso > 0 else 78, 0.05,
			false, 0.0, Vector3(0.78, 1.0, 0.78))
	var bolle := MeshInstance3D.new()
	bolle.mesh = PezziDelleImmagini.chiudi(st)
	gira.add_child(bolle)
	return radice


## Le comete della nube di Oort: nuclei di ghiaccio, appena azzurri.
const C_COMETE_DI_OORT := Color("#cfe0f0")
## L'eliopausa e lo shock di terminazione: il gas del vento del Sole non si vede, e il gioco li fa di due toni di blu,
## piu scuri dentro, come l'alone di materia oscura. Licenza.
const C_ELIOPAUSA := Color("#4f6cae")
const C_SHOCK := Color("#7c72c0")


## La nube di Oort, nei modelli (R-COS-1372): un guscio spesso di comete attorno a tutto il sistema, aperto davanti come la stella in
## sezione (R-COS-776), con il Sole al centro. La parte esterna e tonda; la interna, piu fitta e schiacciata verso il
## piano dei pianeti. In scala, come l'alone di materia oscura (scelta di design per il guscio aperto, R-COS-1327): i pianeti
## e la fascia di Kuiper, a 50 unita astronomiche, starebbero dentro un punto. Nel giro girano le comete, e l'apertura
## resta davanti. Licenza: nessuno l'ha mai vista; il Sole e disegnato molto piu grande del vero, e le comete sono qualche
## centinaio al posto di centinaia di miliardi.
static func nube_di_oort(angolo: float) -> Node3D:
	var m := FormeDelleVoci.MISURE_DEL_SISTEMA_SOLARE
	var radice := Node3D.new()
	var nube: Array = m["nube_di_oort"]
	var scala := 2.2 / float(nube[1])
	var dentro := float(nube[0]) * scala
	var interna := float(m["nube_interna"]) * scala
	var caso := RandomNumberGenerator.new()
	caso.seed = 1331
	var comete := []
	for i in 1500:
		var p: Vector3
		if i < 450:
			# La parte interna, schiacciata: le comete stanno piu vicine al piano dei pianeti.
			p = PezziDelleImmagini.direzione(caso) * lerpf(dentro, interna, pow(caso.randf(), 0.8))
			p.y *= 0.45
		else:
			p = PezziDelleImmagini.direzione(caso) * lerpf(interna, 2.2, pow(caso.randf(), 0.6))
		p = p.rotated(Vector3.UP, angolo)
		if p.x > 0.0 and p.z > 0.0:
			continue
		comete.append([p, 0.016 if i < 450 else 0.02, C_COMETE_DI_OORT if caso.randf() < 0.7 else C_COMETE_DI_OORT.darkened(0.3)])
	PezziDelleImmagini.metti_le_stelle(radice, comete)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 0.05, Stella.COLORI_DELLA_STELLA, 1, 5, 0.0)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 2.25, ALONE_OSCURO, 2, 57, 0.03, true, angolo)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 2.25 * 0.97, ALONE_OSCURO_DENTRO, 2, 57, 0.03, true, angolo)
	PezziDelleImmagini.aggiungi(radice, st)
	return radice


## L'eliosfera (R-COS-1372): la bolla che il vento del Sole gonfia attorno al sistema, con lo shock di terminazione dentro e
## l'eliopausa fuori, aperte davanti come la stella in sezione. Il naso guarda a sinistra, dove il Sole va, alle distanze
## dove le hanno passate le due Voyager, che stanno appena fuori; la coda va a destra oltre il bordo del riquadro, perche
## quanto sia lunga non si sa. Dentro, il Sole e le orbite dei quattro giganti, in scala. Nel giro la bolla gira attorno al
## Sole e l'apertura resta davanti. Licenza: il gas e trasparente e non si vede; la forma della coda e quella di una
## cometa corta, una delle forme dei modelli, che non concordano.
static func eliosfera(angolo: float) -> Node3D:
	var m := FormeDelleVoci.MISURE_DEL_SISTEMA_SOLARE
	var radice := Node3D.new()
	var naso := float(m["eliopausa"])
	var scala := 0.95 / naso
	var sole := PezziDelleImmagini.sullo_schermo(0.15, 0.0, 0.0)
	# La coda va verso destra sullo schermo, nel piano dei pianeti; nel giro gira attorno al Sole.
	var coda := Vector3(PezziDelleImmagini.sullo_schermo(1.0, 0.0, 0.0).x, 0.0, PezziDelleImmagini.sullo_schermo(1.0, 0.0, 0.0).z).normalized()
	coda = coda.rotated(Vector3.UP, angolo)
	var base := Basis(coda, Vector3.UP, coda.cross(Vector3.UP)).orthonormalized()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Ogni bolla e un ellissoide con il Sole spostato verso il naso: [semiasse lungo la coda, semiasse di lato, spostamento].
	var shock := float(m["shock_di_terminazione"])
	for bolla in [[naso * 1.9, naso * 1.35, naso * 0.9, C_ELIOPAUSA, 81], [shock * 1.6, shock * 1.2, shock * 0.6, C_SHOCK, 82]]:
		for strato in [[1.0, 0.0], [0.97, 0.55]]:
			var colori: Array = PezziDelleImmagini.toni((bolla[3] as Color).darkened(float(strato[1])))
			var assi: Vector3 = Vector3(bolla[0], bolla[1], bolla[1]) * scala * float(strato[0])
			for f in PezziDelleImmagini.facce_della_sfera(1.0, 3, bolla[4], 0.015, 0.0, assi):
				var centro: Vector3 = sole + base * (f[3] + Vector3(bolla[2] * scala, 0, 0))
				if centro.x > sole.x and centro.z > sole.z:
					continue
				st.set_color(PezziDelleImmagini.colore_della_faccia(base * f[4], colori))
				for v in [f[0], f[1], f[2]]:
					st.add_vertex(sole + base * (v + Vector3(bolla[2] * scala, 0, 0)))
	PezziDelleImmagini.sfera(st, sole, 0.07, Stella.COLORI_DELLA_STELLA, 1, 5, 0.0)
	var orbite := SurfaceTool.new()
	orbite.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in ["Giove", "Saturno", "Urano", "Nettuno"]:
		ImmaginiDeiCorpi.cerchio(orbite, float(m["orbite"][p]) * scala)
	var o := PezziDelleImmagini.aggiungi(radice, orbite)
	o.position = sole
	PezziDelleImmagini.aggiungi(radice, st)
	# Le due Voyager, appena fuori dall'eliopausa dalla parte del naso: la prima sopra il piano dei pianeti, la seconda sotto.
	var voyager := []
	for v in [[35.0, 1.4], [-32.0, 1.2]]:
		var d := (-coda).rotated(base.z, deg_to_rad(v[0]))
		voyager.append([sole + d * naso * v[1] * scala, 0.035, Color.WHITE])
	PezziDelleImmagini.metti_le_stelle(radice, voyager)
	return radice


## I colori della mappa del fondo cosmico, dal piu freddo al piu caldo: la scala dei falsi colori delle mappe di Planck,
## dal blu al rosso passando per il bianco crema. Licenza: le differenze sono di una parte su centomila, e il gioco le
## disegna con i falsi colori, come le mappe dei telescopi.
## Quanto sono fitte le macchie del fondo: una macchia e larga circa 10 gradi, molto piu del vero (0,6 gradi, la misura
## "macchie_del_fondo"), perche nel riquadro si vedano. Licenza.
const ONDE_DEL_FONDO := 18.0
const FALSI_COLORI_DEL_FONDO := [Color("#1d2f8f"), Color("#3f73c9"), Color("#8fc0e8"), Color("#f4ecd2"),
	Color("#f2b45a"), Color("#e0602e"), Color("#b02a1e")]


## La luce piu antica (R-COS-097): la sfera da cui parte il fondo cosmico, vista da fuori, con le macchie calde e fredde
## nei falsi colori delle mappe di Planck, aperta davanti come la stella in sezione (R-COS-776): dentro, al centro, la
## Galassia, perche la luce arriva a noi da ogni direzione (F-COS-1341). Le macchie hanno la misura di
## "macchie_del_fondo", in gradi, come il primo picco dei dati. Licenza: la sfera non ha un bordo vero, ognuno la vede
## attorno a se, e le macchie sono molto piu grandi del vero perche si vedano. Nel giro girano le facce e l'apertura
## resta davanti.
static func luce_piu_antica(angolo: float, forma: Dictionary = {}) -> Node3D:
	if forma.get("fondo", "sfera") == "mappa":
		return _mappa_del_fondo()
	var radice := Node3D.new()
	var raggio := 2.15
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Le macchie: una somma di onde sulla sfera con le direzioni fisse, cosi l'immagine e sempre la stessa. La lunghezza
	# delle onde da la misura delle macchie.
	var caso := RandomNumberGenerator.new()
	caso.seed = 97
	var onde := []
	var k := ONDE_DEL_FONDO
	for i in 24:
		onde.append([PezziDelleImmagini.direzione(caso), k * caso.randf_range(0.7, 1.3), caso.randf_range(0.0, TAU)])
	for f in PezziDelleImmagini.facce_della_sfera(raggio, 4, 97, 0.0, angolo):
		if f[3].x > 0.0 and f[3].z > 0.0:
			continue
		var d: Vector3 = (f[3] as Vector3).normalized().rotated(Vector3.UP, -angolo)
		var somma := 0.0
		for o in onde:
			somma += sin((o[0] as Vector3).dot(d) * float(o[1]) + float(o[2]))
		var t := clampf(0.5 + somma / 9.0, 0.0, 0.999)
		var c: Color = FALSI_COLORI_DEL_FONDO[int(t * FALSI_COLORI_DEL_FONDO.size())]
		# La luce finta appena, perche la sfera si legga tonda senza cambiare i colori della mappa.
		var luce := clampf((f[4] as Vector3).dot(PezziDelleImmagini.LUCE.normalized()) * 0.5 + 0.5, 0.0, 1.0)
		st.set_color(c.darkened(0.3 * (1.0 - luce)))
		for v in [f[0], f[1], f[2]]:
			st.add_vertex(v)
	# Dentro, il buio, con la Galassia al centro: un puntino chiaro.
	PezziDelleImmagini.sfera(st, Vector3.ZERO, raggio * 0.98, PezziDelleImmagini.toni(Color("#0b1120")), 2, 98, 0.0,
		true, angolo)
	PezziDelleImmagini.aggiungi(radice, st)
	PezziDelleImmagini.metti_le_stelle(radice, [[Vector3.ZERO, 0.09, ImmaginiDelleGalassie.C_BIANCO_DELLA_GALASSIA]])
	return radice


## La bolla che si svuota (R-COS-099): un vuoto della ragnatela, una bolla quasi tonda fatta delle galassie delle sue
## pareti, piu fitte dove le pareti si incontrano nei filamenti, aperta davanti come la stella in sezione: dentro quasi
## niente, poche galassie rade. I colori sono quelli della mappa (R-COS-1388). Nel giro girano le galassie e
## l'apertura resta davanti.
static func bolla_che_si_svuota(angolo: float) -> Node3D:
	var radice := Node3D.new()
	var raggio := 2.0
	var caso := RandomNumberGenerator.new()
	caso.seed = 99
	var stelle := []
	var aperta := func(p: Vector3) -> bool:
		var q := p.rotated(Vector3.UP, angolo)
		return q.x > 0.0 and q.z > 0.0 and q.y > -raggio * 0.4
	# Le pareti: galassie sulla superficie, appena stirata.
	for i in 520:
		var p := PezziDelleImmagini.direzione(caso) * raggio * caso.randf_range(0.93, 1.03) * Vector3(1.0, 0.86, 1.0)
		if aperta.call(p):
			continue
		stelle.append([p.rotated(Vector3.UP, angolo), caso.randf_range(0.03, 0.05),
			ImmaginiDelleReti.C_GALASSIE_DEI_FILI.darkened(caso.randf_range(0.15, 0.45))])
	# I filamenti dove le pareti si incontrano: tre cerchi grandi, piu fitti e piu chiari.
	for asse in [Vector3(1, 0.2, 0.1), Vector3(-0.2, 1, 0.4), Vector3(0.3, -0.4, 1)]:
		var b := Basis(Vector3.UP.cross(asse.normalized()).normalized(), Vector3.UP.angle_to(asse.normalized()))
		for i in 110:
			var t := caso.randf_range(0.0, TAU)
			var p := b * Vector3(cos(t), caso.randfn(0.0, 0.03), sin(t)) * raggio * Vector3(1.0, 0.86, 1.0)
			if aperta.call(p):
				continue
			stelle.append([p.rotated(Vector3.UP, angolo), caso.randf_range(0.04, 0.065), ImmaginiDelleReti.C_GALASSIE_DEI_FILI])
	# Dentro, poche galassie rade.
	for i in 9:
		stelle.append([PezziDelleImmagini.direzione(caso) * raggio * caso.randf_range(0.1, 0.7), 0.04,
			ImmaginiDelleReti.C_GALASSIE_DEI_FILI.darkened(0.3)])
	PezziDelleImmagini.metti_le_stelle(radice, stelle)
	return radice



## Le macchie del fondo in una direzione del cielo: una somma di onde con le direzioni fisse, da 0 (freddo) a 1 (caldo).
static func _caldo_del_fondo(d: Vector3) -> float:
	var caso := RandomNumberGenerator.new()
	caso.seed = 97
	var k := ONDE_DEL_FONDO
	var somma := 0.0
	for i in 24:
		var o := PezziDelleImmagini.direzione(caso)
		somma += sin(o.dot(d) * k * caso.randf_range(0.7, 1.3) + caso.randf_range(0.0, TAU))
	return clampf(0.5 + somma / 9.0, 0.0, 0.999)


## La luce piu antica come la mappa di tutto il cielo delle immagini di Planck: un ovale due volte piu largo che alto, di
## faccia, dove ogni punto e una direzione del cielo (la proiezione di Mollweide), con le stesse macchie della sfera.
static func _mappa_del_fondo() -> Node3D:
	var radice := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var largo := 2.2
	var alto := 1.1
	var passi_x := 72
	var passi_y := 36
	for i in passi_x:
		for j in passi_y:
			var x1 := -1.0 + 2.0 * i / passi_x
			var x2 := -1.0 + 2.0 * (i + 1) / passi_x
			var y1 := -1.0 + 2.0 * j / passi_y
			var y2 := -1.0 + 2.0 * (j + 1) / passi_y
			var xm := (x1 + x2) * 0.5
			var ym := (y1 + y2) * 0.5
			if xm * xm + ym * ym > 1.0:
				continue
			# La direzione del cielo del punto, con la proiezione di Mollweide all'indietro.
			var teta := asin(ym)
			var lat := asin((2.0 * teta + sin(2.0 * teta)) / PI)
			var lon := PI * xm / maxf(cos(teta), 0.001)
			var d := Vector3(cos(lat) * cos(lon), sin(lat), cos(lat) * sin(lon))
			var c: Color = FALSI_COLORI_DEL_FONDO[int(_caldo_del_fondo(d) * FALSI_COLORI_DEL_FONDO.size())]
			st.set_color(c)
			var p := func(x: float, y: float) -> Vector3:
				var r := sqrt(x * x + y * y)
				var s := 1.0 if r <= 1.0 else 1.0 / r
				return PezziDelleImmagini.sullo_schermo(x * s * largo, y * s * alto, 0.0)
			for v in [p.call(x1, y1), p.call(x2, y1), p.call(x2, y2), p.call(x1, y1), p.call(x2, y2), p.call(x1, y2)]:
				st.add_vertex(v)
	PezziDelleImmagini.aggiungi(radice, st)
	return radice


## Le voci di Destini stellari dei capitoli 1-3 nella famiglia Guscio e nube (sessione voci-destini-1-3, R-COS-1433 e
## R-COS-1436): il
## resto di supernova, la nova, la supernova di tipo Ia, la kilonova, la supernova magnetorotazionale e il grumo di gas in
## caduta. Le esplosioni sono disegnate come finiscono le loro scene a schermo (la nova sul compagno, R-COS-939; la Ia,
## la kilonova e la magnetorotazionale nel banco e nel riepilogo, R-COS-948, R-COS-949, R-COS-954), con gli stessi colori;
## il grumo come l'evento (R-COS-801).

## Il bordo sottile del resto, come lo vedono i raggi X (Tycho, SN 1006), e i grumi dei detriti: gli stessi colori del
## resto della Ia nel banco (esplosione_del_banco.gd).
const C_BORDO_DEL_RESTO := Color("#8fd0ff")
const C_GRUMI_DEL_RESTO := Color("#ffcf8a")
## Il guscio della nova, rosso dell'idrogeno (compagno_a_schermo.gd, C_GUSCIO, una Deduzione).
const C_GUSCIO_DELLA_NOVA := Color("#ff6f86")
## La nana bianca della nova, caldissima, e il suo disco dal centro al bordo (compagno_a_schermo.gd).
const C_NANA_DELLA_NOVA := Color("#e4ecff")
const C_DISCO_DELLA_NOVA := [Color("#cfe0ff"), Color("#ffe7a8"), Color("#ff9a5a"), Color("#c8553a")]
## La kilonova: la parte blu verso i poli, la rossa nel piano dell'orbita, che si fa cupa (esplosione_del_banco.gd).
const C_KILONOVA_BLU := Color("#7fb6ff")
const C_KILONOVA_ROSSA := Color("#d2453a")
const C_KILONOVA_CUPA := Color("#5a1620")
## La Supernova magnetorotazionale: i getti e la materia che si allarga (esplosione_del_banco.gd).
const C_GETTO := Color("#d6ecff")
const C_MATERIA := Color("#ffc887")


## I grumi di un guscio: [posto, misura, colore] per metti_le_stelle, su un ellissoide di semiassi "assi", con lo spessore
## "spessore" (parte del raggio, verso dentro), raccolti in "nodi" mucchi, come i grumi dei detriti veri. Quelli dello
## spicchio che guarda la camera non ci sono, come nella stella in sezione (R-COS-776); "angolo" li fa girare nel giro.
static func _grumi_del_guscio(caso: RandomNumberGenerator, quanti: int, nodi: int, assi: Vector3, spessore: float,
		misura: Vector2, colori: Array, angolo: float) -> Array:
	var centri := []
	for n in nodi:
		centri.append(PezziDelleImmagini.direzione(caso))
	var grumi := []
	for i in quanti:
		var d: Vector3 = (centri[i % nodi] + PezziDelleImmagini.direzione(caso) * caso.randf_range(0.05, 0.4)).normalized()
		var p := (d * assi * caso.randf_range(1.0 - spessore, 1.0)).rotated(Vector3.UP, angolo)
		var colore: Color = colori[caso.randi() % colori.size()]
		var misura_del_grumo := caso.randf_range(misura.x, misura.y)
		# I numeri a caso si prendono sempre, anche per i grumi tolti: cosi ogni grumo tiene il suo posto nel giro.
		if p.x > 0.0 and p.z > 0.0:
			continue
		grumi.append([p, misura_del_grumo, colore])
	return grumi


## Il resto di una supernova di una stella massiccia, come Cassiopea A: un guscio aperto davanti di grumi dei detriti,
## dei colori degli elementi della stella in sezione (stella.gd), l'ossigeno e il silicio, e piu fuori il ferro,
## dentro il bordo sottile dell'onda d'urto, azzurro come nel banco; al centro la stella di neutroni. Con "resto"
## "filamenti", come la Nebulosa del Granchio: la nebbia bianca del vento della pulsar, chiusa in una rete di filamenti
## rossi e arancio; la pulsar sta al centro, dentro la nebbia.
static func resto_di_supernova(angolo: float, forma: Dictionary) -> Node3D:
	var radice := Node3D.new()
	var caso := RandomNumberGenerator.new()
	caso.seed = 28
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grumi := []
	if forma.get("resto", "grumi") == "filamenti":
		var assi := Vector3(1.0, 0.72, 0.72) * 2.1
		# La nebbia di sincrotrone, bianca nelle immagini di Hubble: chiusa, a toni vicini, perche sembri luce e non roccia.
		var nebbia := Color("#dfe6f5").lerp(Stile.C_PANNELLO, 0.3)
		PezziDelleImmagini.sfera(st, Vector3.ZERO, 1.0, [nebbia.darkened(0.3), nebbia.darkened(0.22), nebbia.darkened(0.14),
			nebbia.darkened(0.07), nebbia, nebbia.lightened(0.08)], 2, 281, 0.06, false, angolo, assi * 0.92)
		# I filamenti: fili che camminano sul guscio, ognuno di un rosso o di un arancio, anche davanti alla nebbia.
		var rossi := [Color("#e0503c"), Color("#ff7a4a"), Color("#ffae6a"), Color("#c83c3c")]
		for k in 70:
			var d := PezziDelleImmagini.direzione(caso)
			var passo := PezziDelleImmagini.direzione(caso).cross(d).normalized()
			var colore: Color = rossi[k % rossi.size()]
			var filo := []
			for i in 9:
				filo.append((d * assi).rotated(Vector3.UP, angolo))
				d = (d + passo * 0.13 + PezziDelleImmagini.direzione(caso) * 0.05).normalized()
			if filo.size() > 1:
				PezziDelleImmagini.linea(st, filo, 0.05, colore)
		PezziDelleImmagini.sfera(st, Vector3.ZERO, 0.11, ImmaginiDeiCorpi.TAVOLOZZE["stella_di_neutroni"], 1, 2, 0.04)
	else:
		# I grumi dell'ossigeno e del silicio, e piu fuori quelli del ferro, come in Cassiopea A, dove il ferro sta oltre il
		# silicio: gli strati della stella si sono rovesciati.
		var elementi := [Stella.COLORI_DEGLI_ELEMENTI["ossigeno"], Stella.COLORI_DEGLI_ELEMENTI["silicio"]]
		grumi = _grumi_del_guscio(caso, 440, 30, Vector3.ONE * 1.65, 0.25, Vector2(0.045, 0.085), elementi, angolo)
		grumi += _grumi_del_guscio(caso, 160, 10, Vector3.ONE * 1.95, 0.08, Vector2(0.045, 0.08),
			[Stella.COLORI_DEGLI_ELEMENTI["ferro"]], angolo)
		grumi += _grumi_del_guscio(caso, 900, 90, Vector3.ONE * 2.15, 0.03, Vector2(0.022, 0.035), [C_BORDO_DEL_RESTO], angolo)
		PezziDelleImmagini.sfera(st, Vector3.ZERO, 0.1, ImmaginiDeiCorpi.TAVOLOZZE["stella_di_neutroni"], 1, 2, 0.04)
	PezziDelleImmagini.aggiungi(radice, st)
	PezziDelleImmagini.metti_le_stelle(radice, grumi)
	return radice


## La nova, come finisce sul compagno (R-COS-938, R-COS-939): il guscio ellittico di grumi rossi che si allarga, aperto
## davanti, e al centro la coppia, la nana bianca con il suo disco e la stella che le da il gas, con il filo tra le due.
## Licenza: la coppia e grande come la Terra e la Luna, e il guscio, dopo anni, migliaia di volte piu largo; il gioco
## la ingrandisce perche si veda.
static func nova(angolo: float) -> Node3D:
	var radice := Node3D.new()
	var caso := RandomNumberGenerator.new()
	caso.seed = 42
	var grumi := _grumi_del_guscio(caso, 700, 60, Vector3(2.2, 1.6, 1.6), 0.1, Vector2(0.035, 0.07),
		[C_GUSCIO_DELLA_NOVA, C_GUSCIO_DELLA_NOVA.darkened(0.2), C_GUSCIO_DELLA_NOVA.lightened(0.15)], angolo)
	PezziDelleImmagini.metti_le_stelle(radice, grumi)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nana := Vector3(0.45, 0.0, 0.0).rotated(Vector3.UP, angolo)
	var stella := Vector3(-0.55, 0.0, 0.0).rotated(Vector3.UP, angolo)
	PezziDelleImmagini.sfera(st, nana, 0.09, PezziDelleImmagini.toni(C_NANA_DELLA_NOVA), 1, 3, 0.0)
	PezziDelleImmagini.sfera(st, stella, 0.34, Stella.COLORI_DELLA_STELLA, 2, 5, 0.03)
	# Il disco attorno alla nana bianca, piatto nel piano dell'orbita: dal bianco azzurro dentro al rosso fuori.
	var bordi := [0.12, 0.18, 0.24, 0.3, 0.36]
	for f in 4:
		st.set_color(C_DISCO_DELLA_NOVA[f])
		for s in 24:
			var a := TAU * s / 24.0
			var b := TAU * (s + 1) / 24.0
			var da := Vector3(cos(a), 0, sin(a))
			var db := Vector3(cos(b), 0, sin(b))
			for v in [da * bordi[f], da * bordi[f + 1], db * bordi[f + 1], da * bordi[f], db * bordi[f + 1], db * bordi[f]]:
				st.add_vertex(nana + v)
	# Il filo di gas dalla stella al bordo del disco, che curva con il moto dell'orbita.
	var partenza := stella + stella.direction_to(nana) * 0.34
	var arrivo := nana + Vector3(0, 0, 0.36).rotated(Vector3.UP, angolo)
	var filo := []
	for i in 13:
		var t := i / 12.0
		filo.append(partenza.lerp(arrivo, t) + Vector3(0, 0, 0.15 * sin(PI * t)).rotated(Vector3.UP, angolo))
	PezziDelleImmagini.linea(st, filo, 0.05, Stella.COLORI_DELLA_STELLA[3])
	PezziDelleImmagini.aggiungi(radice, st)
	return radice


## La supernova di tipo Ia, come finisce nel banco (R-COS-948): il resto, un guscio quasi tondo con il bordo sottile
## azzurro e dentro i grumi dei detriti, come Tycho ai raggi X, aperto davanti; al centro niente, perche la nana bianca
## esplode tutta.
static func supernova_ia(angolo: float) -> Node3D:
	var radice := Node3D.new()
	var caso := RandomNumberGenerator.new()
	caso.seed = 43
	var grumi := _grumi_del_guscio(caso, 1300, 140, Vector3.ONE * 2.2, 0.025, Vector2(0.022, 0.036),
		[C_BORDO_DEL_RESTO, C_BORDO_DEL_RESTO.lightened(0.2)], angolo)
	grumi += _grumi_del_guscio(caso, 520, 36, Vector3.ONE * 1.95, 0.3, Vector2(0.045, 0.09),
		[C_GRUMI_DEL_RESTO, C_GRUMI_DEL_RESTO.darkened(0.2), Color("#ffe6b0")], angolo)
	PezziDelleImmagini.metti_le_stelle(radice, grumi)
	return radice


## La kilonova (R-COS-949): due lobi azzurri verso i poli e un anello rosso schiacciato nel piano dell'orbita, piu cupo
## fuori, aperto davanti; al centro cio che resta della fusione, un punto azzurro. L'asse e un po' storto, come nelle
## scene. Licenza della sua regola: la forma a lobi e anello e quella del modello di riferimento.
static func kilonova(angolo: float) -> Node3D:
	var radice := Node3D.new()
	var storto := Node3D.new()
	storto.rotation = Vector3(0.0, 0.0, deg_to_rad(-12.0))
	radice.add_child(storto)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# L'anello: una ciambella schiacciata a facce, rossa dentro e cupa fuori.
	_ciambella(st, 1.45, 0.62, 0.3, [C_KILONOVA_ROSSA, C_KILONOVA_CUPA], angolo)
	for verso in [1.0, -1.0]:
		PezziDelleImmagini.sfera(st, Vector3(0, verso * 1.05, 0), 1.0, PezziDelleImmagini.toni(C_KILONOVA_BLU), 2,
			443 if verso > 0 else 444, 0.06, false, angolo, Vector3(0.62, 0.95, 0.62))
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 0.12, ImmaginiDeiCorpi.TAVOLOZZE["stella_di_neutroni"], 1, 2, 0.03)
	PezziDelleImmagini.aggiungi(storto, st)
	return radice


## Una ciambella a facce piatte nel piano orizzontale: il raggio dal centro al tubo, la larghezza e l'altezza del tubo.
## Il tubo e piu chiaro dentro (il primo colore) e piu cupo fuori (il secondo); "angolo" fa girare le facce nel giro.
static func _ciambella(st: SurfaceTool, raggio: float, largo: float, alto: float, colori: Array, angolo: float) -> void:
	var giri := 40
	var lati := 12
	var caso := RandomNumberGenerator.new()
	caso.seed = 445
	var scarti := []
	for i in giri * lati:
		scarti.append(caso.randf_range(0.94, 1.06))
	var punto := func(i: int, j: int) -> Vector3:
		var a := TAU * i / giri + angolo
		var b := TAU * j / lati
		var s: float = scarti[(i % giri) * lati + (j % lati)]
		var d := raggio + largo * cos(b) * s
		return Vector3(cos(a) * d, alto * sin(b) * s, sin(a) * d)
	for i in giri:
		var a := TAU * (i + 0.5) / giri + angolo
		var asse := Vector3(cos(a), 0, sin(a)) * raggio
		for j in lati:
			var p: Array = [punto.call(i, j), punto.call(i + 1, j), punto.call(i + 1, j + 1), punto.call(i, j + 1)]
			var mezzo: Vector3 = (p[0] + p[2]) * 0.5
			var fuori := clampf((Vector2(mezzo.x, mezzo.z).length() - (raggio - largo)) / (2.0 * largo), 0.0, 1.0)
			var normale := ((mezzo - asse) / Vector3(largo, alto, largo)).normalized()
			# I toni chiari solo appena piu chiari: con quelli di serie il rosso in piena luce diventerebbe rosa.
			var c := (colori[0] as Color).lerp(colori[1], fuori)
			var toni := [c.darkened(0.62), c.darkened(0.46), c.darkened(0.28), c, c.lightened(0.08), c.lightened(0.16)]
			st.set_color(PezziDelleImmagini.colore_della_faccia(normale, toni))
			for v in [p[0], p[1], p[2], p[0], p[2], p[3]]:
				st.add_vertex(v)


## La Supernova magnetorotazionale, come finisce nel riepilogo (R-COS-954): la materia che si allarga piu lungo l'asse di
## rotazione che di lato, un ellissoide aperto davanti, i due getti stretti bianchi azzurri lungo l'asse, oltre la
## materia, e al centro la magnetar con le linee del suo campo.
static func magnetorotazionale(angolo: float) -> Node3D:
	var radice := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 1.0, PezziDelleImmagini.toni(C_MATERIA), 2, 461, 0.07, true, angolo,
		Vector3(0.95, 1.55, 0.95))
	# Dentro, la stessa materia piu buia, verso il colore della lastra, perche il centro si legga.
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 1.0, PezziDelleImmagini.toni(C_MATERIA.lerp(Stile.C_PANNELLO, 0.6)), 2, 462,
		0.07, true, angolo, Vector3(0.9, 1.48, 0.9))
	for verso in [1.0, -1.0]:
		PezziDelleImmagini.cono(st, Vector3(0, verso * 2.6, 0), Vector3(0, verso * 0.15, 0), 0.2, C_GETTO)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 0.17, ImmaginiDeiCorpi.TAVOLOZZE["stella_di_neutroni"], 1, 2, 0.03)
	PezziDelleImmagini.aggiungi(radice, st)
	var gira := Node3D.new()
	gira.rotation.y = angolo
	radice.add_child(gira)
	ImmaginiDeiCorpi.linee_del_campo(gira, 0.17, Vector3(sin(deg_to_rad(20.0)), cos(deg_to_rad(20.0)), 0.0), [3.0, 5.0, 7.5])
	return radice


## Il Grumo di gas in caduta, come l'evento (R-COS-801): un ammasso di gas a lobi, del colore della nube dell'innesco
## (stella.gd, COLORI_DELLA_NUBE), con una scia che viene dall'alto a sinistra, e cade sulla stella, che si vede in basso
## a destra, in parte fuori dal riquadro. Nel giro i lobi girano su se stessi.
static func grumo_in_caduta(angolo: float) -> Node3D:
	var radice := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# La stella: la parte che si vede guarda la luce finta, e i toni piu chiari la farebbero quasi bianca; il gioco tiene
	# quelli arancioni, come a schermo.
	var arancione := [Stella.COLORI_DELLA_STELLA[0], Stella.COLORI_DELLA_STELLA[1], Stella.COLORI_DELLA_STELLA[2],
		Stella.COLORI_DELLA_STELLA[2], Stella.COLORI_DELLA_STELLA[3], Stella.COLORI_DELLA_STELLA[4]]
	PezziDelleImmagini.sfera(st, PezziDelleImmagini.sullo_schermo(2.1, -2.2, 1.2), 1.7, arancione, 2, 5, 0.03)
	PezziDelleImmagini.aggiungi(radice, st)
	var grumo := Node3D.new()
	grumo.position = PezziDelleImmagini.sullo_schermo(-0.35, 0.45, 0.0)
	grumo.rotation.y = angolo
	radice.add_child(grumo)
	var gs := SurfaceTool.new()
	gs.begin(Mesh.PRIMITIVE_TRIANGLES)
	var caso := RandomNumberGenerator.new()
	caso.seed = 643
	for i in 7:
		var c := PezziDelleImmagini.direzione(caso) * (0.0 if i == 0 else caso.randf_range(0.35, 0.6))
		var r := 0.62 if i == 0 else caso.randf_range(0.32, 0.45)
		PezziDelleImmagini.sfera(gs, c, r, Stella.COLORI_DELLA_NUBE, 1, 60 + i, 0.12)
	PezziDelleImmagini.aggiungi(grumo, gs)
	# La scia: lobi sempre piu piccoli e spenti, su una curva che sale verso l'alto a sinistra.
	var scia := []
	for k in 14:
		var t := float(k + 1) / 14.0
		var p := PezziDelleImmagini.sullo_schermo(-0.35 - 1.5 * t - 0.3 * t * t, 0.45 + 0.9 * t + 0.4 * t * t, 0.0)
		var colore: Color = (Stella.COLORI_DELLA_NUBE[4] as Color).lerp(Stile.C_PANNELLO, 0.25 + 0.6 * t)
		scia.append([p + PezziDelleImmagini.direzione(caso) * 0.08, 0.5 * (1.0 - t) + 0.06, colore])
	PezziDelleImmagini.metti_le_stelle(radice, scia)
	return radice
