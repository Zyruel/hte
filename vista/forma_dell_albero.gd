class_name FormaDellAlbero
extends RefCounted
## La forma dell'albero degli elementi come una discesa dentro la stella (prompt 138, R-COS-1925): dove sta ogni nodo e da
## dove passano i legami. Si scorre solo in verticale; in alto l'Idrogeno, sotto uno strato dopo l'altro fino al ferro, poi
## la stella che si apre e le zone dei capitoli (zone_dell_albero.gd).
##
## Le posizioni e le strade sono la tabella del disegno scelto, largo 360 punti: nel gioco, largo 720, si raddoppiano
## (R-COS-2089). Qui restano scritte nelle unita del disegno, cosi si confrontano a occhio con lui; le funzioni rendono
## punti della discesa, cioe del gioco, con lo zero in alto a sinistra. La posizione di un nodo non cambia quando ne
## compaiono altri (R-COS-1938).
##
## I legami sono quelli della tabella dei nodi (R-COS-1438): la forma decide solo da dove passano. Un nodo vicino al
## genitore ha una galleria, una curva sola (o scritta a mano dove quella passerebbe sopra un altro nodo); un nodo lontano, o che a un livello ne chiede un altro, un filone, una
## corrente disegnata a mano (R-COS-1933, R-COS-1934); due nodi si staccano dal filone del loro genitore.
## Licenza: i filoni sono un disegno, e la materia non viaggia in correnti continue da un oggetto all'altro.

## Quanti punti della discesa fa un'unita del disegno.
const SCALA := 2.0
## La larghezza e l'altezza della discesa, in punti del gioco (R-COS-2089).
const LARGHEZZA := 720.0
const ALTEZZA := 14120.0
## Il centro della stella, in unita del disegno: gli strati sono cerchi attorno a lui.
const CENTRO_DELLA_STELLA := Vector2(180.0, 1720.0)

## Il raggio della cavita di un nodo, in unita del disegno: la solita, quella di un nodo con piu acquisti (che ha l'arco
## attorno) e quella stretta della pioggia della Cattura rapida, dove le colonne sono a 80 punti del gioco (R-COS-1929).
const CAVITA := 23.0
const CAVITA_CON_L_ARCO := 28.0
const CAVITA_NELLA_PIOGGIA := 20.0
## La pioggia: tra queste due altezze, in unita del disegno, i nodi non hanno il nome.
const INIZIO_DELLA_PIOGGIA := 4340.0
const FINE_DELLA_PIOGGIA := 4800.0
## La Supernova da collasso, il nodo che apre la stella, e piu grande.
const NODO_GRANDE := "supernova_da_collasso"
const INGRANDIMENTO_DEL_NODO_GRANDE := 1.3

## Oltre questa distanza in verticale tra padre e figlio, in unita del disegno, non c'e galleria: serve un filone.
const GALLERIA_PIU_LUNGA := 700.0
## Quanti punti ha una curva.
const PUNTI_DI_UNA_CURVA := 24

