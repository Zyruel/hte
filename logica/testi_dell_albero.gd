class_name TestiDellAlbero
extends RefCounted
## I testi delle schede dei nodi dell'albero degli elementi: il perche (la prima riga), l'effetto, e che cosa da un elemento
## alla stella dopo (R-COS-1443; testi asciutti). Dati, scelta del testo e, in fondo, i testi degli effetti con i numeri,
## calcolati dalle funzioni di albero.gd. La vista li fa passare da Nomi.nel_testo, che mette i nomi del Cosmo al posto
## dei nomi umani.
##
## La regola di scrittura dei testi del gioco (docs/interfaccia/01-comune.md): che cosa ottiene il giocatore, quando e dove, e
## che cosa gli serve, una frase per sezione, senza formule, senza isotopi e senza parole di lavoro. Il perche e una frase di
## fisica semplice: il guadagno lo dicono l'effetto e "Nella stella dopo". I potenziamenti che ripeterebbero l'effetto
## (quelli degli eventi e altri 18) non hanno un perche, e non
## ce l'hanno nemmeno 12 elementi la cui riga dell'effetto dice gia da dove arrivano.
##
## Il perche e la colonna "Perche" della tabella "I nodi" di docs/cosmo/01-design-albero-degli-elementi.md, un testo per
## nodo: quando cambia nella tabella, cambia qui. Un nodo senza perche nella tabella ha la cella vuota, e qui
## non c'e.

