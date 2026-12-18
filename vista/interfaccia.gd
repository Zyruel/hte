class_name Interfaccia
extends Control
## Lo schermo della Run, attorno alla stella. Legge la partita e chiama le sue funzioni: non fa conti.
## Le regole d'interfaccia sono in docs/interfaccia/ (R-COS-772 e seguenti, R-GEN-310 - R-GEN-312);
## quello che il prototipo inventa e scritto nel registro della sessione come Proposta.
##
## I nodi si costruiscono nel codice invece che nell'editor: per il prototipo e piu facile da
## leggere tutto insieme. Si possono spostare in una scena (.tscn) quando la grafica si fa sul serio.
## I colori e i pezzi comuni stanno in stile.gd, le finestre in finestre.gd, la barra in barra.gd.

## Mandato quando cambia se l'elenco degli elementi copre la stella: la stella si ferma (R-GEN-320).
signal copertura_cambiata(coperta: bool)
## Mandato quando cambia lo spazio libero tra la striscia degli elementi e i generatori: principale.gd
## ci mette la stella (R-COS-772). Il rettangolo e in coordinate dello schermo.
signal area_della_stella_cambiata(rettangolo: Rect2)
## Mandato dal bottone "Spendi nell'albero" del riepilogo (R-GEN-312): principale.gd apre l'Albero.
signal spendi_nell_albero
## Mandato dopo 5 tocchi sulla riga della versione nella finestra Novita: accende o spegne il
## contatore del costo della scena (contatore.gd).
signal contatore_chiesto
## Mandato quando il giocatore conferma un codice importato (A-GEN-095): principale.gd salva la partita del
## codice al posto di quella di adesso e riparte da lei.
signal partita_importata(nuova: Partita, istante: float)

const R := preload("res://logica/regole_capitolo_1.gd")
## Quanta parte dell'altezza dello schermo prende il pannello dei generatori, sempre aperto (R-COS-772).
## Il resto, tolti la striscia in alto e la barra in basso, e la scena della stella. Numero del prototipo.
const QUOTA_DEI_GENERATORI := 0.47

var partita: Partita
## Vero mentre il dito tiene premuta la stella (R-COS-211): lo legge principale.gd.
var stella_premuta := false
## Dove tiene premuto il dito con la stella accesa: il gas attorno o la stella (Tocco.GAS, Tocco.STELLA).
var zona_premuta := Tocco.STELLA

var _elementi_aperto := false
var _quanti := 1                       # il selettore: 1, 10, oppure 0 per Max (R-GEN-311)

var _testo_metallicita := Label.new()
var _bottone_reset_piccolo := Button.new()
## Il bottone del banco delle ricette, dal capitolo 3: in alto a sinistra della scena della stella, a specchio del
## reset (R-COS-934), con il pallino quando una ricetta si puo fare.
var _bottone_banco := Button.new()
## L'etichetta della spinta della Fusione con una galassia nana, sotto il bottone Banco, quando la spinta aspetta
## (R-COS-1382).
var _etichetta_della_spinta := Label.new()
var _pallino_del_banco: Control
## La striscia degli elementi (R-COS-774): una riga sola, che scorre di lato se non ci sta.
var _riga_elementi := HBoxContainer.new()
var _scorri_striscia := ScrollContainer.new()
## Il segno che la striscia continua oltre il bordo destro: una sfumatura con una freccia (R-COS-830).
var _sfuma := Control.new()
var _bottone_tutti := Button.new()
var _riga_della_striscia := HBoxContainer.new()
var _griglia_elementi := GridContainer.new()
var _testa_elementi: Control
var _scorri_elementi := ScrollContainer.new()
var _avviso := PanelContainer.new()
# Testi con i tasselli dei numeri (R-COS-816): l'avviso dice "{26}", l'innesco "{1}".
var _testo_avviso := TestoConTasselli.nuovo("")
var _testo_innesco := TestoConTasselli.nuovo("")
## La barra della temperatura del nucleo durante l'innesco (R-COS-1298): una lastra in fondo alla scena, con
## la temperatura in milioni di kelvin fino a quella dell'accensione, e sotto la barra che si riempie.
var _lastra_della_temperatura := PanelContainer.new()
var _valore_della_temperatura := TestoConTasselli.nuovo("", "TestoPiccolo", TestoConTasselli.Modo.INTERO)
var _barra_della_temperatura := ProgressBar.new()
var _area_della_stella := Button.new()
## Gli eventi a schermo, sopra la stella e sotto i pannelli (R-COS-733): principale.gd gli dice dove sta
## la stella.
var eventi_a_schermo: EventiASchermo
## La riserva di gas e il calore del nucleo, con i nodi del Tocco (tocco_a_schermo.gd).
var tocco_a_schermo: ToccoASchermo
## Il resto al posto "compagno", accanto alla stella, con le sue novae (compagno_a_schermo.gd).
var compagno_a_schermo: CompagnoASchermo
## La meta vicina del disco del capitolo 5, davanti alla stella (disco_nella_scena.gd); quella lontana la mette
## principale.gd sotto la stella.
var disco_davanti: DiscoNellaScena
var _pannello_basso := VBoxContainer.new()
var _lista_generatori := VBoxContainer.new()
var _scorri_generatori := ScrollContainer.new()
var _selettore := HBoxContainer.new()
## Dal capitolo 5 il pannello ha due schede, Stella e Disco (scelta di design, "A: due schede"): la Stella sono i
## generatori, il Disco la scheda del disco (scheda_del_disco.gd). La scheda Disco dice la polvere anche da fuori.
var _schede := HBoxContainer.new()
var _scheda_stella: Button
var _scheda_disco: Button
var _disco: SchedaDelDisco
## Il pannello della run del Sole dopo l'accensione (scheda_della_run_del_sole.gd, scelta di design "Solo il Disco").
var _sole: SchedaDellaRunDelSole
var _sul_disco := false
var _righe_generatori: Dictionary = {}  # per ogni generatore della classe, per indice: {nome, info, bottone...}
## La classe per cui sono costruite le righe dei generatori: l'intermedia ne ha altri (prompt 75). Quando la
## classe cambia, le righe si rifanno.
var _classe_delle_righe := ""
## Il bottone del reset nel riquadro dell'avviso: ha il nome del riepilogo della classe (R-COS-738, R-COS-743).
var _bottone_dell_avviso: Button
## La larghezza fissa della colonna dei numeri dei generatori, misurata una volta.
var _larga := 0.0
## La scheda del generatore aperta (R-COS-1377), o null: aggiorna() le riscrive i numeri mentre la run va avanti.
var _scheda: SchedaDelGeneratore = null
## Le finestre comuni (conferma, riepilogo, offline, novita), in un livello sopra tutto.
var finestre: Finestre


func _init(la_partita: Partita, le_finestre: Finestre) -> void:
	partita = la_partita
	finestre = le_finestre


func _ready() -> void:
	theme = Stile.tema()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_costruisci_area_della_stella()
	_costruisci_pannello_alto()
	_costruisci_pannello_basso()
	get_viewport().size_changed.connect(_disponi_pannelli)
	partita.avviso_di_fine_vita.connect(aggiorna)
	partita.nube_spenta.connect(_nube_spenta)
	# Quando l'avviso compare o la striscia cambia, la scena della stella si rimisura. "resized" e il
	# segnale che un Control manda quando cambia la sua dimensione.
	_riga_della_striscia.resized.connect(_misura_area_della_stella)
	_avviso.resized.connect(_misura_area_della_stella)
	_avviso.visibility_changed.connect(_misura_area_della_stella)
	_pannello_basso.resized.connect(_misura_area_della_stella)
	_disponi_pannelli()
	aggiorna()


# ---------- la stella: l'area da toccare ----------

func _costruisci_area_della_stella() -> void:
	# Un bottone trasparente su tutto lo schermo, sotto i pannelli: tocca la nube durante l'innesco.
	_area_della_stella.flat = true
	_area_della_stella.focus_mode = Control.FOCUS_NONE
	_area_della_stella.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_area_della_stella.button_down.connect(func():
		stella_premuta = true
		zona_premuta = _zona_del_dito()
		if partita.fase == Partita.Fase.ACCESA:
			partita.tocca_stella_accesa(zona_premuta)
		else:
			partita.tocca())
	_area_della_stella.button_up.connect(func(): stella_premuta = false)
	add_child(_area_della_stella)
	_testo_innesco.theme_type_variation = "TestoPiccolo"
	_testo_innesco.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Il testo dell'innesco sta in fondo alla scena della stella: lo mette a posto _misura_dopo.
	_testo_innesco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_testo_innesco.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	add_child(_testo_innesco)
	_costruisci_la_barra_della_temperatura()
	add_child(_lastra_della_temperatura)
	# Gli eventi stanno sopra l'area da toccare, cosi il dito li prende; i pannelli, aggiunti dopo, li coprono.
	eventi_a_schermo = EventiASchermo.new(partita)
	# La riserva e il calore stanno sotto gli eventi: non prendono il tocco, e un evento ci passa sopra.
	tocco_a_schermo = ToccoASchermo.new(partita, eventi_a_schermo)
	add_child(tocco_a_schermo)
	# Il compagno del capitolo 3 sta accanto alla stella, sotto gli eventi (R-COS-932).
	disco_davanti = DiscoNellaScena.new(partita, eventi_a_schermo, true)
	add_child(disco_davanti)
	compagno_a_schermo = CompagnoASchermo.new(partita, eventi_a_schermo)
	add_child(compagno_a_schermo)
	add_child(eventi_a_schermo)