## Dove sta ogni nodo, "id x y" in unita del disegno. Nessun nodo sta sopra uno che chiede (scelta di design,
## R-COS-1937): chi sposta un nodo, o aggiunge un requisito, ha una prova che lo dice.
const POSTI := """
idrogeno 180 262;innesco 292 262;tocco_gas 306 356;grumo_di_gas_in_caduta 96 366;grumo_frequenza 40 444;grumo_ricompensa 100 476;grumo_raccolta 160 504;stelle_di_popolazione_iii 62 280
elio 240 664;tocco_calore 318 680;berillio_8 140 684;berillio_frequenza 48 712;berillio_raccolta 108 776;litio 312 770
carbonio 252 912;ossigeno 142 962;cno 322 924;rotazione 322 1010;raffreddamento_del_gas 48 1000
neon 234 1150;sodio 306 1156;alluminio 322 1232;fosforo 256 1254;cloro 100 1264;magnesio 176 1262
silicio 192 1400;zolfo 274 1416;argon 318 1482;calcio 318 1562
ferro 180 1606;venti 104 1690;tocco_pulsazione 256 1690;supernova_da_collasso 180 1800
stella_molto_massiccia 244 1990;stella_di_neutroni 112 1994;nichel 116 2082;titanio 236 2088;vanadio 236 2150;scandio 236 2212;potassio 236 2274;raggio_cosmico 244 2344;arricchimento 104 2384;reset_auto 104 2466;buco_nero_stellare 302 2044
cobalto 76 2156;zinco 138 2160;manganese 76 2232;cromo 76 2308;berillio 226 2410;boro 294 2410;raggio_frequenza 230 2480;raggio_raccolta 296 2484
stella_di_massa_intermedia 180 2726;brillamento_di_nana_rossa 306 2734;brillamento_frequenza 306 2822;brillamento_raccolta 300 2908;nube_troppo_piccola 58 2742
cattura_lenta_di_neutroni 180 2872;fluoro 64 2880;nana_bianca_di_carbonio_e_ossigeno 80 2960;stronzio 180 2960;ittrio 180 3044;zirconio 262 3104
niobio 310 3150;molibdeno 310 3228;tecnezio 310 3306;rutenio 310 3384;palladio 310 3462;cadmio 310 3540;stagno 310 3618
bario 126 3156;lantanio 246 3240;cerio 246 3302;praseodimio 246 3364;neodimio 246 3426;itterbio 182 3240;afnio 182 3302;tantalio 182 3364;tungsteno 182 3426;mercurio 118 3240;tallio 118 3302;piombo 54 3240;bismuto 54 3302
riga_del_neon 90 3404;rame 60 3490;gallio 60 3568;germanio 60 3646;arsenico 130 3646;rubidio 124 3490
capitolo_3_coppie_ed_esplosioni 180 3858;posto_compagno 78 3935;trasferimento_di_massa 48 4014;nova 120 4014;binaria_a_raggi_x 48 4092;accensione_precoce 120 4092;banco_delle_ricette 180 3952;supernova_magnetorotazionale 278 3956;esplosioni_ricche 294 4096;inviluppo_comune 246 4034;kilonova 216 4180;supernova_di_tipo_ia 150 4196
lampo_gamma_e_onda_gravitazionale 112 4274;lampo_raccolta 40 4322;cattura_rapida_di_neutroni 216 4300
selenio 67 4390;bromo 67 4446;cripto 67 4502;rodio 228 4390;argento 27 4390;indio 269 4390;antimonio 148 4390;tellurio 148 4446;iodio 148 4502;xeno 148 4558;cesio 148 4614
samario 108 4390;europio 108 4446;gadolinio 108 4502;terbio 108 4558;disprosio 108 4614;olmio 108 4670;erbio 108 4726;tulio 108 4782;lutezio 309 4390
renio 188 4390;osmio 188 4446;iridio 188 4502;platino 188 4558;oro 188 4614;torio 188 4670;uranio 188 4726;plutonio 188 4782
capitolo_4_generazioni_e_galassia 180 4958;censimento_galattico 74 4986;stelle_in_ammassi 46 5078;galassia_nana_in_arrivo 298 4990;galassia_nana_frequenza 306 5190;galassia_nana_raccolta 306 5272;fusione_con_una_galassia_nana 258 5082;spinta_lunga 226 5190;buco_nero_supermassiccio_centrale 180 5078;crescita_per_accrescimento 126 5172;gas_riciclato 46 5180
polvere 180 5452;disco_protoplanetario 180 5562;linea_della_neve 64 5572;accrescimento_di_ciottoli 298 5576;ambiente_tranquillo 58 5656;compagna_larga 302 5660;disco_massiccio 108 5716;collisione_nel_disco_di_detriti 244 5720;collisione_frequenza 306 5788;collisione_raccolta 232 5796;run_del_sole 180 5990
nebulosa_massiccia 58 5996;giove_che_migra 302 6004;polvere_della_zona_fredda 58 6090;radio 142 6110;protoattinio 222 6110;promezio 318 6118;sciame_di_meteore 290 6200;sciame_frequenza 312 6282;sciame_raccolta 312 6366;radon 142 6172;polonio 142 6234;attinio 222 6172;francio 222 6234;astato 222 6296
capitolo_7_oltre_la_galassia 180 6652;pozzi_di_materia_oscura 78 6668;flusso_guidato 286 6672;galassie_che_cadono 50 6750;alone_in_crescita 306 6758;galassia_ellittica 86 6830;scontro_tra_ammassi 228 6830;scontro_frequenza 304 6880;scontro_raccolta 236 6922;finale_espansione_continua 150 6930
"""

