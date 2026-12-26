class_name VistaStella
extends Control
## La vista stella della Run a due viste (R-COS-1967, R-COS-1968, R-COS-1972, R-COS-2091): il numero nel cuore, le
## scorte sotto la stella, la freccia che porta agli strati con quanti acquisti sono pronti, il Banco a sinistra e il
## Disco a destra. Finche il cuore non e pieno sul cuore c'e solo il numero, e la riga di quanto si otterrebbe adesso sta
## sotto la stella (R-COS-2112). Legge la partita e non fa conti (R-GEN-327).

## Il tocco sulle scorte chiede l'elenco degli elementi, quello sul bottone Disco la sua scheda.
signal apri_elenco
signal apri_disco
## La fila in basso, con le scorte sopra, e diventata piu alta o piu bassa.
signal fila_cambiata

## L'altezza della fila in basso: la freccia con il suo invito, il Banco e il Disco.
const ALTEZZA_DELLA_FILA := 92.0
const LARGHEZZA_DELLA_FRECCIA := 240.0
const LARGHEZZA_DEI_BOTTONI := 128.0
## Quanti elementi con un effetto, che non pagano generatori, stanno sotto la stella uno per uno: di piu diventano un
## conto solo ("✦ 23 elementi"), perche le scorte non salgano sopra la stella. L'elenco li ha tutti, con gli effetti in cima.
const EFFETTI_IN_VISTA := 3

var ui: Interfaccia
var partita: Partita
var freccia := Button.new()
var scorte := Button.new()
var _file_delle_scorte := HFlowContainer.new()
var _banco: Button
var _pallino_del_banco: Control
var _etichetta_della_spinta := Label.new()
var disco: Button
var _cuore := VBoxContainer.new()
var _grande := TestoConTasselli.nuovo("", "NumeroDelCuore", TestoConTasselli.Modo.INTERO)
## La seconda riga del cuore: il nome della fine, sul cuore quando e pieno (R-COS-2091).
var _piccolo := TestoConTasselli.nuovo("", "RunDettaglio", TestoConTasselli.Modo.A_CAPO)
## La stessa riga finche il cuore non e pieno, sotto la stella sopra le scorte (R-COS-2112).
var _sotto_la_stella := TestoConTasselli.nuovo("", "RunDettaglio", TestoConTasselli.Modo.INTERO)
## Il nome della fine da scrivere sul cuore (vuoto finche non e pieno), il raggio del cuore a schermo, e per che cosa
## righe e grandezza del nome sono state scelte l'ultima volta.
var _nome_della_fine := ""
var _raggio_del_cuore := 0.0
var _nome_scelto_per := []
## Dove stava la camera l'ultima volta che l'ha detto: [posizione, strati, punti dello schermo per punto del disegno].
var _camera := [0.0, 1, 1.0]
var _invito := ""
var _pronti := 0
## Il fondo dello spazio libero, dove finisce la fila in basso.
var _fondo := 0.0
## Quanto spazio prendono, dal fondo in su, la fila e le scorte che si vedono.
var alta_la_fila := 0.0


