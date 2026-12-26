extends "res://prove/base_delle_prove.gd"
## Le prove della Run in 3D (prompt 139): la camera e il gesto (camera_della_stella.gd), che cosa mostra la stella
## (logica/strati_della_run.gd), il tocco che conta l'istante in cui il dito scende, e la camera 3D del solido
## (stella_solida.gd), che deve cadere dove dicono i conti.


func _partita_accesa() -> Partita:
	var p := Partita.new()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	return p


func prova_delle_due_posizioni() -> void:
	var lontana := CameraDellaStella.parametri(0.0, 2)
	var vicina := CameraDellaStella.parametri(1.0, 2)
	controlla(lontana["centro"].distance_to(Vector2(360, 690)) < 0.01 and vicina["centro"].distance_to(Vector2(360, 2180)) < 0.01,
		"nella vista stella il centro sta a (360, 690), nella vista strati a (360, 2180)")
	controlla(vicini(vicina["scala"], 1.0) and vicina["inclinazione"] == 0.0 and vicina["giro"] == 0.0
		and vicina["spinta"] == 0.0, "nella vista strati la scala e 1 e la stella e di fronte")
	controlla(vicini(rad_to_deg(lontana["inclinazione"]), 15.0) and vicini(rad_to_deg(lontana["giro"]), 19.0),
		"nella vista stella l'apertura guarda in alto di 15 gradi e a destra di 19")
	for strati in [1, 3, 6]:
		var c := CameraDellaStella.centro_e_raggio(0.0, strati)
		controlla(c[0].distance_to(Vector2(360, 690)) < 0.01 and absf(c[1] - 284.0) < 0.5,
			"con %d strati la sfera della vista stella e larga 568: %.1f" % [strati, c[1] * 2.0])
	var alti := [1, 2, 3, 4, 5, 6].map(func(n): return CameraDellaStella.altezza_dello_strato(n))
	controlla(alti == [192.0, 192.0, 176.0, 160.0, 152.0, 132.0], "le altezze degli strati, da uno a sei")
	controlla(CameraDellaStella.raggio_dell_apertura(6) == 888.0 + 6 * 132.0, "l'apertura e il cuore piu gli strati")
	controlla(vicini(rad_to_deg(CameraDellaStella.oscillazione(4.0)), 7.0)
		and absf(CameraDellaStella.oscillazione(16.0)) < 0.001, "oscilla di 7 gradi, in 16 secondi")


## Nella vista strati le righe stanno nello schermo, ognuna sotto quella dello strato fuori, e sotto si vede il cuore;
## nella vista stella il numero sta sulla cima della cupola, dentro la stella.
func prova_dei_posti_nella_vista_strati() -> void:
	for strati in [1, 3, 6]:
		var y := 0.0
		for i in range(1, strati + 1):
			var p := CameraDellaStella.posto_dello_strato(i, 1.0, strati)
			controlla(p.y > y and p.y < 1600.0 and absf(p.x - 360.0) < 0.01,
				"con %d strati lo strato %d sta sotto quello fuori, nello schermo: %.0f" % [strati, i, p.y])
			y = p.y
		var orlo := Vector3(0, CameraDellaStella.RAGGIO_DEL_CUORE, -strati * CameraDellaStella.PASSO)
		var cuore: Vector2 = CameraDellaStella.proietta(orlo, CameraDellaStella.parametri(1.0, strati))["punto"]
		controlla(cuore.y > y and cuore.y < 1600.0, "il cuore comincia sotto gli strati, nello schermo: %.0f" % cuore.y)
		var stella := CameraDellaStella.centro_e_raggio(0.0, strati)
		var cima := CameraDellaStella.cima_del_cuore(0.0, strati)
		controlla(cima.distance_to(stella[0]) < stella[1] * 0.5, "il numero sta dentro la stella: %s" % cima)


