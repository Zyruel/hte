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
		"testo": "Ogni nucleo del Big Bang è passato da lui: finché il deuterio non regge, non si forma niente di più pesante. Le stelle lo bruciano e non lo rifanno, così quasi tutto quello che c'è oggi viene dal Big Bang.",
		"indizio": "È rimasto dai primi minuti dell'universo, e nessuna stella lo rifà."},
	"Elio-3": {
		"riga": "Due protoni e un neutrone: un elio più leggero del solito, lasciato in poche tracce dal Big Bang.",
		"testo": "Secondo la teoria, il Big Bang ne lasciò circa uno ogni centomila nuclei di idrogeno. Nelle stelle come il Sole è un passaggio della fusione dell'idrogeno: due nuclei di elio-3 si uniscono in un elio-4 e liberano due protoni.",
		"indizio": "Il Big Bang ne lasciò poco, accanto all'elio comune."},
	"Elio-4": {
		"riga": "Due protoni e due neutroni legati stretti: circa un quarto della materia uscita dal Big Bang.",
		"testo": "È un nucleo molto legato: per questo nel Big Bang quasi tutti i neutroni finirono dentro di lui. Le stelle continuano a farlo bruciando idrogeno, e lo usano come mattone per i nuclei più pesanti.",
		"indizio": "Il Big Bang ne lasciò tanto, e le stelle continuano a farlo."},
	"Litio-7": {
		"riga": "Tre protoni e quattro neutroni: il più pesante dei nuclei lasciati dal Big Bang.",
		"contorno": "Houston, abbiamo un problema.",
		"testo": "Nelle stelle vecchie e povere di metalli se ne vede circa tre volte meno di quanto la teoria del Big Bang prevede. È il problema del litio: non si sa ancora se l'abbiano consumato le stelle stesse o se manchi un pezzo di fisica.",
		"indizio": "Il Big Bang ne lasciò tracce; altro ne fanno i raggi cosmici e le stelle."},
	"Carbonio-12": {
		"riga": "Tre nuclei di elio-4 che si incontrano quasi nello stesso istante: così le stelle fanno il carbonio.",
		"contorno": "Uno per tutti, e tre per un carbonio.",
		"testo": "Due nuclei di elio-4 formano un berillio-8, che si spezza in 8 × 10⁻¹⁷ secondi. Se in quell'attimo ne arriva un terzo nasce il carbonio, in uno stato eccitato che rende l'incontro molto più probabile.",
		"indizio": "Nasce quando la stella brucia la cenere della sua prima fusione."},
	"Berillio-8": {
		"riga": "Due nuclei di elio-4 uniti per un istante: in 8 × 10⁻¹⁷ secondi si spezza di nuovo.",
		"contorno": "Come lacrime nella pioggia.",
		"testo": "Non è un nucleo stabile, ma senza di lui il carbonio non nascerebbe. Dove l'elio brucia ce n'è sempre un poco, che si forma e si spezza di continuo: è lì che un terzo nucleo di elio lo trova.",
		"indizio": "Compare per un attimo dove la stella brucia elio."},
	"Neon-20": {
		"riga": "La cenere principale della fusione del carbonio, e il combustibile della fase che viene dopo.",
		"contorno": "Senza di lui, le insegne di Kamurocho resterebbero spente.",
		"testo": "Quando il carbonio fonde, due nuclei di carbonio-12 si uniscono e danno, circa metà e metà, neon-20 con un nucleo di elio o sodio-23 con un protone. Quando il carbonio finisce, la stella brucia il neon.",
		"indizio": "Nasce quando la stella brucia il carbonio."},
	"Magnesio-24": {
		"riga": "Il prodotto principale della fusione del neon: la stella brucia la cenere della sua cenere.",
		"testo": "Il neon non fonde come gli altri: la luce gamma lo spezza in un ossigeno-16 e un nucleo di elio. Quel nucleo di elio si unisce a un altro neon-20, e nasce il magnesio-24.",
		"indizio": "Nasce quando la stella brucia il neon."},
	"Silicio-28": {
		"riga": "Il prodotto principale della fusione dell'ossigeno, e l'ultimo combustibile della stella.",
		"contorno": "Il guscio di molti fantasmi.",
		"testo": "Quando due nuclei di ossigeno-16 si fondono nasce soprattutto silicio-28, con un nucleo di elio; alla fine della fase restano quasi solo silicio-28 e zolfo-32. Il silicio brucerà nell'ultima fase, quella che arriva al ferro.",
		"indizio": "Nasce quando la stella brucia l'ossigeno."},
	"Zolfo-32": {
		"riga": "Insieme al silicio, la cenere che resta quando l'ossigeno ha finito di bruciare.",
		"testo": "Dopo la fusione dell'ossigeno e le reazioni che la seguono, nel guscio restano quasi solo silicio-28 e zolfo-32. È lo zolfo più comune: quasi 95 atomi di zolfo su 100 sono zolfo-32.",
		"indizio": "Nasce quando la stella brucia l'ossigeno."},
	"Nichel-56": {
		"riga": "Esce radioattivo dall'esplosione della supernova: in sei giorni ne resta metà, e diventa cobalto.",
		"testo": "È lui che accende la supernova: decade in cobalto-56, il cobalto in ferro-56, e ogni passo libera la luce che la fa brillare. Per mesi la luce cala allo stesso ritmo del cobalto che decade.",
		"indizio": "Nasce nell'esplosione di una stella massiccia."},
	"Cobalto-56": {
		"riga": "Il secondo anello della catena della supernova: in 77 giorni ne resta metà, e diventa ferro.",
		"contorno": "Scambio equivalente: dai luce, ricevi ferro.",
		"testo": "Nasce dal nichel-56 nei primi giorni dopo l'esplosione. Dopo il picco è il suo decadimento a tenere accesa la supernova: la luce cala, mese dopo mese, al ritmo del cobalto che diventa ferro.",
		"indizio": "Nasce dal nichel della supernova, dopo l'esplosione."},
	"Ferro-56": {
		"riga": "L'ultimo anello della catena della supernova: ferro stabile, nato da un nichel radioattivo.",
		"testo": "Il nichel-56 dell'esplosione diventa cobalto-56, e il cobalto diventa lui: così le supernove spargono ferro nella galassia. Circa metà del ferro arriva invece dalle esplosioni delle nane bianche.",
		"indizio": "È l'ultimo anello di una catena che parte nell'esplosione."},
	"Titanio-44": {
		"riga": "Cenere radioattiva del cuore dell'esplosione: in 59 anni ne resta metà.",
		"testo": "Nasce nella parte più profonda della supernova. Decadendo emette raggi gamma, e il modo in cui sta a grumi nel resto della supernova indica com'è andata l'esplosione.",
		"indizio": "Nasce nel cuore dell'esplosione di una stella massiccia."},
	"Alluminio-26": {
		"riga": "Radioattivo, vive circa un milione di anni: per questo ce n'è ancora, sparso nella galassia di oggi.",
		"contorno": "La fiamma non si è mai spenta.",
		"testo": "Lo fanno le stelle massicce, che lo spargono con i venti e con le supernove. Decadendo in magnesio-26 emette una luce gamma precisa, a 1,809 MeV, che viene da tutto il piano della galassia, più forte verso il centro: le stelle fanno nuclei anche adesso.",
		"indizio": "Lo spargono le stelle massicce, con i venti o esplodendo."},
	"Ferro-60": {
		"riga": "Ferro radioattivo delle stelle massicce: in 2,6 milioni di anni ne resta metà, e diventa cobalto.",
		"testo": "Nasce nei gusci della stella dove bruciano elio e carbonio: un ferro-58 cattura due neutroni, uno dopo l'altro. Il vento non lo porta via: esce solo con la supernova.",
		"indizio": "Nasce nei gusci di una stella massiccia, e ne esce solo quando esplode."},
	"Litio-6": {
		"riga": "Un litio leggero che nessuna stella sa fare: nasce quando un raggio cosmico spezza un nucleo.",
		"contorno": "Sei già spezzato.",
		"testo": "Un nucleo velocissimo colpisce un carbonio, un azoto o un ossigeno del gas e lo manda in pezzi: tra i frammenti ci sono litio, berillio e boro. Le stelle invece li distruggono, già a pochi milioni di gradi.",
		"indizio": "Nasce solo dai frammenti di un nucleo colpito da un raggio cosmico."},
	"Berillio-9": {
		"riga": "L'unico berillio stabile: nasce dai frammenti dei nuclei spezzati dai raggi cosmici.",
		"testo": "Nelle stelle il berillio non nasce, si consuma: tutto il berillio-9 viene dalla spallazione. I raggi cosmici di oggi ne fanno uno ogni circa 12 nuclei di litio e 17 di boro.",
		"indizio": "Nasce solo dai frammenti di un nucleo colpito da un raggio cosmico."},
	"Boro-10": {
		"riga": "Un boro che solo i raggi cosmici sanno fare, spezzando nuclei più pesanti.",
		"testo": "Nasce dalla spallazione, come il litio-6 e il berillio-9. I raggi cosmici di oggi fanno circa due volte e mezzo più boro-11 che boro-10.",
		"indizio": "Nasce solo dai frammenti di un nucleo colpito da un raggio cosmico."},
	"Boro-11": {
		"riga": "Il boro più comune: lo fanno i raggi cosmici, forse con un aiuto dai neutrini delle supernove.",
		"testo": "Nella spallazione ne nasce circa due volte e mezzo più del boro-10, e 80 atomi di boro su 100 sono boro-11. Che anche i neutrini delle supernove ne facciano una parte è un'ipotesi ancora aperta.",
		"indizio": "Nasce soprattutto dai frammenti di un nucleo colpito da un raggio cosmico."},
	"Raggio cosmico": {
		"riga": "Un nucleo lanciato quasi alla velocità della luce: quando ne colpisce un altro, lo manda in pezzi.",
		"contorno": "Ka-me-ha-me… troppo tardi, è già passato.",
		"testo": "Sono per circa il 90% protoni. Una delle loro sorgenti sono i resti di supernova, che li accelerano fin quasi alla velocità della luce.",
		"indizio": "Li accelerano i resti delle stelle esplose."},
	"Tecnezio-99": {
		"riga": "Nessun tecnezio è stabile: se lo trovi in una stella, quella stella lo sta facendo adesso.",
		"testo": "Si dimezza in 211.000 anni, un attimo nella vita di una stella. Nasce nelle giganti dei pulsi termici, dove i nuclei catturano neutroni lentamente, uno alla volta, e decade in rutenio-99.",
		"indizio": "Nasce nelle giganti che catturano neutroni lentamente."},
	"Azoto-14": {
		"riga": "Il collo di bottiglia del ciclo CNO: la materia si ferma qui ad aspettare.",
		"contorno": "Tu non passerai. Almeno, non in fretta.",
		"testo": "Quando l'idrogeno brucia insieme a carbonio, azoto e ossigeno, il passo più lento è l'azoto-14 che cattura un protone. Così la materia si accumula come azoto: nel nucleo del Sole quasi tutto il carbonio-12 di partenza è già diventato azoto-14.",
		"indizio": "Si accumula dove l'idrogeno brucia insieme a carbonio, azoto e ossigeno."},
	"Carbonio-13": {
		"riga": "Un carbonio con un neutrone in più: dà i neutroni alla cattura lenta delle giganti.",
		"testo": "Nasce nel ciclo CNO, quando il carbonio-12 cattura un protone. Nelle giganti forma una sacca sottile: lì cattura un nucleo di elio e libera un neutrone, e i nuclei attorno salgono verso gli elementi pesanti.",
		"indizio": "Nasce quando un carbonio cattura un protone, nelle stelle giganti."},
	"Neon-22": {
		"riga": "Nasce dall'azoto quando l'elio brucia, e dà neutroni alle stelle massicce.",
		"testo": "Quando l'elio brucia, l'azoto-14 lasciato dall'idrogeno cattura nuclei di elio e diventa neon-22. Nelle stelle massicce il neon-22 cattura a sua volta un nucleo di elio e libera i neutroni della cattura lenta.",
		"indizio": "Nasce dall'azoto, quando l'elio brucia."},
	"Berillio-7": {
		"riga": "Berillio radioattivo delle novae: in 53 giorni ne resta metà, e diventa litio-7.",
		"testo": "Nasce nell'esplosione sulla superficie di una nana bianca che prende idrogeno dalla compagna. Le nane bianche di carbonio e ossigeno ne fanno di più, ma le novae danno al massimo un decimo del litio della galassia.",
		"indizio": "Nasce nell'esplosione sulla superficie di una nana bianca che prende gas dalla compagna."},
	"Sodio-22": {
		"riga": "Sodio radioattivo delle novae sulle nane bianche di ossigeno e neon: in 2,6 anni ne resta metà.",
		"testo": "Lo fanno le novae sulle nane bianche di ossigeno e neon. Decadendo in neon-22 emette un raggio gamma caratteristico, di 1,275 MeV.",
		"indizio": "Nasce nelle esplosioni sulle nane bianche di ossigeno e neon."},
	"Plutonio-244": {
		"riga": "Il plutonio che vive più a lungo: in 81 milioni di anni ne resta metà.",
		"contorno": "Grande Giove!",
		"testo": "Lo fa solo la cattura rapida di neutroni, come torio e uranio. Quale evento lo produca davvero è ancora un'ipotesi.",
		"indizio": "Nasce solo quando i nuclei catturano neutroni a raffica."},
	# L'album Destini stellari dei capitoli 1-3 (sessione 7b-2, da R-COS-1063 a R-COS-1082). Le sagome della
	# Pulsar, della Nana bianca di ossigeno, neon e magnesio e del Collasso diretto dicono anche da che cosa
	# dipende la voce (R-COS-1062).
	"Resto di supernova": {
		"riga": "Gli strati di una stella esplosa, che corrono nello spazio e spazzano il gas che incontrano.",
		"contorno": "Tu sei già morto.",
		"testo": "L'onda d'urto scalda il gas a milioni di gradi, e il resto brilla in raggi X. Lì prendono velocità i raggi cosmici, e gli elementi della stella si mescolano al gas da cui nasceranno altre stelle.",
		"indizio": "È ciò che resta degli strati di una stella esplosa."},
	"Stella di neutroni": {
		"riga": "Il nucleo di una stella massiccia, schiacciato in una sfera di circa venticinque chilometri più pesante del Sole.",
		"contorno": "Altro che stanza della gravità.",
		"testo": "Nel collasso protoni ed elettroni si uniscono in neutroni: una zolletta della sua materia peserebbe circa un miliardo di tonnellate. Non brucia più niente e si raffredda piano: dopo un miliardo di anni è a circa cento kelvin.",
		"indizio": "Resta al centro quando una stella massiccia esplode."},
	"Pulsar": {
		"riga": "Una stella di neutroni che gira con un fascio storto: la vediamo lampeggiare ogni volta che passa su di noi.",
		"testo": "In media il fascio spazza un decimo del cielo, così solo una pulsar su dieci passa su di noi. In media nasce con circa tre giri al secondo; dopo una decina di milioni di anni rallenta e in radio si spegne.",
		"indizio": "Una stella di neutroni che gira: dipende dall'orientamento del fascio."},
	"Magnetar": {
		"riga": "Una stella di neutroni con un campo magnetico da cento a mille volte più forte del normale.",
		"contorno": "Magneto approverebbe.",
		"testo": "Brilla perché il suo campo enorme si consuma: quasi sempre oltre 10¹⁴ gauss, più di qualunque pulsar. Quante stelle di neutroni nascano così è ancora discusso: una stima dà quattro su dieci.",
		"indizio": "Una stella di neutroni nata con un campo magnetico enorme."},
	"Grumo di gas in caduta": {
		"riga": "Un grumo del disco attorno a una stella giovane, che cade sulla stella e la fa brillare di colpo.",
		"contorno": "Itadakimasu!",
		"testo": "Le stelle giovani crescono a scatti: la materia che cade sale di oltre mille volte, e la stella brilla circa cento volte di più. Che a causarli siano grumi del disco è una delle ipotesi.",
		"indizio": "Cade da un disco di gas attorno a una stella che nasce."},
	"Nana bruna": {
		"riga": "Una nube che collassa come per una stella, ma con troppo poca massa per accendere l'idrogeno.",
		"contorno": "Magikarp usa Splash! Ma non succede nulla!",
		"testo": "Si forma dal collasso di un grumo di gas freddo, come una stella, ma sotto circa 75 masse di Giove l'idrogeno non si accende. Brucia un po' di deuterio all'inizio, poi si raffredda per sempre, come una brace.",
		"indizio": "Nasce da una nube con troppo poca massa per accendersi."},
	"Nana rossa": {
		"riga": "La stella più piccola che accende l'idrogeno: lo brucia così piano che le più leggere durano migliaia di miliardi di anni.",
		"contorno": "Barbalbero direbbe che non c'è fretta.",
		"testo": "Sotto un quarto di massa solare il gas si rimescola da cima a fondo, così brucia quasi tutto il suo idrogeno. Sono le stelle più numerose, e nessuna è ancora morta: vivono molto più dell'età dell'universo.",
		"indizio": "Nasce da una nube con poca massa, ma abbastanza per accendersi."},
	"Nana bianca di carbonio e ossigeno": {
		"riga": "Il nucleo nudo di una stella di massa intermedia: più di mezzo Sole, in una sfera grande come la Terra.",
		"testo": "Non brucia più niente: da giovane supera i 100.000 gradi in superficie, poi si raffredda per miliardi di anni, sempre più debole e più rossa. Le più vecchie che si vedono hanno circa 11,5 miliardi di anni.",
		"indizio": "È il nucleo che resta quando una stella di massa intermedia perde i suoi strati."},
	"Nana bianca di ossigeno, neon e magnesio": {
		"riga": "Il nucleo di una stella che ha fatto in tempo a bruciare il carbonio: una nana bianca pesante e piccola.",
		"contorno": "Piccola e pesantissima, come Mjölnir.",
		"testo": "La stella ha bruciato anche il carbonio, e nel nucleo restano ossigeno, neon e magnesio. Le nane bianche oltre 1,1 masse solari sono per lo più così, e le più pesanti sono grandi poco più della Luna.",
		"indizio": "Il nucleo di una stella che ha bruciato anche il carbonio: dipende da quanto è cresciuto il nucleo."},
	"Nebulosa planetaria": {
		"riga": "Gli strati esterni di una stella di massa intermedia, soffiati via e accesi dalla nana bianca al centro.",
		"testo": "La luce ultravioletta della nana bianca accende il gas da dentro. In circa ventimila anni la nebulosa si allarga e si spegne, e restituisce alla galassia gli strati della stella, con il carbonio che la stella ha fatto.",
		"indizio": "Nasce quando una stella di massa intermedia perde gli strati esterni."},
	"Buco nero stellare": {
		"riga": "Il nucleo di una stella molto massiccia, collassato così tanto che da lui non esce niente, neanche la luce.",
		"contorno": "Lasciate ogni speranza, voi ch'entrate.",
		"testo": "Oltre l'orizzonte niente torna indietro: quello che ci cade dentro è perso per sempre. Secondo i modelli, oltre circa 25 masse solari l'esplosione è debole: il materiale ricade sulla stella di neutroni appena nata e la fa collassare.",
		"indizio": "Resta quando collassa il nucleo di una stella molto massiccia."},
	"Collasso diretto, senza supernova": {
		"riga": "Una stella molto massiccia che collassa senza riuscire a esplodere: al posto della supernova, la stella sparisce.",
		"contorno": "Signor Stark, non mi sento tanto bene…",
		"testo": "Secondo i modelli succede alle stelle di oltre circa 40 masse solari, povere di metalli. Prima di sparire una supergigante blu manda un lampo ultravioletto di qualche ora, poi per qualche settimana brilla circa cinque volte di più.",
		"indizio": "Una stella molto massiccia che non riesce a esplodere: dipende dalla massa esatta della stella."},
	"Nana nera": {
		"riga": "Una nana bianca che si è raffreddata fino a non brillare più: la brace di una stella, spenta del tutto.",
		"contorno": "L'inverno è arrivato.",
		"testo": "Secondo i modelli una nana bianca impiega circa 10¹⁷ anni per spegnersi. Poi, se il protone non decade, dura almeno 10¹¹⁰⁰ anni; se decade, si dissolve prima, tra 10³² e 10⁴⁹ anni. Quale delle due, non si sa ancora.",
		"indizio": "Arriverà quando le nane bianche si saranno raffreddate del tutto."},
	"Brillamento di nana rossa": {
		"riga": "Un'esplosione magnetica sulla superficie di una nana rossa: per qualche minuto la stella brilla molte volte di più.",
		"contorno": "Super Saiyan, ma solo per un'ora.",
		"testo": "Le nane rosse giovani ne fanno di cento-mille volte più energetici di quelle vecchie. Forse i brillamenti fanno anche un po' di litio, spezzando nuclei con le particelle accelerate: è un'ipotesi ancora discussa.",
		"indizio": "Scoppia sulla superficie di una nana rossa giovane."},
	"Nova": {
		"riga": "Una nana bianca che prende idrogeno dalla compagna: quando ne ha abbastanza, lo strato si accende tutto insieme.",
		"contorno": "Come la Fenice di Ikki: torna sempre.",
		"testo": "La nana bianca resta intera e di solito, dopo diecimila anni o più, esplode di nuovo, con l'idrogeno nuovo della compagna. Nel lampo diventa da mille a un milione di volte più luminosa.",
		"indizio": "Esplode sulla superficie di una nana bianca che ha una compagna."},
	"Supernova di tipo Ia": {
		"riga": "Una nana bianca che esplode tutta: in un paio di secondi brucia la stella intera, e non resta niente.",
		"contorno": "Questa stella si autodistruggerà tra due secondi.",
		"testo": "Circa 0,6 masse solari diventano nichel-56, poi ferro: così nasce circa metà del ferro della galassia. Come arriva a esplodere è aperto: prende materia da una compagna, o si fonde con un'altra nana bianca.",
		"indizio": "Nasce quando una nana bianca esplode tutta."},
	"Kilonova": {
		"riga": "Due stelle di neutroni che si avvicinano a spirale e si fondono: la materia espulsa cattura neutroni a raffica.",
		"contorno": "Altro che pietra filosofale.",
		"testo": "La materia esce a uno-tre decimi della velocità della luce, ed è uno dei posti dove nascono oro e platino. La kilonova brilla per giorni: prima blu, poi rossa.",
		"indizio": "Nasce dallo scontro di due stelle di neutroni."},
	"Binaria a raggi X": {
		"riga": "Una stella di neutroni che gira attorno a una supergigante e ne cattura il vento, brillando in raggi X.",
		"contorno": "Come Kirby: aspira tutto.",
		"testo": "Le due stelle sono nate insieme: la più grande è esplosa per prima, e la coppia ha retto. La compagna è larga circa trenta volte il Sole, e il suo vento tiene accesa la sorgente da centomila a un milione di anni.",
		"indizio": "Una stella di neutroni che vive accanto a una stella molto massiccia."},
	"Supernova magnetorotazionale": {
		"riga": "Nei modelli, una stella massiccia che gira velocissima e ha un campo magnetico forte esplode con due getti.",
		"contorno": "Gotta go fast!",
		"testo": "Non è mai stata osservata come classe: la prevedono i modelli. Dopo il collasso il nucleo fa un giro in un millesimo di secondo, e i getti lanciano materia ricca di neutroni, con un po' di europio. Forse spiega le ipernove.",
		"indizio": "Una stella massiccia che gira velocissima, con un campo magnetico forte."},
	"Lampo gamma e onda gravitazionale": {
		"riga": "Due stelle di neutroni che si scontrano: mandano onde gravitazionali e, subito dopo, un lampo di raggi gamma.",
		"contorno": "Ho avvertito un grande turbamento nella Forza.",
		"testo": "Mentre le due stelle girano sempre più strette, le onde salgono di tono per circa cento secondi; il lampo gamma dura meno di due secondi. Una volta è arrivato 1,7 secondi dopo lo scontro, da 130 milioni di anni luce.",
		"indizio": "Arriva da lontano quando due stelle di neutroni si scontrano."},
	# L'album Galassia, del capitolo 4 (da R-COS-1183 a R-COS-1200, scritti il 2026-11-27): le voci del banco e
	# dell'evento del capitolo 4 hanno i loro testi quando entrano nel prototipo, con la sessione 9b-3.
	"Nube molecolare": {
		"riga": "Una nube di gas freddo e denso, dove l'idrogeno sta in molecole: è qui che nascono le stelle.",
		"testo": "Dentro è a 10-20 gradi sopra lo zero assoluto. Nei punti più densi la gravità vince la pressione, e il gas collassa in stelle: vicino al Sole, tra 70 e 90 su cento nascono in ammassi.",
		"indizio": "Si forma dove il gas della Galassia si raffredda e si addensa."},
	"Stelle di Popolazione III": {
		"riga": "Le prime stelle, fatte quasi solo di idrogeno ed elio: nessuno ne ha ancora vista una.",
		"contorno": "Le aspettiamo, come Godot.",
		"testo": "Senza metalli il gas si raffredda poco, e per questo le prime stelle erano massicce. Potrebbero essere nate già 100 milioni di anni dopo il Big Bang; le loro ceneri hanno permesso al gas di fare anche stelle piccole.",
		"indizio": "Le prime stelle, nate dal gas lasciato dal Big Bang."},
	"Stelle di Popolazione II": {
		"riga": "Stelle vecchie, povere di elementi pesanti: vivono soprattutto nell'alone della Galassia e negli ammassi globulari.",
		"testo": "Hanno età tipiche di 11-13 miliardi di anni: quando sono nate, le stelle esplose prima avevano arricchito il gas solo un poco. Ma la divisione in popolazioni è una semplificazione: il centro della Galassia è vecchio, e ricco di metalli.",
		"indizio": "Nascono quando il gas della Galassia ha ancora pochi metalli."},
	"Stelle di Popolazione I": {
		"riga": "Stelle ricche di elementi pesanti, come il Sole: vivono nel disco della Galassia, e ne nascono ancora oggi.",
		"testo": "Hanno età molto diverse, dalle appena nate a circa 10 miliardi di anni. Più metalli hanno, più spesso hanno pianeti giganti: tra le più ricche, circa una su quattro.",
		"indizio": "Nascono dal gas già ricco delle ceneri di molte stelle."},
	"Prime galassie": {
		"riga": "Le prime galassie: brillavano già meno di 300 milioni di anni dopo il Big Bang, piene di stelle giovani.",
		"testo": "Erano compatte e luminose, e già arricchite di elementi pesanti dalle stelle che le avevano precedute. Le galassie piccole di allora si scontravano e si univano spesso, e così la loro massa in stelle cresceva in fretta.",
		"indizio": "Si accesero quando l'universo era ancora giovanissimo."},
	"Ammasso globulare": {
		"riga": "Una sfera di stelle vecchie, legate dalla gravità, che gira attorno al centro della Galassia: ce ne sono circa 150.",
		"testo": "Le loro età vanno da circa 11,5 a 13,5 miliardi di anni. Gli ammassi più poveri di metalli sono anche i più vecchi.",
		"indizio": "Si formò quando la Galassia era giovane, e vive nel suo alone."},
	"Ammasso aperto": {
		"riga": "Un gruppo di stelle nate insieme dalla stessa nube, nel disco della Galassia: da poche decine a poche migliaia.",
		"testo": "La gravità le tiene unite, ma non per sempre: dopo circa un miliardo di anni quasi tutti gli ammassi aperti si sono sciolti nel disco. Le loro stelle restano, sparse tra le altre.",
		"indizio": "Nasce quando una nube molecolare si condensa in stelle."},
	"Disco spesso": {
		"riga": "Il disco più antico della Galassia: ha cominciato a fare stelle 13 miliardi di anni fa.",
		"testo": "Circa due miliardi di anni dopo, l'arrivo di una galassia nana gli ha fatto fare stelle più in fretta. Le sue stelle salgono e scendono dal piano circa tre volte più lontano di quelle del disco giovane.",
		"indizio": "Si formò per primo, nella giovinezza della Galassia."},
	"Disco sottile": {
		"riga": "Il disco più giovane della Galassia, sottile e largo: qui nascono ancora oggi le stelle.",
		"testo": "È nato nella seconda fase della Galassia, dopo il disco antico. È largo circa 100.000 anni luce, ma le sue stelle di solito stanno a meno di mille anni luce dal piano.",
		"indizio": "Si formò dopo il disco antico, ed è ancora giovane."},
	"Barra centrale": {
		"riga": "Una barra di stelle che attraversa il centro della Galassia: la nostra è una spirale barrata.",
		"testo": "Dal centro, ogni metà della barra si allunga per circa 10.000 anni luce. Il rigonfiamento di stelle al centro della Galassia è in gran parte la barra stessa: la sua parte interna, gonfia, a forma di nocciolina.",
		"indizio": "Si forma nel centro di un disco di stelle."},
	"Bracci a spirale": {
		"riga": "I bracci del disco dove nascono le stelle più massicce: nella Galassia sono quattro, con un margine di dubbio.",
		"testo": "Si contano seguendo le regioni dove nascono le stelle massicce, e tra un braccio e l'altro ci sono segmenti e speroni. Il conto dipende da come si collegano i tratti al di là del centro: senza quel collegamento servirebbe un quinto braccio.",
		"indizio": "Si disegnano nel disco, dove nascono le stelle più massicce."},
	"Alone di materia oscura": {
		"riga": "Un alone di materia che non si vede, molto più grande del disco: finora si è rivelato solo con la sua gravità.",
		"contorno": "Si vede solo dai vestiti, come l'Uomo invisibile.",
		"testo": "Si estende per almeno 600.000 anni luce, sei volte il disco di stelle. Non emette luce, non la assorbe e non la riflette: che cosa sia, non si sa ancora.",
		"indizio": "Avvolge la Galassia senza farsi vedere."},
	"Bolle di Fermi": {
		"riga": "Due bolle enormi di raggi gamma, una sopra e una sotto il centro della Galassia.",
		"testo": "Si alzano per 50 gradi di cielo sopra e sotto il centro. Che cosa le abbia gonfiate non si sa ancora: forse il buco nero centrale, quando ingoiava molta materia, forse una fiammata di stelle nuove.",
		"indizio": "Le ha gonfiate qualcosa successo nel centro della Galassia."},
	"Alone stellare": {
		"riga": "Una nube rada di stelle attorno alla Galassia, fatta quasi tutta dei resti di galassie nane inghiottite.",
		"contorno": "Sarete assimilati. La resistenza è inutile.",
		"testo": "Più di 95 stelle su cento appartengono a una struttura riconoscibile: le galassie inghiottite si distinguono ancora. Vicino al piano, invece, molte stelle vengono dal disco antico, scaldato e sparpagliato.",
		"indizio": "Lo formano le galassie piccole che la Galassia inghiotte."},
	"Buco nero supermassiccio centrale": {
		"riga": "Il buco nero al centro della Galassia: ha più di quattro milioni di volte la massa del Sole.",
		"contorno": "Più piccolo di Gargantua, ma è il nostro.",
		"testo": "Il gas caldissimo che gli gira attorno, a circa un terzo della velocità della luce, manda lampi di luce infrarossa. Come nascano buchi neri così grandi non si sa ancora: forse da buchi neri di stelle che crescono, forse dal collasso di stelle enormi.",
		"indizio": "Sta nel centro della Galassia, e non lascia uscire la luce."},
	"Galassia nana satellite": {
		"riga": "Una piccola galassia che gira attorno a una più grande, come una luna attorno al suo pianeta.",
		"testo": "Attorno alla Galassia ne girano più di cinquanta, tra certe e probabili. Secondo le stime sono circa 220, e le altre aspettano ancora di essere viste.",
		"indizio": "Gira attorno alla Galassia, finché la gravità non la tira dentro."},
	"Galassia nana in arrivo": {
		"riga": "Una galassia nana che cade verso la Galassia: a ogni passaggio vicino perde gas, e nel disco si accendono nuove stelle.",
		"testo": "Le maree della Galassia la sfilacciano, e le stelle strappate formano una lunga scia che avvolge la Galassia. Oltre circa 80.000 anni luce dal centro, gran parte dell'alone viene da lei.",
		"indizio": "Arriva da fuori, attirata dalla gravità della Galassia."},
	"Fusione con una galassia nana": {
		"riga": "Una galassia nana inghiottita: le sue stelle si sparpagliano nell'alone, e il suo arrivo accende nuove stelle nel disco.",
		"testo": "Circa 11 miliardi di anni fa la Galassia ne ha inghiottita una grande, e il disco antico ha fatto stelle più in fretta. Entro circa 80.000 anni luce dal centro, gran parte dell'alone viene ancora da lei.",
		"indizio": "Succede quando una galassia piccola cade in una grande."},
	# L'album Pianeti, del capitolo 5 (da R-COS-1201 a R-COS-1214, scritti il 2026-11-27): il disco di detriti e la
	# Collisione nel disco di detriti hanno i loro testi dalla sessione 9b-6, quando entrano nel prototipo.
	"Disco di detriti": {
		"riga": "Un disco di polvere e ghiaccio attorno a una stella, fatto dagli scontri tra asteroidi e comete.",
		"testo": "Arriva quando il gas del disco è finito. La polvere non dura: la luce della stella spazza via i granelli più fini, e così ogni granello che si vede è nato da uno scontro recente.",
		"indizio": "Resta attorno a una stella quando il gas del disco è finito."},
	"Collisione nel disco di detriti": {
		"riga": "Due corpi di un disco di detriti che si scontrano e si sbriciolano in una nube di polvere.",
		"testo": "Attorno a una stella vicina si sono viste due nubi così in circa vent'anni, nate da corpi larghi decine di chilometri. I modelli ne aspettavano al massimo una ogni centomila anni.",
		"indizio": "Succede quando due corpi di un disco di detriti si scontrano."},
	"Disco protoplanetario": {
		"riga": "Un disco di gas e polvere attorno a una stella appena nata: è qui che si formano i pianeti.",
		"testo": "Dura poco: metà delle stelle giovani lo perde in meno di circa tre milioni di anni, quasi tutte entro sei. In alcuni dischi si vedono solchi ad anelli: forse li scavano i pianeti che crescono.",
		"indizio": "Avvolge una stella che è appena nata."},
	"Pianeta terrestre": {
		"riga": "Un pianeta di roccia e metallo, grande come la Terra o più piccolo, nato nella parte calda del disco.",
		"testo": "Vicino alla stella il ghiaccio non regge, e restano roccia e metallo. Per crescere servono decine di milioni di anni di scontri: nella Terra, più di nove parti su dieci della massa sono ferro, ossigeno, silicio e magnesio.",
		"indizio": "Nasce nella parte calda di un disco attorno a una stella giovane."},
	"Super-Terra": {
		"riga": "Un pianeta più grande della Terra e più piccolo dei giganti di ghiaccio: da due a dieci volte la sua massa.",
		"testo": "Tra i pianeti vicini alle loro stelle, quelli tra la Terra e i giganti di ghiaccio sono i più comuni, e nel nostro sistema non ce n'è nessuno. I più piccoli stanno attorno a 1,3 volte il raggio della Terra: di roccia, di gas o di tutti e due.",
		"indizio": "Nasce nella parte calda del disco, quando c'è materiale per crescere di più."},
	"Mini-Nettuno": {
		"riga": "Un pianeta più grande della Terra ma più piccolo dei giganti di ghiaccio, avvolto in un'atmosfera di idrogeno ed elio.",
		"testo": "È una delle due famiglie più comuni tra i pianeti vicini alle loro stelle, attorno a 2,4 volte il raggio della Terra. Tra loro e i grandi pianeti di roccia c'è un vuoto: forse molti pianeti di roccia sono pianeti come questo che hanno perso il gas.",
		"indizio": "Nasce nella parte fredda del disco, dove trova un po' di gas."},
	"Nettuniano": {
		"riga": "Un pianeta grande come i giganti di ghiaccio, con un'atmosfera spessa di idrogeno ed elio.",
		"testo": "Sotto l'atmosfera, gran parte della massa è un fluido caldo e denso di acqua, metano e ammoniaca, attorno a un piccolo nucleo di roccia. Nel nostro sistema ce ne sono due, i pianeti più lontani dalla stella.",
		"indizio": "Nasce nella parte fredda del disco, con più gas di un pianeta piccolo."},
	"Gigante gassoso": {
		"riga": "Un pianeta enorme, fatto soprattutto di idrogeno ed elio come le stelle: nasce lontano dalla sua stella.",
		"testo": "Prima cresce un nucleo solido di circa dieci masse terrestri, poi la sua gravità tira giù il gas del disco, in fretta. Deve sbrigarsi: il gas del disco dura pochi milioni di anni.",
		"indizio": "Nasce nella parte fredda del disco, dove il ghiaccio aiuta a crescere."},
	"Giove caldo": {
		"riga": "Un gigante gassoso che gira attorno alla stella in meno di dieci giorni, così vicino da arrivare a migliaia di gradi.",
		"testo": "Ne ha uno circa una stella su cento simili al Sole. Come sia arrivato così vicino non si sa ancora: forse è nato lì, forse è migrato nel disco di gas, forse lo hanno spinto altri pianeti.",
		"indizio": "Un gigante gassoso finito vicinissimo alla sua stella."},
	"Pianeta di lava": {
		"riga": "Un pianeta di roccia così vicino alla stella che un anno dura meno di un giorno: forse la superficie è fusa.",
		"contorno": "Il pavimento è lava!",
		"testo": "Uno dei più studiati arriva a circa 2.400 gradi sul lato illuminato, abbastanza per fondere la roccia. Ma i dati si spiegano in due modi: con colate di magma in superficie, o con un'atmosfera spessa. Pianeti così girano attorno a circa una stella su duecento simili al Sole.",
		"indizio": "Un pianeta di roccia nato vicinissimo alla sua stella."},
	"Mondo oceanico": {
		"riga": "Un pianeta fatto forse per metà d'acqua e per metà di roccia, coperto da un oceano profondo.",
		"contorno": "Waterworld.",
		"testo": "Attorno alle stelle piccole, i pianeti di questa taglia sembrano dividersi in tre famiglie: di roccia, d'acqua e di gas. Quelli d'acqua si sarebbero formati dove c'è il ghiaccio, e poi sarebbero migrati verso la stella. Lo dicono le densità, non l'acqua vista.",
		"indizio": "Un pianeta nato nella parte fredda del disco, dove c'è il ghiaccio."},
	"Pianeta attorno a due stelle": {
		"riga": "Un pianeta che gira attorno a due stelle insieme, che a loro volta girano l'una attorno all'altra.",
		"contorno": "Due tramonti, come su Tatooine.",
		"testo": "Uno di questi ha circa cento volte la massa della Terra, e fa il giro della coppia in 229 giorni. Le sue due stelle hanno il 69% e il 20% della massa del Sole.",
		"indizio": "Un pianeta nato attorno a una stella che ha una compagna."},
	"Pianeta attorno a una pulsar": {
		"riga": "Un pianeta che gira attorno a una pulsar, il nocciolo rimasto da una stella esplosa.",
		"testo": "Meno di una pulsar veloce su cento ha un compagno così piccolo. Sopravvivere all'esplosione è quasi impossibile: forse questi pianeti nascono dopo, dai resti di una stella compagna fatta a pezzi.",
		"indizio": "Un pianeta nato attorno a una stella di neutroni che gira."},
	"Pianeta errante": {
		"riga": "Un pianeta scagliato fuori dal sistema in cui era nato, che vaga tra le stelle senza una stella sua.",
		"contorno": "Lonely Planet, alla lettera.",
		"testo": "Secondo l'ultima stima sono circa venti per ogni stella, quasi tutti piccoli, e insieme pesano come ottanta Terre per stella. Ma le stime sono cambiate molto: la prima ne vedeva soprattutto di grandi come giganti gassosi.",
		"indizio": "Un pianeta lanciato fuori dal sistema in cui era nato."},
	# Le voci dell'album Sistema Solare (docs/cosmo/01-design-testi.md, Sistema Solare, da R-COS-1215 a R-COS-1247),
	# esattamente come nei documenti: le 30 della run del Sole (sessione 9b-8).
	"Sole": {
		"riga": "La nostra stella: una nana gialla che da 4,6 miliardi di anni fonde idrogeno in elio, a quasi metà della sua vita.",
		"contorno": "Tutto ciò che la luce tocca è il tuo regno.",
		"testo": "Ogni secondo fonde circa 600 milioni di tonnellate di idrogeno, e circa 4 milioni diventano energia. Da sola fa il 99,8% della massa del nostro sistema. Tra circa 7,6 miliardi di anni sarà una gigante rossa, 256 volte più larga di oggi.",
		"indizio": "Si accende nel cuore della nube da cui nasce il nostro sistema."},
	"Mercurio": {
		"riga": "Il pianeta più piccolo e più vicino alla nostra stella: le gira attorno in 88 giorni, a circa 47 chilometri al secondo.",
		"testo": "Il suo nucleo di ferro arriva a circa l'85% del raggio. Non ha un'atmosfera che tenga il calore, solo un velo sottilissimo di gas: di giorno arriva a 430 gradi, di notte scende a -180.",
		"indizio": "Si forma nella parte più calda del disco, vicinissimo alla nostra stella."},
	"Venere": {
		"riga": "Il pianeta più caldo, ma non il più vicino alla stella: sotto nubi di acido solforico, il suolo è a 464 gradi.",
		"testo": "Lo scalda un effetto serra fuori controllo: l'aria è quasi tutta anidride carbonica, e preme più di 90 volte quella del nostro pianeta. Gira su se stesso al contrario, e così piano che un suo giorno dura più del suo anno.",
		"indizio": "Si forma nella parte calda del disco, vicino alla nostra stella."},
	"Terra": {
		"riga": "Il nostro pianeta: il terzo dalla stella, l'unico del sistema con acqua liquida in superficie.",
		"contorno": "Telefono casa.",
		"testo": "Più di nove parti su dieci della sua massa sono ferro, ossigeno, silicio e magnesio. Per crescere le sono serviti decine di milioni di anni di scontri, e l'ultimo, il più grande, ha fatto nascere la nostra luna.",
		"indizio": "Cresce nella parte calda del disco, con la roccia e il metallo."},
	"Marte": {
		"riga": "Un pianeta di roccia più piccolo del nostro, rosso perché il ferro delle sue rocce e della sua polvere si è arrugginito.",
		"testo": "È cresciuto in fretta: metà della sua massa in meno di circa due milioni di anni, poi nessuno scontro grande. Per alcuni studi è un embrione di pianeta, che non è mai cresciuto oltre. Ha il vulcano più grande del nostro sistema.",
		"indizio": "Cresce nella parte calda del disco, più lontano degli altri pianeti di roccia."},
	"Giove": {
		"riga": "Il pianeta più grande: ha più del doppio della materia di tutti gli altri corpi del sistema messi insieme, tolta la stella.",
		"testo": "È anche il più antico: il suo nucleo aveva circa 20 masse terrestri meno di un milione di anni dopo la nascita del sistema. Crescendo ha aperto un solco nel disco, che ha tenuto separato il materiale interno da quello esterno.",
		"indizio": "Si forma per primo, nella parte fredda del disco."},
	"Saturno": {
		"riga": "Il secondo gigante, così leggero che in una vasca d'acqua abbastanza grande galleggerebbe.",
		"testo": "In media ha circa sette decimi della densità dell'acqua, perché è fatto soprattutto di idrogeno ed elio. Gli girano attorno 274 lune conosciute, più del doppio di quelle del gigante più grande.",
		"indizio": "Si forma nella parte fredda del disco, con il ghiaccio e il gas."},
	"Urano": {
		"riga": "Un gigante di ghiaccio coricato su un fianco: gira attorno alla stella rotolando, come una palla.",
		"testo": "Il suo asse è inclinato di quasi 98 gradi, e un suo anno dura 84 dei nostri: ogni polo ha circa 42 anni di estate continua, poi altrettanti di notte. Forse lo ha rovesciato, molto tempo fa, uno scontro con un corpo grande come il nostro pianeta.",
		"indizio": "Si forma lontano, nella parte fredda del disco."},
	"Nettuno": {
		"riga": "Il pianeta più lontano dalla stella: un gigante di ghiaccio blu, con i venti più forti del nostro sistema.",
		"contorno": "Via col vento, a 2.000 all'ora.",
		"testo": "I suoi venti superano i 2.000 chilometri all'ora, e un suo anno dura circa 165 dei nostri. Sotto le nubi, oltre otto decimi della massa sono un fluido caldo e denso di acqua, metano e ammoniaca, attorno a un piccolo nucleo di roccia.",
		"indizio": "Si forma nella parte più lontana e fredda del disco."},
	"Theia": {
		"riga": "Un pianeta forse grande come il pianeta di ruggine, scomparso nello scontro con il nostro: dai detriti è nata la nostra luna.",
		"testo": "Gli isotopi delle rocce dicono che veniva dalla parte interna del sistema, forse da più vicino alla stella del nostro pianeta. Quando sia avvenuto lo scontro è ancora discusso: tra circa 50 e 150 milioni di anni dopo i primi solidi.",
		"indizio": "Un pianeta nato nella parte calda del disco, vicino al nostro."},
	"Luna": {
		"riga": "La nostra luna: nata dai detriti di uno scontro gigante, è larga più di un quarto del nostro pianeta.",
		"contorno": "Che fai tu, luna, in ciel?",
		"testo": "Le sue rocce hanno quasi la stessa composizione di quelle del nostro pianeta. Da allora si allontana piano, circa 3,8 centimetri all'anno, e ci mostra sempre la stessa faccia.",
		"indizio": "Nasce dai detriti di uno scontro tra due pianeti."},
	"Fascia degli asteroidi": {
		"riga": "Un anello di sassi tra i pianeti di roccia e i giganti: i pezzi di un pianeta mai nato.",
		"testo": "Tutta insieme pesa circa quattro decimillesimi del nostro pianeta, e quasi quattro decimi sono il suo sasso più grande. Secondo alcuni modelli il gigante più grande l'ha svuotata e rimescolata, migrando verso la stella e poi tornando indietro.",
		"indizio": "Avanza nella parte calda del disco, dove nessun pianeta riesce a crescere."},
	"Cerere": {
		"riga": "Il corpo più grande della fascia di sassi tra i pianeti di roccia e i giganti: un pianeta nano.",
		"testo": "È l'unico pianeta nano della parte interna del sistema, e da solo fa quasi quattro decimi della massa della fascia. Le sue macchie chiare sono soprattutto sali, forse portati su da acqua salata che sta in profondità.",
		"indizio": "Il sasso più grande rimasto tra i pianeti di roccia e i giganti."},
	"Fascia di Kuiper": {
		"riga": "Una ciambella di corpi ghiacciati che gira oltre l'ultimo gigante, il più lontano dalla stella.",
		"testo": "Tutta insieme pesa circa due centesimi del nostro pianeta, e quattro decimi della massa stanno nei suoi corpi più grandi. Quando due di loro si scontrano, i pezzi possono cadere verso la stella e diventare comete.",
		"indizio": "Avanza nella parte fredda del disco, oltre l'ultimo gigante."},
	"Plutone": {
		"riga": "Un pianeta nano della ciambella di ghiaccio, più piccolo della nostra luna, con un grande cuore chiaro sulla superficie.",
		"testo": "Al centro del cuore c'è una pianura di ghiaccio senza crateri, quindi giovane: al massimo una decina di milioni di anni. La sua luna più grande è larga circa metà di lui: in proporzione, la più grande del sistema.",
		"indizio": "Avanza nella parte fredda del disco, tra i ghiacci oltre l'ultimo gigante."},
	# Le Comete, lo Sciame di meteore e la nube di Oort (da R-COS-1230 a R-COS-1235, docs/cosmo/01-design-testi.md), dalla
	# sessione 9b-10, quando entrano nel prototipo.
	"Comete": {
		"riga": "Palle di neve sporca, fatte di ghiacci, roccia e polvere: vicino alla stella si scaldano e mettono una coda.",
		"contorno": "Don't Look Up.",
		"testo": "La coda di gas punta sempre lontano dalla stella, spinta dal suo vento; quella di polvere si curva lungo l'orbita. Le comete arrivano dai serbatoi di ghiaccio ai margini del sistema, e lungo la strada lasciano una scia di polvere.",
		"indizio": "Arrivano dai ghiacci ai margini del nostro sistema."},
	"Sciame di meteore": {
		"riga": "Una pioggia di stelle cadenti: granelli lasciati da una cometa che bruciano entrando nell'aria del nostro pianeta.",
		"contorno": "San Lorenzo, io lo so perché tanto di stelle…",
		"testo": "Torna ogni anno negli stessi giorni, quando il nostro pianeta attraversa la scia di polvere di una cometa. I granelli vanno da un chicco di sabbia a un pisello, e arrivano a decine di chilometri al secondo.",
		"indizio": "Nasce dalla polvere che una cometa lascia lungo la sua strada."},
	"Nube di Oort": {
		"riga": "Un guscio di corpi ghiacciati attorno a tutto il sistema, così lontano che non si è mai visto direttamente.",
		"contorno": "Hic sunt leones.",
		"testo": "Lo fanno pensare le comete che arrivano da lì. Nei modelli l'hanno riempita soprattutto i due giganti di ghiaccio, lanciando lontano i corpi del disco, e conta da cento a mille miliardi di comete.",
		"indizio": "Un guscio di ghiacci lanciati ai margini del sistema dai giganti."},
	"Haumea": {
		"riga": "Un pianeta nano della ciambella di ghiaccio, allungato come un pallone da rugby: gira su se stesso in circa quattro ore.",
		"contorno": "Let it rip!",
		"testo": "È il primo corpo oltre l'ultimo gigante in cui si sono trovati anelli. Ha due lune, e una famiglia di corpi di ghiaccio con orbite quasi uguali alla sua: forse le schegge di un antico scontro.",
		"indizio": "Un corpo di ghiaccio cresciuto oltre l'ultimo gigante, tra i più veloci a girare."},
	"Makemake": {
		"riga": "Un pianeta nano rosso-bruno della ciambella di ghiaccio: visto dal nostro pianeta, dopo il cuore ghiacciato è il suo corpo più luminoso.",
		"testo": "La superficie è coperta di metano ed etano ghiacciati. Ha una piccola luna, più di mille volte più debole di lui: dalla sua orbita, misurata da poco e ancora da confermare, ha circa un quinto della massa del cuore ghiacciato.",
		"indizio": "Un corpo di ghiaccio cresciuto oltre l'ultimo gigante, tra i più luminosi."},
	"Eris": {
		"riga": "Un pianeta nano circa tre volte più lontano dalla stella del cuore ghiacciato: un suo anno dura 557 dei nostri.",
		"contorno": "Il regno di Molto Molto Lontano.",
		"testo": "È appena più piccolo del cuore ghiacciato, ma pesa circa un quarto di più. La sua orbita è inclinata di circa 44 gradi su quella dei pianeti, e la sua superficie di metano gelato è chiarissima.",
		"indizio": "Un corpo di ghiaccio cresciuto oltre l'ultimo gigante, su un'orbita molto lontana."},
	"Ganimede": {
		"riga": "La luna più grande del sistema, più grande anche del pianeta più vicino alla stella: gira attorno al gigante più grande.",
		"testo": "È l'unica luna conosciuta con un campo magnetico suo, e ci sono forti indizi di un oceano salato sotto la superficie. Ogni suo giro attorno al gigante dura quattro giri della luna dei vulcani.",
		"indizio": "Una luna cresciuta attorno al gigante più grande, nella parte fredda del disco."},
	"Titano": {
		"riga": "La luna più grande del gigante che galleggerebbe: ha laghi di metano, e un'aria che preme una volta e mezza la nostra.",
		"testo": "È l'unico corpo, oltre il nostro pianeta, dove si conoscono liquidi in superficie, ma sono metano ed etano: lì piove metano. Sotto la crosta di ghiaccio c'è un oceano.",
		"indizio": "Una luna cresciuta attorno al gigante che galleggerebbe, nella parte fredda del disco."},
	"Encelado": {
		"riga": "Una piccola luna di ghiaccio del gigante che galleggerebbe, che dal polo sud spruzza getti d'acqua nello spazio.",
		"testo": "I getti vengono da un oceano sotto il ghiaccio e portano sali e molecole organiche; granelli di silice fanno pensare a sorgenti calde sul fondo. Quello che esce va a formare uno degli anelli del gigante.",
		"indizio": "Una piccola luna di ghiaccio cresciuta attorno al gigante che galleggerebbe."},
	"Anelli di Saturno": {
		"riga": "Miliardi di pezzi di ghiaccio e roccia attorno al gigante che galleggerebbe: arrivano a 282.000 chilometri, spessi una decina di metri.",
		"contorno": "Neanche Sonic ne raccoglie così tanti.",
		"testo": "Quanto siano antichi è discusso: certe misure li dicono giovani, al massimo qualche centinaio di milioni di anni, ma per alcuni modelli anelli antichi possono sembrare nuovi. Intanto perdono pezzi, che piovono sul gigante.",
		"indizio": "Ghiaccio e roccia che girano attorno al gigante che galleggerebbe."},
	"Eliosfera": {
		"riga": "La bolla che il vento della nostra stella gonfia attorno al sistema, finché non lo ferma il gas tra le stelle.",
		"contorno": "Il Truman Show, ma la porta è aperta.",
		"testo": "Il suo confine sta a circa 120 volte la distanza tra il nostro pianeta e la stella. Ferma gran parte dei raggi cosmici della Galassia; che forma abbia, con una coda lunga come una cometa o senza, è ancora discusso.",
		"indizio": "La gonfia il vento della nostra stella."},
	"Solidi più antichi": {
		"riga": "Granelli ricchi di calcio e alluminio, chiusi nei meteoriti: i primi solidi del nostro sistema, nati 4.567 milioni di anni fa.",
		"testo": "La loro età fa da tempo zero per tutto il resto. Si pensa che siano nati vicino alla giovane stella, e poi portati più lontano. Avevano più alluminio-26 di tutti: il suo decadimento ha scaldato e fuso i primi corpi.",
		"indizio": "I primi granelli che si fanno solidi vicino alla stella giovane."},
	"Europa": {
		"riga": "Una luna del gigante più grande: sotto un guscio di ghiaccio spesso 15-25 chilometri ha forse un oceano salato.",
		"contorno": "Tutti questi mondi sono vostri, tranne Europa.",
		"testo": "L'oceano sarebbe profondo 60-150 chilometri, con forse il doppio dell'acqua dei nostri oceani. Le maree del gigante la flettono e la scaldano: sul fondo potrebbero esserci sorgenti calde.",
		"indizio": "Una luna cresciuta attorno al gigante più grande, tra il ghiaccio e la roccia."},
	"Io": {
		"riga": "La luna più vulcanica del sistema: centinaia di vulcani, con fontane di lava alte decine di chilometri.",
		"testo": "Il calore viene dalle maree del gigante più grande, che la stirano e la scaldano dentro. Le due lune vicine la tengono su un'orbita schiacciata: fa due giri per ognuno della luna di ghiaccio e mare, quattro per ognuno della luna più grande.",
		"indizio": "Una luna del gigante più grande, scaldata dalle sue maree."},
	"Tritone": {
		"riga": "La luna più grande del gigante dei venti, l'unica luna grande che gira al contrario rispetto al suo pianeta.",
		"contorno": "Un moonwalk attorno al gigante.",
		"testo": "Forse era un corpo della ciambella di ghiaccio, catturato dal gigante. In superficie ci sono circa -235 gradi, eppure ha geyser attivi. La sua orbita si stringe piano: un giorno il gigante lo farà a pezzi.",
		"indizio": "Un corpo di ghiaccio finito attorno al gigante dei venti."},
	"Anelli di Urano": {
		"riga": "Tredici anelli deboli attorno al gigante che rotola: quelli interni sono stretti e scuri.",
		"testo": "I due più esterni sono colorati: uno rossastro, come la polvere di altri anelli, e uno blu, come un solo altro anello conosciuto, quello fatto dai getti della luna dei getti.",
		"indizio": "Polvere e sassi scuri attorno al gigante che rotola."},
	"Anelli di Nettuno": {
		"riga": "Anelli deboli di polvere attorno al gigante dei venti: nel più esterno la polvere si addensa in archi.",
		"testo": "Gli anelli sono ritenuti giovani e di vita breve. Gli archi cambiano: due si sono spenti quasi del tutto, mentre gli altri due restano stabili.",
		"indizio": "Polvere che gira attorno al gigante dei venti."},
	"Anelli di Giove": {
		"riga": "Anelli sottili di granelli piccoli e scuri attorno al gigante più grande, così deboli che si vedono appena.",
		"testo": "Sono fatti della polvere che sollevano i sassi spaziali colpendo le piccole lune interne del gigante. Hanno tre parti: un alone vicino al pianeta, l'anello principale e, più fuori, due anelli sottilissimi come veli.",
		"indizio": "Polvere che gira attorno al gigante più grande."},
	# Le quattro voci Isotopi della run del Sole (sessione 9b-9): da R-COS-1179 a R-COS-1182 di docs/cosmo/01-design-testi.md.
	"Uranio-238": {
		"riga": "Quasi tutto l'uranio naturale: si dimezza in 4,47 miliardi di anni, e lungo la sua catena lascia otto nuclei di elio.",
		"testo": "Con il torio-232, l'uranio-235 e il potassio-40 scalda l'interno della Terra. La Terra perde circa 47 terawatt di calore: secondo le misure dei neutrini che escono dal sottosuolo, circa 38 vengono da questi decadimenti, con un margine largo.",
		"indizio": "È nella Terra fin dalla sua nascita, e decade piano."},
	"Torio-232": {
		"riga": "Tutto il torio naturale è torio-232: di quello che c'era alla nascita del Sistema Solare ne resta ancora circa l'80%.",
		"testo": "Lungo la catena passa per radio, attinio, di nuovo torio, poi radon e polonio, prima di fermarsi nel piombo-208. Con l'uranio e il potassio-40 scalda ancora oggi l'interno della Terra.",
		"indizio": "È nella Terra dalla sua nascita, e in miliardi di anni ne è decaduto poco."},
	"Potassio-40": {
		"riga": "Il potassio radioattivo: poco più di un atomo di potassio su diecimila, e scalda anche lui l'interno della Terra.",
		"testo": "Una volta su dieci decade in argon-40, un gas. Quasi tutto l'argon dell'aria, circa l'1% dell'atmosfera, è argon-40: è uscito dalla Terra solida un poco alla volta, in tutta la sua storia.",
		"indizio": "È nella Terra dalla sua nascita, nascosto nel potassio comune."},
	"Cloro-36": {
		"riga": "Un cloro radioattivo estinto: c'era nel Sistema Solare dei primi milioni di anni, e oggi ne resta solo l'impronta.",
		"testo": "L'impronta è un eccesso di zolfo-36, che cresce con il cloro, in minerali nati dall'alterazione dei primi solidi. Da dove venisse ha due spiegazioni, nessuna accertata: una stella vicina che esplose, o il giovane Sole che irraggiava il disco.",
		"indizio": "Se ne trova solo l'impronta, nei meteoriti più antichi."},
	# L'album Ragnatela cosmica del capitolo 7, con la Galassia nata dalla fusione del finale (da R-COS-1248 a
	# R-COS-1261, scritti il 2026-11-27, nel prototipo dalla 2.17.0): presi dalla tabella dei documenti con uno script.
	"Fondo cosmico": {
		"riga": "La luce partita 380.000 anni dopo il Big Bang: oggi riempie il cielo, a meno di tre gradi sopra lo zero assoluto.",
		"contorno": "Fiat lux.",
		"testo": "Da un punto all'altro del cielo la sua temperatura cambia di circa una parte su centomila. Quelle piccole differenze sono i semi della ragnatela: forse le ha stirate l'inflazione, ma non è ancora provato.",
		"indizio": "È la luce rimasta dal giovane universo, e arriva da ogni direzione."},
	"Filamento": {
		"riga": "Un ponte di materia, soprattutto oscura, che unisce due nodi della ragnatela: lungo di lui scorrono gas e galassie.",
		"testo": "La ragnatela era già scritta, in piccolo, nelle differenze di densità del giovane universo: la gravità l'ha solo resa più netta. Oggi la materia scivola dai vuoti ai filamenti, e lungo i filamenti verso i nodi.",
		"indizio": "Si tende tra due nodi vicini della ragnatela."},
	"Vuoto": {
		"riga": "Una regione enorme quasi senza galassie, tra i filamenti della ragnatela: si allarga mentre la materia ne esce.",
		"contorno": "Il Nulla avanza.",
		"testo": "I vuoti fanno il contrario dei nodi: invece di collassare si espandono, e la loro densità scende di continuo, perché la materia scivola verso le pareti e i filamenti. I vuoti piccoli si fondono in vuoti più grandi.",
		"indizio": "Si apre tra i filamenti, dove la materia se ne va."},
	"Gruppo Locale": {
		"riga": "Il piccolo gruppo di galassie a cui appartiene la Galassia: due grandi, la nostra e la galassia vicina, e tante piccole.",
		"contorno": "Ohana vuol dire famiglia: nessuno viene abbandonato.",
		"testo": "Entro circa 3,6 milioni di anni luce la sua gravità vince l'espansione, e le sue galassie note sono più di cento. Tutto il gruppo corre a 631 chilometri al secondo: il moto si vede nella luce più antica.",
		"indizio": "È il gruppo di casa: la Galassia ci sta dentro."},
	"Galassia a disco": {
		"riga": "Una galassia piatta che gira, con le stelle in un disco: fuori dagli ammassi, sono circa quattro galassie su cinque.",
		"testo": "Nei cuori degli ammassi più ricchi quasi non se ne trovano. Nelle simulazioni circa metà del gas le arriva senza scaldarsi, spesso lungo i filamenti: è così che continua a fare stelle.",
		"indizio": "Vive nei luoghi tranquilli della ragnatela, lontano dagli ammassi."},
	"Galassia ellittica": {
		"riga": "Una galassia ovale, di stelle vecchie e poco gas: molte medie e piccole nascono da due galassie a disco che si fondono.",
		"testo": "Nelle simulazioni due dischi di massa uguale danno una galassia che gira piano, due dischi diversi una che gira veloce. Le galassie tonde più grandi di tutte, invece, sono nate probabilmente in un altro modo.",
		"indizio": "Nasce dove due galassie a disco si incontrano piano, nei gruppi."},
	"Ammasso di galassie": {
		"riga": "Un nodo pesantissimo della ragnatela, pieno di galassie: il più grande oggetto che la gravità abbia fatto in tempo a chiudere.",
		"testo": "Quasi tutta la sua massa è materia oscura. Tra le galassie c'è gas così caldo da brillare in raggi X, con circa dieci volte la massa delle stelle, e tiene gli elementi pesanti usciti dalle galassie.",
		"indizio": "Cresce dove la materia arriva da molti filamenti, e i gruppi si uniscono."},
	"Galassia a disco spogliata del gas": {
		"riga": "Una galassia a disco caduta in un ammasso: il gas caldo dell'ammasso le strappa il suo, e lei smette di fare stelle.",
		"testo": "Corre a circa mille chilometri al secondo, e il gas dell'ammasso le soffia via il suo, che le resta dietro come la coda di una cometa. Senza gas nuovo, in qualche miliardo di anni smette di accendere stelle.",
		"indizio": "Si spegne dove il gas tra le galassie è caldo e denso."},
	"Gas diffuso tra le galassie": {
		"riga": "Gas rado e caldo tra le galassie: lì sta più di tre quarti della materia ordinaria dell'universo, quasi invisibile.",
		"contorno": "Dov'è Wally? Qui, tra le galassie.",
		"testo": "Sta soprattutto nei filamenti, tra centomila e dieci milioni di gradi, e si scalda negli urti del gas che ci cade dentro. Era la materia ordinaria che mancava all'appello: la sua quantità è proprio quella prevista dalla luce più antica e dai primi tre minuti.",
		"indizio": "Riempie i filamenti, dove il gas cade e si scalda."},
	"Grande Attrattore": {
		"riga": "La regione verso cui convergono i moti delle galassie del nostro bacino, noi compresi: lì si addensano grandi ammassi.",
		"contorno": "Tutte le strade portano a Roma.",
		"testo": "Le galassie non ci cadono davvero dentro: l'espansione dell'universo le porta lontano lo stesso, e la caduta è solo una piccola deviazione. Con l'espansione che accelera, anche questo legame si scioglierà.",
		"indizio": "Sta dove convergono i filamenti del nostro bacino."},
	"Laniakea": {
		"riga": "Il bacino di galassie a cui apparteniamo: dentro i suoi confini, tolta l'espansione, tutti i moti puntano verso l'interno.",
		"testo": "Ha la massa di cento milioni di miliardi di Soli, in circa centomila grandi galassie, ed è largo circa 500 milioni di anni luce. La Galassia sta vicino al suo bordo, accanto al bacino vicino.",
		"indizio": "Lo disegnano i moti di tutte le galassie attorno a noi."},
	"Ammasso in collisione": {
		"riga": "Due ammassi di galassie che si sono attraversati: le galassie sono andate avanti, il loro gas caldo è rimasto indietro.",
		"testo": "La massa, misurata da come piega la luce, segue le galassie e non il gas, che pure è la parte più grande della materia ordinaria. Quindi quasi tutta la massa è materia che non si vede: è una prova diretta della materia oscura.",
		"indizio": "Nasce quando due nodi che brillano si scontrano."},
	"Galassia nata dalla fusione": {
		"riga": "La galassia che nascerà se la Galassia e la galassia vicina si fonderanno: una sola grande galassia per tutto il gruppo.",
		"contorno": "E vissero per sempre felici e contenti.",
		"testo": "Non è sicuro che succeda presto: nei prossimi dieci miliardi di anni la probabilità è circa metà, e quasi mai prima di sei. Ma con il tempo tutto il gruppo diventerà un solo sistema di stelle, l'unica galassia rimasta in vista.",
		"indizio": "Nascerà nel futuro, dall'incontro delle due grandi galassie del nostro gruppo."},
	"Scontro tra ammassi": {
		"riga": "Un ammasso arrivato da lontano che attraversa un nodo che brilla: lo scontro scuote e scalda il gas di tutti e due.",
		"contorno": "Scontro di titani.",
		"testo": "L'energia portata dallo scontro si disperde nel gas, con urti e turbolenza, in circa un miliardo di anni. L'ammasso ci mette tre o quattro miliardi di anni dopo il primo passaggio a tornare simmetrico e tranquillo.",
		"indizio": "Succede quando due ammassi cadono l'uno sull'altro."},
	# Le voci del finale degli album Isotopi e Destini stellari (sessione 9b-15): da R-COS-1267 a R-COS-1279 di
	# docs/cosmo/01-design-testi-capitolo-7-e-finale.md.
	"Samario-147": {
		"riga": "Un isotopo del samario che diventa neodimio emettendo un nucleo di elio: si dimezza in oltre cento miliardi di anni.",
		"testo": "Il neodimio che lascia si accumula nelle rocce e nei meteoriti, e dal suo rapporto con l'altro neodimio si legge quanto sono antichi. Nasce per circa tre quarti dalla cattura rapida, il resto da quella lenta.",
		"indizio": "Un samario che si consuma così piano da fare da orologio alle rocce."},
	"Indio-115": {
		"riga": "Quasi tutto l'indio naturale è questo isotopo, ed è radioattivo: diventa stagno in circa quattrocentomila miliardi di anni.",
		"testo": "Una volta su un milione lo stagno nasce un po' eccitato, e l'elettrone lanciato porta via appena 147 elettronvolt: è il decadimento beta più debole che si conosca. Nasce per circa un terzo dalla cattura lenta, il resto da quella rapida.",
		"indizio": "È quasi tutto l'indio: radioattivo, ma così lento da sembrare stabile."},
	"Neodimio-144": {
		"riga": "Un isotopo del neodimio che diventa cerio emettendo un nucleo di elio, in circa due milioni di miliardi di anni.",
		"testo": "Tra i nuclei naturali che emettono un nucleo di elio è quello che lo lancia più piano, con circa 1,9 milioni di elettronvolt. Nasce per poco più di metà dalla cattura lenta, il resto da quella rapida.",
		"indizio": "Un neodimio che lascia andare un nucleo di elio, pianissimo."},
	"Vanadio-50": {
		"riga": "Un isotopo raro del vanadio, uno su quattrocento: diventa titanio in oltre duecento milioni di miliardi di anni.",
		"contorno": "Come la vita, il decadimento trova sempre un modo.",
		"testo": "Il suo è un decadimento beta \"quattro volte proibito\": le regole del nucleo lo frenano moltissimo, e solo tre nuclei lo fanno in modo che si possa studiare. L'altra strada possibile, verso il cromo, non si è mai vista.",
		"indizio": "Un vanadio raro, che decade per una strada quasi chiusa."},
	"Tungsteno-180": {
		"riga": "L'isotopo più raro del tungsteno, poco più di uno su mille: diventa afnio emettendo un nucleo di elio.",
		"testo": "Si dimezza in quasi due miliardi di miliardi di anni. Si pensa che nasca nelle supernove, dove la luce strappa particelle a nuclei più pesanti, ma da dove vengano questi nuclei rari è ancora in parte un mistero.",
		"indizio": "Un tungsteno rarissimo, nato forse dalla luce che spezza i nuclei."},
	"Bismuto-209": {
		"riga": "Tutto il bismuto naturale: a lungo sembrato stabile, diventa tallio emettendo un nucleo di elio.",
		"contorno": "I diamanti sono per sempre. Il bismuto, quasi.",
		"testo": "Si dimezza in circa venti miliardi di miliardi di anni, più di un miliardo di volte l'età dell'universo. Così il nucleo stabile più pesante è il piombo. Nasce per quattro quinti dalla cattura rapida, il resto da quella lenta.",
		"indizio": "Tutto il bismuto, che sembra eterno e non lo è."},
	"Tellurio-130": {
		"riga": "Un terzo del tellurio naturale: diventa xeno emettendo due elettroni insieme, in circa ottocento miliardi di miliardi di anni.",
		"testo": "Due neutroni diventano protoni nello stesso istante: un solo passo non si può fare, perché il nucleo a metà strada pesa di più. È uno dei decadimenti più lenti mai misurati. Nasce quasi tutto dalla cattura rapida.",
		"indizio": "Un tellurio che decade lanciando due elettroni alla volta."},
	"Xeno-136": {
		"riga": "Un isotopo pesante dello xeno che diventa bario emettendo due elettroni insieme, in oltre duemila miliardi di miliardi di anni.",
		"testo": "Con i due elettroni escono due neutrini. Se un giorno lo si vedesse decadere senza neutrini, vorrebbe dire che il neutrino è la propria antiparticella: finora non è mai successo. Nasce quasi tutto dalla cattura rapida.",
		"indizio": "Uno xeno pesante, figlio della cattura rapida dei neutroni."},
	"Xeno-124": {
		"riga": "L'isotopo più raro dello xeno, meno di uno su mille: cattura due elettroni insieme e diventa tellurio.",
		"testo": "Si dimezza in circa diecimila miliardi di miliardi di anni: è il tempo più lungo mai visto passare contando i decadimenti, atomo per atomo. Si pensa che nasca nelle supernove, dalla luce che spezza nuclei già fatti, ma non è sicuro.",
		"indizio": "Uno xeno rarissimo, che invece di lanciare elettroni li cattura."},
	"Tellurio-128": {
		"riga": "Il nucleo più lento mai misurato: diventa xeno emettendo due elettroni, in qualche milione di miliardi di miliardi di anni.",
		"contorno": "Non è morto ciò che in eterno può attendere.",
		"testo": "Il suo tempo non si misura contando i decadimenti: si legge nello xeno che ha lasciato dentro minerali di tellurio antichi. Le stime vanno da due a quasi otto milioni di miliardi di miliardi di anni. Nasce quasi tutto dalla cattura rapida.",
		"indizio": "Il tellurio più lento: il suo tempo si legge solo nelle rocce antiche."},
	"Idrogeno-1": {
		"riga": "Il nucleo più semplice, un protone solo: forse anche lui decade, ma nessuno l'ha mai visto succedere.",
		"testo": "Se decade, ci mette più di 10³⁴ anni: oltre, le misure non arrivano ancora. Alcune teorie che uniscono le forze lo prevedono, per esempio in un positrone e un pione neutro; non si sa ancora se hanno ragione.",
		"indizio": "Il nucleo più semplice di tutti: un protone, che forse non dura per sempre."},
	"Nana bianca di elio": {
		"riga": "Quel che resta di una nana rossa che ha bruciato tutto il suo idrogeno: una brace fatta di elio.",
		"testo": "Le nane rosse più piccole non diventano mai giganti rosse: si scaldano, poi si spengono così, dopo migliaia di miliardi di anni. Quelle che si vedono oggi sono nate quasi tutte in coppia: una compagna ha strappato alla stella i suoi strati.",
		"indizio": "Arriverà quando le stelle più piccole avranno finito l'idrogeno."},
	"Buco nero che evapora": {
		"riga": "Un buco nero che perde massa irradiando, sempre più in fretta quanto più si rimpicciolisce: alla fine sparisce.",
		"testo": "Il tempo per evaporare cresce con il cubo della massa: i buchi neri delle stelle finiscono per primi, quelli giganti dei centri delle galassie verso 10⁹⁸ anni. Oggi il fondo cosmico è più caldo di loro: per ora ricevono più di quanto perdono.",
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