func _init(l_interfaccia: Interfaccia) -> void:
	ui = l_interfaccia
	partita = ui.partita
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cuore.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cuore.add_theme_constant_override("separation", 0)
	_piccolo.add_theme_color_override("font_color", Stile.C_FONDO)
	for t in [_grande, _piccolo]:
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.contorno = Stile.CONTORNO_SUL_CUORE
		_cuore.add_child(t)
	add_child(_cuore)
	_sotto_la_stella.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sotto_la_stella.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sotto_la_stella.visible = false
	add_child(_sotto_la_stella)

	_senza_lastra(scorte)
	_file_delle_scorte.alignment = FlowContainer.ALIGNMENT_CENTER
	# Tra una coppia e l'altra almeno 28 punti: con i 3 di stacco del tassello sono 31 (R-COS-2046).
	_file_delle_scorte.add_theme_constant_override("h_separation", Stile.SPAZIO_TRA_LE_SCORTE)
	_file_delle_scorte.add_theme_constant_override("v_separation", Stile.SPAZIO_TRA_LE_FILE_DELLE_SCORTE)
	_file_delle_scorte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_file_delle_scorte.minimum_size_changed.connect(_disponi_la_fila, CONNECT_DEFERRED)
	scorte.add_child(_file_delle_scorte)
	scorte.pressed.connect(func(): apri_elenco.emit())
	add_child(scorte)

	_senza_lastra(freccia)
	freccia.draw.connect(_disegna_la_freccia)
	freccia.pressed.connect(func(): ui.camera_della_run.vai(1.0))
	add_child(freccia)

	_banco = _bottone_piccolo("Banco")
	_banco.pressed.connect(ui.apri_il_banco)
	_pallino_del_banco = Barra._pallino()
	_banco.add_child(_pallino_del_banco)
	# L'azzurro dice la spinta (R-GEN-476); la forma e quella di una pietra, come i bottoni.
	var fondo_della_spinta := StileDiPietra.pietra(StileDiPietra.facce_di(Stile.C_SPINTA))
	fondo_della_spinta.set_content_margin_all(Stile.MARGINE_DELLA_SPINTA)
	_etichetta_della_spinta.add_theme_stylebox_override("normal", fondo_della_spinta)
	_etichetta_della_spinta.add_theme_color_override("font_color", Stile.C_SU_SPINTA)
	_etichetta_della_spinta.add_theme_font_size_override("font_size", Stile.CARATTERE_PICCOLO)
	_etichetta_della_spinta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_etichetta_della_spinta.visible = false
	add_child(_etichetta_della_spinta)
	disco = _bottone_piccolo("Disco")
	disco.pressed.connect(func(): apri_disco.emit())
	# La scritta del Disco cambia con la polvere: il bottone si allarga, e va rimesso dentro lo schermo.
	disco.minimum_size_changed.connect(_disponi_la_fila, CONNECT_DEFERRED)

	# Il dito che trascina da un bottone muove la camera (R-COS-1958).
	for b in [scorte, freccia, _banco, disco]:
		b.gui_input.connect(func(e): ui.trascina_da_un_bottone(b, e))


func _senza_lastra(b: Button) -> void:
	b.focus_mode = Control.FOCUS_NONE
	for stato in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(stato, StyleBoxEmpty.new())


## Banco e Disco: pietre blu a facce, come gli altri bottoni (R-COS-2050).
func _bottone_piccolo(scritta: String) -> Button:
	var b := Stile.bottone(scritta)
	BottoneAFacce.vesti(b, BottoneAFacce.Veste.BLU)
	b.add_theme_font_size_override("font_size", Stile.CARATTERE_DELLA_RUN)
	b.custom_minimum_size = Vector2(LARGHEZZA_DEI_BOTTONI, Stile.MISURA_DEL_TOCCO)
	add_child(b)
	return b


