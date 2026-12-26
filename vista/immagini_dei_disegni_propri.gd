class_name ImmaginiDeiDisegniPropri
extends RefCounted
## Le voci con un disegno proprio (R-COS-1300): la Galassia nana in arrivo e la Fusione con una galassia nana
## (R-COS-1329), la Collisione nel disco di detriti (R-COS-1347); del Sistema Solare (sessione 9b-11) le Comete e lo
## Sciame di meteore.

## Disegno proprio: la Galassia nana in arrivo, come la nana del Sagittario e come la voce a schermo (R-COS-1320):
## la galassia e, dietro il centro e sotto il piano, una piccola galassia allungata lungo la sua orbita, molto
## inclinata sul disco, con le due code di stelle strappate lungo un grande cerchio, quella dietro piu lunga.
static func nana_in_arrivo() -> Node3D:
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	ImmaginiDelleGalassie.galassia_piccola(gira, 1.35, false)
	var caso := RandomNumberGenerator.new()
	caso.seed = 1199
	# L'orbita: un cerchio inclinato di 75 gradi sul disco (F-COS-1371), largo poco piu del disco.
	var orbita := Basis(Vector3.UP, deg_to_rad(35.0)) * Basis(Vector3.RIGHT, deg_to_rad(75.0))
	var raggio := 1.75
	# La nana sta dietro il centro (lontano dalla camera, che guarda da x e z positivi) e sotto il piano.
	var dove := 0.0
	var meglio := INF
	for i in 360:
		var t := TAU * i / 360
		var q: Vector3 = orbita * Vector3(cos(t), 0, sin(t))
		# Sotto il piano, e da un lato, dove il disco non la copre (a sinistra, per la camera).
		var costo := absf(q.y + 0.38) + 0.35 * (q.x - q.z)
		if costo < meglio:
			meglio = costo
			dove = t
	var stelle := []
	var centro: Vector3 = orbita * Vector3(cos(dove), 0, sin(dove)) * raggio
	var lungo: Vector3 = orbita * Vector3(-sin(dove), 0, cos(dove))
	for i in 150:
		var p := centro + lungo * caso.randfn(0.0, 0.22) + Vector3(caso.randfn(0.0, 0.08), caso.randfn(0.0, 0.08),
			caso.randfn(0.0, 0.08))
		stelle.append([p, caso.randf_range(0.06, 0.085), ImmaginiDelleGalassie.C_STELLE_VECCHIE if caso.randf() < 0.7 else ImmaginiDelleGalassie.C_STELLE_ARANCIO])
	# Il nucleo piccolo e luminoso, l'ammasso al centro della nana.
	stelle.append([centro, 0.16, ImmaginiDelleGalassie.C_STELLE_VECCHIE.lightened(0.2)])
	# Le code: quella davanti piu corta, quella dietro piu lunga (F-COS-1372), sempre piu rade lontano dalla nana.
	for coda in [[1.0, 1.5], [-1.0, 2.7]]:
		for i in 150:
			var s: float = coda[1] * pow(caso.randf(), 0.8)
			var t: float = dove + coda[0] * (0.2 + s)
			var p: Vector3 = orbita * Vector3(cos(t), 0, sin(t)) * raggio + Vector3(caso.randfn(0.0, 0.05),
				caso.randfn(0.0, 0.05), caso.randfn(0.0, 0.05))
			stelle.append([p, 0.04, ImmaginiDelleGalassie.C_STELLE_VECCHIE.darkened(0.1)])
	PezziDelleImmagini.metti_le_stelle(gira, stelle)
	return radice


