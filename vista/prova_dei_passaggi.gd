class_name ProvaDeiPassaggi
extends Control
## La prova dei sette passaggi della discesa (prompt 138): apre l'albero pronto a ognuno, con il nodo che apre il livello
## da comprare, sopra la schermata vera. Usa una partita finta, che non si salva mai, e un ricordo di cio che si e visto
## tutto suo: la partita del giocatore non cambia. Si apre dal bottone "Passaggi" delle versioni di debug (l'APK dev), o
## con --passaggio=N. Le frecce passano al passaggio prima o dopo, e rifanno da capo anche lo stesso.

const QUANTI := 7

## Il passaggio che si prova, da 1 a 7.
var numero := 1
## La schermata dell'albero di prova.
var schermata: SchermataAlbero
var _finestre: Finestre
var _vera: SchermataAlbero


func _init(vera: SchermataAlbero, le_finestre: Finestre, passaggio: int = 1) -> void:
	_vera = vera
	_finestre = le_finestre
	numero = wrapi(passaggio, 1, QUANTI + 1)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	# Cambiando schermata dalla barra la prova si chiude.
	_vera.visibility_changed.connect(_se_la_vera_si_nasconde)
	_rifai()


## Il nodo che apre il livello del passaggio "n".
static func nodo_del_passaggio(n: int) -> String:
	return ZoneDellAlbero.ZONE[ZoneDellAlbero.STRATI + n - 1]["apre"]


## Una partita pronta al passaggio "n": comprato tutto cio che sta sopra il suo nodo, con i capitoli di prima aperti, i
## requisiti del nodo soddisfatti e metallicita in abbondanza, al reset, dove i nodi si comprano.
static func partita_pronta(n: int) -> Partita:
	var p := Partita.new()
	p.prologo = Prologo.gia_fatto(false)
	var apre := nodo_del_passaggio(n)
	var posizioni := FormaDellAlbero.posizioni()
	for nodo in Albero.NODI_DELL_ALBERO:
		var id: String = nodo["id"]
		# Restano da comprare anche gli altri nodi che aprono lo stesso passaggio, e i loro figli.
		var da_comprare := AlberoDegliElementi.nodi_del_passaggio(apre)
		if not id in da_comprare and not nodo.get("genitore", "") in da_comprare and posizioni[id].y < posizioni[apre].y:
			p.albero.livelli[id] = 1
	# Cio che il nodo chiede puo stare anche alla sua stessa altezza.
	var chiesti: Array = [String(Albero.nodo_dell_albero(apre).get("genitore", ""))]
	chiesti.append_array(AlberoDegliElementi.nodi_chiesti(apre))
	chiesti.append_array(AlberoDegliElementi.fratelli_prima(apre))
	for id in chiesti:
		if id != "":
			p.albero.livelli[id] = 1
	# I capitoli prima di quello che il passaggio apre: i passaggi dal 2 in su aprono il capitolo con il loro numero.
	for c in range(3, n):
		p.apri_il_capitolo(c)
	p.metallicita_totale = NumeroGrande.da(1.0e7)
	p.metallicita_spendibile = NumeroGrande.da(1.0e7)
	# Cio che i nodi di capitolo chiedono alla partita: kilonove, resti, pianeti, uranio e torio, censimento.
	p.banco.kilonove_totali = 1
	for resto in Classi.RESTI_DEL_CAPITOLO_3:
		p.album.aggiungi_copia(resto[0])
	for voce in Capitolo6.VOCI_COMUNI_DEI_PIANETI:
		p.album.aggiungi_copia(voce)
	p.album.aggiungi_copia(Capitolo7.ELIOSFERA)
	for elemento in ["uranio", "torio"]:
		p.elementi_totali[elemento] = NumeroGrande.da(1.0e6)
	p.censimento.contatori[Censimento.PARTI.keys()[0]] = 1.0e4
	# La supernova da collasso e del tronco: non si compra, e pronta da prendere.
	if AlberoDegliElementi.del_tronco(apre):
		p.albero.pronti.assign([apre])
	# Le zone sopra sono gia viste: parte solo il passaggio del nodo da comprare.
	p.passaggi_visti = AlberoDegliElementi.passaggi_aperti(p.albero)
	p.al_reset = true
	return p


func _rifai() -> void:
	if schermata != null:
		remove_child(schermata)
		schermata.queue_free()
	var p := partita_pronta(numero)
	schermata = SchermataAlbero.new(p, _finestre)
	schermata.di_prova = true
	add_child(schermata)
	# Il ricordo suo, per non toccare quello della partita vera.
	schermata.albero.ricordo = AlberoDisegnato.ricordo_vuoto()
	schermata.albero.add_child(_comandi())
	schermata.aggiorna()
	schermata.porta_al_nodo(nodo_del_passaggio(numero))


func _comandi() -> HBoxContainer:
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", 8)
	riga.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	riga.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	riga.offset_top = 40.0
	riga.offset_right = -8.0
	for coppia in [["‹", func(): vai_al_passaggio(numero - 1)], ["%d di %d" % [numero, QUANTI], func(): vai_al_passaggio(numero)],
			["›", func(): vai_al_passaggio(numero + 1)], ["Chiudi", chiudi]]:
		var bottone := Stile.bottone(coppia[0])
		BottoneAFacce.vesti(bottone, BottoneAFacce.Veste.BLU)
		bottone.pressed.connect(coppia[1])
		riga.add_child(bottone)
	return riga


## Passa al passaggio "n" (dal 7 si torna all'1), con una partita nuova.
func vai_al_passaggio(n: int) -> void:
	numero = wrapi(n, 1, QUANTI + 1)
	_rifai()


## Compra il nodo del passaggio, come il bottone della sua scheda.
func compra() -> void:
	schermata.compra(nodo_del_passaggio(numero))


## Il gesto indietro: prima il passaggio o la scheda, poi la prova.
func indietro() -> void:
	if not schermata.indietro():
		chiudi()


func chiudi() -> void:
	_vera.prova = null
	get_parent().remove_child(self)
	queue_free()


func _se_la_vera_si_nasconde() -> void:
	if not _vera.is_visible_in_tree():
		chiudi()
