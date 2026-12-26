class_name FormeDelleVoci
extends RefCounted
## La forma dell'immagine di una voce d'album, nello strato 1 della scheda (R-GEN-153): la famiglia di forme e
## i suoi numeri. L'immagine la costruisce la vista (vista/immagine_della_voce.gd) da questi numeri, in codice,
## come la stella: niente file di modelli, niente immagini salvate (R-GEN-407, Proposta, scelta di design). Le
## famiglie del Cosmo sono in R-COS-1300. Qui ci sono solo dati, senza schermo (R-GEN-327).
##
## Le famiglie della prima prova: "nucleo" (protoni e neutroni), "corpo" (una sfera, con i fasci della pulsar o
## con lo spicchio tolto che mostra di che cosa e fatta), "buco_nero" (l'ombra e il disco di gas), "guscio" (la
## nebulosa planetaria). Una voce che non ha ancora la sua forma non ha l'immagine: la scheda resta com'era
## (R-GEN-356). Dalla 2.8.0 hanno la forma anche le 18 voci dell'album Galassia (FORME_DELLA_GALASSIA); le altre
## arrivano con i capitoli 5-7, nel passo 9b della scaletta (A-COS-191).

## Il numero di massa del nucleo disegnato per ogni elemento (R-COS-1301): quello del suo isotopo piu abbondante,
## lo stesso dei dati dello strato 2 ("Quanto e stretto il nucleo", R-GEN-359). Per tecnezio e plutonio, che
## non hanno un isotopo che dura, il piu duraturo, come nello strato 2. Dai fatti Verificato sull'archivio dei
## nuclidi dell'IAEA: da F-COS-791 a F-COS-818 e da F-COS-952 a F-COS-980 (docs/cosmo/02-fatti-strato-2.md), da
## F-COS-1126 a F-COS-1153 (docs/cosmo/02-fatti-strato-2-capitolo-3.md). Un elemento senza quei dati (promezio,
## polonio e gli altri del capitolo 6, il nettunio) non ha ancora l'immagine.
const MASSA_DEL_NUCLEO := {
	"idrogeno": 1, "elio": 4, "litio": 7, "berillio": 9, "boro": 11, "carbonio": 12, "azoto": 14, "ossigeno": 16,
	"fluoro": 19, "neon": 20, "sodio": 23, "magnesio": 24, "alluminio": 27, "silicio": 28, "fosforo": 31,
	"zolfo": 32, "cloro": 35, "argon": 40, "potassio": 39, "calcio": 40, "scandio": 45, "titanio": 48,
	"vanadio": 51, "cromo": 52, "manganese": 55, "ferro": 56, "cobalto": 59, "nichel": 58, "rame": 63, "zinco": 64,
	"gallio": 69, "germanio": 74, "arsenico": 75, "selenio": 80, "bromo": 79, "cripto": 84, "rubidio": 85,
	"stronzio": 88, "ittrio": 89, "zirconio": 90, "niobio": 93, "molibdeno": 98, "tecnezio": 97, "rutenio": 102,
	"rodio": 103, "palladio": 106, "argento": 107, "cadmio": 114, "indio": 115, "stagno": 120, "antimonio": 121,
	"tellurio": 130, "iodio": 127, "xeno": 132, "cesio": 133, "bario": 138, "lantanio": 139, "cerio": 140,
	"praseodimio": 141, "neodimio": 142, "samario": 152, "europio": 153, "gadolinio": 158, "terbio": 159,
	"disprosio": 164, "olmio": 165, "erbio": 166, "tulio": 169, "itterbio": 174, "lutezio": 175, "afnio": 180,
	"tantalio": 181, "tungsteno": 184, "renio": 187, "osmio": 192, "iridio": 193, "platino": 195, "oro": 197,
	"mercurio": 202, "tallio": 205, "piombo": 208, "bismuto": 209, "torio": 232, "uranio": 238, "plutonio": 244,
}

## Le voci di Destini stellari con la loro forma, nella prima prova (R-COS-1303, scelta di design).
## "pelle" e "dentro" sono i nomi delle tavolozze della vista; "dentro" e la materia che si vede nello spicchio
## tolto, con i colori degli strati della stella in sezione (R-COS-2092, R-COS-871).
const FORME_DEI_DESTINI := {
	# Una nana bianca giovane e calda; il nucleo di carbonio e ossigeno ha il colore che ha nella stella
	# intermedia in sezione (R-COS-871), quello di ossigeno, neon e magnesio il rosa del neon (R-COS-2092).
	"Nana bianca di carbonio e ossigeno": {"famiglia": "corpo", "pelle": "nana_bianca", "dentro": "carbonio_e_ossigeno"},
	"Nana bianca di ossigeno, neon e magnesio": {"famiglia": "corpo", "pelle": "nana_bianca",
		"dentro": "ossigeno_neon_magnesio"},
	"Stella di neutroni": {"famiglia": "corpo", "pelle": "stella_di_neutroni"},
	"Pulsar": {"famiglia": "corpo", "pelle": "stella_di_neutroni", "fasci": true},
	"Buco nero stellare": {"famiglia": "buco_nero"},
	"Nebulosa planetaria": {"famiglia": "guscio"},
}

