class_name SchermataAlbum
extends Schermata
## La schermata Album: l'elenco degli album oltre a Elementi, che e la Tavola e ha la sua voce nella
## barra (R-COS-763); ogni album con la sua barra (R-COS-841) e il valore del suo bonus (R-COS-842), e
## quelli chiusi in righe basse con il lucchetto (R-COS-843). Dentro un album le caselle, quattro per riga
## e divise per capitolo (R-COS-748), con la voce in grande, i pallini degli strati e le copie (R-COS-844).
## La scheda di una voce ha sei blocchi (R-GEN-355). Lo stato lo legge da logica/album.gd.
##
## La schermata ha tre viste, una alla volta: l'elenco, un album, una voce. Si torna indietro con
## la freccia in alto o con il gesto indietro di Android (R-GEN-354).

const D := preload("res://logica/dati_degli_album.gd")

## Mandato dal blocco F di una scheda: principale.gd apre la scheda dell'elemento nella Tavola.
signal apri_elemento(elemento: String)

## Che cosa si vede: "" e l'elenco, altrimenti il nome dell'album; "voce" e la voce aperta.
var album_aperto := ""
var voce_aperta := ""
## L'immagine della voce aperta (ImmagineDellaVoce.nella_scheda) e di quale voce e: si tiene quando la scheda si
## ridisegna, cosi il modello non si ricostruisce a ogni copia che arriva.
var _immagine: Control
var _immagine_di := ""
var _firma := ""


func costruisci() -> void:
	titolo.text = "Album"


## Quando si riapre dalla barra la schermata torna all'elenco.
func torna_all_elenco() -> void:
	album_aperto = ""
	voce_aperta = ""
	_firma = ""


## Il gesto indietro (R-GEN-354): dalla voce all'album, dall'album all'elenco. Falso se non c'e niente
## da cui tornare.
func indietro() -> bool:
	if voce_aperta != "":
		_vai(album_aperto, "")
		return true
	if album_aperto != "":
		_vai("", "")
		return true
	return false


## Apre la scheda di una voce: dal blocco F della scheda di un elemento.
func apri_la_voce(album: String, voce: String) -> void:
	_vai(album, voce)


func aggiorna() -> void:
	# Si ridisegna solo se cambia qualcosa: le copie, la vista.
	var firma := "%s|%s|%s|%s|%s|%d" % [album_aperto, voce_aperta, partita.album.copie, partita.album.falliti,
		partita.album.coda, partita.numero_run]
	if firma == _firma:
		return
	_firma = firma
	if is_instance_valid(_immagine) and _immagine.get_parent() != null:
		_immagine.get_parent().remove_child(_immagine)
	Stile.svuota(corpo)
	if voce_aperta != "":
		_disegna_la_voce()
	elif album_aperto != "":
		_disegna_l_album()
	else:
		_disegna_l_elenco()


func _vai(album: String, voce: String) -> void:
	album_aperto = album
	voce_aperta = voce
	_firma = ""
	aggiorna()
	torna_in_cima()


## La testa di un album o di una scheda (blocco A): la freccia indietro e dove si e.
func _testa(dove: String, album: String) -> HBoxContainer:
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", 12)
	var b := Stile.bottone_indietro()
	b.pressed.connect(func(): _vai(album, ""))
	riga.add_child(b)
	var d := Stile.testo(dove, "TestoPiccolo")
	d.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga.add_child(d)
	return riga


# ---------- l'elenco degli album ----------

func _disegna_l_elenco() -> void:
	titolo.text = "Album"
	accanto_al_titolo.text = "capitolo %d" % partita.capitolo()
	var chiusi := []
	for a in D.ALBUM:
		var nome: String = a["nome"]
		# Elementi e la Tavola, che ha il suo bottone nella barra: non sta nell'elenco.
		if nome == "Elementi":
			continue
		if not partita.album.aperto(nome):
			chiusi.append(a)
			continue
		corpo.add_child(_riga_dell_album(nome))
	# Gli album chiusi in fondo, in righe basse con il capitolo che li apre (R-COS-763, R-COS-843).
	if not chiusi.is_empty():
		corpo.add_child(Stile.sezione("Ancora chiusi"))
		var righe := []
		for a in chiusi:
			righe.append(Stile.riga_chiusa(a["nome"], a["breve"]))
		corpo.add_child(Stile.riquadro_delle_righe_chiuse(righe))


