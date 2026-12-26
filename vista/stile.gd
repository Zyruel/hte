class_name Stile
extends RefCounted
## I colori, il tema e i pezzi di interfaccia che usano tutte le schermate: la Run, la Tavola, gli
## Album, l'Albero e le finestre. Le schermate sono piu di una: quei pezzi
## stanno qui, in un posto solo, cosi hanno tutte lo stesso aspetto (il Plastico, R-GEN-321).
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
const C_SU_ACCENTO := Color("#1a1206")
const C_SECONDO := Color("#5fd0c4")
## Il tassello del numero di un elemento (R-COS-816): chiaro come una casella stampata della tavola,
## con il numero scuro. Nessun altro pezzo del gioco ha questo fondo, cosi il numero si stacca.
const C_TASSELLO_DEL_NUMERO := Color("#f1ecdf")
const C_LUCE_DEL_TASSELLO := Color("#ffffff")
const C_OMBRA_DEL_TASSELLO := Color("#cfc6b1")
const C_NUMERO_NEL_TASSELLO := Color("#141c31")
## Le scritte di prova sopra il gioco (i fotogrammi al secondo, contatore.gd e schermata_albero.gd): un verde che non e
## di nessun altro pezzo.
const C_CONTATORE_DI_PROVA := Color("#7dffb0")


