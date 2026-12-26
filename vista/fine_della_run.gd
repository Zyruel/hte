class_name FineDellaRun
extends Control
## La fine della run (da R-COS-2014): la stella della Run esplode, le sue facce restano ferme attorno e sopra si legge
## la pagina; con Nuova stella le schegge tornano e diventano la nube. Che cosa dice la pagina lo decide la logica
## (PaginaDellaFine), qui si disegna e si muove. Sta nel livello della Run, sopra l'interfaccia.
##
## Ha una sua finestra 3D con una sua StellaSolida, costruita com'era la stella quando e morta (contenuto "stella"):
## cosi la fine si rifa uguale anche riaprendo l'app (R-COS-2043).

signal chiusa
signal banco
signal spendi_nell_albero

## NASCOSTA: non c'e. FINE: esplosione e pagina. RITORNO: le schegge tornano, la Run compare. AVANZI: restano le
## schegge sulla nube, fino al primo tocco (R-COS-2042).
enum Stato { NASCOSTA, FINE, RITORNO, AVANZI }

## Quanto dura l'esplosione, fino alla pagina intera, e il ritorno (R-COS-2017, R-COS-2042).
const DURATA_DELLA_FINE := 3.0
const DURATA_DEL_RITORNO := 2.2
const SVANIRE_DEGLI_AVANZI := 0.4
## Quando comincia ogni pezzo della pagina, in secondi (R-COS-2017: a 1,1 il nome e il guadagno, poi uno alla volta).
const DA_QUANDO := {"nome": 1.1, "guadagno": 1.1, "resto": 1.3, "frasi": 1.45, "fila": 1.45, "achievement": 1.6, "riga": 1.7,
	"strada": 1.8, "bottoni": 1.95}
## Con un capitolo che si apre, la sua pagina arriva dopo il guadagno (R-COS-2041).
const QUANDO_IL_CAPITOLO := 1.8
## Di quanti punti del disegno sale la stella morta, dal suo posto nella Run al centro della pagina.
const SALITA := 120.0
## Dove il cielo si spegne durante la fine (R-COS-2067), in punti del disegno: un'ellisse attorno al guadagno e alle
## scritte. Di quanto il suo centro sta sopra la stella morta, i raggi dello spento e quelli dove il cielo torna.
const BUIO_SOPRA_IL_CENTRO := 100.0
const BUIO_DENTRO := Vector2(300.0, 540.0)
const BUIO_FUORI := Vector2(450.0, 770.0)
const COLORI_DEL_RESTO := {"anello": ColoriDegliOggetti.ANELLO_DEL_BUCO_NERO, "arco": ColoriDegliOggetti.GAS_DEL_BUCO_NERO[4],
	"ombra": ColoriDegliOggetti.BUCO_NERO, "stella": ColoriDegliOggetti.STELLA_DI_NEUTRONI,
	"stella_chiara": ColoriDegliOggetti.STELLA_DI_NEUTRONI_CHIARA, "fascio": ColoriDegliOggetti.FASCIO_DELLA_PULSAR,
	"magnetar": ColoriDegliOggetti.CAMPO_MAGNETICO}

var stato := Stato.NASCOSTA
var contenuto := {}
## Il centro e il raggio della nube dell'innesco sullo schermo, per il ritorno: lo dice principale.gd.
var dove_e_la_nube := Callable()

var _ui: Interfaccia
var _sfondo: SfondoGalassia
var _finestra := SubViewport.new()
var _contenitore := SubViewportContainer.new()
var _stella: StellaSolida
var _camera: CameraDellaStella
var _schegge: ShaderMaterial
var _girata := 0.0
var _disegno := Control.new()
var _pagina := Control.new()
var _capitolo: Control
var _foglio: Control
var _immagine: ImmagineDellaVoce
var _bottoni: VBoxContainer
var _pezzi := {}
var _frasi: VBoxContainer
var _t := 0.0
var _ritorno := 0.0
var _aspetta_la_scelta := false
var _svanire := 0.0
var _orologio := 0.0
var _con_la_finestra := false


func _init(ui: Interfaccia, sfondo: SfondoGalassia) -> void:
	_ui = ui
	_sfondo = sfondo
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_contenitore.stretch = true
	_contenitore.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finestra.own_world_3d = true
	_finestra.transparent_bg = true
	_finestra.msaa_3d = OpzioniDiProva.antialiasing
	_contenitore.add_child(_finestra)
	add_child(_contenitore)
	for c in [_disegno, _pagina]:
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
	_disegno.draw.connect(_disegna)
	resized.connect(_impagina)
	# Tornando dall'albero i bottoni dicono la metallicita di adesso.
	visibility_changed.connect(func():
		# Dalla scelta della stella si puo andare nell'albero: la pagina resta, e Nuova stella la riapre.
		if not is_visible_in_tree():
			_aspetta_la_scelta = false
		if is_visible_in_tree() and stato == Stato.FINE and _bottoni != null:
			# Il tronco preso nell'albero cambia anche il testo, non solo i bottoni (R-COS-2039).
			if PaginaDellaFine.tronco_preso(_ui.partita, contenuto):
				_costruisci_la_pagina()
				_applica()
			else:
				_costruisci_i_bottoni())


func _ready() -> void:
	theme = Stile.tema()


## La fine di una stella. "dal_vivo": adesso, con l'esplosione; altrimenti gia ferma (l'app riaperta). "posa": dove
## stava la camera della Run e com'era la stella ({"posizione", "osc", "aspetto"}).
func mostra(nuovo: Dictionary, dal_vivo: bool, posa := {}) -> void:
	_pulisci()
	contenuto = nuovo
	stato = Stato.FINE
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	modulate.a = 1.0
	_t = 0.0 if dal_vivo and not _ridotte() else DURATA_DELLA_FINE
	_ritorno = 0.0
	_impagina()
	if _ha_la_stella():
		var disegno: Dictionary = contenuto["stella"]
		# La posa resta nella pagina: riaprendo l'app la stella morta e girata allo stesso modo (R-COS-2043).
		_girata = float(posa.get("osc", disegno.get("osc", 0.0)))
		disegno["osc"] = _girata
		# Come la posa, restano i colori e gli spessori del momento in cui e morta (R-COS-2099).
		if posa.has("aspetto"):
			disegno["aspetto"] = posa["aspetto"]
		CameraDellaStella.misura_la_stella(disegno.get("compagno", false), disegno.get("disco", false))
		_stella = StellaSolida.new()
		_finestra.add_child(_stella)
		_stella.camera.current = true
		_stella.mostra(contenuto["stella"])
		_stella.mostra_come_era(disegno.get("aspetto", {}))
		_camera = CameraDellaStella.new()
		if dal_vivo and not _ridotte() and float(posa.get("posizione", 0.0)) > 0.0:
			# Con la vista strati aperta la camera prima torna fuori (R-COS-2016).
			_camera.posizione = minf(float(posa["posizione"]), 1.0)
			_camera.destinazione = 1.0
			_camera.vai(0.0)
		_stella.inquadra(_camera, _contenitore.size, 0.0, true, _girata)
		if not _camera.si_muove():
			_rompi()
	elif contenuto.has("disegno"):
		var forma := FormeDelleVoci.della_voce(contenuto["disegno"])
		if not forma.is_empty():
			_immagine = ImmagineDellaVoce.new(forma)
			_pagina.add_child(_immagine)
	if _sfondo != null and contenuto.get("resto", {}).get("nel_cielo", false):
		_sfondo.nascondi_il_nuovo(true)
	_costruisci_la_pagina()
	_applica()


