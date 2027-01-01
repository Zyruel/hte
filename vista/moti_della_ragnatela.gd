class_name MotiDellaRagnatela
extends MotiDelleVoci
## I moti delle voci dell'album Ragnatela cosmica al tocco (R-COS-2441), uno per disegno di immagini_delle_galassie.gd.

const C := preload("res://vista/colori_degli_oggetti.gd")
const DURATE := {"luce_piu_antica": 6.5, "filamento": 6.5, "bolla_che_si_svuota": 6.5, "nostro_gruppo": 7.5, "intera": 7.0,
	"galassia_tonda": 7.0, "nodo_che_brilla": 7.0, "spogliata": 6.5, "gas_dei_filamenti": 6.5, "grande_attrattore": 6.5,
	"laniakea": 7.0, "ammasso_in_collisione": 7.0, "due_galassie_una": 8.0, "scontro_tra_nodi": 7.5}
const PEZZI := {"luce_piu_antica": ["nebbia"], "bolla_che_si_svuota": ["materia"], "intera": ["gas freddo"], "spogliata": ["vento"],
	"grande_attrattore": ["cadono"], "laniakea": ["cadono"], "due_galassie_una": ["la nostra", "la vicina"]}
## Le curve della figura (immagini_delle_galassie.gd).
const CURVA_DEL_FILAMENTO := ImmaginiDelleGalassie.CURVA_DEL_FILAMENTO
const CURVA_DEL_GAS := ImmaginiDelleGalassie.CURVA_DEL_GAS
const CODA_DELLA_SPOGLIATA := ImmaginiDelleGalassie.CODA_DELLA_SPOGLIATA
## Il gas caldo dell'ammasso, che soffia contro la galassia che ci cade dentro.
const VENTO_DELL_AMMASSO: Array[PackedVector3Array] = [
	[Vector3(1.3, -0.35, 0.2), Vector3(0.8, 0.1, 0.3), Vector3(0.1, 0.65, 0.2), Vector3(-0.6, 1.3, 0.0)],
	[Vector3(0.75, -1.3, 0.2), Vector3(0.05, -0.75, 0.3), Vector3(-0.6, -0.1, 0.2), Vector3(-1.3, 0.5, 0.0)]]
## I due fili di gas freddo che scendono sul disco.
const GAS_FREDDO: Array[PackedVector3Array] = [
	[Vector3(-1.35, 1.2, 0.3), Vector3(-0.95, 0.75, 0.3), Vector3(-0.55, 0.5, 0.2), Vector3(-0.15, 0.12, 0.05)],
	[Vector3(1.35, -1.2, 0.3), Vector3(0.95, -0.7, 0.3), Vector3(0.5, -0.5, 0.2), Vector3(0.12, -0.1, 0.05)]]


func _durate() -> Dictionary:
	return DURATE


func _nomi_dei_pezzi() -> Array:
	return PEZZI.get(_disegno, [])


func _moti() -> Dictionary:
	return {"luce_piu_antica": _luce_piu_antica, "filamento": _filamento, "bolla_che_si_svuota": _bolla_che_si_svuota,
		"nostro_gruppo": _nostro_gruppo, "intera": _intera, "galassia_tonda": _galassia_tonda, "nodo_che_brilla": _nodo_che_brilla,
		"spogliata": _spogliata, "gas_dei_filamenti": _gas_dei_filamenti, "grande_attrattore": _grande_attrattore, "laniakea": _laniakea,
		"ammasso_in_collisione": _ammasso_in_collisione, "due_galassie_una": _due_galassie_una, "scontro_tra_nodi": _scontro_tra_nodi}


func _fai_il_pezzo(quale: String) -> Node3D:
	match quale:
		"nebbia":
			return PezziDeiMoti.nube(_gira, 1.17, C.LUCE_CALDA, C.STELLE_ARANCIO, 900, 6.5, 0.2, 0.85)
		"materia":
			return PezziDeiMoti.nube(_gira, 1.05, C.GUSCIO_VIOLA, C.GAS_DEI_FILI, 620, 3.0, 0.08)
		"gas freddo":
			return PezziDeiMoti.scia(_gira, GAS_FREDDO, 0.07, 0.03, C.GAS_DEI_FILI.darkened(0.3), C.CODA_DI_IONI, 300, 2.2, 0.14)
		"vento":
			return PezziDeiMoti.scia(_gira, VENTO_DELL_AMMASSO, 0.16, 0.16, C.RAGGI_X, C.GUSCIO_VIOLA, 320, 3.4, 0.09)
		"la nostra":
			return PezziDeiMoti.galassia(_gira, 0.46, Vector3(-0.9, 0.3, 0.2))
		"la vicina":
			return PezziDeiMoti.galassia(_gira, 0.6, Vector3(-1.15, 0.2, 0.7))
	return _le_galassie_che_cadono()