const PERCHE := {
	"idrogeno": "È il primo combustibile delle stelle.",
	"innesco": "I tocchi comprimono l'idrogeno della nube.",
	"tocco_gas": "Il gas che cade sulla stella è idrogeno.",
	"grumo_di_gas_in_caduta": "Un grumo del disco cade sulla stella giovane.",
	"nube_troppo_piccola": "Solo un gas con dei metalli si spezza in nubi così piccole da non accendersi.",
	"stelle_di_popolazione_iii": "Le prime stelle erano grandi, senza metalli, e vivevano pochi milioni di anni.",
	"elio": "La fusione dell'idrogeno fa elio.",
	"tocco_calore": "Il nucleo di elio si scalda contraendosi.",
	"tocco_innesco": "Le fusioni accelerano molto con la temperatura.",
	"tocco_termostato": "La stella scaldata si espande e si raffredda.",
	"tocco_mano": "Ogni swipe riempie di più.",
	"berillio_8": "Due nuclei di elio si uniscono per un attimo.",
	"carbonio": "Il carbonio, con l'ossigeno, raffredda il gas delle prime supernove.",
	"ossigeno": "L'ossigeno, con il carbonio, raffredda il gas delle prime supernove.",
	"cno": "Nel ciclo CNO il carbonio lascia azoto.",
	"rotazione": "La rotazione rimescola la stella e fa nuovo azoto.",
	"raggio_cosmico": "Le supernove accelerano i raggi cosmici, che spezzano carbonio e ossigeno.",
	"litio": "Nasce nei primi tre minuti dell'universo, con l'elio.",
	"berillio": "È un frammento di carbonio e ossigeno spezzati dai raggi cosmici.",
	"boro": "È un frammento di carbonio e ossigeno spezzati dai raggi cosmici.",
	"venti": "La luce delle stelle calde spinge i venti, soprattutto grazie al ferro.",
	"raffreddamento_del_gas": "Carbonio e ossigeno raffreddano il gas, e nascono stelle piccole.",
	"neon": "La fusione del carbonio fa neon, che esce con la seconda delle prime stelle.",
	"arricchimento": "La supernova lascia metalli nella nube da cui nasce la stella dopo.",
	"riga_del_neon": "I neutroni del neon fanno metalli più pesanti del ferro.",
	"rame": "Nasce dal nichel che cattura un neutrone e decade.",
	"gallio": "Nasce dallo zinco che cattura un neutrone.",
	"germanio": "Nasce dal gallio che cattura un neutrone.",
	"arsenico": "Nasce dal germanio che cattura un neutrone.",
	"rubidio": "Nasce dal cripto che decade.",
	"magnesio": "Il magnesio sta nella polvere e dà elettroni alle stelle fredde.",
	"silicio": "Il silicio sta nella polvere e dà elettroni alle stelle fredde.",
	"zolfo": "Il silicio cattura un nucleo di elio e diventa zolfo.",
	"argon": "Lo zolfo cattura un nucleo di elio e diventa argon.",
	"calcio": "L'argon cattura un nucleo di elio e diventa calcio.",
	"polvere": "La polvere è fatta di silicati e di carbonio.",
	"ferro": "Il ferro spinge i venti delle stelle calde, sta nella polvere e dà elettroni alle stelle fredde.",
	"tocco_trattenuto": "Il ferro rende opaco il gas e trattiene il calore.",
	"supernova_da_collasso": "Il nucleo di ferro non fonde più e collassa.",
	"stella_di_massa_intermedia": "Con il gas raffreddato nascono stelle sotto circa 8 masse solari.",
	"fluoro": "Nasce dall'azoto che cattura elio nelle stelle giganti.",
	"nana_bianca_di_carbonio_e_ossigeno": "È ciò che resta di una stella di massa intermedia.",
	"brillamento_di_nana_rossa": "Le nane rosse hanno esplosioni magnetiche sulla superficie.",
	"cattura_lenta_di_neutroni": "I neutroni della stella si attaccano ai nuclei di ferro.",
	"stronzio": "Qui i neutroni si accumulano per la prima volta.",
	"ittrio": "Nasce dallo stronzio che cattura un neutrone.",
	"zirconio": "Nasce dall'ittrio che cattura un neutrone.",
	"niobio": "Nasce dallo zirconio che decade.",
	"molibdeno": "Nasce dal niobio che decade.",
	"tecnezio": "Nasce dal molibdeno che cattura un neutrone.",
	"rutenio": "Nasce dal tecnezio che cattura un neutrone.",
	"palladio": "Nasce dal rodio che cattura un neutrone.",
	"cadmio": "Nasce dall'argento che cattura un neutrone.",
	"stagno": "Nasce dall'indio che cattura un neutrone.",
	"bario": "Qui i neutroni si accumulano per la seconda volta.",
	"lantanio": "Ha 82 neutroni come il bario, e viene subito dopo.",
	"cerio": "Nasce dal lantanio che cattura un neutrone.",
	"praseodimio": "Nasce dal cerio che cattura un neutrone.",
	"neodimio": "Nasce dal praseodimio che cattura un neutrone.",
	"itterbio": "Sta tra il secondo e il terzo accumulo di neutroni.",
	"afnio": "Nasce dal lutezio che cattura un neutrone.",
	"tantalio": "Nasce dall'afnio che cattura un neutrone.",
	"tungsteno": "Nasce dal tantalio che cattura un neutrone.",
	"mercurio": "Nasce dall'oro che cattura un neutrone.",
	"tallio": "Nasce dal mercurio che cattura un neutrone.",
	"piombo": "Qui i neutroni si accumulano per la terza volta.",
	"bismuto": "È l'ultimo elemento della cattura lenta di neutroni.",
	"nichel": "La combustione esplosiva del silicio fa nichel.",
	"cobalto": "Nasce nell'esplosione, vicino al nichel, e poi decade.",
	"manganese": "Nasce dal cobalto che decade, passando per il ferro.",
	"cromo": "Nasce dal manganese che decade.",
	"zinco": "Circa metà nasce dalla cattura lenta di neutroni, il resto nell'esplosione.",
	"titanio": "La maggior parte nasce nell'esplosione dal cromo che decade.",
	"scandio": "Nasce nell'esplosione insieme al titanio.",
	"vanadio": "Nasce nell'esplosione insieme al titanio.",
	"potassio": "Nasce nella combustione esplosiva dell'ossigeno.",
	"stella_di_neutroni": "È il nucleo collassato di una stella massiccia.",
	"stella_molto_massiccia": "Sopra circa 20-25 masse solari il nucleo collassa in un buco nero.",
	"buco_nero_stellare": "È ciò che resta di una stella molto massiccia.",
	"capitolo_3_coppie_ed_esplosioni": "Servono i tre resti per fare coppie di stelle.",
	"posto_compagno": "Un resto accanto alla stella prende il suo gas.",
	"nova": "Il gas sulla nana bianca esplode.",
	"binaria_a_raggi_x": "Una stella di neutroni cattura il gas della compagna.",
	"supernova_magnetorotazionale": "Una stella che ruota veloce esplode con un campo magnetico enorme.",
	"banco_delle_ricette": "Due resti insieme fanno qualcosa di nuovo.",
	"supernova_di_tipo_ia": "Due nane bianche che si fondono fanno ferro e nichel: è una delle vie possibili.",
	"kilonova": "Due stelle di neutroni si scontrano.",
	"lampo_gamma_e_onda_gravitazionale": "Lo scontro di due stelle di neutroni manda onde gravitazionali e un lampo di raggi gamma.",
	"cattura_rapida_di_neutroni": "I neutroni della kilonova fanno gli elementi pesanti.",
	"bromo": "Nella kilonova nasce dal selenio che decade.",
	"cripto": "Nella kilonova nasce dal bromo che decade.",
	"tellurio": "Nella kilonova nasce dall'antimonio che decade.",
	"iodio": "Nella kilonova nasce dal tellurio che decade.",
	"xeno": "Nella kilonova nasce dallo iodio che decade.",
	"cesio": "Nella kilonova nasce dallo xeno che decade.",
	"europio": "Nella kilonova nasce dal samario che decade.",
	"gadolinio": "Nella kilonova nasce dall'europio che decade.",
	"terbio": "Nella kilonova nasce dal gadolinio che decade.",
	"disprosio": "Nella kilonova nasce dal terbio che decade.",
	"olmio": "Nella kilonova nasce dal disprosio che decade.",
	"erbio": "Nella kilonova nasce dall'olmio che decade.",
	"tulio": "Nella kilonova nasce dall'erbio che decade.",
	"osmio": "Nella kilonova nasce dal renio che decade.",
	"iridio": "Nella kilonova nasce dall'osmio che decade.",
	"platino": "Nella kilonova nasce dall'iridio che decade.",
	"oro": "Nella kilonova nasce dal platino che decade.",
	"torio": "Oltre il bismuto arriva solo la cattura rapida di neutroni.",
	"uranio": "Ha ancora più neutroni del torio.",
	"plutonio": "È il più pesante trovato in natura.",
	"capitolo_4_generazioni_e_galassia": "Le generazioni di stelle arricchiscono la galassia.",
	"censimento_galattico": "Ogni stella che muore nutre una parte della galassia.",
	"buco_nero_supermassiccio_centrale": "Cresce soprattutto mangiando gas, e unisce i buchi neri che gli cadono dentro.",
	"galassia_nana_in_arrivo": "Una galassia satellite cade sulla nostra.",
	"fusione_con_una_galassia_nana": "Una galassia nana si fonde con la nostra, come circa 10 miliardi di anni fa.",
	"disco_protoplanetario": "È un disco di gas e polvere attorno a una stella giovane.",
	"linea_della_neve": "Oltre la linea gela il ghiaccio.",
	"accrescimento_di_ciottoli": "I ciottoli cadono sui nuclei.",
	"ambiente_tranquillo": "Il gas del disco dura di più.",
	"collisione_nel_disco_di_detriti": "Finito il gas, i corpi rimasti si scontrano e fanno polvere nuova.",
	"run_del_sole": "Il Sistema Solare nasce da una nube con tracce di uranio e torio.",
	"sciame_di_meteore": "Le comete lasciano scie di polvere.",
	"promezio": "Nasce dall'uranio che si spezza da solo.",
	"radio": "Nasce dal torio che decade.",
	"radon": "Nasce dal radio che decade.",
	"polonio": "Nasce dal radon che decade.",
	"protoattinio": "Nasce dall'uranio che decade.",
	"attinio": "Nasce dal protoattinio che decade.",
	"francio": "Nasce da una piccola parte dell'attinio che decade.",
	"astato": "Nasce da una piccolissima parte del francio che decade.",
	"capitolo_7_oltre_la_galassia": "Le galassie stanno sui filamenti della ragnatela cosmica.",
	"scontro_tra_ammassi": "Due ammassi di galassie si scontrano.",
	"galassia_ellittica": "Due galassie a disco si fondono: è una delle vie per fare un'ellittica.",
	"finale_espansione_continua": "Dopo Laniakea, il futuro dell'universo.",
}