## Disegno proprio: la Fusione con una galassia nana, come la fine della sua scena al banco (R-COS-1324): la galassia
## con i nodi azzurri e rosa delle stelle nuove nel disco, e attorno i resti della nana inghiottita, una nube
## allungata di stelle vecchie che attraversa il centro, come i resti di Gaia-Sausage-Enceladus nell'alone.
static func fusione() -> Node3D:
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	ImmaginiDelleGalassie.galassia_piccola(gira, 1.7, false)
	var caso := RandomNumberGenerator.new()
	caso.seed = 1200
	var stelle := []
	for i in 46:
		var r := caso.randf_range(0.45, 1.6)
		var t := caso.randf_range(0.0, TAU)
		stelle.append([Vector3(cos(t) * r, 0.035, sin(t) * r), caso.randf_range(0.06, 0.09),
			ImmaginiDelleGalassie.C_NUBI_ROSA if caso.randf() < 0.25 else ImmaginiDelleGalassie.C_STELLE_GIOVANI.lightened(0.15)])
	# Le orbite dei resti sono molto allungate e passano per il centro (strato 2): la nube buca il disco di traverso.
	var asse := Basis(Vector3(1, 0, -1).normalized(), deg_to_rad(-62.0))
	for i in 260:
		var p := asse * Vector3(caso.randfn(0.0, 0.85), caso.randfn(0.0, 0.25), caso.randfn(0.0, 0.3))
		stelle.append([p.limit_length(2.2), caso.randf_range(0.04, 0.06), ImmaginiDelleGalassie.C_STELLE_VECCHIE if caso.randf() < 0.55
			else ImmaginiDelleGalassie.C_STELLE_ARANCIO])
	PezziDelleImmagini.metti_le_stelle(gira, stelle)
	return radice


## Disegno proprio: la Collisione nel disco di detriti, come la sua voce a schermo (R-COS-1344): la fascia di detriti,
## e sul suo bordo interno, davanti a sinistra, la nube di polvere nata dallo scontro, un punto chiaro che si allarga
## e scivola verso fuori, spinto dalla luce della stella. Licenza: la nube e disegnata molto piu grande del vero.
static func collisione() -> Node3D:
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 0.2, Stella.COLORI_DELLA_STELLA, 2, 5, 0.03)
	PezziDelleImmagini.aggiungi(gira, st)
	ImmaginiDeiDischi.fascia_di_detriti(gira)
	var m := FormeDelleVoci.MISURE_DEI_PIANETI
	var e := float(m["eccentricita_della_fascia"])
	var t := deg_to_rad(100.0)
	var verso := Vector3(cos(t), 0, sin(t))
	var dove := Vector3(2.0 * 0.95 * cos(t) - 2.0 * e, 0.03, 2.0 * 0.95 * sqrt(1.0 - e * e) * sin(t))
	var caso := RandomNumberGenerator.new()
	caso.seed = 1203
	var nube := [[dove, 0.12, Color.WHITE]]
	for i in 110:
		# Piu lontano dal punto dello scontro, verso fuori, i granelli sono piu radi e piu piccoli.
		var s := pow(caso.randf(), 1.6)
		var p := dove + verso * s * 0.55 + Vector3(caso.randfn(0.0, 0.05 + 0.12 * s), caso.randfn(0.0, 0.03 + 0.05 * s),
			caso.randfn(0.0, 0.05 + 0.12 * s))
		nube.append([p, lerpf(0.06, 0.025, s), ColoriDegliOggetti.POLVERE_ILLUMINATA])
	PezziDelleImmagini.metti_le_stelle(gira, nube)
	return radice


## I colori della cometa: il nucleo scuro (schiarito, perche si veda), la chioma, la coda di polvere che riflette la luce
## del Sole, la coda di ioni azzurra (i fatti delle immagini del Sistema Solare).
const C_NUCLEO_DELLA_COMETA := ColoriDegliOggetti.NUCLEO_DELLA_COMETA
const C_CHIOMA := ColoriDegliOggetti.CHIOMA
const C_CODA_DI_POLVERE := ColoriDegliOggetti.CODA_DI_POLVERE
const C_CODA_DI_IONI := ColoriDegliOggetti.CODA_DI_IONI
## Le scie dello Sciame di meteore: la testa bianca e la coda appena calda, come a schermo (R-COS-1367).
const C_TESTA_DELLA_SCIA := Color.WHITE
const C_CODA_DELLA_SCIA := ColoriDegliOggetti.CODA_DELLA_SCIA


