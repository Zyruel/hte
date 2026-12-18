class_name SchedaDelNodo
extends RefCounted
## La scheda di un nodo dell'albero degli elementi, al tocco (prompt 92): si apre nella finestra comune, con la X, il tocco
## fuori e il gesto indietro (R-GEN-338, R-GEN-354; scelta di design "Finestra comune", con il motivo "Un modo solo").
## Dall'alto: il nome e sotto il tipo e il livello, fermi (R-GEN-339); il perche; l'effetto; i requisiti, ognuno con la
## spunta; il prossimo acquisto, con il bottone a destra (R-GEN-343); i rimandi alla scheda dell'elemento nella Tavola o
## alla voce nell'album (scelta di design: nella scheda il nome, l'acquisto, l'effetto e i rimandi). Un nodo da scoprire dice
## solo i requisiti, senza il nome e il perche (R-COS-1443). Il bottone compra solo al reset (R-COS-446): durante la run
## un riquadro spento dice il costo e se la metallicita dopo il reset lo paga (R-COS-837); al reset dice "Compra" e il
## costo, o quanto manca (R-COS-838); al massimo la spunta "Completo" (R-COS-839).
##
## Qui si scrive: se si compra e quanto manca lo dice la logica (Partita, R-GEN-327).

## Il verde di "ok al reset" e l'arancio chiaro di "mancano 5".
const C_BASTA := Color("#5fd0c4")
const C_MANCA := Color("#ffb36b")


## Le righe della finestra: il titolo e il sottotitolo prima, fermi; poi il resto, che scorre. "compra" si chiama con
## l'id quando si preme Compra; "vai" con l'album e la voce di un rimando ("Tavola" e l'elemento per la Tavola).
static func righe(p: Partita, id: String, compra: Callable, vai: Callable = Callable()) -> Array:
	var n := Albero.nodo_dell_albero(id)
	var noto := p.nodo_noto(id)
	var righe_ := []
	righe_.append(Stile.testo(Nomi.nodo(String(n["nome"])) if noto else "?", "Titolo"))
	var sotto := Stile.testo(sottotitolo(p, id), "TestoPiccolo")
	sotto.add_theme_color_override("font_color", Stile.C_SPENTO)
	righe_.append(sotto)
	if noto:
		var perche := TestiDellAlbero.perche(id)
		if perche != "":
			righe_.append(Stile.testo(Nomi.nel_testo(perche)))
		# Un nodo con piu livelli dice il valore di adesso e quello del livello dopo (R-COS-1667).
		# I numeri si calcolano sull'albero della partita, con gli elementi comprati (R-COS-1667).
		var effetto := (Nomi.effetto_del_nodo(Albero.effetto_del_nodo(id, p.albero.livello(id), p.albero))
			if Albero.di_oggi(id) else Nomi.effetto_del_nodo(TestiDellAlbero.effetto(id)))
		if effetto != "":
			righe_.append(Stile.sezione("Effetto"))
			righe_.append(Stile.testo(effetto))
		# Un elemento dice che cosa da alla stella dopo, o il suo ruolo vero se e del tronco (R-COS-1658, R-COS-1678).
		var dopo := TestiDellAlbero.nella_stella_dopo(id)
		if dopo != "":
			righe_.append(Stile.sezione("Nella stella dopo"))
			righe_.append(Stile.testo(Nomi.nel_testo(dopo)))
	var requisiti := p.requisiti_del_nodo(id)
	if not requisiti.is_empty():
		righe_.append(Stile.sezione("Requisiti"))
		for r in requisiti:
			righe_.append(riga_del_requisito(Nomi.nel_testo(String(r[0])), bool(r[1])))
	righe_.append(_acquisto(p, id, compra))
	if noto and vai.is_valid():
		for r in rimandi(p, id):
			var b := Stile.bottone(r[2])
			var album: String = r[0]
			var voce: String = r[1]
			b.pressed.connect(func(): vai.call(album, voce))
			righe_.append(b)
	return righe_


## I rimandi di un nodo: [album, voce, scritta del bottone]. Un elemento rimanda alla sua scheda nella Tavola, quando la
## Tavola lo mostra; un nodo che ha una voce con il suo nome (un resto, un evento) alla voce nell'album, quando il
## giocatore ce l'ha.
static func rimandi(p: Partita, id: String) -> Array:
	var n := Albero.nodo_dell_albero(id)
	var lista := []
	if n["tipo"] == "Elemento":
		var elemento := "azoto" if id == "cno" else id
		if p.album.elemento_visibile(elemento):
			lista.append(["Tavola", elemento, "Nella Tavola"])
	var voce := p.album.dati_della_voce(String(n["nome"]))
	if voce.has("album") and p.album.copie_di(String(n["nome"])) >= 1:
		lista.append([String(voce["album"]), String(n["nome"]), "Nell'album %s" % voce["album"]])
	return lista