## Il fondo di una schermata intera: il cielo, un colore solo da un bordo all'altro. E il solo riquadro piatto del
## gioco (R-GEN-548): tutto il resto e di pietra (stile_di_pietra.gd). Il nome "cielo" lo dice alla sua prova.
static func cielo(colore: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = colore
	s.set_meta("cielo", true)
	return s


## Le tre grandezze dei caratteri (R-GEN-345), in punti dello schermo del gioco, largo 720: ogni
## scritta ne usa una, anche quelle disegnate a mano sulla scena. Sono il solo posto del gioco con un
## numero per la grandezza delle lettere: le schermate scrivono il nome (una prova lo controlla).
## Sul Nothing Phone (3) un punto e circa 0,6 sp, l'unita delle lettere di Android: Titolo circa 21 sp,
## Testo 12, Piccolo 11 (F-GEN-096). Sono piccole per scelta (R-GEN-464, scelta di design "Piu spazio per
## vedere"): Piccolo e anche il minimo.
const CARATTERE_TITOLO := 34
const CARATTERE_TESTO := 20
const CARATTERE_PICCOLO := 18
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
## gioco, i generatori e l'albero (R-GEN-352). Ci sta il costo piu lungo, "9,99e99" con il tassello di due cifre,
## anche a Testo (139 punti con i caratteri del 2026-12-19), con i margini della lastra (14 per lato): 167, arrotondato
## a 168; prove_dello_schermo controlla che segua la grandezza delle lettere.
const LARGHEZZA_DEL_BOTTONE := 168
## I margini di un bottone, per lato: quelli della pietra del tema (stile_di_pietra.gd).
const MARGINE_DELLA_LASTRA := 14
const ALTEZZA_DEL_BOTTONE := MISURA_DEL_TOCCO
## L'albero degli elementi, la discesa dentro la stella (R-COS-1925), in punti della discesa, che su uno schermo
## largo 720 sono i punti del gioco (forma_dell_albero.gd). Il tocco prende il nodo piu vicino entro
## RAGGIO_DEL_TOCCO_DELL_ALBERO (R-COS-1931): cosi un nodo si tocca come vuole il dito (R-GEN-351) anche quando e piccolo. I
## solidi hanno il raggio MISURA_DEI_SOLIDI_DELL_ALBERO, dentro cavita di raggio da 40 a 56.
const RAGGIO_DEL_TOCCO_DELL_ALBERO := 44.0
## La scheda di un nodo (scheda_nell_albero.gd): la X sta questo tanto sotto l'orlo.
const SPAZIO_SOTTO_L_ORLO_DELLA_X := 10.0
const MISURA_DEI_SOLIDI_DELL_ALBERO := 35.0
## Quanto si scorre oltre la cima dell'ultima zona che si vede, la prima chiusa: ci stanno il suo titolo e un poco del suo
## buio (R-COS-1938).
const SPAZIO_DOPO_LA_PRIMA_ZONA_CHIUSA := 300.0
## A che altezza dello schermo, in parte della sua altezza, arriva il nodo a cui la discesa porta.
const ALTEZZA_DEL_NODO_DI_ARRIVO := 0.4
## Lo scorrimento: di quanto va un giro della rotella sul PC; l'inerzia dopo che il dito si alza, quanto della velocita resta
## dopo un secondo, e sotto quale velocita si ferma, in punti al secondo.
const PASSO_DELLA_ROTELLA := 120.0
const INERZIA_DOPO_UN_SECONDO := 0.04
const VELOCITA_MINIMA_DELL_INERZIA := 30.0
## Quanto deve muoversi il dito perche un tocco diventi un trascinamento, in punti dello schermo.
const SOGLIA_DEL_TRASCINAMENTO := 12.0
const TRATTO_DELLE_LINEE_TRATTEGGIATE := 8.0
## La larghezza del nome di un nodo, su piu righe, sotto il nodo.
const LARGHEZZA_DEL_NOME_NELL_ALBERO := 168.0
## La striscia delle zone in testa alla discesa (R-COS-1932): l'altezza del controllo, quella di un segmento e di quello
## della zona in cui si e, il raggio del punto dove c'e da comprare.
const ALTEZZA_DELLA_STRISCIA := 80.0
const SEGMENTO_DELLA_STRISCIA := 24.0
const SEGNO_DELLA_ZONA_DI_ADESSO := 44.0
## Il segno non e mai piu stretto di cosi, o su una zona corta la pietrina lo coprirebbe tutto.
const LARGHEZZA_MINIMA_DEL_SEGNO := 56.0
const SPESSORE_DEL_SEGNO_DELLA_ZONA := 4.0
const RAGGIO_DELLA_PIETRINA_DELLA_STRISCIA := 9.0
## I colori dei nodi della discesa (R-COS-1928): avorio aperto, l'arancio del gioco (C_ACCENTO) si compra, blu spento noto
## ma che la metallicita non paga, grigio la gabbia di quello da scoprire. E il colore del numero atomico sulla faccia, per
## stato.
const C_NODO_APERTO_DELL_ALBERO := Color("#f3f1ea")
const C_NODO_NOTO_DELL_ALBERO := Color("#6479b0")
const C_NODO_DA_SCOPRIRE_DELL_ALBERO := Color("#8d9bbd")
const C_NUMERO_SUL_NODO_APERTO := Color("#141c31")
const C_NUMERO_SUL_NODO_DA_COMPRARE := Color("#1a1206")
const C_NUMERO_SUL_NODO_NOTO := Color("#ffffff")
const C_NOME_DEL_NODO_DA_COMPRARE := Color("#ffb469")
## La cavita scavata nella roccia, l'anello verde che si allarga quando un nodo si apre, l'oro del tronco e della raggiera di
## un processo completo, il verde acqua dell'arco del livello.
const C_CAVITA_DELL_ALBERO := Color("#0b1120")
## Un nodo sotto la pietra grande del foglio (R-COS-2066): spento, appena piu chiaro della sua cavita.
const C_NODO_SOTTO_LA_PIETRA := Color("#1a2440")
const C_SCOPERTA_DELL_ALBERO := Color("#6fe39a")
const C_ORO_DELL_ALBERO := Color("#ffc65c")
## Le gallerie: scure dentro la stella, piu chiare fuori; il filo chiaro verso un nodo aperto e i puntini verso uno chiuso.
const C_GALLERIA_NELLA_STELLA := Color("#0b1120")
const C_GALLERIA_FUORI := Color("#1c2742")
const C_FILO_APERTO := Color("#f3f1ea")
const C_FILO_CHIUSO := Color("#6f80ab")
## Il colore delle linee tratteggiate delle seconde vie (R-COS-1444, R-COS-1628).
const C_SECONDA_VIA := Color("#c8b8ff")
## Il colore di ogni classe di stella nell'albero (R-COS-1899, R-COS-1900): il bordo della cavita dei nodi che chiedono un
## elemento che quella classe fa, e le luci in Scegli la stella. Proposta di Claude: la molto massiccia ha l'azzurro della sua
## stella (#9CBDFF, colori_degli_oggetti.gd); la massiccia e la intermedia non hanno un colore proprio nella Run, la stella e arancio per
## tutte e due, e qui si distinguono: rosso corallo e oro, lontani dall'arancio di cio che si compra (C_ACCENTO).
const C_CLASSE_NELL_ALBERO := {"intermedia": Color("#ffd75e"), "massiccia": Color("#ff6a6a"),
	"molto_massiccia": Color("#9cbdff")}
## Le scritte in fondo alla scena (la nube, la temperatura dell'innesco): staccate dai lati quanto i bottoni negli
## angoli in alto.
const MARGINE_DELLA_SCENA := 16.0
## L'immagine in cima alla scheda di una voce (R-GEN-491): larga quanto la scheda e alta cosi; il modello riempie
## l'altezza, e il nucleo piu grande la riempie tutta. Chi e piu largo del riquadro si rimpicciolisce quanto basta.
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
## La Run a due viste (R-COS-1964 - R-COS-1975). La scorta grande di uno strato e il numero nel cuore; il margine ai
## lati dello schermo; il bottone per comprare di uno strato, largo al massimo cosi e al massimo quella parte dello
## schermo, con la parte gia coperta del costo che riempie la sua faccia; l'inchiostro scuro sugli strati chiari e sul
## cuore; i simboli accanto alla scorta (meta del lato).
const CARATTERE_DELLA_SCORTA := 44
const CARATTERE_DELLE_SCORTE := 30
const CARATTERE_DEL_CUORE := 60
const CARATTERE_DEL_TITOLO_DEL_CUORE := 38
const CARATTERE_DELLA_RUN := 26
const CARATTERE_SOPRA_DEL_BOTTONE := 24
const CARATTERE_DEL_COSTO := 26
## La pagina della fine della run (R-COS-2026): il guadagno in grande al centro dell'esplosione, il suo nome sotto, il
## nome della fine in alto e le righe.
const CARATTERE_DEL_GUADAGNO := 128
const CARATTERE_DEL_NOME_DEL_GUADAGNO := 28
const CARATTERE_DEL_NOME_DELLA_FINE := 44
## Il foglio di un nodo dell'albero (R-COS-2012): che cosa fa, e il numero di adesso e di dopo.
const CARATTERE_DEL_TITOLO_DEL_NODO := 42
const CARATTERE_DEL_NUMERO_DEL_NODO := 56
const CARATTERE_DELLE_RIGHE_DELLA_FINE := 24
const CARATTERE_FORTE_DELLA_FINE := 30
const C_GUADAGNO := Color("#fff3dc")
const C_NOME_DEL_GUADAGNO := Color("#ffd9a8")
const C_SOTTO_LA_FINE := Color("#a3b0d0")
const C_RIGA_DELLA_FINE := Color("#b4c0dc")
## Le facce del bottone di uno strato, ottagonale come i tasselli, con la luce da sinistra in alto: l'ombra, la
## faccia, il filo di luce in alto, lo smusso a sinistra e il centro. Oro se si puo comprare, blu scuro se no.
const FACCE_DEL_BOTTONE_PRONTO := [Color("#8f420f"), Color("#e07d24"), Color("#ffd3a0"), Color("#ffb768"),
	Color("#ff9a3c")]
const FACCE_DEL_BOTTONE_AVORIO := [Color("#8d8571"), Color("#cfc6b1"), Color("#ffffff"), Color("#f7f3e8"),
	Color("#f1ecdf")]
const FACCE_DEL_BOTTONE_BLU := [Color("#080c17"), Color("#1a2542"), Color("#46578a"), Color("#33426c"),
	Color("#26345a")]
const FACCE_DEL_BOTTONE_SPENTO := [Color("#080c17"), Color("#161f36"), Color("#33405f"), Color("#28334f"),
	Color("#1b2540")]
const MARGINE_DELLA_RUN := 24.0
const LARGHEZZA_DEL_BOTTONE_DELLO_STRATO := 224.0
const PARTE_DEL_BOTTONE_DELLO_STRATO := 0.36
const ALTEZZA_DEL_BOTTONE_DELLO_STRATO := 104.0
const C_PARTE_COPERTA := Color("#8a4a18")
const C_SU_STRATO_CHIARO := Color("#1a1206")
const C_PRONTO := Color("#ffb768")
const C_FRECCIA := Color("#c3cce2")
## Il bordo della materia oscura: il suo blu (R-GEN-533) sul fondo scuro si legge poco, e a cambiare e il bordo, non il
## colore. Lo hanno le sue palline nell'album, quanto grandi sono con il bordo, e le sue nubi nell'evento.
const C_ORLO_DELLA_MATERIA_OSCURA := Color("#8494c4")
const PALLINA_CON_IL_BORDO := 1.3
## L'orlo scuro dei protoni e dei neutroni, nelle immagini delle voci e in Futuro: il rosso mattone del protone sulle
## fasce rosse si legge con quello. E quanto la pallina dell'orlo di un'immagine e piu grande di quella che cerchia.
const C_ORLO_DEI_NUCLEONI := C_OMBRA
const PALLINA_DEL_NUCLEO_CON_L_ORLO := 1.15
const SPESSORE_DEL_BORDO_DELLA_NUBE := 2.0
const LATO_DEL_SIMBOLO_ACCANTO_ALLA_SCORTA := 18.0
## I simboli dei potenziamenti accanto al nome del generatore e nella sua scheda (R-COS-1380, R-COS-1381): meta del
## lato, cosi il simbolo e largo 26 punti, quanto un tassello del Testo; lo spazio tra due simboli; il glifo di ogni
## tipo, con la sua forma e i suoi colori (R-COS-1381, R-COS-1988).
const LATO_DEL_SIMBOLO := 13.0
const SPAZIO_TRA_I_SIMBOLI := 6.0
const ICONA_DEL_POTENZIAMENTO := {
	Potenziamenti.CLASSE: "Classe", Potenziamenti.DESTINI: "Destini", Potenziamenti.CNO: "CNO",
	Potenziamenti.CALORE: "Calore", Potenziamenti.SPINTA: "Spinta", Potenziamenti.FASE_LUNGA: "FaseLunga",
	Potenziamenti.RIGHE: "Righe", Potenziamenti.COMPAGNO: "Compagno"}
## Il disco del capitolo 5 (scheda Disco, R-COS-593): la roccia della zona calda, il ghiaccio della zona fredda e il
## gas, colori del gioco presi da una pagina di prova; la linea a tacche del nucleo (scelta di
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
## La Tavola, la strada che scende (strada_della_tavola.gd, R-COS-2062, R-COS-2063). Il buio sopra la strada; i terreni,
## una fascia per riga dal rosso al giallo fino al 25, poi la fascia azzurra del ferro, poi la roccia blu dalla prima
## all'ultima riga; la strada e il filo chiaro; le pietre arrivate, che mancano e chiuse, con il colore del numero.
const C_SOPRA_LA_STRADA := Color("#05070d")
const C_TERRENI_DELLA_TAVOLA := ColoriDegliOggetti.STRATI_DELLA_TAVOLA
const C_TERRENO_DEL_FERRO := ColoriDegliOggetti.FERRO
## La scritta sulla fascia del ferro, azzurra chiara (R-GEN-526): scura, perche quella bianca non si leggerebbe.
const C_SCRITTA_SUL_FERRO := C_OMBRA
const C_ROCCIA_DELLA_PRIMA_RIGA := Color("#2b3a66")
const C_ROCCIA_DELL_ULTIMA_RIGA := Color("#0f1530")
const C_LUCE_DEL_TERRENO := Color("#ffe9c9")
const C_LUCE_DELLE_PIETRE := Color("#fff0d8")
const C_STRADA := Color("#0b1120")
const C_FILO_DELLA_STRADA := Color("#fff0b8")
const C_PIETRA_ARRIVATA := Color("#efe8d6")
const C_PIETRA_CHE_MANCA := Color("#1f2c50")
const C_PIETRA_CHIUSA := Color("#0d1428")
const C_NUMERO_SULLA_PIETRA_ARRIVATA := Color("#1a1206")
const C_NUMERO_SULLA_PIETRA_CHE_MANCA := Color("#c3cce2")
const C_NUMERO_SULLA_PIETRA_CHIUSA := Color("#9aa7c9")
## La larghezza di una pietra arrivata, che manca e chiusa (R-COS-2063).
const LARGHEZZA_DELLA_PIETRA_ARRIVATA := 92.0
const LARGHEZZA_DELLA_PIETRA_CHE_MANCA := 76.0
const LARGHEZZA_DELLA_PIETRA_CHIUSA := 56.0
const CARATTERE_DELLA_PIETRA := CARATTERE_TITOLO
const CARATTERE_DELLA_PIETRA_CHIUSA := CARATTERE_DELLA_RUN
## La strada: cinque pietre per riga; l'altezza di una riga; dove sta la prima; lo spazio in piu dalla riga del ferro,
## per la sua scritta; di quanto una pietra sale o scende nella riga; il margine ai lati, a schermo largo 720.
const PIETRE_PER_RIGA := 5
const PASSO_DELLA_STRADA := 156.0
const INIZIO_DELLA_STRADA := 92.0
const SPAZIO_DELLA_FASCIA_DEL_FERRO := 96.0
const ONDA_DELLA_STRADA := 10.0
const MARGINE_DELLA_STRADA := 80.0
const SPESSORE_DELLA_STRADA := 34.0
const SPESSORE_DEL_FILO := 8.0
## L'altezza in fondo alla strada per la riga "Dal 95 in poi" e la parte sua in fondo alla coda; l'altezza della scritta
## sulla fascia del ferro, che a 130 per cento va su tre righe, e il filo che la tiene lontana dalla strada che scende.
const CODA_DELLA_STRADA := 96.0
const ALTEZZA_DELLA_RIGA_IN_FONDO := 58.0
const ALTEZZA_DELLA_SCRITTA_DEL_FERRO := 96.0
const SPAZIO_TRA_SCRITTA_E_STRADA := 6.0
## Le facce del terreno: quanto sono larghe e alte, di quanto si spezza il bordo di una fascia, e di quanto si sposta
## un vertice in mezzo, di lato e in su.
const FACCIA_DEL_TERRENO := Vector2(144.0, 124.0)
const ONDA_DEL_TERRENO := 14.0
## Di quanto il fondo di una fascia di roccia scende sotto la sua quota, oltre l'onda: copre il bordo di cio che segue.
const CODA_DELLA_FASCIA := 4.0
const MOSSA_DELLE_FACCE := Vector2(60.0, 44.0)
## Il bersaglio di una pietra: largo al massimo cosi, meno se le colonne sono piu strette (R-GEN-351: almeno 80).
const BERSAGLIO_DELLA_PIETRA := Vector2(112.0, 128.0)
## La barra sotto una pietra arrivata: quanto e larga, quanto e alta, quanto sotto il centro, e la parte piena a zero.
const BARRA_DELLA_PIETRA := Vector2(72.0, 14.0)
const DISCESA_DELLA_BARRA := 48.0
const PIENO_MINIMO_DELLA_BARRA := 16.0
## L'anello dell'elemento scelto e il bordo della pietra di un nodo comprato e non ancora prodotto (R-COS-1892).
const RAGGIO_DELL_ANELLO := 58.0
const SPESSORE_DELL_ANELLO := 6.0
const STACCO_DEL_BORDO_ACCESO := 5.0
## In alto nella Tavola (R-COS-2065): la sua altezza, ferma perche la strada non salti, il lato del nucleo, il numero in
## grande, la larghezza della barra e la sua altezza.
const ALTEZZA_IN_ALTO_NELLA_TAVOLA := 360.0
const MARGINE_SOPRA_L_ELEMENTO_SCELTO := 12
const MARGINE_SOTTO_L_ELEMENTO_SCELTO := 4
const LATO_DEL_NUCLEO_IN_ALTO := 220.0
const CARATTERE_DEL_NUMERO_SCELTO := 80
const BARRA_IN_ALTO := Vector2(328.0, 20.0)
const SPAZIO_IN_ALTO_NELLA_TAVOLA := 6
## La pietra al posto del nucleo: il raggio dell'idrogeno, di quanto cresce a ogni protone e il filo che lascia attorno.
const RAGGIO_DELLA_PIETRA_IN_ALTO := 68.0
const CRESCITA_DELLA_PIETRA_IN_ALTO := 0.8
const MARGINE_DELLA_PIETRA_IN_ALTO := 8.0
## A che altezza della parte visibile arriva la pietra scelta quando la strada si apre su di lei: 0 in cima, 1 in fondo.
const POSTO_DELLA_PIETRA_SCELTA := 0.4

## Gli album e la scheda di una voce (R-COS-2054 - R-COS-2061, R-GEN-491): le fasce di roccia da un bordo all'altro, con
## il contenuto dentro i margini della Run. Il colore di un album e quello della sua fascia nell'elenco, dei suoi capitoli
## e degli strati delle sue voci; gli elementi della Tavola hanno il rosso caldo.
const C_DELL_ALBUM := {"Elementi": Color("#a83a26"), "Isotopi": Color("#a83a26"), "Destini stellari": Color("#33508f"),
	"Galassia": Color("#4a3a80"), "Pianeti": Color("#2f6a55"), "Sistema Solare": Color("#8a5320"),
	"Ragnatela cosmica": Color("#1f5a72")}
## Le bande degli album chiusi, di un blu spento, a turno; la roccia scura di uno strato chiuso, a turno.
const C_ALBUM_CHIUSO := [Color("#1a2440"), Color("#161f38"), Color("#0d1326")]
const C_STRATO_CHIUSO := [Color("#141d38"), Color("#10172d")]
## Di quanto si scurisce il colore di un album da un capitolo al dopo, e dallo strato 1 allo strato 2.
const PASSO_DI_SCURO := 0.14
## Le scritte sulla roccia: quelle piccole, chiare quanto basta su ogni colore; "che cosa da", caldo.
const C_SOTTO_SULLA_ROCCIA := Color("#e0e4f2")
const C_CHE_COSA_DA := Color("#ffd9a8")
## La sagoma di una voce che manca: scura sulla roccia, e sul fondo nero della scheda un blu che si vede.
const C_SAGOMA_SULLA_ROCCIA := Color(0.043, 0.067, 0.125, 0.82)
const C_SAGOMA_SUL_BUIO := Color("#26345a")
const MARGINE_SOPRA_NELLA_FASCIA := 28
const MARGINE_SOTTO_NELLA_FASCIA := 30
const SPAZIO_NELLA_FASCIA := 10
const SPAZIO_NELLA_SCHEDA := 10
## Le bande dell'elenco degli album: quanto sono alte almeno, aperte e chiuse, quanto e largo il disegno di destra,
## quanto ne esce dallo schermo e quanto spazio gli lasciano le scritte.
const ALTEZZA_DELLA_BANDA_DELL_ALBUM := 250.0
const ALTEZZA_DELLA_BANDA_CHIUSA := 176.0
const LATO_DEL_DISEGNO_DELL_ALBUM := 260.0
const LATO_DEL_DISEGNO_CHIUSO := 190.0
const DISEGNO_FUORI_DALLO_SCHERMO := 50.0
const SPAZIO_PER_IL_DISEGNO := 170
## Il disegno di un album chiuso e spento (R-COS-2073): la figura in un blu solo, e le orbite con il loro Sole. Sta
## tutto dentro lo schermo: piu piccolo, se uscisse come quello di un album aperto si vedrebbe a meta.
const C_FIGURA_SPENTA := Color("#46598f")
const C_SOLE_SPENTO := Color("#5268a0")
## Le caselle di un album: le voci ottenute tre per riga, con la figura grande, quelle che mancano quattro per riga.
const COLONNE_OTTENUTE := 3
const COLONNE_MANCANTI := 4
const FIGURA_OTTENUTA := Vector2(190.0, 150.0)
const FIGURA_CHE_MANCA := Vector2(130.0, 104.0)
const SPAZIO_TRA_LE_CASELLE := 8
## Le tre pietrine degli strati sotto una voce: il raggio e lo spazio tra una e l'altra.
const RAGGIO_DELLA_PIETRINA := 8.0
const SPAZIO_TRA_LE_PIETRINE := 6.0
## Le figure piccole degli album (figure_delle_voci.gd): quante se ne disegnano per fotogramma, quanto oltre il bordo di
## cio che si vede, e al massimo quante volte piu fitte dei punti.
const FIGURE_PER_FOTOGRAMMA := 2
const MARGINE_DELLE_FIGURE := 240.0
const SCALA_DELLE_FIGURE := 2.0
## I rimandi in fondo alla scheda, all'elemento nella Tavola e a un isotopo; la parte della run nella barra, piu chiara.
## Le Impostazioni (R-GEN-497): il foglio di roccia, lo spazio sopra il titolo, la levetta e la punta di una riga.
const C_FOGLIO_DELLE_IMPOSTAZIONI := Color("#1c2647")
const MARGINE_SOPRA_NEL_FOGLIO := 40
const LEVETTA := Vector2(96.0, 40.0)
const C_LEVETTA_ACCESA := Color("#8d8571")
const PUNTA_DELLA_RIGA := 14.0
## Sotto "Importa un codice" il foglio lascia questo vuoto: il campo e i bottoni stanno sopra la tastiera del telefono.
const ALTEZZA_LASCIATA_ALLA_TASTIERA := 640.0

## Le voci collegate di una scheda, senza riquadro (R-GEN-501).
const LARGHEZZA_DI_UNA_COLLEGATA := 200.0
## Le pietre dei tentativi a vuoto di una voce che manca (R-GEN-498).
const RAGGIO_DELLA_PIETRA_DEI_TENTATIVI := 24.0
const SPAZIO_TRA_LE_PIETRE_DEI_TENTATIVI := 24.0
const SPESSORE_DELLA_PIETRA_VUOTA := 4.0
const C_DELLA_RUN_NELLA_BARRA := Color("#b9efe9")
## "completo" di un album, e il chiaro di un disegno premuto; le orbite del disegno del Sistema Solare: quanto sono
## schiacciate e il raggio del pianeta su ognuna, da Mercurio a Nettuno.
const C_COMPLETO := Color("#8ff0b0")
const C_PREMUTO := Color(1.0, 1.0, 1.0, 0.1)
const SCHIACCIAMENTO_DELLE_ORBITE := 0.44
const RAGGI_DEI_PIANETI_NEL_DISEGNO := [3.0, 5.0, 5.0, 4.0, 11.0, 10.0, 7.0, 7.0]
## La riga di contorno di uno strato 1, nel colore spento (R-GEN-492); il disegno di una banda, alto rispetto al suo lato;
## il distacco tra un nome e cio che gli sta sotto; il raggio della pietra di una voce senza immagine, sul suo posto.
const C_CONTORNO_SULLA_ROCCIA := Color(0.878, 0.894, 0.949, 0.66)
const ALTO_DEL_DISEGNO_DELL_ALBUM := 0.82
const SPAZIO_DENTRO_UN_DATO := 2
const RAGGIO_DELLA_PIETRA_CHE_MANCA := 0.34
## La barra a punte della scheda di una voce, e quella di una banda dell'elenco.
const BARRA_NELLA_SCHEDA := Vector2(360.0, 20.0)
const BARRA_NELLA_BANDA := Vector2(240.0, 16.0)
## Lo spazio tra due numeri grandi dello strato 2 (R-GEN-493), di lato e in su.
const SPAZIO_TRA_I_DATI := 16
const SPAZIO_SOTTO_I_DATI := 18
const CARATTERE_DEL_NUMERO_DEL_DATO := 36
const CARATTERE_DEL_NOME_NELLA_SCHEDA := 40
const CARATTERE_DELLA_FRASE := 26
const CARATTERE_DELLA_SECONDA_FRASE := 23

## La linea a tacche della fila dei corpi della run del Sole (linea_della_fila.gd): senza i nomi sotto, piu bassa di
## quella del nucleo.
const ALTEZZA_DELLA_LINEA_DELLA_FILA := 36
## La linea delle decadi cosmiche della schermata Futuro (R-COS-487): l'altezza e il margine ai due lati; la sbarra
## delle ere sta tra le due quote, il tratto chiaro fino ad adesso in mezzo.
const ALTEZZA_DELLA_LINEA_DELLE_DECADI := 40
const MARGINE_DELLA_LINEA_DELLE_DECADI := 14.0
const SBARRA_DELLE_ERE := Vector2(8.0, 28.0)
const ALTEZZA_DELLE_TACCHE_DELLE_DECADI := 10.0
const SPESSORE_DEL_TEMPO_SULLA_LINEA := 8.0
const RAGGIO_DEL_SEGNO_DI_ADESSO := Vector2(12.0, 20.0)

## Futuro (R-COS-2079 - R-COS-2084): la testa con l'eta in grande, le fasce di roccia che si raffreddano,
## la strada del tempo e il nucleo di ogni orologio. Le misure sono in punti del gioco, il doppio del disegno.
const CARATTERE_DELL_ETA := 80
const CARATTERE_DI_ANNI := 52
const SPAZIO_PRIMA_DI_ANNI := 18
const MARGINE_DELLA_TESTA_DEL_FUTURO := 32
const MARGINE_SOPRA_LA_TESTA_DEL_FUTURO := 24
const MARGINE_SOTTO_LA_TESTA_DEL_FUTURO := 14
const SPAZIO_SOPRA_LA_LINEA_DELLE_DECADI := 14
## I colori delle fasce, una per orologio e l'ultima per l'era oscura: dall'arancio al rosso scuro, al viola, al nero,
## come un corpo che si raffredda (R-COS-2081).
const C_FASCE_DEL_FUTURO := [Color("#f3a640"), Color("#b8431f"), Color("#8f3320"), Color("#6a2a2c"), Color("#592635"),
	Color("#4f253c"), Color("#472440"), Color("#402344"), Color("#3a2248"), Color("#34214a"), Color("#2d1f4a"),
	Color("#231b46"), Color("#171538"), Color("#0b0d1c")]
## La fascia dove il tempo non e arrivato: la stessa, spenta.
const C_FASCIA_SPENTA := Color("#0d1428")
const QUOTA_DELLA_FASCIA_SPENTA := 0.72
const C_INCHIOSTRO_SULLA_FASCIA_SPENTA := Color("#aab7d8")
const C_TEMPO_FATTO := Color("#fff0b8")
const LARGHEZZA_DELLA_STRADA_DEL_TEMPO := 30.0
const LARGHEZZA_DEL_TEMPO_FATTO := 8.0
const BARRA_DEL_FUTURO := Vector2(470.0, 24.0)
const LARGHEZZA_DELLA_COLONNA_DEI_NUCLEI := 140.0
const SPAZIO_NELLA_FILA_DEL_FUTURO := 24
const CENTRO_DEL_NUCLEO := 52.0
const CENTRO_DEL_NUCLEO_DI_ADESSO := 112.0
const LATO_DEL_NUCLEO := 104.0
const LATO_DEL_NUCLEO_DI_ADESSO := 164.0
const STACCO_DEL_TASSELLO_DEL_NUCLEO := 0.0
const ALTEZZA_DEL_TASSELLO_DEL_NUCLEO := 34.0
## Il bordo attorno alle lettere di un nome che sta sopra una strada o sopra i fili di una mappa, del colore del fondo:
## stacca la scritta senza un riquadro (R-GEN-474).
const CONTORNO_DEL_NOME := 10
const ALTEZZA_DELLA_COLONNA := 150.0
const ALTEZZA_DELLA_COLONNA_DI_ADESSO := 236.0
## Un tratto lungo almeno cosi ha la fascia piu alta.
const DECADI_DI_UN_TRATTO_LUNGO := 11
const ALTEZZA_DELLA_COLONNA_LUNGA := 290.0
const C_NUCLEO_DA_VENIRE := Color("#3a4a7a")
const C_TASSELLO_DA_VENIRE := Color(0.5, 0.56, 0.78)
const C_PROTONE := ColoriDegliOggetti.PROTONE
const C_PROTONE_SPENTO := ColoriDegliOggetti.PROTONE_SPENTO
const C_NEUTRONE_NEL_TEMPO := ColoriDegliOggetti.NEUTRONE
const RAGGIO_DEL_PROTONE := 34.0
const RAGGIO_DEL_PROTONE_DI_ADESSO := 48.0
const C_ORLO_DEL_BUCO_NERO := ColoriDegliOggetti.ORLO_DEL_BUCO_NERO
const C_ORLO_DEL_BUCO_NERO_SPENTO := ColoriDegliOggetti.ORLO_DEL_BUCO_NERO_SPENTO
const RAGGIO_DEL_BUCO_NERO_NEL_TEMPO := 46.0
const SPESSORE_DELL_ORLO_DEL_BUCO_NERO := 10.0
const LATI_DEI_CERCHI_NEL_TEMPO := 14
## I pochi grani di un nucleo fatto, e i pezzi che lascia quello di adesso, attorno al suo centro.
const GRANI_DI_UN_NUCLEO_FATTO := [Vector2(-16, 12), Vector2(12, 18), Vector2(0, -10), Vector2(30, -16),
	Vector2(-34, -18), Vector2(-8, -36), Vector2(36, 22)]
const RAGGIO_DI_UN_GRANO_DEL_TEMPO := 12.0
const PEZZI_DEL_NUCLEO_DI_ADESSO := [Vector2(58, -64), Vector2(-56, -70), Vector2(64, 14), Vector2(14, -96)]
const RAGGIO_DI_UN_PEZZO_DEL_NUCLEO := 9.0
## Quanto l'orlo scuro (C_ORLO_DEI_NUCLEONI) esce dai grani di Futuro: il protone sulle fasce rosse e il neutrone su
## quella arancio si leggono con quello.
const ORLO_DEI_GRANI_DEL_TEMPO := 2.5
## Quanto sopra la fascia di adesso si ferma la lista quando si apre.
const SOPRA_ADESSO_NEL_FUTURO := 200
## Un dito che si alza entro tanti punti da dove si e posato tocca, e non trascina.
const SPOSTAMENTO_DEL_TOCCO := 20.0

## La Ragnatela (R-COS-2085 - R-COS-2088): il fondo di materia, la mappa a facce e la fascia in basso.
const C_MATERIA_IN_ALTO := Color("#10203a")
const C_MATERIA_IN_BASSO := Color("#132c40")
const FASCE_DEL_FONDO_DI_MATERIA := 5
const C_FASCIA_DELLA_RAGNATELA := Color("#1f4a5c")
const BARRA_DELLA_RAGNATELA := Vector2(660.0, 22.0)
## La punta e l'altezza della freccia tra i due numeri del filamento.
const FRECCIA_DEL_FLUSSO := Vector2(18.0, 26.0)
const ALTEZZA_MINIMA_DELLA_MAPPA := 560
## I vuoti: il raggio in parti di quello del tondo dentro i tre filamenti, chiuso e tutto aperto, e l'orlo.
const VUOTO_CHIUSO := 0.45
const VUOTO_APERTO := 0.85
const ORLO_DEL_VUOTO := 6.0
const LATI_DEL_VUOTO := 13
const C_VUOTO_DI_FUORI := Color("#0a1424")
const C_ORLO_DEL_VUOTO := Color("#2f7f88")
## I filamenti, fiumi di grani: quanti, quanto larghi (la base e la parte del flusso), la curva e la misura dei grani.
const GRANI_DEL_FILAMENTO := 400
const GRANI_DI_UN_FILAMENTO_VUOTO := 80.0
const GRANI_PER_IL_FLUSSO := 170.0
const LARGHEZZA_DEL_FILAMENTO := Vector2(16.0, 24.0)
const CURVA_DEL_FILAMENTO := 18.0
const GRANO_DEL_FILAMENTO := Vector2(2.6, 3.4)
const GRANO_IN_PIU_DELLO_SCELTO := 1.4
const C_FILAMENTO_SCELTO := [Color("#ffaa5a"), Color("#ff8f3a"), Color("#ffd3a0")]
const C_FILAMENTO_ACCESO := [Color("#7fd6cf"), ColoriDegliOggetti.GALASSIE_DEI_FILI, Color("#4fa8a6")]
const C_FILAMENTO_SPENTO := [Color("#5a6e96"), Color("#46578a"), Color("#6d80aa")]
const GRANI_VERSO_FUORI := 9
const PASSO_VERSO_FUORI := 14.0
const MOSSA_VERSO_FUORI := 14.0
const GRANO_VERSO_FUORI := 3.0
## I nodi: il raggio delle galassie, quante sono (spento, gruppo, ammasso), la loro misura e i colori.
const RAGGIO_DEL_NODO_SPENTO := 40.0
const RAGGIO_DEL_NODO_ACCESO := 56.0
const RAGGIO_DEL_NODO_AMMASSO := 88.0
const GALASSIE_DI_UN_NODO := [3, 7, 26]
const GALASSIA_SPENTA := 12.0
const GALASSIA_ACCESA := Vector2(16.0, 14.0)
const C_GALASSIA_SPENTA := ColoriDegliOggetti.GALASSIA_SPENTA
const C_GALASSIE := ColoriDegliOggetti.GALASSIE_DELLA_MAPPA
const C_NUCLEO_DELLA_GALASSIA := ColoriDegliOggetti.NUCLEO_DELLA_GALASSIA
const ALONE_DELL_AMMASSO := [84.0, 62.0, 38.0]
const STACCO_DEL_NOME_DEL_NODO := 16.0
const STACCO_DELL_ANELLO_DEL_NODO := 10.0
const SPESSORE_DELL_ANELLO_DEL_NODO_SCELTO := 4.0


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
## I glifi (R-GEN-487): il lato di quelli della barra e di quelli dei bottoni piccoli (l'ingranaggio, il ritorno
## indietro), in punti del gioco.
const LATO_DELL_ICONA_DELLA_BARRA := 40.0
const LATO_DELL_ICONA_DEL_BOTTONE := 50.0

## La fine della run (fine_della_run.gd). Le misure in punti della pagina la schermata le moltiplica per la sua scala.
const MARGINE_DELLA_FINE := 32.0
const MARGINE_SOPRA_LA_TESTA_DELLA_FINE := 40.0
const MARGINE_SOTTO_LA_FINE := 28
const SPAZIO_NELLA_TESTA_DELLA_FINE := 4
const DAL_CENTRO_AL_RESTO := 100.0
const DAL_GUADAGNO_AL_CENTRO := 260.0
const ALTEZZA_DEL_GUADAGNO := 60.0
const ALTEZZA_DEL_RESTO_NELLA_FINE := 56.0
const LATO_DELL_IMMAGINE_NELLA_FINE := 440.0
const SPAZIO_IN_FONDO_ALLA_FINE := 20
const SPAZIO_SOPRA_IL_FONDO_DELLA_FINE := 16.0
const ALTEZZA_MINIMA_DEL_MEZZO_DELLA_FINE := 120.0
const SPAZIO_TRA_I_PEZZI_DELLA_FINE := 24
const SPAZIO_TRA_LE_RIGHE_DELLA_FINE := 12
const SPAZIO_TRA_I_BOTTONI_DELLA_FINE := 12
const ALTEZZA_DEL_BOTTONE_DELLA_FINE := 104
const LARGHEZZA_DEL_BOTTONE_DEL_BANCO_NELLA_FINE := 200.0
const SPAZIO_NELLA_FILA_DELLA_FINE := 8
const SPAZIO_SOTTO_L_IMMAGINE_DELLA_FINE := 6
const MISURA_DELLA_COSA_NELLA_FINE := Vector2(128.0, 116.0)
const SPAZIO_NELL_ACHIEVEMENT_DELLA_FINE := 16
const SPAZIO_NEL_TESTO_DELL_ACHIEVEMENT := 2
const LATO_DELLA_STELLA_DELL_ACHIEVEMENT := 56.0
const SPAZIO_NELLA_STRADA_DELLA_FINE := 8
const SPAZIO_NELLA_BARRA_DELLA_STRADA := 14
const MISURA_DELLA_BARRA_DELLA_STRADA := Vector2(240.0, 20.0)
const LATO_DEL_POSTO_DELLA_STRADA := 32.0
## La pagina del capitolo nuovo, sopra la fine della run.
const MARGINE_DELLA_PAGINA_DEL_CAPITOLO := 40
const MARGINE_SOPRA_IL_CAPITOLO := 160.0
const SPAZIO_TRA_LE_RIGHE_DEL_CAPITOLO := 16
const SPAZIO_TRA_LE_MASSE := 8
const SPAZIO_NELLA_MASSA := 4
const MISURA_DELLA_FRECCIA_DELLE_MASSE := Vector2(80.0, 40.0)
const ALTEZZA_DEL_DISEGNO_DELLE_MASSE := 120.0
## Il foglio "Tutta la run": dove comincia, in parte dell'altezza, e i suoi spazi.
const CIMA_DEL_FOGLIO_DELLA_RUN := 0.42
const MARGINE_DEL_FOGLIO_DELLA_RUN := 32
const MARGINE_SOPRA_IL_FOGLIO_DELLA_RUN := 48
const MARGINE_SOTTO_IL_FOGLIO_DELLA_RUN := 16
const SPAZIO_NEL_FOGLIO_DELLA_RUN := 16
const SPAZIO_TRA_I_BLOCCHI_DEL_FOGLIO := 12

## La barra in basso: il centro del glifo e la riga del nome, e la pietrina di avviso di un bottone.
const CENTRO_DEL_GLIFO_NELLA_BARRA := 30.0
const BASE_DEL_NOME_NELLA_BARRA := 70.0
const LATO_DELLA_PIETRINA_DI_AVVISO := 20.0
const MARGINE_DELLA_PIETRINA_DI_AVVISO := 4.0
const SPORGENZA_DELLA_PIETRINA_SUL_GLIFO := 9.0

## La finestra (finestre.gd): quanta parte dell'altezza dello schermo prende al massimo, testa compresa.
const FINESTRA_ALTA_AL_MASSIMO := 0.72
## La scena della Run: la scritta della nube in fondo, il numero sul cuore della stella, scorte, spinta e il ritorno.
const ALTEZZA_DEL_TESTO_DELL_INNESCO := 100.0
const LARGHEZZA_MASSIMA_DEL_CUORE := 320.0
## Quanto il nome della fine sta dentro il bordo del cuore, che e a facce.
const MARGINE_DEL_NOME_NEL_CUORE := 3.0
## Tra il fondo delle cifre del numero e la cima delle lettere del nome, sul cuore.
const STACCO_TRA_NUMERO_E_NOME := 6.0
## Il bordo del colore del cuore attorno a numero e nome: li fa leggere dove sporgono sugli strati scuri.
const CONTORNO_SUL_CUORE := 4
const SPAZIO_SOTTO_LA_SPINTA := 6.0
const SPAZIO_SOTTO_LE_SCORTE := 4.0
## Attorno alla freccia degli strati: quanto e piu larga della sua scritta, quanto restano dal bordo il Banco e il Disco
## quando lo schermo e stretto, e quanto la scritta resta staccata da loro (vista_stella.gd).
const SPAZIO_AI_LATI_DELL_INVITO := 32.0
const MARGINE_MINIMO_DEI_BOTTONI_DELLA_RUN := 4.0
const STACCO_DELL_INVITO_DAI_BOTTONI := 8.0
const LARGHEZZA_DEL_BOTTONE_INDIETRO := 112.0
const POSTO_DEL_CONTATORE := Vector2(12.0, 12.0)

## Scegli la stella, a tutto schermo (pagina_della_scelta.gd, R-COS-2118 - R-COS-2121): le misure sono quelle del
## disegno scelto, in punti della scala del gioco, contati dal bordo di sopra (sotto il ritaglio della fotocamera) per
## una colonna larga 720, al centro degli schermi piu larghi. La colonna, il titolo, la X e l'attesa del bottone valgono
## per tutte le pagine a tutto schermo (anche il Banco).
const LARGHEZZA_DELLA_PAGINA := 720.0
const POSTO_DEL_TITOLO_DELLA_PAGINA := Vector2(32.0, 80.0)
const POSTO_DELLA_X_DELLA_PAGINA := Rect2(612.0, 60.0, 96.0, 96.0)
const CARATTERE_DELLA_X := 56
## L'asse: la linea, e per ogni fascia il centro del corpo, il suo raggio sull'asse e quello della stella in grande.
## Le grandezze non sono in scala tra loro (R-COS-2117).
const ASSE_DELLA_SCELTA_X := 96.0
const CIMA_DELL_ASSE_DELLA_SCELTA := 180.0
const FONDO_DELL_ASSE_DELLA_SCELTA := 1080.0
const SPESSORE_DELL_ASSE := 6.0
const CORPI_DELLA_SCELTA := {
	Classi.MOLTO_MASSICCIA: {"y": 272.0, "raggio": 80.0, "grande": 204.0},
	Classi.MASSICCIA: {"y": 504.0, "raggio": 66.0, "grande": 180.0},
	Classi.INTERMEDIA: {"y": 704.0, "raggio": 42.0, "grande": 130.0},
	Classi.NANA_ROSSA: {"y": 880.0, "raggio": 24.0, "grande": 86.0},
	Classi.NUBE_TROPPO_PICCOLA: {"y": 1040.0, "raggio": 18.0, "grande": 68.0},
}
## L'anello bianco attorno al corpo scelto, e la massa sotto il corpo.
const DAL_CORPO_ALL_ANELLO := 12.0
const SPESSORE_DELL_ANELLO_DELLA_SCELTA := 6.0
const DAL_CORPO_ALLA_MASSA := 14.0
const CARATTERE_DELLA_MASSA_SULL_ASSE := 24
## La stella scelta in grande, e il compagno accanto a lei.
const CENTRO_DELLA_STELLA_SCELTA := Vector2(488.0, 324.0)
const POSTO_DEL_COMPAGNO_ACCANTO := Rect2(184.0, 404.0, 128.0, 128.0)
## Il dettaglio, a destra dell'asse: dove comincia, quanto e largo, quanto resta dalla fascia in basso.
const POSTO_DEL_TESTO_DELLA_SCELTA := Vector2(216.0, 540.0)
const LARGHEZZA_DEL_TESTO_DELLA_SCELTA := 476.0
const DAL_TESTO_ALLA_FASCIA_DELLA_SCELTA := 8.0
const SPAZIO_NEL_DETTAGLIO_DELLA_SCELTA := 8
const SPAZIO_NELLE_RIGHE_DELLA_SCELTA := 2
const SPAZIO_NELLA_RIGA_DELLA_SCELTA := 16
const FIGURA_DEL_RESTO_NELLA_SCELTA := Vector2(108.0, 108.0)
## La fascia in basso, con il compagno (compagno_nella_scelta.gd) e il bottone.
const LARGHEZZA_NELLA_FASCIA_DELLA_SCELTA := 672.0
const SPAZIO_NEL_COMPAGNO := 6
const MARGINE_SOPRA_NELLA_FASCIA_DELLA_SCELTA := 22
const MARGINE_SOTTO_NELLA_FASCIA_DELLA_SCELTA := 26
const ALTEZZA_DEL_BOTTONE_DELLA_SCELTA := 104.0
## Lo spazio che la frase del compagno tiene sempre, perche la fascia non salti da un compagno all'altro.
const ALTEZZA_DELLA_FRASE_DEL_COMPAGNO := 78.0
## Nessuno e i cinque resti stanno tutti nella fascia (6 x 112 = LARGHEZZA_NELLA_FASCIA_DELLA_SCELTA): nessuno e tagliato.
const CASELLA_DEL_COMPAGNO := Vector2(112.0, 152.0)
## Appena Scegli la stella si apre, il bottone in fondo non ascolta per questo tempo: sta dove erano "Nuova stella" e
## "Scegli la stella", e il secondo tocco di chi ha toccato due volte accenderebbe la stella senza scegliere.
const SECONDI_PRIMA_DEL_BOTTONE_DI_PAGINA := 0.5
const FIGURA_DEL_COMPAGNO := 84.0
const ANELLO_DEL_COMPAGNO := 46.0
const TRATTINO_DI_NESSUNO := Vector2(40.0, 8.0)
## Le stelle a facce (sfera_a_facce.gd): la cornice attorno al raggio, le facce, il tono di ognuna e il giro.
const CORNICE_DELLA_SFERA := 1.06
const RAGGIO_DELLA_SFERA_FINE := 60.0
const VOLTE_DELLA_SFERA_GRANDE := 2
const VOLTE_DELLA_SFERA_PICCOLA := 1
const SEME_DELLA_SFERA := 41
const SCARTO_DELLA_SFERA := 0.035
const TONO_DELLE_FACCE := 0.15
const GRADI_AL_SECONDO_DELLA_SFERA := 7.0
const PASSO_DEL_GIRO_DELLA_SFERA := 1.0 / 15.0
const SECONDI_PER_CAMBIARE_STELLA := 1.2

## Il Banco a tutto schermo (pagina_del_banco.gd, R-COS-2124 - R-COS-2130), nella stessa colonna.
const POSTO_DEL_SOTTOTITOLO_DEL_BANCO := Vector2(32.0, 140.0)
const LARGHEZZA_NEL_BANCO := 656.0
## L'orbita dei due corpi: il centro, i semiassi, la linea. Premendo si stringe fino a DISTANZA_AL_TOCCO, dove i corpi
## si toccano, e i corpi fanno GIRO_DELLA_SPIRALE radianti sempre piu in fretta; lasciando, tornano indietro piu veloci.
const CENTRO_DELL_ORBITA := Vector2(360.0, 400.0)
const ORBITA_DEL_BANCO := Vector2(184.0, 101.0)
const SPESSORE_DELL_ORBITA := 6.0
const C_ORBITA := Color("#33426c")
const CORPO_DEL_BANCO := 176.0
const ANGOLO_DEI_CORPI := -0.35
const DISTANZA_AL_TOCCO := 60.0
const GIRO_DELLA_SPIRALE := 9.0
const VOLTE_IL_RITORNO := 1.7
## Il testo sotto i corpi comincia qui; il bottone sta sopra la fascia, staccato, e in mezzo il testo scorre.
const CIMA_DEL_TESTO_DEL_BANCO := 620.0
const SPAZIO_NEL_TESTO_DEL_BANCO := 10
const STACCO_NEL_BANCO := 20.0
const ALTEZZA_DEL_BOTTONE_DEL_BANCO := 128.0
const MARGINE_NEL_BOTTONE_DEL_BANCO := 14.0
const BARRA_DEL_BANCO := Vector2(656.0, 20.0)
## La fila delle ricette: ogni casella si stringe perche tutte stiano in vista.
const CASELLA_DEL_BANCO := Vector2(164.0, 164.0)
const FIGURA_DEL_BANCO := 96.0
const ANELLO_DEL_BANCO := 62.0
const C_PRONTA_NEL_BANCO := Color("#ffb768")
const SEME_DELLA_FASCIA_DEL_BANCO := 23
## La fascia in fondo alla scheda di una voce, con le voci collegate.
const SEME_DELLA_FASCIA_DELLE_COLLEGATE := 27
## La roccia della barra in basso e dei fogli che salgono: nella Run, di un nodo dell'albero, di "Tutta la run".
const SEME_DELLA_BARRA := 61
const SEME_DEL_FOGLIO_DELLA_RUN := 63
const SEME_DEL_FOGLIO_DEL_NODO := 67
const SEME_DI_TUTTA_LA_RUN := 71
const SEME_DELLE_FINESTRELLE := 53
## La sagoma di una collegata che manca: su quella roccia il colore della sagoma sul buio non si vede, e ne serve uno
## piu chiaro, che si legga anche sulle facce in luce.
const C_SAGOMA_SULLE_COLLEGATE := Color("#54679c")

## Le schermate, le finestre e le schede: gli spazi tra un pezzo e l'altro e i margini.
const SPAZIO_NELLA_SCHERMATA := 14
const SPAZIO_NEL_CORPO_DELLA_SCHERMATA := 12
const SPAZIO_NELLA_FINESTRA := 14
const SPAZIO_NELLA_TESTA_DELLA_FINESTRA := 6
const MARGINE_AI_LATI_DEL_BOTTONE_A_FACCE := 20.0
const SPAZIO_NEL_PROLOGO := 14
const SPAZIO_TRA_LA_BARRA_E_L_AIUTO_DEL_PROLOGO := 14.0
const SPAZIO_NELL_INTESTAZIONE := 2
## Quanto il segno della fascia dell'intestazione sporge sopra e sotto di lei (intestazione_della_run.gd).
const SPORGENZA_DEL_SEGNO_SULLA_FASCIA := 4.0
const SPAZIO_NEI_TESTI_DELLA_TEMPERATURA := 4
const SPAZIO_TRA_LE_SCORTE := 28
const SPAZIO_TRA_LE_FILE_DELLE_SCORTE := 6
const MARGINE_DELLA_SPINTA := 6
const SPAZIO_NEL_CUORE_DEGLI_STRATI := 2
const SPAZIO_NELLA_RIGA_DEGLI_STRATI := 10
const SPAZIO_NELLA_SCHEDA_DEL_FOGLIO := 8
const SPAZIO_NEL_CONTENUTO_DEL_FOGLIO := 10
## Lo spazio tra il bordo spezzato di un foglio di roccia e la prima riga.
const STACCO_SOTTO_IL_BORDO_DELLA_ROCCIA := 8.0
## La barretta a punte con cui un foglio si tira giu.
const ALTEZZA_DELLA_BARRETTA_DELLA_MANIGLIA := 8.0
## Meta della larghezza di una barra di scorrimento: 8 punti in tutto, come quella di Godot.
const MEZZA_BARRA_DI_SCORRIMENTO := 4
const SPAZIO_NELLA_SCHEDA_DEL_GENERATORE := 10
const DISCESA_DEL_SIMBOLO_NELLA_SCHEDA := 2.0
const SPAZIO_NELLA_ZONA := 4
const SPAZIO_NEI_TESTI_DELLA_ZONA := 2
const SPAZIO_TRA_LE_COLONNE_DELL_ELENCO := 10
## La scena di una ricetta, al centro dell'orbita: sta tra la riga sotto il titolo e il testo.
const ALTEZZA_DELL_ESPLOSIONE := 440
## L'albero: la testa, il fondo e la scheda di un nodo.
const SPAZIO_NELLA_TESTA_DELL_ALBERO := 6
const SPAZIO_NELLA_RIGA_DELL_ALBERO := 12
const MARGINE_SOPRA_NELLA_TESTA_DELL_ALBERO := 8
const MARGINE_DEL_FONDO_DELL_ALBERO := 10
const SPAZIO_NEL_CONTENUTO_DELLA_SCHEDA_DEL_NODO := 12
const SPAZIO_NELLA_SCHEDA_DEL_NODO := 10
const SPAZIO_TRA_I_NUMERI_DEL_NODO := 14
const MARGINE_DELLE_TACCHE_DEL_NODO := 4.0
const ALTEZZA_DEI_NODI_AL_BUIO := 34.0
const SPAZIO_NEL_REQUISITO := 10
const LATO_DEL_SEGNO_DEL_REQUISITO := 32.0
## Le pagine dell'orologio delle decadi.
const MARGINE_DELLA_PAGINA_DELL_OROLOGIO := 56
const SPAZIO_NELLA_PAGINA_DELL_OROLOGIO := 22
const SPAZIO_TRA_I_NUMERI_DELL_OROLOGIO := 24
const SPAZIO_TRA_LE_RIGHE_DELL_OROLOGIO := 6
## Il tassello del numero di un elemento (R-COS-816), in proporzione alla grandezza delle lettere del
## testo attorno, cosi va bene nella striscia, nelle tabelle e nelle frasi: le lettere del numero,
## l'altezza del tassello, il margine ai lati del numero, l'angolo arrotondato; lo stacco e lo spazio
## vuoto, in pixel, tra il tassello e le lettere vicine.
const TASSELLO_LETTERE := 0.8
const TASSELLO_ALTEZZA := 1.1
const TASSELLO_MARGINE := 0.22
## Il taglio agli angoli del tassello, in parte della sua altezza, e dove finiscono la faccia in luce e comincia
## quella in ombra, da sinistra in alto a destra in basso (R-COS-1987).
const SMUSSO_DEL_TASSELLO := 0.2
const PARTE_IN_LUCE := 0.3
const PARTE_IN_OMBRA := 0.72
const TASSELLO_STACCO := 3.0
## Nelle scorte il tassello sta a questa distanza dal suo numero (R-COS-2046).
const STACCO_TRA_TASSELLO_E_SCORTA := 8.0
## Le lettere della massa nel tassello di un isotopo, piccole come in "12C".
const TASSELLO_LETTERE_DELLA_MASSA := 0.6


## Il fondo del tassello del numero: una pietra d'avorio con gli angoli tagliati e tre facce, con la luce da sinistra in
## alto (R-COS-1987). "trasparenza" serve alle scritte che salgono, che svaniscono.
static func disegna_tassello(dove: CanvasItem, spazio: Rect2, trasparenza: float = 1.0) -> void:
	var s := minf(SMUSSO_DEL_TASSELLO * spazio.size.y, spazio.size.x / 2.0)
	var a := spazio.position
	var b := spazio.end
	var pietra := PackedVector2Array([
		Vector2(a.x + s, a.y), Vector2(b.x - s, a.y), Vector2(b.x, a.y + s), Vector2(b.x, b.y - s),
		Vector2(b.x - s, b.y), Vector2(a.x + s, b.y), Vector2(a.x, b.y - s), Vector2(a.x, a.y + s)])
	dove.draw_colored_polygon(pietra, Color(C_TASSELLO_DEL_NUMERO, trasparenza))
	# Le due facce ai lati della luce: i tagli sono inclinati, come nel disegno dell'interfaccia (150 gradi).
	var verso := Vector2(0.5, 0.866)
	var lungo := verso.dot(spazio.size)
	for faccia in [[PARTE_IN_LUCE, -1.0, C_LUCE_DEL_TASSELLO], [PARTE_IN_OMBRA, 1.0, C_OMBRA_DEL_TASSELLO]]:
		var limite: float = verso.dot(spazio.get_center()) + (float(faccia[0]) - 0.5) * lungo
		var pezzo := _taglia(pietra, verso * float(faccia[1]), limite * float(faccia[1]))
		if pezzo.size() >= 3:
			dove.draw_colored_polygon(pezzo, Color(faccia[2], trasparenza))


## La parte di un poligono convesso oltre la riga verso.dot(punto) = limite, dalla parte di "verso".
static func _taglia(poligono: PackedVector2Array, verso: Vector2, limite: float) -> PackedVector2Array:
	var fuori := PackedVector2Array()
	for i in poligono.size():
		var p := poligono[i]
		var q := poligono[(i + 1) % poligono.size()]
		var dp := verso.dot(p) - limite
		var dq := verso.dot(q) - limite
		if dp >= 0.0:
			fuori.append(p)
		if (dp > 0.0 and dq < 0.0) or (dp < 0.0 and dq > 0.0):
			fuori.append(p.lerp(q, dp / (dp - dq)))
	return fuori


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


## Disegna l'ingranaggio al centro di un bottone: il glifo a facce (icone.gd, R-GEN-487). Il carattere ⚙
## non c'e nel font di Godot, quindi si disegna con i poligoni, come il resto del gioco.
static func disegna_ingranaggio(bottone: Button) -> void:
	Icone.disegna(bottone, "Ingranaggio", bottone.size / 2.0, LATO_DELL_ICONA_DEL_BOTTONE / 2.0)


static func tema() -> Theme:
	var t := Theme.new()
	t.default_font = carattere_del_testo()
	t.default_font_size = CARATTERE_TESTO
	# Ogni riquadro, di ogni controllo, e di pietra (R-GEN-548): qui sotto restano i colori e le lettere.
	StileDiPietra.nel_tema(t)
	t.set_color("font_color", "Label", C_INCHIOSTRO)
	t.set_color("font_color", "Button", C_INCHIOSTRO)
	t.set_color("font_hover_color", "Button", C_INCHIOSTRO)
	t.set_color("font_pressed_color", "Button", C_INCHIOSTRO)
	t.set_color("font_focus_color", "Button", C_INCHIOSTRO)
	# Lo spento si legge ancora: il grigio pieno, non scurito, sul fondo dei bottoni spenti.
	t.set_color("font_disabled_color", "Button", C_SPENTO)
	# Il bottone d'accento: arancio pieno, per comprare e per il reset.
	t.set_type_variation("BottoneAccento", "Button")
	for colore in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(colore, "BottoneAccento", C_SU_ACCENTO)
	# Il bottone del reset: bordo e scritta arancio sulla pietra blu, perche l'arancio pieno resti di
	# "compra" (R-GEN-350).
	t.set_type_variation("BottoneReset", "Button")
	for colore in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(colore, "BottoneReset", C_ACCENTO)
	# Una scelta di un selettore (x1, x10, Max; la scala): accesa ha il fondo chiaro e la scritta scura,
	# cosi si vede a colpo d'occhio (R-GEN-349).
	t.set_type_variation("BottoneScelta", "Button")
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
	# La Run a due viste, con le misure del suo disegno (R-COS-1964 - R-COS-1975): ogni scritta ha il suo nome, la sua
	# grandezza, il carattere e il colore.
	for variante in [
			["Scorta", CARATTERE_DELLA_SCORTA, carattere_dei_numeri(), C_INCHIOSTRO],
			["ScorteSottoLaStella", CARATTERE_DELLE_SCORTE, carattere_dei_numeri(), C_INCHIOSTRO],
			["NumeroDelCuore", CARATTERE_DEL_CUORE, carattere_dei_numeri(), C_FONDO],
			["TitoloDelloStrato", CARATTERE_TITOLO, carattere_dei_titoli(), C_INCHIOSTRO],
			["TitoloDelCuore", CARATTERE_DEL_TITOLO_DEL_CUORE, carattere_dei_titoli(), C_FONDO],
			["RunDettaglio", CARATTERE_DELLA_RUN, carattere_del_testo(), C_INCHIOSTRO],
			["SopraDelloStrato", CARATTERE_SOPRA_DEL_BOTTONE, carattere_dei_titoli(), C_INCHIOSTRO],
			["CostoDelloStrato", CARATTERE_DEL_COSTO, carattere_dei_numeri(), C_INCHIOSTRO],
			# La pagina della fine della run.
			["Guadagno", CARATTERE_DEL_GUADAGNO, carattere_dei_numeri(), C_GUADAGNO],
			["NomeDelGuadagno", CARATTERE_DEL_NOME_DEL_GUADAGNO, carattere_dei_titoli(), C_NOME_DEL_GUADAGNO],
			["NomeDellaFine", CARATTERE_DEL_NOME_DELLA_FINE, carattere_dei_titoli(), C_INCHIOSTRO],
			["SottoLaFine", CARATTERE_DELLE_RIGHE_DELLA_FINE, carattere_del_testo(), C_SOTTO_LA_FINE],
			["RigaDellaFine", CARATTERE_DELLE_RIGHE_DELLA_FINE, carattere_del_testo(), C_RIGA_DELLA_FINE],
			["ForteDellaFine", CARATTERE_FORTE_DELLA_FINE, carattere_dei_titoli(), C_INCHIOSTRO],
			# Il foglio di un nodo dell'albero: che cosa fa, in grande, e il numero di adesso e di dopo.
			["TitoloDelNodo", CARATTERE_DEL_TITOLO_DEL_NODO, carattere_dei_titoli(), C_INCHIOSTRO],
			["NumeroDelNodo", CARATTERE_DEL_NUMERO_DEL_NODO, carattere_dei_numeri(), C_INCHIOSTRO],
			# In alto nella Tavola: il numero dell'elemento scelto, grande, nel suo tassello, e la riga sotto il nome.
			["NumeroScelto", CARATTERE_DEL_NUMERO_SCELTO, carattere_dei_numeri(), C_INCHIOSTRO],
			["SottoIlNome", CARATTERE_DELLA_RUN, carattere_del_testo(), C_RIGA_DELLA_FINE],
			# Gli album e la scheda di una voce (R-GEN-491): sulla roccia e sul fondo buio.
			["NomeNellaScheda", CARATTERE_DEL_NOME_NELLA_SCHEDA, carattere_dei_titoli(), C_INCHIOSTRO],
			["CheCosaDa", CARATTERE_DELLE_RIGHE_DELLA_FINE, carattere_dei_titoli(), C_CHE_COSA_DA],
			["SopraNellaFascia", CARATTERE_PICCOLO, carattere_dei_titoli(), C_SOTTO_SULLA_ROCCIA],
			["FraseDellaFascia", CARATTERE_DELLA_FRASE, carattere_dei_titoli(), C_INCHIOSTRO],
			["FraseDelSecondo", CARATTERE_DELLA_SECONDA_FRASE, carattere_del_testo(), C_INCHIOSTRO],
			["SullaRoccia", CARATTERE_TESTO, carattere_del_testo(), C_INCHIOSTRO],
			["PiccoloSullaRoccia", CARATTERE_PICCOLO, carattere_del_testo(), C_SOTTO_SULLA_ROCCIA],
			["NumeroDelDato", CARATTERE_DEL_NUMERO_DEL_DATO, carattere_dei_numeri(), C_INCHIOSTRO]]:
		t.set_type_variation(variante[0], "Label")
		t.set_font_size("font_size", variante[0], variante[1])
		t.set_font("font", variante[0], variante[2])
		t.set_color("font_color", variante[0], variante[3])
	t.set_type_variation("Sezione", "Label")
	t.set_font_size("font_size", "Sezione", CARATTERE_PICCOLO)
	t.set_color("font_color", "Sezione", C_SECONDO)
	# I titoli delle sezioni sono in maiuscolo e spaziati (R-GEN-353): la spaziatura la da una variante
	# del font, con due punti in piu dopo ogni lettera.
	var spaziato := FontVariation.new()
	spaziato.base_font = carattere_dei_titoli()
	spaziato.spacing_glyph = 2
	t.set_font("font", "Sezione", spaziato)
	# Il campo del codice della partita (A-GEN-095): un incavo nella roccia, con il testo piccolo, perche il codice
	# e lungo e non si legge, si copia.
	t.set_font_size("font_size", "TextEdit", CARATTERE_PICCOLO)
	t.set_color("font_color", "TextEdit", C_INCHIOSTRO)
	t.set_color("font_readonly_color", "TextEdit", C_INCHIOSTRO)
	t.set_color("font_placeholder_color", "TextEdit", C_SPENTO)
	return t


## Cio che cambia sul foglio di roccia delle finestre: il titolo e chiaro, e le righe piccole e i titoli delle sezioni
## hanno il colore che si legge sulla roccia. Si mette sul foglio, sopra il tema di sempre, che da tutto il resto.
static func tema_del_foglio() -> Theme:
	var t := Theme.new()
	t.set_color("font_color", "Titolo", C_INCHIOSTRO)
	for variante in ["TestoPiccolo", "Sezione"]:
		t.set_color("font_color", variante, C_SOTTO_SULLA_ROCCIA)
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


## Lo stesso testo al centro, che non prende il tocco: in una lista il dito che parte da lui la scorre.
static func testo_centrato(scritta: String, variante: String = "") -> TestoConTasselli:
	var t := testo(scritta, variante)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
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


## Il bottone a destra di una riga, con due righe (R-GEN-352): sopra in grande, sotto in piccolo. Le due righe si
## cambiano con scrivi_nel_bottone.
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
	b.set_meta("sopra", colonna.get_child(0))
	b.set_meta("sotto", colonna.get_child(1))
	return b


# ---------- cambiare solo cio che e cambiato ----------
# Le schermate si riscrivono quattro volte al secondo (R-GEN-320). Un testo, un "visible" o un "modulate" rimessi
# uguali Godot li ignora; un colore del tema e un queue_redraw no, e passano di qui.

## Il colore di un controllo si rimette solo se e un altro: rimesso uguale, Godot rifa il tema del controllo, che si
## ridisegna, e un testo con i tasselli si ricompone.
static func colore(c: Control, nome: StringName, valore: Color) -> void:
	if not c.has_theme_color_override(nome) or c.get_theme_color(nome) != valore:
		c.add_theme_color_override(nome, valore)


## Un disegno fatto a mano si rifa solo se cio che disegna e cambiato. "stato" sono i valori che il suo _draw legge:
## tutti, o resta vecchio. La misura, il tema e il ritorno da nascosto li guarda gia Godot.
static func ridisegna_se_cambia(c: CanvasItem, stato: Array) -> void:
	if c.has_meta("disegnato") and c.get_meta("disegnato") == stato:
		return
	c.set_meta("disegnato", stato)
	c.queue_redraw()


## Scrive le due righe del bottone. "quota", da 0 a 1, riempie il mezzo di un bottone a facce (R-COS-1970). Il colore
## delle scritte segue lo stato del bottone: scuro sull'arancio pieno, grigio sullo spento. "scritte", se c'e, e il
## colore di tutte e due le righe al posto di quello: si dice qui, e non dopo, per non cambiarlo due volte a ogni giro.
static func scrivi_nel_bottone(b: Button, sopra: String, sotto: String, quota: float = -1.0,
		colore_sotto: Color = Color(0, 0, 0, 0), scritte: Color = Color(0, 0, 0, 0)) -> void:
	var t_sopra: TestoConTasselli = b.get_meta("sopra")
	var t_sotto: TestoConTasselli = b.get_meta("sotto")
	t_sopra.text = sopra
	t_sotto.text = sotto
	t_sotto.visible = sotto != ""
	var a_facce := b.has_meta("veste")
	var delle_scritte := C_INCHIOSTRO
	if a_facce:
		# Spento, il bottone a facce e scuro e la scritta resta chiara; la quota riempie il suo mezzo (R-COS-1970).
		if not b.disabled:
			delle_scritte = BottoneAFacce.colore_della_scritta(b.get_meta("veste"))
		var coperta := clampf(quota, 0.0, 1.0)
		b.set_meta("coperta", coperta)
		ridisegna_se_cambia(b, [coperta, b.disabled, b.get_meta("veste")])
	elif b.disabled:
		delle_scritte = C_SPENTO
	elif b.theme_type_variation == "BottoneAccento":
		delle_scritte = C_SU_ACCENTO
	if scritte.a != 0.0:
		delle_scritte = scritte
		colore_sotto = Color(0, 0, 0, 0)
	colore(t_sopra, "font_color", delle_scritte)
	colore(t_sotto, "font_color", delle_scritte if colore_sotto.a == 0.0 else colore_sotto)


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


## La spunta: due tratti spessi, verdi.
static func disegna_spunta(dove: CanvasItem, centro: Vector2, lato: float) -> void:
	var punti := PackedVector2Array([centro + Vector2(-lato, 0.0), centro + Vector2(-lato * 0.35, lato * 0.65),
		centro + Vector2(lato, -lato * 0.8)])
	dove.draw_polyline(punti, C_SECONDO, 5.0)


## Una barra a punte, da 0 a 1, come quelle della Tavola: nella scheda di una voce e nelle bande degli album. Sta al
## centro dello spazio che ha, o a sinistra; con "con_la_run" maggiore di "quota" una parte piu chiara dice cio che la run
## ha gia prodotto (R-COS-846).
static func barra_a_punte(quota: float, misura: Vector2, piena: Color, fondo: Color, al_centro := true,
		con_la_run: float = -1.0) -> Control:
	var c := Control.new()
	c.set_meta("quota", quota)
	c.set_meta("con_la_run", con_la_run)
	c.custom_minimum_size = Vector2(0, misura.y)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var larga := Vector2(minf(c.size.x, misura.x), misura.y)
		var posto := Rect2((c.size.x - larga.x) / 2.0 if al_centro else 0.0, 0.0, larga.x, larga.y)
		# La parte della run in corso sta sotto quella gia nel totale.
		disegna_una_barra(c, posto, c.get_meta("con_la_run"), C_DELLA_RUN_NELLA_BARRA, fondo)
		disegna_una_barra(c, posto, c.get_meta("quota"), piena))
	return c


