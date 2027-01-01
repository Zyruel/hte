class_name ImmaginiDeiCorpi
extends RefCounted
## Le immagini dei pianeti, delle lune, dei pianeti nani e del Sole (R-COS-2359, R-COS-2364): corpi interi, a facce
## piccole come la pelle della stella della Run, che riempiono il riquadro. I colori sono quelli di ColoriDegliOggetti;
## il disegno della pelle (le fasce, i crateri, le crepe) segue i fatti delle immagini, e dove mancano e una Licenza.

const PELLI := ColoriDegliOggetti.PELLI
const RAGGIO := 1.06
const NUVOLE := Color("#f3f6ff")
const GRANA_DEL_SOLE := [Color("#e0702c"), ColoriDegliOggetti.SOLE, Color("#ffb04f"), Color("#ffd27a")]


## L'immagine di un corpo dalla sua forma (FormeDelleVoci), con cio che lo accompagna.
static func corpo(forma: Dictionary) -> Node3D:
	var s := Scultura.new(int(hash(forma["pelle"])) % 1000)
	var piano := Scultura.piano()
	var g: Node3D = piano[1]
	match forma.get("con", ""):
		"anelli":
			_con_gli_anelli(s, g, forma)
		"due_stelle":
			s.corpo(Scultura.parte("stella 0", g, Vector3(-0.62, 0.62, -0.4)), 0.36, ColoriDegliOggetti.STELLA[3], 0.5, 4)
			s.corpo(Scultura.parte("stella 1", g, Vector3(-0.08, 0.92, -0.2)), 0.16, ColoriDegliOggetti.NANA_ROSSA.darkened(0.12), 0.4, 3)
			pelle(s, Scultura.parte("corpo", g, Vector3(0.24, -0.3, 0.2)), 0.76, forma)
		"pulsar":
			var lontana := Scultura.parte("pulsar", g, Vector3(-0.66, 0.66, -0.5))
			s.corpo(lontana, 0.17, ColoriDegliOggetti.STELLA_DI_NEUTRONI_CHIARA, 0.5, 3)
			var asse := Scultura.asse(lontana, ASSE_DELLA_PULSAR.x, ASSE_DELLA_PULSAR.y)
			for verso in [0.0, PI]:
				s.getto(Scultura.nodo(asse, Vector3.ZERO, Vector3(verso, 0.0, 0.0)), 0.62, 0.13,
					ColoriDegliOggetti.STELLA_DI_NEUTRONI_CHIARA, ColoriDegliOggetti.FASCIO_DELLA_PULSAR, 0.15)
			pelle(s, Scultura.parte("corpo", g, Vector3(0.24, -0.26, 0.2)), 0.78, forma)
		"getti":
			_con_i_getti(s, g, forma)
		"fiamme":
			_il_sole(s, g)
		_:
			pelle(s, Scultura.parte("corpo", g, Vector3.ZERO, Vector3(0.25, 0.0, -0.3)), RAGGIO, forma)
	return piano[0]


## Da che parte del corpo sta una zona, dalla sua latitudine e longitudine.
static func posto_della_zona(zona: Array) -> Vector3:
	var lat := deg_to_rad(float(zona[0]))
	var lon := deg_to_rad(float(zona[1]))
	return Vector3(cos(lat) * sin(lon), sin(lat), cos(lat) * cos(lon))


## La pelle di un corpo di raggio "r", in un pezzo solo.
static func pelle(s: Scultura, g: Node3D, r: float, forma: Dictionary) -> void:
	# Con i crateri ogni faccia costa di piu: qualche faccia in meno.
	var finezza := (8 if forma.has("crateri") else 10) if r > 0.7 else (7 if r > 0.35 else 4)
	var della_pelle := tinta(forma)
	var zone := []
	for z in forma.get("zone", []):
		zone.append([posto_della_zona(z), deg_to_rad(float(z[2])),
			ColoriDegliOggetti.PELLI_DELLE_ZONE[z[3]]])
	var crateri := _crateri(s, int(forma.get("crateri", 0)))
	var assi: Vector3 = forma.get("assi", Vector3.ONE)
	var corpo_intero := Scultura.parte("pelle", g)
	corpo_intero.scale = assi
	s.corpo(corpo_intero, r, func(d: Vector3) -> Color:
		for z in zone:
			# Il bordo di una zona non e tondo.
			if d.angle_to(z[0]) < z[1] * (0.7 + 0.6 * Scultura.macchie(d, 3.0, 5.0)):
				return z[2][int(Scultura.macchie(d, 4.0, 9.0) * z[2].size()) % z[2].size()]
		var base: Color = della_pelle.call(d)
		for c in crateri:
			if d.dot(c[0]) > c[2]:
				return base.darkened(0.24) if d.angle_to(c[0]) < c[1] * 0.8 else base.lightened(0.16)
		return base,
		0.55 if forma.get("disegno", "") == "lava" else 0.1, finezza, 0.4, _con_i_crateri.bind(crateri) if not crateri.is_empty() else Callable())
	if forma.get("nuvole", 0.0) > 0.0:
		_nuvole(s, corpo_intero, r, forma["nuvole"])