## Con la stella accesa il dito tocca la stella o il gas attorno: si guarda la distanza dal centro della
## stella, misurato dalla camera (eventi_a_schermo.centro e raggio sono nella scena della stella).
func _zona_del_dito() -> String:
	var punto := eventi_a_schermo.get_local_mouse_position()
	return Tocco.STELLA if punto.distance_to(eventi_a_schermo.centro) <= eventi_a_schermo.raggio else Tocco.GAS


# ---------- il pannello alto: metallicita e striscia degli elementi (R-COS-772 - R-COS-774, R-COS-735) ----------

func _costruisci_pannello_alto() -> void:
	var pannello := PanelContainer.new()
	pannello.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	pannello.add_theme_stylebox_override("panel", Stile.lastra(Stile.C_PANNELLO, Stile.C_OMBRA, 12))
	# Sotto la fascia della barra di stato e della fotocamera (R-GEN-337); di nuovo quando cambia la
	# scala del gioco (R-GEN-348).
	pannello.offset_top = Stile.margine_alto(get_viewport())
	get_viewport().size_changed.connect(func(): pannello.offset_top = Stile.margine_alto(get_viewport()))

	# Il bottone piccolo del reset sta nell'angolo in alto a destra della scena della stella
	# (R-COS-785): lo mette a posto _misura_dopo, quando si conosce la scena. Si aggiunge prima del
	# pannello, cosi l'elenco degli elementi aperto lo copre, come copre la stella.
	# Il bordo arancio, non l'arancio pieno, che resta di "compra" (R-GEN-350).
	_bottone_reset_piccolo.theme_type_variation = "BottoneReset"
	_bottone_reset_piccolo.add_theme_font_size_override("font_size", Stile.CARATTERE_PICCOLO)
	_bottone_reset_piccolo.custom_minimum_size = Vector2(Stile.MISURA_DEL_TOCCO, Stile.MISURA_DEL_TOCCO)
	_bottone_reset_piccolo.pressed.connect(_chiedi_conferma_del_reset)
	add_child(_bottone_reset_piccolo)
	_bottone_banco.text = "Banco"
	_bottone_banco.add_theme_font_size_override("font_size", Stile.CARATTERE_PICCOLO)
	_bottone_banco.custom_minimum_size = Vector2(Stile.MISURA_DEL_TOCCO * 1.6, Stile.MISURA_DEL_TOCCO)
	_bottone_banco.pressed.connect(apri_il_banco)
	_pallino_del_banco = Barra._pallino()
	_bottone_banco.add_child(_pallino_del_banco)
	add_child(_bottone_banco)
	var fondo_della_spinta := Stile.lastra(Stile.C_SPINTA, Stile.C_OMBRA, 6)
	fondo_della_spinta.set_content_margin_all(6)
	fondo_della_spinta.shadow_offset = Vector2(0, 3)
	_etichetta_della_spinta.add_theme_stylebox_override("normal", fondo_della_spinta)
	_etichetta_della_spinta.add_theme_color_override("font_color", Stile.C_SU_SPINTA)
	_etichetta_della_spinta.add_theme_font_size_override("font_size", Stile.CARATTERE_PICCOLO)
	_etichetta_della_spinta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_etichetta_della_spinta.visible = false
	add_child(_etichetta_della_spinta)
	add_child(pannello)
	var colonna := VBoxContainer.new()
	pannello.add_child(colonna)

	var riga_metallicita := HBoxContainer.new()
	_testo_metallicita.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_testo_metallicita.theme_type_variation = "TestoPiccolo"
	riga_metallicita.add_child(_testo_metallicita)
	# L'ingranaggio, al posto dove prima stava il reset (R-GEN-335).
	var ingranaggio := Stile.bottone("")
	ingranaggio.custom_minimum_size = Vector2(Stile.MISURA_DEL_TOCCO, Stile.MISURA_DEL_TOCCO)
	# "draw" e il segnale che un Control manda quando si disegna: ci si aggiunge l'ingranaggio.
	ingranaggio.draw.connect(func(): Stile.disegna_ingranaggio(ingranaggio))
	ingranaggio.pressed.connect(_apri_impostazioni)
	riga_metallicita.add_child(ingranaggio)
	colonna.add_child(riga_metallicita)

	# La striscia: gli elementi che pagano i generatori in una riga; se non ci stanno si fanno
	# scorrere di lato. Lo ScrollContainer mostra solo una parte del suo contenuto e lo fa scorrere.
	_riga_elementi.add_theme_constant_override("separation", 8)
	_scorri_striscia.add_child(_riga_elementi)
	_scorri_striscia.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scorri_striscia.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_scorri_striscia.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# La striscia e il suo segno stanno uno sopra l'altro in un contenitore semplice: il segno e
	# ancorato al bordo destro, sopra gli ultimi elementi.
	var dentro := Control.new()
	dentro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dentro.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dentro.add_child(_scorri_striscia)
	_sfuma.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sfuma.anchor_left = 1.0
	_sfuma.anchor_right = 1.0
	_sfuma.anchor_bottom = 1.0
	_sfuma.offset_left = -70.0
	_sfuma.draw.connect(_disegna_la_sfumatura)
	dentro.add_child(_sfuma)
	_riga_elementi.resized.connect(func(): dentro.custom_minimum_size.y = _riga_elementi.get_combined_minimum_size().y)
	_scorri_striscia.get_h_scroll_bar().value_changed.connect(func(_v): _aggiorna_la_sfumatura())
	_riga_della_striscia.add_child(dentro)
	var riga := _riga_della_striscia
	# "Tutti" apre l'elenco di tutti gli elementi della run (R-COS-830, R-COS-773).
	_bottone_tutti = Stile.bottone("Tutti ▾")
	_bottone_tutti.custom_minimum_size = Vector2(0, Stile.MISURA_DEL_TOCCO)
	_bottone_tutti.pressed.connect(func():
		_elementi_aperto = not _elementi_aperto
		_bottone_tutti.text = "Tutti ▴" if _elementi_aperto else "Tutti ▾"
		_disponi_pannelli())
	riga.add_child(_bottone_tutti)
	colonna.add_child(riga)

	# L'avviso di fine vita, in cima sopra la stella, con l'anteprima e il reset (R-COS-736, R-COS-743).
	_avviso.add_theme_stylebox_override("panel", Stile.lastra(Color("#3a2320"), Stile.C_OMBRA, 8))
	var colonna_avviso := VBoxContainer.new()
	colonna_avviso.add_child(_testo_avviso)
	_bottone_dell_avviso = Stile.bottone_del_reset("Supernova")
	_bottone_dell_avviso.pressed.connect(fai_reset)
	colonna_avviso.add_child(_bottone_dell_avviso)
	_avviso.add_child(colonna_avviso)
	colonna.add_child(_avviso)

	# L'elenco di tutti gli elementi, sotto la striscia e sopra la stella, finche non si richiude (R-COS-773).
	# Sta dopo l'avviso: l'avviso sposta in giu la scena della stella, l'elenco invece la copre.
	_griglia_elementi.columns = 1
	_griglia_elementi.add_theme_constant_override("h_separation", 10)
	_griglia_elementi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scorri_elementi.add_child(_griglia_elementi)
	_scorri_elementi.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	# I titoli delle colonne restano fermi sopra le righe che scorrono (R-GEN-344).
	_testa_elementi = _testa_degli_elementi()
	colonna.add_child(_testa_elementi)
	colonna.add_child(_scorri_elementi)


# ---------- il pannello basso: i generatori, sempre aperti (R-COS-772, R-GEN-310, R-GEN-311) ----------

