class_name MotiDeiNuclei
extends MotiDelleVoci
## I moti dei nuclei al tocco (R-COS-2442): chi decade decade, chi e stabile rinasce o mostra cio che dice la sua scheda. La storia di ogni nucleo sta in
## logica/storie_dei_nuclei.gd. Le palline sono quelle della figura, spostate e colorate una per una; quelle che non si
## muovono non si riscrivono. Le misure sono quelle del reticolo: due palline vicine distano 1.

const C := preload("res://vista/colori_degli_oggetti.gd")
const DURATE := {"alfa": 6.0, "beta": 5.5, "positrone": 5.5, "cattura": 5.5, "in_due": 5.0, "figlio": 7.0, "colpito": 6.5, "fusione": 6.0,
	"spallazione": 5.5, "lenta": 7.0, "rapida": 6.5, "atomo": 6.0, "brucia": 9.0, "pieno": 7.0,
	"a_tappe": 7.5, "spinge": 7.5, "in_fondo": 8.0}
## Quanto si allontana la camera, perche si veda chi arriva e chi parte.
const DA_LONTANO := 0.6
## Quante palline in piu ha pronte ogni nucleo: i pezzi che avanzano, il raggio cosmico, gli elettroni.
const IN_PIU := 14
## Quanti neutroni arrivano nelle due catture.
const NEUTRONI_LENTI := 3
const NEUTRONI_RAPIDI := 22
## Da che parte parte il nucleo di elio.
const VERSO_DELL_ALFA := Vector3(0.78, 0.55, 0.3)
## Da che parte arriva chi colpisce il nucleo.
const VERSO_DI_CHI_COLPISCE := Vector3(-0.8, 0.65, 0.35)
## I due protoni e i due neutroni di un nucleo di elio, stretti.
const POSTI_DELL_ELIO: Array[Vector3] = [Vector3(0.42, 0.3, 0.2), Vector3(-0.42, -0.3, 0.2), Vector3(0.3, -0.42, -0.2), Vector3(-0.3, 0.42, -0.2)]
const ELETTRONE := C.KILONOVA_BLU
const POSITRONE := C.NEON

var _storia: Dictionary
## Le palline della figura: il loro posto, se sono protoni, com'erano girate e colorate.
var _palline: MultiMesh
var _posti: Array
var _protoni: Array
var _girate: Array[Transform3D] = []
var _colori: Array[Color] = []
var _fin_dove: float
## Dove stanno e di che colore sono adesso, una per una: la scheda video non lo ridice.
var _dove_ora: Array[Transform3D] = []
var _colore_ora: Array[Color] = []
## Quelle spostate dall'ultima volta, da rimettere a posto.
var _mosse := {}
var _altre: MultiMesh
## Per ognuna di quelle in piu che si muove adesso, dove sta e quanto e grande.
var _altre_ora := {}
## I pezzi della fusione: per ognuno le sue palline, i loro posti nel pezzo e da dove arriva.
var _pezzi := []
## Le palline che cambiano o che arrivano, scelte una volta sola.
var _scelte: Array = []


func _init(forma: Dictionary, gira: Node3D) -> void:
	super(forma, gira)
	_storia = StorieDeiNuclei.di(forma)
	_palline = _nodi["palline"].multimesh
	var disposte := ImmaginiDeiNuclei.posti_e_protoni(forma["protoni"], forma["neutroni"])
	_posti = disposte[0]
	_protoni = disposte[1]
	_fin_dove = disposte[2]
	for i in _posti.size():
		_girate.append(Transform3D(_palline.get_instance_transform(i).basis, _posti[i]))
		_colori.append(_palline.get_instance_color(i))
	_dove_ora = _girate.duplicate()
	_colore_ora = _colori.duplicate()


func _durate() -> Dictionary:
	return DURATE


func _nomi_dei_pezzi() -> Array:
	return ["altre"] + {"atomo": ["nube"], "brucia": ["dietro"]}.get(_disegno, [])


func _moti() -> Dictionary:
	return {"alfa": _alfa, "beta": _beta, "positrone": _positrone, "cattura": _cattura, "in_due": _in_due, "figlio": _figlio, "colpito": _colpito,
		"fusione": _fusione, "spallazione": _spallazione, "lenta": _lenta, "rapida": _rapida, "atomo": _atomo,
		"brucia": _brucia, "pieno": _pieno,
		"a_tappe": _a_tappe, "spinge": _spinge, "in_fondo": _in_fondo}


