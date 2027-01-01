class_name DisegniDegliEventiVicini
extends RefCounted
## Il Grumo di gas, il Berillio-8, il Raggio cosmico, il Brillamento di nana rossa e il Lampo gamma nella vista stella,
## dai disegni di riferimento (R-COS-2228 - R-COS-2230, R-COS-2236, R-COS-2237). Ogni funzione disegna con il pittore
## il momento "t" del moto, da 0 a 1; "dietro" e la parte nel cielo dietro la stella.

const P := preload("res://vista/pittore_degli_eventi.gd")
const GRUMI := 62


# ---------- il Grumo di gas ----------

static func colore_del_gas(i: int) -> Color:
	return ColoriDegliOggetti.GAS_DEL_GRUMO[mini(i % 4, 2) + 1]


## Il Grumo che arriva e, con "coda" secondi dal tocco, si stende sul disco e cade nella stella.
static func grumo(p: P, t: float, coda: float, dietro: bool) -> void:
	var alfa := smoothstep(0.0, 0.14, t) * 0.62
	var centro := MotiDegliEventi.centro_del_grumo(t)
	for i in GRUMI:
		var s := MotiDegliEventi.soffio(centro, i, t, p.secondi, 0.7, 0.42)
		var dove: Vector2 = s[0]
		var r: float = s[1]
		var giro := p.secondi * 0.3 + i
		if coda < 0.0:
			if not dietro:
				p.velo(dove, r, colore_del_gas(i), alfa, i, 0.45, 1.15 + t * 0.5, giro)
			continue
		var q := clampf(coda / (1.75 + P.caso(i + 71) * 0.75), 0.0, 1.0)
		if q >= 1.0:
			continue
		if q <= 0.0:
			if not dietro:
				p.velo(dove, r, colore_del_gas(i), alfa, i, 0.45, 1.6, giro)
			continue
		var ora := _verso_la_stella(dove, q)
		var prima := _verso_la_stella(dove, maxf(0.0, q - 0.03))
		if (sin(ora[1]) > 0.0 or q < 0.06) == dietro:
			continue
		var a: Vector2 = ora[0]
		p.velo(a, r * lerpf(1.0, 0.42, q), colore_del_gas(i).lerp(Color.WHITE, q * 0.7),
			alfa * (1.0 + q * 0.35) * (1.0 - smoothstep(0.92, 1.0, q)), i, (a - (prima[0] as Vector2)).angle(),
			1.6 + 3.0 * sin(PI * clampf(q * 1.1, 0.0, 1.0)), i)


## La strada del Grumo preso, dal suo posto alla stella (MotiDegliEventi.caduta).
static func _verso_la_stella(da: Vector2, e: float) -> Array:
	return MotiDegliEventi.caduta(P.STELLA + Vector2(0.0, 7.0), da, e, {"giro": Vector3(0.5, 1.7, 4.2),
		"raggio": P.RAGGIO_CALDO, "stretto": 0.75, "disteso": 0.42, "piano": Vector2(P.SCHIACCIATO, P.INCLINATO)})


## La strada del Grumo non preso: fino al disco, un giro, e fuori come da una fionda. Ogni punto e
## [x, y, davanti, lunghezza fatta].
static func strada_della_fionda(p: P) -> Array:
	var punti: Array = []
	var inizio := MotiDegliEventi.centro_del_grumo(MotiDegliEventi.FINE_DELLA_CADUTA)
	var sul_disco := p.piano(178.0, -0.7)
	for i in 30:
		var q := inizio.bezier_interpolate(inizio + Vector2(95, 30), sul_disco - Vector2(82, 68), sul_disco, i / 30.0)
		punti.append([q, false, 0.0])
	for i in 60:
		var b := lerpf(-0.7, 3.2, i / 60.0)
		punti.append([p.piano(178.0, b), sin(b) > -0.05, 0.0])
	var uscita := p.piano(178.0, 3.2)
	for i in 45:
		punti.append([uscita.bezier_interpolate(uscita - Vector2(2, 120), Vector2(50, 112), Vector2(520, 118), i / 45.0),
			true, 0.0])
	var fatta := 0.0
	for i in range(1, punti.size()):
		fatta += (punti[i][0] as Vector2).distance_to(punti[i - 1][0])
		punti[i][2] = fatta
	return punti


