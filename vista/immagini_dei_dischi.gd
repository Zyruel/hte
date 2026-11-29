class_name ImmaginiDeiDischi
extends RefCounted
## La famiglia Anello e disco (R-COS-1300): il buco nero stellare con il suo disco di gas (R-COS-1303), il buco
## nero centrale (R-COS-1328), il disco protoplanetario e il disco di detriti (R-COS-1346); del Sistema Solare (sessione
## 9b-11) gli anelli dei quattro giganti e le due fasce, la fascia degli asteroidi e la fascia di Kuiper.

## Il gas del disco attorno al buco nero, l'anello dello sfondo (sfondo_galassia.gd): dal bordo al centro piu chiaro.
const DISCO := [Color("#7a2a10"), Color("#b2481a"), Color("#e0702c"), Color("#ffb04f"), Color("#ffd896")]


## Un buco nero: l'ombra nera e il disco di gas che gli gira attorno, un po' inclinato. Un lato del disco e piu
## chiaro: la luce del gas che viene verso di noi, come l'anello dell'immagine di M87* (F-COS-742) e come il buco
## nero dello sfondo (R-COS-848, con la sua licenza). Il disco e a tre fasce, piu chiare verso il centro, come il
## disco dell'Accrescimento. Nel giro si spostano gli spicchi del disco; il lato chiaro resta dov'e.
static func buco_nero(angolo: float) -> Node3D:
	var radice := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 0.85, ImmaginiDeiCorpi.TAVOLOZZE["ombra"], 2, 5, 0.0)
	var ombra := MeshInstance3D.new()
	ombra.mesh = PezziDelleImmagini.chiudi(st)
	radice.add_child(ombra)
	var inclinato := Node3D.new()
	inclinato.rotation = Vector3(deg_to_rad(10.0), 0.0, deg_to_rad(-14.0))
	radice.add_child(inclinato)
	var ds := SurfaceTool.new()
	ds.begin(Mesh.PRIMITIVE_TRIANGLES)
	var spicchi := 28
	var bordi := [1.1, 1.4, 1.75, 2.1]
	for s in spicchi:
		var a := TAU * s / spicchi + angolo
		var b := TAU * (s + 1) / spicchi + angolo
		var da := Vector3(cos(a), 0, sin(a))
		var db := Vector3(cos(b), 0, sin(b))
		var luce := 0.5 + 0.5 * cos((a + b) * 0.5 - deg_to_rad(80.0))
		for f in 3:
			var tono := clampi(int(luce * 2.2) + (2 - f), 0, DISCO.size() - 1)
			ds.set_color(DISCO[tono])
			var r1: float = bordi[f]
			var r2: float = bordi[f + 1]
			for v in [da * r1, da * r2, db * r2, da * r1, db * r2, db * r1]:
				ds.add_vertex(v)
	var disco := MeshInstance3D.new()
	disco.mesh = PezziDelleImmagini.chiudi(ds)
	inclinato.add_child(disco)
	return radice


