class_name MotiDelSistemaSolare
extends MotiDeiCorpi
## I moti dei corpi del Sistema Solare al tocco (R-COS-2441): il Sole, i pianeti, i pianeti nani e le lune. Quelli dei
## giganti con i loro anelli sono in fondo; le fasce, le comete e l'eliosfera sono in moti_dei_sistemi.gd.

const DURATE := {"sole": 6.0, "mercurio": 6.5, "venere": 6.5, "terra": 7.0, "marte": 6.5, "giove": 6.0, "saturno": 6.5, "urano": 7.5,
	"nettuno": 5.5, "theia": 7.0, "luna": 7.5, "cerere": 6.0, "plutone": 7.0, "haumea": 6.0, "makemake": 6.0, "eris": 7.5,
	"ganimede": 6.5, "titano": 6.5, "encelado": 6.0, "europa": 6.0, "io": 6.0, "tritone": 6.5, "anelli_di_saturno": 6.5,
	"anelli_di_urano": 6.5, "anelli_di_nettuno": 6.5, "anelli_di_giove": 6.5}
const PEZZI := {"sole": ["spruzzo"], "venere": ["velo", "velo di sotto"], "terra": ["luna"], "marte": ["polverone"],
	"giove": ["luna 0", "luna 1", "luna 2"], "saturno": ["grani", "luna 0", "luna 1", "luna 2", "luna 3", "luna 4", "luna 5", "luna 6"],
	"urano": ["stella"], "nettuno": ["venti", "venti di sotto", "venti di sopra"],
	"theia": ["terra", "detriti"], "luna": ["terra", "detriti"], "cerere": ["salamoia"], "plutone": ["luna 0"],
	"haumea": ["anello", "luna 0", "luna 1"], "makemake": ["luna 0"], "eris": ["stella", "aria"], "ganimede": ["aurora di sopra", "aurora di sotto"],
	"titano": ["foschia", "pioggia"], "io": ["fontana 0", "fontana 1", "fontana 2"], "tritone": ["geyser"],
	"anelli_di_saturno": ["grani", "pioggia"], "anelli_di_urano": ["grani", "luna 0", "luna 1"], "anelli_di_nettuno": ["grani"],
	"anelli_di_giove": ["polvere", "luna 0", "luna 1", "luna 2"]}
## Le tre lune di Giove in fila: mentre la piu lontana fa un giro, le altre ne fanno due e quattro.
const LUNE_DI_GIOVE := [["Io", 1.42, 4.0], ["Europa", 1.72, 2.0], ["Ganimede", 2.05, 1.0]]
## Le lune di Saturno: quanto sono lontane e quanti giri fanno.
const LUNE_DI_SATURNO := [[1.32, 4.0], [1.4, 3.0], [1.46, 3.0], [1.56, 2.0], [1.62, 2.0], [1.72, 1.0], [1.8, 1.0]]
## I vulcani di Io che eruttano: da che parte, e quando.
const FONTANE_DI_IO := [[Vector3(-0.72, 0.62, 0.3), 0.08], [Vector3(0.93, 0.28, 0.2), 0.32], [Vector3(-0.35, -0.9, 0.25), 0.54]]


func _durate() -> Dictionary:
	return DURATE


func _nomi_dei_pezzi() -> Array:
	return PEZZI.get(_disegno, [])


func _moti() -> Dictionary:
	return {"sole": _sole, "mercurio": _mercurio, "venere": _venere, "terra": _terra, "marte": _marte, "giove": _giove,
		"saturno": _saturno, "urano": _urano, "nettuno": _nettuno, "theia": _theia, "luna": _la_luna, "cerere": _cerere,
		"plutone": _plutone, "haumea": _haumea, "makemake": _makemake, "eris": _eris, "ganimede": _ganimede, "titano": _titano,
		"encelado": _encelado, "europa": _europa, "io": _io, "tritone": _tritone, "anelli_di_saturno": _anelli_di_saturno,
		"anelli_di_urano": _anelli_di_urano, "anelli_di_nettuno": _anelli_di_nettuno, "anelli_di_giove": _anelli_di_giove}


