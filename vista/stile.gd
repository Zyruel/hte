class_name Stile
extends RefCounted
## I colori, il tema e i pezzi di interfaccia che usano tutte le schermate: la Run, la Tavola, gli
## Album, l'Albero e le finestre. Prima stavano dentro interfaccia.gd; ora che le schermate sono
## piu di una stanno qui, in un posto solo, cosi hanno tutte lo stesso aspetto (il Plastico, R-GEN-321).
##
## Tutte le funzioni sono "static": si chiamano sul nome della classe, Stile.bottone("Compra"),
## senza creare un oggetto Stile. Servono solo a costruire nodi.

const C_FONDO := Color("#141c31")
const C_PANNELLO := Color("#1c2742")
const C_TASSELLO := Color("#253356")
const C_BARRA := Color("#0e1526")
const C_BORDO := Color("#33456f")
const C_OMBRA := Color("#0b1120")
const C_INCHIOSTRO := Color("#f3f1ea")
const C_SPENTO := Color("#8d9bbd")
const C_ACCENTO := Color("#ff9a3c")
const C_ACCENTO_OMBRA := Color("#b25414")
const C_SU_ACCENTO := Color("#1a1206")
const C_SECONDO := Color("#5fd0c4")
## Il pallino di una voce nuova della barra (R-GEN-333).
const C_PALLINO := Color("#ff5a4e")
## Il tassello del numero di un elemento (R-COS-816): chiaro come una casella stampata della tavola,
## con il numero scuro. Nessun altro pezzo del gioco ha questo fondo, cosi il numero si stacca.
const C_TASSELLO_DEL_NUMERO := Color("#f3f1ea")
const C_NUMERO_NEL_TASSELLO := Color("#141c31")


