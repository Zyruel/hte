class_name CompagnoASchermo
extends Control
## Il compagno nella scena della stella, dal capitolo 3 (R-COS-932): il resto al posto "compagno" disegnato piccolo
## accanto alla stella, dal lato opposto a quello del Brillamento di nana rossa (R-COS-2230), con la materia che passa
## dalla stella a lui e, sotto, la barra dell'idrogeno verso la prossima nova. La nova si accende sul resto, e dal
## resto sale la scritta di cio che ha dato, come per gli eventi (R-COS-803). E vista: le novae le conta la logica
## (logica/compagno.gd), qui si disegnano (R-GEN-327).
##
## Come appaiono, dalle fonti (docs/cosmo/02-fatti-capitolo-3.md, verifica del 2026-11-25):
## - la materia esce dalla stella dal punto tra le due stelle (il punto di Lagrange L1) in un flusso solo, che non cade
##   dritto sulla nana bianca ma le gira attorno e fa un disco, nel piano dell'orbita; dove il flusso tocca il bordo del
##   disco c'e il punto caldo, brillante; il disco e piu caldo, piu blu e piu luminoso verso il centro, piu rosso e piu
##   debole verso il bordo;
## - la nana bianca e caldissima, da 10.000 a 40.000 K: un punto bianco azzurro;
## - la nova sale in fretta, in ore o pochi giorni, e scende piano, in settimane o mesi; la materia espulsa fa un guscio
##   grumoso, quasi sempre ellittico, che si allarga per secoli senza rallentare. Il gioco stringe tutto in pochi
##   secondi.
## Dalla 2.3.2 (prompt 78, sessione C) al posto puo stare anche la stella di neutroni. Con la stella molto massiccia e la
## binaria a raggi X (R-COS-262). Dalle fonti (docs/cosmo/02-fatti-capitolo-3.md, verifica del 2026-11-25, sessione C):
## nelle binarie a raggi X di grande massa la compagna e una supergigante blu o O, e la stella di neutroni le gira
## vicino, a circa due raggi della stella dal suo centro; di solito non c'e un disco: la stella di neutroni cattura una
## parte del vento veloce della stella, con un'onda d'urto davanti e una scia dietro; la materia segue il campo
## magnetico e cade sui due poli, dove si scalda a decine di milioni di gradi ed emette i raggi X; la stella di neutroni
## gira, e i poli passano davanti a noi: e una pulsar a raggi X. I raggi X non si vedono, e il gioco li disegna con un
## alone viola sui poli che si accende a turno; la pulsazione vera dura da secondi a minuti (Vela X-1, 283 secondi), il
## gioco la stringe in un secondo e mezzo. Con le altre stelle la stella di neutroni prende il gas come la nana bianca,
## con il filo e il disco, ma la binaria a raggi X il gioco la da solo con la stella molto massiccia (semplificazione
## dichiarata di R-COS-262), e sotto lo dice. La regola del disegno e R-COS-956 (Proposta).
## Il disegno si anima a ogni fotogramma, come la stella (R-COS-2431), e solo quando si vede (R-GEN-320); con le animazioni
## ridotte (R-GEN-458) a scatti.
## Le regole del disegno sono Proposte del prompt 78: il posto (R-COS-2243), il compagno con il disco e il filo
## (R-COS-938), la nova e la sua scritta (R-COS-939).

## Con le animazioni ridotte, quante volte al secondo si ridisegna il flusso che scorre.
const PASSI_AL_SECONDO := 15.0
## Quanto dura la nova a schermo, in secondi: il lampo sale in un decimo del tempo e scende nel resto.
const DURATA_DELLA_NOVA := 3.0
const SALITA_DELLA_NOVA := 0.12

