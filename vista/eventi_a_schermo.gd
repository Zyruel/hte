class_name EventiASchermo
extends Control
## Gli eventi a schermo nella scena della stella: il Grumo di gas in caduta, Berillio-8, il Raggio
## cosmico, il Brillamento di nana rossa e, dal capitolo 3, il Lampo gamma e onda gravitazionale; dal capitolo 4 la
## Galassia nana in arrivo, lontano nello sfondo (R-COS-1320); dal capitolo 5 la Collisione nel disco di detriti, sul disco;
## dal capitolo 6, dopo la run del Sole, lo Sciame di meteore, nel cielo dello sfondo; dal capitolo 7, con un nodo ammasso
## sulla mappa, lo Scontro tra ammassi, lontano nel cielo sopra la stella.
## Ognuno si muove come cio che rappresenta (R-COS-741): il Grumo entra dal bordo e cade verso
## la stella, Berillio-8 compare un istante nel nucleo, il Raggio attraversa la scena dritto e veloce.
## E vista: quando e dove compare un evento lo dice la logica (logica/eventi.gd), qui si disegna e si
## ascolta il dito. Il tocco chiama Partita.tocca_evento, che da la ricompensa.
##
## Sta nella Run sotto i pannelli: l'elenco degli elementi aperto lo copre, e l'evento resta nascosto
## (R-COS-733). Si ridisegna solo mentre c'e qualcosa che si muove (R-GEN-320).
##
## Con la stella in 3D ogni evento ha due posti, uno per vista (R-COS-1980, R-COS-1981): nella vista stella attorno
## alla stella vista da lontano, nella vista strati nel cielo sopra l'Accrescimento, e Berillio-8 nel cuore in fondo.
## Mentre la camera si muove l'evento sta tra i due, segue la camera e resta toccabile. Senza la stella in 3D (la nube
## dell'innesco, il Sole prima dell'accensione) c'e un posto solo, attorno al centro e al raggio di adesso.

## Quanto e largo, in pixel attorno all'evento, il punto che il dito deve toccare: piu grande del
## disegno, perche un dito e piu grosso di un puntatore e l'evento si muove. Numeri del prototipo.
## Lo schermo del gioco e largo 720 pixel: su un telefono 100 pixel sono circa un centimetro.
const BERSAGLIO := {"Grumo di gas in caduta": 95.0, "Berillio-8": 100.0, "Raggio cosmico": 105.0,
	"Brillamento di nana rossa": 100.0, "Lampo gamma e onda gravitazionale": 105.0, "Galassia nana in arrivo": 100.0,
	"Collisione nel disco di detriti": 100.0, "Sciame di meteore": 120.0, "Scontro tra ammassi": 110.0}
## Le scritte che dicono che cosa ha dato un evento salgono per questi secondi, poi spariscono.
const DURATA_DELLA_SCRITTA := 1.4
## La grandezza delle lettere delle scritte, il Testo (R-GEN-345), e la loro larghezza: oltre, vanno a capo.
const DIMENSIONE_DELLA_SCRITTA := Stile.CARATTERE_TESTO
const LARGHEZZA_DELLA_SCRITTA := 360.0
## Lo spazio tra una scritta e i bordi della scena, che la scritta non passa mai (A-COS-161).
const MARGINE_DELLA_SCRITTA := 8.0