func _fai_il_pezzo(quale: String) -> Node3D:
	var c := ColoriDegliOggetti
	match quale:
		"spruzzo":
			return _un_arco_che_parte()
		"velo", "velo di sotto":
			return PezziDeiMoti.venti(_nodi["corpo"], RAGGIO * 1.004, 5.0 if quale == "velo" else -60.0, 65.0 if quale == "velo" else -5.0,
				c.VENERE.lightened(0.55), 24)
		"polverone":
			return PezziDeiMoti.nube(_nodi["corpo"], RAGGIO * 1.03, c.MARTE.lightened(0.45), c.POLVERE_BRUNA, 520, 5.0, 0.13, 1.0)
		"venti", "venti di sotto", "venti di sopra":
			var da: float = {"venti": -14.0, "venti di sotto": -62.0, "venti di sopra": 24.0}[quale]
			return PezziDeiMoti.venti(_nodi["corpo"], RAGGIO * 1.004, da, da + 32.0, c.POLVERE_ILLUMINATA, 14)
		"terra":
			return PezziDeiMoti.corpo(_gira, "Terra", 0.62)
		"detriti":
			return PezziDeiMoti.anello(Scultura.nodo(_gira, Vector3.ZERO, Vector3(-1.15, 0.1, 0.0)), 0.7, 1.35, c.LUCE_CALDA, c.LAVA, 700, 2.2, 0.05, 0.16)
		"salamoia":
			return _la_salamoia()
		"anello":
			return PezziDeiMoti.anello(_nel_piano_dell_equatore(), 1.52, 1.6, c.CHIOMA, c.CHIOMA, 380, 1.5, 0.006, 0.2)
		"aurora di sopra", "aurora di sotto":
			return _un_aurora(1.0 if quale == "aurora di sopra" else -1.0)
		"foschia":
			return PezziDeiMoti.nube(_nodi["corpo"], RAGGIO * 1.05, c.PELLI["titano"][-1].lightened(0.2), c.PELLI["titano"][0], 520, 5.0, 0.1, 1.0)
		"aria":
			return PezziDeiMoti.nube(_nodi["corpo"], RAGGIO * 1.16, c.KILONOVA_BLU, c.CHIOMA, 420, 5.0, 0.12, 1.0)
		"geyser":
			return PezziDeiMoti.scia(_nodi["corpo"], _strade_dei_geyser(), 0.012, 0.075, c.ROCCIA_SCURA.darkened(0.2), c.POLVERE_VIOLA, 260, 1.8, 0.2)
	return _un_altro_pezzo(quale)


## Gli altri pezzi: gli anelli e cio che ne cade, la stella lontana, le eruzioni, le lune.
func _un_altro_pezzo(quale: String) -> Node3D:
	var c := ColoriDegliOggetti
	match quale:
		"stella":
			return PezziDeiMoti.palla(_gira, 0.17, c.STELLA[4], 0.6)
		"grani":
			var tra_i_raggi: Array = {"saturno": [0.66, 1.18], "anelli_di_saturno": [0.66, 1.18], "anelli_di_urano": [1.13, 1.21],
				"anelli_di_nettuno": [0.8, 1.2]}[_disegno]
			return PezziDeiMoti.anello(_nodi["anelli"], tra_i_raggi[0], tra_i_raggi[1], c.POLVERE_ILLUMINATA, c.ANELLI[_forma["attorno_a"]].lightened(0.35),
				1100 if _forma["attorno_a"] == "Saturno" else 420, 1.0, 0.008, 0.0)
		"polvere":
			return PezziDeiMoti.anello(_nodi["anelli"], 0.45, 1.18, c.LUCE_CALDA, c.ANELLI["Giove"].lightened(0.3), 700, 1.5, 0.02, 0.1)
	if quale == "pioggia" and _disegno == "titano":
		return PezziDeiMoti.nube(_gira, RAGGIO * 1.2, c.LUCE_CALDA, c.STELLE_ARANCIO, 520, 1.5, 0.12)
	if quale == "pioggia":
		return PezziDeiMoti.anello(_nodi["anelli"], 0.56, 0.72, c.POLVERE_ILLUMINATA, c.COMETE_DI_OORT, 420, 1.2, 0.01, 0.12)
	if quale.begins_with("fontana"):
		return PezziDeiMoti.nube(_gira, 0.24, c.LUCE_CALDA, c.STELLE_ARANCIO, 220, 2.0, 0.17)
	return _una_luna(int(quale.get_slice(" ", 1)))


## Un nodo che gira le sue cose nel piano dell'equatore del corpo.
func _nel_piano_dell_equatore() -> Node3D:
	var n := Scultura.nodo(_gira)
	n.transform.basis = _equatore()
	return n


func _una_luna(k: int) -> Node3D:
	match _disegno:
		"terra":
			return PezziDeiMoti.corpo(_gira, "Luna", 0.29)
		"giove":
			return PezziDeiMoti.corpo(_gira, LUNE_DI_GIOVE[k][0], [0.085, 0.075, 0.12][k])
		"plutone":
			return PezziDeiMoti.palla(_gira, 0.53, ColoriDegliOggetti.PELLI["cerere"][-1].lightened(0.1), 0.1, 0.04)
		"haumea", "makemake":
			return PezziDeiMoti.palla(_gira, [0.13, 0.09][k] if _disegno == "haumea" else 0.12,
				ColoriDegliOggetti.CHIOMA if _disegno == "haumea" else ColoriDegliOggetti.ROCCIA_SCURA, 0.15, 0.3)
	return PezziDeiMoti.palla(_nodi["anelli"], 0.028 if _disegno != "saturno" else 0.02 + 0.007 * (k % 4), ColoriDegliOggetti.CHIOMA, 0.25, 0.5)


