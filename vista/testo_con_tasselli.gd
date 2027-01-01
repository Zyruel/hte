class_name TestoConTasselli
extends Control
## Un testo che disegna i numeri degli elementi in un tassello, un quadratino chiaro come una casella
## della tavola (R-COS-816). Si usa al posto di una Label in tutto il gioco: la striscia, le tabelle,
## i costi, le frasi, i titoli, i bottoni delle caselle. Una Label di Godot non colora una parte del
## suo testo, quindi qui il testo si disegna a mano.
##
## Come funziona. Il testo arriva da logica/nomi.gd con il numero tra graffe, "Fusione {2} - la
## prima cenere". Il testo si mette in un TextParagraph, l'oggetto di Godot che sistema le lettere di
## un paragrafo (le misura, le manda a capo, taglia con i puntini). Al posto di "{2}" il paragrafo
## tiene uno spazio vuoto della misura del tassello (un "oggetto", add_object): poi, quando si
## disegna, si chiede al paragrafo dove e finito quello spazio e ci si disegna il tassello con il numero.
## Il tassello di un isotopo, "{6|12}", ha anche la massa, piccola in alto a sinistra come in "12C".
##
## Le proprieta "text", "horizontal_alignment" e "vertical_alignment" hanno lo stesso nome di quelle
## della Label: cosi le liste che cambiano solo il testo delle loro righe trattano allo stesso modo
## Label e TestoConTasselli.

## Come si comporta il testo quando lo spazio non basta.
enum Modo {
	A_CAPO,   ## va a capo tra le parole, come una frase (Stile.testo)
	TAGLIA,   ## una riga sola, tagliata con i puntini (le celle dei nomi nelle tabelle, R-GEN-344)
	INTERO,   ## sempre intero, a capo solo dove il testo ha "\n": il pezzo e largo quanto il testo
}

var text := "":
	set(nuovo):
		# Il testo si rifa solo se cambia: le liste lo riscrivono quattro volte al secondo.
		if nuovo == text:
			return
		text = nuovo
		_componi()

var modo := Modo.A_CAPO:
	set(nuovo):
		# Come il testo: rimesso uguale non ricompone, perche le schermate lo riscrivono a ogni giro.
		if nuovo == modo:
			return
		modo = nuovo
		# Una cella che si taglia non disegna mai fuori dal suo spazio, nemmeno se i puntini non bastano:
		# Godot non accorcia un tassello che sta in fondo alla riga, e senza questo finirebbe sotto il bottone.
		clip_contents = modo == Modo.TAGLIA
		_componi()

## La forma corta, per le celle che si tagliano (Modo.TAGLIA): se il testo intero non ci sta, si
## mostra lei al posto dei puntini, cosi nessuna parola resta tagliata a meta. Nella tabella dei
## generatori e il solo tassello, "Fusione {1}" o "{2}" (scelta di design, R-GEN-344 e A-COS-159):
## il soprannome che non ci sta intero non si scrive. Vuota, la cella si taglia con i puntini. La stellina in fondo al
## testo intero (CODA) non passa da sola alla forma corta.
var testo_corto := "":
	set(nuovo):
		if nuovo == testo_corto:
			return
		testo_corto = nuovo
		_componi()

var horizontal_alignment := HORIZONTAL_ALIGNMENT_LEFT:
	set(nuovo):
		if nuovo == horizontal_alignment:
			return
		horizontal_alignment = nuovo
		_componi()

## In alto (come la Label) o al centro dell'altezza del nodo: al centro serve nei bottoni.
var vertical_alignment := VERTICAL_ALIGNMENT_TOP:
	set(nuovo):
		vertical_alignment = nuovo
		queue_redraw()

## Quanto spazio visibile c'e tra un tassello e il testo che lo segue dopo uno spazio, in punti; con 0 resta lo spazio
## della lettera, che con il carattere dei numeri e largo. Serve dove il tassello dice di chi e il numero accanto, le
## scorte (R-COS-2241).
var stacco_dopo_il_tassello := 0.0:
	set(nuovo):
		if nuovo == stacco_dopo_il_tassello:
			return
		stacco_dopo_il_tassello = nuovo
		_componi()

## Il bordo attorno alle lettere, per le scritte che stanno sopra un disegno: lo spessore (0, niente) e il colore.
var contorno := 0:
	set(nuovo):
		if nuovo == contorno:
			return
		contorno = nuovo
		queue_redraw()