## I riquadri del riepilogo delle quattro run delle prime stelle (prompt 93): il titolo, il testo e il bottone che prende
## il tronco pronto (R-COS-1677, prompt 109), uno per run. Vengono dalla tabella "I testi dei riquadri delle run delle prime
## stelle" di docs/cosmo/01-design-albero-degli-elementi.md: quando cambiano li, cambiano qui. La vista li fa passare da
## Nomi.nel_testo.
const RIQUADRI_DELLE_PRIME_STELLE := [
	{"titolo": "Supernova debole",
		"testo": "La stella ha vissuto pochi milioni di anni. Secondo i modelli molte delle prime stelle finivano così: l'esplosione è debole, e quasi tutta la stella ricade nel buco nero al centro. Esce solo una piccola parte, soprattutto carbonio e ossigeno, con pochissimo ferro. Nell'albero è pronto l'ossigeno: prendilo, e vedrai che cosa apre.",
		"frasi": ["L'esplosione è debole: esce solo una piccola parte, soprattutto carbonio e ossigeno.",
			"Nell'albero è pronto l'ossigeno: prendilo, e vedrai che cosa apre."],
		"bottone": "Prendi l'ossigeno"},
	{"titolo": "Supernova debole",
		"testo": "Quanta energia ha l'esplosione cambia da stella a stella: questa porta fuori anche lo strato più sotto, dove il carbonio è diventato neon e magnesio. In una delle stelle più antiche che si conoscano si vedono carbonio e magnesio, ma quasi niente ferro: forse è nata dal gas di una sola supernova debole. Nell'albero sono pronti il neon e il magnesio: prendili, e vedrai che cosa aprono.",
		"frasi": ["Questa volta esce anche lo strato più sotto, dove il carbonio è diventato neon e magnesio.",
			"Nell'albero sono pronti il neon e il magnesio: prendili, e vedrai che cosa aprono."],
		"bottone": "Prendi il neon e il magnesio"},
	{"titolo": "Supernova debole",
		"testo": "Esce anche lo strato dove l'ossigeno è diventato silicio. Il cuore della stella, il ferro, ricade ancora tutto nel buco nero. Nell'albero è pronto il silicio: prendilo, e vedrai che cosa apre.",
		"frasi": ["Esce anche lo strato dove l'ossigeno è diventato silicio; il ferro del cuore non esce ancora.",
			"Nell'albero è pronto il silicio: prendilo, e vedrai che cosa apre."],
		"bottone": "Prendi il silicio"},
	{"titolo": "La prima supernova",
		"testo": "Questa volta l'esplosione ce la fa: il nucleo di ferro collassa in un secondo, e la stella esplode tutta, ferro compreso. Nell'albero sono pronti il ferro e la supernova da collasso: prendili, e vedrai che cosa aprono. Dalla prossima run la stella nasce dal gas arricchito dalle prime stelle, che si raffredda meglio e fa stelle più piccole: è la stella massiccia.",
		"frasi": ["Questa volta il nucleo di ferro collassa in un secondo, e l'esplosione ce la fa.",
			"Nell'albero sono pronti il ferro e la supernova da collasso: prendili, e vedrai che cosa aprono."],
		"bottone": "Prendi il ferro e la supernova"},
]


