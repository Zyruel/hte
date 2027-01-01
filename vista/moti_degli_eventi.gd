class_name MotiDegliEventi
extends RefCounted
## Quanto dura il moto di ogni evento a schermo, dove si tocca, e come muove e tinge la stella e il suo disco
## (R-COS-2227 - R-COS-2238, R-COS-2247 - R-COS-2255). Solo conti, senza schermo: i numeri sono quelli dei disegni.
##
## Il moto e piu lungo della finestra del tocco e continua dopo, che l'evento sia preso o no (R-COS-2245).

const GRUMO := "Grumo di gas in caduta"
const BERILLIO := "Berillio-8"
const RAGGIO := "Raggio cosmico"
const BRILLAMENTO := "Brillamento di nana rossa"
const LAMPO := "Lampo gamma e onda gravitazionale"
const GALASSIA := "Galassia nana in arrivo"
const COLLISIONE := "Collisione nel disco di detriti"
const SCIAME := "Sciame di meteore"
const SCONTRO := "Scontro tra ammassi"

## Il punto della strada del Grumo a cui finisce la finestra del tocco.
const FINE_DELLA_CADUTA := 0.72
## Lo Sciame: la parte del moto in cui passa la cometa. Lo Scontro: quando i due ammassi si attraversano.
const VIA_DELLA_COMETA := 0.52
const INCONTRO := 0.42

## Il raggio del piano del disco su cui stanno i corpi e il nucleo colpito, e l'angolo della Collisione.
const RAGGIO_DEI_CORPI := 212.0
const ANGOLO_DELLA_COLLISIONE := 1.72
## Dove stanno il Lampo, nelle due viste, e la Collisione negli strati.
const POSTO_DEL_LAMPO := Vector2(250, 122)
const COLLISIONE_NEL_CIELO := Vector2(90, 128)

## La mossa del disco: il numero che lo shader legge (gas_della_stella.gdshader).
enum Mossa { NIENTE, URTO, RADIALE, ONDA, MAREA, GRANDINE, SCONTRO }


## Il punto da toccare nella vista stella, nelle coordinate dei disegni; "t" e la parte fatta del moto, per il Grumo
## la strada (0 quando compare, FINE_DELLA_CADUTA alla fine della finestra).
static func posto(nome: String, t: float, p: PittoreDegliEventi, cuore: Vector2) -> Vector2:
	match nome:
		GRUMO:
			return centro_del_grumo(t)
		BERILLIO:
			return cuore
		RAGGIO:
			return nucleo_del_raggio(t, p)
		BRILLAMENTO:
			return nana_rossa(t)
		LAMPO:
			return POSTO_DEL_LAMPO
		GALASSIA:
			return orbita_della_nana(angolo_della_nana(t))
		COLLISIONE:
			return p.piano(RAGGIO_DEI_CORPI, ANGOLO_DELLA_COLLISIONE)
		SCIAME:
			return cometa(minf(t, VIA_DELLA_COMETA * 0.7))
		SCONTRO:
			return Vector2(180, 138)
	return PittoreDegliEventi.STELLA


## Il punto da toccare nella vista strati, dove il disco non c'e; il Berillio-8 sta nel cuore in fondo (R-COS-2400).
static func posto_negli_strati(nome: String, t: float) -> Vector2:
	match nome:
		GRUMO:
			var c := pow(t, 1.15)
			return Vector2(lerpf(-60.0, 170.0, c), 122.0 + sin(c * 3.0) * 10.0)
		RAGGIO:
			# Sulla scia che attraversa il cielo (scelta di Claude: il punto del disegno cadrebbe sugli strati).
			return Vector2(lerpf(0.0, 360.0, t), lerpf(96.0, 170.0, t))
		BRILLAMENTO:
			return Vector2(52, 128)
		LAMPO:
			return POSTO_DEL_LAMPO
		GALASSIA:
			return Vector2(lerpf(300.0, 236.0, t), lerpf(100.0, 130.0, t))
		COLLISIONE:
			return COLLISIONE_NEL_CIELO
		SCONTRO:
			return Vector2(180, 136)
	return Vector2(180, 128)


static func centro_del_grumo(t: float) -> Vector2:
	var c := pow(t, 1.15)
	return Vector2(lerpf(-70.0, 118.0, c), lerpf(96.0, 150.0, c * c) + sin(c * 3.4) * 8.0)