const C_GAS := ColoriDegliOggetti.GAS_DEL_GRUMO
const C_NUCLEO := ColoriDegliOggetti.NUCLEO_NELL_EVENTO
const C_LAMPO := ColoriDegliOggetti.LAMPO_DELL_EVENTO
const C_RAGGIO := ColoriDegliOggetti.RAGGIO_DELL_EVENTO
## Il Brillamento di nana rossa: la piccola stella, che all'occhio e arancione (circa 3000 K, come Proxima: il
## colore della sua immagine nell'album), e il lampo bianco azzurro del brillamento, a 9000-14.000 K, del colore di
## una stella di quella temperatura (Harre e Heller 2021, tabella 5, portati in sRGB; i fatti sono in
## docs/cosmo/02-fatti-capitolo-2.md, F-COS-1831, F-COS-908, F-COS-1830). Il lampo sale in fretta e scende
## piano, come la sua curva di luce.
const C_NANA_ROSSA := ColoriDegliOggetti.NANA_ROSSA
const C_BRILLAMENTO := ColoriDegliOggetti.BRILLAMENTO_DI_NANA_ROSSA
## Il Lampo gamma e onda gravitazionale (R-COS-340), dal capitolo 3. Dalle fonti (docs/cosmo/02-fatti-capitolo-3.md,
## verifica del 2026-11-25, sessione C): prima arriva l'onda gravitazionale, il "chirp", che sale in frequenza e in
## ampiezza mentre le due stelle di neutroni si stringono, e allunga lo spazio in una direzione mentre lo comprime in
## quella perpendicolare; poi, 1,7 secondi dopo la fusione, il lampo gamma breve: un impulso duro di mezzo secondo e
## una coda piu debole, da due getti stretti, di pochi gradi. Licenze: le onde gravitazionali e i raggi gamma non si
## vedono, e il gioco li disegna: anelli che si allargano, schiacciati a turno in un verso e nell'altro, sempre piu
## fitti, e un lampo bianco viola con i due getti; i colori sono del gioco. La regola del disegno e R-COS-955.
const C_ONDA := ColoriDegliOggetti.ONDA_GRAVITAZIONALE
const C_GAMMA := ColoriDegliOggetti.LAMPO_GAMMA
## La parte della comparsa che e onda gravitazionale: poi arriva il lampo.
const QUOTA_DEL_CHIRP := 0.35
## La Galassia nana in arrivo (R-COS-1320), come la nana del Sagittario vista da qui (docs/cosmo/02-fatti-album.md,
## verifica del 2026-11-27): dietro il centro della Galassia, circa 14 gradi sotto la fascia
## (F-COS-1369), allungata quasi perpendicolare alla fascia (F-COS-1370), con le stelle strappate in due code lungo un
## grande arco molto inclinato sulla fascia, circa 75 gradi (F-COS-1371, F-COS-1372). Il Centro e la fascia sono quelli
## dello sfondo (sfondo_galassia.gd), che sta nello stesso rettangolo. Licenza: dalla Terra non si vede (F-COS-1373),
## e il gioco la accende piu chiara dello sfondo perche si tocchi; il suo moto lungo l'orbita e stretto in pochi secondi.
const C_NANA_GIALLA := ColoriDegliOggetti.STELLE_VECCHIE
const C_NANA_CHIARA := ColoriDegliOggetti.STELLE_DELLA_NANA_IN_ARRIVO
## L'orbita: un'ellisse grande attorno al Centro, ruotata di circa 75 gradi rispetto alla fascia; i semiassi sono
## frazioni della larghezza della scena. Il punto dove compare la nana, poco sotto la fascia, e quanto scivola.
const INCLINAZIONE_DELL_ORBITA := 1.31
const ORBITA_LUNGA := 0.62
const ORBITA_CORTA := 0.16
const DOVE_COMPARE := 1.62
const QUANTO_SCIVOLA := 0.12
## La Collisione nel disco di detriti (R-COS-342), dal capitolo 5, come le due nubi di polvere viste attorno a Fomalhaut
## (docs/cosmo/02-fatti-capitolo-5.md, da F-COS-1472 a F-COS-1476): compare dal niente un punto di luce, vicino al bordo
## interno della fascia esterna del disco; e polvere che diffonde la luce della stella, appena piu azzurra di lei; la
## nube si allarga, si affievolisce e se ne va verso l'esterno, spinta dalla luce della stella. Scelta di design "A: dai
## dati", motivo "Fedele ai dati" (R-COS-1344). Licenza: la nube vera si allarga e si spegne in circa dieci anni; il
## gioco stringe tutto nel tempo a schermo e la disegna chiara perche si veda e si tocchi.
const C_POLVERE_ILLUMINATA := ColoriDegliOggetti.POLVERE_ILLUMINATA
## Dove compare sul disco: tra queste parti del raggio del disco (DiscoNellaScena.punto), oltre la linea della neve, e
## quanto scivola verso l'esterno mentre e a schermo.
const DOVE_COLLIDE := [0.6, 0.75]
const QUANTO_SI_ALLONTANA := 0.15
## Lo Sciame di meteore (R-COS-343), dal capitolo 6, come si vede uno sciame vero (docs/cosmo/02-fatti-capitolo-6.md): le
## meteore sembrano venire tutte da un punto del cielo, il radiante, perche i granelli viaggiano su strade quasi parallele.
## Lo sfondo e il nostro cielo, come per la Galassia nana in arrivo: le scie partono una dopo l'altra, brevi e veloci, da
## un punto che non si vede, sopra la stella e di lato, e vanno verso l'esterno, lontano dalla stella, cosi non le passano
## mai davanti. Scelta di design "A: dal radiante", motivo "Fedele ai dati". Licenza: uno sciame forte da da 50 a 100
## meteore all'ora, non sei in un secondo, e le stelle cadenti stanno nel cielo della Terra, non attorno alla stella.
const C_METEORA := ColoriDegliOggetti.METEORA
## Quante scie, quando parte ognuna (in parti del tempo a schermo) e quanto dura: tutte partono nella prima meta.
const SCIE_DELLO_SCIAME := 6
const PARTENZE_DELLE_SCIE := [0.0, 0.3, 0.12, 0.42, 0.2, 0.52]
const VITA_DI_UNA_SCIA := 0.45
## Il ventaglio delle scie attorno alla direzione di mezzo (_verso_fuori), in radianti, e quanto sono lunghe, in
## pixel. Una scia che incontra la stella le passa dietro: sta nel cielo dello sfondo.
const VENTAGLIO := 0.9
const SCIA_LUNGA := [130.0, 200.0]
## Quanto scende il mezzo del ventaglio sotto l'orizzontale, in radianti: le scie corrono lungo il fianco della stella.
const INCLINAZIONE_DELLO_SCIAME := 0.5
## Lo Scontro tra ammassi (R-COS-344), dal capitolo 7, come l'ammasso in collisione 1E0657-558 (F-COS-196, in
## docs/cosmo/02-fatti-capitolo-7-e-finale.md): due ammassi si attraversano; le galassie, e con loro la massa che si
## misura dalle lenti, vanno avanti, e il gas caldo, frenato dalla pressione, resta indietro in mezzo, con un fronte
## d'urto davanti all'ammasso piccolo. I colori sono quelli delle immagini composte: la massa in blu scuro, il gas dei raggi
## X in rosa, le galassie gialle. Licenza: la materia oscura e il gas a raggi X non si vedono a occhio; uno scontro dura
## centinaia di milioni di anni, qui un istante. Proposta di Claude, dai dati.
const C_MASSA_DELLE_LENTI := ColoriDegliOggetti.MATERIA_OSCURA
const C_GAS_CALDO := ColoriDegliOggetti.GAS_DELL_AMMASSO
const C_GALASSIE_DELL_AMMASSO := ColoriDegliOggetti.GALASSIE_DELL_AMMASSO
## Il momento della comparsa in cui i due ammassi si attraversano: prima si avvicinano, dopo si allontanano.
const ATTRAVERSAMENTO := 0.4
## Quanto e lontano ogni ammasso dal punto d'incontro all'inizio e alla fine, in pixel, e quanto e largo l'alone: il
## grande e due volte il piccolo, come nell'ammasso vero.
const CORSA_DELLO_SCONTRO := 55.0
const ALONE_GRANDE := 38.0
const ALONE_PICCOLO := 22.0
## Le galassie di ogni ammasso: quante, sparse dentro l'alone.
const GALASSIE_DEL_GRANDE := 9
const GALASSIE_DEL_PICCOLO := 5

var partita: Partita
## Il centro della stella e il suo raggio, in pixel dentro la scena: li misura principale.gd dalla
## camera della stella (Stella.centro_e_raggio_a_schermo).
var centro := Vector2.ZERO
var raggio := 100.0
## Vero con la stella in 3D: allora valgono i dati delle due viste, che scrive la Run (run_a_due_viste.gd), tutti in
## pixel dentro la scena: la stella vista da lontano (centro, raggio, cima del cuore), quanto la camera e entrata (da 0 a
## 1), il cielo della vista strati, e il posto nel cuore in fondo.
var stella_in_3d := false
var centro_da_lontano := Vector2.ZERO
var raggio_da_lontano := 100.0
var cima_da_lontano := Vector2.ZERO
var quanto_dentro := 0.0
var cielo_degli_strati := Rect2()
var cuore_in_fondo := Vector2.ZERO
## Dove sta adesso ogni evento a schermo, per il tocco e per le scritte.
var _posizioni: Dictionary = {}
## Le scritte che salgono: {testo, posizione, eta}.
var _scritte: Array = []
## Vero se al fotogramma prima c'era qualcosa da disegnare.
var _c_era_qualcosa := false


func _init(la_partita: Partita) -> void:
	partita = la_partita


func _ready() -> void:
	# STOP: il Control riceve il tocco. Ma solo dove c'e un evento (_has_point): altrove il tocco passa
	# a cio che sta sotto, cioe alla nube da comprimere durante l'innesco.
	mouse_filter = Control.MOUSE_FILTER_STOP
	partita.evento_preso.connect(_mostra_esito)
	partita.stella_accesa.connect(_mostra_scorta_del_litio)