## Il buco nero centrale: l'ombra e il disco di gas del buco nero stellare, piu piccoli, e attorno le stelle che gli
## girano vicino su orbite molto allungate, con il buco nero in un fuoco. Nel giro le stelle avanzano sulle orbite.
## Licenza: le orbite vere sono migliaia di volte piu larghe dell'ombra; il disegno le stringe per farle stare.
static func buco_nero_centrale(angolo: float) -> Node3D:
	var radice := Node3D.new()
	var buco := buco_nero(angolo)
	buco.scale = Vector3.ONE * 0.48
	radice.add_child(buco)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stelle := []
	var orbite := [[1.25, 0.88, Vector3(deg_to_rad(65), deg_to_rad(20), 0), 0.4],
		[1.05, 0.6, Vector3(deg_to_rad(-30), deg_to_rad(110), deg_to_rad(15)), 2.2],
		[0.85, 0.75, Vector3(deg_to_rad(10), deg_to_rad(-60), deg_to_rad(70)), 4.0],
		[1.15, 0.4, Vector3(deg_to_rad(120), deg_to_rad(40), deg_to_rad(-20)), 1.3]]
	for o in orbite:
		var a: float = o[0]
		var e: float = o[1]
		var giro := Basis.from_euler(o[2])
		var p := a * (1.0 - e * e)
		var punti := []
		for i in 73:
			var nu := TAU * i / 72
			punti.append(giro * (Vector3(cos(nu), 0, sin(nu)) * p / (1.0 + e * cos(nu)) + Vector3(a * e, 0, 0)))
		st.set_color(Color("#4a5d8f"))
		for i in 72:
			var d: Vector3 = (punti[i + 1] - punti[i]).cross(giro * Vector3.UP).normalized() * 0.012
			for v in [punti[i] - d, punti[i] + d, punti[i + 1] + d, punti[i] - d, punti[i + 1] + d, punti[i + 1] - d]:
				st.add_vertex(v)
		var nu_stella: float = o[3] + angolo
		stelle.append([giro * (Vector3(cos(nu_stella), 0, sin(nu_stella)) * p / (1.0 + e * cos(nu_stella))
			+ Vector3(a * e, 0, 0)), 0.09, ImmaginiDelleGalassie.C_STELLE_CALDISSIME])
	var linee := MeshInstance3D.new()
	linee.mesh = PezziDelleImmagini.chiudi(st)
	radice.add_child(linee)
	PezziDelleImmagini.metti_le_stelle(radice, stelle)
	return radice
## Il bianco freddo della luce del buco nero che evapora, lo stesso dell'ultimo lampo del Grande Freddo
## (grande_freddo_a_schermo.gd).
const C_EVAPORA := Color(0.86, 0.9, 1.0)


## Il Buco nero che evapora (R-COS-041, sessione 9b-17): l'ombra senza disco, perche nell'era dei buchi neri non c'e piu
## gas da mangiare. Con "buco" "nudo": attorno all'ombra un anello sottile di luce e i granelli che se ne vanno, la
## radiazione con cui perde massa; nel giro i granelli si allontanano. Con "buco" "lampo": l'ultimo istante, l'ombra
## piccola dentro il lampo, a raggi. Licenza: la radiazione di Hawking non e mai stata vista, e di un buco nero grande e
## fatta di onde lunghissime, che l'occhio non vede; il gioco la disegna come luce bianca fredda.
static func buco_nero_che_evapora(forma: Dictionary, angolo: float) -> Node3D:
	var radice := Node3D.new()
	var lampo: bool = forma.get("buco", "nudo") == "lampo"
	var r := 0.42 if lampo else 1.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, r, ImmaginiDeiCorpi.TAVOLOZZE["ombra"], 2, 5, 0.0)
	PezziDelleImmagini.aggiungi(radice, st)
	var luce := SurfaceTool.new()
	luce.begin(Mesh.PRIMITIVE_TRIANGLES)
	if lampo:
		# Il lampo: dischi rivolti alla camera, dietro l'ombra, sempre piu chiari verso il centro, e i raggi.
		var dischi := [[2.2, 0.16], [1.7, 0.3], [1.25, 0.5], [0.9, 0.75], [0.62, 1.0]]
		for i in dischi.size():
			_disco_davanti(luce, dischi[i][0], 1.2 - 0.1 * i, Stile.C_PANNELLO.lerp(C_EVAPORA, dischi[i][1]))
		var caso := RandomNumberGenerator.new()
		caso.seed = 41
		for k in 14:
			var a := TAU * k / 14.0 + caso.randf_range(-0.12, 0.12) + angolo * 0.25
			var lungo := caso.randf_range(1.9, 2.3)
			var largo := 0.07
			var verso := Vector2(cos(a), sin(a))
			var di_lato := Vector2(-verso.y, verso.x) * largo
			luce.set_color(Stile.C_PANNELLO.lerp(C_EVAPORA, 0.85))
			for p in [verso * 0.5 + di_lato, verso * lungo, verso * 0.5 - di_lato]:
				luce.add_vertex(PezziDelleImmagini.sullo_schermo(p.x, p.y, 0.6))
	else:
		# L'anello di luce attorno all'ombra, sottile e tenue, rivolto alla camera.
		var pezzi := 48
		for i in pezzi:
			var a := TAU * i / pezzi
			var b := TAU * (i + 1) / pezzi
			# Piu chiaro da un lato, come la luce finta.
			var forza := 0.45 + 0.25 * cos((a + b) * 0.5 - deg_to_rad(135.0))
			luce.set_color(Stile.C_PANNELLO.lerp(C_EVAPORA, forza))
			for p in [[a, 1.04], [a, 1.13], [b, 1.13], [a, 1.04], [b, 1.13], [b, 1.04]]:
				luce.add_vertex(PezziDelleImmagini.sullo_schermo(cos(p[0]) * p[1], sin(p[0]) * p[1], 0.0))
		# I granelli che se ne vanno, ognuno una scia corta che punta lontano dall'ombra, sempre piu tenue andando fuori.
		var caso := RandomNumberGenerator.new()
		caso.seed = 98
		for k in 40:
			var dir := PezziDelleImmagini.direzione(caso)
			var dove := fposmod(caso.randf_range(0.0, 1.0) + angolo / TAU, 1.0)
			var d := 1.25 + 1.0 * dove
			var forza := 0.9 * (1.0 - dove * 0.8)
			var colore := Stile.C_PANNELLO.lerp(C_EVAPORA, forza)
			PezziDelleImmagini.cono(luce, dir * (d + 0.24), dir * d, 0.04, colore)
	PezziDelleImmagini.aggiungi(radice, luce)
	return radice