## [dove, davanti, direzione] a "d" lungo la strada.
static func _sulla_strada(strada: Array, d: float) -> Array:
	if d <= 0.0:
		var verso: Vector2 = ((strada[1][0] as Vector2) - strada[0][0]).normalized()
		return [(strada[0][0] as Vector2) + verso * d, false, verso.angle()]
	var basso := 0
	var alto := strada.size() - 1
	while alto - basso > 1:
		var meta := (basso + alto) >> 1
		if strada[meta][2] < d:
			basso = meta
		else:
			alto = meta
	var a: Vector2 = strada[basso][0]
	var b: Vector2 = strada[alto][0]
	var f: float = (d - strada[basso][2]) / maxf(strada[alto][2] - strada[basso][2], 0.001)
	return [a.lerp(b, f), strada[alto][1], (b - a).angle()]


## Il Grumo non preso, "coda" secondi dopo la fine della finestra: corre in fila sulla strada della fionda.
static func fionda(p: P, coda: float, dietro: bool) -> void:
	var t := MotiDegliEventi.FINE_DELLA_CADUTA
	var centro := MotiDegliEventi.centro_del_grumo(t)
	var strada := strada_della_fionda(p)
	var fatta := 56.0 * coda + 62.0 * coda * coda
	var stira := 1.0 + 1.5 * smoothstep(0.2, 2.2, coda) + 1.2 * smoothstep(2.6, 4.0, coda)
	var largo := lerpf(1.0, 0.3, smoothstep(0.0, 1.5, coda)) + 0.25 * smoothstep(3.0, 4.2, coda)
	var fila := smoothstep(0.0, 0.7, coda)
	for i in GRUMI:
		var s := MotiDegliEventi.soffio(centro, i, t, p.secondi, 0.7, 0.42)
		var da: Vector2 = s[0]
		var d := da - centro
		var su_strada := _sulla_strada(strada, fatta + d.x * (stira if d.x < 0.0 else lerpf(1.0, 0.6, fila)))
		if (su_strada[1] or coda < 0.12) == dietro:
			continue
		var normale: float = su_strada[2] + PI / 2.0
		var dove: Vector2 = (da + Vector2(fatta, fatta * 0.3)).lerp(su_strada[0] + Vector2.from_angle(normale) * d.y * largo, fila)
		var testa := clampf((d.x + 60.0) / 110.0, 0.0, 1.0)
		p.velo(dove, s[1] * lerpf(1.0, lerpf(0.42, 0.8, testa), fila), colore_del_gas(i).lerp(Color.WHITE, 0.35 * fila * testa),
			0.62 * lerpf(1.0, 1.25, fila), i, lerpf(0.45, su_strada[2], fila), lerpf(1.5, 2.3 - testa * 0.7, fila),
			lerpf(p.secondi * 0.3 + i, i, fila))
	for i in 46:
		var su_strada := _sulla_strada(strada, fatta - 20.0 - P.caso(i + 90) * 150.0 * stira * 0.8)
		if su_strada[1] == dietro:
			continue
		var scarto := Vector2.from_angle(su_strada[2] + PI / 2.0) * (P.caso(i + 140) - 0.5) * 46.0 * largo
		p.grano((su_strada[0] as Vector2) + scarto, 2.0 + P.caso(i + 200) * 2.6,
			ColoriDegliOggetti.GAS_DEL_GRUMO[3] if i % 3 else Color.WHITE, fila * (0.35 + 0.6 * P.caso(i + 260)))


# ---------- il Berillio-8 ----------

## Una particella alfa: due protoni e due neutroni.
static func alfa(p: P, c: Vector2, r: float, seme: int, giro: float) -> void:
	var posti := [Vector3(-0.62, -0.5, 0), Vector3(0.6, -0.62, 1), Vector3(-0.5, 0.66, 1), Vector3(0.66, 0.52, 0)]
	for i in 4:
		var v: Vector3 = posti[i]
		p.solido(c + Vector2(v.x, v.y) * r, r * 0.86, ColoriDegliOggetti.PROTONE if v.z > 0.0 else ColoriDegliOggetti.NEUTRONE,
			{"seme": seme * 5 + i, "ry": giro * 6.0 + i, "rx": float(i), "orlo": maxf(1.4, r * 0.11), "inc": 0.16})


