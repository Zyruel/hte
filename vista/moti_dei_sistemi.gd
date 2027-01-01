class_name MotiDeiSistemi
extends MotiDelleVoci
## I moti di cio che sta attorno a una stella al tocco (R-COS-2441): i dischi, le fasce, la nube di Oort, l'eliosfera, le
## comete, le meteore, i solidi piu antichi; e il Raggio cosmico.

const C := preload("res://vista/colori_degli_oggetti.gd")
const DURATE := {"protoplanetario": 7.0, "detriti": 7.0, "collisione": 6.0, "asteroidi": 7.0, "kuiper": 7.5, "nube_di_oort": 7.0,
	"eliosfera": 6.5, "comete": 6.0, "sciame_di_meteore": 6.0, "solidi_antichi": 6.5, "raggio_cosmico": 5.0}
const PEZZI := {"protoplanetario": ["pianeta 0", "pianeta 1", "pianeta 2", "pianeta 3"], "detriti": ["scontro 0", "scontro 1", "scontro 2"],
	"kuiper": ["cometa", "coda"], "nube_di_oort": ["cometa", "coda"], "eliosfera": ["vento", "raggio 0", "raggio 1", "raggio 2"],
	"solidi_antichi": ["grani"], "raggio_cosmico": ["nucleo"]}
## I posti della figura (immagini_dei_sistemi.gd).
const FASCIA := ImmaginiDeiSistemi.SEMIASSE_DELLA_FASCIA
const QUI_LA_COLLISIONE := ImmaginiDeiSistemi.QUI_LA_COLLISIONE
const TESTA_DELLA_COMETA := ImmaginiDeiSistemi.TESTA_DELLA_COMETA
const URTO := ImmaginiDeiSistemi.URTO
## Lo sciame: quando arriva la cometa e quanto ci mette a passare, e quando parte ogni meteora.
const ARRIVA_LA_COMETA := 0.08
const PASSA_LA_COMETA := 0.38
const PARTENZE: PackedFloat32Array = [0.34, 0.46, 0.4, 0.62, 0.52, 0.7, 0.57, 0.5, 0.74, 0.66]


func _durate() -> Dictionary:
	return DURATE


func _nomi_dei_pezzi() -> Array:
	return PEZZI.get(_disegno, [])


func _moti() -> Dictionary:
	return {"protoplanetario": _protoplanetario, "detriti": _detriti, "collisione": _collisione, "asteroidi": _asteroidi,
		"kuiper": _kuiper, "nube_di_oort": _nube_di_oort, "eliosfera": _eliosfera, "comete": _comete,
		"sciame_di_meteore": _sciame_di_meteore, "solidi_antichi": _solidi_antichi, "raggio_cosmico": _raggio_cosmico}


func _fai_il_pezzo(quale: String) -> Node3D:
	match quale:
		"cometa":
			return PezziDeiMoti.palla(_gira, 0.03, C.CHIOMA, 0.7, 0.4)
		"coda":
			return PezziDeiMoti.scia(_gira, [PackedVector3Array([Vector3.ZERO, Vector3(0.0, 0.0, 0.14), Vector3(0.0, 0.0, 0.28), Vector3(0.0, 0.0, 0.42)])],
				0.012, 0.05, C.CODA_DI_IONI.lightened(0.4), C.CODA_DI_IONI, 160, 1.5, 0.2)
		"vento":
			return PezziDeiMoti.nube(_gira, 0.46, C.STELLA[4], C.ELIOPAUSA.lightened(0.35), 420, 1.7, 0.1)
		"grani":
			return PezziDeiMoti.nube(_gira, 1.25, C.LUCE_CALDA, C.LAVA, 620, 2.0, 0.14)
		"nucleo":
			return _il_carbonio()
	if quale.begins_with("scontro"):
		return PezziDeiMoti.nube(_nodi["piano"], 0.14, C.POLVERE_ILLUMINATA, C.LUCE_CALDA, 120, 1.7, 0.2)
	if quale.begins_with("raggio"):
		return PezziDeiMoti.nube(_gira, 0.035, C.RAGGI_COSMICI, C.LUCE_CALDA, 60, 1.2, 0.3)
	return PezziDeiMoti.palla(_nodi["piano"], 0.034, C.PELLI["roccia"][0], 0.3)


