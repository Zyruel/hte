class_name PittoreDegliEventi
extends RefCounted
## I mattoni dei disegni degli eventi a schermo (R-COS-2227): solidi a facce, schegge, rombi, anelli, e i veli di gas,
## con la luce da sinistra in alto (lo stile Plastico, R-GEN-334). Le facce sono solo dei solidi: il gas e la polvere sono
## nuvole morbide con grani finissimi, un pezzo di una trama preparata (veli_di_gas.gd).
##
## Le coordinate sono quelle dei disegni di riferimento, meta di quelle del gioco: la stella sta in STELLA con raggio
## RAGGIO_DELLA_STELLA. "origine" e "scala" le portano nella scena, cosi i disegni si leggono con i loro numeri.
## I triangoli si raccolgono e vanno alla scheda grafica in una volta sola (manda): centinaia di comandi separati
## costerebbero troppo a ogni fotogramma.
##
## I solidi costano molti conti e a ogni fotogramma cambiano poco: la loro forma e i loro colori si tengono da parte, e a
## schermo li porta una Transform2D, che Godot applica a tutti i punti in un colpo. La luce e il colore si rifanno solo
## quando cambiano di un passo che l'occhio vede (PASSI_DI_...).

const STELLA := Vector2(180, 345)
const RAGGIO_DELLA_STELLA := 157.0
## La direzione da cui viene la luce, con lo z verso chi guarda.
const LUCE := Vector3(-0.55, -0.68, 0.48)
## Il raggio dell'anello caldo del disco nei disegni (R-COS-2388), e quanto il suo piano e schiacciato e inclinato.
const RAGGIO_CALDO := 160.0
## Il raggio dell'anello di fuori del disco nei disegni.
const RAGGIO_DEL_BORDO := 246.0
const SCHIACCIATO := 0.25
const INCLINATO := -0.16
## Di quanto la tinta di una faccia va verso la luce o verso l'ombra, al massimo.
const FORZA_DELLA_LUCE := 0.62
## Quanto un velo e piu forte dell'opacita che gli si chiede: la trama e quasi tutta trasparente.
const FORZA_DEL_VELO := 1.5
## I passi dentro i quali una forma tenuta da parte vale ancora: in un giro (la posa di un solido), nell'opacita e in ogni canale del colore, e nelle misure piccole (allungamento, luce in piu).
const PASSI_DI_UN_GIRO_DEL_SOLIDO := 48
const PASSI_DI_OPACITA := 48.0
const PASSI_DI_COLORE := 31.0
const PASSO_PICCOLO := 0.05
## Oltre queste forme tenute da parte si ricomincia da capo.
const FORME_TENUTE := 6000

var origine := Vector2.ZERO
var scala := 1.0
## Di quanti pixel tutto il disegno si sposta, per stare dove lo si tocca mentre la camera si muove. Non entra nei
## conti tra disegni e scena (dai_disegni).
var spostamento := Vector2.ZERO
## Quanto si vede tutto cio che si disegna adesso: lo spegnersi di un evento.
var velatura := 1.0
## I secondi da cui la scena e aperta: fanno scorrere i veli.
var secondi := 0.0
## La camera della stella in 3D, per mettere le cose sul disco che si vede: vuota senza la stella in 3D, e allora il
## piano e quello dei disegni. "su" porta un punto del disegno della camera nella scena, "da" e l'angolo della scena.
var camera_del_disco: Dictionary = {}:
	set(nuova):
		camera_del_disco = nuova
		if not nuova.is_empty():
			var dalla_camera := CameraDellaStella.CENTRO_DELLA_SFERA * CameraDellaStella.APERTURA
			_centro_del_disco = CameraDellaStella.base(nuova) * Vector3(0, 0, nuova["spinta"] - dalla_camera)