## Una lastra piena con lo spessore sotto: il pezzo base del Plastico.
static func lastra(colore: Color, ombra: Color = C_OMBRA, angolo: int = 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = colore
	s.set_corner_radius_all(angolo)
	s.shadow_color = ombra
	s.shadow_offset = Vector2(0, 5)
	s.shadow_size = 0
	s.set_content_margin_all(14)
	return s


## Una lastra scura con il bordo colorato: il bottone del reset (R-GEN-350).
static func lastra_con_bordo(colore: Color, angolo: int = 6) -> StyleBoxFlat:
	var s := lastra(C_PANNELLO, C_OMBRA, angolo)
	s.set_border_width_all(3)
	s.border_color = colore
	return s


## Una lastra vuota con il bordo tratteggiato non c'e in Godot: si usa un bordo sottile spento.
## Serve agli strati chiusi di una scheda (R-GEN-313) e alle caselle chiuse.
static func lastra_chiusa(angolo: int = 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(C_PANNELLO, 0.4)
	s.set_corner_radius_all(angolo)
	s.set_border_width_all(2)
	s.border_color = C_BORDO
	s.set_content_margin_all(12)
	return s


## Le tre grandezze dei caratteri (R-GEN-345), in punti dello schermo del gioco, largo 720: ogni
## scritta ne usa una, anche quelle disegnate a mano sulla scena. Sono il solo posto del gioco con un
## numero per la grandezza delle lettere: le schermate scrivono il nome (una prova lo controlla).
## Sul Nothing Phone (3) un punto e circa 0,6 sp, l'unita delle lettere di Android: Titolo circa 27 sp,
## Testo 16, Piccolo 13 (F-GEN-096).
const CARATTERE_TITOLO := 44
const CARATTERE_TESTO := 26
const CARATTERE_PICCOLO := 22
## Nessuna lettera e piu piccola di cosi, neanche il numero e la massa nel tassello (R-GEN-346):
## circa 11 sp, la grandezza piu piccola della scala di Material 3.
const CARATTERE_MINIMO := 18

## I caratteri dell'interfaccia (R-GEN-404, scelta di design): Atkinson Hyperlegible Next per il testo e i
## titoli, Atkinson Hyperlegible Mono per le colonne di numeri, tutti e due del Braille Institute, licenza SIL
## OFL 1.1 (il testo della licenza sta accanto ai file, in caratteri/). Sono caratteri variabili: un file solo
## per tutti i pesi, che si sceglie con l'asse "wght" di una FontVariation.
const FILE_DEL_TESTO := preload("res://caratteri/atkinson_hyperlegible_next.ttf")
const FILE_DEI_NUMERI := preload("res://caratteri/atkinson_hyperlegible_mono.ttf")
## I pesi, da 200 a 800: il testo e i numeri a 500, un poco piu pieni del normale, perche sul fondo scuro le
## lettere chiare si leggono piu piano (F-GEN-129, R-GEN-405); i titoli a 700. Niente pesi sottili (Apple).
const PESO_DEL_TESTO := 500
const PESO_DEI_TITOLI := 700
const PESO_DEI_NUMERI := 500
## Fatti una volta sola: il tema si costruisce in piu schermate, e i caratteri sono gli stessi.
static var _caratteri := {}


## Il carattere del testo: Atkinson Hyperlegible Next, con le cifre tabulari ("tnum"), larghe tutte uguali,
## cosi un numero che cambia non fa ballare la riga (Material Design 3).
static func carattere_del_testo() -> Font:
	return _carattere("testo", FILE_DEL_TESTO, PESO_DEL_TESTO, true)


static func carattere_dei_titoli() -> Font:
	return _carattere("titoli", FILE_DEL_TESTO, PESO_DEI_TITOLI, true)


## Il carattere delle colonne di numeri (R-GEN-344): Atkinson Hyperlegible Mono, con tutte le lettere larghe
## uguali, cosi le cifre stanno in colonna anche con la virgola e la "e" della notazione.
static func carattere_dei_numeri() -> Font:
	return _carattere("numeri", FILE_DEI_NUMERI, PESO_DEI_NUMERI, false)


static func _carattere(nome: String, file: FontFile, peso: int, cifre_tabulari: bool) -> Font:
	if not _caratteri.has(nome):
		var v := FontVariation.new()
		v.base_font = file
		# Le etichette OpenType (wght, tnum) Godot le vuole come numeri: name_to_tag li fa dai nomi.
		var server := TextServerManager.get_primary_interface()
		v.variation_opentype = {server.name_to_tag("wght"): peso}
		if cifre_tabulari:
			v.opentype_features = {server.name_to_tag("tnum"): 1}
		_caratteri[nome] = v
	return _caratteri[nome]


## La grandezza delle lettere del tassello, data quella del testo attorno e la proporzione
## (TASSELLO_LETTERE o TASSELLO_LETTERE_DELLA_MASSA): mai sotto il minimo (R-GEN-346).
static func lettere_del_tassello(dimensione: int, proporzione: float) -> int:
	return maxi(roundi(dimensione * proporzione), CARATTERE_MINIMO)


## Le misure comuni dell'impaginazione (R-GEN-342 - R-GEN-344): tutte le schermate le usano, cosi
## le cose dello stesso tipo stanno allo stesso posto e hanno la stessa misura.
## Il lato piu corto di ogni cosa che si tocca: 48 dp con la scala a 100 per cento (R-GEN-351). Sul
## Nothing Phone (3) un punto del gioco e circa 0,61 dp (F-GEN-096): 48 / 0,61 = 79, arrotondato a 80.
const MISURA_DEL_TOCCO := 80
## Il bottone a destra di una riga: la stessa larghezza e la stessa altezza in tutte le liste del
## gioco, i generatori e l'albero (R-GEN-352). Ci stanno, in due righe, "+1" e il costo piu lungo,
## "9,99e99" con il tassello di due cifre, a Piccolo, con i margini della lastra.
const LARGHEZZA_DEL_BOTTONE := 184
const ALTEZZA_DEL_BOTTONE := MISURA_DEL_TOCCO
## Il tassello di un resto nella scelta del compagno (R-COS-940): due per riga, alto per cinque righe, il nome lungo
## della nana bianca rara e "non ancora nell'album", che vanno a capo (prompt 78, sessione C; prima era 130 e la
## scritta usciva dal bottone).
const ALTEZZA_DEL_TASSELLO_DEL_COMPAGNO := 180
## L'albero degli elementi a spirale (prompt 92), in punti a zoom 1 (forma_dell_albero.gd): il raggio di un nodo, il passo
## tra due elementi della barra, il passo lungo un braccio e la distanza tra le sue due corsie. Due nodi in fila su un
## braccio, uno per corsia, stanno a circa 74 punti; un nodo e largo 40, con l'arco del livello circa 58. Il tocco prende
## il nodo piu vicino entro RAGGIO_DEL_TOCCO_DELL_ALBERO, a ogni zoom: cosi un nodo si tocca come vuole il dito
## (R-GEN-351) anche quando e piccolo.
const RAGGIO_DEL_NODO_DELL_ALBERO := 20.0
const PASSO_DELLA_BARRA := 80.0
const PASSO_DEL_BRACCIO := 58.0
const CORSIA_DEL_BRACCIO := 46.0
const RAGGIO_DEL_TOCCO_DELL_ALBERO := 44.0
## Lo zoom piu vicino; il piu lontano e quello che mette tutta la galassia nello schermo. I bottoni + e - lo cambiano di
## tanto, la rotella del PC di meno.
const ZOOM_MASSIMO_DELL_ALBERO := 2.0
const PASSO_DELLO_ZOOM := 1.4
const PASSO_DELLA_ROTELLA := 1.12
## Quanto deve muoversi il dito perche un tocco diventi un trascinamento, in punti dello schermo.
const SOGLIA_DEL_TRASCINAMENTO := 12.0
const SPESSORE_DELLE_LINEE_DELL_ALBERO := 3.0
const TRATTO_DELLE_LINEE_TRATTEGGIATE := 8.0
## Il colore delle linee dell'albero, e del nodo noto che la metallicita non paga: piu chiaro del bordo, perche si veda
## sul fondo.
const C_LINEA_DELL_ALBERO := Color("#7f6fb4")
## I colori dei nodi dell'albero che non sono quelli del resto del gioco (prompt 111): l'aperto, che di serie e il
## secondo colore del gioco, e il da scoprire. Cosi la mappa si ricolora senza cambiare le altre schermate.
const C_NODO_APERTO_DELL_ALBERO := Color("#6fe39a")
const C_NODO_DA_SCOPRIRE_DELL_ALBERO := Color("#9a8fbf")
## Lo sfondo della galassia dell'albero (R-COS-1668, R-COS-1669; sfondo_dell_albero.gd), nel modo "Nebulose" scelto sul
## foglio di prova del prompt 101 (scelta di design, con il motivo "Piu galassia"): i colori del nucleo caldo sulla barra,
## dei bracci, del loro alone, della polvere scura e delle nebulose; e quanto si vede dove e spenta, da 0 a 1 (scelta di
## design: il 10%, quasi nero, perche la galassia si scopra accendendola).
## Il fondo della mappa e quasi nero, piu scuro del fondo delle schermate: la galassia ci si stacca meglio (scelta di
## design, 2026-12-03: "Lo sfondo può essere anche più buio"). I colori sono quelli della variante "Viola e oro" scelta
## sul foglio di prova del prompt 111 (scelta di design, con il motivo "Non piu azzurro"): bracci lilla e alone viola
## al posto dell'azzurro di prima, il nucleo oro piu caldo.
const C_FONDO_DELLA_GALASSIA := Color("#04050a")
const C_NUCLEO_DELLA_GALASSIA := Color("#ffb85c")
const C_BRACCIO_DELLA_GALASSIA := Color("#d2b2ff")
const C_ALONE_DELLA_GALASSIA := Color("#52337f")
const C_POLVERE_DELLA_GALASSIA := Color("#07050d")
const C_NEBULOSA_DELLA_GALASSIA := Color("#ff6fa3")
const BUIO_DELLA_GALASSIA := 0.1
## La lastra della temperatura dell'innesco (R-COS-1298): staccata dai lati della scena quanto i bottoni negli
## angoli in alto, con la barra alta come un pallino della riserva di gas.
const MARGINE_DELLA_SCENA := 16.0
## L'immagine della voce in cima al blocco B della scheda (R-GEN-408): larga quanto
## la scheda e alta cosi; il modello riempie l'altezza, e il nucleo piu grande la riempie tutta.
const ALTEZZA_DELL_IMMAGINE_DELLA_VOCE := 340
const ALTEZZA_DELLA_BARRA_DELLA_TEMPERATURA := 14
## La linea a tacche di una parte del censimento galattico (R-COS-1314): l'altezza del controllo, lo spessore della
## linea, le tacche (piu alte per lo strato 2) e il lato del segno del contatore.
const ALTEZZA_DELLA_LINEA_DEL_CENSIMENTO := 44
const SPESSORE_DELLA_LINEA_DEL_CENSIMENTO := 6.0
const ALTEZZA_DELLA_TACCA := 16.0
const ALTEZZA_DELLA_TACCA_DELLO_STRATO_2 := 24.0
const LATO_DEL_SEGNO_DEL_CENSIMENTO := 14.0
## I colori delle tre parti del censimento (R-COS-1314): il Disco giallo come la sua luce, Ammassi e alone azzurro
## chiaro, il Centro arancio. Sono colori del gioco.
const C_DISCO := Color("#ffd58a")
const C_AMMASSI_E_ALONE := Color("#b9c8ff")
const C_CENTRO := Color("#ff8f6b")
## L'etichetta della spinta della Fusione con una galassia nana, sotto il bottone Banco quando la spinta aspetta
## (R-COS-1382): l'azzurro delle stelle nuove che la fusione accende, con il testo scuro; lo spazio tra il bottone e
## l'etichetta.
const C_SPINTA := Color("#aacdff")
const C_SU_SPINTA := Color("#141c31")
const SPAZIO_SOTTO_IL_BANCO := 8.0
## I simboli dei potenziamenti accanto al nome del generatore e nella sua scheda (R-COS-1380, R-COS-1381): meta del
## lato, cosi il simbolo e largo 26 punti, quanto un tassello del Testo; lo spazio tra due simboli; il colore e
## l'icona di ogni tipo, come nella tabella di R-COS-1381 (i colori sono proposta di Claude, presi da quelli del gioco).
const LATO_DEL_SIMBOLO := 13.0
const SPAZIO_TRA_I_SIMBOLI := 6.0
const COLORE_DEL_POTENZIAMENTO := {
	Potenziamenti.CLASSE: C_DISCO, Potenziamenti.DESTINI: C_AMMASSI_E_ALONE, Potenziamenti.CNO: C_SECONDO,
	Potenziamenti.CALORE: C_ACCENTO, Potenziamenti.SPINTA: C_SPINTA, Potenziamenti.FASE_LUNGA: C_SPENTO,
	Potenziamenti.RIGHE: C_INCHIOSTRO, Potenziamenti.COMPAGNO: C_CENTRO}
const ICONA_DEL_POTENZIAMENTO := {
	Potenziamenti.CLASSE: "Classe", Potenziamenti.DESTINI: "Destini", Potenziamenti.CNO: "CNO",
	Potenziamenti.CALORE: "Calore", Potenziamenti.SPINTA: "Spinta", Potenziamenti.FASE_LUNGA: "FaseLunga",
	Potenziamenti.RIGHE: "Tavola", Potenziamenti.COMPAGNO: "Compagno"}
## Il disco del capitolo 5 (scheda Disco, R-COS-593): la roccia della zona calda, il ghiaccio della zona fredda e il
## gas, colori del gioco presi dalla pagina di prova della sessione 9b-5; la linea a tacche del nucleo (scelta di
## design, "1: linea a tacche"): l'altezza del controllo con i nomi dei gradini sotto, lo spessore della linea, la
## scala in masse terrestri di ogni zona, logaritmica perche i gradini vanno da 1 a 95; la barra del gas.
const C_ROCCIA := Color("#d9925a")
const C_GHIACCIO := Color("#9fd6ff")
const C_GAS := Color("#7fb6ff")
const ALTEZZA_DELLA_LINEA_DEL_NUCLEO := 84
const SPESSORE_DELLA_LINEA_DEL_NUCLEO := 6.0
const SCALA_DEL_NUCLEO := {"calda": [0.2, 3.0], "fredda": [0.5, 120.0]}
const ALTEZZA_DELLA_BARRA_DEL_GAS := 10
## Lo spazio tra le parti della scheda Disco.
const SPAZIO_NEL_DISCO := 14
## La linea a tacche della fila dei corpi della run del Sole (linea_della_fila.gd): senza i nomi sotto, piu bassa di
## quella del nucleo.
const ALTEZZA_DELLA_LINEA_DELLA_FILA := 36
## La linea delle decadi cosmiche della schermata Futuro (R-COS-487): l'altezza e il margine ai due lati.
const ALTEZZA_DELLA_LINEA_DELLE_DECADI := 64
const MARGINE_DELLA_LINEA_DELLE_DECADI := 10.0


static func colore_della_parte(parte: String) -> Color:
	return {"disco": C_DISCO, "ammassi_e_alone": C_AMMASSI_E_ALONE, "centro": C_CENTRO}.get(parte, C_SPENTO)


## Il prologo sul buio (R-GEN-424, R-GEN-425), in parti dell'altezza dello schermo: il centro della scena; dove
## comincia il testo, nella meta bassa; dove comincia il velo scuro dietro le parole, e dove diventa pieno.
## Il raggio della scena e una parte della larghezza; i margini del testo sono in punti del gioco. La barra a
## tacche e alta come quella della temperatura, e la nube del passo 5 e grande come la scena della stella.
const CENTRO_DELLA_SCENA_DEL_PROLOGO := 0.3
const RAGGIO_DELLA_SCENA_DEL_PROLOGO := 0.42
const INIZIO_DEL_TESTO_DEL_PROLOGO := 0.56
const INIZIO_DEL_VELO_DEL_PROLOGO := 0.46
const VELO_PIENO_DEL_PROLOGO := 0.58
const MARGINE_DEL_TESTO_DEL_PROLOGO := 44.0
## Quanto e scuro il velo dove e pieno: lascia appena vedere la scena sotto le parole.
const SCURO_DEL_VELO_DEL_PROLOGO := 0.88
## Le icone a Lastre (R-GEN-406): il lato delle icone della barra, quello dei bottoni
## piccoli (l'ingranaggio, il ritorno indietro) e quello del lucchetto nelle righe chiuse, in punti del gioco.
const LATO_DELL_ICONA_DELLA_BARRA := 40.0
const LATO_DELL_ICONA_DEL_BOTTONE := 50.0
const LATO_DEL_LUCCHETTO := 28.0
## Il tassello del numero di un elemento (R-COS-816), in proporzione alla grandezza delle lettere del
## testo attorno, cosi va bene nella striscia, nelle tabelle e nelle frasi: le lettere del numero,
## l'altezza del tassello, il margine ai lati del numero, l'angolo arrotondato; lo stacco e lo spazio
## vuoto, in pixel, tra il tassello e le lettere vicine.
const TASSELLO_LETTERE := 0.8
const TASSELLO_ALTEZZA := 1.1
const TASSELLO_MARGINE := 0.22
const TASSELLO_ANGOLO := 5
const TASSELLO_STACCO := 3.0
## Le lettere della massa nel tassello di un isotopo, piccole come in "12C".
const TASSELLO_LETTERE_DELLA_MASSA := 0.6


## Il fondo del tassello del numero: una lastra chiara con lo spessore sotto, come le altre del Plastico.
## "trasparenza" serve alle scritte che salgono, che svaniscono.
static func lastra_del_tassello(trasparenza: float = 1.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(C_TASSELLO_DEL_NUMERO, trasparenza)
	s.set_corner_radius_all(TASSELLO_ANGOLO)
	s.shadow_color = Color(C_SPENTO, trasparenza)
	s.shadow_offset = Vector2(0, 2)
	return s


## Il bottone a destra di una riga di una lista: largo uguale in tutta la lista, il testo al centro.
static func bottone_di_riga(scritta: String, accento: bool = false, larghezza: float = LARGHEZZA_DEL_BOTTONE) -> Button:
	var b := bottone(scritta, accento)
	b.custom_minimum_size = Vector2(larghezza, ALTEZZA_DEL_BOTTONE)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	b.clip_text = true
	return b


## Una cella di una tabella (R-GEN-344). Un nome prende la sua parte di larghezza ("parte", in
## proporzione agli altri nomi della riga), taglia il testo troppo lungo con i puntini e non va a
## capo. Un numero non si taglia mai (scelta di design): la sua colonna e larga fissa, quanto il numero
## piu lungo, e il numero sta a destra. Il numero di un elemento sta nel suo tassello (R-COS-816): per
## questo la cella e un TestoConTasselli e non una Label.
## Con "cifre" falso la cella sta nella colonna dei numeri ma scrive una parola, il titolo della colonna: allora
## ha il carattere del testo, non quello dei numeri.
static func cella(scritta: String, variante: String = "", parte: float = 1.0, numero: bool = false,
		cifre: bool = true) -> TestoConTasselli:
	if numero:
		return cella_di_numero(scritta, variante, larghezza_della_colonna(CAMPIONE_DEL_NUMERO, CARATTERE_TESTO), cifre)
	var l := TestoConTasselli.nuovo(scritta, variante, TestoConTasselli.Modo.TAGLIA)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_stretch_ratio = parte
	return l


## Il numero piu lungo che una colonna di numeri puo mostrare: un numero piccolo in notazione
## scientifica, come li scrive NumeroGrande.testo(). Il costo piu lungo ha anche il tassello
## dell'elemento con due cifre. Le colonne dei numeri sono larghe quanto loro.
const CAMPIONE_DEL_NUMERO := "9,99e-99"
const CAMPIONE_DEL_COSTO := "9,99e99 {26}"
## Lo spazio vuoto a sinistra di una colonna di numeri, che la stacca da quella prima.
const SPAZIO_TRA_LE_COLONNE := 16.0


## Una cella di una colonna di numeri: larga fissa, il numero a destra, mai tagliato.
static func cella_di_numero(scritta: String, variante: String, larghezza: float, cifre: bool = true) -> TestoConTasselli:
	var l := TestoConTasselli.nuovo(scritta, variante, TestoConTasselli.Modo.INTERO)
	if cifre:
		l.add_theme_font_override("font", carattere_dei_numeri())
	l.custom_minimum_size.x = larghezza
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return l


## La larghezza di una colonna di numeri: quella del campione, con le lettere di quella grandezza,
## piu lo spazio tra le colonne. Si misura con il carattere dei numeri, quello delle celle della colonna,
## cosi se cambia la grandezza delle lettere la colonna la segue.
static func larghezza_della_colonna(campione: String, dimensione: int) -> float:
	var paragrafo := TextParagraph.new()
	TestoConTasselli.componi(paragrafo, campione, carattere_dei_numeri(), dimensione, TestoConTasselli.Modo.INTERO,
		HORIZONTAL_ALIGNMENT_LEFT)
	return ceilf(paragrafo.get_size().x) + SPAZIO_TRA_LE_COLONNE


## Per le prove sul PC: con "--margine-alto=PX" la fascia in alto e alta PX, come su un telefono.
static var margine_forzato := -1.0


## L'altezza della fascia in alto che il telefono tiene per la barra di stato e la fotocamera
## (R-GEN-337), nelle misure dello schermo del gioco. Sul PC e zero. Il sistema dice la "zona sicura"
## (safe area) e i ritagli dello schermo (cutout, il foro della fotocamera): si prende il piu basso.
static func margine_alto(finestra: Viewport) -> float:
	if margine_forzato >= 0.0:
		return margine_forzato
	if not OS.has_feature("mobile"):
		return 0.0
	var schermo := DisplayServer.window_get_size()
	if schermo.y <= 0:
		return 0.0
	var pixel := float(DisplayServer.get_display_safe_area().position.y)
	for ritaglio in DisplayServer.get_display_cutouts():
		# Solo i ritagli in alto: quelli che stanno nel primo quinto dello schermo.
		if ritaglio.position.y < schermo.y * 0.2:
			pixel = maxf(pixel, ritaglio.end.y)
	# Lo schermo del gioco e piu piccolo di quello vero (stretch): si riporta alla sua misura.
	return pixel * finestra.get_visible_rect().size.y / schermo.y


## Disegna l'ingranaggio al centro di un bottone: l'icona a Lastre (icone.gd, R-GEN-406). Il carattere ⚙
## non c'e nel font di Godot, quindi si disegna con i poligoni, come il resto del Plastico.
static func disegna_ingranaggio(bottone: Button) -> void:
	Icone.disegna(bottone, "Ingranaggio", bottone.size / 2.0, LATO_DELL_ICONA_DEL_BOTTONE / 2.0, C_INCHIOSTRO)


static func tema() -> Theme:
	var t := Theme.new()
	t.default_font = carattere_del_testo()
	t.default_font_size = CARATTERE_TESTO
	t.set_stylebox("panel", "PanelContainer", lastra(C_PANNELLO, C_OMBRA, 12))
	t.set_color("font_color", "Label", C_INCHIOSTRO)
	for stato in ["normal", "hover", "focus"]:
		t.set_stylebox(stato, "Button", lastra(C_TASSELLO))
	t.set_stylebox("pressed", "Button", lastra(C_BORDO))
	t.set_stylebox("disabled", "Button", lastra(C_PANNELLO.lightened(0.04)))
	t.set_color("font_color", "Button", C_INCHIOSTRO)
	t.set_color("font_hover_color", "Button", C_INCHIOSTRO)
	t.set_color("font_pressed_color", "Button", C_INCHIOSTRO)
	t.set_color("font_focus_color", "Button", C_INCHIOSTRO)
	# Lo spento si legge ancora: il grigio pieno, non scurito, sul fondo dei bottoni spenti.
	t.set_color("font_disabled_color", "Button", C_SPENTO)
	# Il bottone d'accento: arancio pieno, per comprare e per il reset.
	t.set_type_variation("BottoneAccento", "Button")
	for stato in ["normal", "hover", "focus"]:
		t.set_stylebox(stato, "BottoneAccento", lastra(C_ACCENTO, C_ACCENTO_OMBRA))
	t.set_stylebox("pressed", "BottoneAccento", lastra(C_ACCENTO.darkened(0.15), C_ACCENTO_OMBRA))
	for colore in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(colore, "BottoneAccento", C_SU_ACCENTO)
	# Il bottone del reset: bordo e scritta arancio su fondo scuro, perche l'arancio pieno resti di
	# "compra" (R-GEN-350).
	t.set_type_variation("BottoneReset", "Button")
	for stato in ["normal", "hover", "focus"]:
		t.set_stylebox(stato, "BottoneReset", lastra_con_bordo(C_ACCENTO))
	t.set_stylebox("pressed", "BottoneReset", lastra_con_bordo(C_ACCENTO.darkened(0.2)))
	t.set_stylebox("disabled", "BottoneReset", lastra_con_bordo(C_BORDO))
	for colore in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(colore, "BottoneReset", C_ACCENTO)
	# Una scelta di un selettore (x1, x10, Max; la scala): accesa ha il fondo chiaro e la scritta scura,
	# cosi si vede a colpo d'occhio (R-GEN-349).
	t.set_type_variation("BottoneScelta", "Button")
	t.set_stylebox("pressed", "BottoneScelta", lastra(C_INCHIOSTRO, C_SPENTO))
	t.set_stylebox("hover_pressed", "BottoneScelta", lastra(C_INCHIOSTRO, C_SPENTO))
	for colore in ["font_pressed_color", "font_hover_pressed_color"]:
		t.set_color(colore, "BottoneScelta", C_FONDO)
	# Il testo normale di un TestoConTasselli: un Control, non una Label, quindi il colore della Label
	# non lo raggiunge da solo; questa variante glielo da.
	t.set_type_variation("Testo", "Label")
	t.set_color("font_color", "Testo", C_INCHIOSTRO)
	t.set_type_variation("TestoPiccolo", "Label")
	t.set_font_size("font_size", "TestoPiccolo", CARATTERE_PICCOLO)
	t.set_color("font_color", "TestoPiccolo", C_SPENTO)
	t.set_type_variation("Titolo", "Label")
	t.set_font_size("font_size", "Titolo", CARATTERE_TITOLO)
	t.set_font("font", "Titolo", carattere_dei_titoli())
	t.set_color("font_color", "Titolo", C_ACCENTO)
	t.set_type_variation("Sezione", "Label")
	t.set_font_size("font_size", "Sezione", CARATTERE_PICCOLO)
	t.set_color("font_color", "Sezione", C_SECONDO)
	# I titoli delle sezioni sono in maiuscolo e spaziati (R-GEN-353): la spaziatura la da una variante
	# del font, con due punti in piu dopo ogni lettera.
	var spaziato := FontVariation.new()
	spaziato.base_font = carattere_dei_titoli()
	spaziato.spacing_glyph = 2
	t.set_font("font", "Sezione", spaziato)
	# La barra che si riempie fino alla prossima tappa (R-COS-750).
	t.set_stylebox("background", "ProgressBar", lastra(C_TASSELLO, C_OMBRA, 4))
	t.set_stylebox("fill", "ProgressBar", lastra(C_SECONDO, C_OMBRA, 4))
	# Il campo del codice della partita (A-GEN-095): un incavo scuro, piu basso del pannello, con il testo
	# piccolo, perche il codice e lungo e non si legge, si copia.
	for stato in ["normal", "focus", "read_only"]:
		t.set_stylebox(stato, "TextEdit", lastra_con_bordo(C_FONDO))
	t.set_font_size("font_size", "TextEdit", CARATTERE_PICCOLO)
	t.set_color("font_color", "TextEdit", C_INCHIOSTRO)
	t.set_color("font_readonly_color", "TextEdit", C_INCHIOSTRO)
	t.set_color("font_placeholder_color", "TextEdit", C_SPENTO)
	return t


## Il campo dove sta il codice della partita: alto qualche riga, con l'a capo, e con lo scorrimento suo.
## Un TextEdit tiene il tocco per scegliere il testo: non passa da lascia_scorrere, e la finestra che lo
## contiene scorre partendo dal resto.
static func campo_del_codice(testo_: String, sola_lettura: bool) -> TextEdit:
	var campo := TextEdit.new()
	campo.text = testo_
	campo.editable = not sola_lettura
	campo.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	campo.custom_minimum_size.y = MISURA_DEL_TOCCO * 2.5
	campo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return campo


## Un testo che va a capo, come una Label con l'a capo, ma con i numeri degli elementi nel loro
## tassello (R-COS-816): tutte le frasi del gioco passano da qui.
static func testo(scritta: String, variante: String = "") -> TestoConTasselli:
	return TestoConTasselli.nuovo(scritta, variante, TestoConTasselli.Modo.A_CAPO)


## Mette in un bottone un testo con i tasselli: il bottone non ha piu il suo testo, che non
## disegnerebbe i tasselli, ma un TestoConTasselli figlio, grande quanto lui meno i margini della
## lastra e centrato. Si cambia poi il testo del figlio, non quello del bottone.
static func testo_nel_bottone(b: Button, modo: TestoConTasselli.Modo = TestoConTasselli.Modo.A_CAPO) -> TestoConTasselli:
	b.text = ""
	var t := TestoConTasselli.nuovo("", "", modo)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Le ancore: il figlio segue i bordi del bottone, staccato del margine della lastra.
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margine := 10.0
	t.offset_left = margine
	t.offset_right = -margine
	t.offset_top = margine
	t.offset_bottom = -margine
	b.add_child(t)
	return t


static func bottone(scritta: String, accento: bool = false) -> Button:
	var b := Button.new()
	b.text = scritta
	if accento:
		b.theme_type_variation = "BottoneAccento"
	b.custom_minimum_size = Vector2(0, MISURA_DEL_TOCCO)
	return b


## Il bottone del reset, con il bordo arancio (R-GEN-350).
static func bottone_del_reset(scritta: String) -> Button:
	var b := bottone(scritta)
	b.theme_type_variation = "BottoneReset"
	return b


## Il titolo di una sezione: in maiuscolo, piccolo e spaziato (R-GEN-353).
static func sezione(scritta: String) -> TestoConTasselli:
	return testo(scritta.to_upper(), "Sezione")


## Il bottone a destra di una riga, con due righe (R-GEN-352): sopra in grande, sotto in piccolo, e in
## fondo una barra sottile che si riempie (R-COS-834). I tre pezzi si cambiano con scrivi_nel_bottone.
static func bottone_a_due_righe(accento: bool = false) -> Button:
	var b := Button.new()
	if accento:
		b.theme_type_variation = "BottoneAccento"
	b.custom_minimum_size = Vector2(LARGHEZZA_DEL_BOTTONE, ALTEZZA_DEL_BOTTONE)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	b.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	b.clip_contents = true
	var colonna := VBoxContainer.new()
	colonna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	colonna.alignment = BoxContainer.ALIGNMENT_CENTER
	colonna.add_theme_constant_override("separation", 0)
	colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for variante in ["Testo", "TestoPiccolo"]:
		var t := TestoConTasselli.nuovo("", variante, TestoConTasselli.Modo.INTERO)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		colonna.add_child(t)
	b.add_child(colonna)
	var barra := ColorRect.new()
	barra.color = C_ACCENTO
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra.anchor_top = 1.0
	barra.anchor_bottom = 1.0
	barra.offset_top = -6.0
	barra.visible = false
	b.add_child(barra)
	b.set_meta("sopra", colonna.get_child(0))
	b.set_meta("sotto", colonna.get_child(1))
	b.set_meta("barra", barra)
	return b


## Scrive le due righe del bottone e la barra: "quota" da 0 a 1, o meno di 0 per nasconderla. Il colore
## delle scritte segue lo stato del bottone: scuro sull'arancio pieno, grigio sullo spento.
static func scrivi_nel_bottone(b: Button, sopra: String, sotto: String, quota: float = -1.0,
		colore_sotto: Color = Color(0, 0, 0, 0)) -> void:
	var t_sopra: TestoConTasselli = b.get_meta("sopra")
	var t_sotto: TestoConTasselli = b.get_meta("sotto")
	t_sopra.text = sopra
	t_sotto.text = sotto
	t_sotto.visible = sotto != ""
	var colore := C_INCHIOSTRO
	if b.disabled:
		colore = C_SPENTO
	elif b.theme_type_variation == "BottoneAccento":
		colore = C_SU_ACCENTO
	t_sopra.add_theme_color_override("font_color", colore)
	t_sotto.add_theme_color_override("font_color", colore if colore_sotto.a == 0.0 else colore_sotto)
	var barra: ColorRect = b.get_meta("barra")
	barra.visible = quota >= 0.0
	if quota >= 0.0:
		barra.anchor_left = 0.0
		barra.anchor_right = clampf(quota, 0.0, 1.0)
		barra.offset_left = 0.0
		barra.offset_right = 0.0


## Un riquadro al posto del bottone, della stessa misura, che non si tocca: la spunta "Completo" di un
## nodo al massimo (R-COS-839), il costo di un nodo durante la run (R-COS-837). E un bottone spento a
## due righe; con "spunta" vero disegna la spunta verde e non ha il fondo.
static func riquadro_del_bottone(spunta: bool = false) -> Button:
	var b := bottone_a_due_righe()
	b.disabled = true
	b.focus_mode = Control.FOCUS_NONE
	if spunta:
		b.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())
		b.draw.connect(func(): disegna_spunta(b, Vector2(24.0, b.size.y / 2.0), 11.0))
		# La scritta sta a destra della spunta.
		var colonna: Control = b.get_child(0)
		colonna.offset_left = 44.0
		for t in [b.get_meta("sopra"), b.get_meta("sotto")]:
			t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return b


## I pallini di un livello o degli strati (R-COS-840, R-COS-844): pieni e verdi quelli raggiunti, vuoti
## gli altri. Un Control che si disegna da se; "raggio" in punti. Si cambia con cambia_pallini.
static func pallini(pieni: int, totale: int, raggio: float = 7.0) -> Control:
	var c := Control.new()
	c.set_meta("pieni", pieni)
	c.set_meta("totale", totale)
	c.custom_minimum_size = Vector2(totale * raggio * 2.8, raggio * 2.6)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var quanti_pieni: int = c.get_meta("pieni")
		for i in int(c.get_meta("totale")):
			var centro := Vector2(raggio * 1.3 + i * raggio * 2.8, c.size.y / 2.0)
			if i < quanti_pieni:
				c.draw_circle(centro, raggio, C_SECONDO)
			else:
				c.draw_arc(centro, raggio - 1.0, 0.0, TAU, 20, C_SPENTO, 2.0))
	return c


static func cambia_pallini(c: Control, pieni: int, totale: int) -> void:
	if c.get_meta("pieni") == pieni and c.get_meta("totale") == totale:
		return
	c.set_meta("pieni", pieni)
	c.set_meta("totale", totale)
	c.custom_minimum_size.x = totale * c.custom_minimum_size.y / 2.6 * 2.8
	c.queue_redraw()


## La spunta: due tratti spessi, verdi.
static func disegna_spunta(dove: CanvasItem, centro: Vector2, lato: float) -> void:
	var punti := PackedVector2Array([centro + Vector2(-lato, 0.0), centro + Vector2(-lato * 0.35, lato * 0.65),
		centro + Vector2(lato, -lato * 0.8)])
	dove.draw_polyline(punti, C_SECONDO, 5.0)


## Il lucchetto di cio che non si puo ancora aprire (R-COS-843, R-COS-845): l'icona a Lastre "Chiusa"
## (icone.gd, R-GEN-406), larga LATO_DEL_LUCCHETTO.
static func disegna_lucchetto(dove: CanvasItem, centro: Vector2, colore: Color = C_SPENTO) -> void:
	Icone.disegna(dove, "Chiusa", centro, LATO_DEL_LUCCHETTO / 2.0, colore)


## Una riga bassa con il lucchetto, per cio che non si puo ancora aprire (R-COS-843): il nome a sinistra,
## a destra che cosa lo apre o quanto manca.
static func riga_chiusa(nome: String, accanto: String) -> Control:
	var riga := HBoxContainer.new()
	riga.custom_minimum_size.y = 64
	var lucchetto := Control.new()
	lucchetto.custom_minimum_size = Vector2(40, 0)
	lucchetto.draw.connect(func(): disegna_lucchetto(lucchetto, Vector2(18.0, lucchetto.size.y / 2.0)))
	riga.add_child(lucchetto)
	var n := TestoConTasselli.nuovo(nome, "", TestoConTasselli.Modo.TAGLIA)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	n.add_theme_color_override("font_color", C_SPENTO)
	riga.add_child(n)
	var a := TestoConTasselli.nuovo(accanto, "TestoPiccolo", TestoConTasselli.Modo.INTERO)
	a.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	riga.add_child(a)
	return riga


## Il riquadro tratteggiato che tiene le righe chiuse (R-COS-843).
static func riquadro_delle_righe_chiuse(righe: Array) -> PanelContainer:
	var p := PanelContainer.new()
	var s := lastra_chiusa(8)
	s.set_content_margin_all(8)
	p.add_theme_stylebox_override("panel", s)
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", 0)
	for r in righe:
		colonna.add_child(r)
	p.add_child(colonna)
	return p


## Una barra di avanzamento sottile, da 0 a 1 (R-COS-841, R-COS-845); con "con_la_run" maggiore di
## "quota" una parte piu chiara dice cio che la run ha gia prodotto (R-COS-846).
static func barra_sottile(quota: float, alta: float = 10.0, con_la_run: float = -1.0) -> Control:
	var c := Control.new()
	c.set_meta("quota", quota)
	c.set_meta("con_la_run", con_la_run)
	c.custom_minimum_size = Vector2(0, alta)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var q: float = c.get_meta("quota")
		var r: float = c.get_meta("con_la_run")
		c.draw_rect(Rect2(Vector2.ZERO, c.size), C_FONDO)
		if r > q:
			c.draw_rect(Rect2(Vector2.ZERO, Vector2(c.size.x * clampf(r, 0.0, 1.0), c.size.y)), Color("#b9efe9"))
		c.draw_rect(Rect2(Vector2.ZERO, Vector2(c.size.x * clampf(q, 0.0, 1.0), c.size.y)), C_SECONDO))
	return c


