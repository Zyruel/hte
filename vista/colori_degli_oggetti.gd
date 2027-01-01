class_name ColoriDegliOggetti
extends RefCounted
## I colori degli oggetti del gioco: stelle, pianeti, gas, polvere, resti, galassie, particelle. Un oggetto ha un colore
## solo, lo stesso in ogni schermata (R-GEN-512), e sta scritto qui: le altre schermate lo leggono da qui. I colori
## dell'interfaccia, cioe i segni, stanno in stile.gd; un colore scritto altrove lo trova tools/hte_controllo.py --codice.
##
## Accanto a ogni colore c'e il fatto da cui viene (un codice F-, nei documenti) o la regola che lo decide; "Licenza" e
## un colore che il gioco sceglie dove la scienza non lo da, o diverso da quello vero. Un colore nei primi tre gruppi
## di docs/interfaccia/01-comune.md e quello misurato, quello di una luce che l'occhio non vede, o quello di una cosa
## che un colore non ce l'ha.
##
## Le tavolozze a facce vanno dal lato in ombra a quello in piena luce: sono lo stesso colore con meno e con piu luce
## (tools/hte_colori.py, --facce). Dove un colore decide anche una tavolozza, la tavolozza usa la sua costante.


# ====================== le stelle ======================

## Le stelle che cambiano vivendo, con colori di gioco pieni, nell'ordine e al momento che da il dato (R-GEN-539,
## Licenza: le tinte sono di gioco). La Stella senza metalli e la stella massiccia alla nascita, caldissime.
const STELLA_CALDISSIMA := Color("#6f8dff")
const STELLA_APPENA_NATA_INTERMEDIA := Color("#cfe3ff")
## Il Sole e la gigante di massa intermedia: arancio. Licenza (R-GEN-523): il Sole dallo spazio e bianco (F-COS-1974).
const SOLE := Color("#ff8a3d")
const STELLA_CON_L_ELIO := Color("#ffd75e")
## La fine delle stelle con i metalli, e le giganti e supergiganti rosse. Licenza (R-GEN-523): quelle vere sono di un
## arancio chiaro (F-COS-1970, F-COS-1971).
const GIGANTE_ROSSA := Color("#ff8e62")
## La stella molto massiccia, una supergigante blu di 19.000-21.000 K (F-COS-1042, F-COS-1830), per tutta la vita
## (R-COS-2093).
const MOLTO_MASSICCIA := Color("#9cbdff")
## La nana rossa e la nana bruna, il tono di mezzo delle loro figure nei Destini stellari, ovunque (R-GEN-520). Licenza: a
## 3000 K e a 2300 K un occhio le vedrebbe arancio chiaro (F-COS-1831, F-COS-905).
const NANA_ROSSA := Color("#e2623a")
## Anche la nube troppo piccola (R-COS-224).
const NANA_BRUNA := Color("#b0603c")
## La stella gialla e la sfera piccola accanto, nella discesa: due stelle qualunque (R-GEN-523).
const STELLA_GIALLA_DELLA_DISCESA := Color("#f2b23e")

## Per classe, il colore in ogni fase di vita, nell'ordine di StellaCheInvecchia.Fase. La massiccia non ha una fase da gigante: fino all'elio resta
## del colore della nascita.
const COLORI_PER_CLASSE := {
	Classi.PRIME_STELLE: [STELLA_CALDISSIMA, STELLA_CALDISSIMA, STELLA_CALDISSIMA, STELLA_CALDISSIMA],
	Classi.MOLTO_MASSICCIA: [MOLTO_MASSICCIA, MOLTO_MASSICCIA, MOLTO_MASSICCIA, MOLTO_MASSICCIA],
	Classi.MASSICCIA: [STELLA_CALDISSIMA, STELLA_CALDISSIMA, STELLA_CON_L_ELIO, GIGANTE_ROSSA],
	Classi.INTERMEDIA: [STELLA_APPENA_NATA_INTERMEDIA, SOLE, STELLA_CON_L_ELIO, GIGANTE_ROSSA],
	Classi.NANA_ROSSA: [NANA_ROSSA, NANA_ROSSA, NANA_ROSSA, NANA_ROSSA],
	Classi.NUBE_TROPPO_PICCOLA: [NANA_BRUNA, NANA_BRUNA, NANA_BRUNA, NANA_BRUNA],
}


## Il colore di una stella di quella classe in quella fase di vita (R-GEN-539).
static func colore_della_stella(classe: String, fase: StellaCheInvecchia.Fase) -> Color:
	return COLORI_PER_CLASSE[classe][fase]


