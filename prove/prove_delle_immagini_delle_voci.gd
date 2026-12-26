extends "res://prove/base_delle_prove.gd"
## Le prove delle immagini delle voci d'album (da R-GEN-407 a R-GEN-409, da R-COS-1300 a R-COS-1303): la forma di ogni voce
## (logica/forme_delle_voci.gd) e il modello che la vista ne costruisce (vista/immagine_della_voce.gd).

const DATI_ALBUM := preload("res://logica/dati_degli_album.gd")
const DATI_TAVOLA := preload("res://logica/dati_della_tavola.gd")
## Le voci di Destini stellari che hanno l'immagine nella prima prova (scelta di design).
const DESTINI_CON_L_IMMAGINE := ["Nana bianca di carbonio e ossigeno", "Nana bianca di ossigeno, neon e magnesio",
	"Stella di neutroni", "Pulsar", "Buco nero stellare", "Nebulosa planetaria"]
## Le voci di Destini stellari che hanno l'immagine dalla sessione 9b-17: le tre del finale e il Lampo.
const DESTINI_DEL_FINALE_E_DEGLI_EVENTI := ["Nana bianca di elio", "Nana nera", "Buco nero che evapora",
	"Lampo gamma e onda gravitazionale"]
## Le 12 voci di Destini stellari dei capitoli 1-3 che hanno l'immagine dalla sessione voci-destini-1-3, con la loro
## famiglia di R-COS-1300 (nel codice "buco_nero" e la famiglia Anello e disco, come il buco nero stellare).
const DESTINI_DEI_CAPITOLI_1_3 := {"Resto di supernova": "guscio", "Magnetar": "corpo", "Grumo di gas in caduta": "guscio",
	"Nana bruna": "corpo", "Nana rossa": "corpo", "Collasso diretto, senza supernova": "buco_nero",
	"Brillamento di nana rossa": "corpo", "Nova": "guscio", "Supernova di tipo Ia": "guscio", "Kilonova": "guscio",
	"Binaria a raggi X": "anello_e_disco", "Supernova magnetorotazionale": "guscio"}


## Ogni isotopo dell'album ha il nucleo con i protoni del suo elemento e i nucleoni del suo nome; il Raggio
## cosmico, che non e un isotopo, ha un disegno proprio (sessione 9b-17).
func prova_dei_nuclei_degli_isotopi() -> void:
	var sbagliati := []
	for v in DATI_ALBUM.VOCI:
		if v["album"] != "Isotopi":
			continue
		var nome: String = v["nome"]
		var f := FormeDelleVoci.della_voce(nome)
		if nome == "Raggio cosmico":
			controlla(f.get("disegno", "") == "raggio_cosmico", "Il Raggio cosmico ha il suo disegno proprio")
			continue
		var z := 1 if nome == "Deuterio" else Nomi.protoni(nome.get_slice("-", 0))
		var a := 2 if nome == "Deuterio" else int(nome.get_slice("-", 1))
		if f.get("famiglia", "") != "nucleo" or f["protoni"] != z or f["protoni"] + f["neutroni"] != a:
			sbagliati.append(nome)
	controlla(sbagliati.is_empty(), "Ogni isotopo ha il suo nucleo (sbagliati: %s)" % [sbagliati])


## Ogni elemento con i dati dello strato 2 ha il nucleo del suo isotopo, e solo loro: le due liste vengono dagli
## stessi fatti (R-GEN-359). Il numero di massa non e mai sotto quello dei protoni.
func prova_dei_nuclei_degli_elementi() -> void:
	var con_i_dati: Array = DATI_TAVOLA.DATI_DELLO_STRATO_2.keys()
	var mancano := con_i_dati.filter(func(e): return not FormeDelleVoci.MASSA_DEL_NUCLEO.has(e))
	var in_piu := FormeDelleVoci.MASSA_DEL_NUCLEO.keys().filter(func(e): return not e in con_i_dati)
	controlla(mancano.is_empty() and in_piu.is_empty(),
		"Hanno il nucleo gli elementi con i dati dello strato 2 (mancano %s, in piu %s)" % [mancano, in_piu])
	var piu_grande := 0
	for e in FormeDelleVoci.MASSA_DEL_NUCLEO:
		var f := FormeDelleVoci.dell_elemento(e)
		controlla(f["protoni"] == Nomi.protoni(e) and f["neutroni"] >= 0, "Il nucleo di %s ha i suoi protoni" % e)
		piu_grande = maxi(piu_grande, f["protoni"] + f["neutroni"])
	controlla(piu_grande == FormeDelleVoci.MASSA_PIU_GRANDE, "Il nucleo piu grande e quello di MASSA_PIU_GRANDE")
	controlla(FormeDelleVoci.dell_elemento("carbonio") == FormeDelleVoci.nucleo(6, 6), "Il carbonio e il carbonio-12")
	controlla(FormeDelleVoci.dell_elemento("osmio") == FormeDelleVoci.nucleo(76, 116), "L'osmio e l'osmio-192")
	controlla(FormeDelleVoci.dell_elemento("promezio").is_empty(), "Il promezio non ha ancora l'immagine")