## Un arco di gas che si stacca dal bordo del Sole e parte.
func _un_arco_che_parte() -> Node3D:
	var s := Scultura.new(88)
	var ciuffi := []
	for _i in 460:
		var a := 0.7 + 0.62 * (s.a_caso() - 0.5)
		var q := 0.93 + 0.34 * sqrt(maxf(1.0 - pow((a - 0.7) / 0.31, 2.0), 0.0)) + 0.035 * s.raccolto()
		ciuffi.append([Vector3(cos(a), sin(a), 0.1 * s.raccolto()) * q, 2.4, Scultura.tra(ColoriDegliOggetti.LUCE_CALDA, ColoriDegliOggetti.LAVA, s.a_caso()), a])
	return s.gas(_gira, ciuffi, 20, 3, 1.8, 2.0, 0.17)


## Il getto di salamoia sopra le macchie di sale di Cerere, la sola zona della sua forma.
func _la_salamoia() -> Node3D:
	var s := Scultura.new(61)
	var sale := ImmaginiDeiCorpi.posto_della_zona(_forma["zone"][0])
	var ciuffi := []
	for _i in 300:
		var t := pow(s.a_caso(), 0.7)
		ciuffi.append([(sale + s.direzione() * 0.15 * t) * RAGGIO * (0.96 + 0.36 * t), 1.6, Scultura.tra(ColoriDegliOggetti.POLVERE_ILLUMINATA,
			ColoriDegliOggetti.KILONOVA_BLU, t), null])
	return s.gas(_nodi["corpo"], ciuffi, 16, 3, 1.6, 1.4, 0.13)


## La fascia di aurora attorno a un polo del campo magnetico di Ganimede: una corona di veli che si alza dalla pelle.
func _un_aurora(verso: float) -> Node3D:
	var s := Scultura.new(33)
	var ciuffi := []
	for _i in 520:
		var a := s.a_caso() * TAU
		var su := s.a_caso()
		var lat := deg_to_rad(56.0 + 5.0 * s.raccolto())
		ciuffi.append([Vector3(cos(lat) * cos(a), sin(lat) * verso, cos(lat) * sin(a)) * RAGGIO * (1.01 + 0.16 * su), 2.0,
			Scultura.tra(ColoriDegliOggetti.GAS_DEI_FILI, ColoriDegliOggetti.RAGGI_X, su), PI / 2.0])
	return s.gas(_nodi["corpo"], ciuffi, 14, 3, 1.5, 2.6, 0.16)


static func _strade_dei_geyser() -> Array:
	return [PackedVector3Array([Vector3(-0.3, -0.42, 0.94), Vector3(-0.3, -0.12, 1.12), Vector3(-0.24, 0.06, 1.16), Vector3(0.1, 0.12, 1.16), Vector3(0.56, 0.13, 1.06)]),
		PackedVector3Array([Vector3(0.22, -0.62, 0.86), Vector3(0.22, -0.36, 1.06), Vector3(0.28, -0.22, 1.12), Vector3(0.56, -0.17, 1.06), Vector3(0.9, -0.16, 0.86)])]


# ---------- il Sole e i pianeti ----------

## Il gas ribolle, gli archi salgono e ricadono, e uno si stacca.
func _sole(u: float) -> void:
	_metti("corpo", {"ribolle": 0.55 * _acceso(u), "quando": 7.0 * u})
	_ruota("corpo", Vector3.UP, TAU * _giro(u))
	_alone(0.6 * _acceso(u), ColoriDegliOggetti.SOLE)
	for k in 4:
		_sale_un_arco(k, 1.0 + 0.13 * _acceso(u) * sin(TAU * (2.0 * u + 0.27 * k)))
	if u > 0.34 and u < 0.8:
		_sale_un_arco(0, 1.0 + 0.5 * _colpo(u, 0.34, 0.44, 0.7))
		_nodi["spruzzo"].visible = true
		_metti("spruzzo", {"grande": 1.0 + 0.75 * _scoppio(u, 0.4, 0.8), "a_scaglioni": 0.4, "caldo": 1.0 - _tra(u, 0.36, 0.55),
			"colore_caldo": _luce(ColoriDegliOggetti.LUCE_CALDA), "visto_il_gas": 1.3 * _tra(u, 0.35, 0.42) * (1.0 - _tra(u, 0.5, 0.8))})


