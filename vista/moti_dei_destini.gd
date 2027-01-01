class_name MotiDeiDestini
extends MotiDelleVoci
## I moti dei Destini stellari al tocco (R-COS-2432), uno per disegno di immagini_dei_destini.gd.

const D := preload("res://vista/immagini_dei_destini.gd")
## Quanti secondi dura ogni moto.
const DURATE := {
	"resto": 5.5, "neutroni": 5.0, "pulsar": 6.0, "magnetar": 6.0, "grumo": 6.0, "bruna": 6.0, "rossa": 6.0,
	"brace_di_carbonio": 6.0, "brace_di_ossigeno": 5.5, "brace_di_elio": 6.0, "brace_spenta": 7.0, "velo": 6.0,
	"pozzo": 6.5, "pozzo_muto": 6.5, "evapora": 6.5, "sfuriata": 5.5, "nova": 6.5, "esplode": 5.5, "kilonova": 7.0,
	"binaria": 7.0, "lampo": 7.5, "magnetorotazionale": 6.0}
## I pezzi che si vedono solo durante il moto (ImmaginiDeiDestini.pezzo_del_moto).
const PEZZI := {"neutroni": ["spruzzo"], "kilonova": ["spruzzo"], "sfuriata": ["spruzzo"], "pozzo": ["boccone"], "pozzo_muto": ["azzurra"], "nova": ["idrogeno"],
	"esplode": ["nana"], "magnetorotazionale": ["azzurra"], "lampo": ["gemella piccola", "compagna", "onda"]}

## Dove passa il grumo che cade: dall'angolo alla stella.
const STRADA_DEL_GRUMO: PackedVector3Array = [Vector3(-0.98, 1.0, 0.8), Vector3(-0.62, 0.66, 0.8), Vector3(-0.36, 0.4, 0.72), Vector3(-0.12, 0.14, 0.62)]


func _durate() -> Dictionary:
	return DURATE


func _nomi_dei_pezzi() -> Array:
	return PEZZI.get(_disegno, [])


func _fai_il_pezzo(quale: String) -> Node3D:
	return D.pezzo_del_moto(quale, _gira)


## Il grumo e la lingua del brillamento arrivano apposta dall'angolo.
func _arriva_dal_bordo() -> bool:
	return _disegno in ["grumo", "sfuriata"]


func _moti() -> Dictionary:
	return {
		"resto": _resto, "neutroni": _neutroni, "pulsar": _pulsar, "magnetar": _magnetar, "grumo": _grumo, "bruna": _bruna,
		"rossa": _rossa, "brace_di_carbonio": _brace_di_carbonio, "brace_di_ossigeno": _brace_di_ossigeno,
		"brace_di_elio": _brace_di_elio, "brace_spenta": _brace_spenta, "velo": _velo, "pozzo": _pozzo,
		"pozzo_muto": _pozzo_muto, "evapora": _evapora, "sfuriata": _sfuriata, "nova": _nova, "esplode": _esplode,
		"kilonova": _kilonova, "binaria": _binaria, "lampo": _lampo, "magnetorotazionale": _magnetorotazionale}


# ---------- gli oggetti: cio che fanno sempre ----------

## Il nucleo di ferro di una stella, grande e scuro, cede: in un attimo e una sfera piccolissima, chiara e velocissima.
## Poi le si va vicino.
func _neutroni(u: float) -> void:
	var cede := pow(clampf((u - 0.16) / 0.09, 0.0, 1.0), 3.0)
	var vicino := _tra(u, 0.34, 0.8)
	var trema := sin(u * 230.0) * 0.012 * _tra(u, 0.08, 0.16) * (1.0 - cede)
	_misura("stella", lerpf(lerpf(1.0, 1.1, _tra(u, 0.0, 0.12)) + trema, 0.16, cede) if u < 0.34 else lerpf(0.16, 1.0, vicino))
	_ruota("stella", Vector3(0.42, 0.8, 0.42), TAU * 9.0 * _scoppio(u, 0.24, 1.0))
	if u < 0.25:
		_metti("stella", {"prima": _luce(Color("#8b6258")), "brilla_prima": 0.1 + 0.5 * cede, "passaggio": 1.0 - _tra(u, 0.0, 0.1),
			"sul_fronte": _luce(D.ARANCIO), "acceso_il_fronte": 0.5})
	else:
		_metti("stella", {"prima": _luce(D.BIANCO), "brilla_prima": 0.9, "passaggio": _tra(u, 0.4, 0.95),
			"sul_fronte": _luce(D.AZZURRO_CHIARO), "acceso_il_fronte": 0.2})
	_lampo_di_luce(1.1 * _colpo(u, 0.21, 0.26, 0.44), D.AZZURRO_CHIARO, 3.6)
	if u > 0.25 and u < 0.62:
		_nodi["spruzzo"].visible = true
		_metti("spruzzo", {"grande": 0.1 + 1.6 * _scoppio(u, 0.25, 0.62), "a_scaglioni": 0.5, "visto_il_gas": 1.0 - _tra(u, 0.34, 0.6)})


