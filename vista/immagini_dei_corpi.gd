class_name ImmaginiDeiCorpi
extends RefCounted
## La famiglia Corpo (R-COS-1300): una sfera con i suoi colori, la sua misura e i suoi accessori. Le nane bianche,
## la stella di neutroni e la pulsar (R-COS-1303), e i pianeti con la Terra accanto e lo spicchio con gli strati
## (R-COS-1345); dalla sessione voci-destini-1-3 la nana bruna e la nana rossa con Giove accanto (R-COS-1434), la
## magnetar con le linee del campo e il brillamento di nana rossa (R-COS-1435).

## Le tavolozze dei corpi: sei toni dal lato in ombra a quello in piena luce, come quelle della stella.
const TAVOLOZZE := {
	# La nana bianca giovane e calda: #98B4FF a 100.000 K (F-COS-1219), sulle facce in piena luce.
	"nana_bianca": [Color("#46578a"), Color("#6378b8"), Color("#7f98e6"), Color("#98b4ff"),
		Color("#bccfff"), Color("#e3ebff")],
	# La stella di neutroni: lo stesso azzurro, perche e ancora piu calda (F-COS-1359, R-COS-1303).
	"stella_di_neutroni": [Color("#46578a"), Color("#6378b8"), Color("#7f98e6"), Color("#98b4ff"),
		Color("#bccfff"), Color("#e3ebff")],
	# Dentro le nane bianche, nello spicchio tolto: il colore del nucleo di carbonio e ossigeno della stella
	# intermedia in sezione (R-COS-871, lo strato ricco di ossigeno di R-COS-783) e il rosa del neon (R-COS-783).
	"carbonio_e_ossigeno": [Color("#7a4a14"), Color("#a8661c"), Color("#d68a2e"), Color("#ffb44c"),
		Color("#ffc977"), Color("#ffdea6")],
	"ossigeno_neon_magnesio": [Color("#6e1f42"), Color("#9a2c5c"), Color("#cc4078"), Color("#ff5f9e"),
		Color("#ff8cb9"), Color("#ffb8d4")],
	# La Nana bianca di elio, quella che lascia una nana rossa piccola alla fine: quando nasce la stella e arrivata al
	# massimo a circa 5800 K, come il Sole (Laughlin, Bodenheimer e Adams 1997); il bianco caldo e una Deduzione dalla
	# temperatura (docs/cosmo/02-fatti-strato-2-capitolo-7.md, i fatti delle voci del finale).
	"nana_di_elio": [Color("#61584c"), Color("#8a7d6c"), Color("#b8a790"), Color("#ffe8c8"), Color("#ffedd3"),
		Color("#fff2df")],
	# Dentro la Nana bianca di elio: il colore dell'elio della stella in sezione (stella.gd, COLORI_DEGLI_ELEMENTI).
	"elio": [Color("#5a2c13"), Color("#7f3f1b"), Color("#aa5424"), Color("#ec7432"), Color("#f0905b"), Color("#f4ae88")],
	# La Nana nera: non manda piu luce che si veda (fatti in docs/cosmo/02-fatti-strato-2.md). Licenza della sua regola
	# (sessione 9b-17): il gioco la disegna appena illuminata, come da una luce lontana, perche si veda la sua forma sulla lastra; dentro il
	# carbonio e l'ossigeno della nana bianca da cui viene, spenti.
	"nana_nera": [Color("#0b0a0c"), Color("#121014"), Color("#19161b"), Color("#221e25"), Color("#2c2730"),
		Color("#38313c")],
	"carbonio_e_ossigeno_freddo": [Color("#331f08"), Color("#472b0c"), Color("#5a3a13"), Color("#6b4c20"),
		Color("#6b5432"), Color("#6b5d46")],
	# Le nane dei capitoli 1-3 (sessione voci-destini-1-3). La nana rossa: una stella di circa 3000 K come Proxima
	# Centauri, #FFA349 nella tabella 5 di Harre e Heller 2021, in RGB lineare, che in sRGB e #FFC482, arancione
	# chiaro (F-COS-1830, in docs/cosmo/02-fatti-capitolo-2.md).
	"nana_rossa": [Color("#644b2f"), Color("#8c6a44"), Color("#b98d5c"), Color("#ffc482"), Color("#ffcc99"),
		Color("#ffd8b4")],
	# La nana bruna giovane, che brucia il deuterio a 2000-3000 K: l'arancione della nube troppo piccola a schermo
	# (R-COS-887, stella.gd, COLORI_DEL_BAGLIORE; F-COS-904, F-COS-905, F-COS-1830).
	"nana_bruna": [Color("#563b23"), Color("#7e5937"), Color("#ae7b4f"), Color("#d79a63"), Color("#ffb777"),
		Color("#ffc9a0")],
	# La nana bruna fredda, dopo miliardi di anni: il magenta scuro dei modelli, per il sodio e il potassio che
	# assorbono il verde (Ipotesi). Resta per confrontare nella galleria, con "pelle" "nana_bruna_fredda".
	"nana_bruna_fredda": [Color("#34162c"), Color("#4b1f3f"), Color("#632a54"), Color("#8a3a74"), Color("#a16190"),
		Color("#bb8dae")],
	# Dentro le nane rossa e bruna, che sono tutte rimescolate: l'idrogeno della stella in sezione
	# (stella.gd, COLORI_DEGLI_ELEMENTI).
	"idrogeno": [Color("#461810"), Color("#632317"), Color("#842e1e"), Color("#b8402a"), Color("#c66655"),
		Color("#d69083")],
	# L'ombra del buco nero: quasi nera, con le facce appena distinte.
	"ombra": [Color("#020306"), Color("#04060b"), Color("#070a12"), Color("#0a0e19"),
		Color("#0d1220"), Color("#111827")],
}
## Il viola delle linee del campo della magnetar, lo stesso della scena della Supernova magnetorotazionale
## (esplosione_del_banco.gd, C_CAMPO): un colore del gioco, perche il campo non si vede (R-COS-954).
const C_CAMPO := Color("#c39bff")
## La luce del brillamento, come l'evento a schermo (eventi_a_schermo.gd, C_BRILLAMENTO): a 9000-14.000 K,
## #849FFF in Harre e Heller 2021, in RGB lineare, che in sRGB e #B5CDFF (F-COS-908, F-COS-1830).
const C_BRILLAMENTO := Color("#b5cdff")
## I fasci della pulsar. Licenza di R-COS-1303: si vedono soprattutto nelle onde radio (F-COS-1360); il gioco li
## disegna come luce.
const FASCIO := Color("#b9cff0")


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
## corpo. Licenza (R-COS-954): il campo non si vede, e il gioco lo disegna con le linee di un dipolo, del viola della
## scena della Supernova magnetorotazionale (esplosione_del_banco.gd).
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

