class_name Nomi
extends RefCounted
## Il solo posto che decide come si chiama a schermo una cosa del Cosmo. Tutte le schermate e le
## finestre passano da qui: cosi i nomi sono gli stessi ovunque, e quando arrivera lo strato 3 con
## i nomi umani (R-GEN-150, R-COS-158) basta cambiare questo file.
##
## Dentro il codice le cose restano chiamate con il nome umano ("ossigeno", "Carbonio-12",
## "Fusione dell'elio"): sono le chiavi dei dati e del salvataggio, come nei documenti (R-GEN-209).
## A schermo, prima dello strato 3, si vedono i nomi del Cosmo:
##   un elemento: il numero di protoni ("8") dove manca spazio, il numero e il soprannome
##     ("8 quello che torna") nei pannelli aperti, nelle schede e nelle finestre (R-COS-158);
##   un isotopo: il numero di protoni e il numero di massa, tutti e due nel tassello, la massa
##     piccola in alto a sinistra come in "12C" ("{6|12}");
##   un generatore: "Fusione 2 - la prima cenere", dal combustibile che consuma;
##   il nodo Ciclo CNO: "Ciclo di 6, 7 e 8".
## Le regole sono in docs/interfaccia/02-cosmo.md, sezione "Nomi a schermo".
##
## Il numero di un elemento esce con un segno attorno, "{8}" (un isotopo "{6|12}", con la massa
## dopo la barra): la vista lo disegna in un tassello,
## un quadratino chiaro come una casella della tavola (R-COS-816), cosi non si confonde con le
## quantita che gli stanno accanto. Qui si dice solo "questo e il numero di un elemento"; come si
## disegna lo decide la vista (vista/testo_con_tasselli.gd), che non rifa i nomi (R-GEN-327).

const D := preload("res://logica/dati_della_tavola.gd")
const R := preload("res://logica/regole_capitolo_1.gd")
## La stellina della metallicita e degli effetti: nei testi la vista la disegna, d'oro.
const STELLINA := "✦"
const CL := preload("res://logica/cattura_lenta.gd")
## Gli isotopi che hanno un nome umano loro, senza il numero di massa.
const ISOTOPI_CON_UN_NOME := {"Deuterio": ["idrogeno", 2]}
## I nodi dell'albero che nel nome umano hanno elementi.
const NODI := {"Ciclo CNO": "Ciclo di {6}, {7} e {8}"}