## Il carbonio-12 che il raggio cosmico sta per colpire: sei protoni e sei neutroni.
func _il_carbonio() -> Node3D:
	var n := Scultura.nodo(_gira)
	var nucleo := ImmaginiDeiNuclei.nucleo(6, 6)
	var dentro: Node3D = nucleo.get_node("gira")
	nucleo.remove_child(dentro)
	nucleo.free()
	dentro.name = "@carbonio"
	dentro.scale = Vector3.ONE * 0.14
	n.add_child(dentro)
	return n


## I solchi vuoti tra gli anelli, e dentro i pianeti che forse li scavano; tutto gira, piu in fretta vicino alla stella.
func _protoplanetario(u: float) -> void:
	_disco("polvere", _nel_mezzo(u), 7.0, 0.13)
	_disco("gas", _nel_mezzo(u), 1.0, 0.7)
	_metti("stella", {"luce_in_piu": 0.35 * _acceso(u) * (0.5 + 0.5 * sin(TAU * 4.0 * u))})
	_alone(0.4 * _acceso(u), C.CUORE_DEL_DISCO, 1.6)
	var solchi: Array = FormeDelleVoci.MISURE_DEI_PIANETI["solchi"]
	var scala := ImmaginiDeiSistemi.RAGGIO_DELLA_POLVERE / float(FormeDelleVoci.MISURE_DEI_PIANETI["raggio_della_polvere"])
	for k in 4:
		var r := float(solchi[[0, 1, 4, 6][k]]) * scala
		var a: float = TAU * ([4.0, 3.0, 2.0, 1.0][k] * _nel_mezzo(u) + 0.23 * k + 0.6)
		_porta("pianeta %d" % k, Vector3(cos(a), sin(a), 0.04) * r, [0.7, 0.85, 1.1, 1.25][k] * _acceso(u, 0.16))


## La fascia gira attorno alla stella, e ogni tanto uno scontro solleva polvere nuova.
func _detriti(u: float) -> void:
	_la_fascia_gira(u)
	var e := float(FormeDelleVoci.MISURE_DEI_PIANETI["eccentricita_della_fascia"])
	for k in 3:
		var da := 0.16 + 0.22 * k
		if u > da and u < da + 0.3:
			var t := (u - da) / 0.3
			var a := [2.5, 5.3, 3.9][k] + 0.9 * t as float
			_porta("scontro %d" % k, Vector3(cos(a) - e, sqrt(1.0 - e * e) * sin(a), 0.0) * FASCIA + Vector3(0.0, 0.0, 0.02))
			_metti("scontro %d" % k, {"grande": 0.15 + 1.1 * _scoppio(t, 0.0, 1.0), "visto_il_gas": 1.6 * _tra(t, 0.0, 0.06) * (1.0 - _tra(t, 0.2, 1.0)),
				"caldo": 1.0 - _tra(t, 0.0, 0.35), "colore_caldo": _luce(C.LUCE_DI_UN_LAMPO)})


func _la_fascia_gira(u: float) -> void:
	var e := float(FormeDelleVoci.MISURE_DEI_PIANETI["eccentricita_della_fascia"])
	_metti("fascia", {"mezzo": Vector3(-FASCIA * e, 0.0, 0.0), "stretta": sqrt(1.0 - e * e)})
	_disco("fascia", _nel_mezzo(u), 1.0, 1.0)


## Due corpi si vengono addosso e si sbriciolano: resta una nube di polvere che si allarga.
func _collisione(u: float) -> void:
	_la_fascia_gira(u)
	var prima := 1.0 - _tra(u, 0.0, 0.14)
	var quando := 0.4
	if u < quando:
		_metti("nube", {"visto_il_gas": prima, "grande": 1.0 + 0.6 * _tra(u, 0.0, 0.14), "da_dove": QUI_LA_COLLISIONE})
		_metti("schegge", {"sassi": 1.0, "grande": maxf(prima, 0.001), "da_dove": QUI_LA_COLLISIONE})
		var via := _tra(u, 0.0, 0.14) * (1.0 - pow(clampf((u - 0.16) / (quando - 0.16), 0.0, 1.0), 2.0))
		_sposta("corpo 0", Vector3(-0.42, 0.62, 0.2) * via)
		_sposta("corpo 1", Vector3(1.1, 0.16, 0.3) * via)
	else:
		_metti("nube", {"grande": maxf(_scoppio(u, quando, 0.98), 0.02), "da_dove": QUI_LA_COLLISIONE, "a_scaglioni": 0.7,
			"caldo": 0.9 * (1.0 - _tra(u, quando, 0.7)), "colore_caldo": _luce(C.LUCE_DI_UN_LAMPO)})
		_metti("schegge", {"sassi": 1.0, "grande": maxf(_scoppio(u, quando, 0.96), 0.02), "da_dove": QUI_LA_COLLISIONE,
			"luce_in_piu": 0.8 * (1.0 - _tra(u, quando, 0.7))})
	for k in 2:
		_ruota("corpo %d" % k, Vector3(0.4, 1.0, 0.2 * k), TAU * _giro(u))
	_lampo_di_luce(1.6 * _colpo(u, quando - 0.01, quando + 0.015, quando + 0.24), C.LUCE_DI_UN_LAMPO, 1.9, QUI_LA_COLLISIONE + Vector3(0.0, 0.0, 0.5))