func _fai_il_pezzo(quale: String) -> Node3D:
	if quale == "nube":
		return PezziDeiMoti.nube(_gira, 1.9, ELETTRONE, C.STRATO_DI_IDROGENO, 620, 5.0, 0.12)
	if quale == "dietro":
		return _fai_un_bagliore()
	_altre = MultiMesh.new()
	_altre.transform_format = MultiMesh.TRANSFORM_3D
	_altre.use_colors = true
	_altre.mesh = _palline.mesh
	_altre.instance_count = IN_PIU + (_posti.size() if _disegno == "in_fondo" else 0)
	var istanze := MultiMeshInstance3D.new()
	istanze.multimesh = _altre
	_gira.add_child(istanze)
	return istanze


func _a_riposo() -> void:
	super()
	for i: int in _mosse:
		_scrivi(i, _girate[i], _colori[i])
	_mosse.clear()
	for i: int in _altre_ora:
		_altre.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3.ZERO))
	_altre_ora.clear()


## I pezzi e le palline che cambiano si scelgono una volta sola, prima del primo tocco.
func comincia() -> void:
	super()
	if not _scelte.is_empty() or not _pezzi.is_empty():
		return
	match _disegno:
		"alfa", "spinge":
			_scelte = _verso(VERSO_DELL_ALFA, 2, true) + _verso(VERSO_DELL_ALFA, 2, false)
		"beta", "positrone", "cattura":
			_scelte = _verso(Vector3(0.3, 0.1, 1.0), _storia["volte"], _disegno != "beta")
		"in_due":
			_pezzi = _dividi([[2, 2], [2, 2]])
		"figlio":
			for k: int in _storia["volte"]:
				_scelte += _verso(Vector3(-0.4 + 0.9 * k, 0.3 - 0.6 * k, 1.0), 1, _storia.has("da_neutrone"), _scelte)
		"fusione", "in_fondo", "colpito":
			_pezzi = _dividi(_storia["pezzi"])
		"lenta":
			_scegli_i_neutroni(NEUTRONI_LENTI)
			_scelte += _verso(Vector3(-0.2, 0.2, 1.0), 1, true)
		"a_tappe":
			_scelte = _verso(Vector3.LEFT, 2, true) + _verso(Vector3.LEFT, 1, false)
		"pieno":
			_scegli_i_neutroni(2)
		"rapida":
			_scegli_i_neutroni(NEUTRONI_RAPIDI)
			for k in 8:
				_scelte += _verso(Vector3(cos(2.4 * k), sin(2.4 * k), 1.1).normalized(), 1, true, _scelte)


# ---------- le palline ----------

func _scrivi(i: int, dove: Transform3D, colore: Color) -> void:
	_palline.set_instance_transform(i, dove)
	_palline.set_instance_color(i, colore)
	_dove_ora[i] = dove
	_colore_ora[i] = colore


## Una pallina della figura in un altro posto, grande "quanto" di com'e.
func _pallina(i: int, dove: Vector3, quanto := 1.0) -> void:
	_scrivi(i, Transform3D(_girate[i].basis * maxf(quanto, 0.0001), dove), _colore_ora[i])
	_mosse[i] = true


## Quanto una pallina e ancora dell'altro tipo: un neutrone che e stato protone, o il contrario; "accesa" mentre cambia.
func _dell_altro_tipo(i: int, quanto: float, accesa := 0.0) -> void:
	var altro := ImmaginiDeiNuclei.colore_di_una_pallina(not _protoni[i], ImmaginiDeiNuclei.luce_nel_nucleo(_posti[i], _fin_dove))
	_scrivi(i, _dove_ora[i], _colori[i].lerp(altro, quanto).lerp(C.LUCE_CALDA, accesa))
	_mosse[i] = true


## Una pallina in piu: un protone, un neutrone, un elettrone (piu piccolo e del suo colore).
func _altra(k: int, dove: Vector3, colore: Color, quanto := 1.0) -> void:
	_nodi["altre"].visible = true
	_altre.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * maxf(quanto, 0.0001)), dove))
	_altre.set_instance_color(k, colore)
	_altre_ora[k] = [dove, quanto]


## Le palline piu avanti in una direzione, tra i protoni o tra i neutroni; senza quelle gia prese.
func _verso(direzione: Vector3, quante: int, protoni: bool, prese := []) -> Array:
	var buone := range(_posti.size()).filter(func(i: int) -> bool: return _protoni[i] == protoni and not i in prese)
	buone.sort_custom(func(a: int, b: int) -> bool: return _posti[a].dot(direzione) > _posti[b].dot(direzione))
	return buone.slice(0, quante)


func _si_allontana(u: float, quanto := DA_LONTANO) -> void:
	_lontano(1.0 - (1.0 - quanto) * _acceso(u, 0.14))
	_metti("palline", {"trema": 0.05 * _acceso(u), "quando": u * durata * 0.25})