## Ogni fotogramma: si ridisegna solo se un evento e a schermo o una scritta sta salendo.
func _process(delta: float) -> void:
	for s in _scritte:
		s["eta"] += delta
	_scritte = _scritte.filter(func(s): return s["eta"] < DURATA_DELLA_SCRITTA)
	var qualcosa := not _scritte.is_empty()
	_posizioni.clear()
	for nome in Eventi.NOMI:
		if partita.eventi.visibile(nome):
			_posizioni[nome] = _posizione(nome)
			qualcosa = true
	# Ancora un disegno quando l'ultimo evento sparisce, per cancellarlo.
	if qualcosa or _c_era_qualcosa:
		queue_redraw()
	_c_era_qualcosa = qualcosa


# ---------- dove sta un evento ----------

## Il centro e il raggio della stella attorno a cui si misurano gli eventi: con la stella in 3D quelli della vista
## stella, anche quando la camera e altrove.
func _centro_della_stella() -> Vector2:
	return centro_da_lontano if stella_in_3d else centro


func _raggio_della_stella() -> float:
	return raggio_da_lontano if stella_in_3d else raggio


## Quanto la camera e entrata negli strati, da 0 a 1; 0 senza la stella in 3D.
func _dentro() -> float:
	return quanto_dentro if stella_in_3d else 0.0


## Il centro "di adesso" del disegno: quello della stella, e negli strati il mezzo del fondo del cielo, sotto l'evento.
func _centro_del_disegno() -> Vector2:
	return _centro_della_stella().lerp(Vector2(size.x / 2.0, cielo_degli_strati.end.y), _dentro())


## La posizione di un evento a schermo, dal suo avanzamento "t" (0 quando compare, 1 quando finisce; senza, quello di
## adesso) e dalla sua variante, il numero a caso fisso per la comparsa: tra il posto della vista stella e quello della
## vista strati, quanto la camera e entrata.
func _posizione(nome: String, t: float = -1.0) -> Vector2:
	if t < 0.0:
		t = partita.eventi.avanzamento(nome)
	var v := partita.eventi.variante(nome)
	var alla_stella := _posizione_alla_stella(nome, t, v)
	if _dentro() <= 0.0:
		return alla_stella
	return alla_stella.lerp(_posizione_nel_cielo(nome, t, v), _dentro())


## Il posto nella vista strati: nel cielo, a sinistra o a destra secondo la variante, lontano dalla freccia che sta in
## mezzo sopra l'Accrescimento. Il Grumo entra dal lato e cade verso gli strati, il Raggio attraversa il cielo,
## Berillio-8 sta nel cuore in fondo (R-COS-741).
func _posizione_nel_cielo(nome: String, t: float, v: float) -> Vector2:
	var cielo := cielo_degli_strati
	var lato := -1.0 if v < 0.5 else 1.0
	match nome:
		"Berillio-8":
			return cuore_in_fondo
		"Grumo di gas in caduta":
			var partenza := Vector2(size.x * 0.5 + lato * (size.x * 0.5 + 30.0), cielo.position.y + cielo.size.y * 0.3)
			var arrivo := Vector2(size.x * (0.5 + lato * 0.24), cielo.end.y - 60.0)
			var caduta := t * t
			return partenza.lerp(arrivo, caduta) + Vector2(0.0, -sin(PI * caduta) * cielo.size.y * 0.12)
		"Raggio cosmico":
			var y := cielo.position.y + cielo.size.y * lerpf(0.3, 0.55, v)
			var da := -40.0 if v <= 0.5 else size.x + 40.0
			return Vector2(lerpf(da, size.x - da, t), y)
	return Vector2(size.x * (0.5 + lato * lerpf(0.23, 0.36, fmod(v * 7.0, 1.0))),
		cielo.position.y + cielo.size.y * lerpf(0.35, 0.55, fmod(v * 3.0, 1.0)))


## Il posto attorno alla stella: quello della vista stella, o il solo senza la stella in 3D.
func _posizione_alla_stella(nome: String, t: float, v: float) -> Vector2:
	var c := _centro_della_stella()
	var r := _raggio_della_stella()
	match nome:
		"Grumo di gas in caduta":
			# Entra dal bordo, sopra la stella o di lato, e cade: accelera come un corpo che cade.
			var angolo := lerpf(deg_to_rad(-170.0), deg_to_rad(-10.0), v)
			var direzione := Vector2.from_angle(angolo)
			var partenza := c + direzione * _distanza_dal_bordo(direzione)
			var arrivo := c + direzione * r * 0.95
			var caduta := t * t
			# Un po' di curva, come il gas che gira attorno alla stella mentre cade.
			var di_lato := direzione.orthogonal() * sin(PI * caduta) * r * 0.35
			return partenza.lerp(arrivo, caduta) + di_lato
		"Berillio-8":
			# Nella stella in 3D il cuore si vede dalla cima della cupola.
			return cima_da_lontano if stella_in_3d else c
		"Brillamento di nana rossa":
			# Una piccola stella lontana, di lato e un po' sopra la stella che si gioca: non e lei. Si misura dal
			# centro e dal raggio della stella, come gli altri eventi, cosi resta nella scena e non sotto i pannelli.
			var lato := -1.0 if v < 0.5 else 1.0
			# Dal capitolo 3 il compagno sta a destra della stella: il Brillamento va a sinistra (R-COS-932).
			if partita.quota_del_compagno() > 0.0:
				lato = -1.0
			var x := clampf(c.x + lato * r * lerpf(1.3, 1.6, fmod(v * 7.0, 1.0)), 40.0, size.x - 40.0)
			return Vector2(x, c.y - r * lerpf(0.3, 0.8, fmod(v * 3.0, 1.0)))
		"Lampo gamma e onda gravitazionale":
			return _posizione_del_lampo(v)
		"Galassia nana in arrivo":
			return _punto_dell_orbita(_dove_e_la_nana(t, v))
		"Collisione nel disco di detriti":
			return _posizione_della_collisione(t, v)
		"Scontro tra ammassi":
			return _incontro_dello_scontro(v)
		"Sciame di meteore":
			# Il punto da toccare: il mezzo del ventaglio, poco oltre il radiante.
			return _radiante(v) + _verso_fuori(v) * 80.0
		"Raggio cosmico":
			# Attraversa la scena in linea retta, da un lato all'altro, passando vicino alla stella.
			var ingresso := Vector2(-40.0, lerpf(0.1, 0.9, v) * size.y)
			var mira := c + Vector2(0.0, (v - 0.5) * r * 0.6)
			var uscita := ingresso + (mira - ingresso) * 2.0
			if v > 0.5:
				# Meta dei raggi arriva da destra.
				ingresso.x = size.x + 40.0
				uscita = ingresso + (mira - ingresso) * 2.0
			return ingresso.lerp(uscita, t)
	return c