## La luce che corre tra uno strato e l'altro, dal cuore in fuori: "anelli" sono i contorni degli strati, dal cuore.
static func corrente(p: P, anelli: Array, u: float, colore: Color, forza: float) -> void:
	for i in anelli.size():
		var a := forza * exp(-pow((u * (anelli.size() + 1) - i) / 1.1, 2))
		if a < 0.03:
			continue
		var punti: Array = anelli[i]
		for k in punti.size() - 1:
			if k % 4 == 3:
				continue
			tratto_di_luce(p, punti[k], punti[k + 1], Vector2(5.0, 2.3), colore, Vector2(a * 0.33, a))


## Un tratto di luce tra due punti: l'alone e il filo, con le loro mezze larghezze ("largo") e quanto si vedono ("alfa").
static func tratto_di_luce(p: P, da: Vector2, a: Vector2, largo: Vector2, colore: Color, alfa: Vector2) -> void:
	var lato := (a - da).orthogonal().normalized()
	for k in 2:
		p.poligono([da + lato * largo[k], a + lato * largo[k], a - lato * largo[k], da - lato * largo[k]], colore, alfa[k])


static func berillio(p: P, t: float, cuore: Vector2, anelli: Array) -> void:
	if t > 0.3:
		corrente(p, anelli, (t - 0.31) / 0.19, ColoriDegliOggetti.LAMPO_DELL_EVENTO, 1.0)
	if t > 0.74:
		corrente(p, anelli, (t - 0.75) / 0.17, ColoriDegliOggetti.NUCLEO_NELL_EVENTO, 0.8)
	var giu := clampf((t - 0.02) / 0.3, 0.0, 1.0)
	var caduta := smoothstep(0.0, 1.0, giu) * 0.4 + giu * giu * 0.6
	var su := clampf((t - 0.76) / 0.22, 0.0, 1.0)
	var k := caduta if t < 0.76 else 1.0 - pow(su, 1.25)
	var a := smoothstep(0.0, 0.07, t) * (1.0 - smoothstep(0.93, 1.0, t))
	var gonfio := 1.0 + 0.22 * exp(-pow((t - 0.35) / 0.05, 2))
	var trema := sin(t * 190.0) * (1.0 + 3.0 * smoothstep(0.55, 0.76, t)) if t > 0.33 and t < 0.76 else 0.0
	var dove := func(l: int, q: float) -> Vector2:
		var b := (2.6 if l else -0.55) + (1.0 - q) * 2.6
		var d := 25.0 + 98.0 * (1.0 - q)
		return cuore + Vector2(cos(b) * d - 4.0 * (1.0 - q), sin(b) * d * 1.02)
	for l in 2:
		if giu < 1.0 or su > 0.0:
			for i in range(14, 0, -1):
				var q := k - i * 0.034 * (1.0 - caduta * 0.5) if t < 0.76 else minf(1.0, k + i * 0.03)
				p.grano(dove.call(l, maxf(-0.6, q)), 9.0 - i * 0.5,
					ColoriDegliOggetti.NUCLEO_NELL_EVENTO if i % 2 else ColoriDegliOggetti.GIGANTE_ROSSA,
					a * (1.0 - i / 15.0) * 0.85)
		var c: Vector2 = dove.call(l, k)
		c.x += trema * (-1.0 if l else 1.0)
		alfa(p, c, 21.0 * gonfio * (1.0 if a > 0.01 else 0.0), l + 1, t * (-5.0 if l else 5.0) * (1.0 - caduta * 0.85) + l)
	p.spruzzo(cuore, (t - 0.32) / 0.26, 18, ColoriDegliOggetti.LAMPO_DELL_EVENTO, 104.0, 0, 1.0)
	p.spruzzo(cuore, (t - 0.76) / 0.2, 12, ColoriDegliOggetti.NUCLEO_NELL_EVENTO, 84.0, 40, 1.0)


# ---------- il Raggio cosmico ----------

## Un nucleo: nucleoni su un guscio, rossi e chiari.
static func nucleo(p: P, c: Vector2, raggio: float, quanti: int, giro: float, a: float) -> void:
	if a <= 0.01:
		return
	var nucleoni: Array = []
	for i in quanti:
		var k := i + 0.5
		var z0 := 1.0 - 2.0 * k / quanti
		var q := sqrt(1.0 - z0 * z0)
		var f := k * 2.4 + giro
		var y := z0 * cos(giro * 0.6) - sin(f) * q * sin(giro * 0.6)
		var z := z0 * sin(giro * 0.6) + sin(f) * q * cos(giro * 0.6)
		nucleoni.append([z, cos(f) * q, y, i])
	nucleoni.sort_custom(func(x, y): return x[0] < y[0])
	for n: Array in nucleoni:
		p.solido(c + Vector2(n[1], n[2]) * raggio, raggio * 0.62,
			ColoriDegliOggetti.PROTONE if n[3] % 2 else ColoriDegliOggetti.NEUTRONE,
			{"seme": n[3], "ry": giro + n[3], "a": a, "inc": n[0] * 0.15, "orlo": 0.8})