func _costruisci_pannello_basso() -> void:
	var basso := _pannello_basso
	basso.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	basso.grow_vertical = Control.GROW_DIRECTION_BEGIN
	# Il pannello dei generatori sta sopra la barra, che sta in barra.gd: finisce dove lei comincia.
	basso.offset_top = -Barra.ALTEZZA
	basso.offset_bottom = -Barra.ALTEZZA
	basso.add_theme_constant_override("separation", 0)
	add_child(basso)

	var pannello := PanelContainer.new()
	basso.add_child(pannello)
	var colonna := VBoxContainer.new()
	pannello.add_child(colonna)

	for scelta in [[1, "×1"], [10, "×10"], [0, "Max"]]:
		var b := Stile.bottone(scelta[1])
		# La scelta accesa ha il fondo chiaro e la scritta scura (R-GEN-349).
		b.theme_type_variation = "BottoneScelta"
		b.toggle_mode = true
		b.button_pressed = scelta[0] == _quanti
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, Stile.MISURA_DEL_TOCCO)
		b.pressed.connect(func():
			_quanti = scelta[0]
			for altro in _selettore.get_children():
				altro.button_pressed = altro == b
			aggiorna())
		_selettore.add_child(b)
	for nome in ["Stella", "Disco"]:
		var s := Stile.bottone(nome)
		s.theme_type_variation = "BottoneScelta"
		s.toggle_mode = true
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.custom_minimum_size = Vector2(0, Stile.MISURA_DEL_TOCCO)
		var al_disco: bool = nome == "Disco"
		s.pressed.connect(func():
			_sul_disco = al_disco
			aggiorna())
		_schede.add_child(s)
	_scheda_stella = _schede.get_child(0)
	_scheda_disco = _schede.get_child(1)
	_schede.visible = false
	colonna.add_child(_schede)
	colonna.add_child(_selettore)

	# Le righe sono una tabella: nella prima riga il nome e il livello, sotto il prodotto della catena
	# con due colonne allo stesso posto in ogni generatore, l'elemento e quanto al secondo (R-COS-831);
	# il bottone a destra, con il costo dentro (R-COS-833). Gli altri elementi della fusione stanno in
	# una riga di riassunto, e uno per uno nella scheda del generatore (R-COS-1376). In testa, una volta, i titoli
	# delle colonne.
	# La colonna del numero e larga fissa, quanto il numero piu lungo, e non si taglia mai (scelta di
	# design); l'elemento prende il resto, e il suo soprannome si taglia con i puntini se non ci sta.
	var larga := maxf(Stile.larghezza_della_colonna(Stile.CAMPIONE_DEL_NUMERO, Stile.CARATTERE_PICCOLO),
		Stile.larghezza_della_colonna("Al secondo", Stile.CARATTERE_PICCOLO))
	var testa := HBoxContainer.new()
	testa.add_child(_cella("Produce", "TestoPiccolo"))
	testa.add_child(Stile.cella_di_numero("Al secondo", "TestoPiccolo", larga, false))
	var spazio := Control.new()
	spazio.custom_minimum_size = Vector2(Stile.LARGHEZZA_DEL_BOTTONE, 0)
	testa.add_child(spazio)
	_lista_generatori.add_child(testa)
	_larga = larga
	_costruisci_le_righe_dei_generatori()
	_lista_generatori.add_theme_constant_override("separation", 12)
	_lista_generatori.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scorri_generatori.add_child(_lista_generatori)
	_scorri_generatori.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	colonna.add_child(_scorri_generatori)
	_disco = SchedaDelDisco.nuova(partita, aggiorna)
	colonna.add_child(_disco)
	_sole = SchedaDellaRunDelSole.nuova(partita, aggiorna)
	_sole.visible = false
	colonna.add_child(_sole)


## Rifa le righe dei generatori per la classe della run: le sette fusioni delle massicce, o per l'intermedia
## l'accrescimento, le fusioni dell'idrogeno e dell'elio e la cattura lenta (prompt 75). La testa resta.
func _costruisci_le_righe_dei_generatori() -> void:
	for k in _righe_generatori:
		_righe_generatori[k]["riga"].queue_free()
	_righe_generatori.clear()
	_classe_delle_righe = partita.classe
	for k in partita.generatori():
		_aggiungi_la_riga_del_generatore(k)


## Una riga della tabella dei generatori: nella prima riga il nome, il livello e i simboli dei potenziamenti
## (R-COS-1380), sotto il prodotto della catena con due colonne allo stesso posto in ogni generatore, l'elemento e
## quanto al secondo (R-COS-831); il bottone a destra, con il costo dentro (R-COS-833). Gli altri elementi della
## fusione stanno in una riga di riassunto (R-COS-1376), e uno per uno nella scheda del generatore, che si apre con un
## tocco sulla parte sinistra (R-COS-1377). La cattura lenta ha cinque elementi: davanti il piu abbondante.
func _aggiungi_la_riga_del_generatore(k: int) -> void:
	var larga := _larga
	var quanti_prodotti := partita.produzione_degli_elementi(k).size()
	var riga := HBoxContainer.new()
	# La parte sinistra e un bottone piatto: toccata apre la scheda del generatore (R-COS-1377), ed e alta
	# abbastanza per il dito (R-GEN-351) anche se il nome da solo non lo e.
	var sinistra := Button.new()
	sinistra.flat = true
	sinistra.focus_mode = Control.FOCUS_NONE
	sinistra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for stato in ["hover", "pressed", "focus", "hover_pressed"]:
		sinistra.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
	var testi := VBoxContainer.new()
	testi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	testi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	testi.add_theme_constant_override("separation", 2)
	var prima := HBoxContainer.new()
	var nome := _cella(Nomi.generatore(k))
	# Se il soprannome non ci sta intero resta il solo tassello, "Fusione {1}", senza puntini (A-COS-159).
	nome.testo_corto = Nomi.generatore_breve(k)
	var livello := Label.new()
	livello.theme_type_variation = "TestoPiccolo"
	# I simboli dei potenziamenti dopo il livello (R-COS-1380): il nome si accorcia per primo, perdendo il soprannome
	# (R-COS-999), perche il livello e i simboli hanno la loro misura e il nome prende il resto.
	var simboli := SimboliDeiPotenziamenti.new()
	prima.add_theme_constant_override("separation", 8)
	prima.add_child(nome)
	prima.add_child(livello)
	prima.add_child(simboli)
	testi.add_child(prima)
	# La riga di due colonne del prodotto della catena; gli altri elementi stanno nella riga di riassunto sotto.
	var colonne := []
	var righe_dei_prodotti := []
	var altri: TestoConTasselli = null
	for j in mini(quanti_prodotti, 1):
		var riga_prodotto := HBoxContainer.new()
		var c0 := _cella("", "")
		var c1 := Stile.cella_di_numero("", "", larga)
		for c in [c0, c1]:
			c.add_theme_font_size_override("font_size", Stile.CARATTERE_PICCOLO)
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
			riga_prodotto.add_child(c)
		testi.add_child(riga_prodotto)
		colonne.append([c0, c1])
		righe_dei_prodotti.append(riga_prodotto)
		if j == 0 and quanti_prodotti > 1:
			# La riga di riassunto dice quanti sono e i loro numeri (R-COS-1376): li scrive
			# _aggiorna_generatori, perche nella cattura lenta l'ordine cambia con i livelli.
			altri = Stile.testo("", "TestoPiccolo")
			altri.modo = TestoConTasselli.Modo.TAGLIA
			altri.add_theme_color_override("font_color", Stile.C_SECONDO)
			altri.mouse_filter = Control.MOUSE_FILTER_IGNORE
			testi.add_child(altri)
			righe_dei_prodotti.append(altri)
	var info := Stile.testo("", "TestoPiccolo")
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	testi.add_child(info)
	sinistra.add_child(testi)
	# Un bottone non prende la misura dai figli: la si copia da quella dei testi quando cambia.
	testi.minimum_size_changed.connect(func():
		sinistra.custom_minimum_size.y = maxf(testi.get_combined_minimum_size().y, Stile.MISURA_DEL_TOCCO))
	sinistra.pressed.connect(func(): apri_la_scheda(k))
	riga.add_child(sinistra)
	var compra := Stile.bottone_a_due_righe(true)
	compra.pressed.connect(func(): _compra(k))
	riga.add_child(compra)
	_lista_generatori.add_child(riga)
	_righe_generatori[k] = {"nome": nome, "livello": livello, "simboli": simboli, "colonne": colonne,
		"prodotti": righe_dei_prodotti, "altri": altri, "info": info, "bottone": compra, "riga": riga}


## Apre la scheda del generatore k (R-COS-1377, R-COS-1378): una finestra con la X, che si chiude anche toccando fuori
## e con il gesto indietro (R-GEN-338, R-GEN-354). Il titolo e il sottotitolo restano fermi, il conto scorre.
func apri_la_scheda(k: int) -> void:
	_scheda = SchedaDelGeneratore.new(partita, k)
	finestre.apri(_scheda.righe_della_finestra(), true, 2)


