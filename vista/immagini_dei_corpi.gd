class_name ImmaginiDeiCorpi
extends RefCounted
## La famiglia Corpo (R-COS-1300): una sfera con i suoi colori, la sua misura e i suoi accessori. Le nane bianche,
## la stella di neutroni e la pulsar (R-COS-1303), e i pianeti con la Terra accanto e lo spicchio con gli strati
## (R-COS-1345); dalla sessione voci-destini-1-3 la nana bruna e la nana rossa con Giove accanto (R-COS-1434), la
## magnetar con le linee del campo e il brillamento di nana rossa (R-COS-1435).

## Le tavolozze dei corpi: sei toni dal lato in ombra a quello in piena luce, come quelle della stella. I colori, con i
## loro fatti, stanno in colori_degli_oggetti.gd. Dentro le nane bianche, nello spicchio tolto, il carbonio e
## l'ossigeno o il neon (R-COS-871, R-COS-2092); dentro le nane rossa e bruna, tutte rimescolate, l'idrogeno. La Nana
## bianca di elio e la Nana nera sono quelle del finale; la nana bruna fredda resta per confrontare nella galleria, con
## "pelle" "nana_bruna_fredda".
const TAVOLOZZE := {
	"nana_bianca": ColoriDegliOggetti.TAVOLOZZA_DELLA_NANA_BIANCA,
	# La stella di neutroni: lo stesso azzurro (R-COS-1303).
	"stella_di_neutroni": ColoriDegliOggetti.TAVOLOZZA_DELLA_NANA_BIANCA,
	"carbonio_e_ossigeno": ColoriDegliOggetti.TAVOLOZZA_DEL_CARBONIO_E_OSSIGENO,
	"ossigeno_neon_magnesio": ColoriDegliOggetti.TAVOLOZZA_DELL_OSSIGENO_NEON_MAGNESIO,
	"nana_di_elio": ColoriDegliOggetti.TAVOLOZZA_DELLA_NANA_DI_ELIO,
	"elio": ColoriDegliOggetti.TAVOLOZZA_DELL_ELIO,
	"nana_nera": ColoriDegliOggetti.TAVOLOZZA_DELLA_NANA_NERA,
	"carbonio_e_ossigeno_freddo": ColoriDegliOggetti.TAVOLOZZA_DEL_CARBONIO_E_OSSIGENO_FREDDO,
	"nana_rossa": ColoriDegliOggetti.TAVOLOZZA_DELLA_NANA_ROSSA,
	"nana_bruna": ColoriDegliOggetti.STELLA_NANA_BRUNA,
	"nana_bruna_fredda": ColoriDegliOggetti.TAVOLOZZA_DELLA_NANA_BRUNA_FREDDA,
	"idrogeno": ColoriDegliOggetti.TAVOLOZZA_DELL_IDROGENO,
	"ombra": ColoriDegliOggetti.TAVOLOZZA_DELL_OMBRA,
}
## Le linee del campo della magnetar, del colore di onde, campo e fasci (R-GEN-524).
const C_CAMPO := ColoriDegliOggetti.CAMPO_MAGNETICO
## La luce del brillamento, come l'evento a schermo.
const C_BRILLAMENTO := ColoriDegliOggetti.BRILLAMENTO_DI_NANA_ROSSA
## I fasci della pulsar (R-COS-1303).
const FASCIO := ColoriDegliOggetti.FASCIO_DELLA_PULSAR