## I nomi descrittivi delle voci degli album che non sono isotopi (R-GEN-150), scelti nel design il
## 2026-11-23: la colonna "Nome descrittivo" delle tabelle di docs/cosmo/01-design-album-altri.md.
## Ci sono anche le voci dei capitoli che il prototipo non ha ancora, cosi quando arrivano il nome c'e gia.
## Le voci che tengono il loro nome (Grumo di gas in caduta, Raggio cosmico, Gigante gassoso, Pianeta di
## lava) non servono. Un elemento nel nome si scrive con il nome umano, come nei documenti, e diventa il
## numero nel tassello passando da nel_testo: "Brace di carbonio e ossigeno" a schermo e "Brace di {6} e {8}".
## Un evento a schermo si chiama come la sua voce (R-COS-854), quindi questa tabella vale anche per gli eventi.
const VOCI := {
	# Destini stellari
	"Resto di supernova": "Nube in espansione",
	"Stella di neutroni": "Nocciolo di venticinque chilometri",
	"Pulsar": "Nocciolo che lampeggia",
	"Magnetar": "Nocciolo calamita",
	"Nana bruna": "Stella mancata",
	"Nana rossa": "Piccola stella che brucia tutto",
	"Nana bianca di carbonio e ossigeno": "Brace di carbonio e ossigeno",
	"Nana bianca di ossigeno, neon e magnesio": "Brace di ossigeno, neon e magnesio",
	"Nebulosa planetaria": "Velo acceso dalla brace",
	"Buco nero stellare": "Pozzo buio",
	"Collasso diretto, senza supernova": "Pozzo senza esplosione",
	"Nana nera": "Brace spenta",
	"Brillamento di nana rossa": "Sfuriata della piccola stella",
	"Nana bianca di elio": "Brace di elio",
	"Buco nero che evapora": "Pozzo buio che si consuma",
	"Nova": "Brace che si riaccende",
	"Supernova di tipo Ia": "Brace che esplode",
	"Kilonova": "Due noccioli che si fondono",
	"Binaria a raggi X": "Nocciolo che divora la compagna",
	"Supernova magnetorotazionale": "Trottola che esplode",
	"Lampo gamma e onda gravitazionale": "Lampo dello scontro",
	# Galassia
	"Nube molecolare": "Culla di stelle",
	"Stelle di Popolazione III": "Prime stelle senza metalli",
	"Stelle di Popolazione II": "Stelle povere di metalli",
	"Stelle di Popolazione I": "Stelle ricche di metalli",
	"Prime galassie": "Galassie dell'alba",
	"Ammasso globulare": "Sfera di stelle antiche",
	"Ammasso aperto": "Grappolo che si scioglie",
	"Disco spesso": "Disco antico",
	"Disco sottile": "Disco giovane",
	"Barra centrale": "Trave di stelle",
	"Bracci a spirale": "Spirale di stelle",
	"Alone stellare": "Alone dei resti",
	"Alone di materia oscura": "Alone invisibile",
	"Buco nero supermassiccio centrale": "Pozzo gigante",
	"Bolle di Fermi": "Bolle gemelle del centro",
	"Galassia nana satellite": "Piccola galassia in orbita",
	"Galassia nana in arrivo": "Piccola galassia in arrivo",
	"Fusione con una galassia nana": "Piccola galassia inghiottita",
	# Pianeti
	"Disco protoplanetario": "Culla dei pianeti",
	"Disco di detriti": "Disco di polvere e ghiaccio",
	"Collisione nel disco di detriti": "Collisione nel disco",
	"Pianeta terrestre": "Pianeta di roccia",
	"Super-Terra": "Grande pianeta di roccia",
	"Mini-Nettuno": "Piccolo pianeta di gas",
	"Nettuniano": "Pianeta di gas medio",
	"Giove caldo": "Gigante rovente",
	"Mondo oceanico": "Pianeta d'acqua e roccia",
	"Pianeta attorno a due stelle": "Pianeta di una coppia",
	"Pianeta attorno a una pulsar": "Pianeta del nocciolo",
	"Pianeta errante": "Pianeta senza stella",
	# Sistema Solare: la catena di casa con "nostro", le altre con il loro tratto unico (R-COS-855)
	"Sole": "La nostra stella",
	"Mercurio": "Il pianeta più vicino",
	"Venere": "Il pianeta più caldo",
	"Terra": "Il nostro pianeta",
	"Marte": "Il pianeta di ruggine",
	"Giove": "Il gigante più grande",
	"Saturno": "Il gigante che galleggerebbe",
	"Urano": "Il gigante che rotola",
	"Nettuno": "Il gigante dei venti",
	"Theia": "Il pianeta che diventò luna",
	"Luna": "La nostra luna",
	"Fascia degli asteroidi": "Il pianeta mai nato",
	"Cerere": "Il sasso più grande della fascia",
	"Fascia di Kuiper": "Anello di ghiaccio",
	"Plutone": "Il cuore ghiacciato",
	"Haumea": "Il piccolo mondo con gli anelli",
	"Makemake": "Il secondo lume della fascia",
	"Eris": "Il mondo lontano tre volte",
	"Comete": "Ghiacci con la coda",
	"Sciame di meteore": "Stelle cadenti",
	"Nube di Oort": "La nube mai vista",
	"Ganimede": "La luna più grande",
	"Titano": "La luna dei laghi",
	"Encelado": "La luna dei getti",
	"Anelli di Saturno": "Anelli di ghiaccio e roccia",
	"Eliosfera": "Il confine del vento",
	"Solidi più antichi": "I sassi più vecchi",
	"Europa": "La luna di ghiaccio e mare",
	"Io": "La luna dei vulcani",
	"Tritone": "La luna che gira al contrario",
	"Anelli di Urano": "Anelli deboli",
	"Anelli di Nettuno": "Anelli giovani",
	"Anelli di Giove": "Anelli scuri",
	# Ragnatela cosmica
	"Fondo cosmico": "La luce più antica",
	"Filamento": "Ponte di materia",
	"Vuoto": "Bolla che si svuota",
	"Gruppo Locale": "Il nostro gruppo",
	"Galassia a disco": "Disco di stelle",
	"Galassia ellittica": "Galassia tonda",
	"Ammasso di galassie": "Nodo che brilla",
	"Galassia a disco spogliata del gas": "Disco spento",
	"Gas diffuso tra le galassie": "Gas dei filamenti",
	"Grande Attrattore": "Il nodo verso cui cadiamo",
	"Laniakea": "Il nostro bacino",
	"Ammasso in collisione": "Due nodi che si attraversano",
	"Galassia nata dalla fusione": "Due galassie diventate una",
	"Scontro tra ammassi": "Scontro tra nodi",
}

