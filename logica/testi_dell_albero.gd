class_name TestiDellAlbero
extends RefCounted
## I perche dei nodi dell'albero degli elementi: la prima riga della scheda al tocco (R-COS-1443, prompt 92). Solo dati,
## come testi_degli_album.gd: la vista li fa passare da Nomi.nel_testo, che mette i nomi del Cosmo al posto dei nomi umani.
##
## Vengono dalla colonna "Perche" della tabella "I nodi" di docs/cosmo/01-design-albero-degli-elementi.md, un testo per
## nodo, per codice (da R-COS-1455 in poi), copiati il 2026-12-01. Li riscrive il prompt 93, dai perche verificati: quando
## cambiano nella tabella, cambiano qui.

const PERCHE := {
	"idrogeno": "Il primo combustibile: c'è dalla fine del prologo.",
	"innesco": "I tocchi comprimono l'idrogeno della nube.",
	"tocco_gas": "Il gas che cade sulla stella è idrogeno.",
	"grumo_di_gas_in_caduta": "Un grumo di gas del disco che cade sulla stella giovane.",
	"grumo_frequenza": "Potenzia l'evento.",
	"grumo_ricompensa": "Potenzia l'evento.",
	"grumo_raccolta": "Potenzia l'evento.",
	"nube_troppo_piccola": "Solo un gas raffreddato dai metalli si spezza in nubi così piccole da non accendersi.",
	"stelle_di_popolazione_iii": "Le prime stelle, senza metalli, erano massicce e vivevano pochi milioni di anni; molte morivano con una supernova debole, che lasciava uscire solo una parte di ciò che avevano fatto.",
	"elio": "La fusione dell'idrogeno fa elio.",
	"tocco_calore": "Il nucleo di elio si scalda contraendosi.",
	"berillio_8": "Due nuclei di elio si uniscono in berillio-8, per un attimo.",
	"berillio_frequenza": "Potenzia l'evento.",
	"berillio_raccolta": "Potenzia l'evento.",
	"carbonio": "Un terzo nucleo di elio sul berillio-8 fa carbonio (tripla alfa).",
	"ossigeno": "Il carbonio cattura un altro elio e diventa ossigeno: carbonio e ossigeno sono lo strato che esce dalla supernova debole della prima delle prime stelle.",
	"cno": "Nel ciclo CNO il carbonio fa da catalizzatore e lascia azoto.",
	"rotazione": "Il rimescolamento della rotazione fa azoto primario. Apre l'acquisto automatico.",
	"raggio_cosmico": "I resti delle supernove accelerano i raggi cosmici, che spezzano carbonio e ossigeno nel gas.",
	"litio": "Nasce nei primi tre minuti, con l'elio: c'è dalla fine del prologo. Poi lo fanno anche i raggi cosmici e le novae.",
	"berillio": "Frammento dei nuclei di carbonio e ossigeno spezzati dai raggi cosmici.",
	"boro": "Frammento dei nuclei di carbonio e ossigeno spezzati dai raggi cosmici.",
	"raggio_frequenza": "Potenzia l'evento.",
	"raggio_raccolta": "Potenzia l'evento.",
	"venti": "I venti delle stelle calde sono spinti dalla luce sulle righe dei metalli, soprattutto del ferro.",
	"raffreddamento_del_gas": "Carbonio e ossigeno raffreddano il gas e fanno stelle piccole.",
	"neon": "La fusione del carbonio fa neon: esce con la seconda delle prime stelle, dallo strato di ossigeno, neon e magnesio.",
	"sodio": "Nasce nella fusione del carbonio, con il neon.",
	"alluminio": "Nasce nella stessa fusione del carbonio.",
	"fosforo": "Nei modelli delle prime stelle nasce nel guscio dove brucia il carbonio; nelle stelle di oggi soprattutto nella fusione dell'ossigeno.",
	"cloro": "Nei modelli delle prime stelle nasce nel guscio dove brucia il carbonio; nei manuali, nella fusione dell'ossigeno.",
	"arricchimento": "La supernova arricchisce la nube: la stella dopo nasce già con dei metalli, e la run parte da fusioni avanti.",
	"riga_del_neon": "Il neon-22, nato dall'azoto nella fusione dell'elio, libera neutroni: cattura lenta debole sui semi di ferro.",
	"rame": "Il nichel-62 cattura un neutrone e decade in rame-63: da qui parte il filo.",
	"gallio": "Un neutrone in più lungo il filo.",
	"germanio": "Il gallio-69 cattura un neutrone e decade in germanio-70.",
	"arsenico": "Il germanio-74 cattura un neutrone e decade in arsenico-75.",
	"rubidio": "Il cripto-85 decade in rubidio-85, l'ultimo passo del filo prima dello stronzio: la strada passa per il cripto.",
	"magnesio": "La fusione del neon fa magnesio e ossigeno: esce con la seconda delle prime stelle, insieme al neon.",
	"silicio": "La fusione dell'ossigeno fa silicio: esce con la terza delle prime stelle.",
	"zolfo": "Il silicio-28 cattura un nucleo di elio e diventa zolfo-32; nella fusione dell'ossigeno lo zolfo è una delle ceneri.",
	"argon": "Lo zolfo-32 cattura un nucleo di elio e diventa argon-36.",
	"calcio": "L'argon-36 cattura un nucleo di elio e diventa calcio-40.",
	"polvere": "La polvere è fatta di silicati e di carbonio. Apre il capitolo 5.",
	"ferro": "La fusione del silicio fa il ferro: la quarta delle prime stelle esplode davvero, e il ferro esce.",
	"tocco_pulsazione": "Le pulsazioni beta Cephei nascono dall'opacità del ferro.",
	"supernova_da_collasso": "Il nucleo di ferro non fonde più e collassa: la prima supernova vera.",
	"stella_di_massa_intermedia": "Con il gas raffreddato dai metalli nascono stelle più piccole, sotto circa 8 masse solari.",
	"fluoro": "L'azoto cattura un elio nelle giganti asintotiche.",
	"nana_bianca_di_carbonio_e_ossigeno": "Il resto di una stella di massa intermedia.",
	"brillamento_di_nana_rossa": "Le nane rosse nascono dal gas raffreddato; il brillamento è un'esplosione magnetica sulla loro superficie.",
	"brillamento_frequenza": "Potenzia l'evento.",
	"brillamento_raccolta": "Potenzia l'evento.",
	"cattura_lenta_di_neutroni": "I neutroni del carbonio-13 vanno sui semi di ferro.",
	"stronzio": "Il primo picco della cattura lenta, a 50 neutroni.",
	"ittrio": "Lo stronzio-88 cattura un neutrone e lo stronzio-89 decade in ittrio-89.",
	"zirconio": "L'ittrio-89 cattura un neutrone e l'ittrio-90 decade in zirconio-90.",
	"niobio": "Lo zirconio-93 decade in niobio-93, oltre il primo picco.",
	"molibdeno": "Il niobio-95 decade in molibdeno-95.",
	"tecnezio": "Il molibdeno-98 cattura un neutrone e il molibdeno-99 decade in tecnezio-99.",
	"rutenio": "Il tecnezio-99 cattura un neutrone e il tecnezio-100 decade in rutenio-100.",
	"palladio": "Il rodio-103 cattura un neutrone e decade in palladio-104: la strada passa per il rodio.",
	"cadmio": "L'argento-109 cattura un neutrone e decade in cadmio-110: la strada passa per l'argento.",
	"stagno": "L'indio-115 cattura un neutrone e decade in stagno-116: la strada passa per l'indio.",
	"bario": "Il secondo picco della cattura lenta, a 82 neutroni: per arrivarci servono più neutroni per seme.",
	"lantanio": "Il lantanio-139 ha 82 neutroni come il bario: sta nel secondo picco, subito dopo il bario.",
	"cerio": "Il lantanio-139 cattura un neutrone e il lantanio-140 decade in cerio-140.",
	"praseodimio": "Il cerio-140 cattura un neutrone e il cerio-141 decade in praseodimio-141.",
	"neodimio": "Il praseodimio-141 cattura un neutrone e il praseodimio-142 decade in neodimio-142.",
	"itterbio": "A metà strada tra il secondo e il terzo picco.",
	"afnio": "Il lutezio-175 cattura un neutrone e il lutezio-176 decade in afnio-176: la strada passa per il lutezio.",
	"tantalio": "L'afnio-180 cattura un neutrone e l'afnio-181 decade in tantalio-181.",
	"tungsteno": "Il tantalio-181 cattura un neutrone e il tantalio-182 decade in tungsteno-182.",
	"mercurio": "L'oro-197 cattura un neutrone e l'oro-198 decade in mercurio-198, verso il terzo picco: la strada passa per l'oro.",
	"tallio": "Il mercurio-202 cattura un neutrone e il mercurio-203 decade in tallio-203.",
	"piombo": "Il terzo picco della cattura lenta, a 126 neutroni: con molti neutroni per seme il flusso ci arriva.",
	"bismuto": "L'ultimo passo della cattura lenta.",
	"reset_auto": "La supernova parte da sola.",
	"nichel": "La combustione esplosiva del silicio fa nichel-56.",
	"cobalto": "Il cobalto stabile nasce come nichel-59, nella stessa zona dell'esplosione del nichel, e decade in cobalto-59.",
	"manganese": "Il cobalto-55 decade in ferro-55 e poi in manganese-55.",
	"cromo": "Il manganese-53 decade in cromo-53.",
	"zinco": "Circa metà nasce nella cattura lenta debole; il resto nell'esplosione, nella stessa zona interna del nichel.",
	"titanio": "Il titanio-48, tre quarti del titanio, nasce nell'esplosione come cromo-48 e decade.",
	"scandio": "Nasce nell'esplosione con il titanio: lo scandio-45 cattura un protone e diventa titanio-46.",
	"vanadio": "Nasce nell'esplosione con il titanio: il titanio-47 nasce come vanadio-47.",
	"potassio": "Dalla combustione esplosiva dell'ossigeno.",
	"stella_di_neutroni": "Il resto della stella massiccia: il suo nucleo collassato.",
	"stella_molto_massiccia": "Sopra circa 20-25 masse solari il nucleo collassa in un buco nero.",
	"buco_nero_stellare": "Il resto della stella molto massiccia.",
	"capitolo_3_coppie_ed_esplosioni": "Servono i tre resti per fare coppie di stelle.",
	"posto_compagno": "Un resto accanto alla stella prende il suo gas.",
	"nova": "Il gas sulla nana bianca esplode.",
	"accensione_precoce": "La nova parte con meno idrogeno.",
	"trasferimento_di_massa": "Più gas passa al compagno.",
	"binaria_a_raggi_x": "Una stella di neutroni che cattura il gas della compagna, spesso dal suo vento.",
	"supernova_magnetorotazionale": "Una stella che ruota veloce esplode con un campo magnetico enorme.",
	"banco_delle_ricette": "Due resti insieme fanno qualcosa di nuovo.",
	"inviluppo_comune": "Due ricette per run.",
	"supernova_di_tipo_ia": "Due nane bianche che si fondono, una delle vie possibili: ferro, nichel, manganese, cromo.",
	"kilonova": "Due stelle di neutroni si scontrano.",
	"lampo_gamma_e_onda_gravitazionale": "Il segnale di GW170817: onde gravitazionali, un lampo gamma breve e la kilonova.",
	"lampo_raccolta": "Potenzia l'evento.",
	"cattura_rapida_di_neutroni": "I neutroni della kilonova fanno gli elementi pesanti.",
	"selenio": "Lo fa la kilonova: i suoi semi nascono nell'esplosione stessa.",
	"bromo": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile del selenio diventa bromo.",
	"cripto": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile del bromo diventa cripto.",
	"rodio": "Lo fa la kilonova: i suoi semi nascono nell'esplosione stessa.",
	"argento": "Lo fa la kilonova: i suoi semi nascono nell'esplosione stessa.",
	"indio": "Lo fa la kilonova: i suoi semi nascono nell'esplosione stessa.",
	"antimonio": "Lo fa la kilonova: i suoi semi nascono nell'esplosione stessa.",
	"tellurio": "Nella kilonova un nucleo dell'antimonio, carico di neutroni, decade in tellurio.",
	"iodio": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile del tellurio diventa iodio.",
	"xeno": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile dello iodio diventa xeno.",
	"cesio": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile dello xeno diventa cesio.",
	"samario": "Lo fa la kilonova: i suoi semi nascono nell'esplosione stessa.",
	"europio": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile del samario diventa europio.",
	"gadolinio": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile dell'europio diventa gadolinio.",
	"terbio": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile del gadolinio diventa terbio.",
	"disprosio": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile del terbio diventa disprosio.",
	"olmio": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile del disprosio diventa olmio.",
	"erbio": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile dell'olmio diventa erbio.",
	"tulio": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile dell'erbio diventa tulio.",
	"lutezio": "Lo fa la kilonova: i suoi semi nascono nell'esplosione stessa.",
	"renio": "Lo fa la kilonova: i suoi semi nascono nell'esplosione stessa.",
	"osmio": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile del renio diventa osmio.",
	"iridio": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile dell'osmio diventa iridio.",
	"platino": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile dell'iridio diventa platino.",
	"oro": "Nella kilonova i nuclei carichi di neutroni decadono: un isotopo instabile del platino diventa oro.",
	"torio": "Oltre il bismuto arriva solo la cattura rapida.",
	"uranio": "Più neutroni ancora: l'uranio-238 ne ha 146, il torio-232 142.",
	"plutonio": "Il più pesante trovato in natura: il plutonio-244 lo fa solo la cattura rapida.",
	"capitolo_4_generazioni_e_galassia": "Le generazioni di stelle arricchiscono la galassia.",
	"censimento_galattico": "Ogni stella che muore nutre una parte della galassia.",
	"stelle_in_ammassi": "Più massa al censimento.",
	"buco_nero_supermassiccio_centrale": "Cresce soprattutto accrescendo gas, e unisce i buchi neri che gli cadono dentro.",
	"crescita_per_accrescimento": "Servono meno buchi neri.",
	"galassia_nana_in_arrivo": "Una galassia satellite cade sulla nostra.",
	"galassia_nana_frequenza": "Potenzia l'evento.",
	"galassia_nana_raccolta": "Potenzia l'evento.",
	"fusione_con_una_galassia_nana": "Una galassia nana si fonde con la nostra, come è successo circa 10 miliardi di anni fa.",
	"spinta_lunga": "La spinta dura due run.",
	"disco_protoplanetario": "Il disco di gas e polvere attorno a una stella giovane.",
	"linea_della_neve": "Oltre la linea gela il ghiaccio.",
	"accrescimento_di_ciottoli": "I ciottoli cadono sui nuclei.",
	"ambiente_tranquillo": "Il gas del disco dura di più.",
	"compagna_larga": "Il compagno gira più lontano.",
	"collisione_nel_disco_di_detriti": "Finito il gas, i corpi rimasti nel disco si scontrano e fanno polvere nuova.",
	"collisione_frequenza": "Potenzia l'evento.",
	"collisione_raccolta": "Potenzia l'evento.",
	"run_del_sole": "Il Sistema Solare nasce da una nube con tracce di uranio e torio.",
	"nebulosa_massiccia": "Più polvere nella run del Sole.",
	"giove_che_migra": "Più polvere per i pianeti di roccia.",
	"sciame_di_meteore": "Le comete lasciano scie di polvere.",
	"sciame_frequenza": "Potenzia l'evento.",
	"sciame_raccolta": "Potenzia l'evento.",
	"promezio": "Il promezio-147 nasce dalla fissione spontanea dell'uranio.",
	"radio": "Il torio-232 decade in radio-228.",
	"radon": "Il radio decade in radon.",
	"polonio": "Il radon decade in polonio.",
	"protoattinio": "L'uranio-235 decade in torio-231, che decade in protoattinio-231.",
	"attinio": "Il protoattinio decade in attinio.",
	"francio": "L'attinio-227 decade per l'1,38% in francio-223.",
	"astato": "Una piccolissima parte del francio-223, circa lo 0,006%, decade in astato-219.",
	"capitolo_7_oltre_la_galassia": "Finita la run del Sole, si guarda fuori dalla galassia.",
	"flusso_guidato": "Più materia lungo il filamento toccato.",
	"pozzi_di_materia_oscura": "Soglie della mappa più basse.",
	"galassie_che_cadono": "Le galassie arrivano con meno massa.",
	"scontro_tra_ammassi": "Due ammassi di galassie si scontrano.",
	"scontro_frequenza": "Potenzia l'evento.",
	"scontro_raccolta": "Potenzia l'evento.",
	"galassia_ellittica": "Due galassie a disco si fondono: una delle vie per fare un'ellittica.",
	"finale_espansione_continua": "Dopo Laniakea, il futuro dell'universo.",
}


