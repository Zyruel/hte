extends "res://prove/base_delle_prove.gd"
## Le prove della Run in 3D (prompt 139): la camera e il gesto (camera_della_stella.gd), che cosa mostra la stella
## (logica/strati_della_run.gd), il tocco che conta l'istante in cui il dito scende, e la camera 3D del solido
## (stella_solida.gd), che deve cadere dove dicono i conti.


func _partita_accesa() -> Partita:
	var p := Partita.new()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	return p


func prova_delle_due_posizioni() -> void:
	var lontana := CameraDellaStella.parametri(0.0)
	var vicina := CameraDellaStella.parametri(1.0)
	controlla(lontana["centro"].distance_to(Vector2(360, 772)) < 0.01 and vicina["centro"].distance_to(Vector2(-40, 756)) < 0.01,
		"nella vista stella il centro sta a (360, 772), negli acquisti a (-40, 756): la stella esce a sinistra")
	controlla(vicina["inclinazione"] == 0.0 and vicina["giro"] == 0.0, "negli acquisti la stella e di fronte")
	controlla(vicini(rad_to_deg(lontana["inclinazione"]), 11.5) and vicini(rad_to_deg(lontana["giro"]), 28.6),
		"nella vista stella l'apertura guarda in alto di 11,5 gradi e a destra di 28,6")
	for strati in [1, 3, 6]:
		var c := CameraDellaStella.centro_e_raggio(0.0, strati)
		var d := CameraDellaStella.centro_e_raggio(1.0, strati)
		controlla(absf(c[1] - 272.0) < 0.5 and absf(d[1] - 380.0) < 0.5,
			"con %d strati il raggio e 272 da lontano e 380 agli acquisti: %.1f e %.1f" % [strati, c[1], d[1]])
		controlla(vicini(CameraDellaStella.altezza_dello_strato(strati) * strati + CameraDellaStella.bordi(1.0, strati)[strati],
			CameraDellaStella.APERTURA, 1e-5), "con %d strati gli strati e il cuore riempiono l'apertura" % strati)
	controlla(vicini(rad_to_deg(CameraDellaStella.oscillazione(4.0)), 5.0)
		and absf(CameraDellaStella.oscillazione(16.0)) < 0.001, "oscilla di 5 gradi, in 16 secondi")


## Negli acquisti il filo di ogni riga parte dal suo strato: dentro la stella, nello schermo, uno sotto l'altro. Nella
## vista stella il numero sta sulla cima della cupola, dentro la stella.
func prova_dei_posti_nella_vista_strati() -> void:
	for strati in [1, 3, 6]:
		var y := 0.0
		var stella := CameraDellaStella.centro_e_raggio(1.0, strati)
		for i in strati + 1:
			var p := CameraDellaStella.punto_della_riga(i, strati)
			# L'ultima e del cuore, che sta in mezzo: puo partire poco sopra lo strato prima.
			controlla((p.y > y or i == strati) and p.x > 0.0 and p.distance_to(stella[0]) < float(stella[1]),
				"con %d strati la riga %d parte da dentro la stella, sotto quella prima: %s" % [strati, i, p])
			y = p.y
		stella = CameraDellaStella.centro_e_raggio(0.0, strati)
		var cima := CameraDellaStella.cima_del_cuore(0.0, strati)
		controlla(cima.distance_to(stella[0]) < stella[1] * 0.5, "il numero sta dentro la stella: %s" % cima)


## Con gli spessori della stella che invecchia (R-COS-2389): da lontano ogni bordo va in parte al suo spessore, da vicino
## gli strati sono alti uguali, e l'apertura non cambia. Il numero e il cerchio del cuore seguono il cuore.
func prova_dei_bordi_con_gli_spessori() -> void:
	var apertura := CameraDellaStella.APERTURA
	var vera := CameraDellaStella.PARTE_VERA
	var spessori := PackedFloat32Array([0.5, 0.2])
	var uguali := CameraDellaStella.bordi(0.0, 2, PackedFloat32Array())
	var lontani := CameraDellaStella.bordi(0.0, 2, spessori)
	controlla(vicini(lontani[0], apertura, 1e-5) and vicini(lontani[1], lerpf(uguali[1], apertura * 0.5, vera), 1e-5)
			and vicini(lontani[2], lerpf(uguali[2], apertura * 0.3, vera), 1e-5),
		"da lontano i bordi vanno verso il loro spessore, e il cuore e cio che resta: %s" % [lontani])
	var vicino := CameraDellaStella.bordi(1.0, 2, spessori)
	controlla(vicino == uguali, "da vicino gli strati sono alti uguali: %s" % [vicino])
	var mezzo := CameraDellaStella.bordi(0.5, 2, spessori)
	controlla(vicini(mezzo[2], (lontani[2] + vicino[2]) / 2.0, 1e-5), "a meta strada il bordo e a meta: %s" % [mezzo])
	var grande := CameraDellaStella.cuore_a_schermo(0.0, 2)
	CameraDellaStella.spessori_di_adesso = spessori
	var piccolo := CameraDellaStella.cuore_a_schermo(0.0, 2)
	CameraDellaStella.spessori_di_adesso = PackedFloat32Array()
	controlla(vicini(piccolo[1] / grande[1], lontani[2] / uguali[2], 1e-5),
		"il cerchio del cuore e grande quanto il cuore: %s e %s" % [piccolo, grande])


