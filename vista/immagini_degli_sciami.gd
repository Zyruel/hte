class_name ImmaginiDegliSciami
extends RefCounted
## La famiglia Sciame (R-COS-1300): molte stelle in una forma, le voci della Galassia di R-COS-1326; del Sistema Solare
## (sessione 9b-11) i solidi piu antichi, i granelli chiari dentro un meteorite.

## Due colori delle stelle degli sciami, che le altre famiglie non usano (gli altri stanno in
## immagini_delle_galassie.gd).
const C_GIGANTI_ROSSE := Color("#ff8e62")
const C_TARANTOLA := Color("#ff6f7d")
## Il gas caldo di un ammasso: il viola tenue dei nodi ammasso sulla mappa (R-COS-1388), scurito perche non copra.
const C_GAS_DELL_AMMASSO := Color("#5e4f86")


## Una galassia tonda: "quante" stelle vecchie in un ovale di raggio "raggio" attorno a "centro", fitte al centro (il
## profilo di Plummer), schiacciato quanto dice "schiacciamento_della_tonda" (FormeDelleVoci.MISURE_DELLA_RAGNATELA).
static func ellittica(stelle: Array, caso: RandomNumberGenerator, centro: Vector3, raggio: float, quante: int) -> void:
	var assi := Vector3(1.0, 1.0 - float(FormeDelleVoci.MISURE_DELLA_RAGNATELA["schiacciamento_della_tonda"]), 0.85)
	var misura := clampf(raggio * 0.03, 0.018, 0.06)
	for i in quante:
		var p := _punto_di_plummer(caso, raggio * 0.16, raggio) * assi
		var x := caso.randf()
		var c := C_GIGANTI_ROSSE if x < 0.04 else (ImmaginiDelleGalassie.C_STELLE_VECCHIE if x < 0.55
			else ImmaginiDelleGalassie.C_STELLE_ARANCIO)
		stelle.append([centro + p, misura * (1.8 if x < 0.04 else 1.0), c])