## Il colore della superficie di adesso, da cio che dice StellaCheInvecchia.superficie: la stella di massa intermedia
## appena nata va verso il colore da gigante un poco alla volta (R-COS-2097).
static func colore_della_superficie(aspetto: Dictionary) -> Color:
	var colore := colore_della_stella(aspetto["classe"], aspetto["fase"])
	return colore.lerp(colore_della_stella(aspetto["classe"], StellaCheInvecchia.Fase.GIGANTE), aspetto["verso_la_gigante"])


## Tutti i colori della stella della Run di quell'aspetto: "superficie", "labbro" e le quattro tinte "gas".
static func colori_della_run(aspetto: Dictionary) -> Dictionary:
	var fase: StellaCheInvecchia.Fase = aspetto["fase"]
	var adesso: Array = CON_LA_SUPERFICIE[colore_della_stella(aspetto["classe"], fase)]
	var gigante: Array = CON_LA_SUPERFICIE[colore_della_stella(aspetto["classe"], StellaCheInvecchia.Fase.GIGANTE)]
	var verso: float = aspetto["verso_la_gigante"]
	var gas := []
	for k in adesso[1].size():
		gas.append((adesso[1][k] as Color).lerp(gigante[1][k], verso))
	return {"superficie": colore_della_superficie(aspetto), "labbro": (adesso[0] as Color).lerp(gigante[0], verso),
		"gas": gas}


## I colori della nana bianca secondo la temperatura, dai modelli ad atmosfera di idrogeno (F-COS-1219): coppie
## temperatura in kelvin e colore, dalla piu calda alla piu fredda.
const COLORI_PER_TEMPERATURA := [
	[100000.0, NANA_BIANCA], [40000.0, Color("#9cb8ff")], [20000.0, Color("#a8c5ff")], [15000.0, Color("#b1cdff")],
	[10000.0, Color("#c9daff")], [8000.0, Color("#dbe3ff")], [7000.0, Color("#eaecff")], [6000.0, Color("#fff7fa")],
	[5000.0, Color("#ffe6c3")], [4000.0, Color("#ffcf8b")],
]


## Il colore a quella temperatura: tra le due righe della tabella piu vicine, in scala logaritmica; sopra la prima
## riga e sotto l'ultima resta il loro.
static func colore_della_temperatura(kelvin: float) -> Color:
	kelvin = minf(kelvin, COLORI_PER_TEMPERATURA[0][0])
	for k in range(1, COLORI_PER_TEMPERATURA.size()):
		var caldo: Array = COLORI_PER_TEMPERATURA[k - 1]
		var freddo: Array = COLORI_PER_TEMPERATURA[k]
		if kelvin >= freddo[0]:
			var t := log(caldo[0] / kelvin) / log(caldo[0] / freddo[0])
			return (caldo[1] as Color).lerp(freddo[1], t)
	return COLORI_PER_TEMPERATURA[-1][1]


## La stella che non ha un colore suo nelle immagini di pianeti, dischi, gusci e disegni propri, dal rosso in ombra al
## giallo chiaro in piena luce (R-GEN-523). Il suo tono di mezzo e l'arancio del Sole.
const STELLA := [Color("#a83a22"), Color("#e0562b"), SOLE, Color("#ffb04f"), Color("#ffd27a"), Color("#fff1b8")]
## La tavolozza della stella molto massiccia (R-COS-2093).
const STELLA_AZZURRA := [Color("#3e4d6b"), Color("#566990"), Color("#738cbe"), Color("#8dace8"), MOLTO_MASSICCIA,
	Color("#cbdaff")]
## I toni della nana rossa: le macchie, la pelle in ombra, la pelle, le zone calde.
const STELLA_NANA_ROSSA := [Color("#7c2418"), STRATO_DI_ELIO, NANA_ROSSA, Color("#f08a4a")]
## La nube troppo piccola e la nana bruna giovane: la stessa luce, con le facce piu scure in ombra.
const STELLA_NANA_BRUNA := [Color("#6d2f3a"), Color("#8a3f34"), Color("#9d5038"), NANA_BRUNA, Color("#c9804a"),
	Color("#e0a070")]