## Il colore della pelle di un corpo in una direzione, y in su: lo stesso nell'album e nella discesa dell'albero.
static func tinta(forma: Dictionary) -> Callable:
	var colori: Array = PELLI[forma["pelle"]]
	var altrove := float(int(hash(forma["pelle"])) % 40)
	match forma.get("disegno", "macchie"):
		"fasce":
			return _a_fasce.bind(colori, altrove)
		"terra":
			return _la_terra
		"crepe":
			return _a_crepe.bind(colori, altrove, forma.get("crepa", Color.BLACK))
		"lava":
			return _di_lava.bind(colori, altrove)
		"caldo":
			return _caldo.bind(colori, altrove)
		_:
			return _a_macchie.bind(colori, altrove)


static func _crateri(s: Scultura, quanti: int) -> Array:
	var crateri := []
	for _i in quanti:
		var r := 0.09 + 0.2 * pow(s.a_caso(), 3.0)
		crateri.append([s.direzione(), r, cos(r * 1.25)])
	return crateri


## La conca di un cratere, e il suo bordo che si alza un poco.
static func _con_i_crateri(d: Vector3, crateri: Array) -> float:
	for c in crateri:
		if d.dot(c[0]) > c[2]:
			return 1.0 - 0.22 * float(c[1]) if d.angle_to(c[0]) < c[1] * 0.8 else 1.0 + 0.06 * float(c[1])
	return 1.0


static func _a_macchie(d: Vector3, colori: Array, altrove: float) -> Color:
	return Scultura.lungo(colori, (Scultura.macchie(d, 1.7, altrove) - 0.24) * 1.9)


## Le fasce di un gigante, dal polo all'equatore, che ondeggiano.
static func _a_fasce(d: Vector3, colori: Array, altrove: float) -> Color:
	var onda := (Scultura.macchie(Vector3(d.x * 1.3, d.y * 5.0, d.z * 1.3), 1.6, altrove) - 0.5) * 0.16
	var lat := absf(d.y + onda + 0.03)
	var i := clampi(int((1.0 - lat) * colori.size()), 0, colori.size() - 1)
	return Scultura.tra(colori[i], colori[maxi(i - 1, 0)], (Scultura.macchie(d, 3.4, altrove + 9.0) - 0.45) * 1.4)


static func _a_crepe(d: Vector3, colori: Array, altrove: float, crepa: Color) -> Color:
	var c := Scultura.cresta(d, 1.6, altrove)
	var base := _a_macchie(d, colori, altrove + 5.0)
	return Scultura.tra(crepa, base, c / 0.13) if c < 0.13 else base


## La lava: crepe accese nella crosta scura, sempre di piu verso la stella, in alto a sinistra.
static func _di_lava(d: Vector3, colori: Array, altrove: float) -> Color:
	var verso := clampf(d.dot(Vector3(-0.62, 0.55, 0.56)), -0.2, 1.0)
	var c := Scultura.cresta(d, 2.0, altrove)
	var fin_dove := 0.1 + 0.24 * maxf(verso, 0.0)
	if c < fin_dove:
		return Scultura.tra(Color("#ffd070"), ColoriDegliOggetti.LAVA, c / fin_dove * 1.5)
	return _a_macchie(d, colori, altrove + 3.0)


## Un Giove caldo: scuro a fasce, e dalla parte della stella brilla del suo calore (F-COS-1541).
static func _caldo(d: Vector3, colori: Array, altrove: float) -> Color:
	var verso := d.dot(Vector3(-0.62, 0.45, 0.64)) + 0.3 * (Scultura.macchie(Vector3(d.x, d.y * 4.0, d.z), 1.6, altrove) - 0.5)
	return Scultura.tra(_a_fasce(d, colori, altrove), Scultura.tra(Color("#c2502c"), ColoriDegliOggetti.CALORE_DEL_GIOVE_CALDO,
		(verso - 0.35) * 1.7), (verso - 0.05) * 1.8)