## Il tocco su Nuova stella, della pagina o dell'albero (R-COS-2042).
func nuova_stella() -> void:
	if stato != Stato.FINE or _aspetta_la_scelta:
		return
	if contenuto.get("tipo", "") == "nube":
		_chiudi()
		_ui.apri_la_scelta()
		return
	_chiudi_il_foglio()
	# Dal capitolo 2 la stella nuova si sceglie (R-COS-219): il ritorno comincia quando la scelta e chiusa.
	if _ui.partita.puo_scegliere_la_classe():
		_aspetta_la_scelta = true
		_ui.apri_la_scelta()
	else:
		_comincia_il_ritorno()
	_ui.aggiorna()


## Quanto si vede la Run sotto la fine: niente, poi compare mentre le schegge tornano.
func opacita_della_run() -> float:
	match stato:
		Stato.FINE:
			return 0.0
		Stato.RITORNO:
			return smoothstep(0.3, 1.0, _quanto_ritorno())
	return 1.0


## Vero mentre la fine copre la Run: allora gli eventi aspettano, e la barra non c'e.
func copre() -> bool:
	return stato == Stato.FINE or stato == Stato.RITORNO


## Il gesto indietro di Android: chiude il foglio o la pagina del capitolo, salta l'esplosione o il ritorno. Sulla
## pagina ferma non fa niente, e lo dice con falso.
func indietro() -> bool:
	if _foglio != null:
		_chiudi_il_foglio()
	elif stato == Stato.FINE and _t < DA_QUANDO["bottoni"]:
		salta()
	elif stato == Stato.FINE and _capitolo != null:
		chiudi_il_capitolo()
	elif stato == Stato.RITORNO:
		_ritorno = DURATA_DEL_RITORNO
	else:
		return false
	return true


## Un tocco salta (R-COS-2017).
func salta() -> void:
	if stato != Stato.FINE:
		return
	if _camera != null and _camera.si_muove():
		_camera.salta(0)
		_stella.inquadra(_camera, _contenitore.size, 0.0, true, _girata)
		_rompi()
	_t = DURATA_DELLA_FINE
	_applica()


func _input(evento: InputEvent) -> void:
	if not is_visible_in_tree() or (_ui.finestre != null and _ui.finestre.aperta()):
		return
	var premuto := (evento is InputEventScreenTouch or evento is InputEventMouseButton) and evento.is_pressed()
	if not premuto:
		return
	# Il tocco salta finche i bottoni non ci sono; dopo arriva a loro.
	if stato == Stato.FINE and _t < DA_QUANDO["bottoni"]:
		salta()
		get_viewport().set_input_as_handled()
	elif stato == Stato.RITORNO:
		_ritorno = DURATA_DEL_RITORNO
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_orologio += delta
	# La stella si e riaccesa da sola (un'assenza, R-COS-1769), o un reset da solo ne ha chiusa un'altra: la pagina non
	# c'e piu.
	if (stato == Stato.FINE and contenuto.get("tipo", "") != "nube" and not _aspetta_la_scelta
			and (not _ui.partita.al_reset or _ui.partita.fine_della_run.is_empty())):
		_chiudi()
		return
	# Chiuso il banco, i bottoni si rifanno: il pallino e le scelte possono essere cambiati.
	var con_la_finestra: bool = _ui.finestre != null and _ui.finestre.aperta()
	if _con_la_finestra and not con_la_finestra and stato == Stato.FINE and _bottoni != null and not _aspetta_la_scelta:
		_costruisci_i_bottoni()
	_con_la_finestra = con_la_finestra
	if _aspetta_la_scelta:
		if _ui.finestre == null or not _ui.finestre.aperta():
			_aspetta_la_scelta = false
			_comincia_il_ritorno()
		return
	# La frase della morte rossa e detta quando il giocatore la vede (R-COS-2111), non quando la pagina si prepara: qui
	# la pagina e a schermo.
	if not _ui.partita.morte_rossa_detta and _pezzi.has("frasi") and _pezzi["frasi"].visible:
		PaginaDellaFine.frasi_viste(_ui.partita, contenuto.get("frasi", []))
	match stato:
		Stato.FINE:
			if _camera != null and _camera.si_muove():
				_camera.avanza(delta)
				_stella.inquadra(_camera, _contenitore.size, delta, true, _girata)
				if not _camera.si_muove():
					_rompi()
				return
			if _t < DURATA_DELLA_FINE:
				_t = minf(_t + delta, DURATA_DELLA_FINE)
				_applica()
			elif contenuto.get("resto", {}).get("tipo", "") in ["stella di neutroni", "magnetar"] and not _ridotte():
				_disegno.queue_redraw()
		Stato.RITORNO:
			_ritorno = minf(_ritorno + delta, DURATA_DEL_RITORNO)
			_applica()
			if _ritorno >= DURATA_DEL_RITORNO:
				_finisci_il_ritorno()
		Stato.AVANZI:
			# Le schegge rimaste sulla nube svaniscono al primo tocco della run.
			if not _ui.partita.al_reset or _svanire > 0.0:
				_svanire += delta
				modulate.a = 1.0 - _svanire / SVANIRE_DEGLI_AVANZI
				if _svanire >= SVANIRE_DEGLI_AVANZI:
					_chiudi()


func _ridotte() -> bool:
	return RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)