## Un disco pieno rivolto alla camera, di raggio "r", "dietro" lontano dalla camera.
static func _disco_davanti(st: SurfaceTool, r: float, dietro: float, colore: Color) -> void:
	st.set_color(colore)
	var pezzi := 36
	for i in pezzi:
		var a := TAU * i / pezzi
		var b := TAU * (i + 1) / pezzi
		for p in [Vector2.ZERO, Vector2(cos(a), sin(a)) * r, Vector2(cos(b), sin(b)) * r]:
			st.add_vertex(PezziDelleImmagini.sullo_schermo(p.x, p.y, dietro))


## La polvere della fascia di detriti e della Collisione: la luce della stella diffusa, appena piu azzurra (F-COS-1476).
const C_POLVERE_DEL_DISCO := Color("#dfe6f2")


## Un disco attorno alla stella (R-COS-1300, famiglia Anello e disco): il disco giovane, con gli anelli di polvere e
## i solchi come HL Tau e il gas piu largo, o la fascia di detriti stretta e allungata come quella di Fomalhaut, con
## la stella in un fuoco. La stella e al centro. Nel giro gira tutto.
static func disco_attorno_alla_stella(forma: Dictionary) -> Node3D:
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 0.2, Stella.COLORI_DELLA_STELLA, 2, 5, 0.03)
	if forma["tipo"] == "protoplanetario":
		_anelli_di_polvere(st, forma)
		PezziDelleImmagini.aggiungi(gira, st)
	else:
		PezziDelleImmagini.aggiungi(gira, st)
		fascia_di_detriti(gira)
	return radice


## Il disco giovane: il gas, piu largo della polvere, scuro sotto gli anelli; gli anelli chiari di polvere separati
## dai solchi, di roccia dentro la linea della neve e di ghiaccio fuori, come nella scena (R-COS-1339).
static func _anelli_di_polvere(st: SurfaceTool, forma: Dictionary) -> void:
	var m := FormeDelleVoci.MISURE_DEI_PIANETI
	var polvere := 1.2
	var scala := polvere / float(m["raggio_della_polvere"])
	# La linea della neve, come parte del raggio della polvere: dai dati, o quella data dalla forma.
	var neve := polvere * float(forma.get("neve", float(m["linea_della_neve"]) / float(m["raggio_della_polvere"])))
	# Il gas: un tono solo, scuro, perche gli anelli si leggano sopra. Licenza: il gas e trasparente, e sta anche sopra
	# e sotto la polvere.
	var gas := Stile.C_GAS.lerp(Stile.C_PANNELLO, 0.7)
	_anello(st, 0.24, polvere * float(m["gas_sulla_polvere"]), [gas, gas, gas, gas, gas, gas], 11, -0.02)
	var solchi: Array = m["solchi"]
	var dentro := 0.24
	for s in solchi.size() + 1:
		var fuori: float = float(solchi[s]) * scala - 0.03 if s < solchi.size() else polvere
		var colore := Stile.C_GHIACCIO if (dentro + fuori) * 0.5 > neve else Stile.C_ROCCIA
		_anello(st, dentro, fuori, PezziDelleImmagini.toni(colore.lerp(Stile.C_PANNELLO, 0.04 * s)), 20 + s, 0.0)
		if s < solchi.size():
			dentro = float(solchi[s]) * scala + 0.03