## Un corpo: una sfera a facce piatte. Con "dentro", lo spicchio che guarda la camera e tolto e dentro si vede la
## materia di cui e fatto, come nella stella in sezione (R-COS-776). Con "fasci" e una pulsar: due coni di luce
## lungo l'asse magnetico, storto rispetto all'asse di rotazione (i fatti sulle pulsar, in 02-fatti-album.md), che
## nel giro spazzano il cielo.
static func corpo(forma: Dictionary) -> Node3D:
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var fasci: bool = forma.get("fasci", false)
	var raggio := 1.0 if fasci else 1.9
	if forma.get("campo", false):
		raggio = 0.62
	if forma.get("brillamento", false):
		raggio = 1.45
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dentro: String = forma.get("dentro", "")
	# Con lo spicchio tolto la pelle e meno mossa, perche il bordo del taglio, che e tondo, la tocchi tutta.
	PezziDelleImmagini.sfera(st, Vector3.ZERO, raggio, TAVOLOZZE[forma["pelle"]], 2, 3, 0.02 if dentro != "" else 0.05, dentro != "")
	if dentro != "":
		PezziDelleImmagini.taglio(st, raggio, TAVOLOZZE[dentro], TAVOLOZZE[forma["pelle"]])
	var sfera := MeshInstance3D.new()
	sfera.mesh = PezziDelleImmagini.chiudi(st)
	# Una sfera con lo spicchio tolto non gira: lo spicchio deve guardare la camera, come nella stella.
	(radice if dentro != "" else gira).add_child(sfera)
	if fasci:
		var asse := Vector3(sin(deg_to_rad(30.0)), cos(deg_to_rad(30.0)), 0.0)
		var fs := SurfaceTool.new()
		fs.begin(Mesh.PRIMITIVE_TRIANGLES)
		for verso in [1.0, -1.0]:
			PezziDelleImmagini.cono(fs, asse * verso * 0.9, asse * verso * 2.3, 0.4, FASCIO)
		var fascio := MeshInstance3D.new()
		fascio.mesh = PezziDelleImmagini.chiudi(fs)
		gira.add_child(fascio)
	if forma.get("campo", false):
		linee_del_campo(gira, raggio, Vector3(sin(deg_to_rad(30.0)), cos(deg_to_rad(30.0)), 0.0), [1.5, 2.3, 3.4])
	if forma.get("brillamento", false):
		_brillamento(radice, raggio, 0.02 if dentro != "" else 0.05)
	if forma.get("confronto", "") == "giove":
		return _con_giove_accanto(radice, raggio, float(forma.get("raggio_in_giovi", 1.0)))
	return radice


## Il corpo con Giove accanto nella stessa scala, a destra, appoggiati alla stessa riga, come i corpi del Sistema
## Solare (R-COS-1369): la fila e centrata e larga quanto quella. "raggio_in_giovi" e il raggio del corpo in raggi di
## Giove. Il corpo, che e costruito con il raggio "raggio", si rimpicciolisce.
static func _con_giove_accanto(corpo: Node3D, raggio: float, raggio_in_giovi: float) -> Node3D:
	var radice := Node3D.new()
	var rg := minf((LARGHEZZA_DELLA_FILA - SPAZIO_NELLA_FILA) / (2.0 * (raggio_in_giovi + 1.0)),
		RAGGIO_DEL_PIANETA / maxf(raggio_in_giovi, 1.0))
	var rc := rg * raggio_in_giovi
	var riga := -maxf(rc, rg)
	var x := -(2.0 * (rc + rg) + SPAZIO_NELLA_FILA) / 2.0 + rc
	corpo.scale = Vector3.ONE * rc / raggio
	corpo.position = PezziDelleImmagini.sullo_schermo(x, riga + rc, 0.0)
	radice.add_child(corpo)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_superficie(st, rg, {"pelle": "gigante", "fasce": true}, PezziDelleImmagini.LUCE, 0.0)
	var giove := PezziDelleImmagini.aggiungi(radice, st)
	giove.position = PezziDelleImmagini.sullo_schermo(x + rc + SPAZIO_NELLA_FILA + rg, riga + rg, 0.0)
	return radice