## Le 12 voci di Destini stellari dei capitoli 1-3 che non erano nella prima prova (sessione voci-destini-1-3, da
## R-COS-1433 a R-COS-1437), nelle famiglie di R-COS-1300. Corpo: la magnetar, la stella di neutroni con le linee del suo campo; la
## nana bruna e la nana rossa, con lo spicchio tolto, tutte rimescolate dentro; il brillamento, la nana rossa con il
## lampo. Guscio e nube: il resto di supernova, la nova, la supernova di tipo Ia, la kilonova e la supernova
## magnetorotazionale, come finiscono le loro scene a schermo, e il grumo di gas in caduta, come l'evento. Anello e
## disco: il collasso diretto e la binaria a raggi X. Le scelte d'aspetto stanno in COME_SI_DISEGNANO_I_DESTINI.
const FORME_DEI_DESTINI_DEI_CAPITOLI_1_3 := {
	"Magnetar": {"famiglia": "corpo", "pelle": "stella_di_neutroni", "campo": true},
	# Le due nane con Giove accanto nella stessa scala (scelta di design "2B"): la bruna giovane, mentre brucia il
	# deuterio, e da 2 a 6 volte Giove, e il gioco prende 2 (F-COS-917, Licenza); la rossa come Proxima, 1,5 volte
	# Giove (F-COS-921).
	"Nana bruna": {"famiglia": "corpo", "pelle": "nana_bruna", "dentro": "idrogeno", "confronto": "giove",
		"raggio_in_giovi": 2.0},
	"Nana rossa": {"famiglia": "corpo", "pelle": "nana_rossa", "dentro": "idrogeno", "confronto": "giove",
		"raggio_in_giovi": 1.5},
	"Brillamento di nana rossa": {"famiglia": "corpo", "pelle": "nana_rossa", "brillamento": true},
	"Resto di supernova": {"famiglia": "guscio", "tipo": "resto_di_supernova"},
	"Nova": {"famiglia": "guscio", "tipo": "nova"},
	"Supernova di tipo Ia": {"famiglia": "guscio", "tipo": "supernova_ia"},
	"Kilonova": {"famiglia": "guscio", "tipo": "kilonova"},
	"Supernova magnetorotazionale": {"famiglia": "guscio", "tipo": "magnetorotazionale"},
	"Grumo di gas in caduta": {"famiglia": "guscio", "tipo": "grumo_in_caduta"},
	"Collasso diretto, senza supernova": {"famiglia": "buco_nero", "collasso_diretto": true},
	"Binaria a raggi X": {"famiglia": "anello_e_disco", "tipo": "binaria_a_raggi_x"},
}

## Come si disegnano le voci dei capitoli 1-3: "resto" il resto di supernova ("grumi" come Cassiopea A, scelta di design
## "1A", o "filamenti" come la Nebulosa del Granchio); "collasso" il collasso diretto ("ombra" nel fantasma della stella,
## dai dati: senza rotazione la stella cade tutta dentro; "ricaduta" il gas che cade a spirale, che vorrebbe una stella
## che gira). Le altre scelte restano per confrontare nella galleria: "confronto" "" toglie Giove accanto alle nane, e
## "pelle" "nana_bruna_fredda" fa la nana bruna vecchia, magenta.
const COME_SI_DISEGNANO_I_DESTINI := {"resto": "grumi", "collasso": "ombra"}

## Le tre voci di Destini stellari che arrivano con il finale (sessione scaletta-passo-9b-17, A-COS-191): la Nana bianca
## di elio e il Buco nero che evapora (R-COS-040, R-COS-041), e la Nana nera, che e del capitolo 2 ma esiste solo dalla
## decade 17 (R-COS-039). Le due nane sono corpi come le altre nane bianche (R-COS-1303), con lo spicchio tolto: dentro
## l'elio, del colore che ha nella stella in sezione, o il carbonio e l'ossigeno ormai freddi; fuori il bianco caldo di
## una stella di circa 5800 K, che la nana di elio ha quando nasce, o il buio della nana nera. Il buco nero che evapora
## e l'ombra senza il disco di gas, perche nell'era dei buchi neri non c'e piu niente da mangiare.
const FORME_DEL_FINALE := {
	"Nana bianca di elio": {"famiglia": "corpo", "pelle": "nana_di_elio", "dentro": "elio"},
	"Nana nera": {"famiglia": "corpo", "pelle": "nana_nera", "dentro": "carbonio_e_ossigeno_freddo"},
	"Buco nero che evapora": {"famiglia": "buco_nero", "evapora": true},
}

## I due disegni propri delle voci degli eventi dei capitoli 1 e 3 (sessione scaletta-passo-9b-17, R-COS-1300): il
## Raggio cosmico, dell'album Isotopi, e il Lampo gamma e onda gravitazionale, di Destini stellari.
const FORME_DEGLI_EVENTI := {
	"Raggio cosmico": {"famiglia": "proprio", "disegno": "raggio_cosmico"},
	"Lampo gamma e onda gravitazionale": {"famiglia": "proprio", "disegno": "lampo"},
}

## Come si disegnano le voci del finale e i due eventi: "buco" il Buco nero che evapora ("nudo" l'ombra che perde
## luce piano, "lampo" l'ultimo istante); "raggio" il Raggio cosmico ("urto" il protone che spezza un nucleo di
## carbonio, "scia" la testa e la scia, come a schermo, R-COS-801); "lampo" il Lampo gamma e onda gravitazionale
## ("fusione" i getti dopo lo scontro, con le onde che si allontanano, "spirale" le due stelle prima, con le onde).
const COME_SI_DISEGNANO_IL_FINALE_E_GLI_EVENTI := {"buco": "nudo", "raggio": "urto", "lampo": "fusione"}