## Il faro: i fasci sono storti rispetto all'asse su cui la stella gira, e a ogni giro uno passa su chi guarda.
func _pulsar(u: float) -> void:
	var asse := Vector3(0.0, 0.646, 0.763).normalized()
	var angolo := TAU * 5.0 * _giro(u, 0.1, 0.4)
	_nodi["dentro"].transform.basis = Basis(asse, angolo) * _fermi["dentro"].basis
	var fascio := Basis(asse, angolo) * _asse_dei_getti().z
	var su_di_noi := _tra(fascio.z, 0.72, 0.97)
	_metti("getti", {"luce_in_piu": 0.8 * su_di_noi})
	_lampo_di_luce(1.5 * su_di_noi * minf(_tra(u, 0.0, 0.05), 1.0 - _tra(u, 0.95, 1.0)), D.LUCE, 3.0, fascio * 1.45 + Vector3(0.0, 0.0, 0.25))


## Il verso dei getti nella figura ferma: "z" e il loro asse.
func _asse_dei_getti() -> Basis:
	return (_fermi["getti"] as Transform3D).basis


## Il campo si torce, si carica e si spezza di colpo: le linee scattano dritte e le crepe si accendono.
func _magnetar(u: float) -> void:
	var carica := _tra(u, 0.04, 0.52)
	var scatto := _scoppio(u, 0.52, 0.6)
	var molla := exp(-maxf(u - 0.52, 0.0) * 14.0) * sin(maxf(u - 0.52, 0.0) * 75.0)
	_ruota("campo", Vector3.UP, TAU * _giro(u))
	_nodi["stella"].transform.basis = Basis((_fermi["campo"] as Transform3D).basis.y.normalized(), TAU * _giro(u))
	var colpo := _colpo(u, 0.48, 0.53, 0.9)
	_nodi["campo"].transform.basis = _nodi["campo"].transform.basis.scaled(Vector3.ONE * (1.0 - 0.1 * carica * (1.0 - scatto) + 0.16 * molla))
	_metti("campo", {"torce": 1.9 * carica * (1.0 - scatto) + 0.6 * molla * float(u > 0.52), "che_linea": 1, "quando": u * 9.0,
		"impulsi": 0.9 * _tra(u, 0.05, 0.4) * (1.0 - _tra(u, 0.7, 0.98)), "luce_in_piu": 0.9 * colpo})
	_metti("stella", {"luce_in_piu": 0.25 * carica * (1.0 - scatto) + 1.0 * colpo})
	_lampo_di_luce(0.95 * colpo, Color("#b79cff"), 3.6)


## Il disco gira, piu svelto vicino al buio, e un filo di gas ci cade dentro: quando arriva, l'orlo si accende.
func _pozzo(u: float) -> void:
	_disco("disco", _giro(u), 9.0, 0.56)
	_nodi["boccone"].visible = true
	_nodi["boccone"].transform = _fermi["disco"]
	_ruota("boccone", Vector3.BACK, 1.6 + 1.2 * u)
	_metti("boccone", {"cade": clampf((u - 0.06) / 0.74, 0.0, 1.0), "raggio_dentro": 0.5,
		"visto_il_gas": 1.4 * _tra(u, 0.02, 0.14) * (1.0 - _tra(u, 0.8, 0.86)), "caldo": 0.75 * _tra(u, 0.3, 0.7), "colore_caldo": _luce(D.LUCE)})
	var arriva := _tra(u, 0.42, 0.72) * (1.0 - _tra(u, 0.74, 0.98))
	_metti("anello", {"luce_in_piu": 1.3 * arriva})
	_metti("disco", {"fronte": 0.62, "forza_del_fronte": 0.8 * arriva, "colore_caldo": _luce(D.LUCE)})


