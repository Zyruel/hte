class_name Novita
extends RefCounted
## Le novita di ogni versione, e quali mostrare a chi apre il gioco dopo un aggiornamento
## (R-GEN-330, Proposta). Il numero della versione di adesso sta in project.godot
## (application/config/version): la vista lo legge e lo passa qui.
##
## Quando si da una versione nuova agli amici: si alza il numero in project.godot, si alza il
## version/code e il version/name di Android in export_presets.cfg, e si aggiunge qui in cima una voce con le novita.

## Dalla piu recente alla piu vecchia. "voci" sono frasi brevi, una per cambiamento.
const VERSIONI := [
	{"versione": "1.0.0-alpha.5", "data": "2027-01-01", "voci": [
		"Su Android il gesto indietro non chiude più il gioco: chiude la scheda o la finestra aperta.",
		"Tutto il gioco ha un disegno nuovo: la stella, l'albero scavato nella roccia, la Tavola, gli album, il Banco e la fine della run.",
		"Tocca l'immagine di una voce o di un elemento: fa ciò che rappresenta. Le schede degli album sono riscritte, e spiegano il perché delle cose.",
		"Gli eventi sulla stella arrivano uno per volta e restano circa 3 secondi: se non li tocchi sono persi, finché non compri il nodo che li raccoglie da solo. Questo nodo ora ha un livello solo: se avevi tutti i livelli di prima ce l'hai già, se ne avevi alcuni la metallicità ti è tornata.",
		"I premi che valevano solo per la run dopo ora sono bonus per sempre. Valgono anche le Fusioni che hai già fatto, al posto della spinta che aspettava.",
		"Nel disco i pianeti crescono più piano man mano che la metallicità sale, e la run del Sole dura di più. Quelle già in corso continuano.",
		"La stella si scalda scorrendo il dito sul suo bordo, e il gas segue il dito. La Pulsazione non c'è più: la metallicità spesa ti è tornata.",
		"Ci sono due automatismi nuovi: la Cattura lenta automatica e la Stella dopo automatica, che fa partire la run nuova da sola. Ognuno si accende e si spegne.",
		"Un elemento si compra dopo la cosa che migliora, e il capitolo 2 si apre già con la prima delle sue due stelle.",
		"Il capitolo 7 è più vicino: il censimento galattico deve arrivare a 3.960 masse solari, non più a 8.110. Se eri già a metà strada, il censimento basta.",
		"Le scritte hanno un carattere nuovo, più stretto. È Barlow Semi Condensed, del Barlow Project, con licenza SIL Open Font License 1.1.",
	]},
	{"versione": "1.0.0-alpha.4", "data": "2026-12-26", "voci": [
		"La stella è in 3D: la guardi da fuori, scendi tra i suoi strati per comprare e la vedi cambiare mentre invecchia.",
		"L'albero è una discesa dentro la stella, dagli strati fino all'esplosione, e tocca un nodo per la sua scheda.",
		"Gli elementi contano di più: cambiano le stelle dopo con effetti più forti, e i nodi più profondi li chiedono come prezzo.",
		"La fine di una stella si vede sulla stella, e la Tavola, gli album, Scegli la stella, il Banco, Futuro e la Ragnatela sono ridisegnati.",
		"Il tocco sulla stella non si esaurisce più: con la Pioggia di gas puoi tenere premuto quanto vuoi.",
		"Ci sono quattro nodi nuovi per i capitoli dal 3 al 6.",
		"La partita salvata è più al sicuro: se un salvataggio non riesce o si rompe, il gioco te lo dice.",
	]},
	{"versione": "1.0.0-alpha.3", "data": "2026-12-18", "voci": [
		"L'albero è una galassia vista di sbieco: i nodi sono piccoli solidi 3D, lo sfondo si accende man mano che apri i nodi, e ogni nodo che si apre fa un balzo e fa comparire il prossimo.",
		"Di ogni nodo aperto vedi un solo figlio alla volta, il prossimo da comprare, nell'ordine in cui il ramo cresce.",
		"Alla fine di ognuna delle prime quattro stelle i nodi nuovi del tronco aspettano un tuo tocco nel riepilogo: prendili, gratis, prima di far partire la stella nuova.",
		"Ogni elemento che compri cambia le stelle dopo: per esempio il fosforo dà più venti, lo zolfo accorcia l'innesco, il fluoro dà più gas a ogni tocco. La scheda del nodo dice che cosa fa.",
		"Nella scheda di un nodo con più livelli vedi il valore di adesso e, in celeste, quello del livello dopo.",
		"Nell'ingranaggio ci sono tre opzioni di risparmio energetico: tetto a 30 fotogrammi, animazioni ridotte e sfondi semplici. Di serie il gioco va a 60 fotogrammi.",
		"Il prologo e il giro delle immagini delle voci sono fluidi, e le sfere sono lisce.",
	]},
	{"versione": "1.0.0-alpha.2", "data": "2026-12-02", "voci": [
		"L'albero del Cosmo è diventato l'albero degli elementi: ogni elemento, evento, stella e capitolo è un nodo, e si apre comprando il suo nodo. È disegnato come una galassia a spirale: trascinalo con un dito, ingrandiscilo con due o con i bottoni + e −.",
		"La partita riparte da zero, dal prologo: le regole sono cambiate troppo per portare avanti la partita di prima. Quella resta salvata a parte, ma il suo codice non si può importare.",
		"Il capitolo 1 comincia con quattro stelle senza metalli: le prime tre finiscono in supernove deboli, che aprono uno strato della stella alla volta; la quarta è la prima supernova vera.",
		"Tocca un nodo per la sua scheda: perché esiste, che cosa fa e che cosa serve per comprarlo, con quanto ti manca.",
	]},
	{"versione": "1.0.0-alpha.1", "data": "2026-11-29", "voci": [
		"I numeri delle versioni ripartono: questa è la 1.0.0-alpha.1, la prima versione pubblica. Finché HtE è un prototipo le versioni sono alpha.",
		"Nell'elenco delle novità le versioni di prima si chiamano Prototipo, dalla 0.1 alla 2.23.0. La partita e i codici delle partite di prima restano buoni.",
		"Il codice del gioco è pubblico su GitHub, in Zyruel/hte, e ogni versione ha lì il suo APK.",
	]},
	{"versione": "prototipo 2.23.0", "data": "2026-11-29", "voci": [
		"Tutte le voci di Destini stellari hanno la loro immagine: le esplosioni come le vedi a schermo, la nova, la supernova di tipo Ia, la kilonova e la supernova magnetorotazionale.",
		"Il resto di supernova è come Cassiopea A, con l'ossigeno, il silicio e il ferro dei detriti e la stella di neutroni al centro.",
		"La nana bruna e la nana rossa hanno Giove accanto, per vedere quanto sono grandi; la magnetar ha le linee del suo campo, il collasso diretto è l'ombra dove c'era la stella.",
	]},
	{"versione": "prototipo 2.22.0", "data": "2026-11-29", "voci": [
		"Le voci del finale hanno la loro immagine: la Nana bianca di elio, la Nana nera e il Buco nero che evapora, che perde luce piano.",
		"Anche il Raggio cosmico e il Lampo gamma e onda gravitazionale hanno un'immagine: l'urto che spezza un nucleo, e i getti dopo lo scontro.",
		"La Nana bianca di elio e il Buco nero che evapora hanno lo strato 2, e il vanadio-50 dice dove forse nasce.",
	]},
	{"versione": "prototipo 2.21.0", "data": "2026-11-29", "voci": [
		"Il Grande Freddo: quando l'orologio delle decadi esce dalla decade 100, lo schermo si spegne piano, una luce alla volta, fino all'ultimo lampo.",
		"Dopo il buio, la pagina dell'era oscura e la pagina finale, con i numeri della tua partita; poi il Cosmo torna, con l'orologio fermo. Le due pagine si rileggono da Futuro.",
		"L'achievement Ogni filo: arriva quando l'album Ragnatela cosmica ha tutte le sue voci. Il suo premio arriva più avanti.",
	]},
	{"versione": "prototipo 2.20.0", "data": "2026-11-28", "voci": [
		"Il finale: quando arriva Laniakea parte l'orologio delle decadi cosmiche, che porta l'universo da oggi verso il futuro, una decade dopo l'altra.",
		"Nella barra c'è Futuro: la linea delle decadi con le ere e le tappe, tutti gli orologi in fila e le pagine delle ere da rileggere.",
		"L'orologio avanza al reset con i decadimenti radioattivi: ogni orologio è un isotopo sempre più lento, e legge il totale del suo elemento nella Tavola. Le run restano quelle di sempre.",
		"Arrivano dieci isotopi nuovi, l'idrogeno-1, la Nana bianca di elio, la Nana nera e il Buco nero che evapora; tre voci hanno una riga \"Nel futuro:\" in fondo alla scheda.",
		"Dalla decade 11 la mappa della Ragnatela è ferma: le galassie lontane sono uscite dall'orizzonte.",
	]},
	{"versione": "prototipo 2.19.0", "data": "2026-11-28", "voci": [
		"Le 14 voci dell'album Ragnatela cosmica hanno la loro immagine, in cima alla scheda: la luce più antica, i filamenti, i vuoti, le galassie, gli ammassi e il nostro bacino.",
		"Lo strato 2 della Ragnatela cosmica: quando nasce, quanto è grande, di cosa è fatta e se è legata o si espande, con i dati delle fonti.",
	]},
	{"versione": "prototipo 2.18.0", "data": "2026-11-28", "voci": [
		"Lo Scontro tra ammassi: dal capitolo 7, nelle run che cominciano con un nodo ammasso sulla mappa, due ammassi si attraversano nel cielo. Toccalo per la sua voce e un Ammasso in collisione; al reset l'ammasso riceve in più un flusso della run.",
		"I due nodi dello Scontro, Scontri più frequenti e Scontri raccolti, sotto Eventi.",
		"I tre nodi del capitolo 7: Flusso guidato, Pozzi di materia oscura e Galassie che cadono.",
	]},
	{"versione": "prototipo 2.17.0", "data": "2026-11-28", "voci": [
		"Il capitolo 7, Oltre la galassia: si apre dopo la run del Sole, quando il censimento galattico arriva a 8.110 masse solari.",
		"Nella barra c'è la Ragnatela: la mappa della materia attorno a noi, con quattro nodi, cinque filamenti e due vuoti.",
		"A ogni reset scorre sulla mappa la massa che la stella porta al censimento: tocca un filamento e porterà metà del flusso.",
		"I nodi si accendono, i vuoti si allargano, arrivano le galassie a disco; tocca un nodo per la sua scheda.",
		"Al banco, due galassie a disco del nodo di casa fanno una galassia ellittica. Con tutti i filamenti accesi arriva Laniakea.",
		"Le voci dell'album Ragnatela cosmica, con i loro testi.",
		"Corrette le soglie nella Tavola di quindici elementi della stella di massa intermedia, dallo stronzio al tallio.",
	]},
	{"versione": "prototipo 2.16.0", "data": "2026-11-28", "voci": [
		"La scheda del generatore: tocca la riga di un generatore e vedi da dove viene il suo numero, dalla base ai livelli e ai raddoppi, ogni potenziamento e il totale, con gli altri elementi della fusione.",
		"Accanto al nome di ogni generatore un simbolo per ogni potenziamento che ha: la classe della stella, Destini stellari, il Ciclo CNO, il calore del nucleo, la spinta, la fase lunga, le righe della Tavola, il compagno.",
		"L'etichetta della spinta sotto il Banco compare solo quando la spinta aspetta: mentre agisce la vedi nel simbolo dei generatori.",
	]},
	{"versione": "prototipo 2.15.1", "data": "2026-11-28", "voci": [
		"L'elenco degli elementi e i riepiloghi mostrano tutti gli elementi della run: il rodio, l'argento, l'oro, l'uranio e gli altri arrivati con le kilonove non spariscono più.",
		"Il nodo Riserva di gas dice i secondi giusti: ogni tocco fa cadere il gas di 3, 6 o 9 secondi di accrescimento.",
	]},
	{"versione": "prototipo 2.15.0", "data": "2026-11-28", "voci": [
		"Le 33 voci dell'album Sistema Solare hanno la loro immagine, in cima alla scheda: il Sole e i pianeti, le lune e i pianeti nani con lo spicchio tolto che mostra di cosa sono fatti, e accanto la Terra nella stessa scala.",
		"Gli anelli dei quattro giganti, le due fasce con le loro lacune, la nube di Oort e l'eliosfera aperte davanti, il sasso di meteorite con i solidi più antichi, la cometa con le sue due code e le stelle cadenti dal radiante. Toccale e girano.",
	]},
	{"versione": "prototipo 2.14.0", "data": "2026-11-28", "voci": [
		"Dopo la run del Sole, a volte nel cielo dello sfondo passano le stelle cadenti: tutte in fuga da uno stesso punto del cielo, come uno sciame vero. Durano un istante, toccale.",
		"Il primo sciame porta le comete, e con i quattro giganti già nell'album arriva anche la nube mai vista. L'album Sistema Solare ha ora tutte le sue 33 voci.",
		"Nell'albero i due nodi dello sciame. E nelle righe dei nodi gli eventi si chiamano come quando compaiono a schermo: la sfuriata della piccola stella, la piccola galassia in arrivo, la collisione nel disco.",
	]},
	{"versione": "prototipo 2.13.0", "data": "2026-11-28", "voci": [
		"Il Sistema Solare continua a vivere: alla chiusura della run del Sole le catene di uranio e torio danno protoattinio, radio e promezio, e il potassio dà calcio e argon. Poi, a ogni run, uranio e torio decadono ancora: il riepilogo dice quanti anni ha il Sistema Solare e che cosa porta il decadimento.",
		"Nella Tavola arrivano gli otto elementi del decadimento, dal polonio al protoattinio, con le loro righe.",
		"Nell'album Isotopi le quattro voci della run del Sole: uranio-238, torio-232, potassio-40 e cloro-36.",
		"Le voci del Sistema Solare hanno lo strato 2, con distanza dal Sole, dimensione, massa e di cosa sono fatte: arriva quando i dischi delle run dopo hanno fatto tre volte la polvere della run del Sole.",
	]},
	{"versione": "prototipo 2.12.0", "data": "2026-11-28", "voci": [
		"Arriva il capitolo 6, Sistema Solare e Terra: con cinque voci comuni dell'album Pianeti, e uranio e torio nella Tavola. Al reset dopo, la prossima run è la run del Sole.",
		"La run del Sole si gioca una volta sola: il Sole si accende e non muore, e conta solo il disco. Prima la zona fredda fa i quattro giganti, poi la zona calda i pianeti di roccia; ogni zona fa i suoi corpi in fila, e li vedi nascere nel disco.",
		"Dallo scontro della Terra con il pianeta che la precede nasce la Luna. Quando il sistema è completo arriva l'eliosfera, e la run si chiude: si torna alle stelle di sempre.",
		"Si apre l'album Sistema Solare, con 30 delle sue 33 voci; nell'albero i due nodi del capitolo 6, da comprare prima della run del Sole.",
	]},
	{"versione": "prototipo 2.11.0", "data": "2026-11-28", "voci": [
		"Le 14 voci dell'album Pianeti hanno la loro immagine, in cima alla scheda: ogni pianeta con lo spicchio tolto che mostra di cosa è fatto, e accanto la Terra nella stessa scala; il disco con gli anelli di polvere, la fascia di polvere e ghiaccio, la nube dello scontro. Toccale e girano.",
		"Lo strato 2 delle voci Pianeti ha i suoi dati: massa, dimensione, di cosa è fatto, dove si forma. Dove la scienza non lo sa ancora, lo dice.",
	]},
	{"versione": "prototipo 2.10.0", "data": "2026-11-28", "voci": [
		"Quando il gas del disco è finito, sul disco si accende a volte una nube di polvere: è uno scontro tra due corpi del disco, come quelli visti attorno a una stella vicina. Dura un istante, toccala: dà polvere e un disco di polvere e ghiaccio.",
		"L'album Pianeti ha le sue 14 voci: arrivano il disco di polvere e ghiaccio e la collisione nel disco.",
		"Nell'albero i nodi del capitolo 5: la linea della neve e i ciottoli fanno crescere di più i nuclei, l'ambiente tranquillo fa durare il gas, la compagna larga toglie meno polvere; e i due nodi della collisione nel disco.",
	]},
	{"versione": "prototipo 2.9.0", "data": "2026-11-28", "voci": [
		"Arriva il capitolo 5, Sistemi planetari: con il capitolo 4 aperto, alla metallicità totale 1.960. Si apre l'album Pianeti.",
		"Quando la stella si accende resta un disco di gas e polvere, che vedi attorno a lei. Nel pannello c'è la scheda Disco: la zona calda e la zona fredda si comprano con la polvere e fanno crescere il nucleo di un pianeta.",
		"Il nucleo cresce a gradini, i pianeti veri: di roccia vicino alla stella, di gas lontano. Ma il gas del disco finisce presto, e dopo i pianeti di gas non crescono più. Al reset ogni zona dà il suo pianeta.",
		"Con un resto al posto del compagno il disco fa meno polvere, ma i pianeti girano attorno a due stelle; ora al posto vanno anche la pulsar e il buco nero.",
	]},
	{"versione": "prototipo 2.8.0", "data": "2026-11-28", "voci": [
		"Le 18 voci dell'album Galassia hanno la loro immagine, in cima alla scheda: la galassia con le proporzioni vere e la parte della voce accesa, gli sciami di stelle e gli ammassi, la culla di stelle, l'alone invisibile aperto con la galassia piccola dentro, le bolle del centro, il pozzo gigante con le stelle che gli girano attorno, le piccole galassie in arrivo e inghiottite. Toccale e girano.",
		"Lo strato 2 delle voci Galassia ha i suoi dati: quando nasce, quanto è grande, di cosa è fatta, dove sta. Dove la scienza non lo sa ancora, lo dice.",
	]},
	{"versione": "prototipo 2.7.0", "data": "2026-11-28", "voci": [
		"Il banco del capitolo 4: con 25 buchi neri della stella molto massiccia si fa il buco nero centrale, e con due piccole galassie in orbita la fusione con una piccola galassia, che dà una spinta: tutti i generatori della stella producono ×1,5 nella run dopo. Ognuna ha la sua scena.",
		"Lontano, poco sotto la fascia della galassia, passa a volte una piccola galassia in arrivo, con le sue code di stelle strappate: dura un istante, toccala. Ogni tocco dà una piccola galassia in orbita.",
		"Nell'albero i nodi del capitolo 4: più massa al censimento, meno buchi neri per il buco nero centrale, la spinta per due run; e i due nodi della piccola galassia in arrivo.",
		"Le piccole galassie in orbita accendono nel cielo, in basso, due macchie chiare: due galassie vicine che dal cielo del sud si vedono anche a occhio nudo.",
	]},
	{"versione": "prototipo 2.6.0", "data": "2026-11-27", "voci": [
		"Arriva il capitolo 4, Generazioni e galassia: dopo la prima kilonova, alla metallicità totale 570. Si apre l'album Galassia.",
		"Ogni stella che muore costruisce la galassia: il censimento galattico, in cima all'album Galassia, conta la sua massa nel Disco, in Ammassi e alone o nel Centro, e ogni parte dà le sue voci. Conta tutte le stelle dalla prima.",
		"Le voci della galassia accendono il cielo dietro la stella: la polvere, i dischi, i bracci, gli ammassi, le bolle del centro.",
		"Ogni strato dell'album Galassia trattiene più metalli: il reset dà più metallicità. E le stelle piccole della galassia arricchiscono la Tavola a ogni reset.",
	]},
	{"versione": "prototipo 2.5.0", "data": "2026-11-27", "voci": [
		"Il gioco comincia con il prologo: sei passi dal \"prima\" del Big Bang alla nube della prima stella, sul buio. Tocca o tieni premuto: la barra si riempie e il racconto va avanti una frase alla volta. Si gioca una volta sola.",
		"Alla fine la nube del prologo resta: è quella che accendi, e attorno compare il Cosmo.",
		"Chi ha già una partita la ritrova com'era: una finestra chiede una volta se guardare il prologo.",
	]},
	{"versione": "prototipo 2.4.12", "data": "2026-11-27", "voci": [
		"Le schede hanno la loro immagine, in cima: il nucleo di ogni isotopo e di ogni elemento, con i suoi protoni e neutroni, grande quanto lo è rispetto agli altri; e sei voci di Destini stellari, i resti delle stelle e il gas che lasciano. Le altre voci arrivano con i prossimi capitoli.",
		"Toccata, l'immagine fa un giro e si ferma: ferma non consuma batteria.",
	]},
	{"versione": "prototipo 2.4.11", "data": "2026-11-27", "voci": [
		"Un carattere nuovo, scelto per leggere bene numeri e testi piccoli sul telefono: Atkinson Hyperlegible del Braille Institute, con le lettere che si somigliano rese diverse (lo zero ha la barra). Licenza SIL Open Font License 1.1.",
		"Le icone della barra, l'ingranaggio, la freccia per tornare indietro e il lucchetto sono piene, con lo spessore sotto, come i bottoni.",
		"Nell'innesco una barra dice la temperatura del nucleo, fino ai circa 12 milioni di kelvin a cui la stella si accende.",
	]},
	{"versione": "prototipo 2.4.10", "data": "2026-11-27", "voci": [
		"Nel browser il gioco consuma molto meno: prima, tra un fotogramma e l'altro, teneva occupato il processore anche con la stella ferma.",
		"La nube dell'innesco gira a scatti, come la stella accesa: si ridisegna meno spesso e consuma meno batteria.",
	]},
	{"versione": "prototipo 2.4.9", "data": "2026-11-27", "voci": [
		"La partita si porta da un dispositivo all'altro: nelle Impostazioni, Copia il codice mette la partita negli appunti come un testo, da mandare in una chat, in una mail o in una nota; Importa un codice la riprende su un altro telefono, sul PC o nel browser.",
		"Prima di sostituire la partita di adesso il gioco mette a confronto le due e chiede conferma; il tempo da quando il codice è stato fatto conta come offline.",
	]},
	{"versione": "prototipo 2.4.8", "data": "2026-11-27", "voci": [
		"HtE ha la sua icona: il tassello dell'idrogeno, la H con il suo 1.",
		"Su Android il gioco ha un nome nuovo e una firma sua: si installa accanto alla versione di prima, e da qui in poi gli aggiornamenti si installano sopra.",
	]},
	{"versione": "prototipo 2.4.7", "data": "2026-11-27", "voci": [
		"Le caselle del capitolo 6 ancora da trovare, dal {61} al {91}, hanno il loro indizio: nascono dalla fissione e dalle catene che partono da uranio e torio. I loro testi sono pronti per quando arriverà il capitolo 6.",
	]},
	{"versione": "prototipo 2.4.6", "data": "2026-11-27", "voci": [
		"Anche le schede della Tavola del capitolo 3, dal {34} al {94}, hanno i loro testi: la riga dello strato 1, a volte un'allusione in piccolo, e qualche frase nello strato 2, sotto i dati. Ora ce l'hanno tutti gli elementi dal prologo al capitolo 3.",
		"Le caselle del capitolo 3 ancora da trovare hanno il loro indizio.",
	]},
	{"versione": "prototipo 2.4.5", "data": "2026-11-27", "voci": [
		"Anche le schede della Tavola del capitolo 2, dal {9} al {83}, hanno i loro testi: la riga dello strato 1, a volte un'allusione in piccolo, e qualche frase nello strato 2, sotto i dati.",
		"Le caselle del capitolo 2 ancora da trovare hanno il loro indizio.",
	]},
	{"versione": "prototipo 2.4.4", "data": "2026-11-27", "voci": [
		"Le schede della Tavola, dal {1} al {30}, hanno i loro testi: nello strato 1 una riga che dice che cos'è l'elemento, e sotto, in piccolo, a volte un'allusione da riconoscere; nello strato 2, sotto i dati, qualche frase in più.",
		"Una casella ancora da trovare, nella Tavola, ha un indizio che dice da dove viene l'elemento.",
	]},
	{"versione": "prototipo 2.4.3", "data": "2026-11-27", "voci": [
		"Le schede delle voci dell'album Destini stellari, dal capitolo 1 al 3, hanno i loro testi: una riga nello strato 1, a volte un'allusione in piccolo, e qualche frase nello strato 2. Le sagome hanno un indizio nuovo, e quelle delle voci rare dicono anche da che cosa dipendono.",
		"Ogni achievement ha una riga in più nel riepilogo del reset, sotto il nome: un'allusione da riconoscere, diversa per ogni scalino.",
		"Arriva l'achievement Brace, nocciolo e pozzo, quando nell'album ci sono il nocciolo, il pozzo e una brace: dà una copia in più di ognuno.",
	]},
	{"versione": "prototipo 2.4.2", "data": "2026-11-27", "voci": [
		"Le schede delle voci dell'album Isotopi, dal prologo al capitolo 3, hanno i loro testi: nello strato 1 una riga che dice che cos'è la voce, e sotto, in piccolo, a volte un'allusione da riconoscere; nello strato 2, sotto i dati, qualche frase in più.",
		"Le sagome di quelle voci hanno un indizio nuovo, che dice da dove viene la voce senza dire come si ottiene.",
	]},
	{"versione": "prototipo 2.4.1", "data": "2026-11-26", "voci": [
		"Dopo l'avviso di fine vita la stella di massa intermedia va più piano: la fase della cattura lenta dura circa 5 minuti nella prima run, invece di uno, e dà gli stessi elementi. Vale anche offline.",
		"La Cattura lenta di neutroni cresce più piano: nella fase la vedi passare dallo {38} al {82}, che nella prima run diventa il primo a quasi metà della fase.",
		"Le voci rare della supernova, come il Nocciolo che lampeggia e il Nocciolo calamita, arrivano per certo entro 20 tentativi.",
		"Offline ogni copia della Piccola stella che brucia tutto dà un po' più di ore che contano.",
	]},
	{"versione": "prototipo 2.4.0", "data": "2026-11-26", "voci": [
		"La ritaratura: il gioco ora segue i numeri nuovi del simulatore. I nodi degli eventi hanno dieci livelli e costano di più: la frequenza e i Grumi più grossi cambiano poco a ogni livello, e la raccolta automatica prende un evento non toccato su dieci per ogni livello, a turno. Se li avevi comprati, la metallicità che ci avevi speso è tornata spendibile.",
		"Il capitolo 3 ha i suoi nodi nell'albero: Accensione precoce (la nova scatta con meno {1}), Inviluppo comune (due ricette per run al banco, anche offline) e Trasferimento di massa (più {1} al compagno).",
		"Offline contano 2 ore, più un po' per ogni copia della Piccola stella che brucia tutto, fino a 24; e a album Isotopi pieno un giorno via vale un'ora di gioco.",
		"La Riserva di gas dà il triplo del gas a ogni tocco. La scorta di {26} che dà un achievement ora conta anche per la Tavola.",
	]},
	{"versione": "prototipo 2.3.9", "data": "2026-11-25", "voci": [
		"Con la scala grande, nel pannello dei generatori un soprannome che non ci sta intero non si taglia più a metà: resta il solo numero, \"Fusione {1}\". Il soprannome si legge nella riga di sopra e nelle schede.",
		"La scritta che sale da un evento preso vicino al bordo resta tutta dentro la scena: non finisce più sotto il pannello di sopra, anche con la riga di un achievement dei tocchi.",
	]},
	{"versione": "prototipo 2.3.8", "data": "2026-11-25", "voci": [
		"Nella Run si vede l'Accrescimento: un disco sottile di gas attorno all'equatore della stella porta granelli verso di lei, e dove li prende si accende un anello caldo, che pulsa più forte quanto più l'Accrescimento produce. Le stelle grandi crescono così, da un disco, anche dopo essersi accese.",
		"La scheda del Raggio cosmico ha il suo strato 2: che cosa sono i raggi cosmici e dove nascono.",
	]},
	{"versione": "prototipo 2.3.7", "data": "2026-11-25", "voci": [
		"Nello sfondo della Run la nana bianca nasce azzurra chiara, calda come una nana bianca giovane, e reset dopo reset si raffredda: diventa bianca e poi arancio chiaro, mentre si rimpicciolisce.",
	]},
	{"versione": "prototipo 2.3.6", "data": "2026-11-25", "voci": [
		"Il {79} e il {78} non arrivano più per caso: ogni kilonova ne fa un po', come l'{76} e l'{77}. Il {78} arriva dalla quarta kilonova, il {79} dalla quinta, e il loro livello sale con quanto ne hai.",
		"Le caselle nuove si mostrano sei per run invece di tre: all'apertura del capitolo 3 le vedi tutte molto prima.",
		"Con la Pulsazione un anello si chiude attorno alla stella: tocca quando arriva sul bordo e diventa verde.",
	]},
	{"versione": "prototipo 2.3.5", "data": "2026-11-25", "voci": [
		"La scheda dell'{76} dice che l'{76|184} decade secondo una misura sola, che aspetta ancora una conferma, come il {36|78}.",
	]},
	{"versione": "prototipo 2.3.4", "data": "2026-11-25", "voci": [
		"In Scegli la stella, se scegli una stella che non è la molto massiccia, la stella di neutroni lascia il posto del compagno, che torna a Nessuno: con le altre stelle prenderebbe un decimo dell'{1} senza dare niente. La puoi sempre rimettere.",
		"La scheda del {36} dice che il {36|78} decade secondo una misura sola, che aspetta ancora una conferma.",
		"La scheda del {92} dice anche quanto {92} c'è nel Sole oggi, misurato nei meteoriti.",
	]},
	{"versione": "prototipo 2.3.3", "data": "2026-11-25", "voci": [
		"Il capitolo 3 è tutto nel gioco. Ogni nova dà anche una copia di {3}: con le novae il {3} sale di livello, e la sua scorta d'{2} cresce.",
		"La Tavola arriva al {94}: {90}, {92} e {94}, che dà la kilonova, hanno la loro casella; quelle che arrivano più avanti stanno chiuse al loro posto.",
		"Gli elementi del capitolo 3 hanno le loro righe: con le kilonove si accendono, e la cattura lenta e il filo del {10} danno anche {45}, {47}, {63}, {79} e gli altri, uno dall'altro in fila.",
		"Le voci del capitolo 3 e i suoi elementi hanno i dati dello strato 2: quanto pesa una kilonova, quanto dura una binaria a raggi X, quanto {79} c'è nel Sole.",
	]},
	{"versione": "prototipo 2.3.2", "data": "2026-11-25", "voci": [
		"Al posto del compagno ora va anche la stella di neutroni: accanto alla stella molto massiccia le strappa gas e brilla nei raggi X. Al reset arriva il Nocciolo che divora la compagna.",
		"Con il nodo Rotazione, dal capitolo 3, la stella massiccia può finire per caso in una supernova magnetorotazionale, la Trottola che esplode: due getti, un Nocciolo calamita e un po' di {63}, {79}, {78}, {90} e {92}.",
		"Dopo ogni kilonova passa il Lampo dello scontro: un lampo gamma con la sua onda gravitazionale. Dura un istante: toccalo, e porta altri elementi della kilonova. Nell'albero, Lampi raccolti lo prende da solo.",
		"Le voci e le righe del capitolo 3 negli album e nella Tavola arrivano con la prossima versione.",
	]},
	{"versione": "prototipo 2.3.1", "data": "2026-11-25", "voci": [
		"Dal capitolo 3, in alto a sinistra della stella, c'è il Banco: due resti dell'album diventano un'esplosione. Un pallino dice quando una ricetta si può fare; il banco si apre anche dal riepilogo.",
		"Due stelle di neutroni fanno una kilonova: la materia della cattura rapida, con elementi nuovi nella Tavola, un gruppo in più a ogni kilonova. Il {79} e il {78} arrivano per caso; dalla quinta anche il {94|244}.",
		"Dalla metallicità totale 80 due nane bianche fanno una supernova di tipo Ia: {26}, {28}, {25} e {24}, e +17 di metallicità.",
		"Una ricetta per run. Con il Reset automatico, mentre sei via, il banco la fa da solo: la kilonova, se no la Ia.",
		"La binaria a raggi X, la supernova magnetorotazionale e il lampo gamma arrivano con la prossima versione.",
	]},
	{"versione": "prototipo 2.3.0", "data": "2026-11-25", "voci": [
		"Si apre il capitolo 3, Coppie ed esplosioni: arriva alla metallicità totale 40, con la stella di neutroni, la nana bianca e il buco nero nell'album.",
		"In Scegli la stella, sotto le stelle, scegli il compagno: un resto dell'album che sta accanto alla stella e le prende un decimo del suo {1}. Resta per le run dopo, finché non lo cambi.",
		"Una nana bianca al posto brucia quel {1} in novae che si ripetono: ogni nova dà una Brace che si riaccende, un po' di {3} e il {4|7}; con la nana bianca rara il {11|22}.",
		"Nella scena la nana bianca ha il suo disco: il gas della stella le arriva in un filo, e una barra dice quanto manca alla prossima nova. Le novae continuano anche mentre sei via.",
		"Il banco delle ricette, la binaria a raggi X e le altre esplosioni del capitolo arrivano con le prossime versioni.",
	]},
	{"versione": "prototipo 2.2.6", "data": "2026-11-24", "voci": [
		"I quattro isotopi del prologo arrivano allo strato 2: il {1|2} riceve una copia quando il {1} sale di livello nella Tavola, il {2|3} e il {2|4} con il {2}, il {3|7} con il {3}. Una copia per reset, fino alla terza.",
		"La loro scheda dice a che livello del loro elemento arriva la copia dopo.",
	]},
	{"versione": "prototipo 2.2.5", "data": "2026-11-24", "voci": [
		"Nell'albero, sotto Eventi, dal capitolo 2 ci sono i nodi del Brillamento di nana rossa: Brillamenti più frequenti, a tre livelli, e Brillamenti raccolti. Costano come quelli di Berillio-8.",
		"Con Brillamenti raccolti un Brillamento che nessuno tocca dà lo stesso la sua voce e una copia della nana rossa.",
	]},
	{"versione": "prototipo 2.2.4", "data": "2026-11-24", "voci": [
		"La stella molto massiccia è azzurra: povera di metalli e senza rotazione, finisce da supergigante blu, a circa 20.000 gradi.",
		"Strato 2: il {32|76} e il {56|130} decadono, in circa 2 × 10²¹ anni, e non contano più tra gli isotopi stabili. Il {32} ne ha 4, il {56} 5.",
		"La scheda del collasso diretto dice che cosa fa una supergigante blu che collassa: un lampo di qualche ora, poi qualche settimana di luce in più.",
	]},
	{"versione": "prototipo 2.2.3", "data": "2026-11-23", "voci": [
		"Le liste scorrono anche se il dito parte da un bottone o da un riquadro: Scegli la stella, i generatori, la Tavola, gli album e l'albero. Un tocco preme il bottone, un trascinamento fa scorrere e non preme niente.",
	]},
	{"versione": "prototipo 2.2.2", "data": "2026-11-23", "voci": [
		"Il capitolo 2 è completo. In Scegli la stella c'è la nube troppo piccola: la comprimi per pochi secondi, brilla il Deuterio, ma la fusione non parte e resta una stella mancata. Niente reset e niente metallicità.",
		"Alla metallicità totale 40 arriva la nana rossa. Da lì, con la stella accesa, a volte una piccola stella rossa lontana ha un lampo: toccalo e avrai la sua voce e un'altra copia della nana rossa. Dura un istante, e ogni volta che lo manchi dura un po' di più.",
		"Le righe della Tavola del capitolo 2 agiscono: aiutano la cattura lenta e gli altri elementi della stella di massa intermedia. Con il {10} allo strato 2 e il {38} nella Tavola, la stella massiccia lascia un filo di {29}, {30}, {31}, {32}, {33}, {37} e {38}, e il {10|22}.",
		"Quando lo {40} arriva al livello 5 si apre la porta del suo picco: la cattura lenta comincia a dare {41}, {42} e {44}. Più avanti si aprono le porte del {56} e del {82}.",
		"Le voci e gli elementi del capitolo 2 hanno i dati dello strato 2, controllati sulle fonti. La nana nera ha la sua casella: non esiste ancora.",
		"Il {6|13} arriva quando la cattura lenta comincia a produrre, una copia a run.",
	]},
	{"versione": "prototipo 2.2.1", "data": "2026-11-23", "voci": [
		"Si apre la stella di massa intermedia: una run lenta, con tre generatori, che finisce quando il nucleo è tutto carbonio e ossigeno.",
		"All'avviso si apre la cattura lenta di neutroni, che si paga con il carbonio prodotto dopo l'avviso: dà stronzio, ittrio e zirconio, poi bario, poi soprattutto piombo. Aspettare paga in elementi.",
		"Il reset dell'intermedia è la Nebulosa planetaria: lascia una nana bianca e, se la cattura lenta è partita, il tecnezio. Chi aspetta abbastanza, con il nucleo che cresce, può trovare una nana bianca rara.",
		"La Tavola continua oltre lo zinco fino all'83, con le caselle del capitolo 2 al loro posto.",
		"La stella molto massiccia ora lascia anche la nube in espansione e la luce della supernova, tranne quando collassa senza supernova.",
	]},
	{"versione": "prototipo 2.2.0", "data": "2026-11-23", "voci": [
		"Comincia il capitolo 2, Destini stellari: si apre alla metallicità totale 40, e il riepilogo del reset lo annuncia.",
		"Dal capitolo 2 la stella nuova si sceglie: Nuova stella apre Scegli la stella, con una carta per ogni classe, che dice quanto pesa, come finisce, che cosa lascia e se manca nell'album.",
		"La stella molto massiccia: produce il doppio e all'avviso si ferma, senza attesa. Rende metà metallicità in metà tempo e lascia un buco nero; a volte collassa senza supernova. Dentro ha un inviluppo di {1} grosso, due terzi della stella.",
		"La stella di massa intermedia e la nube troppo piccola si aprono più avanti, con le prossime versioni.",
	]},
	{"versione": "prototipo 2.0.3", "data": "2026-11-23", "voci": [
		"I resti della supernova hanno un nome che dice come appaiono: la Nube in espansione, il Nocciolo di venti chilometri, il Nocciolo che lampeggia e il Nocciolo calamita.",
		"Il sodio ora è quello della brace riaccesa e il manganese il segno della brace, come le voci che citano.",
		"Gli achievement hanno un nome: 10 generazioni per i reset, Le ceneri della prima cenere per una fusione completata, La catena della luce, e 5 raggi afferrati, 5 attimi afferrati o 10 grumi afferrati per gli eventi toccati.",
	]},
	{"versione": "prototipo 2.0.2", "data": "2026-11-23", "voci": [
		"Gli eventi hanno i loro achievement, e contano solo i tocchi del tuo dito, non la raccolta automatica. A 5, 10 e 20 tocchi di {4|8} o del Raggio cosmico la loro garanzia diventa più rapida, per sempre: {4|8} resta più a lungo a schermo dopo ogni volta che lo manchi, e le voci rare del Raggio arrivano prima.",
		"A 10, 25, 50 e 100 Grumi toccati arriva una scorta di {1} per la run dopo: l'idrogeno di tanti Grumi quanti ne hai toccati.",
	]},
	{"versione": "prototipo 2.0.1", "data": "2026-11-23", "voci": [
		"Lo strato 2 delle voci e degli elementi del capitolo 1 ha i suoi dati veri, controllati sulle fonti: per un isotopo quanto vive, in che cosa decade e dove nasce; per un resto stellare da che cosa nasce, quanto pesa, quanto è grande e quanto dura; per un elemento quanto è stretto il suo nucleo, dove nasce, quanto ce n'è nel Sole e quali isotopi stabili ha.",
	]},
	{"versione": "prototipo 2.0.0", "data": "2026-11-23", "voci": [
		"Un'interfaccia nuova, in tutte le schermate: ogni bottone è grande abbastanza per il dito, e la scelta accesa si vede subito, nel selettore e nella barra in basso, che ha le sue icone.",
		"Nella Run il bottone di un generatore ha il costo dentro. Quando gli elementi non bastano dice fra quanto potrai comprare, e una barra mostra quanto del costo hai già. Gli altri elementi di una fusione stanno in una riga che si apre toccandola.",
		"Il reset ha il bordo arancio: l'arancio pieno è solo per comprare. Gas e calore stanno in una fascia in fondo alla scena, non più sopra la stella.",
		"Dietro la stella, a ogni reset, resta la stella chiusa: le stelle di neutroni si mettono in fila nella fascia della galassia, come la Via Lattea vista da dentro.",
		"L'Albero dice quanta metallicità avrai dopo il reset e, per ogni nodo, se ti basterà o quanto ne manca. I livelli si vedono a pallini, e un nodo completo ha la spunta.",
		"Gli album hanno una barra e il valore del loro bonus; le voci e gli elementi hanno una scheda sola, con gli strati in fila e i collegamenti tra un isotopo e il suo elemento. Il gesto indietro del telefono chiude una scheda.",
	]},
	{"versione": "prototipo 1.1.10", "data": "2026-11-22", "voci": [
		"Le scritte hanno tre grandezze sole, e nessuna è più piccola di prima: le caselle degli album e i numeri nei tasselli si leggono meglio. Negli isotopi la massa resta piccola in alto e il numero è più grande.",
		"Nell'ingranaggio puoi rimpicciolire o ingrandire tutto il gioco: 80, 100, 115 o 130 per cento. Il gioco se lo ricorda.",
	]},
	{"versione": "prototipo 1.1.9", "data": "2026-11-22", "voci": [
		"Il bottone per comprare un generatore è più piccolo e dice quanti livelli compri: +1, +10. Sta in alto, accanto al nome e al costo, e non si allunga più su tutto il generatore.",
		"I numeri delle tabelle non si tagliano più con i puntini: le loro colonne sono larghe quanto il numero più lungo.",
	]},
	{"versione": "prototipo 1.1.8", "data": "2026-11-22", "voci": [
		"Il numero di un elemento sta in un tassello chiaro, come una casella della tavola: non si confonde più con le quantità. Per questo niente più virgola e due punti: {8} quello che torna, {8} 11.737.",
		"Un isotopo ha la sua massa piccola nel tassello, come nella scrittura degli scienziati: {6|12} è il 6 di massa 12.",
	]},
	{"versione": "prototipo 1.1.7", "data": "2026-11-22", "voci": [
		"Il litio adesso serve: dallo strato 2, quando la stella si accende, ti dà una scorta di elio, una parte del prossimo livello della fusione dell'elio. Più copie di litio, più scorta; al tetto, un livello intero.",
	]},
	{"versione": "prototipo 1.1.6", "data": "2026-11-22", "voci": [
		"Il frammento del Raggio cosmico segue la spallazione vera: su 30 frammenti, in media 12 di litio, 1 di berillio e 17 di boro. Il berillio è il più raro dei tre.",
	]},
	{"versione": "prototipo 1.1.5", "data": "2026-11-22", "voci": [
		"La metallicità resta un numero intero: prima, dopo certi acquisti, 4 era in realtà un pelo meno di 4, e un nodo da 4 non si comprava.",
	]},
	{"versione": "prototipo 1.1.4", "data": "2026-11-22", "voci": [
		"Nell'elenco degli elementi Prodotto va in fondo: prima Disponibile, poi Al secondo.",
	]},
	{"versione": "prototipo 1.1.3", "data": "2026-11-22", "voci": [
		"L'elenco degli elementi ha anche la colonna Disponibile, quanto puoi ancora spendere, come la striscia: i costi dei generatori si confrontano con lei.",
	]},
	{"versione": "prototipo 1.1.2", "data": "2026-11-22", "voci": [
		"Il gas si tocca attorno alla stella, il calore e la pulsazione sulla stella: un tocco non agisce più su due cose insieme.",
		"La barra del calore diventa verde quando il bonus è pieno.",
	]},
	{"versione": "prototipo 1.1.1", "data": "2026-11-22", "voci": [
		"La scheda di 3, 4 e 5 conta le copie anche per il livello e per lo strato 2: con 3 copie lo strato 2 è aperto. Prima la scheda guardava il totale prodotto e restava al livello 0.",
	]},
	{"versione": "prototipo 1.1.0", "data": "2026-11-22", "voci": [
		"Nell'albero c'è il gruppo Tocco: tre modi di toccare la stella accesa, da comprare con la metallicità. Senza, la stella accesa si tocca solo per gli eventi.",
		"Riserva di gas: ogni tocco fa cadere sulla stella il gas di qualche secondo di accrescimento. La riserva tiene 10 tocchi e si ricarica da sola: i pallini in basso a sinistra.",
		"Compressione del nucleo: ogni tocco scalda il nucleo e le fusioni vanno più forte finché la barra del calore passa il segno. Troppo calore e la stella si gonfia: per 10 secondi niente bonus.",
		"Pulsazione: con abbastanza metalli, da 94 di metallicità totale, la stella pulsa. Il primo tocco di ogni pulsazione, quando la stella è più stretta, dà qualche secondo delle fusioni.",
		"I nodi dei Grumi dicono \"gas\" invece di un numero.",
	]},
	{"versione": "prototipo 1.0.0", "data": "2026-11-22", "voci": [
		"Sulla stella compaiono gli eventi: qualcosa da toccare prima che sparisca.",
		"Il Grumo di gas in caduta entra dal bordo e cade sulla stella: toccalo prima che arrivi e ti dà un po' di 1, anche durante l'innesco.",
		"Con la Fusione 2 - la prima cenere accesa, 4, massa 8 compare un istante nel nucleo. Ogni volta che lo manchi resta a schermo un po' di più.",
		"Dopo la prima supernova il Raggio cosmico attraversa la stella: porta voci rare e frammenti di 3, 4 e 5, che salgono di livello con le copie.",
		"Nell'albero, sotto Eventi, si comprano eventi più frequenti, Grumi più grossi e la raccolta automatica.",
	]},
	{"versione": "prototipo 0.8", "data": "2026-11-22", "voci": [
		"La stella sta da sola, più grande e al centro della sua scena, senza la lastra sotto.",
		"In alto la fascia della fotocamera resta nera: i numeri non ci finiscono più sotto.",
		"Il bottone del reset sta nell'angolo in alto a destra della scena della stella. Al suo posto c'è l'ingranaggio, che apre le Novità di tutte le versioni.",
		"I nomi sono gli stessi ovunque, come nel Cosmo prima degli esseri umani: un elemento è il suo numero di protoni, con il soprannome dove c'è spazio (8, quello che torna); un isotopo è il numero e la massa (6, massa 12); una fusione prende il nome del suo combustibile (Fusione 2 - la prima cenere).",
		"Le Novità hanno una X in alto a destra, e si chiudono anche toccando fuori. Il titolo resta fermo in alto e sotto scorre il resto.",
		"L'elenco degli elementi è una tabella: l'elemento, quanto ne hai prodotto e quanto ne produci al secondo.",
		"Le cose dello stesso tipo hanno la stessa misura ovunque: i bottoni delle liste sono tutti larghi uguali, e nelle tabelle i numeri stanno a destra.",
	]},
	{"versione": "prototipo 0.7", "data": "2026-11-22", "voci": [
		"La stella non si nasconde più: sta in alto, sempre in vista, e i generatori stanno sotto, sempre aperti. Gli elementi sono in una striscia; la freccia apre l'elenco intero.",
		"La stella è in sezione: dentro si vedono i suoi strati, grandi quanto la loro massa in una stella vera di 20 masse solari, e le fusioni che bruciano ai loro bordi.",
		"Ogni strato compare quando si accende la fusione che lo fa, e il nucleo di 26 cresce con il 26 prodotto fino alla fine della stella.",
	]},
	{"versione": "prototipo 0.6", "data": "2026-11-22", "voci": [
		"Le righe della tavola agiscono: 7, 28, 16, 18, 21, 22, 23, 24 e 27 danno di più degli elementi che aiutano. Il riepilogo dice quanto.",
		"Ogni generatore mostra tutti gli elementi che produce, una riga per elemento: la Fusione 2 - la prima cenere dà anche 8.",
		"Gli achievement: i numeri di reset danno metallicità, i gruppi di risorse una scorta per la run dopo, la luce della supernova una copia in più.",
		"Offline il Reset automatico gioca run intere, e con la Rotazione i generatori si comprano da soli anche mentre sei via.",
		"Con il nodo Venti stellari 13, massa 26 può arrivare anche dai venti, all'avviso di fine vita.",
		"Dopo la prima run le caselle nuove si mostrano tre per run. Le sagome hanno un indizio, e dopo tre tentativi a vuoto dicono come si ottengono.",
	]},
	{"versione": "prototipo 0.5", "data": "2026-11-22", "voci": [
		"Corretto: dopo Supernova nella finestra di conferma il gioco restava fermo sulla conferma. Ora la conferma si chiude e si apre il riepilogo.",
	]},
	{"versione": "prototipo 0.4", "data": "2026-11-22", "voci": [
		"La Tavola è una griglia, quattro caselle per riga in ordine di protoni, come gli album: toccando una casella si apre la sua scheda.",
		"Elementi non è più nell'elenco degli album: la Tavola ha il suo bottone nella barra.",
		"I generatori sono una tabella: il nome con il livello, sotto il prodotto, quanto al secondo e il costo, sempre allo stesso posto.",
	]},
	{"versione": "prototipo 0.3", "data": "2026-11-22", "voci": [
		"La barra si riempie: Album e Tavola dalla partenza, l'Albero dopo la prima supernova. Una voce nuova ha un pallino finché non la apri.",
		"La Tavola: gli elementi per numero di protoni, con il livello e la scheda di ogni elemento.",
		"Gli album Isotopi e Destini stellari: le voci arrivano con la produzione e con la supernova, quelle rare per caso, con la garanzia.",
		"L'Albero del Cosmo: i nodi si comprano dopo la supernova con la metallicità spendibile.",
		"Il guadagno offline ora viene dagli strati dell'album Isotopi: all'inizio è piccolo, e cresce con l'album.",
	]},
	{"versione": "prototipo 0.2", "data": "2026-11-22", "voci": [
		"Questa finestra: dopo un aggiornamento dice che cosa è cambiato.",
		"La finestra \"Mentre eri via\" compare solo dopo almeno un minuto di assenza.",
		"Nel riepilogo della supernova i decimali hanno la virgola.",
	]},
	{"versione": "prototipo 0.1", "data": "2026-11-22", "voci": [
		"Il primo prototipo del capitolo 1: la nube, la stella, i generatori, il reset e l'offline.",
	]},
]