## I nomi degli achievement (R-COS-856): i gruppi di voci, e la cosa presa al volo negli achievement
## degli eventi tappati ("10 grumi afferrati"). Le chiavi sono i nomi con cui achievement.gd li salva.
const GRUPPI_DI_VOCI := {
	"Gruppo di voci: la luce della supernova": "La catena della luce",
	"Gruppo di voci: i tre resti": "Brace, nocciolo e pozzo",
}
## Gli achievement degli album al 100% (R-COS-1084): "Ogni" e la cosa che l'album raccoglie. Nel prototipo c'e solo
## Ogni filo; gli altri nomi sono gia qui, come li dice la regola.
const ALBUM_AL_100 := {
	"Album al 100%: Elementi": "Ogni casella",
	"Album al 100%: Isotopi": "Ogni nucleo",
	"Album al 100%: Destini stellari": "Ogni destino",
	"Album al 100%: Galassia": "Ogni stella della galassia",
	"Album al 100%: Pianeti": "Ogni pianeta",
	"Album al 100%: Sistema Solare": "Ogni angolo di casa",
	"Album al 100%: Ragnatela cosmica": "Ogni filo",
}
const PRESI_AL_VOLO := {"Grumo di gas in caduta": "grumi", "Berillio-8": "attimi", "Raggio cosmico": "raggi"}


## Il numero di protoni di un elemento (0 se non lo conosce).
static func protoni(elemento: String) -> int:
	var chiave := elemento.to_lower()
	for c in D.FILA:
		if c["elemento"] == chiave:
			return c["protoni"]
	return 0


## Il soprannome di un elemento della fila ("" se non ce l'ha).
static func soprannome(elemento: String) -> String:
	for c in D.FILA:
		if c["elemento"] == elemento:
			return c["soprannome"]
	return ""


## Il segno del tassello: le graffe non compaiono mai nei testi del gioco, quindi non si confondono.
const APRE := "{"
const CHIUDE := "}"
## Dentro il segno di un isotopo, tra il numero di protoni e la massa: "{6|12}".
const MASSA := "|"


## Il segno del valore al livello dopo, negli effetti dei nodi dell'albero (R-COS-1667): la vista lo scrive tra
## parentesi e in celeste. Due parentesi quadre bianche, che nei testi del gioco non compaiono mai.
const APRE_IL_DOPO := "⟦"
const CHIUDE_IL_DOPO := "⟧"


## Il valore al livello dopo, segnato per la vista: "×5,06" diventa "⟦(×5,06)⟧", e a schermo "(×5,06)" in celeste.
static func livello_dopo(valore: String) -> String:
	return APRE_IL_DOPO + "(" + valore + ")" + CHIUDE_IL_DOPO


## Un pezzo di testo da disegnare in un tassello: "8" diventa "{8}".
static func in_tassello(testo: String) -> String:
	return APRE + testo + CHIUDE


## Un testo diviso nei suoi pezzi: quelli normali e quelli nel tassello, nell'ordine.
## "Fusione {2} - la prima cenere" da [{"testo": "Fusione ", "tassello": false},
## {"testo": "2", "tassello": true}, {"testo": " - la prima cenere", "tassello": false}].
## Il tassello di un isotopo ha anche la massa: "{6|12}" da {"testo": "6", "tassello": true, "massa": "12"}.
## Una graffa aperta e mai chiusa resta testo normale. Il valore al livello dopo, "⟦(×5,06)⟧", e un pezzo con "dopo"
## vero (R-COS-1667): {"testo": "(×5,06)", "tassello": false, "dopo": true}.
static func pezzi(testo: String) -> Array:
	testo = accorda(testo)
	var risultato := []
	var da := 0
	while da < testo.length():
		var apre := testo.find(APRE_IL_DOPO, da)
		var chiude := testo.find(CHIUDE_IL_DOPO, apre + 1) if apre >= 0 else -1
		if apre < 0 or chiude < 0:
			risultato.append_array(_pezzi_dei_tasselli(testo.substr(da)))
			break
		if apre > da:
			risultato.append_array(_pezzi_dei_tasselli(testo.substr(da, apre - da)))
		risultato.append({"testo": testo.substr(apre + 1, chiude - apre - 1), "tassello": false, "dopo": true})
		da = chiude + 1
	return risultato