## Disegno proprio: le Comete (R-COS-1374). Il nucleo, due lobi scuri di ghiaccio sporco, nella chioma, e le due code dalla parte opposta
## al Sole, che e in alto a sinistra, da dove viene la luce: quella di ioni dritta e azzurra, quella di polvere piu larga,
## chiara, che si piega indietro lungo l'orbita. Nel giro gira il nucleo. Licenza: il nucleo e disegnato molto piu grande
## del vero, migliaia di volte piu piccolo della chioma.
static func comete() -> Node3D:
	var radice := Node3D.new()
	var testa := PezziDelleImmagini.sullo_schermo(-1.55, 0.75, 0.0)
	var gira := Node3D.new()
	gira.name = "gira"
	gira.position = testa
	radice.add_child(gira)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var toni := PezziDelleImmagini.toni(C_NUCLEO_DELLA_COMETA)
	PezziDelleImmagini.sfera(st, Vector3(-0.07, 0.03, 0.0), 0.15, toni, 1, 1351, 0.12)
	PezziDelleImmagini.sfera(st, Vector3(0.12, -0.04, 0.05), 0.11, toni, 1, 1352, 0.12)
	PezziDelleImmagini.aggiungi(gira, st)
	var caso := RandomNumberGenerator.new()
	caso.seed = 1353
	var granelli := []
	var via := (PezziDelleImmagini.sullo_schermo(1.0, -0.3, 0.0)).normalized()
	var giu := (PezziDelleImmagini.sullo_schermo(0.2, -1.0, 0.0)).normalized()
	for i in 260:
		var d := PezziDelleImmagini.direzione(caso) * absf(caso.randfn(0.0, 0.32)) + via * 0.05
		granelli.append([testa + d, caso.randf_range(0.018, 0.03), C_CHIOMA.lerp(Stile.C_PANNELLO, clampf(d.length() * 0.9, 0.0, 0.6))])
	for i in 420:
		var s := pow(caso.randf(), 0.85)
		var p := testa + via * (0.25 + 4.0 * s) + PezziDelleImmagini.direzione(caso) * caso.randf_range(0.0, 0.03 + 0.06 * s)
		granelli.append([p, 0.022, C_CODA_DI_IONI.lerp(Stile.C_PANNELLO, s * 0.65)])
	for i in 650:
		var s := pow(caso.randf(), 0.8)
		var p := testa + via * (0.2 + 3.1 * s) + giu * (1.6 * s * s) + PezziDelleImmagini.direzione(caso) * caso.randf_range(0.0, 0.05 + 0.25 * s)
		granelli.append([p, 0.024, C_CODA_DI_POLVERE.lerp(Stile.C_PANNELLO, s * 0.7)])
	PezziDelleImmagini.metti_le_stelle(radice, granelli)
	return radice


## Disegno proprio: lo Sciame di meteore (R-COS-1374). Con "radiante", come a schermo (R-COS-1367): il nostro cielo, qualche stella
## lontana e sei scie brevi in fuga da uno stesso punto, il radiante, ognuna con la testa bianca e la coda che sfuma. Con
## "scia": il Sole, l'orbita della Terra e la scia di granelli lasciata da una cometa lungo la sua orbita, che la Terra
## attraversa. Licenza: le scie sono molto piu fitte che in cielo; nella scia la Terra e i granelli sono disegnati molto piu
## grandi del vero.
static func sciame_di_meteore(forma: Dictionary) -> Node3D:
	if forma.get("sciame", "radiante") == "scia":
		return _scia_della_cometa()
	var radice := Node3D.new()
	ImmaginiDeiCorpi.stelle_lontane(radice)
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var radiante := Vector2(-1.1, 1.05)
	# Ogni scia: [l'angolo da cui parte dal radiante, in gradi sullo schermo, dove comincia, quanto e lunga].
	for scia in [[-18.0, 0.45, 1.25], [-42.0, 0.9, 1.45], [-64.0, 0.35, 1.1], [-88.0, 1.05, 1.3], [-8.0, 1.6, 1.15],
			[-112.0, 0.6, 0.85]]:
		var verso := Vector2(cos(deg_to_rad(scia[0])), sin(deg_to_rad(scia[0])))
		var di_lato := Vector2(-verso.y, verso.x)
		var coda: Vector2 = radiante + verso * scia[1]
		var punta: Vector2 = coda + verso * scia[2]
		var largo := 0.055
		var vertici := [[punta + di_lato * largo, C_TESTA_DELLA_SCIA], [punta - di_lato * largo, C_TESTA_DELLA_SCIA],
			[punta + verso * largo * 1.4, C_TESTA_DELLA_SCIA]]
		var a := PezziDelleImmagini.sullo_schermo(coda.x, coda.y, 0.0)
		var b := PezziDelleImmagini.sullo_schermo(vertici[0][0].x, vertici[0][0].y, 0.0)
		var c := PezziDelleImmagini.sullo_schermo(vertici[1][0].x, vertici[1][0].y, 0.0)
		var d := PezziDelleImmagini.sullo_schermo(vertici[2][0].x, vertici[2][0].y, 0.0)
		# La coda sfuma fino al colore della lastra: il colore di ogni vertice si mescola lungo la faccia.
		for v in [[a, Stile.C_PANNELLO.lerp(C_CODA_DELLA_SCIA, 0.25)], [b, C_TESTA_DELLA_SCIA], [c, C_TESTA_DELLA_SCIA],
				[b, C_TESTA_DELLA_SCIA], [d, C_TESTA_DELLA_SCIA], [c, C_TESTA_DELLA_SCIA]]:
			st.set_color(v[1])
			st.add_vertex(v[0])
	PezziDelleImmagini.aggiungi(gira, st)
	return radice