## I filoni (R-COS-1934): da quale nodo a quale, il colore, lo spessore e la strada, in unita del disegno. Il filone c'e da
## quando il nodo di partenza e aperto; "poi" e un nodo che deve essere aperto anche lui. Lo spessore e in unita del
## disegno. La strada e scritta come in un file SVG: M parte da un punto, L, H e V vanno dritti (a un punto, in
## orizzontale, in verticale), C e Q sono curve con due punti di controllo o con uno.
const FILONI := [
	{"da": "raffreddamento_del_gas", "a": "stella_di_massa_intermedia", "colore": Color("#ff9d4d"), "spessore": 6.0,
		"strada": "M48 1000C48 1050 21 1050 21 1110V2430C21 2580 178 2470 180 2590V2726"},
	{"da": "neon", "a": "riga_del_neon", "colore": Color("#ffc24d"), "spessore": 6.0,
		"strada": "M234 1150C190 1200 8 1160 8 1270V3330C8 3385 40 3404 90 3404"},
	{"da": "silicio", "a": "polvere", "colore": Color("#ffe9a3"), "spessore": 6.0,
		"strada": "M192 1400C225 1345 353 1345 353 1440V5320C353 5420 280 5424 180 5452"},
	{"da": "stella_di_neutroni", "a": "capitolo_3_coppie_ed_esplosioni", "colore": Color("#9cbdff"), "spessore": 6.0,
		"strada": "M112 1994C112 2054 34 2040 34 2116V2440C34 2510 21 2500 21 2570V3764C21 3848 110 3832 180 3858"},
	{"da": "nana_bianca_di_carbonio_e_ossigeno", "a": "capitolo_3_coppie_ed_esplosioni", "colore": Color("#f3f1ea"),
		"spessore": 3.0, "strada": "M80 2960C80 3040 21 3016 21 3096"},
	# Il buco nero serve due volte: apre il capitolo 3, poi scende e diventa il seme del buco nero al centro della galassia.
	{"da": "buco_nero_stellare", "a": "capitolo_3_coppie_ed_esplosioni", "colore": Color("#a68be8"), "spessore": 4.0,
		"strada": "M341 3690C341 3826 262 3816 180 3858"},
	{"da": "buco_nero_stellare", "a": "buco_nero_supermassiccio_centrale", "colore": Color("#a68be8"), "spessore": 5.0,
		"strada": "M302 2044C302 2100 341 2080 341 2140V4960C341 5044 250 5016 180 5078"},
	# Le due stelle di neutroni escono dalla porta ed entrano nella spirale: sono le due copie della ricetta.
	{"da": "capitolo_3_coppie_ed_esplosioni", "a": "kilonova", "colore": Color("#9cbdff"), "spessore": 6.0,
		"strada": "M180 3858C110 3884 9 3850 9 3940V4090C9 4140 50 4161 90 4161"},
	{"da": "capitolo_3_coppie_ed_esplosioni", "a": "kilonova", "colore": Color("#9cbdff"), "spessore": 6.0,
		"strada": "M180 3858C250 3884 327 3850 327 3940V4140C327 4160 323 4166 322 4179"},
	{"da": "kilonova", "a": "capitolo_4_generazioni_e_galassia", "colore": Color("#ffc65c"), "spessore": 6.0,
		"strada": "M216 4180C300 4220 256 4310 249 4400V4760C249 4830 300 4850 292 4892C286 4936 226 4940 180 4958"},
	{"da": "disco_protoplanetario", "a": "run_del_sole", "colore": Color("#ffb24d"), "spessore": 6.0,
		"strada": "M180 5562V5990"},
	# L'uranio e il torio della kilonova passano nel gas della galassia e arrivano nella nube del Sole.
	{"da": "uranio", "a": "run_del_sole", "colore": Color("#ffc65c"), "spessore": 4.0,
		"poi": "capitolo_4_generazioni_e_galassia",
		"strada": "M308 5076C341 5080 341 5110 341 5160V5850C341 5932 262 5930 180 5990"},
	# Il Sole e un punto a meta del disco della sua galassia; la galassia sta su un filamento.
	{"da": "censimento_galattico", "a": "capitolo_7_oltre_la_galassia", "colore": Color("#b795f0"), "spessore": 6.0,
		"strada": "M74 4986C20 4990 8 5030 8 5080V6420C8 6480 50 6500 96 6500"},
	{"da": "run_del_sole", "a": "capitolo_7_oltre_la_galassia", "colore": Color("#ffcf5a"), "spessore": 5.0,
		"strada": "M180 5990V6400C180 6450 146 6450 146 6508"},
	{"da": "run_del_sole", "a": "capitolo_7_oltre_la_galassia", "colore": Color("#b795f0"), "spessore": 6.0,
		"strada": "M180 6652V6500"},
]

## Due nodi si staccano dal filone del raffreddamento del gas, che e il loro genitore.
const STACCHI := {"nube_troppo_piccola": "M178 2606C150 2628 62 2636 58 2742",
	"brillamento_di_nana_rossa": "M180 2590C226 2620 262 2680 306 2734"}