## Un arco piu alto, con i piedi fermi sulla superficie.
func _sale_un_arco(k: int, quanto: float) -> void:
	var parte := "arco %d" % k
	var in_fuori: Vector3 = _nodi[parte].mesh.get_aabb().get_center().normalized()
	_misura_da(parte, quanto, in_fuori * ImmaginiDeiCorpi.PIEDI_DEGLI_ARCHI)


## Di giorno la roccia arroventa, di notte gela: niente aria che tenga il calore.
func _mercurio(u: float) -> void:
	_gira_di(_giro(u))
	_al_sole("corpo", 0.95 * _acceso(u, 0.16))
	_metti("corpo", {"giorno": 0.62 * _acceso(u, 0.16), "colore_del_giorno": _luce(ColoriDegliOggetti.LAVA),
		"colore_della_notte": _luce(ColoriDegliOggetti.STRATO_DI_IDROGENO.darkened(0.55))})


## Gira al contrario, e piano; le nubi gli corrono sopra, nello stesso verso ma molto piu in fretta.
func _venere(u: float) -> void:
	_gira_di(-_giro(u))
	for velo in ["velo", "velo di sotto"]:
		_nodi[velo].visible = true
		_gira_di(-2.0 * _giro(u), velo)
		_metti(velo, {"visto_il_gas": 1.1 * _acceso(u, 0.14)})
	_metti("corpo", {"luce_in_piu": 0.14 * _acceso(u) * (0.5 + 0.5 * sin(TAU * 2.0 * u))})


## Il giorno e la notte, le nuvole che vanno per conto loro, e la Luna che passa mostrando sempre la stessa faccia.
func _terra(u: float) -> void:
	var lontano := _acceso(u, 0.16)
	_lontano(1.0 - 0.42 * lontano)
	_gira_di(3.0 * _giro(u))
	_gira_di(-_giro(u), "nuvole")
	_al_sole("corpo", 0.93 * lontano)
	var a := TAU * (_giro(u) + 0.36)
	var piano := Basis(Vector3.BACK, 0.12) * Basis(Vector3.RIGHT, 0.24)
	_porta("luna", piano * (Vector3(cos(a), 0.0, -sin(a)) * 1.78), _tra(u, 0.02, 0.14) * (1.0 - _tra(u, 0.86, 0.98)), piano * Basis(Vector3.UP, a))
	_al_sole("luna", 0.93 * lontano)


## Una tempesta di polvere nasce da una parte, avvolge tutto il pianeta e poi si posa.
func _marte(u: float) -> void:
	_gira_di(2.0 * _giro(u))
	var tempesta := _tra(u, 0.1, 0.5) * (1.0 - _tra(u, 0.62, 0.94))
	_era("corpo", ColoriDegliOggetti.POLVERE_BRUNA, 0.95 * tempesta, 0.18, Vector3(0.4, -0.8, 0.45), ColoriDegliOggetti.MARTE.lightened(0.4))
	_nodi["polverone"].visible = true
	_gira_di(_giro(u), "polverone")
	_metti("polverone", {"visto_il_gas": 1.3 * tempesta, "dondola": 0.03 * _acceso(u) * sin(TAU * 3.0 * u)})


## Il giorno piu corto di tutti, con le sue lune: mentre la piu lontana fa un giro, la piu vicina ne fa quattro.
func _giove(u: float) -> void:
	var lontano := _acceso(u, 0.16)
	_lontano(1.0 - 0.44 * lontano)
	_gira_di(4.0 * _giro(u))
	for k in 3:
		_luna("luna %d" % k, LUNE_DI_GIOVE[k][1], LUNE_DI_GIOVE[k][2] * _giro(u) + 0.55 + 0.13 * k, lontano)


## Rotola attorno al Sole coricato su un fianco: prima un polo in piena luce, poi l'altro.
func _urano(u: float) -> void:
	var dentro := _acceso(u, 0.18)
	var giro := _giro(u, 0.2, 0.2)
	var coricato := Basis(Vector3.BACK, PI / 2.0 + 0.14)
	_nodi["corpo"].transform.basis = _fermi["corpo"].basis.slerp(coricato, dentro)
	_gira_di(6.0 * giro)
	var dove := _in_orbita(giro, dentro, 0.92, 0.0, 0.3)
	_al_sole("corpo", 0.96 * dentro, -dove)
	_porta("stella", Vector3.ZERO, dentro * _tra(dentro, 0.4, 1.0))
	_lampo_di_luce(0.75 * _tra(dentro, 0.4, 1.0), ColoriDegliOggetti.STELLA[4], 1.1, Vector3(0.0, 0.0, -0.05), -1)