## Il Raggio cosmico e la scia dei pezzi, del colore del raggio a schermo (EventiASchermo.C_RAGGIO); il punto dell'urto
## della luce del lampo di Berillio-8 (EventiASchermo.C_LAMPO).
const C_RAGGIO := ColoriDegliOggetti.RAGGIO_DELL_EVENTO
const C_URTO := ColoriDegliOggetti.LAMPO_DELL_EVENTO
## Quanto sono ingranditi i nuclei dell'urto rispetto a quelli delle voci, dove il plutonio-244 riempie il riquadro.
const NUCLEI_DELL_URTO := 1.0


## Disegno proprio: il Raggio cosmico (R-COS-642, sessione 9b-17). Con "raggio" "urto": un protone velocissimo arriva da
## sinistra con la sua scia e spezza un nucleo di carbonio-12 del gas; dal punto dell'urto escono un nucleo di boro-10, due
## protoni e un neutrone, ognuno con la sua scia corta. Nel giro gira il boro. Con "raggio" "scia", come a schermo
## (R-COS-801): la testa luminosa e la scia dritta tra le stelle lontane. Licenza: i nucleoni sono le palline dei nuclei
## (R-COS-1302), disegnate molto piu grandi; quali pezzi escono dall'urto lo sceglie il gioco, tra quelli possibili.
static func raggio_cosmico(forma: Dictionary) -> Node3D:
	var radice := Node3D.new()
	ImmaginiDeiCorpi.stelle_lontane(radice)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if forma.get("raggio", "urto") == "scia":
		var testa := Vector2(0.9, -0.35)
		_scia(st, Vector2(-3.4, 1.2), testa, 0.16, C_RAGGIO)
		var sfere := SurfaceTool.new()
		sfere.begin(Mesh.PRIMITIVE_TRIANGLES)
		PezziDelleImmagini.sfera(sfere, PezziDelleImmagini.sullo_schermo(testa.x, testa.y, 0.0), 0.3,
			PezziDelleImmagini.toni(C_RAGGIO), 2, 642, 0.04)
		PezziDelleImmagini.sfera(sfere, PezziDelleImmagini.sullo_schermo(testa.x, testa.y, -0.2), 0.17,
			PezziDelleImmagini.toni(C_URTO), 1, 643, 0.04)
		PezziDelleImmagini.aggiungi(radice, sfere)
		# La scia arriva da fuori del riquadro.
		PezziDelleImmagini.aggiungi(radice, st).set_meta(PezziDelleImmagini.PUO_USCIRE, true)
		return radice
	var urto := Vector2(-0.6, 0.2)
	# Il protone che arriva, con la scia lunga, appena prima del punto dell'urto. La scia arriva da fuori del riquadro.
	var arriva := urto + Vector2(-0.75, 0.2)
	var da_fuori := SurfaceTool.new()
	da_fuori.begin(Mesh.PRIMITIVE_TRIANGLES)
	_scia(da_fuori, Vector2(-3.6, 0.95), arriva, 0.1, C_RAGGIO)
	PezziDelleImmagini.aggiungi(radice, da_fuori).set_meta(PezziDelleImmagini.PUO_USCIRE, true)
	var protone := ImmaginiDeiNuclei.nucleo(1, 0)
	protone.scale = Vector3.ONE * NUCLEI_DELL_URTO
	protone.position = PezziDelleImmagini.sullo_schermo(arriva.x, arriva.y, 0.0)
	radice.add_child(protone)
	# I pezzi: dove vanno, quanti protoni e neutroni hanno, e quanto e lunga la loro scia.
	for pezzo in [[Vector2(0.8, -0.55), 5, 5, 0.9], [Vector2(0.35, 1.45), 1, 0, 0.9], [Vector2(1.75, 0.7), 1, 0, 1.2],
			[Vector2(-0.3, -1.55), 0, 1, 0.9]]:
		var dove: Vector2 = pezzo[0]
		var verso := (dove - urto).normalized()
		_scia(st, dove - verso * float(pezzo[3]), dove - verso * 0.22, 0.05, C_RAGGIO.lerp(C_URTO, 0.4))
		var n := ImmaginiDeiNuclei.nucleo(pezzo[1], pezzo[2])
		n.scale = Vector3.ONE * NUCLEI_DELL_URTO
		n.position = PezziDelleImmagini.sullo_schermo(dove.x, dove.y, 0.0)
		if pezzo[1] == 5:
			# Il boro-10 e la parte che gira, quella che il raggio ha fatto: la voce dei quattro nuclei leggeri.
			n.name = "gira"
		radice.add_child(n)
	# La luce dell'urto e le scie si disegnano sullo schermo, prima della scia del raggio.
	_disco_davanti(st, urto)
	PezziDelleImmagini.aggiungi(radice, st)
	return radice


