class_name DisegniDegliEventiLontani
extends RefCounted
## La Galassia nana, la Collisione nel disco di detriti, lo Sciame di meteore e lo Scontro tra ammassi nella vista
## stella, dai disegni di riferimento (R-COS-2231 - R-COS-2235). Ogni funzione disegna con il pittore il momento "t"
## del moto, da 0 a 1; "dietro" e la parte dietro la stella.

const P := preload("res://vista/pittore_degli_eventi.gd")
const COLPO := 0.3
const CORPO_DEL_DISCO := MotiDegliEventi.RAGGIO_DEI_CORPI
const DOVE_COLLIDE := MotiDegliEventi.ANGOLO_DELLA_COLLISIONE


# ---------- la Galassia nana ----------

static func galassia(p: P, t: float, dietro: bool) -> void:
	var f0 := MotiDegliEventi.angolo_della_nana(t)
	var prima := p.velatura
	p.velatura *= P.entra(t, 0.08, 0.93)
	_correnti(p, t, f0, dietro)
	if (sin(f0) > 0.12) != dietro:
		_nucleo_della_galassia(p, t, f0)
	p.velatura = prima


## Le stelle strappate, lungo l'orbita: quelle dietro la stella e quelle davanti.
static func _correnti(p: P, t: float, f0: float, dietro: bool) -> void:
	var cresce := 0.25 + 0.75 * smoothstep(0.05, 0.75, t)
	var giovani := ColoriDegliOggetti.STELLE_GIOVANI
	var vecchie := ColoriDegliOggetti.STELLE_VECCHIE
	var chiare := ColoriDegliOggetti.STELLE_DELLA_NANA_IN_ARRIVO
	for i in 640:
		var avanti := i % 5 < 2
		var d := pow(P.caso(i + 13), 0.8) * (1.7 if avanti else 2.9) * cresce
		var f := f0 + (-d if avanti else d)
		if (sin(f) > 0.12) == dietro:
			continue
		var l := (P.caso(i + 41) + P.caso(i + 71) - 1.0) * (14.0 + d * 20.0) + (-10.0 if avanti else 10.0) * d
		var br := 0.55 + 0.45 * sin(t * 30.0 + i * 2.1)
		p.grano(MotiDegliEventi.orbita_della_nana(f, l), 1.2 + 2.6 * pow(P.caso(i + 6), 3.0) * (1.0 - d * 0.15),
			giovani if i % 7 == 0 else (vecchie if i % 3 else chiare), (1.0 - d / 3.4) * (0.55 + 0.45 * br))
	for i in 30:
		var d := (i / 30.0 - 0.4) * 2.2 * cresce
		var f := f0 + d
		if (sin(f) > 0.12) == dietro:
			continue
		var a := MotiDegliEventi.orbita_della_nana(f, (P.caso(i) - 0.5) * 18.0)
		var b := MotiDegliEventi.orbita_della_nana(f + 0.05)
		p.velo(a, 26.0 - absf(d) * 9.0, vecchie if i % 2 else chiare, 0.34, i, (b - a).angle(), 1.9, i)


static func _nucleo_della_galassia(p: P, t: float, f0: float) -> void:
	var c := MotiDegliEventi.orbita_della_nana(f0)
	var an := (MotiDegliEventi.orbita_della_nana(f0 - 0.06) - c).angle() + 0.35
	var vecchie := ColoriDegliOggetti.STELLE_VECCHIE
	var chiare := ColoriDegliOggetti.STELLE_DELLA_NANA_IN_ARRIVO
	for i in 16:
		p.velo(c + Vector2((P.caso(i) - 0.5) * 80.0, (P.caso(i + 9) - 0.5) * 40.0), 26.0, vecchie, 0.3, i, an, 1.4, i)
	for i in 210:
		var d := sqrt(i / 210.0)
		var b := i % 2 * PI + d * 5.2 + t * 5.0 + (P.caso(i) - 0.5) * 0.9
		var dove := c + Vector2(cos(b) * d * 66.0, sin(b) * d * 27.0).rotated(an)
		var colore := chiare if d < 0.7 else vecchie
		if d >= 0.35 and i % 6 == 0:
			colore = ColoriDegliOggetti.STELLE_GIOVANI
		p.grano(dove, 6.2 - d * 3.2, colore, 1.0)
	p.solido(c, 10.0, chiare.lightened(0.4), {"ry": t * 3.0, "inc": 0.5, "grande": true})


# ---------- la Collisione nel disco di detriti ----------

