extends "res://prove/base_delle_prove.gd"
## I moti degli oggetti degli album al tocco (vista/moti_delle_voci.gd): ogni voce e ogni elemento ne ha uno suo, si muove
## davvero, e a tutti e due i capi e la figura ferma che si vede nell'album. I nuclei fanno cio che dicono le loro schede.

## I numeri degli shader che non cambiano la figura da soli: dicono solo come, e senza gli altri non fanno niente.
const SOLO_COME := ["percorso", "sulla_strada", "sulle_strade", "a_scaglioni", "giri_dentro", "cade", "vento", "giri_dello_sciame", "largo", "sassi",
	"sciame"]


## Le forme di tutte le voci e di tutti gli elementi, per nome. Due voci dallo stesso moto e dalla stessa figura contano una volta.
func _le_forme() -> Dictionary:
	var forme := {}
	for v in load("res://logica/dati_degli_album.gd").VOCI:
		var forma := FormeDelleVoci.della_voce(v["nome"])
		if not forma.is_empty():
			forme[v["nome"]] = forma
	for elemento: String in FormeDelleVoci.MASSA_DEL_NUCLEO:
		forme[elemento] = FormeDelleVoci.dell_elemento(elemento)
	return forme


func prova_che_ogni_voce_abbia_il_suo_moto() -> void:
	var usati := {}
	var forme := _le_forme()
	for voce: String in forme:
		var nome := MotiDelleVoci.nome_del_moto(forme[voce])
		usati[nome] = true
		var suoi := _durate_della_famiglia(forme[voce]["famiglia"])
		controlla(suoi.has(nome), "\"%s\" ha un moto suo (%s)" % [voce, nome])
	for famiglia in ["nucleo", "destino", "sistema", "corpo", "galassia"]:
		for nome: String in _durate_della_famiglia(famiglia):
			controlla(usati.has(nome), "il moto \"%s\" e di una voce che c'e" % nome)


func _durate_della_famiglia(famiglia: String) -> Dictionary:
	match famiglia:
		"nucleo":
			return MotiDeiNuclei.DURATE
		"destino":
			return MotiDeiDestini.DURATE
		"sistema":
			return MotiDeiSistemi.DURATE
		"corpo":
			return MotiDeiPianeti.DURATE.merged(MotiDelSistemaSolare.DURATE)
	return MotiDellaGalassia.DURATE.merged(MotiDellaRagnatela.DURATE)


func prova_che_ogni_moto_torni_alla_figura_ferma() -> void:
	var forme := _le_forme()
	for voce: String in forme:
		var modello := ImmagineDellaVoce.modello(forme[voce])
		(Engine.get_main_loop() as SceneTree).root.add_child(modello)
		var gira: Node3D = modello.find_child("gira", true, false)
		var moto := MotiDelleVoci.della_forma(forme[voce], gira)
		_torna_alla_figura_ferma(voce, gira, moto)
		modello.free()


func _torna_alla_figura_ferma(voce: String, gira: Node3D, moto: MotiDelleVoci) -> void:
	_moto = moto
	moto.al_tempo(0.0)
	var ferma := _stato(gira)
	moto.comincia()
	controlla(not _diverso(ferma, _stato(gira)), "i pezzi del moto di \"%s\" nascono spenti" % voce)
	var quanti_nodi := gira.find_children("*", "", true, false).size()
	moto.al_tempo(0.3)
	var al_primo_tocco := _stato(gira)
	var si_muove := false
	for passo in range(1, 10):
		moto.al_tempo(passo / 10.0)
		si_muove = si_muove or _diverso(ferma, _stato(gira))
	controlla(si_muove, "\"%s\" si muove" % voce)
	moto.al_tempo(0.5)
	moto.ferma()
	controlla(not _diverso(ferma, _stato(gira)), "\"%s\" finisce nella figura ferma" % voce)
	moto.al_tempo(0.3)
	controlla(not _diverso(al_primo_tocco, _stato(gira)), "al secondo tocco \"%s\" si muove come al primo" % voce)
	for capo in [0.0005, 0.9995]:
		moto.al_tempo(capo)
		controlla(_quasi_uguale(ferma, _stato(gira)), "\"%s\" non salta a %s" % [voce, capo])
	moto.ferma()
	moto.comincia()
	controlla(gira.find_children("*", "", true, false).size() == quanti_nodi, "un secondo tocco su \"%s\" non aggiunge pezzi" % voce)


