class_name TestiDegliElementi

## Diviso da testi_degli_album.gd il 2026-11-28 (sessione 9b-5 della scaletta del progetto, R-GEN-365): i testi degli
## elementi stanno qui, le voci degli altri album e i contorni degli achievement restano in testi_degli_album.gd,
## per lasciare posto ai testi dei capitoli 5-7. Il testo sotto non e cambiato.

## I testi degli elementi della Tavola, che e l'album Elementi (R-GEN-058), con le stesse quattro parti delle voci:
## la riga, il contorno, il testo e l'indizio. Le chiavi sono i nomi della fila di dati_della_tavola.gd. Vengono
## dalla sezione Elementi di docs/cosmo/01-design-testi.md: il prologo e il capitolo 1 (sessione 7b-3) e il
## capitolo 2 (sessione 7b-3b), il capitolo 3 (sessione 7b-3c) e il capitolo 6 (sessione 7b-4), scritti il
## 2026-11-27; dal 2026-11-27 la sezione Elementi sta in docs/cosmo/01-design-testi-elementi.md. Li legge
## tavola.gd (testi), e la vista li fa passare da Nomi.nel_testo. Gli elementi del capitolo 6 nel prototipo
## sono sagome: la vista ne mostra l'indizio.
const ELEMENTI := {
	"idrogeno": {
		"riga": "Il nucleo più semplice, un protone solo: è uscito dal Big Bang, ed è il combustibile di ogni stella.",
		"contorno": "Tutto ciò che ha un inizio ha una fine.",
		"testo": "Le stelle vivono bruciandolo: quattro nuclei di idrogeno diventano un elio, e la piccola parte di massa che manca diventa luce. Il Sole ne brucia circa seicento milioni di tonnellate al secondo.",
		"indizio": "C'era prima di ogni stella: è uscito dal Big Bang."},
	"elio": {
		"riga": "La cenere che lascia l'idrogeno quando brucia: dopo di lui, è l'elemento più comune dell'universo.",
		"testo": "Quando l'idrogeno del nucleo finisce, la stella si stringe e si scalda fino a circa cento milioni di gradi. Allora brucia anche l'elio: tre nuclei diventano un carbonio, e un quarto lo trasforma in ossigeno.",
		"indizio": "Lo lasciò il Big Bang, e lo lascia ogni stella che brucia idrogeno."},
	"litio": {
		"riga": "Il più fragile degli elementi leggeri: dentro una stella si distrugge già a pochi milioni di gradi.",
		"testo": "A circa due milioni e mezzo di gradi un protone lo spezza in nuclei di elio. Così le stelle ne distruggono più di quanto ne facciano: il Sole ne ha circa 150 volte meno dei meteoriti.",
		"indizio": "Ne lasciò un poco il Big Bang; poi lo rifanno, a fatica, i raggi cosmici e le stelle."},
	"berillio": {
		"riga": "Un elemento leggero che le stelle non sanno fare: nasce solo quando un raggio cosmico spezza un nucleo.",
		"contorno": "Come i Fantastici Quattro: tutto merito dei raggi cosmici.",
		"testo": "I raggi cosmici lo fanno spezzando nuclei di carbonio, azoto e ossigeno del gas tra le stelle. In una stella invece non nasce, si consuma: brucia già a circa tre milioni e mezzo di gradi.",
		"indizio": "Non lo fa nessuna stella: nasce da un nucleo andato in pezzi."},
	"boro": {
		"riga": "Il più pesante dei tre elementi leggeri nati dai raggi cosmici, quando spezzano nuclei più grandi.",
		"contorno": "Un altro frammento di Triforza.",
		"testo": "Delle tre schegge è la più comune: nel Sole c'è circa venti volte più boro che berillio. Brucia anche lui nelle stelle, ma serve più caldo: circa cinque milioni di gradi.",
		"indizio": "Una scheggia: nasce da un nucleo andato in pezzi, come il berillio."},
	"carbonio": {
		"riga": "Nasce dall'elio nel cuore delle stelle: nel Sole è il quarto elemento, dopo idrogeno, elio e ossigeno.",
		"testo": "Nelle stelle massicce fa da catalizzatore: cattura protoni, passa per azoto e ossigeno e torna carbonio, mentre quattro protoni diventano un elio. Alla fine del giro il carbonio è ancora lì.",
		"indizio": "Nasce dalla cenere dell'idrogeno, quando una stella comincia a bruciarla."},
	"azoto": {
		"riga": "L'elemento che si accumula quando l'idrogeno brucia con l'aiuto del carbonio: il ciclo lo lascia indietro, giro dopo giro.",
		"testo": "In una stella massiccia che gira veloce la rotazione rimescola l'interno, e in superficie compare più azoto. Secondo i modelli, così le prime stelle massicce, senza metalli, ne facevano già tanto.",
		"indizio": "Lo lascia indietro un ciclo che brucia idrogeno."},
	"ossigeno": {
		"riga": "Il terzo elemento del Sole, dopo idrogeno ed elio: nasce dall'elio, nelle stelle, subito dopo il carbonio.",
		"contorno": "Il ritorno del re.",
		"testo": "Lo fa la fusione dell'elio, e torna nella fusione del neon, quando la luce spezza il neon in ossigeno ed elio. Poi brucia anche lui, e lascia silicio e zolfo. Più grande è la stella, più ossigeno espelle quando esplode.",
		"indizio": "Nasce nel cuore di una stella che brucia elio."},
	"neon": {
		"riga": "La cenere della fusione del carbonio: nelle stelle massicce diventa il quarto combustibile, e brucia in meno di un anno.",
		"testo": "Il neon non fonde come gli altri: è la luce gamma a spezzarlo, e i pezzi si attaccano al neon rimasto. Nel Sole non si vede nella luce della superficie, e la sua quantità si ricava per vie indirette.",
		"indizio": "Nasce quando una stella massiccia brucia il carbonio."},
	"sodio": {
		"riga": "Un elemento dispari, più raro dei suoi vicini pari: lo lascia la fusione del carbonio, accanto al neon.",
		"testo": "Quando due nuclei di carbonio si fondono nasce, circa metà delle volte, un sodio-23 con un protone. Quanto sodio esce da una stella dipende dai metalli che aveva alla nascita, come per gli altri elementi dispari.",
		"indizio": "Nasce dove una stella massiccia brucia il carbonio, accanto al neon."},
	"magnesio": {
		"riga": "La cenere della fusione del neon: con ossigeno, silicio e ferro è uno dei mattoni dei pianeti rocciosi.",
		"contorno": "Un blocco alla volta, come in Minecraft.",
		"testo": "Una parte nasce già quando brucia il carbonio, il resto quando brucia il neon: un nucleo di elio si unisce al neon e dà magnesio-24. Nella Terra non ce n'è nel nucleo di ferro: sta tutto nelle rocce attorno.",
		"indizio": "Nasce quando una stella massiccia brucia il neon."},
	"alluminio": {
		"riga": "Un elemento dispari che nasce con il magnesio nelle stelle massicce, e sta nei primi solidi del Sistema Solare.",
		"contorno": "Un granello delle Sabbie del Tempo.",
		"testo": "I solidi più antichi del Sistema Solare sono granelli ricchi di calcio e alluminio, di 4.567 milioni di anni. Avevano anche alluminio-26 radioattivo, che con il suo calore fuse i primi corpi rocciosi.",
		"indizio": "Nasce dove una stella massiccia brucia il carbonio."},
	"silicio": {
		"riga": "Nasce dalla fusione dell'ossigeno, ed è l'ultimo combustibile: quando brucia lui, la stella arriva al ferro.",
		"testo": "La sua fase è la più breve di tutte: in una stella di 25 masse solari dura circa un giorno. Nella crosta della Terra è il secondo elemento più comune.",
		"indizio": "Nasce quando una stella massiccia brucia l'ossigeno."},
	"fosforo": {
		"riga": "Un elemento dispari e raro, che la stella massiccia fa negli strati attorno al nucleo.",
		"testo": "Lo sparge la supernova, quando la stella esplode. Nel Sole è circa cento volte più raro del silicio e cinquanta volte più raro dello zolfo, i vicini pari. Che una parte venga dalle novae è un'ipotesi.",
		"indizio": "Nasce negli strati di una stella massiccia che bruciano carbonio e neon."},
	"zolfo": {
		"riga": "Con il silicio, la cenere più abbondante della fusione dell'ossigeno nel cuore della stella massiccia.",
		"testo": "Quando il silicio brucia, i nuclei di elio liberati salgono una scala: lo zolfo-32 ne cattura uno e diventa argon-36, l'argon diventa calcio, e così via fino al nichel.",
		"indizio": "Nasce quando una stella massiccia brucia l'ossigeno."},
	"cloro": {
		"riga": "Un elemento dispari e raro: nasce in piccole quantità tra le ceneri della stella massiccia.",
		"testo": "Nei primi solidi del Sistema Solare c'era anche un cloro radioattivo, il cloro-36, che si dimezza in 300.000 anni e diventa argon o zolfo. Da dove venisse è ancora discusso.",
		"indizio": "Nasce in poche tracce tra le ceneri di una stella massiccia."},
	"argon": {
		"riga": "Un gas che nasce due volte: tra le ceneri dell'ossigeno della stella massiccia, e poi da un potassio che decade.",
		"contorno": "Si vive solo due volte.",
		"testo": "Nella nube da cui nacque il Sistema Solare l'argon era per lo più argon-36, quello delle stelle. Nell'aria della Terra c'è invece argon-40, uscito dalle rocce dove il potassio-40 decade da miliardi di anni.",
		"indizio": "Nasce tra le ceneri di una stella massiccia, e di nuovo da un elemento che decade."},
	"potassio": {
		"riga": "Un elemento dispari con un isotopo radioattivo, il potassio-40: in 1,25 miliardi di anni ne resta metà.",
		"contorno": "Tic tac, tic tac.",
		"testo": "Il potassio-40 nasce nelle stelle massicce, catturando neutroni. Decadendo diventa quasi nove volte su dieci calcio, e le altre argon: con uranio e torio scalda ancora oggi l'interno della Terra.",
		"indizio": "Nasce nell'esplosione di una stella massiccia, tra le ceneri dell'ossigeno."},
	"calcio": {
		"riga": "Un elemento comune, che nasce soprattutto quando esplode una stella massiccia; e intanto lo rifà il potassio che decade.",
		"contorno": "Ricordati chi sei.",
		"testo": "Quasi tutto il calcio è calcio-40, lo stesso nucleo che lascia il potassio-40 decadendo. Nei primi solidi del Sistema Solare sta con l'alluminio: sono i granelli più antichi che si conoscano.",
		"indizio": "Nasce tra le ceneri dell'ossigeno di una stella massiccia."},
	"scandio": {
		"riga": "Un elemento dispari e raro, tra il calcio e il titanio: nell'esplosione fa da passaggio verso il gruppo del ferro.",
		"contorno": "Heimdall, apri il Bifröst!",
		"testo": "Nell'esplosione i nuclei si dividono in due gruppi, attorno al calcio e attorno al ferro, e la strada tra i due passa da lui. I modelli ne fanno meno di quanto se ne vede, e come nasca è ancora discusso.",
		"indizio": "Nasce nell'esplosione di una stella massiccia."},
	"titanio": {
		"riga": "Un elemento che nasce quasi tutto travestito: esce dall'esplosione come cromo, e diventa titanio decadendo.",
		"contorno": "Ditto usa Trasformazione!",
		"testo": "Accanto c'è il titanio-44, radioattivo, che si dimezza in 59 anni: lo si vede ancora nei resti delle supernove giovani. I modelli fanno meno titanio di quanto se ne vede, e come nasca è ancora discusso.",
		"indizio": "Nasce nell'esplosione di una stella massiccia, sotto un altro nome."},
	"vanadio": {
		"riga": "Un elemento dispari e raro, che nasce nell'esplosione quando il silicio non finisce di bruciare.",
		"testo": "Anche lui nasce travestito: il vanadio-51 esce dall'esplosione come manganese-51, e diventa vanadio decadendo. I modelli ne fanno meno di quanto se ne vede, e come nasca è ancora discusso.",
		"indizio": "Esce dall'esplosione di una stella massiccia come un altro elemento, e poi cambia."},
	"cromo": {
		"riga": "Un metallo del gruppo del ferro, nato nell'esplosione dove il silicio non finisce di bruciare.",
		"testo": "Nell'esplosione il cromo-48 fa da culla: decade in due passi e diventa il titanio più comune. Il cromo-53, invece, viene in gran parte da un manganese radioattivo che decade.",
		"indizio": "Nasce nell'esplosione di una stella, dove il silicio brucia a metà."},
	"manganese": {
		"riga": "Un metallo dispari del gruppo del ferro: le nane bianche che esplodono ne fanno più di ogni altra esplosione.",
		"testo": "Rispetto al ferro, le supernove di tipo Ia ne fanno più delle altre: per questo il manganese è il loro segno. Una parte nasce come manganese-53 radioattivo, che poi diventa cromo.",
		"indizio": "Nasce nelle esplosioni delle stelle, dove il silicio brucia a metà."},
	"ferro": {
		"riga": "L'ultima cenere: il suo nucleo è tra i più stretti di tutti, e nel cuore delle grandi stelle la fusione finisce qui.",
		"contorno": "Fin qui, e non oltre!",
		"testo": "Quando il nucleo della stella è di ferro, la fusione si ferma: senza più sostegno collassa in circa un secondo, e la stella esplode. Quasi tutto il ferro dell'esplosione nasce come nichel-56 radioattivo.",
		"indizio": "Nasce nel cuore di una stella massiccia, dove la fusione non può andare oltre."},
	"cobalto": {
		"riga": "Un metallo dispari tra il ferro e il nichel: sta in mezzo alla catena che accende una supernova.",
		"testo": "Il cobalto stabile, il cobalto-59, nasce nella parte più interna della materia espulsa, insieme al nichel. Per questo i modelli faticano a farne di più senza fare anche troppo nichel.",
		"indizio": "Nasce nell'esplosione di una stella massiccia, vicino al nucleo."},
	"nichel": {
		"riga": "Il metallo che accende le supernove: il nichel-56 dell'esplosione decade, e la sua luce fa brillare la stella per mesi.",
		"testo": "Il nucleo più stretto di tutti è un nichel, il nichel-62: nemmeno il ferro tiene insieme meglio i suoi protoni e neutroni. Il nichel stabile più comune, il nichel-58, nasce nella fusione del silicio.",
		"indizio": "Nasce nel cuore dell'esplosione di una stella massiccia."},
	"zinco": {
		"riga": "Un metallo che, secondo i modelli, arriva per due strade: dall'esplosione e dai neutroni catturati piano.",
		"contorno": "Pillola rossa o pillola blu? Tutte e due.",
		"testo": "Lo zinco-64 ha una storia lunga: nasce quando brucia l'elio, in parte si distrugge dove brucia il carbonio, e si rifà nell'esplosione. Nelle stelle massicce più piccole, secondo i modelli, viene tutto dall'esplosione.",
		"indizio": "Nasce in una stella massiccia, per due strade diverse."},
	# Il capitolo 2, dal fluoro al bismuto (sessione 7b-3b, da R-COS-1114 a R-COS-1142).
	"fluoro": {
		"riga": "Un elemento raro e fragile: nasce nelle giganti a fine vita, nella stessa sacca dove nascono i neutroni.",
		"testo": "L'azoto-14 cattura un neutrone e, dopo alcuni passaggi, diventa fluoro-19: per questo il fluoro cresce insieme agli elementi pesanti. Ma sopra circa 260 milioni di gradi un nucleo di elio lo trasforma in neon-22.",
		"indizio": "Nasce in una gigante a fine vita, da un azoto che cattura un neutrone."},
	"rame": {
		"riga": "Il primo elemento dopo il nichel: nelle stelle massicce nasce dai semi di ferro, che catturano neutroni uno alla volta.",
		"contorno": "Un anello per domarli tutti.",
		"testo": "Nelle stelle massicce la cattura lenta è debole e si ferma quasi allo stronzio. Secondo alcuni modelli fa gran parte del rame, del gallio, del germanio e dell'arsenico; altri danno il rame alle esplosioni più potenti, ed è ancora discusso.",
		"indizio": "Nasce in una stella massiccia, da un ferro che cattura neutroni."},
	"gallio": {
		"riga": "Un metallo dispari e raro: nelle stelle massicce nasce da uno zinco che cattura un neutrone e poi decade.",
		"testo": "Lo zinco-68 cattura un neutrone e diventa zinco-69, che decade in gallio-69. Il gallio-69 a sua volta ne cattura uno, e in circa 21 minuti diventa germanio-70: la catena va avanti così, un passo alla volta.",
		"indizio": "Nasce in una stella massiccia, un passo dopo lo zinco."},
	"germanio": {
		"riga": "Un metallo raro della stessa catena: il germanio-70, uno dei suoi isotopi, lo fa solo la cattura lenta.",
		"testo": "Il germanio-70 è il passo dopo il gallio-69. Quando i neutroni sono tantissimi, però, lo zinco-69 ne cattura uno prima di decadere: la strada salta il gallio-69, e di germanio-70 ne nasce meno.",
		"indizio": "Nasce in una stella massiccia, due passi dopo lo zinco."},
	"arsenico": {
		"riga": "Un elemento dispari e raro: nelle stelle massicce nasce quando un germanio cattura un neutrone e poi decade.",
		"testo": "Il germanio-74 diventa germanio-75, e quando il flusso di neutroni finisce il germanio-75 rimasto decade in arsenico-75. Poi la strada va avanti: l'arsenico-76 può catturare un altro neutrone o decadere, e da quel bivio dipende l'elemento dopo.",
		"indizio": "Nasce in una stella massiccia, quando i neutroni smettono di arrivare."},
	"rubidio": {
		"riga": "Un metallo dispari che fa da spia: quando ce n'è tanto, la stella che l'ha fatto aveva molti neutroni.",
		"testo": "Il bivio sta in un cripto radioattivo, il cripto-85: con pochi neutroni decade e la strada va verso lo stronzio; con molti ne cattura un altro, e porta al rubidio-87, che ha 50 neutroni e si accumula.",
		"indizio": "Nasce in una stella dove i neutroni sono tanti."},
	"stronzio": {
		"riga": "Il primo picco della cattura lenta: lo stronzio-88 ha 50 neutroni, ne cattura male altri, e la materia si ferma lì.",
		"testo": "Lo fa anche la cattura rapida: è stato riconosciuto nella luce di una kilonova, lo scontro di due stelle di neutroni. Nelle stelle massicce, invece, la cattura lenta debole si ferma quasi qui.",
		"indizio": "Si accumula dove i nuclei catturano neutroni lentamente, a un numero magico."},
	"ittrio": {
		"riga": "Un elemento dispari stretto tra stronzio e zirconio: anche lui sta nel primo picco della cattura lenta.",
		"testo": "È una strettoia: l'ittrio-89 ha 50 neutroni, e ne cattura male un altro. Le stelle massicce, invece, qui arrivano appena: dall'ittrio in su la loro cattura lenta debole conta poco.",
		"indizio": "Si accumula dove i nuclei catturano neutroni lentamente, in mezzo al primo picco."},
	"zirconio": {
		"riga": "Il terzo elemento del primo picco: lo zirconio-90 ha esattamente 50 neutroni, e la cattura lenta lì rallenta.",
		"contorno": "Apriti, sesamo!",
		"testo": "Sulla strada c'è lo zirconio-93, che si dimezza in un milione e mezzo di anni: nella stella si comporta come se fosse stabile. Decade solo dopo, quando la cattura lenta è finita, e fa nascere il niobio.",
		"indizio": "Si accumula dove i nuclei catturano neutroni lentamente, in fondo al primo picco."},
	"niobio": {
		"riga": "Un elemento che nasce in ritardo: la cattura lenta lascia uno zirconio radioattivo, e il niobio arriva quando quello decade.",
		"contorno": "Un mago non è mai in ritardo, né in anticipo.",
		"testo": "Nella cattura lenta passa anche il niobio-95, radioattivo, che decade in molibdeno-95: così la strada arriva al molibdeno. Il niobio di una stella aiuta a capire se gli elementi pesanti li ha fatti lei o li ha ricevuti da una compagna.",
		"indizio": "Nasce dopo la fine della cattura lenta, da un nucleo che decade piano."},
	"molibdeno": {
		"riga": "Un metallo oltre il primo picco che fa da precursore: un suo isotopo radioattivo, decadendo, diventa tecnezio.",
		"testo": "Il molibdeno-98 cattura un neutrone e diventa molibdeno-99, che in 66 ore decade in tecnezio-99. Il molibdeno-92 e il molibdeno-94 la cattura lenta non li fa: le giganti anzi li distruggono, e da dove vengano è ancora discusso.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, appena oltre il primo picco."},
	"tecnezio": {
		"riga": "Il più leggero degli elementi senza un isotopo stabile: ogni suo nucleo, prima o poi, decade.",
		"contorno": "Questo messaggio si autodistruggerà.",
		"testo": "Circa metà delle stelle di tipo S lo mostra: lo fanno da sé. Le altre hanno ricevuto i loro elementi pesanti da una compagna, oggi una nana bianca, e il tecnezio arrivato con loro è già decaduto.",
		"indizio": "Nasce in una gigante che cattura neutroni lentamente, e non dura."},
	"rutenio": {
		"riga": "Un metallo raro oltre il primo picco: nella cattura lenta ci si arriva dal tecnezio, che cattura un neutrone e decade.",
		"testo": "Il tecnezio-99 di solito cattura un neutrone e diventa tecnezio-100, che decade subito in rutenio-100; il rutenio-99 nasce dopo, dal tecnezio-99 rimasto. Questi isotopi, nei grani di polvere stellare dei meteoriti, confermano che le giganti fanno tecnezio.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, dopo un elemento che non dura."},
	"palladio": {
		"riga": "Un metallo raro con un orologio dentro: il palladio-107 si dimezza in 6,5 milioni di anni.",
		"testo": "Il palladio-107 nasce quando il palladio-106 cattura un neutrone, nella cattura lenta e in quella rapida. C'era nel Sistema Solare appena nato: nei meteoriti di ferro si misura quanto ce n'era rispetto al palladio-108.",
		"indizio": "Nasce dove i nuclei catturano neutroni, piano o in fretta, oltre il primo picco."},
	"cadmio": {
		"riga": "Un metallo raro: nella cattura lenta il suo isotopo radioattivo decade in poco più di due giorni, prima di catturare altro.",
		"testo": "Il cadmio-110 lo fa solo la cattura lenta, senza bivi: per questo serve a tarare i modelli. Il cadmio-114 cattura un neutrone e diventa cadmio-115, che in 53 ore decade nell'isotopo più comune dell'indio.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, tra il primo e il secondo picco."},
	"stagno": {
		"riga": "Un metallo tra il primo e il secondo picco: la cattura lenta lo attraversa con un giro lungo, tra catture e decadimenti.",
		"testo": "Lo stagno-116 lo fa solo la cattura lenta. Lo stagno-120 cattura un neutrone e diventa stagno-121, che in 27 ore decade in antimonio-121; da lì, con un'altra cattura e un altro decadimento, la strada arriva al tellurio.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, poco prima del secondo picco."},
	"bario": {
		"riga": "Il secondo picco della cattura lenta: il bario-138 ha 82 neutroni, un numero magico, e lì la materia si accumula.",
		"testo": "Ci sono stelle con molto più bario del normale, le stelle al bario. Non lo fanno da sé: l'hanno ricevuto da una compagna, allora una gigante e oggi una nana bianca, che di solito non si vede: la si ricava dall'orbita.",
		"indizio": "Si accumula dove i nuclei catturano neutroni lentamente, a un secondo numero magico."},
	"lantanio": {
		"riga": "Il primo elemento oltre il secondo picco: il lantanio-139 ha anche lui 82 neutroni, e la cattura lenta ne fa molto.",
		"testo": "Il lantanio-139 cattura un neutrone e diventa lantanio-140, che in 1,7 giorni decade tutto in cerio-140. Qui non ci sono bivi: il lantanio-140 non ha stati eccitati che durano, e la strada va dritta.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, appena oltre il secondo picco."},
	"cerio": {
		"riga": "La via maestra del secondo picco: quando i neutroni sono pochi, la cattura lenta passa proprio da lui.",
		"testo": "Il cerio-140 ha 82 neutroni. Con i pochi neutroni della sacca la strada passa solo per i nuclei con 82 neutroni: cerio-140, praseodimio-141, neodimio-142. Solo nei lampi dell'elio una parte devia, catturando sul cerio-141.",
		"indizio": "Si accumula dove i nuclei catturano neutroni lentamente, nel secondo picco."},
	"praseodimio": {
		"riga": "Un elemento dispari e raro: sulla strada del secondo picco è una tappa obbligata, da cui si passa per forza.",
		"testo": "Il cerio-141 decade in 32 giorni in praseodimio-141. Il praseodimio-141 cattura un neutrone e diventa praseodimio-142, che in 19 ore decade in neodimio-142, un isotopo che fa solo la cattura lenta.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, un passo dopo il cerio."},
	"neodimio": {
		"riga": "Un metallo raro del secondo picco: il neodimio-142 lo fa solo la cattura lenta, perché il cerio-142 lo ripara dalla cattura rapida.",
		"testo": "Più avanti la strada incontra tre bivi: neodimio-147, promezio-147 e promezio-148. Il promezio-147 si dimezza in 2,6 anni: in parte decade, in parte cattura un altro neutrone e fa saltare alla strada un isotopo del samario.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, due passi dopo il cerio."},
	"itterbio": {
		"riga": "Un metallo raro che la cattura lenta attraversa quasi senza scegliere: il 99% della sua strada va da una parte sola.",
		"testo": "L'itterbio-175 si dimezza in 4 giorni, e nella stella fino a tre volte prima: quasi sempre decade in lutezio-175 prima di catturare altro. L'itterbio-176, stabile, ripara dalla cattura rapida il lutezio-176 e l'afnio-176.",
		"indizio": "Nasce in una gigante, a metà strada tra il secondo e il terzo picco."},
	"afnio": {
		"riga": "Un metallo raro dai due stati: l'afnio-180 ha anche uno stato eccitato, che decade per conto suo.",
		"testo": "Un suo isotopo, l'afnio-182, si dimezza in 8,9 milioni di anni: nella stella è quasi stabile, e decade in tungsteno-182 solo dopo. C'era nel Sistema Solare appena nato.",
		"indizio": "Nasce in una gigante, tra il secondo e il terzo picco."},
	"tantalio": {
		"riga": "Un metallo raro: sulla strada della cattura lenta il suo tantalio-182 si dimezza in 115 giorni.",
		"testo": "Ha anche un nucleo eccitato che dura, il tantalio-180m: è il più raro di questo tipo in natura, lo 0,012% del tantalio. Nasce da uno stato eccitato dell'afnio-180, che decade in 5,5 ore.",
		"indizio": "Nasce in una gigante, da un afnio che decade."},
	"tungsteno": {
		"riga": "Un metallo raro, il bivio principale della sua zona: il tungsteno-185 può catturare un neutrone o decadere.",
		"testo": "Il tungsteno-185 si dimezza in 75 giorni, circa 50 nella stella. Nei lampi dell'elio cattura un neutrone, e la strada salta l'osmio-186: quanto osmio-186 nasce dipende da questo bivio.",
		"indizio": "Nasce in una gigante, dove la strada dei neutroni si divide."},
	"mercurio": {
		"riga": "Un metallo pesante che nella stella ha fretta: il mercurio-203 si dimezza in meno di un giorno.",
		"contorno": "È tardi, è tardi, è tardi!",
		"testo": "Il mercurio-203 nasce quando il mercurio-202 cattura un neutrone. Nella stella decade in tallio-203 prima di catturarne un altro: per questo il suo bivio non conta, e la strada va dritta.",
		"indizio": "Nasce in una gigante, poco prima del terzo picco."},
	"tallio": {
		"riga": "Un metallo raro accanto al terzo picco: nei lampi dell'elio quasi tutta la sua strada va in un isotopo solo.",
		"testo": "Il tallio-203 cattura un neutrone e diventa tallio-204, che decade in piombo-204, un isotopo che fa solo la cattura lenta. Sulla Terra il tallio-204 si dimezza in quasi quattro anni; nei lampi dell'elio, in sette giorni.",
		"indizio": "Nasce in una gigante, nei lampi dell'elio, a un passo dal terzo picco."},
	"piombo": {
		"riga": "Il terzo picco e il capolinea della cattura lenta: il piombo-208 ha 126 neutroni, l'ultimo numero magico della strada.",
		"testo": "Nelle stelle povere di metalli i semi di ferro sono pochi, e ogni seme cattura tanti neutroni: la strada supera i primi due picchi e arriva qui. Già con un decimo dei metalli del Sole il piombo-208 diventa il prodotto principale.",
		"indizio": "Si accumula alla fine della strada dei neutroni, in una gigante povera di metalli."},
	"bismuto": {
		"riga": "L'ultimo gradino della cattura lenta: ci si arriva quando il piombo-208 cattura un neutrone. Più in là non si va.",
		"testo": "Se il bismuto-209 cattura un neutrone diventa bismuto-210, e poi polonio-210, che emette un nucleo di elio e torna piombo. Così la cattura lenta gira in tondo, come una ruota.",
		"indizio": "Nasce alla fine della strada dei neutroni, un passo dopo il capolinea."},
	"selenio": {
		"riga": "Un elemento raro che nasce soprattutto dai neutroni catturati a raffica; una parte la fanno le stelle, catturandoli piano.",
		"testo": "Sulla strada lenta c'è il selenio-79: sulla Terra si dimezza in 327.000 anni, ma nel calore della stella decade molto più in fretta. Da quanto in fretta dipende il rapporto tra due isotopi del cripto.",
		"indizio": "Nasce dove i nuclei catturano neutroni, più a raffica che piano."},
	"bromo": {
		"riga": "Un elemento dispari e raro, con due isotopi stabili quasi alla pari: metà e metà, come su una bilancia.",
		"contorno": "Perfettamente bilanciato, come ogni cosa dovrebbe essere.",
		"testo": "Nella cattura lenta il bromo-79 prende un neutrone e diventa bromo-80, che in 18 minuti decade: quasi sempre in cripto-80, una volta su dodici all'indietro, in selenio-80.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica."},
	"cripto": {
		"riga": "Un gas nobile, lo scambio della cattura lenta: secondo quanti neutroni ci sono, manda la strada di qua o di là.",
		"contorno": "Niente kryptonite: è solo un gas nobile.",
		"testo": "Lo scambio è il cripto-85, che nasce in due stati: uno si dimezza in 4,5 ore, l'altro in quasi undici anni. Nei meteoriti il cripto quasi non c'è: è un gas, ed è volato via.",
		"indizio": "Nasce dove i nuclei catturano neutroni, a raffica o piano."},
	"rodio": {
		"riga": "Un metallo raro e prezioso, che nasce quasi tutto dai neutroni catturati a raffica.",
		"testo": "Nella cattura lenta il rodio-103 prende un neutrone e diventa rodio-104, che in 42 secondi decade in palladio-104. Più è veloce quella cattura, più palladio-104 nasce.",
		"indizio": "Nasce quasi tutto dove i nuclei catturano neutroni a raffica."},
	"argento": {
		"riga": "Un metallo prezioso che si riempie piano, come il fondo di una clessidra: una parte arriva da un palladio che decade.",
		"testo": "Il palladio-107 si dimezza in 6,5 milioni di anni e lascia argento-107. Per il resto dell'argento, secondo alcuni modelli, servono esplosioni particolari, come le supernove che girano velocissime: è ancora discusso.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica, e in parte da un altro elemento che decade."},
	"indio": {
		"riga": "Un metallo raro quasi tutto radioattivo: il suo isotopo più comune, l'indio-115, si dimezza in 441.000 miliardi di anni.",
		"testo": "Una volta su un milione, decadendo, libera appena 147 elettronvolt: il meno di tutti i decadimenti beta osservati. Nella cattura lenta, invece, l'indio-115 prende un neutrone e poco dopo diventa stagno-116.",
		"indizio": "Nasce dove i nuclei catturano neutroni, a raffica o piano, tra due picchi."},
	"antimonio": {
		"riga": "Un elemento raro dove la cattura lenta fa scalo, sulla strada che dallo stagno porta al tellurio.",
		"testo": "Ci arriva dallo stagno-121, che decade in 27 ore, e riparte con un'altra cattura: l'antimonio-122 decade in tellurio-122. Nel Sole non lo si vede: la sua sola riga utile è troppo debole, e coperta da altre.",
		"indizio": "Nasce dove i nuclei catturano neutroni, a raffica più che piano."},
	"tellurio": {
		"riga": "Un elemento raro del secondo picco della cattura rapida, con l'isotopo più paziente di tutti, il tellurio-128.",
		"testo": "Il tellurio-128 diventa xeno-128 emettendo due elettroni insieme, ma si dimezza in più di due milioni di miliardi di miliardi di anni: il tempo più lungo misurato. Il tellurio-130 fa lo stesso in meno di mille miliardi di miliardi.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica, nel loro secondo picco."},
	"iodio": {
		"riga": "Il cuore del secondo picco della cattura rapida: quasi tutto lo iodio nasce dai neutroni catturati a raffica.",
		"testo": "La cattura lenta quasi non lo fa: lo iodio-128 che nasce sulla sua strada decade in 25 minuti, quasi sempre in xeno-128. Lo iodio-129, invece, si dimezza in 15,7 milioni di anni.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica, nel mezzo del loro secondo picco."},
	"xeno": {
		"riga": "Un gas nobile e pesante: lo xeno-136, uno dei suoi isotopi, decade emettendo insieme due elettroni.",
		"testo": "Lo xeno-136 si dimezza in circa duemila miliardi di miliardi di anni. Lo xeno-124 fa il contrario: cattura insieme due elettroni del suo atomo e diventa tellurio-124, in circa diecimila miliardi di miliardi.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica; due suoi isotopi solo piano."},
	"cesio": {
		"riga": "Un metallo dispari e raro, un passo prima del secondo picco della cattura lenta, quello del bario.",
		"testo": "La strada ci arriva dallo xeno-133, che decade in cinque giorni. Poi il cesio-134 fa da bivio nei lampi dell'elio, e il cesio-135, che si dimezza in 2,3 milioni di anni, diventa bario solo a stella finita.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica, e un po' piano, alle porte del secondo picco."},
	"samario": {
		"riga": "Un metallo raro che fa da orologio: il samario-147 decade in neodimio, e ne resta metà dopo 107 miliardi di anni.",
		"testo": "Dal neodimio-143 che lascia si legge l'età di meteoriti e rocce antiche. Sulla strada lenta, invece, il samario-151 fa da bivio: nella stella si dimezza in pochi anni, non nei 90 della Terra.",
		"indizio": "Nasce dove i nuclei catturano neutroni, più a raffica che piano, tra i lantanidi."},
	"europio": {
		"riga": "Il metro della cattura rapida: quasi tutto l'europio nasce dai neutroni catturati a raffica, e nelle stelle lo si misura bene.",
		"testo": "Le fusioni di stelle di neutroni, da sole, non bastano a spiegare l'europio delle stelle: secondo alcuni modelli ne fanno anche supernove che girano velocissime. È ancora discusso.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica."},
	"gadolinio": {
		"riga": "Un metallo raro con un isotopo che dorme: il gadolinio-152 decade, ma ne resta metà dopo 108.000 miliardi di anni.",
		"testo": "Il gadolinio-152 e il gadolinio-154 li fa solo la cattura lenta. Al primo ci si arriva da un europio-152, che nella stella decade in poche ore; quanto ne nasce dipende da due bivi, il samario-151 e l'europio-154.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica, tra i lantanidi."},
	"terbio": {
		"riga": "Un metallo dispari e raro dei lantanidi, una briciola: quasi tutto nasce dai neutroni catturati a raffica.",
		"testo": "Sulla strada lenta ci si arriva da un gadolinio-159, che decade in 18 ore. Subito dopo c'è il terbio-160, che si dimezza in 72 giorni: nella stella decade invece di catturare altro, e la strada arriva al disprosio-160.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica, tra i lantanidi."},
	"disprosio": {
		"riga": "Un metallo raro dei lantanidi, con un isotopo stabile sulla Terra che dentro una stella smette di esserlo.",
		"testo": "Nei lampi dell'elio il disprosio-163 diventa instabile e decade in olmio-163. Da lì, con una cattura e un decadimento, la strada arriva all'erbio-164, un nucleo ricco di protoni.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica; un suo isotopo solo piano."},
	"olmio": {
		"riga": "Un metallo dispari e raro dei lantanidi: quasi tutto l'olmio nasce dai neutroni catturati a raffica.",
		"testo": "Nella cattura lenta l'olmio-165 nasce dal disprosio-165, che decade in poco più di due ore. Per sapere quanto ne fa basta guardare il disprosio-164: i due vanno di pari passo.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica."},
	"erbio": {
		"riga": "Un metallo raro dei lantanidi che nasce in tre modi: con neutroni a raffica, con neutroni piano, e un poco senza.",
		"testo": "L'erbio-164 è un nucleo ricco di protoni, di quelli che le catture di neutroni di solito saltano. Eppure, secondo i modelli, quasi nove decimi li fa la cattura lenta, passando da un disprosio che nella stella decade.",
		"indizio": "Nasce dove i nuclei catturano neutroni, e un poco per un'altra strada."},
	"tulio": {
		"riga": "Un metallo dispari tra i più rari dei lantanidi, che nasce quasi tutto dai neutroni catturati a raffica.",
		"testo": "Nella cattura lenta ci si arriva dall'erbio-169, che decade in nove giorni. Poi il tulio-170 fa da bivio: si dimezza in 129 giorni, e se cattura un neutrone o decade cambia quanto itterbio-170 nasce.",
		"indizio": "Nasce quasi tutto dove i nuclei catturano neutroni a raffica, verso la fine dei lantanidi."},
	"lutezio": {
		"riga": "L'ultimo dei lantanidi: il suo isotopo più raro, il lutezio-176, decade in afnio e si dimezza in 37,6 miliardi di anni.",
		"testo": "Nella stella il calore lo fa decadere molto più in fretta, passando da un suo stato eccitato: per questo quanto ne resta fa da termometro della cattura lenta.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica, alla fine dei lantanidi."},
	"renio": {
		"riga": "Un metallo tra i più rari, quasi tutto radioattivo: il renio-187, il suo isotopo più comune, decade piano in osmio.",
		"testo": "La cattura lenta ci arriva dal tungsteno-185, il bivio della zona, quando decade. Il renio-187 si dimezza in 43 miliardi di anni: l'osmio-187 che lascia fa da orologio, per i meteoriti e per la Galassia.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica."},
	"osmio": {
		"riga": "Un metallo raro e pesante del terzo picco della cattura rapida: nel Sistema Solare ce n'è quasi quanto di iridio.",
		"contorno": "Specchio, specchio delle mie brame…",
		"testo": "Sulla strada lenta l'osmio-191 decade in 15 giorni in iridio-191, e fa da bivio. L'osmio-184, il più raro, forse decade anche lui: lo dice una misura sola, che aspetta una conferma.",
		"indizio": "Nasce quasi tutto dove i nuclei catturano neutroni a raffica, nel loro terzo picco."},
	"iridio": {
		"riga": "Il più rapido dei rapidi: quasi tutto l'iridio nasce dai neutroni catturati a raffica, più di ogni altro elemento stabile.",
		"testo": "Sulla strada lenta c'è l'iridio-192, che si dimezza in 74 giorni, 55 nella stella: da lui dipende quanto platino-192 nasce. Secondo un modello, l'iridio lo fanno anche supernove che girano velocissime.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica, nel loro terzo picco."},
	"platino": {
		"riga": "La vetta del terzo picco della cattura rapida, quello di oro e platino: nel Sole è il più abbondante dei due.",
		"testo": "Nella cattura rapida il terzo picco sta quasi sempre nello stesso rapporto con il secondo e con i lantanidi: da una stella all'altra cambia solo il primo picco. Il platino-190, il più raro, si dimezza in 500 miliardi di anni.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica, in cima al loro terzo picco."},
	"oro": {
		"riga": "Il metallo dell'enigma: nasce quasi tutto dai neutroni catturati a raffica, ma dove, di preciso, non si sa ancora.",
		"contorno": "Elementare, Watson. Anzi, no.",
		"testo": "I modelli della Galassia, scontri di stelle di neutroni compresi, ne fanno circa cinque volte troppo poco. Quel poco che fa la cattura lenta arriva dal platino-197, che in venti ore decade in oro-197.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica, in un posto ancora da trovare."},
	"torio": {
		"riga": "Un metallo radioattivo che resiste: il torio-232 si dimezza in 14 miliardi di anni.",
		"contorno": "Ne resterà soltanto uno.",
		"testo": "Decadendo diventa piombo-208, dopo aver lasciato per strada sei nuclei di elio. Tra il bismuto e l'uranio è l'unico elemento rimasto dalla nascita del Sistema Solare.",
		"indizio": "Nasce solo dove i nuclei catturano neutroni a raffica, e resiste."},
	"uranio": {
		"riga": "Un metallo radioattivo e pesante, con nuclei così grossi che a volte si spezzano da soli.",
		"testo": "Di solito l'uranio-238 decade emettendo un nucleo di elio, e in fondo alla catena diventa piombo-206. Ma a volte si spezza in due: così, nei minerali di uranio, nasce un po' di tecnezio.",
		"indizio": "Nasce solo dove i nuclei catturano neutroni a raffica, e decade piano."},
	"plutonio": {
		"riga": "Un metallo radioattivo nato nelle stelle, che sulla Terra non è durato: quello delle origini è decaduto da tempo.",
		"testo": "Nei meteoriti si legge che, alla nascita del Sistema Solare, il plutonio-244 era circa sette millesimi dell'uranio-238. Oggi un po' di plutonio nasce ancora nei minerali di uranio, quando l'uranio-238 cattura un neutrone.",
		"indizio": "Nasce solo dove i nuclei catturano neutroni a raffica, e non dura."},
	# Il capitolo 6, gli elementi che nascono dalla fissione e dalle catene di uranio e torio nella run del Sole
	# (sessione 7b-4, da R-COS-1171 a R-COS-1178).
	"promezio": {
		"riga": "Un lantanide senza nessun isotopo stabile: sulla Terra ne nasce un poco quando l'uranio si spezza da solo.",
		"testo": "Quando l'uranio-238 si spezza da solo, circa una volta su venti tra i frammenti c'è un promezio-147. In 2,6 anni ne resta metà, e diventa samario: per questo nei minerali di uranio il promezio è solo una traccia.",
		"indizio": "Nasce quando un nucleo pesante si spezza da solo."},
	"polonio": {
		"riga": "Un elemento radioattivo che nelle catene di uranio e torio compare più volte, e ogni volta porta la strada al piombo.",
		"testo": "Il polonio-210, l'ultimo passo della catena dell'uranio-238, si dimezza in 138 giorni e diventa piombo-206. Gli altri isotopi del polonio delle catene durano molto meno: il polonio-218, appena nato dal radon, si dimezza in tre minuti.",
		"indizio": "Nasce quasi in fondo a una catena di nuclei che decadono."},
	"astato": {
		"riga": "Un alogeno fugace: nelle catene i suoi nuclei si dimezzano in un tempo da un decimo di millisecondo a 56 secondi.",
		"contorno": "Carpe diem. Anzi, carpe secundum.",
		"testo": "Nasce solo dai rami più sottili delle catene: il polonio-218 diventa astato due volte ogni diecimila, il francio-223 sei volte ogni centomila. Il suo isotopo più duraturo, l'astato-210, si dimezza in 8 ore, ma in natura non c'è.",
		"indizio": "Nasce per un attimo, da un ramo sottile di una catena."},
	"radon": {
		"riga": "Un gas nobile radioattivo: ognuna delle tre catene di uranio e torio ne ha uno suo, che decade in polonio.",
		"testo": "Il radon-222 della catena dell'uranio-238 si dimezza in 3,8 giorni, il radon-220 del torio in 56 secondi, il radon-219 dell'uranio-235 in 4. Essendo un gas, può uscire dalla roccia e dal suolo in cui è nato.",
		"indizio": "Nasce quando il radio decade, in tutte e tre le catene."},
	"francio": {
		"riga": "Il più pesante dei metalli alcalini: nelle catene c'è il francio-223, che si dimezza in 22 minuti.",
		"testo": "Nasce da un ramo laterale: l'attinio-227 diventa francio poco più di una volta su cento. Quasi tutto il francio-223 decade poi in radio-223, e la strada torna su quella principale della catena.",
		"indizio": "Nasce di rado, da un ramo laterale di una catena."},
	"radio": {
		"riga": "Un metallo radioattivo delle catene di uranio e torio: il radio-226 si dimezza in 1.600 anni e diventa radon.",
		"testo": "Ogni catena ne ha almeno uno: il radio-226 dell'uranio-238, il radio-223 dell'uranio-235, il radio-228 e il radio-224 del torio. Il radio-228 fa eccezione: invece di emettere un nucleo di elio, con un decadimento beta diventa attinio.",
		"indizio": "Nasce a metà di una catena, e ci resta per secoli."},
	"attinio": {
		"riga": "Un metallo radioattivo della catena dell'uranio-235: l'attinio-227 si dimezza in 21,8 anni, e qui la strada si divide.",
		"contorno": "Sliding Doors, versione nucleare.",
		"testo": "Quasi 99 volte su cento l'attinio-227, con un decadimento beta, diventa torio-227; poco più di una volta emette un nucleo di elio e diventa francio-223. Le due strade si ritrovano subito dopo, nel radio-223.",
		"indizio": "Nasce a metà di una catena, dove la strada si divide."},
	"protoattinio": {
		"riga": "Un metallo radioattivo: il protoattinio-231 si dimezza in 32.570 anni, più di ogni altro elemento che nasce solo dalle catene.",
		"testo": "Nasce quando un torio della catena fa un decadimento beta. Nella catena dell'uranio-235 è il protoattinio-231, che diventa attinio; in quella dell'uranio-238 è il protoattinio-234, che in un attimo torna uranio, l'uranio-234.",
		"indizio": "Nasce a metà di una catena, quando un torio decade."},
}