var colore_del_contorno := Color.BLACK:
	set(nuovo):
		if nuovo == colore_del_contorno:
			return
		colore_del_contorno = nuovo
		queue_redraw()

## Il paragrafo con le lettere gia sistemate, e il contenuto di ogni tassello (il numero e la massa,
## vuota per un elemento), per numero d'ordine.
var _paragrafo := TextParagraph.new()
var _tasselli := {}
## Lo stesso per la forma corta, e quale dei due si disegna adesso.
var _paragrafo_corto := TextParagraph.new()
var _tasselli_corti := {}
var _usa_il_corto := false
## La stellina in fondo a un testo che si taglia, con il suo spazio: sta in un paragrafo suo, cosi si accorcia il nome e
## lei resta (R-COS-1851). In fondo allo stesso paragrafo sparirebbe con il taglio, e con lei i puntini: Godot prende il
## loro carattere dall'ultimo pezzo, e una stellina disegnata non ne ha. Vale per i testi a sinistra; un testo che si
## taglia e finisce con un tassello avrebbe ancora quel difetto: oggi non ce n'e.
const CODA := " " + STELLINA
var _paragrafo_della_coda := TextParagraph.new()
var _stellina_della_coda := {}
var _con_la_coda := false
## La larghezza per cui il paragrafo e stato sistemato l'ultima volta.
var _larghezza := -1.0


## Crea un testo. "variante" e la variante del tema, come per una Label ("TestoPiccolo"): da lei
## vengono la grandezza e il colore delle lettere.
static func nuovo(scritta: String, variante: String = "", modo_: Modo = Modo.A_CAPO) -> TestoConTasselli:
	var t := TestoConTasselli.new()
	t.modo = modo_
	# Senza variante si usa "Testo", che il tema (Stile.tema) fa uguale al testo di una Label.
	t.theme_type_variation = variante if variante != "" else "Testo"
	t.text = scritta
	# Come una Label, il testo non prende i tocchi: passano al bottone o alla lista che gli sta sotto.
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _notification(cosa: int) -> void:
	match cosa:
		NOTIFICATION_THEME_CHANGED, NOTIFICATION_ENTER_TREE:
			# Il tema arriva quando il nodo entra nell'albero: prima le lettere non si conoscono.
			_componi()
		NOTIFICATION_RESIZED:
			if size.x != _larghezza and modo != Modo.INTERO:
				_sistema_la_larghezza()


func _font() -> Font:
	return get_theme_font("font")


func _dimensione() -> int:
	var d := get_theme_font_size("font_size")
	return d if d > 0 else Stile.CARATTERE_TESTO


## Rifa il paragrafo da capo: i pezzi di testo e gli spazi dei tasselli.
func _componi() -> void:
	_con_la_coda = modo == Modo.TAGLIA and horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT and text.ends_with(CODA)
	_tasselli = componi(_paragrafo, text.trim_suffix(CODA) if _con_la_coda else text, _font(), _dimensione(), modo,
		horizontal_alignment, stacco_dopo_il_tassello)
	if _con_la_coda:
		_stellina_della_coda = componi(_paragrafo_della_coda, CODA, _font(), _dimensione(), Modo.INTERO,
			HORIZONTAL_ALIGNMENT_LEFT)
	_tasselli_corti = componi(_paragrafo_corto, testo_corto, _font(), _dimensione(), modo, horizontal_alignment,
		stacco_dopo_il_tassello)
	_larghezza = -1.0
	_sistema_la_larghezza()


## Sistema il paragrafo nella larghezza del nodo, e dice ai contenitori la misura nuova.
func _sistema_la_larghezza() -> void:
	_larghezza = size.x
	# La forma corta si usa se c'e e se il testo intero, misurato senza limiti, e piu largo del nodo.
	_usa_il_corto = false
	if modo == Modo.TAGLIA and testo_corto != "":
		_paragrafo.width = -1.0
		_usa_il_corto = _paragrafo.get_size().x + _larghezza_della_coda() > size.x
	_paragrafo.width = -1.0 if modo == Modo.INTERO else maxf(size.x - _larghezza_della_coda(), 1.0)
	_paragrafo_corto.width = -1.0 if modo == Modo.INTERO else maxf(size.x, 1.0)
	update_minimum_size()
	queue_redraw()


## Vero se adesso si vede la forma corta (per le prove).
func mostra_la_forma_corta() -> bool:
	return _usa_il_corto