## Le gallerie con una strada scritta a mano, dal genitore al nodo: la curva calcolata passerebbe sopra un altro nodo.
const GALLERIE_A_MANO := {
	"lampo_gamma_e_onda_gravitazionale": "M216 4180C212 4250 150 4250 112 4274",
	"supernova_di_tipo_ia": "M180 3952C180 4040 152 4080 150 4196",
	"raggio_frequenza": "M244 2344C258 2380 260 2390 260 2420C260 2450 236 2450 230 2480",
	"raggio_raccolta": "M244 2344C258 2380 260 2390 260 2420C260 2450 288 2450 296 2484",
	"brillamento_raccolta": "M306 2734C266 2760 266 2790 266 2822C266 2870 290 2870 300 2908",
	"binaria_a_raggi_x": "M78 3935C84 3970 86 3980 86 4014C86 4060 60 4060 48 4092",
	"esplosioni_ricche": "M180 3858C300 3872 311 3900 311 3956V4040C311 4070 300 4076 294 4096",
	"gas_riciclato": "M180 4958C120 4990 96 5050 92 5100C90 5150 70 5160 46 5180",
	"galassia_nana_raccolta": "M298 4990V5090C298 5140 268 5140 268 5190C268 5240 290 5240 306 5272",
	"sciame_raccolta": "M290 6200C268 6230 265 6250 265 6282C265 6330 290 6340 312 6366",
	"galassie_che_cadono": "M180 6652C150 6692 116 6716 50 6750",
	"stella_molto_massiccia": "M180 1800V1956Q180 1990 244 1990",
	"stella_di_neutroni": "M180 1800V1960Q180 1994 112 1994",
	"nichel": "M180 1800V2048Q180 2082 116 2082",
	"titanio": "M180 1800V2054Q180 2088 236 2088",
	"vanadio": "M180 1800V2116Q180 2150 236 2150",
	"scandio": "M180 1800V2178Q180 2212 236 2212",
	"potassio": "M180 1800V2240Q180 2274 236 2274",
	"raggio_cosmico": "M180 1800V2310Q180 2344 244 2344",
	"arricchimento": "M180 1800V2350Q180 2384 104 2384",
	"reset_auto": "M180 1800V2432Q180 2466 104 2466",
}

static var _posizioni := {}
static var _legami := {}
static var _filoni: Array = []


## Il tronco, da Idrogeno a Supernova da collasso: gli elementi aperti dall'inizio e quelli che aprono le run delle prime
## stelle (R-COS-1445). Le sue gallerie hanno il filo dorato (R-COS-1933).
static func tronco() -> Array:
	var t := ["idrogeno", "elio", "carbonio"]
	for strato in AlberoDegliElementi.APERTI_DALLE_PRIME_STELLE:
		t.append_array(strato)
	return t


## {id: Vector2}, in punti della discesa.
static func posizioni() -> Dictionary:
	if _posizioni.is_empty():
		for riga in POSTI.replace("\n", ";").split(";", false):
			var pezzi := riga.split(" ", false)
			_posizioni[pezzi[0]] = Vector2(float(pezzi[1]), float(pezzi[2])) * SCALA
	return _posizioni


## I filoni con la strada in punti della discesa: {"da", "a", "colore", "spessore", "poi", "punti"}.
static func filoni() -> Array:
	if _filoni.is_empty():
		for f in FILONI:
			_filoni.append({"da": f["da"], "a": f["a"], "colore": f["colore"], "spessore": float(f["spessore"]) * SCALA,
				"poi": f.get("poi", ""), "punti": strada(f["strada"])})
	return _filoni


## Il legame tra un nodo e il suo genitore: {"tipo": "galleria", "stacco" o "filone", "punti": dal genitore al nodo}. Vuoto
## per il primo nodo, che non ha genitore (e per un nodo troppo lontano senza filone: la prova dice che non ce n'e).
static func legame(id: String) -> Dictionary:
	if _legami.has(id):
		return _legami[id]
	var g := String(Albero.nodo_dell_albero(id).get("genitore", ""))
	var p := posizioni()
	var l := {}
	if STACCHI.has(id):
		l = {"tipo": "stacco", "punti": strada(STACCHI[id])}
	elif g != "" and p.has(id) and p.has(g):
		for f in filoni():
			if f["da"] == g and f["a"] == id:
				l = {"tipo": "filone", "punti": f["punti"]}
				break
		if l.is_empty() and GALLERIE_A_MANO.has(id):
			l = {"tipo": "galleria", "punti": strada(GALLERIE_A_MANO[id])}
		if l.is_empty() and absf(p[id].y - p[g].y) < GALLERIA_PIU_LUNGA * SCALA:
			l = {"tipo": "galleria", "punti": _galleria(p[g] / SCALA, p[id] / SCALA)}
	_legami[id] = l
	return l