## La nana bianca, caldissima: bianca azzurra.
const C_NANA_BIANCA := ColoriDegliOggetti.NANA_BIANCA
## Il disco, dal centro al bordo: dal bianco azzurro all'arancio rosso, sempre piu debole.
const C_DISCO := ColoriDegliOggetti.DISCO_DELLA_NANA
const C_PUNTO_CALDO := ColoriDegliOggetti.PUNTO_CALDO
## Il lampo della nova: al massimo lo spettro somiglia a quello di una supergigante F, bianco appena giallo.
const C_LAMPO := ColoriDegliOggetti.LAMPO_DELLA_NOVA
## Il guscio: le immagini dei gusci si fanno quasi tutte con il filtro dell'idrogeno alfa, una luce rossa (Deduzione:
## che quella luce sia rossa la fonte non lo dice; e la riga dell'idrogeno a 656 nanometri).
const C_GUSCIO := ColoriDegliOggetti.GUSCIO_DELLA_NOVA
## La stella di neutroni: piu piccola della nana bianca, azzurra (come nelle esplosioni del banco). I raggi X, che non
## si vedono: viola, una scelta del gioco.
const C_STELLA_DI_NEUTRONI := ColoriDegliOggetti.STELLA_DI_NEUTRONI
const C_RAGGI_X := ColoriDegliOggetti.RAGGI_X
## Quanto dura un giro della stella di neutroni a schermo, in secondi.
const GIRO_DELLA_PULSAR := 1.5

var partita: Partita
## Le scritte salgono dal disegno degli eventi, che sa gia farle; da li si leggono anche il centro e il raggio della
## stella.
var eventi_a_schermo: EventiASchermo
## Le novae a schermo: {eta, grumi (le direzioni a caso dei grumi del guscio)}.
var _novae: Array = []
var _dal_fotogramma := 0.0
## Il tempo che passa, per il flusso che scorre.
var _tempo := 0.0
var _visto := []


func _init(la_partita: Partita, eventi: EventiASchermo) -> void:
	partita = la_partita
	eventi_a_schermo = eventi


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	partita.nova.connect(_mostra_la_nova)


## Vero se nella scena c'e un compagno da disegnare: dal capitolo 3, con un resto al posto.
func _c_e() -> bool:
	return partita.quota_del_compagno() > 0.0


## Dove sta il compagno: in basso a destra della stella, fuori dal suo bordo, dentro la scena, con posto per la barra
## sotto. Il Brillamento sta dall'altra parte, a sinistra e in alto. Nella vista strati non si vede (R-COS-2400).
func posizione() -> Vector2:
	var centro := eventi_a_schermo.centro
	var raggio := eventi_a_schermo.raggio
	var dove := centro + Vector2(raggio * 1.3, raggio * 0.55)
	return Vector2(minf(dove.x, size.x - 80.0), minf(dove.y, size.y - 90.0))


func _process(delta: float) -> void:
	for n in _novae:
		n["eta"] += delta
	_novae = _novae.filter(func(n): return n["eta"] < DURATA_DELLA_NOVA)
	if not is_visible_in_tree():
		return
	self_modulate.a = 1.0 - smoothstep(0.0, 0.45, eventi_a_schermo.quanto_dentro if eventi_a_schermo.stella_in_3d else 0.0)
	_tempo += delta
	_dal_fotogramma += delta
	# Negli strati e trasparente: non si disegna.
	if self_modulate.a <= 0.0:
		return
	var adesso := [_c_e(), partita.fase == Partita.Fase.ACCESA, roundi(partita.compagno.verso_la_nova(partita.soglia_della_nova()) * 100.0),
		eventi_a_schermo.centro, eventi_a_schermo.raggio]
	# Si ridisegna quando cambia cio che si vede, e mentre il flusso scorre o una nova brilla.
	var anima := _c_e() and (partita.fase == Partita.Fase.ACCESA or not _novae.is_empty())
	anima = anima and not partita.stella_ferma()
	if adesso != _visto or (anima and (not RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)
			or _dal_fotogramma >= 1.0 / PASSI_AL_SECONDO)):
		_visto = adesso
		_dal_fotogramma = 0.0
		queue_redraw()