## I pezzi di un testo senza il segno del livello dopo: quelli normali e quelli nel tassello.
static func _pezzi_dei_tasselli(testo: String) -> Array:
	var risultato := []
	var da := 0
	while da < testo.length():
		var apre := testo.find(APRE, da)
		var chiude := testo.find(CHIUDE, apre + 1) if apre >= 0 else -1
		if apre < 0 or chiude < 0:
			risultato.append({"testo": testo.substr(da), "tassello": false})
			break
		if apre > da:
			risultato.append({"testo": testo.substr(da, apre - da), "tassello": false})
		var dentro := testo.substr(apre + 1, chiude - apre - 1)
		if MASSA in dentro:
			risultato.append({"testo": dentro.get_slice(MASSA, 0), "tassello": true, "massa": dentro.get_slice(MASSA, 1)})
		else:
			risultato.append({"testo": dentro, "tassello": true})
		da = chiude + 1
	return risultato


## L'articolo o la preposizione attaccati a un numero: il gruppo 1 e la parola con lo spazio dopo, il gruppo 2 quella con
## l'apostrofo. Dopo, senza prenderli ("(?="), o il numero di protoni di un tassello (gruppo 3) o la parte intera di una
## percentuale (gruppo 4), anche la prima di "8-15%".
static var _davanti_al_numero: RegEx


## Il testo con gli articoli e le preposizioni accordati al numero che li segue, se e un tassello o una percentuale.
## I testi sono scritti con i nomi umani ("dall'antimonio", "lo zolfo") o con un numero che si sa solo giocando
## ("cresciuto del %s%%"), e l'articolo va sul numero letto: davanti a uno, otto, undici e agli ottanta si elide ("l'8",
## "dall'83%"), davanti a zero vuole "lo" ("lo 0,5%"), davanti agli altri no ("il 16", "dal 51"); "d'" diventa "di",
## "uno" "un", "ed" e "ad" perdono la d davanti a una consonante. Lo chiama pezzi, da cui passa ogni testo disegnato con
## i tasselli, anche quelli composti dal codice.
static func accorda(testo: String) -> String:
	if not APRE in testo and not "%" in testo:
		return testo
	if _davanti_al_numero == null:
		_davanti_al_numero = RegEx.create_from_string("(?i)\\b(?:(il|lo|del|dello|dal|dallo|al|allo|nel|nello|sul|sullo|uno|ed|ad) |(l|dell|dall|all|nell|sull|d)['’])(?=\\{(\\d+)|(\\d+(?:\\.\\d{3})*)(?:,\\d+)?(?:-\\d+(?:,\\d+)?)?%)")
	var risultato := testo
	var trovati := _davanti_al_numero.search_all(testo)
	# Dall'ultimo al primo, cosi le posizioni di quelli prima restano buone.
	trovati.reverse()
	for m in trovati:
		var scritta: String = m.get_string(1) + m.get_string(2)
		var nuova := _davanti_a(scritta.to_lower(), m.get_string(3) + m.get_string(4))
		if scritta.left(1) != scritta.left(1).to_lower():
			nuova = nuova.left(1).to_upper() + nuova.substr(1)
		risultato = risultato.substr(0, m.get_start()) + nuova + risultato.substr(m.get_end())
	return risultato


## L'articolo o la preposizione da scrivere davanti a un numero che non e ne un tassello ne una percentuale (una data, dei
## secondi, un livello), con lo spazio o l'apostrofo che la lega: "il " ma "l'" davanti a 8, "dal " ma "dall'" davanti a
## 1,2. "numero" e scritto come si legge a schermo, con la virgola dei decimali e senza zeri davanti. accorda non li
## guarda, perche in un testo non ogni numero si legge come sta scritto (una data comincia con il giorno).
static func davanti_al_numero(parola: String, numero: String) -> String:
	var intero := numero.get_slice(",", 0)
	# _davanti_a riconosce le migliaia dai punti: "11000" si legge "undicimila", come "11.000".
	for i in range(intero.length() - 3, 0, -3):
		intero = intero.insert(i, ".")
	return _davanti_a(parola, intero)