func _lampo(u: float, quando: float, dove: Vector3, forza := 1.0, largo := 2.6) -> void:
	_lampo_di_luce(forza * _colpo(u, quando - 0.015, quando + 0.015, quando + 0.16), C.LUCE_CALDA, largo * (0.6 + 0.4 * _fin_dove),
		dove + Vector3(0.0, 0.0, _fin_dove))


# ---------- chi decade ----------

## Due protoni e due neutroni si staccano insieme: e un nucleo di elio, che se ne va.
func _alfa(u: float) -> void:
	_si_allontana(u)
	var verso := VERSO_DELL_ALFA.normalized()
	var si_stringe := _tra(u, 0.12, 0.34)
	var va := pow(_dritto(u, 0.36, 0.72), 1.4)
	var torna := _tra(u, 0.8, 0.95)
	var mezzo := verso * (_fin_dove + 0.25 * sin(u * 170.0) * si_stringe * (1.0 - _tra(u, 0.34, 0.36)) + 0.2)
	for k in 4:
		var stretta := mezzo + POSTI_DELL_ELIO[k]
		var i: int = _scelte[k]
		if u < 0.78:
			_pallina(i, (_posti[i] as Vector3).lerp(stretta, si_stringe) + verso * va * (2.2 * _fin_dove + 2.0))
		else:
			_pallina(i, _posti[i], torna)
	_sposta("palline", -verso * 0.16 * _fin_dove * _colpo(u, 0.35, 0.42, 0.8))
	_lampo(u, 0.36, verso * _fin_dove, 0.9, 1.6)


## Un neutrone diventa un protone, e un elettrone scappa via.
func _beta(u: float) -> void:
	_cambia_da_solo(u, ELETTRONE, false)


## Un protone diventa un neutrone, ed esce un positrone; due lampi di luce lo spengono.
func _positrone(u: float) -> void:
	_cambia_da_solo(u, POSITRONE, false)


## Un elettrone dell'atomo cade nel nucleo, e un protone diventa un neutrone.
func _cattura(u: float) -> void:
	_cambia_da_solo(u, ELETTRONE, true)


## Uno o due nucleoni cambiano tipo. "entra" vero: la particella arriva da fuori, altrimenti parte.
func _cambia_da_solo(u: float, colore: Color, entra: bool) -> void:
	_si_allontana(u)
	var volte: int = _storia["volte"]
	var quando := 0.4
	for k in volte:
		var i: int = _scelte[k]
		var qui: Vector3 = _posti[i]
		var carico := _tra(u, 0.12, quando) * (1.0 - _tra(u, quando, quando + 0.1))
		_pallina(i, qui + Vector3(sin(u * 260.0), cos(u * 230.0), 0.4) * 0.1 * carico, 1.0 + 0.25 * carico)
		_dell_altro_tipo(i, _tra(u, quando - 0.01, quando + 0.02) * (1.0 - _tra(u, 0.84, 0.98)), 0.8 * carico)
		var verso := Vector3(0.9 - 1.7 * k, 0.5 - 0.15 * k, 0.55).normalized()
		_la_particella(u, k, qui, verso, quando, colore, entra)
		if colore == POSITRONE:
			_lampo_di_luce(1.1 * _colpo(u, 0.6, 0.63, 0.78), C.RAGGI_COSMICI, _fin_dove, qui + verso * _fin_dove * 1.25)
	if u < 0.6:
		_lampo(u, quando, _posti[_scelte[0]], 0.9, 1.5)


func _la_particella(u: float, k: int, qui: Vector3, verso: Vector3, quando: float, colore: Color, entra: bool) -> void:
	var strada := 2.0 * _fin_dove + 2.0
	if entra and u > 0.1 and u < quando:
		var t := (u - 0.1) / (quando - 0.1)
		var attorno := verso.rotated(Vector3(0.2, 0.9, 0.3).normalized(), 5.0 * (1.0 - t))
		_altra(k, qui + attorno * strada * (1.0 - t * t), colore, 0.42)
	elif not entra and u > quando and u < (0.62 if colore == POSITRONE else 0.9):
		var via := (u - quando) / 0.34
		_altra(k, qui + verso * (_fin_dove * 1.25 * minf(via * 1.6, 1.0) if colore == POSITRONE else strada * via * 1.2), colore, 0.42)


