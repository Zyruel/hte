class_name SolidiDellAlbero
extends SubViewportContainer
## I nodi dell'albero come piccoli solidi a poligoni piatti (R-COS-1671), sulla galassia guardata di sbieco (R-COS-1670):
## una finestra 3D trasparente sopra le linee di AlberoDisegnato, che resta lui a decidere zoom, centro, tocco e stati.
## Di serie la galassia si guarda da 45 gradi (scelta di design), con i solidi nel carattere "morbido" (scelta di design);
## l'opzione di prova --albero-3d=0 torna alla mappa piatta (opzioni_di_prova.gd).
##
## La camera e ortografica, cioe senza prospettiva: un piano inclinato visto cosi si schiaccia solo in altezza, del seno
## dell'angolo, come una galassia lontana vista non di faccia. Per questo AlberoDisegnato porta un punto della galassia
## sullo schermo con un fattore solo (schiaccia), e lo sfondo, le linee e il tocco entro 44 punti tornano con i solidi.
##
## Ogni forma (R-COS-1655) e una MultiMesh: lo stesso solido ripetuto in tanti posti, con una sola chiamata di disegno per
## forma anche con 180 nodi (come le stelle degli sciami). Il colore di ogni copia e quello dello stato del nodo; il
## movimento e la luce sulle facce li fa lo shader solidi_dell_albero.gdshader. Anche il nodo da scoprire e un solido
## (prompt 103), in una delle FORME_DEL_PUNTO.

## Le forme dei solidi, per tipo di nodo.
const TIPI := ["Elemento", "Potenziamento", "Evento", "Meccanica", "Classe", "Ricetta", "Apertura"]
## La posa di ogni solido: un po' girato verso l'alto e di lato, perche chi guarda veda il davanti e un fianco. Dritto del
## tutto, un solido visto di fronte sembrerebbe una figura piatta.
const POSA_IN_ALTO := -0.42
const POSA_DI_LATO := 0.38

## Le forme del nodo da scoprire, provate sul foglio e sul telefono (prompt 103): "velato" una sfera grigia velata con
## dentro un punto di domanda; "filo" una gabbia a fil di ferro, vuota; "punto" un punto di domanda grosso, a tubo. Il
## gioco ha la gabbia a fil di ferro (scelta di design, motivo "Piu bello"); le altre restano per il bottone di prova "?".
const FORME_DEL_PUNTO := ["velato", "filo", "punto"]
static var forma_del_punto := "filo"
## Quanto si vede il velo della forma "velato": 0 trasparente, 1 pieno.
const VELO := 0.85
## I modi del moto, provati sul telefono (prompt 103): il numero e "modo" dello shader. Il gioco ha il giro intero
## (scelta di design, motivo "La mappa e viva"); gli altri restano per il bottone di prova "Moto".
const MODI_DEL_MOTO := ["ondeggia", "gira", "galleggia"]
static var modo_del_moto := "gira"

var _finestra := SubViewport.new()
var _camera := Camera3D.new()
## Una MultiMesh per tipo, e quelle del nodo da scoprire, una per parte della sua forma ("punto_0", "punto_1").
var _copie: Dictionary = {}
## Le istanze di ogni MultiMesh, con la stessa chiave, per cambiare il materiale di una.
var _istanze: Dictionary = {}
## I materiali, per cambiare il modo del moto senza rifare la finestra.
var _materiali: Array[ShaderMaterial] = []
## Il materiale del punto di domanda quando gli altri girano: ondeggia (cambia_il_moto).
var _materiale_che_ondeggia: ShaderMaterial
## L'angolo della camera sul piano della galassia, in gradi: 90 dall'alto, meno di 90 di sbieco.
var alto := 60.0
## Se i solidi si muovono. Spento, lo shader non usa il tempo, e a mappa ferma il gioco puo non ridisegnare (prova degli
## fps del prompt 102, bottone "Moto" di SchermataAlbero).
static var moto := true


func _init(gradi: float) -> void:
	alto = gradi
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_finestra.own_world_3d = true
	_finestra.transparent_bg = true
	_finestra.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(_finestra)
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT
	_camera.near = 1.0
	_camera.far = 4000.0
	_finestra.add_child(_camera)
	var materiale := materiale_dei_solidi(moto)
	for tipo in TIPI:
		_aggiungi(tipo, SolidiDellAlbero.solido(tipo), materiale)
	# Il nodo da scoprire: ogni parte della sua forma e una MultiMesh, la parte velata con il suo materiale trasparente.
	var parti := parti_del_punto(forma_del_punto)
	for i in parti.size():
		var m := materiale_dei_solidi(moto, parti[i]["velata"]) if parti[i]["velata"] else materiale
		_aggiungi("punto_%d" % i, parti[i]["solido"], m)
	cambia_il_moto(modo_del_moto)