## La galleria da un punto a un altro, in unita del disegno: dritta se sono uno sotto l'altro, altrimenti una curva con un
## punto di controllo, che parte di lato e scende.
static func _galleria(a: Vector2, b: Vector2) -> PackedVector2Array:
	var d := b - a
	if absf(d.x) < 3.0:
		return PackedVector2Array([a * SCALA, b * SCALA])
	var g := clampf(d.x * 0.22, -26.0, 26.0) * (1.0 if d.y > 40.0 else 0.0)
	var controllo := a + Vector2(d.x * (0.86 if d.y > 60.0 else 0.5) + g * 0.2, d.y * (0.34 if d.y > 60.0 else 0.3))
	var punti := PackedVector2Array([a * SCALA])
	for i in range(1, PUNTI_DI_UNA_CURVA + 1):
		var t := float(i) / PUNTI_DI_UNA_CURVA
		punti.append(a.lerp(controllo, t).lerp(controllo.lerp(b, t), t) * SCALA)
	return punti


## I punti di una strada scritta come in un file SVG (M, L, H, V, C, Q, con coordinate assolute), in punti della discesa.
static func strada(testo: String) -> PackedVector2Array:
	var pezzi := RegEx.create_from_string("[MLHVCQ]|-?[0-9]+(\\.[0-9]+)?").search_all(testo)
	var punti := PackedVector2Array()
	var qui := Vector2.ZERO
	var comando := ""
	var i := 0
	var numero := func(k: int) -> float: return float(pezzi[k].get_string())
	while i < pezzi.size():
		var s := pezzi[i].get_string()
		if s in ["M", "L", "H", "V", "C", "Q"]:
			comando = s
			i += 1
			continue
		match comando:
			"M", "L":
				qui = Vector2(numero.call(i), numero.call(i + 1))
				punti.append(qui)
				i += 2
			"H":
				qui.x = numero.call(i)
				punti.append(qui)
				i += 1
			"V":
				qui.y = numero.call(i)
				punti.append(qui)
				i += 1
			"C":
				var c1 := Vector2(numero.call(i), numero.call(i + 1))
				var c2 := Vector2(numero.call(i + 2), numero.call(i + 3))
				var fine := Vector2(numero.call(i + 4), numero.call(i + 5))
				for k in range(1, PUNTI_DI_UNA_CURVA + 1):
					punti.append(qui.bezier_interpolate(c1, c2, fine, float(k) / PUNTI_DI_UNA_CURVA))
				qui = fine
				i += 6
			"Q":
				var c := Vector2(numero.call(i), numero.call(i + 1))
				var fine := Vector2(numero.call(i + 2), numero.call(i + 3))
				for k in range(1, PUNTI_DI_UNA_CURVA + 1):
					var t := float(k) / PUNTI_DI_UNA_CURVA
					punti.append(qui.lerp(c, t).lerp(c.lerp(fine, t), t))
				qui = fine
				i += 4
			_:
				i += 1
	for k in punti.size():
		punti[k] *= SCALA
	return punti


## Vero se il nodo sta nella pioggia della Cattura rapida di neutroni, dove i nodi non hanno il nome.
static func nella_pioggia(id: String) -> bool:
	var y: float = posizioni()[id].y / SCALA
	return y > INIZIO_DELLA_PIOGGIA and y < FINE_DELLA_PIOGGIA


## Di quanto e piu grande il nodo: la Supernova da collasso.
static func ingrandimento(id: String) -> float:
	return INGRANDIMENTO_DEL_NODO_GRANDE if id == NODO_GRANDE else 1.0


## Il raggio della cavita di un nodo, in punti della discesa.
static func raggio_della_cavita(id: String) -> float:
	var r := CAVITA
	if nella_pioggia(id):
		r = CAVITA_NELLA_PIOGGIA
	elif Albero.livello_massimo(id) > 1:
		r = CAVITA_CON_L_ARCO
	return r * SCALA * ingrandimento(id)


## La distanza piu corta tra due nodi qualsiasi: per la prova.
static func distanza_piu_corta() -> float:
	var p := posizioni()
	var ids := p.keys()
	var minima := INF
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			minima = minf(minima, (p[ids[i]] - p[ids[j]]).length())
	return minima
