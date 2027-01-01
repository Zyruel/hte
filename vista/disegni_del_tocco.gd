class_name DisegniDelTocco
extends RefCounted
## Il gas sotto il dito e il calore della stella, con i mattoni degli eventi (pittore_degli_eventi.gd) e dai disegni di
## riferimento: il gas che si raccoglie e cade girando (R-COS-2157), la scia calda del dito sul bordo, la luce tra gli
## strati, l'onda del respiro (R-COS-2160) e l'arco a blocchi (R-COS-2162). Solo disegno: lo stato lo tiene
## tocco_a_schermo.gd.
##
## "stella" dice dove sta la stella adesso, nelle misure dei disegni: {"centro", "raggio", "dentro", "piano"} con "dentro" quanto
## la camera e entrata negli strati, da 0 a 1, e "piano" quanto il disco che ha attorno e schiacciato e inclinato.

const P := preload("res://vista/pittore_degli_eventi.gd")

## Il gas: i secondi in cui si raccoglie sotto il dito, quelli della caduta di un velo, e quelli di un tocco intero.
const RACCOLTA := 0.24
const CADUTA := 1.45
const VITA_DEL_GAS := 2.5
## Il ritardo tra un velo e quello dopo, e di quanto si allarga la nube a ogni livello del nodo.
const RITARDO_DI_UN_VELO := 0.034
const LARGA_A_LIVELLO := 0.07
## Quando il gas e arrivato, in parte della caduta, e quanto in fretta si spegne la sua luce.
const ARRIVO := 0.86
const SPEGNE_L_ARRIVO := 3.4
## Il centro del disco sotto quello della stella, e il suo anello caldo, sul raggio della stella.
const SOTTO_IL_CENTRO := 7.0 / P.RAGGIO_DELLA_STELLA
const ANELLO_CALDO := P.RAGGIO_CALDO / P.RAGGIO_DELLA_STELLA

## La scia calda: quanti secondi resta un suo punto.
const VITA_DELLA_SCIA := 0.9
## Il giro del dito attorno alla stella (R-COS-2326): quanto sta fuori dal bordo, in parti del raggio, e la mezza larghezza
## della fascia; quanti secondi ci mette a spegnersi quando il dito si alza o il giro si chiude.
const FUORI_DAL_BORDO := 1.055
const MEZZA_FASCIA := 7.0
const VITA_DEL_GIRO := 0.7
const FACCE_DI_UN_GIRO := 36
## L'onda del respiro (R-COS-2320): ogni quanti secondi parte, quanto ci mette a uscire dalla stella e quanto dura in tutto.
const OGNI_RESPIRO := 5.0
const ONDA_NELLA_STELLA := 0.8
const VITA_DEL_RESPIRO := 1.9
const VELI_DEL_RESPIRO := 64


# ---------- il gas ----------

## I radianti che il gas fa cadendo: i fattori di e, e al quadrato ed e al cubo (MotiDegliEventi.caduta).
const GIRO_DEL_GAS := Vector3(0.55, 0.9, 1.35)


static func _centro_del_disco(stella: Dictionary) -> Vector2:
	return stella["centro"] + Vector2(0.0, SOTTO_IL_CENTRO * float(stella["raggio"]))


## Dove sta un pezzo di gas partito da "da" a "e" della caduta (da 0 a 1), "di_lato" dal filo di mezzo: [dove, angolo sul
## disco]. Negli strati, dove il disco non c'e, cade senza girare.
static func caduta(da: Vector2, e: float, di_lato: float, stella: Dictionary) -> Array:
	var fuori := 1.0 - float(stella["dentro"])
	return MotiDegliEventi.caduta(_centro_del_disco(stella), da, e, {"giro": GIRO_DEL_GAS * fuori, "di_lato": di_lato,
		"raggio": ANELLO_CALDO * float(stella["raggio"]), "stretto": 0.85, "disteso": 0.5, "quanto": fuori,
		"piano": stella["piano"]})


## Quanto si vede adesso l'arrivo sulla stella del gas toccato "eta" secondi fa, da 0 a 1.
static func forza_dell_arrivo(eta: float) -> float:
	var u := eta - RACCOLTA - CADUTA * ARRIVO
	return smoothstep(0.0, 0.1, u) * exp(-u * SPEGNE_L_ARRIVO) if u > 0.0 else 0.0