## Le linee del campo della magnetar: quelle di un dipolo, r = L sen²θ, chiuse da un polo all'altro, in sei piani attorno
## all'asse magnetico, che e storto rispetto a quello di rotazione come nella pulsar. "grandezze" sono le L, in raggi del
## corpo. Licenza (R-COS-954): il campo non si vede, e il gioco lo disegna con le linee di un dipolo, in viola.
static func linee_del_campo(padre: Node3D, raggio: float, asse: Vector3, grandezze: Array) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := Basis(Vector3.UP.cross(asse).normalized(), Vector3.UP.angle_to(asse)) if asse != Vector3.UP else Basis.IDENTITY
	for k in grandezze.size():
		var l: float = float(grandezze[k]) * raggio
		# Dove la linea esce dalla superficie: sen²θ = raggio / L.
		var t0 := asin(sqrt(raggio / l))
		for piano in 4:
			var phi := TAU * piano / 4.0 + 0.4 * k
			var punti := []
			for i in 33:
				var theta := lerpf(t0, PI - t0, i / 32.0)
				var r := l * sin(theta) * sin(theta)
				punti.append(base * Vector3(r * sin(theta) * cos(phi), r * cos(theta), r * sin(theta) * sin(phi)))
			PezziDelleImmagini.linea(st, punti, 0.035, C_CAMPO.darkened(0.12 * k))
	PezziDelleImmagini.aggiungi(padre, st)