## La forma giusta di un articolo o di una preposizione ("lo", "dall", "d") davanti al numero scritto "cifre" ("8",
## "11.000"), con lo spazio o l'apostrofo che la lega al numero.
static func _davanti_a(parola: String, cifre: String) -> String:
	# Si legge con una vocale davanti cio che comincia per otto, ottanta, ottocento; undici e undicimila; e l'uno da
	# solo: "1.000" e "1.000.000" si leggono "il mille" e "il milione".
	var primo := cifre.get_slice(".", 0)
	var vocale := primo.begins_with("8") or primo == "11" or cifre == "1"
	var zero := cifre == "0"
	match parola:
		"il", "lo", "l":
			return "l'" if vocale else ("lo " if zero else "il ")
		"del", "dello", "dell":
			return "dell'" if vocale else ("dello " if zero else "del ")
		"dal", "dallo", "dall":
			return "dall'" if vocale else ("dallo " if zero else "dal ")
		"al", "allo", "all":
			return "all'" if vocale else ("allo " if zero else "al ")
		"nel", "nello", "nell":
			return "nell'" if vocale else ("nello " if zero else "nel ")
		"sul", "sullo", "sull":
			return "sull'" if vocale else ("sullo " if zero else "sul ")
		"d":
			return "di "
		"uno":
			return "uno " if zero else "un "
		"ed":
			return "ed " if vocale else "e "
		"ad":
			return "ad " if vocale else "a "
	return parola + " "


## Lo stesso testo senza i segni, per i posti che non disegnano il tassello: "{8}" torna "8",
## "{6|12}" diventa "6, massa 12".
static func senza_segni(testo: String) -> String:
	var risultato := ""
	for p in pezzi(testo):
		risultato += p["testo"] + (", massa " + p["massa"] if p.has("massa") else "")
	return risultato


## La forma breve, dove manca spazio: il solo numero di protoni, nel tassello: "{8}".
static func numero(elemento: String) -> String:
	var z := protoni(elemento)
	return in_tassello(str(z)) if z > 0 else elemento


## Il nome intero di un elemento: "{8} quello che torna" (R-GEN-085, R-COS-158). Senza virgola:
## il tassello separa gia il numero dal soprannome (scelta di design, R-COS-816).
static func elemento(nome_umano: String) -> String:
	var s := soprannome(nome_umano)
	return "%s %s" % [numero(nome_umano), s] if s != "" else numero(nome_umano)


## Il nome di un generatore: l'accrescimento resta tale; una fusione prende il numero e il
## soprannome del combustibile che consuma: "Fusione {1} - il primo combustibile".
## La cattura lenta non consuma un combustibile della catena: resta Cattura lenta di neutroni.
static func generatore(k: int) -> String:
	if k == CL.INDICE:
		return CL.GENERATORE["nome"]
	var g: Dictionary = R.GENERATORI[k]
	if g["paga"] == g["produce"]:
		return g["nome"]
	return "Fusione %s - %s" % [numero(g["paga"]), soprannome(g["paga"])]


## Il nome di un generatore dove il soprannome non ci sta intero: una fusione con il solo tassello del
## combustibile, "Fusione {1}" (scelta di design, A-COS-159), e "Cattura lenta"; gli altri restano come sono. Il soprannome del
## combustibile si legge gia nella riga di sopra, dove e il prodotto del generatore prima.
static func generatore_breve(k: int) -> String:
	if k == CL.INDICE:
		return "Cattura lenta"
	var g: Dictionary = R.GENERATORI[k]
	if g["paga"] == g["produce"]:
		return g["nome"]
	return "Fusione %s" % numero(g["paga"])


## Il nome di un isotopo, dati l'elemento e il numero di massa: il tassello con tutti e due, "{6|12}".
## La massa nel tassello distingue a colpo d'occhio un isotopo da un elemento (scelta di design).
static func isotopo(nome_umano: String, massa: int) -> String:
	var z := protoni(nome_umano)
	return in_tassello("%d%s%d" % [z, MASSA, massa]) if z > 0 else "%s, massa %d" % [nome_umano, massa]


