class_name FormeDelleVoci
extends RefCounted
## La forma dell'immagine di una voce d'album, nello strato 1 della scheda (R-GEN-153): la famiglia di forme e
## i suoi numeri. L'immagine la costruisce la vista (vista/immagine_della_voce.gd) da questi numeri, in codice,
## come la stella: niente file di modelli, niente immagini salvate (R-GEN-407, Proposta, scelta di design). Le
## famiglie del Cosmo sono in R-COS-2359. Qui ci sono solo dati, senza schermo (R-GEN-327).
##
## Le famiglie: "nucleo" (protoni e neutroni), "destino" (i Destini stellari), "corpo" (pianeti, lune, il Sole), "sistema"
## (dischi, fasce, comete) e "galassia" (la Galassia e la ragnatela). Una voce che non ha la sua forma non ha l'immagine
## (R-GEN-356).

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

## Le voci di Destini stellari, ognuna con il suo disegno in immagini_dei_destini.gd: corpi interi a facce piccole, come la
## stella della Run, e gas a veli e grani (R-COS-2360).
const FORME_DEI_DESTINI := {
	"Stella di neutroni": {"famiglia": "destino", "disegno": "neutroni"},
	"Pulsar": {"famiglia": "destino", "disegno": "pulsar"},
	"Magnetar": {"famiglia": "destino", "disegno": "magnetar"},
	"Buco nero stellare": {"famiglia": "destino", "disegno": "pozzo"},
	"Resto di supernova": {"famiglia": "destino", "disegno": "resto"},
	"Grumo di gas in caduta": {"famiglia": "destino", "disegno": "grumo"},
	"Nana bruna": {"famiglia": "destino", "disegno": "bruna"},
	"Nana rossa": {"famiglia": "destino", "disegno": "rossa"},
	"Brillamento di nana rossa": {"famiglia": "destino", "disegno": "sfuriata"},
	"Nana bianca di carbonio e ossigeno": {"famiglia": "destino", "disegno": "brace_di_carbonio"},
	"Nana bianca di ossigeno, neon e magnesio": {"famiglia": "destino", "disegno": "brace_di_ossigeno"},
	"Nana bianca di elio": {"famiglia": "destino", "disegno": "brace_di_elio"},
	"Nana nera": {"famiglia": "destino", "disegno": "brace_spenta"},
	"Nebulosa planetaria": {"famiglia": "destino", "disegno": "velo"},
	"Collasso diretto, senza supernova": {"famiglia": "destino", "disegno": "pozzo_muto"},
	"Buco nero che evapora": {"famiglia": "destino", "disegno": "evapora"},
	"Nova": {"famiglia": "destino", "disegno": "nova"},
	"Supernova di tipo Ia": {"famiglia": "destino", "disegno": "esplode"},
	"Kilonova": {"famiglia": "destino", "disegno": "kilonova"},
	"Binaria a raggi X": {"famiglia": "destino", "disegno": "binaria"},
	"Supernova magnetorotazionale": {"famiglia": "destino", "disegno": "magnetorotazionale"},
	"Lampo gamma e onda gravitazionale": {"famiglia": "destino", "disegno": "lampo"},
}