static func collisione(p: P, t: float, dietro: bool) -> void:
	if t < COLPO:
		_corpo(p, t, 0, dietro)
		_corpo(p, t, 1, dietro)
		return
	_polvere(p, t, dietro)
	_schegge(p, t, dietro)
	if not dietro:
		var c := p.piano(CORPO_DEL_DISCO, DOVE_COLLIDE)
		var e := t - COLPO
		p.spruzzo(c, e / 0.3, 22, ColoriDegliOggetti.POLVERE_ILLUMINATA, 120.0, 5, 0.7)
		if e < 0.07:
			p.solido(c, 50.0 * (1.0 - e * 13.0), Color.WHITE, {"inc": 0.6, "grande": true})


static func _corpo(p: P, t: float, l: int, dietro: bool) -> void:
	var b := DOVE_COLLIDE - (2.5 if l else 0.75) * (1.0 - clampf(t / COLPO, 0.0, 1.0))
	if (sin(b) > 0.0) == dietro:
		return
	var r := 19.0 if l else 14.0
	for i in range(16, 0, -1):
		p.velo(p.piano(CORPO_DEL_DISCO + (P.caso(i + l * 20) - 0.5) * 14.0, b - i * (0.045 if l else 0.03)),
			r * (0.95 - i * 0.035), ColoriDegliOggetti.POLVERE_DEL_DISCO, 0.5 * (1.0 - i / 17.0), i, 0.0, 1.7, i)
	p.solido(p.piano(CORPO_DEL_DISCO, b), r, ColoriDegliOggetti.ASTEROIDI[0 if l else 3],
		{"seme": 3 if l else 7, "onda": 0.17, "ry": t * (14.0 if l else -11.0), "a": smoothstep(0.0, 0.06, t), "orlo": 1.0})


static func _polvere(p: P, t: float, dietro: bool) -> void:
	var e := (t - COLPO) / 0.7
	var u := e * 2.66
	var a := 1.0 - smoothstep(0.78, 1.0, e)
	var chiara := ColoriDegliOggetti.POLVERE_ILLUMINATA
	for i in 330:
		var v := P.caso(i + 3) + P.caso(i + 103) - 1.0
		var b := DOVE_COLLIDE + u * 0.42 + v * 3.0 * (1.0 - exp(-u * 1.5))
		if (sin(b) > 0.0) == dietro:
			continue
		var r := CORPO_DEL_DISCO + v * -24.0 + (P.caso(i + 53) - 0.5) * 44.0 * smoothstep(0.0, 0.4, e)
		var h := (30.0 + 90.0 * P.caso(i + 9)) * sin(PI * clampf(e * 1.7 + 0.05, 0.0, 1.0)) * exp(-absf(v) * 1.5) \
			* (P.caso(i + 19) - 0.25)
		var colore := Color.WHITE
		if i % 4:
			colore = chiara if i % 3 else ColoriDegliOggetti.POLVERE_DEL_DISCO.darkened(0.12)
		p.grano(p.piano(r, b) - Vector2(0, h), 0.9 + 2.4 * pow(P.caso(i + 31), 2.0), colore, a * (0.55 + 0.45 * P.caso(i + 71)))
	for i in 46:
		var v := (P.caso(i + 203) - 0.5) * 1.7
		var b := DOVE_COLLIDE + u * 0.42 + v * 2.6 * (1.0 - exp(-u * 1.5))
		if (sin(b) > 0.0) == dietro:
			continue
		var dove := p.piano(CORPO_DEL_DISCO + (P.caso(i + 253) - 0.5) * 26.0, b) - Vector2(0, 16.0 * (1.0 - e) * P.caso(i))
		p.velo(dove, 13.0 + 13.0 * P.caso(i + 223), ColoriDegliOggetti.POLVERE_DEL_DISCO if i % 2 else chiara,
			0.55 * a * smoothstep(0.0, 0.06, e), i, 0.0, 2.0, i)


static func _schegge(p: P, t: float, dietro: bool) -> void:
	var e := (t - COLPO) / 0.7
	for i in 15:
		var v := (i / 14.0 - 0.5) * 2.0
		var b := DOVE_COLLIDE + e * 1.1 + v * 1.9 * (1.0 - pow(1.0 - e, 2))
		if (sin(b) > 0.0) == dietro:
			continue
		var dove := p.piano(CORPO_DEL_DISCO + (P.caso(i + 5) - 0.5) * 60.0 * e, b)
		dove.y -= (26.0 + 60.0 * P.caso(i + 8)) * sin(PI * clampf(e * 1.5, 0.0, 1.0))
		p.solido(dove, 4.0 + 6.0 * P.caso(i + 2), ColoriDegliOggetti.ASTEROIDI[0 if i % 2 else 3],
			{"seme": i, "onda": 0.15, "ry": e * 14.0 + i, "rx": e * 9.0, "a": 1.0 - smoothstep(0.75, 1.0, e), "orlo": 0.8})


