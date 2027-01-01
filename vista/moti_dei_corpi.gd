class_name MotiDeiCorpi
extends MotiDelleVoci
## Cio che i pianeti e le lune fanno in comune nei loro moti (R-COS-2441): girare su se stessi, prendere i sassi che cadono,
## raccogliere il gas del disco, stare al sole. I moti stanno in moti_dei_pianeti.gd e in moti_del_sistema_solare.gd.

const RAGGIO := ImmaginiDeiCorpi.RAGGIO
const FUSO := ColoriDegliOggetti.LAVA
const ROCCIA := ColoriDegliOggetti.ROCCIA_SCURA


## Il pianeta girato attorno al suo asse di questa parte di giro.
func _gira_di(quanto: float, parte := "corpo") -> void:
	_ruota(parte, Vector3.UP, TAU * quanto)


## Il piano dell'equatore di un corpo: z e il suo asse.
func _equatore() -> Basis:
	return _fermi["corpo"].basis * Basis(Vector3.RIGHT, -PI / 2.0)


## Una luna sulla sua orbita, nel piano dell'equatore: "angolo" in giri.
func _luna(parte: String, raggio: float, angolo: float, quanto := 1.0) -> void:
	_porta(parte, _equatore() * (Vector3(cos(angolo * TAU), sin(angolo * TAU), 0.0) * raggio), quanto)


## I sassi che cadono, uno per volta: "colpi" ha per ognuno il momento e da che parte arriva (x a destra, y in su, z verso
## chi guarda). La macchia calda resta sulla pelle e gira con lei; "giro" dice quanto il corpo e girato a ogni momento.
func _bombarda(u: float, colpi: Array, giro: Callable, r: float, largo := 0.13, si_raffredda := 0.22) -> void:
	var macchie := PackedVector4Array()
	for i in 6:
		if i >= colpi.size():
			macchie.append(Vector4(0.0, 1.0, 0.0, 0.0))
			continue
		var quando: float = colpi[i][0]
		var verso: Vector3 = (colpi[i][1] as Vector3).normalized()
		var corpo: Basis = _fermi["corpo"].basis * Basis(Vector3.UP, TAU * float(giro.call(quando)))
		var qui := corpo.inverse() * verso
		macchie.append(Vector4(qui.x, qui.y, qui.z, 0.0 if u < quando else pow(1.0 - clampf((u - quando) / si_raffredda, 0.0, 1.0), 1.5)))
		var arriva := clampf((u - quando + 0.13) / 0.13, 0.0, 1.0)
		if _nodi.has("sasso %d" % i) and arriva > 0.0 and arriva < 1.0:
			var di_lato := verso.cross(Vector3(0.3, 1.0, 0.2)).normalized()
			_porta("sasso %d" % i, verso * lerpf(2.3, r, arriva) + di_lato * 0.5 * (1.0 - arriva), _tra(arriva, 0.0, 0.25), Basis(di_lato, u * 40.0))
		if u >= quando and u < quando + 0.08:
			_lampo_di_luce(1.3 * _colpo(u, quando - 0.004, quando + 0.012, quando + 0.08), ColoriDegliOggetti.LUCE_DI_UN_LAMPO, 1.5,
				verso * (r + 0.1) + Vector3(0.0, 0.0, 0.2))
	_metti("corpo", {"colpi": macchie, "largo": largo, "colore_dei_colpi": _luce(FUSO)})


## Un nocciolo di roccia e ghiaccio che raccoglie il gas del disco: "quanto" e il raggio del pianeta, in parti del suo.
func _raccoglie(quanto: float, nudo: float) -> void:
	_misura("corpo", quanto)
	_era("corpo", ROCCIA, nudo, 0.12)


## Una coda di gas che parte dal pianeta, dalla parte opposta alla stella.
static func _coda(r: float) -> Array:
	return [PackedVector3Array([Vector3(0.1, 0.0, -0.1) * r, Vector3(0.75, -0.42, 0.1) * r, Vector3(1.2, -0.75, 0.1) * r,
		Vector3(1.75, -1.3, 0.0) * r])]


## Il corpo sulla sua orbita attorno a una stella: dove sta e quanto e grande, con la stella nel mezzo. "e" quanto l'orbita e
## allungata, "giro" da 0 a 1 una volta intera. Ai capi del moto ("dentro" 0) il corpo e la figura ferma.
func _in_orbita(giro: float, dentro: float, semiasse: float, e: float, grande: float) -> Vector3:
	var anomalia := _anomalia(TAU * giro, e)
	var dove := Vector3(-(cos(anomalia) - e) * semiasse, sin(anomalia) * semiasse * sqrt(1.0 - e * e) * 0.34,
		-sin(anomalia) * semiasse * 0.9)
	_nodi["corpo"].transform.origin = _fermi["corpo"].origin.lerp(dove, dentro)
	_misura("corpo", lerpf(1.0, grande, dentro))
	return dove