## La scia che entra da in alto a sinistra fino al colpo "urto".
static func _fascio(p: P, t: float, urto: Vector2) -> void:
	var da := Vector2(-90, -30)
	var an := (urto - da).angle()
	var lunga := da.distance_to(urto)
	var fatto := clampf((t - 0.15) / 0.15, 0.0, 1.0)
	var via := 1.0 - smoothstep(0.34, 0.72, t)
	if fatto <= 0.0 or via <= 0.0:
		return
	var verso := Vector2.from_angle(an)
	var testa := da + verso * lunga * fatto
	var raggio := ColoriDegliOggetti.RAGGIO_DELL_EVENTO
	p.scheggia(testa, an, lunga * fatto, 11.0 * via, raggio.darkened(0.4), 0.5 * via)
	p.scheggia(testa, an, lunga * fatto * 0.96, 5.5 * via, raggio, via)
	if fatto < 1.0:
		p.solido(testa, 9.0, raggio.lightened(0.8), {"inc": 0.6, "ry": t * 40.0})
	for i in 34:
		var f := (i + 0.5) / 34.0
		if f > fatto:
			break
		var d := maxf(0.0, t - 0.15 - f * 0.15) * 130.0 * (1.0 if i % 2 else -1.0) * P.caso(i + 2)
		p.grano(da + verso * lunga * f + verso.orthogonal() * -d, 5.5 - P.caso(i + 2) * 2.5,
			raggio if i % 3 else raggio.lightened(0.8), via * clampf(1.3 - absf(d) / 70.0, 0.0, 1.0))


static func raggio_cosmico(p: P, t: float) -> void:
	var urto := p.piano(MotiDegliEventi.RAGGIO_DEI_CORPI, 1.0)
	_fascio(p, t, urto)
	var dove := MotiDegliEventi.nucleo_del_raggio(t, p)
	if t < 0.3:
		nucleo(p, dove, 14.0, 12, t * 9.0, smoothstep(0.0, 0.08, t))
		return
	var e := (t - 0.3) / 0.7
	var an := (urto - Vector2(-90, -30)).angle()
	var chiaro := ColoriDegliOggetti.RAGGIO_DELL_EVENTO.lightened(0.8)
	for i in 9:
		var b := an - 0.75 + i * 0.19
		var d := 210.0 * (1.0 - pow(1.0 - e, 2)) * (0.55 + 0.5 * P.caso(i + 7))
		p.scheggia(urto + Vector2.from_angle(b) * d, b, d * 0.7, 3.4,
			ColoriDegliOggetti.RAGGIO_DELL_EVENTO if i % 2 else chiaro, clampf(1.1 - e * 1.5, 0.0, 1.0))
	for i in 26:
		var b := P.caso(i + 61) * TAU
		var d := 78.0 * sqrt(clampf(e * 1.4, 0.0, 1.0)) * (0.3 + P.caso(i + 4))
		p.velo(urto + Vector2(cos(b) * d, sin(b) * d * 0.55 - 22.0 * e), 9.0 + 15.0 * P.caso(i + 33),
			ColoriDegliOggetti.LAMPO_DELL_EVENTO, 0.75 * pow(1.0 - clampf(e * 1.15, 0.0, 1.0), 1.3), i, b, 1.2, i)
	p.spruzzo(urto, e * 2.2, 18, chiaro, 92.0, 12, 0.75)
	if e < 0.16:
		p.solido(urto, 34.0 * (1.0 - e * 6.0), ColoriDegliOggetti.LAMPO_DELL_EVENTO, {"inc": 0.6, "grande": true})
	for i in 2:
		var d := (150.0 if i == 0 else 120.0) * (1.0 - pow(1.0 - e, 1.8))
		p.solido(urto + Vector2.from_angle(an + (0.35 if i == 0 else -1.15)) * d, 8.0,
			ColoriDegliOggetti.PROTONE if i else ColoriDegliOggetti.NEUTRONE,
			{"ry": t * 20.0, "a": clampf(1.4 - e * 1.6, 0.0, 1.0), "orlo": 0.8})
	nucleo(p, dove, 14.0, 10, 2.7 + (t - 0.3) * 16.0 * (1.0 - e * 0.6), 1.0 - smoothstep(0.8, 1.0, t))


