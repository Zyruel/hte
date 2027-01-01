class_name SchedaDelNodo
extends RefCounted
## I pezzi del foglio di un nodo dell'albero degli elementi (da R-COS-2336): che cosa dice e in che ordine lo decide la
## logica (PaginaDelNodo), qui si disegna. In testa il cristallo del nodo con il nome e il livello, poi le righe che
## scorrono, tutte a sinistra: le tacche dei livelli, che cosa fa, con il numero di adesso e di dopo, e il resto. In fondo,
## fermo e largo quanto il foglio, il bottone con il prezzo. In fondo alle righe i rimandi alla scheda dell'elemento nella
## Tavola o alla voce nell'album.

## Il verde di "ok al reset".
const C_BASTA := Color("#5fd0c4")

const SPAZIO_TRA_LE_TACCHE := 6.0


## {"testa", "righe" e "fondo"} del foglio del nodo "id". "compra" si chiama con l'id quando si preme il bottone; "vai"
## con l'album e la voce di un rimando ("Tavola" e l'elemento per la Tavola).
static func pezzi(p: Partita, id: String, compra: Callable, vai: Callable = Callable()) -> Dictionary:
	var d := PaginaDelNodo.di(p, id)
	return {"testa": testa(p, d), "righe": righe(p, d, vai), "fondo": fondo(d, compra)}


## Il cristallo com'e nella mappa, il nome (o che cosa fa, per chi un nome non ce l'ha) e il livello.
static func testa(p: Partita, d: Dictionary) -> HBoxContainer:
	var riga := HBoxContainer.new()
	riga.mouse_filter = Control.MOUSE_FILTER_IGNORE
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_TESTA_DELLA_SCHEDA_DEL_NODO)
	riga.add_child(_cristallo(d["id"], AlberoDisegnato.stato_del_nodo(p, d["id"])))
	var scritte := VBoxContainer.new()
	scritte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scritte.alignment = BoxContainer.ALIGNMENT_CENTER
	scritte.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scritte.add_theme_constant_override("separation", 0)
	scritte.add_child(Stile.testo(d["nome"] if d["nome"] != "" else d["titolo"], "TitoloDelNodo"))
	if d["livelli"] > 0 and d["noto"]:
		scritte.add_child(Stile.testo("livello %d di %d" % [d["livello"], d["livelli"]], "TestoPiccolo"))
	riga.add_child(scritte)
	return riga


static func _cristallo(id: String, stato: int) -> Control:
	var c := Control.new()
	var lato := Stile.LATO_DEL_CRISTALLO_NELLA_SCHEDA
	c.custom_minimum_size = Vector2(lato, lato)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var mezzo := c.size / 2.0
		NodiDellaDiscesa.disegna(c, id, stato, mezzo, lato * 0.42)
		if stato != AlberoDisegnato.Stato.DA_SCOPRIRE and SolidiDellAlbero.numero(id) > 0:
			ScritteDellaDiscesa.disegna_il_numero(c, id, stato, mezzo, lato * 0.42))
	return c


## Le righe che scorrono, dalle tacche ai rimandi.
static func righe(p: Partita, d: Dictionary, vai: Callable = Callable()) -> Array:
	var lista := []
	if d["livelli"] > 0 and d["noto"]:
		lista.append(_tacche(d["livello"], d["livelli"]))
	if d["nome"] != "":
		lista.append(Stile.testo(d["titolo"], "RigaDellaFine"))
	if not d["valori"].is_empty():
		lista.append(_numeri(d["misura"], d["valori"]))
	elif d["misura"] != "":
		lista.append(Stile.testo(d["misura"], "TestoPiccolo"))
	if d["perche"] != "":
		lista.append(Stile.testo(d["perche"], "RigaDellaFine"))
	# L'interruttore di un automatismo comprato (R-COS-2280).
	if d["id"] in Automatismi.NODI_CON_INTERRUTTORE and p.albero.livello(d["id"]) > 0:
		lista.append(Interruttore.new(p, d["id"]))
	for r in d["requisiti"]:
		lista.append(riga_del_requisito(String(r[0]), bool(r[1])))
	if d["al_buio"] > 0:
		lista.append(_al_buio(d["al_buio"]))
		lista.append(Stile.testo(PaginaDelNodo.frase_al_buio(d["al_buio"]), "TestoPiccolo"))
	if d["processo"] != "":
		lista.append(Stile.testo(d["processo"], "TestoPiccolo"))
	if d["senza_bottone"] != "":
		lista.append(Stile.testo(d["senza_bottone"], "RigaDellaFine"))
	for frase in d["altre"]:
		lista.append(Stile.testo(frase, "TestoPiccolo"))
	if d["noto"] and vai.is_valid():
		for r in rimandi(p, d["id"]):
			var b := Stile.bottone(r[2])
			var album: String = r[0]
			var voce: String = r[1]
			b.pressed.connect(func(): vai.call(album, voce))
			lista.append(b)
	return lista