# ---------- lo Sciame di meteore ----------

static func sciame(p: P, t: float, dietro: bool) -> void:
	if dietro:
		_cometa(p, t)
	_scia(p, t, dietro)


static func _cometa(p: P, t: float) -> void:
	if t >= MotiDegliEventi.VIA_DELLA_COMETA:
		return
	var c := MotiDegliEventi.cometa(t)
	var an := (c - PittoreDegliEventi.STELLA).angle()
	var ve := (MotiDegliEventi.cometa(t - 0.02) - c).angle()
	var coda := ColoriDegliOggetti.CODA_DI_POLVERE
	for i in range(26, 0, -1):
		var f := i / 26.0
		var m := an + angle_difference(an, ve) * 0.55 * f
		p.velo(c + Vector2.from_angle(m) * 150.0 * f, 8.0 + 17.0 * f, coda.darkened(0.1) if i % 2 else coda,
			0.6 * (1.0 - f), i, m, 2.0, i)
	for lato: float in [-1.0, 0.0, 1.0]:
		p.scheggia(c + Vector2.from_angle(an) * -6.0, an + PI + lato * 0.07, 190.0 - absf(lato) * 50.0, 7.0 - absf(lato) * 2.0,
			ColoriDegliOggetti.CODA_DI_IONI, 0.75)
	for i in 40:
		var f := fmod(P.caso(i) + t * 1.6, 1.0)
		var m := an + angle_difference(an, ve) * 0.5 * f * P.caso(i + 8)
		p.grano(c + Vector2.from_angle(m) * f * 170.0 + Vector2(P.caso(i + 4) - 0.5, P.caso(i + 5) - 0.5) * 26.0 * f,
			3.6 - 2.0 * f, coda, 1.0 - f)
	for i in 9:
		p.velo(c + Vector2(P.caso(i) - 0.5, P.caso(i + 3) - 0.5) * 14.0, 19.0, ColoriDegliOggetti.CHIOMA, 0.5, i, i, 1.1,
			t * 4.0 + i)
	p.solido(c, 8.0, ColoriDegliOggetti.NUCLEO_DELLA_COMETA, {"seme": 5, "onda": 0.16, "ry": t * 12.0, "inc": 0.25})


## La scia sospesa che poi cade a strisce sottili e parallele.
static func _scia(p: P, t: float, dietro: bool) -> void:
	var giu := Vector2(-0.27, 0.963)
	var colori := [ColoriDegliOggetti.CODA_DELLA_SCIA, ColoriDegliOggetti.METEORA, Color.WHITE]
	for i in 150:
		var u := 0.1 + 0.8 * fmod(i * 0.618, 1.0)
		var nato := u * MotiDegliEventi.VIA_DELLA_COMETA
		if t < nato or (i % 3 == 0) != dietro:
			continue
		var o := MotiDegliEventi.cometa(nato) + Vector2(60.0 + (P.caso(i + 11) - 0.5) * 60.0, (P.caso(i + 21) - 0.5) * 34.0)
		var n := nato + 0.09 + 0.3 * P.caso(i + 3)
		var grande := i % 4 == 0
		var e := (t - n) / (0.15 + 0.13 * P.caso(i + 31))
		var sceso := o + Vector2(-26, 46) * maxf(0.0, minf(t, n) - nato)
		var colore: Color = colori[i % 3]
		if e <= 0.0:
			var b := 0.5 + 0.5 * sin(t * 50.0 + i * 1.9)
			p.grano(sceso, 3.4 if grande else 2.2, colore, smoothstep(0.0, 0.03, t - nato) * (0.35 + 0.5 * b))
			continue
		if e >= 1.0:
			continue
		var dove := sceso + giu * (130.0 + 330.0 * P.caso(i + 41)) * e * e
		var a := sin(PI * pow(e, 1.35))
		p.scheggia(dove, giu.angle(), (105.0 if grande else 46.0) * e + 6.0, 3.0 if grande else 1.7, colore,
			a * (1.0 if grande else 0.7))
		if grande and e > 0.55:
			for j in 4:
				var f := (e - 0.55) / 0.45
				p.grano(dove - giu * j * 14.0 + Vector2((P.caso(i + j) - 0.5) * 16.0 * f, 8.0 * f), 2.4 * (1.0 - f),
					ColoriDegliOggetti.METEORA, 1.0 - f)


# ---------- lo Scontro tra ammassi ----------