## Ognuno sulla sua orbita, piu lento quanto piu e lontano: Marte e la Terra dentro, Giove fuori, e in mezzo la fascia.
func _asteroidi(u: float) -> void:
	_metti("sassi", {"sassi": 1.0, "gira": _nel_mezzo(u), "giri_dentro": 3.0, "raggio_dentro": 0.47})
	for p in [["Terra", 7.0], ["Marte", 4.0], ["Giove", 1.0]]:
		_pianeta_in_orbita(p[0], p[1] * _nel_mezzo(u))


func _pianeta_in_orbita(quale: String, giri: float) -> void:
	_nodi[quale].transform.origin = (_fermi[quale].origin as Vector3).rotated(Vector3.BACK, TAU * giri)


## La fascia oltre Nettuno: due corpi si urtano, e un pezzo cade verso il Sole e diventa una cometa.
func _kuiper(u: float) -> void:
	_metti("sassi", {"sassi": 1.0, "gira": _nel_mezzo(u), "giri_dentro": 1.0, "raggio_dentro": 0.7})
	for p in [["Saturno", 11.0], ["Urano", 4.0], ["Nettuno", 2.0]]:
		_pianeta_in_orbita(p[0], p[1] * _nel_mezzo(u))
	_lampo_di_luce(1.1 * _colpo(u, 0.13, 0.15, 0.24), C.LUCE_DI_UN_LAMPO, 0.55, _dove_la_cometa(0.0) + Vector3(0.0, 0.0, 0.05))
	_la_cometa_cade(u, 0.14, 0.86)


## Il posto della cometa sulla sua orbita allungata, che gira attorno al Sole e torna fuori.
func _dove_la_cometa(t: float) -> Vector3:
	var e := 0.86
	var a := _anomalia(PI + TAU * t, e)
	var qui := Vector3((cos(a) - e) * 0.6, sin(a) * 0.6 * sqrt(1.0 - e * e), 0.0)
	return Basis(Vector3.RIGHT, -0.75) * Basis(Vector3.BACK, 2.6) * qui


## La cometa scende verso il Sole; quanto piu e vicina, tanto piu e lunga la coda, che punta sempre dalla parte opposta.
func _la_cometa_cade(u: float, da: float, fino_a: float) -> void:
	if u <= da or u >= fino_a:
		return
	var t := (u - da) / (fino_a - da)
	var dove := _dove_la_cometa(t)
	var calda := clampf(1.25 - dove.length() * 1.1, 0.0, 1.0)
	var accesa := _tra(t, 0.0, 0.06) * (1.0 - _tra(t, 0.9, 1.0))
	_porta("cometa", dove, accesa * (0.8 + 0.6 * calda))
	var via := dove.normalized()
	var lato := via.cross(Vector3(0.0, 0.3, 1.0)).normalized()
	_nodi["coda"].visible = true
	_nodi["coda"].transform = Transform3D(Basis(lato, via.cross(lato), via) * Basis.from_scale(Vector3(0.6, 0.6, 0.35) + Vector3(0.9, 0.9, 1.7) * calda), dove)
	_metti("coda", {"visto_il_gas": 1.6 * accesa * (0.25 + calda)})


## Dal guscio lontanissimo una cometa si stacca, cade fino al Sole e torna nel buio.
func _nube_di_oort(u: float) -> void:
	_metti("guscio", {"sciame": _nel_mezzo(u), "giri_dello_sciame": 0.2})
	_disco("disco", _nel_mezzo(u), 3.0, 0.1)
	_la_cometa_cade(u, 0.08, 0.92)
	_alone(0.35 * _acceso(u), C.STELLA[4], 0.7)


