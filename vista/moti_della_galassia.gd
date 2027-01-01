class_name MotiDellaGalassia
extends MotiDelleVoci
## I moti delle voci dell'album Galassia al tocco (R-COS-2441), uno per disegno di immagini_delle_galassie.gd.

const C := preload("res://vista/colori_degli_oggetti.gd")
const DURATE := {"disco_spesso": 7.5, "disco_sottile": 7.0, "barra": 7.0, "bracci_a_spirale": 7.5, "popolazione_iii": 7.0,
	"popolazione_ii": 7.0, "popolazione_i": 7.0, "prime_galassie": 7.0, "ammasso_globulare": 7.0, "ammasso_aperto": 7.5,
	"alone_stellare": 7.0, "nana_satellite": 7.0, "nube_molecolare": 7.5, "alone_oscuro": 7.0, "bolle_di_fermi": 6.5,
	"buco_nero_centrale": 7.5, "nana_in_arrivo": 7.5, "fusione": 7.5}
const PEZZI := {"disco_spesso": ["nana"], "bracci_a_spirale": ["passanti"], "popolazione_iii": ["scoppio 0", "scoppio 1", "scoppio 2", "scoppio 3"],
	"prime_galassie": ["grumo 0", "grumo 1", "grumo 2", "grumo 3", "grumo 4", "grumo 5", "grumo 6", "grumo 7"],
	"nana_satellite": ["grande"], "fusione": ["nana in arrivo"]}
## Le curve della figura (immagini_delle_galassie.gd): le due correnti dell'alone di stelle, e la scia della nana in arrivo.
const CORRENTI := ImmaginiDelleGalassie.CORRENTI
const SCIA_DELLA_NANA := ImmaginiDelleGalassie.SCIA_DELLA_NANA
## La strada della nana inghiottita: gira attorno alla Galassia, sempre piu stretta, e ci finisce dentro.
const CADUTA_DELLA_NANA: PackedVector3Array = [Vector3(1.35, 0.9, 0.3), Vector3(0.1, 1.2, 0.5), Vector3(-1.0, 0.35, 0.5), Vector3(-0.5, -0.7, 0.45),
	Vector3(0.5, -0.35, 0.35), Vector3(0.42, 0.36, 0.3)]


func _durate() -> Dictionary:
	return DURATE


func _nomi_dei_pezzi() -> Array:
	return PEZZI.get(_disegno, [])


func _moti() -> Dictionary:
	return {"disco_spesso": _disco_spesso, "disco_sottile": _disco_sottile, "barra": _barra, "bracci_a_spirale": _bracci_a_spirale,
		"popolazione_iii": _popolazione_iii, "popolazione_ii": _popolazione_ii, "popolazione_i": _popolazione_i,
		"prime_galassie": _prime_galassie, "ammasso_globulare": _ammasso_globulare, "ammasso_aperto": _ammasso_aperto,
		"alone_stellare": _alone_stellare, "nana_satellite": _nana_satellite, "nube_molecolare": _nube_molecolare,
		"alone_oscuro": _alone_oscuro, "bolle_di_fermi": _bolle_di_fermi, "buco_nero_centrale": _buco_nero_centrale,
		"nana_in_arrivo": _nana_in_arrivo, "fusione": _fusione}


func _fai_il_pezzo(quale: String) -> Node3D:
	match quale:
		"nana", "nana in arrivo":
			return PezziDeiMoti.nube(_gira, 0.2, C.STELLE_DELLA_NANA_IN_ARRIVO, C.STELLE_ARANCIO, 220, 2.0, 0.2)
		"passanti":
			return PezziDeiMoti.anello(_nodi["piano"], 0.22, 1.12, C.BIANCO_DELLA_GALASSIA, C.STELLE_GIOVANI, 520, 1.3, 0.01, 0.12)
		"grande":
			return PezziDeiMoti.galassia(_gira, 1.0, Vector3(-1.2, 0.2, 0.25))
	if quale.begins_with("scoppio"):
		return PezziDeiMoti.nube(_gira, 0.62, C.LUCE_CALDA, C.STELLA_CALDISSIMA, 420, 2.4, 0.16)
	return PezziDeiMoti.nube(_gira, 0.09, C.POLVERE_ILLUMINATA, C.STELLE_GIOVANI, 90, 1.8, 0.2)