func _larghezza_della_coda() -> float:
	return _paragrafo_della_coda.get_size().x if _con_la_coda else 0.0


## La misura che il nodo chiede ai contenitori. Un testo intero chiede tutta la sua larghezza; uno
## che si taglia o va a capo, nessuna, e l'altezza delle sue righe nella larghezza che ha adesso
## (come fa la Label: quando la larghezza cambia, cambia anche l'altezza).
func _get_minimum_size() -> Vector2:
	var misura := _paragrafo.get_size()
	return misura if modo == Modo.INTERO else Vector2(0.0, misura.y)


func _draw() -> void:
	var paragrafo := _paragrafo_corto if _usa_il_corto else _paragrafo
	var tasselli := _tasselli_corti if _usa_il_corto else _tasselli
	var dove := Vector2.ZERO
	if vertical_alignment == VERTICAL_ALIGNMENT_CENTER:
		dove.y = (size.y - paragrafo.get_size().y) / 2.0
	elif vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM:
		dove.y = size.y - paragrafo.get_size().y
	if modo == Modo.INTERO:
		# Un testo intero in un nodo piu largo di lui: l'allineamento lo sposta qui, non nel paragrafo.
		var vuoto := size.x - _paragrafo.get_size().x
		if horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
			dove.x = vuoto / 2.0
		elif horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
			dove.x = vuoto
	disegna(self, paragrafo, tasselli, dove, get_theme_color("font_color"), _font(), _dimensione(), contorno,
		colore_del_contorno)
	if _con_la_coda and not _usa_il_corto:
		# Subito dopo il nome, al centro della sua riga: senza tasselli la coda e piu bassa.
		dove += Vector2(paragrafo.get_line_width(0), (paragrafo.get_size().y - _paragrafo_della_coda.get_size().y) / 2.0)
		disegna(self, _paragrafo_della_coda, _stellina_della_coda, dove, get_theme_color("font_color"), _font(),
			_dimensione(), contorno, colore_del_contorno)


## Mette un testo in un paragrafo: i pezzi normali come lettere, al posto di ogni tassello uno spazio
## vuoto della sua misura. Rende il numero e la massa di ogni tassello, per chiave, che serviranno
## per disegnarlo.
## La usano TestoConTasselli e le scritte che salgono sulla stella (eventi_a_schermo.gd).
static func componi(paragrafo: TextParagraph, testo: String, font: Font, dimensione: int, modo_: Modo,
		allineamento: HorizontalAlignment, stacco_dopo := 0.0) -> Dictionary:
	var dopo_un_tassello := false
	paragrafo.clear()
	var tasselli := {}
	paragrafo.alignment = allineamento
	match modo_:
		Modo.A_CAPO:
			# Come una Label con l'a capo "smart": tra le parole, e anche dentro una parola troppo lunga.
			paragrafo.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
			paragrafo.max_lines_visible = -1
			paragrafo.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		Modo.TAGLIA:
			paragrafo.break_flags = TextServer.BREAK_NONE
			paragrafo.max_lines_visible = 1
			paragrafo.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		Modo.INTERO:
			paragrafo.break_flags = TextServer.BREAK_MANDATORY
			paragrafo.max_lines_visible = -1
			paragrafo.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	for p in Nomi.pezzi(testo):
		if p.get("dopo", false):
			# Il valore al livello dopo (R-COS-1667): un pezzo che il paragrafo non colora, quindi uno spazio della sua
			# misura, come il tassello, dove poi si scrive il testo d'oro. Alto come una riga, cosi sta in linea.
			var chiave_dopo := tasselli.size()
			tasselli[chiave_dopo] = {"scritta": p["testo"]}
			paragrafo.add_object(chiave_dopo, Vector2(font.get_string_size(p["testo"], HORIZONTAL_ALIGNMENT_LEFT, -1,
				dimensione).x, font.get_height(dimensione)), INLINE_ALIGNMENT_CENTER)
		elif p["tassello"]:
			var chiave := tasselli.size()
			var massa: String = p.get("massa", "")
			tasselli[chiave] = {"numero": p["testo"], "massa": massa}
			paragrafo.add_object(chiave, misura_del_tassello(font, dimensione, p["testo"], massa), INLINE_ALIGNMENT_CENTER)
		elif STELLINA in p["testo"]:
			# La stellina della metallicita si disegna, perche il carattere non ce l'ha.
			var parti: PackedStringArray = (p["testo"] as String).split(STELLINA)
			for i in parti.size():
				if i > 0:
					var chiave := tasselli.size()
					tasselli[chiave] = {"stellina": true}
					paragrafo.add_object(chiave, Vector2.ONE * roundf(dimensione * LATO_DELLA_STELLINA),
						INLINE_ALIGNMENT_CENTER)
				if parti[i] != "":
					paragrafo.add_string(parti[i], font, dimensione)
		else:
			var scritta: String = p["testo"]
			# Lo spazio dopo il tassello diventa un vuoto della misura voluta; il filo ai lati del tassello ne fa parte.
			if stacco_dopo > 0.0 and dopo_un_tassello and scritta.begins_with(" "):
				var vuoto := tasselli.size()
				tasselli[vuoto] = {"vuoto": true}
				paragrafo.add_object(vuoto, Vector2(maxf(stacco_dopo - Stile.TASSELLO_STACCO, 0.0), 1.0),
					INLINE_ALIGNMENT_CENTER)
				scritta = scritta.substr(1)
			paragrafo.add_string(scritta, font, dimensione)
		dopo_un_tassello = p.get("tassello", false) and not p.get("dopo", false)
	return tasselli