## Cio che accompagna la superficie della stella della Run, per ogni suo colore (R-COS-2387, R-COS-2099): il labbro
## dell'apertura, la stessa tinta con meno luce, e le quattro tinte del disco del gas, dalla piu
## scura. La stella di massa intermedia, a meta strada tra due colori, prende la meta strada anche qui.
const CON_LA_SUPERFICIE := {
	STELLA_CALDISSIMA: [Color("#4559a4"),
		[Color("#1b254b"), Color("#2b3a78"), Color("#4a63b8"), Color("#7d9bf0")]],
	MOLTO_MASSICCIA: [Color("#5a76bd"),
		[Color("#22335f"), Color("#38508c"), Color("#5f7fc4"), Color("#8fb0f0")]],
	STELLA_APPENA_NATA_INTERMEDIA: [Color("#788dbd"),
		[Color("#2e3d5e"), Color("#4b628c"), Color("#7d97c4"), Color("#b4ccf0")]],
	SOLE: [Color("#a8522a"),
		[Color("#5a2a1e"), Color("#8a3018"), Color("#b8502c"), Color("#e07d3a")]],
	STELLA_CON_L_ELIO: [Color("#ad8538"),
		[Color("#59412e"), Color("#8a6420"), Color("#b98f30"), Color("#e6bb48")]],
	GIGANTE_ROSSA: [Color("#a85444"),
		[Color("#5a2b30"), Color("#8a3636"), Color("#b8564a"), Color("#e07a60")]],
}

## La stella che si spegne al Grande Freddo: di quanto si moltiplica il suo colore, dal bianco al niente (F-COS-1951,
## F-COS-1952, F-COS-1953).
const RAFFREDDAMENTO := [Color(1.0, 0.96, 0.88), Color(1.0, 0.81, 0.47), Color(1.0, 0.55, 0.24),
	Color(0.75, 0.2, 0.08), Color(0.27, 0.05, 0.02), Color(0.0, 0.0, 0.0)]


# ====================== i resti ======================

## La nana bianca giovane e calda, a 100.000 K (F-COS-1219), ovunque (R-GEN-520).
const NANA_BIANCA := Color("#98b4ff")
## La crosta a zolle della stella di neutroni, dalla piu chiara, e il tono che la dice dove e un corpo solo, ovunque
## (R-GEN-520). Licenza: un occhio la vedrebbe come la nana bianca piu calda (F-COS-1359).
const CROSTA_DI_NEUTRONI := [Color("#dfe5ff"), Color("#b7c0ff"), Color("#9a94f0"), Color("#7f70dc")]
const STELLA_DI_NEUTRONI := CROSTA_DI_NEUTRONI[2]
const STELLA_DI_NEUTRONI_CHIARA := CROSTA_DI_NEUTRONI[0]
## L'ombra di un buco nero (F-COS-742), e l'orlo chiaro con cui si legge dove il fondo e scuro come lei (R-GEN-534,
## Licenza: l'orlo e del gioco).
const BUCO_NERO := Color("#05070d")
const ORLO_DEL_BUCO_NERO := Color("#c9b4ff")
const ORLO_DEL_BUCO_NERO_SPENTO := Color("#46578a")
## Il gas che gira attorno a un buco nero, dal bordo al centro, e l'anello di luce piegata: i colori del disco
## dell'album, ovunque (R-GEN-520). Licenza: la luce viene dal plasma (F-COS-742), e a occhio non ha un colore noto.
const GAS_DEL_BUCO_NERO := [Color("#6e2a30"), STRATO_DI_ELIO, STRATO_DI_NEON, STRATO_DI_OSSIGENO, LUCE_CALDA]
const ANELLO_DEL_BUCO_NERO := GAS_DEL_BUCO_NERO[3]
## I fasci delle pulsar, che sono soprattutto onde radio (F-COS-1360, Licenza): ovunque gli stessi (R-GEN-524).
const FASCIO_DELLA_PULSAR := Color("#b9cff0")


# ====================== dentro le stelle ======================

## Il ferro, del colore a cui si ferma un corpo caldissimo (F-COS-1972, F-COS-1973): il cuore pieno della Run, la
## fascia della Tavola, la zona della discesa, il ferro nelle immagini (R-GEN-526, Licenza: gli altri strati interni
## sarebbero dello stesso azzurro, e il gioco lo da solo al ferro).
const FERRO := Color("#94b1ff")
## Il colore di ogni elemento nelle immagini con gli strati e nei granelli: dal rosso dell'idrogeno al giallo chiaro del
## silicio, come la stella che si scalda verso il centro; il piombo, della cattura lenta, piu scuro del ferro.
const IDROGENO := Color("#b8402a")
const ELIO := Color("#ec7432")
const NEON := Color("#ff5f9e")
const OSSIGENO := Color("#ffb44c")
const ELEMENTI := {
	"idrogeno": IDROGENO, "elio": ELIO, "carbonio": Color("#6c6a80"),
	"neon": NEON, "ossigeno": OSSIGENO, "silicio": Color("#ffe9a8"),
	"ferro": FERRO,
	"piombo": Color("#7a8094")}