## I riquadri del riepilogo delle quattro run delle prime stelle (prompt 93): il titolo, il testo e il bottone che prende
## il tronco pronto (R-COS-1677, prompt 109), uno per run. Vengono dalla tabella "I testi dei riquadri delle run delle prime
## stelle" di docs/cosmo/01-design-albero-degli-elementi.md: quando cambiano li, cambiano qui. La vista li fa passare da
## Nomi.nel_testo.
const RIQUADRI_DELLE_PRIME_STELLE := [
	{"titolo": "Supernova debole",
		"testo": "La stella ha vissuto pochi milioni di anni. Secondo i modelli molte delle prime stelle finivano così: l'esplosione è debole, e quasi tutta la stella ricade nel buco nero al centro. Esce solo una piccola parte, soprattutto carbonio e ossigeno, con pochissimo ferro. Nell'albero è pronto l'ossigeno: prendilo, e vedrai che cosa apre.",
		"bottone": "Prendi l'ossigeno"},
	{"titolo": "Supernova debole",
		"testo": "Quanta energia ha l'esplosione cambia da stella a stella: questa porta fuori anche lo strato più sotto, dove il carbonio è diventato neon e magnesio. In una delle stelle più antiche che si conoscano si vedono carbonio e magnesio, ma quasi niente ferro: forse è nata dal gas di una sola supernova debole. Nell'albero sono pronti il neon e il magnesio: prendili, e vedrai che cosa aprono.",
		"bottone": "Prendi il neon e il magnesio"},
	{"titolo": "Supernova debole",
		"testo": "Esce anche lo strato dove l'ossigeno è diventato silicio. Il cuore della stella, il ferro, ricade ancora tutto nel buco nero. Nell'albero è pronto il silicio: prendilo, e vedrai che cosa apre.",
		"bottone": "Prendi il silicio"},
	{"titolo": "La prima supernova",
		"testo": "Questa volta l'esplosione ce la fa: il nucleo di ferro collassa in un secondo, e la stella esplode tutta, ferro compreso. Nell'albero sono pronti il ferro e la supernova da collasso: prendili, e vedrai che cosa aprono. Dalla prossima run la stella nasce dal gas arricchito dalle prime stelle, che si raffredda meglio e fa stelle più piccole: è la stella massiccia.",
		"bottone": "Prendi il ferro e la supernova"},
]