func _ha_la_stella() -> bool:
	return contenuto.get("tipo", "") == "reset" and not contenuto.get("stella", {}).is_empty()


func _comincia_il_ritorno() -> void:
	# La pagina si scorda solo adesso: chiusa l'app con la scelta della stella aperta, si riapre su di lei (R-COS-2043).
	_ui.partita.fine_della_run = {}
	if _sfondo != null and contenuto.get("resto", {}).get("nel_cielo", false):
		_sfondo.fai_volare(_centro_della_fine())
	if not _ha_la_stella() or _schegge == null or _ridotte():
		_chiudi()
		return
	stato = Stato.RITORNO
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ritorno = 0.0


func _finisci_il_ritorno() -> void:
	stato = Stato.AVANZI
	_svanire = 0.0
	_pagina.visible = false
	_disegno.visible = false
	_finestra.render_target_update_mode = SubViewport.UPDATE_ONCE
	chiusa.emit()


func _chiudi() -> void:
	var era := stato
	_pulisci()
	stato = Stato.NASCOSTA
	visible = false
	if _sfondo != null:
		_sfondo.nascondi_il_nuovo(false)
	if era != Stato.AVANZI:
		chiusa.emit()


func _pulisci() -> void:
	_aspetta_la_scelta = false
	_chiudi_il_foglio()
	if _capitolo != null:
		_capitolo.queue_free()
		_capitolo = null
	if _stella != null:
		_finestra.remove_child(_stella)
		_stella.queue_free()
		_stella = null
	_camera = null
	_schegge = null
	_immagine = null
	_bottoni = null
	_frasi = null
	_pezzi.clear()
	Stile.svuota(_pagina)
	_pagina.visible = true
	_disegno.visible = true
	_contenitore.position = Vector2.ZERO
	if _sfondo != null:
		_sfondo.nascondi_il_nuovo(false)
		_sfondo.spegni_attorno(Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0)


func _rompi() -> void:
	if _schegge == null and _stella != null:
		_schegge = SchegeDellaStella.rompi(_stella, contenuto["stella"])
		_schegge.set_shader_parameter("fine", SchegeDellaStella.FINI.find(contenuto["fine"]))
		_schegge.set_shader_parameter("resto_disegnato", contenuto["resto"]["tipo"] != "")


# ---------- il moto ----------

func _su() -> float:
	return size.x / CameraDellaStella.LARGHEZZA


func _quanto_ritorno() -> float:
	# Con gli avanzi sulla nube il ritorno e compiuto: un cambio di misura dello schermo non li sposta.
	if stato == Stato.AVANZI:
		return 1.0
	return clampf(_ritorno / DURATA_DEL_RITORNO, 0.0, 1.0) if stato == Stato.RITORNO else 0.0


## Di quanto si e spostata la stella morta, in pixel: sale, e se stava a sinistra per il compagno va al centro.
func _spostamento() -> Vector2:
	var quanto := smoothstep(0.35, 1.6, _t) * (1.0 - _quanto_ritorno())
	var lato := CameraDellaStella.POSTO_DELLA_STELLA.x - CameraDellaStella.x_nella_vista_stella if _ha_la_stella() else 0.0
	return Vector2(lato, -SALITA) * _su() * quanto


## Dove sta la stella nella Run, sullo schermo.
func _centro_nella_run() -> Vector2:
	if not _ha_la_stella():
		return CameraDellaStella.POSTO_DELLA_STELLA * _su()
	var strati: int = contenuto["stella"]["strati"].size()
	return CameraDellaStella.centro_e_raggio(0.0, strati)[0] * _su()


## Il centro della stella morta sullo schermo, quando la pagina e ferma.
func _centro_della_fine() -> Vector2:
	return Vector2(size.x / 2.0, _centro_nella_run().y - SALITA * _su())


func _applica() -> void:
	var ritorno := smoothstep(0.0, 1.0, _quanto_ritorno())
	_contenitore.position = _spostamento()
	if _schegge != null:
		var su := _su()
		_schegge.set_shader_parameter("t", _t if not _ridotte() else DURATA_DELLA_FINE + 6.0)
		_schegge.set_shader_parameter("su", su)
		_schegge.set_shader_parameter("ritorno", ritorno)
		if ritorno > 0.0 and dove_e_la_nube.is_valid():
			var nube: Array = dove_e_la_nube.call()
			_schegge.set_shader_parameter("nube", nube[0] - _contenitore.position)
			_schegge.set_shader_parameter("raggio_della_nube", nube[1])
	_pagina.modulate.a = 1.0 - clampf(_ritorno / 0.3, 0.0, 1.0) if stato == Stato.RITORNO else 1.0
	_disegno.modulate.a = 1.0 - ritorno
	# Il cielo si spegne con le ombre della pagina e si riaccende mentre le schegge tornano.
	if _sfondo != null:
		var su := _su()
		_sfondo.spegni_attorno(_centro_della_fine() - Vector2(0.0, BUIO_SOPRA_IL_CENTRO) * su, BUIO_DENTRO * su,
			BUIO_FUORI * su, smoothstep(0.7, 1.2, _t) * (1.0 - ritorno))
	for chiave in _pezzi:
		var pezzo: Control = _pezzi[chiave]
		var a := clampf((_t - DA_QUANDO[chiave]) / 0.25, 0.0, 1.0)
		pezzo.modulate.a = a
		pezzo.visible = a > 0.0
	if _immagine != null:
		var lato := Stile.LATO_DELL_IMMAGINE_NELLA_FINE * _su()
		_immagine.position = _centro_della_fine() - Vector2(lato, lato) / 2.0
		_immagine.size = Vector2(lato, lato)
	if _capitolo != null:
		var a := clampf((_t - QUANDO_IL_CAPITOLO) / 0.3, 0.0, 1.0)
		_capitolo.modulate.a = a
		_capitolo.visible = a > 0.0
	_disegno.queue_redraw()
	# Il solido si ridisegna sempre finche si muove ("quando si vede" parte un fotogramma dopo, e la stella sparirebbe per
	# un istante); con le schegge ferme una volta sola, per non ridisegnare per niente (R-GEN-320).
	var ferme := (stato == Stato.FINE and _t >= DURATA_DELLA_FINE
			and (_camera == null or not _camera.si_muove()))
	_finestra.render_target_update_mode = SubViewport.UPDATE_ONCE if ferme else SubViewport.UPDATE_ALWAYS


# ---------- il lampo, il resto e le ombre ----------