## Le forme delle 18 voci dell'album Galassia (A-COS-191, sessione scaletta-passo-9b-4), nelle famiglie di
## R-COS-1300: "disco_di_galassia" (la galassia vista a 3/4, con la parte della voce), "sciame" (molte stelle in
## una forma), "guscio" con un "tipo" (la nube molecolare, l'alone di materia oscura, le bolle di Fermi),
## "buco_nero" con le stelle che gli girano attorno, e due disegni propri ("proprio"). Le misure e i colori vengono
## da MISURE_DELLA_GALASSIA, cioe dai dati dello strato 2 (docs/cosmo/02-fatti-strato-2-capitolo-4.md).
const FORME_DELLA_GALASSIA := {
	"Disco spesso": {"famiglia": "disco_di_galassia", "parte": "disco_spesso"},
	"Disco sottile": {"famiglia": "disco_di_galassia", "parte": "disco_sottile"},
	"Barra centrale": {"famiglia": "disco_di_galassia", "parte": "barra"},
	"Bracci a spirale": {"famiglia": "disco_di_galassia", "parte": "bracci"},
	"Stelle di Popolazione III": {"famiglia": "sciame", "tipo": "popolazione_iii"},
	"Stelle di Popolazione II": {"famiglia": "sciame", "tipo": "popolazione_ii"},
	"Stelle di Popolazione I": {"famiglia": "sciame", "tipo": "popolazione_i"},
	"Prime galassie": {"famiglia": "sciame", "tipo": "prime_galassie"},
	"Ammasso globulare": {"famiglia": "sciame", "tipo": "ammasso_globulare"},
	"Ammasso aperto": {"famiglia": "sciame", "tipo": "ammasso_aperto"},
	"Alone stellare": {"famiglia": "sciame", "tipo": "alone_stellare"},
	"Galassia nana satellite": {"famiglia": "sciame", "tipo": "nana_satellite"},
	"Nube molecolare": {"famiglia": "guscio", "tipo": "nube_molecolare"},
	"Alone di materia oscura": {"famiglia": "guscio", "tipo": "alone_oscuro"},
	"Bolle di Fermi": {"famiglia": "guscio", "tipo": "bolle_di_fermi"},
	"Buco nero supermassiccio centrale": {"famiglia": "buco_nero", "stelle_attorno": true},
	"Galassia nana in arrivo": {"famiglia": "proprio", "disegno": "nana_in_arrivo"},
	"Fusione con una galassia nana": {"famiglia": "proprio", "disegno": "fusione"},
}

## Le misure della Via Lattea che danno le proporzioni delle immagini, dai fatti dello strato 2 e dello sfondo.
## Le lunghezze sono in migliaia di anni luce; la vista le porta nel riquadro con il raggio del disco.
const MISURE_DELLA_GALASSIA := {
	"raggio_del_disco": 50.0, # il disco di stelle e largo circa 100.000 anni luce (F-COS-142)
	"scala_del_disco_sottile": 8.5, # la luce cala di e volte ogni 2,6 kiloparsec dal centro (strato 2, disco sottile)
	"scala_del_disco_spesso": 6.5, # 2,0 kiloparsec: il disco spesso e piu raccolto (strato 2, disco spesso)
	"altezza_del_disco_sottile": 0.98, # 300 parsec di altezza di scala (F-COS-1297)
	"altezza_del_disco_spesso": 2.9, # 900 parsec (F-COS-1297)
	"semilunghezza_della_barra": 10.0, # circa 10.000 anni luce (F-COS-143)
	"bracci": 4, # quattro, con un margine di dubbio (F-COS-149, F-COS-150)
	"avvolgimento_dei_bracci": 10.0, # in gradi, la media dei bracci maggiori (strato 2, bracci a spirale)
	"raggio_dell_alone_oscuro": 920.0, # il raggio viriale, 282 kiloparsec (strato 2, alone di materia oscura)
	"altezza_delle_bolle": 25.0, # ogni bolla e alta circa 25.000 anni luce (strato 2, bolle di Fermi)
}

