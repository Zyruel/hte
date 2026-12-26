class_name SferaAFacce
extends SubViewportContainer
## Una stella a facce di un colore solo: i corpi sull'asse di Scegli la stella, fermi (R-COS-2118), e la stella scelta in
## grande, che gira piano e passando da una all'altra cresce o si rimpicciolisce (R-COS-2119). La finestra 3D si disegna
## solo quando glielo si chiede (UPDATE_ONCE): una sfera ferma costa come un'immagine.

const SHADER := preload("res://vista/sfera_a_facce.gdshader")

var _finestra := SubViewport.new()
var _corpo := MeshInstance3D.new()
var _materiale := ShaderMaterial.new()
## Il raggio piu grande che il riquadro tiene, quello di adesso e quello a cui sta andando, in punti.
var _massimo: float
var _raggio: float
var _verso: float
var _gira := false
var _dall_ultimo_passo := 0.0


## "raggio_massimo" fa la misura del riquadro; "gira" la fa girare piano, se le animazioni non sono ridotte.
func _init(raggio_massimo: float, colore: Color, gira := false) -> void:
	_massimo = raggio_massimo
	_raggio = raggio_massimo
	_verso = raggio_massimo
	_gira = gira and not _ridotte()
	custom_minimum_size = Vector2.ONE * ceilf(2.0 * raggio_massimo * Stile.CORNICE_DELLA_SFERA)
	size = custom_minimum_size
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finestra.own_world_3d = true
	_finestra.transparent_bg = true
	_finestra.msaa_3d = Viewport.MSAA_4X
	_finestra.render_target_update_mode = SubViewport.UPDATE_ONCE
	# Senza prospettiva il raggio sullo schermo e quello chiesto.
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.0 * Stile.CORNICE_DELLA_SFERA
	camera.position = Vector3(0.0, 0.0, 4.0)
	_finestra.add_child(camera)
	_materiale.shader = SHADER
	_materiale.set_shader_parameter("colore", StellaSolida.in_vettore(colore))
	_corpo.mesh = _maglia(Stile.VOLTE_DELLA_SFERA_GRANDE if raggio_massimo >= Stile.RAGGIO_DELLA_SFERA_FINE
		else Stile.VOLTE_DELLA_SFERA_PICCOLA)
	_corpo.material_override = _materiale
	_finestra.add_child(_corpo)
	add_child(_finestra)
	set_process(_gira)


## Porta la sfera a questo raggio e a questo colore. Il colore cambia subito; la misura cresce o cala in un attimo, o
## subito con le animazioni ridotte (R-GEN-458).
func diventa(raggio: float, colore: Color, subito := false) -> void:
	_materiale.set_shader_parameter("colore", StellaSolida.in_vettore(colore))
	_verso = raggio
	if subito or _ridotte():
		_raggio = raggio
		_corpo.scale = Vector3.ONE * (_raggio / _massimo)
	else:
		set_process(true)
	_finestra.render_target_update_mode = SubViewport.UPDATE_ONCE


func _process(delta: float) -> void:
	var cresce := not is_equal_approx(_raggio, _verso)
	if cresce:
		_raggio = move_toward(_raggio, _verso, _massimo * delta / Stile.SECONDI_PER_CAMBIARE_STELLA)
		_corpo.scale = Vector3.ONE * (_raggio / _massimo)
	_dall_ultimo_passo += delta
	# Girando piano bastano pochi disegni al secondo; mentre cambia misura, uno per fotogramma.
	if cresce or (_gira and _dall_ultimo_passo >= Stile.PASSO_DEL_GIRO_DELLA_SFERA):
		if _gira:
			_corpo.rotate_y(deg_to_rad(Stile.GRADI_AL_SECONDO_DELLA_SFERA) * _dall_ultimo_passo)
		_dall_ultimo_passo = 0.0
		_finestra.render_target_update_mode = SubViewport.UPDATE_ONCE
	elif not _gira:
		set_process(false)


## Un SubViewportContainer, entrando nella scena e ogni volta che torna visibile, rimette da se la sua finestra a
## disegnare a ogni fotogramma: qui torna ferma.
func _notification(cosa: int) -> void:
	if cosa in [NOTIFICATION_ENTER_TREE, NOTIFICATION_VISIBILITY_CHANGED] and is_visible_in_tree():
		_finestra.set_deferred("render_target_update_mode", SubViewport.UPDATE_ONCE)


static func _ridotte() -> bool:
	return RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)


## La sfera di raggio 1, a facce piatte, ognuna con la sua normale e un tono suo.
static func _maglia(volte: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var facce := PezziDelleImmagini.facce_della_sfera(1.0, volte, Stile.SEME_DELLA_SFERA, Stile.SCARTO_DELLA_SFERA)
	for i in facce.size():
		var f: Array = facce[i]
		st.set_normal(f[4])
		st.set_uv(Vector2((PezziDelFondale.caso(Stile.SEME_DELLA_SFERA + i) - 0.5) * 2.0 * Stile.TONO_DELLE_FACCE, 0.0))
		for v in [f[0], f[1], f[2]]:
			st.add_vertex(v)
	return st.commit()