## Una nova (o piu, nello stesso passo): il lampo e il guscio sul compagno, e la scritta di cio che ha dato.
func _mostra_la_nova(esito: Dictionary) -> void:
	var grumi := []
	for i in 12:
		grumi.append(randf())
	_novae.append({"eta": 0.0, "grumi": grumi})
	if _novae.size() > 3:
		_novae.pop_front()
	# Le voci nuove con "nuova!" (R-COS-803); il litio come nella striscia degli elementi, con il suo tassello, e le
	# sue copie come i frammenti del Raggio cosmico: una per nova (R-COS-958).
	var parti := []
	var viste := []
	for voce in esito["voci"]:
		if voce in viste:
			continue
		viste.append(voce)
		var nuova: bool = partita.album.copie_di(voce) == esito["voci"].count(voce)
		parti.append(Nomi.voce(voce) + (" · nuova!" if nuova else ""))
	if esito["novae"] > 1:
		parti[0] += " ×%d" % esito["novae"]
	parti.append("%s +%s, +%d %s" % [Nomi.numero("litio"), NumeroGrande.da(esito["litio"]).testo(), esito["novae"],
		"copia" if esito["novae"] == 1 else "copie"])
	# Negli strati il compagno non si vede: la scritta parte dal cielo (R-COS-2400).
	var negli_strati := eventi_a_schermo.stella_in_3d and eventi_a_schermo.quanto_dentro > 0.5
	eventi_a_schermo.scritta("\n".join(parti), eventi_a_schermo.cielo_degli_strati.get_center() if negli_strati
		else posizione() - Vector2(0.0, 30.0), "nova")
	queue_redraw()


# ---------- il disegno ----------

func _draw() -> void:
	if not _c_e():
		return
	var dove := posizione()
	# Il gas passa da una stella all'altra quando quella nuova e nata (R-COS-2412).
	var accesa := partita.fase == Partita.Fase.ACCESA and eventi_a_schermo.nascita > 0.5
	# Il disco sta nel piano dell'orbita, visto quasi di taglio: un'ellisse schiacciata.
	var raggio_del_disco := 46.0
	if partita.compagno.resto == Compagno.STELLA_DI_NEUTRONI:
		_disegna_la_stella_di_neutroni(dove, accesa, raggio_del_disco)
		return
	if partita.compagno.resto in Compagno.DAL_CAPITOLO_5:
		_disegna_il_resto_del_capitolo_5(dove, accesa, raggio_del_disco)
		return
	if accesa:
		_disegna_il_flusso(dove, raggio_del_disco)
		_disegna_il_disco(dove, raggio_del_disco)
	draw_circle(dove, 12.0, Color(C_NANA_BIANCA, 0.3))
	draw_circle(dove, 7.0, C_NANA_BIANCA)
	for n in _novae:
		_disegna_la_nova(dove, n)
	if Compagno.fa_novae(partita.compagno.resto):
		_disegna_la_barra(dove + Vector2(0.0, 38.0))


## La stella di neutroni al posto. Con la stella molto massiccia accesa, la binaria a raggi X: il vento della stella,
## la parte che la stella di neutroni cattura, l'onda d'urto davanti e la scia dietro, i due poli che si accendono a
## turno. Con le altre stelle accese, il filo e il disco come per la nana bianca, senza raggi X. Sotto, una riga.
func _disegna_la_stella_di_neutroni(dove: Vector2, accesa: bool, raggio_del_disco: float) -> void:
	var binaria := EsplosioniDelCapitolo3.binaria(partita)
	if accesa and binaria:
		_disegna_il_vento(dove)
	elif accesa:
		_disegna_il_flusso(dove, raggio_del_disco)
		_disegna_il_disco(dove, raggio_del_disco)
	draw_circle(dove, 10.0, Color(C_STELLA_DI_NEUTRONI, 0.3))
	draw_circle(dove, 5.0, C_STELLA_DI_NEUTRONI)
	if accesa and binaria:
		# I due poli, sull'asse magnetico inclinato: si accendono a turno mentre la stella gira.
		var fase := TAU * _tempo / GIRO_DELLA_PULSAR
		var asse := Vector2.from_angle(-PI / 2.0 + 0.5) * 7.0
		for polo in [0, 1]:
			var luce := maxf(0.0, cos(fase + PI * polo))
			var punto: Vector2 = dove + asse * (1.0 if polo == 0 else -1.0)
			draw_circle(punto, 8.0 + 22.0 * luce, Color(C_RAGGI_X, 0.4 * luce))
			draw_circle(punto, 3.5, Color(C_RAGGI_X.lightened(0.4), 0.5 + 0.5 * luce))
	var riga := "Binaria a raggi X" if binaria else "Binaria: con la stella molto massiccia"
	_scritta_sotto(dove + Vector2(0.0, 38.0), riga)