## Il nucleo che resta da ogni decadimento e quello che dice la scheda, "In cosa decade"; chi e stabile non decade.
func prova_che_i_nuclei_decadano_come_dice_la_scheda() -> void:
	var cambia := {"alfa": [-2, -2], "beta": [1, -1], "positrone": [-1, 1], "cattura": [-1, 1]}
	var schede: Dictionary = load("res://logica/dati_dello_strato_2.gd").DATI_DELLO_STRATO_2
	for isotopo: String in StorieDeiNuclei.DEGLI_ISOTOPI:
		var storia: Dictionary = StorieDeiNuclei.DEGLI_ISOTOPI[isotopo]
		var scheda: String = schede.get(isotopo, {}).get("In cosa decade", "")
		if storia["moto"] == "in_due":
			controlla(scheda == "In due nuclei di elio-4", "%s si spezza in due nuclei di elio" % isotopo)
			continue
		if not cambia.has(storia["moto"]):
			controlla(scheda == "Non decade" or isotopo == "Idrogeno-1", "%s nasce, e la scheda dice che non decade" % isotopo)
			continue
		var pm := Nomi.protoni_e_massa(isotopo)
		var volte: int = storia.get("volte", 1)
		var figlio := [pm[0] + cambia[storia["moto"]][0] * volte, pm[1] + (cambia[storia["moto"]][0] + cambia[storia["moto"]][1]) * volte]
		var trovato := RegEx.create_from_string("in ([a-z]+-[0-9]+)").search(scheda.to_lower())
		controlla(trovato != null and Nomi.protoni_e_massa(trovato.get_string(1)) == figlio, "%s decade come dice la scheda: %s" % [isotopo, scheda])


## A ogni sessantesimo di secondo le palline fanno un passo piccolo, e la luce non si accende di colpo. Il protone
## dell'idrogeno torna al suo posto con un passo di mezza pallina, sotto la luce che copre tutto.
func prova_che_i_moti_che_insegnano_non_scattino() -> void:
	var forme := {"idrogeno": FormeDelleVoci.dell_elemento("idrogeno"), "Elio-3": FormeDelleVoci.della_voce("Elio-3"),
		"ferro": FormeDelleVoci.dell_elemento("ferro"), "argon": FormeDelleVoci.dell_elemento("argon"),
		"niobio": FormeDelleVoci.dell_elemento("niobio"), "vanadio": FormeDelleVoci.dell_elemento("vanadio"),
		"litio": FormeDelleVoci.dell_elemento("litio"), "Carbonio-13": FormeDelleVoci.della_voce("Carbonio-13")}
	for nome: String in forme:
		var modello := ImmagineDellaVoce.modello(forme[nome])
		(Engine.get_main_loop() as SceneTree).root.add_child(modello)
		var moto := MotiDelleVoci.della_forma(forme[nome], modello.find_child("gira", true, false))
		moto.comincia()
		var salto := 0.0
		var luce := 0.0
		var prima := []
		var forza_prima := 0.0
		for passo in int(moto.durata * 60.0):
			moto.al_tempo(passo / (moto.durata * 60.0))
			var posti: Array = moto._dove_ora.map(func(t: Transform3D) -> Vector3: return t.origin if t.basis.x.length() > 0.02 else Vector3.INF)
			for i in prima.size():
				if posti[i].is_finite() and prima[i].is_finite():
					salto = maxf(salto, posti[i].distance_to(prima[i]))
			prima = posti
			var forza: float = moto._bagliore.material_override.get_shader_parameter("forza") if moto._bagliore.visible else 0.0
			luce = maxf(luce, absf(forza - forza_prima))
			forza_prima = forza
		controlla(salto < 0.5, "le palline di %s non saltano (%.2f)" % [nome, salto])
		controlla(luce < 0.35, "la luce di %s non scatta (%.2f)" % [nome, luce])
		modello.free()