## Un grumo si allunga, cade sulla stella e la fa brillare di colpo; poi piano torna com'era, e ne arriva un altro.
func _grumo(u: float) -> void:
	_disco("disco", _giro(u), 4.0, 0.78)
	var cade := pow(clampf(u / 0.36, 0.0, 1.0), 2.2)
	var torna := _tra(u, 0.52, 0.94)
	_metti("grumo", {"sulla_strada": 1.0, "strada": STRADA_DEL_GRUMO, "percorso": cade if u < 0.45 else -1.3 * (1.0 - torna),
		"scorre": _tra(u, 0.0, 0.05) * (1.0 - _tra(u, 0.94, 1.0)), "visto_il_gas": 1.0 if u < 0.36 or u > 0.52 else 0.0, "caldo": 0.6 * cade if u < 0.45 else 0.0, "colore_caldo": _luce(D.LUCE)})
	var brilla := _colpo(u, 0.2, 0.34, 0.9)
	_metti("stella", {"luce_in_piu": 1.5 * brilla, "ribolle": brilla, "quando": u * 12.0})
	_misura("stella", 1.0 + 0.09 * brilla)
	_metti("disco", {"caldo": 0.55 * brilla, "colore_caldo": _luce(D.LUCE)})
	_alone(2.2 * brilla, Color("#9db8ff"), 3.6)


## Prova ad accendersi due volte, sempre piu debole, e non ci riesce: poi si raffredda e basta. Gira svelta sulle sue fasce.
func _bruna(u: float) -> void:
	_ruota("stella", Vector3.UP, TAU * 2.0 * _giro(u))
	var prova := _colpo(u, 0.06, 0.24, 0.4) + 0.6 * _colpo(u, 0.42, 0.54, 0.68) + 0.22 * _colpo(u, 0.7, 0.77, 0.86)
	_misura("stella", 1.0 + 0.07 * prova)
	_metti("stella", {"luce_in_piu": 0.62 * prova, "ribolle": 0.55 * prova, "quando": u * 10.0, "prima": _luce(Color("#ff9a4a")),
		"brilla_prima": 0.55 * prova, "passaggio": 1.0 - 0.6 * minf(prova, 1.0), "sul_fronte": _luce(D.ORO), "acceso_il_fronte": 0.25})
	_alone(2.0 * prova, Color("#ff8a45"))


## Il gas si rimescola da cima a fondo: bolle chiare salgono, si aprono e riscendono scure.
func _rossa(u: float) -> void:
	_ruota("stella", Vector3(-0.3, 1.0, 0.0), TAU * 0.5 * (1.0 - cos(PI * u)))
	var bolle := _tra(u, 0.0, 0.12) * (1.0 - _tra(u, 0.8, 1.0))
	_metti("stella", {"ribolle": bolle, "quando": u * 7.5, "luce_in_piu": 0.08 * bolle})


## Nasce bianca e azzurra, oltre centomila gradi, e si raffredda a zolle: le vene sono l'ultimo calore che esce.
func _brace_di_carbonio(u: float) -> void:
	_ruota("stella", Vector3(-0.2, 1.0, 0.1), TAU * _giro(u, 0.1, 0.5))
	var scalda := _tra(u, 0.0, 0.13)
	var fredda := _tra(u, 0.24, 0.9)
	_misura("stella", 1.0 + 0.05 * scalda * (1.0 - fredda))
	_metti("stella", {"prima": _luce(Color("#a4bcff")), "brilla_prima": 0.55, "passaggio": 1.0 - scalda if u < 0.2 else fredda,
		"sul_fronte": _luce(Color("#ffb05c")), "acceso_il_fronte": 0.85 * _tra(u, 0.2, 0.3),
		"luce_in_piu": 0.18 * scalda * (1.0 - _tra(u, 0.13, 0.4)) + 0.1 * (0.5 + 0.5 * sin(u * 40.0)) * scalda * (1.0 - _tra(u, 0.8, 1.0))})
	_alone(2.6 * scalda * (1.0 - _tra(u, 0.13, 0.7)), Color("#7fa6ff"))


## La fiamma del carbonio la attraversa da un capo all'altro, e dietro resta ossigeno e neon: ogni volta piu stretta.
func _brace_di_ossigeno(u: float) -> void:
	var brucia := _tra(u, 0.16, 0.66)
	var prima := _tra(u, 0.0, 0.12)
	var tonfo := exp(-maxf(u - 0.66, 0.0) * 16.0) * sin(maxf(u - 0.66, 0.0) * 60.0)
	_misura("stella", 1.0 + 0.16 * prima * (1.0 - _tra(u, 0.18, 0.68)) - 0.07 * tonfo)
	_ruota("stella", Vector3(0.5, 1.0, 0.0), TAU * 2.0 * pow(_tra(u, 0.1, 1.0), 1.4))
	_metti("stella", {"prima": _luce(Color("#d98a52")), "brilla_prima": 0.25, "passaggio": 1.0 - prima if u < 0.14 else brucia,
		"verso": Vector3(0.6, -0.8, 0.5), "sul_fronte": _luce(D.LUCE), "acceso_il_fronte": 1.6 * _tra(u, 0.13, 0.2)})
	_alone(2.4 * _colpo(u, 0.6, 0.67, 0.9), D.ORO)