## I nodi del tronco da prendere con l'articolo, per le righe che dicono che cosa prendere (R-COS-1677).
const CON_L_ARTICOLO := {"ossigeno": "l'ossigeno", "neon": "il neon", "magnesio": "il magnesio", "silicio": "il silicio",
	"ferro": "il ferro", "supernova_da_collasso": "la supernova da collasso"}


## Il ruolo vero degli elementi del tronco e di quelli aperti dall'inizio (R-COS-1712): il riquadro del reset lo dice, e la
## scheda del nodo lo dice come perche per il carbonio, l'ossigeno, il magnesio, il silicio e il ferro (lo stesso testo, una
## prova lo controlla) e sotto "Nella stella dopo" per idrogeno, elio, litio e neon, che non hanno un effetto in numeri.
## Per elemento.
const RUOLI_DEL_TRONCO := {
	"idrogeno": "L'idrogeno non è un metallo: non conta per la stella dopo.",
	"elio": "L'elio non è un metallo: non conta per la stella dopo.",
	"litio": "Il litio si distrugge nella stella giovane: quel che resta dice quanto si rimescola.",
	"carbonio": "Il carbonio, con l'ossigeno, raffredda il gas delle prime supernove.",
	"ossigeno": "L'ossigeno, con il carbonio, raffredda il gas delle prime supernove.",
	"neon": "Il neon non raffredda il gas.",
	"magnesio": "Il magnesio sta nella polvere e dà elettroni alle stelle fredde.",
	"silicio": "Il silicio sta nella polvere e dà elettroni alle stelle fredde.",
	"ferro": "Il ferro spinge i venti delle stelle calde, sta nella polvere e dà elettroni alle stelle fredde.",
}