## Il brillamento di una nana rossa, come l'evento a schermo (R-COS-886): sul bordo in alto a sinistra una macchia
## bianca azzurra con un arco di gas acceso sopra, e attorno alla stella l'alone dello stesso colore, che dice la luce
## che sale di colpo. Il colore e quello del brillamento a 9000-14.000 K (eventi_a_schermo.gd, C_BRILLAMENTO).
static func _brillamento(radice: Node3D, raggio: float, scarto: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# L'alone, dietro la stella: dischi verso la camera, sempre meno forti andando fuori.
	for anello in [[2.25, 0.3], [1.95, 0.5], [1.7, 0.72]]:
		PezziDelleImmagini.disco_verso_la_camera(st, Vector3.ZERO, raggio * float(anello[0]) / 1.45, 2.0,
			Stile.C_PANNELLO.lerp(C_BRILLAMENTO, float(anello[1])))
	# Dove si accende: un punto della superficie in alto a sinistra, un po' girato verso la camera.
	var dove := (PezziDelleImmagini.sullo_schermo(-0.62, 0.6, 0.0).normalized() * 0.85
		+ PezziDelleImmagini.verso_la_camera() * 0.5).normalized()
	var di_lato := dove.cross(PezziDelleImmagini.verso_la_camera()).normalized()
	# Le facce della stella attorno a quel punto, le stesse della sfera (stesso seme), appena piu fuori.
	for f in PezziDelleImmagini.facce_della_sfera(raggio, 2, 3, scarto):
		var vicino := (f[3] as Vector3).normalized().dot(dove)
		if vicino < 0.86:
			continue
		st.set_color(C_BRILLAMENTO.lerp(Color.WHITE, clampf((vicino - 0.86) / 0.14, 0.0, 1.0) * 0.7))
		for v in [f[0], f[1], f[2]]:
			st.add_vertex(v * 1.01)
	# L'arco: il gas acceso che segue il campo, da un piede all'altro, alto meta del raggio.
	for k in 3:
		var punti := []
		for i in 25:
			var t := i / 24.0
			var d := dove.rotated(di_lato.cross(dove).normalized(), lerpf(-0.22, 0.22, t) * (1.0 - 0.18 * k))
			punti.append(d * raggio * (1.0 + (0.5 - 0.1 * k) * sin(PI * t)))
		PezziDelleImmagini.linea(st, punti, 0.07 - 0.015 * k, C_BRILLAMENTO.lerp(Color.WHITE, 0.25 * k))
	PezziDelleImmagini.aggiungi(radice, st)

## La pelle dei pianeti, le macchie che si riconoscono, gli strati dentro e gli altri colori dei corpi (R-GEN-512):
## stanno con i loro fatti in colori_degli_oggetti.gd.
const PELLI := ColoriDegliOggetti.PELLI
const PELLI_DELLE_ZONE := ColoriDegliOggetti.PELLI_DELLE_ZONE
const C_GETTI := ColoriDegliOggetti.GETTI_DI_ENCELADO
const STRATI := ColoriDegliOggetti.INTERNI
## Il magma che brilla sul lato della stella, e la nana rossa, la stella piccola della coppia.
const C_LAVA := ColoriDegliOggetti.LAVA
const STELLA_ROSSA := ColoriDegliOggetti.STELLA_NANA_ROSSA
const C_ORBITA := Color("#4a5d8f")
## Il lato di giorno di un Giove caldo, che brilla del suo calore (R-GEN-529).
const C_CALORE := ColoriDegliOggetti.CALORE_DEL_GIOVE_CALDO
## Il raggio nel riquadro del pianeta che lo riempie.
const RAGGIO_DEL_PIANETA := 1.9


## Il raggio, in raggi terrestri, del pianeta piu grande dell'album: con la misura vera riempie il riquadro.
static func _raggio_piu_grande() -> float:
	var r := 1.0
	for f in FormeDelleVoci.FORME_DEI_PIANETI.values():
		r = maxf(r, float(f.get("raggio", 0.0)))
	return r


## Un pianeta (R-COS-1300, famiglia Corpo): una sfera con la sua pelle e, con lo spicchio tolto, gli strati di cui e
## fatto, e gli accessori che dicono dove sta. Con la misura "piena" riempie il riquadro, e accanto c'e la Terra nella
## stessa scala; con la "vera" e grande quanto lo e, e il piu grande dell'album riempie il riquadro. Nel giro gira su
## se stesso, con lo spicchio davanti; attorno a due stelle o alla pulsar avanza anche sull'orbita. I corpi del Sistema
## Solare (quelli con "confronto") stanno in fila con i corpi accanto, tutti nella stessa scala, centrati nel riquadro.
static func pianeta(forma: Dictionary, angolo: float) -> Node3D:
	if forma.has("confronto"):
		return _corpo_del_sistema_solare(forma, angolo)
	var radice := Node3D.new()
	var vera: bool = forma.get("misura", "piena") == "vera"
	var raggio_terrestre := float(forma["raggio"])
	var r := RAGGIO_DEL_PIANETA * (raggio_terrestre / _raggio_piu_grande() if vera else 1.0)
	var dove := Vector3.ZERO
	var luce := PezziDelleImmagini.LUCE
	var terra_accanto := not vera and raggio_terrestre > 1.2
	if forma.get("stella_vicina", false):
		# La stella grande a sinistra, dietro: il pianeta le sta vicinissimo, e la luce viene da lei.
		var stella := PezziDelleImmagini.sullo_schermo(-3.3, 0.55, 2.2)
		var ss := SurfaceTool.new()
		ss.begin(Mesh.PRIMITIVE_TRIANGLES)
		PezziDelleImmagini.sfera(ss, stella, 2.1, Stella.COLORI_DELLA_STELLA, 2, 5, 0.03)
		PezziDelleImmagini.aggiungi(radice, ss)
		if not vera:
			r = 1.5
		dove = PezziDelleImmagini.sullo_schermo(0.7, -0.15, 0.0)
		luce = stella - dove
	elif forma.get("due_stelle", false):
		dove = _due_stelle(radice, angolo)
		terra_accanto = false
		if not vera:
			r = 0.72
	elif forma.get("pulsar", false):
		dove = _pulsar_e_orbite(radice, angolo)
		terra_accanto = false
		if not vera:
			r = 0.42
	if forma.get("buio", false):
		stelle_lontane(radice)
	var il_pianeta := Node3D.new()
	il_pianeta.position = dove
	radice.add_child(il_pianeta)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_superficie(st, r, forma, luce, angolo)
	if forma.get("taglio", false):
		_taglio_a_strati(st, r, forma["strati"])
	PezziDelleImmagini.aggiungi(il_pianeta, st)
	if terra_accanto:
		# La Terra nella stessa scala, a destra, appoggiata alla stessa riga del pianeta.
		var rt := r / raggio_terrestre
		var ts := SurfaceTool.new()
		ts.begin(Mesh.PRIMITIVE_TRIANGLES)
		_superficie(ts, rt, {"pelle": "terra"}, luce, angolo)
		var terra := PezziDelleImmagini.aggiungi(radice, ts)
		terra.position = dove + PezziDelleImmagini.sullo_schermo(r + 0.3 + rt, rt - r, 0.0)
	return radice


## Quanto e larga la fila dei corpi, nel riquadro della scheda, e lo spazio tra due corpi.
const LARGHEZZA_DELLA_FILA := 4.6
const SPAZIO_NELLA_FILA := 0.3


## Un corpo del Sistema Solare (sessione 9b-11, R-COS-1369): il corpo con lo spicchio e gli strati, e accanto, a destra, i corpi del
## confronto nella stessa scala, appoggiati alla stessa riga. Ai corpi piu grandi della Terra si mette accanto la Terra;
## ai piu piccoli, con il confronto "terra" (scelta di design), ancora la Terra, con "piccolo" la Luna, se sono piu grandi
## di lei. La fila e centrata e riempie il riquadro, e nessun corpo supera RAGGIO_DEL_PIANETA. Con gli anelli la fila
## conta anche la loro larghezza.
static func _corpo_del_sistema_solare(forma: Dictionary, angolo: float) -> Node3D:
	var radice := Node3D.new()
	var raggio := float(forma["raggio"])
	var accanto: Array = forma.get("accanto", [])
	if not forma.has("accanto"):
		if raggio > 1.2:
			accanto = ["Terra"]
		elif forma["confronto"] == "piccolo" and raggio < 1.0 and raggio > 0.3:
			accanto = ["Luna"]
		elif forma["confronto"] == "terra" and raggio < 1.0:
			accanto = ["Terra"]
	var anelli: String = forma.get("anelli", "") if forma.get("anelli_nel_pianeta", false) else ""
	var largo := 1.0
	if anelli != "":
		largo = ImmaginiDeiDischi.fuori_degli_anelli(anelli)
	# Quanto e larga la fila in raggi del corpo: il corpo (o i suoi anelli), e i corpi accanto.
	var in_raggi := 2.0 * largo
	for nome in accanto:
		in_raggi += 2.0 * float(FormeDelleVoci.FORME_DEL_SISTEMA_SOLARE[nome]["raggio"]) / raggio
	# Il corpo piu grande della fila, in raggi del corpo: nessuno supera RAGGIO_DEL_PIANETA.
	var il_piu_grande := 1.0
	for nome in accanto:
		il_piu_grande = maxf(il_piu_grande, float(FormeDelleVoci.FORME_DEL_SISTEMA_SOLARE[nome]["raggio"]) / raggio)
	var r := minf(RAGGIO_DEL_PIANETA / il_piu_grande, (LARGHEZZA_DELLA_FILA - SPAZIO_NELLA_FILA * accanto.size()) / in_raggi)
	var x := -(r * in_raggi + SPAZIO_NELLA_FILA * accanto.size()) / 2.0 + r * largo
	# La riga su cui si appoggiano: la fila sta al centro del riquadro anche in altezza.
	var riga := -r * il_piu_grande
	var luce := PezziDelleImmagini.LUCE
	var il_corpo := Node3D.new()
	il_corpo.position = PezziDelleImmagini.sullo_schermo(x, riga + r, 0.0)
	radice.add_child(il_corpo)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var assi: Vector3 = forma.get("assi", Vector3.ONE)
	_superficie(st, r, forma, luce, angolo)
	if forma.get("taglio", false):
		_taglio_a_strati(st, r, forma["strati"], assi)
	PezziDelleImmagini.aggiungi(il_corpo, st)
	if anelli != "":
		ImmaginiDeiDischi.anelli(il_corpo, anelli, r)
	if forma.get("getti", false):
		_getti(il_corpo, r)
	x += r * largo
	for nome in accanto:
		var f: Dictionary = FormeDelleVoci.FORME_DEL_SISTEMA_SOLARE[nome]
		var ra := r * float(f["raggio"]) / raggio
		x += SPAZIO_NELLA_FILA + ra
		var cs := SurfaceTool.new()
		cs.begin(Mesh.PRIMITIVE_TRIANGLES)
		_superficie(cs, ra, {"pelle": f["pelle"], "fasce": f.get("fasce", false)}, luce, angolo)
		var accanto_a := PezziDelleImmagini.aggiungi(radice, cs)
		accanto_a.position = PezziDelleImmagini.sullo_schermo(x, riga + ra, 0.0)
		x += ra
	return radice


## La superficie di un corpo del Sistema Solare, intero, senza lo spicchio: il pianeta al centro dei suoi anelli.
static func superficie_del_corpo(st: SurfaceTool, r: float, nome: String) -> void:
	var f: Dictionary = FormeDelleVoci.FORME_DEL_SISTEMA_SOLARE[nome]
	_superficie(st, r, {"pelle": f["pelle"], "fasce": f.get("fasce", false), "assi": f.get("assi", Vector3.ONE)},
		PezziDelleImmagini.LUCE, 0.0)


## I getti di Encelado: acqua e ghiaccio che escono dalle fratture del polo sud, una colonna di granelli che si apre
## verso il basso (dai fatti di Encelado, strato 2).
static func _getti(padre: Node3D, r: float) -> void:
	var caso := RandomNumberGenerator.new()
	caso.seed = 1311
	var granelli := []
	for i in 260:
		var s := pow(caso.randf(), 0.7)
		var p := Vector3(caso.randfn(0.0, 0.05 + 0.22 * s) * r, -r * (0.92 + 0.3 * s), caso.randfn(0.0, 0.05 + 0.22 * s) * r)
		granelli.append([p, r * lerpf(0.02, 0.012, s), C_GETTI if caso.randf() < 0.7 else C_GETTI.darkened(0.2)])
	PezziDelleImmagini.metti_le_stelle(padre, granelli)


## La superficie di un pianeta, a facce piatte: ogni faccia del colore della pelle, a macchie o a fasce, con il tono
## che le da la luce. Con la lava il magma brilla da se sul lato della stella; al buio i toni sono bassi e vicini. Una
## stella (il Sole) ha le facce dei colori della stella del gioco; "assi" stira la sfera, e le "zone" sono le macchie
## che si riconoscono, che girano con il corpo.
static func _superficie(st: SurfaceTool, r: float, forma: Dictionary, luce: Vector3, giro: float) -> void:
	var stella: bool = forma.get("stella", false)
	var pelle: Array = [] if stella else PELLI[forma["pelle"]]
	var caso := RandomNumberGenerator.new()
	caso.seed = hash(forma["pelle"])
	var fasce: bool = forma.get("fasce", false)
	var taglio: bool = forma.get("taglio", false)
	var assi: Vector3 = forma.get("assi", Vector3.ONE)
	var zone := []
	for z in forma.get("zone", []):
		var lat := deg_to_rad(float(z[0]))
		var lon := deg_to_rad(float(z[1]))
		zone.append([Vector3(cos(lat) * cos(lon), sin(lat), cos(lat) * sin(lon)).rotated(Vector3.UP, giro),
			cos(deg_to_rad(float(z[2]))), PELLI_DELLE_ZONE[z[3]]])
	for f in PezziDelleImmagini.facce_della_sfera(r, 3, 7, 0.012, giro, assi):
		# I numeri a caso si prendono sempre, anche per le facce tolte: cosi ogni faccia tiene il suo colore nel giro.
		var scelta := caso.randf()
		var magma := caso.randf()
		var mezzo: Vector3 = f[3]
		if taglio and mezzo.x > 0.0 and mezzo.z > 0.0:
			continue
		if stella:
			st.set_color(PezziDelleImmagini.colore_della_faccia(f[4], Stella.COLORI_DELLA_STELLA, luce))
			for v in [f[0], f[1], f[2]]:
				st.add_vertex(v)
			continue
		var base: Color
		if fasce:
			var u := mezzo / assi / r
			var lon := atan2(u.z, u.x) + giro
			var lat := absf(u.y + 0.05 * sin(lon * 3.0))
			base = pelle[clampi(int((1.0 - lat) * pelle.size()), 0, pelle.size() - 1)]
		else:
			base = pelle[int(scelta * pelle.size())]
		for z in zone:
			if (mezzo / assi).normalized().dot(z[0]) > z[1]:
				var colori: Array = z[2]
				base = colori[int(scelta * colori.size())]
		var toni := _toni_al_buio(base) if forma.get("buio", false) else PezziDelleImmagini.toni(base)
		var colore := PezziDelleImmagini.colore_della_faccia(f[4], toni, luce)
		if forma.get("calore", false):
			colore = colore.lerp(C_CALORE, clampf(f[4].dot(luce.normalized()), 0.0, 1.0) * 0.5)
		if forma.get("lava", false) and f[4].dot(luce.normalized()) > 0.3 and magma < 0.55:
			colore = C_LAVA.lightened(magma * 0.45)
		st.set_color(colore)
		for v in [f[0], f[1], f[2]]:
			st.add_vertex(v)


## Gli strati nelle due facce dello spicchio tolto, come la stella in sezione (R-COS-776): mezzi anelli dal fuori al
## centro, ognuno fino alla parte del raggio dei dati. La faccia di sinistra guarda la luce ed e piu chiara. Un corpo
## stirato ("assi") ha gli strati stirati come lui.
static func _taglio_a_strati(st: SurfaceTool, r: float, strati: Array, assi: Vector3 = Vector3.ONE) -> void:
	var pezzi := 16
	for faccia in [[Vector3(1, 0, 0), 2], [Vector3(0, 0, 1), 4]]:
		var verso: Vector3 = faccia[0]
		for k in strati.size():
			var fuori: float = float(strati[k][0]) * r * 0.99
			var dentro: float = float(strati[k + 1][0]) * r * 0.99 if k + 1 < strati.size() else 0.0
			st.set_color(PezziDelleImmagini.toni(STRATI[strati[k][1]])[faccia[1]])
			for i in pezzi:
				var a := -PI / 2.0 + PI * i / pezzi
				var b := -PI / 2.0 + PI * (i + 1) / pezzi
				var pa := verso * cos(a) + Vector3.UP * sin(a)
				var pb := verso * cos(b) + Vector3.UP * sin(b)
				for v in [pa * dentro, pa * fuori, pb * fuori, pa * dentro, pb * fuori, pb * dentro]:
					st.add_vertex(v * assi)


## Sei toni bassi e vicini, per un pianeta che nessuna stella illumina.
static func _toni_al_buio(colore: Color) -> Array:
	return [colore.darkened(0.5), colore.darkened(0.42), colore.darkened(0.34), colore.darkened(0.26),
		colore.darkened(0.18), colore.darkened(0.1)]


## Le due stelle della coppia, che girano attorno al loro centro, e l'orbita del pianeta attorno a tutte e due, come
## Kepler-16 (F-COS-295): la grande arancio e la piccola rossa, con le distanze in proporzione. Il pianeta sta
## sull'orbita, davanti a sinistra. Licenza: le stelle sono disegnate molto piu grandi di quanto sono.
static func _due_stelle(radice: Node3D, angolo: float) -> Vector3:
	var m := FormeDelleVoci.MISURE_DEI_PIANETI
	var orbita := 2.9
	var coppia := orbita * float(m["orbita_delle_due_stelle"]) / float(m["orbita_del_pianeta_delle_due_stelle"])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Il centro della coppia e piu vicino alla stella grande: le masse sono 0,69 e 0,20 del Sole.
	var verso := Vector3(cos(angolo), 0, sin(angolo))
	PezziDelleImmagini.sfera(st, verso * coppia * 0.2 / 0.89, 0.42, Stella.COLORI_DELLA_STELLA, 2, 15, 0.03)
	PezziDelleImmagini.sfera(st, -verso * coppia * 0.69 / 0.89, 0.2, STELLA_ROSSA, 1, 16, 0.03)
	cerchio(st, orbita)
	PezziDelleImmagini.aggiungi(radice, st)
	var t := deg_to_rad(110.0) + angolo * 41.0 / 229.0
	return Vector3(cos(t), 0, sin(t)) * orbita


## La pulsar con i due fasci, e le orbite dei suoi tre pianeti, come PSR B1257+12 (F-COS-301), in proporzione. Il
## pianeta della voce sta sulla seconda orbita, davanti; gli altri due sono piu piccoli. Licenza: la pulsar e i
## pianeti sono disegnati molto piu grandi di quanto sono.
static func _pulsar_e_orbite(radice: Node3D, angolo: float) -> Vector3:
	var m := FormeDelleVoci.MISURE_DEI_PIANETI
	var orbite: Array = m["orbite_della_pulsar"]
	var scala := 2.7 / float(orbite[2])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	PezziDelleImmagini.sfera(st, Vector3.ZERO, 0.26, TAVOLOZZE["stella_di_neutroni"], 1, 3, 0.04)
	var asse := Vector3(sin(deg_to_rad(30.0)), cos(deg_to_rad(30.0)), 0.0).rotated(Vector3.UP, angolo * 3.0)
	for verso in [1.0, -1.0]:
		PezziDelleImmagini.cono(st, asse * verso * 0.24, asse * verso * 1.5, 0.22, FASCIO)
	for o in orbite:
		cerchio(st, float(o) * scala)
	# I due pianeti che non sono della voce: piccoli e grigi, a facce.
	for i in [0, 2]:
		var t := deg_to_rad(200.0 + 70.0 * i) + angolo * pow(float(orbite[1]) / float(orbite[i]), 1.5)
		PezziDelleImmagini.sfera(st, Vector3(cos(t), 0, sin(t)) * float(orbite[i]) * scala, 0.12 if i == 0 else 0.3,
			PezziDelleImmagini.toni(PELLI["roccia_grigia"][1]), 1, 40 + i, 0.05)
	PezziDelleImmagini.aggiungi(radice, st)
	var tv := deg_to_rad(100.0) + angolo
	return Vector3(cos(tv), 0, sin(tv)) * float(orbite[1]) * scala


## Un cerchio sottile nel piano, l'orbita di un pianeta.
static func cerchio(st: SurfaceTool, raggio: float) -> void:
	st.set_color(C_ORBITA)
	for i in 96:
		var a := TAU * i / 96
		var b := TAU * (i + 1) / 96
		var pa := Vector3(cos(a), 0, sin(a))
		var pb := Vector3(cos(b), 0, sin(b))
		for v in [pa * (raggio - 0.012), pa * (raggio + 0.012), pb * (raggio + 0.012), pa * (raggio - 0.012),
				pb * (raggio + 0.012), pb * (raggio - 0.012)]:
			st.add_vertex(v)


## Qualche stella lontana dietro il pianeta errante, che non ha una stella sua.
static func stelle_lontane(radice: Node3D) -> void:
	var caso := RandomNumberGenerator.new()
	caso.seed = 1214
	var stelle := []
	for i in 46:
		stelle.append([PezziDelleImmagini.sullo_schermo(caso.randf_range(-7.0, 7.0), caso.randf_range(-2.6, 2.6), 3.0),
			caso.randf_range(0.025, 0.05),
			ColoriDegliOggetti.STELLE_LONTANE_NELL_ALBUM if caso.randf() < 0.7 else ImmaginiDelleGalassie.C_STELLE_VECCHIE])
	PezziDelleImmagini.metti_le_stelle(radice, stelle)