## Le voci fatte di molte stelle (R-COS-1300, famiglia Sciame): ogni stella una pallina a facce del suo colore,
## messa a caso con un caso fisso, cosi l'immagine e sempre la stessa. La forma dello sciame dice dove sta: una palla
## stretta, un grappolo rado, un alone attorno a un disco spento, un disco.
static func sciame(forma: Dictionary) -> Node3D:
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var tipo: String = forma["tipo"]
	var caso := RandomNumberGenerator.new()
	caso.seed = hash(tipo)
	var stelle := []
	match tipo:
		"ammasso_globulare":
			# Una palla di stelle vecchie, fittissima al centro (il profilo di Plummer), gialle e arancio, con
			# qualche gigante rossa piu grande e le stelle azzurre del ramo orizzontale.
			for i in 700:
				var p := _punto_di_plummer(caso, 0.32, 2.15)
				var x := caso.randf()
				if x < 0.04:
					stelle.append([p, 0.12, C_GIGANTI_ROSSE])
				elif x < 0.09:
					stelle.append([p, 0.075, ImmaginiDelleGalassie.C_STELLE_GIOVANI])
				elif x < 0.5:
					stelle.append([p, 0.06, ImmaginiDelleGalassie.C_STELLE_VECCHIE])
				else:
					stelle.append([p, 0.05, ImmaginiDelleGalassie.C_STELLE_ARANCIO])
		"ammasso_aperto":
			# Un grappolo rado di stelle giovani nate insieme: le poche piu massicce, grandi e azzurre, fanno
			# quasi tutta la luce.
			for i in 80:
				var p := Vector3(caso.randfn(0.0, 0.7), caso.randfn(0.0, 0.5), caso.randfn(0.0, 0.7)).limit_length(2.1)
				var x := caso.randf()
				if x < 0.12:
					stelle.append([p, caso.randf_range(0.15, 0.21), ImmaginiDelleGalassie.C_STELLE_GIOVANI])
				elif x < 0.35:
					stelle.append([p, 0.1, ImmaginiDelleGalassie.C_BIANCO_DELLA_GALASSIA.lightened(0.3)])
				elif x < 0.7:
					stelle.append([p, 0.07, ImmaginiDelleGalassie.C_STELLE_VECCHIE])
				else:
					stelle.append([p, 0.055, ImmaginiDelleGalassie.C_STELLE_ARANCIO])
		"popolazione_iii":
			# Poche stelle enormi e caldissime: nei modelli sono massicce e bianco azzurre (Ipotesi, strato 2).
			# Nascono in coppie o in piccoli gruppi (strato 2): qui sei, in tre coppie.
			for coppia in [Vector3(-1.0, 0.35, -0.2), Vector3(0.45, -0.3, 0.5), Vector3(0.9, 0.6, -0.8)]:
				for i in 2:
					var p: Vector3 = coppia + Vector3(caso.randfn(0.0, 0.22), caso.randfn(0.0, 0.18), caso.randfn(0.0, 0.22))
					stelle.append([p, caso.randf_range(0.24, 0.38), ImmaginiDelleGalassie.C_STELLE_CALDISSIME])
		"popolazione_ii":
			# Stelle piccole e vecchie sparse in una sfera larga, attorno al disco spento: l'alone.
			ImmaginiDelleGalassie.galassia_piccola(gira, 0.9, true)
			for i in 320:
				var p := PezziDelleImmagini.direzione(caso) * (0.35 + 1.85 * pow(caso.randf(), 0.75))
				var x := caso.randf()
				var c := C_GIGANTI_ROSSE if x < 0.05 else (ImmaginiDelleGalassie.C_STELLE_GIOVANI if x < 0.09 else
					(ImmaginiDelleGalassie.C_STELLE_VECCHIE if x < 0.5 else ImmaginiDelleGalassie.C_STELLE_ARANCIO))
				stelle.append([p, 0.1 if x < 0.05 else caso.randf_range(0.045, 0.065), c])
		"popolazione_i":
			# Stelle di tutte le eta nel disco sottile: poche grandi e azzurre, molte gialle e arancio piccole.
			for i in 420:
				var p := ImmaginiDelleGalassie.punto_nel_disco(caso, 0.62, 2.15, 0.035)
				var x := caso.randf()
				if x < 0.08:
					stelle.append([p, caso.randf_range(0.08, 0.11), ImmaginiDelleGalassie.C_STELLE_GIOVANI])
				elif x < 0.25:
					stelle.append([p, 0.065, ImmaginiDelleGalassie.C_BIANCO_DELLA_GALASSIA])
				elif x < 0.6:
					stelle.append([p, 0.055, ImmaginiDelleGalassie.C_STELLE_VECCHIE])
				else:
					stelle.append([p, 0.045, ImmaginiDelleGalassie.C_STELLE_ARANCIO])
		"prime_galassie":
			# Poche galassie piccole e compatte, di stelle giovani, alcune vicine che si fondono, del colore delle
			# loro stelle, azzurro (F-COS-1455; scelta di design: com'erano davvero, non rosse come arrivano qui).
			var c := ImmaginiDelleGalassie.C_STELLE_GIOVANI
			var centri := [Vector3(-1.2, 0.5, -0.4), Vector3(0.35, -0.15, 0.3), Vector3(0.75, 0.05, 0.55),
				Vector3(1.3, 0.9, -0.9), Vector3(-0.5, -1.0, 0.8)]
			# Compatte e allungate: la piu lontana e lunga circa quattro volte la sua larghezza (strato 2).
			for g in centri.size():
				var largo := 0.26 if g in [1, 2] else 0.2
				var verso := Basis(Vector3.UP, caso.randf_range(0.0, PI)) * Basis(Vector3.FORWARD, caso.randf_range(-0.6, 0.6))
				for i in 34:
					var p: Vector3 = centri[g] + verso * Vector3(caso.randfn(0.0, largo), caso.randfn(0.0, largo * 0.3),
						caso.randfn(0.0, largo * 0.3))
					stelle.append([p, caso.randf_range(0.06, 0.09), c if caso.randf() < 0.8 else c.lightened(0.35)])
		"alone_stellare":
			# Un disco spento al centro, molte stelle vecchie rade attorno e le scie delle galassie inghiottite:
			# quasi tutto l'alone sta in strutture che si riconoscono (F-COS-284).
			ImmaginiDelleGalassie.galassia_piccola(gira, 0.75, true)
			for i in 240:
				var p := PezziDelleImmagini.direzione(caso) * (0.4 + 1.8 * pow(caso.randf(), 1.4))
				stelle.append([p, caso.randf_range(0.04, 0.06), ImmaginiDelleGalassie.C_STELLE_VECCHIE if caso.randf() < 0.5
					else ImmaginiDelleGalassie.C_STELLE_ARANCIO])
			for scia in [[1.5, Basis(Vector3.RIGHT, deg_to_rad(62.0)), 2.4], [1.95, Basis(Vector3(0.3, 0, 1).normalized(),
					deg_to_rad(-48.0)), 3.2]]:
				for i in 110:
					var t := caso.randf_range(0.0, scia[2])
					var p: Vector3 = scia[1] * Vector3(cos(t), 0, sin(t)) * scia[0] + Vector3(caso.randfn(0.0, 0.05),
						caso.randfn(0.0, 0.05), caso.randfn(0.0, 0.05))
					stelle.append([p, 0.05, ImmaginiDelleGalassie.C_STELLE_VECCHIE.lightened(0.1)])
		"nana_satellite":
			# Una galassia irregolare come la Grande Nube di Magellano: un disco storto e una barra spostata dal
			# centro, con il rosso della Nebulosa Tarantola a un capo della barra e qualche stella giovane.
			for i in 280:
				var p := ImmaginiDelleGalassie.punto_nel_disco(caso, 0.55, 2.0, 0.07) + Vector3(-0.15, 0, 0.1)
				var x := caso.randf()
				stelle.append([p, 0.05, ImmaginiDelleGalassie.C_STELLE_GIOVANI if x < 0.18 else (ImmaginiDelleGalassie.C_BIANCO_DELLA_GALASSIA if x < 0.55
					else ImmaginiDelleGalassie.C_STELLE_VECCHIE)])
			for i in 110:
				var p := Vector3(caso.randfn(0.0, 0.55), caso.randfn(0.0, 0.1), caso.randfn(0.0, 0.16))
				stelle.append([p.rotated(Vector3.UP, deg_to_rad(20.0)) + Vector3(0.35, 0.05, 0.25), 0.06, ImmaginiDelleGalassie.C_STELLE_VECCHIE])
			stelle.append([Vector3(1.2, 0.1, 0.05), 0.2, C_TARANTOLA])
			for i in 6:
				stelle.append([Vector3(1.2, 0.1, 0.05) + Vector3(caso.randfn(0.0, 0.15), caso.randfn(0.0, 0.08),
					caso.randfn(0.0, 0.15)), 0.08, ImmaginiDelleGalassie.C_NUBI_ROSA])
			gira.rotation.x = deg_to_rad(20.0)
		"galassia_tonda":
			# La galassia ellittica (R-COS-102): stelle vecchie gialle, arancio e qualche gigante rossa, in un ovale
			# fittissimo al centro, senza disco, senza bracci e senza stelle azzurre, perche ha poco gas (strato 2).
			# L'ovale e schiacciato quanto dice "schiacciamento_della_tonda" (MISURE_DELLA_RAGNATELA).
			ellittica(stelle, caso, Vector3.ZERO, 2.1, 640)
		"due_galassie_una":
			# La galassia nata dalla fusione (R-COS-109): una galassia tonda grande, con i gusci di stelle e le code
			# che le fusioni lasciano attorno, e qualche galassia nana del gruppo che le gira attorno: tutto il gruppo
			# diventa un solo sistema di stelle (strato 2).
			ellittica(stelle, caso, Vector3.ZERO, 1.6, 620)
			for guscio in [[1.05, 0.0, 1.2], [1.4, PI, 1.0], [1.8, 0.4, 0.8]]:
				for i in 60:
					var t := float(guscio[1]) + caso.randf_range(-guscio[2], guscio[2])
					var p := Vector3(cos(t), caso.randfn(0.0, 0.12), sin(t)) * float(guscio[0])
					stelle.append([p * Vector3(1.0, 0.8, 0.8), 0.04, ImmaginiDelleGalassie.C_STELLE_VECCHIE.darkened(0.15)])
			for i in 10:
				stelle.append([PezziDelleImmagini.direzione(caso) * caso.randf_range(1.6, 2.15), 0.06,
					ImmaginiDelleGalassie.C_BIANCO_DELLA_GALASSIA])
		"nostro_gruppo":
			# Il nostro gruppo (R-COS-100): le due galassie grandi, la Galassia e la galassia vicina, piu grande, alla
			# distanza dei dati, e attorno le galassie piccole, puntini di stelle vecchie, piu fitte attorno alle due
			# grandi, come le loro satelliti, dentro il raggio dove la gravita vince l'espansione. Le due grandi sono
			# disegnate grandi quanto dice "galassie_del_gruppo": in scala vera sarebbero due puntini.
			var g := FormeDelleVoci.MISURE_DELLA_RAGNATELA
			var scala := 2.15 / float(g["raggio_del_gruppo"])
			var meta := float(g["distanza_della_galassia_vicina"]) * scala * 0.5
			var ingrandite: float = float(g["galassie_del_gruppo"]) if forma.get("gruppo", "ingrandite") == "ingrandite" else 1.0
			var noi := Vector3(-meta, -0.1, 0.25)
			var vicina := Vector3(meta, 0.15, -0.25)
			var r_noi := float(g["raggio_della_galassia"]) * scala * ingrandite
			var r_vicina := float(g["raggio_della_galassia_vicina"]) * scala * ingrandite
			var galassie := Node3D.new()
			gira.add_child(galassie)
			var a := Node3D.new()
			a.position = noi
			a.rotation = Vector3(deg_to_rad(15.0), 0.0, deg_to_rad(-20.0))
			galassie.add_child(a)
			ImmaginiDelleGalassie.galassia_piccola(a, maxf(r_noi, 0.03), false)
			var b := Node3D.new()
			b.position = vicina
			b.rotation = Vector3(deg_to_rad(-55.0), 0.0, deg_to_rad(30.0))
			galassie.add_child(b)
			ImmaginiDelleGalassie.galassia_piccola(b, maxf(r_vicina, 0.045), false)
			for i in 70:
				var attorno: Vector3 = noi if i % 3 == 0 else (vicina if i % 3 == 1 else Vector3.ZERO)
				var quanto := 0.55 if i % 3 != 2 else 2.0
				var p := attorno + PezziDelleImmagini.direzione(caso) * quanto * sqrt(caso.randf())
				stelle.append([p.limit_length(2.15), caso.randf_range(0.03, 0.055), ImmaginiDelleGalassie.C_STELLE_VECCHIE
					if caso.randf() < 0.6 else ImmaginiDelleGalassie.C_BIANCO_DELLA_GALASSIA])
		"nodo_che_brilla":
			# L'ammasso di galassie (R-COS-103): al centro una galassia tonda gigante, attorno tante galassie tonde
			# piccole e qualche galassia a disco ai bordi, dentro il gas caldo che brilla, un guscio viola tenue
			# aperto davanti, come l'alone dei nodi ammasso sulla mappa (R-COS-1388). Licenza: il gas brilla nei
			# raggi X, che l'occhio non vede.
			ellittica(stelle, caso, Vector3.ZERO, 0.5, 220)
			for i in 34:
				var p := PezziDelleImmagini.direzione(caso) * 1.75 * pow(caso.randf(), 0.8)
				ellittica(stelle, caso, p, caso.randf_range(0.1, 0.2), 14)
			for i in 5:
				var t := TAU * i / 5.0 + 0.3
				var spirale := Node3D.new()
				spirale.position = Vector3(cos(t) * 1.85, caso.randf_range(-0.5, 0.5), sin(t) * 1.85)
				spirale.rotation = Vector3(caso.randf_range(-1.0, 1.0), 0.0, caso.randf_range(-1.0, 1.0))
				gira.add_child(spirale)
				ImmaginiDelleGalassie.galassia_piccola(spirale, 0.17, false)
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			PezziDelleImmagini.sfera(st, Vector3.ZERO, 2.2, PezziDelleImmagini.toni(C_GAS_DELL_AMMASSO), 2, 103, 0.04, true)
			PezziDelleImmagini.sfera(st, Vector3.ZERO, 2.14, PezziDelleImmagini.toni(C_GAS_DELL_AMMASSO.darkened(0.55)), 2, 103,
				0.04, true)
			PezziDelleImmagini.aggiungi(radice, st)
	PezziDelleImmagini.metti_le_stelle(gira, stelle)
	return radice