## I venti piu forti di tutti: strisce di nubi che corrono piu in fretta del pianeta.
func _nettuno(u: float) -> void:
	_gira_di(_giro(u))
	for quale in [["venti", -3.0], ["venti di sotto", 2.0], ["venti di sopra", 2.0]]:
		_nodi[quale[0]].visible = true
		_gira_di(quale[1] * _giro(u, 0.12, 0.2), quale[0])
		_metti(quale[0], {"visto_il_gas": 1.4 * _acceso(u, 0.12)})


## Theia e la Terra: lo scontro che ha fatto nascere la Luna.
func _theia(u: float) -> void:
	var lontano := _tra(u, 0.02, 0.16)
	var torna := _tra(u, 0.8, 0.98)
	var cade := clampf((u - 0.14) / 0.24, 0.0, 1.0)
	var qui := Vector3(0.3, -0.18, 0.0)
	_gira_di(_giro(u))
	if u < 0.385:
		_sposta("corpo", Vector3(-0.72, 0.62, 0.35).lerp(qui + Vector3(-0.36, 0.32, 0.2), cade * cade) * lontano)
		_misura("corpo", lerpf(1.0, 0.27, lontano))
	else:
		_misura("corpo", torna)
	_porta("terra", qui.lerp(Vector3(2.6, -1.4, -1.0), _tra(u, 0.68, 0.94)), _tra(u, 0.06, 0.18) * (1.0 - _tra(u, 0.84, 0.93)), Basis(Vector3.UP, TAU * 2.0 * u))
	_era("terra", FUSO, _scoppio(u, 0.38, 0.46), 0.65, Vector3.ZERO, ColoriDegliOggetti.LUCE_CALDA)
	_lampo_di_luce(1.6 * _colpo(u, 0.36, 0.392, 0.6), ColoriDegliOggetti.LUCE_DI_UN_LAMPO, 3.0, qui + Vector3(-0.25, 0.22, 0.9))
	if u > 0.385 and u < 0.9:
		_nodi["detriti"].visible = true
		_nodi["detriti"].position = qui.lerp(Vector3(2.6, -1.4, -1.0), _tra(u, 0.68, 0.94))
		_disco("detriti", _tra(u, 0.38, 1.0), 3.0, 0.7)
		_metti("detriti", {"grande": 0.25 + 0.75 * _scoppio(u, 0.385, 0.6), "a_scaglioni": 0.8, "visto_il_gas": 1.3 * (1.0 - _tra(u, 0.66, 0.86)),
			"caldo": 0.7 * (1.0 - _tra(u, 0.4, 0.6)), "colore_caldo": _luce(ColoriDegliOggetti.LUCE_CALDA)})


## Dai detriti dello scontro, attorno alla Terra ancora fusa, si raccoglie la Luna: rovente, e poi fredda.
func _la_luna(u: float) -> void:
	var via := _tra(u, 0.02, 0.13)
	var a := TAU * (1.5 * _tra(u, 0.1, 0.9) - 0.32)
	var piano := Basis(Vector3.UP, 0.1) * Basis(Vector3.RIGHT, -1.15)
	var orbita := piano * Vector3(cos(a), sin(a), 0.0) * 1.0
	var vicino := _tra(u, 0.66, 0.92)
	var fuori := Vector3(-2.4, -1.5, -1.5)
	_gira_di(_giro(u))
	_sposta("corpo", orbita * via * (1.0 - vicino))
	_misura("corpo", 1.0 - via if u < 0.13 else lerpf(0.2 * _tra(u, 0.24, 0.56), 1.0, vicino))
	_era("corpo", FUSO, via * (1.0 - _tra(u, 0.56, 0.9)), 0.6, Vector3.ZERO, ColoriDegliOggetti.CALORE_DEL_GIOVE_CALDO)
	_porta("terra", fuori * vicino, 0.72 * _tra(u, 0.05, 0.16) * (1.0 - _tra(u, 0.88, 0.94)), Basis(Vector3.UP, TAU * 3.0 * u))
	_era("terra", FUSO, 1.0 - _tra(u, 0.3, 0.75), 0.6)
	_nodi["detriti"].visible = u < 0.8
	_nodi["detriti"].position = fuori * vicino
	_disco("detriti", _nel_mezzo(u), 5.0, 0.7)
	_metti("detriti", {"visto_il_gas": 1.3 * _tra(u, 0.06, 0.16) * (1.0 - _tra(u, 0.3, 0.6)), "caldo": 0.5 * (1.0 - _tra(u, 0.15, 0.5)),
		"colore_caldo": _luce(ColoriDegliOggetti.LUCE_CALDA)})