## Il Lampo: una fusione lontana, sopra la stella, di lato; misurata dal centro e dal raggio della stella, dentro la
## scena e lontano dai bottoni negli angoli in alto.
func _posizione_del_lampo(v: float) -> Vector2:
	# Sotto la fila dei bottoni Banco e Reset, che stanno negli angoli in alto: anche sopra la stella, se serve.
	var c := _centro_della_stella()
	var r := _raggio_della_stella()
	var x := clampf(c.x + lerpf(-0.7, 0.7, v) * r, 180.0, size.x - 180.0)
	var y := maxf(c.y - r * lerpf(0.95, 1.2, fmod(v * 5.0, 1.0)), 160.0)
	return Vector2(x, y)


## L'angolo sull'orbita della Galassia nana: compare poco sotto la fascia, con un po' di variante, e scivola. La
## galassia nana sta lontano, dietro la stella: se la stella copre il punto, compare nel primo punto dell'orbita
## libero, dentro la scena.
func _dove_e_la_nana(t: float, v: float) -> float:
	var q0 := DOVE_COMPARE + (v - 0.5) * 0.2
	for k in 60:
		for verso in [1.0, -1.0]:
			var q: float = q0 + verso * k * 0.05
			var p := _punto_dell_orbita(q)
			if p.distance_to(_centro_della_stella()) > _raggio_della_stella() * 1.3 and Rect2(Vector2(40.0, 40.0), size - Vector2(80.0, 80.0)).has_point(p):
				return q + QUANTO_SCIVOLA * t
	return q0 + QUANTO_SCIVOLA * t


## Un punto dell'orbita della Galassia nana, dall'angolo: attorno al Centro dello sfondo.
func _punto_dell_orbita(q: float) -> Vector2:
	var centro_della_galassia := Vector2(size.x * SfondoGalassia.CENTRO_X, size.y * SfondoGalassia.CENTRO_Y)
	var giro := SfondoGalassia.PENDENZA + INCLINAZIONE_DELL_ORBITA
	return centro_della_galassia + Vector2(cos(q) * size.x * ORBITA_LUNGA, sin(q) * size.x * ORBITA_CORTA).rotated(giro)


## La Collisione nel disco di detriti: nella meta vicina del disco, di lato rispetto alla stella, oltre la linea della
## neve; scivola verso l'esterno lungo il suo raggio. Con un compagno al posto, che sta a destra, va a sinistra.
func _posizione_della_collisione(t: float, v: float) -> Vector2:
	return DiscoNellaScena.punto(_centro_della_stella(), _raggio_della_stella(), size.x, lerpf(DOVE_COLLIDE[0], DOVE_COLLIDE[1], fmod(v * 7.0, 1.0))
		+ QUANTO_SI_ALLONTANA * t, _angolo_della_collisione(v))


func _angolo_della_collisione(v: float) -> float:
	var angolo := lerpf(0.35, 0.75, fmod(v * 3.0, 1.0))
	var a_sinistra := v < 0.5 or partita.quota_del_compagno() > 0.0
	return PI - angolo if a_sinistra else angolo


## Il radiante dello Sciame di meteore: di lato, verso il bordo della scena, all'altezza della parte alta della stella e
## sotto la fila dei bottoni negli angoli in alto. Con un compagno al posto, che sta a destra, va a sinistra.
func _lato_dello_sciame(v: float) -> float:
	return -1.0 if v < 0.5 or partita.quota_del_compagno() > 0.0 else 1.0


func _radiante(v: float) -> Vector2:
	var lato := _lato_dello_sciame(v)
	var x := size.x * 0.5 + lato * size.x * lerpf(0.3, 0.36, fmod(v * 7.0, 1.0))
	var c := _centro_della_stella()
	var y := clampf(c.y - _raggio_della_stella() * lerpf(0.6, 0.9, fmod(v * 3.0, 1.0)), 170.0, maxf(170.0, c.y))
	return Vector2(x, y)


## La direzione in mezzo al ventaglio delle scie: verso il bordo della scena e un po' in giu, lungo il fianco della stella.
func _verso_fuori(v: float) -> Vector2:
	return Vector2(_lato_dello_sciame(v) * cos(INCLINAZIONE_DELLO_SCIAME), sin(INCLINAZIONE_DELLO_SCIAME))


## Il punto d'incontro dello Scontro tra ammassi: lontano nel cielo, di lato alla parte alta della stella, dove la stella
## non lo copre, sotto la fila dei bottoni in alto e lontano dai bordi; il lato cambia con la variante, e con un compagno
## al posto, che sta a destra, va a sinistra.
func _incontro_dello_scontro(v: float) -> Vector2:
	var lato := -1.0 if v < 0.5 or partita.quota_del_compagno() > 0.0 else 1.0
	var c := _centro_della_stella()
	var r := _raggio_della_stella()
	var x := clampf(c.x + lato * r * lerpf(1.3, 1.45, fmod(v * 7.0, 1.0)), 85.0, size.x - 85.0)
	var y := maxf(c.y - r * lerpf(0.7, 0.9, fmod(v * 3.0, 1.0)), 170.0)
	return Vector2(x, y)


## La direzione in cui corrono i due ammassi: quasi orizzontale, un po' inclinata con la variante.
func _verso_dello_scontro(v: float) -> Vector2:
	return Vector2.from_angle(lerpf(-0.35, 0.35, fmod(v * 11.0, 1.0)))


## Quanto c'e dal centro della stella al bordo della scena, in quella direzione, piu un margine: il
## Grumo entra da fuori.
func _distanza_dal_bordo(direzione: Vector2) -> float:
	var c := _centro_della_stella()
	var distanze := []
	if direzione.x > 0.001:
		distanze.append((size.x - c.x) / direzione.x)
	if direzione.x < -0.001:
		distanze.append(-c.x / direzione.x)
	if direzione.y < -0.001:
		distanze.append(-c.y / direzione.y)
	if direzione.y > 0.001:
		distanze.append((size.y - c.y) / direzione.y)
	var d: float = distanze.min() if not distanze.is_empty() else _raggio_della_stella() * 2.0
	return maxf(d, _raggio_della_stella() * 1.2) + 30.0


# ---------- il tocco ----------

## Godot chiede a un Control se un punto e suo: qui solo i punti vicini a un evento a schermo.
func _has_point(punto: Vector2) -> bool:
	return _evento_in(punto) != ""


func _evento_in(punto: Vector2) -> String:
	for nome in _posizioni:
		if punto.distance_to(_posizioni[nome]) <= BERSAGLIO[nome]:
			return nome
	return ""