## Dalla sessione voci-destini-1-3 tutte le voci di Destini stellari hanno la forma (A-COS-191).
func prova_delle_forme_dei_destini() -> void:
	var quante := 0
	for v in DATI_ALBUM.VOCI:
		if v["album"] != "Destini stellari":
			continue
		quante += 1
		controlla(not FormeDelleVoci.della_voce(v["nome"]).is_empty(), "%s ha l'immagine" % v["nome"])
		controlla(v["nome"] in DESTINI_CON_L_IMMAGINE + DESTINI_DEL_FINALE_E_DEGLI_EVENTI + DESTINI_DEI_CAPITOLI_1_3.keys(),
			"%s e in una delle liste delle prove" % v["nome"])
	controlla(quante == 22, "Destini stellari ha 22 voci (%d)" % quante)


## Le 12 voci dei capitoli 1-3 stanno nella loro famiglia di R-COS-1300, e il loro modello si costruisce, con qualcosa da
## disegnare, anche con le scelte d'aspetto che restano per confrontare nella galleria.
func prova_delle_forme_dei_destini_dei_capitoli_1_3() -> void:
	for nome in DESTINI_DEI_CAPITOLI_1_3:
		var f := FormeDelleVoci.della_voce(nome)
		controlla(f.get("famiglia", "") == DESTINI_DEI_CAPITOLI_1_3[nome], "%s e nella sua famiglia (%s)" % [nome, f.get("famiglia", "")])
		for cambio in [{}, {"resto": "filamenti", "collasso": "ricaduta", "confronto": ""}]:
			var g := f.duplicate()
			g.merge(cambio, true)
			for angolo in [0.0, 1.0]:
				var m := ImmagineDellaVoce.modello(g, angolo)
				var pezzi := m.find_children("*", "MeshInstance3D", true, false).size() + m.find_children("*",
					"MultiMeshInstance3D", true, false).size()
				controlla(pezzi > 0, "%s ha un modello %s" % [nome, cambio])
				m.free()
	# La Supernova di tipo Ia non lascia niente al centro (F-COS-1054); il resto della stella massiccia ha la stella di
	# neutroni: il primo ha solo i grumi, il secondo anche una mesh.
	var ia := ImmagineDellaVoce.modello(FormeDelleVoci.della_voce("Supernova di tipo Ia"))
	controlla(ia.find_children("*", "MeshInstance3D", true, false).is_empty(), "La Ia non lascia niente al centro")
	ia.free()
	# Le scelte di design: il resto come Cassiopea A ("1A"), le nane con Giove accanto ("2B"), la bruna giovane ("3A").
	controlla(FormeDelleVoci.della_voce("Resto di supernova")["resto"] == "grumi", "Il resto e come Cassiopea A")
	for nome in ["Nana bruna", "Nana rossa"]:
		controlla(FormeDelleVoci.della_voce(nome).get("confronto", "") == "giove", "%s ha Giove accanto" % nome)
	controlla(FormeDelleVoci.della_voce("Nana bruna")["pelle"] == "nana_bruna", "La nana bruna e giovane, arancione")
	controlla(FormeDelleVoci.della_voce("Nana bruna")["raggio_in_giovi"] > FormeDelleVoci.della_voce("Nana rossa")["raggio_in_giovi"],
		"La nana bruna giovane e piu grande della rossa come Proxima (F-COS-917, F-COS-921)")
	var resto := ImmagineDellaVoce.modello(FormeDelleVoci.della_voce("Resto di supernova"))
	controlla(resto.find_children("*", "MeshInstance3D", true, false).size() == 1, "Il resto ha la stella di neutroni")
	resto.free()