## Il nome a schermo di una voce degli album. Le voci degli isotopi ("Carbonio-12", "Deuterio")
## diventano "{6|12}"; le altre prendono il nome descrittivo ("Pulsar" diventa "Nocciolo che lampeggia"),
## o restano come sono se il nome lo tengono.
static func voce(nome: String) -> String:
	if VOCI.has(nome):
		return nel_testo(VOCI[nome])
	if ISOTOPI_CON_UN_NOME.has(nome):
		var dati: Array = ISOTOPI_CON_UN_NOME[nome]
		return isotopo(dati[0], dati[1])
	var pm := protoni_e_massa(nome)
	if not pm.is_empty():
		return isotopo(nome.get_slice("-", 0), pm[1])
	return nome


## I protoni e il numero di massa di un isotopo dal nome della sua voce: "Carbonio-12" da [6, 12], "Deuterio" [1, 2];
## vuoto se il nome non e un isotopo. E il solo posto che legge un isotopo dal suo nome: lo usano i nomi a schermo, la
## forma dell'immagine (forme_delle_voci.gd) e lo strato 2 dell'album Isotopi (Album.protoni_e_neutroni).
static func protoni_e_massa(nome: String) -> Array:
	if ISOTOPI_CON_UN_NOME.has(nome):
		var dati: Array = ISOTOPI_CON_UN_NOME[nome]
		return [protoni(dati[0]), int(dati[1])]
	var parti := nome.split("-")
	if parti.size() == 2 and parti[1].is_valid_int() and protoni(parti[0]) > 0:
		return [protoni(parti[0]), int(parti[1])]
	return []


## Vero se il nome a schermo di una voce e solo un tassello, come quello di un isotopo ("{6|12}"): la
## vista lo scrive in grande. Un nome descrittivo, anche con un tassello dentro ("Brace di {2}"), no.
static func solo_un_tassello(testo: String) -> bool:
	var p := pezzi(testo)
	return p.size() == 1 and p[0]["tassello"]


## Il nome a schermo di un nodo dell'albero.
static func nodo(nome: String) -> String:
	return nel_testo(NODI.get(nome, nome))


## L'effetto di un nodo dell'albero a schermo. Negli effetti dei nodi degli eventi un evento o una voce e scritto
## "[voce:nome umano]", e qui prende il suo nome a schermo, come l'evento quando compare (R-COS-854): "[voce:Sciame di
## meteore]" diventa "Stelle cadenti" (A-COS-194, scelta di design "Descrittivo per tutti"). Il resto passa da nel_testo.
static func effetto_del_nodo(testo: String) -> String:
	var segni := RegEx.create_from_string("\\[voce:([^\\]]+)\\]")
	var risultato := testo
	for m in segni.search_all(testo):
		risultato = risultato.replace(m.get_string(0), voce(m.get_string(1)))
	return nel_testo(risultato)


## Il nome a schermo di un achievement (R-COS-856). Dentro il gioco gli achievement si chiamano con cio
## che festeggiano ("10 reset", "Gruppo di risorse: fusione dell'elio", "Raggio cosmico: 5 tocchi"):
## sono le chiavi del salvataggio, e qui diventano i nomi scelti nel design:
##   un numero di reset: "10 generazioni";
##   un gruppo di risorse: "Le ceneri" e il soprannome del combustibile, "Le ceneri della prima cenere";
##   un gruppo di voci: il suo nome, "La catena della luce";
##   un evento tappato: il numero e la cosa presa al volo, "5 raggi afferrati";
##   un album al 100%: "Ogni" e la cosa che l'album raccoglie, "Ogni filo".
static func achievement(nome: String) -> String:
	var reset := RegEx.create_from_string("^(\\d+) reset$").search(nome)
	if reset:
		return "%s generazioni" % reset.get_string(1)
	var testa := "Gruppo di risorse: "
	if nome.begins_with(testa):
		for k in R.GENERATORI.size():
			if String(R.GENERATORI[k]["nome"]).to_lower() == nome.substr(testa.length()):
				return "Le ceneri " + con_di(soprannome(R.GENERATORI[k]["paga"]))
	if GRUPPI_DI_VOCI.has(nome):
		return GRUPPI_DI_VOCI[nome]
	if ALBUM_AL_100.has(nome):
		return ALBUM_AL_100[nome]
	# Un evento tappato: "Raggio cosmico: 5 tocchi". La RegEx prende l'evento e il numero.
	var tocchi := RegEx.create_from_string("^(.+): (\\d+) tocchi$").search(nome)
	if tocchi and PRESI_AL_VOLO.has(tocchi.get_string(1)):
		return "%s %s afferrati" % [tocchi.get_string(2), PRESI_AL_VOLO[tocchi.get_string(1)]]
	return nel_testo(nome)


