extends "res://prove/base_delle_prove.gd"
## I colori degli oggetti (R-GEN-520): un oggetto ha lo stesso colore in ogni schermata, ed e quello deciso. Qui
## si prende il colore che una schermata ha in una costante, o disegna, e si confronta con quello scritto nelle
## regole, a mano: cosi la prova fallisce sia se quella schermata si stacca dalle altre, sia se cambia il file dei
## colori. In qualche caso si guarda solo la costante del file dei colori, non la schermata che la usa.
## Il controllo del codice vieta un colore scritto a mano fuori da stile.gd e colori_degli_oggetti.gd (salvo le
## eccezioni che dichiara), ma non vede un colore sbagliato preso da quel file.
##
## Si confrontano solo gli oggetti e i posti scritti qui sotto. Tutto il resto non si guarda:
## - le costanti degli oggetti che nessuna prova nomina (per esempio la kilonova, le nubi rosa, le stelle delle
##   galassie, il guscio della nova, il disco sulla nana bianca);
## - i colori scelti dentro una funzione. Fanno eccezione le funzioni che danno un colore, che la prova chiama
##   (fascia di Scegli la stella, nana dello sfondo, stella per fase, temperatura, Big Bang), e i pezzi che disegna
##   per leggerne il colore: il Sole e i pianeti della discesa, le stelle morte del passaggio della kilonova (salgono
##   ed escono), le palle delle tre masse di fine capitolo (non i loro resti). Restano fuori, tra gli altri: il
##   compagno, gli altri scenari e passaggi della discesa, il fondale, il Grande Freddo, la mappa della ragnatela, le
##   schegge e il cuore di ferro della stella, il prologo, il resto e il lampo della fine della run, e alcuni pezzi
##   delle immagini delle voci.

const O := preload("res://vista/colori_degli_oggetti.gd")


## Il passaggio della discesa che, invece di disegnare le sfere, ne segna il colore.
class SfereDellaDiscesa extends PassaggiDellaDiscesa:
	var colori: Array[Color] = []

	func _init() -> void:
		super(null)

	func _sfera(_dove: Vector2, _raggio: float, colore: Color) -> void:
		colori.append(colore)

	func _buco_nero(_dove: Vector2, _raggio: float) -> void:
		pass

	func _lampo(_dove: Vector2, _u: float, _raggio: float, _colore: Color = Color.WHITE) -> void:
		pass


## La fine della run che, di ogni palla delle tre masse, segna il colore.
class PalleDellaFine extends FineDellaRun:
	var colori: Array[Color] = []

	func _init() -> void:
		super(null, null)

	func _palla(colore: Color, _raggio: float) -> Control:
		colori.append(colore)
		return Control.new()


## "dove" e un elenco di coppie [schermata, colore]: tutti devono essere "atteso".
func _uguali(oggetto: String, atteso: String, dove: Array) -> void:
	for coppia in dove:
		var colore: Color = coppia[1]
		controlla(colore.to_html(false) == atteso,
			"%s, %s: #%s, atteso #%s" % [oggetto, coppia[0], colore.to_html(false), atteso])


## Le immagini a facce disegnano un oggetto con piu toni: tra loro c'e il suo colore.
func _nella_tavolozza(oggetto: String, atteso: String, dove: Array) -> void:
	for coppia in dove:
		var toni: Array = (coppia[1] as Array).map(func(c: Color) -> String: return c.to_html(false))
		controlla(atteso in toni, "%s, %s: tra i toni %s manca #%s" % [oggetto, coppia[0], toni, atteso])


func prova_delle_stelle_morte() -> void:
	_uguali("la nana bianca", "98b4ff", [["al posto del compagno", CompagnoASchermo.C_NANA_BIANCA],
		["nelle esplosioni del Banco", EsplosioneDelBanco.C_NANA_BIANCA],
		["nella voce Nova", ImmaginiDeiGusci.C_NANA_DELLA_NOVA],
		["appena nata nello sfondo", SfondoGalassia.colore_della_nana(SfondoGalassia.MISURA_NUOVA)]])
	_uguali("la stella di neutroni", "98b4ff", [["al posto del compagno", CompagnoASchermo.C_STELLA_DI_NEUTRONI],
		["nelle esplosioni del Banco", EsplosioneDelBanco.C_STELLA_DI_NEUTRONI],
		["nella binaria a raggi X", ImmaginiDeiDischi.C_STELLA_DI_NEUTRONI],
		["nello sfondo", SfondoGalassia.C_NEUTRONI],
		["alla fine della run", FineDellaRun.COLORI_DEL_RESTO["stella"]]])
	_nella_tavolozza("la nana bianca e la stella di neutroni", "98b4ff", [
		["nella voce della nana bianca", ImmaginiDeiCorpi.TAVOLOZZE["nana_bianca"]],
		["nella voce della stella di neutroni", ImmaginiDeiCorpi.TAVOLOZZE["stella_di_neutroni"]]])