## Era una nana rossa: finito l'idrogeno si stringe e si scalda, dal rosso all'azzurro, e poi si spegne in una brace.
func _brace_di_elio(u: float) -> void:
	var rossa := _tra(u, 0.0, 0.12) * (1.0 - _tra(u, 0.3, 0.5))
	var calda := _tra(u, 0.3, 0.55)
	_misura("stella", 1.0 + 0.22 * _tra(u, 0.0, 0.14) * (1.0 - _tra(u, 0.24, 0.58)))
	_ruota("stella", Vector3(0.1, 1.0, 0.0), TAU * _giro(u, 0.2, 0.3))
	var colore: Color = Scultura.lungo([ColoriDegliOggetti.NANA_ROSSA, Color("#ff9a5a"), Color("#fff0dc"), Color("#a9c6ff")], calda)
	_metti("stella", {"prima": _luce(colore), "brilla_prima": 0.2 + 0.4 * calda, "ribolle": rossa, "quando": u * 12.0,
		"passaggio": 1.0 - _tra(u, 0.0, 0.12) if u < 0.4 else _tra(u, 0.6, 0.96), "sul_fronte": _luce(Color("#ff9a7a")),
		"acceso_il_fronte": 0.55})
	_alone(2.4 * calda * (1.0 - _tra(u, 0.56, 0.86)), Color("#8fb0ff"))


## Una brace che si spegne una faccia alla volta, senza girare e senza rumore: l'ultima resta accesa da sola.
func _brace_spenta(u: float) -> void:
	var accesa := _tra(u, 0.0, 0.1)
	var spenta := 1.0 - pow(1.0 - clampf((u - 0.12) / 0.84, 0.0, 1.0), 1.7)
	var colore: Color = Scultura.lungo([Color("#dfe8ff"), Color("#ffd9a0"), Color("#ff8a4a"), Color("#b8402a")], spenta * 1.2)
	_metti("stella", {"prima": _luce(colore), "brilla_prima": 0.8 - 0.35 * spenta, "passaggio": 1.0 - accesa if u < 0.12 else spenta,
		"sul_fronte": _luce(Color("#8a2f22")), "acceso_il_fronte": 0.5})
	_alone(2.2 * accesa * (1.0 - _tra(u, 0.12, 0.7)), Color("#ffb070"))


## Il disco gira e la compagna, legata a lei, le gira attorno: il suo gas passa il ponte e cade.
func _binaria(u: float) -> void:
	var tra_le_due := Vector3(1.18, -0.92, 0.5).normalized()
	var asse := (Vector3(0.45, 0.85, 0.3) - tra_le_due * Vector3(0.45, 0.85, 0.3).dot(tra_le_due)).normalized()
	var gira := Basis(asse, TAU * (0.35 * u + 0.65 * _tra(u, 0.0, 1.0)))
	# Il centro delle due sta vicino alla piu pesante.
	var centro := Vector3(-0.3, 0.23, -0.1)
	# Mentre girano la coppia si guarda da un po' piu lontano, se no la piccola esce dal riquadro; e il gas del ponte, che
	# nella figura ferma sta davanti per farsi vedere, torna sul piano delle due stelle.
	var in_moto := _tra(u, 0.0, 0.16) * (1.0 - _tra(u, 0.84, 1.0))
	var largo := 1.0 - 0.24 * in_moto
	_nodi["coppia"].transform = Transform3D(gira.scaled(Vector3.ONE * largo), centro * (1.0 - in_moto) - gira * centro * largo)
	_nodi["ponte"].transform.origin.z = -0.3 * in_moto
	_disco("disco", _giro(u, 0.05, 0.2), 9.0, 0.1)
	# Il gas parte quando chi rientra dal fondo e gia sfumato, e si ferma prima che torni a vedersi.
	var scorre := _tra(u, 0.0, 0.05) * (1.0 - _tra(u, 0.95, 1.0))
	_metti("ponte", {"sulla_strada": 1.0, "a_ciclo": 1.0, "strada": D.PONTE, "percorso": 4.0 * _giro(_nel_mezzo(u), 0.05, 0.2),
		"scorre": scorre, "caldo": 0.25 * scorre, "colore_caldo": _luce(D.LUCE)})
	var batte := _tra(u, 0.03, 0.12) * (1.0 - _tra(u, 0.88, 0.99)) * (0.5 + 0.5 * sin(u * 95.0) * sin(u * 37.0))
	_metti("piccola", {"luce_in_piu": 1.6 * batte})
	_metti("disco", {"fronte": 0.12, "forza_del_fronte": 0.9 * batte, "colore_caldo": _luce(D.BIANCO)})