# ---------- il Brillamento di nana rossa ----------

static func brillamento(p: P, t: float, dietro: bool) -> void:
	if dietro:
		_nana_rossa(p, t)
	elif t >= 0.33:
		_plasma(p, t)


static func _nana_rossa(p: P, t: float) -> void:
	var c := MotiDegliEventi.nana_rossa(t)
	var l := 0.0 if t < 0.32 else pow(1.0 - clampf((t - 0.32) / 0.4, 0.0, 1.0), 1.4)
	var verso := (PittoreDegliEventi.STELLA - c).angle()
	var rossa := ColoriDegliOggetti.NANA_ROSSA
	for i in 26:
		var b := i / 26.0 * TAU
		p.velo(c + Vector2.from_angle(b) * 50.0, 13.0 + 5.0 * sin(t * 20.0 + i * 2),
			ColoriDegliOggetti.STELLA_NANA_ROSSA[3] if i % 2 else rossa, 0.42 + 0.4 * l, i, b, 1.5, i)
	p.solido(c, 52.0, rossa, {"seme": 4, "onda": 0.02, "ry": t * 1.6, "inc": -0.02 + 0.3 * l, "grande": true})
	for i in 7:
		var b := i * 1.7 + t * 1.6
		if cos(b) < 0.15:
			continue
		p.solido(c + Vector2(sin(b) * 40.0, -24.0 + P.caso(i + 3) * 52.0), 5.0 + 4.0 * P.caso(i),
			ColoriDegliOggetti.STELLA_NANA_ROSSA[0], {"sx": cos(b), "sy": 0.7, "seme": i, "inc": -0.2})
	_archi(p, t, c, verso)
	if l > 0.01:
		_lampo_della_nana(p, t, c + Vector2.from_angle(verso - 0.3) * 54.0, l)


## Gli archi del campo magnetico, che si gonfiano e si spezzano.
static func _archi(p: P, t: float, c: Vector2, verso: float) -> void:
	var cresce := smoothstep(0.14, 0.33, t)
	var al := cresce * (1.0 - smoothstep(0.33, 0.37, t))
	if al <= 0.01:
		return
	var archi := [Vector3(verso - 0.3, 0.44, 92), Vector3(verso + 0.3, 0.3, 60), Vector3(verso - 0.95, 0.27, 56)]
	for j in 3:
		var arco: Vector3 = archi[j]
		var tr := 1.0 + 0.06 * sin(t * 60.0 + j * 2)
		var sul_arco := func(k: int) -> Vector2:
			var f := k / 15.0
			var d := 49.0 + arco.z * cresce * sin(PI * f) * tr
			return c + Vector2.from_angle(arco.x - arco.y + 2.0 * arco.y * f) * d
		for k in 15:
			var a: Vector2 = sul_arco.call(k)
			var b: Vector2 = sul_arco.call(k + 1)
			var an := (b - a).angle()
			var n := Vector2(-sin(an), cos(an)) * (3.0 if j else 4.6)
			p.velo(a, 9.0, ColoriDegliOggetti.NANA_ROSSA, 0.5 * al, k + j * 20, an, 1.6)
			p.poligono([a + n, b + n, b - n, a - n],
				ColoriDegliOggetti.BRILLAMENTO_DI_NANA_ROSSA if (k + int(t * 40.0)) % 4 else Color.WHITE, al)


static func _lampo_della_nana(p: P, t: float, c: Vector2, l: float) -> void:
	var azzurro := ColoriDegliOggetti.BRILLAMENTO_DI_NANA_ROSSA
	for i in 10:
		p.velo(c + Vector2(P.caso(i) - 0.5, P.caso(i + 6) - 0.5) * 26.0, 20.0 + 46.0 * l,
			azzurro if i % 2 else Color.WHITE, 0.6 * l, i, i, 1.2, t * 6.0 + i)
	for i in 18:
		var b := i / 18.0 * TAU + 0.1
		var k := 0.5 + 0.7 * P.caso(i + 31)
		p.scheggia(c + Vector2.from_angle(b) * (30.0 + 120.0 * l * k), b, 80.0 * l * k + 20.0, 4.5 * l,
			azzurro if i % 2 else Color.WHITE, l)
	p.solido(c, 17.0 * l + 2.0, Color.WHITE, {"seme": 6, "onda": 0.1, "inc": 0.6, "ry": t * 5.0, "a": l})