func prova_del_buco_nero_e_del_suo_gas() -> void:
	_uguali("il buco nero", "05070d", [["nel Banco", EsplosioneDelBanco.C_OMBRA_DEL_BUCO],
		["nello sfondo", SfondoGalassia.C_OMBRA_DEL_BUCO], ["alla fine della run", FineDellaRun.COLORI_DEL_RESTO["ombra"]]])
	_uguali("l'orlo del buco nero", "c9b4ff", [["in Futuro", Stile.C_ORLO_DEL_BUCO_NERO],
		["nel file dei colori, per la discesa", O.ORLO_DEL_BUCO_NERO]])
	_uguali("l'anello del buco nero", "ffb04f", [["nel Banco", EsplosioneDelBanco.C_ANELLO_DI_LUCE],
		["nello sfondo", SfondoGalassia.C_ANELLO], ["alla fine della run", FineDellaRun.COLORI_DEL_RESTO["anello"]]])
	_uguali("il gas piu caldo attorno al buco nero", "ffd896", [["nel disco dell'album", ImmaginiDeiDischi.DISCO[4]],
		["nel Banco", EsplosioneDelBanco.C_DISCO_CALDO], ["alla fine della run", FineDellaRun.COLORI_DEL_RESTO["arco"]]])
	_uguali("il gas che cade nel buco nero", "ffb04f", [["nel disco dell'album", ImmaginiDeiDischi.DISCO[3]],
		["nel Banco", EsplosioneDelBanco.C_GAS_CHE_CADE]])


func prova_delle_stelle() -> void:
	_uguali("la nana rossa", "ffc482", [["nell'evento", EventiASchermo.C_NANA_ROSSA],
		["in Scegli la stella", SceltaDellaStella.colore_della_fascia(Classi.NANA_ROSSA)]])
	_nella_tavolozza("la nana rossa", "ffc482", [["nella sua voce", ImmaginiDeiCorpi.TAVOLOZZE["nana_rossa"]],
		["compagna di un'altra stella", ImmaginiDeiCorpi.STELLA_ROSSA]])
	_uguali("la nana bruna", "ffb777",
		[["in Scegli la stella", SceltaDellaStella.colore_della_fascia(Classi.NUBE_TROPPO_PICCOLA)]])
	_nella_tavolozza("la nana bruna", "ffb777", [["nella sua voce", ImmaginiDeiCorpi.TAVOLOZZE["nana_bruna"]],
		["nel bagliore della Run", Stella.COLORI_DEL_BAGLIORE]])
	_uguali("il Sole", "ff8a3d", [["nella Run", _nella_run(Classi.INTERMEDIA, StellaCheInvecchia.Fase.GIGANTE)],
		["nei pezzi del colore di classe", O.SOLE]])
	_nella_tavolozza("il Sole", "ff8a3d", [["nelle immagini", Stella.COLORI_DELLA_STELLA]])
	_uguali("la stella molto massiccia", "9cbdff",
		[["nella Run", _nella_run(Classi.MOLTO_MASSICCIA, StellaCheInvecchia.Fase.FINE)]])
	_nella_tavolozza("la stella molto massiccia", "9cbdff", [["nelle immagini", Stella.COLORI_DELLA_STELLA_AZZURRA]])
	_uguali("la stella senza metalli", "6f8dff",
		[["nella Run", _nella_run(Classi.PRIME_STELLE, StellaCheInvecchia.Fase.NASCITA)]])
	# Ogni colore che la stella della Run puo avere ha il suo labbro, la sua parete e il suo gas.
	for classe in [Classi.PRIME_STELLE, Classi.MOLTO_MASSICCIA, Classi.MASSICCIA, Classi.INTERMEDIA]:
		for colore in O.COLORI_PER_CLASSE[classe]:
			controlla(O.CON_LA_SUPERFICIE.has(colore), "%s: %s ha il suo labbro e il suo gas" % [classe, colore.to_html(false)])
	_uguali("la gigante rossa", "ff8e62", [["tra le giganti della Galassia", ImmaginiDegliSciami.C_GIGANTI_ROSSE]])


## Il colore della superficie della stella della Run di quella classe in quella fase.
func _nella_run(classe: String, fase: StellaCheInvecchia.Fase) -> Color:
	return O.colori_della_run({"classe": classe, "fase": fase, "verso_la_gigante": 0.0})["superficie"]