## Il modello di un nucleo ha una pallina per nucleone: i protoni e i neutroni in due MultiMesh.
func prova_del_modello_del_nucleo() -> void:
	var m := ImmagineDellaVoce.modello(FormeDelleVoci.dell_elemento("uranio"))
	var conti := []
	for c in m.get_node("gira").get_children():
		conti.append((c as MultiMeshInstance3D).multimesh.instance_count)
	controlla(conti == [92, 146], "L'uranio ha 92 protoni e 146 neutroni (%s)" % [conti])
	# Ogni pallina ha il suo orlo scuro: il rosso dei protoni sulla fascia rossa degli album si legge con quello.
	for c in m.get_node("gira").get_children():
		var orli := c.find_children("*", "MultiMeshInstance3D", true, false)
		var palline := (c as MultiMeshInstance3D).multimesh.instance_count
		controlla(orli.size() == 1 and (orli[0] as MultiMeshInstance3D).multimesh.instance_count == palline,
			"Ogni pallina del nucleo ha il suo orlo")
		for orlo: MultiMeshInstance3D in orli:
			var colori: PackedColorArray = orlo.multimesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
			controlla(colori[0].to_html(false) == Stile.C_ORLO_DEI_NUCLEONI.to_html(false),
				"L'orlo ha il colore dell'orlo dei nucleoni (#%s)" % colori[0].to_html(false))
	# Si guarda la costante, non la misura delle istanze, che senza schermo non si legge. Le due sfere hanno i vertici
	# spostati a caso, di 0,05 la pallina e di 0,06 l'orlo: oltre il loro rapporto l'orlo esce tutto attorno.
	controlla(Stile.PALLINA_DEL_NUCLEO_CON_L_ORLO > 1.05 / 0.94, "L'orlo e piu grande della pallina che cerchia")
	controlla(_contrasto(Stile.C_ORLO_DEI_NUCLEONI, Stile.C_DELL_ALBUM["Isotopi"]) > 1.5,
		"L'orlo dei nucleoni si vede sulla fascia degli Isotopi")
	m.free()
	var h := ImmagineDellaVoce.modello(FormeDelleVoci.dell_elemento("idrogeno"))
	controlla(h.get_node("gira").get_child_count() == 1, "L'idrogeno ha un protone e nessun neutrone")
	h.free()


## Quanto due colori pieni si staccano: il rapporto tra le loro luminanze, da 1 (uguali) a 21 (nero e bianco).
func _contrasto(uno: Color, altro: Color) -> float:
	var a := uno.srgb_to_linear().get_luminance()
	var b := altro.srgb_to_linear().get_luminance()
	return (maxf(a, b) + 0.05) / (minf(a, b) + 0.05)


## Il raggio del nucleo cresce con la radice cubica dei nucleoni, come nei nuclei veri (scelta di design): dal
## carbonio-12 al plutonio-244 il rapporto dei raggi e vicino a (244 / 12)^(1/3), circa 2,7.
func prova_che_il_nucleo_cresca_come_in_natura() -> void:
	var r12 := ImmaginiDeiNuclei._raggio_del_nucleo(12)
	var r244 := ImmaginiDeiNuclei._raggio_del_nucleo(244)
	var atteso := pow(244.0 / 12.0, 1.0 / 3.0)
	controlla(absf(r244 / r12 / atteso - 1.0) < 0.15,
		"Il nucleo cresce come la radice cubica (%.2f, atteso %.2f)" % [r244 / r12, atteso])


## Ogni forma della prima prova si costruisce, con qualcosa da disegnare.
func prova_che_ogni_forma_si_costruisca() -> void:
	for nome in DESTINI_CON_L_IMMAGINE:
		var m := ImmagineDellaVoce.modello(FormeDelleVoci.della_voce(nome))
		var mesh := m.find_children("*", "MeshInstance3D", true, false)
		controlla(mesh.size() > 0, "%s ha un modello" % nome)
		m.free()


## Ogni voce dell'album Galassia ha la sua forma dalla 2.8.0 (A-COS-191), e il suo modello ha qualcosa da
## disegnare: una mesh, o le stelle di uno sciame.
func prova_delle_forme_della_galassia() -> void:
	var quante := 0
	for v in DATI_ALBUM.VOCI:
		if v["album"] != "Galassia":
			continue
		quante += 1
		var f := FormeDelleVoci.della_voce(v["nome"])
		controlla(not f.is_empty(), "%s ha la forma" % v["nome"])
		var m := ImmagineDellaVoce.modello(f)
		var pezzi := m.find_children("*", "MeshInstance3D", true, false).size() + m.find_children("*",
			"MultiMeshInstance3D", true, false).size()
		controlla(pezzi > 0, "%s ha un modello" % v["nome"])
		m.free()
	controlla(quante == 18, "l'album Galassia ha 18 voci (%d)" % quante)
	controlla(FormeDelleVoci.FORME_DELLA_GALASSIA.size() == 18, "una forma per ogni voce della Galassia")