## Il centro della sfera come lo vede la camera, in punti del suo disegno: il piano del disco non gira con la stella.
var _centro_del_disco := Vector3.ZERO
## Nel capitolo 5 il disco e quello dei pianeti (disco_nella_scena.gd), piu piatto: il suo raggio dentro e fuori, nelle
## misure dei disegni. Vector2.ZERO: il disco del gas.
var disco_dei_pianeti := Vector2.ZERO
var su := 1.0
var da := Vector2.ZERO
var strati := 1
## Quanti punti ha mandato l'ultima volta.
var mandati := 0

var _punti := PackedVector2Array()
var _colori := PackedColorArray()
## Dove ogni punto sta sulla trama dei veli: i solidi nella casella piena.
var _trama := PackedVector2Array()

## Le due sfere a facce, [vertici, facce] con 20 facce e con 80.
static var _sfere: Array = []
## I solidi interi [punti a raggio 1, colori].
static var _solidi: Dictionary = {}


func nella_scena(p: Vector2) -> Vector2:
	return origine + p * scala


func dai_disegni(punto: Vector2) -> Vector2:
	return (punto - origine) / scala


## Il punto del piano del disco a raggio "r" (nelle misure dei disegni) e angolo "b": 0 a destra, PI/2 verso chi guarda.
func piano(r: float, b: float) -> Vector2:
	if disco_dei_pianeti != Vector2.ZERO:
		var fuori := remap(r, RAGGIO_CALDO, RAGGIO_DEL_BORDO, disco_dei_pianeti.x, disco_dei_pianeti.y)
		return STELLA + Vector2(cos(b), sin(b) * DiscoNellaScena.SCHIACCIATO) * fuori
	if camera_del_disco.is_empty():
		return STELLA + Vector2(cos(b) * r, sin(b) * r * SCHIACCIATO + cos(b) * r * INCLINATO)
	var apertura := CameraDellaStella.APERTURA
	var largo := r / RAGGIO_CALDO * CameraDellaStella.SFERA * apertura
	# Gli stessi conti di CameraDellaStella.proietta, con la posa della camera fatta una volta: sono centinaia di punti
	# a fotogramma.
	var v := _centro_del_disco + Vector3(cos(b), -(sin(b) * SCHIACCIATO + cos(b) * INCLINATO), 0.0) * largo
	var grande: float = CameraDellaStella.DISTANZA / (CameraDellaStella.DISTANZA - v.z) * float(camera_del_disco["scala"])
	var q: Vector2 = camera_del_disco["centro"] + Vector2(v.x, -v.y) * grande
	return (q * su - da - origine) / scala


# ---------- i conti ----------

## Il caso fisso dei disegni: lo stesso del fondale.
static func caso(seme: float) -> float:
	return PezziDelFondale.caso(seme)


## Sale da 0 a 1 fino ad "a" e scende da "b" alla fine.
static func entra(t: float, a: float = 0.12, b: float = 0.9) -> float:
	return smoothstep(0.0, a, t) * (1.0 - smoothstep(b, 1.0, t))


## Il colore con piu o meno luce: "v" da -1 (in ombra) a 1.
static func luce(c: Color, v: float) -> Color:
	if v > 0.0:
		return c.lerp(ColoriDegliOggetti.LUCE_SULLE_FACCE, minf(1.0, v) * FORZA_DELLA_LUCE)
	return c.lerp(PezziDelFondale.C_OMBRA_DELLE_FACCE, minf(1.0, -v) * FORZA_DELLA_LUCE)


## Il colore ridotto ai passi che l'occhio vede, per riconoscere una forma gia fatta.
static func _codice(c: Color) -> int:
	return roundi(c.r * PASSI_DI_COLORE) | roundi(c.g * PASSI_DI_COLORE) << 5 | roundi(c.b * PASSI_DI_COLORE) << 10


static func _passo_di_giro(angolo: float, passi: int) -> int:
	return posmod(roundi(angolo / TAU * passi), passi)


# ---------- le forme ----------

