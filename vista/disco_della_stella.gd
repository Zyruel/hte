class_name DiscoDellaStella
extends MeshInstance3D
## Il disco del gas attorno alla stella della Run (R-COS-2260, R-COS-2388): un velo morbido a fasce e, sopra, migliaia di
## grani finissimi, niente facce, che sono dei solidi. Non e un pezzo della stella: sta fermo mentre lei oscilla, respira
## e si gonfia. La forma si fa una volta, come i pezzi del solido; a farlo girare e lo shader (gas_della_stella.gdshader),
## a cui si danno solo i secondi. Le misure sono in parti del raggio della stella.

## Le fasce del gas, da dentro a fuori: {da, largo, quanta parte dei grani ci sta}. L'ultima parte e sparsa ovunque.
const FASCE := [[1.2, 0.13, 0.3], [1.42, 0.17, 0.32], [1.68, 0.2, 0.24]]
const RAGGIO_DI_DENTRO := 1.2
const RAGGIO_DI_FUORI := 2.15
const GRANI := 8500
const GRANI_CHE_SCENDONO := 420
## Quanto un grano sta sopra o sotto il piano, e quanto e grande, in punti del disegno.
const SPESSORE := 0.018
const GRANO_PICCOLO := 1.6
const GRANO_GRANDE := 5.0
## Quanti grani, uno su questi, sono quasi bianchi.
const UN_GRANO_CHIARO_SU := 10
## Quanto gira il gas al raggio della stella, in radianti al secondo: piu fuori piu piano, come il raggio alla meno uno
## e mezzo.
const GIRO := 0.82
const SPICCHI := 72
const ANELLI := 6

enum Pezzo { GRANO, CHE_SCENDE, VELO }

## Il velo, sotto i grani, e i due materiali, che hanno gli stessi parametri.
var _velo_a_schermo := MeshInstance3D.new()
var _materiali: Array[ShaderMaterial] = []


func _init() -> void:
	name = "Gas"
	for percorso: String in ["res://vista/velo_della_stella.gdshader", "res://vista/gas_della_stella.gdshader"]:
		var m := StellaSolida._materiale(percorso)
		m.render_priority = 1 + _materiali.size()
		_materiali.append(m)
	_velo_a_schermo.material_override = _materiali[0]
	material_override = _materiali[1]
	add_child(_velo_a_schermo)


## Da lo stesso parametro al velo e ai grani.
func scrivi(nome: String, valore: Variant) -> void:
	for m in _materiali:
		StellaSolida._scrivi(m, nome, valore)


## Rifa il disco attorno a una stella di quel raggio, in unita del mondo 3D.
func costruisci(raggio: float) -> void:
	mesh = _grani(raggio).commit()
	_velo_a_schermo.mesh = _velo(raggio).commit()
	# I vertici li sposta lo shader: il riquadro con cui Godot decide se il pezzo e in vista va dato a mano.
	var largo := RAGGIO_DI_FUORI * 1.1 * raggio
	custom_aabb = AABB(-Vector3.ONE * largo, Vector3.ONE * largo * 2.0)
	_velo_a_schermo.custom_aabb = custom_aabb
	scrivi("raggio", raggio)


## L'anello piatto su cui lo shader disegna il velo.
static func _velo(raggio: float) -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color.WHITE)
	st.set_uv(Vector2(Pezzo.VELO, 0.0))
	st.set_uv2(Vector2.ZERO)
	for j in ANELLI:
		var r0 := lerpf(RAGGIO_DI_DENTRO - 0.08, RAGGIO_DI_FUORI, float(j) / ANELLI) * raggio
		var r1 := lerpf(RAGGIO_DI_DENTRO - 0.08, RAGGIO_DI_FUORI, float(j + 1) / ANELLI) * raggio
		for i in SPICCHI:
			var a0 := i * TAU / SPICCHI
			var a1 := (i + 1) * TAU / SPICCHI
			var angoli := [Vector3(r0, a0, 0.0), Vector3(r0, a1, 0.0), Vector3(r1, a1, 0.0), Vector3(r1, a0, 0.0)]
			for k: int in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(angoli[k])
	return st


## I grani: punti, uno per vertice. Quelli che scendono hanno il raggio e l'angolo dallo shader.
static func _grani(raggio: float) -> SurfaceTool:
	var caso := RandomNumberGenerator.new()
	caso.seed = 7
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_POINTS)
	for i in GRANI:
		var q := _in_una_fascia(caso)
		# La tinta va da quella calda, vicino alla stella, a quella di fuori.
		var fuori := inverse_lerp(RAGGIO_DI_DENTRO, RAGGIO_DI_FUORI, q)
		var chiaro := 0.35 if i % UN_GRANO_CHIARO_SU == 0 else (caso.randf() - 0.5) * 0.3
		st.set_color(Color(1.0 - fuori, 0.5 + chiaro, 0.0, 0.35 + 0.65 * pow(caso.randf(), 1.5)))
		st.set_uv(Vector2(Pezzo.GRANO, GIRO / pow(q, 1.5)))
		st.set_uv2(Vector2(_misura(caso), caso.randfn(0.0, SPESSORE) * q))
		st.add_vertex(Vector3(q * raggio, caso.randf() * TAU, 0.0))
	for i in GRANI_CHE_SCENDONO:
		st.set_color(Color(1.0, 0.65, 0.0, 0.8))
		st.set_uv(Vector2(Pezzo.CHE_SCENDE, caso.randf()))
		st.set_uv2(Vector2(_misura(caso), caso.randfn(0.0, SPESSORE)))
		st.add_vertex(Vector3(0.0, caso.randfn(0.0, 0.12) + (i % 3) * TAU / 3.0, 0.0))
	return st


static func _misura(caso: RandomNumberGenerator) -> float:
	return lerpf(GRANO_PICCOLO, GRANO_GRANDE, pow(caso.randf(), 4.0))


static func _in_una_fascia(caso: RandomNumberGenerator) -> float:
	var dove := caso.randf()
	for fascia: Array in FASCE:
		if dove < fascia[2]:
			return fascia[0] + fascia[1] * caso.randf()
		dove -= fascia[2]
	return lerpf(RAGGIO_DI_DENTRO, RAGGIO_DI_FUORI, caso.randf())
