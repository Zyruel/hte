extends "res://prove/base_delle_prove.gd"
## Le prove delle immagini delle voci d'album (da R-GEN-407 a R-GEN-409, da R-COS-2359 a R-COS-2360): la forma di ogni voce
## (logica/forme_delle_voci.gd) e il modello che la vista ne costruisce (vista/immagine_della_voce.gd).

const DATI_ALBUM := preload("res://logica/dati_degli_album.gd")
const DATI_TAVOLA := preload("res://logica/dati_della_tavola.gd")
## Quante voci ha ogni album di cui si disegna la figura, e la famiglia delle sue forme (R-COS-2359).
const ALBUM := {"Destini stellari": [22, ["destino"]], "Pianeti": [14, ["corpo", "sistema"]],
	"Sistema Solare": [33, ["corpo", "sistema"]], "Galassia": [18, ["galassia"]], "Ragnatela cosmica": [14, ["galassia"]]}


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
	for e in FormeDelleVoci.MASSA_DEL_NUCLEO:
		var f := FormeDelleVoci.dell_elemento(e)
		controlla(f["protoni"] == Nomi.protoni(e) and f["neutroni"] >= 0, "Il nucleo di %s ha i suoi protoni" % e)
	controlla(FormeDelleVoci.dell_elemento("carbonio") == FormeDelleVoci.nucleo(6, 6).merged({"elemento": "carbonio"}), "Il carbonio e il carbonio-12")
	controlla(FormeDelleVoci.dell_elemento("osmio") == FormeDelleVoci.nucleo(76, 116).merged({"elemento": "osmio"}), "L'osmio e l'osmio-192")
	controlla(FormeDelleVoci.dell_elemento("promezio").is_empty(), "Il promezio non ha ancora l'immagine")


## Il modello di un nucleo ha una pallina per nucleone, protoni e neutroni del loro colore.
func prova_del_modello_del_nucleo() -> void:
	var m := ImmagineDellaVoce.modello(FormeDelleVoci.dell_elemento("uranio"))
	var istanze: Array = m.find_children("*", "MultiMeshInstance3D", true, false)
	controlla(istanze.size() == 1 and (istanze[0] as MultiMeshInstance3D).multimesh.instance_count == 238,
		"L'uranio-238 ha 238 palline")
	m.free()
	var disposte := ImmaginiDeiNuclei._disponi(Scultura.new(1), 92, 238)
	controlla(disposte[0].size() == 238 and disposte[2].size() == 92, "e 92 sono protoni (%d)" % disposte[2].size())


## Accanto agli altri, un nucleo cresce con la radice cubica dei nucleoni, come i nuclei veri (F-COS-1353), e il piu
## piccolo resta leggibile.
func prova_che_il_nucleo_cresca_come_in_natura() -> void:
	var uno := ImmaginiDeiNuclei.misura_accanto_agli_altri(1)
	var otto := ImmaginiDeiNuclei.misura_accanto_agli_altri(8)
	var ventisette := ImmaginiDeiNuclei.misura_accanto_agli_altri(27)
	controlla(vicini(otto - uno, ventisette - otto, 1e-4), "da 1 a 8 e da 8 a 27 cresce uguale: %.3f, %.3f, %.3f" % [uno, otto, ventisette])
	controlla(uno > 0.4 and ImmaginiDeiNuclei.misura_accanto_agli_altri(238) == 1.0, "l'idrogeno si legge, l'uranio riempie il posto")


## Quanti pezzi si vedono in un modello: le facce, e i grani e i veli del gas ripetuti.
func _quanti_pezzi(m: Node3D) -> int:
	return m.find_children("*", "MeshInstance3D", true, false).size() \
		+ m.find_children("*", "MultiMeshInstance3D", true, false).size()


## Ogni voce di ogni album ha la sua forma, nella sua famiglia, e il suo modello ha qualcosa da disegnare (A-COS-191).
func prova_delle_forme_di_ogni_album() -> void:
	var quante := {}
	for v in DATI_ALBUM.VOCI:
		if not ALBUM.has(v["album"]):
			continue
		quante[v["album"]] = quante.get(v["album"], 0) + 1
		var f := FormeDelleVoci.della_voce(v["nome"])
		controlla(f.get("famiglia", "") in ALBUM[v["album"]][1], "%s e nella sua famiglia (%s)" % [v["nome"], f.get("famiglia", "")])
		var m := ImmagineDellaVoce.modello(f)
		controlla(_quanti_pezzi(m) > 0, "%s ha un modello" % v["nome"])
		m.free()
	for album in ALBUM:
		controlla(quante[album] == ALBUM[album][0], "l'album %s ha %d voci (%d)" % [album, ALBUM[album][0], quante[album]])


