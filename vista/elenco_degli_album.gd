class_name ElencoDegliAlbum
extends VBoxContainer
## L'elenco degli album oltre a Elementi, che e la Tavola: sei bande di roccia a tutta larghezza, senza riquadri, dal
## guardare piu da vicino al guardare piu da lontano (R-COS-2054, R-COS-2056). Di un album aperto la grandezza, il nome,
## le voci ottenute con la barra, il bonus di adesso e a destra un disegno che esce dallo schermo; toccata, la banda apre
## l'album. Un album chiuso sta al suo posto, piu basso e blu spento (R-COS-2074), con la grandezza, il nome, quando
## si apre e il suo disegno spento (R-COS-2073).

const D := preload("res://logica/dati_degli_album.gd")
## La voce di ogni album che fa il disegno della sua banda; il Sistema Solare ha le orbite.
const DISEGNI := {"Isotopi": "Ferro-56", "Destini stellari": "Pulsar", "Pianeti": "Terra",
	"Galassia": "Bracci a spirale", "Ragnatela cosmica": "Filamento"}

## Toccata la banda di un album aperto.
signal apri(album: String)


## La testa dell'elenco, che la schermata mette sopra la lista che scorre, ferma.
var testa: FasciaDiRoccia


func _init() -> void:
	add_theme_constant_override("separation", 0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func riempi(partita: Partita, figure: FigureDelleVoci) -> void:
	testa = FasciaDiRoccia.new(Stile.C_SOPRA_LA_STRADA, 1, Stile.MARGINE_SOPRA_NELLA_FASCIA)
	var riga := HBoxContainer.new()
	var titolo := Stile.testo("Dal più piccolo al più grande", "TitoloDelloStrato")
	titolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga.add_child(titolo)
	var capitolo := TestoConTasselli.nuovo("capitolo %d" % partita.capitolo(), "PiccoloSullaRoccia",
		TestoConTasselli.Modo.INTERO)
	capitolo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	riga.add_child(capitolo)
	testa.dentro.add_child(riga)
	# Il posto del bordo spezzato della prima banda, che la lista altrimenti taglierebbe dritto.
	add_child(Stile.spazio(int(Stile.ONDA_DEL_TERRENO)))
	var chiusi := 0
	for i in TestiDelleSchede.DAL_PIU_PICCOLO.size():
		var album: String = TestiDelleSchede.DAL_PIU_PICCOLO[i][0]
		if partita.album.aperto(album):
			add_child(_banda(partita, figure, album, TestiDelleSchede.DAL_PIU_PICCOLO[i][1], i))
		else:
			add_child(_banda_chiusa(figure, album, TestiDelleSchede.DAL_PIU_PICCOLO[i][1], chiusi, i))
			chiusi += 1


func _banda(partita: Partita, figure: FigureDelleVoci, album: String, grandezza: String, i: int) -> MarginContainer:
	var banda := MarginContainer.new()
	banda.name = album
	var fascia := FasciaDiRoccia.new(Stile.C_DELL_ALBUM[album], 30 + i * 7)
	fascia.custom_minimum_size.y = Stile.ALTEZZA_DELLA_BANDA_DELL_ALBUM
	fascia.add_theme_constant_override("margin_right", Stile.SPAZIO_PER_IL_DISEGNO)
	fascia.dentro.alignment = BoxContainer.ALIGNMENT_CENTER
	fascia.dentro.add_child(Stile.testo(grandezza, "SopraNellaFascia"))
	fascia.dentro.add_child(Stile.testo(album, "NomeNellaScheda"))
	var ottenute := VistaDellAlbum.ottenute(partita, album)
	var tutte := VistaDellAlbum.tutte(partita, album)
	var conto := Stile.testo("%d / %d%s" % [ottenute, tutte, " completo" if ottenute >= tutte else ""], "SullaRoccia")
	if ottenute >= tutte:
		conto.add_theme_color_override("font_color", Stile.C_COMPLETO)
	fascia.dentro.add_child(conto)
	fascia.dentro.add_child(Stile.barra_a_punte(float(ottenute) / maxf(tutte, 1.0), Stile.BARRA_NELLA_BANDA,
		Stile.C_FILO_DELLA_STRADA, Stile.C_STRADA, false))
	var bonus := TestiDelleSchede.bonus_in_breve(partita, album)
	if bonus != "":
		fascia.dentro.add_child(Stile.testo(bonus, "PiccoloSullaRoccia"))
	banda.add_child(fascia)
	banda.add_child(_disegno(figure, album))
	var tocco := VistaDellAlbum.bottone_trasparente()
	tocco.pressed.connect(func(): apri.emit(album))
	banda.add_child(tocco)
	return banda


## Il disegno della banda, a destra, che esce dallo schermo; di un album chiuso e piu piccolo e spento.
func _disegno(figure: FigureDelleVoci, album: String, spento := false) -> Control:
	var posto := Control.new()
	posto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lato := Stile.LATO_DEL_DISEGNO_CHIUSO if spento else Stile.LATO_DEL_DISEGNO_DELL_ALBUM
	var alto := lato * Stile.ALTO_DEL_DISEGNO_DELL_ALBUM
	var disegno: Control
	if DISEGNI.has(album):
		disegno = figure.figura("banda %s" % album, FormeDelleVoci.della_voce(DISEGNI[album]), Vector2(lato, alto))
		if spento:
			disegno.material = FigureDelleVoci.materiale_spento(Stile.C_FIGURA_SPENTA)
	else:
		disegno = _orbite(Vector2(lato, alto), spento)
	disegno.name = "Disegno"
	disegno.set_meta("spento", spento)
	disegno.anchor_left = 1.0
	disegno.anchor_right = 1.0
	disegno.anchor_top = 0.5
	disegno.anchor_bottom = 0.5
	var fuori := 0.0 if spento else Stile.DISEGNO_FUORI_DALLO_SCHERMO
	disegno.offset_left = -lato + fuori
	disegno.offset_right = fuori
	disegno.offset_top = -alto / 2.0
	disegno.offset_bottom = alto / 2.0
	posto.add_child(disegno)
	return posto


## Il Sole e le sue orbite viste di sbieco, fino a Nettuno: un pianeta su ognuna.
func _orbite(misura: Vector2, spente: bool) -> Control:
	var orbita := Color(Stile.C_FIGURA_SPENTA if spente else Stile.C_FILO_DELLA_STRADA, 0.8 if spente else 0.35)
	var pianeta := Stile.C_FIGURA_SPENTA if spente else Stile.C_PIETRA_ARRIVATA
	var sole := Stile.C_SOLE_SPENTO if spente else Stile.C_PRONTO
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var centro := misura / 2.0
		for k in range(8, 0, -1):
			var raggio := misura.x / 2.0 * (0.16 + 0.105 * k)
			var punti := PackedVector2Array()
			for passo in 33:
				var a := TAU * passo / 32.0
				punti.append(centro + Vector2(cos(a) * raggio, sin(a) * raggio * Stile.SCHIACCIAMENTO_DELLE_ORBITE))
			c.draw_polyline(punti, orbita, 2.0, true)
			var dove := 2.1 * k + 0.7
			c.draw_circle(centro + Vector2(cos(dove) * raggio, sin(dove) * raggio * Stile.SCHIACCIAMENTO_DELLE_ORBITE),
				Stile.RAGGI_DEI_PIANETI_NEL_DISEGNO[k - 1], pianeta, true, -1.0, true)
		c.draw_circle(centro, misura.x * 0.075, sole, true, -1.0, true))
	return c


