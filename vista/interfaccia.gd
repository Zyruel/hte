class_name Interfaccia
extends Control
## Lo schermo della Run, attorno alla stella. Legge la partita e chiama le sue funzioni: non fa conti.
## Le regole d'interfaccia sono in docs/interfaccia/ (R-COS-772 e seguenti, R-COS-1955 e seguenti);
## quello che il prototipo inventa e scritto nel registro della sessione come Proposta.
##
## Qui sta quello che sta attorno alla stella: la stella da toccare con il suo gesto, gli eventi, la temperatura
## dell'innesco e le finestre. La Run a due viste (intestazione, vista stella, vista strati) e in run_a_due_viste.gd.
##
## I nodi si costruiscono nel codice invece che nell'editor: per il prototipo e piu facile da
## leggere tutto insieme. Si possono spostare in una scena (.tscn) quando la grafica si fa sul serio.
## I colori e i pezzi comuni stanno in stile.gd, le finestre in finestre.gd, la barra in barra.gd.

## Mandato quando cambia se l'elenco degli elementi copre la stella: la stella si ferma (R-GEN-320).
signal copertura_cambiata(coperta: bool)
## Mandato quando cambia lo spazio libero per la scena della stella: principale.gd ci mette la stella (R-COS-772). Il
## rettangolo e in coordinate dello schermo.
signal area_della_stella_cambiata(rettangolo: Rect2)
## Mandato dal bottone "Spendi nell'albero" del riepilogo (R-GEN-312): principale.gd apre l'Albero.
signal spendi_nell_albero
## Mandato quando la stella muore, o la nube troppo piccola si spegne (da R-COS-2014): principale.gd lo disegna sopra la
## Run (fine_della_run.gd). "posa" dice dove stava la camera.
signal fine_della_run(contenuto: Dictionary, dal_vivo: bool, posa: Dictionary)
## Mandato dalla riga Nell'albero di Scegli la stella: si apre l'albero al nodo dato (R-COS-1931).
signal porta_al_nodo(id: String)
## Mandato dopo 5 tocchi sulla riga della versione nella finestra Novita: accende o spegne il
## contatore del costo della scena (contatore.gd).
signal contatore_chiesto
## Mandato quando il giocatore conferma un codice importato (A-GEN-095): principale.gd salva la partita del
## codice al posto di quella di adesso e riparte da lei.
signal partita_importata(nuova: Partita, istante: float)

const R := preload("res://logica/regole_capitolo_1.gd")
## Quanta metallicita da il bottone di prova delle versioni di debug: nei giochi di prova vale come infinita.
const METALLICITA_DI_PROVA := 1.0e9
## L'avviso della run del Sole completata (R-COS-612).
const TESTO_DEL_SOLE_COMPLETO := "Il Sistema Solare è completo: il Sole, gli otto pianeti, le due fasce, i pianeti nani. Chiudi la run del Sole quando vuoi: le lune e gli anelli che mancano arrivano solo finché va avanti."
## Il cuore tenuto premuto (R-COS-2091): dopo un secondo parte la fine; alzato prima di "TOCCO_SUL_CUORE" e un tocco
## sulla stella (scelta di Claude: tra i due non succede niente, cosi chi ci ripensa non tocca per sbaglio).
const SECONDI_SUL_CUORE := 1.0
## Nella primissima run, quanto la camera aspetta con un acquisto pronto prima di entrare da sola (R-COS-1978).
const ATTESA_PRIMA_DI_ENTRARE := 1.5
const TOCCO_SUL_CUORE := 0.4

var partita: Partita
## Vero mentre il dito tiene premuta la stella (R-COS-211): lo legge principale.gd.
var stella_premuta := false
## Dove tiene premuto il dito con la stella accesa: il gas attorno o la stella (Tocco.GAS, Tocco.STELLA).
var zona_premuta := Tocco.STELLA
## Il tocco sulla stella in 3D ancora da dare: parte quando il dito si alza, o dopo un quarto di secondo se resta
## giu (conta_il_tenuto). Si ricordano la fase della Pulsazione di quando il dito e sceso e da quanto e giu.
var _tocco_dovuto := false
var _fase_al_tocco := -1.0
var _tenuto := 0.0
## Il dito sceso sul cuore e ancora fermo, e da quanto.
var _cuore_premuto := false
var _tenuto_sul_cuore := 0.0
## Da quanto la camera potrebbe entrare da sola.
var _pronta_da := 0.0