## Con gli spessori della stella che invecchia (R-COS-2106): da lontano ogni bordo va al suo spessore, da vicino gli
## strati sono alti uguali, e l'apertura non cambia. Il numero e il cerchio del cuore seguono il cuore.
func prova_dei_bordi_con_gli_spessori() -> void:
	var apertura := CameraDellaStella.raggio_dell_apertura(2)
	var spessori := PackedFloat32Array([0.5, 0.2])
	var lontani := CameraDellaStella.bordi(0.0, 2, spessori)
	controlla(vicini(lontani[0], apertura, 1e-5) and vicini(lontani[1], apertura * 0.5, 1e-5)
			and vicini(lontani[2], apertura * 0.3, 1e-5),
		"da lontano i bordi sono al loro spessore, e il cuore e cio che resta: %s" % [lontani])
	var vicino := CameraDellaStella.bordi(1.0, 2, spessori)
	controlla(vicini(vicino[0], apertura, 1e-5) and vicini(vicino[2], CameraDellaStella.RAGGIO_DEL_CUORE, 1e-5),
		"da vicino gli strati sono alti uguali: %s" % [vicino])
	var mezzo := CameraDellaStella.bordi(0.5, 2, spessori)
	controlla(vicini(mezzo[2], (lontani[2] + vicino[2]) / 2.0, 1e-5), "a meta strada il bordo e a meta: %s" % [mezzo])
	controlla(CameraDellaStella.bordi(0.0, 2, PackedFloat32Array()) == vicino, "senza spessori gli strati sono uguali")
	var grande := CameraDellaStella.cuore_a_schermo(0.0, 2)
	CameraDellaStella.spessori_di_adesso = spessori
	var piccolo := CameraDellaStella.cuore_a_schermo(0.0, 2)
	controlla(vicini(piccolo[1] / grande[1], lontani[2] / CameraDellaStella.RAGGIO_DEL_CUORE, 1e-5),
		"il cerchio del cuore e grande quanto il cuore: %s e %s" % [piccolo, grande])
	var dentro := CameraDellaStella.posto_dello_strato(2, 0.0, 2)
	controlla(dentro.y < piccolo[0].y and dentro.y > CameraDellaStella.posto_dello_strato(1, 0.0, 2).y,
		"gli strati stanno ai loro posti sopra il cuore")
	CameraDellaStella.spessori_di_adesso = PackedFloat32Array()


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
	controlla(s["strati"].size() == 1 and s["strati"][0]["k"] == 1 and s["accrescimento"]["k"] == 0,
		"una stella appena accesa ha lo strato della prima fusione, e l'accrescimento fuori")
	controlla(not s["gas"] and s["cuore"] == 0.0 and not s["ferma"], "senza livelli niente disco e il cuore e vuoto")
	p.livelli[0] = 27
	p.livelli[1] = 3
	s = StratiDellaRun.stato(p)
	controlla(s["gas"] and vicini(s["accrescimento"]["fronte"], 2.0 / 25.0),
		"il fronte e la parte fatta verso il raddoppio: 27 livelli sono 2 su 25")
	controlla(s["strati"].size() == 2 and s["strati"][0]["acceso"] and s["strati"][1]["k"] == 2,
		"con un livello della prima fusione compare lo strato dell'elio")
	p.prodotto[p.prodotto_di_fine_vita()] = NumeroGrande.da(p.soglia_di_fine_vita() / 2.0)
	controlla(vicini(StratiDellaRun.stato(p)["cuore"], 0.5), "a meta della soglia il cuore e pieno a meta")
	p.prodotto[p.prodotto_di_fine_vita()] = NumeroGrande.da(p.soglia_di_fine_vita() * 3.0)
	controlla(StratiDellaRun.stato(p)["cuore"] == 1.0, "oltre la soglia il cuore resta pieno")


func prova_del_tocco_quando_il_dito_scende() -> void:
	var t := Tocco.new()
	t.fase_della_pulsazione = 0.0
	controlla(t.in_tempo(Tocco.PERIODO / 2.0) and not t.in_tempo(),
		"la Pulsazione si gioca sull'istante in cui il dito e sceso, non su quando si alza")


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
			var conti: Vector2 = CameraDellaStella.proietta(punto, CameraDellaStella.parametri(t, strati))["punto"]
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
