class_name MotiDelleVoci
extends RefCounted
## I moti degli oggetti degli album al tocco: ognuno fa cio che rappresenta, al posto del giro su se stesso. Ci sono due modi.
## Un oggetto che c'e fa cio che fa sempre (la pulsar spazza con i fasci, la fascia di sassi gira attorno al Sole); un evento
## rifa la sua storia e finisce nella figura ferma (la nana esplode, tre nuclei di elio fanno il carbonio). Ogni moto
## comincia e finisce nella figura ferma: "u" va da 0 a 1, e a tutti e due i capi niente e spostato.
##
## Qui si muovono solo nodi e numeri degli shader (moto_dei_solidi.gdshaderinc, moto_del_gas.gdshaderinc): le facce e i
## ciuffi non si ricostruiscono, e il lavoro di un fotogramma e di poche righe. I tempi, le grandezze e i colori sono una
## Licenza di gioco: un collasso di un secondo e un raffreddamento di miliardi di anni durano uguale.
##
## Questa e la base comune, con gli attrezzi; ogni famiglia ha il suo file, con le durate, i pezzi in piu e i moti.

const BAGLIORE := preload("res://vista/bagliore.gdshader")
## I numeri degli shader a riposo: quelli dei solidi, e quelli del gas.
const A_RIPOSO := {"luce_in_piu": 0.0, "ribolle": 0.0, "torce": 0.0, "impulsi": 0.0, "passaggio": 1.0, "notte": 0.0, "giorno": 0.0,
	"largo": 0.0, "accesa": 0.0, "sassi": 0.0, "trema": 0.0,
	"giri_dentro": 0.0, "cade": 0.0, "vento": 0.0, "sulla_strada": 0.0, "sulle_strade": 0.0, "onda": 0.0, "scie": 0.0,
	"forza_del_fronte": 0.0, "caldo": 0.0, "scorre": 0.0, "percorso": 0.0, "a_scaglioni": 0.0, "grande": 1.0, "visto_il_gas": 1.0,
	"sciame": 0.0, "alto": 1.0, "dondola": 0.0, "palla": 0.0, "visto_fino": 100.0, "scintille": 0.0}
## Da dove viene la luce della stella, se non si vede: di fianco, da sinistra in alto.
const DAL_SOLE := Vector3(-0.7, 0.45, 0.55)
## I numeri che a riposo non fanno niente da soli, ma che ogni moto che li usa deve scrivere: tornano al loro valore.
const NEUTRI := {"mezzo": Vector3.ZERO, "stretta": 1.0, "da_dove": Vector3.ZERO, "raggio_dentro": 1.0, "verso": Vector3.ZERO}

var durata: float
var _forma: Dictionary
## Il nome del moto, e la funzione che lo fa.
var _disegno: String
var _moto: Callable
var _gira: Node3D
## Per nome di parte: il nodo, il suo posto nella figura ferma, e i materiali di cio che ha dentro.
var _nodi := {}
var _fermi := {}
var _materiali := {}
## Il gas, con il suo materiale: a ogni fotogramma vuole sapere dove sta.
var _gas := []
## Per materiale, i numeri scritti da quando era a riposo: sono i soli da rimettere a posto.
var _scritti := {}
var _bagliore: MeshInstance3D
## I pezzi che si vedono solo durante il moto.
var _in_piu := []


## Il moto di una voce, se ne ha uno (altrimenti null), attaccato alla parte del suo modello che si muove.
static func della_forma(forma: Dictionary, gira: Node3D) -> MotiDelleVoci:
	var nome := nome_del_moto(forma)
	if gira == null or nome == "":
		return null
	match forma["famiglia"]:
		"nucleo":
			return MotiDeiNuclei.new(forma, gira)
		"destino":
			return MotiDeiDestini.new(forma, gira)
		"sistema":
			return MotiDeiSistemi.new(forma, gira)
		"corpo":
			return (MotiDeiPianeti if MotiDeiPianeti.DURATE.has(nome) else MotiDelSistemaSolare).new(forma, gira)
	return (MotiDellaGalassia if MotiDellaGalassia.DURATE.has(nome) else MotiDellaRagnatela).new(forma, gira)