## Gli strati della stella nella Tavola e nella discesa, cinque: idrogeno, elio, carbonio e ossigeno, neon e magnesio,
## silicio (R-GEN-526).
const STRATO_DI_IDROGENO := Color("#6f86dc")
const STRATO_DI_ELIO := Color("#c0452e")
const STRATO_DI_CARBONIO := Color("#dc6a33")
const STRATO_DI_NEON := Color("#ec9440")
const STRATO_DI_OSSIGENO := Color("#f6bd55")
const STRATO_DI_SILICIO := Color("#f0d488")
## Gli strati della stella della Run, dal fuori verso il cuore, e il cuore quando e ancora vuoto (R-COS-2385): da meno
## caldo a piu caldo (F-COS-1972, F-COS-1973). Sono sei: l'elio e il quinto hanno un colore loro. Il cuore pieno e del
## colore del ferro.
const STRATI_DELLA_RUN := [STRATO_DI_IDROGENO, STRATO_DI_ELIO, STRATO_DI_CARBONIO, STRATO_DI_NEON, STRATO_DI_OSSIGENO,
	STRATO_DI_SILICIO]
const CUORE_VUOTO := Color("#f3dc97")

## Il colore di un elemento, ovunque ci sia il suo numero: la strada da cui viene nel gioco. Chi e uno strato della
## stella ha il colore del suo strato, cosi guardando la stella si sa gia quale numero e. Licenza: molti elementi hanno
## piu di una strada, e il colore e di quella che il gioco segue.
const FERRO_NEL_NUMERO := Color("#aeb6cc")
const CATTURA_LENTA := Color("#c05672")
const CATTURA_RAPIDA := Color("#8a78e6")
const DECADIMENTO := Color("#3f9490")
const RAGGI_COSMICI := Color("#dfe5f8")
const ELEMENTO_SENZA_STRADA := Color("#8790b0")
const STRADE_DEGLI_ELEMENTI := [
	[STRATO_DI_IDROGENO, "dal Big Bang", [1, 3]],
	[STRATO_DI_ELIO, "dal Big Bang e dalle stelle", [2]],
	[STRATO_DI_CARBONIO, "dal cuore della stella", [6, 7]],
	[STRATO_DI_NEON, "dal cuore della stella", [10, 11, 12, 13]],
	[STRATO_DI_OSSIGENO, "dal cuore della stella", [8]],
	[STRATO_DI_SILICIO, "dal cuore della stella", [14, 15, 16, 17, 18, 20]],
	[RAGGI_COSMICI, "dai raggi cosmici", [4, 5]],
	[FERRO_NEL_NUMERO, "dalla stella massiccia", [19, 21, 22, 23, 24, 25, 26, 27, 28, 30]],
	[CATTURA_LENTA, "dalla cattura lenta", [9, 29, 31, 32, 33, 37, 38, 39, 40, 41, 42, 43, 44, 46, 48,
		50, 56, 57, 58, 59, 60, 70, 72, 73, 74, 80, 81, 82, 83]],
	[DECADIMENTO, "da un decadimento", [61, 84, 85, 86, 87, 88, 89, 91]],
	[CATTURA_RAPIDA, "dalla cattura rapida", [34, 35, 36, 45, 47, 49, 51, 52, 53, 54, 55, 62, 63, 64, 65, 66, 67,
		68, 69, 71, 75, 76, 77, 78, 79, 90, 92, 94]],
]
static var _colori_degli_elementi := {}


## Il colore dell'elemento con quel numero atomico.
static func colore_dell_elemento(numero: int) -> Color:
	if _colori_degli_elementi.is_empty():
		for strada: Array in STRADE_DEGLI_ELEMENTI:
			for z: int in strada[2]:
				_colori_degli_elementi[z] = strada[0]
	return _colori_degli_elementi.get(numero, ELEMENTO_SENZA_STRADA)


## La strada da cui viene l'elemento con quel numero atomico, in parole; "" se non ce n'e una.
static func strada_dell_elemento(numero: int) -> String:
	for strada: Array in STRADE_DEGLI_ELEMENTI:
		if numero in strada[2]:
			return strada[1]
	return ""


# ====================== le esplosioni e il gas che brilla ======================

