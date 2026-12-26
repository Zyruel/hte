class_name CompagnoNellaScelta
extends VBoxContainer
## Il compagno in Scegli la stella, dal capitolo 3 (R-COS-2121): "Accanto alla stella", la frase di quello scelto e una
## fila di corpi, "Nessuno" per primo, tutti in vista. Un resto che non si puo mettere al posto e spento, e toccato dice
## lo stesso il suo nome e che cosa fa: il posto non cambia.

## Il resto al posto e cambiato.
signal cambiato

var _partita: Partita
var _frase := Stile.testo("", "SopraNellaFascia")
## Le caselle per resto ("" e Nessuno): le prove le premono.
var caselle := {}


func _init(p: Partita, figure: FigureDelleVoci) -> void:
	_partita = p
	add_theme_constant_override("separation", Stile.SPAZIO_NEL_COMPAGNO)
	add_child(Stile.testo("Accanto alla stella", "TestoPiccolo"))
	_frase.custom_minimum_size.y = Stile.ALTEZZA_DELLA_FRASE_DEL_COMPAGNO
	add_child(_frase)
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 0)
	for resto in [""] + Compagno.RESTI:
		var casella := _casella(resto, figure)
		casella.pressed.connect(_tocca.bind(resto))
		fila.add_child(casella)
		caselle[resto] = casella
	add_child(fila)
	_mostra(p.compagno.resto)


## Il nome della voce del resto e la sua forma servono anche alla pagina, per il compagno accanto alla stella.
static func immagine(figure: FigureDelleVoci, resto: String, misura: float) -> TextureRect:
	return figure.figura("compagno " + resto, FormeDelleVoci.della_voce(resto), Vector2.ONE * misura)


## Il corpo di un resto nella fila: l'immagine della sua voce (per Nessuno un trattino), spenta se non si puo mettere al
## posto, e sotto la sua riga.
func _casella(resto: String, figure: FigureDelleVoci) -> CasellaConAnello:
	var al_posto := _al_posto(resto)
	var figura: TextureRect = null
	if resto != "":
		figura = immagine(figure, resto, Stile.FIGURA_DEL_COMPAGNO)
		if not al_posto:
			figura.material = FigureDelleVoci.materiale_spento(Stile.C_FIGURA_SPENTA)
	return CasellaConAnello.new(Stile.CASELLA_DEL_COMPAGNO, Stile.ANELLO_DEL_COMPAGNO, figura, _sotto(resto),
		Stile.C_INCHIOSTRO if al_posto else Color(0, 0, 0, 0))


## Vero se il resto si puo mettere al posto adesso, o c'e gia.
func _al_posto(resto: String) -> bool:
	return resto == "" or _partita.compagno.resto == resto or _partita.puo_scegliere_il_compagno(resto)


## La riga sotto il corpo: le copie, o perche non si puo.
func _sotto(resto: String) -> String:
	if resto == "":
		return "Nessuno"
	if not resto in Compagno.NEL_PROTOTIPO:
		return "Si apre più avanti"
	if resto in Compagno.DAL_CAPITOLO_5 and _partita.capitolo() < 5:
		# Lo spazio che non va a capo: il 5 resta con la sua parola.
		return "Dal capitolo\u00a05"
	var copie := _partita.album.copie_di(resto)
	return "non ancora nell'album" if copie == 0 else "×%d" % copie


func _tocca(resto: String) -> void:
	if _partita.scegli_compagno(resto):
		cambiato.emit()
		_mostra(_partita.compagno.resto)
	else:
		_mostra(resto)


## La frase di un resto: il suo nome e che cosa fa (R-COS-953); l'anello resta su quello al posto.
func _mostra(resto: String) -> void:
	var cosa_fa := Nomi.nel_testo(Compagno.CHE_COSA_FA[resto])
	if resto == "":
		_frase.text = cosa_fa
	elif _partita.compagno.resto == resto:
		_frase.text = "%s. %s" % [Nomi.voce(resto), cosa_fa]
	else:
		_frase.text = "%s (%s). %s" % [Nomi.voce(resto), _sotto(resto).to_lower(), cosa_fa]
	for r in caselle:
		caselle[r].segna(_partita.compagno.resto == r)
