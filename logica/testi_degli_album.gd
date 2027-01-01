class_name TestiDegliAlbum
extends RefCounted
## I testi delle voci degli album, che la scheda mostra (passo 7b della scaletta del progetto). Solo dati: li legge
## album.gd (testi_di, indizio_di), e la vista li fa passare da Nomi.nel_testo, che mette i nomi del Cosmo al
## posto dei nomi umani degli elementi e degli isotopi (R-COS-789).
##
## Vengono da docs/cosmo/01-design-testi.md, una riga per voce, verificati sulle fonti: l'album Isotopi dal prologo
## al capitolo 3 (da R-COS-1034 a R-COS-1061, scritti il 2026-11-26) e l'album Destini stellari dei capitoli 1-3
## (da R-COS-1063 a R-COS-1082, scritti il 2026-11-27) e l'album Galassia del capitolo 4 (da R-COS-1183 a
## R-COS-1200, scritti il 2026-11-27, nel prototipo dalla 2.6.0) e l'album Pianeti del capitolo 5 (da R-COS-1201
## a R-COS-1214, scritti il 2026-11-27, nel prototipo dalla 2.9.0). Le regole dei testi sono in docs/02-regole-dei-mondi.md
## (da R-GEN-380 a R-GEN-386):
## - "riga": la riga dello strato 1, circa 15-20 parole (R-GEN-380);
## - "contorno": la riga di contorno con l'allusione, sotto lo strato 1; solo dove c'e un'allusione che regge
##   (R-GEN-381, R-GEN-382);
## - "testo": il testo dello strato 2, 2-3 frasi accanto ai dati (R-GEN-383);
## - "indizio": l'indizio della sagoma, che dice da dove viene la voce senza dire la via (R-GEN-384).
## Le voci che non sono qui non hanno ancora i loro testi: le scrivono le prossime sessioni del passo 7b.
## I testi degli elementi della Tavola stanno in testi_degli_elementi.gd (TestiDegliElementi), divisi da qui il
## 2026-11-28 per lasciare posto ai testi dei capitoli 5-7 (R-GEN-365).