## Le forme delle 14 voci dell'album Pianeti (sessione scaletta-passo-9b-7, da R-COS-1345 a R-COS-1347), nelle famiglie di R-COS-1300:
## gli undici pianeti nella famiglia "corpo", con "pianeta" (una sfera con la sua pelle, il suo raggio e i suoi
## accessori), i due dischi in "anello_e_disco", la Collisione nel disco di detriti un disegno proprio. Per i pianeti:
## "raggio" e il raggio in raggi terrestri, dai dati dello strato 2; "pelle" i colori della superficie, dal polo
## all'equatore se "fasce" e vero; "strati" cio che si vede nello spicchio tolto, dal fuori al centro, ognuno con la
## parte del raggio dove finisce e il suo colore; gli accessori ("stella_vicina", "due_stelle", "pulsar", "lava",
## "buio") dicono dove sta. I raggi vengono dallo strato 2 (docs/cosmo/02-fatti-strato-2-capitolo-5.md); gli strati dalla
## Terra (F-COS-1537), dal gigante gassoso (F-COS-1544) e dal mondo oceanico (F-COS-1545); negli altri sono quelli di un
## pianeta simile, una Licenza di R-COS-1345, come il raggio del pianeta della pulsar e di quello errante, che non si
## conosce. I colori stanno nella vista (vista/immagine_della_voce.gd), con i loro fatti.
const FORME_DEI_PIANETI := {
	"Disco protoplanetario": {"famiglia": "anello_e_disco", "tipo": "protoplanetario"},
	"Disco di detriti": {"famiglia": "anello_e_disco", "tipo": "detriti"},
	"Collisione nel disco di detriti": {"famiglia": "proprio", "disegno": "collisione"},
	"Pianeta terrestre": {"famiglia": "corpo", "pianeta": true, "raggio": 1.0, "pelle": "roccia",
		"strati": [[1.0, "mantello"], [0.547, "nucleo_liquido"], [0.192, "nucleo_di_ferro"]]},
	"Super-Terra": {"famiglia": "corpo", "pianeta": true, "raggio": 1.5, "pelle": "roccia_scura",
		"strati": [[1.0, "mantello"], [0.547, "nucleo_liquido"], [0.192, "nucleo_di_ferro"]]},
	"Mini-Nettuno": {"famiglia": "corpo", "pianeta": true, "raggio": 2.4, "pelle": "mini_nettuno",
		"strati": [[1.0, "idrogeno_ed_elio"], [0.62, "mantello"], [0.34, "nucleo_di_ferro"]]},
	"Nettuniano": {"famiglia": "corpo", "pianeta": true, "raggio": 3.9, "pelle": "nettuniano",
		"strati": [[1.0, "idrogeno_ed_elio"], [0.8, "ghiacci_fluidi"], [0.25, "mantello"]]},
	"Gigante gassoso": {"famiglia": "corpo", "pianeta": true, "raggio": 11.2, "pelle": "gigante", "fasce": true,
		"strati": [[1.0, "idrogeno_ed_elio"], [0.85, "idrogeno_metallico"], [0.4, "nucleo_diluito"]]},
	"Giove caldo": {"famiglia": "corpo", "pianeta": true, "raggio": 21.3, "pelle": "giove_caldo", "fasce": true,
		"stella_vicina": true, "calore": true,
		"strati": [[1.0, "idrogeno_ed_elio"], [0.85, "idrogeno_metallico"], [0.35, "nucleo_diluito"]]},
	"Pianeta di lava": {"famiglia": "corpo", "pianeta": true, "raggio": 1.88, "pelle": "roccia_scura", "lava": true,
		"stella_vicina": true,
		"strati": [[1.0, "magma"], [0.95, "mantello"], [0.55, "nucleo_di_ferro"]]},
	"Mondo oceanico": {"famiglia": "corpo", "pianeta": true, "raggio": 1.97, "pelle": "oceano",
		"strati": [[1.0, "acqua"], [0.79, "mantello"], [0.43, "nucleo_di_ferro"]]},
	"Pianeta attorno a due stelle": {"famiglia": "corpo", "pianeta": true, "raggio": 8.45, "pelle": "saturniano",
		"fasce": true, "due_stelle": true,
		"strati": [[1.0, "idrogeno_ed_elio"], [0.6, "ghiacci_fluidi"]]},
	"Pianeta attorno a una pulsar": {"famiglia": "corpo", "pianeta": true, "raggio": 1.5, "pelle": "roccia_grigia",
		"pulsar": true, "strati": [[1.0, "mantello"], [0.547, "nucleo_di_ferro"]]},
	"Pianeta errante": {"famiglia": "corpo", "pianeta": true, "raggio": 1.0, "pelle": "errante", "buio": true,
		"strati": [[1.0, "mantello"], [0.547, "nucleo_di_ferro"]]},
}

## Le misure dei dischi e dei sistemi dei pianeti, dai fatti dello strato 2 (docs/cosmo/02-fatti-strato-2-capitolo-5.md).
## Le distanze sono in unita astronomiche; la vista le porta nel riquadro.
const MISURE_DEI_PIANETI := {
	# Il disco giovane come HL Tau: i solchi tra gli anelli (F-COS-1533), il raggio della polvere, il gas circa il doppio
	# (F-COS-1465), la linea della neve (F-COS-1468).
	"solchi": [13.2, 32.3, 42.0, 50.0, 64.2, 73.7, 91.0],
	"raggio_della_polvere": 100.0,
	"gas_sulla_polvere": 2.0,
	"linea_della_neve": 3.0,
	# La fascia di detriti come quella di Fomalhaut: il semiasse, la larghezza, quanto e allungata (F-COS-1535, F-COS-1482).
	"raggio_della_fascia": 140.7,
	"larghezza_della_fascia": 13.5,
	"eccentricita_della_fascia": 0.12,
	# Le orbite dei tre pianeti della pulsar (F-COS-301) e quella del pianeta attorno alle due stelle (strato 2). La
	# distanza tra le due stelle, 0,22 unita astronomiche, il gioco la prende dall'articolo della scoperta senza averla
	# letta: Licenza di R-COS-1345, le orbite non sono in scala con le stelle.
	"orbite_della_pulsar": [0.19, 0.36, 0.46],
	"orbita_delle_due_stelle": 0.22,
	"orbita_del_pianeta_delle_due_stelle": 0.7048,
}

## Come si disegnano i pianeti: "misura" "vera" li fa grandi quanto lo sono, il piu grande riempie il riquadro;
## "piena" li fa riempire il riquadro tutti, con accanto la Terra nella stessa scala. "taglio" toglie lo spicchio e
## mostra gli strati. Le due scelte sono di design: piena, per il confronto con la Terra, e con lo spicchio, per dire
## di cosa e fatto (R-COS-1345). "vera" e "taglio" falso restano per confrontare nella galleria.
const COME_SI_DISEGNANO_I_PIANETI := {"misura": "piena", "taglio": true}