## La nube di plasma che arriva sulla stella e le scorre attorno.
static func _plasma(p: P, t: float) -> void:
	var c := MotiDegliEventi.nana_rossa(0.35)
	for i in 84:
		var e := (t - 0.33 - P.caso(i + 11) * 0.1) / 0.56
		if e <= 0.0 or e >= 1.0:
			continue
		var verso := 1.0 if i % 2 else -1.0
		var lato := P.caso(i + 40)
		var raggio := 163.0 + P.caso(i + 5) * 30.0
		var b0 := PI * 1.25 + (lato - 0.5) * 0.5
		var qa := clampf(e / 0.32, 0.0, 1.0)
		var sul_bordo := PittoreDegliEventi.STELLA + Vector2.from_angle(b0) * raggio
		var dove := Vector2.ZERO
		var an := 0.0
		if qa < 1.0:
			var k := 1.0 - pow(1.0 - qa, 1.5)
			dove = (c + Vector2(44, 36)).lerp(sul_bordo, k) \
				+ Vector2(P.caso(i + 77) - 0.5, P.caso(i + 87) - 0.5) * 40.0 * sin(k * PI)
			an = (sul_bordo - c).angle()
		else:
			var k := (e - 0.32) / 0.68
			var b := b0 + verso * k * (1.2 + lato * 1.1)
			dove = PittoreDegliEventi.STELLA + Vector2.from_angle(b) * (raggio + k * 26.0)
			an = b + PI / 2.0
		p.velo(dove, 11.0 + 13.0 * P.caso(i + 21), ColoriDegliOggetti.BRILLAMENTO_DI_NANA_ROSSA.lerp(Color.WHITE, e * 0.5),
			0.78 * smoothstep(0.0, 0.08, e) * (1.0 - smoothstep(0.55, 1.0, e)), i, an, 1.5 + e, i)


# ---------- il Lampo gamma e onda gravitazionale ----------

static func lampo(p: P, t: float, dietro: bool) -> void:
	var c := MotiDegliEventi.POSTO_DEL_LAMPO
	if dietro:
		_onde(p, t, c)
		return
	if t < 0.5:
		var u := t / 0.5
		var a := TAU * 4.0 * u * u
		var d := 34.0 * (1.0 - u * u) + 9.0
		for verso: float in [-1.0, 1.0]:
			p.solido(c + Vector2(cos(a) * d, sin(a) * d * 0.6) * verso, 16.0, ColoriDegliOggetti.NANA_BIANCA,
				{"ry": a, "inc": 0.25})
		return
	var e := (t - 0.5) / 0.5
	var l := minf(1.0, e * 16.0) * pow(1.0 - e, 1.1)
	var an := -PI / 2.0 + 0.3
	for s: float in [0.0, PI]:
		p.scheggia(c, an + s + PI, 640.0 * minf(1.0, e * 7.0), 24.0 * l, ColoriDegliOggetti.LAMPO_GAMMA,
			minf(1.0, l * 1.5))
	for i in 16:
		var b := i / 16.0 * TAU
		p.scheggia(c + Vector2.from_angle(b) * (26.0 + 74.0 * l), b, 46.0, 10.0,
			ColoriDegliOggetti.LAMPO_GAMMA.darkened(0.12), l)
	p.solido(c, 20.0 + 22.0 * l, Color.WHITE, {"inc": 0.4, "a": clampf(1.4 - e * 1.4, 0.0, 1.0), "grande": true})


static func _onde(p: P, t: float, c: Vector2) -> void:
	for k in 9:
		var na := 0.5 * (1.0 - pow(0.72, k)) / (1.0 - pow(0.72, 9))
		var e := t - na
		if e < 0.0:
			continue
		var r := 14.0 + e * 900.0
		var f := clampf(1.0 - e * 1.7, 0.0, 1.0) * 0.5
		var s := 1.12 if k % 2 else 0.88
		if f > 0.0:
			p.anello(c, Vector2(r * s, r / s), 5.0 + k, 30, ColoriDegliOggetti.ONDA_GRAVITAZIONALE, f, 0.0, 0.3)
