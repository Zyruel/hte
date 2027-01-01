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
		"testo": "I nuclei di idrogeno si respingono, perché hanno la stessa carica elettrica. Ma nel cuore di una stella fa caldissimo, e caldo vuol dire che corrono: rarissime volte due arrivano così vicini da restare attaccati. Attaccandosi liberano energia, ed è quella che fa brillare il Sole.",
		"indizio": "C'era prima di ogni stella: è uscito dal Big Bang."},
	"elio": {
		"riga": "La cenere che lascia l'idrogeno quando brucia: dopo di lui, è l'elemento più comune dell'universo.",
		"testo": "Due protoni e due neutroni insieme sono legati strettissimi: quasi tutto l'idrogeno che si unisce finisce nell'elio, e lì si ferma. Per unire anche l'elio serve molto più caldo: la stella deve finire l'idrogeno del cuore, stringersi e arrivare a circa cento milioni di gradi.",
		"indizio": "Lo lasciò il Big Bang, e lo lascia ogni stella che brucia idrogeno."},
	"litio": {
		"riga": "Il più fragile degli elementi leggeri: dentro una stella si distrugge già a pochi milioni di gradi.",
		"testo": "Il suo nucleo è fragile: già a due milioni e mezzo di gradi un protone che lo colpisce lo spezza in due nuclei di elio. Per questo nelle stelle si perde facilmente: il Sole ne ha circa 150 volte meno dei meteoriti, nati insieme a lui.",
		"indizio": "Ne lasciò un poco il Big Bang; poi lo rifanno, a fatica, i raggi cosmici e le stelle."},
	"berillio": {
		"riga": "Un elemento leggero che le stelle non sanno fare: nasce nello spazio, quando un nucleo più grande va in pezzi.",
		"contorno": "Come i Fantastici Quattro: tutto merito dei raggi cosmici.",
		"testo": "Un raggio cosmico è un nucleo velocissimo che attraversa lo spazio. Quando colpisce un carbonio o un ossigeno lo spezza, e il berillio è una delle schegge. Le stelle non lo fanno, lo consumano: brucia già a circa tre milioni e mezzo di gradi.",
		"indizio": "Non lo fa nessuna stella: nasce da un nucleo andato in pezzi."},
	"boro": {
		"riga": "La più comune delle tre schegge leggere che nascono quando un raggio cosmico spezza un nucleo più grande.",
		"contorno": "Un altro frammento di Triforza.",
		"testo": "Come il berillio e quasi tutto il litio-6, non viene dal fuoco delle stelle: quasi sempre è un pezzo di un nucleo più grande, rotto da un raggio cosmico nello spazio. Tra queste schegge è la più comune: nel Sole c'è circa venti volte più boro che berillio.",
		"indizio": "Una scheggia: nasce da un nucleo andato in pezzi, come il berillio."},
	"carbonio": {
		"riga": "Nasce dall'elio nel cuore delle stelle: nel Sole è il quarto elemento, dopo idrogeno, elio e ossigeno.",
		"testo": "Due nuclei di elio che si uniscono si rompono quasi subito. Per fare il carbonio un terzo deve arrivare proprio in quell'attimo: succede di rado, e solo dove fa caldissimo e l'elio è fitto. Senza questo incontro non ci sarebbe il carbonio, e nemmeno noi.",
		"indizio": "Nasce dalla cenere dell'idrogeno, quando una stella comincia a bruciarla."},
	"azoto": {
		"riga": "Si accumula nelle stelle che usano il carbonio per trasformare l'idrogeno in elio.",
		"testo": "Nelle stelle parecchio più grandi del Sole è il carbonio ad aiutare l'idrogeno a diventare elio: prende un protone alla volta, cambia, e alla fine torna carbonio. Lungo il giro il passo più lento è quello dell'azoto: la materia aspetta lì, e di azoto se ne accumula.",
		"indizio": "Lo lascia indietro un ciclo che brucia idrogeno."},
	"ossigeno": {
		"riga": "Il terzo elemento del Sole, dopo idrogeno ed elio: nasce dall'elio, nelle stelle, subito dopo il carbonio.",
		"contorno": "Il ritorno del re.",
		"testo": "Quando una stella ha fatto abbastanza carbonio, un altro nucleo di elio può unirsi a lui: sei protoni più due fanno otto, ed è ossigeno. Nel Sole è il terzo elemento più comune, dopo idrogeno ed elio, e lo spargono soprattutto le stelle grandi quando esplodono.",
		"indizio": "Nasce nel cuore di una stella che brucia elio."},
	"neon": {
		"riga": "La cenere del carbonio: in una stella grande diventa il combustibile del turno dopo.",
		"testo": "Quando due nuclei di carbonio si uniscono hanno troppa energia per restare interi. Circa metà delle volte buttano fuori un nucleo di elio, e quello che resta è neon. Poi tocca a lui fare da combustibile: in una stella molto grande dura circa un anno o meno.",
		"indizio": "Nasce quando una stella massiccia brucia il carbonio."},
	"sodio": {
		"riga": "Un elemento più raro dei suoi vicini: nasce quando due nuclei di carbonio si uniscono, insieme al neon.",
		"testo": "Quando due nuclei di carbonio si uniscono, circa metà delle volte buttano fuori un protone solo: quello che resta è sodio. Ha undici protoni, un numero dispari: uno resta senza coppia, il nucleo è legato un po' meno, e il sodio è più raro dei suoi vicini pari.",
		"indizio": "Nasce dove una stella massiccia brucia il carbonio, accanto al neon."},
	"magnesio": {
		"riga": "La cenere del neon: con ossigeno, silicio e ferro è uno dei mattoni dei pianeti di roccia.",
		"contorno": "Un blocco alla volta, come in Minecraft.",
		"testo": "Nel cuore di una stella grande fa così caldo che la luce rompe i nuclei di neon e ne stacca un nucleo di elio. Quel pezzo si unisce a un altro neon: dieci protoni più due fanno dodici, ed è magnesio. Oggi è nelle rocce sotto i tuoi piedi.",
		"indizio": "Nasce quando una stella massiccia brucia il neon."},
	"alluminio": {
		"riga": "Nasce insieme al magnesio nelle stelle grandi, ed era già nei primi solidi del Sistema Solare.",
		"contorno": "Un granello delle Sabbie del Tempo.",
		"testo": "Può nascere quando un magnesio prende un protone in più. Nel Sistema Solare appena nato ce n'era anche una forma radioattiva: cambiando liberava calore, abbastanza da fondere dall'interno i primi corpi rocciosi.",
		"indizio": "Nasce dove una stella massiccia brucia il carbonio."},
	"silicio": {
		"riga": "Nasce dall'ossigeno, ed è l'ultimo combustibile: quando brucia lui, la stella arriva al ferro.",
		"testo": "Nasce soprattutto quando due nuclei di ossigeno si uniscono e buttano fuori un nucleo di elio. È l'ultimo combustibile di una stella grande, e finisce in fretta: in una molto grande l'idrogeno basta per milioni di anni, il silicio per circa un giorno.",
		"indizio": "Nasce quando una stella massiccia brucia l'ossigeno."},
	"fosforo": {
		"riga": "Un elemento raro, con un numero dispari di protoni: lo fanno le stelle grandi, attorno al loro cuore.",
		"testo": "Può nascere quando un silicio prende un neutrone, che poi diventa un protone, nelle stelle grandi, che esplodendo lo spargono. Nel Sole ce n'è circa cento volte meno del silicio. È raro ma prezioso: tiene insieme il DNA, anche il tuo.",
		"indizio": "Nasce negli strati di una stella massiccia che bruciano carbonio e neon."},
	"zolfo": {
		"riga": "Con il silicio, è la cenere più abbondante che l'ossigeno lascia nel cuore di una stella grande.",
		"testo": "Quando il cuore di una stella grande è di silicio, i nuclei crescono a scalini: a ogni scalino si unisce un nucleo di elio. Silicio più elio fa zolfo, zolfo più elio fa argon, poi calcio, e si sale così fino al nichel.",
		"indizio": "Nasce quando una stella massiccia brucia l'ossigeno."},
	"cloro": {
		"riga": "Un elemento raro: ne nasce poco, tra le ceneri di una stella grande.",
		"testo": "Gli atomi di uno stesso elemento hanno sempre gli stessi protoni, ma non sempre gli stessi neutroni. Il cloro ha 17 protoni e due forme stabili: tre atomi su quattro hanno 18 neutroni, uno su quattro ne ha 20. È cloro in tutti e due i casi.",
		"indizio": "Nasce in poche tracce tra le ceneri di una stella massiccia."},
	"argon": {
		"riga": "Un gas che nasce due volte: nelle stelle grandi, e poi da un potassio che un poco alla volta cambia.",
		"contorno": "Si vive solo due volte.",
		"testo": "Quasi una parte su cento dell'aria che respiri è argon. Quasi tutto viene dalle rocce: dentro c'è un potassio radioattivo, che un poco alla volta diventa argon. Essendo un gas, esce. L'argon fatto dalle stelle è più leggero, e nell'aria quasi non c'è.",
		"indizio": "Nasce tra le ceneri di una stella massiccia, e di nuovo da un elemento che decade."},
	"potassio": {
		"riga": "Un metallo con una piccola parte radioattiva, che cambia piano: in 1,25 miliardi di anni ne resta metà.",
		"contorno": "Tic tac, tic tac.",
		"testo": "Poco più di un atomo di potassio su diecimila è radioattivo: prima o poi cambia, e diventa calcio o argon. È così anche per il potassio che hai nel corpo: lì dentro ogni secondo ne cambiano qualche migliaio, da sempre.",
		"indizio": "Nasce nell'esplosione di una stella massiccia, tra le ceneri dell'ossigeno."},
	"calcio": {
		"riga": "Un elemento comune: nasce soprattutto quando esplode una stella grande, ed è nelle tue ossa.",
		"contorno": "Ricordati chi sei.",
		"testo": "Un argon più un nucleo di elio fa calcio: venti protoni e venti neutroni. Sia i protoni sia i neutroni si dispongono a gruppi, e a venti un gruppo è completo: il nucleo è molto stabile. Quello delle tue ossa viene soprattutto da stelle esplose.",
		"indizio": "Nasce tra le ceneri dell'ossigeno di una stella massiccia."},
	"scandio": {
		"riga": "Un elemento raro, tra il calcio e il titanio: nelle esplosioni delle stelle è solo di passaggio.",
		"contorno": "Heimdall, apri il Bifröst!",
		"testo": "Nella parte più calda di una stella che esplode nascono soprattutto due gruppi di nuclei: attorno al calcio e attorno al ferro. Lo scandio sta sulla strada tra i due, e ne resta poco. I calcoli però ne prevedono ancora meno di quanto se ne vede: non si sa perché.",
		"indizio": "Nasce nell'esplosione di una stella massiccia."},
	"titanio": {
		"riga": "Un elemento che nasce quasi tutto travestito: esce dall'esplosione come cromo, e diventa titanio dopo.",
		"contorno": "Ditto usa Trasformazione!",
		"testo": "Gran parte del titanio esce dall'esplosione di una stella come un altro elemento, il cromo. Quel cromo ha pochi neutroni per i suoi protoni, e non regge: uno alla volta, due protoni diventano neutroni, e in qualche settimana è titanio. Un elemento può nascere anche così.",
		"indizio": "Nasce nell'esplosione di una stella massiccia, sotto un altro nome."},
	"vanadio": {
		"riga": "Un elemento raro che nasce con un altro nome: esce dall'esplosione come manganese, e cambia dopo.",
		"testo": "Che elemento è lo decide il numero dei protoni. L'esplosione fa un manganese, che ne ha 25. Uno alla volta, due protoni diventano neutroni: ne restano 23, e lo stesso nucleo adesso è vanadio.",
		"indizio": "Esce dall'esplosione di una stella massiccia come un altro elemento, e poi cambia."},
	"cromo": {
		"riga": "Un metallo del gruppo del ferro, nato nell'esplosione dove il silicio non finisce di bruciare.",
		"testo": "Quando una stella esplode, il caldo dura troppo poco perché tutto il silicio arrivi fino in fondo. Una parte si ferma prima, in un ferro con pochi neutroni: poi due suoi protoni diventano neutroni, ed è così che nasce il cromo più comune.",
		"indizio": "Nasce nell'esplosione di una stella, dove il silicio brucia a metà."},
	"manganese": {
		"riga": "Un metallo dispari del gruppo del ferro: le nane bianche che esplodono ne fanno più di ogni altra esplosione.",
		"testo": "Le stelle esplodono in due modi: crolla il cuore di una stella grande, oppure salta in aria una nana bianca. Rispetto al ferro, le nane bianche fanno più manganese. Così, misurandolo nella luce di una stella, si capisce quali esplosioni ci sono state prima di lei.",
		"indizio": "Nasce nelle esplosioni delle stelle, dove il silicio brucia a metà."},
	"ferro": {
		"riga": "L'ultima cenere: il suo nucleo è tra i più stretti di tutti, e nel cuore delle grandi stelle la fusione finisce qui.",
		"contorno": "Fin qui, e non oltre!",
		"testo": "Quando nuclei piccoli si uniscono esce energia, e l'energia pesa: uniti sono un po' più leggeri. Il ferro è in fondo a questa strada: andando oltre, una stella non ricava più energia per reggersi. Quando il suo cuore di ferro diventa troppo pesante, crolla.",
		"indizio": "Nasce nel cuore di una stella massiccia, dove la fusione non può andare oltre."},
	"cobalto": {
		"riga": "Un metallo tra il ferro e il nichel, con un numero dispari di protoni.",
		"testo": "Il cobalto che dura ha una forma sola: 27 protoni e 32 neutroni. Quando una stella esplode ne nasce anche un'altra, radioattiva: per mesi è lei a tenere accesa la luce dell'esplosione, mentre diventa ferro.",
		"indizio": "Nasce nell'esplosione di una stella massiccia, vicino al nucleo."},
	"nichel": {
		"riga": "Il metallo che accende le supernove: quello dell'esplosione è radioattivo, e la sua energia le fa brillare per mesi.",
		"testo": "Quando una stella esplode, dalla parte più interna esce molto nichel radioattivo. Cambiando libera energia, prima lui e poi il cobalto che ne nasce: è questa energia a tenere accesa l'esplosione per mesi. Il nichel delle monete è di altre forme, stabili.",
		"indizio": "Nasce nel cuore dell'esplosione di una stella massiccia."},
	"zinco": {
		"riga": "Un metallo al confine: in parte nasce ancora dalle esplosioni, in parte un neutrone alla volta.",
		"contorno": "Pillola rossa o pillola blu? Tutte e due.",
		"testo": "Fino al ferro i nuclei crescono soprattutto unendosi tra loro. Lo zinco sta appena oltre, al confine: secondo i modelli una parte nasce nelle esplosioni delle stelle grandi, e una parte in un altro modo, aggiungendo un neutrone alla volta.",
		"indizio": "Nasce in una stella massiccia, per due strade diverse."},
	# Il capitolo 2, dal fluoro al bismuto (sessione 7b-3b, da R-COS-1114 a R-COS-1142).
	"fluoro": {
		"riga": "Un elemento raro e fragile: dentro una stella è più facile distruggerlo che farlo.",
		"testo": "Può nascere quando un azoto prende un nucleo di elio. Ma dentro una stella è fragile: un protone o un altro nucleo di elio lo trasformano facilmente in qualcos'altro. Ne resta poco, e quali stelle ne facciano di più è ancora discusso.",
		"indizio": "Nasce in una gigante a fine vita, da un azoto che cattura un neutrone."},
	"rame": {
		"riga": "Un metallo oltre il ferro: da qui in poi molti nuclei crescono prendendo neutroni.",
		"contorno": "Un anello per domarli tutti.",
		"testo": "Oltre il ferro unire due nuclei è sempre più difficile: hanno tanti protoni, e si respingono troppo. Un neutrone invece non ha carica elettrica: nessuno lo respinge, ed entra anche piano. Secondo molti modelli il rame nasce in gran parte così, un neutrone alla volta.",
		"indizio": "Nasce in una stella massiccia, da un ferro che cattura neutroni."},
	"gallio": {
		"riga": "Un metallo raro, un passo dopo lo zinco: nasce quando uno zinco prende un neutrone e poi cambia.",
		"testo": "Come fa un neutrone in più a creare un elemento nuovo? Certi nuclei, preso un neutrone, ne hanno troppi, e uno si trasforma in protone. Uno zinco ha 30 protoni: prende un neutrone, cambia, e i protoni diventano 31. Adesso è gallio.",
		"indizio": "Nasce in una stella massiccia, un passo dopo lo zinco."},
	"germanio": {
		"riga": "Un metallo raro, un passo dopo il gallio, sulla strada dei neutroni presi uno alla volta.",
		"testo": "Nelle stelle molto grandi i nuclei pesanti crescono un passo alla volta: arriva un neutrone, ogni tanto uno diventa protone, e si sale di un elemento. Dal gallio al germanio il cambio richiede circa venti minuti; tra un neutrone e il successivo possono passare anni.",
		"indizio": "Nasce in una stella massiccia, due passi dopo lo zinco."},
	"arsenico": {
		"riga": "Un elemento raro, un passo dopo il germanio, con un numero dispari di protoni.",
		"testo": "Quando un nucleo prende un neutrone e diventa instabile comincia una gara: cambierà da solo, o prima arriverà un altro neutrone? Da chi vince dipende quale elemento nasce. L'arsenico nasce quando un germanio fa in tempo a cambiare.",
		"indizio": "Nasce in una stella massiccia, quando i neutroni smettono di arrivare."},
	"rubidio": {
		"riga": "Un metallo che fa da spia: quando ce n'è tanto, la stella che l'ha fatto aveva molti neutroni.",
		"testo": "Il rubidio dice quanti neutroni c'erano nella stella che l'ha fatto. Se sono pochi, un cripto instabile cambia prima che ne arrivi un altro, e la strada va verso lo stronzio. Se sono tanti, il neutrone arriva in tempo, e nasce più rubidio.",
		"indizio": "Nasce in una stella dove i neutroni sono tanti."},
	"stronzio": {
		"riga": "Un metallo che nelle stelle giganti si accumula, perché il suo nucleo quasi non prende altri neutroni.",
		"testo": "In un nucleo i neutroni si dispongono a gruppi. A 50 un gruppo è completo, e quello dopo entra di rado: i nuclei arrivati lì si accumulano. Lo stronzio più comune ne ha proprio 50. Lo si è visto nascere anche nello scontro di due stelle di neutroni.",
		"indizio": "Si accumula dove i nuclei catturano neutroni lentamente, a un numero magico."},
	"ittrio": {
		"riga": "Un metallo tra lo stronzio e lo zirconio: come loro si accumula nelle stelle giganti.",
		"testo": "Ha 50 neutroni, un gruppo completo: quasi non ne prende altri, e nelle stelle giganti si accumula. È anche la sua sola forma stabile: con un neutrone in più o in meno il nucleo non dura, e prima o poi diventa un altro elemento.",
		"indizio": "Si accumula dove i nuclei catturano neutroni lentamente, in mezzo al primo picco."},
	"zirconio": {
		"riga": "Un metallo che si accumula nelle stelle giganti: il suo tipo più comune ha esattamente 50 neutroni.",
		"contorno": "Apriti, sesamo!",
		"testo": "Instabile non vuol dire che cambia subito. Nelle stelle giganti nasce uno zirconio che si dimezza in circa un milione e seicentomila anni: per i neutroni che arrivano nel frattempo è come se fosse stabile. Cambierà molto dopo, e diventerà niobio.",
		"indizio": "Si accumula dove i nuclei catturano neutroni lentamente, in fondo al primo picco."},
	"niobio": {
		"riga": "Un elemento che nasce in ritardo: prima è uno zirconio, che cambia dopo milioni di anni.",
		"contorno": "Un mago non è mai in ritardo, né in anticipo.",
		"testo": "La stella fa prima uno zirconio instabile, che diventa niobio solo dopo milioni di anni. Così, se in una stella abbondano gli elementi pesanti ma non il niobio, li sta facendo lei adesso. Se abbonda anche il niobio, li ha ricevuti tempo fa da una compagna.",
		"indizio": "Nasce dopo la fine della cattura lenta, da un nucleo che decade piano."},
	"molibdeno": {
		"riga": "Un metallo con molte forme, nate in modi diversi: di due non si sa ancora l'origine.",
		"testo": "Le sue forme sono nate per strade diverse: alcune prendendo un neutrone alla volta, altre a raffica. Le due più leggere non si fanno in nessuno dei due modi, eppure ci sono: da dove vengano è ancora discusso.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, appena oltre il primo picco."},
	"tecnezio": {
		"riga": "Il più leggero degli elementi che non durano: ogni suo nucleo, prima o poi, diventa qualcos'altro.",
		"contorno": "Questo messaggio si autodistruggerà.",
		"testo": "È l'elemento più leggero senza nessuna forma stabile. Se ce n'era quando nacque la Terra, è sparito da tempo: il primo che abbiamo visto lo abbiamo fatto noi, e il suo nome vuol dire artificiale. Le stelle giganti, però, ne fanno ancora.",
		"indizio": "Nasce in una gigante che cattura neutroni lentamente, e non dura."},
	"rutenio": {
		"riga": "Un metallo raro: una parte di una sua forma, quando è nata, era tecnezio.",
		"testo": "Una sua forma è la traccia di un elemento sparito: era tecnezio, e cambiando è diventata rutenio. La si trova in granelli usciti da stelle giganti e arrivati fin qui dentro i meteoriti. È la conferma che quelle stelle facevano tecnezio.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, dopo un elemento che non dura."},
	"palladio": {
		"riga": "Un metallo raro con un orologio dentro: di un suo tipo ne resta metà dopo 6,5 milioni di anni.",
		"testo": "Una sua forma si dimezza in 6,5 milioni di anni e diventa argento. Quando nacque il Sistema Solare ce n'era ancora: nei meteoriti di ferro è rimasto l'argento che ha lasciato. Da quanto ce n'è si ricava quando quel ferro si è raffreddato.",
		"indizio": "Nasce dove i nuclei catturano neutroni, piano o in fretta, oltre il primo picco."},
	"cadmio": {
		"riga": "Un metallo raro: una sua forma nasce solo dai neutroni presi uno alla volta.",
		"testo": "I neutroni possono arrivare a un nucleo uno alla volta oppure a raffica. Una forma del cadmio nasce solo nel primo modo, perché nell'altro un nucleo stabile le sbarra la strada. Per questo è preziosa: mostra che cosa fa il modo lento da solo.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, tra il primo e il secondo picco."},
	"stagno": {
		"riga": "Un metallo con dieci forme stabili: nessun altro elemento ne ha così tante.",
		"testo": "Ha dieci forme stabili, più di ogni altro elemento: stessi protoni, neutroni diversi. Il motivo sono i suoi 50 protoni. Anche i protoni si dispongono a gruppi, e a 50 un gruppo è completo: il nucleo regge bene con tanti numeri diversi di neutroni.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, poco prima del secondo picco."},
	"bario": {
		"riga": "Un metallo che si accumula nelle stelle giganti: il suo tipo più comune ha 82 neutroni, un gruppo completo.",
		"testo": "A 82 neutroni si completa un gruppo, e il bario più comune ne ha proprio 82: quasi non ne prende altri, e si accumula. Certe stelle ne hanno moltissimo senza averlo fatto: gliel'ha passato una compagna, che oggi è una nana bianca difficile da vedere.",
		"indizio": "Si accumula dove i nuclei catturano neutroni lentamente, a un secondo numero magico."},
	"lantanio": {
		"riga": "Un metallo con 82 neutroni, un gruppo completo: le stelle giganti ne fanno molto.",
		"testo": "Ha 82 neutroni, un gruppo completo, e quindi si accumula. Se prende un neutrone in più, in meno di due giorni cambia, sempre nello stesso modo, e diventa cerio. È un tratto di strada senza bivi: si passa solo da lì.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, appena oltre il secondo picco."},
	"cerio": {
		"riga": "Una terra rara che non è rara: nella crosta della Terra ce n'è circa quanto il rame.",
		"testo": "Lo chiamano terra rara, ma nella crosta terrestre ce n'è circa quanto il rame. Il suo nucleo più comune ha 82 neutroni, un gruppo completo: quasi non ne prende altri, e nelle stelle giganti si accumula.",
		"indizio": "Si accumula dove i nuclei catturano neutroni lentamente, nel secondo picco."},
	"praseodimio": {
		"riga": "Una terra rara con una sola forma stabile e un numero dispari di protoni.",
		"testo": "Ha 82 neutroni, un gruppo completo, ma 59 protoni, un numero dispari. I protoni stanno meglio in coppia, e qui uno resta solo. Anche per questo ce n'è molto meno del cerio e del neodimio, che gli stanno accanto.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, un passo dopo il cerio."},
	"neodimio": {
		"riga": "La terra rara dei magneti più forti: nasce nelle stelle giganti e negli eventi più violenti.",
		"testo": "Con ferro e boro fa i magneti permanenti più forti che usiamo, quelli delle cuffie e di molti motori elettrici. Poco più di metà è nato piano, un neutrone alla volta, dentro stelle giganti; il resto a raffica, in eventi violentissimi.",
		"indizio": "Nasce dove i nuclei catturano neutroni lentamente, due passi dopo il cerio."},
	"itterbio": {
		"riga": "Una terra rara: nelle stelle giganti la sua strada va quasi sempre da una parte sola.",
		"testo": "Quando un itterbio prende un neutrone e diventa instabile, cambia in pochi giorni. Un altro neutrone di solito arriva molto più tardi: la gara è quasi senza storia, e circa 99 volte su 100 la strada è la stessa.",
		"indizio": "Nasce in una gigante, a metà strada tra il secondo e il terzo picco."},
	"afnio": {
		"riga": "Un metallo raro che fa da orologio: una sua forma racconta quando si è formato il cuore della Terra.",
		"testo": "Una sua forma si dimezza in 8,9 milioni di anni e diventa tungsteno. Quando la Terra nasceva ce n'era ancora. Il tungsteno scende al centro con il ferro, l'afnio resta nelle rocce: confrontandoli si ricava quando si è formato il cuore del pianeta.",
		"indizio": "Nasce in una gigante, tra il secondo e il terzo picco."},
	"tantalio": {
		"riga": "Un metallo raro, con il nucleo carico di energia più ostinato che ci sia.",
		"testo": "Un nucleo può avere energia in più, e di solito la libera in un attimo. Un tantalio rarissimo, circa uno su ottomila, la trattiene da quando è nato: nessuno lo ha mai visto liberarla.",
		"indizio": "Nasce in una gigante, da un afnio che decade."},
	"tungsteno": {
		"riga": "Il metallo che resiste di più al calore: fonde a più di 3.400 gradi.",
		"testo": "Per fonderlo servono più di 3.400 gradi: nessun altro metallo resiste tanto. Nelle stelle giganti nasce un neutrone alla volta. Lì una sua forma instabile è a un bivio: se arriva un neutrone resta tungsteno, se cambia prima diventa renio.",
		"indizio": "Nasce in una gigante, dove la strada dei neutroni si divide."},
	"mercurio": {
		"riga": "Il solo metallo liquido alla temperatura di una stanza: in parte nasce nelle stelle giganti.",
		"contorno": "È tardi, è tardi, è tardi!",
		"testo": "È il solo metallo liquido alla temperatura di una stanza. Nelle stelle giganti nasce un neutrone alla volta; quando ne ha troppi, uno diventa protone, e il mercurio è diventato tallio.",
		"indizio": "Nasce in una gigante, poco prima del terzo picco."},
	"tallio": {
		"riga": "Un metallo raro accanto al piombo: dentro le stelle una sua forma cambia molto più in fretta.",
		"testo": "Il caldo di una stella può accorciare la vita di un nucleo. Un tallio instabile sulla Terra si dimezza in quasi quattro anni; dentro una stella gigante, nelle sue fiammate più calde, in una settimana.",
		"indizio": "Nasce in una gigante, nei lampi dell'elio, a un passo dal terzo picco."},
	"piombo": {
		"riga": "Il nucleo stabile più pesante che esista: 82 protoni e 126 neutroni. Quelli più grossi, prima o poi, perdono pezzi.",
		"testo": "In un nucleo i neutroni si dispongono a gruppi. A 126 un gruppo è completo, e il neutrone che arriva dopo resta legato molto meno. Il piombo più comune ne ha proprio 126 e di rado ne prende altri: nelle stelle dove i nuclei crescono a neutroni, si accumula.",
		"indizio": "Si accumula alla fine della strada dei neutroni, in una gigante povera di metalli."},
	"bismuto": {
		"riga": "L'ultimo elemento che le stelle giganti riescono a fare un neutrone alla volta.",
		"testo": "È l'ultimo gradino della strada lenta. Se prende un altro neutrone diventa in fretta polonio, che perde un nucleo di elio e torna piombo: si gira in tondo. Per fare elementi più pesanti i neutroni devono arrivare a raffica.",
		"indizio": "Nasce alla fine della strada dei neutroni, un passo dopo il capolinea."},
	"selenio": {
		"riga": "Un elemento raro che nasce soprattutto quando i neutroni arrivano a raffica.",
		"testo": "In certi eventi violentissimi ci sono così tanti neutroni liberi che un nucleo ne prende uno dopo l'altro, a raffica. Poi molti diventano protoni, uno alla volta, finché il nucleo è stabile. Il selenio nasce soprattutto così.",
		"indizio": "Nasce dove i nuclei catturano neutroni, più a raffica che piano."},
	"bromo": {
		"riga": "Un elemento raro, con due forme stabili quasi alla pari.",
		"contorno": "Perfettamente bilanciato, come ogni cosa dovrebbe essere.",
		"testo": "Ha due forme stabili, una con 44 neutroni e una con 46, quasi alla pari: circa metà e metà. Nasce soprattutto dai neutroni presi a raffica: dopo, quelli di troppo diventano protoni, finché il nucleo è stabile.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica."},
	"cripto": {
		"riga": "Un gas che non si lega quasi con niente: per questo sulla Terra ce n'è pochissimo.",
		"contorno": "Niente kryptonite: è solo un gas nobile.",
		"testo": "È un gas nobile: non si lega quasi con niente. Quando si formarono i primi sassi del Sistema Solare restò fuori, nel gas, e nei meteoriti quasi non c'è. Quanto ce n'è nel Sole lo si deve ricavare dagli elementi vicini.",
		"indizio": "Nasce dove i nuclei catturano neutroni, a raffica o piano."},
	"rodio": {
		"riga": "Uno dei metalli più rari della crosta terrestre: nasce quasi tutto da neutroni presi a raffica.",
		"testo": "È uno dei metalli più rari della crosta terrestre. Quasi tutto è nato dai neutroni presi a raffica. Oggi si usa nelle marmitte catalitiche delle automobili, quelle che ripuliscono i gas di scarico.",
		"indizio": "Nasce quasi tutto dove i nuclei catturano neutroni a raffica."},
	"argento": {
		"riga": "Il metallo che conduce meglio la corrente: nasce soprattutto da neutroni presi a raffica.",
		"testo": "È il metallo che conduce meglio la corrente e il calore. Nasce soprattutto dai neutroni presi a raffica. Circa metà è passata da un palladio che impiega milioni di anni a diventare argento. Quali eventi lo facciano è ancora discusso.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica, e in parte da un altro elemento che decade."},
	"indio": {
		"riga": "Un metallo raro degli schermi: quasi tutto è radioattivo, ma così lento che non te ne accorgi.",
		"testo": "Probabilmente è nello schermo che stai toccando: un suo composto, steso in uno strato sottile, conduce la corrente. Quasi tutto l'indio è radioattivo, ma lentissimo: per vederne cambiare metà servirebbero 441.000 miliardi di anni, molto più dell'età dell'universo.",
		"indizio": "Nasce dove i nuclei catturano neutroni, a raffica o piano, tra due picchi."},
	"antimonio": {
		"riga": "Un elemento raro, subito dopo lo stagno: ha un protone in più, e solo due forme stabili.",
		"testo": "Ha 51 protoni, uno più dello stagno, che ne ha 50. Un solo protone cambia molto: lo stagno ha dieci forme stabili, più di ogni altro elemento, e l'antimonio soltanto due.",
		"indizio": "Nasce dove i nuclei catturano neutroni, a raffica più che piano."},
	"tellurio": {
		"riga": "Un elemento raro che si accumula quando i neutroni arrivano a raffica.",
		"testo": "Quando i neutroni arrivano a raffica, i nuclei rallentano a 82 neutroni, dove un gruppo è completo: lì se ne accumulano tanti. Finita la raffica, molti neutroni diventano protoni, e quel mucchio si ritrova soprattutto in tellurio, iodio e xeno.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica, nel loro secondo picco."},
	"iodio": {
		"riga": "Un elemento che il tuo corpo usa ogni giorno, nato quasi tutto da neutroni presi a raffica.",
		"testo": "Ne hai un poco anche tu: la tiroide lo usa per fare ormoni che regolano tante cose nel corpo. Quasi tutto lo iodio è nato in eventi violentissimi, dove i neutroni arrivano a raffica, molto prima che ci fosse la Terra.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica, nel mezzo del loro secondo picco."},
	"xeno": {
		"riga": "Un gas nobile e pesante: una piccola parte, un tempo, era iodio.",
		"testo": "Quando nacque il Sistema Solare c'era uno iodio radioattivo, che si dimezza in 15,7 milioni di anni. Oggi è sparito, ma cambiando è diventato xeno, e nei meteoriti quello xeno c'è ancora: racconta quando si formarono.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica; due suoi isotopi solo piano."},
	"cesio": {
		"riga": "Il metallo che definisce il secondo: gli orologi atomici al cesio contano le sue oscillazioni.",
		"testo": "Il secondo è definito con lui: è il tempo di 9.192.631.770 oscillazioni delle microonde che un atomo di cesio assorbe o emette. Nasce soprattutto dai neutroni presi a raffica.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica, e un po' piano, alle porte del secondo picco."},
	"samario": {
		"riga": "Una terra rara che fa da orologio: una sua forma cambia lentissima e diventa neodimio.",
		"testo": "Una sua forma è un orologio lentissimo: perde un nucleo di elio e diventa neodimio, e ne resta metà dopo 107 miliardi di anni. Misurando quanto neodimio ha lasciato si legge l'età delle rocce più antiche e dei meteoriti.",
		"indizio": "Nasce dove i nuclei catturano neutroni, più a raffica che piano, tra i lantanidi."},
	"europio": {
		"riga": "Una terra rara che fa da contatore degli eventi più violenti della Galassia.",
		"testo": "Quasi tutto nasce dai neutroni presi a raffica, e nella luce delle stelle si riconosce bene. Per questo fa da contatore: se una stella ne ha tanto, il gas da cui è nata aveva visto uno di quegli eventi violenti.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica."},
	"gadolinio": {
		"riga": "Una terra rara che cattura i neutroni lenti meglio di ogni altro elemento stabile.",
		"testo": "È l'elemento stabile che cattura meglio i neutroni lenti: per questo si usa nei reattori nucleari, per tenerli a freno. Quasi tutto è nato proprio così, prendendo neutroni, soprattutto a raffica.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica, tra i lantanidi."},
	"terbio": {
		"riga": "Una terra rara, tra le meno comuni: ha una sola forma stabile e un numero dispari di protoni.",
		"testo": "È tra le terre rare meno comuni: ha 65 protoni, un numero dispari, e una sola forma stabile. Quasi tutto è nato dai neutroni presi a raffica. Oggi serve soprattutto a fare la luce verde, nelle lampade e in certi schermi.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica, tra i lantanidi."},
	"disprosio": {
		"riga": "Una terra rara: una sua forma è stabile sulla Terra, ma non dentro una stella.",
		"testo": "Una sua forma sulla Terra è stabile, ma dentro una stella no. Lì il caldo strappa al nucleo gli elettroni che gli stanno attorno, e senza di loro può cambiare: un neutrone diventa protone, ed è olmio.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica; un suo isotopo solo piano."},
	"olmio": {
		"riga": "Una terra rara: messa vicino a una calamita, diventa la più magnetica di tutti gli elementi.",
		"testo": "Vicino a una calamita forte diventa il più magnetico di tutti gli elementi: più del ferro. Ha una sola forma stabile, con 67 protoni, e quasi tutto è nato dai neutroni presi a raffica, in eventi violentissimi.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica."},
	"erbio": {
		"riga": "Una terra rara che rinforza la luce nelle fibre ottiche.",
		"testo": "Internet passa anche da lui. Nelle lunghe fibre ottiche la luce si indebolisce lungo la strada: un pezzo di fibra con un poco di erbio la rinforza. Nasce soprattutto dai neutroni presi a raffica.",
		"indizio": "Nasce dove i nuclei catturano neutroni, e un poco per un'altra strada."},
	"tulio": {
		"riga": "La più rara delle terre rare che durano: eppure ce n'è più dell'argento.",
		"testo": "È la più rara delle terre rare che durano, eppure nella crosta terrestre ce n'è più dell'argento e dell'oro. Quasi tutto è nato dai neutroni presi a raffica. Ha 69 protoni, e nel Sole ce n'è meno dell'erbio, che ne ha 68.",
		"indizio": "Nasce quasi tutto dove i nuclei catturano neutroni a raffica, verso la fine dei lantanidi."},
	"lutezio": {
		"riga": "L'ultima delle terre rare: una sua forma fa da termometro delle stelle.",
		"testo": "Una sua forma sulla Terra si dimezza in 37,6 miliardi di anni; dentro una stella, con il caldo, molto più in fretta. Quanta ne è rimasta dice quanto caldo faceva dove è nata: è il termometro di stelle che non ci sono più.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica, alla fine dei lantanidi."},
	"renio": {
		"riga": "Un metallo tra i più rari: il suo tipo più comune è un orologio lentissimo.",
		"testo": "Il suo tipo più comune è radioattivo: ne resta metà dopo 43 miliardi di anni, e il resto è diventato osmio. Misurando quell'osmio si leggono tempi lunghissimi: l'età dei meteoriti, e da quanto la Galassia fa elementi pesanti.",
		"indizio": "Nasce soprattutto dove i nuclei catturano neutroni a raffica."},
	"osmio": {
		"riga": "Il più denso di tutti gli elementi: a parità di spazio pesa quasi il doppio del piombo.",
		"contorno": "Specchio, specchio delle mie brame…",
		"testo": "È l'elemento più denso che si conosca: un cubo di dieci centimetri di lato pesa più di 22 chili, quasi il doppio di uno di piombo. È nato quasi tutto dai neutroni presi a raffica.",
		"indizio": "Nasce quasi tutto dove i nuclei catturano neutroni a raffica, nel loro terzo picco."},
	"iridio": {
		"riga": "Un metallo rarissimo nella crosta terrestre, ma non nei meteoriti: ha svelato la fine dei dinosauri.",
		"testo": "Sulla superficie della Terra è rarissimo: quasi tutto è sceso al centro con il ferro. Nei meteoriti invece ce n'è. Uno strato sottile pieno di iridio, di 66 milioni di anni fa, ha svelato l'asteroide che cadde quando sparirono i dinosauri.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica, nel loro terzo picco."},
	"platino": {
		"riga": "Un metallo raro che si accumula quando i neutroni arrivano a raffica.",
		"testo": "Quando i neutroni arrivano a raffica, molti nuclei rallentano a 126 neutroni, dove un gruppo è completo, e lì se ne accumulano tanti. Finita la raffica, i neutroni di troppo diventano protoni, e quel mucchio finisce soprattutto in osmio, iridio e platino.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica, in cima al loro terzo picco."},
	"oro": {
		"riga": "Nasce quasi tutto dai neutroni presi a raffica, ma dove, di preciso, non si sa ancora.",
		"contorno": "Elementare, Watson. Anzi, no.",
		"testo": "Quasi tutto l'oro che conosci è più vecchio della Terra. È nato dove i neutroni arrivano a raffica, come nello scontro di due stelle di neutroni. Ma questi scontri, nei calcoli, non bastano a spiegare quanto ce n'è: dove nasca il resto non si sa ancora.",
		"indizio": "Nasce quasi solo dove i nuclei catturano neutroni a raffica, in un posto ancora da trovare."},
	"torio": {
		"riga": "Un metallo radioattivo che resiste: ne resta metà dopo 14 miliardi di anni.",
		"contorno": "Ne resterà soltanto uno.",
		"testo": "È radioattivo, ma lentissimo: ne resta metà dopo 14 miliardi di anni, più o meno l'età dell'universo. Per questo ce n'è ancora. Quando un suo nucleo cambia comincia una catena: a poco a poco perde sei nuclei di elio, e alla fine è piombo.",
		"indizio": "Nasce solo dove i nuclei catturano neutroni a raffica, e resiste."},
	"uranio": {
		"riga": "Un metallo radioattivo e pesante, con nuclei così grossi che a volte si spezzano da soli.",
		"testo": "In un nucleo agiscono due forze. Una tiene uniti i pezzi: è fortissima, ma arriva solo ai vicini. L'altra spinge via i protoni, e arriva a tutti. L'uranio ne ha 92, e ogni tanto un pezzo scappa: nel tipo più comune, in 4,5 miliardi di anni, a metà degli atomi.",
		"indizio": "Nasce solo dove i nuclei catturano neutroni a raffica, e decade piano."},
	"plutonio": {
		"riga": "Un metallo radioattivo nato nelle stelle, che sulla Terra non è durato: quello delle origini è sparito da tempo.",
		"testo": "Il tipo che dura di più si dimezza in 81 milioni di anni: quello che c'era quando nacque la Terra è quasi del tutto sparito. Un poco ne nasce ancora nei minerali di uranio, quando un uranio prende un neutrone e poi due neutroni diventano protoni.",
		"indizio": "Nasce solo dove i nuclei catturano neutroni a raffica, e non dura."},
	# Il capitolo 6, gli elementi che nascono dalla fissione e dalle catene di uranio e torio nella run del Sole
	# (sessione 7b-4, da R-COS-1171 a R-COS-1178).
	"promezio": {
		"riga": "Una terra rara che non dura: sulla Terra ne nasce un poco quando l'uranio si spezza da solo.",
		"testo": "Come il tecnezio, è più leggero del piombo eppure non ha nessuna forma stabile: il suo tipo che si trova in natura si dimezza in 2,6 anni. Nei minerali di uranio ce n'è sempre un poco: ogni tanto un uranio si spezza in due, e un pezzo diventa promezio.",
		"indizio": "Nasce quando un nucleo pesante si spezza da solo."},
	"polonio": {
		"riga": "Un elemento radioattivo: è l'ultimo gradino prima del piombo, nella catena dell'uranio più comune.",
		"testo": "L'uranio più comune diventa piombo per gradini, e il polonio è l'ultimo. Perde un nucleo di elio, cioè due protoni e due neutroni: restano 82 protoni, ed è piombo, stabile. Di questo polonio, metà fa il passo in 138 giorni.",
		"indizio": "Nasce quasi in fondo a una catena di nuclei che decadono."},
	"astato": {
		"riga": "L'elemento naturale più raro della crosta terrestre: sparisce quasi appena nato.",
		"contorno": "Carpe diem. Anzi, carpe secundum.",
		"testo": "È l'elemento naturale più raro: in tutta la crosta terrestre, in un dato momento, ce n'è meno di trenta grammi. Nasce nei rami meno battuti delle catene che partono da uranio e torio, e in natura il suo tipo più duraturo si dimezza in meno di un minuto.",
		"indizio": "Nasce per un attimo, da un ramo sottile di una catena."},
	"radon": {
		"riga": "Un gas radioattivo che nasce nelle rocce, dal radio, e può uscirne.",
		"testo": "Nasce nelle rocce e nel suolo, quando un radio perde un nucleo di elio. Lui però è un gas: può uscire dal terreno ed entrare nelle case, dalle cantine. Per questo si misura. Metà cambia in 3,8 giorni, e diventa polonio.",
		"indizio": "Nasce quando il radio decade, in tutte e tre le catene."},
	"francio": {
		"riga": "Un metallo radioattivo quasi introvabile: ne resta metà dopo 22 minuti.",
		"testo": "Ne resta metà dopo 22 minuti, eppure in natura ce n'è sempre un poco: nuovo francio nasce di continuo dall'attinio, che nasce a sua volta dall'uranio. Quello che c'è è il pareggio tra ciò che nasce e ciò che sparisce.",
		"indizio": "Nasce di rado, da un ramo laterale di una catena."},
	"radio": {
		"riga": "Un metallo radioattivo: ne resta metà dopo 1.600 anni, ma l'uranio lo rifà di continuo.",
		"testo": "Ne resta metà dopo 1.600 anni, e la Terra ha miliardi di anni. Quindi quello di oggi non è antico: lo rifà di continuo l'uranio delle rocce, cambiando a poco a poco. Poi il radio perde un nucleo di elio, e diventa radon.",
		"indizio": "Nasce a metà di una catena, e ci resta per secoli."},
	"attinio": {
		"riga": "Un metallo radioattivo che può cambiare in due modi: a ogni nucleo ne tocca uno, a caso.",
		"contorno": "Sliding Doors, versione nucleare.",
		"testo": "Un nucleo instabile può avere due modi di cambiare, e nessuno sa dire quale prenderà. L'attinio quasi 99 volte su 100 trasforma un neutrone in protone; le altre perde un nucleo di elio. Le due strade poi si ritrovano.",
		"indizio": "Nasce a metà di una catena, dove la strada si divide."},
	"protoattinio": {
		"riga": "Un metallo radioattivo che nasce dall'uranio e, nel mare, scende sul fondo.",
		"testo": "Nasce di continuo dall'uranio sciolto nel mare. L'uranio resta nell'acqua, lui invece si attacca ai granelli e scende sul fondo. Lì ne resta metà dopo circa 32.600 anni: studiandolo si ricostruisce com'era il mare in passato.",
		"indizio": "Nasce a metà di una catena, quando un torio decade."},
}