## Il lampo di una supernova da collasso (R-GEN-521).
const LAMPO_DI_SUPERNOVA := Color("#fff2d9")
## La Ia dal massimo a un mese dopo: bianca azzurra, poi gialla, poi arancione (F-COS-1059, F-COS-1060, F-COS-1061).
const SUPERNOVA_IA := [Color("#eef4ff"), Color("#fff1c2"), Color("#ffb062"), Color("#e2723c")]
## La kilonova: blu verso i poli, rossa nel piano dell'orbita, che si fa cupa (F-COS-1066, F-COS-1067), e il suo lampo
## nella discesa.
const KILONOVA_BLU := Color("#7fb6ff")
const KILONOVA_ROSSA := Color("#d2453a")
const KILONOVA_CUPA := Color("#5a1620")
const LAMPO_DELLA_KILONOVA := Color("#ffd98a")
## La nova: il guscio rosso dell'idrogeno (F-COS-1053, Deduzione), il lampo bianco appena giallo, il disco sulla nana
## bianca dal centro al bordo (F-COS-1044, F-COS-1046) e il punto dove arriva il flusso.
const GUSCIO_DELLA_NOVA := Color("#ff6f86")
const LAMPO_DELLA_NOVA := Color("#fff4e0")
const DISCO_DELLA_NANA := [Color("#cfe0ff"), Color("#ffe7a8"), Color("#ff9a5a"), Color("#c8553a")]
const PUNTO_CALDO := Color("#fff3c4")
## La palla del Big Bang: azzurra, poi bianca, poi arancio mentre si raffredda (R-GEN-536, F-COS-1951, F-COS-1952).
const BIG_BANG := [FERRO, Color("#fff1ea"), Color("#ffa954")]


## Il colore del Big Bang con il raffreddamento a quel punto, da 0 a 1.
static func colore_del_big_bang(quanto: float) -> Color:
	var passo := clampf(quanto, 0.0, 1.0) * (BIG_BANG.size() - 1)
	var i := mini(int(passo), BIG_BANG.size() - 2)
	return (BIG_BANG[i] as Color).lerp(BIG_BANG[i + 1], passo - i)


## Gli eventi a schermo: il nucleo di elio del Berillio-8, il lampo, il raggio, la nana gialla in arrivo, la meteora,
## la polvere illuminata (Licenze).
const NUCLEO_NELL_EVENTO := Color("#ffd27a")
const LAMPO_DELL_EVENTO := Color("#fff1b8")
const RAGGIO_DELL_EVENTO := Color("#e8ecff")
const METEORA := Color("#fff6e4")
const POLVERE_ILLUMINATA := Color("#eef4ff")
## Un brillamento di nana rossa, a 9000-14.000 K (F-COS-907, F-COS-908).
const BRILLAMENTO_DI_NANA_ROSSA := Color("#b5cdff")


## Il calore che il dito da alla stella: la scia, e la sua parte piu viva.
const CALORE_DEL_DITO := [Color("#ff9a3c"), Color("#fff3d6")]

## La luce da sinistra in alto sulle facce chiare dei disegni degli eventi.
const LUCE_SULLE_FACCE := Color("#fff6e6")

# ====================== luce che l'occhio non vede ======================

## Licenze: nessuna di queste luci si vede.
const ONDA_GRAVITAZIONALE := Color("#9fb7ff")
const LAMPO_GAMMA := Color("#efe4ff")
const RAGGI_X := Color("#b98cff")
## I brillamenti del disco del buco nero centrale, negli infrarossi (F-COS-285).
const BRILLAMENTO_DEL_BUCO_NERO := Color("#ff5a3c")
## Il buco nero che evapora, con la radiazione di Hawking (F-COS-533).
const EVAPORAZIONE := Color(0.86, 0.9, 1.0)
## Il gas freddo e la nube dell'innesco.
const NUBE := [Color("#2b3550"), Color("#36456a"), Color("#4a5d88"), Color("#6a7fae"), Color("#8d9bbd"),
	Color("#b9c4dd")]
## La nube di idrogeno da cui nasce una stella, dal gas in ombra a quello in luce.
const GAS_DELLA_NUBE := [Color("#4a5cae"), STRATO_DI_IDROGENO, STRATO_DI_IDROGENO, Color("#8ea3f2"), Color("#b9c6f6")]
const GAS_DEL_GRUMO := [NUBE[2], NUBE[3], NUBE[4], NUBE[5]]
## Il gas caldo degli ammassi, nei raggi X: il rosa delle immagini composte (F-COS-183, F-COS-1809), ovunque
## (R-GEN-532). L'alone sulla mappa e lo stesso rosa a veli, con meno luce perche le galassie sopra si vedano.
const GAS_DELL_AMMASSO := Color("#ff7cc4")
## Le bolle di Fermi, raggi gamma: il magenta delle immagini della NASA (F-COS-1457, R-GEN-530).
const BOLLE_DI_FERMI := Color("#d9569c")
## Il fondo cosmico, con i falsi colori delle mappe.
const FONDO_COSMICO := [Color("#1d2f8f"), Color("#3f73c9"), Color("#8fc0e8"), Color("#f4ecd2"), Color("#f2b45a"),
	Color("#e0602e"), Color("#b02a1e")]