static func _la_terra(d: Vector3) -> Color:
	var colori: Array = PELLI["terra"]
	if absf(d.y) > 0.9:
		return colori[4]
	if Scultura.macchie(d, 1.5, 3.0) > 0.53:
		return colori[3] if Scultura.macchie(d, 3.0, 1.0) > 0.55 else colori[2]
	return Scultura.tra(colori[0], colori[1], Scultura.macchie(d, 3.0, 5.0))


## Le nuvole, un guscio di zolle appena sopra la pelle.
static func _nuvole(s: Scultura, g: Node3D, r: float, soglia: float) -> void:
	var z := Scultura.zolle(9, 0.5)
	for i in range(0, z.size(), 3):
		var d := (z[i] + z[i + 1] + z[i + 2]).normalized()
		if Scultura.macchie(Vector3(d.x, d.y * 2.2, d.z), 2.2, 17.0) > soglia:
			var su := r * 1.024
			s.faccia(z[i] * su, z[i + 1] * su, z[i + 2] * su, NUVOLE, 0.85 + 0.3 * s.a_caso(), 0.2)
	s.in_un_pezzo(g).name = "nuvole"


## La grana calda del Sole, con le macchie piu scure.
static func pelle_del_sole(d: Vector3) -> Color:
	if Scultura.macchie(d, 2.6, 21.0) < 0.2:
		return Color("#a8471f")
	return Scultura.lungo(GRANA_DEL_SOLE, (Scultura.macchie(d, 3.2, 2.0) - 0.25) * 1.9)


## Il raggio del modello del Sole.
const RAGGIO_DEL_SOLE := 0.94
## Dove stanno i piedi degli archi del Sole, e come e girato l'asse dei fasci della pulsar lontana.
const PIEDI_DEGLI_ARCHI := 0.9
const ASSE_DELLA_PULSAR := Vector2(-1.35, -0.75)
## Il Sole, con i getti ad arco sul bordo.
static func _il_sole(s: Scultura, g: Node3D) -> void:
	s.corpo(g, RAGGIO_DEL_SOLE, pelle_del_sole, 0.42, 9).name = "corpo"
	var quale := 0
	for a in [[0.7, 0.17, 0.22], [2.5, 0.12, 0.17], [4.3, 0.2, 0.24], [5.6, 0.1, 0.14]]:
		var fuori := Vector3(cos(a[0]), sin(a[0]), 0.0)
		var arco := PackedVector3Array()
		for i in 9:
			var t := PI * i / 8.0
			arco.append(fuori * (PIEDI_DEGLI_ARCHI + float(a[2]) * sin(t)) + Vector3(-fuori.y, fuori.x, 0.0) * float(a[1]) * cos(t))
		s.tubo(g, arco,
			func(t: float) -> float: return 0.02 + 0.018 * sin(t * PI),
			func(t: float) -> Color: return Scultura.tra(Color("#ff8a3d"), Color("#ffd27a"), sin(t * PI)), 22, 5, 0.6).name = "arco %d" % quale
		quale += 1


## Encelado: dalle quattro fratture del polo sud escono i getti di ghiaccio (R-COS-2365).
static func _con_i_getti(s: Scultura, g: Node3D, forma: Dictionary) -> void:
	pelle(s, Scultura.parte("corpo", g, Vector3(0.0, 0.26, 0.0), Vector3(-0.2, 0.0, 0.0)), 0.86, forma)
	var ciuffi := []
	for i in 420:
		var quale := i % 4
		var t := pow(s.a_caso(), 0.8)
		var storto := -0.3 + 0.2 * quale
		ciuffi.append([Vector3(-0.24 + 0.16 * quale + storto * t * 0.9 + 0.09 * t * s.raccolto(), -0.56 - 0.62 * t, 0.25),
			1.0 + 2.2 * t, Scultura.tra(ColoriDegliOggetti.GETTI_DI_ENCELADO, Color("#8ea3f2"), t), -PI / 2.0 + storto * 0.8])
	s.gas(g, ciuffi, 16, 3, 1.6, 2.4, 0.1).name = "getti"


# ---------- gli anelli ----------