## La pulsar e il buco nero al posto, dal capitolo 5 (R-COS-283): prendono il gas come gli altri resti, con il filo e
## il disco. La pulsar e una stella di neutroni con i due fasci del faro; il buco nero un'ombra nera con un anello di
## luce, piu forte da un lato, come nello sfondo (R-COS-848, con la sua Licenza). Sotto, una riga sul disco.
func _disegna_il_resto_del_capitolo_5(dove: Vector2, accesa: bool, raggio_del_disco: float) -> void:
	if accesa:
		_disegna_il_flusso(dove, raggio_del_disco)
		_disegna_il_disco(dove, raggio_del_disco)
	if partita.compagno.resto == Compagno.PULSAR:
		var asse := Vector2.from_angle(-PI / 2.0 + 0.5)
		for verso in [1.0, -1.0]:
			var a: Vector2 = asse * verso
			draw_colored_polygon(PackedVector2Array([dove + a * 6.0 + a.orthogonal() * 2.0, dove + a * 34.0 + a.orthogonal() * 7.0,
				dove + a * 34.0 - a.orthogonal() * 7.0, dove + a * 6.0 - a.orthogonal() * 2.0]),
				Color(ColoriDegliOggetti.FASCIO_DELLA_PULSAR, 0.35))
		draw_circle(dove, 10.0, Color(C_STELLA_DI_NEUTRONI, 0.3))
		draw_circle(dove, 5.0, C_STELLA_DI_NEUTRONI)
	else:
		var gas := ColoriDegliOggetti.GAS_DEL_BUCO_NERO
		draw_arc(dove, 9.0, 0.0, TAU, 32, Color(gas[3], 0.55), 3.0)
		draw_arc(dove, 9.0, -0.6, 1.4, 16, gas[4], 4.0)
		draw_circle(dove, 6.5, ColoriDegliOggetti.BUCO_NERO)
	_scritta_sotto(dove + Vector2(0.0, 38.0), "Con un pianeta: " + Nomi.voce(Capitolo5.ATTORNO_A_UNA_PULSAR
		if partita.compagno.resto == Compagno.PULSAR else Capitolo5.ATTORNO_A_DUE_STELLE))


## Il vento della stella: grumi che escono dal bordo in tutte le direzioni e si allontanano; quelli che passano vicino
## alla stella di neutroni piegano verso di lei. Davanti a lei, dalla parte della stella, l'onda d'urto ad arco; dietro,
## dalla parte opposta al moto dell'orbita, la scia.
func _disegna_il_vento(dove: Vector2) -> void:
	var centro := eventi_a_schermo.centro
	var raggio := eventi_a_schermo.raggio
	var verso_lei := (dove - centro).normalized()
	var colore := _colore_del_gas().lightened(0.25)
	for i in 30:
		var f := fmod(_tempo * 0.45 + i * 0.618, 1.0)
		var angolo := verso_lei.angle() + TAU * float(i) / 30.0
		var direzione := Vector2.from_angle(angolo)
		var punto := centro + direzione * raggio * (1.0 + 0.9 * f)
		draw_circle(punto, 3.0 + 3.0 * (1.0 - f), Color(colore, 0.8 * (1.0 - f)))
	# La parte del vento che la stella di neutroni cattura: grumi che partono dal bordo della stella, dalla sua parte,
	# e piegano verso di lei, sempre piu stretti.
	for i in 20:
		var f := fmod(_tempo * 0.6 + i * 0.381, 1.0)
		var scarto := (fmod(i * 0.618, 1.0) - 0.5) * 1.0
		var partenza := centro + Vector2.from_angle(verso_lei.angle() + scarto) * raggio * 0.98
		var controllo := partenza.lerp(dove, 0.5) + verso_lei.orthogonal() * scarto * raggio * 0.3
		var punto := _curva(partenza, controllo, dove, f)
		draw_circle(punto, 5.0 - 2.0 * f, Color(colore, 0.5 + 0.5 * f))
	# L'onda d'urto: un arco davanti, verso la stella.
	draw_arc(dove, 20.0, verso_lei.angle() + PI - 1.1, verso_lei.angle() + PI + 1.1, 16, Color(colore, 0.8), 3.0, true)
	# La scia: dietro, nel verso opposto al moto dell'orbita (l'orbita gira in senso antiorario a schermo).
	var dietro := verso_lei.orthogonal()
	for k in 9:
		var q := float(k + 1) / 9.0
		var punto := dove + dietro * 60.0 * q + verso_lei * 14.0 * q * q
		draw_circle(punto, 6.0 * (1.0 - q) + 2.0, Color(colore, 0.7 * (1.0 - q)))