## L'eliosfera: l'eliopausa e lo shock di terminazione.
const ELIOPAUSA := Color("#4f6cae")
const SHOCK_DI_TERMINAZIONE := Color("#7c72c0")


# ====================== particelle e materia senza colore ======================

## Il protone rosso mattone e il neutrone grigio chiaro, ovunque (R-GEN-531, Licenza: non hanno un colore, F-COS-1355).
const PROTONE := Color("#b8402a")
const PROTONE_SPENTO := Color("#22305a")
const NEUTRONE := Color("#a9b4cc")
## Gli stessi sulle facce in luce dei nuclei dell'album.
const PROTONE_IN_LUCE := Color("#c9482f")
const NEUTRONE_IN_LUCE := Color("#b7c2dc")
## La materia oscura, che non si vede (F-COS-196): un blu scuro, ovunque (R-GEN-533, Licenza).
const MATERIA_OSCURA := Color("#3a4a75")


# ====================== i pianeti, le lune, i corpi minori ======================

## Il colore di ogni pianeta, quello della sua voce nell'album, ovunque (R-GEN-520; F-COS-1538, F-COS-1539). Marte
## rosso: Licenza (R-GEN-523, F-COS-1982). Urano e Nettuno piu saturi del vero (R-GEN-527, F-COS-1978, F-COS-1979).
## Theia non esiste piu (Licenza).
const MERCURIO := Color("#8f8478")
const VENERE := Color("#efe6d2")
const TERRA := Color("#2f6fb6")
const MARTE := Color("#b5583a")
const GIOVE := Color("#d8c4a2")
const SATURNO := Color("#c9b78f")
const URANO := Color("#7ad7fe")
const NETTUNO := Color("#00bfff")
const ROCCIA_SCURA := Color("#7a6a5e")
const THEIA := ROCCIA_SCURA
const PIANETI := {"Mercurio": MERCURIO, "Venere": VENERE, "Terra": TERRA, "Marte": MARTE, "Giove": GIOVE,
	"Saturno": SATURNO, "Urano": URANO, "Nettuno": NETTUNO, "Theia": THEIA}

