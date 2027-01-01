class_name DisegniDegliEventiNegliStrati
extends RefCounted
## Gli eventi nella vista strati, dove il disco non c'e: il cielo sopra l'Accrescimento, dai disegni di riferimento
## per gli strati (R-COS-2400, R-COS-2238). Le coordinate sono quelle dei disegni: il cielo sta attorno a y = 128.

const P := preload("res://vista/pittore_degli_eventi.gd")
## Sotto questa altezza cominciano gli strati.
const FONDO_DEL_CIELO := 292.0


## Il Grumo: la nube arriva; preso cade sugli strati, non preso si disperde.
static func grumo(p: P, t: float, coda: float, preso: bool) -> void:
	var alfa := smoothstep(0.0, 0.14, t) * 0.62
	var centro := MotiDegliEventi.posto_negli_strati(MotiDegliEventi.GRUMO, t)
	for i in DisegniDegliEventiVicini.GRUMI:
		var s := MotiDegliEventi.soffio(centro, i, t, p.secondi, 0.55, 0.084)
		var dove: Vector2 = s[0]
		var r: float = s[1]
		var colore := DisegniDegliEventiVicini.colore_del_gas(i)
		var giro := p.secondi * 0.3 + i
		if coda < 0.0:
			p.velo(dove, r, colore, alfa, i, 0.45, 1.15 + t * 0.5, giro)
		elif preso:
			var q := clampf((coda - P.caso(i + 71) * 0.75) / 1.75, 0.0, 1.0)
			if q >= 1.0:
				continue
			var x := lerpf(dove.x, 24.0 + P.caso(i + 33) * 312.0, q * q)
			var fine := Vector2(x, FONDO_DEL_CIELO + pow((x - 180.0) / 180.0, 2) * 14.0)
			p.velo(Vector2(x, lerpf(dove.y, fine.y, q * q * q)), r * (1.0 - 0.45 * q),
				colore.lerp(ColoriDegliOggetti.CODA_DELLA_SCIA, q * q), alfa * (1.0 - smoothstep(0.86, 1.0, q)) * 1.1, i,
				PI / 2.0, 0.7 + q * 0.9, i)
		else:
			var q := clampf((coda - P.caso(i) * 0.3) / 1.7, 0.0, 1.0)
			var via := (dove - Vector2(180, 345)).normalized()
			p.velo(dove + Vector2(via.x * q * 90.0 + (P.caso(i + 3) - 0.5) * 80.0 * q,
				via.y * q * 50.0 + (P.caso(i + 9) - 0.5) * 40.0 * q), r * (1.0 + q * 0.9), colore, alfa * (1.0 - q), i, 0.45,
				1.5, giro)


static func berillio(p: P, t: float, cuore: Vector2) -> void:
	var r := 17.0 * smoothstep(0.0, 0.14, t)
	if r < 1.0:
		return
	var sep := pow((t - 0.78) / 0.22, 1.5) * 110.0 if t > 0.78 else sin(t * 60.0) * 2.0
	var prima := p.velatura
	p.velatura *= 1.0 - smoothstep(0.86, 1.0, t)
	for i in 16:
		var b := i / 16.0 * TAU
		p.scheggia(cuore + Vector2(cos(b) * r * 3.9, sin(b) * r * 1.9), b, r * (0.5 + 0.4 * absf(sin(t * 22.0 + i))), 4.5,
			ColoriDegliOggetti.NUCLEO_NELL_EVENTO, 0.9)
	DisegniDegliEventiVicini.alfa(p, cuore - Vector2(r * 1.45 + sep, 0), r, 1, t * 0.6)
	DisegniDegliEventiVicini.alfa(p, cuore + Vector2(r * 1.45 + sep, 0), r, 2, -t * 0.6)
	p.velatura = prima


static func raggio_cosmico(p: P, t: float) -> void:
	var fatto := clampf(t / 0.34, 0.0, 1.0)
	p.scheggia(Vector2(lerpf(-60.0, 420.0, fatto), lerpf(80.0, 172.0, fatto)), 0.2, 420.0, 10.0,
		ColoriDegliOggetti.RAGGIO_DELL_EVENTO, 1.0 - smoothstep(0.5, 1.0, t))