## Apre l'elenco degli elementi (per le prove a mano).
func apri_pannelli() -> void:
	_elementi_aperto = true
	_disponi_pannelli()


## Mette a posto le altezze. Il pannello dei generatori ha sempre la stessa parte dello schermo
## (R-COS-772); l'elenco degli elementi, aperto, scende sopra la stella senza spostarla (R-COS-773).
func _disponi_pannelli() -> void:
	var altezza := get_viewport().get_visible_rect().size.y
	# 150 sono il selettore e i titoli delle colonne, sopra la lista che scorre.
	_scorri_generatori.custom_minimum_size.y = altezza * QUOTA_DEI_GENERATORI - 150.0
	# Con le schede del capitolo 5 la lista scende della loro altezza, e il pannello resta del 47% (R-COS-780).
	if _schede.visible:
		_scorri_generatori.custom_minimum_size.y -= Stile.MISURA_DEL_TOCCO
	_disco.custom_minimum_size.y = _scorri_generatori.custom_minimum_size.y
	_sole.custom_minimum_size.y = _scorri_generatori.custom_minimum_size.y
	_scorri_elementi.visible = _elementi_aperto
	_testa_elementi.visible = _elementi_aperto
	_scorri_elementi.custom_minimum_size.y = altezza * 0.3
	copertura_cambiata.emit(_elementi_aperto)
	aggiorna()
	_misura_area_della_stella()


## Lo spazio della scena della stella: dal fondo della striscia (o dell'avviso, se c'e) alla cima dei
## generatori. call_deferred fa la misura alla fine del fotogramma, quando i contenitori hanno messo
## a posto i loro figli e le misure sono quelle vere.
func _misura_area_della_stella() -> void:
	if not is_inside_tree():
		return
	_misura_dopo.call_deferred()


func _misura_dopo() -> void:
	# A fine fotogramma la scena puo essere gia uscita: dopo un codice importato riparte da capo (A-GEN-095).
	if not is_inside_tree():
		return
	var sopra := _riga_della_striscia.get_global_rect().end.y
	if _avviso.visible:
		sopra = _avviso.get_global_rect().end.y
	var sotto := _pannello_basso.get_global_rect().position.y
	var larghezza := get_viewport().get_visible_rect().size.x
	var area := Rect2(0.0, sopra, larghezza, maxf(sotto - sopra, 0.0))
	eventi_a_schermo.position = area.position
	eventi_a_schermo.size = area.size
	tocco_a_schermo.position = area.position
	tocco_a_schermo.size = area.size
	compagno_a_schermo.position = area.position
	compagno_a_schermo.size = area.size
	disco_davanti.position = area.position
	disco_davanti.size = area.size
	# In fondo alla scena la lastra della temperatura, sopra di lei la frase dell'innesco.
	var altezza_della_lastra := _lastra_della_temperatura.get_combined_minimum_size().y
	_lastra_della_temperatura.position = Vector2(Stile.MARGINE_DELLA_SCENA,
		area.end.y - altezza_della_lastra - Stile.MARGINE_DELLA_SCENA)
	_lastra_della_temperatura.size = Vector2(larghezza - 2.0 * Stile.MARGINE_DELLA_SCENA, altezza_della_lastra)
	var sotto_al_testo := area.end.y - Stile.MARGINE_DELLA_SCENA
	if _lastra_della_temperatura.visible:
		sotto_al_testo = _lastra_della_temperatura.position.y - Stile.MARGINE_DELLA_SCENA
	_testo_innesco.position = Vector2(0.0, sotto_al_testo - 100.0)
	_testo_innesco.size = Vector2(larghezza, 100.0)
	# reset_size porta il bottone alla sua misura minima, quella del suo testo.
	_bottone_reset_piccolo.reset_size()
	_bottone_reset_piccolo.position = Vector2(
		larghezza - _bottone_reset_piccolo.size.x - 16.0, area.position.y + 12.0)
	_bottone_banco.reset_size()
	_bottone_banco.position = Vector2(16.0, area.position.y + 12.0)
	_etichetta_della_spinta.position = _bottone_banco.position + Vector2(0.0, _bottone_banco.size.y + Stile.SPAZIO_SOTTO_IL_BANCO)
	area_della_stella_cambiata.emit(area)


## La lastra della temperatura del nucleo (R-COS-1298): "Temperatura del nucleo" a sinistra, il valore a destra,
## e sotto la barra, arancio come il calore, che si riempie fino all'accensione. Non prende il tocco: il dito
## comprime la nube anche passando sopra di lei.
func _costruisci_la_barra_della_temperatura() -> void:
	_lastra_della_temperatura.add_theme_stylebox_override("panel", Stile.lastra(Stile.C_PANNELLO, Stile.C_OMBRA, 8))
	_lastra_della_temperatura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", 8)
	colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var riga := HBoxContainer.new()
	riga.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nome := TestoConTasselli.nuovo("Temperatura del nucleo", "TestoPiccolo", TestoConTasselli.Modo.INTERO)
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	riga.add_child(nome)
	_valore_della_temperatura.add_theme_color_override("font_color", Stile.C_INCHIOSTRO)
	_valore_della_temperatura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	riga.add_child(_valore_della_temperatura)
	colonna.add_child(riga)
	_barra_della_temperatura.max_value = 1.0
	_barra_della_temperatura.step = 0.0
	_barra_della_temperatura.show_percentage = false
	_barra_della_temperatura.custom_minimum_size.y = Stile.ALTEZZA_DELLA_BARRA_DELLA_TEMPERATURA
	_barra_della_temperatura.add_theme_stylebox_override("fill", Stile.lastra(Stile.C_ACCENTO, Stile.C_ACCENTO_OMBRA, 4))
	_barra_della_temperatura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colonna.add_child(_barra_della_temperatura)
	# La frase dell'innesco sta nella lastra, sotto la barra: sopra, nella scena, coprirebbe la nube.
	var frase := TestoConTasselli.nuovo("Tocca o tieni premuta la nube per comprimerla", "TestoPiccolo")
	frase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	frase.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colonna.add_child(frase)
	_lastra_della_temperatura.add_child(colonna)
	# Quando la lastra compare o sparisce, la frase sopra di lei si sposta.
	_lastra_della_temperatura.visibility_changed.connect(_misura_area_della_stella)


## L'etichetta della spinta della Fusione quando aspetta (R-COS-1382): "Spinta ×1,5 · dalla prossima run", "da questa
## run" quando la run che la prende non e ancora partita. Mentre la spinta agisce l'etichetta e vuota: la spinta sta
## nel simbolo dei generatori, e quanto dura nella scheda del generatore.
static func testo_della_spinta(p: Partita) -> String:
	if p.banco.spinta_della_run or p.banco.spinta_in_attesa == 0:
		return ""
	var x := "Spinta ×" + Stile.decimale(Banco.SPINTA) + " · "
	return x + ("da questa run" if not p.run_partita() else "dalla prossima run")


# ---------- aggiornare i testi ----------