## I nodi del tronco da prendere con l'articolo, per le righe che dicono che cosa prendere (R-COS-1677).
const CON_L_ARTICOLO := {"ossigeno": "l'ossigeno", "neon": "il neon", "magnesio": "il magnesio", "silicio": "il silicio",
	"ferro": "il ferro", "supernova_da_collasso": "la supernova da collasso"}


## Il ruolo vero degli elementi del tronco e di quelli aperti dall'inizio (R-COS-1711, R-COS-1712, Proposta): non hanno
## un effetto in numeri sulla stella dopo, e la scheda del nodo e il riquadro del reset dicono il loro ruolo. Per elemento.
const RUOLI_DEL_TRONCO := {
	"idrogeno": "L'idrogeno non è un metallo: non conta nella metallicità del gas da cui nasce la stella dopo.",
	"elio": "L'elio non è un metallo: non conta nella metallicità del gas da cui nasce la stella dopo.",
	"litio": "Il litio si distrugge nella stella giovane: quanto ne resta dice fin dove arriva il rimescolamento.",
	"carbonio": "Il carbonio raffredda il gas: con l'ossigeno è il refrigerante più importante nel gas delle prime supernove.",
	"ossigeno": "L'ossigeno raffredda il gas: con il carbonio è il refrigerante più importante nel gas delle prime supernove.",
	"neon": "Il neon non raffredda il gas.",
	"magnesio": "Il magnesio sta nella polvere e dà elettroni alle stelle fredde.",
	"silicio": "Il silicio sta nella polvere e dà elettroni alle stelle fredde.",
	"ferro": "Il ferro spinge i venti delle stelle calde, sta nella polvere e dà elettroni alle stelle fredde.",
}