## La galassia che gira tutta insieme, attorno all'asse del suo disco.
func _gira_il_disco(quanto: float, parte := "piano") -> void:
	_ruota(parte, Vector3.BACK, TAU * quanto)


## Un disco sottile e tranquillo; una galassia nana gli piomba addosso, lo scuote, e il disco resta gonfio.
func _disco_spesso(u: float) -> void:
	var sottile := _tra(u, 0.0, 0.14) * (1.0 - _scoppio(u, 0.44, 0.7))
	_disco("vecchie", _nel_mezzo(u), 3.0, 0.2)
	_disco("disco", _nel_mezzo(u), 3.0, 0.2)
	var scossa := exp(-maxf(u - 0.44, 0.0) * 9.0) * sin(maxf(u - 0.44, 0.0) * 60.0)
	_metti("vecchie", {"alto": lerpf(1.0, 0.1, sottile) + 0.5 * scossa, "scintille": 0.9 * _colpo(u, 0.42, 0.52, 0.9), "quando_scintilla": 3.0 * u,
		"colore_caldo": _luce(C.STELLE_GIOVANI)})
	var t := clampf((u - 0.12) / 0.32, 0.0, 1.0)
	if u > 0.1 and u < 0.62:
		_porta("nana", Vector3(0.95, 1.15, 0.2).lerp(Vector3(0.12, 0.0, 0.1), t * t))
		_metti("nana", {"visto_il_gas": 1.4 * _tra(u, 0.1, 0.2) * (1.0 - _tra(u, 0.44, 0.6)), "grande": 1.0 + 1.3 * _scoppio(u, 0.44, 0.62)})
	_lampo_di_luce(0.6 * _colpo(u, 0.42, 0.45, 0.6), C.LUCE_CALDA, 1.4, Vector3(0.12, 0.0, 0.3))


## Una palla di gas in disordine che girando si schiaccia in un disco; poi il disco accende le sue stelle.
func _disco_sottile(u: float) -> void:
	var palla := _tra(u, 0.02, 0.15) * (1.0 - _tra(u, 0.2, 0.62))
	_metti("disco", {"palla": palla, "raggio_della_palla": 1.1})
	for parte in ["disco", "bracci"]:
		_disco(parte, _nel_mezzo(u), 1.0, 1.2)
	_metti("bracci", {"visto_il_gas": 1.0 - _tra(u, 0.0, 0.12) * (1.0 - _tra(u, 0.55, 0.86)), "scintille": 0.9 * _colpo(u, 0.5, 0.7, 0.96),
		"quando_scintilla": 3.0 * u, "colore_caldo": _luce(C.POLVERE_ILLUMINATA)})


## La barra gira intera, come un corpo solo, e i bracci le vanno dietro.
func _barra(u: float) -> void:
	_gira_il_disco(-_giro(u, 0.15, 0.3))
	_metti("barra", {"scintille": 0.35 * _acceso(u), "quando_scintilla": 2.0 * u, "colore_caldo": _luce(C.LUCE_CALDA)})


## I bracci sono zone piu fitte: le stelle li attraversano, e li dentro il gas si schiaccia e ne accende di nuove.
func _bracci_a_spirale(u: float) -> void:
	_gira_il_disco(-_giro(u, 0.15, 0.3))
	_metti("bracci", {"scintille": 0.9 * _acceso(u), "quando_scintilla": 3.0 * u, "colore_caldo": _luce(C.NUBI_ROSA)})
	_nodi["passanti"].visible = true
	_disco("passanti", 1.0 - _nel_mezzo(u), 4.0, 0.22)
	_metti("passanti", {"visto_il_gas": 1.6 * _acceso(u, 0.14)})