## Irradia e si consuma: piu e piccolo piu va in fretta, fino all'ultimo lampo. Poi niente, e ne comincia un altro.
func _evapora(u: float) -> void:
	var quanto := pow(1.0 - clampf(u / 0.68, 0.0, 1.0), 1.0 / 3.0)
	var torna := _tra(u, 0.84, 1.0)
	var misura := quanto if u < 0.76 else torna
	for parte in ["buio", "anello"]:
		_misura(parte, misura)
	_metti("anello", {"luce_in_piu": 1.2 * _tra(u, 0.1, 0.66) * float(u < 0.7)})
	_metti("gas", {"vento": _nel_mezzo(u), "scorre": _tra(u, 0.0, 0.05) * (1.0 - _tra(u, 0.95, 1.0)), "tra_i_raggi": Vector2(0.66, 1.28),
		"grande": maxf(lerpf(1.0, quanto, 0.75) if u < 0.76 else lerpf(0.4, 1.0, torna), 0.05),
		"visto_il_gas": 1.0 + 0.5 * _tra(u, 0.2, 0.66) if u < 0.69 else (1.0 - _tra(u, 0.69, 0.74) if u < 0.76 else torna),
		"caldo": _tra(u, 0.3, 0.66) if u < 0.76 else 0.0, "colore_caldo": _luce(D.BIANCO)})
	_lampo_di_luce(1.3 * _colpo(u, 0.58, 0.685, 0.82), D.BIANCO, 3.6)


# ---------- gli eventi: la loro storia ----------

## I tre gusci della stella esplosa partono dal centro e corrono fuori, il piu esterno per primo, con l'onda d'urto davanti.
func _resto(u: float) -> void:
	var nomi := ["guscio 1", "guscio 2", "guscio 3"]
	for i in 3:
		if u < 0.16:
			_disperdi(nomi[i], u, 0.15)
			continue
		var da := 0.2 + 0.035 * i
		_esplodi(nomi[i], u, da, 0.98, 0.6 + 0.08 * i)
		var urto: float = _scoppio(u, da, 0.98) * [1.12, 0.9, 0.6][i]
		_metti(nomi[i], {"fronte": urto, "forza_del_fronte": 0.5 * (1.0 - _tra(u, 0.3, 0.7))})
	_misura("stella", 1.0 - 0.6 * _tra(u, 0.0, 0.18) + 0.6 * _tra(u, 0.24, 0.4))
	_ruota("stella", Vector3(0.42, 0.8, 0.42), TAU * 12.0 * _giro(u, 0.05, 0.5))
	_lampo_di_luce(1.1 * _colpo(u, 0.16, 0.21, 0.46), D.LUCE, 4.0)


## La nana bianca soffia via gli strati: le due coppe si aprono, e la sua luce le accende dal di dentro, un'onda dopo l'altra.
func _velo(u: float) -> void:
	if u < 0.14:
		_disperdi("gas", u, 0.13)
	else:
		_metti("gas", {"grande": maxf(1.0 - pow(1.0 - clampf((u - 0.16) / 0.7, 0.0, 1.0), 2.0), 0.02), "a_scaglioni": 0.5,
			"visto_il_gas": _tra(u, 0.16, 0.24), "caldo": 0.55 * (1.0 - _tra(u, 0.2, 0.5)), "colore_caldo": _luce(D.ARANCIO)})
		var onda := fmod(maxf(u - 0.4, 0.0) / 0.26, 1.0)
		_metti("gas", {"fronte": 1.5 * onda, "forza_del_fronte": 0.75 * _tra(u, 0.4, 0.45) * (1.0 - _tra(u, 0.84, 0.92))})
	var accesa := _tra(u, 0.1, 0.4) * (1.0 - _tra(u, 0.75, 1.0))
	_metti("stella", {"luce_in_piu": 1.2 * accesa})
	_ruota("stella", Vector3.UP, TAU * 2.0 * _giro(u))
	_lampo_di_luce(1.3 * accesa, D.AZZURRO_CHIARO, 1.5, Vector3(0.0, 0.0, 0.9))