# Testo con i tasselli dei numeri (R-COS-816): l'innesco dice "{1}".
var _testo_innesco := TestoConTasselli.nuovo("")
## La temperatura del nucleo durante l'innesco (R-COS-2053): un arco attorno alla nube, in milioni di kelvin fino a
## quella dell'accensione.
var arco_della_temperatura := ArcoDellaTemperatura.new()
var _area_della_stella := Button.new()
## La camera della Run (R-COS-1991): principale.gd ci mette la sua, che riparte dall'ultima vista della run, prima di
## aggiungere l'interfaccia.
var camera_della_run := CameraDellaStella.new()
## La Run attorno alla stella.
var _la_run: RunADueViste
## Gli eventi a schermo, sopra la stella e sotto i pannelli (R-COS-733): principale.gd gli dice dove sta
## la stella.
var eventi_a_schermo: EventiASchermo
## Il calore del nucleo e l'anello della Pulsazione, con i nodi del Tocco (tocco_a_schermo.gd).
var tocco_a_schermo: ToccoASchermo
## Il resto al posto "compagno", accanto alla stella, con le sue novae (compagno_a_schermo.gd).
var compagno_a_schermo: CompagnoASchermo
## La meta vicina del disco del capitolo 5, davanti alla stella (disco_nella_scena.gd); quella lontana la mette
## principale.gd sotto la stella.
var disco_davanti: DiscoNellaScena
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
	_la_run = RunADueViste.new(self)
	add_child(_la_run)
	get_viewport().size_changed.connect(_disponi_pannelli)
	partita.avviso_di_fine_vita.connect(aggiorna)
	partita.nube_spenta.connect(_nube_spenta)
	_disponi_pannelli()
	aggiorna()


# ---------- la stella: l'area da toccare ----------

func _costruisci_area_della_stella() -> void:
	# Un bottone trasparente su tutto lo schermo, sotto i pannelli: tocca la nube durante l'innesco.
	_area_della_stella.flat = true
	_area_della_stella.focus_mode = Control.FOCUS_NONE
	_area_della_stella.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_area_della_stella.button_down.connect(func():
		# Nella Run in 3D il tocco lo segue _gesto_sulla_stella: agisce quando il dito si alza.
		if stella_solida_in_vista():
			return
		stella_premuta = true
		zona_premuta = _zona_del_dito()
		if partita.fase == Partita.Fase.ACCESA:
			partita.tocca_stella_accesa(zona_premuta)
		else:
			partita.tocca())
	_area_della_stella.button_up.connect(func():
		if not stella_solida_in_vista():
			stella_premuta = false)
	_area_della_stella.gui_input.connect(_gesto_sulla_stella)
	add_child(_area_della_stella)
	_testo_innesco.theme_type_variation = "TestoPiccolo"
	_testo_innesco.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Il testo dell'innesco sta in fondo alla scena della stella: lo mette a posto _misura_dopo.
	_testo_innesco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_testo_innesco.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	add_child(_testo_innesco)
	add_child(arco_della_temperatura)
	# Gli eventi stanno sopra l'area da toccare, cosi il dito li prende; i pannelli, aggiunti dopo, li coprono.
	eventi_a_schermo = EventiASchermo.new(partita)
	# Il gas e il calore stanno sotto gli eventi: non prendono il tocco, e un evento ci passa sopra.
	tocco_a_schermo = ToccoASchermo.new(partita, eventi_a_schermo)
	add_child(tocco_a_schermo)
	# Il compagno del capitolo 3 sta accanto alla stella, sotto gli eventi (R-COS-932).
	disco_davanti = DiscoNellaScena.new(partita, eventi_a_schermo, true)
	add_child(disco_davanti)
	compagno_a_schermo = CompagnoASchermo.new(partita, eventi_a_schermo)
	add_child(compagno_a_schermo)
	add_child(eventi_a_schermo)


## Da dove il cielo si spegne nella vista strati, e quanto (R-COS-2047).
func cielo_spento() -> Array:
	return _la_run.cielo_spento()


## Vero se la stella accesa di adesso e quella in 3D: fuori dalla run del Sole e dalla nube troppo piccola.
func stella_solida_in_vista() -> bool:
	return partita.fase == Partita.Fase.ACCESA and not partita.e_la_run_del_sole and partita.nube_piccola == null


## Quanto e largo un punto del disegno della camera (largo 720) in punti del gioco.
func punto_del_disegno() -> float:
	return get_viewport().get_visible_rect().size.x / CameraDellaStella.LARGHEZZA