## Il ruolo di un elemento del tronco, per il riquadro del reset; vuoto per un nodo che non ne ha uno.
static func ruolo(id: String) -> String:
	return RUOLI_DEL_TRONCO.get(id, "")


## Che cosa dice la scheda di un elemento sulla stella dopo (R-COS-1658, R-COS-1678), in una frase: il guadagno e la sua
## condizione, con il numero di prima e quello di dopo se c'e la partita "p" (R-COS-1850); senza (le prove del testo) il
## guadagno in parole. Idrogeno, elio, litio e neon non hanno un guadagno: dicono il loro ruolo. Vuoto per un nodo che non e
## un elemento.
static func nella_stella_dopo(id: String, p: Partita = null) -> String:
	if Albero.nodo_dell_albero(id).get("tipo", "") != "Elemento":
		return ""
	var elemento := "azoto" if id == "cno" else id
	if p != null:
		var numeri := EffettiDegliElementi.prima_e_dopo(p, elemento)
		if numeri != "":
			return numeri
	var frase := EffettiDegliElementi.frase(elemento, null if p == null else p.albero)
	if frase != "":
		return frase
	return ruolo(elemento)


## Il perche di un nodo, con i nomi umani; vuoto se il nodo non ne ha uno.
static func perche(id: String) -> String:
	return PERCHE.get(id, "")


