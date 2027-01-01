class_name ElencoDegliAlbum
extends GridContainer
## L'elenco degli album oltre a Elementi, che e la Tavola: due per riga, sulla notte, dal guardare piu da vicino al
## guardare piu da lontano (R-COS-2346, R-COS-2349). Di un album aperto il disegno, il nome e quante voci ci sono;
## toccato, si apre. Un album chiuso sta al suo posto, con il disegno e il nome spenti e quando si apre (R-COS-2352).

const D := preload("res://logica/dati_degli_album.gd")
## Il disegno di ogni album: la forma di una voce, o un disegno suo (immagini_dei_destini.gd).
const DISEGNI := {"Pianeti": "terra", "Sistema Solare": "sistema", "Galassia": "galassia", "Ragnatela cosmica": "rete"}
const VOCI := {"Isotopi": "Ferro-56", "Destini stellari": "Buco nero stellare"}

## Toccato un album aperto.
signal apri(album: String)


## La testa dell'elenco, che la schermata mette sopra la lista che scorre, ferma.
var testa: FasciaDellaLista


func _init() -> void:
	columns = 2
	add_theme_constant_override("h_separation", 0)
	add_theme_constant_override("v_separation", int(Stile.SPAZIO_TRA_GLI_ALBUM))
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func riempi(partita: Partita, figure: FigureDelleVoci) -> void:
	testa = FasciaDellaLista.new()
	testa.dentro.add_child(Stile.testo("Album", "Titolo"))
	for i in TestiDelleSchede.DAL_PIU_PICCOLO.size():
		add_child(_album(partita, figure, TestiDelleSchede.DAL_PIU_PICCOLO[i]))


func _album(partita: Partita, figure: FigureDelleVoci, album: String) -> MarginContainer:
	var aperto := partita.album.aperto(album)
	var casella := MarginContainer.new()
	casella.name = album
	casella.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	casella.mouse_filter = Control.MOUSE_FILTER_PASS
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", 0)
	colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var disegno := _disegno(figure, album, not aperto)
	disegno.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	colonna.add_child(disegno)
	var ottenute := partita.album.ottenute(album, partita.capitolo()) if aperto else 0
	var tutte := partita.album.tutte(album, partita.capitolo()) if aperto else 0
	var sotto := "completo" if ottenute >= tutte else "%d di %d" % [ottenute, tutte]
	if not aperto:
		for a in D.ALBUM:
			if a["nome"] == album:
				sotto = a["si_apre"]
	var nome := Stile.testo(album, "TitoloDelloStrato")
	var conto := Stile.testo(sotto, "SullaRoccia")
	if not aperto:
		nome.add_theme_color_override("font_color", Stile.C_SPENTO)
	if not aperto or ottenute >= tutte:
		conto.add_theme_color_override("font_color", Stile.C_SPENTO)
	for scritta: TestoConTasselli in [nome, conto]:
		scritta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		colonna.add_child(scritta)
	casella.add_child(colonna)
	if aperto:
		var tocco := VistaDellAlbum.bottone_trasparente()
		tocco.pressed.connect(func(): apri.emit(album))
		casella.add_child(tocco)
	return casella


## Il disegno di un album, un quadrato; di un album chiuso e spento.
func _disegno(figure: FigureDelleVoci, album: String, spento: bool) -> Control:
	var misura := Vector2.ONE * Stile.LATO_DEL_DISEGNO_DELL_ALBUM
	var forma: Dictionary = FormeDelleVoci.della_voce(VOCI[album]) if VOCI.has(album) \
		else {"famiglia": "destino", "disegno": DISEGNI[album]}
	var disegno := figure.figura("disegno di %s" % album, forma, misura)
	if spento:
		disegno.material = FigureDelleVoci.materiale_spento(Stile.C_FIGURA_SPENTA)
	disegno.name = "Disegno"
	disegno.custom_minimum_size = misura
	disegno.set_meta("spento", spento)
	return disegno