## Il dito sulla stella in 3D (R-COS-1957, R-COS-1958): se trascina muove la camera; se no, quando si alza, e un tocco
## sulla stella o sul gas, che per la Pulsazione conta dall'istante in cui e sceso. Sul cuore, tenuto, porta alla fine
## (R-COS-2091). Con il mouse, la rotella.
func _gesto_sulla_stella(evento: InputEvent) -> void:
	if not stella_solida_in_vista():
		return
	var su := punto_del_disegno()
	if evento is InputEventMouseButton and evento.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		if evento.pressed:
			camera_della_run.rotella(evento.button_index == MOUSE_BUTTON_WHEEL_DOWN)
	elif evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		if evento.pressed:
			_cuore_premuto = sul_cuore(evento.position / su)
			_tenuto_sul_cuore = 0.0
			stella_premuta = not _cuore_premuto
			zona_premuta = _zona_in_3d(evento.position / su)
			_fase_al_tocco = partita.tocco.fase_della_pulsazione
			_tocco_dovuto = true
			_tenuto = 0.0
			partita.tocco.nuova_pressione()
			camera_della_run.premi(evento.position.y / su)
		else:
			stella_premuta = false
			# Un cuore tenuto a lungo e poi lasciato non e un tocco.
			if _cuore_premuto and _tenuto_sul_cuore >= TOCCO_SUL_CUORE:
				_tocco_dovuto = false
			_cuore_premuto = false
			if not camera_della_run.lascia():
				_da_il_tocco()
			_tocco_dovuto = false
	elif evento is InputEventMouseMotion and camera_della_run.muovi(evento.position.y / su):
		# E un trascinamento: il dito non tocca piu la stella.
		stella_premuta = false
		_tocco_dovuto = false
		_cuore_premuto = false


## Il dito che parte da un bottone sopra la stella: se trascina muove la camera, e il bottone non si preme
## (R-COS-1958, R-GEN-368); un tocco resta del bottone.
func trascina_da_un_bottone(bottone: BaseButton, evento: InputEvent) -> void:
	if not stella_solida_in_vista() or not evento is InputEventMouse:
		return
	var y: float = (bottone.get_global_transform() * evento.position).y / punto_del_disegno()
	if evento is InputEventMouseButton and evento.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		if evento.pressed:
			camera_della_run.rotella(evento.button_index == MOUSE_BUTTON_WHEEL_DOWN)
	elif evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		if evento.pressed:
			camera_della_run.premi(y)
		else:
			camera_della_run.lascia()
	elif evento is InputEventMouseMotion and camera_della_run.muovi(y):
		# Un bottone avvisato che qualcosa sta scorrendo smette di essere premuto.
		bottone.notification(Control.NOTIFICATION_SCROLL_BEGIN)


## Solo nella primissima run, al primo acquisto pronto, la camera entra da sola negli strati, una volta, per insegnare il
## gesto (R-COS-1978): aspetta che il dito si alzi e che niente copra la stella, e non lo fa se il giocatore e gia
## entrato da solo (la partita ricorda il gesto).
func entra_da_sola() -> bool:
	return (not partita.gesto_insegnato and partita.numero_run == 1 and camera_della_run.posizione == 0.0
		and camera_della_run.destinazione == 0.0 and not camera_della_run.dito_giu() and not stella_premuta
		and not _cuore_premuto and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not finestre.aperta()
		and not _la_run.foglio.aperto() and StratiDellaRun.acquisti_pronti(partita) > 0)


## Vero se il punto del disegno "punto" sta sul cuore della stella.
func sul_cuore(punto: Vector2) -> bool:
	var c := CameraDellaStella.cuore_a_schermo(camera_della_run.posizione, StratiDellaRun.stato(partita)["strati"].size())
	return punto.distance_to(c[0]) <= c[1]


## Quanto del secondo del cuore e passato, da 0 a 1, per l'anello che si chiude.
func quanto_tenuto_sul_cuore() -> float:
	return clampf(_tenuto_sul_cuore / SECONDI_SUL_CUORE, 0.0, 1.0) if _cuore_premuto else 0.0


## Il dito fermo sul cuore (R-COS-2091, R-COS-1974): dopo un secondo, con il cuore pieno parte la fine; prima, si apre
## la conferma del reset.
func conta_il_cuore(delta: float) -> void:
	if not _cuore_premuto:
		return
	_tenuto_sul_cuore += delta
	if _tenuto_sul_cuore < SECONDI_SUL_CUORE:
		return
	_cuore_premuto = false
	_tocco_dovuto = false
	if not partita.puo_fare_reset():
		return
	if partita.avviso:
		fai_reset()
	else:
		chiedi_conferma_del_reset()


## L'app messa da parte con il dito sul cuore: il dito alzato puo non arrivare mai, e il secondo non riparte da solo.
func _notification(che_cosa: int) -> void:
	if che_cosa == NOTIFICATION_APPLICATION_FOCUS_OUT:
		# Il dito sulla stella, che se no continuerebbe a toccarla da solo, e la camera, che resterebbe ferma.
		lascia_la_stella()


func _process(delta: float) -> void:
	if not is_visible_in_tree() or not stella_solida_in_vista():
		# Lasciata la Run con il dito giu, il cuore non resta premuto.
		_cuore_premuto = false
		return
	conta_il_cuore(delta)
	# Un attimo dopo l'acquisto pronto, perche la stella appena nata si veda (R-COS-1977).
	_pronta_da = _pronta_da + delta if entra_da_sola() else 0.0
	if _pronta_da >= ATTESA_PRIMA_DI_ENTRARE:
		camera_della_run.vai(1.0)
	# La partita segue la camera, per riaprire sulla stessa vista (R-COS-1979).
	partita.ricorda_la_vista(camera_della_run.destinazione)