func _gui_input(evento: InputEvent) -> void:
	var premuto: bool = (evento is InputEventMouseButton and evento.pressed) or (evento is InputEventScreenTouch and evento.pressed)
	if not premuto:
		return
	var nome := _evento_in(evento.position)
	if nome != "":
		partita.tocca_evento(nome)
		accept_event()


# ---------- che cosa ha dato ----------

## Una scritta che sale dal punto dell'evento: che cosa e arrivato. Con la raccolta automatica la
## scritta parte dalla stella.
func _mostra_esito(esito: Dictionary) -> void:
	var nome: String = esito["evento"]
	# Senza l'evento a schermo (la raccolta automatica) la scritta parte dalla stella, e negli strati dal cielo.
	var dove: Vector2 = _posizioni.get(nome, centro if not stella_in_3d
		else centro_da_lontano.lerp(cielo_degli_strati.get_center(), _dentro()))
	var parti := []
	if esito.has("idrogeno"):
		# Come nella striscia degli elementi: il numero di protoni, poi quanto (R-COS-786).
		parti.append("%s +%s" % [Nomi.numero("idrogeno"), esito["idrogeno"].testo()])
	if esito.has("polvere"):
		# La polvere della Collisione, come nella scheda Disco.
		parti.append("Polvere +%s" % SchedaDelleZone._numero(esito["polvere"]))
	for voce in esito["voci"]:
		if voce == nome and partita.album.copie_di(voce) > 1:
			continue
		parti.append(_nome_della_voce(voce) + (" · nuova!" if partita.album.copie_di(voce) == 1 else ""))
	var frammenti := {}
	for e in esito["frammenti"]:
		frammenti[e] = frammenti.get(e, 0) + 1
	for e in frammenti:
		parti.append("%s +%d %s" % [Nomi.numero(e), frammenti[e], "copia" if frammenti[e] == 1 else "copie"])
	if parti.is_empty():
		parti.append(Nomi.voce(nome))
	# Un achievement dei tocchi arriva con il tocco: la scritta lo dice con il suo premio, in breve; il
	# riepilogo del reset lo ricorda con il nome intero.
	for a in esito.get("achievement", []):
		parti.append("★ %d tocchi: %s" % [partita.achievement.tocchi.get(nome, 0), _premio_breve(a)])
	_scritte.append({"testo": "\n".join(parti), "posizione": dove, "eta": 0.0})
	queue_redraw()


## Una scritta che sale da "dove", per chi non e un evento: il tocco sulla stella accesa
## (tocco_a_schermo.gd). Con la stessa "chiave" una scritta ancora giovane si aggiorna invece di
## farne un'altra sopra: i tocchi a raffica fanno una scritta sola.
func scritta(testo: String, dove: Vector2, chiave: String = "") -> void:
	if chiave != "":
		for s in _scritte:
			if s.get("chiave", "") == chiave and s["eta"] < 0.4:
				s["testo"] = testo
				s["eta"] = 0.0
				queue_redraw()
				return
	_scritte.append({"testo": testo, "posizione": dove, "eta": 0.0, "chiave": chiave})
	queue_redraw()


## Quando la stella si accende con la scorta della riga del litio, sopra la stella sale una scritta
## con l'elio e il litio da cui viene, "{2} +87 dal {3}" (R-COS-820). Senza scorta, niente scritta.
func _mostra_scorta_del_litio() -> void:
	if partita.elio_dal_litio.e_zero():
		return
	var testo := "%s +%s dal %s" % [Nomi.numero("elio"), partita.elio_dal_litio.testo(), Nomi.numero("litio")]
	scritta(testo, _centro_della_stella() - Vector2(0.0, _raggio_della_stella() * 0.7), "litio")


## Il premio di un achievement degli eventi, in breve: il passo della garanzia, o l'idrogeno per la run
## dopo come nella striscia degli elementi.
static func _premio_breve(a: Dictionary) -> String:
	if a.has("idrogeno"):
		return "%s +%s alla run dopo" % [Nomi.numero("idrogeno"), a["idrogeno"].testo()]
	# Il passo della garanzia, detto con quello che cambia per il giocatore (R-COS-021, R-GEN-192).
	if a["evento"] == "Berillio-8":
		return "più tempo dopo ogni mancata"
	return "voci rare più vicine"


static func _nome_della_voce(voce: String) -> String:
	if voce.begins_with("Elementi:"):
		return Nomi.elemento(voce.trim_prefix("Elementi:"))
	return Nomi.voce(voce)


# ---------- il disegno ----------

func _draw() -> void:
	for nome in _posizioni:
		var t := partita.eventi.avanzamento(nome)
		match nome:
			"Grumo di gas in caduta":
				_disegna_grumo(_posizioni[nome], t)
			"Berillio-8":
				_disegna_berillio(_posizioni[nome], t)
			"Raggio cosmico":
				_disegna_raggio(_posizioni[nome], t)
			"Brillamento di nana rossa":
				_disegna_brillamento(_posizioni[nome], t)
			"Lampo gamma e onda gravitazionale":
				_disegna_lampo(_posizioni[nome], t, partita.eventi.variante(nome))
			"Galassia nana in arrivo":
				_disegna_galassia_nana(_posizioni[nome], t, partita.eventi.variante(nome))
			"Collisione nel disco di detriti":
				_disegna_collisione(_posizioni[nome], t)
			"Sciame di meteore":
				_disegna_sciame(_posizioni[nome], t, partita.eventi.variante(nome))
			"Scontro tra ammassi":
				_disegna_scontro(_posizioni[nome], t, partita.eventi.variante(nome))
	var font := get_theme_default_font()
	for s in _scritte:
		var quota: float = s["eta"] / DURATA_DELLA_SCRITTA
		var colore := Stile.C_INCHIOSTRO
		colore.a = 1.0 - quota * quota
		# Il paragrafo della scritta, con i tasselli dei numeri (R-COS-816): si compone una volta, e
		# di nuovo solo se la scritta cambia (un tocco che si somma a quello di prima).
		if s.get("composto", "") != s["testo"]:
			var paragrafo := TextParagraph.new()
			s["tasselli"] = TestoConTasselli.componi(paragrafo, s["testo"], font, DIMENSIONE_DELLA_SCRITTA,
				TestoConTasselli.Modo.A_CAPO, HORIZONTAL_ALIGNMENT_CENTER)
			paragrafo.width = LARGHEZZA_DELLA_SCRITTA
			s["paragrafo"] = paragrafo
			s["composto"] = s["testo"]
		var dove := angolo_della_scritta(s["posizione"], quota, s["paragrafo"].get_size().y,
			font.get_ascent(DIMENSIONE_DELLA_SCRITTA), size)
		TestoConTasselli.disegna(self, s["paragrafo"], s["tasselli"], dove, colore, font, DIMENSIONE_DELLA_SCRITTA,
			8, Color(Stile.C_OMBRA, colore.a))