## Come si chiama il moto di una forma: un corpo lo dice, perche due corpi possono avere la stessa pelle.
static func nome_del_moto(forma: Dictionary) -> String:
	match forma.get("famiglia", ""):
		"nucleo":
			return StorieDeiNuclei.di(forma).get("moto", "")
		"corpo":
			return forma.get("moto", "")
	return forma.get("disegno", "")


## Da gli shader del moto alle parti del modello, che a riposo disegnano la stessa figura: cosi la scheda video li prepara
## quando la scheda si apre, e il tocco non aspetta.
func _init(forma: Dictionary, gira: Node3D) -> void:
	_forma = forma
	_disegno = nome_del_moto(forma)
	_gira = gira
	durata = _durate()[_disegno]
	_moto = _moti()[_disegno]
	_nodi["gira"] = gira
	_fermi["gira"] = gira.transform
	_materiali["gira"] = []
	_prendi(gira)


# ---------- cio che ogni famiglia dice di se ----------

## Quanti secondi dura ogni moto.
func _durate() -> Dictionary:
	return {}


## La funzione di ogni moto.
func _moti() -> Dictionary:
	return {}


## I nomi dei pezzi in piu di questo moto, e come si fa ognuno.
func _nomi_dei_pezzi() -> Array:
	return []


func _fai_il_pezzo(_quale: String) -> Node3D:
	return null


## Vero se il gas arriva apposta dal bordo del riquadro, e non deve svanire prima.
func _arriva_dal_bordo() -> bool:
	return false


# ---------- le parti ----------

func _prendi(nodo: Node) -> void:
	for figlio in nodo.get_children():
		_prendi(figlio)
	if nodo is Node3D and not str(nodo.name).begins_with("@") and nodo != _gira:
		_registra(str(nodo.name), nodo)


func _registra(nome: String, nodo: Node3D) -> void:
	_nodi[nome] = nodo
	_fermi[nome] = nodo.transform
	_materiali[nome] = _dentro(nodo)


## I materiali di cio che sta dentro un nodo, ognuno con lo shader del moto.
func _dentro(nodo: Node) -> Array:
	var fatti := []
	if nodo is GeometryInstance3D:
		if nodo.has_meta("moto"):
			fatti.append(nodo.get_meta("moto"))
		else:
			# Le palline di un nucleo sono ripetute come i ciuffi, ma sono solidi: il gas ha il suo materiale sopra.
			var e_gas: bool = nodo is MultiMeshInstance3D and nodo.material_override != null
			var m := ShaderMaterial.new()
			m.shader = Scultura.DEL_GAS_IN_MOTO if e_gas else Scultura.DEL_SOLIDO_IN_MOTO
			nodo.material_override = m
			nodo.set_meta("moto", m)
			if e_gas:
				_gas.append([nodo, m])
			fatti.append(m)
	for figlio in nodo.get_children():
		fatti.append_array(_dentro(figlio))
	return fatti


## I pezzi in piu nascono una volta sola, prima del primo tocco.
func comincia() -> void:
	if _bagliore != null:
		return
	for quale: String in _nomi_dei_pezzi():
		var pezzo := _fai_il_pezzo(quale)
		_registra(quale, pezzo)
		_in_piu.append(quale)
		pezzo.visible = false
	_bagliore = _fai_un_bagliore()
	_bagliore.visible = false


func _fai_un_bagliore() -> MeshInstance3D:
	var fatto := MeshInstance3D.new()
	fatto.mesh = QuadMesh.new()
	var m := ShaderMaterial.new()
	m.shader = BAGLIORE
	fatto.material_override = m
	# Il suo materiale e gia quello del moto: se e un pezzo in piu, non lo si cambia con quello dei solidi.
	fatto.set_meta("moto", m)
	_gira.add_child(fatto)
	return fatto