## La scala di R-GEN-539, classe per classe e fase per fase: nascita, gigante, elio, fine.
func prova_della_stella_che_cambia_vivendo() -> void:
	var attesi := {
		Classi.PRIME_STELLE: ["6f8dff", "6f8dff", "6f8dff", "6f8dff"],
		Classi.MOLTO_MASSICCIA: ["9cbdff", "9cbdff", "9cbdff", "9cbdff"],
		Classi.MASSICCIA: ["6f8dff", "6f8dff", "ffd75e", "ff8e62"],
		Classi.INTERMEDIA: ["cfe3ff", "ff8a3d", "ffd75e", "ff8e62"],
		Classi.NANA_ROSSA: ["ffc482", "ffc482", "ffc482", "ffc482"],
		Classi.NUBE_TROPPO_PICCOLA: ["ffb777", "ffb777", "ffb777", "ffb777"],
	}
	var fasi := StellaCheInvecchia.Fase.values()
	for classe in attesi:
		for i in fasi.size():
			_uguali(classe, attesi[classe][i], [["alla fase %d" % i, O.colore_della_stella(classe, fasi[i])]])


func prova_del_colore_dalla_temperatura() -> void:
	_uguali("la nana bianca", "98b4ff", [["a 100.000 K", O.colore_della_temperatura(100000.0)],
		["sopra la tabella", O.colore_della_temperatura(200000.0)]])
	_uguali("la nana bianca", "c9daff", [["a 10.000 K", O.colore_della_temperatura(10000.0)]])
	_uguali("la nana bianca", "ffcf8b", [["a 4000 K", O.colore_della_temperatura(4000.0)],
		["sotto la tabella", O.colore_della_temperatura(1000.0)]])
	_uguali("il Big Bang", "94b1ff", [["all'inizio", O.colore_del_big_bang(0.0)]])
	_uguali("il Big Bang", "fff1ea", [["a meta", O.colore_del_big_bang(0.5)]])
	_uguali("il Big Bang", "ffa954", [["alla fine", O.colore_del_big_bang(1.0)]])


func prova_del_ferro_e_degli_strati() -> void:
	_uguali("il ferro", "94b1ff", [["nella Run e nelle immagini a strati", Stella.COLORI_DEGLI_ELEMENTI["ferro"]],
		["nella zona dell'albero", ZoneDellAlbero.ZONE[4]["colore"]], ["nelle schegge della discesa", FondaleDellaDiscesa.C_SCHEGGE[0]],
		["nella Tavola", Stile.C_TERRENO_DEL_FERRO]])
	var strati := [["idrogeno", "a83a26", 0, 4, 0], ["elio", "d4562a", 1, 3, 1], ["carbonio", "ea7f30", 2, 2, 2],
		["silicio", "f2d27c", 3, 1, 4]]
	for s in strati:
		_uguali("lo strato di %s" % s[0], s[1], [["nella zona dell'albero", ZoneDellAlbero.ZONE[s[2]]["colore"]],
			["nelle schegge della discesa", FondaleDellaDiscesa.C_SCHEGGE[s[3]]],
			["nella Tavola", Stile.C_TERRENI_DELLA_TAVOLA[s[4]]]])


func prova_di_protoni_e_neutroni() -> void:
	_uguali("il protone", "b8402a", [["nel prologo", ScenaDelPrologo.COLORE_DEL_PROTONE], ["in Futuro", Stile.C_PROTONE]])
	_uguali("il neutrone", "a9b4cc",
		[["nel prologo", ScenaDelPrologo.COLORE_DEL_NEUTRONE], ["in Futuro", Stile.C_NEUTRONE_NEL_TEMPO]])
	_nella_tavolozza("il protone", "b8402a", [["nei nuclei dell'album", ImmaginiDeiNuclei.PROTONI]])
	_nella_tavolozza("il neutrone", "a9b4cc", [["nei nuclei dell'album", ImmaginiDeiNuclei.NEUTRONI]])


func prova_del_sole_e_dei_pianeti_nella_discesa() -> void:
	var parti := []
	ScenariDeiCapitoli._sole(parti)
	var disegnati := {}
	for parte in parti:
		disegnati[parte[0]] = Array((parte[1] as PezziDelFondale.Tavolozza).colori)
	_nella_tavolozza("il Sole", "ff8a3d", [["nella discesa", disegnati["sole"]]])
	# I pianeti sono sfere tutte uguali, una dopo l'altra in quest'ordine: a ognuno la sua parte dei colori.
	var pianeti := [["Mercurio", "8f8478"], ["Terra", "2f6fb6"], ["Giove", "d8c4a2"], ["Saturno", "c9b78f"],
		["Urano", "7ad7fe"], ["Nettuno", "00bfff"]]
	var per_uno: int = disegnati["pianeti"].size() / pianeti.size()
	for i in pianeti.size():
		_nella_tavolozza(pianeti[i][0], pianeti[i][1],
			[["nella discesa", disegnati["pianeti"].slice(i * per_uno, (i + 1) * per_uno)]])