## La riga di un album aperto: il nome, le voci ottenute, la barra e il bonus con il suo valore
## (R-COS-841, R-COS-842). Tutta la riga e un bottone, che apre l'album.
func _riga_dell_album(nome: String) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	var colonna := VBoxContainer.new()
	colonna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	colonna.offset_left = 18
	colonna.offset_right = -18
	colonna.offset_top = 14
	colonna.offset_bottom = -14
	colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colonna.add_theme_constant_override("separation", 8)
	var testa := HBoxContainer.new()
	var n := Stile.testo(nome)
	n.modo = TestoConTasselli.Modo.INTERO
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	testa.add_child(n)
	var ottenute := _ottenute(nome)
	var tutte := _tutte(nome)
	var pieno := ottenute >= tutte
	var conto := Stile.testo("%d / %d%s  ›" % [ottenute, tutte, " completo" if pieno else ""], "TestoPiccolo")
	conto.modo = TestoConTasselli.Modo.INTERO
	if pieno:
		conto.add_theme_color_override("font_color", Stile.C_SECONDO)
	testa.add_child(conto)
	colonna.add_child(testa)
	colonna.add_child(Stile.barra_sottile(float(ottenute) / maxf(tutte, 1.0)))
	var bonus := _bonus_in_breve(nome)
	if bonus != "":
		colonna.add_child(Stile.testo(bonus, "TestoPiccolo"))
	for c in colonna.get_children():
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(colonna)
	colonna.minimum_size_changed.connect(func():
		b.custom_minimum_size.y = maxf(colonna.get_combined_minimum_size().y + 28.0, Stile.MISURA_DEL_TOCCO))
	b.pressed.connect(func(): _vai(nome, ""))
	return b


func _ottenute(album: String) -> int:
	return partita.album.voci_dell_album(album).filter(
		func(v): return partita.album.visibile(v["nome"])).size()


## Le voci dei capitoli aperti (R-COS-841): quelle di un capitolo non ancora aperto non contano.
func _tutte(album: String) -> int:
	return D.VOCI.filter(func(v): return v["album"] == album and v["capitolo"] <= partita.capitolo()).size()


## Il valore del bonus di un album adesso, in tempo di gioco (R-COS-842). I numeri li da la logica.
func _bonus_in_breve(album: String) -> String:
	match album:
		"Isotopi":
			return "offline: un'ora via vale %s di run" % _durata(partita.album.secondi_di_run_per_ora_via())
		"Destini stellari":
			return "accrescimento ×%s dalla run dopo" % ("%.2f" % partita.album.bonus_destini()).replace(".", ",")
		"Galassia":
			# I metalli trattenuti con gli strati di adesso, che valgono dal reset dopo (R-COS-585, R-COS-1315).
			return "metalli trattenuti: metallicità del reset ×%s" % ("%.2f" % Capitolo4.metalli_trattenuti(
				partita.album.strati_dell_album("Galassia"))).replace(".", ",")
	return ""


## Una durata in minuti e secondi, "1 min 56 s".
static func _durata(secondi: float) -> String:
	var s := roundi(secondi)
	if s < 60:
		return "%d s" % s
	return "%d min %d s" % [s / 60, s % 60] if s % 60 != 0 else "%d min" % (s / 60)


# ---------- un album: le caselle per capitolo ----------