## Gli effetti dei nodi nuovi dell'albero degli elementi, che la scheda dice sotto il perche (prompt 92). I 42 nodi di oggi
## hanno il loro effetto in effetto_del_nodo, piu sotto. Un nodo Elemento che non e qui dice dove arriva, con il testo breve
## della Tavola (effetto, sotto). Un evento o una voce scritti "[voce:nome umano]" prendono il nome a schermo
## (Nomi.effetto_del_nodo); i nomi dei generatori e degli elementi li cambia Nomi.nel_testo.
const EFFETTI := {
	# Gli elementi del tronco: ognuno accende il generatore che lo fa (R-COS-1446).
	"idrogeno": "Accende l'accrescimento: la stella raccoglie l'idrogeno della nube.",
	"elio": "Accende la fusione dell'idrogeno.",
	"carbonio": "Accende la fusione dell'elio.",
	"ossigeno": "La fusione dell'elio fa anche ossigeno.",
	"neon": "Accende la fusione del carbonio.",
	"magnesio": "Accende la fusione del neon.",
	"silicio": "Accende la fusione dell'ossigeno.",
	"ferro": "Accende la fusione del silicio.",
	# Gli eventi: toccandoli si prende il loro regalo.
	"grumo_di_gas_in_caduta": "Toccalo quando passa: ti dà idrogeno.",
	"berillio_8": "Toccalo quando passa: ti dà la sua voce nell'album.",
	"raggio_cosmico": "Toccalo quando passa: ti dà la sua voce e frammenti di litio, berillio e boro.",
	"brillamento_di_nana_rossa": "Toccalo quando passa: ti dà la sua voce e una [voce:Nana rossa].",
	"lampo_gamma_e_onda_gravitazionale": "Dopo una kilonova, toccalo: ti dà la sua voce e altri elementi.",
	"galassia_nana_in_arrivo": "Toccala quando passa: ti dà la sua voce e una [voce:Galassia nana satellite].",
	"collisione_nel_disco_di_detriti": "Toccala quando passa: ti dà la sua voce e polvere per il disco.",
	"sciame_di_meteore": "Toccalo quando passa: ti dà la sua voce, e la prima volta anche [voce:Comete].",
	"scontro_tra_ammassi": "Toccalo quando passa: ti dà la sua voce, e al reset il tuo ammasso cresce.",
	"raffreddamento_del_gas": "Nell'albero arrivano la stella di massa intermedia e la nube troppo piccola.",
	"stelle_di_popolazione_iii": "Quattro run di stelle senza metalli: ognuna apre altri elementi, e la quarta esplode.",
	"nube_troppo_piccola": "Puoi scegliere la nube troppo piccola, che lascia una nana bruna.",
	"stella_di_massa_intermedia": "Puoi scegliere la stella di massa intermedia: run lenta, con la cattura lenta di neutroni dopo l'avviso.",
	"stella_molto_massiccia": "Puoi scegliere la stella molto massiccia: produce il doppio e si ferma all'avviso.",
	"riga_del_neon": "Apre la riga del neon nella Tavola: accesa, al reset della stella massiccia porta rame, zinco, gallio, germanio, arsenico, rubidio e stronzio, se aperti.",
	"supernova_da_collasso": "Dalla run dopo la stella è massiccia, butta fuori il ferro e si aprono i rami dell'esplosione.",
	"nana_bianca_di_carbonio_e_ossigeno": "La stella di massa intermedia lascia una nana bianca nell'album.",
	"stella_di_neutroni": "La stella massiccia lascia una stella di neutroni nell'album.",
	"buco_nero_stellare": "La stella molto massiccia lascia un buco nero nell'album.",
	"cattura_lenta_di_neutroni": "Dopo l'avviso la stella di massa intermedia fa elementi pesanti.",
	"posto_compagno": "Accanto alla stella puoi mettere un resto, che le prende un decimo dell'idrogeno.",
	"nova": "Con una nana bianca al posto \"compagno\" escono novae che si ripetono.",
	"binaria_a_raggi_x": "Una stella di neutroni accanto alla stella molto massiccia fa la binaria a raggi X.",
	"supernova_magnetorotazionale": "Con la Rotazione, la stella massiccia può finire per caso in questa supernova, che lascia una magnetar.",
	"banco_delle_ricette": "Due resti insieme fanno una ricetta per run, se hai il suo nodo.",
	"supernova_di_tipo_ia": "Al banco due nane bianche fanno una supernova di tipo Ia.",
	"kilonova": "Al banco due stelle di neutroni fanno una kilonova.",
	"buco_nero_supermassiccio_centrale": "Al banco tanti buchi neri stellari fanno il buco nero centrale.",
	"fusione_con_una_galassia_nana": "Al banco le piccole galassie si fondono con la nostra: la stella produce di più, per sempre.",
	"galassia_ellittica": "Al banco due galassie a disco del nodo di casa fanno una galassia ellittica.",
	"cattura_rapida_di_neutroni": "La kilonova dà anche gli elementi pesanti che hai aperto.",
	"censimento_galattico": "Dà le voci delle parti dell'album Galassia.",
	"disco_protoplanetario": "Dopo l'accensione resta un disco che fa crescere i pianeti.",
	"capitolo_3_coppie_ed_esplosioni": "Apre il capitolo 3, Coppie ed esplosioni.",
	"capitolo_4_generazioni_e_galassia": "Apre il capitolo 4, Generazioni e galassia.",
	"polvere": "Apre il capitolo 5, Sistemi planetari.",
	"run_del_sole": "Apre il capitolo 6: la prossima run è quella del Sole.",
	"capitolo_7_oltre_la_galassia": "Apre il capitolo 7, Oltre la galassia.",
	"finale_espansione_continua": "Apre il finale, quando Laniakea è arrivata.",
}


## L'effetto di un nodo nuovo, con i nomi umani; vuoto se non c'e. Un nodo Elemento senza un testo suo dice dove arriva:
## la riga breve della Tavola, che ha gli stessi casi della riga lunga della scheda dell'elemento (tavola.gd).
static func effetto(id: String) -> String:
	if EFFETTI.has(id):
		return EFFETTI[id]
	if Albero.nodo_dell_albero(id).get("tipo", "") == "Elemento":
		return Tavola.come_si_ottiene(id, true)
	return ""