## Il bottone in fondo al foglio, o niente per un nodo che non si compra.
static func fondo(d: Dictionary, compra: Callable) -> Button:
	var scritto: Dictionary = d["bottone"]
	if scritto.is_empty():
		return null
	var b: Button
	if scritto["veste"] == PaginaDelNodo.COMPLETO:
		b = Stile.riquadro_del_bottone(true)
		Stile.scrivi_nel_bottone(b, scritto["scritta"], "")
		b.get_meta("sopra").add_theme_color_override("font_color", C_BASTA)
	else:
		b = Stile.bottone_a_due_righe()
		BottoneAFacce.vesti(b, BottoneAFacce.Veste.ARANCIO if scritto["veste"] == PaginaDelNodo.ARANCIO
			else BottoneAFacce.Veste.BLU)
		b.disabled = not scritto["acceso"]
		var colore := Color(0, 0, 0, 0)
		if not scritto["acceso"]:
			colore = C_BASTA if String(scritto["sotto"]).begins_with("ok") else Stile.C_SPENTO
		Stile.scrivi_nel_bottone(b, scritto["scritta"], scritto["sotto"], -1.0, colore)
		var id: String = d["id"]
		b.pressed.connect(func(): compra.call(id))
		if scritto["acceso"]:
			b.get_meta("sopra").add_theme_font_size_override("font_size", Stile.CARATTERE_DEL_PREZZO_DEL_NODO)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.y = Stile.ALTEZZA_DEL_BOTTONE_DEL_NODO
	return b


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


## Che cosa dice il numero, a sinistra, e a destra il numero di adesso, la freccia e quello di dopo, nell'oro di cio che un
## acquisto da (R-COS-1667). Se non ci stanno insieme i numeri vanno a capo.
static func _numeri(misura: String, valori: Array) -> Control:
	var riga := HFlowContainer.new()
	riga.add_theme_constant_override("h_separation", Stile.SPAZIO_TRA_I_NUMERI_DEL_NODO)
	riga.add_theme_constant_override("v_separation", 0)
	if misura != "":
		var scritta := TestoConTasselli.nuovo(misura.left(1).to_upper() + misura.substr(1), "RigaDellaFine",
			TestoConTasselli.Modo.INTERO)
		scritta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		riga.add_child(scritta)
	var numeri := HBoxContainer.new()
	numeri.add_theme_constant_override("separation", Stile.SPAZIO_TRA_I_NUMERI_DEL_NODO)
	numeri.add_child(_numero(valori[0]))
	if valori.size() > 1:
		numeri.add_child(_numero("→", Stile.C_SPENTO))
		numeri.add_child(_numero(valori[1], Stile.C_SECONDO))
	riga.add_child(numeri)
	return riga


## Un numero in grande, in un pezzo solo; senza un colore dato, quello del tema.
static func _numero(testo_: String, colore := Color.TRANSPARENT) -> TestoConTasselli:
	var t := TestoConTasselli.nuovo(testo_, "NumeroDelNodo", TestoConTasselli.Modo.INTERO)
	if colore.a > 0.0:
		t.add_theme_color_override("font_color", colore)
	return t


## Le tacche dei livelli, da un lato all'altro: a facce d'oro quelle comprate, blu le altre.
static func _tacche(livello: int, livelli: int) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.custom_minimum_size.y = Stile.ALTEZZA_DELLE_TACCHE_DEL_NODO
	c.draw.connect(func():
		var larga := (c.size.x - SPAZIO_TRA_LE_TACCHE * (livelli - 1)) / livelli
		if larga <= 0.0:
			return
		for i in livelli:
			var tinta := Stile.C_SECONDO if i < livello else Stile.C_BOTTONE_BLU
			var r := Rect2(i * (larga + SPAZIO_TRA_LE_TACCHE), 0.0, larga, c.size.y)
			c.draw_rect(r, tinta)
			# Una faccia piu chiara di sbieco: la tacca e una pietra, non una riga piatta.
			c.draw_colored_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y),
				Vector2(r.position.x + larga * 0.3, r.end.y), Vector2(r.position.x, r.end.y)]), tinta.lightened(0.14)))
	return c


## I nodi sotto, al buio: tante pietrine scure, al massimo dieci.
static func _al_buio(quanti: int) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.custom_minimum_size.y = Stile.ALTEZZA_DEI_NODI_AL_BUIO
	c.draw.connect(func():
		var n := mini(quanti, 10)
		var passo := 42.0
		var x := 15.0
		for i in n:
			var m := Vector2(x + i * passo, c.size.y / 2.0)
			var punti := PackedVector2Array()
			for k in 6:
				punti.append(m + Vector2.from_angle(TAU * k / 6.0 - PI / 2.0) * 14.0)
			c.draw_colored_polygon(punti, Stile.C_NOTTE)
			punti.append(punti[0])
			c.draw_polyline(punti, Stile.C_BORDO, 2.0, true))
	return c


## Un requisito con la spunta verde se c'e; se manca un cerchio vuoto, e il testo spento.
static func riga_del_requisito(testo_: String, c_e: bool) -> HBoxContainer:
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", Stile.SPAZIO_NEL_REQUISITO)
	var segno := Control.new()
	segno.custom_minimum_size = Vector2.ONE * Stile.LATO_DEL_SEGNO_DEL_REQUISITO
	segno.mouse_filter = Control.MOUSE_FILTER_IGNORE
	segno.draw.connect(func():
		if c_e:
			Stile.disegna_spunta(segno, segno.size / 2.0, 9.0)
		else:
			segno.draw_arc(segno.size / 2.0, 8.0, 0.0, TAU, 20, Stile.C_SPENTO, 2.0))
	riga.add_child(segno)
	var t := Stile.testo(testo_, "RigaDellaFine")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not c_e:
		t.add_theme_color_override("font_color", Stile.C_SPENTO)
	riga.add_child(t)
	return riga