## Il dito fermo sulla stella in 3D (principale.gd lo chiama prima delle ripetizioni di chi tiene premuto): al momento
## della prima ripetizione da prima il tocco del dito, che cosi la Pulsazione conta per il suo istante.
func conta_il_tenuto(delta: float) -> void:
	_tenuto += delta
	if _tenuto >= 1.0 / RegoleCapitolo1.TAP_AL_SECONDO:
		_da_il_tocco()


func _da_il_tocco() -> void:
	if _tocco_dovuto:
		_tocco_dovuto = false
		partita.tocca_stella_accesa(zona_premuta, _fase_al_tocco)


func _zona_in_3d(punto: Vector2) -> String:
	var c := CameraDellaStella.centro_e_raggio(camera_della_run.posizione, StratiDellaRun.stato(partita)["strati"].size())
	return Tocco.STELLA if punto.distance_to(c[0]) <= c[1] else Tocco.GAS


## Con la stella accesa il dito tocca la stella o il gas attorno: si guarda la distanza dal centro della
## stella, misurato dalla camera (eventi_a_schermo.centro e raggio sono nella scena della stella).
func _zona_del_dito() -> String:
	var punto := eventi_a_schermo.get_local_mouse_position()
	return Tocco.STELLA if punto.distance_to(eventi_a_schermo.centro) <= eventi_a_schermo.raggio else Tocco.GAS


# ---------- la disposizione ----------

func _disponi_pannelli() -> void:
	_la_run.disponi_pannelli()


## Apre l'elenco degli elementi (per le prove a mano).
func apri_pannelli() -> void:
	_la_run.apri_l_elenco()


## Scorre l'elenco degli elementi aperto (per le prove a mano).
func scorri_gli_elementi(punti: int) -> void:
	_la_run.scorri_l_elenco(punti)


## Chiude cio che la Run ha aperto sopra la stella; falso se non c'e niente (il gesto indietro, R-GEN-354).
func indietro() -> bool:
	return _la_run.indietro()


## Lo spazio della scena della stella. call_deferred fa la misura alla fine del fotogramma, quando i contenitori hanno
## messo a posto i loro figli e le misure sono quelle vere.
func misura_area_della_stella() -> void:
	if not is_inside_tree():
		return
	_misura_dopo.call_deferred()


func _misura_dopo() -> void:
	# A fine fotogramma la scena puo essere gia uscita: dopo un codice importato riparte da capo (A-GEN-095).
	if not is_inside_tree():
		return
	var area_della_stella: Rect2 = _la_run.area_della_scena()
	var larghezza := area_della_stella.size.x
	eventi_a_schermo.position = area_della_stella.position
	eventi_a_schermo.size = area_della_stella.size
	tocco_a_schermo.position = area_della_stella.position
	tocco_a_schermo.size = area_della_stella.size
	compagno_a_schermo.position = area_della_stella.position
	compagno_a_schermo.size = area_della_stella.size
	disco_davanti.position = area_della_stella.position
	disco_davanti.size = area_della_stella.size
	arco_della_temperatura.position = area_della_stella.position
	arco_della_temperatura.size = area_della_stella.size
	# In fondo alla scena la frase della nube troppo piccola.
	var sotto_al_testo := area_della_stella.end.y - Stile.MARGINE_DELLA_SCENA
	_testo_innesco.position = Vector2(0.0, sotto_al_testo - Stile.ALTEZZA_DEL_TESTO_DELL_INNESCO)
	_testo_innesco.size = Vector2(larghezza, Stile.ALTEZZA_DEL_TESTO_DELL_INNESCO)
	_la_run.disponi(area_della_stella)
	area_della_stella_cambiata.emit(area_della_stella)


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
	finestre.aggiorna_la_pagina()
	var accesa := partita.fase == Partita.Fase.ACCESA
	# La temperatura del nucleo (R-COS-2053): solo nell'innesco di una stella, non nella nube troppo piccola.
	# La frase "Tocca o tieni premuta" sta sotto l'arco; qui resta solo la nube troppo piccola.
	arco_della_temperatura.visible = not accesa and partita.nube_piccola == null
	if arco_della_temperatura.visible:
		var gradi := partita.temperatura_del_nucleo()
		arco_della_temperatura.mostra(gradi / Partita.TEMPERATURA_DELL_ACCENSIONE, "%s / %d milioni di kelvin" % [
			Stile.decimale(gradi), int(Partita.TEMPERATURA_DELL_ACCENSIONE)])
	# La nube troppo piccola (R-COS-224): si comprime fino al bagliore del deuterio, poi si spegne. La scritta si
	# compone prima e si mette una volta: svuotata e riscritta si ricomporrebbe due volte a ogni giro.
	var della_nube := ""
	var nube := partita.nube_piccola
	if nube != null:
		if nube.fase == NubeTroppoPiccola.Fase.NUBE:
			della_nube = "%s\nTocca o tieni premuta la nube: è troppo piccola per diventare una stella\n%s %d / %d" % [
				Classi.NUBE["nome"], Nomi.numero("idrogeno"), int(nube.idrogeno), int(NubeTroppoPiccola.IDROGENO_DEL_BAGLIORE)]
		else:
			della_nube = "%s\nUn bagliore: brucia il %s, l'idrogeno pesante.\nLa fusione dell'idrogeno non parte." % [
				Classi.NUBE["nome"], Nomi.voce("Deuterio")]
	_testo_innesco.text = della_nube
	# Sulla stella in 3D il tocco serve sempre, per il gesto; nella run del Sole solo con un nodo del Tocco (R-COS-791).
	_area_della_stella.disabled = accesa and not partita.albero.ha_nodi_del_tocco() and not stella_solida_in_vista()
	_la_run.aggiorna()
	# La scheda del generatore aperta segue la run (R-COS-1378); chiusa, non si aggiorna piu.
	if _scheda != null:
		if _scheda.is_inside_tree() and _scheda.is_visible_in_tree():
			_scheda.aggiorna()
		else:
			_scheda = null