# --- gli effetti dei 42 nodi di oggi, con i loro numeri ---

## Il testo dell'effetto di un nodo al livello dato, come lo legge il giocatore prima dei nomi a schermo
## (Nomi.effetto_del_nodo). In un nodo con piu livelli ogni numero e scritto "{chiave}" e diventa il valore di adesso e,
## subito dopo, il valore al livello dopo, segnato per la vista che lo scrive tra parentesi e in celeste (R-COS-1667;
## scelta di design "Solo i numeri"): "produce ×3,38 (×5,06)". Al livello massimo resta il solo valore di adesso.
## String.format sostituisce ogni "{chiave}" del testo con il valore della chiave nel dizionario; i segni "{1}" dei
## nomi degli elementi non sono chiavi del dizionario, e restano per Nomi.
## "base" e l'albero della partita: i numeri si calcolano con gli elementi gia comprati, che li cambiano (lo zolfo
## l'innesco, il fluoro il gas dei tocchi, il fosforo i venti). Senza, si calcolano sul solo nodo.
static func effetto_del_nodo(id: String, livello_: int = 0, base: Albero = null) -> String:
	var valori := {
		"tocchi_al_secondo": _cifra(RegoleCapitolo1.TAP_AL_SECONDO),
		"secondi_di_gonfiore": _cifra(Tocco.ATTESA_DEL_ROSSO),
	}
	var adesso := numeri_dell_effetto(id, livello_, base)
	var dopo := numeri_dell_effetto(id, livello_ + 1, base) if livello_ < Albero.livello_massimo(id) else {}
	for chiave in adesso:
		valori[chiave] = adesso[chiave] + (" " + Nomi.livello_dopo(dopo[chiave]) if dopo.has(chiave) else "")
	return String(Albero.dati_del_nodo(id)["effetto"]).format(valori)


