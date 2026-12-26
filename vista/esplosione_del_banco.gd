class_name EsplosioneDelBanco
extends Control
## L'esplosione di una ricetta del banco (R-COS-261), disegnata al centro del Banco al posto dei due corpi, senza un
## fondo suo (R-COS-2129), quando si toccano: la supernova di tipo Ia o la kilonova, in pochi secondi. E vista: la ricetta
## la fa la logica (logica/banco.gd), qui si disegna (R-GEN-327).
##
## Come appaiono, dalle fonti (docs/cosmo/02-fatti-capitolo-3.md, verifica del 2026-11-25):
## - la Ia: due nane bianche girano a spirale e si avvicinano; la piu leggera si sfalda sulla piu massiccia e la
##   detonazione brucia la stella in pochi secondi, senza lasciare niente. La luce sale in circa 18-20 giorni e cala di
##   circa 3 magnitudini nel primo mese; al massimo e blu (B-V circa 0), un mese dopo molto piu rossa (B-V circa 1,1).
##   Il resto, ai raggi X, e quasi sferico, a grumi, con un bordo sottile (Tycho, SN 1006);
## - la kilonova: due stelle di neutroni girano a spirale e si fondono; la materia esce a 0,1-0,3 volte la luce, piu
##   veloce di quella di una Ia; il bagliore parte blu e in pochi giorni diventa rosso e infrarosso, perche i lantanidi
##   fermano la luce blu. Nel modello di riferimento la parte blu esce verso i poli e la rossa nel piano dell'orbita.
##   E circa 20 volte piu debole di una Ia (Deduzione dalle due luminosita).
## Licenze: il gioco stringe in pochi secondi la spirale (anni), la luce (giorni e settimane) e il resto (secoli); i
## colori a occhio sono una resa degli indici di colore, e il rosso della kilonova e in gran parte infrarosso,
## invisibile. Il lampo gamma della kilonova arriva con l'evento del capitolo.
## E disegna le due ricette del capitolo 4, che non esplodono (R-COS-1324):
## - il buco nero supermassiccio centrale: i semi, piccoli buchi neri con un anello di luce piegata, girano verso il
##   centro e si fondono, come i semi leggeri (R-COS-651, F-COS-282); poi cade il gas, a spirale, e l'ombra cresce piu
##   per il gas che per i semi, perche i buchi neri centrali sono cresciuti soprattutto accrescendo gas (F-COS-1222); si
##   accende il disco di gas caldo, e dal suo bordo partono brevi lampi, i brillamenti (F-COS-285);
## - la Fusione con una galassia nana: la galassia di taglio, come la fascia dello sfondo; la nana cade, si allunga in
##   una scia che avvolge la galassia, l'alone stellare (F-COS-284, F-COS-1372), e lungo il disco si accendono nodi
##   azzurri di stelle nuove (F-COS-1224).
## Licenze: miliardi di anni stretti in quattro secondi; i brillamenti sono infrarossi, e il gioco li disegna rossi.
## Si anima 15 volte al secondo, come la stella in sezione (R-COS-784).

## Quante volte al secondo si ridisegna.
const FOTOGRAMMI_AL_SECONDO := 15.0
## I tempi, in secondi: la spirale, il lampo che sale, la fine.
const FINE_DELLA_SPIRALE := 1.3
const SALITA_DEL_LAMPO := 0.15
const DURATA := 4.2

