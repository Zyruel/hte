class_name SchegeDellaStella
extends RefCounted
## Rompe il solido della stella della Run nelle sue facce (R-COS-2019), per la fine della run: ogni pezzo diventa una
## mesh in cui ogni triangolo conosce il suo centro, la sua direzione di volo e un numero a caso, e un solo materiale
## (schegge_della_stella.gdshader) le muove tutte da un solo tempo. Si fa una volta sola, quando la stella muore.

## Le fini nell'ordine dello shader (PaginaDellaFine.tipo_della_fine).
const FINI := [PaginaDellaFine.DEBOLE, PaginaDellaFine.SUPERNOVA, PaginaDellaFine.COLLASSO,
	PaginaDellaFine.MAGNETOROTAZIONALE, PaginaDellaFine.NEBULOSA]
const SHADER := "res://vista/schegge_della_stella.gdshader"
## Lo scuro di stella_solida_tono.gdshaderinc.
const SCURO := Color(0.043, 0.067, 0.125)


## Cambia i pezzi della stella, gia costruiti e inquadrati, nelle schegge. "stato" e quello con cui e stata costruita
## (PaginaDellaFine.stato_della_stella). Restituisce il materiale, con il tempo a zero.
static func rompi(stella: StellaSolida, stato: Dictionary) -> ShaderMaterial:
	var materiale := ShaderMaterial.new()
	materiale.shader = load(SHADER)
	var strati := stella.quanti_strati()
	var apertura := CameraDellaStella.raggio_dell_apertura(strati) * StellaSolida.UNITA
	materiale.set_shader_parameter("apertura", apertura)
	materiale.set_shader_parameter("pivot", Vector3(0, 0, -CameraDellaStella.CENTRO_DELLA_SFERA * apertura))
	materiale.set_shader_parameter("strati", strati)
	var nube := PackedVector3Array()
	for colore: Color in ColoriDegliOggetti.NUBE:
		nube.append(StellaSolida.in_vettore(colore))
	materiale.set_shader_parameter("colori_della_nube", nube)
	for pezzo: MeshInstance3D in stella.pezzi():
		var nome := String(pezzo.name)
		# Il disco del gas non fa parte della stella che si rompe.
		if nome == "Gas":
			pezzo.visible = false
			continue
		var genere := 0
		var strato := 0
		if nome.begins_with("Gradino"):
			genere = 1
			strato = int(nome.trim_prefix("Gradino"))
		elif nome.begins_with("Strato"):
			genere = 2
			strato = int(nome.trim_prefix("Strato")) - 1
		elif nome == "Cuore":
			genere = 3
		pezzo.visible = true
		pezzo.mesh = _rotta(pezzo, genere * 10 + strato, _colori_del_pezzo(pezzo, genere, strato, stato),
			genere == 2 and _spento(stato, strato), materiale.get_shader_parameter("pivot"))
		# La cupola era grande quanto il cuore di quel momento: la sua misura ora e nei vertici.
		pezzo.transform = Transform3D.IDENTITY
		pezzo.material_override = materiale
		# Le schegge escono dal riquadro della mesh di prima: Godot non le deve scartare.
		pezzo.extra_cull_margin = apertura * 20.0
	return materiale


static func _spento(stato: Dictionary, strato: int) -> bool:
	var righe: Array = stato["strati"]
	return strato < righe.size() and not righe[strato]["acceso"]


## I colori di un pezzo come li vede la Run, [pieno, labbro]: la superficie ha quelli che lo shader ha adesso, la
## parete di un gradino il colore del suo lato, il cuore prende il colore del ferro man mano che si riempie
## (R-COS-2090). Vuoto: quello dei vertici.
static func _colori_del_pezzo(pezzo: MeshInstance3D, genere: int, strato: int, stato: Dictionary) -> Array:
	var suo := pezzo.material_override as ShaderMaterial
	var colore: Variant = null
	if genere == 0:
		return [_colore(suo.get_shader_parameter("colore_pieno")), _colore(suo.get_shader_parameter("colore_del_labbro"))]
	if genere == 1:
		colore = _colore(suo.get_shader_parameter("colore_del_lato"))
	if genere == 3:
		colore = StellaSolida.colore_del_cuore(stato)
	return [] if colore == null else [colore, colore]


static func _colore(v: Vector3) -> Color:
	return Color(v.x, v.y, v.z)


## La mesh di un pezzo rotta nelle sue facce, ognuna dov'e adesso a schermo: lo shader di prima spostava i vertici
## degli strati e dei gradini al raggio del momento, e la cupola aveva la misura del cuore.
static func _rotta(pezzo: MeshInstance3D, tipo: int, colori_del_pezzo: Array, spento: bool,
		pivot: Vector3) -> ArrayMesh:
	var prima := pezzo.material_override as ShaderMaterial
	var fuori: Variant = prima.get_shader_parameter("raggio_fuori")
	var dentro: Variant = prima.get_shader_parameter("raggio_dentro")
	var dati := (pezzo.mesh as ArrayMesh).surface_get_arrays(0)
	var vertici: PackedVector3Array = dati[Mesh.ARRAY_VERTEX]
	var normali: PackedVector3Array = dati[Mesh.ARRAY_NORMAL]
	var colori: PackedColorArray = dati[Mesh.ARRAY_COLOR]
	var scarti: PackedVector2Array = dati[Mesh.ARRAY_TEX_UV]
	var parti: PackedVector2Array = dati[Mesh.ARRAY_TEX_UV2]
	var indici = dati[Mesh.ARRAY_INDEX]
	for j in vertici.size():
		if fuori != null:
			vertici[j] = StellaSolida.al_suo_raggio(vertici[j], parti[j].x, fuori, dentro)
		vertici[j] = pezzo.transform * vertici[j]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	st.set_custom_format(1, SurfaceTool.CUSTOM_RGBA_FLOAT)
	var quanti: int = indici.size() if indici != null and indici.size() > 0 else vertici.size()
	for i in range(0, quanti, 3):
		var tre := [i, i + 1, i + 2]
		if indici != null and indici.size() > 0:
			tre = [indici[i], indici[i + 1], indici[i + 2]]
		var centro := (vertici[tre[0]] + vertici[tre[1]] + vertici[tre[2]]) / 3.0
		# Il caso di ogni faccia dipende dal suo posto: la stessa fine a ogni riapertura (R-COS-2043).
		var seme := centro.x * 12.9898 + centro.y * 78.233 + centro.z * 37.719 + tipo * 3.1
		var r := PezziDelFondale.caso(seme)
		var d := (centro - pivot).normalized() + Vector3(PezziDelFondale.caso(seme + 1.0) - 0.5,
			PezziDelFondale.caso(seme + 2.0) - 0.5, PezziDelFondale.caso(seme + 3.0) - 0.5) * 0.5
		for j in tre:
			st.set_normal(normali[j])
			var suo: Color = colori[j]
			if not colori_del_pezzo.is_empty():
				suo = (colori_del_pezzo[0] as Color).lerp(colori_del_pezzo[1], parti[j].x if tipo == 0 else 0.0)
			var scarto := scarti[j]
			# Lo strato non acceso e roccia scura (R-COS-1959), con le stesse parti di stella_solida.gdshader.
			if spento:
				suo = suo.lerp(SCURO, 0.75)
				scarto.x *= 0.3
			st.set_color(suo)
			st.set_uv(scarto)
			st.set_custom(0, Color(centro.x, centro.y, centro.z, tipo))
			st.set_custom(1, Color(d.x, d.y, d.z, r))
			st.add_vertex(vertici[j])
	return st.commit()