## Un punto a caso in un ammasso, piu fitto al centro come dice il profilo di Plummer: "nocciolo" e il raggio del
## nocciolo, e i punti oltre "fino" si rifanno.
static func _punto_di_plummer(caso: RandomNumberGenerator, nocciolo: float, fino: float) -> Vector3:
	for _tentativo in 50:
		var u := caso.randf_range(0.001, 0.999)
		var r := nocciolo / sqrt(pow(u, -2.0 / 3.0) - 1.0)
		if r <= fino:
			return PezziDelleImmagini.direzione(caso) * r
	return Vector3.ZERO


## Il meteorite dei solidi piu antichi: la crosta scura, la matrice grigia, le inclusioni chiare di calcio e alluminio e le
## condrule tonde (i fatti delle immagini del Sistema Solare).
const C_CROSTA_DEL_METEORITE := Color("#4c4a4e")
const C_MATRICE := Color("#5c5e66")
const C_INCLUSIONI := [Color("#f4f0ec"), Color("#efdcd8"), Color("#f6f2ee")]
const C_CONDRULE := [Color("#9c9890"), Color("#a8a49a"), Color("#8e8a84")]


## I solidi piu antichi (R-COS-1373, famiglia Sciame): un sasso di un meteorite come Allende, tagliato come la stella in
## sezione (R-COS-776). Nelle due facce del taglio, nella matrice grigia, le inclusioni chiare e irregolari di calcio e
## alluminio, i primi solidi nati attorno al giovane Sole, e le condrule tonde, piu giovani. Nel giro gira il sasso. Licenza:
## le inclusioni e le condrule sono disegnate piu grandi e piu fitte di come stanno in un sasso vero.
static func solidi_antichi() -> Node3D:
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var assi := Vector3(1.0, 0.72, 0.88)
	var r := 1.95
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crosta := PezziDelleImmagini.toni(C_CROSTA_DEL_METEORITE)
	for f in PezziDelleImmagini.facce_della_sfera(r, 2, 1341, 0.0, 0.0, assi):
		if f[3].x > 0.0 and f[3].z > 0.0:
			continue
		st.set_color(PezziDelleImmagini.colore_della_faccia(f[4], crosta))
		for v in [f[0], f[1], f[2]]:
			st.add_vertex(v)
	var caso := RandomNumberGenerator.new()
	caso.seed = 1342
	var matrice := PezziDelleImmagini.toni(C_MATRICE)
	# Le due facce del taglio: [il verso dentro la faccia, la normale che guarda la camera, il tono].
	for faccia in [[Vector3(1, 0, 0), Vector3(0, 0, 1), 2], [Vector3(0, 0, 1), Vector3(1, 0, 0), 4]]:
		var verso: Vector3 = faccia[0]
		var normale: Vector3 = faccia[1]
		var pezzi := 24
		st.set_color(matrice[faccia[2]])
		for i in pezzi:
			var a := -PI / 2.0 + PI * i / pezzi
			var b := -PI / 2.0 + PI * (i + 1) / pezzi
			for v in [Vector3.ZERO, (verso * cos(a) + Vector3.UP * sin(a)) * r * 0.985 * assi,
					(verso * cos(b) + Vector3.UP * sin(b)) * r * 0.985 * assi]:
				st.add_vertex(v)
		# Le macchie sulla faccia, un po' davanti a lei: prima le condrule, poi le inclusioni, che sono poche e grandi.
		var messe := []
		for k in 70:
			var inclusione := k < 9
			var raggio := caso.randf_range(0.12, 0.26) if inclusione else caso.randf_range(0.045, 0.1)
			var u := caso.randf_range(0.05, 0.92)
			var w := caso.randf_range(-0.92, 0.92)
			var centro := verso * u * r * assi.dot(verso.abs()) + Vector3.UP * w * r * assi.y
			if Vector2(u, w).length() > 0.9 - raggio / r:
				continue
			var vicino := false
			for c in messe:
				vicino = vicino or centro.distance_to(c[0]) < raggio + c[1]
			if vicino:
				continue
			messe.append([centro, raggio])
			var colori: Array = C_INCLUSIONI if inclusione else C_CONDRULE
			st.set_color(PezziDelleImmagini.toni(colori[caso.randi_range(0, colori.size() - 1)])[faccia[2] + 1])
			var lati := 11
			var bordo := []
			for j in lati:
				var t := TAU * j / lati
				# Le inclusioni sono irregolari, le condrule tonde.
				var q := raggio * (caso.randf_range(0.6, 1.15) if inclusione else 1.0)
				bordo.append(centro + (verso * cos(t) + Vector3.UP * sin(t)) * q + normale * 0.006)
			for j in lati:
				for v in [centro + normale * 0.006, bordo[j], bordo[(j + 1) % lati]]:
					st.add_vertex(v)
	PezziDelleImmagini.aggiungi(gira, st)
	return radice