## Le lettere del tassello: la massa (zero per un elemento) e il numero. Nessuna sotto il minimo
## (R-GEN-574). In un isotopo la massa e piu piccola del numero, come in "12C" (R-COS-787): se il
## minimo alza la massa, il numero sale con lei nella stessa proporzione, cosi i due non si confondono.
static func lettere(dimensione: int, con_la_massa: bool) -> Vector2i:
	var numero := Stile.lettere_del_tassello(dimensione, Stile.TASSELLO_LETTERE)
	if not con_la_massa:
		return Vector2i(0, numero)
	var massa := Stile.lettere_del_tassello(dimensione, Stile.TASSELLO_LETTERE_DELLA_MASSA)
	numero = maxi(numero, roundi(massa * Stile.TASSELLO_LETTERE / Stile.TASSELLO_LETTERE_DELLA_MASSA))
	return Vector2i(massa, numero)


## Quanto le cifre di Barlow sono alte rispetto alla grandezza delle lettere: la misura scritta nel suo file.
const ALTEZZA_DELLE_CIFRE := 0.7
## La stellina della metallicita nei testi, e quanto e grande rispetto alle lettere.
const STELLINA := Nomi.STELLINA
const LATO_DELLA_STELLINA := 0.8


## La misura del tassello di un numero, per la grandezza delle lettere del testo attorno: una pietra poco piu alta di una
## riga, larga di piu solo se il numero ha tante cifre. La massa di un isotopo sta fuori, a sinistra in alto, come in
## "12C", e prende altro spazio.
static func misura_del_tassello(font: Font, dimensione: int, numero: String, massa: String = "") -> Vector2:
	var l := lettere(dimensione, massa != "")
	var larghezza := _larghezza_della_pietra(font, dimensione, l.y, numero)
	if massa != "":
		larghezza += _larghezza_della_massa(font, l.x, massa, dimensione)
	# Un filo di spazio ai lati, cosi il tassello non tocca le lettere vicine.
	return Vector2(larghezza + 2.0 * Stile.TASSELLO_STACCO, roundf(dimensione * Stile.TASSELLO_ALTEZZA))


## Il numero sta tra i due tagli della pietra: con tre cifre la pietra si allarga.
static func _larghezza_della_pietra(font: Font, dimensione: int, lettere_del_numero: int, numero: String) -> float:
	var alta := roundf(dimensione * Stile.TASSELLO_ALTEZZA)
	return maxf(alta * Stile.LARGHEZZA_DELLA_PIETRA,
		font.get_string_size(numero, HORIZONTAL_ALIGNMENT_LEFT, -1, lettere_del_numero).x + alta * 0.44)


## Il solo bordo attorno alle lettere di un paragrafo, e dei valori scritti al posto di un tassello. Chi ha tante
## scritte lo disegna prima per tutte, e poi le lettere.
static func disegna_il_bordo(dove_disegnare: CanvasItem, paragrafo: TextParagraph, tasselli: Dictionary,
		dove: Vector2, font: Font, dimensione: int, spessore: int, colore: Color) -> void:
	var tela := dove_disegnare.get_canvas_item()
	paragrafo.draw_outline(tela, dove, spessore, colore)
	for riga in paragrafo.get_line_count():
		for chiave in paragrafo.get_line_objects(riga):
			if tasselli.has(chiave) and tasselli[chiave].has("scritta"):
				var posto := paragrafo.get_line_object_rect(riga, chiave)
				posto.position += dove
				font.draw_string_outline(tela, Vector2(posto.position.x, posto.position.y + font.get_ascent(dimensione)),
					tasselli[chiave]["scritta"], HORIZONTAL_ALIGNMENT_LEFT, -1, dimensione, spessore, colore)