func _disegna() -> void:
	if contenuto.is_empty():
		return
	var su := _su()
	var c := _centro_nella_run() + _spostamento()
	# Il lampo (R-COS-2017): si allarga e svanisce. La nebulosa e il collasso diretto non lo hanno.
	var fine: String = contenuto.get("fine", "")
	var l := (_t - 0.35) / 0.75
	if l > 0.0 and l < 1.0 and fine in [PaginaDellaFine.DEBOLE, PaginaDellaFine.SUPERNOVA,
			PaginaDellaFine.MAGNETOROTAZIONALE]:
		_bagliore(c, (80.0 + l * 1240.0) * su, (1.0 - l) * 0.95)
	# Le ombre in alto e in basso, sotto le scritte (R-COS-2018).
	var buio := clampf((_t - 0.7) / 0.5, 0.0, 1.0)
	if buio > 0.0 and _ha_la_stella():
		var vuoto := Color(0.02, 0.027, 0.05, 0.0)
		_sfumatura(0.0, size.y * 0.19, Color(0.02, 0.027, 0.05, 0.92 * buio), vuoto)
		_sfumatura(size.y * 0.41, size.y * 0.5, vuoto, Color(0.02, 0.027, 0.05, 0.9 * buio))
		_disegno.draw_rect(Rect2(0.0, size.y * 0.5, size.x, size.y * 0.5), Color(0.02, 0.027, 0.05, 0.9 * buio))
	var resto: String = contenuto.get("resto", {}).get("tipo", "")
	var a := smoothstep(0.35, 0.7, _t)
	if resto != "" and a > 0.0:
		_disegna_il_resto(resto, c, su, a)


## Un disco di luce pieno al centro e sfumato fino a niente sul bordo.
func _bagliore(c: Vector2, raggio: float, forza: float) -> void:
	var pieno := Color(ColoriDegliOggetti.LAMPO_DI_SUPERNOVA, forza)
	var vuoto := Color(ColoriDegliOggetti.LAMPO_DI_SUPERNOVA, 0.0)
	for i in 48:
		_disegno.draw_polygon(PackedVector2Array([c, c + Vector2.from_angle(TAU * i / 48.0) * raggio,
			c + Vector2.from_angle(TAU * (i + 1) / 48.0) * raggio]), PackedColorArray([pieno, vuoto, vuoto]))


func _sfumatura(da: float, a: float, sopra: Color, sotto: Color) -> void:
	_disegno.draw_polygon(PackedVector2Array([Vector2(0, da), Vector2(size.x, da), Vector2(size.x, a), Vector2(0, a)]),
		PackedColorArray([sopra, sopra, sotto, sotto]))


## Il resto al centro, con il disegno del cielo piu grande (R-COS-848, R-COS-2025). Licenza: di un buco nero solo si
## vede l'anello.
func _disegna_il_resto(resto: String, c: Vector2, su: float, a: float) -> void:
	match resto:
		"buco nero":
			var r := 52.0 * su
			_disegno.draw_colored_polygon(_poligono(c, r, 12), Color(COLORI_DEL_RESTO["anello"], a))
			var arco := _poligono(c, r, 12).slice(4, 9)
			_disegno.draw_polyline(arco, Color(COLORI_DEL_RESTO["arco"], a), 6.0 * su, true)
			_disegno.draw_colored_polygon(_poligono(c, r * 0.72, 12), Color(COLORI_DEL_RESTO["ombra"], a))
		"nana bianca":
			var colore := SfondoGalassia.colore_della_nana(SfondoGalassia.MISURA_NUOVA)
			_disegno.draw_circle(c, 56.0 * su, Color(colore, 0.16 * a))
			_disegno.draw_colored_polygon(_poligono(c, 30.0 * su, 9), Color(colore, a))
			_disegno.draw_colored_polygon(_poligono(c - Vector2(7, 8) * su, 14.0 * su, 7),
				Color(Color.WHITE, 0.6 * a))
		_:
			var giro := 0.0 if _ridotte() else _orologio * 1.1
			var fascio: Color = COLORI_DEL_RESTO["magnetar"] if resto == "magnetar" else COLORI_DEL_RESTO["fascio"]
			for verso in [giro, giro + PI]:
				var lungo := 124.0 * su
				_disegno.draw_colored_polygon(PackedVector2Array([c,
					c + Vector2(cos(verso - 0.09), sin(verso - 0.09) * 0.7) * lungo,
					c + Vector2(cos(verso + 0.09), sin(verso + 0.09) * 0.7) * lungo]), Color(fascio, 0.8 * a))
			_disegno.draw_colored_polygon(_poligono(c, 26.0 * su, 10), Color(COLORI_DEL_RESTO["stella"], a))
			_disegno.draw_colored_polygon(_poligono(c - Vector2(6, 7) * su, 13.0 * su, 7),
				Color(COLORI_DEL_RESTO["stella_chiara"], a))


static func _poligono(c: Vector2, r: float, lati: int) -> PackedVector2Array:
	var punti := PackedVector2Array()
	for i in lati:
		punti.append(c + Vector2.from_angle(TAU * i / lati) * r)
	return punti


# ---------- la pagina ----------

func _impagina() -> void:
	_contenitore.size = size
	_contenitore.position = _spostamento()
	if _stella != null and not _camera.si_muove():
		_stella.inquadra(_camera, size, 0.0, true, _girata)
		if _schegge != null:
			_finestra.render_target_update_mode = SubViewport.UPDATE_ONCE
	if stato == Stato.FINE and not contenuto.is_empty() and _bottoni != null:
		_costruisci_la_pagina()
		_applica()