## Tutto com'e nella figura ferma.
func ferma() -> void:
	al_tempo(1.0)


## La figura al tempo "u" del suo moto, da 0 a 1.
func al_tempo(u: float) -> void:
	_a_riposo()
	if u > 0.0 and u < 1.0:
		_moto.call(u)
	var ai_bordi := 0.0 if _arriva_dal_bordo() else _tra(u, 0.0, 0.06) * (1.0 - _tra(u, 0.94, 1.0))
	for g in _gas:
		if not (g[0] as Node3D).is_visible_in_tree():
			continue
		g[1].set_shader_parameter("ai_bordi", ai_bordi)
		var dove: Transform3D = (g[0] as Node3D).global_transform
		# Un nodo rimpicciolito fino a niente non ha un contrario: il suo gas non si vede comunque.
		if absf(dove.basis.determinant()) > 1e-12:
			g[1].set_shader_parameter("nodo", dove)
			g[1].set_shader_parameter("nodo_al_contrario", dove.affine_inverse())


func _a_riposo() -> void:
	for nome in _nodi:
		_nodi[nome].transform = _fermi[nome]
		_nodi[nome].visible = true
	for quale: String in _in_piu:
		_nodi[quale].visible = false
	for m: ShaderMaterial in _scritti:
		for numero in _scritti[m]:
			m.set_shader_parameter(numero, A_RIPOSO.get(numero, NEUTRI.get(numero)))
	_scritti.clear()
	if _bagliore != null:
		_bagliore.visible = false


# ---------- gli attrezzi ----------

## Da 0 a 1 tra due momenti, dolce ai due capi.
static func _tra(u: float, da: float, fino_a: float) -> float:
	return smoothstep(da, fino_a, u)


## Da 0 a 1 tra due momenti, sempre alla stessa velocita.
static func _dritto(u: float, da: float, fino_a: float) -> float:
	return clampf((u - da) / (fino_a - da), 0.0, 1.0)


## Un colpo: sale fino a "cima" e poi scende, piano all'inizio della salita e alla fine della discesa.
static func _colpo(u: float, da: float, cima: float, fino_a: float) -> float:
	return pow(clampf((u - da) / (cima - da), 0.0, 1.0), 2.0) if u < cima \
		else pow(1.0 - clampf((u - cima) / (fino_a - cima), 0.0, 1.0), 2.0)


## Quanto si e girato, da 0 a 1: parte subito, va regolare e si ferma dolce.
static func _giro(u: float, parte := 0.08, si_ferma := 0.35) -> float:
	var intero := 1.0 - parte / 2.0 - si_ferma / 2.0
	if u < parte:
		return u * u / (2.0 * parte) / intero
	if u > 1.0 - si_ferma:
		return 1.0 - (1.0 - u) * (1.0 - u) / (2.0 * si_ferma) / intero
	return (u - parte / 2.0) / intero


## Il tempo del gas che scorre: parte e si ferma un momento dentro i due capi.
static func _nel_mezzo(u: float) -> float:
	return clampf((u - 0.05) / 0.9, 0.0, 1.0)


## Un'esplosione: veloce all'inizio, poi il gas rallenta.
static func _scoppio(u: float, da: float, fino_a: float) -> float:
	return 1.0 - pow(1.0 - clampf((u - da) / (fino_a - da), 0.0, 1.0), 3.0)


func _metti(parte: String, numeri: Dictionary) -> void:
	for m: ShaderMaterial in _materiali[parte]:
		for numero in numeri:
			m.set_shader_parameter(numero, numeri[numero])
			if A_RIPOSO.has(numero) or NEUTRI.has(numero):
				if not _scritti.has(m):
					_scritti[m] = {}
				_scritti[m][numero] = true