## Il lobo "i" della nube del Grumo attorno a "centro", alla strada "t": [dove, raggio]. "alto" la schiaccia e "pende"
## la inclina: il cielo degli strati la vuole piu piatta.
static func soffio(centro: Vector2, i: int, t: float, secondi: float, alto: float, pende: float) -> Array:
	var b := i * 2.4 + secondi * (0.25 + 0.3 * PittoreDegliEventi.caso(i))
	var d := sqrt(PittoreDegliEventi.caso(i + 7)) * 46.0
	var tira := (PittoreDegliEventi.caso(i + 50) - 0.35) * 70.0 * t
	return [centro + Vector2(cos(b) * d * 1.35 + tira * 0.8, sin(b) * d * alto + tira * pende),
		13.0 + PittoreDegliEventi.caso(i + 20) * 19.0]


## L'angolo sul disco del nucleo colpito dal Raggio: il carbonio prima dell'urto, il boro dopo.
static func nucleo_del_raggio(t: float, p: PittoreDegliEventi) -> Vector2:
	var b := lerpf(0.32, 1.0, t / 0.3) + maxf(0.0, t - 0.3) * 0.5
	return p.piano(RAGGIO_DEI_CORPI, b) - Vector2(0.0, 26.0 * smoothstep(0.3, 0.5, t))


## Dove sta un pezzo di gas partito da "da" a "e" della sua strada (da 0 a 1), che si stende sul piano del disco attorno a
## "c" e gira sempre piu stretto e piu in fretta: [dove, angolo sul disco]. "come": "giro" i radianti fatti (i fattori di
## e, e al quadrato, e al cubo), "raggio" quello d'arrivo, "stretto" l'esponente con cui ci va, "disteso" a che parte e
## tutto sul piano, "piano" quanto il disco e schiacciato e inclinato.
static func caduta(c: Vector2, da: Vector2, e: float, come: Dictionary) -> Array:
	var giro: Vector3 = come["giro"]
	var a := (da - c).angle() + e * giro.x + e * e * giro.y + e * e * e * giro.z
	var r := lerpf(da.distance_to(c) + float(come.get("di_lato", 0.0)), come["raggio"], pow(e, come["stretto"]))
	var piatto := smoothstep(0.0, come["disteso"], e) * float(come.get("quanto", 1.0))
	var piano: Vector2 = come["piano"]
	return [c + Vector2(cos(a) * r, sin(a) * r * lerpf(1.0, piano.x, piatto) + cos(a) * r * piano.y * piatto), a]


static func nana_rossa(t: float) -> Vector2:
	return Vector2(-75, 205).bezier_interpolate(Vector2(70, 92), Vector2(245, 72), Vector2(440, 236),
		t - 0.035 * sin(TAU * t))


static func angolo_della_nana(t: float) -> float:
	return lerpf(0.2, -2.95, t)


static func orbita_della_nana(f: float, di_lato: float = 0.0) -> Vector2:
	var x := cos(f) * (212.0 + di_lato)
	var y := sin(f) * (172.0 + di_lato * 0.8)
	return Vector2(178, 338) + Vector2(x, y).rotated(-0.3)


static func cometa(t: float) -> Vector2:
	return Vector2(430, 200).bezier_interpolate(Vector2(280, 62), Vector2(110, 78), Vector2(-120, 250),
		t / VIA_DELLA_COMETA)


## Lo schiacciamento e l'allungamento della stella sotto l'onda gravitazionale.
static func onda(t: float) -> float:
	return sin(TAU * 7.0 * pow(t / 0.5, 2.2)) * 0.055 * (t / 0.5) if t < 0.5 else 0.0


## Il buio che il Berillio-8 stende sul cielo.
static func buio(t: float) -> float:
	return 0.34 * PittoreDegliEventi.entra(t, 0.1, 0.84)


# ---------- la stella ----------