## I numeri dell'effetto di un nodo con piu livelli a un livello, per chiave, scritti come li legge il giocatore. Li
## calcolano le stesse funzioni che usa la partita, su un albero con il solo nodo a quel livello: cosi il testo non
## ripete i conti e non resta indietro quando cambiano. Al livello 0 il valore e quello senza il nodo (per esempio ×1).
## Un nodo a un livello solo non ha numeri: il suo testo dice che cosa apre.
## Con "base", l'albero della partita, il conto parte da una copia di lui con il solo nodo cambiato al livello dato: cosi
## gli elementi comprati, che cambiano questi numeri, ci sono. Senza, l'albero e vuoto.
static func numeri_dell_effetto(id: String, l: int, base: Albero = null) -> Dictionary:
	var a := Albero.new()
	if base != null:
		a = Albero.da_dizionario(base.a_dizionario())
		a.effetti_accesi = base.effetti_accesi
	a.livelli[id] = l
	var n := Albero.dati_del_nodo(id)
	if n.has("evento"):
		match String(n["scala"]):
			"frequenza":
				if id == "grumo_ricompensa":
					return {"ora": NumeroGrande.fattore(a.fattore_grumo())}
				return {"ora": NumeroGrande.fattore(a.fattore_frequenza(String(n["evento"])))}
			"fortuna":
				return {"ora": "%d%%" % roundi(a.probabilita_del_raggio() * 100.0)}
	var disco := a.effetti_del_disco()
	match id:
		"rotazione":
			return {"ora": str(l)}
		"cno":
			return {"ora": NumeroGrande.fattore(a.fattore_cno())}
		"arricchimento":
			var somma := 0
			for x in a.livelli_di_partenza():
				somma += int(x)
			return {"ora": str(somma)}
		"innesco":
			var per_tap := a.idrogeno_per_tap(RegoleCapitolo1.IDROGENO_PER_TAP)
			return {"ora": NumeroGrande.fattore(per_tap / RegoleCapitolo1.IDROGENO_PER_TAP),
				"secondi": _cifra(RegoleCapitolo1.SOGLIA_DI_INNESCO * EffettiDegliElementi.fattore_dell_innesco(a)
					/ (RegoleCapitolo1.TAP_AL_SECONDO * per_tap))}
		"venti":
			# Un minuto di venti con metallicita totale 0 e senza il tetto, che qui non conta: il numero del nodo da solo,
			# senza il fattore di Esplosioni ricche, che vale in un tratto di metallicita.
			return {"ora": _cifra(a.venti(1.0, 0.0, INF) / a.fattore_della_resa_dei_nodi(0.0))}
		"tocco_gas":
			return {"ora": _cifra(Tocco.SECONDI_DI_GAS[l - 1] * EffettiDegliElementi.fattore_del_gas(a)) if l > 0 else "0"}
		"tocco_calore":
			return {"ora": "+%s%%" % _cifra(Tocco.BONUS_DEL_CALORE[l - 1] * 100.0) if l > 0 else "+0%"}
		"tocco_innesco":
			return {"ora": _cifra(Tocco.barra(a)["giallo"])}
		"tocco_termostato":
			return {"ora": _cifra(Tocco.BLOCCHI_DEL_CALORE - float(Tocco.barra(a)["cima"]))}
		"tocco_trattenuto":
			return {"ora": _cifra(Tocco.barra(a)["secondi_per_blocco"])}
		"tocco_mano":
			return {"ora": _cifra(Tocco.barra(a)["swipe"])}
		"accensione_precoce":
			return {"ora": _cifra(a.soglia_della_nova(Compagno.IDROGENO_PER_NOVA))}
		"trasferimento_di_massa":
			return {"ora": NumeroGrande.fattore(a.fattore_del_trasferimento())}
		"stelle_in_ammassi":
			return {"ora": NumeroGrande.fattore(a.fattore_delle_stelle_in_ammassi())}
		"crescita_per_accrescimento":
			return {"ora": str(a.copie_del_buco_nero_centrale(Banco.COPIE_DEL_BUCO_NERO_CENTRALE))}
		"esplosioni_ricche":
			return {"ora": NumeroGrande.fattore(pow(Albero.PASSO_DEI_NODI_DI_CAPITOLO, l))}
		"gas_riciclato":
			return {"ora": NumeroGrande.fattore(pow(Albero.PASSO_DEI_NODI_DI_CAPITOLO, l))}
		"disco_massiccio":
			return {"ora": NumeroGrande.fattore(disco.get("disco", 1.0))}
		"polvere_della_zona_fredda":
			return {"ora": NumeroGrande.fattore(disco.get("zona_fredda", 1.0))}
		"linea_della_neve":
			return {"ora": NumeroGrande.fattore(disco.get("fredda", 1.0))}
		"accrescimento_di_ciottoli":
			return {"ora": NumeroGrande.fattore(disco.get("calda", 1.0))}
		"ambiente_tranquillo":
			return {"ora": NumeroGrande.fattore(disco.get("gas", 1.0))}
		"compagna_larga":
			return {"ora": _cifra(disco.get("compagno", Disco.POLVERE_CON_COMPAGNO) * 100.0) + "%"}
		"nebulosa_massiccia":
			return {"ora": NumeroGrande.fattore(disco.get("sole", 1.0))}
		"giove_che_migra":
			return {"ora": NumeroGrande.fattore(disco.get("giove", 1.0))}
		"flusso_guidato":
			return {"ora": _cifra(Ragnatela.quota_del_filamento(a.livelli) * 100.0) + "%"}
		"pozzi_di_materia_oscura", "galassie_che_cadono":
			return {"ora": NumeroGrande.fattore(Ragnatela.cala(l))}
		"alone_in_crescita":
			return {"ora": NumeroGrande.fattore(Ragnatela.attrazione_per_i_livelli(a.livelli))}
	return {}


## Un numero come lo scrive un testo: senza decimali se e intero, con la virgola se no (1,5). snappedf arrotonda al
## centesimo, perche 0,1 x 100 da 10,000000000000002.
static func _cifra(x: float) -> String:
	var arrotondato := snappedf(x, 0.01)
	if arrotondato == floorf(arrotondato):
		return str(int(arrotondato))
	return String.num(arrotondato).replace(".", ",")