## Una galassia lontana vista di taglio: due facce per lato e il nucleo chiaro.
static func _lente(p: P, c: Vector2, r: float, an: float, colore: Color) -> void:
	var su := 1.0 if cos(an) >= 0.0 else -1.0
	var verso := Vector2.from_angle(an) * r
	var lato := verso.orthogonal() * -0.42 * su
	var a := c - verso * 1.7
	var b := c + verso * 1.7
	var chiaro := P.luce(colore, 0.4)
	var scuro := P.luce(colore, -0.35)
	p.triangolo(a, c - verso * 0.5 - lato, c + verso * 0.5 - lato, chiaro)
	p.triangolo(a, c + verso * 0.5 - lato, b, chiaro)
	p.triangolo(a, c - verso * 0.5 + lato, c + verso * 0.5 + lato, scuro)
	p.triangolo(a, c + verso * 0.5 + lato, b, scuro)
	p.solido(c, r * 0.42, ColoriDegliOggetti.NUCLEO_DELLA_GALASSIA, {"ry": an, "inc": 0.5})


static func scontro(p: P, t: float, dietro: bool) -> void:
	if not dietro:
		return
	var m := MotiDegliEventi.INCONTRO
	var x1 := lerpf(-150.0, 180.0, 1.0 - pow(1.0 - t / m, 1.25)) if t < m \
		else lerpf(180.0, 330.0, 1.0 - pow(1.0 - (t - m) / (1.0 - m), 1.6))
	var uno := Vector2(x1, 300)
	var due := Vector2(360.0 - x1, 372)
	var prima := p.velatura
	p.velatura *= P.entra(t, 0.08, 0.92)
	_gas_degli_ammassi(p, t, uno, due)
	var u := (t - m) / (1.0 - m)
	if u > 0.0:
		for k in 2:
			var q := u - k * 0.14
			if q <= 0.0:
				continue
			var raggio := 150.0 + 260.0 * q
			p.anello(PittoreDegliEventi.STELLA, Vector2(raggio, raggio), 9.0 * (1.0 - q) + 2.0, 40,
				ColoriDegliOggetti.GAS_DELL_AMMASSO if k else Color.WHITE, 0.9 * pow(maxf(0.0, 1.0 - q), 1.4), q, 0.12)
	_galassie(p, t, uno, due)
	p.velatura = prima


## Il gas arriva con le galassie, poi resta attorno alla stella.
static func _gas_degli_ammassi(p: P, t: float, uno: Vector2, due: Vector2) -> void:
	var m := MotiDegliEventi.INCONTRO
	var dopo := smoothstep(m - 0.05, m + 0.14, t)
	var rosa := ColoriDegliOggetti.GAS_DELL_AMMASSO
	for i in 92:
		var s := i % 2
		var b := P.caso(i + 3) * TAU
		var d := sqrt(P.caso(i + 13))
		var parte := Vector2(maxf(180.0, due.x) if s else minf(180.0, uno.x), due.y if s else uno.y) \
			+ Vector2(cos(b) * 150.0, sin(b) * 235.0) * d
		var raggio := 172.0 + 82.0 * P.caso(i + 23) + 10.0 * sin(t * 14.0 + i)
		var bb := b + t * (1.2 if s else -1.2)
		var fine := PittoreDegliEventi.STELLA + Vector2.from_angle(bb) * raggio
		var spento := rosa.darkened(0.28 if s else 0.44)
		p.velo(parte.lerp(fine, dopo), (24.0 + 24.0 * P.caso(i + 33)) * (1.0 - 0.15 * dopo),
			spento.lerp(rosa if i % 3 else rosa.lightened(0.6), dopo), 0.5 + 0.2 * dopo, i, bb + PI / 2.0,
			1.2 + 0.9 * dopo, i + t * 3.0)


## Gli aloni di materia oscura e le galassie passano oltre.
static func _galassie(p: P, t: float, uno: Vector2, due: Vector2) -> void:
	var oscura := ColoriDegliOggetti.MATERIA_OSCURA
	p.anello(uno, Vector2(150, 205), 6.0, 26, oscura, 0.6, t * 0.6, 0.3)
	p.anello(due, Vector2(118, 165), 6.0, 20, oscura, 0.6, -t * 0.8, 0.3)
	for i in 64:
		var s := 0 if i < 38 else 1
		var b := P.caso(i + 40) * TAU
		var d := sqrt(P.caso(i + 50))
		var dove := (due if s else uno) + Vector2(cos(b) * (108.0 if s else 138.0), sin(b) * (175.0 if s else 235.0)) * d
		var r := 5.5 + 9.0 * P.caso(i + 60)
		if i % 3:
			_lente(p, dove, r, P.caso(i + 70) * 3.1, ColoriDegliOggetti.GALASSIE_DELL_AMMASSO)
		else:
			p.solido(dove, r * 0.7, ColoriDegliOggetti.GALASSIE_DELL_AMMASSO, {"seme": i, "ry": t * 2.0, "inc": 0.25})