## L'angolo in alto a sinistra di una scritta che sale da "punto", a "quota" della sua vita (da 0 a 1), alta
## "alta" pixel, in una scena di misura "scena". Larga 360 pixel attorno al punto, ma dentro la scena; parte poco
## sopra il punto ("ascesa" e la parte delle lettere sopra la riga di base) e sale di 60 pixel.
## Tutte le righe restano dentro la scena, mai sotto i pannelli (scelta di design, A-COS-161): vicino al bordo
## alto la scritta parte piu in basso e sale solo quanto c'e posto. Una riga in piu, come quella di un
## achievement dei tocchi (R-COS-853), la allunga verso il basso.
static func angolo_della_scritta(punto: Vector2, quota: float, alta: float, ascesa: float, scena: Vector2) -> Vector2:
	var x := clampf(punto.x - LARGHEZZA_DELLA_SCRITTA / 2.0, MARGINE_DELLA_SCRITTA,
		maxf(MARGINE_DELLA_SCRITTA, scena.x - LARGHEZZA_DELLA_SCRITTA - MARGINE_DELLA_SCRITTA))
	var y := punto.y - 40.0 - 60.0 * quota - ascesa
	y = clampf(y, MARGINE_DELLA_SCRITTA, maxf(MARGINE_DELLA_SCRITTA, scena.y - alta - MARGINE_DELLA_SCRITTA))
	return Vector2(x, y)


## La Galassia nana in arrivo: la macchia allungata di stelle vecchie, di traverso alla fascia, e le due code lungo
## l'orbita, che si allungano mentre scivola. Sale e si spegne in fretta, come gli altri eventi brevi.
func _disegna_galassia_nana(dove: Vector2, t: float, v: float) -> void:
	var luce := clampf(t / 0.15, 0.0, 1.0) * clampf((1.0 - t) / 0.12, 0.0, 1.0)
	var q := _dove_e_la_nana(t, v)
	var code := 0.5 + 0.5 * t
	# Nella vista strati tutto il disegno si sposta con la nana, e non c'e una stella a coprire le code.
	var spostato := dove - _punto_dell_orbita(q)
	var davanti_a_tutto := _dentro() > 0.5
	# La coda dietro, piu lunga, e quella davanti, piu corta e piu tenue (F-COS-1372).
	for coda in [[q - code, q - 0.06, 0.45], [q + 0.06, q + code * 0.8, 0.32]]:
		# Dove la stella copre la coda, la coda passa dietro: si disegna a pezzi, solo fuori dalla stella.
		var punti := PackedVector2Array()
		for s in 31:
			var punto := _punto_dell_orbita(lerpf(coda[0], coda[1], float(s) / 30.0)) + spostato
			if davanti_a_tutto or punto.distance_to(_centro_della_stella()) > _raggio_della_stella() * 1.05:
				punti.append(punto)
			else:
				if punti.size() > 1:
					draw_polyline(punti, Color(C_NANA_GIALLA, coda[2] * luce), 3.0, true)
				punti = PackedVector2Array()
		if punti.size() > 1:
			draw_polyline(punti, Color(C_NANA_GIALLA, coda[2] * luce), 3.0, true)
	# La macchia, allungata lungo l'orbita, quasi perpendicolare alla fascia (F-COS-1370): tre ellissi una dentro l'altra.
	var verso := (_punto_dell_orbita(q + 0.01) - _punto_dell_orbita(q)).angle()
	draw_set_transform(dove, verso, Vector2.ONE)
	var lunga := size.x * 0.05
	for k in 3:
		var f := 1.0 - 0.3 * k
		var punti := PackedVector2Array()
		for i in 24:
			var a := TAU * float(i) / 24.0
			punti.append(Vector2(cos(a) * lunga * f, sin(a) * lunga * 0.42 * f))
		draw_colored_polygon(punti, Color(C_NANA_CHIARA if k == 2 else C_NANA_GIALLA, (0.25 + 0.25 * k) * luce))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## La Collisione nel disco di detriti: prima un punto di luce che si accende dal niente, poi una nube che si allarga, si
## allunga verso l'esterno lungo il raggio del disco (la luce della stella spinge via la polvere fine) e si spegne.
func _disegna_collisione(dove: Vector2, t: float) -> void:
	if t < 0.15:
		_alone(dove, 14.0 + 120.0 * t, t / 0.15)
		draw_circle(dove, 6.0 * t / 0.15, Color.WHITE)
		return
	var dopo := (t - 0.15) / 0.85
	var luce := 1.0 - 0.85 * dopo
	# La direzione verso l'esterno, vista sul disco inclinato.
	var verso := dove - _centro_del_disegno()
	verso.y /= DiscoNellaScena.SCHIACCIATO
	var a := Vector2(cos(verso.angle()), sin(verso.angle()) * DiscoNellaScena.SCHIACCIATO).angle()
	var lunga := 32.0 + 48.0 * dopo
	var larga := 26.0 + 10.0 * dopo
	draw_set_transform(dove, a, Vector2(1.0, larga / lunga))
	_alone(Vector2.ZERO, lunga, luce)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_circle(dove, 6.0 * (1.0 - dopo) + 1.0, Color(Color.WHITE, luce))


## Lo Sciame di meteore: le scie partono una dopo l'altra dal radiante, che non si vede, in un ventaglio che va via dalla
## stella. Ogni scia e una testa chiara con una coda che sfuma; si accende in fretta e si spegne mentre corre.
func _disegna_sciame(dove: Vector2, t: float, v: float) -> void:
	# Il radiante si sposta con il punto da toccare, che negli strati e nel cielo.
	var radiante := dove - _verso_fuori(v) * 80.0
	var davanti_a_tutto := _dentro() > 0.5
	var fuori := _verso_fuori(v).angle()
	# Un caso fisso per la comparsa: le scie restano le stesse da un fotogramma all'altro.
	var caso := RandomNumberGenerator.new()
	caso.seed = int(v * 1000003.0)
	for k in SCIE_DELLO_SCIAME:
		var verso := Vector2.from_angle(fuori + (float(k) / (SCIE_DELLO_SCIAME - 1) - 0.5) * 2.0 * VENTAGLIO
			+ caso.randf_range(-0.12, 0.12))
		var parte := radiante + verso * caso.randf_range(30.0, 70.0)
		var lunga := caso.randf_range(SCIA_LUNGA[0], SCIA_LUNGA[1])
		var vita: float = (t - PARTENZE_DELLE_SCIE[k]) / VITA_DI_UNA_SCIA
		if vita <= 0.0 or vita >= 1.0:
			continue
		var luce := vita / 0.2 if vita < 0.2 else 1.0 - (vita - 0.2) / 0.8
		var testa := parte + verso * lunga * vita
		var coda := parte + verso * lunga * maxf(0.0, vita - 0.45)
		# A pezzi, come le code della Galassia nana: dove la stella copre la scia, la scia passa dietro.
		var punti := PackedVector2Array()
		var colori := PackedColorArray()
		for s in 13:
			var q := float(s) / 12.0
			var punto := coda.lerp(testa, q)
			if davanti_a_tutto or punto.distance_to(_centro_della_stella()) > _raggio_della_stella():
				punti.append(punto)
				colori.append(Color(C_METEORA, luce * q))
			elif punti.size() > 1:
				draw_polyline_colors(punti, colori, 5.0, true)
				punti = PackedVector2Array()
				colori = PackedColorArray()
		if punti.size() > 1:
			draw_polyline_colors(punti, colori, 5.0, true)
		if davanti_a_tutto or testa.distance_to(_centro_della_stella()) > _raggio_della_stella():
			draw_circle(testa, 3.5, Color(Color.WHITE, luce))