## Che cosa dice la scheda di un elemento sulla stella dopo (R-COS-1658, R-COS-1678): l'effetto di un elemento dei rami, o
## il ruolo di un elemento del tronco. Vuoto per un nodo che non e un elemento.
static func nella_stella_dopo(id: String) -> String:
	if Albero.nodo_dell_albero(id).get("tipo", "") != "Elemento":
		return ""
	var elemento := "azoto" if id == "cno" else id
	if RUOLI_DEL_TRONCO.has(elemento):
		return RUOLI_DEL_TRONCO[elemento]
	return EffettiDegliElementi.frase(elemento)


## Il perche di un nodo, con i nomi umani; vuoto se il nodo non e nella tabella.
static func perche(id: String) -> String:
	return PERCHE.get(id, "")


## Gli effetti dei nodi nuovi dell'albero degli elementi, che la scheda dice sotto il perche (prompt 92). I 42 nodi di oggi
## hanno il loro effetto in Albero.effetto_del_nodo. Li ha scritti Claude dalle regole (prompt 92), riscritti nel prompt 93:
## Per ora sono confermati (R-COS-1783, scelta di design). Un nodo che non e qui ha l'effetto del suo tipo, in EFFETTI_DEI_TIPI. Un evento o una
## voce scritti "[voce:nome umano]" prendono il nome a schermo (Nomi.effetto_del_nodo); i nomi dei generatori e degli
## elementi li cambia Nomi.nel_testo.
const EFFETTI := {
	# Gli elementi del tronco: ognuno accende il generatore che lo fa (R-COS-1446).
	"idrogeno": "Accende l'accrescimento: la stella raccoglie l'idrogeno della nube.",
	"elio": "Accende la fusione dell'idrogeno, che fa elio.",
	"carbonio": "Accende la fusione dell'elio, che fa carbonio.",
	"ossigeno": "La fusione dell'elio fa anche ossigeno.",
	"neon": "Accende la fusione del carbonio, che fa neon.",
	"magnesio": "Accende la fusione del neon, che fa ossigeno e magnesio.",
	"silicio": "Accende la fusione dell'ossigeno, che fa silicio.",
	"ferro": "Accende la fusione del silicio, che fa ferro.",
	"raffreddamento_del_gas": "Il gas raffreddato dai metalli fa stelle più piccole: nell'albero arrivano la stella di massa intermedia e la nube troppo piccola.",
	"stelle_di_popolazione_iii": "Le prime quattro run sono stelle senza metalli: ognuna porta fuori uno strato più profondo e apre i suoi elementi. La quarta esplode davvero.",
	"nube_troppo_piccola": "Tra le stelle da scegliere c'è la nube troppo piccola: non si accende, e lascia una nana bruna.",
	"stella_di_massa_intermedia": "Si può scegliere la stella di massa intermedia: una run lenta, con la cattura lenta di neutroni dopo l'avviso.",
	"stella_molto_massiccia": "Si può scegliere la stella molto massiccia: uno sprint che produce il doppio e si ferma all'avviso. Apre il capitolo 2.",
	"riga_del_neon": "Accende la riga del neon nella Tavola: i neutroni del neon-22 fanno la cattura lenta debole.",
	"supernova_da_collasso": "Dalla run dopo la stella è la stella massiccia, che finisce con la supernova vera e porta fuori il ferro. Apre i rami dell'esplosione.",
	"nana_bianca_di_carbonio_e_ossigeno": "La run della stella di massa intermedia lascia la nana bianca, con la sua voce. Vale anche per la nana bianca di ossigeno, neon e magnesio.",
	"stella_di_neutroni": "La run della stella massiccia lascia la stella di neutroni, con la sua voce.",
	"buco_nero_stellare": "La run della stella molto massiccia lascia il buco nero, con la sua voce.",
	"cattura_lenta_di_neutroni": "Accende la cattura lenta della stella di massa intermedia, dopo l'avviso.",
	"posto_compagno": "Accanto alla stella c'è un posto per un compagno: un resto dell'album, che prende un decimo del suo idrogeno.",
	"nova": "Una nana bianca può andare al posto \"compagno\": brucia l'idrogeno che riceve in novae che si ripetono.",
	"binaria_a_raggi_x": "Una stella di neutroni può andare al posto \"compagno\": accanto alla stella molto massiccia le prende gas, ed è la binaria a raggi X.",
	"supernova_magnetorotazionale": "La stella massiccia con la Rotazione può finire, per caso, in una supernova magnetorotazionale, che lascia una magnetar.",
	"banco_delle_ricette": "Apre il banco: due resti insieme fanno una ricetta, una per run. Il banco fa le ricette di cui hai il nodo.",
	"supernova_di_tipo_ia": "Al banco due nane bianche fanno una supernova di tipo Ia.",
	"kilonova": "Al banco due stelle di neutroni fanno una kilonova.",
	"buco_nero_supermassiccio_centrale": "Al banco tanti buchi neri della stella molto massiccia fanno il buco nero centrale.",
	"fusione_con_una_galassia_nana": "Al banco le piccole galassie in orbita si fondono con la nostra: la run dopo produce di più.",
	"galassia_ellittica": "Al banco due galassie a disco del nodo di casa fanno una galassia ellittica.",
	"cattura_rapida_di_neutroni": "La kilonova divide la sua materia tra gli elementi aperti della cattura rapida.",
	"censimento_galattico": "Il censimento galattico dà le voci delle parti dell'album Galassia.",
	"disco_protoplanetario": "Quando la stella si accende resta un disco di gas e polvere, che fa crescere i pianeti.",
	"capitolo_3_coppie_ed_esplosioni": "Apre il capitolo 3, Coppie ed esplosioni.",
	"capitolo_4_generazioni_e_galassia": "Apre il capitolo 4, Generazioni e galassia.",
	"polvere": "Apre il capitolo 5, Sistemi planetari.",
	"run_del_sole": "Apre il capitolo 6, Sistema Solare e Terra: la prossima run è la run del Sole.",
	"capitolo_7_oltre_la_galassia": "Apre il capitolo 7, Oltre la galassia.",
	"finale_espansione_continua": "Apre il finale, Espansione continua, quando Laniakea è arrivata.",
}

const EFFETTI_DEI_TIPI := {
	"Elemento": "Apre l'elemento: da ora si produce dove nasce. Finché il nodo è chiuso non arriva da nessuna parte.",
	"Evento": "L'evento [voce:{nome}] compare nelle run: toccalo quando passa.",
}


## L'effetto di un nodo nuovo, con i nomi umani; vuoto se non c'e.
static func effetto(id: String) -> String:
	if EFFETTI.has(id):
		return EFFETTI[id]
	var n := Albero.nodo_dell_albero(id)
	return String(EFFETTI_DEI_TIPI.get(String(n.get("tipo", "")), "")).format({"nome": n.get("nome", "")})