## Una parte piu grande o piu piccola di com'e nella figura, attorno al suo centro.
func _misura(parte: String, quanto: float) -> void:
	_nodi[parte].transform.basis = _nodi[parte].transform.basis.scaled(Vector3.ONE * maxf(quanto, 0.0001))


## Una parte piu larga e piu lunga di com'e nella figura, lungo il suo asse z: i getti che partono, la stella schiacciata.
func _allunga(parte: String, largo: float, lungo: float) -> void:
	_nodi[parte].transform.basis = _nodi[parte].transform.basis \
		* Basis.from_scale(Vector3(maxf(largo, 0.0001), maxf(largo, 0.0001), maxf(lungo, 0.0001)))


## Una parte girata attorno a un suo asse.
func _ruota(parte: String, asse: Vector3, angolo: float) -> void:
	_nodi[parte].transform.basis = _nodi[parte].transform.basis * Basis(asse.normalized(), angolo)


## Una parte piu grande attorno a un suo punto, che resta fermo: un arco che sale senza staccarsi dalla superficie.
func _misura_da(parte: String, quanto: float, qui: Vector3) -> void:
	_misura(parte, quanto)
	_nodi[parte].transform.origin = qui + (_fermi[parte].origin - qui) * quanto


## Dove sta su un'orbita allungata chi si muove come vuole Keplero, piu in fretta quando e vicino: l'angolo dal mezzo
## dell'orbita. "m" cresce regolare con il tempo, "e" e quanto l'orbita e allungata.
static func _anomalia(m: float, e: float) -> float:
	var a := m
	for _i in 12:
		a -= (a - e * sin(a) - m) / (1.0 - e * cos(a))
	return a


## Un lampo davanti a tutto. "ordine" dice se si disegna sopra il gas (1) o prima (-1).
func _lampo_di_luce(forza: float, tinta: Color, largo := 3.4, dove := Vector3(0.0, 0.0, 1.5), ordine := 1) -> void:
	_accendi(_bagliore, forza, tinta, largo, dove, ordine)


func _accendi(bagliore: MeshInstance3D, forza: float, tinta: Color, largo: float, dove: Vector3, ordine: int) -> void:
	if forza <= 0.004:
		return
	bagliore.visible = true
	bagliore.transform = Transform3D(Basis.from_scale(Vector3.ONE * largo), dove)
	bagliore.material_override.render_priority = ordine
	bagliore.material_override.set_shader_parameter("forza", forza)
	bagliore.material_override.set_shader_parameter("tinta", tinta)


## La luce attorno a un corpo che brilla: sta dietro, e il corpo e il suo gas la coprono.
func _alone(forza: float, tinta: Color, largo := 4.2) -> void:
	_lampo_di_luce(forza, tinta, largo, Vector3(0.0, 0.0, -1.2), -1)


## Il disco che gira come vuole Keplero: "giri" quelli del gas piu interno, che sta a "dentro".
func _disco(parte: String, quanto: float, giri: float, dentro: float) -> void:
	_metti(parte, {"gira": quanto, "giri_dentro": giri, "raggio_dentro": dentro})


## Il gas dell'esplosione di prima, che si allarga e si perde nel buio.
func _disperdi(parte: String, u: float, fine: float) -> void:
	_metti(parte, {"grande": 1.0 + 0.7 * u / fine, "visto_il_gas": 1.0 - _tra(u, 0.0, fine)})


## Il gas di un'esplosione nuova, che arriva alla figura ferma.
func _esplodi(parte: String, u: float, da: float, fino_a: float, caldo_fino: float, colore := ColoriDegliOggetti.LUCE_CALDA) -> void:
	_metti(parte, {"grande": maxf(_scoppio(u, da, fino_a), 0.02), "a_scaglioni": 0.8,
		"visto_il_gas": _tra(u, da, da + 0.015), "caldo": 1.0 - _tra(u, da, caldo_fino), "colore_caldo": _luce(colore)})