## Sotto il nome: il tipo del nodo e il livello, "Potenziamento · 2 di 3" (R-COS-840); un nodo da scoprire "Da scoprire".
static func sottotitolo(p: Partita, id: String) -> String:
	if not p.nodo_noto(id):
		return "Da scoprire"
	var n := Albero.nodo_dell_albero(id)
	var l := p.albero.livello(id)
	var massimo := Albero.livello_massimo(id)
	var livello := ("%d di %d" % [l, massimo]) if massimo > 1 else ("Comprato" if l > 0 else "Una volta sola")
	if n.get("aperto_dall_inizio", false) or n.get("si_apre_giocando", false):
		livello = "Aperto" if l > 0 else ("Pronto" if AlberoDegliElementi.pronto(p.albero, id) else "Si apre giocando")
	return "%s · %s" % [String(n["tipo"]), livello]


## Un requisito con la spunta verde se c'e; se manca un cerchio vuoto, e il testo spento.
static func riga_del_requisito(testo_: String, c_e: bool) -> HBoxContainer:
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", 10)
	var segno := Control.new()
	segno.custom_minimum_size = Vector2(32.0, 32.0)
	segno.mouse_filter = Control.MOUSE_FILTER_IGNORE
	segno.draw.connect(func():
		if c_e:
			Stile.disegna_spunta(segno, segno.size / 2.0, 9.0)
		else:
			segno.draw_arc(segno.size / 2.0, 8.0, 0.0, TAU, 20, Stile.C_SPENTO, 2.0))
	riga.add_child(segno)
	var t := Stile.testo(testo_)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not c_e:
		t.add_theme_color_override("font_color", Stile.C_SPENTO)
	riga.add_child(t)
	return riga


## La riga del prossimo acquisto: a sinistra che cosa costa, a destra il bottone o il riquadro al suo posto.
static func _acquisto(p: Partita, id: String, compra: Callable) -> HBoxContainer:
	var riga := HBoxContainer.new()
	var n := Albero.nodo_dell_albero(id)
	var a_sinistra := Stile.testo(testo_dell_acquisto(p, id))
	a_sinistra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga.add_child(a_sinistra)
	# Un nodo del tronco pronto si prende con un tocco, gratis (R-COS-1677): il bottone Prendi.
	if AlberoDegliElementi.pronto(p.albero, id):
		var prendi := Stile.bottone_a_due_righe(true)
		Stile.scrivi_nel_bottone(prendi, "Prendi", "gratis")
		prendi.pressed.connect(func(): compra.call(id))
		riga.add_child(prendi)
		return riga
	# Un nodo del tronco non si compra: si apre giocando (R-COS-1449), e la riga dice solo questo.
	if n.get("aperto_dall_inizio", false) or n.get("si_apre_giocando", false):
		return riga
	var c := p.albero.costo(id)
	if c < 0:
		var fatto := Stile.riquadro_del_bottone(true)
		Stile.scrivi_nel_bottone(fatto, "Completo", "", -1.0)
		fatto.get_meta("sopra").add_theme_color_override("font_color", C_BASTA)
		riga.add_child(fatto)
		return riga
	var mancano := p.mancano_per_il_nodo(id)
	if p.puo_comprare_nodo(id):
		var b := Stile.bottone_a_due_righe(true)
		Stile.scrivi_nel_bottone(b, "Compra", str(c))
		b.pressed.connect(func(): compra.call(id))
		riga.add_child(b)
		return riga
	var spento := Stile.riquadro_del_bottone()
	if not p.nodo_aperto(id):
		Stile.scrivi_nel_bottone(spento, str(c), "requisiti")
	elif not p.al_reset:
		Stile.scrivi_nel_bottone(spento, str(c), "ok al reset" if mancano == 0 else "mancano %d" % mancano, -1.0,
			C_BASTA if mancano == 0 else C_MANCA)
	else:
		Stile.scrivi_nel_bottone(spento, str(c), "mancano %d" % mancano, -1.0, C_MANCA)
	riga.add_child(spento)
	return riga


## Il testo a sinistra del bottone: il costo del prossimo acquisto, o perche non si compra ora.
static func testo_dell_acquisto(p: Partita, id: String) -> String:
	var n := Albero.nodo_dell_albero(id)
	if n.get("aperto_dall_inizio", false):
		return "Aperto dall'inizio."
	if AlberoDegliElementi.pronto(p.albero, id):
		return "Pronto: si prende con un tocco."
	if n.get("si_apre_giocando", false):
		return "Aperto giocando." if AlberoDegliElementi.aperto(p.albero, id) else "Si apre giocando, con le prime stelle."
	var c := p.albero.costo(id)
	if c < 0:
		return "Tutti i livelli comprati."
	if not p.nodo_aperto(id):
		return "Prossimo acquisto: %d di metallicità, quando ci sono i requisiti." % c
	if not p.al_reset:
		return "Prossimo acquisto: %d di metallicità. Si compra al reset." % c
	return "Prossimo acquisto: %d di metallicità." % c