## La pelle dei pianeti: i colori delle facce in piena luce, a macchie, o con "fasce" dal polo all'equatore. Un colore
## che si ripete pesa di piu nelle macchie. Licenza: degli esopianeti il colore non si vede, tranne pochi casi; il
## gioco usa i pianeti del Sistema Solare che gli somigliano (F-COS-1538, F-COS-1539). Delle lune e dei pianeti nani:
## F-COS-1707, F-COS-1708, F-COS-1709, F-COS-1711, F-COS-1713, F-COS-1714, F-COS-1715, F-COS-1718 - F-COS-1722.
const PELLI := {
	"roccia": [Color("#9a8b7c"), Color("#8c7d70"), Color("#a69684"), Color("#7f7266")],
	"roccia_scura": [ROCCIA_SCURA, Color("#6c5e54"), Color("#86766a"), Color("#5f544c")],
	"roccia_grigia": [Color("#8d8d94"), Color("#7e7e86"), Color("#9a9aa0")],
	"mini_nettuno": [Color("#bcd6e8"), Color("#c9dfee"), Color("#b0cde2")],
	"nettuniano": [Color("#9ccfdc"), Color("#8fc6d6"), Color("#a8d6e2")],
	"gigante": [Color("#a89a86"), GIOVE, Color("#b5825c"), Color("#eadbc0"), Color("#c08f66"),
		Color("#f0e4cc"), Color("#c99a70")],
	"saturniano": [SATURNO, Color("#dccb9f"), Color("#cbb382"), Color("#e6d7ae"), Color("#d4c08f")],
	# I Giove caldi riflettono poco: di solito sono scuri (F-COS-1540).
	"giove_caldo": [Color("#3d3634"), Color("#4c403a"), Color("#342d2c"), Color("#584840"), Color("#433834")],
	"oceano": [Color("#235f9c"), Color("#2b6dac"), Color("#1d548c"), Color("#4a8fd0")],
	"errante": [Color("#46505f"), Color("#3e4756"), Color("#4e5868")],
	# Della Terra: il mare, il mare chiaro, i boschi, i deserti, il ghiaccio.
	"terra": [TERRA, Color("#4680d8"), Color("#4f9a62"), Color("#b99a58"), Color("#eef3ff")],
	"mercurio": [MERCURIO, Color("#7d7268"), Color("#9c9186"), Color("#857a70")],
	"venere": [VENERE, Color("#e2cfa6"), Color("#e8dcc0"), Color("#d9b77e"), Color("#e6d2aa"), Color("#efe2c6")],
	"marte": [MARTE, Color("#a04a30"), Color("#c4734a"), Color("#8a4a34"), Color("#c99a6a"), MARTE],
	"urano": [URANO, Color("#75cff5"), Color("#96ddfe")],
	"nettuno": [NETTUNO, Color("#00b7f4"), Color("#5fc8ff")],
	"luna": [Color("#9a9a96"), Color("#8c8c88"), Color("#a6a6a2"), Color("#6f6f6c"), Color("#9a9a96")],
	"cerere": [Color("#5e5c5a"), Color("#56534f"), Color("#666462")],
	"plutone": [Color("#c9a789"), Color("#a97b5b"), Color("#8a5a40"), Color("#bf9a7c")],
	"haumea": [Color("#d8d8dc"), Color("#cfd0d6"), Color("#e2e2e6")],
	"makemake": [Color("#b88a6a"), Color("#a87a5c"), Color("#c49a7a")],
	"eris": [Color("#e6e6e8"), Color("#dcdce0"), Color("#efeff1")],
	"ganimede": [Color("#7f7468"), Color("#8a7f74"), Color("#b4a898"), Color("#c2b8aa"), Color("#b4a898")],
	"titano": [Color("#d9a050"), Color("#cf9446"), Color("#e0aa5c")],
	"encelado": [Color("#f2f4f6"), Color("#e8ecf0"), Color("#f6f8fa")],
	"europa": [Color("#e6dccc"), Color("#dcd0be"), Color("#e9e0d2"), Color("#b07a56"), Color("#e6dccc")],
	"io": [Color("#e8d060"), Color("#e8d060"), Color("#d8a040"), Color("#c06030"), Color("#f0ecd0"), Color("#3a3028")],
	"tritone": [Color("#e0cfc8"), Color("#d4c0b8"), Color("#c9b0a6"), Color("#e8dcd6")],
}
## Le macchie che si riconoscono: la calotta del polo nord di Marte, il sale chiaro di Cerere, il cuore chiaro di
## Plutone (F-COS-1703, F-COS-1708, F-COS-1709), la Grande Macchia Rossa di Giove (F-COS-879).
const PELLI_DELLE_ZONE := {
	"ghiaccio_bianco": [Color("#f0f0ee"), Color("#e6e8ea")],
	"sale": [Color("#e8e8e6")],
	"macchia_rossa": [Color("#b5502f"), Color("#c4633c")],
	"cuore": [Color("#ece2d4"), Color("#e4d8c8")],
}
## I granelli dei getti di Encelado: ghiaccio, appena azzurro.
const GETTI_DI_ENCELADO := Color("#dfeaf4")
## Il lato di giorno di un Giove caldo, che brilla del suo calore mescolato alla roccia scura (R-GEN-529, Licenza: il
## colore di un corpo nero a 2900 K; F-COS-1541).
const CALORE_DEL_GIOVE_CALDO := Color("#ffb264")
## La lava che brilla sul lato della stella (F-COS-1543, R-GEN-523).
const LAVA := Color("#ff7a2e")
## Gli anelli dei quattro giganti (F-COS-1724 - F-COS-1727), schiariti quelli scuri.
const ANELLI := {"Saturno": Color("#dcccb0"), "Urano": Color("#9a9fa8"), "Nettuno": Color("#a88c88"),
	"Giove": Color("#b08068")}
## I sassi delle due fasce (F-COS-1728, F-COS-1730).
const ASTEROIDI := [Color("#8e847a"), Color("#9c9186"), Color("#7e756c"), Color("#a89a88")]
const KUIPER := [Color("#a8a29c"), Color("#c48064"), Color("#b4907a"), Color("#bc8a6e")]
## Le comete (F-COS-1731): il nucleo, la chioma, le code di polvere e di ioni; le comete della nube di Oort.
const NUCLEO_DELLA_COMETA := Color("#54493f")
const CHIOMA := Color("#e4ecee")
const CODA_DI_POLVERE := Color("#f2e4c4")
const CODA_DI_IONI := Color("#80b2ff")
## Dove sfumano le due code, lontano dalla chioma: nelle Comete e nello Sciame di meteore.
const FONDO_DELLA_CODA_DI_POLVERE := Color("#8a5f3c")
const FONDO_DELLA_CODA_DI_IONI := Color("#3a4aa0")
const COMETE_DI_OORT := Color("#cfe0f0")
## La coda appena calda delle scie dello sciame di meteore (la testa e bianca).
const CODA_DELLA_SCIA := Color("#ffd9a8")
## I solidi piu antichi (F-COS-1736): la crosta, la matrice, le inclusioni bianche o rosa, le condrule.
const CROSTA_DEL_METEORITE := Color("#4c4a4e")
const MATRICE := Color("#5c5e66")
const INCLUSIONI := [Color("#f4f0ec"), Color("#efdcd8"), Color("#f6f2ee")]
const CONDRULE := [Color("#9c9890"), Color("#a8a49a"), Color("#8e8a84")]