static func cambia_barra(c: Control, quota: float, con_la_run: float = -1.0) -> void:
	if c.get_meta("quota") == quota and c.get_meta("con_la_run") == con_la_run:
		return
	c.set_meta("quota", quota)
	c.set_meta("con_la_run", con_la_run)
	c.queue_redraw()


## Uno strato della scheda come passo collegato (R-GEN-355, blocco D): a sinistra un cerchio con il
## numero, pieno se lo strato e aperto, e una linea verso il passo dopo; a destra il nome dello strato e
## sotto il suo contenuto. Restituisce [la riga, la colonna dove aggiungere il contenuto].
static func passo(numero: int, nome: String, aperto: bool, ultimo: bool) -> Array:
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", 14)
	var segno := Control.new()
	segno.custom_minimum_size = Vector2(40, 40)
	segno.mouse_filter = Control.MOUSE_FILTER_IGNORE
	segno.draw.connect(func():
		var centro := Vector2(20.0, 20.0)
		if not ultimo:
			segno.draw_line(Vector2(20.0, 40.0), Vector2(20.0, segno.size.y), C_SECONDO if aperto else C_BORDO, 3.0)
		if aperto:
			segno.draw_circle(centro, 18.0, C_SECONDO)
		else:
			segno.draw_arc(centro, 16.0, 0.0, TAU, 28, C_SPENTO, 3.0)
		var font := segno.get_theme_default_font()
		var cifra := str(numero)
		var misura := font.get_string_size(cifra, HORIZONTAL_ALIGNMENT_LEFT, -1, CARATTERE_PICCOLO)
		segno.draw_string(font, centro + Vector2(-misura.x / 2.0, misura.y * 0.3), cifra, HORIZONTAL_ALIGNMENT_LEFT,
			-1, CARATTERE_PICCOLO, C_FONDO if aperto else C_SPENTO))
	riga.add_child(segno)
	var colonna := VBoxContainer.new()
	colonna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colonna.add_theme_constant_override("separation", 4)
	var titolo := testo(nome)
	titolo.modo = TestoConTasselli.Modo.INTERO
	if not aperto:
		titolo.add_theme_color_override("font_color", C_SPENTO)
	colonna.add_child(titolo)
	# Lo spazio sotto il contenuto, dove passa la linea verso il passo dopo.
	var sotto := Control.new()
	sotto.custom_minimum_size.y = 4 if ultimo else 14
	colonna.add_child(sotto)
	riga.add_child(colonna)
	return [riga, colonna]