## Le versioni da mostrare: quelle piu nuove dell'ultima vista e non piu nuove di quella di adesso.
## "ultima_vista" vuota vuol dire prima installazione: non si mostra niente.
static func da_mostrare(ultima_vista: String, attuale: String) -> Array:
	if ultima_vista == "":
		return []
	var risultato := []
	for v in VERSIONI:
		if confronta(v["versione"], ultima_vista) > 0 and confronta(v["versione"], attuale) <= 0:
			risultato.append(v)
	return risultato


## Le versioni di prima della ripartenza della numerazione, dalla 0.1 alla 2.23.0, si chiamano "prototipo"
## nell'elenco (R-GEN-446): dopo la 2.23.0 viene la 1.0.0-alpha.1 (R-GEN-445).
const PROTOTIPO := "prototipo "


## Confronta due versioni: -1, 0 o 1 se a e piu vecchia, uguale o piu nuova di b. L'ordine e quello
## dell'elenco, non il numero (R-GEN-447): con la ripartenza la 1.0.0-alpha.1 viene dopo la 2.23.0, che
## come numero e piu grande. Una versione che non e nell'elenco viene da un gioco piu nuovo di questo: e la
## piu nuova; due versioni che non ci sono si confrontano come numeri.
static func confronta(a: String, b: String) -> int:
	var pa := posizione(a)
	var pb := posizione(b)
	if pa == -1 and pb == -1:
		return _confronta_i_numeri(a, b)
	if pa == pb:
		return 0
	if pa == -1:
		return 1
	if pb == -1:
		return -1
	return 1 if pa < pb else -1