## Una riga piccola centrata sotto il compagno, dentro la scena.
func _scritta_sotto(dove: Vector2, testo: String) -> void:
	var font := get_theme_default_font()
	var misura := font.get_string_size(testo, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO)
	var x := clampf(dove.x - misura.x / 2.0, 8.0, size.x - misura.x - 8.0)
	var base := Vector2(x, dove.y + font.get_ascent(Stile.CARATTERE_PICCOLO))
	draw_string_outline(font, base, testo, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO, 6, Stile.C_OMBRA)
	draw_string(font, base, testo, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO, Stile.C_INCHIOSTRO)


## Il disco: anelli dal bordo al centro, ognuno piu caldo e piu luminoso di quello fuori.
func _disegna_il_disco(dove: Vector2, r: float) -> void:
	var disco := _colori_del_disco()
	for i in disco.size():
		var quota := 1.0 - float(i) / disco.size()
		var colore: Color = disco[disco.size() - 1 - i]
		colore.a = 0.35 + 0.5 * (1.0 - quota)
		_ellisse(dove, r * quota, r * quota * 0.3, colore)


## Il flusso: dal bordo della stella, dalla parte del compagno, a un punto del bordo del disco, con una curva, perche
## il gas si porta dietro il moto dell'orbita. Dei grumi scorrono lungo la curva; dove arriva, il punto caldo.
func _disegna_il_flusso(dove: Vector2, r: float) -> void:
	var centro := eventi_a_schermo.centro
	var direzione := (dove - centro).normalized()
	var partenza := centro + direzione * eventi_a_schermo.raggio * 0.97
	# Il punto caldo sta sul bordo del disco, dalla parte della stella ma spostato in alto: il flusso gira.
	var arrivo := dove + Vector2(-r * 0.75, -r * 0.3 * 0.65)
	var controllo := partenza.lerp(arrivo, 0.5) + direzione.orthogonal() * -18.0
	var colore := _colore_del_gas()
	var punti := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		punti.append(_curva(partenza, controllo, arrivo, t))
	for i in 12:
		var t := (i + 0.5) / 12.0
		draw_line(punti[i], punti[i + 1], Color(colore, 0.25 + 0.35 * t), 2.0 + 2.0 * t)
	# I grumi di gas che scorrono verso il disco.
	for k in 4:
		var t := fmod(_tempo * 0.35 + k / 4.0, 1.0)
		draw_circle(_curva(partenza, controllo, arrivo, t), 2.0 + 1.5 * t, Color(colore.lightened(0.2), 0.8))
	# Dove arriva attorno a un buco nero e gas suo, del colore del suo disco.
	var punto_caldo: Color = ColoriDegliOggetti.GAS_DEL_BUCO_NERO[4] if partita.compagno.resto == Compagno.BUCO_NERO \
		else C_PUNTO_CALDO
	draw_circle(arrivo, 4.0, Color(punto_caldo, 0.5))
	draw_circle(arrivo, 2.5, punto_caldo)