## Due voci non hanno la stessa figura: ognuna ha il suo disegno, o la sua misura e la sua pelle.
func prova_che_ogni_voce_abbia_la_sua_figura() -> void:
	var viste := {}
	for v in DATI_ALBUM.VOCI:
		var f := FormeDelleVoci.della_voce(v["nome"])
		if f.is_empty() or f["famiglia"] == "nucleo":
			continue
		controlla(not viste.has(f), "%s e %s hanno la stessa figura" % [v["nome"], viste.get(f, "")])
		viste[f] = v["nome"]


## Le proporzioni vengono dai dati dello strato 2: il disco spesso e tre volte piu alto del sottile (F-COS-1297),
## e la galassia nell'alone di materia oscura e piccola quanto dice il raggio viriale (F-COS-1428).
func prova_delle_misure_della_galassia() -> void:
	var m := FormeDelleVoci.MISURE_DELLA_GALASSIA
	var rapporto: float = m["altezza_del_disco_spesso"] / m["altezza_del_disco_sottile"]
	controlla(absf(rapporto - 3.0) < 0.1, "il disco spesso e alto circa tre volte il sottile (%.2f)" % rapporto)
	var disco: float = m["raggio_del_disco"] / m["raggio_dell_alone_oscuro"]
	controlla(disco > 0.04 and disco < 0.07, "il disco e circa un diciottesimo dell'alone oscuro (%.3f)" % disco)


## I corpi hanno il raggio in raggi della Terra, e cio che li fa riconoscere: gli anelli di Saturno, la macchia di Giove.
func prova_dei_corpi() -> void:
	for forme: Dictionary in [FormeDelleVoci.FORME_DEI_PIANETI, FormeDelleVoci.FORME_DEL_SISTEMA_SOLARE]:
		for nome in forme:
			if forme[nome]["famiglia"] == "corpo":
				controlla(forme[nome].get("raggio", 0.0) > 0.0 and (ImmaginiDeiCorpi.PELLI.has(forme[nome]["pelle"])
					or forme[nome]["pelle"] == "sole"),
					"%s ha un raggio e una pelle" % nome)
	controlla(FormeDelleVoci.della_voce("Saturno")["con"] == "anelli", "Saturno ha i suoi anelli")
	controlla(FormeDelleVoci.della_voce("Giove")["zone"][0][3] == "macchia_rossa", "Giove ha la sua macchia")


## Le proporzioni vengono dai dati: i raggi dei corpi sono la meta dei diametri dello strato 2, la
## divisione di Cassini sta tra l'anello B e l'anello A, le lacune di Kirkwood dentro la
## fascia degli asteroidi.
func prova_delle_misure_del_sistema_solare() -> void:
	var forme := FormeDelleVoci.FORME_DEL_SISTEMA_SOLARE
	controlla(absf(float(forme["Luna"]["raggio"]) - 3475.0 / 2.0 / 6371.0) < 0.002, "il raggio della Luna dallo strato 2")
	controlla(absf(float(forme["Giove"]["raggio"]) - 142984.0 / 2.0 / 6371.0) < 0.01, "il raggio di Giove dallo strato 2")
	var m := FormeDelleVoci.MISURE_DEL_SISTEMA_SOLARE
	var saturno: Array = m["anelli"]["Saturno"]
	controlla(float(saturno[2][1]) < float(saturno[3][0]), "la divisione di Cassini tra l'anello B e l'anello A")
	var fascia: Array = m["fascia_degli_asteroidi"]
	for l in m["lacune_di_kirkwood"]:
		controlla(float(l) > float(fascia[0]) and float(l) < float(fascia[1]), "la lacuna a %.2f e nella fascia" % l)
	controlla(float(saturno[-1][1]) > 2.0, "gli anelli di Saturno arrivano oltre due raggi")


## Gli undici isotopi del finale sono nuclei con i loro protoni e neutroni.
func prova_delle_forme_del_finale() -> void:
	var finale := 0
	for v in DATI_ALBUM.VOCI:
		if v["album"] == "Isotopi" and v.get("via", "") == "finale":
			finale += 1
			controlla(FormeDelleVoci.della_voce(v["nome"]).get("famiglia", "") == "nucleo", "%s e un nucleo" % v["nome"])
	controlla(finale == 11, "gli isotopi del finale sono 11 (%d)" % finale)
	controlla(FormeDelleVoci.della_voce("Idrogeno-1") == FormeDelleVoci.nucleo(1, 0), "l'idrogeno-1 e un protone solo")
	controlla(FormeDelleVoci.della_voce("Vanadio-50") == FormeDelleVoci.nucleo(23, 27), "il vanadio-50 ha 23 e 27")