## Un triangolo, nelle coordinate dei disegni.
func triangolo(a: Vector2, b: Vector2, c: Vector2, colore: Color, alfa: float = 1.0) -> void:
	var col := Color(colore, colore.a * alfa * velatura)
	if col.a <= 0.004:
		return
	var zero := origine + spostamento
	_punti.append(zero + a * scala)
	_punti.append(zero + b * scala)
	_punti.append(zero + c * scala)
	_colori.append(col)
	_colori.append(col)
	_colori.append(col)
	_senza_trama()


## Un poligono convesso, o quasi, a ventaglio dal primo punto.
func poligono(punti: Array, colore: Color, alfa: float = 1.0) -> void:
	for i in range(1, punti.size() - 1):
		triangolo(punti[0], punti[i], punti[i + 1], colore, alfa)


## Due triangoli, chiaro sopra e scuro sotto: sono centinaia a fotogramma, e si scrivono senza altre chiamate.
func rombo(p: Vector2, s: float, colore: Color, alfa: float = 1.0, h: float = 0.5) -> void:
	var a := colore.a * alfa * velatura
	if a <= 0.004:
		return
	var c := origine + spostamento + p * scala
	var largo := Vector2(s * scala, 0.0)
	var alto := Vector2(0.0, s * h * scala)
	var chiaro := colore.lerp(ColoriDegliOggetti.LUCE_SULLE_FACCE, 0.35 * FORZA_DELLA_LUCE)
	var scuro := colore.lerp(PezziDelFondale.C_OMBRA_DELLE_FACCE, 0.3 * FORZA_DELLA_LUCE)
	chiaro.a = a
	scuro.a = a
	_punti.append(c - largo)
	_punti.append(c - alto)
	_punti.append(c + largo)
	_punti.append(c - largo)
	_punti.append(c + alto)
	_punti.append(c + largo)
	_colori.append(chiaro)
	_colori.append(chiaro)
	_colori.append(chiaro)
	_colori.append(scuro)
	_colori.append(scuro)
	_colori.append(scuro)
	_senza_trama()


## Un grano di polvere, o una stella lontana: tondo, morbido e piccolo. I rombi sono per cio che e solido o si tocca.
func grano(p: Vector2, s: float, colore: Color, alfa: float = 1.0) -> void:
	var a := colore.a * alfa * velatura
	if a > 0.004:
		VeliDiGas.aggiungi_un_grano(origine + spostamento + p * scala, s * scala, Color(colore, minf(a, 1.0)), _punti,
			_colori, _trama)


## Una scheggia lunga: la punta in "p", la coda indietro di "lunga", due facce, una chiara e una scura.
func scheggia(p: Vector2, angolo: float, lunga: float, larga: float, colore: Color, alfa: float = 1.0) -> void:
	var u := Vector2.from_angle(angolo)
	var v := Vector2(-u.y, u.x)
	var m := p - u * lunga * 0.16
	var verso := 1.0 if v.y < 0.0 else -1.0
	var coda := p - u * lunga
	triangolo(p, m + v * larga * verso, coda, luce(colore, 0.55), alfa)
	triangolo(p, m - v * larga * verso, coda, luce(colore, -0.35), alfa)


## Un anello a pezzi piatti con uno spazio tra uno e l'altro.
func anello(c: Vector2, semiassi: Vector2, spessore: float, pezzi: int, colore: Color, alfa: float = 1.0,
		giro: float = 0.0, vuoto: float = 0.16, inizio: float = 0.0, fine: float = TAU) -> void:
	var fuori := semiassi + Vector2.ONE * spessore / 2.0
	var dentro := semiassi - Vector2.ONE * spessore / 2.0
	var bozzo_fuori := semiassi + Vector2.ONE * spessore * 0.62
	var bozzo_dentro := semiassi - Vector2.ONE * spessore * 0.4
	for i in pezzi:
		var p := inizio + (fine - inizio) * (i + vuoto / 2.0) / pezzi + giro
		var q := inizio + (fine - inizio) * (i + 1.0 - vuoto / 2.0) / pezzi + giro
		var m := (p + q) / 2.0
		var verso_p := Vector2(cos(p), sin(p))
		var verso_q := Vector2(cos(q), sin(q))
		var verso_m := Vector2(cos(m), sin(m))
		poligono([c + verso_p * fuori, c + verso_m * bozzo_fuori, c + verso_q * fuori, c + verso_q * dentro,
			c + verso_m * bozzo_dentro, c + verso_p * dentro],
			luce(colore, -(verso_m.x * 0.5 + verso_m.y * 0.6) * 0.5), alfa)