## Le luci che l'evento getta sulla stella: ognuna {"tinta", "dove" (nelle coordinate dei disegni), "a", "r"}.
static func luci(nome: String, t: float, cuore: Vector2) -> Array:
	match nome:
		BERILLIO:
			var k := exp(-pow((t - 0.33) / 0.1, 2)) + 0.7 * exp(-pow((t - 0.76) / 0.07, 2))
			return [_luce(ColoriDegliOggetti.NUCLEO_NELL_EVENTO, cuore,
				0.35 * PittoreDegliEventi.entra(t, 0.1, 0.9) + 0.6 * k, 90.0 + 90.0 * k)]
		RAGGIO:
			return [_luce(ColoriDegliOggetti.RAGGIO_DELL_EVENTO.lightened(0.3), Vector2(165, 285),
					0.75 * smoothstep(0.15, 0.24, t) * (1.0 - smoothstep(0.3, 0.6, t)), 190.0),
				_luce(ColoriDegliOggetti.RAGGIO_DELL_EVENTO.lightened(0.8), Vector2(270, 440),
					0.0 if t < 0.3 else pow(1.0 - clampf((t - 0.3) / 0.5, 0.0, 1.0), 2) * 0.9, 150.0)]
		BRILLAMENTO:
			var dopo := smoothstep(0.42, 0.5, t) * (1.0 - smoothstep(0.62, 0.98, t))
			return [_luce(ColoriDegliOggetti.BRILLAMENTO_DI_NANA_ROSSA, Vector2(70, 225), 0.95 * dopo, 210.0),
				_luce(Color.WHITE, Vector2(60, 200),
					0.0 if t < 0.32 else 0.8 * pow(1.0 - clampf((t - 0.32) / 0.16, 0.0, 1.0), 1.5), 260.0)]
		LAMPO:
			return [_luce(ColoriDegliOggetti.LAMPO_GAMMA, Vector2(250, 180),
				0.0 if t < 0.5 else 0.9 * minf(1.0, (t - 0.5) * 30.0) * pow(1.0 - (t - 0.5) / 0.5, 1.4), 260.0)]
		GALASSIA:
			return [_luce(ColoriDegliOggetti.STELLE_DELLA_NANA_IN_ARRIVO, orbita_della_nana(angolo_della_nana(t)),
				0.8 * PittoreDegliEventi.entra(t, 0.16, 0.9), 190.0)]
		COLLISIONE:
			return [_luce(ColoriDegliOggetti.POLVERE_ILLUMINATA, Vector2(148, 440),
				0.0 if t < 0.3 else 0.95 * pow(1.0 - clampf((t - 0.3) / 0.45, 0.0, 1.0), 1.6), 210.0)]
		SCIAME:
			return _luci_dello_sciame(t)
		SCONTRO:
			var k := smoothstep(INCONTRO - 0.06, INCONTRO + 0.08, t) \
				* (1.0 - smoothstep(0.74, 1.0, t))
			return [_luce(ColoriDegliOggetti.GAS_DELL_AMMASSO, Vector2(40, 230), 0.8 * k, 190.0),
				_luce(ColoriDegliOggetti.GAS_DELL_AMMASSO, Vector2(325, 440), 0.75 * k, 170.0)]
	return []


static func _luci_dello_sciame(t: float) -> Array:
	var passa := PittoreDegliEventi.entra(t / VIA_DELLA_COMETA, 0.15, 0.8) if t < VIA_DELLA_COMETA else 0.0
	var cade := smoothstep(0.32, 0.55, t) * (1.0 - smoothstep(0.78, 0.98, t))
	return [_luce(ColoriDegliOggetti.CHIOMA, cometa(minf(t, VIA_DELLA_COMETA)), 0.6 * passa, 170.0),
		_luce(ColoriDegliOggetti.CODA_DELLA_SCIA, Vector2(170, 330), 0.34 * cade, 230.0)]


static func _luce(tinta: Color, dove: Vector2, a: float, r: float) -> Dictionary:
	return {"tinta": tinta, "dove": dove, "a": clampf(a, 0.0, 1.0), "r": r}


## La luce calda dove il gas del Grumo preso arriva sulla stella, "coda" secondi dopo il tocco.
static func arrivo_del_grumo(coda: float) -> float:
	return smoothstep(0.9, 1.6, coda) * (1.0 - smoothstep(2.3, 3.2, coda))


# ---------- il disco ----------