## Le forme delle 33 voci dell'album Sistema Solare (sessione scaletta-passo-9b-11), nelle famiglie di R-COS-1300. Il Sole,
## gli otto pianeti, Theia, la Luna, i pianeti nani e le sei lune sono nella famiglia "corpo" con "pianeta", come gli
## esopianeti dell'album Pianeti (R-COS-1345): "raggio" e il raggio in raggi terrestri, la meta del diametro dello strato 2
## (docs/cosmo/02-fatti-strato-2-capitolo-6.md) diviso 6.371 km; "assi" stira la sfera dove il corpo non e tondo; "zone" sono le
## macchie che si riconoscono, ognuna [latitudine, longitudine, raggio in gradi, pelle]; "accanto" i corpi nella stessa
## scala a destra. Le due fasce e i quattro anelli sono in "anello_e_disco", la nube di Oort e l'eliosfera in "guscio", i
## solidi piu antichi in "sciame", le Comete e lo Sciame di meteore due disegni propri (da R-COS-1369 a R-COS-1374). Gli
## strati e i colori vengono dai fatti delle immagini del Sistema Solare (da F-COS-1699 a F-COS-1736, stessa parte dei
## fatti); dove mancano sono una Licenza della loro regola.
const FORME_DEL_SISTEMA_SOLARE := {
	"Sole": {"famiglia": "corpo", "pianeta": true, "raggio": 109.0, "pelle": "sole", "stella": true,
		"accanto": ["Giove", "Terra"],
		"strati": [[1.0, "zona_convettiva"], [0.7, "zona_radiativa"], [0.25, "nucleo_del_sole"]]},
	"Mercurio": {"famiglia": "corpo", "pianeta": true, "raggio": 0.383, "pelle": "mercurio",
		"strati": [[1.0, "mantello"], [0.85, "nucleo_di_ferro"]]},
	"Venere": {"famiglia": "corpo", "pianeta": true, "raggio": 0.95, "pelle": "venere", "fasce": true,
		"strati": [[1.0, "mantello"], [0.58, "nucleo_di_ferro"]]},
	"Terra": {"famiglia": "corpo", "pianeta": true, "raggio": 1.0, "pelle": "terra",
		"strati": [[1.0, "mantello"], [0.547, "nucleo_liquido"], [0.192, "nucleo_di_ferro"]]},
	"Marte": {"famiglia": "corpo", "pianeta": true, "raggio": 0.533, "pelle": "marte",
		"zone": [[85.0, 0.0, 14.0, "ghiaccio_bianco"]],
		"strati": [[1.0, "mantello"], [0.54, "magma"], [0.49, "nucleo_liquido"]]},
	"Giove": {"famiglia": "corpo", "pianeta": true, "raggio": 11.22, "pelle": "gigante", "fasce": true,
		"strati": [[1.0, "idrogeno_ed_elio"], [0.85, "idrogeno_metallico"], [0.4, "nucleo_diluito"]]},
	"Saturno": {"famiglia": "corpo", "pianeta": true, "raggio": 9.46, "pelle": "saturniano", "fasce": true,
		"assi": Vector3(1.0, 0.9, 1.0), "anelli": "Saturno",
		"strati": [[1.0, "idrogeno_ed_elio"], [0.75, "idrogeno_metallico"], [0.59, "nucleo_diluito"]]},
	"Urano": {"famiglia": "corpo", "pianeta": true, "raggio": 4.01, "pelle": "urano",
		"strati": [[1.0, "idrogeno_ed_elio"], [0.79, "ghiacci_fluidi"], [0.25, "mantello"]]},
	"Nettuno": {"famiglia": "corpo", "pianeta": true, "raggio": 3.89, "pelle": "nettuno",
		"strati": [[1.0, "idrogeno_ed_elio"], [0.8, "ghiacci_fluidi"], [0.25, "mantello"]]},
	"Theia": {"famiglia": "corpo", "pianeta": true, "raggio": 0.53, "pelle": "roccia_scura",
		"strati": [[1.0, "mantello"], [0.5, "nucleo_di_ferro"]]},
	"Luna": {"famiglia": "corpo", "pianeta": true, "raggio": 0.273, "pelle": "luna",
		"strati": [[1.0, "mantello"], [0.19, "nucleo_liquido"], [0.138, "nucleo_di_ferro"]]},
	"Cerere": {"famiglia": "corpo", "pianeta": true, "raggio": 0.0737, "pelle": "cerere",
		"assi": Vector3(1.0, 0.93, 1.0), "zone": [[20.0, 112.0, 7.0, "sale"]],
		"strati": [[1.0, "ghiaccio_e_sali"], [0.915, "mantello"]]},
	"Plutone": {"famiglia": "corpo", "pianeta": true, "raggio": 0.187, "pelle": "plutone",
		"zone": [[15.0, 112.0, 30.0, "cuore"]],
		"strati": [[1.0, "ghiaccio"], [0.72, "mantello"]]},
	"Haumea": {"famiglia": "corpo", "pianeta": true, "raggio": 0.182, "pelle": "haumea",
		"assi": Vector3(1.0, 0.44, 0.73),
		"strati": [[1.0, "ghiaccio"], [0.85, "mantello"]]},
	"Makemake": {"famiglia": "corpo", "pianeta": true, "raggio": 0.115, "pelle": "makemake",
		"strati": [[1.0, "ghiaccio"], [0.7, "mantello"]]},
	"Eris": {"famiglia": "corpo", "pianeta": true, "raggio": 0.183, "pelle": "eris",
		"strati": [[1.0, "ghiaccio"], [0.8, "mantello"]]},
	"Ganimede": {"famiglia": "corpo", "pianeta": true, "raggio": 0.413, "pelle": "ganimede",
		"strati": [[1.0, "ghiaccio"], [0.943, "acqua"], [0.905, "ghiaccio"], [0.665, "mantello"], [0.24, "nucleo_di_ferro"]]},
	"Titano": {"famiglia": "corpo", "pianeta": true, "raggio": 0.404, "pelle": "titano",
		"strati": [[1.0, "ghiaccio"], [0.98, "acqua"], [0.9, "ghiaccio"], [0.8, "mantello"]]},
	"Encelado": {"famiglia": "corpo", "pianeta": true, "raggio": 0.0392, "pelle": "encelado",
		"getti": true,
		"strati": [[1.0, "ghiaccio"], [0.909, "acqua"], [0.76, "mantello"]]},
	"Europa": {"famiglia": "corpo", "pianeta": true, "raggio": 0.245, "pelle": "europa",
		"strati": [[1.0, "ghiaccio"], [0.981, "acqua"], [0.92, "mantello"], [0.334, "nucleo_di_ferro"]]},
	"Io": {"famiglia": "corpo", "pianeta": true, "raggio": 0.286, "pelle": "io",
		"strati": [[1.0, "mantello"], [0.52, "nucleo_di_ferro"]]},
	"Tritone": {"famiglia": "corpo", "pianeta": true, "raggio": 0.212, "pelle": "tritone",
		"strati": [[1.0, "ghiaccio"], [0.7, "mantello"]]},
	"Fascia degli asteroidi": {"famiglia": "anello_e_disco", "tipo": "fascia", "fascia": "asteroidi"},
	"Fascia di Kuiper": {"famiglia": "anello_e_disco", "tipo": "fascia", "fascia": "kuiper"},
	"Anelli di Saturno": {"famiglia": "anello_e_disco", "tipo": "anelli", "attorno_a": "Saturno"},
	"Anelli di Urano": {"famiglia": "anello_e_disco", "tipo": "anelli", "attorno_a": "Urano"},
	"Anelli di Nettuno": {"famiglia": "anello_e_disco", "tipo": "anelli", "attorno_a": "Nettuno"},
	"Anelli di Giove": {"famiglia": "anello_e_disco", "tipo": "anelli", "attorno_a": "Giove"},
	"Nube di Oort": {"famiglia": "guscio", "tipo": "nube_di_oort"},
	"Eliosfera": {"famiglia": "guscio", "tipo": "eliosfera"},
	"Solidi più antichi": {"famiglia": "sciame", "tipo": "solidi_antichi"},
	"Comete": {"famiglia": "proprio", "disegno": "comete"},
	"Sciame di meteore": {"famiglia": "proprio", "disegno": "sciame_di_meteore"},
}

