class_name DatiDellaTavola
extends RefCounted
## I dati della Tavola fino al capitolo 1, copiati dai documenti e dal simulatore. Solo dati: i conti
## li fa tavola.gd.
##
## - I soprannomi: docs/cosmo/01-design-album-elementi.md, R-COS-160 e R-COS-667. Nel Cosmo un
##   elemento si chiama con il numero di protoni piu il soprannome (R-COS-158).
## - Le soglie: Modello().soglie_della_tavola() di tools/cosmo_multirun.py, lette il 2026-11-22.
##   La soglia di un elemento e 2,5 volte quanto ne da la prima run della classe che lo produce,
##   senza albero, con il reset all'avviso (R-COS-536). Se il simulatore cambia, cambiano anche qui.
## - Le righe di effetto nel Cosmo: le tabelle di "Effetti nel Cosmo" dello stesso documento.

## Il "capitolo" degli elementi che il Cosmo non da: li fa la Tecnica (R-COS-134). Nessun capitolo arriva cosi in
## alto, e la loro casella resta chiusa.
const CAPITOLO_DELLA_TECNICA := 99

## La fila fino al plutonio, per numero di protoni (R-GEN-069). "capitolo" e il capitolo in cui
## l'elemento si puo ottenere: 0 e il prologo. Una casella di un capitolo non ancora aperto e
## chiusa (R-GEN-158). Dal prototipo 2.3.3 la fila arriva al plutonio, il 94, l'ultimo elemento del capitolo 3,
## con le caselle dei capitoli dopo chiuse al loro posto (R-COS-764, R-COS-960): dal polonio all'attinio e il
## protoattinio vengono dalla run del Sole (R-COS-148), il nettunio dalla Tecnica (R-COS-134), che non e un
## capitolo del Cosmo: "capitolo" 99 lo tiene chiuso. Dopo il plutonio la Tavola ha una riga sola, chiusa.
const FILA := [
	{"protoni": 1, "elemento": "idrogeno", "capitolo": 0, "soprannome": "il primo combustibile"},
	{"protoni": 2, "elemento": "elio", "capitolo": 0, "soprannome": "la prima cenere"},
	{"protoni": 3, "elemento": "litio", "capitolo": 0, "soprannome": "il fragile"},
	{"protoni": 4, "elemento": "berillio", "capitolo": 1, "soprannome": "il figlio del raggio"},
	{"protoni": 5, "elemento": "boro", "capitolo": 1, "soprannome": "la scheggia"},
	{"protoni": 6, "elemento": "carbonio", "capitolo": 1, "soprannome": "il catalizzatore"},
	{"protoni": 7, "elemento": "azoto", "capitolo": 1, "soprannome": "il figlio del ciclo"},
	{"protoni": 8, "elemento": "ossigeno", "capitolo": 1, "soprannome": "quello che torna"},
	{"protoni": 9, "elemento": "fluoro", "capitolo": 2, "soprannome": "il dono dell'intermedia"},
	{"protoni": 10, "elemento": "neon", "capitolo": 1, "soprannome": "il quarto combustibile"},
	{"protoni": 11, "elemento": "sodio", "capitolo": 1, "soprannome": "quello della brace riaccesa"},
	{"protoni": 12, "elemento": "magnesio", "capitolo": 1, "soprannome": "un mattone dei pianeti"},
	{"protoni": 13, "elemento": "alluminio", "capitolo": 1, "soprannome": "il primo granello"},
	{"protoni": 14, "elemento": "silicio", "capitolo": 1, "soprannome": "l'ultimo combustibile"},
	{"protoni": 15, "elemento": "fosforo", "capitolo": 1, "soprannome": "il figlio dei gusci"},
	{"protoni": 16, "elemento": "zolfo", "capitolo": 1, "soprannome": "quello che spinge"},
	{"protoni": 17, "elemento": "cloro", "capitolo": 1, "soprannome": "quello che conta altrove"},
	{"protoni": 18, "elemento": "argon", "capitolo": 1, "soprannome": "quello che nasce due volte"},
	{"protoni": 19, "elemento": "potassio", "capitolo": 1, "soprannome": "l'orologio lento"},
	{"protoni": 20, "elemento": "calcio", "capitolo": 1, "soprannome": "l'erede"},
	{"protoni": 21, "elemento": "scandio", "capitolo": 1, "soprannome": "il ponte"},
	{"protoni": 22, "elemento": "titanio", "capitolo": 1, "soprannome": "l'orologio breve"},
	{"protoni": 23, "elemento": "vanadio", "capitolo": 1, "soprannome": "quello di passaggio"},
	{"protoni": 24, "elemento": "cromo", "capitolo": 1, "soprannome": "la culla"},
	{"protoni": 25, "elemento": "manganese", "capitolo": 1, "soprannome": "il segno della brace"},
	{"protoni": 26, "elemento": "ferro", "capitolo": 1, "soprannome": "l'ultima cenere"},
	{"protoni": 27, "elemento": "cobalto", "capitolo": 1, "soprannome": "quello di mezzo"},
	{"protoni": 28, "elemento": "nichel", "capitolo": 1, "soprannome": "la luce della supernova"},
	{"protoni": 29, "elemento": "rame", "capitolo": 2, "soprannome": "il primo anello"},
	{"protoni": 30, "elemento": "zinco", "capitolo": 1, "soprannome": "quello delle due strade"},
	# Oltre lo zinco, fino al bismuto, l'ultimo elemento del capitolo 2 (prompt 75, sessione 2): i soprannomi
	# di R-COS-160, R-COS-667 e R-COS-672, il capitolo della prima via delle tabelle delle vie (R-COS-124,
	# R-COS-126, R-COS-131). Le caselle dei capitoli non ancora aperti stanno al loro posto, chiuse (R-COS-764).
	{"protoni": 31, "elemento": "gallio", "capitolo": 2, "soprannome": "l'anello di mezzo"},
	{"protoni": 32, "elemento": "germanio", "capitolo": 2, "soprannome": "il quarto anello"},
	{"protoni": 33, "elemento": "arsenico", "capitolo": 2, "soprannome": "il solitario"},
	{"protoni": 34, "elemento": "selenio", "capitolo": 3, "soprannome": "il primo dei due noccioli"},
	{"protoni": 35, "elemento": "bromo", "capitolo": 3, "soprannome": "la bilancia"},
	{"protoni": 36, "elemento": "cripto", "capitolo": 3, "soprannome": "lo scambio"},
	{"protoni": 37, "elemento": "rubidio", "capitolo": 2, "soprannome": "il ritorno al picco"},
	{"protoni": 38, "elemento": "stronzio", "capitolo": 2, "soprannome": "il primo picco"},
	{"protoni": 39, "elemento": "ittrio", "capitolo": 2, "soprannome": "la strettoia"},
	{"protoni": 40, "elemento": "zirconio", "capitolo": 2, "soprannome": "la porta"},
	{"protoni": 41, "elemento": "niobio", "capitolo": 2, "soprannome": "quello che nasce dopo"},
	{"protoni": 42, "elemento": "molibdeno", "capitolo": 2, "soprannome": "il precursore"},
	{"protoni": 43, "elemento": "tecnezio", "capitolo": 2, "soprannome": "quello che non dura"},
	{"protoni": 44, "elemento": "rutenio", "capitolo": 2, "soprannome": "il protetto"},
	{"protoni": 45, "elemento": "rodio", "capitolo": 3, "soprannome": "l'approdo"},
	{"protoni": 46, "elemento": "palladio", "capitolo": 2, "soprannome": "la clessidra"},
	{"protoni": 47, "elemento": "argento", "capitolo": 3, "soprannome": "il fondo della clessidra"},
	{"protoni": 48, "elemento": "cadmio", "capitolo": 2, "soprannome": "il passo rapido"},
	{"protoni": 49, "elemento": "indio", "capitolo": 3, "soprannome": "il sussurro"},
	{"protoni": 50, "elemento": "stagno", "capitolo": 2, "soprannome": "il giro lungo"},
	{"protoni": 51, "elemento": "antimonio", "capitolo": 3, "soprannome": "lo scalo"},
	{"protoni": 52, "elemento": "tellurio", "capitolo": 3, "soprannome": "il più paziente"},
	{"protoni": 53, "elemento": "iodio", "capitolo": 3, "soprannome": "il cuore del picco rapido"},
	{"protoni": 54, "elemento": "xeno", "capitolo": 3, "soprannome": "quello dei due elettroni"},
	{"protoni": 55, "elemento": "cesio", "capitolo": 3, "soprannome": "l'anticamera del picco"},
	{"protoni": 56, "elemento": "bario", "capitolo": 2, "soprannome": "il secondo picco"},
	{"protoni": 57, "elemento": "lantanio", "capitolo": 2, "soprannome": "il primo oltre il picco"},
	{"protoni": 58, "elemento": "cerio", "capitolo": 2, "soprannome": "la via maestra"},
	{"protoni": 59, "elemento": "praseodimio", "capitolo": 2, "soprannome": "la tappa obbligata"},
	{"protoni": 60, "elemento": "neodimio", "capitolo": 2, "soprannome": "la deviazione"},
	{"protoni": 61, "elemento": "promezio", "capitolo": 6, "soprannome": "il figlio della fissione"},
	{"protoni": 62, "elemento": "samario", "capitolo": 3, "soprannome": "l'orologio delle rocce"},
	{"protoni": 63, "elemento": "europio", "capitolo": 3, "soprannome": "il metro"},
	{"protoni": 64, "elemento": "gadolinio", "capitolo": 3, "soprannome": "il dormiente"},
	{"protoni": 65, "elemento": "terbio", "capitolo": 3, "soprannome": "la briciola"},
	{"protoni": 66, "elemento": "disprosio", "capitolo": 3, "soprannome": "il grosso"},
	{"protoni": 67, "elemento": "olmio", "capitolo": 3, "soprannome": "l'eco"},
	{"protoni": 68, "elemento": "erbio", "capitolo": 3, "soprannome": "quello dei tre processi"},
	{"protoni": 69, "elemento": "tulio", "capitolo": 3, "soprannome": "il ritardatario"},
	{"protoni": 70, "elemento": "itterbio", "capitolo": 2, "soprannome": "il quasi certo"},
	{"protoni": 71, "elemento": "lutezio", "capitolo": 3, "soprannome": "la meta"},
	{"protoni": 72, "elemento": "afnio", "capitolo": 2, "soprannome": "quello dai due stati"},
	{"protoni": 73, "elemento": "tantalio", "capitolo": 2, "soprannome": "il passo lento"},
	{"protoni": 74, "elemento": "tungsteno", "capitolo": 2, "soprannome": "il bivio"},
	{"protoni": 75, "elemento": "renio", "capitolo": 3, "soprannome": "l'uscita del bivio"},
	{"protoni": 76, "elemento": "osmio", "capitolo": 3, "soprannome": "lo specchio"},
	{"protoni": 77, "elemento": "iridio", "capitolo": 3, "soprannome": "il quasi tutto rapido"},
	{"protoni": 78, "elemento": "platino", "capitolo": 3, "soprannome": "la vetta"},
	{"protoni": 79, "elemento": "oro", "capitolo": 3, "soprannome": "l'enigma"},
	{"protoni": 80, "elemento": "mercurio", "capitolo": 2, "soprannome": "il frettoloso"},
	{"protoni": 81, "elemento": "tallio", "capitolo": 2, "soprannome": "quello dei lampi"},
	{"protoni": 82, "elemento": "piombo", "capitolo": 2, "soprannome": "il capolinea"},
	{"protoni": 83, "elemento": "bismuto", "capitolo": 2, "soprannome": "la ruota"},
	{"protoni": 84, "elemento": "polonio", "capitolo": 6, "soprannome": "quello che chiude il giro"},
	{"protoni": 85, "elemento": "astato", "capitolo": 6, "soprannome": "l'attimo"},
	{"protoni": 86, "elemento": "radon", "capitolo": 6, "soprannome": "quello delle tre catene"},
	{"protoni": 87, "elemento": "francio", "capitolo": 6, "soprannome": "il ramo laterale"},
	{"protoni": 88, "elemento": "radio", "capitolo": 6, "soprannome": "la sosta dei secoli"},
	{"protoni": 89, "elemento": "attinio", "capitolo": 6, "soprannome": "il crocevia"},
	{"protoni": 90, "elemento": "torio", "capitolo": 3, "soprannome": "il sopravvissuto"},
	{"protoni": 91, "elemento": "protoattinio", "capitolo": 6, "soprannome": "la sosta dei millenni"},
	{"protoni": 92, "elemento": "uranio", "capitolo": 3, "soprannome": "quello che si spezza"},
	{"protoni": 93, "elemento": "nettunio", "capitolo": CAPITOLO_DELLA_TECNICA, "soprannome": ""},
	{"protoni": 94, "elemento": "plutonio", "capitolo": 3, "soprannome": "il più pesante del Cosmo"},
]

