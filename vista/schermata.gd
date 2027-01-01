class_name Schermata
extends PanelContainer
## La base delle schermate che si aprono dalla barra: Tavola, Album, Albero. Copre la stella, finisce
## sopra la barra, e ha in alto un titolo e sotto un corpo che scorre.
##
## Le schermate vere "estendono" questa classe (extends Schermata): ne ereditano i pezzi e scrivono
## solo il loro contenuto in costruisci() e aggiorna(). In C# sarebbe una classe base con metodi
## virtuali; in GDScript basta riscrivere la funzione con lo stesso nome.

var partita: Partita
## Il titolo puo essere il nome di un elemento, con il numero nel tassello (R-COS-816).
var titolo := TestoConTasselli.nuovo("", "Titolo", TestoConTasselli.Modo.INTERO)
## La riga in alto a destra del titolo: per esempio la metallicita spendibile nell'Albero.
var accanto_al_titolo := Label.new()
## Il corpo che scorre: le schermate ci aggiungono i loro nodi.
var corpo := VBoxContainer.new()
var _scorri := ScrollContainer.new()


func _init(la_partita: Partita) -> void:
	partita = la_partita


func _ready() -> void:
	theme = Stile.tema()
	var fondo := Stile.cielo(Stile.C_FONDO)
	fondo.set_content_margin_all(Stile.MARGINE_DELLA_LASTRA)
	add_theme_stylebox_override("panel", fondo)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	offset_bottom = -Barra.ALTEZZA
	# Sotto la fascia della barra di stato e della fotocamera (R-GEN-337); di nuovo quando cambia la
	# scala del gioco (R-GEN-495), che cambia quanti punti la fascia copre.
	offset_top = Stile.margine_alto(get_viewport())
	get_viewport().size_changed.connect(func(): offset_top = Stile.margine_alto(get_viewport()))
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_SCHERMATA)
	add_child(colonna)
	var riga := HBoxContainer.new()
	titolo.theme_type_variation = "Titolo"
	titolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga.add_child(titolo)
	accanto_al_titolo.theme_type_variation = "TestoPiccolo"
	riga.add_child(accanto_al_titolo)
	colonna.add_child(riga)
	_scorri.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scorri.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	corpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	corpo.add_theme_constant_override("separation", Stile.SPAZIO_NEL_CORPO_DELLA_SCHERMATA)
	_scorri.add_child(corpo)
	colonna.add_child(_scorri)
	costruisci()


## Le schermate la riscrivono: costruiscono i loro nodi una volta.
func costruisci() -> void:
	pass


## Le schermate la riscrivono: rileggono la partita quando la schermata si apre e quattro volte
## al secondo mentre e aperta.
func aggiorna() -> void:
	pass


## Il giro quattro volte al secondo diviso in passi, uno a fotogramma (R-GEN-556). Chi in aggiorna() fa un lavoro lungo
## la riscrive.
func passi_dell_aggiornamento() -> Array[Callable]:
	return [aggiorna]


## Riporta il corpo in cima: serve quando si apre la schermata.
func torna_in_cima() -> void:
	_scorri.scroll_vertical = 0


## Scorre il corpo fino a quei punti: per le prove a mano (--scorri-schermata).
func scorri_a(pixel: int) -> void:
	_scorri.scroll_vertical = pixel