## Enormi e caldissime, vivono poco: esplodono una dopo l'altra, e le loro ceneri arricchiscono il gas.
func _popolazione_iii(u: float) -> void:
	for k in 4:
		var stella := "stella %d" % k
		var quando := 0.14 + 0.13 * k
		var qui: Vector3 = _fermi[stella].origin
		var torna := _tra(u, 0.72 + 0.03 * k, 0.88 + 0.03 * k)
		_misura(stella, 1.0 + 0.18 * _tra(u, quando - 0.1, quando) if u < quando else torna)
		_metti(stella, {"ribolle": 0.4 * _acceso(u), "quando": 5.0 * u + k, "luce_in_piu": 1.2 * _tra(u, quando - 0.05, quando) if u < quando else 0.8 * (1.0 - _tra(u, 0.8, 1.0))})
		if u >= quando and u < quando + 0.36:
			var scoppio := "scoppio %d" % k
			_porta(scoppio, qui, 0.6 + _nodi[stella].get_child(0).get_aabb().size.x * 0.7)
			_metti(scoppio, {"grande": 0.1 + 1.0 * _scoppio(u, quando, quando + 0.36), "a_scaglioni": 0.7, "caldo": 1.0 - _tra(u, quando, quando + 0.16),
				"colore_caldo": _luce(C.LUCE_CALDA), "visto_il_gas": 1.4 * (1.0 - _tra(u, quando + 0.1, quando + 0.36))})
			if u < quando + 0.13:
				_lampo_di_luce(1.5 * _colpo(u, quando - 0.01, quando + 0.012, quando + 0.13), C.POLVERE_ILLUMINATA, 1.7, qui + Vector3(0.0, 0.0, 0.5))
	_metti("nebbia", {"caldo": 0.4 * _tra(u, 0.3, 0.6) * (1.0 - _tra(u, 0.7, 0.98)), "colore_caldo": _luce(C.STELLE_ARANCIO)})


## Vecchie e sparse nell'alone: ognuna ha la sua orbita, inclinata a caso, e il disco gira per conto suo.
func _popolazione_ii(u: float) -> void:
	_sciame("stella", _giro(u, 0.15, 0.3), 3.0)
	_metti("alone", {"sciame": _giro(u, 0.15, 0.3), "giri_dello_sciame": 2.0})
	_gira_il_disco(_giro(u), "galassia")


## Il disco gira, le nubi rosa si accendono e ne escono stelle nuove.
func _popolazione_i(u: float) -> void:
	_gira_il_disco(_giro(u, 0.15, 0.3))
	_metti("nidi", {"caldo": 0.6 * _acceso(u) * (0.5 + 0.5 * sin(TAU * 3.0 * u - 1.6)), "colore_caldo": _luce(C.POLVERE_ILLUMINATA),
		"visto_il_gas": 1.0 + 0.8 * _acceso(u) * (0.5 + 0.5 * sin(TAU * 3.0 * u - 1.6))})
	for k in _quanti("stella"):
		if k % 3 != 2:
			var nasce := 0.2 + 0.55 * fposmod(k * 0.618, 1.0)
			_misura("stella %d" % k, 1.0 - _tra(u, 0.02, 0.1) if u < 0.1 else _tra(u, nasce, nasce + 0.05) * (1.0 + 0.9 * _colpo(u, nasce, nasce + 0.05, nasce + 0.16)))
	_metti("disco", {"scintille": 0.5 * _acceso(u), "quando_scintilla": 3.0 * u, "colore_caldo": _luce(C.STELLE_GIOVANI)})


## Piccole e fitte, si scontrano e si uniscono di continuo: a ogni grumo che arriva si accendono di stelle.
func _prime_galassie(u: float) -> void:
	for k in 4:
		var centro := ImmaginiDelleGalassie.PRIME_GALASSIE[k][0] as Vector3
		var acceso := 0.0
		for j in [k, k + 4]:
			var quando: float = 0.26 + 0.075 * j
			var t := clampf((u - quando + 0.2) / 0.2, 0.0, 1.0)
			acceso += _colpo(u, quando - 0.01, quando + 0.03, quando + 0.24)
			if t > 0.0 and t < 1.0:
				var a: float = j * 2.4 + 2.2 * t
				_porta("grumo %d" % j, centro + Vector3(cos(a), sin(a), 0.4 * sin(a)) * 0.95 * (1.0 - t))
				_metti("grumo %d" % j, {"visto_il_gas": 1.5 * _tra(t, 0.0, 0.2)})
		_metti("galassia %d" % k, {"mezzo": centro, "grande": 1.0 - 0.3 * _tra(u, 0.0, 0.12) * (1.0 - _tra(u, 0.3, 0.86)), "da_dove": centro,
			"caldo": 0.55 * minf(acceso, 1.0), "colore_caldo": _luce(C.POLVERE_ILLUMINATA), "visto_il_gas": 1.0 + 0.9 * acceso})
		_disco("galassia %d" % k, _nel_mezzo(u), 2.0, 0.1)