## Un anello piatto nel piano, da "dentro" a "fuori", a spicchi con un tono a caso: il plastico.
static func _anello(st: SurfaceTool, dentro: float, fuori: float, colori: Array, seme: int, y: float) -> void:
	var caso := RandomNumberGenerator.new()
	caso.seed = seme
	var spicchi := 64
	for i in spicchi:
		var a := TAU * i / spicchi
		var b := TAU * (i + 1) / spicchi
		var pa := Vector3(cos(a), 0, sin(a))
		var pb := Vector3(cos(b), 0, sin(b))
		st.set_color(colori[caso.randi_range(2, 4)])
		var su := Vector3(0, y, 0)
		for v in [pa * dentro, pa * fuori, pb * fuori, pa * dentro, pb * fuori, pb * dentro]:
			st.add_vertex(v + su)


## La fascia di detriti: un anello stretto e un po' allungato, con la stella in un fuoco come Fomalhaut, fatto di
## granelli chiari di polvere e ghiaccio che diffondono la luce della stella.
static func fascia_di_detriti(padre: Node3D) -> void:
	var m := FormeDelleVoci.MISURE_DEI_PIANETI
	var a := 2.0
	var e := float(m["eccentricita_della_fascia"])
	var largo := a * float(m["larghezza_della_fascia"]) / float(m["raggio_della_fascia"])
	var caso := RandomNumberGenerator.new()
	caso.seed = 1202
	var granelli := []
	for i in 900:
		var t := caso.randf_range(0.0, TAU)
		var q := a + caso.randfn(0.0, largo * 0.35)
		var p := Vector3(q * cos(t) - a * e, caso.randfn(0.0, 0.015), q * sqrt(1.0 - e * e) * sin(t))
		granelli.append([p, caso.randf_range(0.018, 0.034), C_POLVERE_DEL_DISCO if caso.randf() < 0.75
			else C_POLVERE_DEL_DISCO.darkened(0.25)])
	PezziDelleImmagini.metti_le_stelle(padre, granelli)


## Il colore degli anelli di ogni gigante, sulle parti piu chiare: i fatti delle immagini del Sistema Solare. Licenza: gli
## anelli di Urano, di Nettuno e di Giove sono molto piu scuri, e il gioco li schiarisce perche si vedano sulla lastra.
const C_ANELLI := {"Saturno": Color("#dcccb0"), "Urano": Color("#9a9fa8"), "Nettuno": Color("#a88c88"),
	"Giove": Color("#b08068")}
## I sassi delle due fasce, schiariti come gli anelli scuri: i piu degli asteroidi sono scuri, gli oggetti della fascia di
## Kuiper vanno dal grigio al rosso.
const C_ASTEROIDI := [Color("#8e847a"), Color("#9c9186"), Color("#7e756c"), Color("#a89a88")]
const C_KUIPER := [Color("#a8a29c"), Color("#c48064"), Color("#b4907a"), Color("#bc8a6e")]


## Quanto arrivano lontano gli anelli di un gigante, in raggi del pianeta.
static func fuori_degli_anelli(pianeta: String) -> float:
	var m := FormeDelleVoci.MISURE_DEL_SISTEMA_SOLARE
	var fuori := 0.0
	for a in m["anelli"][pianeta]:
		fuori = maxf(fuori, float(a[1]))
	return fuori / float(m["raggi_dei_pianeti"][pianeta])