## Il lampo piccolo del punto dell'urto, rivolto alla camera, dietro i pezzi.
static func _disco_davanti(st: SurfaceTool, dove: Vector2) -> void:
	for d in [[0.32, 0.45], [0.18, 0.9]]:
		st.set_color(Stile.C_PANNELLO.lerp(C_URTO, d[1]))
		for i in 24:
			var a := TAU * i / 24.0
			var b := TAU * (i + 1) / 24.0
			for p in [dove, dove + Vector2(cos(a), sin(a)) * d[0], dove + Vector2(cos(b), sin(b)) * d[0]]:
				st.add_vertex(PezziDelleImmagini.sullo_schermo(p.x, p.y, 0.5))


## Una scia dritta sullo schermo, da "coda" a "testa", larga "largo" alla testa, che sfuma fino al colore della lastra.
static func _scia(st: SurfaceTool, coda: Vector2, testa: Vector2, largo: float, colore: Color) -> void:
	var verso := (testa - coda).normalized()
	var di_lato := Vector2(-verso.y, verso.x) * largo
	var a := PezziDelleImmagini.sullo_schermo(coda.x, coda.y, 0.3)
	var b := PezziDelleImmagini.sullo_schermo(testa.x + di_lato.x, testa.y + di_lato.y, 0.3)
	var c := PezziDelleImmagini.sullo_schermo(testa.x - di_lato.x, testa.y - di_lato.y, 0.3)
	for v in [[a, Stile.C_PANNELLO.lerp(colore, 0.1)], [b, colore], [c, colore]]:
		st.set_color(v[1])
		st.add_vertex(v[0])


## I colori del Lampo, come a schermo: l'onda gravitazionale (EventiASchermo.C_ONDA), il lampo gamma bianco viola
## (EventiASchermo.C_GAMMA).
const C_ONDA := ColoriDegliOggetti.ONDA_GRAVITAZIONALE
const C_GAMMA := ColoriDegliOggetti.LAMPO_GAMMA