## L'angolo sul disco a cui arriva il gas partito da "da".
static func angolo_dell_arrivo(da: Vector2, eta: float, stella: Dictionary) -> float:
	return (da - _centro_del_disco(stella)).angle() + (GIRO_DEL_GAS.x + GIRO_DEL_GAS.y + GIRO_DEL_GAS.z + maxf(0.0, eta - RACCOLTA - CADUTA * ARRIVO) * 1.1) \
		* (1.0 - float(stella["dentro"]))


## Un tocco di gas: {"da" (nelle misure dei disegni), "eta", "livello" della Pioggia di gas, "seme", "pieno" quanti dei
## suoi veli si disegnano, da 0 a 1}. "dietro" e la parte che passa dietro la stella.
static func gas(p: P, tocco: Dictionary, stella: Dictionary, dietro: bool) -> void:
	if not dietro:
		_raccolta(p, tocco)
	var da: Vector2 = tocco["da"]
	var eta: float = tocco["eta"]
	var seme: int = tocco["seme"]
	var livello: int = tocco["livello"]
	var pieno: float = tocco["pieno"]
	var largo := 1.0 + LARGA_A_LIVELLO * (livello - 1)
	var n := maxi(3, roundi((8 + livello) * pieno))
	var sempre_davanti := float(stella["dentro"]) > 0.5
	for i in range(n - 1, -1, -1):
		var e := (eta - RACCOLTA * 0.55 - i * RITARDO_DI_UN_VELO) / CADUTA
		if e <= -0.12 or e >= 1.0:
			continue
		var f := float(i) / n
		var di_lato := (P.caso(i + seme) - 0.5) * (22.0 + 26.0 * f) * largo
		var ora := maxf(0.0, e)
		var qui := caduta(da, ora, di_lato, stella)
		if (e < 0.05 or sempre_davanti or sin(qui[1]) > -0.05) == dietro:
			continue
		var dove: Vector2 = qui[0]
		var poi: Vector2 = caduta(da, ora + 0.02, di_lato, stella)[0]
		p.velo(dove, (18.0 - 10.0 * f) * (0.7 + 0.6 * P.caso(i + seme + 5)) * largo * lerpf(1.0, 0.55, ora),
			DisegniDegliEventiVicini.colore_del_gas(i + 1).lerp(Color.WHITE, 0.15 + 0.6 * ora * (1.0 - f)),
			0.85 * smoothstep(-0.12, 0.02, e) * (1.0 - smoothstep(0.9, 1.0, e)), i + seme, (poi - dove).angle(),
			1.3 + 2.4 * sin(PI * clampf(ora * 1.1, 0.0, 1.0)), i)
	for i in roundi((7 + livello) * pieno):
		var e := (eta - RACCOLTA - P.caso(i + 60 + seme) * 0.45) / CADUTA
		if e <= 0.0 or e >= 1.0:
			continue
		var qui := caduta(da, e, (P.caso(i + 80 + seme) - 0.5) * 46.0 * largo, stella)
		if (sempre_davanti or sin(qui[1]) > -0.05) != dietro:
			p.grano(qui[0], 1.6 + 2.2 * P.caso(i + 30), ColoriDegliOggetti.GAS_DEL_GRUMO[3].lerp(Color.WHITE, 0.6),
				0.85 * smoothstep(0.0, 0.1, e) * (1.0 - smoothstep(0.85, 1.0, e)))


## Il gas sparso che corre verso il dito.
static func _raccolta(p: P, tocco: Dictionary) -> void:
	var eta: float = tocco["eta"]
	if eta >= RACCOLTA + 0.12:
		return
	var da: Vector2 = tocco["da"]
	var livello: int = tocco["livello"]
	var largo := 1.0 + LARGA_A_LIVELLO * (livello - 1)
	var k := clampf(eta / RACCOLTA, 0.0, 1.0)
	var z := 1.0 - pow(1.0 - k, 2.0)
	for i in roundi((14 + livello) * float(tocco["pieno"])):
		var b := i * 2.4 + z * 1.3
		var d := (34.0 + 40.0 * P.caso(i + int(tocco["seme"]))) * largo * (1.0 - z) + 3.0
		p.velo(da + Vector2(cos(b), sin(b) * 0.8) * d, 5.0 + 7.0 * P.caso(i + 9), DisegniDegliEventiVicini.colore_del_gas(i),
			0.7 * sin(PI * clampf(k * 0.8 + 0.12, 0.0, 1.0)), i, b, 1.7)
		p.grano(da + Vector2(cos(b + 0.4) * 1.25, sin(b + 0.4)) * d, 2.2, Color.WHITE, (1.0 - z) * 0.9)