## Non sta insieme: si spezza subito in due nuclei di elio. Poi due nuclei di elio si incontrano, e per un attimo c'e di nuovo.
func _in_due(u: float) -> void:
	_si_allontana(u)
	var trema := _tra(u, 0.08, 0.26) * (1.0 - _tra(u, 0.28, 0.32))
	var via := pow(_dritto(u, 0.28, 0.58), 1.2) * (1.0 - pow(_dritto(u, 0.62, 0.86), 2.0))
	for k in 2:
		var pezzo: Dictionary = _pezzi[k]
		var dove: Vector3 = pezzo["verso"] * ((1.45 * _fin_dove) * via + 0.12 * sin(u * 220.0) * trema)
		for j in pezzo["palline"].size():
			var i: int = pezzo["palline"][j]
			_pallina(i, (_posti[i] as Vector3).lerp(pezzo["posti"][j] + pezzo["verso"] * 0.95, _tra(u, 0.1, 0.3) * (1.0 - _tra(u, 0.84, 0.94))) + dove)
	_lampo(u, 0.3 if u < 0.6 else 0.86, Vector3.ZERO, 0.8)


## Prima era un altro nucleo: uno alla volta i protoni di troppo prendono un elettrone e diventano neutroni; con "da_neutrone" e
## un neutrone che diventa protone, e l'elettrone esce.
func _figlio(u: float) -> void:
	_si_allontana(u)
	var volte: int = _storia["volte"]
	for k in volte:
		var quando := (0.36 if volte > 1 else 0.48) + 0.28 * k
		if _storia.has("da_neutrone"):
			_diventa_protone(u, _scelte[k], k, quando)
			_lampo(u, quando, _posti[_scelte[k]], 0.8, 1.5)
		else:
			_diventa_neutrone(u, k, quando)


## Un neutrone della figura che prima era un protone: cambia a "quando", con un elettrone che gli cade dentro o un positrone che
## esce e si spegne in un lampo.
func _diventa_neutrone(u: float, k: int, quando: float) -> void:
	var i: int = _scelte[k]
	var carico := _tra(u, quando - 0.14, quando) * (1.0 - _tra(u, quando, quando + 0.08))
	_pallina(i, _posti[i], 1.0 + 0.3 * carico)
	_dell_altro_tipo(i, _tra(u, 0.02, 0.12) * (1.0 - _tra(u, quando, quando + 0.03)), 0.8 * carico)
	var verso := Vector3(-0.8 + 1.6 * k, 0.6, 0.5).normalized()
	if k in _storia.get("positroni", []):
		_la_particella(u - quando + 0.4, k, _posti[i], verso, 0.4, POSITRONE, false)
		if u > quando + 0.17 and u < quando + 0.26:
			_lampo_di_luce(1.1 * _colpo(u, quando + 0.17, quando + 0.2, quando + 0.26), C.RAGGI_COSMICI, _fin_dove, _posti[i] + verso * _fin_dove * 1.25)
	elif u > quando - 0.22 and u < quando:
		_la_particella(0.1 + (u - quando + 0.22) / 0.22 * 0.3, k, _posti[i], verso, 0.4, ELETTRONE, true)
	if u > quando - 0.02 and u < quando + 0.17:
		_lampo(u, quando, _posti[i], 0.8, 1.5)


## Arriva un pezzo e si unisce, e il nucleo che ne viene non sta insieme cosi: butta via un neutrone, o si rompe in due. Alla
## fine torna la figura. Le palline di chi arriva sono quelle che ai pezzi mancano.
func _colpito(u: float) -> void:
	_si_allontana(u)
	var quando := 0.34
	var cambia := _tra(u, quando, quando + 0.1)
	var via := pow(_dritto(u, quando + 0.12, 0.8), 1.5)
	var torna := _tra(u, 0.82, 0.96)
	var in_piu := 0
	for k in _pezzi.size():
		var pezzo: Dictionary = _pezzi[k]
		var parte: bool = k > 0 or _storia.has("tutti_via")
		var lontano: float = (1.7 * _fin_dove + 2.6) * via if parte else 0.0
		var qui: Vector3 = pezzo["verso"] * (lontano + (0.95 if parte else 0.0) * cambia)
		for j in pezzo["palline"].size():
			var i: int = pezzo["palline"][j]
			if u < 0.8:
				_pallina(i, (_posti[i] as Vector3).lerp(pezzo["posti"][j] + qui, cambia))
			elif parte:
				_pallina(i, _posti[i], torna)
			else:
				_pallina(i, (pezzo["posti"][j] as Vector3).lerp(_posti[i], torna))
		for manca: Array in pezzo["mancano"]:
			_chi_arriva(u, in_piu, manca, qui, quando, parte)
			in_piu += 1
	_sposta("palline", -VERSO_DI_CHI_COLPISCE.normalized() * 0.16 * _fin_dove * _colpo(u, quando, quando + 0.04, 0.6))
	_lampo(u, quando, Vector3.ZERO, 1.2)