## La stella brilla un'ultima volta e scende nel buio senza esplodere: niente lampo, il gas la segue a imbuto.
func _pozzo_muto(u: float) -> void:
	var stella := _tra(u, 0.1, 0.2)
	var crolla := pow(clampf((u - 0.38) / 0.14, 0.0, 1.0), 2.4)
	if stella > 0.0 and crolla < 1.0:
		_porta("azzurra", Vector3(0.0, -0.2 * crolla, 0.0), stella * (1.0 - crolla) * (1.0 + 0.06 * _tra(u, 0.24, 0.36)))
		_metti("azzurra", {"luce_in_piu": 0.7 * _tra(u, 0.2, 0.36) * (1.0 - crolla), "ribolle": _tra(u, 0.18, 0.36), "quando": u * 14.0})
	_misura("buio", 1.0 - _tra(u, 0.02, 0.14) + _tra(u, 0.48, 0.56))
	_disco("disco", _giro(u, 0.3, 0.4), 6.0, 0.34)
	var arriva := _tra(u, 0.44, 0.9)
	_metti("disco", {"grande": 1.0 + 0.5 * _tra(u, 0.0, 0.12) if u < 0.3 else 1.35 - 0.35 * arriva,
		"visto_il_gas": 1.0 - _tra(u, 0.0, 0.12) if u < 0.3 else _tra(u, 0.42, 0.62), "caldo": 0.4 * _tra(u, 0.3, 0.4) * (1.0 - arriva),
		"colore_caldo": _luce(D.AZZURRO_CHIARO)})
	_alone(2.4 * _tra(u, 0.2, 0.36) * (1.0 - _tra(u, 0.38, 0.5)), Color("#7fa0ff"), 3.8)


## Gli archi del campo salgono, si gonfiano e si spezzano: la stella brilla tutta e una lingua di gas parte.
func _sfuriata(u: float) -> void:
	var ora := _colpo(u, 0.34, 0.4, 0.8)
	for i in 3:
		var gonfio := 1.0 + (0.4 + 0.12 * i) * pow(_tra(u, 0.02 + 0.03 * i, 0.38), 1.6)
		_misura("arco %d" % i, gonfio if u < 0.38 else (gonfio * (1.0 - _tra(u, 0.38, 0.42)) if u < 0.5 else _tra(u, 0.52 + 0.06 * (2 - i), 0.86 + 0.06 * (2 - i))))
	_metti("archi", {"che_linea": 2, "impulsi": 0.9 * _tra(u, 0.03, 0.2) * (1.0 - _tra(u, 0.9, 1.0)), "quando": u * 14.0,
		"luce_in_piu": 1.4 * _tra(u, 0.24, 0.38) * float(u < 0.5)})
	_metti("stella", {"luce_in_piu": 0.95 * ora, "ribolle": 0.5 * _tra(u, 0.0, 0.1) * (1.0 - _tra(u, 0.85, 1.0)), "quando": u * 9.0})
	_metti("gas", {"da_dove": Vector3(-0.42, 0.42, 0.3), "grande": 1.0 + 0.8 * _tra(u, 0.0, 0.2) if u < 0.3 else maxf(_scoppio(u, 0.37, 0.8), 0.02),
		"a_scaglioni": 0.6, "visto_il_gas": 1.0 - _tra(u, 0.0, 0.18) if u < 0.3 else 2.0 * _tra(u, 0.37, 0.39) - _tra(u, 0.5, 0.95),
		"caldo": 0.0 if u < 0.3 else 1.0 - _tra(u, 0.4, 0.8), "colore_caldo": _luce(D.LUCE)})
	if u > 0.38 and u < 0.8:
		var via := _scoppio(u, 0.38, 0.8)
		_porta("spruzzo", Vector3(-0.45, 0.45, 0.3) + Vector3(-0.2, 0.2, 0.0) * via, 0.5)
		_metti("spruzzo", {"grande": 0.1 + 0.9 * via, "a_scaglioni": 1.6, "visto_il_gas": 2.0 * _tra(u, 0.38, 0.4) * (1.0 - _tra(u, 0.5, 0.79)),
			"caldo": 0.9, "colore_caldo": _luce(D.LUCE.lerp(D.ROSSO, _tra(u, 0.42, 0.72)))})
	_lampo_di_luce(1.15 * ora, D.LUCE, 3.0, Vector3(-0.35, 0.35, 0.8))


## L'idrogeno della compagna cade a spirale sulla nana e la copre; quando basta si accende tutto insieme. La nana resta.
func _nova(u: float) -> void:
	if u < 0.4:
		_disperdi("gas", u, 0.13)
	else:
		_esplodi("gas", u, 0.54, 0.97, 0.8)
	_nodi["idrogeno"].visible = u > 0.08 and u < 0.54
	_nodi["idrogeno"].transform = Transform3D(Basis(Vector3.RIGHT, -0.75) * Basis(Vector3.UP, 0.25), Vector3.ZERO)
	_metti("idrogeno", {"cade": clampf((u - 0.12) / 0.38, 0.0, 1.0), "raggio_dentro": 0.4, "visto_il_gas": 1.5 * _tra(u, 0.08, 0.18)})
	var coperta := _tra(u, 0.24, 0.5)
	_metti("stella", {"prima": _luce(D.AZZURRO_CHIARO), "brilla_prima": 0.25 + 0.5 * _tra(u, 0.44, 0.54),
		"passaggio": 1.0 - coperta if u < 0.54 else _tra(u, 0.56, 0.8), "sul_fronte": _luce(D.BIANCO), "acceso_il_fronte": 0.2,
		"luce_in_piu": 1.5 * _colpo(u, 0.5, 0.55, 0.9)})
	_misura("stella", 1.0 + 0.08 * coperta * (1.0 - _tra(u, 0.54, 0.6)))
	_ruota("stella", Vector3.UP, TAU * _giro(u, 0.1, 0.5))
	_lampo_di_luce(1.5 * _colpo(u, 0.5, 0.555, 0.8), D.LUCE, 3.8)