## Un soprannome con "di" davanti, unito all'articolo come in italiano: "il primo combustibile" diventa
## "del primo combustibile", "la prima cenere" "della prima cenere", "l'ultimo combustibile"
## "dell'ultimo combustibile"; senza articolo resta "di": "di quello che torna".
static func con_di(soprannome_: String) -> String:
	for coppia in [["il ", "del "], ["lo ", "dello "], ["la ", "della "], ["l'", "dell'"],
			["i ", "dei "], ["gli ", "degli "], ["le ", "delle "]]:
		if soprannome_.begins_with(coppia[0]):
			return coppia[1] + soprannome_.substr(coppia[0].length())
	return "di " + soprannome_


## Un testo scritto con i nomi umani, con i nomi del Cosmo al loro posto: gli isotopi
## ("Alluminio-26", "Deuterio") e i generatori prima, poi gli elementi, con il solo numero nel tassello.
## Serve ai testi che vengono dai documenti, dove i nomi umani restano per leggibilita (R-COS-158).
static func nel_testo(testo: String) -> String:
	var gia: Variant = _gia_tradotti.get(testo)
	if gia != null:
		return gia
	if _gia_tradotti.size() >= TESTI_DA_RICORDARE:
		_gia_tradotti.clear()
	var tradotto := _tradotto(testo)
	_gia_tradotti[testo] = tradotto
	return tradotto


## I testi gia tradotti. La traduzione dipende solo dal testo (le tabelle sono costanti), e le schermate chiedono le
## stesse frasi quattro volte al secondo, ognuna con una ricerca per ogni elemento. Le frasi con dentro un
## numero che cambia sono sempre nuove: piena, la memoria si svuota.
static var _gia_tradotti := {}
const TESTI_DA_RICORDARE := 2000
## Le RegEx, costruite una volta: prepararle costa piu che usarle.
static var _degli_isotopi: RegEx
static var _delle_parole := {}


## L'istruzione di una voce che manca (Album.istruzione) con i nomi a schermo. Un'altra voce citata li sta tra < e >, e
## prende il suo nome, tra virgolette, prima di cercare gli elementi: il pianeta Mercurio diventerebbe il numero 80.
static func istruzione(testo: String) -> String:
	if _delle_voci_citate == null:
		_delle_voci_citate = RegEx.create_from_string("<([^>]+)>")
	for citata in _delle_voci_citate.search_all(testo):
		testo = testo.replace(citata.get_string(0), "\"%s\"" % voce(citata.get_string(1)))
	return nel_testo(testo)


static var _delle_voci_citate: RegEx


static func _tradotto(testo: String) -> String:
	var risultato := testo
	for k in R.GENERATORI.size():
		var umano: String = R.GENERATORI[k]["nome"]
		if umano != generatore(k):
			risultato = risultato.replace(umano, generatore(k))
			risultato = risultato.replace(umano.to_lower(), generatore(k))
	for nome in ISOTOPI_CON_UN_NOME:
		risultato = risultato.replace(nome, voce(nome))
	# Una RegEx cerca un disegno nel testo: qui una parola, un trattino e un numero ("ferro-60").
	if _degli_isotopi == null:
		_degli_isotopi = RegEx.create_from_string("\\b([A-Za-zàèéìòù]+)-(\\d+)\\b")
	for m in _degli_isotopi.search_all(risultato):
		if protoni(m.get_string(1)) > 0:
			risultato = risultato.replace(m.get_string(0), isotopo(m.get_string(1), int(m.get_string(2))))
	for c in D.FILA:
		risultato = _sostituisci_la_parola(risultato, c["elemento"], in_tassello(str(c["protoni"])))
	return risultato


## Sostituisce una parola intera, con l'iniziale minuscola o maiuscola, e non dentro altre parole.
static func _sostituisci_la_parola(testo: String, parola: String, con: String) -> String:
	var r: RegEx = _delle_parole.get(parola)
	if r == null:
		r = RegEx.create_from_string("(?i)\\b" + parola + "\\b")
		_delle_parole[parola] = r
	return r.sub(testo, con, true)