## Una pallina del pezzo che arriva: prima viene da lontano insieme alle altre, poi sta nel pezzo che esce.
func _chi_arriva(u: float, k: int, manca: Array, qui: Vector3, quando: float, parte: bool) -> void:
	if u < 0.1 or (parte and u > 0.8):
		return
	var da := VERSO_DI_CHI_COLPISCE.normalized()
	var strada := lerpf(3.2 * _fin_dove + 3.0, _fin_dove * 0.8, _dritto(u, 0.1, quando))
	var dove := (POSTI_DELL_ELIO[k] + da * strada).lerp(manca[0] + qui, _tra(u, quando, quando + 0.1))
	_altra(k, dove, ImmaginiDeiNuclei.PROTONI if manca[1] else ImmaginiDeiNuclei.NEUTRONI, 1.0 - _tra(u, 0.8, 0.92))


# ---------- chi nasce ----------

## I pezzi di una fusione, ognuno con le sue palline: chi arriva da una parte finisce da quella parte.
func _dividi(pezzi: Array) -> Array:
	var fatti := []
	var prese := []
	var versi := [Vector3(-0.94, -0.2, 0.1), Vector3(0.94, 0.2, 0.1), Vector3(0.1, 0.95, 0.2)]
	var ordine := range(pezzi.size())
	ordine.reverse()
	for k: int in ordine:
		var verso: Vector3 = versi[k].normalized()
		var suoi: Array = pezzi[k]
		var protoni := _verso(verso, suoi[0], true, prese)
		var neutroni := _verso(verso, suoi[1], false, prese)
		prese += protoni + neutroni
		var da_solo := ImmaginiDeiNuclei.posti_e_protoni(suoi[0], suoi[1])
		var posti_protoni: Array = range(da_solo[0].size()).filter(func(i: int) -> bool: return da_solo[1][i])
		var posti_neutroni: Array = range(da_solo[0].size()).filter(func(i: int) -> bool: return not da_solo[1][i])
		# Se la fusione poi butta via qualcosa, le palline della figura non bastano per i pezzi: quelle che mancano sono in piu.
		var suoi_posti := posti_protoni.slice(0, protoni.size()) + posti_neutroni.slice(0, neutroni.size())
		fatti.append({"verso": verso, "palline": protoni + neutroni,
			"posti": suoi_posti.map(func(i: int) -> Vector3: return da_solo[0][i]),
			"mancano": (posti_protoni.slice(protoni.size()) + posti_neutroni.slice(neutroni.size())).map(
				func(i: int) -> Array: return [da_solo[0][i], da_solo[1][i]])})
	fatti.reverse()
	return fatti


## La figura si apre nei pezzi da cui e nata; i pezzi si ributtano uno sull'altro, si toccano e sono di nuovo un nucleo solo.
## Il terzo pezzo, se c'e, arriva dopo.
func _fusione(u: float) -> void:
	_si_allontana(u)
	_unisci_i_pezzi(u)


func _unisci_i_pezzi(u: float) -> void:
	var apre := _tra(u, 0.0, 0.17)
	var ultimo := 0.0
	var in_piu := 0
	for k in _pezzi.size():
		var pezzo: Dictionary = _pezzi[k]
		var quando := 0.44 if k < 2 else 0.62
		ultimo = maxf(ultimo, quando)
		var arriva := _dritto(u, quando - 0.22, quando)
		var qui: Vector3 = pezzo["verso"] * (_raggio_del_pezzo(pezzo) * 0.7 + (0.95 * _fin_dove + 0.3) * _quanto_si_scosta(pezzo) * apre * (1.0 - arriva * arriva))
		var fuso := 1.0 - _tra(u, 0.0, 0.12) if u < 0.2 else _scoppio(u, quando - 0.01, quando + 0.12)
		for j in pezzo["palline"].size():
			var i: int = pezzo["palline"][j]
			_pallina(i, (pezzo["posti"][j] + qui).lerp(_posti[i], fuso))
		for manca: Array in pezzo["mancano"]:
			if u < ultimo:
				_altra(in_piu, manca[0] + qui, ImmaginiDeiNuclei.PROTONI if manca[1] else ImmaginiDeiNuclei.NEUTRONI, _tra(u, 0.02, 0.12))
			in_piu += 1
		if u > quando - 0.02 and u < quando + 0.17:
			_lampo(u, quando, Vector3.ZERO, 1.2)
	_cio_che_avanza(u, ultimo)


## Di due pezzi il piu grande si sposta di meno.
func _quanto_si_scosta(pezzo: Dictionary) -> float:
	return 1.0 - 0.75 * pow(pezzo["palline"].size() / float(_posti.size()), 2.0) if _pezzi.size() == 2 else 1.0