## Il vento del Sole gonfia la bolla fino al confine, e i raggi cosmici della Galassia ci rimbalzano sopra.
func _eliosfera(u: float) -> void:
	var sole := ImmaginiDeiSistemi.SOLE_NELL_ELIOSFERA
	_nodi["vento"].visible = true
	_nodi["vento"].position = sole
	_soffia("vento", u, 0.05, 0.46, 2.0)
	_metti("vento", {"visto_il_gas": 1.7 * _acceso(u, 0.16), "scorre": 1.0})
	var respiro := sin(TAU * 2.0 * u) * _acceso(u)
	_metti("bolla", {"grande": 1.0 + 0.035 * respiro, "da_dove": sole})
	_metti("shock", {"grande": 1.0 - 0.05 * respiro, "da_dove": sole})
	var urti := 0.0
	for k in 3:
		var da := 0.12 + 0.2 * k
		var t := (u - da) / 0.36
		if t <= 0.0 or t >= 1.0:
			continue
		var urto := sole + [Vector3(-0.52, 0.34, 0.1), Vector3(-0.36, -0.54, 0.1), Vector3(0.12, 0.68, 0.1)][k] as Vector3
		var arriva := [Vector3(-0.9, 0.75, 0.0), Vector3(-0.65, -0.9, 0.0), Vector3(-0.35, 0.95, 0.0)][k] as Vector3
		var riparte := [Vector3(-0.4, 1.1, 0.0), Vector3(0.5, -1.0, 0.0), Vector3(0.95, 0.65, 0.0)][k] as Vector3
		_porta("raggio %d" % k, urto + (arriva * (1.0 - t * 2.0) if t < 0.5 else riparte * (t * 2.0 - 1.0)))
		var lampo := exp(-pow((t - 0.5) / 0.09, 2.0))
		urti += lampo
		_metti("raggio %d" % k, {"visto_il_gas": 1.6 * _tra(t, 0.0, 0.15) * (1.0 - _tra(t, 0.8, 1.0)) * (1.0 + lampo), "grande": 1.0 + 1.5 * lampo})
	# A ogni raggio che rimbalza la bolla si accende.
	_metti("bolla", {"fronte": 0.62, "forza_del_fronte": 0.3 * urti * _acceso(u), "colore_caldo": _luce(C.RAGGI_COSMICI)})


## Il ghiaccio si scalda e scappa: la polvere resta indietro nella coda curva, il gas fila dritto lontano dal Sole.
func _comete(u: float) -> void:
	var polvere := PackedVector3Array()
	for i in 6:
		var t := i / 5.0
		polvere.append(ImmaginiDeiSistemi.coda_di_polvere(t))
	var ioni := PackedVector3Array()
	for i in 4:
		ioni.append(ImmaginiDeiSistemi.coda_di_ioni(i / 3.0))
	var chioma := PackedVector3Array([TESTA_DELLA_COMETA, TESTA_DELLA_COMETA + Vector3(0.01, 0.0, 0.0), TESTA_DELLA_COMETA + Vector3(0.02, -0.005, 0.0),
		TESTA_DELLA_COMETA + Vector3(0.03, -0.01, 0.0)])
	_scorri("code", [polvere, ioni, chioma], u, 3.0)
	_metti("code", {"scintille": 0.5 * _acceso(u), "quando_scintilla": 2.0 * u, "colore_caldo": _luce(C.CHIOMA)})
	_ruota("nucleo", Vector3(0.3, 1.0, 0.1), TAU * _giro(u))
	_metti("nucleo", {"luce_in_piu": 0.15 * _acceso(u)})
	_lampo_di_luce(0.35 * _acceso(u) * (0.7 + 0.3 * sin(TAU * 4.0 * u)), C.CHIOMA, 0.9, TESTA_DELLA_COMETA, -1)