## Gli anelli di un gigante nel piano del suo equatore, attorno al pianeta "padre" di raggio "r": ogni anello dal suo
## bordo interno all'esterno, con le distanze dei dati, piu chiaro quanto lo e. Un anello piu stretto di un filo si
## disegna largo un filo; uno spesso, come l'alone e gli anelli di polvere di Giove, e una nube di granelli.
static func anelli(padre: Node3D, pianeta: String, r: float) -> void:
	var m := FormeDelleVoci.MISURE_DEL_SISTEMA_SOLARE
	var scala := r / float(m["raggi_dei_pianeti"][pianeta])
	var base: Color = C_ANELLI[pianeta]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var caso := RandomNumberGenerator.new()
	caso.seed = hash(pianeta)
	var granelli := []
	var archi: Array = m.get("archi_di_adams", [])
	for a in m["anelli"][pianeta]:
		var dentro := float(a[0]) * scala
		var fuori := maxf(float(a[1]) * scala, dentro + 0.018)
		var colore := base.lerp(Stile.C_PANNELLO, (1.0 - float(a[2])) * 0.75)
		var spessore := float(a[3]) * scala if a.size() > 3 else 0.0
		if spessore > 0.02:
			for i in int(1400 * (fuori - dentro)):
				var t := caso.randf_range(0.0, TAU)
				var q := caso.randf_range(dentro, fuori)
				granelli.append([Vector3(q * cos(t), caso.randfn(0.0, spessore * 0.4), q * sin(t)), 0.016, colore])
			continue
		var toni := PezziDelleImmagini.toni(colore)
		var di_adams := pianeta == "Nettuno" and float(a[0]) > 62000.0
		var spicchi := 360 if di_adams else 96
		for i in spicchi:
			var t0 := TAU * i / spicchi
			var t1 := TAU * (i + 1) / spicchi
			var chiaro := 3
			if di_adams:
				for arco in archi:
					if rad_to_deg(t0) >= float(arco[0]) and rad_to_deg(t0) < float(arco[1]):
						chiaro = 5
			st.set_color(toni[clampi(chiaro + caso.randi_range(-1, 0), 0, 5)])
			var pa := Vector3(cos(t0), 0, sin(t0))
			var pb := Vector3(cos(t1), 0, sin(t1))
			# Gli archi di Adams sono piu fitti del resto dell'anello: si disegnano piu larghi.
			var f := fuori + (0.035 if chiaro == 5 else 0.0)
			for v in [pa * dentro, pa * f, pb * f, pa * dentro, pb * f, pb * dentro]:
				st.add_vertex(v)
	PezziDelleImmagini.aggiungi(padre, st)
	if not granelli.is_empty():
		PezziDelleImmagini.metti_le_stelle(padre, granelli)


## Gli anelli di un gigante (R-COS-1370, famiglia Anello e disco): il pianeta intero, senza lo spicchio, e i suoi anelli
## nel piano dell'equatore, visti dall'alto con l'angolo della camera; gli anelli piu lontani arrivano al bordo del
## riquadro. Nel giro gira tutto. Licenza: tutti gli anelli si vedono dalla stessa altezza, anche quelli di Urano, che con
## il suo asse coricato non si vedono mai cosi dalla Terra.
static func anelli_attorno_al_pianeta(forma: Dictionary) -> Node3D:
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var pianeta: String = forma["attorno_a"]
	var r := 2.25 / fuori_degli_anelli(pianeta)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	ImmaginiDeiCorpi.superficie_del_corpo(st, r, pianeta)
	PezziDelleImmagini.aggiungi(gira, st)
	anelli(gira, pianeta, r)
	return radice