## Le misure del Sistema Solare che danno le proporzioni delle immagini, dai fatti dello strato 2 e delle immagini. Le
## distanze dal Sole sono in unita astronomiche, gli anelli in km dal centro del loro pianeta, i raggi dei pianeti in km.
const MISURE_DEL_SISTEMA_SOLARE := {
	# Le distanze medie dei pianeti (F-COS-1547), per le orbite delle fasce e dell'eliosfera.
	"orbite": {"Mercurio": 0.39, "Venere": 0.72, "Terra": 1.0, "Marte": 1.52, "Giove": 5.2, "Saturno": 9.58,
		"Urano": 19.2, "Nettuno": 30.1},
	# La fascia degli asteroidi (strato 2) e le lacune di Kirkwood, alle risonanze 3:1, 5:2, 7:3 e 2:1 con Giove: le
	# distanze sono un conto con la terza legge di Keplero (Deduzione).
	"fascia_degli_asteroidi": [2.1, 3.3],
	"lacune_di_kirkwood": [2.5, 2.82, 2.96, 3.28],
	# La fascia di Kuiper (strato 2) e la sua parte classica fredda, la piu fitta e la piu rossa.
	"fascia_di_kuiper": [30.0, 50.0],
	"fascia_classica": [42.0, 48.0],
	# La nube di Oort dei modelli (strato 2): la parte interna, fino a circa 10.000 unita astronomiche, un disco
	# schiacciato verso il piano dei pianeti, e la esterna, quasi tonda.
	"nube_di_oort": [2000.0, 100000.0],
	"nube_interna": 10000.0,
	# L'eliosfera: lo shock di terminazione e l'eliopausa dove le hanno passate le due Voyager (94 e 84, e circa 122 e
	# 119 unita astronomiche), in media.
	"shock_di_terminazione": 89.0,
	"eliopausa": 120.0,
	# I raggi dei pianeti degli anelli, all'equatore (meta dei diametri dello strato 2).
	"raggi_dei_pianeti": {"Giove": 71492.0, "Saturno": 60268.0, "Urano": 25559.0, "Nettuno": 24764.0},
	# Gli anelli, ognuno [da, a, tono] in km dal centro del pianeta, dalle schede degli anelli della NASA; il tono e quanto
	# e chiaro, da 0 a 1, dall'albedo e dallo spessore ottico. Un quarto numero e lo spessore in km, per gli anelli di
	# polvere di Giove, che sono nubi spesse. Mancano i due anelli di polvere piu esterni di Urano, quasi trasparenti, e
	# l'estensione dell'anello di Tebe: Licenza, perche gli anelli che si vedono restino grandi.
	"anelli": {
		"Saturno": [[66900.0, 74510.0, 0.15], [74658.0, 91975.0, 0.4], [91975.0, 117507.0, 1.0],
			[122340.0, 136780.0, 0.8], [139826.0, 139900.0, 0.6]],
		"Urano": [[41837.0, 41840.0, 0.5], [42234.0, 42237.0, 0.5], [42571.0, 42574.0, 0.5], [44718.0, 44725.0, 0.6],
			[45661.0, 45669.0, 0.6], [47176.0, 47178.0, 0.45], [47627.0, 47630.0, 0.5], [48300.0, 48305.0, 0.6],
			[50024.0, 50026.0, 0.4], [51120.0, 51178.0, 1.0]],
		"Nettuno": [[40900.0, 42900.0, 0.3], [53200.0, 53300.0, 0.6], [53300.0, 57100.0, 0.15], [57150.0, 57250.0, 0.45],
			[62926.0, 62941.0, 0.7]],
		"Giove": [[89400.0, 123000.0, 0.35, 10000.0], [123000.0, 128940.0, 1.0], [128940.0, 181350.0, 0.4, 2600.0],
			[181350.0, 221900.0, 0.3, 8800.0]],
	},
	# Gli archi dell'anello Adams di Nettuno, ognuno [da, a] in gradi: lunghi da 1 a 10 gradi, tutti entro circa 40 gradi,
	# come li ha visti la Voyager 2 (Fraternite circa 9,6 gradi). Dove stanno sull'anello lo sceglie il gioco.
	"archi_di_adams": [[10.0, 19.6], [22.0, 25.0], [26.5, 29.5], [35.0, 39.0], [46.0, 47.0]],
}