## I punti aggiunti dall'ultima volta non hanno trama.
func _senza_trama() -> void:
	var da_qui := _trama.size()
	_trama.resize(_punti.size())
	for i in range(da_qui, _punti.size()):
		_trama[i] = VeliDiGas.PIENO


## Un velo di gas: una nuvola della trama, piu chiara dalla parte della luce. "angolo" e "stira" lo allungano lungo una
## direzione, "giro" lo fa ruotare.
func velo(c: Vector2, r: float, colore: Color, alfa: float, seme: int, angolo: float = 0.0, stira: float = 1.0,
		giro: float = 0.0) -> void:
	var opacita := alfa * velatura * colore.a
	if opacita <= 0.004 or r < 1.0:
		return
	var grande := r * scala * VeliDiGas.QUANTO_SBORDA
	# Prima si stira in orizzontale e si stringe in verticale, poi si gira di "angolo".
	var forma := Transform2D(angolo, Vector2.ZERO) \
		* Transform2D(Vector2(stira, 0.0), Vector2(0.0, 1.0 / sqrt(stira)), Vector2.ZERO)
	var gira := Transform2D(giro, Vector2.ZERO)
	VeliDiGas.aggiungi(origine + spostamento + c * scala, forma * gira * Transform2D(0.0, Vector2.ONE * grande, 0.0,
		Vector2.ZERO), Color(colore, minf(opacita * FORZA_DEL_VELO, 1.0)), seme, _punti, _colori, _trama)


## Un solido a facce. "opzioni": seme, onda (quanto e irregolare), rx e ry (la rotazione), sx e sy (quanto e
## allungato), a (quanto si vede), orlo (il contorno scuro), inc (la luce in piu), grande (80 facce e non 20).
func solido(c: Vector2, r: float, colore: Color, opzioni: Dictionary = {}) -> void:
	var opacita := roundi(float(opzioni.get("a", 1.0)) * velatura * PASSI_DI_OPACITA)
	if r < 0.5 or opacita <= 0:
		return
	var grande := 1 if opzioni.get("grande", false) else 0
	var seme: int = opzioni.get("seme", 1)
	var onda: float = opzioni.get("onda", 0.0)
	var rx := _passo_di_giro(opzioni.get("rx", 0.3), PASSI_DI_UN_GIRO_DEL_SOLIDO)
	var ry := _passo_di_giro(opzioni.get("ry", 0.0), PASSI_DI_UN_GIRO_DEL_SOLIDO)
	var sx := roundi(float(opzioni.get("sx", 1.0)) / PASSO_PICCOLO)
	var sy := roundi(float(opzioni.get("sy", 1.0)) / PASSO_PICCOLO)
	var inc := roundi(float(opzioni.get("inc", 0.0)) / PASSO_PICCOLO)
	var orlo := roundi(float(opzioni.get("orlo", 0.0)) / r / PASSO_PICCOLO * 2.0)
	var chiave := [Vector4i(grande | rx << 1 | ry << 8, seme, roundi(onda * 1000.0), _codice(colore) | opacita << 15),
		Vector4i(sx, sy, inc, orlo)]
	var fatto: Array = _solidi.get(chiave, [])
	if fatto.is_empty():
		var giro := TAU / PASSI_DI_UN_GIRO_DEL_SOLIDO
		var posa := Basis(Vector3.UP, -ry * giro) * Basis(Vector3.RIGHT, rx * giro) \
			* Basis.from_scale(Vector3(sx * PASSO_PICCOLO, sy * PASSO_PICCOLO, 1.0))
		fatto = _facce_del_solido(_sfera(grande), posa, seme, onda, inc * PASSO_PICCOLO,
			orlo * PASSO_PICCOLO / 2.0, Color(colore, colore.a * opacita / PASSI_DI_OPACITA))
		if _solidi.size() > FORME_TENUTE:
			_solidi.clear()
		_solidi[chiave] = fatto
	var lato := r * scala
	_punti.append_array(Transform2D(Vector2(lato, 0.0), Vector2(0.0, lato), origine + spostamento + c * scala) * fatto[0])
	_colori.append_array(fatto[1])
	_senza_trama()