func _raggio_del_pezzo(pezzo: Dictionary) -> float:
	return pow(float(pezzo["palline"].size()), 1.0 / 3.0) * 0.6


## Il pezzo che la fusione non tiene.
func _cio_che_avanza(u: float, quando: float) -> void:
	var verso := Vector3(0.35, -0.85, 0.4).normalized()
	var via := (u - quando) / 0.36
	if via > 0.0 and via < 1.0 and _storia.has("esce"):
		var esce: Array = _storia["esce"]
		var da_solo := ImmaginiDeiNuclei.posti_e_protoni(esce[0], esce[1])
		for i in da_solo[0].size():
			_altra(i, da_solo[0][i] + verso * (_fin_dove * 0.6 + (2.6 * _fin_dove + 2.0) * via),
				ImmaginiDeiNuclei.PROTONI if da_solo[1][i] else ImmaginiDeiNuclei.NEUTRONI)


## Un protone velocissimo colpisce un nucleo di carbonio e lo spezza: ne resta questo, piu leggero, e gli altri pezzi volano via.
func _spallazione(u: float) -> void:
	_si_allontana(u)
	var quando := 0.42
	var protoni_in_piu: int = 6 - int(_forma["protoni"])
	var neutroni_in_piu: int = 6 - int(_forma["neutroni"])
	var carbonio := _tra(u, 0.02, 0.16)
	for k in protoni_in_piu + neutroni_in_piu:
		var a := 2.4 * k + 0.6
		var verso := Vector3(cos(a), sin(a), 0.45).normalized()
		var vola := maxf(u - quando, 0.0) / 0.3
		if vola < 1.0:
			_altra(k, verso * (_fin_dove * 0.72 + (2.6 * _fin_dove + 2.0) * vola), ImmaginiDeiNuclei.PROTONI if k < protoni_in_piu \
				else ImmaginiDeiNuclei.NEUTRONI, carbonio)
	var da := Vector3(-1.0, 0.45, 0.3).normalized()
	if u > 0.2 and u < quando + 0.2:
		var strada := lerpf(4.0 * _fin_dove + 2.0, 0.0, (u - 0.2) / (quando - 0.2))
		_altra(IN_PIU - 1, da * strada, ImmaginiDeiNuclei.PROTONI.lerp(C.LUCE_CALDA, 0.35), 1.0)
	_sposta("palline", -da * 0.3 * _fin_dove * _colpo(u, quando, quando + 0.05, 0.9))
	_lampo(u, quando, Vector3.ZERO, 1.4)


## I neutroni che arrivano, scelti sulla pelle del nucleo tutto attorno.
func _scegli_i_neutroni(quanti: int) -> void:
	for k in quanti:
		var a := 2.4 * k + 0.4
		var z := 0.75 - 1.1 * fposmod(k * 0.37, 1.0)
		_scelte += _verso(Vector3(cos(a), sin(a), z).normalized(), 1, false, _scelte)


## Un neutrone alla volta, con calma; e quando sono troppi uno diventa protone, e l'elemento e un altro.
func _lenta(u: float) -> void:
	_si_allontana(u)
	for k in NEUTRONI_LENTI:
		_arriva_un_neutrone(u, k, 0.26 + 0.17 * k, 0.15)
	_diventa_protone(u, _scelte[NEUTRONI_LENTI], 0, 0.78)


func _arriva_un_neutrone(u: float, k: int, quando: float, ci_mette: float) -> void:
	var i: int = _scelte[k]
	var qui: Vector3 = _posti[i]
	if u < quando - ci_mette:
		_pallina(i, qui, 1.0 - _tra(u, 0.0, 0.08))
	elif u < quando:
		_pallina(i, qui + qui.normalized() * (2.4 * _fin_dove + 2.0) * (1.0 - (u - quando + ci_mette) / ci_mette))
	else:
		_pallina(i, qui)
		_dell_altro_tipo(i, 0.0, 0.7 * (1.0 - _tra(u, quando, quando + 0.1)))


## Un protone della figura che prima era un neutrone: cambia a "quando", e parte un elettrone.
func _diventa_protone(u: float, i: int, k: int, quando: float) -> void:
	var qui: Vector3 = _posti[i]
	var carico := _colpo(u, quando - 0.07, quando, quando + 0.08)
	_pallina(i, qui, 1.0 + 0.3 * carico)
	_dell_altro_tipo(i, _tra(u, 0.02, 0.1) * (1.0 - _tra(u, quando - 0.01, quando + 0.02)), 0.8 * carico)
	var via := (u - quando) / 0.17
	if via > 0.0 and via < 1.0:
		var verso := (qui + Vector3(0.0, 0.0, 0.6 * _fin_dove)).normalized()
		_altra(k, qui + verso * (2.4 * _fin_dove + 2.0) * via, ELETTRONE, 0.42)