## Disegna un paragrafo con i suoi tasselli su un CanvasItem, a partire da "dove" (l'angolo in alto
## a sinistra). Un disegno solo, lo stesso dappertutto. "contorno" e lo spessore del bordo scuro
## attorno alle lettere, per le scritte sopra la stella; la trasparenza viene da colore.a.
static func disegna(dove_disegnare: CanvasItem, paragrafo: TextParagraph, tasselli: Dictionary, dove: Vector2,
		colore: Color, font: Font, dimensione: int, contorno: int = 0, colore_del_contorno := Color.BLACK) -> void:
	var tela := dove_disegnare.get_canvas_item()
	if contorno > 0:
		disegna_il_bordo(dove_disegnare, paragrafo, tasselli, dove, font, dimensione, contorno, colore_del_contorno)
	paragrafo.draw(tela, dove, colore)
	# Sopra un bottone chiaro le lettere sono scure: la pietra tiene il suo colore, dentro un castone scuro (R-COS-2429).
	var su_un_bottone := colore.get_luminance() < 0.2
	for riga in paragrafo.get_line_count():
		for chiave in paragrafo.get_line_objects(riga):
			if not tasselli.has(chiave) or tasselli[chiave].has("vuoto"):
				continue
			if tasselli[chiave].has("scritta"):
				# Il valore al livello dopo, d'oro, sulla stessa riga di base del testo.
				var posto := paragrafo.get_line_object_rect(riga, chiave)
				posto.position += dove
				font.draw_string(tela, Vector2(posto.position.x, posto.position.y + font.get_ascent(dimensione)),
					tasselli[chiave]["scritta"], HORIZONTAL_ALIGNMENT_LEFT, -1, dimensione, Color(Stile.C_SECONDO, colore.a))
				continue
			# Lo spazio che il paragrafo ha tenuto per il tassello, meno il filo ai lati.
			var spazio := paragrafo.get_line_object_rect(riga, chiave)
			spazio.position += dove + Vector2(Stile.TASSELLO_STACCO, 0.0)
			spazio.size.x -= 2.0 * Stile.TASSELLO_STACCO
			if tasselli[chiave].has("stellina"):
				Stile.disegna_la_stellina(dove_disegnare, spazio.get_center(), spazio.size.y * 0.55, colore.a, su_un_bottone)
				continue
			var numero: String = tasselli[chiave]["numero"]
			var massa: String = tasselli[chiave]["massa"]
			var l := lettere(dimensione, massa != "")
			if massa != "":
				font.draw_string(tela, spazio.position + Vector2(0.0, ALTEZZA_DELLE_CIFRE * l.x), massa,
					HORIZONTAL_ALIGNMENT_LEFT, -1, l.x, colore)
				var via := _larghezza_della_massa(font, l.x, massa, dimensione)
				spazio.position.x += via
				spazio.size.x -= via
			var pietra := ColoriDegliOggetti.colore_dell_elemento(numero.to_int())
			Stile.disegna_la_pietra(dove_disegnare, spazio, pietra, colore.a, su_un_bottone)
			var del_numero := Color(Stile.colore_del_numero(pietra), colore.a)
			# Le cifre al centro della pietra: la loro riga di base sta sotto il centro di meta della loro altezza.
			var base := spazio.get_center().y + ALTEZZA_DELLE_CIFRE * l.y / 2.0
			var carattere := Stile.carattere_dei_numeri()
			carattere.draw_string(tela, Vector2(spazio.position.x, base), numero, HORIZONTAL_ALIGNMENT_CENTER,
				spazio.size.x, l.y, del_numero)


## La larghezza della massa di un isotopo accanto alla pietra, con un filo di spazio prima di lei.
static func _larghezza_della_massa(font: Font, lettere_della_massa: int, massa: String, dimensione: int) -> float:
	return font.get_string_size(massa, HORIZONTAL_ALIGNMENT_LEFT, -1, lettere_della_massa).x \
		+ dimensione * Stile.STACCO_DELLA_MASSA