## Lo spazio che stacca un testo dal contenuto sopra di lui, in uno strato della scheda: il testo dello strato 2
## dai dati, la riga di contorno da come e arrivata la voce (passo 7b, R-GEN-387). Senza, il testo si legge
## come il seguito dell'ultimo dato.
const SPAZIO_PRIMA_DEL_TESTO := 12


## Un riquadro vuoto alto quanto "altezza": uno spazio in una colonna.
static func spazio(altezza: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = altezza
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## Aggiunge una riga di contenuto a un passo, prima dello spazio in fondo.
static func nel_passo(colonna: VBoxContainer, cosa: Control) -> void:
	colonna.add_child(cosa)
	colonna.move_child(cosa, colonna.get_child_count() - 2)


## Un dato dello strato 2 di una scheda: il nome del campo piccolo, e sotto il valore, che va a capo
## (R-GEN-360). Il valore puo essere una frase lunga ("Dalla fusione completa del silicio: ..."), che
## accanto al nome uscirebbe dallo schermo del telefono. Il valore arriva gia con i nomi del Cosmo.
static func dato(nome: String, valore: String) -> VBoxContainer:
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", 2)
	colonna.add_child(testo(nome, "TestoPiccolo"))
	colonna.add_child(testo(valore))
	return colonna


## Il bottone per tornare indietro, in testa a una scheda o a un album (R-GEN-355, blocco A): la freccia a
## Lastre (icone.gd, R-GEN-406), alto e largo quanto vuole il dito (R-GEN-351).
static func bottone_indietro() -> Button:
	var b := bottone("")
	b.custom_minimum_size = Vector2(MISURA_DEL_TOCCO, MISURA_DEL_TOCCO)
	b.draw.connect(func(): Icone.disegna(b, "Indietro", b.size / 2.0, LATO_DELL_ICONA_DEL_BOTTONE / 2.0, C_INCHIOSTRO))
	return b


## Un blocco di una scheda con il suo titolo di sezione, sopra un riquadro (blocchi C ed E).
static func riquadro_semplice() -> Array:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", lastra(C_PANNELLO, C_OMBRA, 10))
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", 8)
	p.add_child(colonna)
	return [p, colonna]


## Un pezzo della striscia: il numero di un elemento nel suo tassello e la quantita, "{2}: 1,2e4".
static func chip(scritta: String) -> Control:
	var l := TestoConTasselli.nuovo(scritta, "", TestoConTasselli.Modo.INTERO)
	var sfondo := PanelContainer.new()
	var s := lastra(C_TASSELLO, C_OMBRA, 4)
	s.set_content_margin_all(8)
	sfondo.add_theme_stylebox_override("panel", s)
	sfondo.add_child(l)
	return sfondo


## Il riquadro di uno strato di una scheda (R-GEN-313): un titolo con lo stato accanto, e sotto il
## contenuto. Uno strato chiuso ha il bordo e il fondo spento. Si riempie con riga() e campo().
static func riquadro(nome: String, stato: String, aperto: bool) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel",
		lastra(C_PANNELLO, C_OMBRA, 8) if aperto else lastra_chiusa(8))
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", 6)
	var testa := HBoxContainer.new()
	var titolo := testo(nome)
	# In una riga orizzontale un testo che va a capo si stringe e si allunga in altezza: qui non va a capo.
	titolo.modo = TestoConTasselli.Modo.INTERO
	titolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not aperto:
		titolo.add_theme_color_override("font_color", C_SPENTO)
	testa.add_child(titolo)
	var accanto := testo(stato, "TestoPiccolo")
	accanto.modo = TestoConTasselli.Modo.INTERO
	testa.add_child(accanto)
	colonna.add_child(testa)
	p.add_child(colonna)
	return p