## Il disegno di una barra a punte in un posto: il fondo, se ne ha uno, e la parte piena, da 0 a 1. Lo usano tutte le
## barre che dicono una quantita con il loro colore.
static func disegna_una_barra(c: CanvasItem, posto: Rect2, quota: float, piena: Color,
		fondo: Color = Color(0, 0, 0, 0)) -> void:
	if fondo.a > 0.0:
		c.draw_colored_polygon(PackedVector2Array(StradaDellaTavola.esagono(posto.position, posto.size)), fondo)
	if quota <= 0.0:
		return
	var lungo := posto.size.y + (posto.size.x - posto.size.y) * minf(quota, 1.0)
	c.draw_colored_polygon(PackedVector2Array(StradaDellaTavola.esagono(posto.position, Vector2(lungo, posto.size.y))),
		piena)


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


## Lo stesso in una riga: uno spazio largo "larghezza".
static func spazio_di_lato(larghezza: float) -> Control:
	var c := spazio(0.0)
	c.custom_minimum_size.x = larghezza
	return c


## La punta a destra di una riga che si tocca: verso destra, o in giu se cio che apre e aperto.
static func disegna_la_punta(riga: Control, in_giu: bool = false) -> void:
	var lato := PUNTA_DELLA_RIGA
	var q := Vector2(riga.size.x - lato, riga.size.y / 2.0)
	var punti := [Vector2(-lato / 2.0, -lato), Vector2(lato / 2.0, 0), Vector2(-lato / 2.0, lato)]
	if in_giu:
		punti = [Vector2(-lato, -lato / 2.0), Vector2(0, lato / 2.0), Vector2(lato, -lato / 2.0)]
	riga.draw_colored_polygon(PackedVector2Array(punti.map(func(p): return q + p)), C_SOTTO_SULLA_ROCCIA)