## "solida" e vero con la stella in 3D a schermo: senza (l'innesco, la nube) non ci sono ne il cuore ne la freccia.
func aggiorna(solida: bool) -> void:
	freccia.visible = solida
	_cuore.visible = solida
	var con_la_riga := solida and not partita.avviso
	if _sotto_la_stella.visible != con_la_riga:
		_sotto_la_stella.visible = con_la_riga
		# Il testo si scrive qui sotto: la riga si mette al suo posto dopo.
		_disponi_la_fila.call_deferred()
	_aggiorna_le_scorte()
	_banco.visible = Banco.aperto(partita)
	_pallino_del_banco.visible = partita.banco.una_si_puo_fare(partita)
	var spinta := Interfaccia.testo_della_spinta(partita)
	_etichetta_della_spinta.visible = spinta != "" and _banco.visible
	if _etichetta_della_spinta.text != spinta:
		_etichetta_della_spinta.text = spinta
		_etichetta_della_spinta.reset_size()
		_disponi_la_fila()
	# Il disco dal capitolo 5 (R-COS-1968); nella run del Sole la sua scheda e sempre aperta, senza bottone.
	disco.visible = partita.capitolo() >= 5 and not partita.e_la_run_del_sole
	if disco.visible:
		var d := partita.disco
		disco.text = "Disco · %s" % SchedaDelleZone._numero(d.polvere_disponibile()) if d.attivo else "Disco"
	if not solida:
		# Nella run del Sole, senza la stella in 3D, la scena finisce sopra la fila: la sua altezza si tiene aggiornata.
		if partita.e_la_run_del_sole:
			_disponi_la_fila()
		return
	_pronti = StratiDellaRun.acquisti_pronti(partita)
	var invito := invito_della_freccia(_pronti)
	if invito != _invito:
		_invito = invito
		_disponi_la_fila()
	Stile.ridisegna_se_cambia(freccia, [_pronti, _invito, _posto_dell_invito()])
	var grande := TestoDelCuore.grande(partita)
	if grande != _grande.text:
		_grande.text = grande
		# Numero e nome hanno il bordo del colore del cuore: si leggono anche dove la cupola, oscillando, li lascia fuori.
		var cuore := StellaSolida.colore_del_cuore({"pieno": partita.avviso,
			"cuore": StratiDellaRun.quota_del_cuore(partita)})
		_grande.colore_del_contorno = cuore
		_piccolo.colore_del_contorno = cuore
	var piccolo := TestoDelCuore.piccolo(partita)
	_piccolo.visible = partita.avviso
	_nome_della_fine = piccolo if partita.avviso else ""
	_adatta_il_nome()
	_sotto_la_stella.text = "" if partita.avviso else piccolo


## Che cosa dice la freccia in fondo (R-COS-1968).
static func invito_della_freccia(pronti: int) -> String:
	if pronti == 0:
		return "Entra negli strati"
	if pronti == 1:
		return "Un acquisto pronto"
	return "%d acquisti pronti" % pronti


func _aggiorna_le_scorte() -> void:
	var paganti := StratiDellaRun.scorte(partita)
	var con_effetto := ElencoDegliElementi.elementi_con_effetto(EffettiDegliElementi.nella_run(partita))
	var solo_effetto: Array = con_effetto.filter(func(e): return not e in paganti)
	var elementi := paganti.duplicate()
	if solo_effetto.size() <= EFFETTI_IN_VISTA:
		elementi.append_array(solo_effetto)
	var testi := []
	for e in elementi:
		var scritta := "%s " % ElencoDegliElementi.SEGNO_DELL_EFFETTO if e in con_effetto else ""
		scritta += Nomi.numero(e)
		if e in paganti:
			scritta += " " + partita.disponibile(e).testo()
		testi.append(scritta)
	if solo_effetto.size() > EFFETTI_IN_VISTA:
		testi.append("%s %d elementi" % [ElencoDegliElementi.SEGNO_DELL_EFFETTO, solo_effetto.size()])
	if _file_delle_scorte.get_child_count() != testi.size():
		Stile.svuota(_file_delle_scorte)
		for i in testi.size():
			var nuovo := TestoConTasselli.nuovo("", "ScorteSottoLaStella", TestoConTasselli.Modo.INTERO)
			nuovo.stacco_dopo_il_tassello = Stile.STACCO_TRA_TASSELLO_E_SCORTA
			nuovo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_file_delle_scorte.add_child(nuovo)
	for i in testi.size():
		(_file_delle_scorte.get_child(i) as TestoConTasselli).text = testi[i]
	scorte.visible = not testi.is_empty()


## Mette la fila in basso, che finisce a "fondo".
func disponi(fondo: float) -> void:
	_fondo = fondo
	_disponi_la_fila()