## Le nane bianche, caldissime: bianche azzurre, come al posto del compagno.
const C_NANA_BIANCA := ColoriDegliOggetti.NANA_BIANCA
## Le stelle di neutroni: piu piccole, azzurre.
const C_STELLA_DI_NEUTRONI := ColoriDegliOggetti.STELLA_DI_NEUTRONI
## La Ia dal massimo a un mese dopo: bianca azzurra, poi gialla, poi arancione (resa degli indici di colore).
const C_IA := ColoriDegliOggetti.SUPERNOVA_IA
## Il bordo sottile del resto (Tycho e SN 1006 ai raggi X) e i suoi grumi.
const C_BORDO_DEL_RESTO := ColoriDegliOggetti.BORDO_DEL_RESTO
const C_GRUMI_DEL_RESTO := ColoriDegliOggetti.GRUMI_DEL_RESTO
## La kilonova: la parte blu verso i poli, la rossa nel piano dell'orbita, che si fa cupa.
const C_KILONOVA_BLU := ColoriDegliOggetti.KILONOVA_BLU
const C_KILONOVA_ROSSA := ColoriDegliOggetti.KILONOVA_ROSSA
const C_KILONOVA_CUPA := ColoriDegliOggetti.KILONOVA_CUPA
## Il buco nero centrale: l'ombra, l'anello di luce piegata, il gas che cade, il disco caldo, i brillamenti rossi.
const C_OMBRA_DEL_BUCO := ColoriDegliOggetti.BUCO_NERO
const C_ANELLO_DI_LUCE := ColoriDegliOggetti.ANELLO_DEL_BUCO_NERO
const C_GAS_CHE_CADE := ColoriDegliOggetti.GAS_DEL_BUCO_NERO[3]
const C_DISCO_CALDO := ColoriDegliOggetti.GAS_DEL_BUCO_NERO[4]
const C_BRILLAMENTO := ColoriDegliOggetti.BRILLAMENTO_DEL_BUCO_NERO
## I semi che si fondono, e quando arriva l'ultimo; da quando a quando cade il gas.
const SEMI := 10
const ARRIVO_DELL_ULTIMO_SEME := 2.0
const INIZIO_DEL_GAS := 1.0
const FINE_DEL_GAS := 3.4
## La Fusione: la luce della galassia di taglio, le stelle vecchie della nana, le stelle nuove azzurre e rosa.
const C_GALASSIA := ColoriDegliOggetti.BIANCO_DELLA_GALASSIA
const C_STELLE_VECCHIE := ColoriDegliOggetti.STELLE_VECCHIE
const C_STELLE_GIOVANI := ColoriDegliOggetti.STELLE_GIOVANI
const C_NUBI_ROSA := ColoriDegliOggetti.NUBI_ROSA
const C_POLVERE := ColoriDegliOggetti.POLVERE_NEL_BANCO
## Quando la nana arriva nella galassia, e quando si accendono le stelle nuove.
const FINE_DELLA_CADUTA := 1.6
const INIZIO_DELLE_STELLE_NUOVE := 2.4

## La scena e finita, e resta ferma.
signal conclusa

## Il nome della ricetta, uno di quelli di Banco (Banco.IA, Banco.KILONOVA...).
var ricetta := ""
var _eta := 0.0
var _dal_fotogramma := 0.0
## I grumi del resto, a caso ma sempre gli stessi per questa esplosione: [angolo, distanza, grandezza].
var _grumi: Array = []