## Rilegge la partita e rinfresca i testi. principale.gd la chiama quattro volte al secondo: piu
## spesso non serve all'occhio, e ogni cambio di testo fa ridisegnare lo schermo (R-GEN-320).
func aggiorna() -> void:
	if not is_inside_tree():
		return
	var accesa := partita.fase == Partita.Fase.ACCESA
	_testo_metallicita.text = "Metallicità  totale %s · spendibile %s" % [
		partita.metallicita_totale.testo(), partita.metallicita_spendibile.testo()]
	# Nella run del Sole il bottone chiude la run, e si accende solo a run completata (R-COS-612).
	_bottone_reset_piccolo.text = "Chiudi la run del Sole" if partita.e_la_run_del_sole else "Reset +%s" % partita.metallicita_del_reset().testo()
	_bottone_reset_piccolo.disabled = not partita.puo_fare_reset()
	_bottone_banco.visible = Banco.aperto(partita)
	_pallino_del_banco.visible = partita.banco.una_si_puo_fare(partita)
	var spinta := testo_della_spinta(partita)
	_etichetta_della_spinta.visible = spinta != ""
	if _etichetta_della_spinta.text != spinta:
		_etichetta_della_spinta.text = spinta
		_etichetta_della_spinta.reset_size()

	# La temperatura del nucleo (R-COS-1298): solo nell'innesco di una stella, non nella nube troppo piccola.
	# La frase "Tocca o tieni premuta" sta nella lastra; qui sopra resta solo la classe, dal capitolo 2.
	_lastra_della_temperatura.visible = not accesa and partita.nube_piccola == null
	_testo_innesco.text = ""
	if _lastra_della_temperatura.visible:
		var gradi := partita.temperatura_del_nucleo()
		_valore_della_temperatura.text = "%s / %d milioni di kelvin" % [
			Stile.decimale(gradi), int(Partita.TEMPERATURA_DELL_ACCENSIONE)]
		_barra_della_temperatura.value = gradi / Partita.TEMPERATURA_DELL_ACCENSIONE
	# Dal capitolo 2 la nube dice quale stella diventera, la classe scelta (prompt 75, Proposta).
	if partita.c_e_una_scelta():
		# Nella run del Sole la stella e il Sole (R-COS-291).
		_testo_innesco.text = Nomi.voce("Sole") if partita.e_la_run_del_sole else Classi.profilo(partita.classe)["nome"]
	# La nube troppo piccola (R-COS-224): si comprime fino al bagliore del deuterio, poi si spegne.
	var nube := partita.nube_piccola
	if nube != null:
		if nube.fase == NubeTroppoPiccola.Fase.NUBE:
			_testo_innesco.text = "%s\nTocca o tieni premuta la nube: è troppo piccola per diventare una stella\n%s %d / %d" % [
				Classi.NUBE["nome"], Nomi.numero("idrogeno"), int(nube.idrogeno), int(NubeTroppoPiccola.IDROGENO_DEL_BAGLIORE)]
		else:
			_testo_innesco.text = "%s\nUn bagliore: brucia il %s, l'idrogeno pesante.\nLa fusione dell'idrogeno non parte." % [
				Classi.NUBE["nome"], Nomi.voce("Deuterio")]
	# Sulla stella accesa il tocco serve solo con un nodo del Tocco (R-COS-791).
	_area_della_stella.disabled = accesa and not partita.albero.ha_nodi_del_tocco()

	_aggiorna_elementi()

	# Nella run del Sole il riquadro dell'avviso dice che il sistema e completo, con il bottone che chiude la run.
	var sole_completo := partita.e_la_run_del_sole and partita.run_del_sole.completata()
	_avviso.visible = partita.avviso or sole_completo
	if sole_completo:
		_testo_avviso.text = "Il Sistema Solare è completo: il Sole, gli otto pianeti, le due fasce, i pianeti nani. Chiudi la run del Sole quando vuoi: le lune e gli anelli che mancano arrivano solo finché va avanti."
		_bottone_dell_avviso.text = _nome_del_reset()
	elif partita.avviso:
		_testo_avviso.text = _testo_dell_avviso()
		_bottone_dell_avviso.text = _nome_del_reset()

	_aggiorna_generatori()
	_aggiorna_le_schede()
	# La scheda del generatore aperta segue la run (R-COS-1378); chiusa, non si aggiorna piu.
	if _scheda != null:
		if _scheda.is_inside_tree() and _scheda.is_visible_in_tree():
			_scheda.aggiorna()
		else:
			_scheda = null


## Apre la scheda Disco (per le prove a mano).
func mostra_la_scheda_del_disco() -> void:
	_sul_disco = true
	aggiorna()


## Le schede Stella e Disco, dal capitolo 5: la scheda scelta mostra i generatori o il disco; la scheda Disco dice la
## polvere che c'e, perche si veda anche dalla Stella quando si puo comprare.
func _aggiorna_le_schede() -> void:
	# Nella run del Sole non ci sono schede: prima dell'accensione la Stella, per l'innesco; dopo, solo il disco.
	var nel_sole := partita.e_la_run_del_sole and partita.fase == Partita.Fase.ACCESA
	var con_le_schede := partita.capitolo() >= 5 and not partita.e_la_run_del_sole
	if _schede.visible != con_le_schede:
		_schede.visible = con_le_schede
		_disponi_pannelli.call_deferred()
	if not con_le_schede:
		_sul_disco = false
	_scheda_stella.button_pressed = not _sul_disco
	_scheda_disco.button_pressed = _sul_disco
	var d := partita.disco
	_scheda_disco.text = "Disco · %s" % SchedaDelDisco._numero(d.polvere_disponibile()) if d.attivo else "Disco"
	_scorri_generatori.visible = not _sul_disco and not nel_sole
	_disco.visible = _sul_disco and not nel_sole
	_sole.visible = nel_sole
	if nel_sole:
		_sole.aggiorna(_quanti)
	elif _sul_disco:
		_disco.aggiorna(_quanti)


## Il nome del reset della classe della run, per i bottoni (R-COS-738): Supernova o Nebulosa planetaria.
func _nome_del_reset() -> String:
	if partita.e_la_run_del_sole:
		return "Chiudi la run del Sole"
	return partita.nome_del_reset()


## Il testo dell'avviso di fine vita (R-COS-736). Per l'intermedia (prompt 75, Proposta): il nucleo e di carbonio
## e ossigeno, la cattura lenta e aperta, di quanto e cresciuto il nucleo, e la chiusura del 7,5%, dove gli
## automatismi resettano (R-COS-652). La soglia della nana bianca rara non si dice: si scopre (scelta di design del
## 2026-11-23).
func _testo_dell_avviso() -> String:
	var metallicita := partita.metallicita_del_reset().testo()
	if Classi.finale(partita.classe) == Classi.CATTURA_LENTA:
		var crescita := partita.crescita_del_nucleo() * 100.0
		var testo := "Il nucleo è tutto %s e %s: si è aperta la cattura lenta. Il nucleo è cresciuto del %s%%" % [
			Nomi.elemento("carbonio"), Nomi.elemento("ossigeno"), Stile.decimale(crescita)]
		# Se gli automatismi avrebbero gia chiuso la stella lo dice la partita, con lo stesso conto degli automatismi.
		if not partita.arrivata_alla_fine():
			testo += "; al %s%% gli automatismi chiudono la stella." % Stile.decimale(Partita.percento_della_chiusura())
		else:
			testo += ": gli automatismi avrebbero già chiuso la stella, tu puoi aspettare ancora."
		return testo + " La nebulosa dà %s di metallicità." % metallicita
	# La stella molto massiccia si ferma all'avviso (R-COS-223, R-COS-228).
	if partita.stella_ferma():
		return ("Il nucleo è tutto " + Nomi.elemento("ferro") + ": la stella si è fermata e aspetta la fine. La supernova dà %s di metallicità.") % metallicita
	return ("Il nucleo è tutto " + Nomi.elemento("ferro") + ": la stella è alla fine. La supernova dà %s di metallicità.") % metallicita


## Un pezzo della striscia: il solo numero di protoni, nel suo tassello, e la quantita, "{8} 10.535"
## (R-COS-786, R-COS-816). Niente due punti: il tassello separa gia il numero (scelta di design).
func _chip(elemento: String, quanto: NumeroGrande) -> Control:
	return Stile.chip("%s %s" % [Nomi.numero(elemento), quanto.testo()])


## Una riga di un elenco: il nome intero a sinistra e i numeri a destra, nelle colonne della
## tabella (R-COS-786, R-GEN-344). "numeri" sono i NumeroGrande delle colonne, nell'ordine della testa.
func _riga_elemento(elemento: String, numeri: Array) -> Control:
	var riga := HBoxContainer.new()
	riga.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga.add_child(Stile.cella(Nomi.elemento(elemento), "", 2.4))
	for n in numeri:
		riga.add_child(Stile.cella(n.testo(), "", 1.0, true))
	return riga


## La testa di una tabella di elementi: i titoli delle colonne, allo stesso posto delle celle.
## L'elenco della run ha anche il disponibile, quanto si puo ancora spendere, come la striscia: i costi
## dei generatori si confrontano con lui. Il prodotto resta in fondo, come informazione (scelta di design).
func _testa_degli_elementi(numeri: Array = ["Disponibile", "Al secondo", "Prodotto"]) -> Control:
	var riga := HBoxContainer.new()
	riga.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga.add_child(Stile.cella("Elemento", "TestoPiccolo", 2.4))
	for titolo_della_colonna in numeri:
		riga.add_child(Stile.cella(titolo_della_colonna, "TestoPiccolo", 1.0, true, false))
	return riga