## Gli elementi che la Tavola ha gia alla fine del prologo (R-GEN-068).
const DEL_PROLOGO := ["idrogeno", "elio", "litio"]

## La soglia di partenza di ogni elemento: il totale che apre lo strato 2, cioe il livello 1
## (R-GEN-067). Il litio non ha soglia: nel Cosmo nessuna run lo produce. L'azoto ha la soglia della
## stella di massa intermedia, la prima classe che lo produce; nel capitolo 1 arriva con il nodo Rotazione.
const SOGLIE := {
	"idrogeno": 70799.47202258254, "elio": 81800.2092745053, "carbonio": 25731.52331292629,
	"azoto": 53.75, "ossigeno": 114288.04010845635, "neon": 23652.98847199227,
	"sodio": 44.23108844262554, "magnesio": 27520.645151106637, "alluminio": 125.83389867099889,
	"silicio": 73988.14039332977, "fosforo": 12.678001820987859, "zolfo": 46982.4691497644,
	"cloro": 3.0275825244150107, "argon": 8730.600566412912, "potassio": 10.549999999999999,
	"calcio": 4106.341791829802, "scandio": 0.04925, "titanio": 39.575, "vanadio": 4.5825000000000005,
	"cromo": 447.0, "manganese": 66.275, "ferro": 25000.0, "cobalto": 51.825, "nichel": 774.5,
	"zinco": 48.50000000000001,
	# Gli elementi della stella di massa intermedia (prompt 75, sessione 2): la sua prima run senza albero,
	# chiusa a 1,075 volte il carbonio dell'avviso. Lette il 2026-11-23 e riscritte con la ritaratura il 2026-11-28
	# (sessione 9b-12, A-COS-197), con il niobio e gli altri elementi delle porte: la prova le confronta tutte.
	"fluoro": 3.7624999999999997, "stronzio": 0.9489775461595875, "ittrio": 0.2611204186802833, "zirconio": 0.6609887991482611, "tecnezio": 0.0016324776747647447, "bario": 0.8236252139533187, "piombo": 1.389593907303034,
	# Gli elementi del filo del neon (prompt 75, sessione 3): la prima run di stella massiccia senza albero con il
	# filo di base, senza Rotazione; e quelli delle porte dei picchi: 2,5 volte la prima run di intermedia senza
	# albero con tutte le porte aperte (R-COS-678), o la kilonova che li da per prima, che il simulatore guarda
	# prima (R-COS-586). Modello().soglie_della_tavola(), letto il 2026-11-23; quelli delle porte riscritti il 2026-11-28.
	"rame": 18.924999999999997, "gallio": 2.45, "germanio": 7.275, "arsenico": 0.495, "rubidio": 0.2205,
	"niobio": 0.05360714738988698, "molibdeno": 0.12862060994081814, "rutenio": 18.81119771728395,
	"palladio": 13.850710648000168, "cadmio": 13.528601098046678, "stagno": 0.23739728217423284,
	"lantanio": 0.07512240697465573, "cerio": 0.22889006498054906, "praseodimio": 1.9906370187125826,
	"neodimio": 0.12416469821506072, "itterbio": 4.477322744353543, "afnio": 0.03418453079744526,
	"tantalio": 0.33306127465191104, "tungsteno": 0.031842479472126, "mercurio": 7.2796758289489265,
	"tallio": 0.0440362467844873, "bismuto": 3.9941584194233046,
	# Gli elementi della kilonova (capitolo 3, banco.gd): la soglia e 2,5 volte quanto ne da la kilonova che apre
	# il loro gruppo (Modello().soglie_della_tavola(), lette il 2026-11-25), oro e platino compresi, che sono comuni
	# (R-COS-129, A-COS-110).
	"selenio": 575.9318753168443, "bromo": 111.44990428390834, "cripto": 503.135117027355,
	"rodio": 5.88172038215077, "argento": 7.408519648930323, "indio": 2.1001542656967698,
	"antimonio": 4.332462459084288, "tellurio": 72.29899426031936, "iodio": 20.32039914437764,
	"xeno": 87.63514455796285, "cesio": 6.244004049754852, "samario": 3.899763932829347,
	"europio": 2.0937980215880074, "gadolinio": 6.925639609868025, "terbio": 1.3743904962218714,
	"disprosio": 8.160443571317362, "olmio": 2.045479605705207, "erbio": 5.148595647956152,
	"tulio": 0.8339699590877494, "lutezio": 0.7424366708951915, "renio": 1.2763808520184459,
	"osmio": 16.120029087244912, "iridio": 17.747287544001495, "platino": 31.934947213847963,
	"oro": 5.001370426844929, "torio": 1.4159592715031144,
	"uranio": 0.7838345967249384, "plutonio": 0.004252934811907569,
	# Gli elementi del decadimento (capitolo 6, pagina_fissa.gd): la soglia viene dalla run del Sole tipo, con plutonio,
	# uranio, torio e potassio alla loro soglia e ogni riga della run del Sole allo strato 2 (R-COS-966): 2,5 volte quanto
	# ricevono alla chiusura per radio, protoattinio e promezio, il moltiplicatore tarato per attinio, francio, radon,
	# polonio e astato. Modello().soglie_della_tavola(), lette il 2026-11-28 (sessione 9b-9).
	"polonio": 0.0068139663832668, "astato": 8.946261971976748e-08, "radon": 0.06719327961276976, "francio": 8.865060271765545e-05, "radio": 0.2957450687181765, "attinio": 0.0642395671867072, "protoattinio": 0.01254679046615374, "promezio": 8.54750567419444e-08,
}