func _aggiungi(chiave: String, solido: Mesh, materiale: ShaderMaterial) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = solido
	var istanze := MultiMeshInstance3D.new()
	istanze.multimesh = mm
	istanze.material_override = materiale
	_finestra.add_child(istanze)
	_copie[chiave] = mm
	_istanze[chiave] = istanze
	if not materiale in _materiali:
		_materiali.append(materiale)


## Il materiale dei solidi, con lo shader del gioco. "con_il_tempo" falso: lo shader non usa il tempo (Moto spento).
## "velato": il materiale trasparente della parte velata del nodo da scoprire, che mostra solo le facce davanti.
static func materiale_dei_solidi(con_il_tempo: bool = true, velato: bool = false) -> ShaderMaterial:
	var materiale := ShaderMaterial.new()
	var codice: String = load("res://vista/solidi_dell_albero.gdshader").code
	if not con_il_tempo:
		codice = codice.replace("TIME", "0.0")
	if velato:
		# Come una bolla: chiara nel mezzo, dove si guarda dentro, e piu fitta sul bordo, dove la si vede di taglio.
		codice = codice.replace("ALBEDO = COLOR.rgb;",
			"ALBEDO = COLOR.rgb; ALPHA = COLOR.a * mix(0.25, 1.0, pow(1.0 - abs(dot(NORMAL, VIEW)), 1.6));")
		codice = codice.replace("cull_disabled", "cull_back")
	if con_il_tempo and not velato:
		materiale.shader = load("res://vista/solidi_dell_albero.gdshader")
	else:
		var shader := Shader.new()
		shader.code = codice
		materiale.shader = shader
	return materiale


## Cambia il modo del moto (uno di MODI_DEL_MOTO) di tutti i solidi. Il nodo da scoprire nella forma "punto" non gira:
## visto da dietro il punto di domanda sarebbe rovesciato, e ondeggia al suo posto.
func cambia_il_moto(modo: String) -> void:
	modo_del_moto = modo
	for m in _materiali:
		m.set_shader_parameter("modo", MODI_DEL_MOTO.find(modo))
	if forma_del_punto != "punto":
		return
	var punto: MultiMeshInstance3D = _istanze["punto_0"]
	if modo == "gira":
		if _materiale_che_ondeggia == null:
			_materiale_che_ondeggia = materiale_dei_solidi(moto)
			_materiale_che_ondeggia.set_shader_parameter("modo", 0)
		punto.material_override = _materiale_che_ondeggia
	else:
		punto.material_override = _istanze["Elemento"].material_override


## Quanto si schiaccia in altezza il piano della galassia sullo schermo: il seno dell'angolo della camera.
static func schiaccia_per(gradi: float) -> float:
	return sin(deg_to_rad(gradi))