## Come si disegnano le voci del Sistema Solare: "confronto" dice che cosa sta accanto ai corpi piu piccoli della Terra
## ("terra": la Terra nella stessa scala, anche quando il corpo diventa un puntino; "piccolo": la Luna accanto ai corpi
## piu grandi di lei, niente sotto; "solo": niente, come il Pianeta terrestre); "anelli_nel_pianeta" se Saturno ha i suoi
## anelli anche nella sua voce; "sciame" il disegno dello Sciame di meteore ("radiante" come a schermo, R-COS-1367, o
## "scia", la Terra nella scia della cometa). Le scelte sono di design: la Terra accanto a tutti, per ora; Saturno con gli
## anelli, "Fedele ai dati"; lo Sciame dal radiante, "Come a schermo". Le altre restano per confrontare nella galleria.
const COME_SI_DISEGNA_IL_SISTEMA_SOLARE := {"confronto": "terra", "anelli_nel_pianeta": true, "sciame": "radiante"}

## Le forme delle 14 voci dell'album Ragnatela cosmica (sessione scaletta-passo-9b-14, A-COS-191), nelle famiglie di
## R-COS-1300: la luce piu antica e la bolla che si svuota in "guscio"; la galassia tonda, il nodo che brilla, il nostro
## gruppo e le due galassie diventate una in "sciame"; il disco di stelle e il disco spento in "disco_di_galassia", come la
## Galassia intera; il ponte di materia, il gas dei filamenti, il nodo verso cui cadiamo, il nostro bacino e i due nodi che
## si attraversano nella famiglia nuova "rete"; lo Scontro tra nodi un disegno proprio. Le misure vengono da
## MISURE_DELLA_RAGNATELA, cioe dai dati dello strato 2 (docs/cosmo/02-fatti-strato-2-capitolo-7.md).
const FORME_DELLA_RAGNATELA := {
	"Fondo cosmico": {"famiglia": "guscio", "tipo": "luce_piu_antica"},
	"Filamento": {"famiglia": "rete", "tipo": "filamento"},
	"Vuoto": {"famiglia": "guscio", "tipo": "bolla_che_si_svuota"},
	"Gruppo Locale": {"famiglia": "sciame", "tipo": "nostro_gruppo"},
	"Galassia a disco": {"famiglia": "disco_di_galassia", "parte": "intera"},
	"Galassia ellittica": {"famiglia": "sciame", "tipo": "galassia_tonda"},
	"Ammasso di galassie": {"famiglia": "sciame", "tipo": "nodo_che_brilla"},
	"Galassia a disco spogliata del gas": {"famiglia": "disco_di_galassia", "parte": "spenta"},
	"Gas diffuso tra le galassie": {"famiglia": "rete", "tipo": "gas_dei_filamenti"},
	"Grande Attrattore": {"famiglia": "rete", "tipo": "grande_attrattore"},
	"Laniakea": {"famiglia": "rete", "tipo": "laniakea"},
	"Ammasso in collisione": {"famiglia": "rete", "tipo": "ammasso_in_collisione"},
	"Galassia nata dalla fusione": {"famiglia": "sciame", "tipo": "due_galassie_una"},
	"Scontro tra ammassi": {"famiglia": "proprio", "disegno": "scontro_tra_nodi"},
}