func prova_delle_stelle_morte_che_salgono_nella_discesa() -> void:
	var passaggio := SfereDellaDiscesa.new()
	# A un quinto del passaggio salgono la stella di neutroni, il buco nero e la nana bianca, e niente lampeggia.
	passaggio._disegna_le_sfere_che_arrivano(0.19)
	controlla(passaggio.colori.size() == 2, "salgono due sfere, oltre al buco nero (%d)" % passaggio.colori.size())
	# Poco dopo ne escono due stelle di neutroni, sui due filoni della spirale.
	passaggio._disegna_le_sfere_che_arrivano(0.5)
	controlla(passaggio.colori.size() == 4, "poi ne escono due (%d in tutto)" % passaggio.colori.size())
	for c in passaggio.colori:
		_uguali("la stella di neutroni e la nana bianca", "98b4ff", [["nella discesa", c]])
	passaggio.free()


func prova_delle_tre_masse_di_fine_capitolo() -> void:
	var fine := PalleDellaFine.new()
	var masse := fine._le_tre_masse()
	var attesi := [["la stella molto massiccia", "9cbdff"], ["la gigante rossa", "ff8e62"], ["la nana bruna", "ffb777"]]
	controlla(fine.colori.size() == attesi.size(), "tre masse, tre palle (%d)" % fine.colori.size())
	for i in mini(fine.colori.size(), attesi.size()):
		_uguali(attesi[i][0], attesi[i][1], [["nei Destini stellari di fine capitolo", fine.colori[i]]])
	masse.free()
	fine.free()


func prova_dei_pianeti() -> void:
	var attesi := {"Mercurio": "8f8478", "Venere": "efe6d2", "Terra": "2f6fb6", "Marte": "b5583a", "Giove": "d8c4a2",
		"Saturno": "c9b78f", "Urano": "7ad7fe", "Nettuno": "00bfff", "Theia": "7a6a5e"}
	for nome in attesi:
		_uguali(nome, attesi[nome], [["nel disco a schermo", DiscoNellaScena.COLORI_DEI_CORPI[nome]]])
		var pelle: String = FormeDelleVoci.della_voce(nome)["pelle"]
		_nella_tavolozza(nome, attesi[nome], [["nella sua voce", ImmaginiDeiCorpi.PELLI[pelle]]])


func prova_di_cio_che_non_e_una_stella() -> void:
	_uguali("il gas caldo degli ammassi", "ff7cc4", [["nello scontro tra ammassi", EventiASchermo.C_GAS_CALDO],
		["nella voce Ammasso di galassie", ImmaginiDegliSciami.C_GAS_DELL_AMMASSO]])
	_uguali("il calore del Giove caldo", "ffb264", [["nella sua voce", ImmaginiDeiCorpi.C_CALORE],
		["nel file dei colori", O.CALORE_DEL_GIOVE_CALDO]])
	_uguali("la lava", "ff7a2e", [["nelle immagini dei corpi", ImmaginiDeiCorpi.C_LAVA], ["dentro i pianeti", O.INTERNI["magma"]]])
	_uguali("la materia oscura", "3a4a75", [["nello scontro tra ammassi", EventiASchermo.C_MASSA_DELLE_LENTI],
		["nel file dei colori, per l'album", O.MATERIA_OSCURA]])
	_uguali("le bolle di Fermi", "d9569c",
		[["nella loro voce", ImmaginiDeiGusci.C_BOLLE], ["nello sfondo", SfondoGalassia.C_BOLLE]])
	_uguali("l'onda gravitazionale", "9fb7ff",
		[["nell'evento", EventiASchermo.C_ONDA], ["nella sua voce", ImmaginiDeiDisegniPropri.C_ONDA]])
	_uguali("il campo della magnetar", "c39bff", [["nella sua voce", ImmaginiDeiCorpi.C_CAMPO],
		["alla fine della run", FineDellaRun.COLORI_DEL_RESTO["magnetar"]]])
	_uguali("il fascio della pulsar", "b9cff0", [["nella sua voce", ImmaginiDeiCorpi.FASCIO],
		["nello sfondo", SfondoGalassia.C_FASCIO], ["alla fine della run", FineDellaRun.COLORI_DEL_RESTO["fascio"]]])
	_uguali("la galassia di casa", "ffe6c8", [["nelle voci delle galassie", ImmaginiDelleGalassie.C_BIANCO_DELLA_GALASSIA],
		["nello sfondo", SfondoGalassia.C_BIANCO_DELLA_GALASSIA], ["nella Fusione del Banco", EsplosioneDelBanco.C_GALASSIA],
		["nella ragnatela dell'album", ImmaginiDelleReti.C_CASA]])