## La fiamma attraversa la nana bianca in un attimo e la brucia tutta: dopo l'esplosione al centro non c'e piu niente.
func _esplode(u: float) -> void:
	if u < 0.4:
		_disperdi("gas", u, 0.15)
	else:
		_esplodi("gas", u, 0.47, 0.97, 0.74)
	if u > 0.08 and u < 0.475:
		_porta("nana", Vector3.ZERO, _tra(u, 0.08, 0.2) * (1.0 + 0.35 * pow(_tra(u, 0.34, 0.475), 2.0)))
		_nodi["nana"].transform.basis = _nodi["nana"].transform.basis * Basis(Vector3.UP, u * 5.0)
		_metti("nana", {"prima": _luce(D.LUCE), "brilla_prima": 1.4, "passaggio": 1.0 - _tra(u, 0.36, 0.465), "verso": Vector3(-0.7, 0.5, 0.6),
			"sul_fronte": _luce(D.ARANCIO), "acceso_il_fronte": 1.5, "luce_in_piu": 0.6 * _tra(u, 0.43, 0.475)})
	_lampo_di_luce(2.0 * _colpo(u, 0.42, 0.48, 0.74), D.LUCE, 4.6)


## Dalla figura le due stelle si fondono: la materia parte blu e diventa rossa. Poi altre due arrivano a spirale.
func _kilonova(u: float) -> void:
	var una: Vector3 = _fermi["una"].origin
	var altra: Vector3 = _fermi["altra"].origin
	var mezzo := (una + altra) / 2.0
	var braccio := una - mezzo
	var asse := Basis(Vector3.RIGHT, -0.85) * Basis(Vector3.UP, 0.2) * Vector3.BACK
	asse = (asse - braccio.normalized() * asse.dot(braccio.normalized())).normalized()
	var fuse := pow(_tra(u, 0.0, 0.11), 1.5)
	var arrivo := clampf((u - 0.42) / 0.58, 0.0, 1.0)
	# Piu sono vicine piu vanno svelte, come vuole la perdita in onde gravitazionali; il poco sotto la radice le ferma dolci
	# nella figura ferma, quando si toccano.
	var manca := pow((1.0 - arrivo) * (1.0 - arrivo) + 0.004, 0.31) - pow(0.004, 0.31)
	var lontane := 1.0 + 2.2 * manca
	var angolo := -TAU * 4.0 * manca
	if u < 0.3:
		angolo = TAU * 0.7 * _tra(u, 0.0, 0.14)
		lontane = 1.0 - fuse
	var gira := Basis(asse, angolo)
	var misura := (1.0 - _tra(u, 0.105, 0.125)) if u < 0.3 else _tra(u, 0.42, 0.52) * lerpf(0.62, 1.0, _tra(arrivo, 0.3, 1.0))
	for chi in [["una", braccio], ["altra", -braccio]]:
		_nodi[chi[0]].transform = Transform3D(gira.scaled(Vector3.ONE * maxf(misura, 0.0001)), mezzo + gira * chi[1] * lontane)
		_nodi[chi[0]].visible = misura > 0.01
		_metti(chi[0], {"luce_in_piu": 0.9 * fuse if u < 0.3 else 0.0})
	if u < 0.5:
		var fuori := _scoppio(u, 0.1, 0.5)
		var rosso := _tra(u, 0.16, 0.36)
		var colore := _luce(Color("#8fb0ff").lerp(Color("#d8402c"), rosso))
		_metti("gas", {"grande": 1.0 + 0.6 * fuori, "a_scaglioni": 1.4, "visto_il_gas": 1.0 - _tra(u, 0.1, 0.24),
			"caldo": 0.5 * _tra(u, 0.08, 0.12), "colore_caldo": colore})
		_nodi["spruzzo"].visible = u > 0.11
		_nodi["spruzzo"].transform.origin = mezzo
		_metti("spruzzo", {"grande": 0.12 + 0.95 * fuori, "a_scaglioni": 1.9, "visto_il_gas": 2.2 * _tra(u, 0.11, 0.13) * (1.0 - _tra(u, 0.3, 0.5)),
			"caldo": 0.85, "colore_caldo": colore})
	else:
		_metti("gas", {"visto_il_gas": _tra(u, 0.82, 1.0), "grande": lerpf(0.72, 1.0, _tra(u, 0.82, 1.0))})
	_lampo_di_luce(1.7 * _colpo(u, 0.07, 0.115, 0.36), Color("#a9c2ff"), 4.2)