## Un colore e uno spessore nuovi arrivano in 3 secondi, senza rifare la forma; con le animazioni ridotte, e per una
## stella nuova, subito.
func prova_del_passaggio_della_stella_che_invecchia() -> void:
	var solida := StellaSolida.new()
	prove.root.add_child(solida)
	await prove.process_frame
	var p := _partita_accesa()
	p.classe = Classi.INTERMEDIA
	p.prodotto["elio"] = NumeroGrande.zero()
	p.livelli[1] = 1
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	var superficie: MeshInstance3D = solida.pezzi()[0]
	var forma := superficie.mesh
	var pelle: ShaderMaterial = superficie.material_override
	var nata := ColoriDegliOggetti.STELLA_APPENA_NATA_INTERMEDIA
	controlla(_colore_dello_shader(pelle).is_equal_approx(nata), "la prima volta il colore arriva subito")
	# Con l'elio al prezzo della fusione e gigante, e con il cuore pieno di carbonio gli strati si stringono.
	var prezzo := p.costo(Partita.FUSIONE_DELL_ELIO, 1)
	p.prodotto["elio"] = prezzo
	p.prodotto[p.prodotto_di_fine_vita()] = NumeroGrande.da(p.soglia_di_fine_vita())
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	controlla(solida.pezzi()[0] == superficie and superficie.mesh == forma and _colore_dello_shader(pelle).is_equal_approx(nata),
		"un colore nuovo non rifa la forma, e non salta")
	# Mentre si gioca la stella continua a crescere, e la si ridice quattro volte al secondo: i 3 secondi non
	# ripartono a ogni piccolo cambio. Qui l'elio sale dal 97 al 100 per cento del prezzo, e il colore d'arrivo con lui.
	var dove := CameraDellaStella.new()
	var meta: Color
	for passo in 31:
		p.prodotto["elio"] = prezzo.per(0.97 + passo * 0.001)
		solida.mostra(StratiDellaRun.stato_del_disegno(p))
		solida.inquadra(dove, Vector2(720, 1484), 0.1, false)
		if passo == 14:
			meta = _colore_dello_shader(pelle)
	controlla(_quasi_uguali(meta, nata.lerp(ColoriDegliOggetti.SOLE, 0.5)),
		"a meta dei 3 secondi il colore e a meta: %s" % meta.to_html(false))
	controlla(_quasi_uguali(_colore_dello_shader(pelle), ColoriDegliOggetti.SOLE), "dopo 3 secondi e arancio")
	var strati := solida.spessori()
	controlla(strati.size() == 2 and vicini(strati[0] + strati[1], 1.0 - 0.56, 1e-2),
		"e il cuore ha il suo spessore: %s" % [strati])
	# A passaggio finito un cambio piccolo arriva subito, senza aspettare un passo del disegno.
	p.prodotto["elio"] = prezzo.per(0.97)
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	controlla(not _colore_dello_shader(pelle).is_equal_approx(ColoriDegliOggetti.SOLE),
		"a passaggio finito il cambio piccolo si vede subito")
	# Una stella nuova, o le animazioni ridotte: subito.
	p.numero_run += 1
	p.prodotto["elio"] = NumeroGrande.zero()
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	controlla(_colore_dello_shader(pelle).is_equal_approx(nata), "una stella nuova prende subito il suo colore")
	p.prodotto["elio"] = prezzo
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	solida.inquadra(dove, Vector2(720, 1484), 0.1, true)
	controlla(_colore_dello_shader(pelle).is_equal_approx(ColoriDegliOggetti.SOLE),
		"con le animazioni ridotte al primo passo")
	# Chi riparte da qui a meta di un passaggio, come la fine della run, vede la stella di adesso.
	p.avviso = true
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	for passo in 15:
		solida.inquadra(dove, Vector2(720, 1484), 0.1, false)
	var altra := StellaSolida.new()
	prove.root.add_child(altra)
	await prove.process_frame
	altra.mostra(StratiDellaRun.stato_del_disegno(p))
	altra.mostra_come_era(JSON.parse_string(JSON.stringify(solida.aspetto_di_adesso())))
	var adesso := _colore_dello_shader(solida.pezzi()[0].material_override)
	var sua := _colore_dello_shader(altra.pezzi()[0].material_override)
	controlla(altra.quanti_strati() == solida.quanti_strati() and _quasi_uguali(sua, adesso)
			and not _quasi_uguali(sua, ColoriDegliOggetti.GIGANTE_ROSSA),
		"la stella di adesso, a meta del passaggio: %s e %s" % [sua.to_html(false), adesso.to_html(false)])
	altra.queue_free()
	solida.queue_free()


func _colore_dello_shader(m: ShaderMaterial) -> Color:
	var v: Vector3 = m.get_shader_parameter("colore_pieno")
	return Color(v.x, v.y, v.z)


## Uguali a meno di due livelli su 255 per canale: i bersagli sono arrotondati al livello.
func _quasi_uguali(a: Color, b: Color) -> bool:
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b))) <= 2.0 / 255.0