## Apre la scheda del generatore k (R-COS-1377, R-COS-1378): una finestra con la X, che si chiude anche toccando fuori
## e con il gesto indietro (R-GEN-338, R-GEN-354). Il titolo e il sottotitolo restano fermi, il conto scorre.
func apri_la_scheda(k: int) -> void:
	_scheda = SchedaDelGeneratore.new(partita, k)
	finestre.apri(_scheda.righe_della_finestra(), true, 2)


## Apre la scheda Disco (per le prove a mano).
func mostra_la_scheda_del_disco() -> void:
	_la_run.mostra_la_scheda_del_disco()


## Il nome del reset della classe della run, per i bottoni (R-COS-738): Supernova o Nebulosa planetaria.
func nome_del_reset() -> String:
	if partita.e_la_run_del_sole:
		return "Chiudi la run del Sole"
	return partita.nome_del_reset()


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


# ---------- le finestre: conferma, riepilogo, offline ----------

## La finestra del salvataggio di prima dell'albero degli elementi (R-COS-1454), nello stile delle novita: il perche della
## partita nuova, e dove e rimasta quella di prima.
func mostra_il_salvataggio_di_prima(dove: String) -> void:
	var righe := [Stile.testo("Una partita nuova", "Titolo"),
		Stile.testo(Nomi.nel_testo("L'albero del Cosmo è diventato l'albero degli elementi: ogni elemento, evento e classe si apre con il suo nodo, e la partita comincia dalle prime stelle. La partita di prima non si può portare nell'albero nuovo, quindi si ricomincia dal prologo."))]
	# Senza il nome il file non si e spostato, e non si dice che e da parte.
	if dove != "":
		righe.append(Stile.testo("La partita di prima non è cancellata: è messa da parte nel file %s." % dove.get_file(), "TestoPiccolo"))
	finestre.apri(righe, true)


## Un salvataggio che non si leggeva (Salvataggio.carica): "rotti" sono i file messi da parte, "recuperata" dice se
## la partita si e aperta lo stesso, dalla riserva. Si chiude con il bottone o con indietro ed Esc; un tocco fuori
## no, perche per sbaglio non la faccia sparire.
func mostra_il_salvataggio_rotto(rotti: Array, recuperata: bool) -> void:
	var che_cosa := "L'ultimo salvataggio non si leggeva: si è aperta la sua copia di riserva. Puoi aver perso gli ultimi momenti di gioco."
	if not recuperata:
		che_cosa = "Il salvataggio non si legge, e non c'è una copia che si legga: si comincia una partita nuova. Se hai un codice della partita, dopo il prologo puoi importarlo dalle Impostazioni."
	var righe := [Stile.testo("Salvataggio rotto", "Titolo"), Stile.testo(che_cosa)]
	var nomi := rotti.filter(func(f): return f != "").map(func(f): return f.get_file())
	if not nomi.is_empty():
		var dove := "Il file rotto non è cancellato: è messo da parte con il nome %s."
		if nomi.size() > 1:
			dove = "I file rotti non sono cancellati: sono messi da parte con i nomi %s."
		righe.append(Stile.testo(dove % ", ".join(nomi), "TestoPiccolo"))
	finestre.apri(righe, false, 1, [_bottone_che_chiude()])