func _costruisci_la_pagina() -> void:
	# L'immagine del disegno (run del Sole, nube) resta: e un figlio della pagina costruito una volta.
	for figlio in _pagina.get_children():
		if figlio != _immagine:
			_pagina.remove_child(figlio)
			figlio.queue_free()
	_pezzi.clear()
	if _capitolo != null:
		_capitolo.queue_free()
		_capitolo = null
	var su := _su()
	var margine := Stile.MARGINE_DELLA_FINE * su
	var larga := size.x - 2.0 * margine
	var centro := _centro_della_fine()

	var testa := _colonna(Stile.SPAZIO_NELLA_TESTA_DELLA_FINE)
	testa.position = Vector2(margine, Stile.margine_alto(get_viewport()) + Stile.MARGINE_SOPRA_LA_TESTA_DELLA_FINE)
	testa.size.x = larga
	testa.add_child(Stile.testo(contenuto["titolo"], "NomeDellaFine"))
	if contenuto.get("sotto", "") != "":
		testa.add_child(Stile.testo(contenuto["sotto"], "SottoLaFine"))
	_pagina.add_child(testa)
	_pezzi["nome"] = testa

	var sotto_il_centro := centro.y + Stile.DAL_CENTRO_AL_RESTO * su
	if contenuto.get("guadagno", "") != "":
		var guadagno := _colonna(0)
		guadagno.add_child(Stile.testo_centrato(contenuto["guadagno"], "Guadagno"))
		guadagno.add_child(Stile.testo_centrato("metallicità", "NomeDelGuadagno"))
		_pagina.add_child(guadagno)
		guadagno.size.x = size.x
		guadagno.position = Vector2(0.0, centro.y - Stile.DAL_GUADAGNO_AL_CENTRO * su - Stile.ALTEZZA_DEL_GUADAGNO)
		_pezzi["guadagno"] = guadagno
	var resto := Stile.testo_centrato(contenuto.get("resto", {}).get("frase", ""), "RigaDellaFine")
	resto.position = Vector2(margine, sotto_il_centro)
	resto.size.x = larga
	_pagina.add_child(resto)
	_pezzi["resto"] = resto

	# In basso, fermi: "Tutta la run" e i bottoni. Il collegamento non scorre con il resto, perche si veda sempre.
	var in_basso := _colonna(Stile.SPAZIO_IN_FONDO_ALLA_FINE)
	in_basso.anchor_left = 0.0
	in_basso.anchor_right = 1.0
	in_basso.anchor_top = 1.0
	in_basso.anchor_bottom = 1.0
	in_basso.offset_left = margine
	in_basso.offset_right = -margine
	in_basso.offset_bottom = -Stile.MARGINE_SOTTO_LA_FINE
	in_basso.grow_vertical = Control.GROW_DIRECTION_BEGIN
	if not contenuto.get("tutta", []).is_empty():
		var tutta := LinkButton.new()
		tutta.text = "Tutta la run"
		tutta.underline = LinkButton.UNDERLINE_MODE_ALWAYS
		tutta.focus_mode = Control.FOCUS_NONE
		tutta.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tutta.pressed.connect(apri_il_foglio)
		in_basso.add_child(tutta)
	_bottoni = _colonna(Stile.SPAZIO_TRA_I_BOTTONI_DELLA_FINE)
	in_basso.add_child(_bottoni)
	_pagina.add_child(in_basso)
	_pezzi["bottoni"] = in_basso
	_costruisci_i_bottoni()

	# Il mezzo scorre, se non ci sta: a Testo grande lo spazio e meno.
	var scorre := ScrollContainer.new()
	scorre.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scorre.position = Vector2(margine, sotto_il_centro + Stile.ALTEZZA_DEL_RESTO_NELLA_FINE)
	var colonna := _colonna(Stile.SPAZIO_TRA_I_PEZZI_DELLA_FINE)
	colonna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scorre.add_child(colonna)
	_pagina.add_child(scorre)
	var fondo := size.y - Stile.MARGINE_SOTTO_LA_FINE - in_basso.get_combined_minimum_size().y - Stile.SPAZIO_SOPRA_IL_FONDO_DELLA_FINE
	scorre.size = Vector2(larga, maxf(Stile.ALTEZZA_MINIMA_DEL_MEZZO_DELLA_FINE, fondo - scorre.position.y))

	_frasi = _colonna(Stile.SPAZIO_TRA_LE_RIGHE_DELLA_FINE)
	_scrivi_le_frasi(contenuto.get("frasi", []))
	if _frasi.get_child_count() > 0:
		colonna.add_child(_frasi)
		_pezzi["frasi"] = _frasi
	if not contenuto.get("fila", []).is_empty():
		var fila := _fila(contenuto["fila"])
		colonna.add_child(fila)
		_pezzi["fila"] = fila
	if not contenuto.get("achievement", {}).is_empty():
		var achievement := _achievement(contenuto["achievement"])
		colonna.add_child(achievement)
		_pezzi["achievement"] = achievement
	if contenuto.get("riga", "") != "":
		var riga := Stile.testo_centrato(contenuto["riga"], "RigaDellaFine")
		colonna.add_child(riga)
		_pezzi["riga"] = riga
	var strada := _colonna(Stile.SPAZIO_TRA_LE_RIGHE_DELLA_FINE)
	if not contenuto.get("strada", {}).is_empty():
		strada.add_child(_strada(contenuto["strada"]))
	colonna.add_child(strada)
	_pezzi["strada"] = strada

	if not contenuto.get("capitolo", {}).is_empty() and not contenuto.get("capitolo_visto", false):
		_capitolo = _pagina_del_capitolo(contenuto["capitolo"])
		add_child(_capitolo)


static func _colonna(separazione: int) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", separazione)
	v.mouse_filter = Control.MOUSE_FILTER_PASS
	return v


func _scrivi_le_frasi(frasi: Array) -> void:
	Stile.svuota(_frasi)
	for i in frasi.size():
		_frasi.add_child(Stile.testo_centrato(frasi[i], "ForteDellaFine" if i == 0 else "RigaDellaFine"))


## I bottoni (R-COS-2038, R-COS-2040): si rifanno quando il tronco e preso.
func _costruisci_i_bottoni() -> void:
	Stile.svuota(_bottoni)
	var riga: HBoxContainer = null
	for b in PaginaDellaFine.bottoni(_ui.partita, contenuto):
		var bottone := _bottone(b)
		if b["azione"] == "banco" and riga != null:
			bottone.custom_minimum_size.x = Stile.LARGHEZZA_DEL_BOTTONE_DEL_BANCO_NELLA_FINE * _su()
			bottone.size_flags_horizontal = Control.SIZE_SHRINK_END
			riga.add_child(bottone)
		elif b["azione"] == "nuova":
			riga = HBoxContainer.new()
			riga.add_theme_constant_override("separation", Stile.SPAZIO_TRA_I_BOTTONI_DELLA_FINE)
			bottone.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			riga.add_child(bottone)
			_bottoni.add_child(riga)
		else:
			_bottoni.add_child(bottone)