## Il nucleo gira sempre piu svelto e si schiaccia; poi il campo lo apre lungo l'asse: prima i due getti, dietro il gas.
func _magnetorotazionale(u: float) -> void:
	if u < 0.4:
		_disperdi("gas", u, 0.14)
		_misura("getti", 1.0 - _tra(u, 0.0, 0.1))
	else:
		_esplodi("gas", u, 0.5, 0.96, 0.82)
		var spinta := _scoppio(u, 0.46, 0.72)
		var largo := _tra(u, 0.46, 0.75)
		_allunga("getti", largo, spinta)
	_metti("getti", {"luce_in_piu": 0.7 * _tra(u, 0.46, 0.5) * (1.0 - _tra(u, 0.7, 0.98))})
	if u > 0.08 and u < 0.56:
		var svelta := pow(clampf((u - 0.08) / 0.42, 0.0, 1.0), 2.4)
		var quanto := 0.72 * _tra(u, 0.08, 0.2) * (1.0 - 0.45 * _tra(u, 0.3, 0.46)) * (1.0 - _tra(u, 0.5, 0.56))
		_nodi["azzurra"].visible = true
		_nodi["azzurra"].transform.basis = _asse_dei_getti()
		_allunga("azzurra", quanto * (1.0 + 0.35 * svelta), quanto * (1.0 - 0.3 * svelta))
		_ruota("azzurra", Vector3.BACK, TAU * 11.0 * svelta)
		# Le macchie sono ferme sulla stella: si vede quanto gira.
		_metti("azzurra", {"luce_in_piu": _tra(u, 0.3, 0.5), "ribolle": 0.9 * (1.0 - _tra(u, 0.4, 0.5)), "quando": 3.0})
	_lampo_di_luce(1.3 * _colpo(u, 0.42, 0.49, 0.78), Color("#d6c8ff"), 3.8)


## Due stelle girano sempre piu strette e increspano lo spazio; si scontrano, un attimo di silenzio, e il lampo parte.
func _lampo(u: float) -> void:
	var piano: Basis = (_fermi["disco"] as Transform3D).basis
	var via := 1.0 - _tra(u, 0.0, 0.1)
	var arrivo := clampf((u - 0.08) / 0.5, 0.0, 1.0)
	var angolo := TAU * 6.0 * (1.0 - pow(1.0 - arrivo, 0.625))
	var lontane := 0.62 * pow(1.0 - arrivo, 0.4)
	if u > 0.06 and u < 0.58:
		var dove := piano * Vector3(cos(angolo), sin(angolo), 0.0) * lontane
		_porta("gemella piccola", dove, _tra(u, 0.06, 0.14))
		_porta("compagna", -dove, _tra(u, 0.06, 0.14))
	if u > 0.08 and u < 0.78:
		_nodi["onda"].visible = true
		_nodi["onda"].transform.basis = piano
		# L'onda sale di tono con le due stelle; dopo lo scontro l'ultima si allontana e finisce.
		_metti("onda", {"onda": (0.5 + 1.0 * pow(arrivo, 3.0)) * _tra(u, 0.08, 0.2) * (1.0 - _tra(u, 0.6, 0.78)),
			"onda_passo": 2.0 * angolo + 34.0 * maxf(u - 0.58, 0.0), "onda_fitta": 8.0 + 9.0 * arrivo * arrivo})
	var scocca := _scoppio(u, 0.69, 0.8)
	var getti := via if u < 0.3 else scocca
	_allunga("getti", getti, getti)
	_metti("getti", {"luce_in_piu": 0.8 * _colpo(u, 0.68, 0.72, 0.98)})
	_disco("disco", _giro(u, 0.1, 0.2), 8.0, 0.2)
	var nasce := _tra(u, 0.6, 0.92)
	_metti("disco", {"grande": 1.0 + 0.5 * (1.0 - via) if u < 0.3 else maxf(nasce, 0.02), "visto_il_gas": via if u < 0.3 else _tra(u, 0.6, 0.72)})
	_misura("cuore", via if u < 0.3 else _tra(u, 0.57, 0.62))
	_metti("cuore", {"luce_in_piu": 0.8 * _tra(u, 0.57, 0.6) * (1.0 - _tra(u, 0.75, 1.0))})
	_lampo_di_luce(0.7 * _colpo(u, 0.55, 0.585, 0.66) + 1.7 * _colpo(u, 0.68, 0.715, 0.86), D.LUCE, 4.2)