# ---------- i pianeti nani ----------

## Dal fondo del cratere la salamoia risale, e i sali brillano.
func _cerere(u: float) -> void:
	_ruota("corpo", Vector3.UP, 0.5 * sin(TAU * u))
	var esce := _acceso(u, 0.2)
	_metti("corpo", {"accesa": 0.75 * esce * (0.65 + 0.35 * sin(TAU * 3.0 * u)), "tinta_accesa": _luce(ColoriDegliOggetti.PELLI_DELLE_ZONE["sale"][0]),
		"notte": 0.45 * esce, "sole": DAL_SOLE})
	_nodi["salamoia"].visible = true
	_soffia("salamoia", u, RAGGIO * 0.96, RAGGIO * 1.4, 2.0)
	_metti("salamoia", {"visto_il_gas": 1.3 * esce, "scorre": 1.0})


## Plutone e la sua luna piu grande si girano attorno a un punto in mezzo a loro, e si guardano sempre con la stessa faccia.
func _plutone(u: float) -> void:
	var insieme := _acceso(u, 0.18)
	_lontano(1.0 - 0.52 * insieme)
	var a := TAU * 2.0 * _giro(u, 0.15, 0.25) + 0.5
	var piano := Basis(Vector3.BACK, -0.2) * Basis(Vector3.RIGHT, 0.42)
	var verso := piano * Vector3(cos(a), 0.0, -sin(a))
	_sposta("corpo", -verso * 0.24 * insieme)
	_gira_di(2.0 * _giro(u, 0.15, 0.25))
	_porta("luna 0", verso * 1.72, _tra(u, 0.02, 0.16) * (1.0 - _tra(u, 0.84, 0.98)), piano * Basis(Vector3.UP, a))


## Gira cosi in fretta da allungarsi, con il suo anello e le sue due lune.
func _haumea(u: float) -> void:
	var insieme := _acceso(u, 0.14)
	_lontano(1.0 - 0.4 * insieme)
	_gira_di(7.0 * _giro(u, 0.15, 0.25))
	_nodi["anello"].visible = true
	_disco("anello", _nel_mezzo(u), 3.0, 1.52)
	_metti("anello", {"visto_il_gas": 1.3 * insieme})
	_luna("luna 0", 2.02, _giro(u) + 0.4, insieme)
	_luna("luna 1", 1.78, 2.0 * _giro(u) + 0.9, insieme)


## Una luna piccola e scurissima gli gira attorno, quasi invisibile accanto a lui.
func _makemake(u: float) -> void:
	var insieme := _acceso(u, 0.14)
	_lontano(1.0 - 0.36 * insieme)
	_gira_di(2.0 * _giro(u))
	_metti("corpo", {"luce_in_piu": 0.12 * insieme})
	_nodi["luna 0"].visible = true
	var a := TAU * (_giro(u) + 0.1)
	_porta("luna 0", Basis(Vector3.BACK, 0.35) * Vector3(cos(a) * 1.72, sin(a) * 0.42, -sin(a) * 1.66), insieme)


## Un anno lunghissimo su un'orbita allungata: vicino al Sole forse ha un velo d'aria, lontano l'aria gela e cade come neve.
func _eris(u: float) -> void:
	var dentro := _acceso(u, 0.18)
	var giro := _giro(u, 0.2, 0.2)
	_gira_di(5.0 * giro)
	var dove := _in_orbita(giro, dentro, 0.7, 0.43, 0.2)
	var vicino := clampf((1.02 - dove.length()) / 0.6, 0.0, 1.0) * dentro
	_al_sole("corpo", 0.9 * dentro, -dove)
	_era("corpo", ColoriDegliOggetti.PELLI["makemake"][0], 0.7 * vicino, 0.12, Vector3.ZERO, ColoriDegliOggetti.POLVERE_ILLUMINATA)
	_nodi["aria"].visible = true
	_metti("aria", {"visto_il_gas": 1.2 * vicino})
	_porta("stella", Vector3.ZERO, dentro * _tra(dentro, 0.4, 1.0) * 0.6)
	_lampo_di_luce(0.6 * _tra(dentro, 0.4, 1.0), ColoriDegliOggetti.STELLA[4], 0.7, Vector3(0.0, 0.0, -0.05), -1)


# ---------- le lune ----------