## Nell'elio-3 si uniscono due protoni e un neutrone; dall'uranio si staccano due protoni e due neutroni.
func prova_che_i_pezzi_scelti_contino_giusto() -> void:
	var scelti := {"Elio-3": [FormeDelleVoci.della_voce("Elio-3"), 2, 1], "uranio": [FormeDelleVoci.dell_elemento("uranio"), 2, 2]}
	for nome: String in scelti:
		var modello := ImmagineDellaVoce.modello(scelti[nome][0])
		var moto := MotiDelleVoci.della_forma(scelti[nome][0], modello.find_child("gira", true, false))
		moto.comincia()
		var protoni: int = moto._scelte.filter(func(i: int) -> bool: return moto._protoni[i]).size()
		controlla([protoni, moto._scelte.size() - protoni] == [scelti[nome][1], scelti[nome][2]], "%s muove i pezzi giusti" % nome)
		modello.free()


## A ogni neutrone che rimbalza il nucleo di piombo rincula.
func prova_che_il_piombo_rinculi_a_ogni_rimbalzo() -> void:
	var forma := FormeDelleVoci.dell_elemento("piombo")
	var modello := ImmagineDellaVoce.modello(forma)
	var moto := MotiDelleVoci.della_forma(forma, modello.find_child("gira", true, false))
	moto.comincia()
	for u: float in [0.51, 0.61, 0.71, 0.81]:
		moto._a_riposo()
		moto._moto.call(u)
		controlla(moto._nodi["palline"].position.distance_to(moto._fermi["palline"].origin) > 0.05, "il piombo rincula a %s" % u)
	modello.free()


## Il nucleo di ogni storia che lo ha: [protoni, massa].
func _nuclei_con_una_storia() -> Dictionary:
	var nuclei := {}
	for isotopo: String in StorieDeiNuclei.DEGLI_ISOTOPI:
		nuclei[isotopo] = [Nomi.protoni_e_massa(isotopo), StorieDeiNuclei.DEGLI_ISOTOPI[isotopo]]
	for elemento: String in StorieDeiNuclei.DEGLI_ELEMENTI:
		nuclei[elemento] = [[Nomi.protoni(elemento), FormeDelleVoci.MASSA_DEL_NUCLEO[elemento]], StorieDeiNuclei.DEGLI_ELEMENTI[elemento]]
	return nuclei


## I protoni e la massa dei pezzi, tutti insieme.
func _somma(pezzi: Array) -> Array:
	var somma := [0, 0]
	for pezzo: Array in pezzi:
		somma = [somma[0] + pezzo[0], somma[1] + pezzo[0] + pezzo[1]]
	return somma


## I pezzi di una fusione, meno cio che avanza, hanno tanti protoni e neutroni quanti il nucleo che ne nasce; quelli di chi
## viene colpito quanti il nucleo con chi lo colpisce.
func prova_che_i_pezzi_contino_giusto() -> void:
	var nuclei := _nuclei_con_una_storia()
	for nucleo: String in nuclei:
		var storia: Dictionary = nuclei[nucleo][1]
		if not storia.has("pezzi"):
			continue
		var pezzi := _somma(storia["pezzi"])
		var in_piu := _somma([storia.get("chi", storia.get("esce", [0, 0]))])
		var suo: Array = nuclei[nucleo][0]
		controlla(pezzi == [suo[0] + in_piu[0], suo[1] + in_piu[1]], "i pezzi di %s contano giusto" % nucleo)


## Chi nasce da un decadimento viene dal nucleo che le schede e i fatti dicono, con la stessa massa.
func prova_da_chi_nasce_ogni_figlio() -> void:
	var genitori := {"Ferro-56": "nichel", "argon": "potassio", "titanio": "cromo", "vanadio": "manganese", "cromo": "ferro", "niobio": "zirconio",
		"fosforo": "silicio"}
	var nuclei := _nuclei_con_una_storia()
	for nucleo: String in nuclei:
		var storia: Dictionary = nuclei[nucleo][1]
		if storia["moto"] != "figlio":
			continue
		var genitore: int = nuclei[nucleo][0][0] + (-1 if storia.has("da_neutrone") else 1) * int(storia["volte"])
		controlla(genitori.has(nucleo) and Nomi.protoni(genitori.get(nucleo, "")) == genitore, "%s nasce dall'elemento giusto" % nucleo)


