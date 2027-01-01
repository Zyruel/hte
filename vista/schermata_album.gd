class_name SchermataAlbum
extends Schermata
## La schermata Album ha tre viste, una alla volta: l'elenco degli album (elenco_degli_album.gd), un album aperto
## (album_delle_voci.gd) e la scheda di una voce (scheda_di_una_voce.gd, la stessa della Tavola). Qui si passa dall'una
## all'altra. La scheda ha il suo scorrimento, cosi tornando l'album e dove era; l'elenco si ritrova dove lo si era
## lasciato. Si torna indietro con la freccia in alto o con il gesto indietro di Android (R-GEN-354).

## Mandato dal fondo di una scheda: principale.gd apre la scheda dell'elemento nella Tavola.
signal apri_elemento(elemento: String)

## Che cosa si vede: "" e l'elenco, altrimenti il nome dell'album; "voce" e la voce aperta.
var album_aperto := ""
var voce_aperta := ""
var _scheda: SchedaDellaVoce
## La testa dell'elenco o dell'album aperto, ferma sopra la lista che scorre.
var _in_testa := VBoxContainer.new()
## Le figure delle voci dell'album aperto, e i disegni delle bande dell'elenco.
var _figure := FigureDelleVoci.new()
var _firma := ""
## Dove era l'elenco, e il punto a cui portare la lista appena e impaginata (meno di 0: nessuno).
var _dove_era_l_elenco := 0
var _porta_a := -1
## Da quanti fotogrammi si aspetta di poterci arrivare.
var _attese := 0
## Oltre questi, il punto non c'e piu (una finestra del PC ingrandita): si va dove si puo.
const FOTOGRAMMI_DI_ATTESA := 10


func costruisci() -> void:
	# Gli album non hanno il titolo delle altre schermate: le bande vanno da un bordo all'altro, con il loro.
	titolo.get_parent().visible = false
	add_theme_stylebox_override("panel", Stile.cielo(Stile.C_SOPRA_LA_STRADA))
	var colonna: VBoxContainer = _scorri.get_parent()
	colonna.add_theme_constant_override("separation", 0)
	corpo.add_theme_constant_override("separation", 0)
	colonna.add_child(_in_testa)
	colonna.move_child(_in_testa, _scorri.get_index())
	add_child(_figure)
	_scheda = SchedaDellaVoce.new(partita)
	_scheda.visible = false
	_scheda.indietro_premuto.connect(func(): _vai(album_aperto, ""))
	_scheda.apri_elemento.connect(func(elemento: String): apri_elemento.emit(elemento))
	colonna.add_child(_scheda)
	# Le figure si buttano quando la schermata si lascia, per non tenere memoria video durante la run, e quando cambia la
	# misura della finestra, perche sono disegnate per i suoi pixel: la pagina poi le richiede.
	visibility_changed.connect(func():
		if not is_visible_in_tree():
			_butta_le_figure())
	get_viewport().size_changed.connect(_butta_le_figure)


func _butta_le_figure() -> void:
	_figure.butta()
	_firma = ""


## Quando si riapre dalla barra la schermata torna all'elenco, in cima.
func torna_all_elenco() -> void:
	album_aperto = ""
	voce_aperta = ""
	_firma = ""
	_dove_era_l_elenco = 0
	_porta_a = -1
	_figure.butta()


## Il gesto indietro (R-GEN-354): dalla voce all'album, dall'album all'elenco. Falso se non c'e niente
## da cui tornare.
func indietro() -> bool:
	if voce_aperta != "":
		_vai(album_aperto, "")
		return true
	if album_aperto != "":
		_vai("", "")
		return true
	return false


## Apre la scheda di una voce: dai rimandi della scheda di un elemento e dell'albero.
func apri_la_voce(album: String, voce: String) -> void:
	_vai(album, voce)


func aggiorna() -> void:
	var nella_scheda := voce_aperta != ""
	_scorri.visible = not nella_scheda
	_in_testa.visible = not nella_scheda
	_scheda.visible = nella_scheda
	if nella_scheda:
		_scheda.mostra_voce(album_aperto, voce_aperta)
		return
	# L'elenco e un album si ridisegnano solo se cambia qualcosa: le copie, i capitoli, la larghezza.
	# La barra dello scorrimento, quando c'e, prende il suo posto: le caselle si contano senza.
	var largo := get_viewport().get_visible_rect().size.x - 2.0 * Stile.MARGINE_DELLA_RUN \
		- _scorri.get_v_scroll_bar().get_combined_minimum_size().x
	var firma := "%s|%s|%s|%s|%s|%d|%d|%d" % [album_aperto, partita.album.copie, partita.album.falliti, partita.album.coda,
		partita.censimento.contatori, partita.numero_run, partita.capitolo(), int(largo)]
	if firma == _firma:
		return
	_firma = firma
	Stile.svuota(corpo)
	Stile.svuota(_in_testa)
	if album_aperto != "":
		var vista := VistaDellAlbum.new()
		vista.indietro_premuto.connect(func(): _vai("", ""))
		vista.apri_voce.connect(func(voce: String): _vai(album_aperto, voce))
		vista.riempi(partita, _figure, album_aperto, largo)
		_in_testa.add_child(vista.testa)
		corpo.add_child(vista)
	else:
		var elenco := ElencoDegliAlbum.new()
		elenco.apri.connect(func(album: String): _vai(album, ""))
		elenco.riempi(partita, _figure)
		_in_testa.add_child(elenco.testa)
		corpo.add_child(elenco)


func _vai(album: String, voce: String) -> void:
	if album_aperto == "" and voce_aperta == "":
		_dove_era_l_elenco = _scorri.scroll_vertical
	var altro_album := album != album_aperto
	if altro_album:
		# Le figure si tengono finche l'album e aperto (R-COS-2354).
		_figure.butta()
		_firma = ""
	album_aperto = album
	voce_aperta = voce
	if altro_album:
		# Vale anche arrivando dritti a una voce, da un rimando: tornando, l'album si apre in cima.
		_porta_a = _dove_era_l_elenco if album == "" else 0
		_attese = 0
	if voce != "":
		_scheda.dimentica()
		aggiorna()
		_scheda.scroll_vertical = 0
		return
	aggiorna()


## La lista si porta al suo punto appena Godot l'ha impaginata: prima non si sa quanto e alta.
func _process(_delta: float) -> void:
	if _porta_a < 0 or not _scorri.is_visible_in_tree() or corpo.size.y <= 0.0:
		return
	var barra := _scorri.get_v_scroll_bar()
	_attese += 1
	if barra.max_value - barra.page < _porta_a - 1.0 and _attese < FOTOGRAMMI_DI_ATTESA:
		return
	_scorri.scroll_vertical = _porta_a
	_porta_a = -1


func torna_in_cima() -> void:
	_porta_a = -1
	if voce_aperta != "":
		_scheda.scroll_vertical = 0
	else:
		_scorri.scroll_vertical = 0


## Per le prove a mano (--scorri-schermata): scorre cio che si vede.
func scorri_a(pixel: int) -> void:
	_porta_a = -1
	if voce_aperta != "":
		_scheda.scroll_vertical = pixel
	else:
		_scorri.scroll_vertical = pixel