## L'unica luna con un campo magnetico suo: le aurore si accendono attorno ai poli e dondolano con il campo di Giove.
func _ganimede(u: float) -> void:
	_gira_di(_giro(u))
	var acceso := _acceso(u, 0.18)
	_al_sole("corpo", 0.85 * acceso, Vector3(-0.8, 0.3, 0.1))
	for verso in [1.0, -1.0]:
		var quale := "aurora di sopra" if verso > 0.0 else "aurora di sotto"
		_nodi[quale].visible = true
		_nodi[quale].transform.basis = _nodi["corpo"].transform.basis.inverse() * Basis(Vector3.BACK, 0.16 * sin(TAU * 2.0 * u)) * _fermi["corpo"].basis \
			* Basis(Vector3.UP, TAU * u)
		_metti(quale, {"visto_il_gas": 1.6 * acceso * (0.75 + 0.25 * sin(TAU * 5.0 * u + verso)), "scintille": 0.8, "quando_scintilla": 2.0 * u,
			"colore_caldo": _luce(ColoriDegliOggetti.POLVERE_ILLUMINATA)})


## Sotto la foschia arancione piove metano, e la pioggia riempie i laghi.
func _titano(u: float) -> void:
	_gira_di(_giro(u))
	_nodi["foschia"].visible = true
	_gira_di(_giro(u), "foschia")
	_metti("foschia", {"visto_il_gas": 1.2 * _acceso(u, 0.16)})
	_nodi["pioggia"].visible = true
	_soffia("pioggia", u, RAGGIO * 0.96, RAGGIO * 1.22, -4.0)
	_metti("pioggia", {"visto_il_gas": 1.2 * _tra(u, 0.12, 0.3) * (1.0 - _tra(u, 0.74, 0.92)), "scorre": 1.0})


## I getti escono dalle fratture del polo sud e si perdono nello spazio.
func _encelado(u: float) -> void:
	_soffia("getti", u, 0.56, 1.24, 1.0, Vector3(0.0, 0.0, 0.25))
	_metti("getti", {"visto_il_gas": 1.0 + 0.5 * _acceso(u) * (0.5 + 0.5 * sin(TAU * 3.0 * u - 1.6))})
	_metti("corpo", {"accesa": 0.4 * _acceso(u) * (0.5 + 0.5 * sin(TAU * 3.0 * u - 1.6)), "tinta_accesa": _luce(_forma["crepa"])})
	_ruota("corpo", Vector3.UP, 0.22 * sin(TAU * u))


## Le maree di Giove la stirano e la rilasciano: a ogni stretta le crepe si scaldano.
func _europa(u: float) -> void:
	var stretta := _maree(u, 3.0, 0.07)
	_metti("corpo", {"accesa": 1.1 * stretta, "tinta_accesa": _luce(_forma["crepa"])})


## Stirata dalle maree di Giove, si scioglie dentro: le fontane di lava arrivano nello spazio.
func _io(u: float) -> void:
	_maree(u, 3.0, 0.06)
	var macchie := PackedVector4Array()
	for k in 6:
		if k >= FONTANE_DI_IO.size():
			macchie.append(Vector4(0.0, 1.0, 0.0, 0.0))
			continue
		var verso: Vector3 = (FONTANE_DI_IO[k][0] as Vector3).normalized()
		var t := clampf((u - float(FONTANE_DI_IO[k][1])) / 0.4, 0.0, 1.0)
		var qui: Vector3 = verso * _nodi["corpo"].transform.basis.orthonormalized()
		macchie.append(Vector4(qui.x, qui.y, qui.z, _tra(t, 0.0, 0.12) * (1.0 - _tra(t, 0.7, 1.0))))
		var nome := "fontana %d" % k
		if t > 0.0 and t < 1.0:
			_porta(nome, verso * RAGGIO * 0.98)
			_metti(nome, {"grande": 0.2 + 1.25 * _scoppio(t, 0.0, 0.7), "a_scaglioni": 0.7, "caldo": 0.8 * (1.0 - _tra(t, 0.1, 0.6)),
				"colore_caldo": _luce(FUSO), "visto_il_gas": 1.5 * _tra(t, 0.0, 0.08) * (1.0 - _tra(t, 0.45, 1.0))})
	_metti("corpo", {"colpi": macchie, "largo": 0.11, "colore_dei_colpi": _luce(FUSO), "notte": 0.5 * _acceso(u, 0.14), "sole": DAL_SOLE})


## Le maree: il corpo si allunga verso il pianeta e torna tondo, mentre gira. Restituisce quanto e stirato, da 0 a 1.
func _maree(u: float, volte: float, quanto: float) -> float:
	_gira_di(_giro(u))
	var stretta := _acceso(u) * (0.5 - 0.5 * cos(TAU * volte * u))
	var lunga := Vector3(1.0 + quanto * stretta, 1.0 - 0.5 * quanto * stretta, 1.0 - 0.5 * quanto * stretta)
	_nodi["corpo"].transform.basis = Basis.from_scale(lunga) * _nodi["corpo"].transform.basis
	return stretta