func _disegna_l_album() -> void:
	titolo.text = album_aperto
	accanto_al_titolo.text = "%d / %d" % [_ottenute(album_aperto), _tutte(album_aperto)]
	corpo.add_child(_testa("Album", ""))
	# Il censimento galattico, in cima all'album Galassia, sopra la legenda e le caselle (R-COS-1313).
	if album_aperto == "Galassia":
		corpo.add_child(_riquadro_del_censimento())
	# Una legenda sola, in cima (R-COS-844).
	var legenda := HBoxContainer.new()
	legenda.add_theme_constant_override("separation", 10)
	legenda.add_child(Stile.pallini(1, 1, 6.0))
	legenda.add_child(Stile.testo("strato aperto", "TestoPiccolo"))
	var spazio := Control.new()
	spazio.custom_minimum_size.x = 20
	legenda.add_child(spazio)
	legenda.add_child(Stile.testo("×N copie", "TestoPiccolo"))
	for c in legenda.get_children():
		c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		# In una riga orizzontale un testo che va a capo si stringe: qui resta su una riga.
		if c is TestoConTasselli:
			c.modo = TestoConTasselli.Modo.INTERO
	corpo.add_child(legenda)
	for capitolo in range(0, partita.capitolo() + 1):
		var voci := partita.album.voci_dell_album(album_aperto).filter(func(v): return v["capitolo"] == capitolo)
		if voci.is_empty():
			continue
		corpo.add_child(Stile.sezione(_nome_del_capitolo(capitolo)))
		var griglia := GridContainer.new()
		griglia.columns = 4
		griglia.add_theme_constant_override("h_separation", 8)
		griglia.add_theme_constant_override("v_separation", 8)
		for v in voci:
			griglia.add_child(_casella(v))
		corpo.add_child(griglia)
	# I capitoli non ancora aperti: una riga bassa per capitolo, con le voci che mancano (R-COS-748, R-COS-843). Un
	# capitolo aperto di cui il prototipo non ha ancora tutte le voci (il capitolo 3, prompt 78) ha la riga con le voci
	# che arrivano piu avanti (R-GEN-356, R-COS-942).
	var righe := []
	for chiuso in D.VOCI_DEI_CAPITOLI_CHIUSI.get(album_aperto, []):
		var numero := int(chiuso[0].trim_prefix("Capitolo ")) if chiuso[0].begins_with("Capitolo ") else Finale.CAPITOLO
		if numero > partita.capitolo():
			righe.append(Stile.riga_chiusa(chiuso[0], "mancano %d voci" % chiuso[1]))
			continue
		var nel_prototipo := D.VOCI.filter(func(v): return v["album"] == album_aperto and v["capitolo"] == numero).size()
		if chiuso[1] > nel_prototipo:
			var dopo: int = chiuso[1] - nel_prototipo
			righe.append(Stile.riga_chiusa(chiuso[0], ("%d voce arriva" if dopo == 1 else "%d voci arrivano") % dopo + " più avanti"))
	if not righe.is_empty():
		corpo.add_child(Stile.riquadro_delle_righe_chiuse(righe))
	_aggiungi_il_bonus(album_aperto, "")


## Il censimento galattico (R-COS-1313, R-COS-1314): una riga per parte, con il nome nel suo colore e la massa del
## contatore su quella dell'ultima tacca; la linea a tacche; sotto, la classe che la nutre e la prossima copia.
func _riquadro_del_censimento() -> PanelContainer:
	var r := Stile.riquadro("Censimento galattico", "masse solari", true)
	var copie_di := func(v): return partita.album.copie_di(v)
	for parte in Censimento.PARTI:
		var c: float = partita.censimento.contatori[parte]
		var tacche := Censimento.tacche(parte)
		var testa := HBoxContainer.new()
		var nome := Stile.testo(Censimento.PARTI[parte]["nome"])
		nome.modo = TestoConTasselli.Modo.INTERO
		nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nome.add_theme_color_override("font_color", Stile.colore_della_parte(parte))
		testa.add_child(nome)
		var quanto := Stile.testo("%s / %d" % [Stile.decimale(c), int(tacche[-1]["soglia"])], "TestoPiccolo")
		quanto.modo = TestoConTasselli.Modo.INTERO
		testa.add_child(quanto)
		r.get_child(0).add_child(testa)
		r.get_child(0).add_child(LineaDelCensimento.nuova(parte, c,
			tacche.map(func(t): return int(copie_di.call(t["voce"])) >= int(t["copia"]))))
		var classe := String(Classi.profilo(Censimento.PARTI[parte]["classe"])["nome"]).to_lower()
		var p := partita.censimento.prossima(parte, copie_di)
		var dopo := "tutte le voci allo strato 2"
		if not p.is_empty():
			var quale := Nomi.voce(p["voce"]) + (", strato 2" if int(p["copia"]) == 3 else "")
			dopo = "prossima: %s, %s" % [quale, "al prossimo reset" if p["guadagnata"] else "a %d" % int(p["soglia"])]
		Stile.riga(r, "dalla %s · %s" % [classe, dopo])
	return r


