class_name SchedaDelNodo
extends RefCounted
## I pezzi del foglio di un nodo dell'albero degli elementi (da R-COS-2011): che cosa dice e in che ordine lo decide la
## logica (PaginaDelNodo), qui si disegna. Il foglio (SchedaNellAlbero) ha in cima la pietra del nodo, poi le righe che
## scorrono e in fondo, fermo e largo quanto il foglio, il bottone. In fondo alle righe i rimandi alla scheda
## dell'elemento nella Tavola o alla voce nell'album.

## Il verde di "ok al reset" e l'arancio chiaro di "mancano 5".
const C_BASTA := Color("#5fd0c4")
const C_MANCA := Color("#ffb36b")

## Quante tacche al massimo stanno con lo spazio pieno tra una e l'altra, e la misura di una tacca.
const TACCA := Vector2(40.0, 12.0)
const SPAZIO_TRA_LE_TACCHE := 8.0


## {"pietra", "righe" e "fondo"} del foglio del nodo "id". "compra" si chiama con l'id quando si preme il bottone; "vai"
## con l'album e la voce di un rimando ("Tavola" e l'elemento per la Tavola).
static func pezzi(p: Partita, id: String, compra: Callable, vai: Callable = Callable()) -> Dictionary:
	var d := PaginaDelNodo.di(p, id)
	return {"pietra": PietraDelNodo.new(p, id), "righe": righe(p, d, vai), "fondo": fondo(d, compra)}


## Le righe che scorrono, dal nome ai rimandi.
static func righe(p: Partita, d: Dictionary, vai: Callable = Callable()) -> Array:
	var lista := []
	if d["nome"] != "":
		lista.append(_al_centro(d["nome"], "TestoPiccolo"))
	lista.append(_al_centro(d["titolo"], "TitoloDelNodo"))
	if d["misura"] != "":
		lista.append(_al_centro(d["misura"], "TestoPiccolo"))
	if not d["valori"].is_empty():
		lista.append(_numeri(d["valori"]))
	if d["livelli"] > 0 and d["noto"]:
		lista.append(_tacche(d["livello"], d["livelli"]))
		lista.append(_al_centro("livello %d di %d" % [d["livello"], d["livelli"]], "TestoPiccolo"))
	if d["perche"] != "":
		lista.append(_al_centro(d["perche"], "RigaDellaFine"))
	for r in d["requisiti"]:
		lista.append(riga_del_requisito(String(r[0]), bool(r[1])))
	if d["al_buio"] > 0:
		lista.append(_al_buio(d["al_buio"]))
		lista.append(_al_centro(PaginaDelNodo.frase_al_buio(d["al_buio"]), "TestoPiccolo"))
	if d["processo"] != "":
		lista.append(_al_centro(d["processo"], "TestoPiccolo"))
	if d["senza_bottone"] != "":
		lista.append(_al_centro(d["senza_bottone"], "RigaDellaFine"))
	for frase in d["altre"]:
		lista.append(_al_centro(frase, "TestoPiccolo"))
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
			colore = C_BASTA if String(scritto["sotto"]).begins_with("ok") else C_MANCA
		Stile.scrivi_nel_bottone(b, scritto["scritta"], scritto["sotto"], -1.0, colore)
		var id: String = d["id"]
		b.pressed.connect(func(): compra.call(id))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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


static func _al_centro(testo_: String, variante: String) -> TestoConTasselli:
	var t := Stile.testo(testo_, variante)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return t


## Il numero di adesso e, se c'e, la freccia e quello di dopo, in celeste come i valori del livello dopo (R-COS-1667). Se sono troppo lunghi per stare sulla stessa riga, la freccia e il
## numero di dopo vanno insieme a capo: una riga piu larga del foglio lo allargherebbe oltre lo schermo.
static func _numeri(valori: Array) -> Control:
	var riga := HFlowContainer.new()
	riga.alignment = FlowContainer.ALIGNMENT_CENTER
	riga.add_theme_constant_override("h_separation", Stile.SPAZIO_TRA_I_NUMERI_DEL_NODO)
	riga.add_theme_constant_override("v_separation", 0)
	if valori.size() == 1:
		riga.add_child(_numero(valori[0]))
		return riga
	riga.add_child(_numero(valori[0], Stile.C_SOTTO_LA_FINE))
	var dopo := HBoxContainer.new()
	dopo.add_theme_constant_override("separation", Stile.SPAZIO_TRA_I_NUMERI_DEL_NODO)
	dopo.add_child(_numero("→", Stile.C_SPENTO))
	dopo.add_child(_numero(valori[1], Stile.C_SECONDO))
	riga.add_child(dopo)
	return riga


## Un numero in grande, in un pezzo solo; senza un colore dato, quello del tema.
static func _numero(testo_: String, colore := Color.TRANSPARENT) -> TestoConTasselli:
	var t := TestoConTasselli.nuovo(testo_, "NumeroDelNodo", TestoConTasselli.Modo.INTERO)
	if colore.a > 0.0:
		t.add_theme_color_override("font_color", colore)
	return t


## Le tacche dei livelli, a punte come le barre: piene quelle comprate, con il solo contorno la prossima, scure le altre.
static func _tacche(livello: int, livelli: int) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.custom_minimum_size.y = TACCA.y + Stile.MARGINE_DELLE_TACCHE_DEL_NODO
	c.draw.connect(func():
		var spazio := SPAZIO_TRA_LE_TACCHE
		var larga := minf(TACCA.x, (c.size.x - spazio * (livelli - 1)) / livelli)
		var x := (c.size.x - larga * livelli - spazio * (livelli - 1)) / 2.0
		for i in livelli:
			var punte := PackedVector2Array(StradaDellaTavola.esagono(Vector2(x + i * (larga + spazio), 2.0),
				Vector2(larga, TACCA.y)))
			c.draw_colored_polygon(punte, Stile.C_SECONDO if i < livello else Stile.C_STRADA)
			if i == livello:
				punte.append(punte[0])
				c.draw_polyline(punte, Stile.C_SECONDO, 2.0, true))
	return c


## I nodi sotto, al buio: tante pietrine scure, al massimo dieci.
static func _al_buio(quanti: int) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.custom_minimum_size.y = Stile.ALTEZZA_DEI_NODI_AL_BUIO
	c.draw.connect(func():
		var n := mini(quanti, 10)
		var passo := 42.0
		var x := (c.size.x - passo * (n - 1)) / 2.0
		for i in n:
			var m := Vector2(x + i * passo, c.size.y / 2.0)
			var punti := PackedVector2Array()
			for k in 6:
				punti.append(m + Vector2.from_angle(TAU * k / 6.0 - PI / 2.0) * 14.0)
			c.draw_colored_polygon(punti, Stile.C_CAVITA_DELL_ALBERO)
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