func _disponi_la_fila() -> void:
	if not is_inside_tree():
		return
	var larghezza := get_viewport().get_visible_rect().size.x
	var y := _fondo - ALTEZZA_DELLA_FILA
	var font := Stile.carattere_dei_titoli()
	var larga := maxf(LARGHEZZA_DELLA_FRECCIA,
		font.get_string_size(_invito, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_DELLE_SCORTE).x + Stile.SPAZIO_AI_LATI_DELL_INVITO)
	freccia.size = Vector2(larga, ALTEZZA_DELLA_FILA)
	freccia.position = Vector2((larghezza - larga) / 2.0, y)
	var lato := minf(Stile.MARGINE_DELLA_RUN, maxf((larghezza - larga) / 2.0 - LARGHEZZA_DEI_BOTTONI, Stile.MARGINE_MINIMO_DEI_BOTTONI_DELLA_RUN))
	var alto_dei_bottoni := y + (ALTEZZA_DELLA_FILA - Stile.MISURA_DEL_TOCCO) / 2.0
	_banco.size = Vector2(LARGHEZZA_DEI_BOTTONI, Stile.MISURA_DEL_TOCCO)
	_banco.position = Vector2(lato, alto_dei_bottoni)
	disco.size = Vector2(LARGHEZZA_DEI_BOTTONI, Stile.MISURA_DEL_TOCCO)
	# Con una scritta lunga il bottone e piu largo della sua misura minima.
	disco.position = Vector2(larghezza - lato - disco.size.x, alto_dei_bottoni)
	# L'etichetta della spinta sta sopra il Banco.
	_etichetta_della_spinta.position = Vector2(lato, alto_dei_bottoni - _etichetta_della_spinta.size.y - Stile.SPAZIO_SOTTO_LA_SPINTA)
	var larghezza_delle_scorte := larghezza - 2.0 * Stile.MARGINE_DELLA_RUN
	_file_delle_scorte.position = Vector2.ZERO
	_file_delle_scorte.size = Vector2(larghezza_delle_scorte, 0.0)
	var alte := maxf(_file_delle_scorte.get_combined_minimum_size().y, Stile.MISURA_DEL_TOCCO)
	_file_delle_scorte.position.y = (alte - _file_delle_scorte.get_combined_minimum_size().y) / 2.0
	scorte.size = Vector2(larghezza_delle_scorte, alte)
	scorte.position = Vector2(Stile.MARGINE_DELLA_RUN, y - alte - Stile.SPAZIO_SOTTO_LE_SCORTE)
	if _etichetta_della_spinta.visible:
		scorte.position.y = minf(scorte.position.y, _etichetta_della_spinta.position.y - alte - Stile.SPAZIO_SOTTO_LE_SCORTE)
	# La riga sotto la stella sta sopra le scorte e la spinta, al centro.
	var sopra_le_scorte := y
	for pezzo: Control in [scorte, _etichetta_della_spinta]:
		if pezzo.visible:
			sopra_le_scorte = minf(sopra_le_scorte, pezzo.position.y)
	_sotto_la_stella.size = Vector2(larghezza_delle_scorte, 0.0)
	_sotto_la_stella.position = Vector2(Stile.MARGINE_DELLA_RUN,
		sopra_le_scorte - _sotto_la_stella.get_combined_minimum_size().y)
	var cima := _fondo
	for pezzo: Control in [scorte, freccia, _banco, disco, _etichetta_della_spinta, _sotto_la_stella]:
		if pezzo.visible:
			cima = minf(cima, pezzo.position.y)
	if not is_equal_approx(alta_la_fila, _fondo - cima):
		alta_la_fila = _fondo - cima
		fila_cambiata.emit()


## Quanto si vede il numero nel cuore, da 0 a 1.
func attenua_il_cuore(quanto: float) -> void:
	_cuore.modulate.a = quanto