## La casella di una voce: la voce in grande, sotto i pallini degli strati e le copie (R-COS-844).
func _casella(v: Dictionary) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, 132)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_contents = true
	b.focus_mode = Control.FOCUS_NONE
	var colonna := VBoxContainer.new()
	colonna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	colonna.offset_left = 6
	colonna.offset_right = -6
	colonna.alignment = BoxContainer.ALIGNMENT_CENTER
	colonna.add_theme_constant_override("separation", 8)
	colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nome: String = v["nome"]
	var c := partita.album.copie_di(nome)
	if partita.album.visibile(nome):
		var voce := Nomi.voce(nome)
		# Un isotopo ha il tassello: in grande. Una voce con un nome lo scrive piu piccolo, che vada a capo:
		# anche un nome descrittivo, che e lungo (R-GEN-150).
		var isotopo := Nomi.solo_un_tassello(voce)
		var grande := Stile.testo(voce, "Titolo" if isotopo else "TestoPiccolo")
		grande.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if not isotopo:
			grande.add_theme_color_override("font_color", Stile.C_INCHIOSTRO)
		else:
			grande.modo = TestoConTasselli.Modo.INTERO
		colonna.add_child(grande)
		var sotto := HBoxContainer.new()
		sotto.alignment = BoxContainer.ALIGNMENT_CENTER
		sotto.add_child(Stile.pallini(partita.album.strati_di(nome), 3, 5.0))
		var copie := Stile.testo("×%d" % c, "TestoPiccolo")
		copie.modo = TestoConTasselli.Modo.INTERO
		sotto.add_child(copie)
		for x in sotto.get_children():
			x.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		colonna.add_child(sotto)
	else:
		# La sagoma con l'indizio (R-GEN-158, R-GEN-159): la casella dice solo "?"; con l'istruzione
		# esplicita dice anche la via. Una voce in coda (R-COS-559) e ancora una sagoma.
		var testo := "?"
		if partita.album.istruzione_visibile(nome, partita.numero_run - 1):
			var tipo := {"rara": "rara · reset", "reset": "reset", "elemento": "produzione", "evento": "evento",
				"condizione": "reset · condizione", "produzione": "produzione", "traguardo": "traguardo",
				"innesco_mancato": "nube troppo piccola", "censimento": "censimento", "soglia": "traguardo",
				"sole": "run del Sole", "ragnatela": "ragnatela", "banco": "banco", "finale": "finale"}
			testo = "?\n%s" % tipo.get(v["via"], "")
		var t := Stile.testo(testo, "TestoPiccolo")
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		colonna.add_child(t)
	for x in colonna.get_children():
		x.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(colonna)
	b.pressed.connect(func(): _vai(album_aperto, nome))
	return b


## Il bonus dell'album con il suo valore, in fondo all'album (R-COS-842) o nel blocco E di una scheda.
func _aggiungi_il_bonus(album: String, voce: String) -> void:
	var valore := _bonus_in_breve(album)
	if valore == "":
		return
	var r := Stile.riquadro_semplice()
	var spiega := {"Isotopi": "Ogni strato aperto alza il guadagno offline.",
		"Destini stellari": "Ogni strato aperto fa crescere più in fretta l'accrescimento.",
		"Galassia": "Ogni strato aperto trattiene più metalli: il reset dà più metallicità."}
	r[1].add_child(Stile.testo("Bonus dell'album %s" % album))
	var riga := "%s Album: %d strati, %s." % [spiega.get(album, ""), partita.album.strati_dell_album(album), valore]
	if voce != "":
		riga = "Questa voce: %d strati. %s" % [partita.album.strati_di(voce), riga]
	r[1].add_child(Stile.testo(riga, "TestoPiccolo"))
	corpo.add_child(r[0])


# ---------- una sagoma: l'indizio, poi l'istruzione esplicita (R-GEN-159) ----------