## Disegno proprio: il Lampo gamma e onda gravitazionale (R-COS-645, sessione 9b-17), come a schermo (R-COS-955). Con
## "lampo" "fusione": dopo lo scontro, la stella nata dalle due, i due getti stretti e opposti del lampo gamma, e gli anelli
## dell'onda gravitazionale che si allontanano, schiacciati a turno in un verso e nell'altro. Con "lampo" "spirale":
## prima, le due stelle di neutroni sulla loro orbita stretta, con gli anelli sempre piu fitti verso il centro. Nel giro
## girano le stelle e i getti. Licenza: le onde gravitazionali e i raggi gamma non si vedono, e il gioco li disegna; le
## stelle e gli anelli non sono in scala.
static func lampo(forma: Dictionary) -> Node3D:
	var radice := Node3D.new()
	var spirale: bool = forma.get("lampo", "fusione") == "spirale"
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Gli anelli dell'onda, rivolti alla camera: da fuori a dentro sempre piu forti; nella spirale sempre piu fitti.
	var raggi := [0.75, 1.1, 1.42, 1.72, 2.0] if spirale else [0.95, 1.3, 1.62, 1.9, 2.15]
	for i in raggi.size():
		var r: float = raggi[i]
		var schiaccia := 0.8 if i % 2 == 0 else 1.0 / 0.8
		var forza := 0.85 - 0.13 * i if spirale else 0.25 + 0.13 * (raggi.size() - 1 - i) * 0.5
		_ellisse(st, Vector2(r * schiaccia, r / schiaccia), 0.035, Stile.C_PANNELLO.lerp(C_ONDA, forza), 1.0)
	PezziDelleImmagini.aggiungi(radice, st)
	var gira := Node3D.new()
	gira.name = "gira"
	# L'orbita e il piano delle stelle sono inclinati: le vediamo un po' di sbieco, e i getti non puntano verso di noi.
	gira.rotation = Vector3(deg_to_rad(18.0), 0.0, deg_to_rad(-20.0))
	radice.add_child(gira)
	var ss := SurfaceTool.new()
	ss.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pelle: Array = ImmaginiDeiCorpi.TAVOLOZZE["stella_di_neutroni"]
	if spirale:
		for verso in [1.0, -1.0]:
			PezziDelleImmagini.sfera(ss, Vector3(0.36 * verso, 0.0, 0.0), 0.26, pelle, 2, 645 + int(verso), 0.03)
	else:
		PezziDelleImmagini.sfera(ss, Vector3.ZERO, 0.34, pelle, 2, 646, 0.03)
		for verso in [1.0, -1.0]:
			PezziDelleImmagini.cono(ss, Vector3.UP * verso * 0.3, Vector3.UP * verso * 2.25, 0.13, C_GAMMA)
	PezziDelleImmagini.aggiungi(gira, ss)
	return radice


## Il contorno di un'ellisse rivolta alla camera, con i semiassi "semiassi", spesso "spessore", "dietro" lontano.
static func _ellisse(st: SurfaceTool, semiassi: Vector2, spessore: float, colore: Color, dietro: float) -> void:
	st.set_color(colore)
	var pezzi := 56
	for i in pezzi:
		var a := TAU * i / pezzi
		var b := TAU * (i + 1) / pezzi
		var da := Vector2(cos(a), sin(a))
		var db := Vector2(cos(b), sin(b))
		var punti := [da * semiassi, da * (semiassi + Vector2.ONE * spessore), db * (semiassi + Vector2.ONE * spessore),
			da * semiassi, db * (semiassi + Vector2.ONE * spessore), db * semiassi]
		for p in punti:
			st.add_vertex(PezziDelleImmagini.sullo_schermo(p.x, p.y, dietro))


## Lo Sciame di meteore come scia: il Sole al centro, l'orbita della Terra, e la scia della cometa lungo un'orbita allungata
## che la taglia; la Terra sta nel punto dove la attraversa.
static func _scia_della_cometa() -> Node3D:
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var terra := 1.25
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 0.22, Stella.COLORI_DELLA_STELLA, 2, 5, 0.03)
	ImmaginiDeiCorpi.cerchio(st, terra)
	PezziDelleImmagini.aggiungi(gira, st)
	# L'orbita della cometa: un'ellisse allungata con il Sole in un fuoco, il perielio poco dentro l'orbita della Terra.
	var q := 0.9
	var e := 0.88
	var p := q * (1.0 + e)
	var giro := deg_to_rad(-120.0)
	var dove_taglia := acos((p / terra - 1.0) / e)
	var caso := RandomNumberGenerator.new()
	caso.seed = 1361
	var granelli := []
	for i in 900:
		var nu := caso.randfn(0.0, 1.1)
		var rr := p / (1.0 + e * cos(nu))
		if rr > 3.0:
			continue
		var pos := Vector3(cos(nu + giro), 0, sin(nu + giro)) * rr + PezziDelleImmagini.direzione(caso) * caso.randf_range(0.0, 0.05 + 0.03 * rr)
		granelli.append([pos, 0.02, C_CODA_DI_POLVERE.lerp(Stile.C_PANNELLO, clampf(rr / 4.0, 0.0, 0.6))])
	PezziDelleImmagini.metti_le_stelle(gira, granelli)
	var ts := SurfaceTool.new()
	ts.begin(Mesh.PRIMITIVE_TRIANGLES)
	ImmaginiDeiCorpi.superficie_del_corpo(ts, 0.14, "Terra")
	var la_terra := PezziDelleImmagini.aggiungi(gira, ts)
	la_terra.position = Vector3(cos(dove_taglia + giro), 0, sin(dove_taglia + giro)) * terra
	return radice