static func brillamento(p: P, t: float) -> void:
	var a := P.entra(t, 0.14, 0.9)
	var c := Vector2(lerpf(-60.0, 34.0, a), 126)
	var l := 0.0 if t < 0.26 else smoothstep(0.26, 0.32, t) * pow(1.0 - clampf((t - 0.32) / 0.64, 0.0, 1.0), 1.2)
	var azzurro := ColoriDegliOggetti.BRILLAMENTO_DI_NANA_ROSSA
	if l > 0.01:
		for i in 17:
			var q := -1.0 + i * 0.145
			var lunga := (90.0 + P.caso(i + 3) * 190.0) * l
			p.scheggia(c + Vector2(cos(q) * (60.0 + lunga), sin(q) * (54.0 + lunga)), q, lunga + 30.0,
				5.0 if i % 2 else 9.0, azzurro if i % 3 else Color.WHITE, 0.55 if i % 2 else 0.85)
	p.solido(c, 66.0, ColoriDegliOggetti.NANA_ROSSA, {"seme": 4, "onda": 0.015, "ry": t, "inc": 0.05, "grande": true})
	if l > 0.01:
		p.solido(c + Vector2(46, -12), 25.0 * (0.5 + 0.5 * l), Color.WHITE,
			{"seme": 6, "onda": 0.1, "inc": 0.5, "ry": t * 5.0})


static func galassia(p: P, t: float) -> void:
	var c := MotiDegliEventi.posto_negli_strati(MotiDegliEventi.GALASSIA, t)
	var an := 2.5
	var prima := p.velatura
	p.velatura *= P.entra(t, 0.16, 0.88)
	var vecchie := ColoriDegliOggetti.STELLE_VECCHIE
	var chiare := ColoriDegliOggetti.STELLE_DELLA_NANA_IN_ARRIVO
	for i in 420:
		var s := 1.0 if i % 3 else -1.0
		var d := 40.0 + (i / 420.0) * 520.0 * (0.6 + 0.4 * t)
		var cu := d * d * 0.00075 * s
		var k := (P.caso(i + 9) - 0.5) * (16.0 + d * 0.06)
		p.grano(c + Vector2(d * s, cu + k).rotated(an), 2.8 - i * 0.003, vecchie if i % 4 else chiare,
			0.95 - i * 0.0014)
	for i in 420:
		var q := i * 2.4 + t * 0.7
		var d := sqrt(i / 420.0)
		var colore := chiare if d < 0.7 else vecchie.darkened(0.12)
		p.grano(c + Vector2(cos(q) * d * 86.0, sin(q) * d * 38.0).rotated(an), 3.2 - d * 1.6, colore, 1.0)
	for i in 5:
		p.velo(c, 50.0 + i * 12.0, vecchie if i % 2 else chiare, 0.5, i, an, 2.0)
	p.velo(c, 24.0, chiare, 1.0, 3)
	p.velatura = prima


## La Collisione nel cielo: due corpi piccoli, poi la nube e le schegge.
static func collisione(p: P, t: float) -> void:
	var c := MotiDegliEventi.COLLISIONE_NEL_CIELO
	if t < 0.3:
		var d := 66.0 * (1.0 - pow(t / 0.3, 1.6))
		p.solido(c - Vector2(d + 8.0, d * 0.3), 16.0, ColoriDegliOggetti.ASTEROIDI[0],
			{"seme": 3, "onda": 0.22, "ry": t * 12.0, "orlo": 1.5})
		p.solido(c + Vector2(d + 7.0, d * 0.34), 12.0, ColoriDegliOggetti.ASTEROIDI[3],
			{"seme": 7, "onda": 0.24, "ry": -t * 14.0, "orlo": 1.5})
		return
	var e := (t - 0.3) / 0.7
	var prima := p.velatura
	p.velatura *= 1.0 - smoothstep(0.75, 1.0, e)
	for i in 160:
		var b := P.caso(i + 3) * TAU
		var v := 0.35 + P.caso(i + 60) * 0.65
		var d := v * (18.0 + 62.0 * sqrt(e))
		p.grano(c + Vector2(-16.0 * e + cos(b) * d * 1.25, 6.0 * e + sin(b) * d * 0.5), 2.6 * (1.0 - v * 0.55),
			ColoriDegliOggetti.POLVERE_ILLUMINATA if i % 4 else ColoriDegliOggetti.STELLE_GIOVANI, 0.95 - v * 0.35)
	for i in 9:
		var b := i / 9.0 * TAU + 0.3
		var d := 24.0 + 74.0 * sqrt(e)
		p.solido(c + Vector2(cos(b) * d, sin(b) * d * 0.5), 6.0 - e * 2.5, ColoriDegliOggetti.ASTEROIDI[3],
			{"seme": i, "ry": e * 9.0 + i})
	if e < 0.3:
		p.solido(c, 24.0 * (1.0 - e * 2.6), Color.WHITE, {"inc": 0.6})
	p.velatura = prima