func _disegna_la_sagoma(v: Dictionary) -> void:
	titolo.text = "Sagoma"
	accanto_al_titolo.text = ""
	var nome: String = v["nome"]
	var p := Stile.riquadro("Indizio", "", false)
	# L'indizio scientifico: quello scritto apposta per la sagoma (testi_degli_album.gd), o per le voci che
	# non lo hanno ancora il campo "Perche e interessante" della voce nei documenti. Dove manca, la riga non
	# c'e (R-GEN-356).
	var indizio := Album.indizio_di(v)
	if indizio != "":
		Stile.riga(p, Nomi.nel_testo(indizio))
	# Una voce che non esiste ancora nell'universo (la nana nera, R-COS-039): la casella lo dice, sotto
	# l'indizio, e non ha istruzione. Prima dei testi (passo 7b) questa frase era il suo indizio.
	if v["via"] == "non_esiste" and partita.album.copie_di(nome) == 0:
		Stile.riga(p, "Non esiste ancora: nessuna nana bianca ha avuto il tempo di spegnersi.")
		corpo.add_child(p)
		return
	if indizio != "":
		corpo.add_child(p)
	if partita.album.copie_di(nome) > 0:
		# Ottenuta, ma la sua casella aspetta il turno: 3 caselle nuove per run (R-COS-559).
		var coda := Stile.riquadro("In arrivo", "", false)
		Stile.riga(coda, "È già tua: la sua casella si mostra nelle prossime run, tre caselle nuove per run.")
		corpo.add_child(coda)
		return
	var reset_fatti := partita.numero_run - 1
	var tentativi := partita.album.tentativi_a_vuoto(nome, reset_fatti)
	if not partita.album.istruzione_visibile(nome, reset_fatti):
		var attesa := Stile.riquadro("Istruzione", "chiuso", false)
		Stile.riga(attesa, "Arriva dopo %d tentativi a vuoto: %d su %d." % [
			D.TENTATIVI_PER_L_ISTRUZIONE, tentativi, D.TENTATIVI_PER_L_ISTRUZIONE])
		corpo.add_child(attesa)
		return
	var istruzione := Stile.riquadro("Istruzione", "aperto", true)
	Stile.riga(istruzione, partita.album.istruzione(nome))
	if v["via"] == "evento" and not v.has("partenza"):
		# Le voci degli eventi: le occasioni mancate, e per Berillio-8 quanto resta a schermo (R-COS-021).
		var testo := "Occasioni mancate: %d." % tentativi
		if Eventi.DATI[v["evento"]].has("allungo"):
			testo += " Adesso resta a schermo %s secondi." % NumeroGrande.da(Eventi.durata_a_schermo(
				v["evento"], tentativi, partita.album.passi_della_garanzia(nome))).testo()
		Stile.riga(istruzione, testo)
	if v.has("partenza"):
		# Il contatore della garanzia, visibile da quando c'e l'istruzione (R-GEN-170).
		Stile.riga(istruzione, "Tentativi a vuoto: %d. Al prossimo la probabilità è il %d%%." % [
			tentativi, roundi(partita.album.probabilita(nome) * 100.0)])
	corpo.add_child(istruzione)


# ---------- una voce: la scheda in sei blocchi (R-GEN-355) ----------

