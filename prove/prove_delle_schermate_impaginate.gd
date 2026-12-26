extends "res://prove/base_delle_prove.gd"
## Le schermate della barra montate in una finestra e scorse, fotogramma per fotogramma. Le altre prove le costruiscono
## senza scena, dove Godot non impagina: un giro senza fine tra la misura di un pezzo e il suo contenuto, come quello che
## bloccava l'albero, con loro passa. Qui si conta quante volte ogni nodo cambia misura in un fotogramma.
##
## "await" ferma la funzione finche non arriva il segnale scritto dopo: con prove.process_frame si aspetta il fotogramma
## dopo, dove Godot fa i conti dell'impaginazione. Il lanciatore e base_delle_prove.gd aspettano la prova che lo usa.

## Da quanti cambi di misura di un nodo in un fotogramma e un giro senza fine: impaginare ne fa pochi.
const CAMBI_DEL_GIRO := 20

var _schermata: Schermata
## Quante volte ogni nodo ha cambiato misura nel fotogramma di adesso, e il primo trovato in un giro ("" nessuno).
var _cambi := {}
var _in_giro := ""


func prova_delle_schermate_impaginate() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	var scala := finestra.content_scale_factor
	var fotogrammi := Engine.max_fps
	var a_risparmio := OS.low_processor_usage_mode
	# Senza il tetto dei fotogrammi del gioco, che qui farebbe solo aspettare.
	Engine.max_fps = 0
	OS.low_processor_usage_mode = false
	finestra.size = Vector2i(720, 1600)
	finestra.content_scale_factor = 1.0
	AlberoDisegnato.dimentica_il_visto()
	await prove.process_frame
	# Dal riepilogo e durante la run la testa dell'albero ha righe diverse, e il blocco c'era solo dal riepilogo.
	for al_reset in [true, false]:
		await _albero_ai_confini(al_reset)
	var finestre := Finestre.new()
	var partita := _partita_piena()
	for schermata in [SchermataTavola.new(partita), SchermataAlbum.new(partita), SchermataRagnatela.new(partita),
			SchermataFuturo.new(partita)]:
		await _scorri_la_schermata(schermata)
	finestre.free()
	await _tocco_su_una_fascia_di_futuro()
	AlberoDisegnato.dimentica_il_visto()
	finestra.size = misura
	finestra.content_scale_factor = scala
	Engine.max_fps = fotogrammi
	OS.low_processor_usage_mode = a_risparmio


## La discesa passata su ogni confine tra due zone, un punto per volta, in giu e in su: li il nome in testa cambia.
func _albero_ai_confini(al_reset: bool) -> void:
	var p := _partita_piena()
	p.al_reset = al_reset
	var s := SchermataAlbero.new(p)
	await _monta(s)
	var albero := s.albero
	var punti := []
	var confini := 0
	for i in range(1, ZoneDellAlbero.ZONE.size()):
		var confine := ZoneDellAlbero.cima(i) - albero.alto_visibile() * SchermataAlbero.DOVE_SI_GUARDA_LA_ZONA
		if confine > albero.scorrimento_massimo():
			continue
		confini += 1
		for passo in range(-8, 9):
			punti.append(confine + passo)
	var ritorno := punti.duplicate()
	ritorno.reverse()
	for punto in punti + ritorno:
		if _in_giro != "":
			break
		_cambi.clear()
		albero.mossa = true
		albero.scorri_a(punto)
		await prove.process_frame
	controlla(confini == ZoneDellAlbero.ZONE.size() - 1, "la discesa piena arriva a tutti i confini: %d" % confini)
	controlla(_in_giro == "", "albero, al_reset %s: nessun giro senza fine scorrendo ai confini: %s" % [al_reset, _in_giro])
	_smonta()


## Una schermata con lo scorrimento comune, scorsa da cima a fondo.
func _scorri_la_schermata(s: Schermata) -> void:
	await _monta(s)
	var barra := s._scorri.get_v_scroll_bar()
	for y in range(0, int(barra.max_value) + 100, 100):
		if _in_giro != "":
			break
		_cambi.clear()
		s._scorri.scroll_vertical = y
		await prove.process_frame
	var nome: String = s.get_script().get_global_name()
	controlla(s.size.x > 0.0 and s.corpo.size.y > 0.0, "%s e impaginata: %s" % [nome, s.corpo.size])
	controlla(_in_giro == "", "%s: nessun giro senza fine scorrendo: %s" % [nome, _in_giro])
	_smonta()


## Un dito che si alza dove si e posato apre la fascia di Futuro, e la riga intera delle tappe si legge; un dito
## trascinato la lascia chiusa (R-COS-2080).
func _tocco_su_una_fascia_di_futuro() -> void:
	var p := Partita.new()
	p.finale.aperto = true
	var riga := String(TestiDelFinale.TAPPE[1]["riga"])
	var s := SchermataFuturo.new(p)
	await _monta(s)
	for trascinato in [true, false]:
		var fascia: Control = s.corpo.get_child(0)
		var dove := fascia.get_global_rect().position + Vector2(300, 60)
		for premuto in [true, false]:
			var evento := InputEventMouseButton.new()
			evento.button_index = MOUSE_BUTTON_LEFT
			evento.pressed = premuto
			evento.position = dove + (Vector2(0, 120) if trascinato and not premuto else Vector2.ZERO)
			evento.global_position = evento.position
			prove.root.push_input(evento, true)
		await prove.process_frame
		var scritte := s.corpo.find_children("*", "TestoConTasselli", true, false).map(func(t): return t.text)
		controlla((riga in scritte) != trascinato,
			"fascia di Futuro, dito %s: %s" % ["trascinato" if trascinato else "fermo", "chiusa" if trascinato else "aperta"])
	_smonta()


## Mette la schermata nella finestra, come il gioco, e da adesso conta i cambi di misura dei suoi nodi.
func _monta(s: Schermata) -> void:
	_schermata = s
	_in_giro = ""
	_cambi.clear()
	prove.root.add_child(s)
	# find_children con owned falso trova anche i nodi creati dal codice.
	for nodo in [s] + s.find_children("*", "Control", true, false):
		nodo.resized.connect(_al_cambio_di_misura.bind(nodo))
	s.aggiorna()
	await prove.process_frame
	await prove.process_frame


func _al_cambio_di_misura(nodo: Control) -> void:
	_cambi[nodo] = _cambi.get(nodo, 0) + 1
	if _cambi[nodo] != CAMBI_DEL_GIRO or _in_giro != "":
		return
	_in_giro = "%s ha cambiato misura %d volte in un fotogramma" % [nodo, CAMBI_DEL_GIRO]
	# Il giro si rifa dentro lo stesso fotogramma e non finirebbe. Fuori dalla scena i contenitori smettono di impaginare;
	# call_deferred mette l'uscita in coda dietro i conti del giro, senza aspettare il fotogramma dopo.
	prove.root.remove_child.call_deferred(_schermata)


func _smonta() -> void:
	_schermata.free()
	_schermata = null
	_cambi.clear()


## Una partita con tutti i nodi dell'albero comprati: la discesa intera, con tutti i suoi confini.
func _partita_piena() -> Partita:
	var p := Partita.new()
	p.prologo = Prologo.gia_fatto(false)
	for n in Albero.NODI_DELL_ALBERO:
		p.albero.livelli[n["id"]] = maxi(1, Albero.livello_massimo(n["id"]))
	# Le zone si sono gia viste accendere: niente passaggi animati.
	p.passaggi_visti.append_array(AlberoDegliElementi.NODI_DEI_PASSAGGI)
	return p