## La posizione di una versione in VERSIONI, 0 la piu nuova, -1 se non c'e. Una versione salvata prima
## della ripartenza, come "2.23.0", e il "prototipo 2.23.0" dell'elenco. I nomi delle versioni nuove si
## cercano prima, cosi la 1.0.0 stabile, quando ci sara, non e la 1.0.0 del prototipo. "0.2" e "0.2.0"
## sono la stessa versione.
static func posizione(versione: String) -> int:
	for i in VERSIONI.size():
		if VERSIONI[i]["versione"] == versione:
			return i
	for i in VERSIONI.size():
		var nome: String = VERSIONI[i]["versione"]
		if nome.begins_with(PROTOTIPO) and not versione.contains("-") \
				and _confronta_i_numeri(nome.trim_prefix(PROTOTIPO), versione.trim_prefix(PROTOTIPO)) == 0:
			return i
	return -1


## Il nome di una versione da mostrare a schermo: "Versione 1.0.0-alpha.1", "Prototipo 2.23.0".
static func titolo(versione: String) -> String:
	if versione.begins_with(PROTOTIPO):
		return "Prototipo " + versione.trim_prefix(PROTOTIPO)
	return "Versione " + versione


## Due versioni scritte come "0.10" e "0.9", numero per numero: -1, 0 o 1. Come testo "0.10" verrebbe
## prima di "0.9"; come numeri viene dopo.
static func _confronta_i_numeri(a: String, b: String) -> int:
	var pezzi_a := a.split(".")
	var pezzi_b := b.split(".")
	for i in maxi(pezzi_a.size(), pezzi_b.size()):
		var x := int(pezzi_a[i]) if i < pezzi_a.size() else 0
		var y := int(pezzi_b[i]) if i < pezzi_b.size() else 0
		if x != y:
			return 1 if x > y else -1
	return 0