## I colori del disco, dal centro al bordo. Attorno a un buco nero sono quelli del disco dell'album (R-GEN-520), che
## nella sua lista vanno dal bordo al centro: gli stessi quattro, senza il piu scuro, al contrario.
func _colori_del_disco() -> Array:
	if partita.compagno.resto != Compagno.BUCO_NERO:
		return C_DISCO
	var gas := ColoriDegliOggetti.GAS_DEL_BUCO_NERO.slice(1)
	gas.reverse()
	return gas


## Il colore del gas della stella che si gioca: azzurro per la molto massiccia (R-COS-2093), arancio per le altre.
func _colore_del_gas() -> Color:
	return Stella.COLORI_DELLA_STELLA_AZZURRA[4] if partita.classe == Classi.MOLTO_MASSICCIA else Stella.COLORI_DELLA_STELLA[3]


static func _curva(a: Vector2, b: Vector2, c: Vector2, t: float) -> Vector2:
	return a.lerp(b, t).lerp(b.lerp(c, t), t)


## La nova: un lampo che sale di colpo e si spegne piano, e un guscio di grumi che si allarga ed e sempre piu debole.
func _disegna_la_nova(dove: Vector2, n: Dictionary) -> void:
	var eta: float = n["eta"]
	var quota := eta / DURATA_DELLA_NOVA
	var luce := minf(1.0, eta / SALITA_DELLA_NOVA) if eta < SALITA_DELLA_NOVA \
		else pow(1.0 - (eta - SALITA_DELLA_NOVA) / (DURATA_DELLA_NOVA - SALITA_DELLA_NOVA), 2.0)
	draw_circle(dove, 10.0 + 34.0 * luce, Color(C_LAMPO, 0.25 * luce))
	draw_circle(dove, 6.0 + 16.0 * luce, Color(C_LAMPO, 0.7 * luce))
	# Il guscio: un'ellisse di grumi che cresce in fretta, senza rallentare.
	var raggio := 12.0 + 80.0 * quota
	var grumi: Array = n["grumi"]
	for i in grumi.size():
		var angolo: float = TAU * (i + float(grumi[i]) * 0.6) / grumi.size()
		var punto := dove + Vector2(cos(angolo) * raggio, sin(angolo) * raggio * 0.75)
		draw_circle(punto, 2.5 + 3.0 * grumi[(i + 3) % grumi.size()], Color(C_GUSCIO, 0.7 * (1.0 - quota)))


## La barra sotto il compagno: quanto idrogeno ha preso verso la prossima nova ("Nova: 140 / 200", R-COS-932).
func _disegna_la_barra(dove: Vector2) -> void:
	var larga := 120.0
	var alta := 10.0
	var quota := partita.compagno.verso_la_nova(partita.soglia_della_nova())
	var angolo := dove - Vector2(larga / 2.0, 0.0)
	Stile.disegna_una_barra(self, Rect2(angolo, Vector2(larga, alta)), quota, C_LAMPO.darkened(0.1), Stile.C_BORDO)
	var font := get_theme_default_font()
	# La soglia scende con il nodo Accensione precoce (R-COS-972): 200, 160, 128, 102.
	var testo := "Nova: %d / %d" % [int(partita.compagno.idrogeno_accumulato), int(partita.soglia_della_nova())]
	var misura := font.get_string_size(testo, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO)
	# Centrata sotto la barra, ma dentro la scena.
	var x := clampf(dove.x - misura.x / 2.0, 8.0, size.x - misura.x - 8.0)
	var base := Vector2(x, dove.y + alta + 6.0 + font.get_ascent(Stile.CARATTERE_PICCOLO))
	draw_string_outline(font, base, testo, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO, 6, Stile.C_OMBRA)
	draw_string(font, base, testo, HORIZONTAL_ALIGNMENT_LEFT, -1, Stile.CARATTERE_PICCOLO, Stile.C_INCHIOSTRO)


## Un'ellisse piena, con i due semiassi.
func _ellisse(centro: Vector2, a: float, b: float, colore: Color) -> void:
	var punti := PackedVector2Array()
	for i in 32:
		var angolo := TAU * i / 32.0
		punti.append(centro + Vector2(cos(angolo) * a, sin(angolo) * b))
	draw_colored_polygon(punti, colore)