## Il salvataggio non riesce mentre si gioca (R-GEN-510): finche dura, cio che si fa resta solo in memoria.
func mostra_il_salvataggio_non_riuscito() -> void:
	finestre.apri([Stile.testo("La partita non si salva", "Titolo"),
		Stile.testo("Se chiudi il gioco adesso, perdi ciò che hai fatto dall'ultimo salvataggio riuscito. Controlla lo spazio libero sul dispositivo: il gioco riprova da solo.")],
		false, 1, [_bottone_che_chiude()])


## Un codice importato che non si e riuscito a salvare: la partita di adesso resta.
func mostra_l_importazione_non_riuscita() -> void:
	finestre.apri([Stile.testo("Partita non importata", "Titolo"),
		Stile.testo("La partita del codice non si è potuta salvare, e quella di adesso resta com'è. Controlla lo spazio libero sul dispositivo e riprova.")],
		false, 1, [_bottone_che_chiude()])


## La pietra che chiude una finestra: avorio, la prossima cosa da fare senza comprare (R-GEN-489).
func _bottone_che_chiude(scritta: String = "Va bene") -> Button:
	var b := BottoneAFacce.pietra(scritta, BottoneAFacce.Veste.AVORIO)
	b.pressed.connect(finestre.chiudi)
	return b


## Le novita dopo un aggiornamento (R-GEN-330): tutte le versioni saltate, dalla piu recente, una aperta alla volta.
func mostra_novita(versioni: Array) -> void:
	if versioni.is_empty():
		return
	finestre.apri([Stile.testo("Novità", "Titolo"), _elenco_delle_novita(versioni)], true)


func _elenco_delle_novita(versioni: Array) -> ElencoDelleNovita:
	var elenco := ElencoDelleNovita.new(versioni)
	elenco.cambiata.connect(finestre.rimisura)
	return elenco


## Le Impostazioni (R-GEN-497), il foglio che apre l'ingranaggio: le opzioni di risparmio energetico (R-GEN-458), il
## codice della partita, le Novita e, nelle versioni di debug, gli strumenti di prova. La scala del gioco oggi e
## nascosta (R-GEN-495, _sezione_della_scala).
func apri_impostazioni() -> void:
	var novita := _riga_da_toccare("Novità", _mostra_tutte_le_novita)
	# Il codice della partita (A-GEN-095): copiarlo e importarlo.
	var copia := _riga_da_toccare("Copia il codice", mostra_il_codice)
	var importa := _riga_da_toccare("Importa un codice", chiedi_il_codice)
	# Si chiude con la X in alto, senza un bottone in fondo (R-GEN-339).
	finestre.apri([Stile.testo("Impostazioni", "Titolo")] + _sezione_della_scala()
		+ [Stile.sezione("Risparmio energetico")] + _opzioni_di_risparmio()
		+ [Stile.sezione("La tua partita"), copia, importa, Stile.sezione("Il gioco"), novita] + _strumenti_di_prova(),
		true)


## Una riga da toccare delle Impostazioni: il nome a sinistra e una punta a destra. Il tocco chiude il foglio e fa
## quello che dice.
func _riga_da_toccare(nome: String, fai: Callable) -> Button:
	var b := Finestre.riga_del_foglio(nome)
	b.draw.connect(func(): Stile.disegna_la_punta(b))
	b.pressed.connect(func():
		finestre.chiudi()
		fai.call())
	return b


## Solo nelle versioni di debug (OS.is_debug_build: l'APK dev e il gioco lanciato dall'editor), per provare l'albero
## senza giocare le run che servono: "Metallicita infinita" da molta piu metallicita di quanta ne costino i nodi. Le
## regole restano: i nodi si comprano al reset, con i loro altri requisiti. Nelle versioni per gli amici, in release,
## la sezione non c'e.
func _strumenti_di_prova() -> Array:
	if not OS.is_debug_build():
		return []
	var infinita := BottoneAFacce.pietra("Metallicità infinita", BottoneAFacce.Veste.BLU)
	infinita.pressed.connect(func():
		finestre.chiudi()
		partita.aggiungi_metallicita(METALLICITA_DI_PROVA))
	return [Stile.sezione("Prova"), infinita]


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
	var incolla := BottoneAFacce.pietra("Incolla", BottoneAFacce.Veste.BLU)
	incolla.pressed.connect(func(): campo.text = DisplayServer.clipboard_get())
	var importa := BottoneAFacce.pietra("Importa", BottoneAFacce.Veste.AVORIO)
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
		campo, esito, bottoni, Stile.spazio(Stile.ALTEZZA_LASCIATA_ALLA_TASTIERA)], true)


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
	var annulla := _bottone_che_chiude("Annulla")
	var sostituisci := BottoneAFacce.pietra_del_reset("Sostituisci")
	sostituisci.pressed.connect(func():
		finestre.chiudi()
		partita_importata.emit(nuova, letto["istante"]))
	# Sotto, piu vicina al pollice, la scelta che non perde niente.
	finestre.apri([Stile.testo("Sostituire la partita?", "Titolo"),
		Stile.sezione("Adesso"), Stile.testo(_riassunto(partita)),
		Stile.sezione("Nel codice"), Stile.testo(_riassunto(nuova)),
		Stile.testo(riga_del_codice(letto["istante"], letto["versione"]), "TestoPiccolo"),
		Stile.testo("La partita di adesso sarà persa. Il tempo da quando il codice è stato fatto conta come offline, come quando si riapre il gioco.")],
		false, 1, [sostituisci, annulla])