## Le righe di effetto nel Cosmo (R-COS-167): chi aiuta l'elemento e da quando. "capitolo" e il
## capitolo in cui la riga si accende; "alla_tappa" vero se si accende alla prima tappa (R-GEN-071).
## Un elemento senza righe ha la riga vuota dichiarata (R-COS-201, R-GEN-076).
## Quelle del capitolo 1 agiscono sulla run: i loro effetti sono in righe_della_tavola.gd.
const RIGHE := {
	"idrogeno": [{"codice": "R-COS-168", "aiuta": "La nova: materia per il resto al posto \"compagno\"", "capitolo": 3}],
	"elio": [{"codice": "R-COS-191", "aiuta": "Giganti gassosi del disco", "capitolo": 5}],
	# La riga del litio da una scorta d'elio quando la stella si accende (R-COS-819): la calcola
	# Partita.scorta_del_litio, e la scheda la dice a parte ("scorta_d_elio").
	"litio": [{"codice": "R-COS-169", "aiuta": "Elio: una piccola scorta quando la stella si accende", "capitolo": 1, "scorta_d_elio": true}],
	"berillio": [{"codice": "R-COS-170", "aiuta": "Litio", "capitolo": 1}],
	"boro": [{"codice": "R-COS-171", "aiuta": "Berillio", "capitolo": 1}],
	"carbonio": [{"codice": "R-COS-172", "aiuta": "Azoto: quota più alta nella stella di massa intermedia", "capitolo": 2},
		{"codice": "R-COS-173", "aiuta": "Cattura lenta: i picchi arrivano prima", "capitolo": 2, "alla_tappa": true}],
	"azoto": [{"codice": "R-COS-174", "aiuta": "Sodio, alluminio, fosforo: quota più alta", "capitolo": 1},
		{"codice": "R-COS-198", "aiuta": "Fluoro: quota più alta nella stella di massa intermedia", "capitolo": 2, "alla_tappa": true}],
	"ossigeno": [{"codice": "R-COS-175", "aiuta": "Litio, berillio, boro: più frammenti per ogni Raggio cosmico", "capitolo": 1}],
	"fluoro": [{"codice": "R-COS-176", "aiuta": "Neon: un filo di neon dalla stella di massa intermedia", "capitolo": 2}],
	"neon": [{"codice": "R-COS-177", "aiuta": "Il processo s debole della stella massiccia: un filo di stronzio, rame, zinco, gallio, germanio, arsenico, rubidio", "capitolo": 2}],
	"magnesio": [{"codice": "R-COS-178", "aiuta": "Roccia dei pianeti", "capitolo": 5}],
	"alluminio": [{"codice": "R-COS-193", "aiuta": "I primi solidi del disco", "capitolo": 5}],
	"silicio": [{"codice": "R-COS-179", "aiuta": "Roccia dei pianeti", "capitolo": 5}],
	"zolfo": [{"codice": "R-COS-192", "aiuta": "Argon: quota più alta", "capitolo": 1}],
	"argon": [{"codice": "R-COS-194", "aiuta": "Calcio: quota più alta", "capitolo": 1}],
	"potassio": [{"codice": "R-COS-195", "aiuta": "Argon e calcio, durante la run del Sole", "capitolo": 6}],
	"scandio": [{"codice": "R-COS-449", "aiuta": "Titanio: quota più alta al reset della stella massiccia", "capitolo": 1}],
	"titanio": [{"codice": "R-COS-450", "aiuta": "Calcio: quota più alta al reset della stella massiccia", "capitolo": 1}],
	"vanadio": [{"codice": "R-COS-451", "aiuta": "Titanio: quota più alta al reset della stella massiccia", "capitolo": 1}],
	"cromo": [{"codice": "R-COS-452", "aiuta": "Titanio: quota più alta al reset della stella massiccia", "capitolo": 1}],
	"manganese": [{"codice": "R-COS-453", "aiuta": "Cromo: quota più alta dalla supernova di tipo Ia", "capitolo": 3}],
	"ferro": [{"codice": "R-COS-180", "aiuta": "Cattura lenta: rende di più", "capitolo": 2}],
	"cobalto": [{"codice": "R-COS-454", "aiuta": "Manganese: quota più alta al reset della stella massiccia", "capitolo": 1}],
	"nichel": [{"codice": "R-COS-181", "aiuta": "Ferro in più al reset della stella massiccia", "capitolo": 1}],
	"rame": [{"codice": "R-COS-455", "aiuta": "Zinco: quota più alta dal processo s debole", "capitolo": 2}],
	"zinco": [{"codice": "R-COS-456", "aiuta": "Gallio: quota più alta dal processo s debole", "capitolo": 2}],
	# Gli elementi del capitolo 2 oltre lo zinco (prompt 75, sessione 3), dalla tabella delle righe di
	# docs/cosmo/01-design-album-elementi.md. Il lantanio non ha righe: la sua riga resta vuota (R-COS-472).
	"gallio": [{"codice": "R-COS-457", "aiuta": "Germanio: quota più alta dal processo s debole", "capitolo": 2}],
	"germanio": [{"codice": "R-COS-458", "aiuta": "Arsenico: quota più alta dal processo s debole", "capitolo": 2}],
	"arsenico": [{"codice": "R-COS-459", "aiuta": "Selenio: trasformazione nella stella massiccia, con la riga del neon", "capitolo": 3}],
	"rubidio": [{"codice": "R-COS-460", "aiuta": "Stronzio: quota più alta dal processo s debole", "capitolo": 2}],
	"stronzio": [{"codice": "R-COS-182", "aiuta": "Ittrio: quota più alta dalla cattura lenta", "capitolo": 2}],
	"ittrio": [{"codice": "R-COS-183", "aiuta": "Zirconio: quota più alta dalla cattura lenta", "capitolo": 2}],
	"zirconio": [{"codice": "R-COS-184", "aiuta": "Bario: il secondo picco rende di più", "capitolo": 2},
		{"codice": "R-COS-199", "aiuta": "Niobio: lo apre, poi ne alza la quota", "capitolo": 2, "alla_tappa": true}],
	"niobio": [{"codice": "R-COS-461", "aiuta": "Molibdeno: quota più alta dalla cattura lenta", "capitolo": 2}],
	"molibdeno": [{"codice": "R-COS-462", "aiuta": "Tecnezio: quota più alta al reset della stella di massa intermedia", "capitolo": 2}],
	"tecnezio": [{"codice": "R-COS-200", "aiuta": "Rutenio: quota più alta dalla cattura lenta", "capitolo": 2}],
	"rutenio": [{"codice": "R-COS-463", "aiuta": "Rodio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"palladio": [{"codice": "R-COS-464", "aiuta": "Argento: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"cadmio": [{"codice": "R-COS-465", "aiuta": "Indio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"stagno": [{"codice": "R-COS-466", "aiuta": "Tellurio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"bario": [{"codice": "R-COS-185", "aiuta": "Piombo: il terzo picco rende di più", "capitolo": 2}],
	"cerio": [{"codice": "R-COS-467", "aiuta": "Praseodimio: quota più alta dalla cattura lenta", "capitolo": 2}],
	"praseodimio": [{"codice": "R-COS-468", "aiuta": "Neodimio: quota più alta dalla cattura lenta", "capitolo": 2}],
	"neodimio": [{"codice": "R-COS-469", "aiuta": "Samario: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"itterbio": [{"codice": "R-COS-470", "aiuta": "Lutezio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"afnio": [{"codice": "R-COS-471", "aiuta": "Tantalio: quota più alta dalla cattura lenta", "capitolo": 2}],
	"tantalio": [{"codice": "R-COS-473", "aiuta": "Tungsteno: quota più alta dalla cattura lenta", "capitolo": 2}],
	"tungsteno": [{"codice": "R-COS-474", "aiuta": "Renio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"mercurio": [{"codice": "R-COS-475", "aiuta": "Tallio: quota più alta dalla cattura lenta", "capitolo": 2}],
	"tallio": [{"codice": "R-COS-476", "aiuta": "Piombo: quota più alta dalla cattura lenta", "capitolo": 2}],
	"piombo": [{"codice": "R-COS-196", "aiuta": "Bismuto, l'ultimo gradino", "capitolo": 2}],
	"bismuto": [{"codice": "R-COS-197", "aiuta": "Piombo: la cattura lenta ricicla", "capitolo": 2}],
	# Gli elementi del capitolo 3 (prompt 78, sessione D), da R-COS-681 a R-COS-705; torio, uranio e plutonio hanno le
	# righe delle catene della run del Sole, del capitolo 6 (da R-COS-706 a R-COS-708).
	"selenio": [{"codice": "R-COS-681", "aiuta": "Bromo: trasformazione nella stella massiccia, con la riga del neon", "capitolo": 3}],
	"bromo": [{"codice": "R-COS-682", "aiuta": "Cripto: trasformazione nella stella massiccia, con la riga del neon", "capitolo": 3}],
	"cripto": [{"codice": "R-COS-683", "aiuta": "Rubidio: quota più alta dal processo s debole", "capitolo": 3}],
	"rodio": [{"codice": "R-COS-684", "aiuta": "Palladio: quota più alta dalla cattura lenta", "capitolo": 3}],
	"argento": [{"codice": "R-COS-685", "aiuta": "Cadmio: quota più alta dalla cattura lenta", "capitolo": 3}],
	"indio": [{"codice": "R-COS-686", "aiuta": "Stagno: quota più alta dalla cattura lenta", "capitolo": 3}],
	"antimonio": [{"codice": "R-COS-687", "aiuta": "Tellurio: quota più alta dalla cattura lenta, sul tellurio che dà la riga dello stagno", "capitolo": 3}],
	"tellurio": [{"codice": "R-COS-688", "aiuta": "Iodio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"iodio": [{"codice": "R-COS-689", "aiuta": "Xeno: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"xeno": [{"codice": "R-COS-690", "aiuta": "Cesio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"cesio": [{"codice": "R-COS-691", "aiuta": "Bario: quota più alta dalla cattura lenta", "capitolo": 3}],
	"samario": [{"codice": "R-COS-692", "aiuta": "Europio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"europio": [{"codice": "R-COS-693", "aiuta": "Gadolinio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"gadolinio": [{"codice": "R-COS-694", "aiuta": "Terbio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"terbio": [{"codice": "R-COS-695", "aiuta": "Disprosio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"disprosio": [{"codice": "R-COS-696", "aiuta": "Olmio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"olmio": [{"codice": "R-COS-697", "aiuta": "Erbio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"erbio": [{"codice": "R-COS-698", "aiuta": "Tulio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"tulio": [{"codice": "R-COS-699", "aiuta": "Itterbio: quota più alta dalla cattura lenta", "capitolo": 3}],
	"lutezio": [{"codice": "R-COS-700", "aiuta": "Afnio: quota più alta dalla cattura lenta", "capitolo": 3}],
	"renio": [{"codice": "R-COS-701", "aiuta": "Osmio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"osmio": [{"codice": "R-COS-702", "aiuta": "Iridio: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"iridio": [{"codice": "R-COS-703", "aiuta": "Platino: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"platino": [{"codice": "R-COS-704", "aiuta": "Oro: trasformazione nella stella di massa intermedia", "capitolo": 3}],
	"oro": [{"codice": "R-COS-705", "aiuta": "Mercurio: quota più alta dalla cattura lenta", "capitolo": 3}],
	"torio": [{"codice": "R-COS-708", "aiuta": "Radio, durante la run del Sole", "capitolo": 6},
		{"codice": "R-COS-993", "aiuta": "Protoattinio, durante la run del Sole", "capitolo": 6}],
	"uranio": [{"codice": "R-COS-707", "aiuta": "Torio, durante la run del Sole", "capitolo": 6},
		{"codice": "R-COS-992", "aiuta": "Promezio, durante la run del Sole", "capitolo": 6}],
	"plutonio": [{"codice": "R-COS-706", "aiuta": "Uranio, durante la run del Sole", "capitolo": 6}],
	# Le righe degli elementi del decadimento e i rami nuovi (sessione 9b-9), dalla tabella delle righe di
	# docs/cosmo/01-design-album-elementi.md: da R-COS-709 a R-COS-716 e da R-COS-992 a R-COS-995.
	"protoattinio": [{"codice": "R-COS-709", "aiuta": "Attinio, durante la run del Sole", "capitolo": 6}],
	"attinio": [{"codice": "R-COS-710", "aiuta": "Torio e francio, durante la run del Sole", "capitolo": 6}],
	"francio": [{"codice": "R-COS-711", "aiuta": "Radio, durante la run del Sole", "capitolo": 6},
		{"codice": "R-COS-994", "aiuta": "Astato, durante la run del Sole", "capitolo": 6}],
	"radio": [{"codice": "R-COS-712", "aiuta": "Radon, durante la run del Sole", "capitolo": 6}],
	"radon": [{"codice": "R-COS-713", "aiuta": "Polonio, durante la run del Sole", "capitolo": 6}],
	"astato": [{"codice": "R-COS-714", "aiuta": "Bismuto, durante la run del Sole", "capitolo": 6}],
	"polonio": [{"codice": "R-COS-715", "aiuta": "Piombo, durante la run del Sole", "capitolo": 6},
		{"codice": "R-COS-995", "aiuta": "Astato, durante la run del Sole", "capitolo": 6}],
	"promezio": [{"codice": "R-COS-716", "aiuta": "Samario, durante la run del Sole", "capitolo": 6}],
}

## I dati dello strato 2 dell'album Elementi (R-COS-324, R-COS-331): i nomi dei campi, nell'ordine
## della scheda.
const CAMPI_DELLO_STRATO_2 := ["Quanto è stretto il nucleo", "Dove nasce", "Abbondanza nel Sole", "Isotopi stabili"]
## Quali campi sono un numero (R-GEN-493), con i segni dopo i quali il numero e finito: "7,07 MeV" prima di " per ",
## "Uno ogni 12" prima di " atomi", "2" prima dei due punti. Un valore senza il segno resta una frase.
const FINE_DEL_NUMERO := {"Quanto è stretto il nucleo": [" per ", ":"], "Abbondanza nel Sole": [" di atomi", " atomi"],
	"Isotopi stabili": [":"]}

## I valori, dai fatti verificati di docs/cosmo/02-fatti-strato-2.md, letti il 2026-11-23: il nucleo
## da F-COS-791 a F-COS-818 (archivio IAEA, in MeV per protone o neutrone dell'isotopo piu abbondante,
## R-GEN-359), l'abbondanza da F-COS-820 a F-COS-847 (Asplund e altri 2009, "uno ogni N atomi di
## idrogeno", R-GEN-358), dove nasce da F-COS-848 a F-COS-875, gli isotopi stabili ancora dall'archivio
## IAEA. Un isotopo che l'archivio dice stabile ma che gli esperimenti hanno visto decadere non conta tra
## gli stabili: il germanio-76 e il bario-130, riletti il 2026-11-24 (F-COS-955, F-COS-968). Scandio, titanio e vanadio hanno "dove nasce" Ipotesi, e il testo lo dice (R-GEN-357).
## I testi usano i nomi umani: la vista li fa passare da Nomi.nel_testo.
const DATI_DELLO_STRATO_2 := {
	"idrogeno": ["0 MeV: il suo nucleo è un protone solo", "Nel Big Bang, nei primi tre minuti", "Circa 92 atomi su 100", "2: idrogeno-1 e idrogeno-2"],
	"elio": ["7,07 MeV per protone o neutrone", "Nel Big Bang, e nelle stelle dalla fusione dell'idrogeno", "Uno ogni 12 atomi di idrogeno", "2: elio-3 ed elio-4"],
	"litio": ["5,61 MeV per protone o neutrone", "Nel Big Bang, nei raggi cosmici e nelle stelle", "Uno ogni 89 miliardi di atomi di idrogeno", "2: litio-6 e litio-7"],
	"berillio": ["6,46 MeV per protone o neutrone", "Solo nella spallazione dei raggi cosmici", "Uno ogni 42 miliardi di atomi di idrogeno", "1: berillio-9"],
	"boro": ["6,93 MeV per protone o neutrone", "Nella spallazione dei raggi cosmici", "Uno ogni 2 miliardi di atomi di idrogeno", "2: boro-10 e boro-11"],
	"carbonio": ["7,68 MeV per protone o neutrone", "Per metà dalle stelle di piccola massa a fine vita, per metà dalle supernove", "Uno ogni 3700 atomi di idrogeno", "2: carbonio-12 e carbonio-13"],
	"azoto": ["7,48 MeV per protone o neutrone", "Dal ciclo CNO, soprattutto nelle stelle di massa intermedia giganti", "Uno ogni 15.000 atomi di idrogeno", "2: azoto-14 e azoto-15"],
	"ossigeno": ["7,98 MeV per protone o neutrone", "Soprattutto dalle stelle massicce che esplodono", "Uno ogni 2000 atomi di idrogeno", "3: ossigeno-16, ossigeno-17, ossigeno-18"],
	"neon": ["8,03 MeV per protone o neutrone", "Dalla fusione del carbonio, nelle stelle massicce", "Uno ogni 12.000 atomi di idrogeno", "3: neon-20, neon-21, neon-22"],
	"sodio": ["8,11 MeV per protone o neutrone", "Dalla fusione del carbonio, nelle stelle massicce", "Uno ogni 580.000 atomi di idrogeno", "1: sodio-23"],
	"magnesio": ["8,26 MeV per protone o neutrone", "Dalla fusione del carbonio e del neon, nelle stelle massicce", "Uno ogni 25.000 atomi di idrogeno", "3: magnesio-24, magnesio-25, magnesio-26"],
	"alluminio": ["8,33 MeV per protone o neutrone", "Dalla fusione del carbonio, nelle stelle massicce", "Uno ogni 350.000 atomi di idrogeno", "1: alluminio-27"],
	"silicio": ["8,45 MeV per protone o neutrone", "Dalla fusione dell'ossigeno, nelle stelle massicce", "Uno ogni 31.000 atomi di idrogeno", "3: silicio-28, silicio-29, silicio-30"],
	"fosforo": ["8,48 MeV per protone o neutrone", "Nei gusci dove le stelle massicce bruciano carbonio e neon", "Uno ogni 3,9 milioni di atomi di idrogeno", "1: fosforo-31"],
	"zolfo": ["8,49 MeV per protone o neutrone", "Dalla fusione dell'ossigeno, nelle stelle massicce", "Uno ogni 76.000 atomi di idrogeno", "4: zolfo-32, zolfo-33, zolfo-34, zolfo-36"],
	"cloro": ["8,52 MeV per protone o neutrone", "Dalla fusione dell'ossigeno, nelle stelle massicce", "Uno ogni 3,2 milioni di atomi di idrogeno", "2: cloro-35 e cloro-37"],
	"argon": ["8,60 MeV per protone o neutrone", "Dalla fusione dell'ossigeno, nelle stelle massicce", "Uno ogni 400.000 atomi di idrogeno", "3: argon-36, argon-38, argon-40"],
	"potassio": ["8,56 MeV per protone o neutrone", "Dalla fusione dell'ossigeno, nelle stelle massicce", "Uno ogni 9,3 milioni di atomi di idrogeno", "2: potassio-39 e potassio-41"],
	"calcio": ["8,55 MeV per protone o neutrone", "Dalla fusione dell'ossigeno; la gran parte dalle stelle massicce che esplodono", "Uno ogni 460.000 atomi di idrogeno", "5: calcio-40, calcio-42, calcio-43, calcio-44, calcio-46"],
	"scandio": ["8,62 MeV per protone o neutrone", "Nelle supernove delle stelle massicce; i modelli ne fanno troppo poco, e come nasca è discusso", "Uno ogni 710 milioni di atomi di idrogeno", "1: scandio-45"],
	"titanio": ["8,72 MeV per protone o neutrone", "Nelle supernove delle stelle massicce; i modelli ne fanno troppo poco, e come nasca è discusso", "Uno ogni 11 milioni di atomi di idrogeno", "5: titanio-46, titanio-47, titanio-48, titanio-49, titanio-50"],
	"vanadio": ["8,74 MeV per protone o neutrone", "Nelle supernove delle stelle massicce; i modelli ne fanno troppo poco, e come nasca è discusso", "Uno ogni 120 milioni di atomi di idrogeno", "1: vanadio-51"],
	"cromo": ["8,78 MeV per protone o neutrone", "Dalla fusione incompleta del silicio nelle supernove; circa metà da quelle di tipo Ia", "Uno ogni 2,3 milioni di atomi di idrogeno", "3: cromo-52, cromo-53, cromo-54; il cromo-50 non si è mai visto decadere"],
	"manganese": ["8,77 MeV per protone o neutrone", "Dalla fusione incompleta del silicio nelle supernove; circa tre quarti da quelle di tipo Ia", "Uno ogni 3,7 milioni di atomi di idrogeno", "1: manganese-55"],
	"ferro": ["8,79 MeV per protone o neutrone", "Dalla fusione completa del silicio: per metà nelle supernove delle stelle massicce, per metà in quelle di tipo Ia", "Uno ogni 32.000 atomi di idrogeno", "4: ferro-54, ferro-56, ferro-57, ferro-58"],
	"cobalto": ["8,77 MeV per protone o neutrone", "Nelle stelle massicce", "Uno ogni 10 milioni di atomi di idrogeno", "1: cobalto-59"],
	"nichel": ["8,73 MeV per protone o neutrone", "Dalla fusione completa del silicio: per metà nelle supernove delle stelle massicce, per metà in quelle di tipo Ia", "Uno ogni 600.000 atomi di idrogeno", "5: nichel-58, nichel-60, nichel-61, nichel-62, nichel-64"],
	"zinco": ["8,74 MeV per protone o neutrone", "Nelle stelle massicce", "Uno ogni 28 milioni di atomi di idrogeno", "4: zinco-64, zinco-66, zinco-67, zinco-68; lo zinco-70 non si è mai visto decadere"],
	# Gli elementi del capitolo 2 (prompt 75, sessione 3): stesse fonti e stesse regole, dai fatti della sezione
	# "Elementi del capitolo 2" di docs/cosmo/02-fatti-strato-2.md. Dove la tabella di Asplund e altri non ha
	# la fotosfera, il valore e quello dei meteoriti, e il testo lo dice. Il molibdeno ha "dove nasce" Ipotesi.
	"fluoro": ["7,78 MeV per protone o neutrone", "Nelle stelle di piccola massa a fine vita", "Uno ogni 28 milioni di atomi di idrogeno", "1: fluoro-19"],
	"rame": ["8,75 MeV per protone o neutrone", "Nelle stelle massicce", "Uno ogni 65 milioni di atomi di idrogeno", "2: rame-63 e rame-65"],
	"gallio": ["8,72 MeV per protone o neutrone", "Soprattutto nelle stelle massicce; circa un quarto dalla cattura rapida", "Uno ogni 910 milioni di atomi di idrogeno", "2: gallio-69 e gallio-71"],
	"germanio": ["8,73 MeV per protone o neutrone", "Soprattutto nelle stelle massicce; circa un terzo dalla cattura rapida", "Uno ogni 220 milioni di atomi di idrogeno", "4: germanio-70, germanio-72, germanio-73, germanio-74"],
	"arsenico": ["8,70 MeV per protone o neutrone", "Per poco più di metà nelle stelle massicce, il resto dalla cattura rapida", "Uno ogni 5 miliardi di atomi di idrogeno, misurato nei meteoriti", "1: arsenico-75"],
	"rubidio": ["8,70 MeV per protone o neutrone", "Metà dalla cattura lenta, metà dalla cattura rapida", "Uno ogni 3 miliardi di atomi di idrogeno", "1: rubidio-85"],
	"stronzio": ["8,73 MeV per protone o neutrone", "Per circa due terzi dalla cattura lenta, nelle stelle di piccola massa a fine vita", "Uno ogni 1,3 miliardi di atomi di idrogeno", "4: stronzio-84, stronzio-86, stronzio-87, stronzio-88"],
	"ittrio": ["8,71 MeV per protone o neutrone", "Per circa due terzi dalla cattura lenta, nelle stelle di piccola massa a fine vita", "Uno ogni 6,2 miliardi di atomi di idrogeno", "1: ittrio-89"],
	"zirconio": ["8,71 MeV per protone o neutrone", "Per circa due terzi dalla cattura lenta, nelle stelle di piccola massa a fine vita", "Uno ogni 2,6 miliardi di atomi di idrogeno", "4: zirconio-90, zirconio-91, zirconio-92, zirconio-94"],
	"niobio": ["8,66 MeV per protone o neutrone", "Dal decadimento dello zirconio-93, che fa soprattutto la cattura lenta nelle stelle di piccola massa a fine vita", "Uno ogni 35 miliardi di atomi di idrogeno", "1: niobio-93"],
	"molibdeno": ["8,64 MeV per protone o neutrone", "Metà dalla cattura lenta; il resto dalla cattura rapida e da nuclei ricchi di protoni, di origine discussa", "Uno ogni 13 miliardi di atomi di idrogeno", "6: molibdeno-92, molibdeno-94, molibdeno-95, molibdeno-96, molibdeno-97, molibdeno-98"],
	"tecnezio": ["8,62 MeV per protone o neutrone, nel tecnezio-97", "Nelle stelle di piccola massa a fine vita, che lo fanno ancora oggi; sulla Terra solo tracce, dalla fissione dell'uranio", "Non c'è: nessun suo isotopo dura abbastanza", "0: tutti i suoi isotopi decadono; il più duraturo, il tecnezio-97, in 4,2 milioni di anni"],
	"rutenio": ["8,61 MeV per protone o neutrone", "Soprattutto dalla cattura rapida; circa un terzo dalla cattura lenta", "Uno ogni 18 miliardi di atomi di idrogeno", "7: rutenio-96, rutenio-98, rutenio-99, rutenio-100, rutenio-101, rutenio-102, rutenio-104"],
	"palladio": ["8,58 MeV per protone o neutrone", "Poco più di metà dalla cattura rapida, il resto dalla cattura lenta", "Uno ogni 27 miliardi di atomi di idrogeno", "6: palladio-102, palladio-104, palladio-105, palladio-106, palladio-108, palladio-110"],
	"cadmio": ["8,53 MeV per protone o neutrone", "Metà dalla cattura lenta, metà dalla cattura rapida", "Uno ogni 19 miliardi di atomi di idrogeno, misurato nei meteoriti", "6: cadmio-106, cadmio-108, cadmio-110, cadmio-111, cadmio-112, cadmio-114"],
	"stagno": ["8,50 MeV per protone o neutrone", "Soprattutto dalla cattura lenta, nelle stelle di piccola massa a fine vita", "Uno ogni 9,1 miliardi di atomi di idrogeno", "10: stagno-112, stagno-114, stagno-115, stagno-116, stagno-117, stagno-118, stagno-119, stagno-120, stagno-122, stagno-124"],
	"bario": ["8,39 MeV per protone o neutrone", "Quasi tutto dalla cattura lenta, nelle stelle di piccola massa a fine vita", "Uno ogni 6,6 miliardi di atomi di idrogeno", "5: bario-134, bario-135, bario-136, bario-137, bario-138; il bario-132 non si è mai visto decadere"],
	"lantanio": ["8,38 MeV per protone o neutrone", "Per tre quarti dalla cattura lenta, nelle stelle di piccola massa a fine vita", "Uno ogni 79 miliardi di atomi di idrogeno", "1: lantanio-139"],
	"cerio": ["8,38 MeV per protone o neutrone", "Soprattutto dalla cattura lenta, nelle stelle di piccola massa a fine vita", "Uno ogni 26 miliardi di atomi di idrogeno", "2: cerio-136 e cerio-140; il cerio-138 e il cerio-142 non si sono mai visti decadere"],
	"praseodimio": ["8,35 MeV per protone o neutrone", "Metà dalla cattura lenta, metà dalla cattura rapida", "Uno ogni 190 miliardi di atomi di idrogeno", "1: praseodimio-141"],
	"neodimio": ["8,35 MeV per protone o neutrone", "Per circa sei decimi dalla cattura lenta, il resto dalla cattura rapida", "Uno ogni 38 miliardi di atomi di idrogeno", "5: neodimio-142, neodimio-143, neodimio-145, neodimio-146, neodimio-148"],
	"itterbio": ["8,08 MeV per protone o neutrone", "Poco più di metà dalla cattura rapida, il resto dalla cattura lenta", "Uno ogni 140 miliardi di atomi di idrogeno", "7: itterbio-168, itterbio-170, itterbio-171, itterbio-172, itterbio-173, itterbio-174, itterbio-176"],
	"afnio": ["8,03 MeV per protone o neutrone", "Per circa sei decimi dalla cattura lenta, il resto dalla cattura rapida", "Uno ogni 140 miliardi di atomi di idrogeno", "5: afnio-176, afnio-177, afnio-178, afnio-179, afnio-180"],
	"tantalio": ["8,02 MeV per protone o neutrone", "Metà dalla cattura lenta, metà dalla cattura rapida", "Uno ogni 1300 miliardi di atomi di idrogeno, misurato nei meteoriti", "1: tantalio-181; il tantalio-180m non si è mai visto decadere"],
	"tungsteno": ["8,01 MeV per protone o neutrone", "Per circa sei decimi dalla cattura lenta, il resto dalla cattura rapida", "Uno ogni 140 miliardi di atomi di idrogeno", "3: tungsteno-182, tungsteno-184, tungsteno-186; il tungsteno-183 non si è mai visto decadere"],
	"mercurio": ["7,90 MeV per protone o neutrone", "Metà dalla cattura lenta, metà dalla cattura rapida", "Uno ogni 68 miliardi di atomi di idrogeno, misurato nei meteoriti", "7: mercurio-196, mercurio-198, mercurio-199, mercurio-200, mercurio-201, mercurio-202, mercurio-204"],
	"tallio": ["7,88 MeV per protone o neutrone", "Per tre quarti dalla cattura lenta, il resto dalla cattura rapida", "Uno ogni 130 miliardi di atomi di idrogeno", "2: tallio-203 e tallio-205"],
	"piombo": ["7,87 MeV per protone o neutrone", "Soprattutto dalla cattura lenta nelle stelle di piccola massa a fine vita, molte nate povere di metalli", "Uno ogni 18 miliardi di atomi di idrogeno", "3: piombo-206, piombo-207, piombo-208; il piombo-204 non si è mai visto decadere"],
	"bismuto": ["7,85 MeV per protone o neutrone", "Per quattro quinti dalla cattura rapida; il resto dalla cattura lenta, che finisce qui", "Uno ogni 220 miliardi di atomi di idrogeno, misurato nei meteoriti", "0: il bismuto-209 decade, ma in circa 2 × 10¹⁹ anni"],
	# Gli elementi del capitolo 3 (prompt 78, sessione D): stesse fonti e stesse regole, dai fatti di
	# docs/cosmo/02-fatti-strato-2-capitolo-3.md (2026-11-25). Il cripto-78 decade (R-GEN-370): gli stabili del cripto
	# sono 5, e il testo dice che la misura e una sola, un'Ipotesi; lo stesso per l'osmio-184 (R-GEN-370, 2026-11-25). Indio, tellurio e renio hanno il nucleo dell'isotopo piu abbondante, che decade (R-GEN-359), e il testo lo
	# dice, come per il tecnezio. Cripto e xeno nel Sole si stimano con un modello. L'oro ha "dove nasce" Ipotesi, e il
	# testo lo dice (R-COS-422). L'abbondanza dell'uranio e quella di oggi, misurata nei meteoriti (F-COS-1183,
	# verificata il 2026-11-25 su Lodders, Palme e Gail 2009): ha la sua riga, come gli altri (R-GEN-357).
	"selenio": ["8,71 MeV per protone o neutrone", "Per sei decimi dalla cattura rapida; il resto dalla cattura lenta, nelle stelle massicce e in quelle di piccola massa a fine vita", "Uno ogni 460 milioni di atomi di idrogeno, misurato nei meteoriti", "5: selenio-74, selenio-76, selenio-77, selenio-78, selenio-80"],
	"bromo": ["8,69 MeV per protone o neutrone", "Per tre quarti dalla cattura rapida; il resto dalla cattura lenta, nelle stelle massicce", "Uno ogni 2,9 miliardi di atomi di idrogeno, misurato nei meteoriti", "2: bromo-79 e bromo-81"],
	"cripto": ["8,72 MeV per protone o neutrone", "Per sei decimi dalla cattura rapida; il resto dalla cattura lenta, nelle stelle massicce e in quelle di piccola massa a fine vita", "Uno ogni 560 milioni di atomi di idrogeno, stimato con un modello: nel Sole non si vede", "5: cripto-80, cripto-82, cripto-83, cripto-84, cripto-86; il cripto-78 decade, in circa 10²² anni, secondo una misura sola che aspetta una conferma"],
	"rodio": ["8,58 MeV per protone o neutrone", "Per circa nove decimi dalla cattura rapida; il resto dalla cattura lenta", "Uno ogni 120 miliardi di atomi di idrogeno", "1: rodio-103"],
	"argento": ["8,55 MeV per protone o neutrone", "Per circa quattro quinti dalla cattura rapida; il resto dalla cattura lenta", "Uno ogni 110 miliardi di atomi di idrogeno", "2: argento-107 e argento-109"],
	"indio": ["8,52 MeV per protone o neutrone, nell'indio-115", "Poco più di metà dalla cattura rapida, il resto dalla cattura lenta", "Uno ogni 160 miliardi di atomi di idrogeno", "1: indio-113; l'indio-115, il più abbondante, decade, ma in 4,4 × 10¹⁴ anni"],
	"antimonio": ["8,48 MeV per protone o neutrone", "Per tre quarti dalla cattura rapida, il resto dalla cattura lenta", "Uno ogni 98 miliardi di atomi di idrogeno, misurato nei meteoriti", "2: antimonio-121 e antimonio-123"],
	"tellurio": ["8,43 MeV per protone o neutrone, nel tellurio-130", "Per quattro quinti dalla cattura rapida, il resto dalla cattura lenta", "Uno ogni 6,6 miliardi di atomi di idrogeno, misurato nei meteoriti", "5: tellurio-120, tellurio-122, tellurio-124, tellurio-125, tellurio-126; il tellurio-123 non si è mai visto decadere"],
	"iodio": ["8,45 MeV per protone o neutrone", "Quasi tutto dalla cattura rapida", "Uno ogni 28 miliardi di atomi di idrogeno, misurato nei meteoriti", "1: iodio-127"],
	"xeno": ["8,43 MeV per protone o neutrone", "Per quattro quinti dalla cattura rapida, il resto dalla cattura lenta", "Uno ogni 5,8 miliardi di atomi di idrogeno, stimato con un modello: nel Sole non si vede", "6: xeno-126, xeno-128, xeno-129, xeno-130, xeno-131, xeno-132; lo xeno-134 non si è mai visto decadere"],
	"cesio": ["8,41 MeV per protone o neutrone", "Per circa quattro quinti dalla cattura rapida, il resto dalla cattura lenta", "Uno ogni 83 miliardi di atomi di idrogeno, misurato nei meteoriti", "1: cesio-133"],
	"samario": ["8,24 MeV per protone o neutrone", "Per due terzi dalla cattura rapida, un terzo dalla cattura lenta", "Uno ogni 110 miliardi di atomi di idrogeno", "5: samario-144, samario-149, samario-150, samario-152, samario-154"],
	"europio": ["8,23 MeV per protone o neutrone", "Quasi tutto dalla cattura rapida", "Uno ogni 300 miliardi di atomi di idrogeno", "1: europio-153; l'europio-151 decade, ma in circa 5 × 10¹⁸ anni"],
	"gadolinio": ["8,20 MeV per protone o neutrone", "Per circa quattro quinti dalla cattura rapida, il resto dalla cattura lenta", "Uno ogni 85 miliardi di atomi di idrogeno", "6: gadolinio-154, gadolinio-155, gadolinio-156, gadolinio-157, gadolinio-158, gadolinio-160"],
	"terbio": ["8,19 MeV per protone o neutrone", "Quasi tutto dalla cattura rapida", "Uno ogni 500 miliardi di atomi di idrogeno", "1: terbio-159"],
	"disprosio": ["8,16 MeV per protone o neutrone", "Per circa quattro quinti dalla cattura rapida, il resto dalla cattura lenta", "Uno ogni 79 miliardi di atomi di idrogeno", "7: disprosio-156, disprosio-158, disprosio-160, disprosio-161, disprosio-162, disprosio-163, disprosio-164"],
	"olmio": ["8,15 MeV per protone o neutrone", "Quasi tutto dalla cattura rapida", "Uno ogni 330 miliardi di atomi di idrogeno", "1: olmio-165"],
	"erbio": ["8,14 MeV per protone o neutrone", "Per quattro quinti dalla cattura rapida, il resto dalla cattura lenta", "Uno ogni 120 miliardi di atomi di idrogeno", "6: erbio-162, erbio-164, erbio-166, erbio-167, erbio-168, erbio-170"],
	"tulio": ["8,11 MeV per protone o neutrone", "Per circa nove decimi dalla cattura rapida; il resto dalla cattura lenta", "Uno ogni 790 miliardi di atomi di idrogeno", "1: tulio-169"],
	"lutezio": ["8,07 MeV per protone o neutrone", "Per quattro quinti dalla cattura rapida, il resto dalla cattura lenta", "Uno ogni 790 miliardi di atomi di idrogeno", "1: lutezio-175"],
	"renio": ["7,98 MeV per protone o neutrone, nel renio-187", "Per circa quattro quinti dalla cattura rapida, il resto dalla cattura lenta", "Uno ogni 550 miliardi di atomi di idrogeno, misurato nei meteoriti", "1: renio-185; il renio-187, il più abbondante, decade, ma in 43 miliardi di anni"],
	"osmio": ["7,95 MeV per protone o neutrone", "Per circa nove decimi dalla cattura rapida; il resto dalla cattura lenta", "Uno ogni 40 miliardi di atomi di idrogeno", "5: osmio-187, osmio-188, osmio-189, osmio-190, osmio-192; l'osmio-184 decade, secondo una misura sola che aspetta una conferma"],
	"iridio": ["7,94 MeV per protone o neutrone", "Quasi tutto dalla cattura rapida", "Uno ogni 42 miliardi di atomi di idrogeno", "2: iridio-191 e iridio-193"],
	"platino": ["7,93 MeV per protone o neutrone", "Quasi tutto dalla cattura rapida", "Uno ogni 24 miliardi di atomi di idrogeno, misurato nei meteoriti", "5: platino-192, platino-194, platino-195, platino-196, platino-198"],
	"oro": ["7,92 MeV per protone o neutrone", "Quasi tutto dalla cattura rapida; dove avvenga è ancora aperto", "Uno ogni 120 miliardi di atomi di idrogeno", "1: oro-197"],
	"torio": ["7,62 MeV per protone o neutrone", "Solo dalla cattura rapida", "Uno ogni 950 miliardi di atomi di idrogeno", "0: il torio-232 decade, in 14 miliardi di anni"],
	"uranio": ["7,57 MeV per protone o neutrone", "Solo dalla cattura rapida", "Uno ogni 3500 miliardi di atomi di idrogeno, misurato nei meteoriti", "0: l'uranio-238 decade, in 4,5 miliardi di anni"],
	"plutonio": ["7,52 MeV per protone o neutrone, nel plutonio-244", "Nelle stelle solo dalla cattura rapida; quello nato prima del Sistema Solare è decaduto da tempo", "Non c'è: quello nato prima del Sole è decaduto", "0: tutti i suoi isotopi decadono; il più duraturo, il plutonio-244, in 81 milioni di anni"],
}