# ====================== dischi, galassie, ragnatela ======================

## La polvere dei dischi giovani e di detriti (F-COS-1534, F-COS-1536): nell'album, e nella discesa gli anelli dal
## fuori, il cuore, l'imbuto verso il Sole.
const POLVERE_DEL_DISCO := Color("#dfe6f2")
const CUORE_DEL_DISCO := Color("#ffd98a")
## La polvere delle galassie e delle nubi molecolari nello sfondo (F-COS-1362).
const POLVERE_NELLO_SFONDO := Color("#05070d")
## Le stelle delle galassie (F-COS-1362, F-COS-1224, F-COS-1454), il bianco caldo della Galassia (F-COS-1368), le nubi
## di idrogeno ionizzato (F-COS-1377) e le galassie lontane spostate al rosso (F-COS-1367). Licenza (R-GEN-523): a
## occhio i colori sono appena un accenno (F-COS-1989).
const STELLE_VECCHIE := Color("#ffd58a")
const STELLE_ARANCIO := Color("#ffb36b")
const STELLE_DELLA_NANA_IN_ARRIVO := Color("#ffe6b4")
const BIANCO_DELLA_GALASSIA := Color("#ffe6c8")
const STELLE_GIOVANI := Color("#aacdff")
const STELLE_CALDISSIME := Color("#98b4ff")
const NUBI_ROSA := Color("#ff8fb0")
const TARANTOLA := Color("#ff6f7d")
const GALASSIE_LONTANE := Color("#ff9f8a")
## Le galassie dei filamenti e degli ammassi: nell'album, nell'evento, sulla mappa della ragnatela.
const NODO_DEI_FILI := Color("#fff0d2")
const GALASSIE_DELL_AMMASSO := Color("#ffe2a8")
const GALASSIE_DELLA_MAPPA := [Color("#ffe6c0"), Color("#bfe8ff"), Color("#ffd08a")]
const NUCLEO_DELLA_GALASSIA := Color("#fff6e0")
## Il gas diffuso tra le galassie (Licenza), nell'album e nella discesa.
const GAS_DEI_FILI := Color("#5fd0c4")
## Il gas che esplode e i lampi (Licenza): la luce di un lampo, il gas appena caldo, quello che si raffredda, la cenere
## fuori dalla Ia.
const LUCE_DI_UN_LAMPO := Color("#ffe9b8")
const LUCE_DEL_GAS_CALDO := Color("#fff6dc")
const GAS_CHE_SI_RAFFREDDA := Color(0.6, 0.5, 0.55)
const CENERE_DELLA_NOVA := Color("#7d8198")
## Il prologo (Licenza): lo spazio che si gonfia, prima caldo e poi disteso, e le prime luci lontane.
const SPAZIO_CALDO := [Color("#fff0c4"), Color("#b795f0")]
const SPAZIO_DISTESO := [Color("#4a3aa8"), Color("#a9b8ff")]
const PRIME_LUCI := Color(0.87, 0.9, 1.0, 0.55)
## La galassia prima che la kilonova la arricchisca (Licenza).
const GALASSIA_AL_BUIO := Color(0.34, 0.38, 0.62, 0.6)
## Il gas delle scene dell'albero (Licenza): i gusci che le stelle soffiano via, la polvere del disco, i filamenti della
## ragnatela e i loro nodi. Il resto prende i colori degli strati della stella: la materia e la stessa.
const LUCE_CALDA := Color("#fff0c4")
const GUSCIO_ROSA := CATTURA_LENTA
const GUSCIO_VIOLA := Color("#7a4fa8")
const VIOLA_DELLA_KILONOVA := CATTURA_RAPIDA
const POLVERE_BRUNA := Color("#c9804a")
const POLVERE_VIOLA := Color("#8f6a86")
const FILI_NELL_ALBERO: Array[Color] = [Color("#7a5fd0"), Color("#4fb3b0"), Color("#e0709a")]
const NODI_NELL_ALBERO: Array[Color] = [Color("#bff0e4"), Color("#b795f0")]
