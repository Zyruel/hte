class_name MotiDeiPianeti
extends MotiDeiCorpi
## I moti dei pianeti dell'album Pianeti al tocco (R-COS-2441). I dischi e la collisione sono in moti_dei_sistemi.gd.

const DURATE := {"terrestre": 6.5, "super_terra": 6.5, "mini_nettuno": 7.0, "nettuniano": 6.5, "gigante": 7.0, "giove_caldo": 6.0,
	"lava": 6.0, "oceanico": 6.5, "due_stelle": 7.0, "della_pulsar": 6.0, "errante": 7.0}
const PEZZI := {"terrestre": ["sasso 0", "sasso 1", "sasso 2", "sasso 3", "sasso 4"], "super_terra": ["sasso 0", "sasso 1", "sasso 2"],
	"mini_nettuno": ["coda", "nocciolo"], "nettuniano": ["disco"], "gigante": ["disco"], "giove_caldo": ["coda"],
	"lava": ["fontana"], "errante": ["stella"]}
## Quando cadono i sassi, e da che parte.
const COLPI_DEL_TERRESTRE := [[0.14, Vector3(-0.5, 0.35, 0.8)], [0.23, Vector3(0.55, -0.2, 0.8)], [0.31, Vector3(-0.1, 0.65, 0.75)],
	[0.38, Vector3(0.35, 0.4, 0.85)], [0.45, Vector3(-0.45, -0.45, 0.75)]]
const COLPI_DELLA_SUPER_TERRA := [[0.24, Vector3(-0.6, 0.4, 0.7)], [0.42, Vector3(0.6, 0.15, 0.8)], [0.6, Vector3(-0.2, -0.4, 0.9)]]


func _durate() -> Dictionary:
	return DURATE


func _nomi_dei_pezzi() -> Array:
	return PEZZI.get(_disegno, [])


func _moti() -> Dictionary:
	return {"terrestre": _terrestre, "super_terra": _super_terra, "mini_nettuno": _mini_nettuno, "nettuniano": _nettuniano,
		"gigante": _gigante, "giove_caldo": _giove_caldo, "lava": _lava, "oceanico": _oceanico, "due_stelle": _due_stelle,
		"della_pulsar": _della_pulsar, "errante": _errante}


func _fai_il_pezzo(quale: String) -> Node3D:
	match quale:
		"coda":
			return PezziDeiMoti.scia(_gira, _coda(RAGGIO), 0.42, 0.24, ColoriDegliOggetti.PELLI[_forma["pelle"]][-1].lightened(0.3),
				ColoriDegliOggetti.NODO_DEI_FILI.darkened(0.45), 640, 3.6, 0.16)
		"nocciolo":
			return PezziDeiMoti.palla(_gira, 0.52, ROCCIA, 0.12)
		"disco":
			return PezziDeiMoti.anello(Scultura.nodo(_gira, Vector3.ZERO, Vector3(-1.2, 0.12, 0.0)), 0.36, 1.5,
				ColoriDegliOggetti.NODO_DEI_FILI, ColoriDegliOggetti.PELLI[_forma["pelle"]][0], 900, 3.2, 0.04, 0.16)
		"fontana":
			return PezziDeiMoti.nube(_gira, 0.2, ColoriDegliOggetti.LUCE_CALDA, FUSO, 160, 1.8, 0.2)
		"stella":
			return PezziDeiMoti.palla(_gira, 0.3, ColoriDegliOggetti.STELLA[3], 0.6)
	return PezziDeiMoti.palla(_gira, 0.1 + 0.03 * (quale.unicode_at(6) % 3), ROCCIA, 0.2, 0.6)


## Gli ultimi scontri: ogni sasso apre una macchia di roccia fusa, la crosta cede e poi si raffredda.
func _terrestre(u: float) -> void:
	_gira_di(_giro(u))
	_era("corpo", FUSO, _tra(u, 0.2, 0.5) * (1.0 - _tra(u, 0.58, 0.95)), 0.55)
	_bombarda(u, COLPI_DEL_TERRESTRE, _giro, RAGGIO, 0.16)


## Cresce uno scontro alla volta: a ogni sasso e piu grande.
func _super_terra(u: float) -> void:
	var grande := 1.0 - 0.5 * _tra(u, 0.0, 0.12)
	for c in COLPI_DELLA_SUPER_TERRA:
		grande += 0.1667 * _scoppio(u, c[0], c[0] + 0.12)
	_gira_di(_giro(u))
	_misura("corpo", grande)
	_era("corpo", FUSO, 0.5 * (_colpo(u, 0.24, 0.3, 0.44) + _colpo(u, 0.42, 0.5, 0.66) + _colpo(u, 0.6, 0.68, 0.95)), 0.55)
	_bombarda(u, COLPI_DELLA_SUPER_TERRA, _giro, RAGGIO * grande, 0.24, 0.3)