## La cometa passa e si lascia dietro la polvere, piu rada dove e passata prima;
## poi i granelli cadono uno dopo l'altro, e si accendono.
func _sciame_di_meteore(u: float) -> void:
	var passata := _dritto(u, ARRIVA_LA_COMETA, ARRIVA_LA_COMETA + PASSA_LA_COMETA)
	if u < ARRIVA_LA_COMETA:
		_misura("cometa", 1.0 - _tra(u, 0.0, ARRIVA_LA_COMETA))
	else:
		_misura("cometa", _tra(u, ARRIVA_LA_COMETA, ARRIVA_LA_COMETA + 0.07))
		_sposta("cometa", ImmaginiDeiSistemi.sulla_strada_dello_sciame(passata) - _fermi["cometa"].origin)
	var inizi := PackedFloat32Array()
	inizi.resize(10)
	inizi.fill(ARRIVA_LA_COMETA)
	_metti("polvere", {"scie": _acceso(u, 0.07), "adesso": minf(u, ARRIVA_LA_COMETA + 1.05 * PASSA_LA_COMETA), "inizi": inizi,
		"corsa": PASSA_LA_COMETA, "scintille": 0.5 * _acceso(u), "quando_scintilla": 2.0 * u, "colore_caldo": _luce(C.CHIOMA)})
	_metti("scie", {"scie": _acceso(u, 0.07), "adesso": u, "inizi": PARTENZE, "corsa": 0.13})
	for k in _quanti("testa"):
		var t := (u - PARTENZE[k]) / 0.13
		var parte := "testa %d" % k
		var capi := ImmaginiDeiSistemi.striscia(k)
		var fine := capi[1]
		var ora := capi[0].lerp(fine, pow(clampf(t, 0.0, 1.0), 1.4))
		# La testa della figura si spegne, corre lungo la sua scia, brucia in fondo, e alla fine torna.
		var quanto := 1.0 - _tra(u, 0.0, 0.05) + _tra(u, 0.93, 1.0) + _tra(t, 0.0, 0.1) * (1.0 - _tra(t, 1.0, 1.4))
		_misura_da(parte, clampf(quanto, 0.0, 1.0), fine)
		if t > 0.0:
			_nodi[parte].transform.origin += ora - fine


## I primi granelli solidi, roventi, si urtano e si attaccano: un pezzo alla volta nasce il sasso, che poi si raffredda.
func _solidi_antichi(u: float) -> void:
	var via := _tra(u, 0.02, 0.13)
	var cresce := _tra(u, 0.24, 0.78)
	_ruota("meteorite", Vector3(0.2, 1.0, 0.1), TAU * _giro(u))
	_misura("meteorite", 1.0 - via if u < 0.13 else maxf(cresce, 0.0001))
	_metti("meteorite", {"luce_in_piu": 0.9 * via * (1.0 - _tra(u, 0.55, 0.95))})
	_era("meteorite", C.LAVA, 0.7 * via * (1.0 - _tra(u, 0.5, 0.9)), 0.4)
	_nodi["grani"].visible = u < 0.88
	_disco("grani", _nel_mezzo(u), 3.0, 0.3)
	_metti("grani", {"visto_il_gas": 1.5 * _tra(u, 0.04, 0.16) * (1.0 - _tra(u, 0.6, 0.86)), "grande": lerpf(1.0, 0.45, cresce), "a_scaglioni": 0.8,
		"scintille": 1.0, "quando_scintilla": 3.0 * u, "colore_caldo": _luce(C.POLVERE_ILLUMINATA)})


## Un protone velocissimo arriva da lontano e spezza un nucleo di carbonio: i pezzi volano via.
func _raggio_cosmico(u: float) -> void:
	var quando := 0.36
	var inizi := PackedFloat32Array([0.14, quando, quando, quando, quando, quando, 0.0, 0.0, 0.0, 0.0])
	_metti("scie", {"scie": _acceso(u, 0.1), "adesso": u, "inizi": inizi, "corsa": 0.22})
	var via := _tra(u, 0.0, 0.1)
	if u < quando:
		_sposta("raggio", (Vector3(-3.2, 1.07, 0.0) - URTO).lerp(Vector3.ZERO, clampf((u - 0.14) / (quando - 0.14), 0.0, 1.0)) * via)
		_misura("raggio", 1.0 if u > 0.13 or u < 0.02 else 1.0 - _tra(u, 0.02, 0.1))
		_porta("nucleo", URTO, _tra(u, 0.08, 0.18), Basis(Vector3(0.3, 1.0, 0.0).normalized(), 3.0 * u))
		for k in 4:
			_misura("pezzo %d" % k, 1.0 - via)
		return
	var vola := _scoppio(u, quando, 0.86)
	for k in 4:
		var parte := "pezzo %d" % k
		_sposta(parte, (URTO - _fermi[parte].origin) * (1.0 - vola))
		_ruota(parte, Vector3(0.4, 1.0, 0.3), TAU * 2.0 * vola)
	_misura("raggio", _tra(u, 0.84, 0.97))
	_lampo_di_luce(1.8 * _colpo(u, quando - 0.005, quando + 0.015, quando + 0.26), C.LUCE_CALDA, 2.2, URTO + Vector3(0.0, 0.0, 0.5))