func _disegna_la_voce() -> void:
	var v := partita.album.dati_della_voce(voce_aperta)
	var c := partita.album.copie_di(voce_aperta)
	# A, la testa: indietro e dove si e.
	corpo.add_child(_testa("Album › %s › %s" % [album_aperto, _nome_del_capitolo(v["capitolo"])],
		album_aperto))
	if not partita.album.visibile(voce_aperta):
		_disegna_la_sagoma(v)
		return
	titolo.text = ""
	accanto_al_titolo.text = ""
	var strati := partita.album.strati_di(voce_aperta)
	var prologo: bool = v["via"] == "prologo"
	# B, chi e: in cima l'immagine della voce, in grande (R-GEN-408), poi la voce, il tipo, gli strati aperti.
	var forma := FormeDelleVoci.della_voce(voce_aperta)
	if not forma.is_empty():
		corpo.add_child(_immagine_per(voce_aperta, forma))
	var chi := HBoxContainer.new()
	chi.add_theme_constant_override("separation", 18)
	var voce := Nomi.voce(voce_aperta)
	var grande := Stile.testo(voce, "Titolo")
	grande.modo = TestoConTasselli.Modo.INTERO
	var isotopo := Nomi.solo_un_tassello(voce)
	if not isotopo:
		grande.modo = TestoConTasselli.Modo.A_CAPO
		grande.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chi.add_child(grande)
	var tipo := VBoxContainer.new()
	tipo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tipo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if isotopo:
		var t := Stile.testo("Isotopo")
		t.add_theme_color_override("font_color", Stile.C_ACCENTO)
		tipo.add_child(t)
	tipo.add_child(Stile.testo("Strato %d di 3 aperto" % strati, "TestoPiccolo"))
	chi.add_child(tipo)
	corpo.add_child(chi)
	# C, l'avanzamento: le copie, con la barra verso la copia che apre lo strato 2. Le copie disponibili
	# non si mostrano finche il gioco non ha il crafting (R-GEN-355).
	var avanzamento := Stile.riquadro_semplice()
	var riga_copie := HBoxContainer.new()
	var nc := Stile.testo("Copie", "TestoPiccolo")
	nc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	riga_copie.add_child(nc)
	var numero := Stile.testo(str(c))
	numero.modo = TestoConTasselli.Modo.INTERO
	riga_copie.add_child(numero)
	avanzamento[1].add_child(riga_copie)
	if strati == 1:
		avanzamento[1].add_child(Stile.barra_sottile(float(c) / D.COPIE_PER_LO_STRATO_2, 12.0))
		avanzamento[1].add_child(Stile.testo("Verso lo strato 2: %d su %d copie." % [c, D.COPIE_PER_LO_STRATO_2], "TestoPiccolo"))
	corpo.add_child(avanzamento[0])
	# D, i tre strati come passi collegati (R-GEN-153).
	corpo.add_child(Stile.sezione("Strati"))
	# I testi della voce (passo 7b della scaletta): la riga dello strato 1, la riga di contorno con
	# l'allusione e il testo dello strato 2. Una voce che non li ha ancora non mostra le loro righe (R-GEN-356).
	var testi := Album.testi_di(voce_aperta)
	var p1 := Stile.passo(1, "Incontro", true, false)
	if testi.has("riga"):
		Stile.nel_passo(p1[1], Stile.testo(Nomi.nel_testo(testi["riga"])))
	Stile.nel_passo(p1[1], Stile.testo(_come_e_arrivata(v), "TestoPiccolo"))
	if testi.get("contorno", "") != "":
		# La riga di contorno si legge come un a parte: piccola e nel colore spento.
		var contorno := Stile.testo(Nomi.nel_testo(testi["contorno"]), "TestoPiccolo")
		contorno.add_theme_color_override("font_color", Stile.C_SPENTO)
		Stile.nel_passo(p1[1], Stile.spazio(Stile.SPAZIO_PRIMA_DEL_TESTO))
		Stile.nel_passo(p1[1], contorno)
	corpo.add_child(p1[0])
	var aperto_2 := strati >= 2
	var p2 := Stile.passo(2, "Familiarità", aperto_2, false)
	if aperto_2:
		# I dati che il gioco ha, con i loro fatti: un campo senza fatto non ha la sua riga (R-GEN-356).
		for d in Album.dati_dello_strato_2(v):
			Stile.nel_passo(p2[1], Stile.dato(d[0], Nomi.nel_testo(d[1])))
		# Sotto i dati, il testo dello strato 2.
		if testi.has("testo"):
			Stile.nel_passo(p2[1], Stile.spazio(Stile.SPAZIO_PRIMA_DEL_TESTO))
			Stile.nel_passo(p2[1], Stile.testo(Nomi.nel_testo(testi["testo"])))
	elif prologo:
		# Le voci del prologo arrivano una volta sola: la copia n arriva con il livello n - 1 del loro elemento
		# nella Tavola (R-COS-905). Il livello lo dice la Tavola, la vista non lo ricalcola.
		var elemento_del_prologo: String = v["elemento_della_tavola"]
		Stile.nel_passo(p2[1], Stile.testo("Si apre alla terza copia: %d su %d. La copia %d arriva quando %s arriva al livello %d nella Tavola: ora è al livello %d." % [
			c, D.COPIE_PER_LO_STRATO_2, c + 1, Nomi.elemento(elemento_del_prologo), Album.livello_per_la_copia_del_prologo(c + 1),
			Tavola.livello_di(partita, elemento_del_prologo)], "TestoPiccolo"))
	else:
		Stile.nel_passo(p2[1], Stile.testo("Si apre alla terza copia: %d su %d." % [c, D.COPIE_PER_LO_STRATO_2], "TestoPiccolo"))
	corpo.add_child(p2[0])
	var p3 := Stile.passo(3, "Collegamento", false, true)
	Stile.nel_passo(p3[1], Stile.testo("Si apre dai mondi della conoscenza: nome umano, classificazione, storia, esemplari.", "TestoPiccolo"))
	corpo.add_child(p3[0])
	# E, che cosa da: la sua parte del bonus dell'album, con il valore.
	if _bonus_in_breve(album_aperto) != "":
		corpo.add_child(Stile.sezione("Che cosa dà"))
		_aggiungi_il_bonus(album_aperto, voce_aperta)
	# F, le voci collegate: per un isotopo, il suo elemento nella Tavola (R-GEN-060).
	var elemento: String = v.get("elemento_della_tavola", "")
	if elemento != "":
		corpo.add_child(Stile.sezione("Collegate"))
		var vai := Stile.bottone("")
		vai.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		vai.custom_minimum_size.x = 260
		var t := Stile.testo_nel_bottone(vai, TestoConTasselli.Modo.INTERO)
		t.text = "%s nella Tavola" % Nomi.numero(elemento)
		vai.pressed.connect(func(): apri_elemento.emit(elemento))
		corpo.add_child(vai)
	# In fondo, la riga "Nel futuro:" della tappa dell'orologio che tocca questa voce, quando l'orologio ci e arrivato
	# (R-COS-1265).
	var futuro := TestiDelFinale.nel_futuro(voce_aperta, partita.finale)
	if futuro != "":
		corpo.add_child(Stile.testo(Nomi.nel_testo(futuro), "TestoPiccolo"))