func _aggiorna_elementi() -> void:
	# La striscia: gli elementi che pagano i generatori (R-COS-774), quando la run ne ha prodotto o ne ha
	# una scorta (del litio, R-COS-819, o degli achievement): la scorta si spende gia. L'elenco aperto:
	# tutti quelli della run.
	# Solo i generatori della classe; il carbonio dell'intermedia entra con la cattura lenta, all'avviso: prima non
	# si spende (R-COS-216).
	var paganti := []
	for k in partita.generatori():
		var g: Dictionary = Partita.dati_del_generatore(k)
		if k == Partita.CL.INDICE and not partita.generatore_acceso(k):
			continue
		if not g["paga"] in paganti and (partita.prodotto.has(g["paga"]) or partita.scorta.has(g["paga"])):
			paganti.append(g["paga"])
	_riempi(_riga_elementi, paganti, func(e): return _chip(e, partita.disponibile(e)))
	_aggiorna_la_sfumatura()
	if _elementi_aperto:
		_riempi_le_righe(_griglia_elementi, partita.elementi_della_run(), func(e):
			return _riga_elemento(e, [partita.disponibile(e), partita.produzione_al_secondo_di(e), partita.quantita_prodotta(e)]))


## Come _riempi, per le righe dell'elenco: cambia solo la quantita, l'ultima etichetta della riga.
func _riempi_le_righe(contenitore: Container, elementi: Array, crea: Callable) -> void:
	if contenitore.get_child_count() != elementi.size():
		Stile.svuota(contenitore)
		for e in elementi:
			contenitore.add_child(crea.call(e))
		return
	for i in elementi.size():
		var nuova: Control = crea.call(elementi[i])
		var vecchia: Node = contenitore.get_child(i)
		for j in nuova.get_child_count():
			vecchia.get_child(j).text = nuova.get_child(j).text
		nuova.free()


## Rifa i figli di un contenitore solo se cambia la lista; altrimenti cambia solo i testi.
func _riempi(contenitore: Container, elementi: Array, crea: Callable) -> void:
	if contenitore.get_child_count() != elementi.size():
		for figlio in contenitore.get_children():
			figlio.queue_free()
		for e in elementi:
			contenitore.add_child(crea.call(e))
		return
	for i in elementi.size():
		var nuovo: Control = crea.call(elementi[i])
		# Il testo del pezzo e un TestoConTasselli: ha "text" come una Label.
		var vecchio: TestoConTasselli = contenitore.get_child(i).get_child(0)
		vecchio.text = nuovo.get_child(0).text
		nuovo.free()


func _quanti_per(k: int) -> int:
	return partita.quanti_al_massimo(k) if _quanti == 0 else _quanti


func _aggiorna_generatori() -> void:
	if partita.classe != _classe_delle_righe:
		_costruisci_le_righe_dei_generatori()
	for k in _righe_generatori:
		var g: Dictionary = Partita.dati_del_generatore(k)
		var r: Dictionary = _righe_generatori[k]
		var acceso := partita.generatore_acceso(k)
		# La cattura lenta si vede dall'accensione della fusione dell'elio, che le da il carbonio: prima che si
		# apra dice "Si apre all'avviso di fine vita".
		r["riga"].visible = acceso or (k > 0 and partita.livelli[Partita.generatore_prima_di(k)] > 0) or k < 2
		var quanti := _quanti_per(k)
		var bottone: Button = r["bottone"]
		r["livello"].text = "Liv. %d" % partita.livelli[k]
		# Accesa: la riga del prodotto e la riga di riassunto degli altri elementi (R-COS-1376).
		for riga_prodotto in r["prodotti"]:
			riga_prodotto.visible = acceso
		# I simboli dei potenziamenti che agiscono adesso (R-COS-1380): li dice la logica.
		r["simboli"].tipi = Potenziamenti.simboli(partita, k) if acceso else []
		r["info"].visible = not acceso
		var mostra := maxi(quanti, 1)
		var costo := "%s %s" % [partita.costo(k, mostra).testo(), Nomi.numero(g["paga"])]
		if not acceso:
			r["info"].text = "Si accende con la fase prima" if partita.fase == Partita.Fase.ACCESA else "Si accende con la stella"
			# La cattura lenta si apre all'avviso, e si paga con il carbonio prodotto dopo (R-COS-214, R-COS-216).
			if k == Partita.CL.INDICE and partita.fase == Partita.Fase.ACCESA:
				r["info"].text = "Si apre all'avviso di fine vita, con il %s prodotto dopo" % Nomi.numero("carbonio")
			# La stella molto massiccia ferma all'avviso (R-COS-228): i generatori non producono piu.
			if partita.stella_ferma():
				r["info"].text = "Fermo: la stella aspetta la fine"
			bottone.disabled = true
			Stile.scrivi_nel_bottone(bottone, "+%d" % mostra, costo)
			continue
		var colonne: Array = r["colonne"]
		var produzione := partita.produzione_degli_elementi(k)
		for j in mini(produzione.size(), colonne.size()):
			colonne[j][0].text = Nomi.elemento(produzione[j][0])
			# Il prodotto che non ci sta intero e il solo tassello, "{2}" (A-COS-159).
			colonne[j][0].testo_corto = Nomi.numero(produzione[j][0])
			colonne[j][1].text = produzione[j][1].testo()
		if r["altri"] != null:
			var numeri := []
			for j in range(1, produzione.size()):
				numeri.append(Nomi.numero(produzione[j][0]))
			r["altri"].text = "+ altri %d: %s" % [numeri.size(), " ".join(numeri)]
		# Il bottone dice quanti livelli compra, "+1", "+10", con Max quanti ne puo pagare (scelta di
		# design), e sotto il costo (R-COS-833). Spento, dice quanto manca: il tempo al posto di "+1" e la
		# barra della parte coperta (R-COS-834). Il tempo e la parte li calcola la logica.
		bottone.disabled = not partita.puo_comprare(k, quanti)
		if bottone.disabled:
			var secondi := partita.secondi_per_pagare(k, mostra)
			var sopra := ("tra " + _durata_breve(secondi)) if not is_inf(secondi) else "+%d" % mostra
			Stile.scrivi_nel_bottone(bottone, sopra, costo, partita.parte_coperta(k, mostra))
		else:
			Stile.scrivi_nel_bottone(bottone, "+%d" % mostra, costo)


## Il tempo che manca, corto, per il bottone spento (R-COS-834): in secondi sotto il minuto, poi in
## minuti, poi in ore. Per eccesso: "tra 1 s" finche manca anche un attimo.
static func _durata_breve(secondi: float) -> String:
	if secondi < 60.0:
		return "%d s" % maxi(ceili(secondi), 1)
	if secondi < 3600.0:
		return "%d min" % ceili(secondi / 60.0)
	if secondi < 3600.0 * 1000.0:
		return "%d h" % ceili(secondi / 3600.0)
	return "%s h" % NumeroGrande.da(secondi / 3600.0).testo()


## La sfumatura al bordo destro della striscia, con la freccia: c'e solo se a destra ci sono ancora
## elementi da far scorrere (R-COS-830).
func _aggiorna_la_sfumatura() -> void:
	var barra := _scorri_striscia.get_h_scroll_bar()
	var continua := _riga_elementi.get_combined_minimum_size().x > _scorri_striscia.size.x + 1.0 \
		and barra.value < barra.max_value - barra.page - 1.0
	if _sfuma.visible != continua:
		_sfuma.visible = continua


func _disegna_la_sfumatura() -> void:
	var w := _sfuma.size.x
	# Dal trasparente al colore del pannello, in otto strisce: un gradiente fatto a mano, senza texture.
	for i in 8:
		var a := float(i + 1) / 8.0
		_sfuma.draw_rect(Rect2(w * i / 8.0, 0.0, w / 8.0 + 1.0, _sfuma.size.y), Color(Stile.C_PANNELLO, a))
	var font := _sfuma.get_theme_default_font()
	_sfuma.draw_string(font, Vector2(w - 30.0, _sfuma.size.y / 2.0 + Stile.CARATTERE_TITOLO * 0.35), "›",
		HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_TITOLO, Stile.C_INCHIOSTRO)


## Una cella della tabella dei generatori: prende la sua parte di larghezza, sempre la stessa, e
## taglia il testo troppo lungo invece di andare a capo.
static func _cella(scritta: String, variante: String = "") -> TestoConTasselli:
	return Stile.cella(scritta, variante)


func _compra(k: int) -> void:
	partita.compra(k, _quanti_per(k))
	aggiorna()


# ---------- le finestre: conferma, riepilogo, offline ----------

## La finestra del salvataggio di prima dell'albero degli elementi (R-COS-1454), nello stile delle novita: il perche della
## partita nuova, e dove e rimasta quella di prima.
func mostra_il_salvataggio_di_prima(dove: String) -> void:
	finestre.apri([Stile.testo("Una partita nuova", "Titolo"),
		Stile.testo(Nomi.nel_testo("L'albero del Cosmo è diventato l'albero degli elementi: ogni elemento, evento e classe si apre con il suo nodo, e la partita comincia dalle prime stelle. La partita di prima non si può portare nell'albero nuovo, quindi si ricomincia dal prologo.")),
		Stile.testo("La partita di prima non è cancellata: è messa da parte nel file %s." % dove.get_file(), "TestoPiccolo")],
		true)