## Lo Scontro tra ammassi: i due ammassi arrivano dai due lati, si attraversano a ATTRAVERSAMENTO e vanno avanti; il gas
## caldo di tutti e due resta indietro, tra loro, e si scalda dopo l'incontro, con un arco d'urto davanti al piccolo. Tutto
## si accende in fretta e si spegne alla fine della comparsa.
func _disegna_scontro(dove: Vector2, t: float, v: float) -> void:
	var verso := _verso_dello_scontro(v)
	var luce := clampf(t / 0.15, 0.0, 1.0) * clampf((1.0 - t) / 0.2, 0.0, 1.0)
	# -1 all'inizio, 0 all'incontro, +1 alla fine: la posizione lungo la corsa.
	var corsa := (t - ATTRAVERSAMENTO) / ATTRAVERSAMENTO if t < ATTRAVERSAMENTO 		else (t - ATTRAVERSAMENTO) / (1.0 - ATTRAVERSAMENTO)
	var grande := dove - verso * corsa * CORSA_DELLO_SCONTRO * 0.6
	var piccolo := dove + verso * corsa * CORSA_DELLO_SCONTRO
	# Dopo l'incontro il gas resta indietro: ogni nuvola segue il suo ammasso solo per un terzo della strada.
	var dopo := maxf(0.0, corsa)
	var gas_grande := grande.lerp(dove, dopo * 0.7)
	var gas_piccolo := piccolo.lerp(dove, dopo * 0.7)
	var caldo := 1.0 + dopo
	_nuvola(gas_grande, ALONE_GRANDE * 0.8, Color(C_GAS_CALDO, 0.16 * luce * caldo))
	_nuvola(gas_piccolo, ALONE_PICCOLO * 0.8, Color(C_GAS_CALDO, 0.2 * luce * caldo))
	if dopo > 0.05:
		# Il fronte d'urto: un arco davanti al gas del piccolo, verso dove corre.
		draw_arc(gas_piccolo + verso * ALONE_PICCOLO * 0.6, ALONE_PICCOLO * 0.9, verso.angle() - 1.0, verso.angle() + 1.0,
			16, Color(C_GAS_CALDO, 0.7 * luce * minf(1.0, dopo * 3.0)), 3.0, true)
	# La massa delle lenti segue le galassie.
	_nuvola(grande, ALONE_GRANDE, Color(C_MASSA_DELLE_LENTI, 0.14 * luce))
	_nuvola(piccolo, ALONE_PICCOLO, Color(C_MASSA_DELLE_LENTI, 0.16 * luce))
	# Il suo blu sul cielo si legge poco: a dire dove arriva e il bordo.
	for nube in [[grande, ALONE_GRANDE], [piccolo, ALONE_PICCOLO]]:
		draw_arc(nube[0], nube[1], 0.0, TAU, 48, Color(Stile.C_ORLO_DELLA_MATERIA_OSCURA, 0.45 * luce),
			Stile.SPESSORE_DEL_BORDO_DELLA_NUBE, true)
	var caso := RandomNumberGenerator.new()
	caso.seed = int(v * 1000003.0)
	for g in GALASSIE_DEL_GRANDE + GALASSIE_DEL_PICCOLO:
		var del_grande := g < GALASSIE_DEL_GRANDE
		var r := (ALONE_GRANDE if del_grande else ALONE_PICCOLO) * 0.7 * sqrt(caso.randf())
		var punto: Vector2 = (grande if del_grande else piccolo) + Vector2.from_angle(caso.randf() * TAU) * r
		draw_circle(punto, caso.randf_range(2.2, 4.0), Color(C_GALASSIE_DELL_AMMASSO, 0.9 * luce))


## Una nuvola morbida: cerchi uno dentro l'altro, piu densi al centro.
func _nuvola(dove: Vector2, r: float, colore: Color) -> void:
	for k in 5:
		draw_circle(dove, r * (1.0 - 0.18 * k), colore)


## Un alone di luce della polvere: cerchi uno dentro l'altro, piu chiari al centro.
func _alone(dove: Vector2, r: float, luce: float) -> void:
	for k in 5:
		var f := 1.0 - 0.18 * k
		draw_circle(dove, r * f, Color(C_POLVERE_ILLUMINATA, 0.16 * luce + 0.13 * k * luce))


## Il grumo: un ammasso di gas a facce piatte, come la nube dell'innesco, con una scia dietro.
func _disegna_grumo(dove: Vector2, t: float) -> void:
	# La scia sta dietro, lontano da dove cade: la stella, e negli strati il fondo del cielo dal suo lato.
	var lato := -1.0 if partita.eventi.variante("Grumo di gas in caduta") < 0.5 else 1.0
	var meta := _centro_della_stella().lerp(Vector2(size.x * (0.5 + lato * 0.24), cielo_degli_strati.end.y - 60.0),
		_dentro())
	var direzione := (meta - dove).normalized()
	for i in 3:
		var dietro := dove - direzione * (34.0 + 24.0 * i)
		draw_circle(dietro, 15.0 - 4.0 * i, Color(C_GAS[1], 0.5 - 0.15 * i))
	var r := 46.0 * (1.0 - 0.25 * t)
	# Cinque lobi attorno al centro: un grumo irregolare, ma fisso per tutta la caduta.
	var lobi := [Vector2(-0.45, -0.2), Vector2(0.4, -0.35), Vector2(0.35, 0.35), Vector2(-0.3, 0.4), Vector2(0, 0)]
	for i in lobi.size():
		draw_circle(dove + lobi[i] * r, r * (0.62 if i < 4 else 0.7), C_GAS[0])
	for i in lobi.size():
		draw_circle(dove + lobi[i] * r + Vector2(-2, -2), r * (0.5 if i < 4 else 0.58), C_GAS[2 if i % 2 == 0 else 1])
	draw_circle(dove + Vector2(-0.25, -0.3) * r, r * 0.25, C_GAS[3])