func _nome_del_capitolo(capitolo: int) -> String:
	if capitolo == Finale.CAPITOLO:
		return "Finale"
	return "Prologo" if capitolo == 0 else "Capitolo %d" % capitolo


func _come_e_arrivata(v: Dictionary) -> String:
	# La classe che da la voce: la massiccia, o la molto massiccia per il buco nero e il collasso diretto.
	var classe := String(Classi.profilo(v.get("classe", Classi.MASSICCIA))["nome"]).to_lower()
	var come := {"prologo": "Ottenuta alla fine del prologo.", "elemento": "Ottenuta con la prima produzione del suo elemento, una copia a run.",
		"reset": "Ottenuta con la supernova della %s." % classe, "rara": "Ottenuta per caso con la fine della %s." % classe}
	var testo: String = come.get(v["via"], "")
	# L'intermedia non ha una supernova: perde gli strati esterni (R-COS-233).
	if v["via"] == "reset" and v.get("classe", "") == Classi.INTERMEDIA:
		testo = "Ottenuta con la nebulosa planetaria della stella di massa intermedia."
	# Le voci della supernova arrivano anche dalla stella molto massiccia (A-COS-162).
	if v.get("anche_dalla_molto_massiccia", false):
		testo = "Ottenuta con la supernova della stella massiccia o della stella molto massiccia."
	if v.has("arrivo"):
		testo = v["arrivo"]
	# Le Comete hanno la via dell'evento ma una copia sola: dicono come sono arrivate con "arrivo".
	if v["via"] == "evento" and not v.has("arrivo"):
		testo = ("Ottenuta per caso toccando il Raggio cosmico." if v.has("partenza")
			else "Ottenuta toccando l'evento a schermo, una copia a ogni tocco.")
	if v.get("venti", false):
		testo = "Ottenuta per caso, con la supernova della stella massiccia o con i suoi venti."
	return testo


## L'immagine della voce: quella di prima se e della stessa voce, altrimenti una nuova.
func _immagine_per(voce: String, forma: Dictionary) -> Control:
	if not is_instance_valid(_immagine) or _immagine_di != voce:
		if is_instance_valid(_immagine):
			_immagine.queue_free()
		_immagine = ImmagineDellaVoce.nella_scheda(forma)
		_immagine_di = voce
	return _immagine