static func sciame(p: P, t: float) -> void:
	for i in 38:
		var e := (t - i / 38.0 * 0.66) / 0.3
		if e <= 0.0 or e >= 1.0:
			continue
		var an := lerpf(1.35, 2.95, P.caso(i * 3 + 2))
		var dove := Vector2(300, 30) + Vector2.from_angle(an) * (40.0 + e * (380.0 + P.caso(i) * 240.0))
		if dove.y > FONDO_DEL_CIELO:
			continue
		var a := e / 0.12 if e < 0.12 else 1.0 - smoothstep(0.65, 1.0, e)
		var k := 0.75 if i % 3 else 1.25
		p.scheggia(dove, an, 120.0 + P.caso(i + 8) * 90.0, 7.0 * k, ColoriDegliOggetti.CODA_DELLA_SCIA, a)
		p.solido(dove, 7.0 * k, ColoriDegliOggetti.METEORA, {"seme": i, "ry": t * 20.0, "a": a, "inc": 0.3})


static func scontro(p: P, t: float) -> void:
	var m := MotiDegliEventi.INCONTRO
	var k := (t - m) / m if t < m else (t - m) / (1.0 - m)
	var dove := Vector2(180, 134)
	var grande := dove - Vector2(k * 92.0, 0)
	var piccolo := dove + Vector2(k * 128.0, -k * 26.0)
	var dop := maxf(0.0, k)
	var prima := p.velatura
	p.velatura *= P.entra(t, 0.12, 0.88)
	p.anello(grande, Vector2(96, 80), 8.0, 22, ColoriDegliOggetti.MATERIA_OSCURA, 0.95, t * 0.5)
	p.anello(piccolo, Vector2(56, 48), 7.0, 14, ColoriDegliOggetti.MATERIA_OSCURA, 0.95, -t)
	var gas_grande := grande.lerp(dove, dop * 0.75)
	var gas_piccolo := piccolo.lerp(dove, dop * 0.75)
	var rosa := ColoriDegliOggetti.GAS_DELL_AMMASSO
	for i in 7:
		var sparso := Vector2(P.caso(i + 11) - 0.5, P.caso(i + 21) - 0.5)
		p.velo(Vector2(gas_grande.x, dove.y) + sparso * 56.0, 40.0 + dop * 6.0, rosa.darkened(0.2), 0.6, i, 0.0, 1.2,
			t * 1.4 + i)
		p.velo(Vector2(gas_piccolo.x, lerpf(piccolo.y, dove.y, dop * 0.7)) + sparso * 34.0, 26.0 + dop * 6.0, rosa, 0.6,
			i + 3, 0.0, 1.0, -t * 1.6 - i)
	if dop > 0.06:
		for i in range(-4, 5):
			p.scheggia(Vector2(gas_piccolo.x + 48.0 + 10.0 * cos(i * 0.3), dove.y + i * 13.0), i * 0.22, 30.0, 7.0, rosa, dop)
	for i in 46:
		var g := i < 30
		var r := (82.0 if g else 46.0) * sqrt(P.caso(i + 5))
		var b := P.caso(i + 40) * TAU
		p.rombo((grande if g else piccolo) + Vector2(cos(b), sin(b) * 0.82) * r, 7.0 - P.caso(i) * 3.0,
			ColoriDegliOggetti.GALASSIE_DELL_AMMASSO, 1.0, 0.75)
	p.velatura = prima