## La camera e i solidi per lo zoom e il centro di AlberoDisegnato, con i nodi che si vedono e i loro stati. "raggio" e il
## raggio di un nodo in punti dello schermo, come nel disegno 2D. "aspetto" ha i nodi che si stanno animando (prompt
## 103): per ognuno {"misura": 1 ferma, "bagliore": da 0 a 1, "colore": il colore di adesso}.
func inquadra(zoom: float, centro: Vector2, raggio: float, visibili: Array, stati: Dictionary,
		aspetto: Dictionary = {}) -> void:
	var a := deg_to_rad(alto)
	# La base della camera: x verso destra, z verso chi guarda (alzato di "alto" sul piano), y l'alto dello schermo.
	var x := Vector3.RIGHT
	var z := Vector3(0.0, sin(a), cos(a))
	var y := z.cross(x)
	var base := Basis(x, y, z)
	var mezzo := Vector3(centro.x, 0.0, centro.y)
	_camera.transform = Transform3D(base, mezzo + z * 2000.0)
	# L'altezza del riquadro, in unita della galassia: lo zoom e in punti dello schermo per unita.
	_camera.size = maxf(size.y, 1.0) / zoom
	var posa := base * Basis(Vector3.UP, POSA_DI_LATO) * Basis(Vector3.RIGHT, POSA_IN_ALTO)
	var per_chiave := {}
	for chiave in _copie:
		per_chiave[chiave] = []
	var parti := parti_del_punto(forma_del_punto)
	for id in visibili:
		if stati[id] == AlberoDisegnato.Stato.DA_SCOPRIRE:
			for i in parti.size():
				per_chiave["punto_%d" % i].append([id, parti[i]])
			continue
		var tipo: String = Albero.nodo_dell_albero(id)["tipo"]
		per_chiave.get(tipo, per_chiave["Elemento"]).append([id, {}])
	var posizioni := FormaDellAlbero.posizioni()
	var misura := raggio / zoom
	for chiave in _copie:
		var mm: MultiMesh = _copie[chiave]
		var copie: Array = per_chiave[chiave]
		mm.instance_count = copie.size()
		for i in copie.size():
			var id: String = copie[i][0]
			var parte: Dictionary = copie[i][1]
			var p: Vector2 = posizioni[id]
			var come: Dictionary = aspetto.get(id, {})
			var colore: Color = come.get("colore", AlberoDisegnato.colore_dello_stato(stati[id]))
			if parte.get("velata", false):
				colore.a = VELO
			mm.set_instance_transform(i, Transform3D(posa.scaled_local(Vector3.ONE * misura * parte.get("scala", 1.0)),
				Vector3(p.x, 0.0, p.y)))
			mm.set_instance_color(i, colore)
			# La fase del movimento, sempre la stessa per lo stesso nodo; la misura e il bagliore dell'animazione.
			mm.set_instance_custom_data(i, Color(float(hash(id) % 1000) / 1000.0, come.get("misura", 1.0),
				come.get("bagliore", 0.0), 0.0))


# ---------- i solidi ----------

## I caratteri dei solidi, per il foglio di prova del prompt 102 (prova_a_mano/foglio_dei_solidi.gd): "netto" solidi tirati
## in spessore con gli spigoli vivi; "gemma" tagliati come pietre, con le facce che prendono la luce; "morbido" spessi e
## smussati, come giocattoli di plastica. Si sceglie sul foglio (scelta di design), e "carattere" dice quello del gioco.
const CARATTERI := ["netto", "gemma", "morbido"]
static var carattere := "morbido"


## I colori dei vertici: tutti bianchi, e la luce la fa lo shader.
const BIANCHI := [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE]


## Il solido di un tipo, di raggio circa 1, con il davanti verso +z, nel carattere dato (di serie quello del gioco).
static func solido(tipo: String, quale: String = "") -> ArrayMesh:
	if quale == "":
		quale = carattere
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# I vertici sono bianchi: il tono di ogni faccia lo calcola lo shader dalla sua normale, perche resti giusto mentre il
	# solido gira (prompt 103). Il colore dello stato del nodo li tinge.
	var colori := BIANCHI
	match quale:
		"gemma":
			_gemma(st, tipo, colori)
		"morbido":
			_morbido(st, tipo, colori)
		_:
			_netto(st, tipo, colori)
	return PezziDelleImmagini.chiudi(st)


static func _netto(st: SurfaceTool, tipo: String, colori: Array) -> void:
	match tipo:
		"Elemento":
			_sfera(st, Vector3.ZERO, 0.85, 1, 0.05)
		"Potenziamento":
			_prisma(st, _contorno(3, [1.0]), 0.7, colori)
		"Evento":
			_bipiramide(st, _contorno(4, [0.95]), 0.55, colori)
		"Meccanica":
			_prisma(st, _contorno(6, [0.9]), 0.6, colori)
		"Classe":
			_bipiramide(st, _contorno(8, [1.0, 0.42]), 0.4, colori)
		"Ricetta":
			_prisma(st, _contorno(4, [1.0], PI / 4.0), 1.0, colori)
		"Apertura":
			_toro(st, 0.66, 0.24, colori, 14, 6)


## Tagliati come pietre: il davanti e una tavola piccola, il bordo largo, il dietro una punta.
static func _gemma(st: SurfaceTool, tipo: String, colori: Array) -> void:
	match tipo:
		"Elemento":
			_sfera(st, Vector3.ZERO, 0.92, 0)
		"Potenziamento":
			_taglio(st, _contorno(3, [1.05]), colori)
		"Evento":
			_bipiramide(st, _contorno(4, [0.95]), 0.9, colori)
		"Meccanica":
			_taglio(st, _contorno(6, [0.92]), colori)
		"Classe":
			_bipiramide(st, _contorno(8, [1.05, 0.3]), 0.7, colori)
		"Ricetta":
			_taglio(st, _contorno(4, [1.05], PI / 4.0), colori)
		"Apertura":
			_toro(st, 0.64, 0.26, colori, 8, 4)


