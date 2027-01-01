class_name FormaDellAlbero
extends RefCounted
## La forma dell'albero degli elementi come una discesa dentro la stella (R-COS-1925): dove sta ogni nodo e da
## dove passano i legami. Si scorre solo in verticale; in alto l'Idrogeno, sotto uno strato dopo l'altro fino al ferro, poi
## la stella che si apre e le zone dei capitoli (zone_dell_albero.gd).
##
## Le posizioni e le strade sono la tabella del disegno scelto, largo 360 punti: nel gioco, largo 720, si raddoppiano
## (R-COS-2340). Qui restano scritte nelle unita del disegno, cosi si confrontano a occhio con lui; le funzioni rendono
## punti della discesa, cioe del gioco, con lo zero in alto a sinistra. La posizione di un nodo non cambia quando ne
## compaiono altri (R-COS-2133).
##
## I legami sono quelli della tabella dei nodi (R-COS-1438): la forma decide solo da dove passano. Un nodo vicino al
## genitore ha una galleria, una curva sola (o scritta a mano dove quella passerebbe sopra un altro nodo); un nodo lontano, o che a un livello ne chiede un altro, un filone, una
## corrente disegnata a mano (R-COS-2345, R-COS-1934); alcuni nodi (STACCHI) si staccano da un filone che passa loro vicino.
## Licenza: i filoni sono un disegno, e la materia non viaggia in correnti continue da un oggetto all'altro.

## Quanti punti della discesa fa un'unita del disegno.
const SCALA := 2.0
## La larghezza e l'altezza della discesa, in punti del gioco (R-COS-2340).
const LARGHEZZA := 720.0
const ALTEZZA := 14120.0
## Il centro della stella, in unita del disegno: gli strati sono cerchi attorno a lui.
const CENTRO_DELLA_STELLA := Vector2(180.0, 1720.0)

## Il raggio di un nodo, in unita del disegno: un elemento, un altro nodo, gli elementi del cuore di una stella e la
## Supernova da collasso, il nodo che la apre.
const RAGGIO_DI_UN_ELEMENTO := 18.0
const RAGGIO_DI_UN_ALTRO_NODO := 16.0
const RAGGIO_GRANDE := 22.0
const NODI_GRANDI := ["idrogeno", "elio", "carbonio", "neon", "silicio", "ferro"]
const NODO_CHE_APRE_LA_STELLA := "supernova_da_collasso"
const RAGGIO_DEL_NODO_CHE_APRE_LA_STELLA := 25.0
## Quanta aria lascia attorno al nodo il suo scavo nella roccia, e quanto e piu larga del nodo la sua ombra nel vuoto.
const ARIA_NELLO_SCAVO := 11.0
const OMBRA_NEL_VUOTO := 1.42
## La roccia: la stella grande fino a questa altezza, e la stella gialla del capitolo 2.
const FONDO_DELLA_STELLA := 1830.0
const CENTRO_DELLA_STELLA_GIALLA := Vector2(180.0, 2626.0)
const RAGGIO_DELLA_STELLA_GIALLA := 166.0
## Da che altezza a che altezza stanno i gusci di gas della kilonova.
const GUSCI_DELLA_KILONOVA := Vector2(4140.0, 4800.0)

## Oltre questa distanza in verticale tra padre e figlio, in unita del disegno, non c'e galleria: serve un filone.
const GALLERIA_PIU_LUNGA := 700.0
## Quanti punti ha una curva.
const PUNTI_DI_UNA_CURVA := 24