## Le proporzioni vengono dai dati dello strato 2: il disco spesso e tre volte piu alto del sottile (F-COS-1297),
## e la galassia nell'alone di materia oscura e piccola quanto dice il raggio viriale (F-COS-1428).
func prova_delle_misure_della_galassia() -> void:
	var m := FormeDelleVoci.MISURE_DELLA_GALASSIA
	var rapporto: float = m["altezza_del_disco_spesso"] / m["altezza_del_disco_sottile"]
	controlla(absf(rapporto - 3.0) < 0.1, "il disco spesso e alto circa tre volte il sottile (%.2f)" % rapporto)
	var disco: float = m["raggio_del_disco"] / m["raggio_dell_alone_oscuro"]
	controlla(disco > 0.04 and disco < 0.07, "il disco e circa un diciottesimo dell'alone oscuro (%.3f)" % disco)
	# Uno sciame ha tante stelle quante ne mette: l'ammasso globulare 700, in una MultiMesh per colore.
	var g := ImmagineDellaVoce.modello(FormeDelleVoci.della_voce("Ammasso globulare"))
	var stelle := 0
	for mm in g.find_children("*", "MultiMeshInstance3D", true, false):
		stelle += (mm as MultiMeshInstance3D).multimesh.instance_count
	controlla(stelle == 700, "l'ammasso globulare ha 700 stelle (%d)" % stelle)
	g.free()


## Ogni voce dell'album Pianeti ha la sua forma dalla 2.11.0 (A-COS-191, sessione scaletta-passo-9b-7), e il suo modello
## ha qualcosa da disegnare. I pianeti riempiono il riquadro con la Terra accanto nella stessa scala, e hanno lo spicchio
## tolto con gli strati dal fuori al centro (scelte di design); la Terra ha il nucleo a poco piu di meta del raggio.
func prova_delle_forme_dei_pianeti() -> void:
	var quante := 0
	for v in DATI_ALBUM.VOCI:
		if v["album"] != "Pianeti":
			continue
		quante += 1
		var f := FormeDelleVoci.della_voce(v["nome"])
		controlla(not f.is_empty(), "%s ha la forma" % v["nome"])
		var m := ImmagineDellaVoce.modello(f)
		var pezzi := m.find_children("*", "MeshInstance3D", true, false).size() + m.find_children("*",
			"MultiMeshInstance3D", true, false).size()
		controlla(pezzi > 0, "%s ha un modello" % v["nome"])
		m.free()
		if f.get("pianeta", false):
			controlla(f["misura"] == "piena" and f["taglio"] == true, "%s: misura piena e spicchio tolto" % v["nome"])
			var strati: Array = f["strati"]
			controlla(float(strati[0][0]) == 1.0, "%s: il primo strato arriva alla superficie" % v["nome"])
			var in_calo := true
			for i in range(1, strati.size()):
				in_calo = in_calo and float(strati[i][0]) < float(strati[i - 1][0])
			controlla(in_calo, "%s: gli strati vanno dal fuori al centro" % v["nome"])
	controlla(quante == 14, "l'album Pianeti ha 14 voci (%d)" % quante)
	controlla(FormeDelleVoci.FORME_DEI_PIANETI.size() == 14, "una forma per ogni voce dei Pianeti")
	# La Terra accanto: un pianeta piu grande della Terra ha due corpi, lui e la Terra; il terrestre uno solo.
	var gigante := ImmagineDellaVoce.modello(FormeDelleVoci.della_voce("Gigante gassoso"))
	controlla(gigante.get_child_count() == 2, "il gigante gassoso ha la Terra accanto")
	gigante.free()
	var terrestre := ImmagineDellaVoce.modello(FormeDelleVoci.della_voce("Pianeta terrestre"))
	controlla(terrestre.get_child_count() == 1, "il pianeta terrestre non ha la Terra accanto")
	terrestre.free()
	var nucleo: float = FormeDelleVoci.FORME_DEI_PIANETI["Pianeta terrestre"]["strati"][1][0]
	controlla(absf(nucleo - 3485.0 / 6371.0) < 0.005, "il nucleo della Terra arriva al 55%% del raggio (%.3f)" % nucleo)