## Le galassie sparse attorno al centro del bacino, ognuna un punto con il suo alone.
func _le_galassie_che_cadono() -> Node3D:
	var s := Scultura.new(77)
	var ciuffi := []
	for _i in 60:
		var a := s.a_caso() * TAU
		var qui := Vector3(cos(a), sin(a) * 0.95, 0.1 * s.raccolto()) * lerpf(0.1, 1.2, s.a_caso())
		ciuffi.append([qui, 1.6, C.NODO_DEI_FILI if s.a_caso() < 0.6 else C.STELLE_GIOVANI, a])
	return s.gas(_nodi.get("piano", _gira), ciuffi, 10, 3, 1.1, 2.0, 0.4)


## Il gas caldissimo e una nebbia accesa che ferma la luce; quando si fanno gli atomi si apre, e la luce parte.
func _luce_piu_antica(u: float) -> void:
	_ruota("cielo", Vector3(0.2, 1.0, 0.1), TAU * _giro(u))
	var nebbia := _tra(u, 0.0, 0.16)
	var apre := _tra(u, 0.4, 0.78)
	_era("cielo", C.STELLE_ARANCIO, nebbia * (1.0 - apre), 0.8, Vector3.ZERO, C.LUCE_CALDA)
	_metti("cielo", {"ribolle": 0.35 * nebbia * (1.0 - apre), "quando": 6.0 * u})
	_nodi["nebbia"].visible = u < 0.8
	_metti("nebbia", {"visto_il_gas": 1.5 * nebbia * (1.0 - _tra(u, 0.4, 0.7)), "sciame": 0.4 * u, "giri_dello_sciame": 1.0,
		"grande": 1.0 + 0.5 * _scoppio(u, 0.42, 0.8), "scintille": 0.8, "quando_scintilla": 4.0 * u, "colore_caldo": _luce(C.POLVERE_ILLUMINATA)})
	_lampo_di_luce(1.1 * _colpo(u, 0.34, 0.46, 0.76), C.LUCE_CALDA, 3.4)


## Gas e galassie scorrono lungo il ponte, verso i nodi.
func _filamento(u: float) -> void:
	_scorri("gas", [CURVA_DEL_FILAMENTO], u, 2.0)
	_verso_i_nodi("galassie", CURVA_DEL_FILAMENTO, u)
	_metti("gas", {"scintille": 0.5 * _acceso(u), "quando_scintilla": 2.0 * u, "colore_caldo": _luce(C.NODO_DEI_FILI)})


## Le galassie non portano scritta la strada: vanno e vengono di poco, con il gas che gli corre accanto.
func _verso_i_nodi(parte: String, curva: PackedVector3Array, u: float) -> void:
	var spinta := (curva[-1] - curva[0]).normalized() * 0.05 * sin(TAU * u) * _acceso(u)
	_sposta(parte, spinta)
	_metti(parte, {"scintille": 0.8 * _acceso(u), "quando_scintilla": 2.0 * u, "colore_caldo": _luce(C.POLVERE_ILLUMINATA),
		"visto_il_gas": 1.0 + 0.5 * _acceso(u)})


## Rado e caldo, quasi invisibile: si accende dove il gas che cade urta e lo scalda.
func _gas_dei_filamenti(u: float) -> void:
	_scorri("gas", [CURVA_DEL_GAS], u, 1.0)
	var passa := 2.4 * clampf((u - 0.08) / 0.8, 0.0, 1.0)
	_metti("gas", {"visto_il_gas": 1.0 - 0.45 * _acceso(u), "da_dove": CURVA_DEL_GAS[0], "fronte": passa, "forza_del_fronte": 1.2 * _tra(u, 0.06, 0.16) * (1.0 - _tra(u, 0.8, 0.92)),
		"colore_caldo": _luce(C.RAGGI_X)})
	_verso_i_nodi("galassie", CURVA_DEL_GAS, u)