## Le novita dopo un aggiornamento (R-GEN-330):
## una sezione per versione, dalla piu recente.
func mostra_novita(versioni: Array) -> void:
	if versioni.is_empty():
		return
	var righe := [Stile.testo("Novità", "Titolo")]
	for v in versioni:
		righe.append(Stile.testo("%s · %s" % [Novita.titolo(v["versione"]), v["data"]], "TestoPiccolo"))
		for voce in v["voci"]:
			righe.append(Stile.testo("• " + Nomi.nel_testo(voce)))
	finestre.apri(righe, true)


## La finestra dell'ingranaggio (R-GEN-335): il bottone Novita, la scala del gioco (R-GEN-348), le opzioni di
## risparmio energetico (R-GEN-458) e il codice della partita.
func _apri_impostazioni() -> void:
	var novita := Stile.bottone("Novità")
	novita.pressed.connect(func():
		finestre.chiudi()
		_mostra_tutte_le_novita())
	# Il codice della partita (A-GEN-095): copiarlo e importarlo.
	var copia := Stile.bottone("Copia il codice")
	copia.pressed.connect(func():
		finestre.chiudi()
		mostra_il_codice())
	var importa := Stile.bottone("Importa un codice")
	importa.pressed.connect(func():
		finestre.chiudi()
		chiedi_il_codice())
	# Si chiude con la X in alto, senza un bottone in fondo (R-GEN-339).
	finestre.apri([Stile.testo("Impostazioni", "Titolo"), novita,
		Stile.sezione("Grandezza del gioco"), _gradini_della_scala(),
		Stile.sezione("Risparmio energetico")] + _opzioni_di_risparmio() + [
		Stile.sezione("Salvataggio"), copia, importa], true)


# ---------- il codice della partita (A-GEN-095) ----------

## "Copia il codice": il codice va negli appunti e resta anche nel campo, da copiare a mano se gli appunti
## non funzionano (nel web la documentazione di Godot dice che possono non essere affidabili).
func mostra_il_codice() -> void:
	var versione: String = ProjectSettings.get_setting("application/config/version", "")
	var codice := CodiceDellaPartita.scrivi(partita, versione, Time.get_unix_time_from_system())
	DisplayServer.clipboard_set(codice)
	finestre.apri([Stile.testo("Codice della partita", "Titolo"),
		Stile.testo("Il codice è negli appunti: incollalo dove vuoi portare la partita, in una chat, in una mail o in una nota, e poi in HtE con Impostazioni, Importa un codice."),
		Stile.testo("Se gli appunti non funzionano, copialo da qui.", "TestoPiccolo"),
		Stile.campo_del_codice(codice, true)], true)


## "Importa un codice": il campo dove incollarlo, il bottone Incolla, che lo prende dagli appunti, e Importa.
## Un codice che non va lo dice nella riga sotto il campo, e la partita resta com'e.
func chiedi_il_codice() -> void:
	var campo := Stile.campo_del_codice("", false)
	campo.placeholder_text = "HTE1-..."
	var esito := Stile.testo("", "TestoPiccolo")
	var incolla := Stile.bottone("Incolla")
	incolla.pressed.connect(func(): campo.text = DisplayServer.clipboard_get())
	var importa := Stile.bottone("Importa", true)
	importa.pressed.connect(func():
		var versione: String = ProjectSettings.get_setting("application/config/version", "")
		var letto := CodiceDellaPartita.leggi(campo.text, versione)
		if letto["esito"] != "":
			esito.text = _frase_dell_esito(letto)
			return
		finestre.chiudi()
		_conferma_l_importazione(letto))
	var bottoni := HBoxContainer.new()
	for b in [incolla, importa]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bottoni.add_child(b)
	finestre.apri([Stile.testo("Importa un codice", "Titolo"),
		Stile.testo("Incolla il codice di una partita. Prima di sostituire quella di adesso il gioco le mette a confronto e chiede conferma."),
		campo, esito, bottoni], true)


## La frase di un codice che non va.
func _frase_dell_esito(letto: Dictionary) -> String:
	match letto["esito"]:
		CodiceDellaPartita.VUOTO:
			return "Il campo è vuoto: incolla prima il codice."
		CodiceDellaPartita.NON_E_UN_CODICE:
			return "Questo non è un codice di HtE: un codice comincia con HTE1-."
		CodiceDellaPartita.VERSIONE_PIU_NUOVA:
			return "Il codice viene dalla versione %s, più nuova di questa: aggiorna il gioco e riprova." % letto["versione"]
		CodiceDellaPartita.DI_PRIMA_DELL_ALBERO:
			# R-COS-1454: una partita di prima dell'albero degli elementi non si converte.
			return "Il codice viene dalla versione %s, di prima dell'albero degli elementi: quella partita non si può portare in questa." % letto["versione"]
	return "Il codice non si legge: forse non è stato copiato intero."


## La conferma con le due partite a confronto (scelta di design del 2026-11-27): si vede che cosa cambia
## prima di perdere la partita di adesso.
func _conferma_l_importazione(letto: Dictionary) -> void:
	var nuova: Partita = letto["partita"]
	var annulla := Stile.bottone("Annulla")
	annulla.pressed.connect(finestre.chiudi)
	var sostituisci := Stile.bottone_del_reset("Sostituisci")
	sostituisci.pressed.connect(func():
		finestre.chiudi()
		partita_importata.emit(nuova, letto["istante"]))
	var bottoni := HBoxContainer.new()
	for b in [annulla, sostituisci]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bottoni.add_child(b)
	finestre.apri([Stile.testo("Sostituire la partita?", "Titolo"),
		Stile.sezione("Adesso"), Stile.testo(_riassunto(partita)),
		Stile.sezione("Nel codice"), Stile.testo(_riassunto(nuova)),
		Stile.testo("Codice fatto il %s, con la versione %s." % [_data(letto["istante"]), letto["versione"]], "TestoPiccolo"),
		Stile.testo("La partita di adesso sarà persa. Il tempo da quando il codice è stato fatto conta come offline, come quando si riapre il gioco."),
		bottoni])


## Una partita in una riga: la run, il capitolo e la metallicità totale.
func _riassunto(p: Partita) -> String:
	return "Run %d · capitolo %d · metallicità totale %s" % [p.numero_run, p.capitolo(), p.metallicita_totale.testo()]


## Un istante come data e ora del dispositivo: 27/11/2026 14:05.
func _data(istante: float) -> String:
	var fuso: int = Time.get_time_zone_from_system().get("bias", 0)
	var d := Time.get_datetime_dict_from_unix_time(int(istante) + fuso * 60)
	return "%02d/%02d/%d %02d:%02d" % [d["day"], d["month"], d["year"], d["hour"], d["minute"]]


## I bottoni della scala, come il selettore dei generatori: acceso quello di adesso. Un tocco
## salva il gradino, ingrandisce o rimpicciolisce il gioco e riapre la finestra, che si rimisura
## sullo spazio nuovo.
func _gradini_della_scala() -> HBoxContainer:
	var riga := HBoxContainer.new()
	var adesso := Scala.attuale(get_tree().root)
	for per_cento in Scala.GRADINI:
		var b := Stile.bottone("%d%%" % per_cento)
		b.theme_type_variation = "BottoneScelta"
		b.toggle_mode = true
		b.button_pressed = per_cento == adesso
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			Scala.salva(per_cento)
			Scala.applica(get_tree().root, per_cento)
			finestre.chiudi()
			# Alla fine del fotogramma, quando le schermate si sono gia disposte sullo spazio nuovo.
			_apri_impostazioni.call_deferred())
		riga.add_child(b)
	return riga


## Le opzioni di risparmio energetico (R-GEN-458), una per riga, con i nomi di R-GEN-459: ognuna si accende e si
## spegne da sola, come i gradini della scala si accende il bottone. Un tocco salva la scelta e la mette in pratica
## subito; la finestra resta aperta.
func _opzioni_di_risparmio() -> Array:
	var bottoni := []
	for opzione in RisparmioEnergetico.OPZIONI:
		var b := Stile.bottone(RisparmioEnergetico.NOMI[opzione])
		b.theme_type_variation = "BottoneScelta"
		b.toggle_mode = true
		b.button_pressed = RisparmioEnergetico.accesa(opzione)
		b.toggled.connect(func(acceso: bool):
			RisparmioEnergetico.cambia(opzione, acceso)
			RisparmioASchermo.applica())
		bottoni.append(b)
	return bottoni