## Una partita in una riga: la run, il capitolo e la metallicità totale.
func _riassunto(p: Partita) -> String:
	return "Run %d · capitolo %d · metallicità totale %s" % [p.numero_run, p.capitolo(), p.metallicita_totale.testo()]


## Quando e con quale versione e stato fatto il codice che si sta per caricare, con la data e l'ora del dispositivo:
## "Codice fatto il 27/11/2026 14:05, ...", "l'08/12/2026" per l'otto e l'undici del mese.
static func riga_del_codice(istante: float, versione: String) -> String:
	var fuso: int = Time.get_time_zone_from_system().get("bias", 0)
	var d := Time.get_datetime_dict_from_unix_time(int(istante) + fuso * 60)
	# Il primo del mese si legge "il primo", non "l'uno".
	var articolo := "il " if d["day"] == 1 else Nomi.davanti_al_numero("il", str(d["day"]))
	return "Codice fatto %s%02d/%02d/%d %02d:%02d, con la versione %s." % [
		articolo, d["day"], d["month"], d["year"], d["hour"], d["minute"], versione]


## La sezione della scala nella finestra dell'ingranaggio: niente finche la scala e nascosta (R-GEN-495).
func _sezione_della_scala() -> Array:
	if not Scala.IN_GIOCO:
		return []
	return [Stile.sezione("Grandezza del gioco"), _gradini_della_scala()]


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
			apri_impostazioni.call_deferred())
		riga.add_child(b)
	return riga


## Le opzioni di risparmio energetico (R-GEN-458), una per riga, con i nomi di R-GEN-459: ognuna si accende e si
## spegne da sola, con la sua levetta. Un tocco sulla riga salva la scelta e la mette in pratica subito; il foglio
## resta aperto.
func _opzioni_di_risparmio() -> Array:
	var righe := []
	for opzione in RisparmioEnergetico.OPZIONI:
		var b := Finestre.riga_del_foglio(RisparmioEnergetico.NOMI[opzione])
		b.toggle_mode = true
		b.button_pressed = RisparmioEnergetico.accesa(opzione)
		# Premuta vuol dire accesa: lo dice la levetta, e la riga non resta illuminata.
		for stato in ["pressed", "hover_pressed"]:
			b.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
		b.draw.connect(_disegna_la_levetta.bind(b))
		b.toggled.connect(func(acceso: bool):
			RisparmioEnergetico.cambia(opzione, acceso)
			RisparmioASchermo.applica()
			b.queue_redraw())
		righe.append(b)
	return righe


## La levetta a facce, a destra della riga: la pietrina avorio a destra e il fondo chiaro quando e accesa.
func _disegna_la_levetta(b: Button) -> void:
	var misura := Stile.LEVETTA
	var da := Vector2(b.size.x - misura.x, (b.size.y - misura.y) / 2.0)
	var accesa := b.button_pressed
	b.draw_colored_polygon(PackedVector2Array(StradaDellaTavola.esagono(da, misura)),
		Stile.C_LEVETTA_ACCESA if accesa else Stile.C_STRADA)
	var pietra := Vector2(misura.y * 1.1, misura.y)
	var dove := da + Vector2(misura.x - pietra.x if accesa else 0.0, 0.0)
	b.draw_colored_polygon(PackedVector2Array(StradaDellaTavola.esagono(dove, pietra)), Stile.C_INCHIOSTRO)


## Novita dall'ingranaggio: la versione di adesso, poi le novita di tutte le versioni (R-GEN-335).
## Cinque tocchi sulla versione di adesso accendono o spengono la modalita debug (R-GEN-336).
func _mostra_tutte_le_novita() -> void:
	var versione: String = ProjectSettings.get_setting("application/config/version", "")
	var adesso := Stile.testo("Versione di adesso: %s" % versione)
	_conta_i_tocchi(adesso)
	# Ferme in alto: il titolo con la X e la versione di adesso (R-GEN-339).
	finestre.apri([Stile.testo("Novità", "Titolo"), adesso, _elenco_delle_novita(Novita.VERSIONI)], true, 2)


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