func _init(quale: String) -> void:
	ricetta = quale
	# Alta quasi quanto e largo il banco: la Ia lo riempie.
	custom_minimum_size = Vector2(0, Stile.ALTEZZA_DELL_ESPLOSIONE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var caso := RandomNumberGenerator.new()
	caso.seed = 1572 if quale == Banco.IA else 170817
	for i in 26:
		_grumi.append([caso.randf() * TAU, 0.55 + caso.randf() * 0.42, 0.6 + caso.randf() * 0.8])


## Vero quando l'animazione e finita: resta il resto fermo.
func finita() -> bool:
	return _eta >= DURATA


func _process(delta: float) -> void:
	if finita():
		return
	_eta = minf(_eta + delta, DURATA)
	_dal_fotogramma += delta
	if _dal_fotogramma >= 1.0 / FOTOGRAMMI_AL_SECONDO or finita():
		_dal_fotogramma = 0.0
		queue_redraw()
	if finita():
		set_process(false)
		conclusa.emit()


func _draw() -> void:
	var centro := size / 2.0
	var lato := minf(size.x, size.y) * 0.5
	if ricetta == Banco.IA:
		_disegna_la_ia(centro, lato)
	elif ricetta == Banco.BUCO_NERO_CENTRALE:
		_disegna_il_buco_nero_centrale(centro, lato)
	elif ricetta == Banco.FUSIONE:
		_disegna_la_fusione(centro, lato)
	elif ricetta == Banco.ELLITTICA:
		_disegna_l_ellittica(centro, lato)
	else:
		_disegna_la_kilonova(centro, lato)


## La spirale: due punti che girano sempre piu stretti e veloci; "piccolo" e la grandezza del secondo. Alla fine
## della spirale il secondo si allunga verso il primo: con le nane bianche la piu leggera si sfalda.
func _disegna_la_spirale(centro: Vector2, lato: float, colore: Color, grande: float, piccolo: float, sfalda: bool) -> void:
	var t := clampf(_eta / FINE_DELLA_SPIRALE, 0.0, 1.0)
	var distanza := lato * 0.45 * (1.0 - t * t) + lato * 0.02
	var angolo := 2.0 * TAU * t * t * t + 6.0 * t
	var a := centro + Vector2.from_angle(angolo) * distanza * 0.35
	var b := centro - Vector2.from_angle(angolo) * distanza * 0.65
	draw_circle(a, grande * 2.2, Color(colore, 0.15))
	draw_circle(a, grande, colore)
	if sfalda and t > 0.75:
		# La nana piu leggera si allunga in una coda verso la piu massiccia.
		var verso := (a - b).normalized()
		for i in 6:
			var k := float(i) / 6.0
			draw_circle(b.lerp(a, k * (t - 0.75) * 4.0), piccolo * (1.0 - k * 0.6), Color(colore, 0.8 - k * 0.5))
		draw_line(b, b + verso * distanza * 0.3, Color(colore, 0.5), piccolo * 0.6)
	else:
		draw_circle(b, piccolo * 2.2, Color(colore, 0.15))
		draw_circle(b, piccolo, colore)


func _disegna_la_ia(centro: Vector2, lato: float) -> void:
	if _eta < FINE_DELLA_SPIRALE:
		_disegna_la_spirale(centro, lato, C_NANA_BIANCA, 7.0, 5.5, true)
		return
	var dopo := _eta - FINE_DELLA_SPIRALE
	var resto := DURATA - FINE_DELLA_SPIRALE
	# La luce: sale in fretta, poi cala; il colore passa dal bianco azzurro all'arancione mentre cala.
	var luce := clampf(dopo / SALITA_DEL_LAMPO, 0.0, 1.0) if dopo < SALITA_DEL_LAMPO \
		else 1.0 - (dopo - SALITA_DEL_LAMPO) / (resto - SALITA_DEL_LAMPO)
	var quota := clampf(dopo / resto, 0.0, 1.0)
	var colore := _lungo(C_IA, quota)
	# La palla di fuoco si gonfia e riempie la scena: la Ia e l'esplosione piu luminosa del banco.
	var raggio := lato * (0.15 + 0.72 * sqrt(quota))
	for k in 5:
		var r := raggio * (1.0 - k * 0.17)
		draw_circle(centro, r, Color(colore, 0.16 * luce + 0.04))
	draw_circle(centro, raggio * 0.25 * (1.0 - quota * 0.7), Color(Color.WHITE, luce))
	# Il resto: un bordo sottile quasi sferico, con i grumi dentro, che compare mentre la luce cala.
	var resto_visibile := clampf((quota - 0.35) / 0.4, 0.0, 1.0)
	if resto_visibile > 0.0:
		draw_arc(centro, raggio, 0.0, TAU, 64, Color(C_BORDO_DEL_RESTO, 0.8 * resto_visibile), 2.0, true)
		for g in _grumi:
			var punto: Vector2 = centro + Vector2.from_angle(g[0]) * raggio * g[1]
			draw_circle(punto, 3.0 * g[2], Color(C_GRUMI_DEL_RESTO, 0.55 * resto_visibile))


func _disegna_la_kilonova(centro: Vector2, lato: float) -> void:
	if _eta < FINE_DELLA_SPIRALE:
		_disegna_la_spirale(centro, lato, C_STELLA_DI_NEUTRONI, 4.5, 4.5, false)
		return
	var dopo := _eta - FINE_DELLA_SPIRALE
	var resto := DURATA - FINE_DELLA_SPIRALE
	var quota := clampf(dopo / resto, 0.0, 1.0)
	# Il lampo, piu piccolo e piu fioco di quello della Ia.
	var lampo := clampf(dopo / SALITA_DEL_LAMPO, 0.0, 1.0) if dopo < SALITA_DEL_LAMPO \
		else maxf(0.0, 1.0 - (dopo - SALITA_DEL_LAMPO) / 0.6)
	draw_circle(centro, lato * 0.12, Color(Color.WHITE, 0.8 * lampo))
	# La materia esce piu veloce: in fretta arriva lontano.
	var allargo := lato * (0.12 + 0.78 * (1.0 - pow(1.0 - quota, 2.5)))
	# La parte rossa, nel piano dell'orbita: un anello schiacciato che resta e si fa cupo.
	var rossa := _lungo([C_KILONOVA_ROSSA, C_KILONOVA_ROSSA, C_KILONOVA_CUPA], quota)
	var forza_rossa := clampf(dopo / 0.5, 0.0, 1.0) * (1.0 - quota * 0.55)
	_disegna_ellisse(centro, Vector2(allargo, allargo * 0.32), Color(rossa, 0.55 * forza_rossa))
	_disegna_ellisse(centro, Vector2(allargo * 0.7, allargo * 0.2), Color(rossa, 0.5 * forza_rossa))
	# La parte blu, verso i poli: due lobi che si spengono per primi.
	var forza_blu := maxf(0.0, 1.0 - dopo / 1.6)
	if forza_blu > 0.0:
		for verso in [-1.0, 1.0]:
			var dove := centro + Vector2(0.0, verso * allargo * 0.45)
			_disegna_ellisse(dove, Vector2(allargo * 0.3, allargo * 0.5), Color(C_KILONOVA_BLU, 0.55 * forza_blu))
	# Il resto al centro: un punto che si spegne piano.
	draw_circle(centro, 3.0, Color(C_STELLA_DI_NEUTRONI, 1.0 - quota * 0.6))


## Un buco nero piccolo o grande: l'ombra nera e attorno l'anello di luce piegata.
func _buco_nero(dove: Vector2, raggio: float, luce: float) -> void:
	draw_arc(dove, raggio * 1.25, 0.0, TAU, 48, Color(C_ANELLO_DI_LUCE, 0.85 * luce), clampf(raggio * 0.15, 1.0, 4.0), true)
	draw_circle(dove, raggio, C_OMBRA_DEL_BUCO)


## Il buco nero centrale: i semi che si fondono, il gas che cade, il disco e i brillamenti (R-COS-1324).
func _disegna_il_buco_nero_centrale(centro: Vector2, lato: float) -> void:
	var caduti := 0
	for i in SEMI:
		var arrivo := 0.4 + float(i) * (ARRIVO_DELL_ULTIMO_SEME - 0.4) / SEMI
		if _eta >= arrivo:
			caduti += 1
			continue
		var resta := (arrivo - _eta) / arrivo
		var angolo := float(i) * TAU / SEMI + (1.0 - resta) * 6.0
		var distanza := lato * (0.18 + 0.6 * resta)
		_buco_nero(centro + Vector2(cos(angolo), sin(angolo) * 0.6) * distanza, lato * 0.022, 1.0)
	# Il gas fa crescere l'ombra piu dei semi.
	var gas := clampf((_eta - INIZIO_DEL_GAS) / (FINE_DEL_GAS - INIZIO_DEL_GAS), 0.0, 1.0)
	var raggio := lato * (0.035 + 0.005 * caduti + 0.11 * gas)
	if gas > 0.0 and gas < 1.0:
		for k in 4:
			var punti := PackedVector2Array()
			for s in 21:
				var u := float(s) / 20.0
				var angolo := k * TAU / 4.0 + _eta * 2.4 + u * 4.0
				var d := raggio + (1.0 - u) * lato * 0.55 * (1.0 - gas * 0.5)
				punti.append(centro + Vector2(cos(angolo), sin(angolo) * 0.45) * d)
			draw_polyline(punti, Color(C_GAS_CHE_CADE, 0.5 * (1.0 - gas * 0.6)), 2.0, true)
	if _eta > ARRIVO_DELL_ULTIMO_SEME:
		var disco := clampf((_eta - ARRIVO_DELL_ULTIMO_SEME) / 0.8, 0.0, 1.0)
		for k in 3:
			var r := raggio + lato * (0.1 + 0.12 * k) * disco
			_disegna_ellisse(centro, Vector2(r, r * 0.3), Color(C_DISCO_CALDO, (0.4 - 0.1 * k) * disco))
		# I brillamenti: un lampo breve dal bordo del disco, ogni 0,9 secondi.
		var lampo := fmod(_eta - ARRIVO_DELL_ULTIMO_SEME, 0.9)
		if lampo < 0.25:
			var forza := 1.0 - lampo / 0.25
			draw_circle(centro + Vector2(raggio * 1.5, -raggio * 0.35), lato * (0.02 + 0.04 * forza), Color(C_BRILLAMENTO, 0.9 * forza))
	_buco_nero(centro, raggio, 1.0)


## Un arco di un'ellisse ruotata, da un angolo a un altro: la scia della galassia nana.
func _arco_di_ellisse(centro: Vector2, semiassi: Vector2, rotazione: float, da: float, a: float, colore: Color, spessore: float) -> void:
	var punti := PackedVector2Array()
	for s in 25:
		var q := lerpf(da, a, float(s) / 24.0)
		punti.append(centro + Vector2(cos(q) * semiassi.x, sin(q) * semiassi.y).rotated(rotazione))
	draw_polyline(punti, colore, spessore, true)


## La Fusione con una galassia nana: la galassia di taglio, la nana che cade e si allunga nella scia dell'alone, le
## stelle nuove lungo il disco (R-COS-1324).
func _disegna_la_fusione(centro: Vector2, lato: float) -> void:
	var dove := centro + Vector2(0.0, lato * 0.12)
	# La galassia di taglio: una luce lunga e stretta, piu chiara al centro, con la riga scura della polvere.
	for k in 4:
		_disegna_ellisse(dove, Vector2(lato * (0.85 - 0.18 * k), lato * (0.13 - 0.025 * k)), Color(C_GALASSIA, 0.12 + 0.08 * k))
	draw_line(dove - Vector2(lato * 0.75, 0.0), dove + Vector2(lato * 0.75, 0.0), Color(C_POLVERE, 0.7), 2.0)
	# La nana cade dall'alto, di lato, e arrivata si sfalda.
	var caduta := clampf(_eta / FINE_DELLA_CADUTA, 0.0, 1.0)
	var nana := dove + Vector2(-lato * 0.65, -lato * 0.75).lerp(Vector2(-lato * 0.05, -lato * 0.04), caduta * caduta)
	# La scia: due archi che si allungano attorno alla galassia.
	var scia := clampf((_eta - 1.0) / 1.6, 0.0, 1.0)
	if scia > 0.0:
		_arco_di_ellisse(dove, Vector2(lato * 0.62, lato * 0.48), 0.45, PI * (1.1 - 0.9 * scia), PI * 1.15,
			Color(C_STELLE_VECCHIE, 0.4 * scia), 2.0)
		_arco_di_ellisse(dove, Vector2(lato * 0.7, lato * 0.55), -0.3, 0.0, PI * 1.4 * scia, Color(C_STELLE_VECCHIE, 0.3 * scia), 2.0)
	var resta := 1.0 - clampf((_eta - 2.2) / 0.4, 0.0, 1.0)
	if resta > 0.0:
		var grande := lato * 0.09 * (1.0 - 0.7 * clampf((_eta - FINE_DELLA_CADUTA) / 1.0, 0.0, 1.0))
		for k in 3:
			_disegna_ellisse(nana, Vector2(grande * (1.0 - 0.3 * k), grande * (0.7 - 0.2 * k)), Color(C_STELLE_VECCHIE, (0.25 + 0.2 * k) * resta))
	# Le stelle nuove: nodi azzurri, con un po' di rosa, lungo il disco.
	for i in 9:
		var nasce := INIZIO_DELLE_STELLE_NUOVE + i * 0.12
		if _eta < nasce:
			continue
		var forza := clampf((_eta - nasce) / 0.3, 0.0, 1.0)
		var p := dove + Vector2(lato * (-0.6 + fmod(i * 0.41, 1.0) * 1.2), (float(i % 2) - 0.5) * lato * 0.04)
		draw_circle(p, lato * 0.018, Color(C_STELLE_GIOVANI, forza))
		draw_circle(p + Vector2(lato * 0.02, lato * 0.01), lato * 0.022, Color(C_NUBI_ROSA, 0.4 * forza))


## La galassia ellittica (R-COS-439): due galassie a disco, una di faccia e una inclinata, che si
## avvicinano girando piano, si toccano e si mescolano; resta una galassia ovale, liscia, di stelle vecchie e gialle,
## senza bracci e senza polvere (F-COS-188, F-COS-1338).
func _disegna_l_ellittica(centro: Vector2, lato: float) -> void:
	var t := clampf(_eta / FINE_DELLA_CADUTA, 0.0, 1.0)
	var unione := clampf((_eta - FINE_DELLA_CADUTA) / 1.4, 0.0, 1.0)
	var distanza := lato * 0.55 * (1.0 - t * t)
	var angolo := 0.6 + 2.4 * t * t
	var a := centro + Vector2.from_angle(angolo) * distanza * 0.5
	var b := centro - Vector2.from_angle(angolo) * distanza * 0.5
	var resta := 1.0 - unione
	if resta > 0.0:
		# I due dischi: una luce schiacciata con il bulbo giallo al centro e i bracci azzurri di stelle giovani.
		for k in 4:
			_disegna_ellisse(a, Vector2(lato * (0.34 - 0.07 * k), lato * (0.30 - 0.06 * k)), Color(C_STELLE_GIOVANI, (0.10 + 0.06 * k) * resta))
			_disegna_ellisse(b, Vector2(lato * (0.32 - 0.07 * k), lato * (0.11 - 0.022 * k)), Color(C_STELLE_GIOVANI, (0.10 + 0.06 * k) * resta))
		_arco_di_ellisse(a, Vector2(lato * 0.22, lato * 0.2), angolo, 0.0, PI * 1.3, Color(C_STELLE_GIOVANI, 0.5 * resta), 2.0)
		_arco_di_ellisse(a, Vector2(lato * 0.22, lato * 0.2), angolo + PI, 0.0, PI * 1.3, Color(C_STELLE_GIOVANI, 0.5 * resta), 2.0)
		draw_circle(a, lato * 0.05, Color(C_STELLE_VECCHIE, 0.9 * resta))
		draw_circle(b, lato * 0.045, Color(C_STELLE_VECCHIE, 0.9 * resta))
	if unione > 0.0:
		# L'ellittica: tanti ovali uno dentro l'altro, piu chiari al centro, che crescono mentre i dischi si sciolgono.
		for k in 6:
			_disegna_ellisse(centro, Vector2(lato * (0.62 - 0.1 * k), lato * (0.44 - 0.07 * k)) * (0.6 + 0.4 * unione),
				Color(C_STELLE_VECCHIE, (0.08 + 0.07 * k) * unione))


## Un'ellisse piena, con i semiassi "semiassi".
func _disegna_ellisse(centro: Vector2, semiassi: Vector2, colore: Color) -> void:
	var punti := PackedVector2Array()
	for i in 40:
		var a := TAU * float(i) / 40.0
		punti.append(centro + Vector2(cos(a) * semiassi.x, sin(a) * semiassi.y))
	draw_colored_polygon(punti, colore)


## Un colore lungo una fila di colori, con "quota" da 0 a 1.
static func _lungo(colori: Array, quota: float) -> Color:
	var posto := clampf(quota, 0.0, 1.0) * (colori.size() - 1)
	var i := mini(int(posto), colori.size() - 2)
	return (colori[i] as Color).lerp(colori[i + 1], posto - i)