## Le stelle ronzano attorno al centro, ognuna sulla sua orbita, da miliardi di anni.
func _ammasso_globulare(u: float) -> void:
	_sciame("stella", _giro(u, 0.15, 0.3), 4.0)
	_metti("palla", {"sciame": _giro(u, 0.15, 0.3), "giri_dello_sciame": 4.0})


## Nate insieme, si perdono una dopo l'altra nel disco; intanto un'altra nube ne accende di nuove.
func _ammasso_aperto(u: float) -> void:
	var via := clampf((u - 0.06) / 0.5, 0.0, 1.0)
	_metti("nube", {"grande": 1.0 + 0.6 * via if u < 0.6 else 1.0, "visto_il_gas": 1.0 - _tra(u, 0.05, 0.36) if u < 0.6 else 1.0 + 0.8 * _tra(u, 0.62, 0.74) - 0.8 * _tra(u, 0.84, 1.0)
		- (1.0 - _tra(u, 0.6, 0.74))})
	for k in _quanti("stella"):
		var parte := "stella %d" % k
		var parte_a := 0.5 * fposmod(k * 0.618, 1.0)
		var t := clampf((via - parte_a) / (1.0 - parte_a), 0.0, 1.0)
		var qui: Vector3 = _fermi[parte].origin
		if u < 0.6:
			_nodi[parte].transform.origin = qui.rotated(Vector3(0.1, 0.3, 1.0).normalized(), 0.5 * t) * (1.0 + 1.1 * t * t)
			_misura(parte, 1.0 - _tra(t, 0.55, 1.0))
		else:
			var nasce := 0.66 + 0.2 * fposmod(k * 0.37, 1.0)
			_misura(parte, _tra(u, nasce, nasce + 0.05) * (1.0 + 0.8 * _colpo(u, nasce, nasce + 0.05, nasce + 0.13)))


## Le galassie inghiottite si riconoscono ancora: le loro stelle scorrono in fila lungo le correnti.
func _alone_stellare(u: float) -> void:
	_scorri("correnti", CORRENTI, u, 1.0)
	_metti("correnti", {"visto_il_gas": 1.0 + 0.5 * _acceso(u)})
	_metti("alone", {"sciame": _giro(u, 0.15, 0.3), "giri_dello_sciame": 1.0})
	_gira_il_disco(_giro(u), "galassia")


## Gira attorno alla galassia grande come una luna, e dove il gas si schiaccia si accende un'enorme culla di stelle.
func _nana_satellite(u: float) -> void:
	var insieme := _acceso(u, 0.2)
	var a := TAU * _giro(u, 0.2, 0.25) - 1.1
	var orbita := Vector3(cos(a) * 1.02, sin(a) * 0.34 - 0.1, -sin(a) * 0.95)
	_nodi["nana"].transform.origin = orbita * insieme
	_misura("nana", 1.0 - 0.72 * insieme)
	_gira_il_disco(_giro(u), "nana")
	_porta("grande", Vector3.ZERO, 0.8, Basis(Basis.from_euler(Vector3(-1.2, 0.2, 0.0)) * Vector3.BACK, 0.4 * u))
	_metti("grande", {"visto_il_gas": insieme})
	var culla := _colpo(u, 0.3, 0.42, 0.62) + _colpo(u, 0.6, 0.7, 0.98)
	_metti("tarantola", {"visto_il_gas": 1.0 + 1.4 * culla, "caldo": 0.6 * culla, "colore_caldo": _luce(C.POLVERE_ILLUMINATA), "scintille": culla,
		"quando_scintilla": 3.0 * u})