## Spessi e smussati: gli spigoli tagliati e le facce davanti piu piccole, come un giocattolo stampato.
static func _morbido(st: SurfaceTool, tipo: String, colori: Array) -> void:
	match tipo:
		"Elemento":
			_sfera(st, Vector3.ZERO, 0.86, 1)
		"Potenziamento":
			_smussato(st, _smussa_angoli(_contorno(3, [1.05]), 0.22), 0.75, colori)
		"Evento":
			_smussato(st, _smussa_angoli(_contorno(4, [1.0]), 0.18), 0.6, colori)
		"Meccanica":
			_smussato(st, _contorno(6, [0.92]), 0.7, colori)
		"Classe":
			_smussato(st, _contorno(8, [1.05, 0.5]), 0.55, colori)
		"Ricetta":
			_smussato(st, _smussa_angoli(_contorno(4, [1.0], PI / 4.0), 0.2), 0.85, colori)
		"Apertura":
			_toro(st, 0.64, 0.3, colori, 20, 8)


## Il contorno di una forma piana come in AlberoDisegnato.disegna_il_nodo: "lati" punti, con i raggi che si alternano.
static func _contorno(lati: int, raggi: Array, giro: float = -PI / 2.0) -> PackedVector2Array:
	var v := PackedVector2Array()
	for i in lati:
		var a := giro + TAU * i / lati
		v.append(Vector2(cos(a), -sin(a)) * float(raggi[i % raggi.size()]))
	return v


## Una faccia, con la sua normale, che si gira verso fuori, lontano da "dentro": lo shader ne fa il tono della luce finta.
## I vertici vanno nel verso che Godot disegna come davanti, cosi la parte velata del nodo da scoprire mostra solo le
## facce che guardano chi guarda.
static func _faccia(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, colori: Array,
		dentro: Vector3 = Vector3.ZERO) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.dot((a + b + c) / 3.0 - dentro) < 0.0:
		n = -n
	_triangolo(st, a, b, c, n, colori[0])


## Un triangolo con la normale data, nel verso giusto rispetto a lei.
static func _triangolo(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, colore: Color) -> void:
	if (b - a).cross(c - a).dot(n) > 0.0:
		var t := b
		b = c
		c = t
	st.set_color(colore)
	st.set_normal(n)
	for v in [a, b, c]:
		st.add_vertex(v)


## Una sfera a facce piatte, le stesse di PezziDelleImmagini.sfera, con le normali.
static func _sfera(st: SurfaceTool, centro: Vector3, raggio: float, volte: int, scarto: float = 0.0) -> void:
	for f in PezziDelleImmagini.facce_della_sfera(raggio, volte, 7, scarto):
		_triangolo(st, f[0] + centro, f[1] + centro, f[2] + centro, f[4], Color.WHITE)


## Una forma piana tirata in spessore: il davanti, il dietro e i fianchi.
static func _prisma(st: SurfaceTool, contorno: PackedVector2Array, spessore: float, colori: Array) -> void:
	var d := spessore / 2.0
	var n := contorno.size()
	for i in n:
		var p := contorno[i]
		var q := contorno[(i + 1) % n]
		_faccia(st, Vector3(0, 0, d), Vector3(p.x, p.y, d), Vector3(q.x, q.y, d), colori, Vector3(0, 0, -1))
		_faccia(st, Vector3(0, 0, -d), Vector3(q.x, q.y, -d), Vector3(p.x, p.y, -d), colori, Vector3(0, 0, 1))
		var mezzo := Vector3((p.x + q.x) / 2.0, (p.y + q.y) / 2.0, 0.0)
		_faccia(st, Vector3(p.x, p.y, d), Vector3(p.x, p.y, -d), Vector3(q.x, q.y, -d), colori, -mezzo)
		_faccia(st, Vector3(p.x, p.y, d), Vector3(q.x, q.y, -d), Vector3(q.x, q.y, d), colori, -mezzo)