const TESTI := {
	"Deuterio": {
		"riga": "Un protone e un neutrone legati insieme: il primo nucleo che si forma dopo il Big Bang.",
		"contorno": "Fu-sio-ne!",
		"testo": "Il Big Bang ha fatto i nuclei un pezzo alla volta, e il primo passo è questo: un protone e un neutrone che restano insieme. All'inizio faceva così caldo che la luce lo rompeva subito. Quando ha retto, in pochi minuti è nato quasi tutto l'elio.",
		"indizio": "È rimasto dai primi minuti dell'universo, e nessuna stella lo rifà."},
	"Elio-3": {
		"riga": "Due protoni e un neutrone: un elio più leggero del solito, lasciato in poche tracce dal Big Bang.",
		"testo": "Per fare l'elio in un colpo solo, quattro nuclei dovrebbero incontrarsi nello stesso istante: non succede praticamente mai. In due, invece, sì. Perciò una stella lo fa a tappe. L'elio-3 è quella di mezzo: ha tre pezzi, dove l'elio comune ne ha quattro.",
		"indizio": "Il Big Bang ne lasciò poco, accanto all'elio comune."},
	"Elio-4": {
		"riga": "Due protoni e due neutroni legati stretti: circa un quarto della materia uscita dal Big Bang.",
		"testo": "Di tutti i nuclei leggeri è quello legato più stretto. Per questo, nei primi minuti dopo il Big Bang, quasi tutti i neutroni finirono qui dentro, e circa un quarto della materia diventò elio. La maggior parte dell'elio di oggi è ancora quello.",
		"indizio": "Il Big Bang ne lasciò tanto, e le stelle continuano a farlo."},
	"Litio-7": {
		"riga": "Tre protoni e quattro neutroni: il più pesante dei nuclei lasciati dal Big Bang, e un conto che non torna.",
		"contorno": "Houston, abbiamo un problema.",
		"testo": "I calcoli dicono quanto litio ha fatto il Big Bang. Nelle stelle più antiche, però, se ne vede circa tre volte meno. Forse l'hanno consumato le stelle stesse, forse ci sfugge un pezzo di fisica: non si sa ancora.",
		"indizio": "Il Big Bang ne lasciò tracce; altro ne fanno i raggi cosmici e le stelle."},
	"Carbonio-12": {
		"riga": "Tre nuclei di elio-4 che si incontrano quasi nello stesso istante: così le stelle fanno il carbonio.",
		"contorno": "Uno per tutti, e tre per un carbonio.",
		"testo": "Tre nuclei di elio che si incontrano quasi sempre si separano subito. Ma il carbonio può nascere carico di energia proprio nella misura giusta, e così l'incontro riesce molto più spesso. Questa misura fu prevista prima di trovarla: senza, di carbonio ce ne sarebbe pochissimo.",
		"indizio": "Nasce quando la stella brucia la cenere della sua prima fusione."},
	"Berillio-8": {
		"riga": "Due nuclei di elio uniti per un istante brevissimo: poi si separa di nuovo.",
		"contorno": "Come lacrime nella pioggia.",
		"testo": "Quattro protoni e quattro neutroni stanno meglio divisi in due nuclei di elio: per questo si rompe quasi appena nato. Ma dove l'elio brucia se ne forma di continuo, e ogni tanto un terzo nucleo di elio lo trova ancora intero: nasce il carbonio.",
		"indizio": "Compare per un attimo dove la stella brucia elio."},
	"Neon-20": {
		"riga": "La cenere del carbonio, e il combustibile del turno dopo.",
		"contorno": "Senza di lui, le insegne di Kamurocho resterebbero spente.",
		"testo": "Una stella grande brucia a turni: quando un combustibile finisce il cuore si stringe, si scalda, e brucia la cenere di prima. Il neon è la cenere del carbonio, e il turno dopo tocca a lui. Quasi sempre ogni turno è più breve di quello prima.",
		"indizio": "Nasce quando la stella brucia il carbonio."},
	"Magnesio-24": {
		"riga": "Quello che lascia soprattutto il neon quando brucia: la stella usa la cenere della sua cenere.",
		"testo": "Due nuclei di neon non si uniscono tra loro: hanno dieci protoni ciascuno, e si respingono troppo. Prima che faccia abbastanza caldo, è la luce a romperne uno in un ossigeno e un nucleo di elio. L'altro neon prende quell'elio, ed è magnesio.",
		"indizio": "Nasce quando la stella brucia il neon."},
	"Silicio-28": {
		"riga": "Quello che lascia soprattutto l'ossigeno quando brucia, ed è l'ultimo combustibile della stella.",
		"contorno": "Il guscio di molti fantasmi.",
		"testo": "Perché il silicio, l'ultimo combustibile, dura così poco? La stella ormai perde moltissima energia con i neutrini, particelle che l'attraversano quasi senza fermarsi. Per reggere il suo peso deve bruciare sempre più in fretta.",
		"indizio": "Nasce quando la stella brucia l'ossigeno."},
	"Zolfo-32": {
		"riga": "Insieme al silicio, la cenere che resta quando l'ossigeno ha finito di bruciare.",
		"testo": "Quasi 95 atomi di zolfo su cento sono così: 16 protoni e 16 neutroni. Nelle stelle grandi molti nuclei crescono prendendo un nucleo di elio alla volta, cioè due protoni e due neutroni: anche per questo tanti nuclei comuni hanno numeri pari e uguali.",
		"indizio": "Nasce quando la stella brucia l'ossigeno."},
	"Nichel-56": {
		"riga": "Esce radioattivo dall'esplosione della supernova: in sei giorni ne resta metà, e diventa cobalto.",
		"testo": "Nell'esplosione la parte più interna e calda diventa soprattutto questo: 28 protoni e 28 neutroni. Ma ha troppi protoni per durare. In sei giorni metà diventa cobalto, e l'energia che esce fa brillare la supernova.",
		"indizio": "Nasce nell'esplosione di una stella massiccia."},
	"Cobalto-56": {
		"riga": "Quello che tiene accesa una supernova per mesi: in 77 giorni ne resta metà, e diventa ferro.",
		"contorno": "Scambio equivalente: dai luce, ricevi ferro.",
		"testo": "Dopo qualche settimana il nichel della supernova è quasi finito, e la luce dipende dal cobalto che ha lasciato. In 77 giorni ne resta metà, e la luce cala quasi allo stesso ritmo: guardando una supernova spegnersi si vede un elemento che diventa un altro.",
		"indizio": "Nasce dal nichel della supernova, dopo l'esplosione."},
	"Ferro-56": {
		"riga": "Il ferro più comune: è uscito dalle esplosioni delle stelle come nichel, ed è cambiato dopo.",
		"testo": "Quasi tutto il ferro, anche quello del tuo sangue, è uscito da stelle esplose come nichel radioattivo. Uno alla volta, due protoni sono diventati neutroni: prima cobalto, poi ferro. Adesso è stabile, e non cambia più.",
		"indizio": "È l'ultimo anello di una catena che parte nell'esplosione."},
	"Titanio-44": {
		"riga": "Cenere radioattiva del cuore dell'esplosione: in 59 anni ne resta metà.",
		"testo": "Nasce nella parte più interna dell'esplosione, e in 59 anni ne resta metà: per questo si vede ancora nei resti di stelle esplose da qualche secolo. In uno di questi resti sta a grumi, non sparso in modo uguale: quella stella non è esplosa come una palla perfetta.",
		"indizio": "Nasce nel cuore dell'esplosione di una stella massiccia."},
	"Alluminio-26": {
		"riga": "Radioattivo, vive circa un milione di anni: per questo ce n'è ancora, sparso nella galassia di oggi.",
		"contorno": "La fiamma non si è mai spenta.",
		"testo": "Dura circa un milione di anni, un attimo per la Galassia. Eppure la sua luce gamma arriva da tutto il disco. Vuol dire che è nato da poco: le stelle fanno nuclei nuovi anche adesso.",
		"indizio": "Lo spargono le stelle massicce, con i venti o esplodendo."},
	"Ferro-60": {
		"riga": "Ferro radioattivo che viene dalle stelle grandi: ne resta metà dopo 2,6 milioni di anni.",
		"testo": "Ne resta metà dopo 2,6 milioni di anni: quello che c'era quando nacque la Terra è sparito. Eppure nei fondali dell'oceano se ne trova qualche traccia. È arrivata dallo spazio, da stelle esplose non lontano da noi negli ultimi milioni di anni.",
		"indizio": "Nasce nei gusci di una stella massiccia, e ne esce solo quando esplode."},
	"Litio-6": {
		"riga": "Un litio leggero che nessuna stella sa fare: nasce quando un raggio cosmico spezza un nucleo.",
		"contorno": "Sei già spezzato.",
		"testo": "Il litio ha due forme stabili. Quella con quattro neutroni viene dal Big Bang, dalle stelle e dai raggi cosmici; questa, con tre, quasi solo da nuclei più grandi spezzati dai raggi cosmici. Per questo è rara: quasi 8 atomi di litio su cento.",
		"indizio": "Nasce solo dai frammenti di un nucleo colpito da un raggio cosmico."},
	"Berillio-9": {
		"riga": "L'unico berillio stabile: nasce soltanto da nuclei spezzati dai raggi cosmici.",
		"testo": "Può nascere solo dai raggi cosmici, e per questo fa da contatore. Quanto berillio c'è in una stella vecchia dice quanti nuclei i raggi cosmici avevano già spezzato, prima che lei nascesse.",
		"indizio": "Nasce solo dai frammenti di un nucleo colpito da un raggio cosmico."},
	"Boro-10": {
		"riga": "Un boro nato da nuclei spezzati nello spazio, bravissimo a catturare neutroni.",
		"testo": "Nasce nello spazio, quando un raggio cosmico spezza un nucleo più grande. Cattura molto bene i neutroni lenti, e quando ne prende uno si rompe in litio ed elio. Per questo si usa nelle centrali nucleari, e in una cura contro certi tumori.",
		"indizio": "Nasce solo dai frammenti di un nucleo colpito da un raggio cosmico."},
	"Boro-11": {
		"riga": "Il boro più comune: lo fanno i raggi cosmici, forse con un aiuto delle stelle che esplodono.",
		"testo": "I raggi cosmici dovrebbero farne circa due volte e mezzo più del boro-10. Nel Sistema Solare però ce n'è quattro volte tanto: qualcos'altro ne fa. Un'ipotesi sono i neutrini delle supernove: sono così tanti che qualcuno colpisce un carbonio e ne stacca un pezzo.",
		"indizio": "Nasce soprattutto dai frammenti di un nucleo colpito da un raggio cosmico."},
	"Raggio cosmico": {
		"riga": "Un nucleo lanciato quasi alla velocità della luce: quando ne colpisce un altro, lo manda in pezzi.",
		"contorno": "Ka-me-ha-me… troppo tardi, è già passato.",
		"testo": "Quasi sempre è un protone solo. Ne arrivano di continuo anche qui, ma l'aria fa da scudo: urtandola, vanno in pezzi. Da dove partano tutti non si sa ancora: una delle sorgenti sono i resti delle stelle esplose.",
		"indizio": "Li accelerano i resti delle stelle esplose."},
	"Tecnezio-99": {
		"riga": "Nessun tecnezio dura: se lo si vede in una stella, quella stella lo sta facendo adesso.",
		"testo": "Ne resta metà dopo 211.000 anni, e una stella vive molto di più. Nel 1952 lo si riconobbe nella luce di certe stelle giganti: non poteva essere antico, dovevano averlo fatto loro. Fu una prova che gli elementi nascono nelle stelle.",
		"indizio": "Nasce nelle giganti che catturano neutroni lentamente."},
	"Azoto-14": {
		"riga": "Quasi tutto l'azoto dell'aria che respiri: l'hanno lasciato le stelle che bruciano idrogeno.",
		"contorno": "Tu non passerai. Almeno, non in fretta.",
		"testo": "Quasi otto parti su dieci dell'aria che respiri sono azoto, e quasi tutto è di questo tipo. È nato dentro stelle in cui un carbonio ha preso protoni. Il passo dopo è molto lento, e così ne resta tanto.",
		"indizio": "Si accumula dove l'idrogeno brucia insieme a carbonio, azoto e ossigeno."},
	"Carbonio-13": {
		"riga": "Un carbonio con un neutrone in più: è lui a dare i neutroni a molte stelle giganti.",
		"testo": "Molti elementi pesanti nascono nelle stelle giganti prendendo neutroni. Ma quei neutroni da dove vengono? Soprattutto da qui: questo carbonio ne ha uno in più del solito. Quando prende un nucleo di elio diventa ossigeno, e quel neutrone resta libero.",
		"indizio": "Nasce quando un carbonio cattura un protone, nelle stelle giganti."},
	"Neon-22": {
		"riga": "Nasce dall'azoto quando l'elio brucia, e dà neutroni alle stelle più grandi.",
		"testo": "Comincia da un azoto che prende due nuclei di elio, uno dopo l'altro. Se ne prende un terzo, può diventare magnesio e liberare un neutrone. Nelle stelle grandi vengono da qui quasi tutti i neutroni che servono a fare elementi più pesanti.",
		"indizio": "Nasce dall'azoto, quando l'elio brucia."},
	"Berillio-7": {
		"riga": "Berillio radioattivo: in 53 giorni ne resta metà, e diventa litio.",
		"testo": "Per cambiare ha bisogno di un elettrone: uno di quelli attorno cade nel nucleo, un protone diventa neutrone, ed è litio. Ne resta metà dopo 53 giorni. Ne nasce quando esplode la superficie di una nana bianca: così arriva una parte del litio della Galassia.",
		"indizio": "Nasce nell'esplosione sulla superficie di una nana bianca che prende gas dalla compagna."},
	"Sodio-22": {
		"riga": "Sodio radioattivo che emette antimateria: lo fanno le esplosioni sulle nane bianche.",
		"testo": "Un suo protone diventa neutrone, ed esce un positrone: è uguale a un elettrone, ma con la carica opposta. È antimateria. Appena incontra un elettrone spariscono tutti e due, e resta luce. Lo fanno certe esplosioni sulle nane bianche.",
		"indizio": "Nasce nelle esplosioni sulle nane bianche di ossigeno e neon."},
	"Plutonio-244": {
		"riga": "Il plutonio che dura di più: nasce solo dove i neutroni arrivano a raffica.",
		"contorno": "Grande Giove!",
		"testo": "Nasce solo dove i neutroni arrivano a raffica. Nei fondali dell'oceano se ne sono trovati pochissimi atomi, caduti dallo spazio negli ultimi milioni di anni. Sono la traccia di quegli eventi, ma quali e quando non si sa ancora.",
		"indizio": "Nasce solo quando i nuclei catturano neutroni a raffica."},
	# L'album Destini stellari dei capitoli 1-3 (sessione 7b-2, da R-COS-1063 a R-COS-1082). Le sagome della
	# Pulsar, della Nana bianca di ossigeno, neon e magnesio e del Collasso diretto dicono anche da che cosa
	# dipende la voce (R-COS-1062).
	"Resto di supernova": {
		"riga": "Gli strati di una stella esplosa, che corrono nello spazio e spazzano il gas che incontrano.",
		"contorno": "Tu sei già morto.",
		"testo": "Una stella esplosa lancia i suoi strati a migliaia di chilometri al secondo. Urtano il gas attorno, lo spingono e lo scaldano a milioni di gradi. Dentro ci sono gli elementi fatti dalla stella: mescolandosi a quel gas, finiranno in stelle nuove.",
		"indizio": "È ciò che resta degli strati di una stella esplosa."},
	"Stella di neutroni": {
		"riga": "Il nucleo di una stella massiccia, schiacciato in una sfera di circa venticinque chilometri più pesante del Sole.",
		"contorno": "Altro che stanza della gravità.",
		"testo": "Se un atomo fosse grande come uno stadio, il nucleo sarebbe una biglia in mezzo al campo: il resto è quasi vuoto. Quando il cuore di certe grandi stelle crolla, quel vuoto si chiude. Resta una palla di neutroni, più pesante del Sole, larga come una città.",
		"indizio": "Resta al centro quando una stella massiccia esplode."},
	"Pulsar": {
		"riga": "Una stella di neutroni che gira con un fascio storto: la vediamo lampeggiare ogni volta che passa su di noi.",
		"testo": "Lampeggia, ma la sua luce non si accende e non si spegne: gira. Manda due fasci storti rispetto all'asse, e noi vediamo un lampo ogni volta che uno passa di qui, come con un faro. Quelle con i fasci puntati altrove non le vediamo lampeggiare.",
		"indizio": "Una stella di neutroni che gira: dipende dall'orientamento del fascio."},
	"Magnetar": {
		"riga": "Una stella di neutroni che brilla perché il suo campo magnetico enorme si consuma.",
		"contorno": "Magneto approverebbe.",
		"testo": "Il suo campo magnetico è da cento a mille volte più forte di quello delle altre stelle di neutroni, che è già fortissimo. È così forte che può torcere la crosta della stella: quando la crosta si muove, libera tantissima energia. È quel campo, consumandosi, a farla brillare.",
		"indizio": "Una stella di neutroni nata con un campo magnetico enorme."},
	"Grumo di gas in caduta": {
		"riga": "Un grumo del disco attorno a una stella giovane, che cade sulla stella e la fa brillare di colpo.",
		"contorno": "Itadakimasu!",
		"testo": "Una stella giovane non cresce piano, cresce a scatti. A volte dal disco le cade addosso molto gas in poco tempo, e la stella brilla, nei casi più forti, circa cento volte di più. Che cadano proprio grumi del disco è una delle ipotesi.",
		"indizio": "Cade da un disco di gas attorno a una stella che nasce."},
	"Nana bruna": {
		"riga": "Una nube che si stringe come per fare una stella, ma con troppo poca massa per accendere l'idrogeno.",
		"contorno": "Magikarp usa Splash! Ma non succede nulla!",
		"testo": "Nasce come una stella, da una nube che si stringe. Ma ha troppa poca massa: il centro non si scalda abbastanza da unire l'idrogeno comune. Così non si accende mai davvero, e per miliardi di anni si raffredda e basta.",
		"indizio": "Nasce da una nube con troppo poca massa per accendersi."},
	"Nana rossa": {
		"riga": "La stella più piccola che accende l'idrogeno: lo brucia così piano che le più leggere durano migliaia di miliardi di anni.",
		"contorno": "Barbalbero direbbe che non c'è fretta.",
		"testo": "È piccola e brucia piano. Nelle più piccole il gas si rimescola tutto, da cima a fondo: quasi tutto l'idrogeno passa dal centro e viene usato. Per questo durano migliaia di miliardi di anni. L'universo è ancora troppo giovane: nessuna è mai finita.",
		"indizio": "Nasce da una nube con poca massa, ma abbastanza per accendersi."},
	"Nana bianca di carbonio e ossigeno": {
		"riga": "Il nucleo nudo di una stella di massa intermedia: più di mezzo Sole, in una sfera grande come la Terra.",
		"testo": "È il cuore di una stella come il Sole, dopo che gli strati esterni se ne sono andati. Non brucia più niente: brilla solo perché è ancora calda, e si raffredda per miliardi di anni. Ha più di mezza massa del Sole in una palla grande come la Terra.",
		"indizio": "È il nucleo che resta quando una stella di massa intermedia perde i suoi strati."},
	"Nana bianca di ossigeno, neon e magnesio": {
		"riga": "Il nucleo di una stella che ha fatto in tempo a bruciare il carbonio: una nana bianca pesante e piccola.",
		"contorno": "Piccola e pesantissima, come Mjölnir.",
		"testo": "Più una nana bianca è pesante, più è piccola: la gravità la schiaccia di più. Questa viene da una stella che ha fatto in tempo a bruciare anche il carbonio, ed è tra le più pesanti: più del Sole, in una palla che può essere poco più grande della Luna.",
		"indizio": "Il nucleo di una stella che ha bruciato anche il carbonio: dipende da quanto è cresciuto il nucleo."},
	"Nebulosa planetaria": {
		"riga": "Gli strati esterni di una stella di massa intermedia, soffiati via e accesi dalla nana bianca al centro.",
		"testo": "Con i pianeti non c'entra. Una stella come il Sole, alla fine, soffia via i suoi strati; il cuore nudo, caldissimo, li illumina da dentro e li fa brillare. Dura poco: in circa ventimila anni il gas si allarga e si spegne.",
		"indizio": "Nasce quando una stella di massa intermedia perde gli strati esterni."},
	"Buco nero stellare": {
		"riga": "Il cuore di una stella molto grande, crollato così tanto che da lui non esce niente, neanche la luce.",
		"contorno": "Lasciate ogni speranza, voi ch'entrate.",
		"testo": "Per lasciare un corpo bisogna correre abbastanza da vincere la sua gravità. Qui la materia è così concentrata che non basta nemmeno la velocità della luce: oltre un certo confine niente torna indietro. Non succhia tutto: da lontano attira come una stella con la stessa massa.",
		"indizio": "Resta quando collassa il nucleo di una stella molto massiccia."},
	"Collasso diretto, senza supernova": {
		"riga": "Una stella molto grande che crolla senza riuscire a esplodere: invece di una supernova, la stella sparisce.",
		"contorno": "Signor Stark, non mi sento tanto bene…",
		"testo": "Di solito una stella molto grande muore esplodendo. A volte, secondo i modelli, l'esplosione non parte o è troppo debole: la stella ricade su se stessa e diventa un buco nero. In cielo c'era una stella, e dopo non c'è quasi più niente.",
		"indizio": "Una stella molto massiccia che non riesce a esplodere: dipende dalla massa esatta della stella."},
	"Nana nera": {
		"riga": "Una nana bianca del tutto fredda e buia: non ne esiste ancora nessuna.",
		"contorno": "L'inverno è arrivato.",
		"testo": "Una nana bianca non ha più niente da bruciare: può solo raffreddarsi, fino a non brillare più. Ma ci vuole molto più dell'età dell'universo. Per questo non ne esiste ancora nessuna: i calcoli dicono che verranno, ma non le abbiamo mai viste.",
		"indizio": "Arriverà quando le nane bianche si saranno raffreddate del tutto."},
	"Brillamento di nana rossa": {
		"riga": "Un'esplosione magnetica sulla superficie di una nana rossa: per qualche minuto la stella brilla molte volte di più.",
		"contorno": "Super Saiyan, ma solo per un'ora.",
		"testo": "Il campo magnetico di una stella può torcersi. Quando le linee tese si spezzano e si riattaccano, l'energia esce tutta insieme: per qualche minuto la stella brilla molto di più. Un pianeta vicino può riceverne i raggi in pieno.",
		"indizio": "Scoppia sulla superficie di una nana rossa giovane."},
	"Nova": {
		"riga": "Una nana bianca che prende idrogeno dalla compagna: quando ne ha abbastanza, lo strato si accende tutto insieme.",
		"contorno": "Come la Fenice di Ikki: torna sempre.",
		"testo": "Una nana bianca ruba idrogeno alla stella che le gira vicino. Lo strato si accumula, si scalda, e a un certo punto si accende tutto insieme. Esplode solo la superficie: la nana bianca resta, ricomincia a rubare, e di solito dopo migliaia di anni succede di nuovo.",
		"indizio": "Esplode sulla superficie di una nana bianca che ha una compagna."},
	"Supernova di tipo Ia": {
		"riga": "Una nana bianca che esplode tutta: in un paio di secondi brucia la stella intera, e non resta niente.",
		"contorno": "Questa stella si autodistruggerà tra due secondi.",
		"testo": "Una nana bianca di carbonio e ossigeno non brucia più niente. Ma se prende materia da una stella vicina, o si fonde con un'altra nana bianca, il carbonio può riaccendersi: la fusione corre sempre più in fretta, e in un paio di secondi esplode tutta.",
		"indizio": "Nasce quando una nana bianca esplode tutta."},
	"Kilonova": {
		"riga": "Due stelle di neutroni che si avvicinano a spirale e si fondono: la materia espulsa cattura neutroni a raffica.",
		"contorno": "Altro che pietra filosofale.",
		"testo": "Due stelle di neutroni si girano attorno sempre più vicine, finché si scontrano. Una parte della materia schizza via, piena di neutroni: i nuclei ne prendono a raffica, e nascono oro, platino e altri elementi pesanti. I nuclei instabili, trasformandosi, scaldano la nube, che brilla per giorni.",
		"indizio": "Nasce dallo scontro di due stelle di neutroni."},
	"Binaria a raggi X": {
		"riga": "Una stella di neutroni che gira attorno a una supergigante e ne cattura il vento, brillando in raggi X.",
		"contorno": "Come Kirby: aspira tutto.",
		"testo": "Una stella di neutroni gira attorno a una stella enorme e ne raccoglie il vento. La sua gravità è fortissima: il gas ci cade sopra a una velocità altissima, e urtandola si scalda tantissimo. A quel calore la luce che esce sono raggi X.",
		"indizio": "Una stella di neutroni che vive accanto a una stella molto massiccia."},
	"Supernova magnetorotazionale": {
		"riga": "Nei modelli, una stella grande che gira velocissima e ha un campo magnetico forte esplode con due getti.",
		"contorno": "Gotta go fast!",
		"testo": "Se il cuore che crolla gira velocissimo e ha un campo magnetico forte, il campo si avvolge e spinge la materia fuori lungo l'asse, in due getti. Lo dicono i modelli: nessuna è mai stata riconosciuta con certezza. Potrebbero fare una parte degli elementi più pesanti.",
		"indizio": "Una stella massiccia che gira velocissima, con un campo magnetico forte."},
	"Lampo gamma e onda gravitazionale": {
		"riga": "Due stelle di neutroni che si scontrano: mandano onde gravitazionali e, subito dopo, un lampo di raggi gamma.",
		"contorno": "Ho avvertito un grande turbamento nella Forza.",
		"testo": "Due stelle di neutroni che si girano attorno fanno vibrare lo spazio stesso: è un'onda gravitazionale. Più si avvicinano, più vanno in fretta e più l'onda sale, fino allo scontro. Poi parte un lampo gamma. Nel 2017 sono arrivati tutti e due, a 1,7 secondi di distanza.",
		"indizio": "Arriva da lontano quando due stelle di neutroni si scontrano."},
	# L'album Galassia, del capitolo 4 (da R-COS-1183 a R-COS-1200, scritti il 2026-11-27): le voci del banco e
	# dell'evento del capitolo 4 hanno i loro testi quando entrano nel prototipo, con la sessione 9b-3.
	"Nube molecolare": {
		"riga": "Una nube di gas freddo e denso, dove l'idrogeno sta in molecole: è qui che nascono le stelle.",
		"testo": "Il gas caldo spinge verso fuori, e la gravità da sola non riesce a stringerlo. Qui dentro fa freddissimo, 10-20 gradi sopra lo zero assoluto: la spinta è debole, e nei punti più fitti la gravità vince. Il gas crolla su se stesso, e nascono stelle.",
		"indizio": "Si forma dove il gas della Galassia si raffredda e si addensa."},
	"Stelle di Popolazione III": {
		"riga": "Le prime stelle, fatte quasi solo di idrogeno ed elio: nessuno ne ha ancora vista una.",
		"contorno": "Le aspettiamo, come Godot.",
		"testo": "Il gas si raffredda soprattutto grazie agli elementi pesanti, e all'inizio non ce n'erano. Più caldo, per crollare aveva bisogno di più massa: per questo si pensa che le prime stelle fossero grandi e vivessero poco. Esplodendo fecero i primi elementi pesanti. Nessuno ne ha ancora vista una con certezza.",
		"indizio": "Le prime stelle, nate dal gas lasciato dal Big Bang."},
	"Stelle di Popolazione II": {
		"riga": "Stelle vecchie, povere di elementi pesanti: vivono soprattutto nell'alone della Galassia e negli ammassi globulari.",
		"testo": "Quando sono nate, 11-13 miliardi di anni fa, poche stelle erano già esplose: nel gas c'erano pochissimi elementi pesanti, e in loro anche. Sono ancora qui perché sono piccole e bruciano piano. Guardarle è come leggere il gas di allora.",
		"indizio": "Nascono quando il gas della Galassia ha ancora pochi metalli."},
	"Stelle di Popolazione I": {
		"riga": "Stelle ricche di elementi pesanti, come il Sole: vivono nel disco della Galassia, e ne nascono ancora oggi.",
		"testo": "Ogni generazione di stelle lascia nel gas un po' di elementi nuovi. Queste sono nate dopo tante altre, e ne hanno di più: il Sole è una di loro. Con quegli elementi si fanno anche i pianeti: più una stella ne ha, più spesso ha pianeti giganti.",
		"indizio": "Nascono dal gas già ricco delle ceneri di molte stelle."},
	"Prime galassie": {
		"riga": "Le prime galassie: brillavano già meno di 300 milioni di anni dopo il Big Bang, piene di stelle giovani.",
		"testo": "Guardare lontano è guardare indietro: la loro luce è partita oltre 13 miliardi di anni fa. Le vediamo com'erano, piccole, fitte e piene di stelle giovani. Si scontravano e si univano spesso, ed è anche così che le galassie sono cresciute.",
		"indizio": "Si accesero quando l'universo era ancora giovanissimo."},
	"Ammasso globulare": {
		"riga": "Una sfera di stelle vecchie, legate dalla gravità, che gira attorno al centro della Galassia: ce ne sono circa 150.",
		"testo": "Centinaia di migliaia di stelle, nate quasi tutte insieme e tenute dalla gravità: ognuna gira attorno al centro da miliardi di anni. Le più grandi sono già morte. Guardando quali restano si ricava l'età: tra 11,5 e 13,5 miliardi di anni.",
		"indizio": "Si formò quando la Galassia era giovane, e vive nel suo alone."},
	"Ammasso aperto": {
		"riga": "Un gruppo di stelle nate insieme dalla stessa nube, nel disco della Galassia: da poche decine a poche migliaia.",
		"testo": "Le stelle nascono in gruppo, dalla stessa nube. Qui sono poche, e la loro gravità non basta a tenerle insieme per sempre: una alla volta si perdono nella Galassia. In circa un miliardo di anni il gruppo quasi sempre si scioglie. Forse è successo anche al Sole.",
		"indizio": "Nasce quando una nube molecolare si condensa in stelle."},
	"Disco spesso": {
		"riga": "Il disco più antico della Galassia: ha cominciato a fare stelle 13 miliardi di anni fa.",
		"testo": "È la parte più antica del disco della Galassia: le sue stelle hanno cominciato a nascere circa 13 miliardi di anni fa. Salgono e scendono molto più di quelle giovani. Si pensa che a scuoterlo sia stata anche una galassia più piccola, caduta dentro la nostra.",
		"indizio": "Si formò per primo, nella giovinezza della Galassia."},
	"Disco sottile": {
		"riga": "Il disco più giovane della Galassia, sottile e largo: qui nascono ancora oggi le stelle.",
		"testo": "Perché la Galassia è piatta? Il gas che cade girando si scontra e perde energia, ma non smette di girare: può schiacciarsi in alto e in basso, non verso il centro. Così diventa un disco: largo circa 100.000 anni luce, e spesso circa un cinquantesimo.",
		"indizio": "Si formò dopo il disco antico, ed è ancora giovane."},
	"Barra centrale": {
		"riga": "Una barra di stelle che attraversa il centro della Galassia: la nostra è una spirale barrata.",
		"testo": "Al centro della Galassia le stelle formano una barra lunga, che gira tutta insieme. Non è un oggetto solido: ogni stella va e viene sulla sua orbita, e tutte insieme disegnano la barra. Molte galassie a spirale ne hanno una.",
		"indizio": "Si forma nel centro di un disco di stelle."},
	"Bracci a spirale": {
		"riga": "I bracci del disco dove nascono le stelle più massicce: nella Galassia sono quattro, con un margine di dubbio.",
		"testo": "Non sono fatti sempre delle stesse stelle. Secondo un'idea molto seguita sono zone più affollate, come un ingorgo in autostrada: le stelle entrano, rallentano ed escono. Il gas lì si schiaccia, e accende stelle nuove: per questo i bracci brillano.",
		"indizio": "Si disegnano nel disco, dove nascono le stelle più massicce."},
	"Alone di materia oscura": {
		"riga": "Un alone di materia che non si vede, molto più grande del disco: finora si è rivelato solo con la sua gravità.",
		"contorno": "Si vede solo dai vestiti, come l'Uomo invisibile.",
		"testo": "Le stelle lontane dal centro girano troppo in fretta: con la sola materia che vediamo, la Galassia non riuscirebbe a tenerle. Ci deve essere molta altra materia, tutto attorno. Non fa luce e non la ferma: che cosa sia non si sa ancora.",
		"indizio": "Avvolge la Galassia senza farsi vedere."},
	"Bolle di Fermi": {
		"riga": "Due bolle enormi di raggi gamma, una sopra e una sotto il centro della Galassia.",
		"testo": "Sopra e sotto il centro della Galassia ci sono due bolle di raggi gamma, alte circa 25.000 anni luce ciascuna. Qualcosa le ha gonfiate: forse il buco nero centrale, in un periodo in cui ingoiava molta materia, forse tante stelle nate ed esplose insieme.",
		"indizio": "Le ha gonfiate qualcosa successo nel centro della Galassia."},
	"Alone stellare": {
		"riga": "Una nube rada di stelle attorno alla Galassia, fatta quasi tutta dei resti di galassie nane inghiottite.",
		"contorno": "Sarete assimilati. La resistenza è inutile.",
		"testo": "La Galassia è cresciuta inghiottendone di più piccole, e l'alone ne tiene il conto: le stelle arrivate insieme si muovono ancora in modo simile. Così si riconoscono, dopo miliardi di anni, i pezzi di galassie che non ci sono più.",
		"indizio": "Lo formano le galassie piccole che la Galassia inghiotte."},
	"Buco nero supermassiccio centrale": {
		"riga": "Il buco nero al centro della Galassia: ha più di quattro milioni di volte la massa del Sole.",
		"contorno": "Più piccolo di Gargantua, ma è il nostro.",
		"testo": "Non si vede, ma si vedono le stelle che gli girano attorno: una fa il giro in sedici anni, e quando gli passa vicino corre a migliaia di chilometri al secondo. Per tenerla così serve la massa di quattro milioni di Soli, in uno spazio minuscolo.",
		"indizio": "Sta nel centro della Galassia, e non lascia uscire la luce."},
	"Galassia nana satellite": {
		"riga": "Una piccola galassia che gira attorno a una più grande, come una luna attorno al suo pianeta.",
		"testo": "Alla nostra Galassia ne girano attorno più di cinquanta conosciute, e forse molte altre. Alcune sono poverissime di stelle, eppure le loro stelle si muovono troppo in fretta per così poca materia: a tenerle insieme è quasi tutta materia oscura.",
		"indizio": "Gira attorno alla Galassia, finché la gravità non la tira dentro."},
	"Galassia nana in arrivo": {
		"riga": "Una galassia nana che cade verso la Galassia: a ogni passaggio vicino perde gas, e nel disco si accendono nuove stelle.",
		"testo": "La parte più vicina al centro della Galassia è tirata più forte della parte lontana: così la piccola galassia si allunga e si sfilaccia. Le stelle strappate restano sulla sua strada, una parte davanti e una dietro, in una scia che avvolge tutta la Galassia.",
		"indizio": "Arriva da fuori, attirata dalla gravità della Galassia."},
	"Fusione con una galassia nana": {
		"riga": "Una galassia nana inghiottita: le sue stelle si sparpagliano nell'alone, e il suo arrivo accende nuove stelle nel disco.",
		"testo": "Quando due galassie si fondono le stelle quasi mai si scontrano: sono troppo lontane tra loro. È il gas che si urta, e accende stelle nuove. Circa 11 miliardi di anni fa la nostra ne ha inghiottita una grande: le sue stelle sono ancora attorno a noi.",
		"indizio": "Succede quando una galassia piccola cade in una grande."},
	# L'album Pianeti, del capitolo 5 (da R-COS-1201 a R-COS-1214, scritti il 2026-11-27): il disco di detriti e la
	# Collisione nel disco di detriti hanno i loro testi dalla sessione 9b-6, quando entrano nel prototipo.
	"Disco di detriti": {
		"riga": "Un disco di polvere e ghiaccio attorno a una stella, fatto dagli scontri tra asteroidi e comete.",
		"testo": "I granelli più fini non possono restare a lungo: è la luce stessa della stella a spingerli via. Se la polvere si vede ancora, vuol dire che qualcosa ne fa di nuova. Sono asteroidi e comete che si scontrano e si sbriciolano.",
		"indizio": "Resta attorno a una stella quando il gas del disco è finito."},
	"Collisione nel disco di detriti": {
		"riga": "Due corpi di un disco di detriti che si scontrano e si sbriciolano in una nube di polvere.",
		"testo": "Attorno a una stella vicina è apparso un punto di luce, scambiato per un pianeta. Poi si è allargato ed è svanito: era una nube di polvere, nata da due corpi larghi almeno decine di chilometri. Anche i pianeti crescono con moltissimi scontri, ma lì i corpi si uniscono.",
		"indizio": "Succede quando due corpi di un disco di detriti si scontrano."},
	"Disco protoplanetario": {
		"riga": "Un disco di gas e polvere attorno a una stella appena nata: è qui che si formano i pianeti.",
		"testo": "Quando una nube crolla, una parte del gas gira troppo per cadere sulla stella: resta attorno, in un disco. Lì i granelli si attaccano tra loro e crescono fino a fare pianeti. In certi dischi si vedono solchi ad anello: forse li scavano pianeti appena nati.",
		"indizio": "Avvolge una stella che è appena nata."},
	"Pianeta terrestre": {
		"riga": "Un pianeta di roccia e metallo, grande come la Terra o più piccolo, nato nella parte calda del disco.",
		"testo": "Vicino a una stella giovane fa troppo caldo perché l'acqua ghiacci: di solido restano solo roccia e metallo, che sono pochi. Per questo questi pianeti sono piccoli. Crescono a colpi, uno scontro dopo l'altro, per decine di milioni di anni.",
		"indizio": "Nasce nella parte calda di un disco attorno a una stella giovane."},
	"Super-Terra": {
		"riga": "Un pianeta più grande della Terra e più piccolo dei giganti di ghiaccio: da due a dieci volte la sua massa.",
		"testo": "Attorno alle altre stelle i pianeti di questa taglia sono tra i più comuni. Eppure nel nostro sistema non ce n'è nessuno: si passa dalla Terra direttamente ai giganti.",
		"indizio": "Nasce nella parte calda del disco, quando c'è materiale per crescere di più."},
	"Mini-Nettuno": {
		"riga": "Un pianeta più grande della Terra ma più piccolo dei giganti di ghiaccio, avvolto in un'atmosfera di idrogeno ed elio.",
		"testo": "Pianeti di roccia un po' più grandi della Terra ce ne sono molti, e molti sono come questo, gonfi di gas. In mezzo ce ne sono pochi. Un'ipotesi: vicino alla stella il gas scappa, e quando è finito resta solo la roccia.",
		"indizio": "Nasce nella parte fredda del disco, dove trova un po' di gas."},
	"Nettuniano": {
		"riga": "Un pianeta grande come i giganti di ghiaccio, con un'atmosfera spessa di idrogeno ed elio.",
		"testo": "Si pensa che sia cresciuto lontano dalla stella, dove l'acqua è ghiaccio e c'è più materia solida. Ha raccolto gas, ma molto meno dei giganti più grandi. Così ne ha solo uno strato, sopra un interno caldo e denso.",
		"indizio": "Nasce nella parte fredda del disco, con più gas di un pianeta piccolo."},
	"Gigante gassoso": {
		"riga": "Un pianeta enorme, fatto soprattutto di idrogeno ed elio come le stelle: nasce lontano dalla sua stella.",
		"testo": "Si pensa che prima cresca un nocciolo di circa dieci Terre. A quel punto la sua gravità basta a tenere il gas del disco: più ne prende più pesa, e più pesa più ne prende. Ha fretta, perché il gas dura solo pochi milioni di anni.",
		"indizio": "Nasce nella parte fredda del disco, dove il ghiaccio aiuta a crescere."},
	"Giove caldo": {
		"riga": "Un gigante gassoso che gira attorno alla stella in meno di dieci giorni, così vicino da arrivare a migliaia di gradi.",
		"testo": "Così vicino alla stella è difficile che ci fosse materia per un gigante. Per questo si pensa che molti siano nati lontano e poi si siano avvicinati, frenati dal gas del disco o spinti da altri pianeti. Ma forse alcuni sono nati lì: non si sa ancora.",
		"indizio": "Un gigante gassoso finito vicinissimo alla sua stella."},
	"Pianeta di lava": {
		"riga": "Un pianeta di roccia così vicino alla stella che un anno dura meno di un giorno: forse la superficie è fusa.",
		"contorno": "Il pavimento è lava!",
		"testo": "È così vicino alla stella che probabilmente le mostra sempre la stessa faccia. Da quella parte può fare circa 2.000 gradi, abbastanza per fondere la roccia: forse c'è un mare di magma. Dall'altra parte sarebbe sempre notte.",
		"indizio": "Un pianeta di roccia nato vicinissimo alla sua stella."},
	"Mondo oceanico": {
		"riga": "Un pianeta fatto forse per metà d'acqua e per metà di roccia, coperto da un oceano profondo.",
		"contorno": "Waterworld.",
		"testo": "Come si sa di che cosa è fatto un pianeta che non si vede? Si misurano quanto è grande e quanto pesa. Questo, per la sua grandezza, pesa troppo poco per essere tutto roccia: potrebbe essere acqua per metà. O roccia avvolta nel gas: non è ancora deciso.",
		"indizio": "Un pianeta nato nella parte fredda del disco, dove c'è il ghiaccio."},
	"Pianeta attorno a due stelle": {
		"riga": "Un pianeta che gira attorno a due stelle insieme, che a loro volta girano l'una attorno all'altra.",
		"contorno": "Due tramonti, come su Tatooine.",
		"testo": "Gira attorno a due stelle insieme, e nel suo cielo ci sono due Soli. Può farlo perché sta abbastanza lontano dalla coppia. Più vicino il suo giro non reggerebbe, e finirebbe scagliato via o contro una delle due.",
		"indizio": "Un pianeta nato attorno a una stella che ha una compagna."},
	"Pianeta attorno a una pulsar": {
		"riga": "Un pianeta che gira attorno a una pulsar, il nocciolo rimasto da una stella esplosa.",
		"testo": "I primi pianeti trovati fuori dal nostro sistema, nel 1992, erano di questo tipo. Nessuno li ha visti: la pulsar manda lampi puntualissimi, e quelli arrivavano un po' in anticipo e un po' in ritardo. Qualcosa, girandole attorno, la faceva muovere.",
		"indizio": "Un pianeta nato attorno a una stella di neutroni che gira."},
	"Pianeta errante": {
		"riga": "Un pianeta scagliato fuori dal sistema in cui era nato, che vaga tra le stelle senza una stella sua.",
		"contorno": "Lonely Planet, alla lettera.",
		"testo": "Quando i pianeti sono giovani si passano vicino, e uno può lanciarne via un altro, che resta senza stella. I più giovani, ancora caldi, brillano e si riescono a fotografare. Gli altri si scoprono per caso, quando piegano la luce di una stella lontana.",
		"indizio": "Un pianeta lanciato fuori dal sistema in cui era nato."},
	# Le voci dell'album Sistema Solare (docs/cosmo/01-design-testi.md, Sistema Solare, da R-COS-1215 a R-COS-1247),
	# esattamente come nei documenti: le 30 della run del Sole (sessione 9b-8).
	"Sole": {
		"riga": "La nostra stella: una nana gialla che da 4,6 miliardi di anni fonde idrogeno in elio, a quasi metà della sua vita.",
		"contorno": "Tutto ciò che la luce tocca è il tuo regno.",
		"testo": "Ogni secondo, nel suo centro, circa 4 milioni di tonnellate di materia diventano energia. È quella che lo tiene acceso, e che spinge verso fuori quanto la gravità schiaccia verso dentro: per questo cambia pochissimo da miliardi di anni. Brillerà così per circa altri cinque miliardi.",
		"indizio": "Si accende nel cuore della nube da cui nasce il nostro sistema."},
	"Mercurio": {
		"riga": "Il pianeta più piccolo e più vicino alla nostra stella: le gira attorno in 88 giorni, a circa 47 chilometri al secondo.",
		"testo": "È il più vicino alla stella, ma non il più caldo. Gli manca una vera aria che tenga il calore: di giorno arriva a 430 gradi, di notte il calore scappa e si scende fino a 180 sotto zero.",
		"indizio": "Si forma nella parte più calda del disco, vicinissimo alla nostra stella."},
	"Venere": {
		"riga": "Il pianeta più caldo: sotto nubi che gli corrono attorno in circa quattro giorni, il suolo è a circa 464 gradi.",
		"testo": "Non è il più vicino alla stella, eppure è il più caldo: circa 464 gradi, di giorno e di notte. La sua aria è quasi tutta anidride carbonica: lascia entrare la luce ma trattiene il calore, che si accumula. Si chiama effetto serra.",
		"indizio": "Si forma nella parte calda del disco, vicino alla nostra stella."},
	"Terra": {
		"riga": "Il nostro pianeta: il terzo dalla stella, l'unico del sistema con acqua liquida in superficie.",
		"contorno": "Telefono casa.",
		"testo": "L'acqua resta liquida solo se non fa troppo freddo né troppo caldo. Qui la distanza dalla stella è giusta, e l'aria tiene un po' di calore: senza, in media farebbe 18 gradi sotto zero. In superficie, tra i pianeti che conosciamo bene, l'acqua liquida c'è solo qui.",
		"indizio": "Cresce nella parte calda del disco, con la roccia e il metallo."},
	"Marte": {
		"riga": "Un pianeta piccolo, rosso per la polvere di ferro arrugginito: certe tempeste la alzano fino a coprirne gran parte.",
		"testo": "Miliardi di anni fa aveva fiumi e laghi: se ne vedono ancora i letti asciutti. Poi ha perso il campo magnetico, e il vento e le radiazioni della stella hanno portato via gran parte dell'aria. Con così poca aria, l'acqua liquida non dura.",
		"indizio": "Cresce nella parte calda del disco, più lontano degli altri pianeti di roccia."},
	"Giove": {
		"riga": "Il pianeta più grande: ha più del doppio della materia di tutti gli altri corpi del sistema messi insieme, tolta la stella.",
		"testo": "Più grande è un pianeta, più gas riesce a tenere: lui, cresciuto per primo, si è preso gran parte di quello rimasto. È quasi tutto idrogeno ed elio, come una stella. Ma per accendersi dovrebbe pesare circa ottanta volte tanto.",
		"indizio": "Si forma per primo, nella parte fredda del disco."},
	"Saturno": {
		"riga": "Il secondo gigante, così leggero che in una vasca d'acqua abbastanza grande galleggerebbe.",
		"testo": "È largo più di nove volte il nostro pianeta, eppure in media pesa meno dell'acqua, a parità di volume. Com'è possibile? È quasi tutto idrogeno ed elio, i due gas più leggeri, e non ha abbastanza gravità da schiacciarli quanto il gigante più grande.",
		"indizio": "Si forma nella parte fredda del disco, con il ghiaccio e il gas."},
	"Urano": {
		"riga": "Un gigante di ghiaccio coricato su un fianco: gira attorno alla stella rotolando, come una palla.",
		"testo": "Rotola coricato su un fianco. Per questo ogni polo ha circa 42 anni di luce e poi 42 di buio: è metà del suo anno, che ne dura 84. Forse lo ha rovesciato, quando era giovane, lo scontro con un corpo grande come il nostro pianeta.",
		"indizio": "Si forma lontano, nella parte fredda del disco."},
	"Nettuno": {
		"riga": "Il pianeta più lontano dalla stella: un gigante di ghiaccio blu, con i venti più forti del nostro sistema.",
		"contorno": "Via col vento, a 2.000 all'ora.",
		"testo": "Fu trovato prima con i calcoli e poi con il telescopio. Il pianeta accanto non era dove doveva essere: qualcosa lo tirava. Due matematici calcolarono dove poteva stare, e nel 1846 lo si vide quasi esattamente lì, la prima notte che lo si cercò.",
		"indizio": "Si forma nella parte più lontana e fredda del disco."},
	"Theia": {
		"riga": "Un pianeta forse grande come il pianeta di ruggine, scomparso nello scontro con il nostro: dai detriti è nata la nostra luna.",
		"testo": "Perché pensiamo che sia esistito? La nostra luna ha poco ferro, e le sue rocce somigliano molto alle nostre. Il poco ferro torna se, nello scontro, il ferro era già al centro ed è schizzata via soprattutto roccia. La somiglianza torna se i due erano fatti di materia simile.",
		"indizio": "Un pianeta nato nella parte calda del disco, vicino al nostro."},
	"Luna": {
		"riga": "La nostra luna: nata dai detriti di uno scontro gigante, è larga più di un quarto del nostro pianeta.",
		"contorno": "Che fai tu, luna, in ciel?",
		"testo": "Vediamo sempre la stessa faccia perché la gravità del nostro pianeta, tirando di più la parte vicina, ne ha frenato il giro: ora ruota su se stessa nello stesso tempo in cui ci gira attorno. Intanto si allontana, circa 3,8 centimetri all'anno.",
		"indizio": "Nasce dai detriti di uno scontro tra due pianeti."},
	"Fascia degli asteroidi": {
		"riga": "Un anello di sassi tra i pianeti di roccia e i giganti: i pezzi di un pianeta mai nato.",
		"testo": "Qui poteva nascere un pianeta, ma la gravità del gigante vicino scuoteva i sassi: invece di attaccarsi si urtavano troppo forte. È rimasto poco: tutta insieme pesa molto meno della nostra luna. E i sassi sono così lontani tra loro che le sonde ci passano senza problemi.",
		"indizio": "Avanza nella parte calda del disco, dove nessun pianeta riesce a crescere."},
	"Cerere": {
		"riga": "Il corpo più grande della fascia di sassi tra i pianeti di roccia e i giganti: un pianeta nano.",
		"testo": "È abbastanza grande che la sua gravità gli ha dato la forma di una palla: per questo è un pianeta nano, e non un sasso qualunque. Le sue macchie bianche sono sali, forse lasciati da acqua salata salita dal profondo.",
		"indizio": "Il sasso più grande rimasto tra i pianeti di roccia e i giganti."},
	"Fascia di Kuiper": {
		"riga": "Una ciambella di corpi ghiacciati che gira oltre l'ultimo gigante, il più lontano dalla stella.",
		"testo": "I suoi corpi sono avanzi della nascita dei pianeti. Potevano unirsi in un pianeta grande, ma la gravità del gigante più lontano li ha agitati troppo. Laggiù fa freddissimo, e molti sono cambiati poco da allora.",
		"indizio": "Avanza nella parte fredda del disco, oltre l'ultimo gigante."},
	"Plutone": {
		"riga": "Un pianeta nano con un grande cuore chiaro: lui e la sua luna più grande si mostrano sempre la stessa faccia.",
		"testo": "Era il nono pianeta. Poi, lì attorno, si sono trovati tanti altri corpi, e uno pesa più di lui. O erano tutti pianeti, o non lo era nemmeno lui: nel 2006 gli astronomi hanno scelto, e adesso è un pianeta nano.",
		"indizio": "Avanza nella parte fredda del disco, tra i ghiacci oltre l'ultimo gigante."},
	# Le Comete, lo Sciame di meteore e la nube di Oort (da R-COS-1230 a R-COS-1235, docs/cosmo/01-design-testi.md), dalla
	# sessione 9b-10, quando entrano nel prototipo.
	"Comete": {
		"riga": "Palle di neve sporca, fatte di ghiacci, roccia e polvere: vicino alla stella si scaldano e mettono una coda.",
		"contorno": "Don't Look Up.",
		"testo": "Per quasi tutto il tempo una cometa non ha coda: è un pezzo di ghiaccio e polvere, lontano e buio. Solo vicino alla stella il ghiaccio diventa gas e porta con sé la polvere. Il vento della stella spinge via il gas, e così la coda non sta sempre dietro.",
		"indizio": "Arrivano dai ghiacci ai margini del nostro sistema."},
	"Sciame di meteore": {
		"riga": "Una pioggia di stelle cadenti: granelli lasciati da una cometa che bruciano entrando nell'aria del nostro pianeta.",
		"contorno": "San Lorenzo, io lo so perché tanto di stelle…",
		"testo": "Non cade nessuna stella. Una cometa lascia polvere lungo la sua strada, e ogni anno, negli stessi giorni, il nostro pianeta la attraversa. Granelli come chicchi di sabbia entrano nell'aria velocissimi: si scaldano, bruciano, e fanno la scia di luce.",
		"indizio": "Nasce dalla polvere che una cometa lascia lungo la sua strada."},
	"Nube di Oort": {
		"riga": "Un guscio di corpi ghiacciati attorno a tutto il sistema, così lontano che non si è mai visto direttamente.",
		"contorno": "Hic sunt leones.",
		"testo": "Nessuno l'ha mai vista: è troppo lontana, e i suoi corpi sono piccoli e bui. Perché pensiamo che ci sia? Certe comete arrivano da ogni direzione, su orbite lunghissime: calcolando all'indietro, sembrano partire tutte da là.",
		"indizio": "Un guscio di ghiacci lanciati ai margini del sistema dai giganti."},
	"Haumea": {
		"riga": "Un pianeta nano della ciambella di ghiaccio, allungato come un pallone da rugby: gira su se stesso in circa quattro ore.",
		"contorno": "Let it rip!",
		"testo": "Fa un giro su se stesso in circa quattro ore, e il nostro pianeta ce ne mette ventiquattro. A quella velocità ciò che sta all'equatore tende a scappare in fuori: così si è allungato come un pallone da rugby. Forse a farlo girare così è stato uno scontro.",
		"indizio": "Un corpo di ghiaccio cresciuto oltre l'ultimo gigante, tra i più veloci a girare."},
	"Makemake": {
		"riga": "Un pianeta nano rosso-bruno, coperto di metano ghiacciato: gli gira attorno una piccola luna scura.",
		"testo": "Laggiù ci sono più di 200 gradi sotto zero, e il metano, che da noi è il gas dei fornelli, è ghiaccio. Le radiazioni che arrivano fin laggiù lo trasformano piano piano in altre sostanze, come l'etano.",
		"indizio": "Un corpo di ghiaccio cresciuto oltre l'ultimo gigante, tra i più luminosi."},
	"Eris": {
		"riga": "Un pianeta nano lontanissimo: un suo anno dura 557 dei nostri, e lontano dalla stella forse la sua aria gela.",
		"contorno": "Il regno di Molto Molto Lontano.",
		"testo": "È lui che ha fatto cambiare le regole. Fu scoperto nel 2005, e pesa un quarto più di quello che allora era il nono pianeta. Bisognava decidere che cosa vuol dire pianeta: l'anno dopo, tutti e due diventarono pianeti nani.",
		"indizio": "Un corpo di ghiaccio cresciuto oltre l'ultimo gigante, su un'orbita molto lontana."},
	"Ganimede": {
		"riga": "La luna più grande del sistema, più grande anche del pianeta più vicino alla stella: gira attorno al gigante più grande.",
		"testo": "È una luna, ma è più grande di un pianeta. Dentro ha un nucleo di ferro che le dà un campo magnetico suo: nessun'altra luna conosciuta ce l'ha. Si vede dalle aurore, che le si accendono attorno ai poli.",
		"indizio": "Una luna cresciuta attorno al gigante più grande, nella parte fredda del disco."},
	"Titano": {
		"riga": "La luna più grande del gigante che galleggerebbe: ha laghi di metano, e un'aria che preme una volta e mezza la nostra.",
		"testo": "Qui piove, e la pioggia riempie fiumi e laghi, ma non è acqua. Ci sono circa 180 gradi sotto zero: l'acqua è dura come roccia, e il metano, che da noi è un gas, è liquido. Oltre al nostro pianeta, è l'unico posto conosciuto con laghi di pioggia.",
		"indizio": "Una luna cresciuta attorno al gigante che galleggerebbe, nella parte fredda del disco."},
	"Encelado": {
		"riga": "Una piccola luna di ghiaccio del gigante che galleggerebbe, che dal polo sud spruzza getti d'acqua nello spazio.",
		"testo": "Una luna così piccola dovrebbe essere gelata fino al centro. Ma il suo pianeta la tira più forte quando è vicina e meno quando è lontana: a furia di piegarsi si scalda. Così sotto il ghiaccio c'è un oceano, e dalle crepe schizza nello spazio.",
		"indizio": "Una piccola luna di ghiaccio cresciuta attorno al gigante che galleggerebbe."},
	"Anelli di Saturno": {
		"riga": "Miliardi di pezzi di ghiaccio e roccia attorno al gigante che galleggerebbe: arrivano a 282.000 chilometri, spessi una decina di metri.",
		"contorno": "Neanche Sonic ne raccoglie così tanti.",
		"testo": "Da lontano sembrano un disco intero. Sono pezzi di ghiaccio, da granelli a massi grandi come case, e ognuno gira per conto suo. Sono larghissimi e quasi senza spessore: una decina di metri. Forse sono i resti di una luna, ma non si sa.",
		"indizio": "Ghiaccio e roccia che girano attorno al gigante che galleggerebbe."},
	"Eliosfera": {
		"riga": "La bolla che il vento della nostra stella gonfia attorno al sistema, finché non lo ferma il gas tra le stelle.",
		"contorno": "Il Truman Show, ma la porta è aperta.",
		"testo": "La nostra stella soffia di continuo un vento di particelle, che allontana il gas tra le stelle e scava una bolla attorno a tutti i pianeti. Ci protegge da molti raggi cosmici. Due sonde partite nel 1977 ne sono uscite: la prima ci ha messo 35 anni.",
		"indizio": "La gonfia il vento della nostra stella."},
	"Solidi più antichi": {
		"riga": "Granelli ricchi di calcio e alluminio, chiusi nei meteoriti: i primi solidi del nostro sistema, nati 4.567 milioni di anni fa.",
		"testo": "Quando il gas attorno alla giovane stella si raffreddò, i primi a diventare solidi furono i minerali che reggono più calore: questi. Alcuni sono rimasti chiusi in meteoriti caduti qui. Misurando quanto uranio è diventato piombo, si sa quando è nato il sistema: 4.567 milioni di anni fa.",
		"indizio": "I primi granelli che si fanno solidi vicino alla stella giovane."},
	"Europa": {
		"riga": "Una luna del gigante più grande: sotto un guscio di ghiaccio spesso 15-25 chilometri ha forse un oceano salato.",
		"contorno": "Tutti questi mondi sono vostri, tranne Europa.",
		"testo": "Ha pochissimi crateri: vuol dire che la crosta si rifà. Sotto il ghiaccio c'è molto probabilmente un oceano, con forse il doppio dell'acqua dei nostri. Resta liquido perché il pianeta attorno a cui gira la tira e la piega, e piegandosi si scalda.",
		"indizio": "Una luna cresciuta attorno al gigante più grande, tra il ghiaccio e la roccia."},
	"Io": {
		"riga": "La luna più vulcanica del sistema: centinaia di vulcani, con fontane di lava alte decine di chilometri.",
		"testo": "Come fa una luna così piccola a essere piena di vulcani? Il gigante attorno a cui gira la tira più forte quando è vicina, meno quando è lontana. Ogni giro, che dura meno di due giorni, la roccia si piega e si scalda, fino a sciogliersi.",
		"indizio": "Una luna del gigante più grande, scaldata dalle sue maree."},
	"Tritone": {
		"riga": "La luna più grande del gigante dei venti, l'unica luna grande che gira al contrario rispetto al suo pianeta.",
		"contorno": "Un moonwalk attorno al gigante.",
		"testo": "Le altre lune grandi girano tutte nello stesso verso in cui gira il loro pianeta. Questa va al contrario: si pensa che sia nata altrove e che il pianeta l'abbia catturata. Un giorno lontano si avvicinerà troppo, e il pianeta la farà a pezzi.",
		"indizio": "Un corpo di ghiaccio finito attorno al gigante dei venti."},
	"Anelli di Urano": {
		"riga": "Tredici anelli deboli attorno al gigante che rotola: quelli interni sono stretti e scuri.",
		"testo": "Un anello stretto, da solo, dovrebbe allargarsi: i pezzi si urtano e si sparpagliano. Qui uno degli anelli resta stretto perché due piccole lune, una dentro e una fuori, con la loro gravità non lasciano che i pezzi si disperdano.",
		"indizio": "Polvere e sassi scuri attorno al gigante che rotola."},
	"Anelli di Nettuno": {
		"riga": "Anelli deboli di polvere attorno al gigante dei venti: nel più esterno la polvere si addensa in archi.",
		"testo": "Nel più esterno di questi anelli la polvere non è sparsa in modo uguale: si raccoglie in archi. Dovrebbe spargersi tutto attorno. Forse la tiene lì la gravità di una piccola luna vicina, ma due archi sono quasi spariti, e una spiegazione sicura non c'è.",
		"indizio": "Polvere che gira attorno al gigante dei venti."},
	"Anelli di Giove": {
		"riga": "Anelli sottili di granelli piccoli e scuri attorno al gigante più grande, così deboli che si vedono appena.",
		"testo": "Non sono di ghiaccio, sono di polvere. I sassi dello spazio colpiscono le piccole lune vicine al gigante, e la polvere che si alza scappa, perché la loro gravità è debolissima. Resta in giro attorno al pianeta, e fa l'anello.",
		"indizio": "Polvere che gira attorno al gigante più grande."},
	# Le quattro voci Isotopi della run del Sole (sessione 9b-9): da R-COS-1179 a R-COS-1182 di docs/cosmo/01-design-testi.md.
	"Uranio-238": {
		"riga": "Quasi tutto l'uranio naturale: ne resta metà dopo 4,47 miliardi di anni, e lungo la strada lascia otto nuclei di elio.",
		"testo": "Quando un nucleo perde un nucleo di elio, quel pezzo parte velocissimo, frena nella roccia e la scalda. Succede di continuo sotto i tuoi piedi: insieme a torio e potassio, l'uranio dà una buona parte del calore che esce dalla Terra.",
		"indizio": "È nella Terra fin dalla sua nascita, e decade piano."},
	"Torio-232": {
		"riga": "Tutto il torio naturale è torio-232: di quello che c'era alla nascita del Sistema Solare ne resta ancora circa l'80%.",
		"testo": "I pezzi che perde sono nuclei di elio: presi due elettroni, sono atomi di elio. Quasi tutto l'elio dei palloncini è nato così, sottoterra, da torio e uranio che cambiano.",
		"indizio": "È nella Terra dalla sua nascita, e in miliardi di anni ne è decaduto poco."},
	"Potassio-40": {
		"riga": "Il potassio radioattivo: poco più di un atomo di potassio su diecimila, e scalda anche lui l'interno della Terra.",
		"testo": "Quasi nove volte su dieci un neutrone diventa protone, ed è calcio. Le altre nasce argon, che è un gas. Dalla roccia fusa l'argon scappa, in quella solida resta: misurandolo si ricava quando una roccia si è raffreddata.",
		"indizio": "È nella Terra dalla sua nascita, nascosto nel potassio comune."},
	"Cloro-36": {
		"riga": "Un cloro radioattivo sparito: c'era nei primi milioni di anni del Sistema Solare, e oggi ne resta solo l'impronta.",
		"testo": "C'era nei primi milioni di anni del Sistema Solare, poi è sparito: ne resta metà dopo 301.000 anni. Lo si sa dall'impronta che ha lasciato, zolfo in più dentro minerali pieni di cloro. Da dove venisse è discusso: una stella esplosa vicino, o il giovane Sole.",
		"indizio": "Se ne trova solo l'impronta, nei meteoriti più antichi."},
	# L'album Ragnatela cosmica del capitolo 7, con la Galassia nata dalla fusione del finale (da R-COS-1248 a
	# R-COS-1261, scritti il 2026-11-27, nel prototipo dalla 2.17.0): presi dalla tabella dei documenti con uno script.
	"Fondo cosmico": {
		"riga": "La luce partita 380.000 anni dopo il Big Bang: oggi riempie il cielo, a meno di tre gradi sopra lo zero assoluto.",
		"contorno": "Fiat lux.",
		"testo": "All'inizio l'universo era così caldo che gli elettroni erano liberi, e la luce ci rimbalzava contro: era come nebbia. Quando si raffreddò abbastanza da fare atomi, la nebbia si aprì. La luce partì in quel momento, e arriva ancora oggi da ogni parte del cielo.",
		"indizio": "È la luce rimasta dal giovane universo, e arriva da ogni direzione."},
	"Filamento": {
		"riga": "Un ponte di materia, soprattutto oscura, che unisce due nodi della ragnatela: lungo di lui scorrono gas e galassie.",
		"testo": "All'inizio la materia era sparsa quasi in modo uguale. Dove ce n'era appena di più la gravità era più forte, e ne ha attirata altra, per miliardi di anni. Così è venuta fuori una ragnatela: questi sono i suoi fili, e in mezzo resta il vuoto.",
		"indizio": "Si tende tra due nodi vicini della ragnatela."},
	"Vuoto": {
		"riga": "Una regione enorme quasi senza galassie, tra i filamenti della ragnatela: si allarga mentre la materia ne esce.",
		"contorno": "Il Nulla avanza.",
		"testo": "Dove all'inizio c'era un po' meno materia, la gravità di tutto quello che sta attorno ha vinto: la materia rimasta esce verso i bordi, e il vuoto si allarga. Oggi circa metà dello spazio, o di più, è fatta di zone così, quasi senza galassie.",
		"indizio": "Si apre tra i filamenti, dove la materia se ne va."},
	"Gruppo Locale": {
		"riga": "Il piccolo gruppo di galassie a cui appartiene la Galassia: due grandi, la nostra e la galassia vicina, e tante piccole.",
		"contorno": "Ohana vuol dire famiglia: nessuno viene abbandonato.",
		"testo": "L'universo si allarga, e le galassie lontane si allontanano. Qui no: siamo abbastanza vicini perché la gravità vinca, e il gruppo resta insieme. L'altra galassia grande, infatti, ci viene incontro, a circa 110 chilometri al secondo.",
		"indizio": "È il gruppo di casa: la Galassia ci sta dentro."},
	"Galassia a disco": {
		"riga": "Una galassia piatta che gira, con le stelle in un disco: fuori dagli ammassi, sono circa quattro galassie su cinque.",
		"testo": "Una galassia a disco fa stelle finché le arriva gas nuovo, e resta piatta finché nessuno la disturba troppo. Il gas scende lungo i fili della ragnatela, gira, si schiaccia nel disco e si accende. Attorno a noi è così la maggior parte delle galassie grandi.",
		"indizio": "Vive nei luoghi tranquilli della ragnatela, lontano dagli ammassi."},
	"Galassia ellittica": {
		"riga": "Una galassia ovale, di stelle vecchie e poco gas: molte medie e piccole nascono da due galassie a disco che si fondono.",
		"testo": "Si pensa che molte nascano quando due galassie a disco simili si scontrano: i dischi si disfano, le orbite si mescolano e ne viene una forma tonda. Il gas si consuma o si scalda, e quasi non nascono stelle nuove. Restano le vecchie: per questo appare rossastra.",
		"indizio": "Nasce dove due galassie a disco si incontrano piano, nei gruppi."},
	"Ammasso di galassie": {
		"riga": "Un nodo pesantissimo della ragnatela, pieno di galassie: il più grande oggetto che la gravità abbia fatto in tempo a chiudere.",
		"testo": "Sembra fatto di galassie, ma sono la parte minore. Tra una e l'altra c'è gas a decine di milioni di gradi, che pesa molto più di tutte le stelle. E quasi tutto il resto è materia oscura: è la sua gravità a tenere insieme il gruppo.",
		"indizio": "Cresce dove la materia arriva da molti filamenti, e i gruppi si uniscono."},
	"Galassia a disco spogliata del gas": {
		"riga": "Una galassia a disco caduta in un ammasso: il gas caldo dell'ammasso le strappa il suo, e lei smette di fare stelle.",
		"testo": "Tra le galassie di un ammasso c'è gas. Questa ci corre dentro a circa mille chilometri al secondo, e se lo trova contro come un vento, che le strappa il suo. Le stelle invece restano al loro posto. Ma senza gas non ne nascono più.",
		"indizio": "Si spegne dove il gas tra le galassie è caldo e denso."},
	"Gas diffuso tra le galassie": {
		"riga": "Gas rado e caldo tra le galassie: lì sta più di tre quarti della materia ordinaria dell'universo, quasi invisibile.",
		"contorno": "Dov'è Wally? Qui, tra le galassie.",
		"testo": "Tutte le stelle e le galassie insieme sono una piccola parte della materia comune. Tre quarti stanno qui, in un gas così rado che per anni non si è riuscito a trovarlo. Si sapeva solo che mancava: il conto del Big Bang ne voleva di più.",
		"indizio": "Riempie i filamenti, dove il gas cade e si scalda."},
	"Grande Attrattore": {
		"riga": "La regione verso cui convergono i moti delle galassie del nostro bacino, noi compresi: lì si addensano grandi ammassi.",
		"contorno": "Tutte le strade portano a Roma.",
		"testo": "Le galassie attorno a noi, oltre ad allontanarsi con lo spazio che si allarga, vanno anche un po' tutte da una parte. Là si addensano grandi ammassi, che le tirano. Quella zona si è vista male a lungo: sta dietro il gas e la polvere della nostra Galassia.",
		"indizio": "Sta dove convergono i filamenti del nostro bacino."},
	"Laniakea": {
		"riga": "Il bacino di galassie a cui apparteniamo: dentro i suoi confini, tolta l'espansione, tutti i moti puntano verso l'interno.",
		"testo": "Dove finisce il pezzo di universo in cui abitiamo? Qualcuno lo ha disegnato come il bacino di un fiume: ne fanno parte le galassie che, tolta l'espansione, si muovono verso la stessa zona. È largo circa 500 milioni di anni luce. Il nome, in hawaiano, vuol dire cielo immenso.",
		"indizio": "Lo disegnano i moti di tutte le galassie attorno a noi."},
	"Ammasso in collisione": {
		"riga": "Due ammassi di galassie che si sono attraversati: le galassie sono andate avanti, il loro gas caldo è rimasto indietro.",
		"testo": "Quando due ammassi si attraversano il gas si urta e resta indietro. La massa, che si misura da quanto piega la luce, è andata oltre insieme alle galassie. Ma il gas pesava più di tutte le stelle: allora c'è altra materia, che non si vede e non si urta.",
		"indizio": "Nasce quando due nodi che brillano si scontrano."},
	"Galassia nata dalla fusione": {
		"riga": "La galassia che nascerà se la Galassia e la galassia vicina si fonderanno: una sola grande galassia per tutto il gruppo.",
		"contorno": "E vissero per sempre felici e contenti.",
		"testo": "La nostra Galassia e la sua vicina si avvicinano. Se si incontreranno, le stelle quasi mai si scontreranno, ma i due dischi si mescoleranno in una galassia sola. Per molto tempo è sembrato certo: secondo i calcoli più recenti, nei prossimi dieci miliardi di anni è circa testa o croce.",
		"indizio": "Nascerà nel futuro, dall'incontro delle due grandi galassie del nostro gruppo."},
	"Scontro tra ammassi": {
		"riga": "Un ammasso arrivato da lontano che attraversa un nodo che brilla: lo scontro scuote e scalda il gas di tutti e due.",
		"contorno": "Scontro di titani.",
		"testo": "È uno degli eventi più energetici dopo il Big Bang: centinaia o migliaia di galassie, gas e materia oscura si vengono addosso a migliaia di chilometri al secondo. Il gas si urta, si scalda e brilla nei raggi X. Per calmarsi ci mette miliardi di anni.",
		"indizio": "Succede quando due ammassi cadono l'uno sull'altro."},
	# Le voci del finale degli album Isotopi e Destini stellari (sessione 9b-15): da R-COS-1267 a R-COS-1279 di
	# docs/cosmo/01-design-testi-capitolo-7-e-finale.md.
	"Samario-147": {
		"riga": "Un samario che perde un nucleo di elio e diventa neodimio: ne resta metà dopo oltre cento miliardi di anni.",
		"testo": "Nessuno sa quando un certo nucleo cambierà. Ma quando sono tanti il ritmo è sempre lo stesso: di questi, metà in 107 miliardi di anni. È così che un nucleo fa da orologio: contando quanti sono già diventati neodimio si sa quanto tempo è passato.",
		"indizio": "Un samario che si consuma così piano da fare da orologio alle rocce."},
	"Indio-115": {
		"riga": "Quasi tutto l'indio è di questo tipo, ed è radioattivo: ma così lento che sembra stabile.",
		"testo": "Per diventare stagno il suo nucleo dovrebbe cambiare di molto il modo in cui gira su se stesso, e questo non riesce quasi mai. Così ne resta metà dopo 441.000 miliardi di anni: è radioattivo, ma sembra stabile.",
		"indizio": "È quasi tutto l'indio: radioattivo, ma così lento da sembrare stabile."},
	"Neodimio-144": {
		"riga": "Un neodimio che perde un nucleo di elio e diventa cerio: ne resta metà dopo circa due milioni di miliardi di anni.",
		"testo": "Meno energia ha il pezzo che un nucleo cerca di lanciare, più di rado ci riesce. Il nucleo di elio che lancia lui ne ha pochissima, la minore tra i nuclei naturali che lo fanno: ne resta metà dopo circa due milioni di miliardi di anni.",
		"indizio": "Un neodimio che lascia andare un nucleo di elio, pianissimo."},
	"Vanadio-50": {
		"riga": "Un vanadio raro, uno su quattrocento: diventa titanio, ma lentissimo.",
		"contorno": "Come la vita, il decadimento trova sempre un modo.",
		"testo": "Una particella dentro il nucleo può cambiare facilmente se il nucleo, dopo, gira quasi come prima. Qui il giro dovrebbe cambiare di molto, e per questo non succede quasi mai: ne resta metà dopo oltre duecento milioni di miliardi di anni.",
		"indizio": "Un vanadio raro, che decade per una strada quasi chiusa."},
	"Tungsteno-180": {
		"riga": "Il tungsteno più raro, poco più di un atomo su mille: perde un nucleo di elio e diventa afnio.",
		"testo": "Di solito non nasce prendendo neutroni, ma perdendoli: si pensa che in certe esplosioni la luce sia così violenta da strapparli a nuclei più pesanti. Per questo è raro, poco più di un atomo di tungsteno su mille. Anche lui perde nuclei di elio, ma lentissimo.",
		"indizio": "Un tungsteno rarissimo, nato forse dalla luce che spezza i nuclei."},
	"Bismuto-209": {
		"riga": "Il bismuto naturale: per molto tempo lo si è creduto stabile, e non lo è.",
		"contorno": "I diamanti sono per sempre. Il bismuto, quasi.",
		"testo": "Per molto tempo lo si è creduto il nucleo stabile più pesante. Nel 2003 si è visto che perde un nucleo di elio anche lui, solo che è lentissimo: ne resta metà dopo venti miliardi di miliardi di anni, più di un miliardo di volte l'età dell'universo.",
		"indizio": "Tutto il bismuto, che sembra eterno e non lo è."},
	"Tellurio-130": {
		"riga": "Un tellurio che, per cambiare, deve fare due passi insieme: diventa xeno.",
		"testo": "Se un solo neutrone diventasse protone, il nucleo peserebbe di più, e l'energia per farlo non c'è. Se cambiano in due, invece, pesa di meno. Così deve fare due passi nello stesso momento, e ci riesce rarissimamente.",
		"indizio": "Un tellurio che decade lanciando due elettroni alla volta."},
	"Xeno-136": {
		"riga": "Uno xeno sorvegliato da anni per capire che cosa sono i neutrini.",
		"testo": "Quando due suoi neutroni diventano protoni escono due elettroni e due neutrini. Gli scienziati ne sorvegliano grandi quantità, per vedere se una volta succede senza neutrini: vorrebbe dire che il neutrino e la sua antiparticella sono la stessa cosa. Finora non si è mai visto.",
		"indizio": "Uno xeno pesante, figlio della cattura rapida dei neutroni."},
	"Xeno-124": {
		"riga": "Uno xeno rarissimo e lentissimo: cattura due elettroni insieme e diventa tellurio.",
		"testo": "Come si misura un tempo mille miliardi di volte più lungo dell'età dell'universo? Guardando tantissimi atomi insieme: in tonnellate di xeno, ogni anno qualcuno cambia. Due elettroni cadono nel nucleo, due protoni diventano neutroni, e ora è tellurio.",
		"indizio": "Uno xeno rarissimo, che invece di lanciare elettroni li cattura."},
	"Tellurio-128": {
		"riga": "Il nucleo più lento mai misurato: diventa xeno emettendo due elettroni, in qualche milione di miliardi di miliardi di anni.",
		"contorno": "Non è morto ciò che in eterno può attendere.",
		"testo": "È così lento che nessuno ha mai contato i suoi cambi uno per uno. Il tempo si legge in minerali di tellurio molto antichi, dove si misura lo xeno che ha lasciato. Ne resta metà dopo qualche milione di miliardi di miliardi di anni.",
		"indizio": "Il tellurio più lento: il suo tempo si legge solo nelle rocce antiche."},
	"Idrogeno-1": {
		"riga": "Il nucleo più semplice, un protone solo: forse anche lui un giorno sparisce, ma nessuno l'ha mai visto succedere.",
		"testo": "Un protone sembra eterno: nessuno ne ha mai visto uno sparire. Alcune teorie però prevedono che prima o poi succeda, e che ne restino particelle leggere e luce. Se è vero ci vogliono più di 10³⁴ anni: non si sa ancora se hanno ragione.",
		"indizio": "Il nucleo più semplice di tutti: un protone, che forse non dura per sempre."},
	"Nana bianca di elio": {
		"riga": "Quel che resta di una nana rossa che ha bruciato tutto il suo idrogeno: una brace fatta di elio.",
		"testo": "Nelle nane rosse più piccole non farà mai abbastanza caldo per unire l'elio. Finito l'idrogeno, dopo migliaia di miliardi di anni, resteranno così: una palla di elio che si raffredda. Quasi tutte quelle di oggi sono nate prima, perché una stella compagna ha portato via gli strati esterni.",
		"indizio": "Arriverà quando le stelle più piccole avranno finito l'idrogeno."},
	"Buco nero che evapora": {
		"riga": "Un buco nero che perde massa irradiando, sempre più in fretta quanto più si rimpicciolisce: alla fine sparisce.",
		"testo": "Secondo la teoria, un buco nero perde un poco di energia, e quindi di massa. Più è piccolo, più ne perde in fretta: alla fine sparisce in un lampo. Quelli che conosciamo sono così freddi che ricevono più di quanto perdono. Nessuno l'ha mai visto succedere.",
		"indizio": "Arriverà quando anche i pozzi più bui cominceranno a svanire."},
}