## Il bottone per tornare indietro, in testa a una scheda o a un album (R-GEN-491): la freccia a
## facce (icone.gd, R-GEN-487), alto e largo quanto vuole il dito (R-GEN-351).
static func bottone_indietro() -> Button:
	var b := bottone("")
	b.custom_minimum_size = Vector2(MISURA_DEL_TOCCO, MISURA_DEL_TOCCO)
	b.draw.connect(func(): Icone.disegna(b, "Indietro", b.size / 2.0, LATO_DELL_ICONA_DEL_BOTTONE / 2.0))
	return b


## Un numero con un decimale e la virgola italiana: 16,0.
static func decimale(x: float) -> String:
	return ("%.1f" % x).replace(".", ",")


## Una massa in masse solari, con la virgola italiana: "26,8", ma "2" se e tonda e "0,08" se e piccola (R-COS-1908,
## R-COS-1912). Sotto 1 servono due cifre, e oltre un decimale.
static func massa_solare(x: float) -> String:
	if x < 1.0:
		return ("%.3f" % x).rstrip("0").replace(".", ",") if x < 0.1 else ("%.2f" % x).rstrip("0").replace(".", ",")
	var t := "%.1f" % x
	if t.ends_with(".0"):
		return t.substr(0, t.length() - 2)
	return t.replace(".", ",")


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
