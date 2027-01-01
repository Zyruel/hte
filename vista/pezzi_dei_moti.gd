class_name PezziDeiMoti
extends RefCounted
## I pezzi che si vedono solo durante i moti al tocco (moti_delle_voci.gd): le lune che passano, i sassi che cadono, il gas
## che arriva. Nascono spenti, a scheda aperta. Sono modellati come le figure (scultura.gd), con lo stesso caso dal seme.


## Il corpo di una voce, piccolo quanto serve, con la sua pelle.
static func corpo(padre: Node3D, voce: String, r: float) -> Node3D:
	var n := Scultura.nodo(padre)
	ImmaginiDeiCorpi.pelle(Scultura.new(voce.length() * 71), n, r, FormeDelleVoci.della_voce(voce))
	return n


## Un corpo di un colore solo, che brilla da se quanto dice "brilla".
static func palla(padre: Node3D, r: float, colore: Color, brilla := 0.15, storto := 0.0) -> Node3D:
	var n := Scultura.nodo(padre)
	var alto := func(d: Vector3) -> float: return 1.0 - storto * 0.5 + storto * Scultura.macchie(d, 1.6, r * 40.0)
	Scultura.new(int(r * 1000.0) + 3).corpo(n, r, func(d: Vector3) -> Color:
		return Scultura.tra(colore.darkened(0.2), colore.lightened(0.15), Scultura.macchie(d, 2.6, r * 90.0)), brilla,
		2 if r < 0.12 else 4, 0.5, alto)
	return n


## Il gas sparso in una palla, dal colore di dentro a quello di fuori; "cavo" 1 lo lascia solo sul guscio.
static func nube(padre: Node3D, r: float, dentro: Color, fuori: Color, quanti := 420, raggio := 2.6, velo := 0.13, cavo := 0.0) -> Node3D:
	var s := Scultura.new(quanti + int(r * 100.0))
	var ciuffi := []
	for _i in quanti:
		var d := s.direzione()
		var q := lerpf(pow(s.a_caso(), 0.5), 1.0 + 0.03 * s.raccolto(), cavo)
		ciuffi.append([d * r * q, raggio, Scultura.tra(dentro, fuori, s.a_caso() if cavo > 0.5 else q), atan2(d.x, -d.y)])
	return s.gas(padre, ciuffi, 18, 3, 1.8, 2.0, velo)


## Un anello di gas o di granelli nel piano z = 0.
static func anello(padre: Node3D, da: float, fino_a: float, dentro: Color, fuori: Color, quanti := 420, raggio := 1.6, spesso := 0.012,
		velo := 0.13) -> Node3D:
	var s := Scultura.new(quanti + int(fino_a * 100.0))
	var ciuffi := []
	for _i in quanti:
		var a := s.a_caso() * TAU
		var q := sqrt(lerpf(da * da, fino_a * fino_a, s.a_caso()))
		ciuffi.append([Vector3(q * cos(a), q * sin(a), spesso * s.raccolto()), raggio,
			Scultura.tra(dentro, fuori, (q - da) / maxf(fino_a - da, 0.001)), a + PI / 2.0])
	return s.gas(padre, ciuffi, 16, 3, 1.6, 2.2, velo)


## Il gas lungo delle strade (Scultura.sulla_strada), che si allarga da "stretto" a "largo".
static func scia(padre: Node3D, strade: Array, stretto: float, largo: float, da: Color, fino_a: Color, quanti := 360, raggio := 2.0,
		velo := 0.13) -> Node3D:
	var s := Scultura.new(quanti + strade.size() * 7)
	var ciuffi := []
	for k in strade.size():
		for _i in quanti:
			var t := s.a_caso() * 0.999
			var colore := Scultura.sulla_strada(Scultura.tra(da, fino_a, t), k, t)
			ciuffi.append([Scultura.sulla_curva(strade[k], t) + Vector3(s.raccolto(), s.raccolto(), s.raccolto()) * lerpf(stretto, largo, t),
				raggio * (0.7 + 0.8 * t), colore, _verso(strade[k], t)])
	return s.gas(padre, ciuffi, 18, 3, 1.6, 2.2, velo)


static func _verso(strada: PackedVector3Array, t: float) -> float:
	var v := Scultura.sulla_curva(strada, minf(t + 0.02, 1.0)) - Scultura.sulla_curva(strada, maxf(t - 0.02, 0.0))
	return atan2(v.y, v.x)


## Le nuvole che corrono sopra un pianeta di raggio "r": strisce sottili lungo i paralleli tra due latitudini (in gradi).
static func venti(padre: Node3D, r: float, da: float, fino_a: float, colore: Color, strisce := 16) -> Node3D:
	var s := Scultura.new(strisce + int(da) + 90)
	var ciuffi := []
	for k in strisce:
		var lat := lerpf(da, fino_a, (k + s.a_caso()) / strisce)
		var inizio := s.a_caso() * TAU
		var lunga := 0.5 + 0.9 * s.a_caso()
		for i in 60:
			var t := i / 59.0
			var spessa := sin(PI * t)
			var qui := deg_to_rad(lat + 1.3 * s.raccolto() * (0.3 + spessa) + 2.0 * sin(t * 5.0 + k))
			var a := inizio + lunga * (t + 0.02 * s.raccolto())
			ciuffi.append([Vector3(cos(qui) * sin(a), sin(qui), cos(qui) * cos(a)) * r, 0.6 + 0.9 * spessa, colore, null])
	return s.gas(padre, ciuffi, 6, 3, 2.2, 1.0, 0.13)


## Una galassia piccola: un disco con due bracci, o tutta di stelle vecchie.
static func galassia(padre: Node3D, r: float, giri: Vector3, vecchia := false) -> Node3D:
	return ImmaginiDelleGalassie.piccola_per_un_moto(padre, r, giri, vecchia)