# ---------- il calore ----------

## La strada del giro, spenta: tutto il cerchio da fare.
static func strada_del_giro(p: P, stella: Dictionary) -> void:
	var r := float(stella["raggio"]) * FUORI_DAL_BORDO
	for i in FACCE_DI_UN_GIRO:
		if i % 2 == 0:
			_fetta(p, stella["centro"], r, Vector2(i, i + 1) * TAU / FACCE_DI_UN_GIRO, Vector2(-1.6, 1.6),
				Color(ColoriDegliOggetti.CALORE_DEL_DITO[1], 0.45))


## Il giro fatto dal dito, da "da" per "radianti": una fascia calda fuori dal bordo, piu chiara verso il dito, con l'orlo
## scuro che la stacca da una stella gialla. "eta" i secondi da quando e finito; "chiuso" sbianca, e si allarga se "si_allarga" e vero
## (falso con le Animazioni ridotte).
static func giro(p: P, stella: Dictionary, da: float, radianti: float, eta := 0.0, chiuso := false, si_allarga := true) -> void:
	var k := 1.0 - eta / VITA_DEL_GIRO
	if k <= 0.0 or absf(radianti) < 0.01:
		return
	var caldo := ColoriDegliOggetti.CALORE_DEL_DITO
	var r := float(stella["raggio"]) * FUORI_DAL_BORDO + (26.0 * (1.0 - k * k) if chiuso and si_allarga else 0.0)
	var mezza := MEZZA_FASCIA * (1.0 + 0.5 * k if chiuso else 1.0)
	var facce := maxi(1, ceili(absf(radianti) / TAU * FACCE_DI_UN_GIRO))
	# L'orlo scuro serve accanto alla stella: chiuso, l'anello se ne va nel nero.
	for strato in range(1 if chiuso else 0, 3):
		for i in facce:
			var angoli := Vector2(da + radianti * i / facce, da + radianti * (i + 1) / facce)
			var verso_il_dito := 1.0 if chiuso else float(i + 1) / facce
			var largo: float = mezza * [1.35, 1.0, 0.4][strato] * lerpf(0.6, 1.0, verso_il_dito)
			var tinta: Color = PezziDelFondale.C_OMBRA_DELLE_FACCE if strato == 0 else (
				caldo[0].lerp(caldo[1], 0.6 * verso_il_dito) if strato == 1 else caldo[1].lerp(Color.WHITE, 0.6))
			tinta.a *= k * (0.7 if strato == 0 else 1.0)
			_fetta(p, stella["centro"], r, angoli, Vector2(-largo, largo), tinta)
	if not chiuso and eta <= 0.0:
		var dito: Vector2 = stella["centro"] + Vector2.from_angle(da + radianti) * r
		p.velo(dito, 22.0, caldo[1], 0.9, 3, da + radianti, 1.0)


## La scia calda sul bordo della stella: ogni punto e {"a" l'angolo, "eta", "verso", "seme"}, dal piu vecchio.
## La forma viene dal seme e non dal posto in fila, che cambia quando i piu vecchi si spengono.
static func scia(p: P, punti: Array, stella: Dictionary) -> void:
	for i in punti.size():
		var eta: float = punti[i]["eta"]
		var k := 1.0 - eta / VITA_DELLA_SCIA
		if k <= 0.0:
			continue
		var a: float = punti[i]["a"]
		var seme: int = punti[i]["seme"]
		var r := float(stella["raggio"]) * 0.985 + eta * 16.0
		var caldo := ColoriDegliOggetti.CALORE_DEL_DITO
		p.velo(stella["centro"] + Vector2.from_angle(a) * r, 6.0 + 9.0 * k, caldo[0].lerp(caldo[1], k * k), 0.8 * k,
			seme % 40, a + PI / 2.0, 2.1, seme % 7)
		if seme % 3 == 0:
			p.grano(stella["centro"] + Vector2.from_angle(a - float(punti[i]["verso"]) * eta * 0.25) * (r + eta * 45.0),
				3.0 * k, caldo[1], k)