## Il nome della fine sta nel cuore di adesso: va a capo e si rimpicciolisce quanto serve (R-COS-1994). Si rifa solo se
## cambiano il nome, il cuore o il numero.
func _adatta_il_nome() -> void:
	if _nome_della_fine == "" or _raggio_del_cuore <= 0.0:
		_nome_scelto_per = []
		_piccolo.text = _nome_della_fine
		return
	var numero := _grande.get_theme_font_size("font_size")
	var per := [_nome_della_fine, floori(_raggio_del_cuore), numero, _camera[1]]
	if per == _nome_scelto_per:
		return
	_nome_scelto_per = per
	var scelta := nome_nel_cuore(_nome_della_fine, _piccolo.get_theme_font("font"), _contorni_attorno_al_numero(), numero)
	_piccolo.add_theme_font_size_override("font_size", scelta["misura"])
	_piccolo.text = scelta["testo"]


## Cio che del cuore si vede a tutti e due gli estremi dell'oscillazione, tremore compreso, in punti dello schermo dal
## posto delle scritte.
func _contorni_attorno_al_numero() -> Array:
	var t: float = _camera[0]
	var strati: int = _camera[1]
	var su: float = _camera[2]
	var al_posto := Transform2D(Vector2(su, 0), Vector2(0, su), -CameraDellaStella.posto_del_numero(t, strati) * su)
	var di_lato := deg_to_rad(CameraDellaStella.OSCILLAZIONE + StellaSolida.TREMORE)
	return CameraDellaStella.contorni_del_cuore(t, strati, di_lato).map(
		func(punti: PackedVector2Array) -> PackedVector2Array: return al_posto * punti)


## Le righe del nome e la grandezza delle lettere con cui sta dentro tutti i "contorni", sotto un numero scritto a
## "numero": dalle lettere della Run in giu fino alle piu piccole che si leggono, su una riga o con una parola per riga.
## Dove non ci sta nemmeno cosi restano le piu piccole, e le fa leggere il bordo chiaro.
static func nome_nel_cuore(nome: String, font: Font, contorni: Array, numero: int) -> Dictionary:
	var a_capo := nome.replace(" ", "\n")
	for misura in range(Stile.CARATTERE_DELLA_RUN, Stile.CARATTERE_MINIMO - 1, -1):
		for testo: String in [nome, a_capo]:
			if _sta_nei_contorni(testo.split("\n"), font, misura, contorni, numero):
				return {"testo": testo, "misura": misura}
	return {"testo": a_capo, "misura": Stile.CARATTERE_MINIMO}


## Quanto e alto cio che si vede sul cuore: dalla cima delle cifre del numero alla base dell'ultima riga del nome.
static func _altezza_della_pila(numero: int, font: Font, misura: int, righe: int) -> float:
	return (TestoConTasselli.ALTEZZA_DELLE_CIFRE * (numero + misura) + Stile.STACCO_TRA_NUMERO_E_NOME
		+ font.get_height(misura) * (righe - 1))


static func _sta_nei_contorni(righe: PackedStringArray, font: Font, misura: int, contorni: Array, numero: int) -> bool:
	var lettere := TestoConTasselli.ALTEZZA_DELLE_CIFRE * misura
	# La base della prima riga, con la pila centrata sul posto delle scritte.
	var prima := (-_altezza_della_pila(numero, font, misura, righe.size()) / 2.0
		+ TestoConTasselli.ALTEZZA_DELLE_CIFRE * numero + Stile.STACCO_TRA_NUMERO_E_NOME + lettere)
	for i in righe.size():
		var meta := font.get_string_size(righe[i], HORIZONTAL_ALIGNMENT_LEFT, -1, misura).x / 2.0
		var base := prima + i * font.get_height(misura)
		for angolo: Vector2 in [Vector2(-meta, base - lettere), Vector2(meta, base - lettere), Vector2(-meta, base),
				Vector2(meta, base)]:
			var fuori := angolo + angolo.normalized() * Stile.MARGINE_DEL_NOME_NEL_CUORE
			for contorno_: PackedVector2Array in contorni:
				if not Geometry2D.is_point_in_polygon(fuori, contorno_):
					return false
	return true