## La materia scivola via dal mezzo verso le pareti, e il vuoto si allarga.
func _bolla_che_si_svuota(u: float) -> void:
	var piccolo := _tra(u, 0.0, 0.16)
	var cresce := _tra(u, 0.18, 0.94)
	var grande := lerpf(1.0, lerpf(0.42, 1.0, cresce), piccolo)
	for parte in ["pareti", "galassie"]:
		_metti(parte, {"grande": grande})
	_nodi["materia"].visible = true
	_misura("materia", grande)
	_soffia("materia", u, 0.05, 1.05, 1.0)
	_metti("materia", {"visto_il_gas": 1.6 * _tra(u, 0.06, 0.2) * (1.0 - cresce), "scorre": 1.0})
	_ruota("gira", Vector3.UP, 0.35 * sin(TAU * u) * _acceso(u))


## Le due galassie grandi si vengono incontro mentre girano, e le piccole ronzano attorno a loro.
func _nostro_gruppo(u: float) -> void:
	var vicine := 0.42 * _tra(u, 0.05, 0.62) * (1.0 - _tra(u, 0.72, 0.98))
	for quale in ["la nostra", "la vicina"]:
		_sposta(quale, -(_fermi[quale].origin as Vector3) * vicine)
		_ruota(quale, Vector3.BACK, TAU * _giro(u))
	for i in _quanti("piccola"):
		var centro: Vector3 = _fermi["la nostra" if i % 2 else "la vicina"].origin
		var dal_centro: Vector3 = _nodi["piccola %d" % i].multimesh.get_instance_transform(0).origin - centro
		var asse := dal_centro.cross(Vector3(sin(i * 2.4), cos(i * 3.7), 0.8)).normalized()
		_nodi["piccola %d" % i].transform = Transform3D(Basis(asse, TAU * _giro(u, 0.15, 0.3) * (1.0 + i % 2)), Vector3.ZERO)
		_nodi["piccola %d" % i].transform.origin = centro - _nodi["piccola %d" % i].transform.basis * centro - centro * vicine


## Gira, e lungo i filamenti le arriva gas freddo: e cosi che continua ad accendere stelle.
func _intera(u: float) -> void:
	_ruota("piano", Vector3.BACK, TAU * _giro(u, 0.15, 0.3))
	_nodi["gas freddo"].visible = true
	_scorri("gas freddo", GAS_FREDDO, u, 3.0)
	_metti("gas freddo", {"visto_il_gas": 1.6 * _acceso(u, 0.18), "scorre": 1.0})
	_metti("spirale", {"scintille": 0.9 * _acceso(u), "quando_scintilla": 3.0 * u, "colore_caldo": _luce(C.NUBI_ROSA)})


## Le stelle vecchie vanno ognuna per la sua strada: e per questo che la galassia resta tonda.
func _galassia_tonda(u: float) -> void:
	_metti("stelle", {"sciame": _giro(u, 0.15, 0.3), "giri_dello_sciame": 4.0, "scintille": 0.3 * _acceso(u), "quando_scintilla": 2.0 * u,
		"colore_caldo": _luce(C.GIGANTE_ROSSA)})


## Le galassie corrono in ogni direzione, e in mezzo il gas caldissimo brilla nei raggi X.
func _nodo_che_brilla(u: float) -> void:
	_sciame("galassia", _giro(u, 0.15, 0.3), 3.0)
	var brilla := _acceso(u) * (0.5 - 0.5 * cos(TAU * 3.0 * u))
	_metti("gas", {"sciame": _giro(u), "giri_dello_sciame": 1.0, "visto_il_gas": 1.0 + 0.45 * brilla, "caldo": 0.18 * brilla, "colore_caldo": _luce(C.POLVERE_ILLUMINATA)})