## Le schegge partono da dove gli strati sono a schermo, con gli spessori del momento e non con quelli uguali (R-COS-2099).
func prova_delle_schegge_al_loro_raggio() -> void:
	var solida := StellaSolida.new()
	prove.root.add_child(solida)
	await prove.process_frame
	var p := _partita_accesa()
	for k in [1, 2, 3]:
		p.livelli[k] = 1
	var stato := PaginaDellaFine.stato_della_stella(p)
	solida.mostra(stato)
	solida.inquadra(CameraDellaStella.new(), Vector2(720, 1484), 0.0, true)
	var raggi := CameraDellaStella.bordi(0.0, solida.quanti_strati(), solida.spessori())
	SchegeDellaStella.rompi(solida, stato)
	var guardati := 0
	for pezzo: MeshInstance3D in solida.pezzi():
		if not String(pezzo.name).begins_with("Strato"):
			continue
		var k := int(String(pezzo.name).trim_prefix("Strato"))
		var fuori := 0.0
		var dentro := INF
		for v: Vector3 in (pezzo.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			fuori = maxf(fuori, Vector2(v.x, v.y).length())
			dentro = minf(dentro, Vector2(v.x, v.y).length())
		guardati += 1
		controlla(vicini(fuori / StellaSolida.UNITA, raggi[k - 1], 1e-3) and vicini(dentro / StellaSolida.UNITA, raggi[k], 1e-3),
			"le schegge dello strato %d vanno da %s a %s: %s e %s" % [k, raggi[k], raggi[k - 1],
			dentro / StellaSolida.UNITA, fuori / StellaSolida.UNITA])
	controlla(guardati == solida.quanti_strati(), "ogni strato ha le sue schegge")
	solida.queue_free()


func prova_del_gesto() -> void:
	var c := CameraDellaStella.new()
	c.premi(1000.0)
	controlla(not c.muovi(985.0) and not c.lascia() and c.posizione == 0.0, "sotto i 16 punti e un tocco")
	c.premi(1000.0)
	controlla(c.muovi(880.0) and vicini(c.posizione, 0.2), "600 punti di trascinamento fanno tutto il percorso")
	controlla(c.lascia() and c.destinazione == 1.0, "fatto un quinto del percorso la camera prosegue")
	c.avanza(0.25)
	controlla(c.si_muove() and c.posizione > 0.2 and c.posizione < 1.0, "a meta del mezzo secondo e per strada")
	c.avanza(0.3)
	controlla(not c.si_muove() and c.posizione == 1.0, "dopo mezzo secondo e arrivata agli strati")
	c.premi(500.0)
	c.muovi(600.0)
	controlla(c.lascia() and c.destinazione == 1.0, "meno di un quinto verso la stella: torna agli strati")
	c.avanza(1.0)
	c.premi(500.0)
	c.muovi(700.0)
	c.lascia()
	c.avanza(1.0)
	controlla(c.posizione == 0.0, "scorrendo in giu di un terzo torna alla stella")
	c.premi(1000.0)
	c.muovi(100.0)
	controlla(c.posizione == 1.0, "oltre gli strati la camera non va")
	c.lascia()
	# Un tocco mentre la camera va: si ferma sotto il dito, e riparte da li verso dove andava.
	c = CameraDellaStella.new()
	c.vai(1.0)
	c.avanza(0.1)
	var ferma := c.posizione
	c.premi(300.0)
	c.avanza(0.2)
	controlla(c.posizione == ferma, "con il dito giu la camera sta ferma")
	controlla(not c.lascia() and c.destinazione == 1.0, "alzato il dito senza trascinare, va dove andava")
	c.avanza(1.0)
	controlla(c.posizione == 1.0, "e ci arriva")


func prova_degli_strati_della_run() -> void:
	var p := _partita_accesa()
	var s := StratiDellaRun.stato(p)
	controlla(s["strati"].size() == 1 and s["strati"][0]["k"] == 1,
		"una stella appena accesa ha lo strato della prima fusione")
	controlla(not s["gas"] and s["cuore"] == 0.0 and not s["ferma"], "senza livelli niente disco e il cuore e vuoto")
	p.livelli[0] = 27
	p.livelli[1] = 3
	s = StratiDellaRun.stato(p)
	controlla(s["gas"], "con l'Accrescimento c'e il disco del gas")
	controlla(s["strati"].size() == 2 and s["strati"][0]["acceso"] and s["strati"][1]["k"] == 2,
		"con un livello della prima fusione compare lo strato dell'elio")
	p.prodotto[p.prodotto_di_fine_vita()] = NumeroGrande.da(p.soglia_di_fine_vita() / 2.0)
	controlla(vicini(StratiDellaRun.stato(p)["cuore"], 0.5), "a meta della soglia il cuore e pieno a meta")
	p.prodotto[p.prodotto_di_fine_vita()] = NumeroGrande.da(p.soglia_di_fine_vita() * 3.0)
	controlla(StratiDellaRun.stato(p)["cuore"] == 1.0, "oltre la soglia il cuore resta pieno")


## La camera del solido e una Camera3D con il punto di fuga spostato: deve far cadere i punti dove dicono i conti, che
## servono alle righe, al numero del cuore e agli eventi.
func prova_della_camera_del_solido() -> void:
	var finestra := SubViewport.new()
	finestra.size = Vector2i(720, 1484)
	finestra.own_world_3d = true
	var solida := StellaSolida.new()
	finestra.add_child(solida)
	prove.root.add_child(finestra)
	await prove.process_frame
	var p := _partita_accesa()
	p.livelli[0] = 5
	p.livelli[1] = 5
	p.livelli[2] = 5
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	var strati := solida.quanti_strati()
	for t in [0.0, 0.5, 1.0]:
		var dove := CameraDellaStella.new()
		dove.posizione = t
		solida.inquadra(dove, Vector2(720, 1484), 0.0, true)
		for punto in [Vector3.ZERO, Vector3(300, 900, -116), Vector3(-700, 200, 0)]:
			var conti: Vector2 = CameraDellaStella.proietta(punto, CameraDellaStella.parametri(t))["punto"]
			var vero := solida.camera.unproject_position(solida.punto_nel_mondo(punto))
			controlla(vero.distance_to(conti) < 1.0,
				"a %.1f il punto %s cade dove dicono i conti: %s e %s" % [t, punto, vero, conti])
	controlla(solida.centro_e_raggio_a_schermo(CameraDellaStella.new(), Vector2(360, 800))[1] < 143.0,
		"su uno schermo largo la meta la stella e la meta")
	finestra.queue_free()


func _premuto_o_alzato(y: float, premuto: bool) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = premuto
	e.position = Vector2(360, y)
	return e


func _mosso(y: float) -> InputEventMouseMotion:
	var e := InputEventMouseMotion.new()
	e.position = Vector2(360, y)
	return e


## Il cablaggio del gesto nell'interfaccia vera: trascinare muove la camera e non tocca la stella, toccare la tocca
## quando il dito si alza.
func prova_del_gesto_sulla_stella() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := _partita_accesa()
	p.albero.livelli["tocco_gas"] = 1
	p.compra(0, 3)
	p.compra(1, 2)
	var finestre := Finestre.new()
	finestre._finestra.visible = false
	var ui := Interfaccia.new(p, finestre)
	ui.camera_della_run = CameraDellaStella.new()
	finestra.add_child(ui)
	await prove.process_frame
	ui.aggiorna()
	controlla(ui.stella_solida_in_vista() and ui._la_run is RunADueViste,
		"a stella accesa la Run in 3D ha le due viste")
	var su := ui.get_viewport().get_visible_rect().size.x / CameraDellaStella.LARGHEZZA
	# Un Array, perche le funzioni scritte qui dentro copiano le variabili semplici.
	var toccate := [0]
	p.stella_toccata.connect(func(_esito): toccate[0] += 1)
	# Un tocco sul cielo in alto, fuori dalla stella: e il gas.
	ui._gesto_sulla_stella(_premuto_o_alzato(100 * su, true))
	controlla(ui.stella_premuta and ui.zona_premuta == Tocco.GAS and toccate[0] == 0,
		"con il dito giu la stella non e ancora toccata")
	ui._gesto_sulla_stella(_premuto_o_alzato(100 * su, false))
	controlla(toccate[0] == 1 and not ui.stella_premuta, "il tocco parte quando il dito si alza")
	ui._gesto_sulla_stella(_premuto_o_alzato(690 * su, true))
	controlla(ui.zona_premuta == Tocco.STELLA, "al centro si tocca la stella")
	ui._gesto_sulla_stella(_mosso(400 * su))
	controlla(not ui.stella_premuta and ui.camera_della_run.posizione > 0.4, "trascinando si muove la camera")
	ui._gesto_sulla_stella(_premuto_o_alzato(400 * su, false))
	controlla(toccate[0] == 1 and ui.camera_della_run.destinazione == 1.0, "un trascinamento non e un tocco")
	ui.camera_della_run = CameraDellaStella.new()
	# Il dito alzato dopo l'accensione: il gesto non l'ha visto scendere, e non e un tocco.
	ui.zona_premuta = Tocco.GAS
	ui._gesto_sulla_stella(_premuto_o_alzato(100 * su, false))
	controlla(toccate[0] == 1, "senza il dito sceso sul gesto non parte nessun tocco")
	# Il dito fermo: il suo tocco parte al momento della prima ripetizione, una volta sola. Sul cielo, perche al centro
	# della stella con il solo nodo del gas un tocco non da niente.
	ui._gesto_sulla_stella(_premuto_o_alzato(100 * su, true))
	ui.conta_il_tenuto(0.1)
	controlla(toccate[0] == 1, "prima di un quarto di secondo il tocco aspetta")
	ui.conta_il_tenuto(0.2)
	ui.conta_il_tenuto(0.3)
	ui._gesto_sulla_stella(_premuto_o_alzato(100 * su, false))
	controlla(toccate[0] == 2, "tenendo premuto il tocco del dito parte una volta sola: %d" % toccate[0])
	# Il resto del tenere premuto non passa alla pressione dopo: un tocco breve resta un tocco solo.
	p.tocco.tocchi_tenuti = 0.8
	ui._gesto_sulla_stella(_premuto_o_alzato(100 * su, true))
	ui.conta_il_tenuto(0.1)
	p.tieni_premuto(0.1, ui.zona_premuta)
	ui._gesto_sulla_stella(_premuto_o_alzato(100 * su, false))
	controlla(toccate[0] == 3, "un tocco breve dopo un tenere premuto conta una volta: %d" % (toccate[0] - 2))
	ui.queue_free()
	finestre.queue_free()
	finestra.size = misura


func _punto_premuto(punto: Vector2, premuto: bool) -> InputEventMouseButton:
	var e := _premuto_o_alzato(0.0, premuto)
	e.position = punto
	return e


func _punto_mosso(punto: Vector2) -> InputEventMouseMotion:
	var e := _mosso(0.0)
	e.position = punto
	return e


## Il dito scende sul punto "da", passa per "passi" posti lungo un arco di "giro" radianti attorno al centro, e si alza.
func _gira_il_dito(ui: Interfaccia, centro: Vector2, raggio: float, giro: float, passi: int) -> void:
	ui._gesto_sulla_stella(_punto_premuto(centro + Vector2(0.0, raggio), true))
	for i in passi:
		ui._gesto_sulla_stella(_punto_mosso(centro + Vector2(0.0, raggio).rotated(giro * (i + 1) / passi)))
	ui._gesto_sulla_stella(_punto_premuto(centro + Vector2(0.0, raggio).rotated(giro), false))


## A 60 fotogrammi al secondo la stella si muove e il disco gira a ogni fotogramma, con passi tutti uguali (R-COS-2431).
## Con le animazioni ridotte stanno fermi tutti e due.
func prova_del_moto_a_ogni_fotogramma() -> void:
	var solida := StellaSolida.new()
	prove.root.add_child(solida)
	await prove.process_frame
	var p := _partita_accesa()
	# L'Accrescimento, che ha il disco di gas.
	p.compra(0, 1)
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	solida.mostra_tocco(0.0, true)
	var dove := CameraDellaStella.new()
	var gas: ShaderMaterial = solida._disco.material_override
	for ferma in [false, true]:
		solida.inquadra(dove, Vector2(720, 1484), 1.0 / 60.0, ferma)
		var mosse := 0
		var passi := []
		var posa := solida._corpo.transform
		var secondi: float = gas.get_shader_parameter("secondi")
		for i in 120:
			solida.inquadra(dove, Vector2(720, 1484), 1.0 / 60.0, ferma)
			mosse += int(solida._corpo.transform != posa)
			posa = solida._corpo.transform
			passi.append(gas.get_shader_parameter("secondi") - secondi)
			secondi = gas.get_shader_parameter("secondi")
		var passo := 0.0 if ferma else 1.0 / 60.0
		controlla(vicini(passi.min(), passo, 1e-6) and vicini(passi.max(), passo, 1e-6),
			"il gas va avanti di passi uguali: da %s a %s" % [passi.min(), passi.max()])
		controlla(mosse == 0 if ferma else mosse > 110, "in due secondi la stella si muove %d volte" % mosse)
	solida.queue_free()


## La scritta del bonus sta accanto all'arco, e sopra il suo estremo quando li finirebbe sotto la barra (R-GEN-485).
func prova_del_posto_della_scritta_del_bonus() -> void:
	var fine := Vector2(600.0, 500.0)
	controlla(ToccoASchermo.posto_della_scritta(fine, 900.0) == fine + Vector2(14.0, 8.0), "con posto, accanto")
	var sopra := ToccoASchermo.posto_della_scritta(fine, 505.0)
	controlla(sopra.y < fine.y and sopra.y <= 495.0 and vicini(sopra.x, fine.x), "vicino alla barra, sopra: %s" % sopra)


## Dal bordo dritto attraverso il centro: li l'angolo salta di mezzo giro, e il giro si perde.
func _attraversa_il_centro(ui: Interfaccia, centro: Vector2, raggio: float) -> void:
	ui._gesto_sulla_stella(_punto_premuto(centro + Vector2(0.0, raggio), true))
	for i in 40:
		ui._gesto_sulla_stella(_punto_mosso(centro + Vector2(0.0, raggio * (1.01 - 2.0 * (i + 1) / 40.0))))
	controlla(ui.partita.tocco.parte_del_giro() < 0.1, "attraversare il centro non fa giro: %s" % ui.partita.tocco.parte_del_giro())
	ui._gesto_sulla_stella(_punto_premuto(centro - Vector2(0.0, raggio), false))
	# Mezzo giro, dritto per il centro e di nuovo mezzo giro dalla stessa parte: non e un giro attorno alla stella.
	ui._gesto_sulla_stella(_punto_premuto(centro + Vector2(0.0, raggio), true))
	for volta in 2:
		for i in 30:
			ui._gesto_sulla_stella(_punto_mosso(centro + Vector2(0.0, raggio).rotated(PI * (i + 1) / 30.0)))
		for i in 30:
			ui._gesto_sulla_stella(_punto_mosso(centro + Vector2(0.0, raggio * (2.0 * (i + 1) / 30.0 - 1.0))))
	controlla(ui.partita.tocco.calore == 0.0, "due mezzi giri con il centro in mezzo non scaldano")
	# La Run lasciata con il dito giu: l'anello non resta acceso.
	ui.visible = false
	ui._process(0.1)
	controlla(not ui.tocco_a_schermo.sul_bordo and not ui._sul_bordo, "lasciata la Run il giro si perde")
	ui.visible = true


## Uno, tre giri e i mezzi giri sul bordo (R-COS-2324, R-COS-2325).
func _prove_del_giro(ui: Interfaccia, centro: Vector2, raggio: float) -> void:
	var p := ui.partita
	# Un giro a meta non scalda, nemmeno rifatto: conta il giro intero, senza alzare il dito (R-COS-2324).
	for volta in 3:
		_gira_il_dito(ui, centro, raggio, PI, 30)
	controlla(p.tocco.calore == 0.0 and not ui.tocco_a_schermo._giri_di_prima.is_empty(),
		"mezzo giro non scalda, e la sua fascia si spegne")
	# Gli stessi tre giri a 90 e a 360 posizioni: tre swipe, e il calore e uguale.
	_gira_il_dito(ui, centro, raggio, 3.0 * TAU, 90)
	var a_novanta := p.tocco.calore
	p.tocco.calore = 0.0
	_gira_il_dito(ui, centro, raggio, 3.0 * TAU, 360)
	controlla(vicini(a_novanta, 3.0) and vicini(p.tocco.calore, a_novanta),
		"tre giri sul bordo scaldano di tre blocchi, con 90 passi (%s) come con 360 (%s)" % [a_novanta, p.tocco.calore])


## Con il dito fermo sul bordo l'anello c'e, ma non si ridisegna (R-GEN-320).
func _prove_dell_anello_fermo(ui: Interfaccia, centro: Vector2, raggio: float) -> void:
	var tocco := ui.tocco_a_schermo
	tocco.scia.clear()
	tocco._giri_di_prima.clear()
	ui.partita.tocco.calore = 0.0
	ui._gesto_sulla_stella(_punto_premuto(centro + Vector2(0.0, raggio), true))
	var disegni := [0]
	var conta := func(): disegni[0] += 1
	for i in 3:
		await prove.process_frame
	tocco.draw.connect(conta)
	for i in 4:
		await prove.process_frame
	controlla(tocco._si_gira() and disegni[0] == 0, "con il dito fermo l'anello non si ridisegna: %d" % disegni[0])
	ui._gesto_sulla_stella(_punto_mosso(centro + Vector2(0.0, raggio).rotated(0.2)))
	await prove.process_frame
	await prove.process_frame
	controlla(disegni[0] > 0, "e quando il dito si muove si")
	tocco.draw.disconnect(conta)
	ui._gesto_sulla_stella(_punto_premuto(centro, false))
	tocco.scia.clear()


## Tutti i gesti insieme (R-COS-2140, R-COS-2155, R-COS-2156, R-COS-2325, R-COS-2159): swipe sul bordo, tocco e
## trascinamento sulla stella, gas tenuto e portato, trascinamento nello spazio.
func prova_dei_gesti_del_dito_sulla_stella() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := _partita_accesa()
	p.albero.livelli["tocco_gas"] = 1
	p.albero.livelli["tocco_calore"] = 1
	p.compra(0, 3)
	var finestre := Finestre.new()
	finestre._finestra.visible = false
	var ui := Interfaccia.new(p, finestre)
	ui.camera_della_run = CameraDellaStella.new()
	finestra.add_child(ui)
	await prove.process_frame
	ui.aggiorna()
	var su := ui.punto_del_disegno()
	var cerchio := CameraDellaStella.centro_e_raggio(0.0, StratiDellaRun.stato(p)["strati"].size())
	var centro: Vector2 = cerchio[0] * su
	var raggio: float = cerchio[1] * su
	var toccate := [0]
	p.stella_toccata.connect(func(esito):
		if esito.has("idrogeno"):
			toccate[0] += 1)

	_prove_del_giro(ui, centro, raggio)
	controlla(ui.camera_della_run.posizione == 0.0 and toccate[0] == 0,
		"lo swipe non muove la camera e non raccoglie gas")
	controlla(p.tocco.respira(p.albero) == (p.tocco.calore >= float(Tocco.barra(p.albero)["giallo"])),
		"la stella respira solo dal verde in su")

	# Sul bordo un tocco senza muoversi non scalda e non raccoglie (R-COS-2161).
	p.tocco.calore = 0.0
	ui._gesto_sulla_stella(_punto_premuto(centro + Vector2(0.0, raggio), true))
	ui._gesto_sulla_stella(_punto_premuto(centro + Vector2(0.0, raggio), false))
	controlla(p.tocco.calore == 0.0 and toccate[0] == 0, "un tocco sul bordo non fa niente")
	_attraversa_il_centro(ui, centro, raggio)
	await _prove_dell_anello_fermo(ui, centro, raggio)

	# Dentro la stella, fuori dal bordo e dal cuore: trascinare muove la camera e non scalda.
	var dentro := centro + Vector2(0.0, raggio - (CameraDellaStella.BORDO_DEL_DITO + 8.0) * su)
	controlla(not ui.sul_cuore(dentro / su), "il punto di prova non e sul cuore")
	ui._gesto_sulla_stella(_punto_premuto(dentro, true))
	ui._gesto_sulla_stella(_punto_mosso(dentro - Vector2(0.0, 400.0 * su)))
	controlla(ui.camera_della_run.posizione > 0.4 and p.tocco.calore == 0.0,
		"da dentro la stella il trascinamento muove la camera")
	ui._gesto_sulla_stella(_punto_premuto(dentro - Vector2(0.0, 400.0 * su), false))

	# Dalla vista strati non si scalda, nemmeno girando sul cerchio dove il bordo sta nella vista stella.
	ui.camera_della_run.salta(1)
	_gira_il_dito(ui, centro, raggio, TAU, 60)
	controlla(p.tocco.calore == 0.0, "dalla vista strati non si scalda")

	# Nello spazio, trascinando subito, si muove la camera.
	ui.camera_della_run = CameraDellaStella.new()
	var spazio := Vector2(110.0, 320.0) * su
	ui._gesto_sulla_stella(_punto_premuto(spazio, true))
	ui._gesto_sulla_stella(_punto_mosso(spazio - Vector2(0.0, 300.0 * su)))
	controlla(ui.camera_della_run.posizione > 0.2 and not ui.tocco_a_schermo.porta_il_gas and toccate[0] == 0,
		"chi trascina subito muove la camera")
	ui._gesto_sulla_stella(_punto_premuto(spazio - Vector2(0.0, 300.0 * su), false))

	# Tenuto fermo un quarto di secondo, il dito porta il gas e la camera sta.
	ui.camera_della_run = CameraDellaStella.new()
	ui._gesto_sulla_stella(_punto_premuto(spazio, true))
	ui.conta_il_tenuto(0.26)
	controlla(ui.tocco_a_schermo.porta_il_gas and toccate[0] == 1, "dopo un quarto di secondo porta il gas")
	var via := spazio + Vector2(200.0, -300.0) * su
	ui._gesto_sulla_stella(_punto_mosso(via))
	controlla(ui.camera_della_run.posizione == 0.0 and ui.stella_premuta
		and ui.tocco_a_schermo.dito == via - ui.tocco_a_schermo.position,
		"il gas segue il dito, e la camera non si muove")
	p.tieni_premuto(0.5, ui.zona_premuta)
	controlla(toccate[0] > 1 and not ui.tocco_a_schermo.gas_in_volo.is_empty(), "e intanto continua a cadere")
	ui._gesto_sulla_stella(_punto_premuto(via, false))
	controlla(not ui.tocco_a_schermo.porta_il_gas and not ui.stella_premuta and ui.camera_della_run.posizione == 0.0,
		"alzato il dito il gas non segue piu")

	# Un trascinamento di lato non e un dito fermo: non porta il gas. Un tremito sotto la soglia si.
	for prova: Array in [[CameraDellaStella.SOGLIA * 3.0, false], [CameraDellaStella.SOGLIA * 0.5, true]]:
		ui._gesto_sulla_stella(_punto_premuto(spazio, true))
		ui._gesto_sulla_stella(_punto_mosso(spazio + Vector2(prova[0] * su, 0.0)))
		ui.conta_il_tenuto(0.26)
		controlla(ui.tocco_a_schermo.porta_il_gas == prova[1], "spostato di lato di %s punti" % prova[0])
		ui._gesto_sulla_stella(_punto_premuto(spazio, false))

	# Nella run del Sole non si scalda e l'arco non si disegna (R-COS-2152).
	p.e_la_run_del_sole = true
	controlla(not ui.tocco_a_schermo._attivo(), "nella run del Sole non si disegna il calore")
	ui.queue_free()
	finestre.queue_free()
	finestra.size = misura


## Il gas (R-COS-2157) parte dal dito e arriva sul bordo della stella girando: con la camera negli strati, dove il disco
## non c'e, cade senza girare. Lo swipe lascia una scia che si spegne, e la stella ne prende la luce.
func prova_del_gas_e_della_scia() -> void:
	var stella := {"centro": PittoreDegliEventi.STELLA, "raggio": PittoreDegliEventi.RAGGIO_DELLA_STELLA, "dentro": 0.0,
		"piano": Vector2(PittoreDegliEventi.SCHIACCIATO, PittoreDegliEventi.INCLINATO)}
	var da := Vector2(62.0, 160.0)
	controlla((DisegniDelTocco.caduta(da, 0.0, 0.0, stella)[0] as Vector2).distance_to(da) < 0.01, "il gas parte dal dito")
	var fine: Array = DisegniDelTocco.caduta(da, 1.0, 0.0, stella)
	var sul_bordo: Vector2 = fine[0] - Vector2(180.0, 352.0)
	controlla(absf(Vector2(sul_bordo.x, (sul_bordo.y - sul_bordo.x * PittoreDegliEventi.INCLINATO) / PittoreDegliEventi.SCHIACCIATO).length()
		- PittoreDegliEventi.RAGGIO_CALDO) < 0.01, "e arriva sull'anello caldo del disco")
	var partenza: float = DisegniDelTocco.caduta(da, 0.0, 0.0, stella)[1]
	controlla(fine[1] - partenza > PI / 2.0, "girando attorno alla stella")
	stella["dentro"] = 1.0
	controlla(vicini(DisegniDelTocco.caduta(da, 1.0, 0.0, stella)[1], partenza), "negli strati cade dritto")

	var p := _partita_accesa()
	p.albero.livelli["tocco_gas"] = 1
	p.albero.livelli["tocco_calore"] = 1
	var eventi := EventiASchermo.new(p)
	var tocco := ToccoASchermo.new(p, eventi)
	prove.root.add_child(eventi)
	prove.root.add_child(tocco)
	tocco.centro_della_stella = Vector2(360.0, 690.0)
	tocco.raggio_della_stella = 314.0
	eventi.centro = tocco.centro_della_stella
	eventi.raggio = tocco.raggio_della_stella
	var effetti := {"luci": [], "disco": {}, "onda": 0.0}
	tocco.aggiungi_alla_stella(effetti)
	controlla(effetti["luci"].is_empty() and effetti["disco"].is_empty(), "a riposo la stella non ha luci del dito")
	tocco.lascia_la_scia(0.0, -PI / 2.0)
	controlla(tocco.scia.size() >= 20 and vicini(tocco.scia[-1]["a"], -PI / 2.0), "lo swipe lascia la sua scia fino al dito")
	tocco.aggiungi_alla_stella(effetti)
	controlla(effetti["luci"].size() == 1 and effetti["luci"][0]["dove"].y < 420.0, "e la luce sta sotto il dito, in cima")
	tocco._avanza_i_moti(DisegniDelTocco.VITA_DELLA_SCIA)
	controlla(tocco.scia.is_empty(), "poi si spegne")
	for i in 60:
		tocco.lascia_la_scia(0.001 * i, 0.001)
	controlla(tocco.scia.size() <= 2, "un dito quasi fermo non ammucchia i punti: %d" % tocco.scia.size())
	tocco.scia.clear()
	p.tocco.gonfiore = 5.0
	tocco.lascia_la_scia(0.0, 1.0)
	controlla(tocco.scia.is_empty(), "la stella gonfia non si scalda, e la scia non c'e")
	p.tocco.gonfiore = 0.0
	tocco.gas_in_volo.append({"da": Vector2(120.0, 300.0), "eta": DisegniDelTocco.RACCOLTA + DisegniDelTocco.CADUTA, "livello": 1,
		"seme": 1, "pieno": 1.0})
	effetti = {"luci": [], "disco": {}, "onda": 0.0}
	tocco.aggiungi_alla_stella(effetti)
	controlla(effetti["luci"].size() == 1 and effetti["disco"]["forza"] > 0.3, "il gas che arriva accende la stella e il disco")
	# Un evento che muove gia il disco se lo tiene.
	var suo := {"mossa": MotiDegliEventi.Mossa.URTO, "forza": 0.1}
	effetti = {"luci": [], "disco": suo, "onda": 0.0}
	tocco.aggiungi_alla_stella(effetti)
	controlla(effetti["disco"] == suo, "il disco resta all'evento che lo muove")
	eventi.dietro.free()
	tocco.free()
	eventi.free()


## Il piano del disco su cui si muovono gli eventi (R-COS-2316): con la camera della stella e quello dei disegni, piatto,
## e l'urto del Raggio resta dentro lo schermo; con il disco dei pianeti e la sua ellisse.
func prova_del_piano_degli_eventi() -> void:
	var p := _partita_accesa()
	var eventi := EventiASchermo.new(p)
	eventi.size = Vector2(720.0, 1600.0)
	eventi.centro = Vector2(360.0, 690.0)
	eventi.raggio = 314.0
	eventi.stella_in_3d = true
	eventi.camera_della_stella = {"strati": 6, "su": 720.0 / CameraDellaStella.LARGHEZZA}
	var pittore := PittoreDegliEventi.new()
	eventi.prepara_alla_stella(pittore)
	var destra := pittore.piano(212.0, 0.0)
	var davanti := pittore.piano(212.0, PI / 2.0)
	var dietro := pittore.piano(212.0, -PI / 2.0)
	var mezzo := pittore.piano(0.0, 0.0)
	controlla(vicini((davanti - mezzo).length(), (dietro - mezzo).length(), 0.001),
		"davanti il disco non scende piu di quanto dietro sale")
	controlla(vicini((davanti - mezzo).y / (destra - mezzo).x, PittoreDegliEventi.SCHIACCIATO, 0.001), "ed e schiacciato come nei disegni")
	var urto: Vector2 = pittore.nella_scena(MotiDegliEventi.nucleo_del_raggio(0.3, pittore))
	controlla(urto.x > eventi.size.x / 2.0 and urto.x < eventi.size.x * 0.9, "l'urto del Raggio e nello schermo (%s)" % urto)
	p.disco.attivo = true
	eventi.prepara_alla_stella(pittore)
	var fuori: Vector2 = pittore.nella_scena(pittore.piano(PittoreDegliEventi.RAGGIO_DEL_BORDO, 0.0))
	controlla(vicini(fuori.x - pittore.nella_scena(PittoreDegliEventi.STELLA).x,
		DiscoNellaScena.semiasse(eventi._raggio_della_stella(), 720.0), 0.001), "con i pianeti gli eventi arrivano al bordo del loro disco")
	eventi.dietro.free()
	eventi.free()


## Uno strato nuovo cresce dal bordo del cuore (R-COS-2411): all'inizio i bordi sono quelli di prima, alla fine quelli
## nuovi; con le animazioni ridotte e in una run nuova e subito al suo posto.
func prova_dello_strato_che_cresce() -> void:
	CameraDellaStella.strati_di_prima = 1
	var prima := CameraDellaStella.bordi(1.0, 1, PackedFloat32Array(), 1.0)
	var nato := CameraDellaStella.bordi(1.0, 2, PackedFloat32Array(), 0.0)
	controlla(vicini(nato[0], prima[0]) and vicini(nato[1], prima[1]) and vicini(nato[2], prima[1]),
		"appena nato non prende spazio: %s e %s" % [nato, prima])
	var solida := StellaSolida.new()
	prove.root.add_child(solida)
	await prove.process_frame
	var p := _partita_accesa()
	p.classe = "massiccia"
	for elemento in AlberoDegliElementi.ACCENDE:
		p.albero.livelli[elemento] = 1
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	controlla(solida.crescita() == 1.0, "la stella che compare e gia intera")
	p.livelli[1] = 1
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	controlla(solida.quanti_strati() == 2 and solida.crescita() == 0.0, "lo strato nuovo parte da un filo")
	var dove := CameraDellaStella.new()
	solida.inquadra(dove, Vector2(720, 1484), 0.6, false)
	controlla(vicini(solida.crescita(), 0.5, 1e-3), "a meta del tempo e a meta: %s" % solida.crescita())
	solida.inquadra(dove, Vector2(720, 1484), 0.7, false)
	controlla(solida.crescita() == 1.0, "poi e intero")
	p.livelli[2] = 1
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	solida.inquadra(dove, Vector2(720, 1484), 0.3, false)
	var a_un_quarto := solida.crescita()
	p.livelli[3] = 1
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	controlla(solida.crescita() == a_un_quarto and CameraDellaStella.strati_di_prima == 2,
		"due comprati quasi insieme crescono insieme, senza ricominciare: %s, %s, %s" % [solida.crescita(), a_un_quarto,
		CameraDellaStella.strati_di_prima])
	solida.inquadra(dove, Vector2(720, 1484), 0.0, true)
	controlla(solida.crescita() == 1.0, "con le animazioni ridotte e subito al suo posto")
	CameraDellaStella.crescita_di_adesso = 1.0
	solida.queue_free()


## Il Sole nasce mentre la sua scena si accorcia: parte da dov'e la nube e arriva al posto nuovo (R-COS-2412).
func prova_della_nascita_del_sole() -> void:
	var finestra := SubViewport.new()
	finestra.size = Vector2i(720, 1384)
	prove.root.add_child(finestra)
	var stella := Stella.new()
	finestra.add_child(stella)
	await prove.process_frame
	stella.set_process(false)
	stella.mostra_sole(true)
	stella.mostra(true, 1.0)
	var prima: Array = stella.centro_e_raggio_a_schermo()
	stella.fai_nascere_il_sole()
	stella.va_verso(Vector2(360, 300), 0.8)
	stella._avanza_la_nascita(0.001)
	controlla(stella._camera.unproject_position(stella._sole.global_position).distance_to(prima[0]) < 2.0, "parte da dov'era")
	stella._avanza_la_nascita(NascitaDellaStella.STRETTA + 0.2)
	controlla(stella._camera.unproject_position(stella._sole.global_position).distance_to(Vector2(360, 300)) < 2.0,
		"stretta la nube, e arrivato: %s" % stella._camera.unproject_position(stella._sole.global_position))
	stella._avanza_la_nascita(NascitaDellaStella.DURATA)
	controlla(not stella.sta_nascendo() and stella._sole.position == Vector3.ZERO
		and vicini(stella._sole.scale.x, Stella.GRANDEZZA_DEL_SOLE, 1e-4),
		"alla fine e il Sole di sempre")
	finestra.queue_free()


## La nube diventa la stella (R-COS-2412): parte da dov'era, la stella cresce e alla fine e la stella di sempre. Il
## punto dello spazio che cade in un pixel e quello vero, anche con il punto di fuga spostato.
func prova_della_nascita_dalla_nube() -> void:
	var finestra := SubViewport.new()
	finestra.size = Vector2i(720, 1484)
	prove.root.add_child(finestra)
	var solida := StellaSolida.new()
	finestra.add_child(solida)
	await prove.process_frame
	var p := _partita_accesa()
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	var dove := CameraDellaStella.new()
	var misura := Vector2(720, 1484)
	solida.inquadra(dove, misura, 0.0, false)
	for punto in [Vector2(360, 700), Vector2(80, 1200)]:
		var torna := solida.camera.unproject_position(solida._nel_mondo(punto))
		controlla(torna.distance_to(punto) < 0.5, "il punto %s torna a %s" % [punto, torna])
	var nube := GasInVolo.nube(Stella.RAGGIO_DELLA_NUBE, Stella.COLORI_DELLA_NUBE, 11)
	solida.nasci(nube, Vector2(300, 900), 200.0, Basis.IDENTITY)
	solida.inquadra(dove, misura, 0.001, false)
	controlla(solida.sta_nascendo() and solida.camera.unproject_position(solida._nube.position).distance_to(Vector2(300, 900)) < 1.0,
		"la nube parte da dov'era")
	controlla(NascitaDellaStella.scritte(solida.nascita()) == 0.0, "e le scritte non ci sono ancora")
	for i in 20:
		solida.inquadra(dove, misura, 0.1, false)
	controlla(not solida.sta_nascendo() and solida._nube == null and vicini(solida._corpo.scale.x, 1.0, 1e-4)
		and NascitaDellaStella.scritte(solida.nascita()) == 1.0, "alla fine c'e la stella di sempre: %s" % solida._corpo.scale)
	finestra.queue_free()