func _bottone(b: Dictionary) -> Button:
	var bottone: Button
	if b["veste"] == "testo":
		# Senza fondo (R-COS-2039): la strada per guardare prima l'albero.
		bottone = Button.new()
		bottone.flat = true
		bottone.focus_mode = Control.FOCUS_NONE
		bottone.text = b["testo"]
		bottone.custom_minimum_size = Vector2(0, Stile.MISURA_DEL_TOCCO)
		bottone.set_meta("azione", b["azione"])
		bottone.pressed.connect(premi.bind(b["azione"]))
		return bottone
	if b["sotto"] != "":
		bottone = Stile.bottone_a_due_righe()
		bottone.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bottone.clip_contents = false
	else:
		bottone = Stile.bottone(b["testo"])
	bottone.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DEL_BOTTONE_DELLA_FINE)
	var vesti := {"arancio": BottoneAFacce.Veste.ARANCIO, "avorio": BottoneAFacce.Veste.AVORIO,
		"blu": BottoneAFacce.Veste.BLU}
	BottoneAFacce.vesti(bottone, vesti[b["veste"]])
	if b["sotto"] != "":
		(bottone.get_meta("sopra") as Control).theme_type_variation = "ForteDellaFine"
		Stile.scrivi_nel_bottone(bottone, b["testo"], b["sotto"])
	else:
		BottoneAFacce.scritta_grande(bottone)
	if b["pallino"]:
		bottone.add_child(Barra._pallino())
	bottone.set_meta("azione", b["azione"])
	bottone.pressed.connect(premi.bind(b["azione"]))
	return bottone


## Che cosa fa ogni bottone.
func premi(azione: String) -> void:
	if stato != Stato.FINE or _aspetta_la_scelta:
		return
	match azione:
		"tronco":
			var presi := _ui.partita.prendi_il_tronco()
			if presi.is_empty():
				return
			contenuto.erase("tronco")
			contenuto["frasi"] = PaginaDellaFine.frasi_del_tronco_preso(presi)
			_costruisci_la_pagina()
			_applica()
			_ui.aggiorna()
		"nuova":
			nuova_stella()
		"albero":
			spendi_nell_albero.emit()
		"banco":
			banco.emit()


# ---------- la fila, l'achievement e la strada ----------

## La fila "che cosa e uscito" (R-COS-2037): ogni cosa con la sua immagine.
func _fila(cose: Array) -> HBoxContainer:
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_FILA_DELLA_FINE)
	fila.mouse_filter = Control.MOUSE_FILTER_PASS
	for cosa in cose:
		var v := _colonna(Stile.SPAZIO_SOTTO_L_IMMAGINE_DELLA_FINE)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(_immagine_della_cosa(cosa))
		# Il nome di un elemento e il suo tassello, gia nell'immagine.
		if cosa["tipo"] != "elemento":
			v.add_child(Stile.testo_centrato(cosa["nome"], "Testo"))
		if cosa["sotto"] != "":
			var sotto := Stile.testo_centrato(cosa["sotto"], "TestoPiccolo")
			if cosa["tipo"] == "elemento":
				sotto.add_theme_color_override("font_color", Stile.C_NOME_DEL_GUADAGNO)
			v.add_child(sotto)
		fila.add_child(v)
	return fila


func _immagine_della_cosa(cosa: Dictionary) -> Control:
	var lato := Stile.MISURA_DELLA_COSA_NELLA_FINE * _su()
	match cosa["tipo"]:
		"voce", "copia":
			var forma := FormeDelleVoci.della_voce(cosa["chiave"])
			if not forma.is_empty():
				var immagine := ImmagineDellaVoce.new(forma)
				immagine.custom_minimum_size = lato
				return immagine
		"altre":
			var piu := Button.new()
			piu.flat = true
			piu.focus_mode = Control.FOCUS_NONE
			piu.text = "+"
			piu.add_theme_font_size_override("font_size", Stile.CARATTERE_DEL_NOME_DELLA_FINE)
			piu.custom_minimum_size = lato
			piu.pressed.connect(apri_il_foglio)
			return piu
	var disegno := Control.new()
	disegno.custom_minimum_size = lato
	disegno.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if cosa["tipo"] == "elemento":
		var tassello := Stile.testo_centrato(cosa["nome"], "NomeDellaFine")
		tassello.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		tassello.grow_horizontal = Control.GROW_DIRECTION_BOTH
		tassello.grow_vertical = Control.GROW_DIRECTION_BOTH
		tassello.modo = TestoConTasselli.Modo.INTERO
		disegno.add_child(tassello)
	else:
		# Un processo completato, o una voce senza disegno: un anello a facce.
		disegno.draw.connect(func():
			var c := disegno.size / 2.0
			disegno.draw_colored_polygon(_poligono(c, c.y * 0.8, 8), Stile.C_SECONDO.darkened(0.35))
			disegno.draw_colored_polygon(_poligono(c, c.y * 0.45, 8), Stile.C_PANNELLO))
	return disegno


## La riga dell'achievement (R-COS-2032): la stella a quattro punte, il nome, il contorno, il premio solo se e
## metallicita.
func _achievement(a: Dictionary) -> HBoxContainer:
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELL_ACHIEVEMENT_DELLA_FINE)
	var stella := Control.new()
	stella.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stella.custom_minimum_size = Vector2.ONE * Stile.LATO_DELLA_STELLA_DELL_ACHIEVEMENT
	stella.draw.connect(func(): _stella_a_quattro_punte(stella))
	riga.add_child(stella)
	var v := _colonna(Stile.SPAZIO_NEL_TESTO_DELL_ACHIEVEMENT)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var nome: String = a["nome"]
	if a["altri"] > 0:
		nome += " · e altri %d" % a["altri"]
	v.add_child(Stile.testo(nome, "Testo"))
	if a["premio"] != "":
		v.add_child(Stile.testo(a["premio"], "Testo"))
	if a["contorno"] != "":
		v.add_child(Stile.testo(a["contorno"], "TestoPiccolo"))
	riga.add_child(v)
	return riga


static func _stella_a_quattro_punte(c: Control) -> void:
	var m := c.size / 2.0
	var r := minf(m.x, m.y)
	var colori := [Color("#ffe084"), Color("#dab957"), Color("#b69b50"), Color("#ffdb71")]
	for i in 4:
		var punta := m + Vector2.from_angle(PI / 2.0 * i) * r
		var prima := m + Vector2.from_angle(PI / 2.0 * i - PI / 4.0) * r * 0.3
		var dopo := m + Vector2.from_angle(PI / 2.0 * i + PI / 4.0) * r * 0.3
		c.draw_colored_polygon(PackedVector2Array([m, prima, punta]), colori[i])
		c.draw_colored_polygon(PackedVector2Array([m, punta, dopo]), colori[(i + 1) % 4])