## Le misure della ragnatela che danno le proporzioni delle immagini, dai fatti dello strato 2 del capitolo 7. Le
## lunghezze sono in milioni di anni luce.
const MISURE_DELLA_RAGNATELA := {
	# Un filamento lungo 50 h^-1 Mpc e largo meno di 5 (Cautun e altri 2014): circa 240 e 20 milioni di anni luce.
	"lunghezza_del_filamento": 240.0,
	"spessore_del_filamento": 20.0,
	# Le macchie del fondo cosmico, in gradi: la scala del primo picco, 0,6 gradi (Planck 2018).
	"macchie_del_fondo": 0.6,
	# Il raggio del gruppo, 1.060 kiloparsec (McConnachie 2012), e la galassia vicina a 770 (van der Marel 2012).
	"raggio_del_gruppo": 3.46,
	"distanza_della_galassia_vicina": 2.5,
	# Il disco di stelle della Galassia, largo circa 100.000 anni luce (F-COS-142); la galassia vicina, piu grande,
	# il doppio delle stelle (strato 2), e disegnata una volta e mezza (Licenza).
	"raggio_della_galassia": 0.05,
	"raggio_della_galassia_vicina": 0.075,
	# Quanto sono ingrandite le due galassie grandi nel nostro gruppo: in scala vera sarebbero due puntini (Licenza).
	"galassie_del_gruppo": 10.0,
	# Una ellittica E3: le ellittiche senza nucleo sono circa E3 (Kormendy e altri 2009), b/a = 0,7.
	"schiacciamento_della_tonda": 0.3,
	# La coda della galassia spogliata, in raggi del disco: nella luce dell'idrogeno ESO 137-001 ha una coda di 40
	# kiloparsec, piu di due volte e mezza il raggio del disco; il riquadro la accorcia (Licenza).
	"coda_sul_disco": 1.6,
	# L'ammasso in collisione: i due centri della massa a 0,72 megaparsec (Clowe e altri 2006), e l'alone del grande
	# disegnato con un raggio di 250 kiloparsec, dove le lenti misurano la sua massa (Bradac e altri 2006); il piccolo e
	# la meta, come a schermo (R-COS-1395): con le masse 10 a 1 dei modelli il raggio e circa la meta (Deduzione).
	"distanza_dei_due_ammassi": 2.35,
	"raggio_dell_alone_grande": 0.82,
	"alone_piccolo_sul_grande": 0.5,
	# Dove sta la Galassia sul bordo del bacino: vicino al bordo (Tully e altri 2014); il punto lo sceglie il gioco.
	"angolo_della_casa": 200.0,
}

## Come si disegnano le voci della Ragnatela: "coda" il colore della coda del disco spento ("rosa" l'idrogeno acceso,
## "azzurra" il gas dei raggi X); "fondo" la luce piu antica ("sfera" aperta davanti con la Galassia al centro, "mappa"
## la mappa ovale di tutto il cielo, come le immagini di Planck); "gruppo" la misura delle due galassie grandi nel nostro
## gruppo ("ingrandite" o "in_scala").
const COME_SI_DISEGNA_LA_RAGNATELA := {"coda": "rosa", "fondo": "sfera", "gruppo": "ingrandite"}

## Il numero di massa piu grande tra i nuclei disegnati: il nucleo che lo ha riempie il suo riquadro, e gli altri
## sono piu piccoli quanto lo sono in natura (R-COS-1302, scelta di design).
const MASSA_PIU_GRANDE := 244


## La forma della voce di un album ({} se non ce l'ha ancora). Un isotopo ("Carbonio-12", il "Deuterio") e un
## nucleo con i suoi protoni e neutroni.
static func della_voce(nome: String) -> Dictionary:
	if FORME_DEI_DESTINI.has(nome):
		return FORME_DEI_DESTINI[nome]
	if FORME_DEI_DESTINI_DEI_CAPITOLI_1_3.has(nome):
		var d: Dictionary = FORME_DEI_DESTINI_DEI_CAPITOLI_1_3[nome].duplicate()
		d.merge(COME_SI_DISEGNANO_I_DESTINI)
		return d
	for forme in [FORME_DEL_FINALE, FORME_DEGLI_EVENTI]:
		if forme.has(nome):
			var f: Dictionary = forme[nome].duplicate()
			f.merge(COME_SI_DISEGNANO_IL_FINALE_E_GLI_EVENTI)
			return f
	if FORME_DELLA_GALASSIA.has(nome):
		return FORME_DELLA_GALASSIA[nome]
	if FORME_DELLA_RAGNATELA.has(nome):
		var f: Dictionary = FORME_DELLA_RAGNATELA[nome].duplicate()
		f.merge(COME_SI_DISEGNA_LA_RAGNATELA)
		return f
	if FORME_DEI_PIANETI.has(nome):
		var f: Dictionary = FORME_DEI_PIANETI[nome].duplicate()
		if f.get("pianeta", false):
			f.merge(COME_SI_DISEGNANO_I_PIANETI)
		return f
	if FORME_DEL_SISTEMA_SOLARE.has(nome):
		var f: Dictionary = FORME_DEL_SISTEMA_SOLARE[nome].duplicate()
		f.merge(COME_SI_DISEGNA_IL_SISTEMA_SOLARE)
		if f.get("pianeta", false):
			f.merge(COME_SI_DISEGNANO_I_PIANETI)
		return f
	# Un isotopo, "Carbonio-12" o "Deuterio": il nucleo con i suoi protoni e neutroni, letti da Nomi.
	var pm := Nomi.protoni_e_massa(nome)
	if not pm.is_empty() and pm[1] >= pm[0]:
		return nucleo(pm[0], pm[1] - pm[0])
	return {}


## La forma di un elemento della Tavola: il nucleo del suo isotopo di MASSA_DEL_NUCLEO ({} se non lo ha).
static func dell_elemento(elemento: String) -> Dictionary:
	if not MASSA_DEL_NUCLEO.has(elemento):
		return {}
	var z := Nomi.protoni(elemento)
	return nucleo(z, MASSA_DEL_NUCLEO[elemento] - z)


static func nucleo(protoni: int, neutroni: int) -> Dictionary:
	return {"famiglia": "nucleo", "protoni": protoni, "neutroni": neutroni}