## Aggiunge una riga di testo piccolo a un riquadro.
static func riga(riquadro_: PanelContainer, scritta: String, variante: String = "TestoPiccolo") -> void:
	riquadro_.get_child(0).add_child(testo(scritta, variante))


## Aggiunge a un riquadro un campo con il suo valore: "Massa   —".
static func campo(riquadro_: PanelContainer, nome: String, valore: String) -> void:
	var r := HBoxContainer.new()
	var n := testo(nome, "TestoPiccolo")
	n.modo = TestoConTasselli.Modo.INTERO
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(n)
	var v := TestoConTasselli.nuovo(valore, "", TestoConTasselli.Modo.INTERO)
	r.add_child(v)
	riquadro_.get_child(0).add_child(r)


## Un numero con un decimale e la virgola italiana: 16,0.
static func decimale(x: float) -> String:
	return ("%.1f" % x).replace(".", ",")


## Un fattore di un potenziamento, nella scheda del generatore (R-COS-1378): "×1,5", "×3,38". Lo scrive la logica
## (NumeroGrande.fattore), che lo usa anche negli effetti dei nodi.
static func fattore(x: float) -> String:
	return NumeroGrande.fattore(x)


## Toglie tutti i figli di un nodo: serve a ricostruire una lista quando cambia.
static func svuota(nodo: Node) -> void:
	for figlio in nodo.get_children():
		nodo.remove_child(figlio)
		figlio.queue_free()