## La strada verso il capitolo dopo (R-COS-2033): la barra o i posti; un tocco dice quali.
func _strada(s: Dictionary) -> VBoxContainer:
	var v := _colonna(Stile.SPAZIO_NELLA_STRADA_DELLA_FINE)
	var bottone := Button.new()
	bottone.flat = true
	bottone.focus_mode = Control.FOCUS_NONE
	bottone.custom_minimum_size = Vector2(0, Stile.MISURA_DEL_TOCCO)
	var riga := HBoxContainer.new()
	riga.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	riga.alignment = BoxContainer.ALIGNMENT_CENTER
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_BARRA_DELLA_STRADA)
	riga.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var titolo := Stile.testo(s["titolo"], "Testo")
	titolo.modo = TestoConTasselli.Modo.INTERO
	# Scritta, barra, numeri e posti sulla stessa linea (R-COS-2033): il testo al centro dell'altezza, come gli altri.
	titolo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	riga.add_child(titolo)
	if s["serve"] > 0.0:
		var barra := Control.new()
		# In punti della pagina, e non fissa: con la scala al 130 per cento (oggi nascosta, R-GEN-495) una barra di 240
		# spingerebbe i numeri fuori dalla riga.
		barra.custom_minimum_size = Stile.MISURA_DELLA_BARRA_DELLA_STRADA * Vector2(_su(), 1.0)
		barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var quota: float = clampf(s["ora"] / s["serve"], 0.0, 1.0)
		barra.draw.connect(func():
			Stile.disegna_una_barra(barra, Rect2(Vector2.ZERO, barra.size), quota, Stile.C_SECONDO, Stile.C_TASSELLO))
		riga.add_child(barra)
		var quanto := Stile.testo("%s di %s" % [NumeroGrande.da(floorf(s["ora"])).testo(),
			NumeroGrande.da(s["serve"]).testo()], "TestoPiccolo")
		quanto.modo = TestoConTasselli.Modo.INTERO
		quanto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		riga.add_child(quanto)
	else:
		for fatto in s["posti"]:
			var posto := Control.new()
			posto.custom_minimum_size = Vector2.ONE * Stile.LATO_DEL_POSTO_DELLA_STRADA
			posto.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			posto.mouse_filter = Control.MOUSE_FILTER_IGNORE
			posto.draw.connect(func():
				var punti := _poligono(posto.size / 2.0, posto.size.x / 2.0, 6)
				if fatto:
					posto.draw_colored_polygon(punti, Stile.C_SECONDO)
				else:
					for i in punti.size():
						posto.draw_dashed_line(punti[i], punti[(i + 1) % punti.size()], Stile.C_SPENTO, 2.0, 5.0))
			riga.add_child(posto)
	bottone.add_child(riga)
	v.add_child(bottone)
	var frase := Stile.testo_centrato(s["frase"], "TestoPiccolo")
	# Senza barra ne posti la frase e tutto cio che c'e da dire; con la barra piena dice che cosa manca ancora.
	frase.visible = s["posti"].is_empty() and s["ora"] >= s["serve"]
	v.add_child(frase)
	bottone.pressed.connect(func(): frase.visible = not frase.visible)
	return v


# ---------- la pagina del capitolo (R-COS-2041) ----------

func _pagina_del_capitolo(c: Dictionary) -> Control:
	var tutto := Control.new()
	tutto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var buio := ColorRect.new()
	# Quasi pieno: sotto restano i bottoni della pagina, e non devono leggersi accanto ad Avanti.
	buio.color = Color(0.02, 0.027, 0.05, 0.975)
	buio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tutto.add_child(buio)
	var margine := MarginContainer.new()
	margine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lato in ["margin_left", "margin_right"]:
		margine.add_theme_constant_override(lato, Stile.MARGINE_DELLA_PAGINA_DEL_CAPITOLO)
	margine.add_theme_constant_override("margin_top", int(Stile.margine_alto(get_viewport()) + Stile.MARGINE_SOPRA_IL_CAPITOLO))
	margine.add_theme_constant_override("margin_bottom", Stile.MARGINE_SOTTO_LA_FINE)
	tutto.add_child(margine)
	var v := _colonna(Stile.SPAZIO_TRA_I_PEZZI_DELLA_FINE)
	margine.add_child(v)
	var sopra := Stile.testo_centrato(c["sopra"], "NomeDelGuadagno")
	v.add_child(sopra)
	v.add_child(Stile.testo_centrato(c["nome"], "NomeDellaFine"))
	if c["frase"] != "":
		v.add_child(Stile.testo_centrato(c["frase"], "RigaDellaFine"))
	var scorre := ScrollContainer.new()
	scorre.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scorre.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var dentro := _colonna(Stile.SPAZIO_TRA_LE_RIGHE_DEL_CAPITOLO)
	dentro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scorre.add_child(dentro)
	v.add_child(scorre)
	if c["numero"] == 2:
		dentro.add_child(_le_tre_masse())
	for riga in c["righe"]:
		dentro.add_child(Stile.testo(riga, "RigaDellaFine"))
	var avanti := Stile.bottone("Avanti")
	avanti.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DEL_BOTTONE_DELLA_FINE)
	BottoneAFacce.vesti(avanti, BottoneAFacce.Veste.AVORIO)
	avanti.pressed.connect(chiudi_il_capitolo)
	v.add_child(avanti)
	return tutto


func chiudi_il_capitolo() -> void:
	if _capitolo == null:
		return
	contenuto["capitolo_visto"] = true
	_capitolo.queue_free()
	_capitolo = null