static func _luce(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


## Acceso per tutto il moto, tranne ai due capi.
static func _acceso(u: float, capo := 0.1) -> float:
	return _tra(u, 0.0, capo) * (1.0 - _tra(u, 1.0 - capo, 1.0))


## La camera che si allontana: tutta la figura piu piccola, attorno al suo mezzo.
func _lontano(quanto: float) -> void:
	_misura("gira", quanto)


func _sposta(parte: String, di_quanto: Vector3) -> void:
	_nodi[parte].transform.origin = _fermi[parte].origin + di_quanto


## Un pezzo in piu che si vede: quanto e grande, dove sta e come e girato.
func _porta(parte: String, dove: Vector3, quanto := 1.0, giro := Basis.IDENTITY) -> void:
	_nodi[parte].visible = quanto > 0.001
	_nodi[parte].transform = Transform3D(giro.scaled(Vector3.ONE * maxf(quanto, 0.0001)), dove)


## Quanti nodi si chiamano "nome 0", "nome 1" e cosi via.
func _quanti(nome: String) -> int:
	var n := 0
	while _nodi.has("%s %d" % [nome, n]):
		n += 1
	return n


## Il gas lungo le sue strade, da 0 a "giri" volte tutta la strada.
func _scorri(parte: String, strade: Array, u: float, giri := 1.0) -> void:
	var punti := PackedVector3Array()
	punti.resize(24)
	var quanti := [4, 4, 4, 4]
	for k in strade.size():
		quanti[k] = strade[k].size()
		for i in quanti[k]:
			punti[k * 6 + i] = strade[k][i]
	_metti(parte, {"sulle_strade": 1.0, "strade": punti, "a_ciclo": 1.0, "scorre": _acceso(u, 0.08), "percorso": giri * _nel_mezzo(u),
		"punti_delle_strade": Vector4i(quanti[0], quanti[1], quanti[2], quanti[3])})


## Il gas che esce dal centro e si rinnova, tra due raggi; con "giri" sotto zero entra.
func _soffia(parte: String, u: float, da: float, fino_a: float, giri := 1.0, da_dove := Vector3.ZERO) -> void:
	_metti(parte, {"vento": giri * _nel_mezzo(u), "tra_i_raggi": Vector2(da, fino_a), "da_dove": da_dove, "scorre": _acceso(u, 0.08)})


## Tante parti dallo stesso nome che girano attorno al centro, ognuna sulla sua orbita, a giri interi.
func _sciame(nome: String, quanto: float, giri := 3.0) -> void:
	for i in _quanti(nome):
		var parte := "%s %d" % [nome, i]
		var qui: Vector3 = _fermi[parte].origin
		var asse := qui.cross(Vector3(sin(i * 2.4), cos(i * 3.7), sin(i * 5.1 + 1.0)))
		asse = asse.normalized() if asse.length() > 0.001 else Vector3.UP
		var fatti := maxf(floorf(giri * (1.0 - 0.7 * minf(qui.length(), 1.0)) + fposmod(i * 0.618, 1.0)), 1.0)
		_nodi[parte].transform.origin = qui.rotated(asse, fatti * TAU * quanto)


## La luce del Sole che viene da "sole" (x a destra, y in su, z verso chi guarda).
func _al_sole(parte: String, notte: float, sole := DAL_SOLE) -> void:
	_metti(parte, {"notte": notte, "sole": sole})


## Una superficie che cambia: "quanto" ne ha ancora il colore di prima.
func _era(parte: String, colore: Color, quanto: float, brilla := 0.5, verso := Vector3.ZERO, fronte := ColoriDegliOggetti.LAVA) -> void:
	_metti(parte, {"prima": _luce(colore), "brilla_prima": brilla, "passaggio": 1.0 - quanto, "verso": verso,
		"sul_fronte": _luce(fronte), "acceso_il_fronte": 0.3})