## Dove sta ogni nodo, "id x y" in unita del disegno. Nessun nodo sta sopra uno che chiede (scelta di design,
## R-COS-1937): chi sposta un nodo, o aggiunge un requisito, ha una prova che lo dice.
const POSTI := """
idrogeno 180 262;innesco 292 262;tocco_gas 306 356;grumo_di_gas_in_caduta 96 366;grumo_frequenza 40 444;grumo_ricompensa 100 476;grumo_raccolta 160 504;stelle_di_popolazione_iii 62 280
elio 240 664;tocco_calore 318 680;tocco_innesco 322 764;tocco_termostato 188 782;tocco_mano 214 850;berillio_8 140 684;berillio_frequenza 48 712;berillio_raccolta 108 776;litio 190 720
carbonio 252 912;ossigeno 142 962;cno 322 924;rotazione 322 1010;raffreddamento_del_gas 48 1000
neon 234 1150;magnesio 176 1262
silicio 192 1400;zolfo 274 1416;argon 318 1482
ferro 180 1606;venti 104 1690;tocco_trattenuto 256 1690;supernova_da_collasso 180 1800
stella_molto_massiccia 244 1990;stella_di_neutroni 112 1994;nichel 116 2082;raggio_cosmico 244 2114;arricchimento 104 2154;reset_auto 104 2236;stella_dopo 104 2316;buco_nero_stellare 302 2044
berillio 226 2180;boro 294 2180;raggio_frequenza 230 2250;raggio_raccolta 296 2254;raggio_fortuna 230 2336;raggio_sicuro 300 2342
stella_di_massa_intermedia 180 2496;brillamento_di_nana_rossa 290 2504;brillamento_frequenza 290 2592;brillamento_raccolta 288 2678;nube_troppo_piccola 58 2512
cattura_lenta_di_neutroni 180 2642;fluoro 64 2650;nana_bianca_di_carbonio_e_ossigeno 80 2730;stronzio 180 2730;cattura_auto 228 2766
sodio 56 2862;alluminio 112 2862;fosforo 56 2930;cloro 112 2930
calcio 304 2776;titanio 300 2846;vanadio 300 2912;scandio 300 2978;potassio 300 3044;cobalto 254 2850;manganese 254 2916;cromo 254 2982;zinco 214 2890
ittrio 180 3044;zirconio 262 3104
niobio 310 3150;molibdeno 310 3228;tecnezio 310 3306;rutenio 310 3384;palladio 310 3462;cadmio 310 3540;stagno 310 3618
bario 126 3156;lantanio 246 3240;cerio 246 3302;praseodimio 246 3364;neodimio 246 3426;itterbio 182 3240;afnio 182 3302;tantalio 182 3364;tungsteno 182 3426;mercurio 118 3240;tallio 118 3302;piombo 54 3240;bismuto 54 3302
riga_del_neon 90 3404;rame 60 3490;gallio 60 3568;germanio 60 3646;arsenico 130 3646;rubidio 124 3490
capitolo_3_coppie_ed_esplosioni 180 3858;posto_compagno 78 3935;trasferimento_di_massa 48 4014;nova 120 4014;binaria_a_raggi_x 48 4092;accensione_precoce 112 4084;banco_delle_ricette 180 3952;supernova_magnetorotazionale 278 3956;esplosioni_ricche 312 4060;inviluppo_comune 250 4030;kilonova 180 4104;supernova_di_tipo_ia 104 4176
lampo_gamma_e_onda_gravitazionale 262 4150;lampo_raccolta 322 4196;cattura_rapida_di_neutroni 180 4180
selenio 276 4240;bromo 270 4330;cripto 257 4420;rodio 134 4240;argento 180 4240;indio 226 4240;antimonio 88 4277;tellurio 92 4347;iodio 102 4418;xeno 121 4486;cesio 157 4545
samario 32 4277;europio 34 4339;gadolinio 40 4408;terbio 49 4473;disprosio 63 4540;olmio 84 4605;erbio 113 4664;tulio 160 4710;lutezio 180 4283
renio 328 4283;osmio 326 4339;iridio 320 4408;platino 311 4473;oro 297 4540;torio 276 4605;uranio 247 4664;plutonio 200 4710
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
		"strada": "M48 1000C48 1050 21 1050 21 1110V2200C21 2350 178 2240 180 2360V2496"},
	{"da": "neon", "a": "riga_del_neon", "colore": Color("#ffc24d"), "spessore": 6.0,
		"strada": "M234 1150C190 1200 8 1160 8 1270V3330C8 3385 40 3404 90 3404"},
	{"da": "silicio", "a": "polvere", "colore": Color("#ffe9a3"), "spessore": 6.0,
		"strada": "M192 1400C225 1345 353 1345 353 1440V5320C353 5420 280 5424 180 5452"},
	{"da": "stella_di_neutroni", "a": "capitolo_3_coppie_ed_esplosioni", "colore": Color("#9cbdff"), "spessore": 6.0,
		"strada": "M112 1994C112 2054 34 2040 34 2116V2440C34 2510 21 2500 21 2570V3764C21 3848 110 3832 180 3858"},
	{"da": "nana_bianca_di_carbonio_e_ossigeno", "a": "capitolo_3_coppie_ed_esplosioni", "colore": Color("#f3f1ea"),
		"spessore": 3.0, "strada": "M80 2730C80 2810 21 2786 21 2866"},
	# Il buco nero serve due volte: apre il capitolo 3, poi scende e diventa il seme del buco nero al centro della galassia.
	{"da": "buco_nero_stellare", "a": "capitolo_3_coppie_ed_esplosioni", "colore": Color("#a68be8"), "spessore": 4.0,
		"strada": "M341 3690C341 3826 262 3816 180 3858"},
	{"da": "buco_nero_stellare", "a": "buco_nero_supermassiccio_centrale", "colore": Color("#a68be8"), "spessore": 5.0,
		"strada": "M302 2044C302 2100 341 2080 341 2140V4960C341 5044 250 5016 180 5078"},
	# Le due stelle di neutroni escono dalla porta ed entrano nella spirale: sono le due copie della ricetta.
	{"da": "capitolo_3_coppie_ed_esplosioni", "a": "kilonova", "colore": Color("#9cbdff"), "spessore": 6.0,
		"strada": "M180 3858C110 3884 9 3850 9 3940V4150C9 4250 90 4262 150 4256"},
	{"da": "capitolo_3_coppie_ed_esplosioni", "a": "kilonova", "colore": Color("#9cbdff"), "spessore": 6.0,
		"strada": "M180 3858C250 3884 336 3850 336 3940V4100C350 4240 280 4268 214 4268"},
	{"da": "kilonova", "a": "capitolo_4_generazioni_e_galassia", "colore": Color("#ffc65c"), "spessore": 6.0,
		"strada": "M180 4714C190 4790 292 4800 290 4860C286 4930 226 4940 180 4958"},
	{"da": "disco_protoplanetario", "a": "run_del_sole", "colore": Color("#ffb24d"), "spessore": 6.0,
		"strada": "M180 5562V5990"},
	# L'uranio e il torio della kilonova passano nel gas della galassia e arrivano nella nube del Sole.
	{"da": "uranio", "a": "run_del_sole", "colore": Color("#ffc65c"), "spessore": 4.0,
		"poi": "capitolo_4_generazioni_e_galassia",
		"strada": "M247 4664C300 4760 332 4740 332 4840V5850C332 5932 262 5930 180 5990"},
	# Il Sole e un punto a meta del disco della sua galassia; la galassia sta su un filamento.
	{"da": "censimento_galattico", "a": "capitolo_7_oltre_la_galassia", "colore": Color("#b795f0"), "spessore": 6.0,
		"strada": "M74 4986C20 4990 8 5030 8 5080V6420C8 6520 180 6470 180 6580V6652"},
	{"da": "run_del_sole", "a": "capitolo_7_oltre_la_galassia", "colore": Color("#ffcf5a"), "spessore": 5.0,
		"strada": "M180 5990V6400C180 6460 156 6470 156 6530C156 6590 180 6590 180 6652"},
	# Gli elementi dell'esplosione scendono fino alla stella che ne fa polvere: e la che servono.
	{"da": "supernova_da_collasso", "a": "potassio", "colore": Color("#ff8f5a"), "spessore": 6.0,
		"strada": "M180 1840C230 1890 328 1900 328 1980V2990C328 3024 320 3044 300 3044"},
	# L'argon confluisce nel filone del silicio, da cui viene, e piu sotto se ne stacca il calcio.
	{"da": "argon", "a": "calcio", "colore": Color("#ffe9a3"), "spessore": 3.0,
		"strada": "M318 1482C340 1500 353 1530 353 1580"},
]

## I nodi che si staccano da un filone: due dal raffreddamento del gas, quattro dal neon, uno dal silicio in cui confluisce
## l'argon, e quelli dell'esplosione. Il cobalto e lo zinco vengono dal nichel, che sta sullo stesso getto.
const STACCHI := {"nube_troppo_piccola": "M178 2376C150 2398 62 2406 58 2512",
	"brillamento_di_nana_rossa": "M180 2360C226 2390 250 2450 290 2504",
	"sodio": "M8 2800C8 2836 24 2862 56 2862", "alluminio": "M8 2770C8 2812 84 2812 112 2862",
	"fosforo": "M8 2868C8 2904 24 2930 56 2930", "cloro": "M8 2850C8 2896 84 2888 112 2930",
	"calcio": "M353 2720C353 2756 336 2776 304 2776", "titanio": "M328 2790C328 2826 320 2846 300 2846",
	"vanadio": "M328 2856C328 2892 320 2912 300 2912", "scandio": "M328 2922C328 2958 320 2978 300 2978",
	"cobalto": "M328 2696C328 2736 270 2726 264 2786C262 2812 254 2822 254 2850",
	"zinco": "M328 2696C328 2736 270 2726 264 2786C260 2830 218 2834 214 2890"}

## Le gallerie con una strada scritta a mano, dal genitore al nodo: la curva calcolata passerebbe sopra un altro nodo.
const GALLERIE_A_MANO := {
	"raggio_frequenza": "M244 2114C258 2150 260 2160 260 2190C260 2220 236 2220 230 2250",
	"raggio_raccolta": "M244 2114C258 2150 260 2160 260 2190C260 2220 288 2220 296 2254",
	"raggio_fortuna": "M244 2114C258 2150 260 2160 260 2190V2270C260 2305 240 2310 230 2336",
	"raggio_sicuro": "M244 2114C258 2150 260 2160 260 2190V2270C260 2305 290 2315 300 2342",
	"brillamento_raccolta": "M290 2504C250 2530 250 2560 250 2592C250 2640 274 2640 288 2678",
	"binaria_a_raggi_x": "M78 3935C84 3970 86 3980 86 4014C86 4060 60 4060 48 4092",
	"gas_riciclato": "M180 4958C120 4990 96 5050 92 5100C90 5150 70 5160 46 5180",
	"galassia_nana_raccolta": "M298 4990V5090C298 5140 268 5140 268 5190C268 5240 290 5240 306 5272",
	"sciame_raccolta": "M290 6200C268 6230 265 6250 265 6282C265 6330 290 6340 312 6366",
	"galassie_che_cadono": "M180 6652C150 6692 116 6716 50 6750",
	"stella_molto_massiccia": "M180 1800V1956Q180 1990 244 1990",
	"stella_di_neutroni": "M180 1800V1960Q180 1994 112 1994",
	"nichel": "M180 1800V2048Q180 2082 116 2082",
	"raggio_cosmico": "M180 1800V2080Q180 2114 244 2114",
	"arricchimento": "M180 1800V2120Q180 2154 104 2154",
	"reset_auto": "M180 1800V2202Q180 2236 104 2236",
}

static var _posizioni := {}
static var _legami := {}
static var _filoni: Array = []


## Il tronco, da Idrogeno a Supernova da collasso: gli elementi aperti dall'inizio e quelli che aprono le run delle prime
## stelle (R-COS-1445). Le sue gallerie hanno il filo dorato (R-COS-2345).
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


## I filoni con la strada in punti della discesa: {"da", "a", "colore", "spessore", "poi", "punti", "ospite", "coda"}.
static func filoni() -> Array:
	if _filoni.is_empty():
		for f in FILONI:
			_filoni.append({"da": f["da"], "a": f["a"], "colore": f["colore"], "spessore": float(f["spessore"]) * SCALA,
				"poi": f.get("poi", ""), "punti": strada(f["strada"]), "ospite": -1, "coda": PackedVector2Array()})
		for i in _filoni.size():
			_confluisci(i)
	return _filoni


## Il filone da cui si stacca il filo di un nodo, o -1: quello sulla cui strada sta il primo punto del filo.
static func filone_dello_stacco(id: String) -> int:
	if not STACCHI.has(id):
		return -1
	var da: Vector2 = legame(id)["punti"][0]
	for i in filoni().size():
		if da.distance_to(_piu_vicino(da, _filoni[i]["punti"])["punto"]) < 12.0:
			return i
	return -1


## Un filone che finisce sulla strada di un altro, e non sul suo nodo, confluisce in lui: "ospite" e il numero dell'altro,
## "coda" la strada dell'altro da li fino all'arrivo di questo (il suo nodo, o il punto da cui si stacca il filo che ci
## va). La coda si vede solo quando l'altro non c'e, cosi nessuna scia finisce a meta.
static func _confluisci(i: int) -> void:
	var f: Dictionary = _filoni[i]
	var fine: Vector2 = f["punti"][-1]
	if fine.distance_to(posizioni()[f["a"]]) < 1.0:
		return
	for j in _filoni.size():
		var altro: PackedVector2Array = _filoni[j]["punti"]
		var qui := _piu_vicino(fine, altro)
		if j == i or fine.distance_to(qui["punto"]) > 2.0:
			continue
		var li := _piu_vicino(strada(STACCHI[f["a"]])[0] if STACCHI.has(f["a"]) else altro[-1], altro)
		var coda := PackedVector2Array([qui["punto"]])
		coda.append_array(altro.slice(qui["dopo"], li["dopo"]))
		coda.append(li["punto"])
		f["ospite"] = j
		f["coda"] = coda
		return


## Il punto di una strada piu vicino a un punto: {"punto", "dopo": il numero del punto della strada che lo segue}.
static func _piu_vicino(punto: Vector2, lungo: PackedVector2Array) -> Dictionary:
	var vicino := {"punto": lungo[0], "dopo": 1}
	for i in range(1, lungo.size()):
		var q := Geometry2D.get_closest_point_to_segment(punto, lungo[i - 1], lungo[i])
		if punto.distance_squared_to(q) < punto.distance_squared_to(vicino["punto"]):
			vicino = {"punto": q, "dopo": i}
	return vicino


## Il legame tra un nodo e il suo genitore: {"tipo": "galleria", "stacco", "filone" o "guscio", "punti": dal genitore al
## nodo}. "guscio" unisce due elementi in fila sullo stesso guscio della kilonova, e non si disegna. Vuoto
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
			l = {"tipo": "guscio" if _sul_guscio(g) and _sul_guscio(id) else "galleria",
				"punti": _galleria(p[g] / SCALA, p[id] / SCALA)}
	_legami[id] = l
	return l


## Vero per un elemento della Cattura rapida: sta su un guscio di gas della kilonova.
static func _sul_guscio(id: String) -> bool:
	var y: float = posizioni()[id].y / SCALA
	return Albero.nodo_dell_albero(id)["tipo"] == "Elemento" and y > GUSCI_DELLA_KILONOVA.x and y < GUSCI_DELLA_KILONOVA.y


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


## Il raggio di un nodo, in punti della discesa.
static func raggio_del_nodo(id: String) -> float:
	var r := RAGGIO_DI_UN_ALTRO_NODO
	if id == NODO_CHE_APRE_LA_STELLA:
		r = RAGGIO_DEL_NODO_CHE_APRE_LA_STELLA
	elif id in NODI_GRANDI:
		r = RAGGIO_GRANDE
	elif Albero.nodo_dell_albero(id).get("tipo", "") == "Elemento":
		r = RAGGIO_DI_UN_ELEMENTO
	return r * SCALA


## Vero se il nodo e scavato nella roccia di una delle due stelle; se no sta nel vuoto, con la sua ombra.
static func nella_roccia(id: String) -> bool:
	var p: Vector2 = posizioni()[id] / SCALA
	return p.y < FONDO_DELLA_STELLA or p.distance_to(CENTRO_DELLA_STELLA_GIALLA) < RAGGIO_DELLA_STELLA_GIALLA + 4.0


## Il raggio del buio attorno a un nodo, in punti della discesa.
static func raggio_della_cavita(id: String) -> float:
	var r := raggio_del_nodo(id)
	return r + ARIA_NELLO_SCAVO * SCALA if nella_roccia(id) else r * OMBRA_NEL_VUOTO


## La distanza piu corta tra due nodi qualsiasi: per la prova.
static func distanza_piu_corta() -> float:
	var p := posizioni()
	var ids := p.keys()
	var minima := INF
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			minima = minf(minima, (p[ids[i]] - p[ids[j]]).length())
	return minima