## La luce tra uno strato e l'altro: "quanto" e il calore sul giallo, da 0 in su, e accende gli "anelli" (i contorni
## degli strati, dal cuore) uno dopo l'altro.
static func fessure(p: P, anelli: Array, quanto: float, colore: Color, forza: float) -> void:
	for i in anelli.size():
		var a := clampf(quanto * anelli.size() - i, 0.0, 1.0) * forza
		if a < 0.03:
			continue
		var punti: Array = anelli[i]
		for k in punti.size() - 1:
			var p0: Vector2 = punti[k]
			var p1: Vector2 = punti[k + 1]
			DisegniDegliEventiVicini.tratto_di_luce(p, p0.lerp(p1, 0.05), p0.lerp(p1, 0.95), Vector2(4.0, 1.7), colore,
				Vector2(a * 0.25, a))


## Il respiro, "eta" secondi dopo che e partito: l'onda attraversa gli strati e il gas che spinge esce tutt'attorno.
static func respiro(p: P, eta: float, anelli: Array, stella: Dictionary) -> void:
	DisegniDegliEventiVicini.corrente(p, anelli, eta / ONDA_NELLA_STELLA, ColoriDegliOggetti.CALORE_DEL_DITO[1],
		exp(-eta * 1.1))
	for i in VELI_DEL_RESPIRO:
		var e := (eta - 0.42 - P.caso(i + 8) * 0.2) / 1.25
		if e <= 0.0 or e >= 1.0:
			continue
		var a := float(i) / VELI_DEL_RESPIRO * TAU + P.caso(i) * 0.3
		var r := float(stella["raggio"]) * 0.98 + 64.0 * (1.0 - pow(1.0 - e, 2.0)) * (0.35 + 0.9 * P.caso(i + 17))
		var dove: Vector2 = stella["centro"] + Vector2.from_angle(a) * r
		var k := (1.0 - e) * smoothstep(0.0, 0.1, e)
		p.velo(dove, 12.0 + 12.0 * P.caso(i + 2) + 8.0 * e, Color.WHITE.lerp(DisegniDegliEventiVicini.colore_del_gas(i), 0.3 + 0.7 * e), 0.8 * k,
			i, a + PI / 2.0, 3.6, i)
		if i % 2:
			p.grano(dove + Vector2.from_angle(a) * 9.0, 2.4, Color.WHITE, 0.9 * k)


## Un blocco dell'arco, da "da" ad "a" (angoli) e alto "alto" da una parte e dall'altra del raggio: il bordo scuro, la
## faccia e lo spigolo in luce, con il mezzo che sporge.
static func blocco(p: P, centro: Vector2, raggio: float, da: float, a: float, alto: float, colore: Color) -> void:
	_fetta(p, centro, raggio, Vector2(da, a), Vector2(-alto, alto), PezziDelFondale.C_OMBRA_DELLE_FACCE)
	var orlo := alto * 0.2
	var dentro := Vector2(da + orlo / raggio, a - orlo / raggio)
	if dentro.x >= dentro.y:
		return
	_fetta(p, centro, raggio, dentro, Vector2(-alto + orlo, alto - orlo), colore)
	_fetta(p, centro, raggio, dentro, Vector2(alto * 0.4, alto - orlo), P.luce(colore, 0.5))


static func _fetta(p: P, centro: Vector2, raggio: float, angoli: Vector2, alti: Vector2, colore: Color) -> void:
	var meta := (angoli.x + angoli.y) / 2.0
	# Il mezzo sporge appena, cosi il blocco segue la curva e resta a facce.
	var sporge := raggio * (1.0 - cos((angoli.y - angoli.x) / 2.0)) * 0.9
	p.poligono([centro + Vector2.from_angle(angoli.x) * (raggio + alti.y), centro + Vector2.from_angle(meta) * (raggio + alti.y + sporge),
		centro + Vector2.from_angle(angoli.y) * (raggio + alti.y), centro + Vector2.from_angle(angoli.y) * (raggio + alti.x),
		centro + Vector2.from_angle(meta) * (raggio + alti.x + sporge), centro + Vector2.from_angle(angoli.x) * (raggio + alti.x)], colore)