## Una fascia del Sistema Solare (R-COS-1371, famiglia Anello e disco): il Sole al centro, le orbite dei pianeti vicini
## con i pianeti piccoli sopra, e la fascia di sassi tra le sue distanze dei dati, in scala. La fascia degli asteroidi ha le
## lacune di Kirkwood; la fascia di Kuiper e piu fitta nella sua parte classica e ha i sassi piu inclinati, e la abitano
## anche i plutini, sulla distanza di Plutone. Licenza: il Sole e i pianeti sono disegnati molto piu grandi del vero, e i
## sassi sono qualche centinaio.
static func fascia(forma: Dictionary) -> Node3D:
	var m := FormeDelleVoci.MISURE_DEL_SISTEMA_SOLARE
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var asteroidi: bool = forma["fascia"] == "asteroidi"
	var fino := 5.2 if asteroidi else 50.0
	var scala := 2.2 / fino
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 0.16 if asteroidi else 0.1, Stella.COLORI_DELLA_STELLA, 2, 5, 0.03)
	var pianeti := ["Mercurio", "Venere", "Terra", "Marte", "Giove"] if asteroidi else ["Giove", "Saturno", "Urano", "Nettuno"]
	var angolo := 2.2
	for p in pianeti:
		var o := float(m["orbite"][p]) * scala
		ImmaginiDeiCorpi.cerchio(st, o)
		angolo += 1.9
		var forma_p: Dictionary = FormeDelleVoci.FORME_DEL_SISTEMA_SOLARE[p]
		var misura := 0.045 + 0.03 * clampf(log(float(forma_p["raggio"]) * 3.0), 0.0, 3.0)
		PezziDelleImmagini.sfera(st, Vector3(cos(angolo), 0, sin(angolo)) * o, misura,
			PezziDelleImmagini.toni(ImmaginiDeiCorpi.PELLI[forma_p["pelle"]][0]), 1, 60, 0.04)
	PezziDelleImmagini.aggiungi(gira, st)
	var caso := RandomNumberGenerator.new()
	caso.seed = 1321 if asteroidi else 1322
	var sassi := []
	var colori: Array = C_ASTEROIDI if asteroidi else C_KUIPER
	for i in 1100:
		var a: float
		var inclinato := 0.04
		if asteroidi:
			var fa: Array = m["fascia_degli_asteroidi"]
			a = caso.randf_range(float(fa[0]), float(fa[1]))
			var in_lacuna := false
			for l in m["lacune_di_kirkwood"]:
				in_lacuna = in_lacuna or absf(a - float(l)) < 0.03
			if in_lacuna:
				continue
		else:
			var x := caso.randf()
			if x < 0.55:
				var fc: Array = m["fascia_classica"]
				a = caso.randf_range(float(fc[0]), float(fc[1]))
			elif x < 0.75:
				a = caso.randfn(39.4, 0.4)
				inclinato = 0.12
			else:
				var fk: Array = m["fascia_di_kuiper"]
				a = caso.randf_range(float(fk[0]), float(fk[1]))
				inclinato = 0.2
		var t := caso.randf_range(0.0, TAU)
		var q := a * scala
		sassi.append([Vector3(q * cos(t), caso.randfn(0.0, inclinato * q), q * sin(t)), caso.randf_range(0.012, 0.022),
			colori[caso.randi_range(0, colori.size() - 1)]])
	PezziDelleImmagini.metti_le_stelle(gira, sassi)
	return radice


## Le voci di Destini stellari dei capitoli 2 e 3 nella famiglia Anello e disco (sessione voci-destini-1-3, R-COS-1437):
## il collasso diretto, senza supernova, e la binaria a raggi X.

## Il vento della supergigante, appena piu chiaro della sua pelle, come a schermo (compagno_a_schermo.gd), e i raggi X dei
## poli della stella di neutroni, viola: una scelta del gioco, perche i raggi X non si vedono (R-COS-956).
const C_VENTO := Color("#9fb4ff")
const C_RAGGI_X := Color("#b98cff")
const C_STELLA_DI_NEUTRONI := Color("#bcd7ff")