## Il gas freddo si raccoglie nei punti piu fitti finche la gravita vince; li dentro si accendono le stelle.
func _nube_molecolare(u: float) -> void:
	var prima := _tra(u, 0.0, 0.12)
	_metti("nube", {"dondola": 0.12 * _acceso(u) * sin(TAU * u) ** 2.0, "da_dove": Vector3.ZERO})
	var fronte := 0.0
	for k in 2:
		var qui: Vector3 = _fermi["stella %d" % k].origin
		var quando := 0.46 + 0.16 * k
		var cade := _tra(u, 0.1, quando)
		var dopo := _tra(u, quando, quando + 0.04)
		var nido := "nido %d" % k
		var grande := lerpf(1.0, 2.6 * (1.0 - cade) + 0.12, prima) if u < quando else lerpf(0.12, 1.0, _scoppio(u, quando, 0.98))
		_metti(nido, {"da_dove": qui, "grande": grande, "caldo": 0.75 * prima * (1.0 - dopo), "colore_caldo": _luce(C.POLVERE_VIOLA),
			"visto_il_gas": 1.0 + 0.5 * dopo * (1.0 - _tra(u, quando, 1.0))})
		_misura("stella %d" % k, 1.0 - prima if u < quando else dopo * (1.0 + 1.3 * _colpo(u, quando, quando + 0.05, 0.96)))
		_metti("stella %d" % k, {"luce_in_piu": 0.8 * dopo * (1.0 - _tra(u, quando + 0.1, 1.0))})
		if u > quando - 0.02 and u < quando + 0.15:
			_lampo_di_luce(1.2 * _colpo(u, quando - 0.02, quando + 0.02, quando + 0.15), C.STELLE_GIOVANI, 1.1, qui + Vector3(0.0, 0.0, 0.3))
			fronte = _tra(u, quando - 0.02, quando) * (1.0 - _tra(u, quando + 0.05, quando + 0.15))
			_metti("nube", {"da_dove": qui, "fronte": 0.1 + 0.7 * _scoppio(u, quando, quando + 0.15)})
	_metti("nube", {"forza_del_fronte": 0.7 * fronte, "colore_caldo": _luce(C.NUBI_ROSA)})


## Non si vede: si scopre un guscio alla volta, sempre piu in la, da come la sua gravita fa correre le stelle.
func _alone_oscuro(u: float) -> void:
	var via := _tra(u, 0.0, 0.1)
	var fin_dove := 1.65 * _tra(u, 0.12, 0.72)
	_metti("alone", {"visto_fino": 0.25 + fin_dove if u > 0.1 else 100.0, "visto_il_gas": 1.0 - via if u <= 0.1 else _tra(u, 0.1, 0.16) * (1.0 + 0.5 * (1.0 - _tra(u, 0.7, 0.98))),
		"sciame": _giro(u), "giri_dello_sciame": 1.0, "fronte": fin_dove, "forza_del_fronte": 0.7 * _tra(u, 0.1, 0.18) * (1.0 - _tra(u, 0.6, 0.74)),
		"colore_caldo": _luce(C.STRATO_DI_IDROGENO)})
	_gira_il_disco(3.0 * _giro(u), "galassia")


## Il centro della Galassia si accende, e due bolle si gonfiano sopra e sotto il disco.
func _bolle_di_fermi(u: float) -> void:
	_gira_il_disco(_giro(u))
	var via := 1.0 - _tra(u, 0.0, 0.12)
	var gonfie := _scoppio(u, 0.2, 0.92)
	_metti("bolle", {"visto_il_gas": via if u < 0.2 else _tra(u, 0.2, 0.26), "grande": 1.0 if u < 0.13 else maxf(gonfie, 0.02), "a_scaglioni": 0.25,
		"caldo": 0.7 * _tra(u, 0.2, 0.22) * (1.0 - _tra(u, 0.24, 0.6)), "colore_caldo": _luce(C.POLVERE_ILLUMINATA)})
	_lampo_di_luce(1.5 * _colpo(u, 0.15, 0.21, 0.62), C.LUCE_CALDA, 1.5, Vector3(0.0, 0.0, 0.3))