## La luce della stella vicina gli soffia via il gas: sotto resta un pianeta di roccia. Poi eccone un altro con il suo gas.
func _mini_nettuno(u: float) -> void:
	var perde := _tra(u, 0.16, 0.62)
	var riprende := _tra(u, 0.74, 0.96)
	_gira_di(_giro(u))
	_misura("corpo", lerpf(lerpf(1.0, 0.46, perde), 1.0, riprende))
	_porta("nocciolo", Vector3.ZERO, 1.0, Basis(Vector3.UP, TAU * u))
	_era("corpo", ROCCIA, _tra(u, 0.5, 0.6) * (1.0 - _tra(u, 0.76, 0.94)), 0.12)
	_lampo_di_luce(1.2 * _tra(u, 0.03, 0.16) * (1.0 - _tra(u, 0.62, 0.76)), ColoriDegliOggetti.LAVA, 2.0, Vector3(-1.05, 0.85, -0.6))
	_nodi["coda"].visible = u < 0.76
	_scorri("coda", _coda(RAGGIO), u, 3.0)
	_metti("coda", {"visto_il_gas": 1.3 * _tra(u, 0.08, 0.24) * (1.0 - _tra(u, 0.56, 0.74)), "scorre": 1.0})


## Un nocciolo di ghiaccio e roccia che prende un po' di gas, prima che il disco se ne vada.
func _nettuniano(u: float) -> void:
	_gira_di(2.0 * _giro(u))
	var via := _tra(u, 0.02, 0.14)
	_raccoglie(lerpf(lerpf(1.0, 0.5, via), 1.0, _tra(u, 0.24, 0.92)), via * (1.0 - _tra(u, 0.24, 0.6)))
	_nodi["disco"].visible = true
	_disco("disco", _nel_mezzo(u), 6.0, 0.36)
	_metti("disco", {"grande": 1.0 + 0.7 * _tra(u, 0.52, 0.82), "visto_il_gas": _tra(u, 0.06, 0.2) * (1.0 - _tra(u, 0.5, 0.8))})


## Il nocciolo cresce piano; poi la sua gravita vince, e il gas del disco gli cade addosso tutto insieme.
func _gigante(u: float) -> void:
	_gira_di(3.0 * _giro(u))
	var via := _tra(u, 0.02, 0.13)
	var a_valanga := _tra(u, 0.46, 0.72)
	_raccoglie(lerpf(lerpf(1.0, 0.2 + 0.12 * _tra(u, 0.13, 0.46), via), 1.0, a_valanga), via * (1.0 - _tra(u, 0.44, 0.56)))
	_nodi["disco"].visible = u < 0.84
	_disco("disco", _nel_mezzo(u), 6.0, 0.36)
	_metti("disco", {"cade": _tra(u, 0.4, 0.8), "visto_il_gas": 1.2 * _tra(u, 0.06, 0.2) * (1.0 - _tra(u, 0.74, 0.84))})
	_metti("corpo", {"luce_in_piu": 0.5 * _colpo(u, 0.44, 0.68, 0.94)})


## La stella vicina gli scalda sempre la stessa faccia, e il suo gas scappa in una coda.
func _giove_caldo(u: float) -> void:
	var acceso := _acceso(u, 0.14)
	var batte := 0.5 + 0.5 * sin(TAU * 3.0 * u - PI / 2.0)
	_lampo_di_luce(acceso * (0.7 + 0.35 * batte), ColoriDegliOggetti.LAVA, 2.0, Vector3(-1.05, 0.85, -0.6))
	_metti("corpo", {"ribolle": 0.3 * acceso, "quando": 5.0 * u, "giorno": 0.4 * acceso * (0.6 + 0.4 * batte), "sole": DAL_SOLE,
		"colore_del_giorno": _luce(ColoriDegliOggetti.CALORE_DEL_GIOVE_CALDO)})
	_nodi["coda"].visible = true
	_scorri("coda", _coda(RAGGIO), u, 3.0)
	_metti("coda", {"visto_il_gas": 1.2 * acceso, "scorre": 1.0})


## Dalla parte della stella la crosta si fonde: il magma avanza, zampilla, e poi la crosta si richiude.
func _lava(u: float) -> void:
	var fuso := 0.62 * _tra(u, 0.05, 0.42) * (1.0 - _tra(u, 0.55, 0.95))
	_era("corpo", FUSO, fuso, 0.7, Vector3(-0.62, 0.55, 0.56) * _fermi["corpo"].basis, ColoriDegliOggetti.LUCE_CALDA)
	_metti("corpo", {"ribolle": 0.35 * _acceso(u), "quando": 6.0 * u, "accesa": 0.7 * _acceso(u) * (0.5 + 0.5 * sin(TAU * 4.0 * u)),
		"tinta_accesa": _luce(FUSO)})
	for k in 3:
		var da := 0.2 + 0.2 * k
		if u > da and u < da + 0.2:
			var t := (u - da) / 0.2
			var verso := [Vector3(-0.72, 0.6, 0.34), Vector3(-0.35, 0.86, 0.36), Vector3(-0.92, 0.2, 0.32)][k] as Vector3
			_porta("fontana", verso * (RAGGIO * 0.94 + 0.2 * sin(PI * t)), 0.4 + 1.1 * t)
			_metti("fontana", {"visto_il_gas": 1.4 * _tra(t, 0.0, 0.2) * (1.0 - _tra(t, 0.5, 1.0)), "caldo": 0.6 * (1.0 - t),
				"colore_caldo": _luce(ColoriDegliOggetti.LUCE_CALDA)})