## Berillio-8: un lampo nel nucleo e due nuclei di elio appena uniti, che stanno per separarsi.
func _disegna_berillio(dove: Vector2, t: float) -> void:
	var luce := 1.0 - t
	draw_arc(dove, 34.0 + 60.0 * t, 0.0, TAU, 24, Color(C_LAMPO, luce), 6.0)
	var scostamento := 15.0 + 14.0 * t
	for lato in [-1.0, 1.0]:
		var nucleo: Vector2 = dove + Vector2(lato * scostamento, 0.0)
		draw_circle(nucleo, 20.0, Color(C_NUCLEO.darkened(0.35), luce))
		draw_circle(nucleo + Vector2(-3, -3), 15.0, Color(C_NUCLEO, luce))


## Il Brillamento di nana rossa: la piccola stella rossa e il suo lampo, che sale di colpo e si spegne piu piano.
func _disegna_brillamento(dove: Vector2, t: float) -> void:
	var luce := minf(1.0, t * 8.0) * (1.0 - t)
	draw_circle(dove, 46.0 + 30.0 * t, Color(C_BRILLAMENTO, 0.25 * luce))
	draw_circle(dove, 26.0 + 10.0 * t, Color(C_BRILLAMENTO, 0.6 * luce))
	draw_circle(dove, 13.0, C_NANA_ROSSA)
	draw_circle(dove + Vector2(-3, -3), 8.0, C_NANA_ROSSA.lightened(0.3))
	draw_circle(dove + Vector2(5, -4), 5.0 + 4.0 * luce, Color(C_BRILLAMENTO, luce))


## Il Lampo gamma e onda gravitazionale: prima gli anelli dell'onda, sempre piu fitti e forti, schiacciati a turno in
## orizzontale e in verticale; poi il lampo, che sale di colpo, con due getti stretti e opposti nella direzione della
## variante, e la coda che si spegne. "t" va da 0 a 1 nella comparsa.
func _disegna_lampo(dove: Vector2, t: float, v: float) -> void:
	# L'onda: anelli che partono sempre piu spesso e si allargano; dopo la fusione si spengono.
	var spegni_onda := 1.0 - clampf((t - QUOTA_DEL_CHIRP) / (1.0 - QUOTA_DEL_CHIRP), 0.0, 1.0)
	for k in 6:
		# L'anello k parte prima se k e piccolo; gli ultimi partono piu vicini tra loro: la frequenza sale.
		var partenza := QUOTA_DEL_CHIRP * (1.0 - pow(0.62, k + 1)) / (1.0 - pow(0.62, 6))
		var eta_anello := t - partenza + QUOTA_DEL_CHIRP * 0.15
		if eta_anello <= 0.0:
			continue
		var r := 14.0 + 150.0 * eta_anello
		var forza := (0.25 + 0.12 * k) * spegni_onda * clampf(1.0 - eta_anello * 1.4, 0.0, 1.0)
		var schiaccia := 0.82 if k % 2 == 0 else 1.0 / 0.82
		_anello(dove, Vector2(r * schiaccia, r / schiaccia), Color(C_ONDA, forza), 2.0)
	# Le due stelle di neutroni, sempre piu strette, fino alla fusione.
	if t < QUOTA_DEL_CHIRP:
		var q := t / QUOTA_DEL_CHIRP
		var angolo := TAU * 3.0 * q * q
		var d := 12.0 * (1.0 - q * q) + 1.0
		for verso in [-1.0, 1.0]:
			draw_circle(dove + Vector2.from_angle(angolo) * d * verso, 4.0, EsplosioneDelBanco.C_STELLA_DI_NEUTRONI)
		return
	# Il lampo: sale di colpo e scende in una coda piu debole.
	var dopo := (t - QUOTA_DEL_CHIRP) / (1.0 - QUOTA_DEL_CHIRP)
	var luce := minf(1.0, dopo * 12.0) * pow(1.0 - dopo, 1.5)
	draw_circle(dove, 40.0 * luce + 6.0, Color(C_GAMMA, 0.3 * luce))
	draw_circle(dove, 18.0 * luce + 4.0, Color(C_GAMMA, 0.9 * luce))
	# I getti, stretti e opposti: lunghi e sottili, in una direzione a caso fissa per la comparsa.
	var asse := Vector2.from_angle(lerpf(-0.6, 0.6, v) - PI / 2.0)
	var lungo := 70.0 + 50.0 * dopo
	var largo := lungo * 0.06
	for verso in [-1.0, 1.0]:
		var punta: Vector2 = dove + asse * lungo * verso
		var di_lato := asse.orthogonal() * largo
		draw_colored_polygon(PackedVector2Array([dove + di_lato, punta, dove - di_lato]), Color(C_GAMMA, 0.85 * luce))
	draw_circle(dove, 3.5, Color(EsplosioneDelBanco.C_STELLA_DI_NEUTRONI, 1.0 - dopo * 0.5))


## Il contorno di un'ellisse, con i semiassi "semiassi".
func _anello(centro_anello: Vector2, semiassi: Vector2, colore: Color, spessore: float) -> void:
	var punti := PackedVector2Array()
	for i in 41:
		var a := TAU * i / 40.0
		punti.append(centro_anello + Vector2(cos(a) * semiassi.x, sin(a) * semiassi.y))
	draw_polyline(punti, colore, spessore, true)


## Il raggio: una testa luminosa e una scia dritta, nella direzione in cui corre.
func _disegna_raggio(dove: Vector2, t: float) -> void:
	var da_destra := partita.eventi.variante("Raggio cosmico") > 0.5
	var ingresso := _posizione("Raggio cosmico", 0.0)
	var direzione := (dove - ingresso).normalized()
	if direzione == Vector2.ZERO:
		direzione = Vector2.LEFT if da_destra else Vector2.RIGHT
	var lunghezza := minf(220.0, dove.distance_to(ingresso))
	for i in 4:
		var da := dove - direzione * lunghezza * (1.0 - i / 4.0)
		var a := dove - direzione * lunghezza * (1.0 - (i + 1) / 4.0)
		draw_line(da, a, Color(C_RAGGIO, 0.2 + 0.2 * i), 3.0 + 2.5 * i)
	draw_circle(dove, 15.0, C_RAGGIO)
	draw_circle(dove, 8.0, C_LAMPO)