## La freccia: un angolo verso l'alto, come il dito che trascina per entrare negli strati (scelta di design), e sotto
## quanti acquisti sono pronti; arancio se ce n'e.
func _disegna_la_freccia() -> void:
	var colore := Stile.C_PRONTO if _pronti > 0 else Stile.C_FRECCIA
	var mezzo := freccia.size.x / 2.0
	freccia.draw_polyline(PackedVector2Array([Vector2(mezzo - 28.0, 34.0), Vector2(mezzo, 14.0),
		Vector2(mezzo + 28.0, 34.0)]), colore, 7.0, true)
	var font := Stile.carattere_dei_titoli()
	var corpo := Stile.CARATTERE_DELLE_SCORTE
	var largo := font.get_string_size(_invito, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x
	# Con la scala grande la scritta tra il Banco e il Disco non ci sta: si rimpicciolisce quanto serve.
	var posto := _posto_dell_invito()
	if largo > posto:
		corpo = floori(corpo * posto / largo)
		largo = font.get_string_size(_invito, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x
	freccia.draw_string(font, Vector2(mezzo - largo / 2.0, 76.0), _invito, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo, colore)


## Quanto puo essere larga la scritta sotto la freccia, che sta in mezzo: fino al bottone piu vicino che si vede.
func _posto_dell_invito() -> float:
	var centro := freccia.position.x + freccia.size.x / 2.0
	var meta := get_viewport().get_visible_rect().size.x / 2.0
	if _banco.visible:
		meta = minf(meta, centro - _banco.position.x - _banco.size.x)
	if disco.visible:
		meta = minf(meta, disco.position.x - centro)
	return maxf(2.0 * meta - Stile.STACCO_DELL_INVITO_DAI_BOTTONI, 1.0)


## Segue la camera: il numero sta sul cuore, dove dice posto_del_numero (R-COS-1995, R-COS-2048), e la vista sfuma
## entrando negli strati.
## "su" porta i punti del disegno sullo schermo.
func segui(t: float, strati: int, su: float) -> void:
	var quanto := 1.0 - smoothstep(0.0, 0.4, t)
	modulate.a = quanto
	visible = quanto > 0.01
	var centro := CameraDellaStella.posto_del_numero(t, strati) * su
	_raggio_del_cuore = CameraDellaStella.cuore_a_schermo(t, strati)[1] * su
	_camera = [t, strati, su]
	_adatta_il_nome()
	var misura := Vector2(2.0 * _raggio_del_cuore, 0.0)
	_cuore.size = Vector2(minf(misura.x, Stile.LARGHEZZA_MASSIMA_DEL_CUORE), 0.0)
	_posa_il_cuore_al_centro(centro)


## Le scritte del cuore al centro "centro". Con il nome conta cio che si vede, dalla cima delle cifre alla base
## dell'ultima riga, e il nome si stringe al numero: nei cuori piccoli ogni punto serve (R-COS-1994).
func _posa_il_cuore_al_centro(centro: Vector2) -> void:
	var stacco := 0
	var mezzo := 0.0
	if _piccolo.visible:
		var cifre := _grande.get_theme_font("font")
		var grande := _grande.get_theme_font_size("font_size")
		var font := _piccolo.get_theme_font("font")
		var misura := _piccolo.get_theme_font_size("font_size")
		var sopra_il_nome := font.get_ascent(misura) - TestoConTasselli.ALTEZZA_DELLE_CIFRE * misura
		stacco = roundi(Stile.STACCO_TRA_NUMERO_E_NOME - cifre.get_descent(grande) - sopra_il_nome)
		var cima := cifre.get_ascent(grande) - TestoConTasselli.ALTEZZA_DELLE_CIFRE * grande
		mezzo = cima + _altezza_della_pila(grande, font, misura, _piccolo.text.count("\n") + 1) / 2.0
	if _cuore.get_theme_constant("separation") != stacco:
		_cuore.add_theme_constant_override("separation", stacco)
	if not _piccolo.visible:
		mezzo = _cuore.get_combined_minimum_size().y / 2.0
	_cuore.position = centro - Vector2(_cuore.size.x / 2.0, mezzo)