## Corre dentro il gas caldo dell'ammasso, che le soffia via il suo: la coda resta indietro, e le stelle nuove finiscono.
func _spogliata(u: float) -> void:
	_ruota("galassia", Vector3.BACK, TAU * _giro(u))
	var via := _tra(u, 0.02, 0.14)
	var strappa := _tra(u, 0.22, 0.6)
	_scorri("coda", [CODA_DELLA_SPOGLIATA], u, 2.0)
	_metti("coda", {"visto_fino": 100.0 if u > 0.72 or u < 0.14 else 0.2 + 2.2 * strappa, "da_dove": CODA_DELLA_SPOGLIATA[0],
		"visto_il_gas": (1.0 - via if u < 0.14 else _tra(u, 0.18, 0.3) * 1.5 - 0.5 * _tra(u, 0.7, 0.96))})
	_metti("galassia", {"caldo": 0.5 * via * (1.0 - strappa), "colore_caldo": _luce(C.STELLE_GIOVANI), "scintille": 1.0 * via * (1.0 - strappa),
		"quando_scintilla": 4.0 * u})
	_nodi["vento"].visible = true
	_scorri("vento", VENTO_DELL_AMMASSO, u, 3.0)
	_metti("vento", {"visto_il_gas": 1.3 * _acceso(u, 0.16), "scorre": 1.0})


## I moti delle galassie puntano tutti verso il nodo piu pesante.
func _grande_attrattore(u: float) -> void:
	_verso_il_centro(u, 0.05, 1.16, Vector3.ZERO)
	var batte := _acceso(u) * (0.5 - 0.5 * cos(TAU * 3.0 * u))
	_metti("nodo", {"visto_il_gas": 1.0 + 0.6 * batte, "caldo": 0.3 * batte, "colore_caldo": _luce(C.LUCE_CALDA)})
	_disco("nodo", _nel_mezzo(u), 2.0, 0.1)
	_alone(0.5 * batte, C.STELLE_ARANCIO, 1.8)


## Dentro il confine del bacino tutto scivola verso l'interno, noi compresi.
func _laniakea(u: float) -> void:
	_verso_il_centro(u, 0.05, 0.98, Vector3(0.12, 0.02, 0.0))
	_metti("bordo", {"luce_in_piu": 0.45 * _acceso(u) * (0.5 - 0.5 * cos(TAU * 2.0 * u))})
	var casa: Vector3 = _fermi["stella 0"].origin
	_sposta("stella 0", (Vector3(0.12, 0.02, 0.1) - casa) * 0.35 * _tra(u, 0.05, 0.6) * (1.0 - _tra(u, 0.74, 0.98)))
	_metti("stella 0", {"luce_in_piu": 0.5 * _acceso(u)})


func _verso_il_centro(u: float, da: float, fino_a: float, centro: Vector3) -> void:
	_soffia("fili", u, da, fino_a, -1.0, centro)
	_nodi["cadono"].visible = true
	_soffia("cadono", u, da, fino_a, -1.0, centro)
	_metti("cadono", {"visto_il_gas": 1.5 * _acceso(u, 0.16), "scorre": 1.0})


## Due ammassi si attraversano: le galassie e la materia che non si vede passano oltre, il gas si scontra e resta indietro.
func _ammasso_in_collisione(u: float) -> void:
	var prima := _tra(u, 0.0, 0.14)
	var passa := clampf((u - 0.14) / 0.68, 0.0, 1.0)
	# Il piccolo comincia a destra e il grande a sinistra: per finire com'e la figura devono scambiarsi il posto.
	var strada := 1.0 - cos(PI * passa)
	for q in [["grande", 0.66, 0.4], ["piccolo", -0.66, 0.42]]:
		var via: float = q[1] * (2.0 - strada) * prima
		_sposta("alone " + q[0], Vector3(via, 0.0, 0.0))
		_sposta("galassie " + q[0], Vector3(via, 0.0, 0.0))
	_il_gas_si_scontra(u, 0.48, 0.92, prima)


## Il gas dei due ammassi: prima ognuno ha il suo, poi si urta nel mezzo, si scalda e rallenta.
func _il_gas_si_scontra(u: float, quando: float, fine: float, prima: float) -> void:
	var dopo := _tra(u, quando - 0.06, quando + 0.04)
	var allarga := _scoppio(u, quando - 0.04, fine)
	_metti("gas", {"visto_il_gas": 1.0 - prima + dopo * prima * (1.0 + 0.6 * (1.0 - _tra(u, quando, fine))), "grande": lerpf(1.0, lerpf(0.35, 1.0, allarga), prima),
		"caldo": 0.65 * dopo * (1.0 - _tra(u, quando, fine)), "colore_caldo": _luce(C.POLVERE_ILLUMINATA)})
	_metti("urto", {"visto_il_gas": 1.0 - prima + _tra(u, quando + 0.04, quando + 0.14) * prima, "grande": lerpf(1.0, lerpf(0.4, 1.0, allarga), prima)})
	_lampo_di_luce(0.8 * _colpo(u, quando - 0.08, quando, quando + 0.26), C.GAS_DELL_AMMASSO, 2.0, Vector3(0.0, 0.0, 0.5))