## Ogni voce dell'album Sistema Solare ha la sua forma dalla 2.15.0 (A-COS-191, sessione scaletta-passo-9b-11), e il suo
## modello ha qualcosa da disegnare. I corpi hanno lo spicchio con gli strati dal fuori al centro e, accanto, la Terra
## nella stessa scala (scelta di design, "per ora sempre la Terra"); la Terra non ha niente accanto, il Sole anche Giove.
func prova_delle_forme_del_sistema_solare() -> void:
	var quante := 0
	for v in DATI_ALBUM.VOCI:
		if v["album"] != "Sistema Solare":
			continue
		quante += 1
		var f := FormeDelleVoci.della_voce(v["nome"])
		controlla(not f.is_empty(), "%s ha la forma" % v["nome"])
		if f.is_empty():
			continue
		var m := ImmagineDellaVoce.modello(f)
		var pezzi := m.find_children("*", "MeshInstance3D", true, false).size() + m.find_children("*",
			"MultiMeshInstance3D", true, false).size()
		controlla(pezzi > 0, "%s ha un modello" % v["nome"])
		if f.get("pianeta", false):
			controlla(f["taglio"] == true, "%s: spicchio tolto" % v["nome"])
			var strati: Array = f["strati"]
			controlla(float(strati[0][0]) == 1.0, "%s: il primo strato arriva alla superficie" % v["nome"])
			var in_calo := true
			for i in range(1, strati.size()):
				in_calo = in_calo and float(strati[i][0]) < float(strati[i - 1][0])
			controlla(in_calo, "%s: gli strati vanno dal fuori al centro" % v["nome"])
			# Il corpo e un nodo, ogni corpo accanto un altro: la Terra accanto a tutti tranne che a se stessa.
			var attesi := 1 if v["nome"] == "Terra" else (3 if v["nome"] == "Sole" else 2)
			controlla(m.get_child_count() == attesi, "%s: %d corpi nella fila (%d)" % [v["nome"], attesi, m.get_child_count()])
		m.free()
	controlla(quante == 33, "l'album Sistema Solare ha 33 voci (%d)" % quante)
	controlla(FormeDelleVoci.FORME_DEL_SISTEMA_SOLARE.size() == 33, "una forma per ogni voce del Sistema Solare")
	controlla(FormeDelleVoci.COME_SI_DISEGNA_IL_SISTEMA_SOLARE["confronto"] == "terra", "il confronto e la Terra")
	controlla(FormeDelleVoci.della_voce("Saturno")["anelli_nel_pianeta"] == true, "Saturno ha i suoi anelli")
	controlla(FormeDelleVoci.della_voce("Sciame di meteore")["sciame"] == "radiante", "lo Sciame di meteore e dal radiante")


## Le proporzioni vengono dai dati: i raggi dei corpi sono la meta dei diametri dello strato 2, il nucleo di roccia di
## Encelado arriva a 192 km su 252, la divisione di Cassini sta tra l'anello B e l'anello A, le lacune di Kirkwood dentro la
## fascia degli asteroidi.
func prova_delle_misure_del_sistema_solare() -> void:
	var forme := FormeDelleVoci.FORME_DEL_SISTEMA_SOLARE
	controlla(absf(float(forme["Luna"]["raggio"]) - 3475.0 / 2.0 / 6371.0) < 0.002, "il raggio della Luna dallo strato 2")
	controlla(absf(float(forme["Giove"]["raggio"]) - 142984.0 / 2.0 / 6371.0) < 0.01, "il raggio di Giove dallo strato 2")
	var encelado: float = forme["Encelado"]["strati"][2][0]
	controlla(absf(encelado - 192.0 / 252.0) < 0.01, "il nucleo di roccia di Encelado (%.3f)" % encelado)
	var m := FormeDelleVoci.MISURE_DEL_SISTEMA_SOLARE
	var saturno: Array = m["anelli"]["Saturno"]
	controlla(float(saturno[2][1]) < float(saturno[3][0]), "la divisione di Cassini tra l'anello B e l'anello A")
	var fascia: Array = m["fascia_degli_asteroidi"]
	for l in m["lacune_di_kirkwood"]:
		controlla(float(l) > float(fascia[0]) and float(l) < float(fascia[1]), "la lacuna a %.2f e nella fascia" % l)
	controlla(ImmaginiDeiDischi.fuori_degli_anelli("Saturno") > 2.0, "gli anelli di Saturno arrivano oltre due raggi")