## Le 18 voci dell'album Galassia (da R-COS-2361 a R-COS-1329), ognuna con il suo disegno in immagini_delle_galassie.gd. Le
## misure vengono da MISURE_DELLA_GALASSIA, cioe dai dati dello strato 2 (docs/cosmo/02-fatti-strato-2-capitolo-4.md).
const FORME_DELLA_GALASSIA := {
	"Disco spesso": {"famiglia": "galassia", "disegno": "disco_spesso"},
	"Disco sottile": {"famiglia": "galassia", "disegno": "disco_sottile"},
	"Barra centrale": {"famiglia": "galassia", "disegno": "barra"},
	"Bracci a spirale": {"famiglia": "galassia", "disegno": "bracci_a_spirale"},
	"Stelle di Popolazione III": {"famiglia": "galassia", "disegno": "popolazione_iii"},
	"Stelle di Popolazione II": {"famiglia": "galassia", "disegno": "popolazione_ii"},
	"Stelle di Popolazione I": {"famiglia": "galassia", "disegno": "popolazione_i"},
	"Prime galassie": {"famiglia": "galassia", "disegno": "prime_galassie"},
	"Ammasso globulare": {"famiglia": "galassia", "disegno": "ammasso_globulare"},
	"Ammasso aperto": {"famiglia": "galassia", "disegno": "ammasso_aperto"},
	"Alone stellare": {"famiglia": "galassia", "disegno": "alone_stellare"},
	"Galassia nana satellite": {"famiglia": "galassia", "disegno": "nana_satellite"},
	"Nube molecolare": {"famiglia": "galassia", "disegno": "nube_molecolare"},
	"Alone di materia oscura": {"famiglia": "galassia", "disegno": "alone_oscuro"},
	"Bolle di Fermi": {"famiglia": "galassia", "disegno": "bolle_di_fermi"},
	"Buco nero supermassiccio centrale": {"famiglia": "galassia", "disegno": "buco_nero_centrale"},
	"Galassia nana in arrivo": {"famiglia": "galassia", "disegno": "nana_in_arrivo"},
	"Fusione con una galassia nana": {"famiglia": "galassia", "disegno": "fusione"},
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

## Le 14 voci dell'album Pianeti (R-COS-2364, R-COS-1346). Un corpo (immagini_dei_corpi.gd) ha "raggio", in raggi terrestri,
## dai dati dello strato 2 (docs/cosmo/02-fatti-strato-2-capitolo-5.md), "pelle", i suoi colori, "disegno", come sono messi,
## e "con", cio che lo accompagna. Il raggio del pianeta della pulsar e di quello errante non si conosce: Licenza di
## R-COS-2364. Gli altri sono in immagini_dei_sistemi.gd.
const FORME_DEI_PIANETI := {
	"Disco protoplanetario": {"famiglia": "sistema", "disegno": "protoplanetario"},
	"Disco di detriti": {"famiglia": "sistema", "disegno": "detriti"},
	"Collisione nel disco di detriti": {"famiglia": "sistema", "disegno": "collisione"},
	"Pianeta terrestre": {"famiglia": "corpo", "moto": "terrestre", "raggio": 1.0, "pelle": "roccia", "crateri": 26},
	"Super-Terra": {"famiglia": "corpo", "moto": "super_terra", "raggio": 1.5, "pelle": "roccia_scura", "crateri": 12},
	"Mini-Nettuno": {"famiglia": "corpo", "moto": "mini_nettuno", "raggio": 2.4, "pelle": "mini_nettuno", "disegno": "fasce"},
	"Nettuniano": {"famiglia": "corpo", "moto": "nettuniano", "raggio": 3.9, "pelle": "nettuniano", "disegno": "fasce"},
	"Gigante gassoso": {"famiglia": "corpo", "moto": "gigante", "raggio": 11.2, "pelle": "gigante", "disegno": "fasce"},
	"Giove caldo": {"famiglia": "corpo", "moto": "giove_caldo", "raggio": 21.3, "pelle": "giove_caldo", "disegno": "caldo"},
	"Pianeta di lava": {"famiglia": "corpo", "moto": "lava", "raggio": 1.88, "pelle": "roccia_scura", "disegno": "lava"},
	"Mondo oceanico": {"famiglia": "corpo", "moto": "oceanico", "raggio": 1.97, "pelle": "oceano", "nuvole": 0.62},
	"Pianeta attorno a due stelle": {"famiglia": "corpo", "moto": "due_stelle", "raggio": 8.45, "pelle": "saturniano", "disegno": "fasce", "con": "due_stelle"},
	"Pianeta attorno a una pulsar": {"famiglia": "corpo", "moto": "della_pulsar", "raggio": 1.5, "pelle": "roccia_grigia", "crateri": 16, "con": "pulsar"},
	"Pianeta errante": {"famiglia": "corpo", "moto": "errante", "raggio": 1.0, "pelle": "errante", "crateri": 18},
}

## Le misure dei dischi e dei sistemi dei pianeti, dai fatti dello strato 2 (docs/cosmo/02-fatti-strato-2-capitolo-5.md).
## Le distanze sono in unita astronomiche; la vista le porta nel riquadro.
const MISURE_DEI_PIANETI := {
	# Il disco giovane come HL Tau: i solchi tra gli anelli (F-COS-1533), e il raggio della polvere.
	"solchi": [13.2, 32.3, 42.0, 50.0, 64.2, 73.7, 91.0],
	"raggio_della_polvere": 100.0,
	# La fascia di detriti come quella di Fomalhaut: il semiasse, la larghezza, quanto e allungata (F-COS-1535, F-COS-1482).
	"raggio_della_fascia": 140.7,
	"larghezza_della_fascia": 13.5,
	"eccentricita_della_fascia": 0.12,
}

## Le 33 voci dell'album Sistema Solare (da R-COS-2365, e R-COS-2481), come quelle dei Pianeti: "raggio" e la meta del
## diametro dello strato 2 (docs/cosmo/02-fatti-strato-2-capitolo-6.md) diviso 6.371 km; "assi" stira la sfera dove il corpo
## non e tondo; "zone" sono le macchie che si riconoscono, ognuna [latitudine, longitudine da dove si guarda, raggio in
## gradi, pelle]. I colori e le forme vengono dai fatti delle immagini (da F-COS-1699 a F-COS-1736).
const FORME_DEL_SISTEMA_SOLARE := {
	"Sole": {"famiglia": "corpo", "moto": "sole", "raggio": 109.0, "pelle": "sole", "con": "fiamme"},
	"Mercurio": {"famiglia": "corpo", "moto": "mercurio", "raggio": 0.383, "pelle": "mercurio", "crateri": 28},
	"Venere": {"famiglia": "corpo", "moto": "venere", "raggio": 0.95, "pelle": "venere", "disegno": "fasce"},
	"Terra": {"famiglia": "corpo", "moto": "terra", "raggio": 1.0, "pelle": "terra", "disegno": "terra", "nuvole": 0.7},
	"Marte": {"famiglia": "corpo", "moto": "marte", "raggio": 0.533, "pelle": "marte", "crateri": 8, "zone": [[85.0, 0.0, 26.0, "ghiaccio_bianco"]]},
	"Giove": {"famiglia": "corpo", "moto": "giove", "raggio": 11.22, "pelle": "gigante", "disegno": "fasce", "zone": [[-22.0, 28.0, 15.0, "macchia_rossa"]]},
	"Saturno": {"famiglia": "corpo", "moto": "saturno", "raggio": 9.46, "pelle": "saturniano", "disegno": "fasce", "assi": Vector3(1.0, 0.9, 1.0), "con": "anelli",
		"attorno_a": "Saturno"},
	"Urano": {"famiglia": "corpo", "moto": "urano", "raggio": 4.01, "pelle": "urano", "disegno": "fasce"},
	"Nettuno": {"famiglia": "corpo", "moto": "nettuno", "raggio": 3.89, "pelle": "nettuno", "disegno": "fasce"},
	"Theia": {"famiglia": "corpo", "moto": "theia", "raggio": 0.53, "pelle": "roccia_scura", "crateri": 20},
	"Luna": {"famiglia": "corpo", "moto": "luna", "raggio": 0.273, "pelle": "luna", "crateri": 28},
	"Cerere": {"famiglia": "corpo", "moto": "cerere", "raggio": 0.0737, "pelle": "cerere", "crateri": 28, "assi": Vector3(1.0, 0.93, 1.0),
		"zone": [[20.0, 15.0, 7.0, "sale"]]},
	"Plutone": {"famiglia": "corpo", "moto": "plutone", "raggio": 0.187, "pelle": "plutone", "zone": [[2.0, 12.0, 34.0, "cuore"]]},
	"Haumea": {"famiglia": "corpo", "moto": "haumea", "raggio": 0.182, "pelle": "haumea", "assi": Vector3(1.0, 0.44, 0.73), "crateri": 8},
	"Makemake": {"famiglia": "corpo", "moto": "makemake", "raggio": 0.115, "pelle": "makemake"},
	"Eris": {"famiglia": "corpo", "moto": "eris", "raggio": 0.183, "pelle": "eris", "crateri": 6},
	"Ganimede": {"famiglia": "corpo", "moto": "ganimede", "raggio": 0.413, "pelle": "ganimede", "crateri": 18},
	"Titano": {"famiglia": "corpo", "moto": "titano", "raggio": 0.404, "pelle": "titano", "disegno": "fasce"},
	"Encelado": {"famiglia": "corpo", "moto": "encelado", "raggio": 0.0392, "pelle": "encelado", "disegno": "crepe", "crepa": Color("#9db8dc"), "con": "getti"},
	"Europa": {"famiglia": "corpo", "moto": "europa", "raggio": 0.245, "pelle": "europa", "disegno": "crepe", "crepa": Color("#a8603c")},
	"Io": {"famiglia": "corpo", "moto": "io", "raggio": 0.286, "pelle": "io"},
	"Tritone": {"famiglia": "corpo", "moto": "tritone", "raggio": 0.212, "pelle": "tritone", "crateri": 6},
	"Fascia degli asteroidi": {"famiglia": "sistema", "disegno": "asteroidi"},
	"Fascia di Kuiper": {"famiglia": "sistema", "disegno": "kuiper"},
	"Anelli di Saturno": {"famiglia": "corpo", "moto": "anelli_di_saturno", "raggio": 9.46, "pelle": "saturniano", "disegno": "fasce", "con": "anelli", "attorno_a": "Saturno", "assi": Vector3(1.0, 0.9, 1.0)},
	"Anelli di Urano": {"famiglia": "corpo", "moto": "anelli_di_urano", "raggio": 4.01, "pelle": "urano", "disegno": "fasce", "con": "anelli", "attorno_a": "Urano"},
	"Anelli di Nettuno": {"famiglia": "corpo", "moto": "anelli_di_nettuno", "raggio": 3.89, "pelle": "nettuno", "disegno": "fasce", "con": "anelli", "attorno_a": "Nettuno"},
	"Anelli di Giove": {"famiglia": "corpo", "moto": "anelli_di_giove", "raggio": 11.22, "pelle": "gigante", "disegno": "fasce", "con": "anelli", "attorno_a": "Giove"},
	"Nube di Oort": {"famiglia": "sistema", "disegno": "nube_di_oort"},
	"Eliosfera": {"famiglia": "sistema", "disegno": "eliosfera"},
	"Solidi più antichi": {"famiglia": "sistema", "disegno": "solidi_antichi"},
	"Comete": {"famiglia": "sistema", "disegno": "comete"},
	"Sciame di meteore": {"famiglia": "sistema", "disegno": "sciame_di_meteore"},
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
	# Quanto e larga meta di una lacuna nel disegno (Licenza).
	"mezza_lacuna": 0.03,
	# La fascia di Kuiper (strato 2) e la sua parte classica fredda, la piu fitta e la piu rossa.
	"fascia_di_kuiper": [30.0, 50.0],
	"fascia_classica": [42.0, 48.0],
	# I plutini, alla distanza media di Plutone, nella risonanza 3:2 con Nettuno.
	"plutini": 39.5,
	# La nube di Oort dei modelli (strato 2): la parte interna, fino a circa 10.000 unita astronomiche, un disco
	# schiacciato verso il piano dei pianeti, e la esterna, quasi tonda.
	"nube_di_oort": [2000.0, 100000.0],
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

## Le 14 voci dell'album Ragnatela cosmica, anche loro in immagini_delle_galassie.gd. Le misure vengono da
## MISURE_DELLA_RAGNATELA, cioe dai dati dello strato 2 (docs/cosmo/02-fatti-strato-2-capitolo-7.md).
const FORME_DELLA_RAGNATELA := {
	"Fondo cosmico": {"famiglia": "galassia", "disegno": "luce_piu_antica"},
	"Filamento": {"famiglia": "galassia", "disegno": "filamento"},
	"Vuoto": {"famiglia": "galassia", "disegno": "bolla_che_si_svuota"},
	"Gruppo Locale": {"famiglia": "galassia", "disegno": "nostro_gruppo"},
	"Galassia a disco": {"famiglia": "galassia", "disegno": "intera"},
	"Galassia ellittica": {"famiglia": "galassia", "disegno": "galassia_tonda"},
	"Ammasso di galassie": {"famiglia": "galassia", "disegno": "nodo_che_brilla"},
	"Galassia a disco spogliata del gas": {"famiglia": "galassia", "disegno": "spogliata"},
	"Gas diffuso tra le galassie": {"famiglia": "galassia", "disegno": "gas_dei_filamenti"},
	"Grande Attrattore": {"famiglia": "galassia", "disegno": "grande_attrattore"},
	"Laniakea": {"famiglia": "galassia", "disegno": "laniakea"},
	"Ammasso in collisione": {"famiglia": "galassia", "disegno": "ammasso_in_collisione"},
	"Galassia nata dalla fusione": {"famiglia": "galassia", "disegno": "due_galassie_una"},
	"Scontro tra ammassi": {"famiglia": "galassia", "disegno": "scontro_tra_nodi"},
}

## Le misure della ragnatela che danno le proporzioni delle immagini, dai fatti dello strato 2 del capitolo 7.
const MISURE_DELLA_RAGNATELA := {
	# Una ellittica E3: le ellittiche senza nucleo sono circa E3 (Kormendy e altri 2009), b/a = 0,7.
	"schiacciamento_della_tonda": 0.3,
	# L'ammasso in collisione: l'alone del piccolo e la meta di quello del grande, come il primo disegno a schermo
	# (R-COS-1395): con le masse 10 a 1 dei modelli il raggio e circa la meta (Deduzione).
	"alone_piccolo_sul_grande": 0.5,
	# Dove sta la Galassia sul bordo del bacino: vicino al bordo (Tully e altri 2014); il punto lo sceglie il gioco.
	"angolo_della_casa": 200.0,
}

## La forma della voce di un album ({} se non ce l'ha ancora). Un isotopo ("Carbonio-12", il "Deuterio") e un
## nucleo con i suoi protoni e neutroni.
static func della_voce(nome: String) -> Dictionary:
	for forme: Dictionary in [FORME_DEI_DESTINI, FORME_DEI_PIANETI, FORME_DEL_SISTEMA_SOLARE, FORME_DELLA_GALASSIA, FORME_DELLA_RAGNATELA]:
		if forme.has(nome):
			return forme[nome]
	if nome == "Raggio cosmico":
		return {"famiglia": "sistema", "disegno": "raggio_cosmico"}
	# Un isotopo, "Carbonio-12" o "Deuterio": il nucleo con i suoi protoni e neutroni, letti da Nomi.
	var pm := Nomi.protoni_e_massa(nome)
	if not pm.is_empty() and pm[1] >= pm[0]:
		return nucleo(pm[0], pm[1] - pm[0])
	return {}

## La forma di un elemento della Tavola: il nucleo del suo isotopo di MASSA_DEL_NUCLEO ({} se non lo ha). "elemento" serve
## solo al moto (StorieDeiNuclei): la figura e la stessa.
static func dell_elemento(elemento: String) -> Dictionary:
	if not MASSA_DEL_NUCLEO.has(elemento):
		return {}
	var z := Nomi.protoni(elemento)
	return nucleo(z, MASSA_DEL_NUCLEO[elemento] - z).merged({"elemento": elemento})


static func nucleo(protoni: int, neutroni: int) -> Dictionary:
	return {"famiglia": "nucleo", "protoni": protoni, "neutroni": neutroni}