func prova_del_tocco_e_delle_animazioni_ridotte() -> void:
	var b := ImmagineDellaVoce.nella_scheda({"famiglia": "destino", "disegno": "pulsar"})
	var immagine: ImmagineDellaVoce = b.get_child(0)
	(Engine.get_main_loop() as SceneTree).root.add_child(b)
	var prima := RisparmioEnergetico.accese
	RisparmioEnergetico.accese = [RisparmioEnergetico.ANIMAZIONI_RIDOTTE] as Array[String]
	immagine.fai_un_giro()
	controlla(not immagine.sta_girando(), "con le animazioni ridotte il destino resta fermo")
	RisparmioEnergetico.accese = [] as Array[String]
	immagine.fai_un_giro()
	controlla(immagine.sta_girando(), "toccato, il destino si muove")
	immagine._process(MotiDeiDestini.DURATE["pulsar"] - 0.1)
	controlla(immagine.sta_girando(), "il moto dura quanto dice la sua durata")
	immagine._process(0.2)
	controlla(not immagine.sta_girando(), "finito il moto, il destino e fermo")
	RisparmioEnergetico.accese = prima
	b.free()


## Il moto che si sta provando.
var _moto: MotiDelleVoci


## Cio che si vede di un modello: per ogni nodo che si vede, dove sta, i numeri del suo materiale, dove stanno le palline, e
## se ha una figura quanto e grande.
func _stato(gira: Node3D) -> Dictionary:
	var stato := {}
	for nodo in [gira] + gira.find_children("*", "Node3D", true, false):
		# Un nodo senza nome e senza figura tiene solo i pezzi del moto.
		if not nodo.is_visible_in_tree() or (str(nodo.name).begins_with("@") and not nodo is GeometryInstance3D):
			continue
		var numeri := {}
		if nodo.has_meta("moto"):
			var m: ShaderMaterial = nodo.get_meta("moto")
			for n: String in MotiDelleVoci.A_RIPOSO:
				var scritto = m.get_shader_parameter(n)
				numeri[n] = float(MotiDelleVoci.A_RIPOSO[n] if scritto == null else scritto)
		stato[str(gira.get_path_to(nodo))] = [nodo.transform, numeri, _palline_ora() if nodo.name == "palline" and _moto is MotiDeiNuclei else [],
			nodo.global_basis.get_scale().length() if nodo is GeometryInstance3D else 0.0]
	return stato


## Il posto e il colore di ogni pallina di un nucleo adesso: senza schermo la scheda video non li ridice, il moto si.
func _palline_ora() -> Array:
	return range(_moto._dove_ora.size()).map(func(i: int) -> Array: return [_moto._dove_ora[i], _moto._colore_ora[i]])


## Se una pallina in piu si vede dentro la cornice della figura ferma.
func _si_vede_una_pallina_in_piu() -> bool:
	return _moto._altre_ora.values().any(func(a: Array) -> bool:
		return a[1] > 0.1 and Vector2(a[0].x, a[0].y).length() < _moto._fin_dove * Scultura.CORNICE / ImmaginiDeiNuclei.GRANDE)


## Vicino a un capo ogni nodo e quasi al suo posto e ogni forza quasi spenta: niente parte o arriva di scatto.
func _quasi_uguale(ferma: Dictionary, ora: Dictionary) -> bool:
	for chi in ferma:
		if not ora.has(chi) or not _vicini(ferma[chi][0], ora[chi][0]):
			return false
		for i in ferma[chi][2].size():
			if not _vicini(ferma[chi][2][i][0], ora[chi][2][i][0]) or not _stesso_colore(ferma[chi][2][i][1], ora[chi][2][i][1]):
				return false
		for numero in ferma[chi][1]:
			if not numero in SOLO_COME and absf(ferma[chi][1][numero] - ora[chi][1][numero]) > 0.05 and not (numero == "visto_fino" and ora[chi][1][numero] > 1.5):
				return false
	# Un pezzo del moto che c'e solo adesso deve essere quasi invisibile: piccolissimo, o gas quasi spento. Il nocciolo del
	# Mini-Nettuno sta tutto dentro il pianeta.
	if _moto is MotiDeiNuclei:
		return not _si_vede_una_pallina_in_piu()
	var nocciolo := str(_moto._gira.get_path_to(_moto._nodi["nocciolo"])) if _moto._nodi.has("nocciolo") else "nessuno"
	for chi in ora:
		if not ferma.has(chi) and not chi.begins_with(nocciolo) and ora[chi][3] > 0.1 and ora[chi][1].get("visto_il_gas", 1.0) > 0.1:
			return false
	return true