## Il collasso diretto, senza supernova (R-COS-038): la stella molto massiccia, una supergigante blu (R-COS-890), cade
## tutta dentro il suo centro senza esplodere, e resta un buco nero. Con "collasso" "ombra": l'ombra, con l'anello sottile
## di luce piegata, dentro il fantasma della stella che non c'e piu, un guscio rado di grumi del suo azzurro spento che
## cadono verso il centro, aperto davanti. Con "collasso" "ricaduta": l'ombra con il gas della stella che le cade dentro
## a spirale, piu chiaro vicino all'ombra.
static func collasso_diretto(forma: Dictionary, angolo: float) -> Node3D:
	var radice := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := 0.62
	PezziDelleImmagini.sfera(st, Vector3.ZERO, r, ImmaginiDeiCorpi.TAVOLOZZE["ombra"], 2, 5, 0.0)
	var azzurro: Color = Stella.COLORI_DELLA_STELLA_AZZURRA[4]
	# L'anello di luce piegata attorno all'ombra, verso la camera, piu forte da un lato come la luce finta.
	var luce := SurfaceTool.new()
	luce.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 48:
		var a := TAU * i / 48
		var b := TAU * (i + 1) / 48
		var forza := 0.55 + 0.3 * cos((a + b) * 0.5 - deg_to_rad(135.0))
		luce.set_color(Stile.C_PANNELLO.lerp(azzurro.lightened(0.3), forza))
		for p in [[a, 1.05], [a, 1.16], [b, 1.16], [a, 1.05], [b, 1.16], [b, 1.05]]:
			luce.add_vertex(PezziDelleImmagini.sullo_schermo(cos(p[0]) * p[1] * r, sin(p[0]) * p[1] * r, 0.0))
	var caso := RandomNumberGenerator.new()
	caso.seed = 38
	if forma.get("collasso", "ombra") == "ricaduta":
		# Il gas a spirale: grumi su bracci che si stringono verso l'ombra, sempre piu chiari e piu fitti.
		for k in 260:
			var t := caso.randf()
			var braccio := float(caso.randi() % 3) * TAU / 3.0
			var d := lerpf(r * 1.15, 2.2, t)
			var a := braccio + 2.6 * log(d / r) + caso.randf_range(-0.25, 0.25) + angolo
			var p := Vector3(cos(a) * d, caso.randfn(0.0, 0.05 + 0.08 * t), sin(a) * d)
			var colore := azzurro.lerp(Color.WHITE, 0.4 * (1.0 - t)).lerp(Stile.C_PANNELLO, 0.55 * t)
			PezziDelleImmagini.cono(luce, p + p.normalized() * 0.04, p - p.normalized() * 0.12, 0.035, colore)
	else:
		# Il fantasma della stella: un guscio rado dove c'era la sua superficie, i grumi che cadono, ognuno una scia
		# corta che punta al centro, piu spenti fuori.
		for k in 320:
			var dir := PezziDelleImmagini.direzione(caso)
			var d := 2.15 * pow(caso.randf_range(0.55, 1.0), 0.6)
			var p := (dir * d).rotated(Vector3.UP, angolo)
			if p.x > 0.0 and p.z > 0.0:
				continue
			var colore := azzurro.lerp(Stile.C_PANNELLO, lerpf(0.05, 0.55, d / 2.15))
			PezziDelleImmagini.cono(luce, p - p.normalized() * 0.18, p, 0.045, colore)
	PezziDelleImmagini.aggiungi(radice, st)
	PezziDelleImmagini.aggiungi(radice, luce)
	return radice