## Le righe di contorno degli achievement del Cosmo (R-GEN-389, R-COS-1083), una per achievement e, per quelli
## che arrivano a scalini, una per scalino (R-GEN-390). Le chiavi sono i nomi con cui achievement.gd salva gli
## achievement; il nome a schermo lo da Nomi.achievement. La vista le mostra nel riepilogo del reset, sotto il
## nome e il premio (R-COS-1085), e le fa passare da Nomi.nel_testo come i testi delle voci.
const CONTORNI_DEGLI_ACHIEVEMENT := {
	"10 reset": "Il cerchio della vita.",
	"25 reset": "Io sono tuo padre.",
	"50 reset": "Una stirpe che non finisce, come i Joestar.",
	"100 reset": "Ricomincio da capo.",
	"250 reset": "Ancora un turno, solo uno.",
	"500 reset": "Sei morto. Di nuovo.",
	"1000 reset": "Mille e non più mille.",
	"Gruppo di risorse: fusione dell'elio": "Cosa? Elio si sta evolvendo!",
	"Gruppo di risorse: fusione del carbonio": "La luce che arde col doppio di splendore brucia per metà tempo.",
	"Gruppo di risorse: fusione del neon": "Neon Genesis.",
	"Gruppo di risorse: fusione dell'ossigeno": "Tornerò.",
	"Gruppo di risorse: fusione del silicio": "Io sono Iron Man.",
	"Gruppo di voci: i tre resti": "Il buono, il brutto, il cattivo.",
	"Gruppo di voci: la luce della supernova": "Un anello per domarli tutti.",
	"Grumo di gas in caduta: 10 tocchi": "Waka waka.",
	"Grumo di gas in caduta: 25 tocchi": "Combo!",
	"Grumo di gas in caduta: 50 tocchi": "Ancora uno e smetto.",
	"Grumo di gas in caduta: 100 tocchi": "Neanche Snorlax mangia così tanto.",
	"Berillio-8: 5 tocchi": "Riflessi da Jedi.",
	"Berillio-8: 10 tocchi": "Za Warudo! Il tempo si è fermato.",
	"Berillio-8: 20 tocchi": "Benvenuto in Matrix.",
	"Raggio cosmico: 5 tocchi": "Non incrociate i flussi!",
	"Raggio cosmico: 10 tocchi": "Parata alla Benji Price.",
	"Raggio cosmico: 20 tocchi": "Più veloce di Flash.",
	# Gli achievement degli album al 100% (R-COS-1262): nel prototipo c'e solo Ogni filo (sessione 9b-16).
	"Album al 100%: Ragnatela cosmica": "Da grandi poteri derivano grandi ragnatele.",
}
