class_name GasInVolo
extends RefCounted
## Il gas morbido dentro una finestra 3D: la nube da cui nasce una stella e il gas della stella che esplode. Come ovunque
## nel gioco sono nuvole con i grani finissimi, mai facce (VeliDiGas); qui ogni nuvola porta con se i numeri che il suo
## shader usa per muoverla, e il processore non tocca niente a ogni fotogramma.

const NUBE := preload("res://vista/nube_di_gas.gdshader")
const FINE := preload("res://vista/gas_della_fine.gdshader")
## Quante nuvole fanno la palla, su quanti gusci (in parti del raggio), e quanto sono larghe.
const GUSCI_DELLA_NUBE := [[0.86, 150, 0.36], [0.55, 60, 0.42], [0.2, 16, 0.5]]
const OPACITA_DELLA_NUBE := 0.85
## Quante nuvole ha l'esplosione, e quanto sono larghe in punti del disegno.
const NUVOLE_DELLA_FINE := 520
const LARGHE := Vector2(70.0, 125.0)
const OPACITA_DELLA_FINE := 0.92
## Fin dove arriva il gas, in punti del disegno: quello del centro e quello della superficie.
const ARRIVA := Vector2(120.0, 660.0)


## La palla di gas di una nube, con le tinte date, dalla piu scura alla piu chiara.
static func nube(raggio: float, colori: Array, seme: int) -> ArrayMesh:
	var caso := RandomNumberGenerator.new()
	caso.seed = seme
	var st := _comincia()
	for guscio in GUSCI_DELLA_NUBE:
		var quante: int = guscio[1]
		for i in quante:
			var d := sulla_sfera(i, quante)
			var gonfia := 1.0 + 0.3 * (Scultura.macchie(d, 1.8, 4.0) - 0.5) + 0.06 * caso.randf()
			var dove := d * raggio * float(guscio[0]) * gonfia
			var tinta: Color = colori[mini(int(caso.randf() * colori.size()), colori.size() - 1)]
			tinta.a = OPACITA_DELLA_NUBE * caso.randf_range(0.7, 1.0)
			_nuvola(st, Color(dove.x, dove.y, dove.z, raggio * float(guscio[2]) * caso.randf_range(0.8, 1.2)),
				Color(caso.randf() * TAU, caso.randf(), 0.0, 0.0), tinta, caso.randi())
	return _finisci(st, NUBE, {"raggio": raggio,
		"gas_caldo": StellaSolida.in_vettore(ColoriDegliOggetti.LUCE_DEL_GAS_CALDO)})


## Il gas di una stella che esplode. "strati" va da fuori a dentro: [colore, fin dove arriva nella stella, da 0 a 1].
## "vuoto" dice se in quel punto, in punti del disegno dal centro della stella, il gas non deve fermarsi.
static func fine(strati: Array, tipo: String, vuoto: Callable) -> ArrayMesh:
	var caso := RandomNumberGenerator.new()
	caso.seed = 1100
	var st := _comincia()
	var quante := NUVOLE_DELLA_FINE / 3 if tipo == PaginaDellaFine.DEBOLE else NUVOLE_DELLA_FINE
	for i in quante:
		var quale := mini(int(caso.randf() * strati.size()), strati.size() - 1)
		var fuori: float = strati[quale][1]
		var dentro: float = strati[quale + 1][1] if quale + 1 < strati.size() else 0.0
		var q := lerpf(dentro, fuori, caso.randf())
		var angolo := caso.randf() * TAU
		var via := lerpf(ARRIVA.x, ARRIVA.y, q) * caso.randf_range(0.84, 1.16)
		var alto := 1.15
		match tipo:
			PaginaDellaFine.DEBOLE:
				via *= 0.6
			PaginaDellaFine.MAGNETOROTAZIONALE:
				# Due getti opposti lungo un asse (R-COS-2023): quasi tutto il gas va da quelle due parti.
				var asse := -1.19 + (PI if caso.randf() < 0.5 else 0.0)
				if caso.randf() < 0.8:
					angolo = asse + caso.randfn(0.0, 0.24)
					via *= 1.1
				else:
					via *= 0.45
			PaginaDellaFine.NEBULOSA:
				# Gusci uno dentro l'altro, ancora tondi (R-COS-2052).
				via = lerpf(170.0, 420.0, fuori) + caso.randfn(0.0, 16.0)
				alto = 1.05
		var raggio := q * CameraDellaStella.raggio_nella_vista_stella + via
		if vuoto.call(Vector2(cos(angolo), sin(angolo) * alto) * raggio):
			continue
		var tinta: Color = (strati[quale][0] as Color).lerp(ColoriDegliOggetti.LUCE_DEL_GAS_CALDO, 0.12 * caso.randf())
		tinta.a = OPACITA_DELLA_FINE * caso.randf_range(0.65, 1.0)
		_nuvola(st, Color(angolo, q, via, caso.randf()),
			Color(caso.randf_range(LARGHE.x, LARGHE.y), caso.randf() * TAU, alto, caso.randf()), tinta, caso.randi())
	return _finisci(st, FINE, {})


## Punti ben sparsi su una sfera (la spirale di Fibonacci).
static func sulla_sfera(i: int, quanti: int) -> Vector3:
	var alto := 1.0 - 2.0 * (i + 0.5) / quanti
	var largo := sqrt(1.0 - alto * alto)
	return Vector3(largo * cos(i * PezziDelFondale.ANGOLO_D_ORO), alto, largo * sin(i * PezziDelFondale.ANGOLO_D_ORO))


static func _comincia() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	st.set_custom_format(1, SurfaceTool.CUSTOM_RGBA_FLOAT)
	return st


static func _nuvola(st: SurfaceTool, primi: Color, altri: Color, tinta: Color, seme: int) -> void:
	for i in VeliDiGas.TRIANGOLI:
		var angolo := VeliDiGas.ANGOLI[i]
		st.set_color(tinta)
		st.set_uv(VeliDiGas.nella_trama(posmod(seme, VeliDiGas.NUVOLE), angolo))
		st.set_custom(0, primi)
		st.set_custom(1, altri)
		st.add_vertex(Vector3(angolo.x, -angolo.y, 0.0))


static func _finisci(st: SurfaceTool, shader: Shader, numeri: Dictionary) -> ArrayMesh:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("trama", VeliDiGas.TRAMA)
	for nome: String in numeri:
		m.set_shader_parameter(nome, numeri[nome])
	st.set_material(m)
	return st.commit()