## La binaria a raggi X, come a schermo (R-COS-956): la supergigante blu della stella molto massiccia (R-COS-890) a
## sinistra, e la stella di neutroni accanto, a circa due raggi della stella dal suo centro, come Vela X-1. Il vento a
## grumi esce dalla stella in tutte le direzioni; la parte che passa vicino alla stella di neutroni piega verso di lei;
## davanti a lei l'onda d'urto ad arco, dietro la scia; i due poli brillano viola, dove la materia cade e fa i raggi X.
## Licenza: i raggi X non si vedono; la stella di neutroni e disegnata molto piu grande di quanto e.
static func binaria_a_raggi_x(angolo: float) -> Node3D:
	var radice := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var raggio := 1.3
	var stella := PezziDelleImmagini.sullo_schermo(-1.05, 0.05, 0.0)
	PezziDelleImmagini.sfera(st, stella, raggio, Stella.COLORI_DELLA_STELLA_AZZURRA, 2, 7, 0.03)
	var distanza := 1.9 * raggio
	var lei := PezziDelleImmagini.sullo_schermo(-1.05 + distanza, 0.05, 0.0)
	var verso_la_stella := PezziDelleImmagini.sullo_schermo(-1.0, 0.0, 0.0)
	var su := PezziDelleImmagini.sullo_schermo(0.0, 1.0, 0.0)
	var caso := RandomNumberGenerator.new()
	caso.seed = 45
	var grumi := []
	# Il vento: grumi in tutte le direzioni, sempre piu radi e piu spenti andando fuori. Nel giro scorrono verso fuori.
	for k in 150:
		var dir := PezziDelleImmagini.direzione(caso)
		var f := fposmod(caso.randf() + angolo / TAU, 1.0)
		var p := stella + dir * raggio * (1.05 + 0.75 * f)
		grumi.append([p, 0.045 * (1.0 - 0.5 * f), C_VENTO.lerp(Stile.C_PANNELLO, 0.2 + 0.5 * f)])
	# La parte catturata: grumi dalla superficie verso la stella di neutroni, su una curva.
	for k in 26:
		var f := fposmod(caso.randf() + angolo / TAU, 1.0)
		var scarto := caso.randf_range(-0.5, 0.5)
		var partenza := stella - verso_la_stella * raggio * 0.98 + su * scarto * raggio * 0.6
		var controllo := partenza.lerp(lei, 0.5) + su * scarto * 0.3
		var p := partenza.lerp(controllo, f).lerp(controllo.lerp(lei, f), f)
		grumi.append([p, 0.05 - 0.02 * f, C_VENTO.lerp(Color.WHITE, 0.3 * f)])
	# La scia: dietro la stella di neutroni, in basso, nel verso opposto al moto dell'orbita.
	for k in 10:
		var q := float(k + 1) / 10.0
		grumi.append([lei - su * 0.9 * q - verso_la_stella * 0.25 * q * q, 0.07 * (1.0 - q) + 0.025,
			C_VENTO.lerp(Stile.C_PANNELLO, 0.2 + 0.5 * q)])
	PezziDelleImmagini.metti_le_stelle(radice, grumi)
	# L'onda d'urto: un arco davanti alla stella di neutroni, dalla parte della stella.
	var arco := []
	for i in 17:
		var a := lerpf(-1.1, 1.1, i / 16.0)
		arco.append(lei + (verso_la_stella * cos(a) + su * sin(a)) * 0.3)
	PezziDelleImmagini.linea(st, arco, 0.04, C_VENTO.lightened(0.2))
	# La stella di neutroni con il suo alone, e i due poli viola sull'asse magnetico storto.
	for alone in [[0.24, 0.3], [0.17, 0.55]]:
		PezziDelleImmagini.disco_verso_la_camera(st, lei, float(alone[0]), 0.3, Stile.C_PANNELLO.lerp(C_STELLA_DI_NEUTRONI, float(alone[1])))
	PezziDelleImmagini.sfera(st, lei, 0.09, PezziDelleImmagini.toni(C_STELLA_DI_NEUTRONI), 1, 3, 0.0)
	var asse := (su * cos(0.5) + verso_la_stella * sin(0.5)).rotated(Vector3.UP, angolo * 2.0) * 0.12
	for polo in [1.0, -1.0]:
		PezziDelleImmagini.disco_verso_la_camera(st, lei + asse * polo, 0.11, 0.15, Stile.C_PANNELLO.lerp(C_RAGGI_X, 0.6))
		PezziDelleImmagini.sfera(st, lei + asse * polo * 1.1, 0.035, PezziDelleImmagini.toni(C_RAGGI_X.lightened(0.4)), 1, 4, 0.0)
	PezziDelleImmagini.aggiungi(radice, st)
	return radice