## Gira al contrario delle altre lune grandi, e i suoi geyser salgono dritti finche il vento li piega.
func _tritone(u: float) -> void:
	_gira_di(-_giro(u, 0.3, 0.45))
	_nodi["geyser"].visible = true
	_scorri("geyser", _strade_dei_geyser(), u, 3.0)
	_metti("geyser", {"visto_il_gas": 1.7 * _acceso(u, 0.18), "scorre": 1.0})


# ---------- i giganti con gli anelli ----------

## Il giro dei granelli: quelli vicini al pianeta corrono, quelli lontani vanno piano.
func _corrono(parte: String, u: float, giri: float, dentro: float, visti: float) -> void:
	_nodi[parte].visible = true
	_disco(parte, _nel_mezzo(u), giri, dentro)
	_metti(parte, {"visto_il_gas": visti * _acceso(u, 0.14)})


## Una luna nel piano degli anelli.
func _luna_degli_anelli(k: int, raggio: float, angolo: float, quanto: float) -> void:
	_porta("luna %d" % k, Vector3(cos(angolo * TAU), sin(angolo * TAU), 0.0) * raggio, quanto)


## Il gigante leggero gira in fretta, e attorno agli anelli gli corrono le lune.
func _saturno(u: float) -> void:
	var insieme := _acceso(u, 0.16)
	_lontano(1.0 - 0.3 * insieme)
	_gira_di(4.0 * _giro(u), "pelle")
	_corrono("grani", u, 4.0, 0.66, 1.0)
	for k in LUNE_DI_SATURNO.size():
		_luna_degli_anelli(k, LUNE_DI_SATURNO[k][0], LUNE_DI_SATURNO[k][1] * _giro(u) + 0.37 * k, insieme)


## Da vicino gli anelli sono pezzi di ghiaccio che corrono, ognuno per conto suo; e i piu vicini piovono sul pianeta.
func _anelli_di_saturno(u: float) -> void:
	_gira_di(2.0 * _giro(u), "pelle")
	_corrono("grani", u, 7.0, 0.66, 1.9)
	_nodi["pioggia"].visible = true
	_metti("pioggia", {"cade": _tra(u, 0.12, 0.85), "raggio_dentro": 0.5, "visto_il_gas": 1.7 * _acceso(u, 0.14)})


## Due lune pastore, una dentro e una fuori, tengono stretto l'anello piu largo.
func _anelli_di_urano(u: float) -> void:
	_gira_di(2.0 * _giro(u), "pelle")
	_corrono("grani", u, 2.0, 1.13, 1.7)
	_luna_degli_anelli(0, 1.12, 3.0 * _giro(u) + 0.62, 1.2 * _acceso(u))
	_luna_degli_anelli(1, 1.27, 2.0 * _giro(u) + 0.7, 1.35 * _acceso(u))


## Gli archi di polvere corrono lungo l'anello piu lontano, senza mai spargersi.
func _anelli_di_nettuno(u: float) -> void:
	_gira_di(2.0 * _giro(u), "pelle")
	_ruota("archi", Vector3.BACK, TAU * 2.0 * _giro(u))
	_metti("archi", {"luce_in_piu": 0.4 * _acceso(u)})
	_corrono("grani", u, 3.0, 0.8, 1.1)


## I sassi colpiscono le piccole lune interne, e la polvere che si alza rifa gli anelli.
func _anelli_di_giove(u: float) -> void:
	_gira_di(4.0 * _giro(u), "pelle")
	_metti("anelli", {"visto_il_gas": 1.0 - 0.7 * _tra(u, 0.0, 0.12) * (1.0 - _tra(u, 0.5, 0.9))})
	_corrono("polvere", u, 4.0, 0.62, 1.0)
	_metti("polvere", {"scintille": 1.0, "quando_scintilla": 2.0 * u, "colore_caldo": _luce(ColoriDegliOggetti.LUCE_CALDA),
		"visto_il_gas": 1.6 * _tra(u, 0.12, 0.6) * (1.0 - _tra(u, 0.72, 0.95))})
	for k in 3:
		_luna_degli_anelli(k, [0.7, 0.98, 1.17][k], [4.0, 3.0, 2.0][k] * _giro(u) + 0.2 + 0.31 * k, 1.2 * _acceso(u))
		var quando := 0.18 + 0.17 * k
		if u > quando and u < quando + 0.1:
			var qui: Vector3 = (_nodi["corpo"].transform * _nodi["anelli"].transform * _nodi["luna %d" % k].transform).origin
			_lampo_di_luce(1.2 * _colpo(u, quando, quando + 0.015, quando + 0.1), ColoriDegliOggetti.LUCE_DI_UN_LAMPO, 0.7, qui + Vector3(0.0, 0.0, 0.1))