## Un album non ancora aperto: la sua banda, piu bassa e di un blu spento, con la grandezza, il nome, quando si apre e
## il disegno spento, cosi la scala dal piccolo al grande si legge fin dal primo capitolo (R-COS-2073). Non si tocca.
func _banda_chiusa(figure: FigureDelleVoci, album: String, grandezza: String, quanti: int, i: int) -> MarginContainer:
	var banda := MarginContainer.new()
	banda.name = album
	var fascia := FasciaDiRoccia.new(Stile.C_ALBUM_CHIUSO[quanti % Stile.C_ALBUM_CHIUSO.size()], 30 + i * 7)
	fascia.custom_minimum_size.y = Stile.ALTEZZA_DELLA_BANDA_CHIUSA
	# Il disegno spento sta tutto dentro lo schermo: le scritte gli lasciano tutta la sua larghezza.
	fascia.add_theme_constant_override("margin_right", int(Stile.LATO_DEL_DISEGNO_CHIUSO))
	fascia.dentro.alignment = BoxContainer.ALIGNMENT_CENTER
	var scritte :=[Stile.testo(grandezza, "SopraNellaFascia"), Stile.testo(album, "TitoloDelloStrato")]
	for a in D.ALBUM:
		if a["nome"] == album:
			scritte.append(Stile.testo(a["si_apre"], "PiccoloSullaRoccia"))
	for scritta: Control in scritte:
		scritta.add_theme_color_override("font_color", Stile.C_SPENTO)
		fascia.dentro.add_child(scritta)
	banda.add_child(fascia)
	banda.add_child(_disegno(figure, album, true))
	return banda