# ---------- le liste che scorrono ----------

## Ogni lista che scorre (uno ScrollContainer) scorre anche trascinando da un bottone o da un riquadro.
## In Godot 4 un bottone (BaseButton) e un riquadro (PanelContainer, Panel) fermano il tocco
## (MOUSE_FILTER_STOP): il contenitore che scorre non lo riceve, e la lista resta ferma se il dito parte da
## li. Con MOUSE_FILTER_PASS il tocco arriva prima al bottone e poi passa al contenitore: un tocco senza
## trascinamento preme il bottone, un trascinamento fa scorrere la lista e annulla la pressione (il
## contenitore manda NOTIFICATION_SCROLL_BEGIN, e il bottone lascia perdere). Provato il 2026-11-23 con
## Godot 4.7.2 e il tocco emulato.
## principale.gd la aggancia a ogni nodo che entra nella scena (SceneTree.node_added): cosi vale per
## tutte le liste, anche quelle che verranno, senza ricordarsela schermata per schermata (scelta di design).
static func lascia_scorrere(nodo: Node) -> void:
	if not (nodo is BaseButton or nodo is PanelContainer or nodo is Panel):
		return
	var c := nodo as Control
	if c.mouse_filter != Control.MOUSE_FILTER_STOP:
		return
	var sopra := nodo.get_parent()
	while sopra != null:
		if sopra is ScrollContainer:
			c.mouse_filter = Control.MOUSE_FILTER_PASS
			return
		sopra = sopra.get_parent()