## Le stelle vicine girano attorno al buio su orbite allungate: lontano vanno piano, e quando gli passano accanto corrono.
func _buco_nero_centrale(u: float) -> void:
	_disco("disco", _giro(u, 0.1, 0.2), 8.0, 0.56)
	var giri := [1.0, 1.0, 2.0, 1.0]
	for k in 4:
		var o: Array = ImmaginiDelleGalassie.ORBITE_DEL_CENTRO[k]
		var e: float = o[1]
		var ferma := 2.0 * atan(sqrt((1.0 - e) / (1.0 + e)) * tan(float(o[3]) / 2.0))
		var m: float = ferma - e * sin(ferma) + TAU * giri[k] * _giro(u, 0.12, 0.2)
		var a := _anomalia(m, e)
		_nodi["astro %d" % k].transform.origin = Vector3(cos(a) - e, sqrt(1.0 - e * e) * sin(a), 0.0) * float(o[0]) * 0.72
	var lampo := _colpo(u, 0.28, 0.31, 0.44) + 0.7 * _colpo(u, 0.6, 0.63, 0.78)
	_metti("anello", {"luce_in_piu": 0.8 * lampo})
	_lampo_di_luce(0.9 * lampo, C.GIGANTE_ROSSA, 1.1, Vector3(0.2, -0.05, 0.6))


## Cade verso la Galassia e si sfilaccia: le stelle strappate le restano davanti e dietro, in una lunga scia.
func _nana_in_arrivo(u: float) -> void:
	_scorri("scia", [SCIA_DELLA_NANA], u, 1.0)
	_gira_il_disco(_giro(u), "galassia")
	# Nella figura ferma la nana sta a due quinti della scia; la percorre tutta, e rientra da dove la scia comincia.
	var posto := 0.38 + _nel_mezzo(u)
	var qui := Scultura.sulla_curva(SCIA_DELLA_NANA, fposmod(posto, 1.0))
	_sposta("nana", qui - Scultura.sulla_curva(SCIA_DELLA_NANA, 0.38))
	var visto := smoothstep(0.0, 0.1, fposmod(posto, 1.0)) * (1.0 - smoothstep(0.88, 0.99, fposmod(posto, 1.0)))
	_metti("nana", {"visto_il_gas": visto * (1.0 + 0.4 * _acceso(u))})
	_metti("galassia", {"scintille": _colpo(u, 0.16, 0.3, 0.6), "quando_scintilla": 3.0 * u, "colore_caldo": _luce(C.NUBI_ROSA)})


## La Galassia inghiotte una nana: le sue stelle si sparpagliano nell'alone, e nel disco se ne accendono di nuove.
func _fusione(u: float) -> void:
	_gira_il_disco(_giro(u), "galassia")
	var t := clampf((u - 0.1) / 0.5, 0.0, 1.0)
	_metti("scie", {"visto_il_gas": 1.0 - _tra(u, 0.0, 0.1) if u < 0.55 else _tra(u, 0.56, 0.7), "da_dove": Vector3(0.42, 0.36, 0.3),
		"grande": 1.0 if u < 0.55 else maxf(_scoppio(u, 0.55, 0.95), 0.05), "a_scaglioni": 0.5, "caldo": 0.5 * (1.0 - _tra(u, 0.56, 0.9)) * _tra(u, 0.54, 0.56),
		"colore_caldo": _luce(C.POLVERE_ILLUMINATA)})
	if u > 0.1 and u < 0.72:
		_porta("nana in arrivo", Scultura.sulla_curva(CADUTA_DELLA_NANA, pow(t, 1.15)), 1.2)
		_metti("nana in arrivo", {"visto_il_gas": 1.5 * _tra(u, 0.1, 0.18) * (1.0 - _tra(u, 0.58, 0.72)), "grande": 1.0 + 0.5 * _tra(t, 0.4, 1.0), "a_scaglioni": 1.0})
	_metti("galassia", {"scintille": _colpo(u, 0.42, 0.64, 0.97), "quando_scintilla": 4.0 * u, "colore_caldo": _luce(C.NUBI_ROSA)})
	_lampo_di_luce(0.6 * _colpo(u, 0.55, 0.6, 0.8), C.NUBI_ROSA, 1.5, Vector3(0.3, 0.25, 0.6))