## Una forma piana con una punta davanti e una dietro: il rombo diventa un ottaedro, la stella una stella a punte.
static func _bipiramide(st: SurfaceTool, contorno: PackedVector2Array, punta: float, colori: Array) -> void:
	var n := contorno.size()
	for i in n:
		var p := Vector3(contorno[i].x, contorno[i].y, 0.0)
		var q := Vector3(contorno[(i + 1) % n].x, contorno[(i + 1) % n].y, 0.0)
		var mezzo := (p + q) / 2.0
		_faccia(st, Vector3(0, 0, punta), p, q, colori, -mezzo)
		_faccia(st, Vector3(0, 0, -punta), q, p, colori, -mezzo)


## Un anello grosso a facce piatte: "grande" il raggio dell'anello, "tubo" quello della sua sezione.
static func _toro(st: SurfaceTool, grande: float, tubo: float, colori: Array, giri: int, sezione: int) -> void:
	var punto := func(i: int, j: int) -> Vector3:
		var a := TAU * i / giri
		var b := TAU * j / sezione
		var r := grande + tubo * cos(b)
		return Vector3(r * cos(a), r * sin(a), tubo * sin(b))
	for i in giri:
		var centro := Vector3(cos(TAU * (i + 0.5) / giri), sin(TAU * (i + 0.5) / giri), 0.0) * grande
		for j in sezione:
			var a: Vector3 = punto.call(i, j)
			var b: Vector3 = punto.call(i + 1, j)
			var c: Vector3 = punto.call(i + 1, j + 1)
			var d: Vector3 = punto.call(i, j + 1)
			_faccia(st, a, b, c, colori, centro)
			_faccia(st, a, c, d, colori, centro)


## Solidi fatti di anelli di punti uno dietro l'altro ([contorno, z, scala]), legati faccia a faccia; il primo e l'ultimo
## si chiudono con un ventaglio dal centro. Un anello di scala 0 e una punta.
static func _anelli(st: SurfaceTool, anelli: Array, colori: Array) -> void:
	var punti := []
	for a in anelli:
		var giro := []
		for q in (a[0] as PackedVector2Array):
			giro.append(Vector3(q.x * a[2], q.y * a[2], a[1]))
		punti.append(giro)
	var n: int = punti[0].size()
	for k in punti.size() - 1:
		for i in n:
			var j := (i + 1) % n
			var a: Vector3 = punti[k][i]
			var b: Vector3 = punti[k][j]
			var c: Vector3 = punti[k + 1][j]
			var d: Vector3 = punti[k + 1][i]
			# Dentro e l'asse del solido alla stessa profondita: la normale va verso fuori. Un triangolo schiacciato in
			# un punto (verso una punta) non si disegna.
			var dentro := Vector3(0.0, 0.0, (a.z + d.z) / 2.0)
			for t in [[a, b, d], [b, c, d]]:
				if (t[1] - t[0]).cross(t[2] - t[0]).length() > 0.00001:
					_faccia(st, t[0], t[1], t[2], colori, dentro)
	for k in [0, punti.size() - 1]:
		var z: float = anelli[k][1]
		if float(anelli[k][2]) == 0.0:
			continue
		var fuori := Vector3(0, 0, -1.0 if k == 0 else 1.0) * 10.0
		for i in n:
			_faccia(st, Vector3(0, 0, z), punti[k][i], punti[k][(i + 1) % n], colori, -fuori)


## Il taglio di una pietra: la tavola davanti, il bordo, la punta dietro.
static func _taglio(st: SurfaceTool, contorno: PackedVector2Array, colori: Array) -> void:
	_anelli(st, [[contorno, -0.75, 0.0], [contorno, -0.05, 1.0], [contorno, 0.08, 1.0], [contorno, 0.38, 0.55]], colori)


## Una forma piana spessa con gli spigoli tagliati: davanti e dietro piu piccoli del bordo.
static func _smussato(st: SurfaceTool, contorno: PackedVector2Array, spessore: float, colori: Array) -> void:
	var d := spessore / 2.0
	var b := minf(0.18, d * 0.6)
	_anelli(st, [[contorno, -d, 0.8], [contorno, -d + b, 1.0], [contorno, d - b, 1.0], [contorno, d, 0.8]], colori)


## Il contorno con gli angoli tagliati: ogni punto diventa due, un po' dentro i due lati.
static func _smussa_angoli(contorno: PackedVector2Array, quanto: float) -> PackedVector2Array:
	var v := PackedVector2Array()
	var n := contorno.size()
	for i in n:
		var p := contorno[i]
		v.append(p.lerp(contorno[(i - 1 + n) % n], quanto))
		v.append(p.lerp(contorno[(i + 1) % n], quanto))
	return v