## La conferma del reset (R-COS-742): tenendo premuto il cuore.
func chiedi_conferma_del_reset() -> void:
	var supernova := BottoneAFacce.pietra_del_reset(nome_del_reset())
	supernova.pressed.connect(supernova_dalla_conferma)
	var bottoni := [supernova, _bottone_che_chiude("Continua la run")]
	if partita.e_la_run_del_sole:
		finestre.apri([Stile.testo("Chiudere la run del Sole?", "Titolo"),
			Stile.testo("Si gioca una volta sola: le lune e gli anelli che mancano non arriveranno più. La chiusura non dà metallicità.")],
			false, 1, bottoni)
		return
	finestre.apri([Stile.testo("Fare il reset adesso?", "Titolo"),
		Stile.testo("La run ricomincia dall'innesco. Il reset dà %s di metallicità." %
			partita.metallicita_del_reset().testo())], false, 1, bottoni)


## Il bottone Supernova della conferma: prima chiude la conferma, poi fa il reset: con la conferma
## ancora aperta il riepilogo resterebbe in coda dietro di lei.
func supernova_dalla_conferma() -> void:
	finestre.chiudi()
	fai_reset()


## Il reset e la fine della run (da R-COS-2014): in riepilogo_del_reset.gd.
func fai_reset() -> void:
	RiepilogoDelReset.fai_reset(self)


## Apre il banco delle ricette (R-COS-934), dalla scena della stella o dalla pagina della fine della run, a cui chiudendo
## si torna.
func apri_il_banco() -> void:
	FinestraDelBanco.apri(partita, finestre, aggiorna)


## Il dito lascia la stella: all'uscita dall'app, e quando la pagina della fine la copre (se no, tenendo premuto durante un
## reset automatico, la nube nuova si accenderebbe sotto la pagina e la chiuderebbe).
func lascia_la_stella() -> void:
	_cuore_premuto = false
	stella_premuta = false
	_tocco_dovuto = false
	camera_della_run.lascia()


## Scegli la stella, con il compagno (R-COS-219, R-COS-933): in scelta_della_stella.gd.
func apri_la_scelta(fascia := "") -> void:
	RiepilogoDelReset.apri_la_scelta(self, fascia)


## La nube troppo piccola si e spenta (R-COS-224): in riepilogo_del_reset.gd.
func _nube_spenta() -> void:
	RiepilogoDelReset.nube_spenta(self)


## Che cosa e successo mentre il giocatore era via (R-COS-551, R-COS-2122): in alto una frase con il tempo, poi le note
## che servono e gli elementi guadagnati, uno per riga. Si chiude solo con "Continua".
func mostra_offline(esito: Dictionary) -> void:
	# Un'assenza di meno di un minuto conta, ma non merita una finestra.
	if esito.is_empty() or esito["secondi_via"] < 60.0:
		return
	var righe := [Stile.testo("Mentre eri via", "Titolo"),
		Stile.testo("Assente per %s: contano %s ore, che valgono %d secondi di run." % [
			_durata(esito["secondi_via"]), Stile.decimale(esito["secondi_contati"] / 3600.0),
			int(esito["secondi_di_run"])])]
	righe.append_array(_note_dell_assenza(esito))
	var guadagni: Dictionary = esito["guadagni"]
	for e in R.elementi_in_ordine():
		if guadagni.has(e) and not guadagni[e].e_zero():
			righe.append(_riga_del_guadagno(e, guadagni[e]))
	if esito["avviso_arrivato"]:
		righe.append(Stile.testo(TestoDelCuore.avviso_offline(partita)))
	# Fermi in alto il titolo e la frase; "Continua" e fermo in fondo, anche con molti elementi.
	finestre.apri(righe, false, 2, [_bottone_che_chiude("Continua")])
	aggiorna()


## Cio che l'assenza ha fatto oltre agli elementi: le ore massime, i reset, il banco, i Lampi e le novae.
func _note_dell_assenza(esito: Dictionary) -> Array:
	var righe := []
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
	return righe


## Un elemento guadagnato: il nome con il suo tassello, e a destra quanto, in grande (R-COS-2122).
static func _riga_del_guadagno(elemento: String, quanto: NumeroGrande) -> HBoxContainer:
	var riga := HBoxContainer.new()
	var nome := Stile.cella(Nomi.elemento(elemento), "SullaRoccia")
	nome.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	riga.add_child(nome)
	var numero := TestoConTasselli.nuovo("+%s" % quanto.testo(), "NumeroDelDato", TestoConTasselli.Modo.INTERO)
	numero.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	riga.add_child(numero)
	return riga


static func _durata(secondi: float) -> String:
	if secondi < 120.0:
		return "%d secondi" % int(secondi)
	if secondi < 7200.0:
		return "%d minuti" % int(secondi / 60.0)
	return "%s ore" % Stile.decimale(secondi / 3600.0)