## Una pioggia di neutroni, tutti insieme; poi, uno dopo l'altro, tanti diventano protoni.
func _rapida(u: float) -> void:
	_si_allontana(u)
	for k in NEUTRONI_RAPIDI:
		_arriva_un_neutrone(u, k, 0.2 + 0.24 * fposmod(k * 0.618, 1.0), 0.09)
	for k in 8:
		_diventa_protone(u, _scelte[NEUTRONI_RAPIDI + k], k, 0.56 + 0.035 * k)
	_lampo_di_luce(0.5 * _colpo(u, 0.14, 0.32, 0.54), C.KILONOVA_BLU, 2.6 * _fin_dove, Vector3(0.0, 0.0, -_fin_dove), -1)


## Un protone solo: nell'universo che si raffredda prende un elettrone, che gli fa attorno una nube. E un atomo.
func _atomo(u: float) -> void:
	_lontano(1.0 - 0.68 * _acceso(u, 0.16))
	_metti("palline", {"trema": 0.04 * _acceso(u), "quando": u * 2.0})
	var quando := 0.42
	if u > 0.1 and u < quando:
		var t := (u - 0.1) / (quando - 0.1)
		var a := 1.0 + 7.0 * t
		_altra(0, Vector3(cos(a), sin(a) * 0.8, 0.5 * sin(a)) * lerpf(4.4, 1.4, t), ELETTRONE, 0.42 * _tra(t, 0.0, 0.1))
	_nodi["nube"].visible = true
	_metti("nube", {"visto_il_gas": 1.7 * _tra(u, quando - 0.03, quando + 0.12) * (1.0 - _tra(u, 0.8, 0.95)), "sciame": u, "giri_dello_sciame": 3.0,
		"grande": 1.0 + 0.06 * sin(TAU * 5.0 * u)})
	_lampo_di_luce(1.1 * _colpo(u, quando - 0.02, quando + 0.01, quando + 0.2), C.LUCE_CALDA, 5.0, Vector3(0.0, 0.0, 1.0))


## Due protoni piano si scansano; con il caldo corrono, si scontrano e restano uniti, e la luce che ne esce copre tutto. Sotto
## la luce torna il protone da solo.
func _brucia(u: float) -> void:
	var coperto := _tra(u, 0.8, 0.88)
	_lontano(1.0 - 0.68 * _tra(u, 0.0, 0.1) * (1.0 - _tra(u, 0.88, 0.93)))
	var caldo := _tra(u, 0.36, 0.5) * (1.0 - _tra(u, 0.88, 0.92))
	_metti("palline", {"trema": 0.12 * caldo, "quando": u * durata})
	var quando := 0.58
	var uniti := _scoppio(u, quando, quando + 0.05)
	var mio := Vector3(-0.45 * _colpo(u, 0.16, 0.23, 0.34) - 0.5 * _dritto(u, quando - 0.03, quando), 0.0, 0.0)
	var suo := Vector3(6.0, 0.0, 0.0)
	if u < 0.4:
		var s := (u - 0.23) / 0.13
		suo = Vector3(sqrt(1.6 + 9.0 * s * s), 1.9 * s, 0.0)
	elif u < quando:
		suo = Vector3(lerpf(7.0, 0.5, _dritto(u, 0.47, quando)), 0.0, 0.0)
	if u >= quando:
		var gira := Vector3(cos(3.0 * (u - quando)), sin(3.0 * (u - quando)), 0.0) * lerpf(0.5, 0.46, uniti)
		mio = -gira
		suo = gira
	var acceso := 0.35 * caldo * (1.0 - uniti) + maxf(0.8 * _colpo(u, quando - 0.02, quando + 0.02, 0.7), coperto)
	if u < 0.9:
		_scrivi(0, Transform3D(_girate[0].basis, mio), _colori[0].lerp(C.LUCE_CALDA, acceso))
		_mosse[0] = true
		_altra(0, suo, ImmaginiDeiNuclei.PROTONI.lerp(ImmaginiDeiNuclei.NEUTRONI, _tra(u, quando + 0.01, quando + 0.05)).lerp(C.LUCE_CALDA, acceso),
			_tra(u, 0.05, 0.1) * (1.0 - _tra(u, 0.38, 0.4)) if u < 0.42 else 1.0)
	_la_luce_della_stella(u, quando, caldo)