## Quanto arrivano lontano gli anelli di un gigante, in raggi del pianeta.
static func fuori_degli_anelli(pianeta: String) -> float:
	var m := FormeDelleVoci.MISURE_DEL_SISTEMA_SOLARE
	var fuori := 0.0
	for a in m["anelli"][pianeta]:
		fuori = maxf(fuori, float(a[1]))
	return fuori / float(m["raggi_dei_pianeti"][pianeta])


## Un gigante con i suoi anelli, nel piano del suo equatore. Licenza: tutti si vedono dalla stessa altezza, anche quelli
## di Urano, che con il suo asse coricato non si vedono mai cosi dalla Terra.
static func _con_gli_anelli(s: Scultura, g: Node3D, forma: Dictionary) -> void:
	var pianeta: String = forma["attorno_a"]
	var r := 1.2 / fuori_degli_anelli(pianeta)
	var storto := Scultura.parte("corpo", g, Vector3.ZERO, Vector3(0.42, 0.0, -0.22))
	pelle(s, storto, r, forma)
	anelli(s, Scultura.parte("anelli", storto, Vector3.ZERO, Vector3(-PI / 2.0, 0.0, 0.0)), pianeta, r)


## Gli anelli nel piano z = 0, con le distanze dei dati, ognuno piu chiaro quanto lo e. Un anello piu stretto di un filo
## si disegna largo un filo; uno spesso, come quelli di polvere di Giove, e una nube.
static func anelli(s: Scultura, g: Node3D, pianeta: String, r: float) -> void:
	var m := FormeDelleVoci.MISURE_DEL_SISTEMA_SOLARE
	var scala := r / float(m["raggi_dei_pianeti"][pianeta])
	var base: Color = ColoriDegliOggetti.ANELLI[pianeta]
	for a in m["anelli"][pianeta]:
		var dentro := float(a[0]) * scala
		var fuori := maxf(float(a[1]) * scala, dentro + 0.012)
		var colore := base.lerp(Stile.C_PANNELLO, (1.0 - float(a[2])) * 0.75)
		if a.size() > 3:
			var spessore := float(a[3]) * scala
			var ciuffi := []
			for _i in int(1500 * (fuori - dentro) + 100):
				var t := s.a_caso() * TAU
				var q := lerpf(dentro, fuori, s.a_caso())
				ciuffi.append([Vector3(q * cos(t), q * sin(t), spessore * 0.35 * s.raccolto()), 1.5, colore, t + PI / 2.0])
			s.gas(g, ciuffi, 8, 2, 2.0, 2.0, 0.1)
			continue
		# Un anello largo e fatto di tanti anelli sottili, ognuno appena diverso.
		var file := maxi(1, int((fuori - dentro) / 0.035))
		for k in file:
			var tono := colore.darkened(0.22 * s.a_caso())
			s.cuci(Scultura.giro(lerpf(dentro, fuori, float(k) / file), 0.0, 90, 0.5 * (k % 2)),
				Scultura.giro(lerpf(dentro, fuori, float(k + 1) / file), 0.0, 90, 0.5 * ((k + 1) % 2)), tono, 0.75, 0.06)
	s.in_un_pezzo(g)
	if pianeta == "Nettuno":
		_gli_archi(s, scala, base)
		s.in_un_pezzo(g).name = "archi"


## Gli archi di Adams, piu fitti del resto dell'anello: si disegnano piu larghi e piu chiari.
static func _gli_archi(s: Scultura, scala: float, base: Color) -> void:
	var m := FormeDelleVoci.MISURE_DEL_SISTEMA_SOLARE
	var q := float(m["anelli"]["Nettuno"][-1][0]) * scala
	for arco in m["archi_di_adams"]:
		var passi := maxi(2, int(float(arco[1]) - float(arco[0])))
		for k in passi:
			var a := deg_to_rad(lerpf(arco[0], arco[1], float(k) / passi) - 90.0)
			var b := deg_to_rad(lerpf(arco[0], arco[1], float(k + 1) / passi) - 90.0)
			var da := Vector3(cos(a), sin(a), 0.004)
			var fino_a := Vector3(cos(b), sin(b), 0.004)
			s.faccia(da * (q - 0.02), da * (q + 0.03), fino_a * (q + 0.03), base.lightened(0.3), 1.0, 0.8)
			s.faccia(da * (q - 0.02), fino_a * (q + 0.03), fino_a * (q - 0.02), base.lightened(0.3), 1.0, 0.8)