## Come l'evento muove e tinge il disco: {"mossa", "numeri" (Vector4), "tinta", "forza", "angolo", "largo", "trema"};
## vuoto se non lo tocca.
static func disco(nome: String, t: float) -> Dictionary:
	match nome:
		BERILLIO:
			return _disco_del_berillio(t)
		RAGGIO:
			return _disco(Mossa.URTO, Vector4(1.0, (t - 0.3) * 3.2, 26.0, 1.9), ColoriDegliOggetti.RAGGIO_DELL_EVENTO,
				0.0 if t < 0.3 else 0.95 * pow(1.0 - clampf((t - 0.3) / 0.65, 0.0, 1.0), 1.4), 1.0,
				0.5 + maxf(0.0, t - 0.3) * 3.0)
		BRILLAMENTO:
			return _disco(Mossa.URTO, Vector4(3.6, (t - 0.5) * 3.6, 24.0, 1.5), ColoriDegliOggetti.BRILLAMENTO_DI_NANA_ROSSA,
				0.9 * smoothstep(0.45, 0.55, t) * (1.0 - smoothstep(0.7, 1.0, t)), 3.5,
				1.0 + maxf(0.0, t - 0.46) * 2.0)
		LAMPO:
			return _disco(Mossa.ONDA, Vector4(onda(t) * 260.0, 0, 0, 0), ColoriDegliOggetti.LAMPO_GAMMA,
				0.0 if t < 0.5 else 0.9 * pow(1.0 - (t - 0.5) / 0.5, 1.3), 4.9, 1.5)
		GALASSIA:
			var p := orbita_della_nana(angolo_della_nana(t))
			var b := atan2((p.y - 352.0) / PittoreDegliEventi.SCHIACCIATO, p.x - 180.0)
			return _disco(Mossa.MAREA, Vector4(b, 15.0 * PittoreDegliEventi.entra(t, 0.25, 0.92), 0, 0),
				ColoriDegliOggetti.STELLE_DELLA_NANA_IN_ARRIVO, 0.7 * PittoreDegliEventi.entra(t, 0.2, 0.9), b, 1.0)
		COLLISIONE:
			var dopo := maxf(0.0, t - 0.3)
			return _disco(Mossa.URTO, Vector4(ANGOLO_DELLA_COLLISIONE, (t - 0.3) * 3.8, 30.0, 1.7),
				ColoriDegliOggetti.POLVERE_ILLUMINATA,
				0.0 if t < 0.3 else 0.85 * (1.0 - smoothstep(0.75, 1.0, t)), ANGOLO_DELLA_COLLISIONE + dopo * 1.6,
				0.25 + dopo * 5.0)
		SCIAME:
			var k := 5.0 * smoothstep(0.35, 0.55, t) * (1.0 - smoothstep(0.8, 1.0, t))
			return _disco(Mossa.GRANDINE, Vector4(k, t, 0, 0), ColoriDegliOggetti.CODA_DELLA_SCIA,
				0.42 * smoothstep(0.32, 0.58, t) * (1.0 - smoothstep(0.8, 1.0, t)), 0.0, 1000.0)
		SCONTRO:
			return _disco_dello_scontro(t)
	return {}


## Quanto una mossa del disco si vede: la tinta, piu di quanto sposta il gas (gas_della_stella.gdshader). Zero se non
## fa niente, o se il disco non c'e.
static func peso_del_disco(d: Dictionary) -> float:
	if d.is_empty():
		return 0.0
	var n: Vector4 = d["numeri"]
	var sposta := 0.0
	match d["mossa"]:
		Mossa.URTO:
			sposta = exp(-n.y * 0.9) * n.z / 30.0 if n.y > 0.0 else 0.0
		Mossa.RADIALE:
			sposta = absf(n.x) / 9.0
		Mossa.ONDA:
			sposta = absf(n.x) / 14.0
		Mossa.MAREA:
			sposta = absf(n.y) / 15.0
		Mossa.GRANDINE:
			sposta = absf(n.x) / 5.0
		Mossa.SCONTRO:
			sposta = absf(n.x) / 16.0
	return float(d["forza"]) + sposta


static func _disco_del_berillio(t: float) -> Dictionary:
	var colpo := func(q: float) -> float: return exp(-q * 2.2) * sin(q * 9.0) * 9.0 if q > 0.0 else 0.0
	var z: float = colpo.call(maxf(0.0, t - 0.45) * 3.4) + colpo.call(maxf(0.0, t - 0.86) * 3.4)
	var k := 0.75 * (exp(-pow((t - 0.5) / 0.06, 2)) + 0.7 * exp(-pow((t - 0.9) / 0.05, 2)))
	return _disco(Mossa.RADIALE, Vector4(z, 0, 0, 0), ColoriDegliOggetti.NUCLEO_NELL_EVENTO, k, 0.0, 1000.0)


static func _disco_dello_scontro(t: float) -> Dictionary:
	var u := (t - INCONTRO) * 4.4
	var k := smoothstep(INCONTRO, INCONTRO + 0.12, t) * (1.0 - smoothstep(0.72, 1.0, t))
	var d := _disco(Mossa.SCONTRO, Vector4(exp(-u * 0.9) * 16.0 if u > 0.0 else 0.0, u, 0, 0),
		ColoriDegliOggetti.GAS_DELL_AMMASSO, k * 0.5, 0.0, 1000.0)
	d["trema"] = t * 20.0
	return d


static func _disco(mossa: Mossa, numeri: Vector4, tinta: Color, forza: float, angolo: float, largo: float) -> Dictionary:
	return {"mossa": mossa, "numeri": numeri, "tinta": tinta, "forza": forza, "angolo": angolo, "largo": largo,
		"trema": 0.0}