# ---------- il nodo da scoprire ----------

## Le parti del nodo da scoprire in una forma (FORME_DEL_PUNTO): ognuna {"solido", "velata", "scala"}. Una parte velata e
## trasparente (VELO) e si disegna dopo le altre, che si vedono attraverso.
static func parti_del_punto(forma: String) -> Array:
	match forma:
		"filo":
			return [{"solido": _gabbia(), "velata": false, "scala": 1.0}]
		"punto":
			return [{"solido": punto_di_domanda(), "velata": false, "scala": 1.0}]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_sfera(st, Vector3.ZERO, 0.9, 1)
	return [{"solido": punto_di_domanda(), "velata": false, "scala": 0.66},
		{"solido": PezziDelleImmagini.chiudi(st), "velata": true, "scala": 1.0}]


## Un punto di domanda a tubo, nel carattere Morbido: il ricciolo e il gambo sono un tubo tondo, il punto una sfera.
## Alto circa 1,7, con il centro nel mezzo.
static func punto_di_domanda() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var giu := Vector3(0.0, -0.06, 0.0)
	var cammino := []
	# Il ricciolo: un arco attorno a un centro alto, da sinistra, sopra, fino a sotto il centro; poi il gambo scende.
	var centro := Vector2(0.0, 0.4)
	var r := 0.36
	var passi := 14
	for i in passi + 1:
		var a := deg_to_rad(lerpf(165.0, -90.0, float(i) / passi))
		cammino.append(Vector3(centro.x + r * cos(a), centro.y + r * sin(a), 0.0) + giu)
	cammino.append(Vector3(0.0, -0.28, 0.0) + giu)
	var tubo := 0.15
	_tubo(st, cammino, tubo, 10)
	# Le punte del tubo sono tonde, e il punto sotto e una sfera.
	_sfera(st, cammino[0], tubo, 1)
	_sfera(st, cammino[-1], tubo, 1)
	_sfera(st, Vector3(0.0, -0.64, 0.0) + giu, 0.17, 1)
	return PezziDelleImmagini.chiudi(st)


## Una gabbia a fil di ferro: gli spigoli di un icosaedro come bastoncini tondi, con una pallina a ogni vertice.
static func _gabbia() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var spigoli := {}
	for f in PezziDelleImmagini.facce_della_sfera(0.9, 0, 7, 0.0):
		for k in 3:
			var a: Vector3 = f[k]
			var b: Vector3 = f[(k + 1) % 3]
			var chiave := "%s|%s" % [str(a), str(b)] if str(a) < str(b) else "%s|%s" % [str(b), str(a)]
			spigoli[chiave] = [a, b]
	var vertici := {}
	for s in spigoli.values():
		_tubo(st, s, 0.055, 6)
		vertici[str(s[0])] = s[0]
		vertici[str(s[1])] = s[1]
	for v in vertici.values():
		_sfera(st, v, 0.1, 0)
	return PezziDelleImmagini.chiudi(st)


## Un tubo tondo lungo un cammino di punti: a ogni punto un anello di "sezione" punti, legati faccia a faccia.
static func _tubo(st: SurfaceTool, cammino: Array, raggio: float, sezione: int) -> void:
	var anelli := []
	for k in cammino.size():
		var prima: Vector3 = cammino[maxi(k - 1, 0)]
		var dopo: Vector3 = cammino[mini(k + 1, cammino.size() - 1)]
		var t := (dopo - prima).normalized()
		# Due direzioni di traverso al tubo: per un cammino sul piano del solido, una sul piano e una verso chi guarda.
		var su := Vector3(0, 0, 1) if absf(t.z) < 0.9 else Vector3(1, 0, 0)
		var n := t.cross(su).normalized()
		var b := t.cross(n)
		var anello := []
		for j in sezione:
			var a := TAU * j / sezione
			anello.append(cammino[k] + (n * cos(a) + b * sin(a)) * raggio)
		anelli.append(anello)
	for k in cammino.size() - 1:
		var dentro: Vector3 = (cammino[k] + cammino[k + 1]) / 2.0
		for j in sezione:
			var i := (j + 1) % sezione
			_faccia(st, anelli[k][j], anelli[k][i], anelli[k + 1][i], BIANCHI, dentro)
			_faccia(st, anelli[k][j], anelli[k + 1][i], anelli[k + 1][j], BIANCHI, dentro)