## Le nuvole corrono sull'oceano, e la stella ci si specchia.
func _oceanico(u: float) -> void:
	_gira_di(_giro(u))
	_gira_di(_giro(u), "nuvole")
	_al_sole("corpo", 0.8 * _acceso(u, 0.16))
	_lampo_di_luce(0.5 * _acceso(u, 0.2), ColoriDegliOggetti.POLVERE_ILLUMINATA, 0.9, Vector3(-0.42, 0.34, 1.3))


## Le due stelle si girano attorno e si coprono a vicenda; il pianeta va piano, con due soli.
func _due_stelle(u: float) -> void:
	var angolo := TAU * 3.0 * _giro(u)
	var mezzo: Vector3 = _fermi["stella 0"].origin.lerp(_fermi["stella 1"].origin, 0.3)
	var piano := Basis(Vector3(0.62, 0.36, 0.3).normalized(), angolo)
	for k in 2:
		_sposta("stella %d" % k, piano * (_fermi["stella %d" % k].origin - mezzo) - (_fermi["stella %d" % k].origin - mezzo))
	_gira_di(2.0 * _giro(u))
	var prima: Vector3 = _nodi["stella 0"].transform.origin - _fermi["corpo"].origin
	_al_sole("corpo", 0.75 * _acceso(u, 0.14), prima + Vector3(0.0, 0.0, 0.7))
	_alone(0.55 * _acceso(u), ColoriDegliOggetti.STELLA[4], 2.4)
	_bagliore.position = mezzo + Vector3(0.0, 0.0, -0.9)


## Il fascio della pulsar spazza lo spazio, e a ogni giro passa sul pianeta.
func _della_pulsar(u: float) -> void:
	var asse := Vector3(0.25, 0.8, 0.55).normalized()
	var angolo := TAU * 6.0 * _giro(u, 0.1, 0.3)
	_nodi["pulsar"].transform.basis = Basis(asse, angolo) * _fermi["pulsar"].basis
	var fascio := Basis(asse, angolo) * (Basis(Vector3.BACK, ImmaginiDeiCorpi.ASSE_DELLA_PULSAR.y) * Basis(Vector3.RIGHT, ImmaginiDeiCorpi.ASSE_DELLA_PULSAR.x) * Vector3.BACK)
	var verso_il_pianeta: Vector3 = (_fermi["corpo"].origin - _fermi["pulsar"].origin).normalized()
	var su_di_lui := _tra(absf(fascio.dot(verso_il_pianeta)), 0.45, 0.9) * _acceso(u, 0.06)
	_gira_di(_giro(u))
	_metti("corpo", {"giorno": 0.9 * su_di_lui, "sole": -verso_il_pianeta + Vector3(0.0, 0.0, 0.5), "notte": 0.7 * _acceso(u) * (1.0 - su_di_lui),
		"colore_del_giorno": _luce(ColoriDegliOggetti.FASCIO_DELLA_PULSAR)})
	_metti("pulsar", {"luce_in_piu": 0.5 * _acceso(u)})


## Scagliato via: la stella si allontana, il giorno finisce e il pianeta gela, da solo nel buio.
func _errante(u: float) -> void:
	var parte := _tra(u, 0.0, 0.08)
	var via := clampf((u - 0.12) / 0.46, 0.0, 1.0)
	_gira_di(_giro(u))
	var dove := Vector3(-0.55, 0.62, 0.3).lerp(Vector3(-1.05, 1.15, -6.0), via * via)
	_porta("stella", dove, parte * (1.0 - 0.98 * via) if u < 0.58 else 0.0)
	_lampo_di_luce(0.9 * parte * (1.0 - _tra(u, 0.4, 0.62)), ColoriDegliOggetti.STELLA[4], 2.2 * (1.0 - 0.85 * via), dove, -1)
	var gela := _tra(u, 0.4, 0.66) * (1.0 - _tra(u, 0.8, 1.0))
	_metti("corpo", {"notte": 0.92 * parte * (1.0 - _tra(u, 0.72, 1.0)), "sole": Vector3(-0.6, 0.6, 0.4).lerp(Vector3(-0.8, 0.8, -1.6), via),
		"giorno": 0.45 * parte * (1.0 - via), "colore_del_giorno": _luce(ColoriDegliOggetti.STELLA[4])})
	_era("corpo", ColoriDegliOggetti.COMETE_DI_OORT, 0.85 * gela, 0.05, Vector3.ZERO, ColoriDegliOggetti.POLVERE_ILLUMINATA)