## Le tre masse del capitolo 2 e che cosa lascia ognuna (R-COS-2041).
func _le_tre_masse() -> Control:
	var v := _colonna(Stile.SPAZIO_TRA_LE_MASSE)
	for riga in [["Molto massiccia", "un buco nero", ColoriDegliOggetti.MOLTO_MASSICCIA, 56.0, "buco nero"],
			["Di massa intermedia", "una nana bianca", ColoriDegliOggetti.GIGANTE_ROSSA, 40.0, "nana bianca"],
			[Classi.NUBE["nome"], "una nana bruna", ColoriDegliOggetti.NANA_BRUNA, 30.0, "nana bruna"]]:
		var h := HBoxContainer.new()
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		var sinistra := _colonna(Stile.SPAZIO_NELLA_MASSA)
		sinistra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sinistra.add_child(_palla(riga[2], riga[3]))
		sinistra.add_child(Stile.testo_centrato(riga[0], "TestoPiccolo"))
		h.add_child(sinistra)
		var freccia := Control.new()
		freccia.mouse_filter = Control.MOUSE_FILTER_IGNORE
		freccia.custom_minimum_size = Stile.MISURA_DELLA_FRECCIA_DELLE_MASSE
		freccia.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		freccia.draw.connect(func():
			var m := freccia.size / 2.0
			freccia.draw_line(m - Vector2(32, 0), m + Vector2(32, 0), Stile.C_FRECCIA, 4.0)
			freccia.draw_polyline(PackedVector2Array([m + Vector2(16, -14), m + Vector2(32, 0), m + Vector2(16, 14)]),
				Stile.C_FRECCIA, 4.0))
		h.add_child(freccia)
		var destra := _colonna(Stile.SPAZIO_NELLA_MASSA)
		destra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var resto := Control.new()
		resto.mouse_filter = Control.MOUSE_FILTER_IGNORE
		resto.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DEL_DISEGNO_DELLE_MASSE)
		var tipo: String = riga[4]
		resto.draw.connect(func():
			var c := resto.size / 2.0
			if tipo == "buco nero":
				resto.draw_colored_polygon(_poligono(c, 46.0, 12), COLORI_DEL_RESTO["anello"])
				resto.draw_colored_polygon(_poligono(c, 33.0, 12), COLORI_DEL_RESTO["ombra"])
			else:
				resto.draw_colored_polygon(_poligono(c, 26.0 if tipo == "nana bianca" else 28.0, 9),
					ColoriDegliOggetti.NANA_BIANCA if tipo == "nana bianca" else ColoriDegliOggetti.NANA_BRUNA))
		destra.add_child(resto)
		destra.add_child(Stile.testo_centrato(riga[1], "TestoPiccolo"))
		h.add_child(destra)
		v.add_child(h)
	return v


func _palla(colore: Color, raggio: float) -> Control:
	var palla := Control.new()
	palla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	palla.custom_minimum_size = Vector2(0, Stile.ALTEZZA_DEL_DISEGNO_DELLE_MASSE)
	palla.draw.connect(func():
		var c := palla.size / 2.0
		palla.draw_colored_polygon(_poligono(c, raggio, 11), colore.darkened(0.2))
		palla.draw_colored_polygon(_poligono(c - Vector2(raggio, raggio) * 0.18, raggio * 0.68, 9), colore)
		palla.draw_colored_polygon(_poligono(c - Vector2(raggio, raggio) * 0.3, raggio * 0.3, 7), colore.lightened(0.35)))
	return palla


# ---------- Tutta la run (R-COS-2026) ----------

func apri_il_foglio() -> void:
	if _foglio != null or stato != Stato.FINE:
		return
	_foglio = Control.new()
	_foglio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fuori := Button.new()
	fuori.flat = true
	fuori.focus_mode = Control.FOCUS_NONE
	fuori.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fuori.pressed.connect(_chiudi_il_foglio)
	_foglio.add_child(fuori)
	var lastra := Control.new()
	lastra.anchor_right = 1.0
	lastra.anchor_top = Stile.CIMA_DEL_FOGLIO_DELLA_RUN
	lastra.anchor_bottom = 1.0
	var roccia := StileDiPietra.roccia(Stile.C_FOGLIO_DELLE_IMPOSTAZIONI, Stile.SEME_DI_TUTTA_LA_RUN)
	lastra.draw.connect(func(): lastra.draw_style_box(roccia, Rect2(Vector2.ZERO, lastra.size)))
	lastra.theme = Stile.tema_del_foglio()
	_foglio.add_child(lastra)
	var margine := MarginContainer.new()
	margine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lato in ["margin_left", "margin_right"]:
		margine.add_theme_constant_override(lato, Stile.MARGINE_DEL_FOGLIO_DELLA_RUN)
	margine.add_theme_constant_override("margin_top", Stile.MARGINE_SOPRA_IL_FOGLIO_DELLA_RUN)
	margine.add_theme_constant_override("margin_bottom", Stile.MARGINE_SOTTO_IL_FOGLIO_DELLA_RUN)
	lastra.add_child(margine)
	var v := _colonna(Stile.SPAZIO_NEL_FOGLIO_DELLA_RUN)
	margine.add_child(v)
	v.add_child(Finestre.testa_con_la_x(Stile.testo("Tutta la run", "Titolo"), _chiudi_il_foglio))
	var scorre := ScrollContainer.new()
	scorre.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scorre.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var blocchi := _colonna(Stile.SPAZIO_TRA_I_BLOCCHI_DEL_FOGLIO)
	blocchi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scorre.add_child(blocchi)
	v.add_child(scorre)
	for b in contenuto["tutta"]:
		_blocco(blocchi, b)
	add_child(_foglio)


func _chiudi_il_foglio() -> void:
	if _foglio != null:
		_foglio.queue_free()
		_foglio = null


static func _blocco(colonna: VBoxContainer, b: Dictionary) -> void:
	match b["tipo"]:
		"righe":
			for riga in b["righe"]:
				var h := HBoxContainer.new()
				var nome := Stile.testo(riga[0], "Testo")
				nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				nome.add_theme_color_override("font_color", Stile.C_RIGA_DELLA_FINE)
				h.add_child(nome)
				var valore := Stile.testo(riga[1], "Testo")
				valore.modo = TestoConTasselli.Modo.INTERO
				h.add_child(valore)
				colonna.add_child(h)
		"titolo":
			colonna.add_child(Stile.testo(b["testo"], "ForteDellaFine"))
		"testo":
			colonna.add_child(Stile.testo(b["testo"], "Testo"))
		"tabella":
			colonna.add_child(Stile.testo(b["testo"], "Testo"))
			colonna.add_child(ElencoDegliElementi.testa([b["testa"]]))
			for riga in b["righe"]:
				var h := HBoxContainer.new()
				h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				h.add_child(Stile.cella(Nomi.elemento(riga[0]), "", 2.4))
				h.add_child(Stile.cella(riga[1], "", 1.0, true))
				colonna.add_child(h)
		"achievement":
			colonna.add_child(Stile.testo(b["testo"], "Testo"))
			if b["contorno"] != "":
				var contorno := Stile.testo(b["contorno"], "TestoPiccolo")
				contorno.add_theme_color_override("font_color", Stile.C_SPENTO)
				colonna.add_child(contorno)