## Un ammasso arriva da lontano, attraversa l'altro, torna indietro: a ogni passaggio il gas si scuote e si scalda.
func _scontro_tra_nodi(u: float) -> void:
	var prima := _tra(u, 0.0, 0.14)
	var t := clampf((u - 0.12) / 0.8, 0.0, 1.0)
	# Un'oscillazione che si smorza: 1 com'e nella figura, -1 dall'altra parte.
	var dove := lerpf(1.0, 1.0 + 2.1 * pow(1.0 - t, 1.6) * cos(TAU * 1.5 * t), prima)
	for q in [["grande", -0.26], ["piccolo", 0.26]]:
		for parte in ["alone ", "galassie "]:
			_sposta(parte + q[0], Vector3(q[1] * (dove - 1.0), 0.05 * sin(TAU * t) * signf(q[1]), 0.0))
	var urti := _colpo(u, 0.24, 0.31, 0.5) + 0.7 * _colpo(u, 0.5, 0.57, 0.8)
	_metti("gas", {"visto_il_gas": 1.0 + 0.8 * urti, "caldo": 0.55 * minf(urti, 1.0), "colore_caldo": _luce(C.POLVERE_ILLUMINATA), "grande": 1.0 + 0.3 * urti})
	_metti("urto", {"fronte": 1.4 * _scoppio(u, 0.3, 0.6), "forza_del_fronte": 0.8 * urti, "colore_caldo": _luce(C.LUCE_CALDA), "grande": 1.0 + 0.5 * urti})
	_lampo_di_luce(0.6 * minf(urti, 1.0), C.GAS_DELL_AMMASSO, 1.8, Vector3(0.0, 0.0, 0.5))


## La nostra galassia e la vicina si incontrano, si allontanano, si riprendono, e diventano una sola.
func _due_galassie_una(u: float) -> void:
	var via := 1.0 - _tra(u, 0.0, 0.1)
	var t := clampf((u - 0.08) / 0.54, 0.0, 1.0)
	var lontane := 0.72 * pow(1.0 - t, 1.2) * absf(cos(PI * 1.5 * t)) + 0.02
	var a := 0.5 + 2.6 * t * t
	var unite := _tra(u, 0.55, 0.68)
	var dove := Vector3(cos(a), sin(a) * 0.8, 0.0) * lontane
	for q in [["la nostra", -1.0], ["la vicina", 1.0]]:
		if u > 0.06 and u < 0.7:
			_porta(q[0], dove * q[1], _tra(u, 0.06, 0.16), Basis(Vector3.BACK, 5.0 * t))
			_metti(q[0], {"visto_il_gas": 1.2 * _tra(u, 0.06, 0.16) * (1.0 - unite), "scintille": 0.9 * _tra(t, 0.2, 0.4), "quando_scintilla": 4.0 * u,
				"colore_caldo": _luce(C.NUBI_ROSA), "grande": 1.0 + 0.5 * _tra(t, 0.35, 1.0), "a_scaglioni": 1.4 * _tra(t, 0.3, 0.6)})
	var nasce := via if u < 0.3 else unite
	_metti("palla", {"visto_il_gas": nasce, "grande": 1.0 if u < 0.3 else 1.0 + 0.5 * (1.0 - _tra(u, 0.56, 0.86)), "sciame": _giro(u), "giri_dello_sciame": 3.0,
		"caldo": 0.35 * _tra(u, 0.5, 0.56) * (1.0 - _tra(u, 0.6, 0.94)), "colore_caldo": _luce(C.NUBI_ROSA)})
	_metti("gusci", {"visto_il_gas": via if u < 0.3 else _tra(u, 0.6, 0.76), "grande": 1.0 if u < 0.3 else maxf(_scoppio(u, 0.58, 0.96), 0.05)})
	_lampo_di_luce(0.8 * _colpo(u, 0.5, 0.58, 0.8), C.LUCE_CALDA, 1.6, Vector3(0.0, 0.0, 0.5))