func _vicini(a: Transform3D, b: Transform3D) -> bool:
	return a.origin.distance_to(b.origin) < 0.02 and (a.basis.x - b.basis.x).length() + (a.basis.y - b.basis.y).length() < 0.05


func _stesso_colore(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) < 0.05


func prova_che_la_nana_bruna_giri() -> void:
	for disegno in ["bruna", "brace_di_carbonio"]:
		var modello := ImmaginiDeiDestini.destino(disegno)
		(Engine.get_main_loop() as SceneTree).root.add_child(modello)
		var stella: Node3D = modello.find_child("stella", true, false)
		var prima := stella.basis.orthonormalized()
		var moto := MotiDelleVoci.della_forma({"famiglia": "destino", "disegno": disegno}, modello.get_node("gira"))
		moto.comincia()
		moto.al_tempo(0.2)
		controlla(not stella.basis.orthonormalized().is_equal_approx(prima), "\"%s\" gira mentre pulsa" % disegno)
		modello.free()


func prova_che_chi_non_si_vede_non_si_muova() -> void:
	var b := ImmagineDellaVoce.nella_scheda({"famiglia": "destino", "disegno": "pulsar"})
	var immagine: ImmagineDellaVoce = b.get_child(0)
	(Engine.get_main_loop() as SceneTree).root.add_child(b)
	immagine.fai_un_giro()
	b.hide()
	controlla(not immagine.sta_girando(), "chiusa la scheda, il moto finisce")
	b.free()


## La scheda che si rifa mentre l'oggetto si muove (un altro strato, un numero che cambia) lo toglie e lo rimette: il moto
## continua. Tolta davvero, il moto finisce.
func prova_che_il_moto_continui_se_la_scheda_si_rifa() -> void:
	var scheda := SchedaDellaVoce.new(Partita.new())
	prove.root.add_child(scheda)
	scheda.mostra_voce("Isotopi", "Deuterio")
	await prove.process_frame
	var immagine: ImmagineDellaVoce = scheda._immagine.get_child(0)
	immagine.fai_un_giro()
	scheda._guarda_lo_strato(2)
	await prove.process_frame
	controlla(scheda._immagine.get_child(0) == immagine and immagine.sta_girando(), "cambiato lo strato il moto continua")
	prove.root.remove_child(scheda)
	await prove.process_frame
	controlla(not immagine.sta_girando(), "tolta la scheda, il moto finisce")
	scheda.free()


## La cattura lenta e di chi la racconta: chi e nella lista ha tra i suoi dati lei o le stelle dove avviene, e chi ha un indizio che ne parla, senza
## la rapida accanto, e nella lista o ha una storia sua.
func prova_che_la_cattura_lenta_segua_le_schede() -> void:
	var dati: Dictionary = DatiDellaTavola.DATI_DELLO_STRATO_2
	var testi: Dictionary = load("res://logica/testi_degli_elementi.gd").ELEMENTI
	var tutti: Array = StorieDeiNuclei.DALLA_CATTURA_LENTA
	for elemento: String in tutti:
		controlla(["lenta", "stelle massicce", "a fine vita"].any(func(dove): return String(dati[elemento][1]).contains(dove)), "%s nasce dalla cattura lenta: %s" % [elemento, dati[elemento][1]])
	for elemento: String in testi:
		var indizio: String = testi[elemento].get("indizio", "")
		if (indizio.contains("lentamente") or indizio.contains("in una gigante")) and not indizio.contains("raffica"):
			controlla(elemento in tutti or StorieDeiNuclei.DEGLI_ELEMENTI.has(elemento), "%s fa come dice la sua scheda: %s" % [elemento, indizio])


func _diverso(a: Dictionary, b: Dictionary) -> bool:
	return var_to_str(a) != var_to_str(b)