## Ogni voce dell'album Ragnatela cosmica ha la sua forma dalla 2.19.0 (A-COS-191, sessione scaletta-passo-9b-14), nella
## famiglia di R-COS-1300, e il suo modello ha qualcosa da disegnare.
func prova_delle_forme_della_ragnatela() -> void:
	var famiglie := {"Fondo cosmico": "guscio", "Vuoto": "guscio", "Galassia ellittica": "sciame",
		"Ammasso di galassie": "sciame", "Gruppo Locale": "sciame", "Galassia nata dalla fusione": "sciame",
		"Galassia a disco": "disco_di_galassia", "Galassia a disco spogliata del gas": "disco_di_galassia",
		"Filamento": "rete", "Gas diffuso tra le galassie": "rete", "Grande Attrattore": "rete", "Laniakea": "rete",
		"Ammasso in collisione": "rete", "Scontro tra ammassi": "proprio"}
	var quante := 0
	for v in DATI_ALBUM.VOCI:
		if v["album"] != "Ragnatela cosmica":
			continue
		quante += 1
		var f := FormeDelleVoci.della_voce(v["nome"])
		controlla(f.get("famiglia", "") == famiglie.get(v["nome"], "?"), "%s e nella sua famiglia (%s)" % [v["nome"],
			f.get("famiglia", "")])
		var m := ImmagineDellaVoce.modello(f)
		var pezzi := m.find_children("*", "MeshInstance3D", true, false).size() + m.find_children("*",
			"MultiMeshInstance3D", true, false).size()
		controlla(pezzi > 0, "%s ha un modello" % v["nome"])
		m.free()
	controlla(quante == 14, "l'album Ragnatela cosmica ha 14 voci (%d)" % quante)
	controlla(FormeDelleVoci.FORME_DELLA_RAGNATELA.size() == 14, "una forma per ogni voce della Ragnatela")


## Le voci del finale e i due disegni propri degli eventi (sessione scaletta-passo-9b-17, A-COS-191): ognuna ha la sua
## forma, nella famiglia di R-COS-1300, e il suo modello ha qualcosa da disegnare, in ogni modo che la galleria confronta.
## Gli undici isotopi del finale sono nuclei con i loro protoni e neutroni; il Buco nero che evapora non ha il disco.
func prova_delle_forme_del_finale() -> void:
	var famiglie := {"Nana bianca di elio": "corpo", "Nana nera": "corpo", "Buco nero che evapora": "buco_nero",
		"Raggio cosmico": "proprio", "Lampo gamma e onda gravitazionale": "proprio"}
	for nome in famiglie:
		var f := FormeDelleVoci.della_voce(nome)
		controlla(f.get("famiglia", "") == famiglie[nome], "%s e nella sua famiglia (%s)" % [nome, f.get("famiglia", "")])
		for cambio in [{}, {"buco": "lampo", "raggio": "scia", "lampo": "spirale"}]:
			var g := f.duplicate()
			g.merge(cambio, true)
			var m := ImmagineDellaVoce.modello(g)
			var pezzi := m.find_children("*", "MeshInstance3D", true, false).size() + m.find_children("*",
				"MultiMeshInstance3D", true, false).size()
			controlla(pezzi > 0, "%s ha un modello %s" % [nome, cambio])
			m.free()
	var finale := 0
	for v in DATI_ALBUM.VOCI:
		if v["album"] == "Isotopi" and v.get("via", "") == "finale":
			finale += 1
			controlla(FormeDelleVoci.della_voce(v["nome"]).get("famiglia", "") == "nucleo", "%s e un nucleo" % v["nome"])
	controlla(finale == 11, "gli isotopi del finale sono 11 (%d)" % finale)
	controlla(FormeDelleVoci.della_voce("Idrogeno-1") == FormeDelleVoci.nucleo(1, 0), "l'idrogeno-1 e un protone solo")
	controlla(FormeDelleVoci.della_voce("Vanadio-50") == FormeDelleVoci.nucleo(23, 27), "il vanadio-50 ha 23 e 27")
	# Il buco nero che evapora ha l'ombra e la luce che perde, senza il disco di gas inclinato del buco nero stellare:
	# tutti i suoi pezzi sono mesh, nessuno e il nodo inclinato che tiene il disco.
	for nome in ["Buco nero che evapora", "Buco nero stellare"]:
		var b := ImmagineDellaVoce.modello(FormeDelleVoci.della_voce(nome))
		var solo_mesh := b.get_children().all(func(c): return c is MeshInstance3D)
		controlla(solo_mesh == (nome == "Buco nero che evapora"), "%s: il disco solo nel buco nero stellare" % nome)
		b.free()