## La pelle dei pianeti: i colori delle facce in piena luce, a macchie, o con "fasce" dal polo all'equatore.
## Licenza: degli esopianeti il colore non si vede, tranne pochi casi; il gioco usa i pianeti del Sistema Solare
## che gli somigliano (F-COS-1538, F-COS-1539); i Giove caldi sono scuri, come dicono le misure (F-COS-1540).
const PELLI := {
	"roccia": [Color("#9a8b7c"), Color("#8c7d70"), Color("#a69684"), Color("#7f7266")],
	"roccia_scura": [Color("#7a6a5e"), Color("#6c5e54"), Color("#86766a"), Color("#5f544c")],
	"roccia_grigia": [Color("#8d8d94"), Color("#7e7e86"), Color("#9a9aa0")],
	"mini_nettuno": [Color("#bcd6e8"), Color("#c9dfee"), Color("#b0cde2")],
	"nettuniano": [Color("#9ccfdc"), Color("#8fc6d6"), Color("#a8d6e2")],
	"gigante": [Color("#a89a86"), Color("#d8c4a2"), Color("#b5825c"), Color("#eadbc0"), Color("#c08f66"),
		Color("#f0e4cc"), Color("#c99a70")],
	"saturniano": [Color("#c9b78f"), Color("#dccb9f"), Color("#cbb382"), Color("#e6d7ae"), Color("#d4c08f")],
	# I Giove caldi riflettono poco: di solito sono scuri (WASP-12b quasi nero).
	"giove_caldo": [Color("#3d3634"), Color("#4c403a"), Color("#342d2c"), Color("#584840"), Color("#433834")],
	"oceano": [Color("#235f9c"), Color("#2b6dac"), Color("#1d548c"), Color("#2b6dac"), Color("#dfe7ef")],
	"errante": [Color("#46505f"), Color("#3e4756"), Color("#4e5868")],
	"terra": [Color("#2f6fb6"), Color("#2f6fb6"), Color("#3b7dc4"), Color("#2f6fb6"), Color("#6d8a52"), Color("#dfe6ee")],
	# I corpi del Sistema Solare (sessione 9b-11), con i colori con cui si vedono: i fatti delle immagini del Sistema
	# Solare, in docs/cosmo/02-fatti-strato-2-capitolo-6.md. Un colore che si ripete pesa di piu nelle macchie.
	"mercurio": [Color("#8f8478"), Color("#7d7268"), Color("#9c9186"), Color("#857a70")],
	"venere": [Color("#efe6d2"), Color("#e2cfa6"), Color("#e8dcc0"), Color("#d9b77e"), Color("#e6d2aa"), Color("#efe2c6")],
	"marte": [Color("#b5583a"), Color("#a04a30"), Color("#c4734a"), Color("#8a4a34"), Color("#c99a6a"), Color("#b5583a")],
	"urano": [Color("#b4dde2"), Color("#a9d6dc"), Color("#bfe3e6")],
	"nettuno": [Color("#9fc4dc"), Color("#94bcd8"), Color("#a8cce2")],
	"luna": [Color("#9a9a96"), Color("#8c8c88"), Color("#a6a6a2"), Color("#6f6f6c"), Color("#9a9a96")],
	"cerere": [Color("#5e5c5a"), Color("#56534f"), Color("#666462")],
	"plutone": [Color("#c9a789"), Color("#a97b5b"), Color("#8a5a40"), Color("#bf9a7c")],
	"haumea": [Color("#d8d8dc"), Color("#cfd0d6"), Color("#e2e2e6")],
	"makemake": [Color("#b88a6a"), Color("#a87a5c"), Color("#c49a7a")],
	"eris": [Color("#e6e6e8"), Color("#dcdce0"), Color("#efeff1")],
	"ganimede": [Color("#7f7468"), Color("#8a7f74"), Color("#b4a898"), Color("#c2b8aa"), Color("#b4a898")],
	"titano": [Color("#d9a050"), Color("#cf9446"), Color("#e0aa5c")],
	"encelado": [Color("#f2f4f6"), Color("#e8ecf0"), Color("#f6f8fa")],
	"europa": [Color("#e6dccc"), Color("#dcd0be"), Color("#e9e0d2"), Color("#b07a56"), Color("#e6dccc")],
	"io": [Color("#e8d060"), Color("#e8d060"), Color("#d8a040"), Color("#c06030"), Color("#f0ecd0"), Color("#3a3028")],
	"tritone": [Color("#e0cfc8"), Color("#d4c0b8"), Color("#c9b0a6"), Color("#e8dcd6")],
}
## Le macchie che si riconoscono: la calotta del polo nord di Marte, il sale chiaro di Cerere, il cuore chiaro di Plutone.
const PELLI_DELLE_ZONE := {
	"ghiaccio_bianco": [Color("#f0f0ee"), Color("#e6e8ea")],
	"sale": [Color("#e8e8e6")],
	"cuore": [Color("#ece2d4"), Color("#e4d8c8")],
}
## I granelli dei getti di Encelado: ghiaccio, appena azzurro.
const C_GETTI := Color("#dfeaf4")
## Gli strati nello spicchio tolto. Gli elementi hanno il colore della stella in sezione (stella.gd): il ferro del
## nucleo, il silicio della roccia, l'idrogeno e l'elio del gas; i ghiacci e l'acqua quello del ghiaccio del disco.
const STRATI := {
	"mantello": Color("#e8c98a"), # la roccia di silicati: il silicio con l'ossigeno e il magnesio
	"magma": Color("#ff7a2e"),
	"nucleo_liquido": Color("#8f9bb6"), # il ferro fuso
	"nucleo_di_ferro": Color("#b8c2d8"),
	"idrogeno_ed_elio": Color("#d05a2e"),
	"idrogeno_metallico": Color("#9a3a22"),
	"nucleo_diluito": Color("#c99070"),
	"ghiacci_fluidi": Color("#7fc0e8"),
	"ghiaccio_caldo": Color("#a9dcff"),
	"acqua": Color("#3f86c8"),
	# Il Sole: la zona convettiva e la radiativa sono di idrogeno, come lo strato di fuori della stella in sezione;
	# il nucleo, dove l'idrogeno fonde in elio, ha il colore dell'elio (stella.gd, COLORI_DEGLI_ELEMENTI).
	"zona_convettiva": Color("#d05a2e"),
	"zona_radiativa": Color("#b8402a"),
	"nucleo_del_sole": Color("#ec7432"),
	# Il ghiaccio dei pianeti nani e delle lune, e la crosta di ghiaccio e sali di Cerere.
	"ghiaccio": Color("#cfe6f8"),
	"ghiaccio_e_sali": Color("#b9c4cc"),
}
## Il magma che brilla da se sul lato della stella (F-COS-1543, una Deduzione: il colore lo sceglie il gioco), e la
## stella piccola e rossa della coppia.
const C_LAVA := Color("#ff7a2e")
const STELLA_ROSSA := [Color("#5a1c12"), Color("#7c2616"), Color("#a6361e"), Color("#d04c28"), Color("#e86c3e"),
	Color("#f59c6e")]
const C_ORBITA := Color("#4a5d8f")
## Il lato di giorno di un Giove caldo, a quasi 3.000 gradi, che brilla appena del suo calore. Licenza: il colore lo
## sceglie il gioco.
const C_CALORE := Color("#c4482a")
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
			caso.randf_range(0.025, 0.05), Color("#c9d4ee") if caso.randf() < 0.7 else ImmaginiDelleGalassie.C_STELLE_VECCHIE])
	PezziDelleImmagini.metti_le_stelle(radice, stelle)