## Novita dall'ingranaggio: la versione di adesso, poi le novita di tutte le versioni (R-GEN-335).
## Cinque tocchi sulla versione di adesso accendono o spengono la modalita debug (R-GEN-336).
func _mostra_tutte_le_novita() -> void:
	var versione: String = ProjectSettings.get_setting("application/config/version", "")
	var righe := [Stile.testo("Novità", "Titolo")]
	var adesso := Stile.testo("Versione di adesso: %s" % versione)
	_conta_i_tocchi(adesso)
	righe.append(adesso)
	for v in Novita.VERSIONI:
		righe.append(Stile.testo("%s · %s" % [Novita.titolo(v["versione"]), v["data"]], "TestoPiccolo"))
		for voce in v["voci"]:
			righe.append(Stile.testo("• " + Nomi.nel_testo(voce)))
	# Ferme in alto: il titolo con la X e la versione di adesso (R-GEN-339).
	finestre.apri(righe, true, 2)


## Il comando nascosto del contatore: 5 tocchi sulla riga della versione. Una Label di solito lascia
## passare i tocchi; con MOUSE_FILTER_STOP li riceve in gui_input.
func _conta_i_tocchi(etichetta: Control) -> void:
	etichetta.mouse_filter = Control.MOUSE_FILTER_STOP
	var tocchi := [0]   # in un Array, perche la funzione qui sotto possa cambiarlo
	etichetta.gui_input.connect(func(evento: InputEvent):
		if evento is InputEventMouseButton and evento.pressed:
			tocchi[0] += 1
			if tocchi[0] == 5:
				tocchi[0] = 0
				contatore_chiesto.emit())


## La conferma del bottone piccolo (R-COS-742).
func _chiedi_conferma_del_reset() -> void:
	var continua := Stile.bottone("Continua la run")
	continua.pressed.connect(finestre.chiudi)
	var supernova := Stile.bottone_del_reset(_nome_del_reset())
	supernova.pressed.connect(supernova_dalla_conferma)
	var bottoni := HBoxContainer.new()
	for b in [continua, supernova]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bottoni.add_child(b)
	if partita.e_la_run_del_sole:
		finestre.apri([Stile.testo("Chiudere la run del Sole?", "Titolo"),
			Stile.testo("Si gioca una volta sola: le lune e gli anelli che mancano non arriveranno più. La chiusura non dà metallicità."), bottoni])
		return
	finestre.apri([Stile.testo("Fare il reset adesso?", "Titolo"),
		Stile.testo("La run ricomincia dall'innesco. Il reset dà %s di metallicità." %
			partita.metallicita_del_reset().testo()), bottoni])


## Il bottone Supernova della conferma: prima chiude la conferma, poi fa il reset. Nella 0.4 il
## reset si faceva con la conferma ancora aperta, e il riepilogo restava in coda dietro di lei.
func supernova_dalla_conferma() -> void:
	finestre.chiudi()
	fai_reset()


## Apre la conferma del reset (per le prove a mano).
func chiedi_conferma_del_reset() -> void:
	_chiedi_conferma_del_reset()


## Il reset e il riepilogo (R-COS-738, R-GEN-312): in riepilogo_del_reset.gd.
func fai_reset() -> void:
	RiepilogoDelReset.fai_reset(self)


## Apre il banco delle ricette (R-COS-934), dalla scena della stella o dal riepilogo. Dal riepilogo il banco
## prende il suo posto, e chiudendolo si va avanti come con Nuova stella: dal capitolo 2 la scelta della stella.
func apri_il_banco(dal_riepilogo: bool = false) -> void:
	var avanti := Callable()
	if dal_riepilogo:
		finestre.chiudi()
		avanti = func():
			if partita.puo_scegliere_la_classe():
				apri_la_scelta()
			aggiorna()
	FinestraDelBanco.apri(partita, finestre, aggiorna, avanti)


## La finestra Scegli la stella, con il compagno (R-COS-219, R-COS-933): in riepilogo_del_reset.gd.
func apri_la_scelta() -> void:
	RiepilogoDelReset.apri_la_scelta(self)


## La nube troppo piccola si e spenta (R-COS-224): in riepilogo_del_reset.gd.
func _nube_spenta() -> void:
	RiepilogoDelReset.nube_spenta(self)


## Che cosa e successo mentre il giocatore era via (R-COS-551). La finestra e del prototipo.
func mostra_offline(esito: Dictionary) -> void:
	# Un'assenza di meno di un minuto conta, ma non merita una finestra.
	if esito.is_empty() or esito["secondi_via"] < 60.0:
		return
	var ore: float = esito["secondi_via"] / 3600.0
	var righe := [Stile.testo("Mentre eri via", "Titolo"),
		Stile.testo("Assente per %s. Contano %s ore, che valgono %d secondi di run." % [
			_durata(esito["secondi_via"]), Stile.decimale(esito["secondi_contati"] / 3600.0),
			int(esito["secondi_di_run"])], "TestoPiccolo")]
	# Le ore che contano salgono con le copie della Nana rossa (R-COS-987): quando l'assenza le supera, la finestra dice
	# quante sono e da dove vengono.
	if esito["secondi_via"] > esito["secondi_contati"] + 1.0:
		righe.append(Stile.testo(Nomi.nel_testo("Contano al massimo %s ore: 2, più un po' per ogni copia di %s." % [
			Stile.decimale(esito.get("ore_che_contano", esito["secondi_contati"] / 3600.0)), Nomi.voce("Nana rossa")]),
			"TestoPiccolo"))
	# Con il Reset automatico offline si giocano run intere (R-COS-556): un riepilogo per tutte, non uno a supernova (R-COS-769).
	var supernove: Array = esito.get("supernove", [])
	if not supernove.is_empty():
		righe.append(Stile.testo("Il Reset automatico ha fatto %d reset: +%s di metallicità. La spendi nell'albero al prossimo reset." % [
			supernove.size(), esito["metallicita_offline"].testo()]))
		var achievement := []
		for r in supernove:
			for a in r.get("achievement", []):
				achievement.append(Nomi.achievement(a["nome"]))
		if not achievement.is_empty():
			righe.append(Stile.testo("★ Achievement: " + "; ".join(achievement) + "."))
		righe.append(Stile.testo("Nella run di adesso:", "TestoPiccolo"))
	# Le ricette che il banco ha fatto da solo, una per run, due con Inviluppo comune (R-COS-578, R-COS-664, R-COS-973).
	var ricette := []
	var kilonove_offline := false
	for r in supernove:
		for fatta in r.get("ricette_offline", []):
			ricette.append(Nomi.voce(fatta["ricetta"]))
			kilonove_offline = kilonove_offline or fatta["ricetta"] == Banco.KILONOVA
	if not ricette.is_empty():
		righe.append(Stile.testo("Il banco ha fatto da solo: %s." % "; ".join(ricette)))
	# I Lampi delle kilonove fatte offline aspettano il giocatore (R-COS-911).
	if kilonove_offline and partita.banco.lampi_in_attesa > 0:
		righe.append(Stile.testo(Nomi.nel_testo("Ti aspetta nella run: %s ×%d, da toccare." % [
			Nomi.voce(EsplosioniDelCapitolo3.LAMPO), partita.banco.lampi_in_attesa])))
	# Le novae del compagno, che continuano anche offline (R-COS-563).
	if esito.get("novae", 0) > 0:
		righe.append(Stile.testo("Il compagno, %s, ha fatto %s." % [Nomi.voce(partita.compagno.resto),
			"una nova" if esito["novae"] == 1 else "%d novae" % esito["novae"]]))
	var guadagni: Dictionary = esito["guadagni"]
	righe.append(_testa_degli_elementi(["Guadagnato"]))
	for e in R.elementi_in_ordine():
		if guadagni.has(e) and not guadagni[e].e_zero():
			righe.append(_riga_elemento(e, [guadagni[e]]))
	if esito["avviso_arrivato"]:
		if Classi.finale(partita.classe) == Classi.CATTURA_LENTA:
			righe.append(Stile.testo("Intanto il nucleo è diventato tutto %s e %s, e la cattura lenta è arrivata alla chiusura: la nebulosa è pronta." % [
				Nomi.elemento("carbonio"), Nomi.elemento("ossigeno")]))
		else:
			righe.append(Stile.testo("Intanto il nucleo è diventato tutto " + Nomi.elemento("ferro") + ": la supernova è pronta."))
	var ok := Stile.bottone("Continua")
	ok.pressed.connect(finestre.chiudi)
	righe.append(ok)
	finestre.apri(righe)
	aggiorna()


static func _durata(secondi: float) -> String:
	if secondi < 120.0:
		return "%d secondi" % int(secondi)
	if secondi < 7200.0:
		return "%d minuti" % int(secondi / 60.0)
	return "%s ore" % Stile.decimale(secondi / 3600.0)