## Le facce che guardano chi gioca, a raggio 1: [punti, colori]. "orlo" e la parte del raggio che sporge scura.
static func _facce_del_solido(forma: Array, posa: Basis, seme: int, onda: float, inc: float, orlo: float,
		colore: Color) -> Array:
	var vertici := PackedVector3Array()
	for i in forma[0].size():
		vertici.append(posa * (forma[0][i] * (1.0 + (caso(seme * 13 + i) - 0.5) * 2.0 * onda)))
	var punti := PackedVector2Array()
	var colori := PackedColorArray()
	var verso_la_luce := LUCE.normalized()
	var facce: Array = forma[1]
	for con_orlo: bool in ([true, false] if orlo > 0.0 else [false]):
		var largo := 1.0 + orlo if con_orlo else 1.0
		for i in facce.size():
			var f: Array = facce[i]
			var a: Vector3 = vertici[f[0]]
			var b: Vector3 = vertici[f[1]]
			var c: Vector3 = vertici[f[2]]
			var n := (b - a).cross(c - a)
			if n.z <= 0.0:
				continue
			var tinta := PezziDelFondale.C_OMBRA_DELLE_FACCE
			if not con_orlo:
				tinta = luce(colore, (n.normalized().dot(verso_la_luce) - 0.35) * 1.35 + (caso(seme + i * 7) - 0.5) * 0.22 + inc)
			tinta.a = colore.a
			punti.append_array([Vector2(a.x, a.y) * largo, Vector2(b.x, b.y) * largo, Vector2(c.x, c.y) * largo])
			colori.append_array([tinta, tinta, tinta])
	return [punti, colori]


## Schegge che partono da un punto: "u" da 0 a 1 dal colpo.
func spruzzo(c: Vector2, u: float, quante: int, colore: Color, raggio: float, seme: int = 0, h: float = 0.6) -> void:
	if u <= 0.0 or u >= 1.0:
		return
	var e := 1.0 - pow(1.0 - u, 2.4)
	for i in quante:
		var b := float(i) / quante * TAU + caso(i + seme) * 0.5
		var d := raggio * e * (0.45 + 0.75 * caso(i + seme + 9))
		scheggia(c + Vector2(cos(b), sin(b) * h) * d, atan2(sin(b) * h, cos(b)),
			(16.0 + 34.0 * caso(i + seme + 3)) * (1.0 - u * 0.5), 5.0 * (1.0 - u) + 1.0, colore, 1.0 - u)


## Quanti punti si sono raccolti e non ancora mandati.
func raccolti() -> PackedVector2Array:
	return _punti


## Manda alla scheda grafica cio che si e raccolto, sulla tela "tela"; con "tiene" non lo butta, e si puo mandare di nuovo.
func manda(tela: CanvasItem, tiene := false) -> void:
	mandati = _punti.size()
	if _punti.is_empty():
		return
	VeliDiGas.manda(tela, _punti, _colori, _trama)
	if not tiene:
		butta()


func butta() -> void:
	_punti = PackedVector2Array()
	_colori = PackedColorArray()
	_trama = PackedVector2Array()


static func _sfera(grande: int) -> Array:
	if _sfere.is_empty():
		for volte in 2:
			var solido_ := PezziDelleImmagini.icosaedro(volte)
			var vertici := PackedVector3Array()
			for v: Vector3 in solido_[0]:
				vertici.append(v.normalized())
			_sfere.append([vertici, solido_[1]])
	return _sfere[grande]