## Dietro il caldo, e poi la luce che cresce; davanti il lampo di chi si unisce, e alla fine la luce che copre tutto e si
## spegne. Sono due bagliori: uno solo che passasse da dietro a davanti farebbe uno scatto.
func _la_luce_della_stella(u: float, quando: float, caldo: float) -> void:
	var cresce := _tra(u, 0.64, 0.86)
	_accendi(_nodi["dietro"], (0.3 * caldo + 1.1 * cresce) * (1.0 - _tra(u, 0.88, 0.92)), C.LUCE_CALDA, 9.0 + 7.0 * cresce, Vector3(0.0, 0.0, -1.0), -1)
	if u < 0.75:
		_lampo_di_luce(1.5 * _colpo(u, quando - 0.02, quando + 0.015, quando + 0.13), C.LUCE_CALDA, 7.0, Vector3(0.0, 0.0, 2.0))
	else:
		_lampo_di_luce(1.5 * _tra(u, 0.79, 0.88) * (1.0 - _tra(u, 0.9, 0.99)), C.LUCE_CALDA, lerpf(16.0, 6.0, _tra(u, 0.88, 0.93)), Vector3(0.0, 0.0, 2.0))


## A tappe: due protoni si uniscono e uno diventa neutrone; poi arriva il terzo.
func _a_tappe(u: float) -> void:
	_si_allontana(u)
	var apre := _tra(u, 0.0, 0.16)
	var versi := [Vector3(-0.9, 0.35, 0.0), Vector3(0.75, 0.85, 0.0), Vector3(0.55, -1.0, 0.0)]
	var ordine := [_scelte[0], _scelte[2], _scelte[1]]
	for k in 3:
		var quando := 0.38 if k < 2 else 0.68
		var arriva := _dritto(u, quando - 0.16, quando)
		var fuori: float = 1.75 * apre * (1.0 - arriva * arriva)
		_pallina(ordine[k], (_posti[ordine[k]] as Vector3) + versi[k] * fuori)
	_dell_altro_tipo(_scelte[2], _tra(u, 0.0, 0.1) * (1.0 - _tra(u, 0.43, 0.5)), 0.6 * _colpo(u, 0.37, 0.43, 0.56))
	for quando: float in [0.38, 0.68]:
		if u > quando - 0.02 and u < quando + 0.17:
			_lampo(u, quando, Vector3.ZERO, 1.2)


## I protoni si spingono tutti tra loro, sempre piu forte, finche un pezzo scappa via.
func _spinge(u: float) -> void:
	var spinta := _tra(u, 0.05, 0.34) * (1.0 - _tra(u, 0.37, 0.46)) * (0.55 + 0.45 * sin(u * 100.0))
	for i in _posti.size() if spinta > 0.0 else 0:
		if _protoni[i]:
			_scrivi(i, Transform3D(_girate[i].basis, _posti[i] * (1.0 + 0.09 * spinta)), _colori[i].lerp(C.LUCE_CALDA, 0.5 * spinta))
			_mosse[i] = true
	_alfa(u)


## I pezzi si uniscono e ne esce un gran lampo: e nato il ferro. Poi arriva un altro ferro, si toccano e non succede niente.
func _in_fondo(u: float) -> void:
	_si_allontana(u, 0.42)
	if u < 0.69:
		_unisci_i_pezzi(u * 0.9)
	var t := (u - 0.72) / 0.18
	if absf(t) >= 1.0:
		return
	var verso := Vector3(0.9, 0.42, 0.0).normalized()
	var qui := verso * (2.0 * _fin_dove + (3.0 * _fin_dove + 1.0) * absf(t))
	for i in _posti.size():
		_altra(IN_PIU + i, _posti[i] + qui, _colori[i])
	_sposta("palline", -verso * 0.12 * _fin_dove * _colpo(u, 0.715, 0.735, 0.86))


## Ha quasi tutti i neutroni che ci stanno: gli ultimi due entrano, e quelli che arrivano dopo rimbalzano via.
func _pieno(u: float) -> void:
	_si_allontana(u)
	for k in 2:
		_arriva_un_neutrone(u, k, 0.22 + 0.13 * k, 0.13)
	var rincula := Vector3.ZERO
	for k in 4:
		var quando := 0.5 + 0.1 * k
		var t := (u - quando) / 0.15
		if absf(t) >= 1.0:
			continue
		var a := 0.5 + 2.2 * k
		var qui := Vector3(cos(a), sin(a), 0.5).normalized() * (_fin_dove + 0.55)
		var normale := qui.normalized()
		var di_lato := normale.cross(Vector3.BACK).normalized() * 0.55
		_altra(k, qui + (normale * absf(t) + di_lato * t) * (2.2 * _fin_dove + 2.0), ImmaginiDeiNuclei.NEUTRONI)
		rincula -= normale * 0.05 * _fin_dove * _colpo(u, quando - 0.01, quando + 0.01, quando + 0.08)
	_sposta("palline", rincula)
