class_name FormaDellAlbero
extends RefCounted
## La forma dell'albero degli elementi come una galassia a spirale barrata, sul modello della Via Lattea, con le spirali
## nelle spirali (prompt 92 e 97; scelte di design "Spirale subito", con il motivo "E il Cosmo", "Bracci con senso",
## "Felce", con il motivo "Spirali nelle spirali", e "Riccioli in fuori", con il motivo "La piu ordinata"): dove sta ogni
## nodo, in punti dello schermo del gioco a zoom 1, con il centro della barra nel punto zero.
##
## - La barra e il tronco degli elementi, nell'ordine della tabella: H, He, C, Ne, Mg, Si, Fe e la supernova da collasso.
## - Due bracci a spirale logaritmica partono dalle estremita della barra e si avvolgono nello stesso verso. Il braccio
##   lento, delle stelle piccole e dei processi lenti, parte dall'Idrogeno: i rami dell'Idrogeno e dell'Elio, l'Ossigeno
##   (la stella di massa intermedia, la cattura lenta, la nana bianca), l'Azoto e la Polvere (il disco, il Sole, il
##   capitolo 7, il finale). Il braccio delle stelle massicce e delle esplosioni parte dalla supernova: gli altri rami.
## - Su un braccio i rami stanno nell'ordine del tronco, i primi alla base. Un ramo piccolo sta in fila sul braccio, il
##   genitore prima dei figli, su due corsie alternate. Un ramo grande (almeno NODI_PER_UNA_FELCE nodi: l'Ossigeno, la
##   Polvere, la Stella di neutroni) esce dal braccio verso l'esterno come una felce (vedi _felce): un ricciolo che si
##   stringe verso la punta, con i sotto-rami in riccioli piu piccoli.
## - I legami sono quelli della tabella (R-COS-1438): la forma decide solo dove sta un nodo, mai a chi e legato. Il legame
##   dal tronco al primo nodo di un ramo e una linea curva, che corre lungo la barra e poi lungo la spina del braccio.
## - Due nodi non si toccano: tra il loro ingombro (il nodo, o l'arco del livello attorno) restano almeno STACCO punti.
## Licenza: nella mappa gli elementi piu pesanti stanno verso il bordo; e un disegno, non dice dove sono i metalli nella
## galassia vera. La Polvere, il capitolo 7 e il finale stanno nel braccio lento perche discendono dalla Polvere.
##
## La forma si calcola una volta sull'albero intero: un nodo nuovo che compare non sposta gli altri. I nodi che non si
## vedono non si disegnano. Le misure del disegno stanno in stile.gd; qui stanno i numeri della forma, provati fuori dal
## gioco in Python con le immagini sui 173 nodi (prompt 97). Lo strumento tools/godot_forma_dell_albero.py rifa la forma in
## Python, leggendo queste costanti: quando cambia il calcolo qui, cambia anche li, e --confronta dice se danno le stesse
## posizioni.

## Il tronco, nell'ordine della barra: gli elementi aperti dall'inizio e quelli che aprono le run delle prime stelle
## (R-COS-1445), senza l'Ossigeno, che e figlio del Carbonio come il Neon e apre il braccio lento.
static func tronco() -> Array:
	var t := ["idrogeno", "elio", "carbonio"]
	for strato in AlberoDegliElementi.APERTI_DALLE_PRIME_STELLE:
		t.append_array(strato)
	return t.filter(func(id): return id != "ossigeno")


## I rami del braccio lento: tutti i rami dell'Idrogeno e dell'Elio, e questi. Gli altri rami vanno nel braccio delle
## stelle massicce.
const RAMI_DEL_BRACCIO_LENTO := ["ossigeno", "cno", "polvere"]
const TRONCO_DEL_BRACCIO_LENTO := ["idrogeno", "elio"]

## L'inclinazione dei bracci, in radianti: piu piccola, piu si avvolgono.
const INCLINAZIONE_DEI_BRACCI := 0.14
## Dove cominciano i bracci, oltre la fine della barra.
const STACCO_DEI_BRACCI := 90.0
## Lo spazio libero minimo tra l'ingombro di due nodi.
const STACCO := 8.0
## L'ingombro di un nodo con l'arco del livello: l'arco ha raggio 1.45 volte il nodo, piu meta del suo spessore.
const INGOMBRO_CON_L_ARCO := 1.52

## Un ramo con almeno tanti nodi esce dal braccio come una felce; gli altri stanno in fila sul braccio.
const NODI_PER_UNA_FELCE := 8
## Come esce una felce dal braccio: gli angoli provati rispetto alla direzione verso l'esterno, in gradi, nel verso dei
## bracci (cioe quasi lungo il braccio), e quanto si stacca la radice dalla spina del braccio. Si prende il primo che
## entra, andando avanti lungo il braccio finche ne entra uno.
const USCITE_DELLA_FELCE := [75.0, 60.0, 90.0, 45.0]
const STACCHI_DELLA_FELCE := [60.0, 90.0, 120.0, 160.0]
## Il verso in cui si arricciano le felci: -1 orario nelle coordinate dello schermo di Godot (y in giu) visto come
## antiorario, cioe verso l'esterno della galassia, opposto all'avvolgersi dei bracci.
const VERSO_DELLE_FELCI := -1.0
## Di quanto gira il gambo di una felce a ogni nodo, in gradi: poco alla base, di piu verso la punta, cosi si arriccia.
const GIRO_ALLA_BASE := 10.0
const GIRO_ALLA_PUNTA := 40.0
## Di quanto si piega un ramo laterale appena uscito dal gambo, in gradi, nel verso del ricciolo.
const PIEGA_DEI_LATERALI := 20.0
## Il passo del gambo tiene conto della larghezza dei rami laterali dei due nodi (per questa parte, fino a un tetto).
const ALLARGA_IL_GAMBO := 0.5
const TETTO_DELLA_LARGHEZZA := 160.0
## La distanza piu corta tra due nodi legati, e il lato delle celle della griglia dei controlli (almeno due archi
## piu lo stacco, 68.8).
const PASSO_MINIMO := 56.0
const LATO_DELLA_GRIGLIA := 72.0

## Le posizioni, {id: Vector2}; i percorsi dei legami dal tronco, {id del primo nodo di un ramo: punti}.
static var _posizioni := {}
static var _percorsi := {}
## I figli di ogni nodo nell'ordine della tabella, e quanti nodi ha il ramo di ogni nodo.
static var _figli := {}
static var _quanti := {}
## L'ordine dei nodi nella tabella: a parita di grandezza decide lui, perche sort_custom di Godot non tiene l'ordine.
static var _ordine := {}
static var _ingombri := {}


static func posizioni() -> Dictionary:
	if _posizioni.is_empty():
		_calcola()
	return _posizioni


## Il percorso del legame tra il primo nodo di un ramo e il suo elemento del tronco: dall'elemento lungo la barra, poi
## lungo la spina del braccio, fino al nodo. Vuoto per gli altri nodi, legati al genitore da una linea dritta.
static func percorso(id: String) -> PackedVector2Array:
	posizioni()
	return _percorsi.get(id, PackedVector2Array())


## Il rettangolo che contiene i nodi dati, o tutti.
static func rettangolo(ids: Array = []) -> Rect2:
	var p := posizioni()
	var elenco: Array = ids if not ids.is_empty() else p.keys()
	var r := Rect2(p[elenco[0]], Vector2.ZERO)
	for id in elenco:
		r = r.expand(p[id])
	return r


## L'ingombro di un nodo: il suo raggio, o quello dell'arco del livello per un nodo con piu acquisti. Si tiene a mente:
## il livello massimo viene dai costi del nodo, che costano a calcolarli, e il calcolo della forma lo chiede migliaia di
## volte.
static func ingombro(id: String) -> float:
	if not _ingombri.has(id):
		var r := Stile.RAGGIO_DEL_NODO_DELL_ALBERO
		_ingombri[id] = r * INGOMBRO_CON_L_ARCO if Albero.livello_massimo(id) > 1 else r
	return _ingombri[id]


# ---------- la griglia: i nodi gia messi, per controllare in fretta che non si tocchino ----------

## Una griglia di celle quadrate: ogni cella tiene i punti che ci cadono, con il loro ingombro. Cosi un controllo guarda
## solo le celle vicine invece di tutti i nodi. La cella e larga quanto la distanza piu grande che si controlla tra due
## nodi (due archi e lo stacco): basta guardare la cella del punto e le otto attorno. Il calcolo gira una volta sola ma
## prova migliaia di posti, per questo i controlli sono scritti per andare in fretta.
class Griglia:
	var celle := {}

	func _cella(p: Vector2) -> Vector2i:
		return Vector2i(floori(p.x / LATO_DELLA_GRIGLIA), floori(p.y / LATO_DELLA_GRIGLIA))

	func aggiungi(p: Vector2, r: float) -> void:
		var c := _cella(p)
		if not celle.has(c):
			celle[c] = []
		celle[c].append(Vector3(p.x, p.y, r))

	## Vero se un nodo di ingombro r in p non tocca nessuno dei nodi messi.
	func libero(p: Vector2, r: float) -> bool:
		var c := _cella(p)
		for i in range(c.x - 1, c.x + 2):
			for j in range(c.y - 1, c.y + 2):
				var dentro = celle.get(Vector2i(i, j))
				if dentro == null:
					continue
				for q: Vector3 in dentro:
					var d := r + q.z + STACCO
					if p.distance_squared_to(Vector2(q.x, q.y)) < d * d:
						return false
		return true

	## Vero se il legame da a a b non passa sopra un nodo messo (salvo quello in "salta", da cui parte): guarda le celle
	## del rettangolo attorno al legame.
	func legame_libero(a: Vector2, b: Vector2, salta: Vector2) -> bool:
		var meta := (a + b) / 2.0
		var raggio := a.distance_to(b) / 2.0 + Stile.RAGGIO_DEL_NODO_DELL_ALBERO * INGOMBRO_CON_L_ARCO + 6.0
		var c0 := _cella(meta - Vector2(raggio, raggio))
		var c1 := _cella(meta + Vector2(raggio, raggio))
		for i in range(c0.x, c1.x + 1):
			for j in range(c0.y, c1.y + 1):
				var dentro = celle.get(Vector2i(i, j))
				if dentro == null:
					continue
				for q: Vector3 in dentro:
					var pq := Vector2(q.x, q.y)
					if pq == salta or meta.distance_to(pq) >= raggio:
						continue
					if FormaDellAlbero._dal_segmento(pq, a, b) < q.z + 4.0:
						return false
		return true


static func _dal_segmento(q: Vector2, a: Vector2, b: Vector2) -> float:
	return q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b))


# ---------- la galassia ----------

static func _calcola() -> void:
	_figli.clear()
	_quanti.clear()
	_ordine.clear()
	for n in Albero.NODI_DELL_ALBERO:
		_ordine[n["id"]] = _ordine.size()
		var g: String = n.get("genitore", "")
		if not _figli.has(g):
			_figli[g] = []
		_figli[g].append(n["id"])
	var t := tronco()
	var griglia := Griglia.new()
	var passo := Stile.PASSO_DELLA_BARRA
	var meta := passo * (t.size() - 1) / 2.0
	for k in t.size():
		_posizioni[t[k]] = Vector2(-meta + passo * k, 0.0)
		griglia.aggiungi(_posizioni[t[k]], ingombro(t[k]))
	# I rami, nell'ordine del tronco, divisi tra i due bracci. Il braccio lento parte dall'estremita dell'Idrogeno (a
	# sinistra, angolo pi), quello delle stelle massicce dall'estremita della supernova (a destra, angolo 0).
	var lento := []
	var massiccio := []
	for elemento in t:
		for ramo in _figli.get(elemento, []):
			if ramo in t:
				continue
			if elemento in TRONCO_DEL_BRACCIO_LENTO or ramo in RAMI_DEL_BRACCIO_LENTO:
				lento.append(ramo)
			else:
				massiccio.append(ramo)
	_braccio(lento, PI, t, griglia)
	_braccio(massiccio, 0.0, t, griglia)


## Mette i rami di un braccio lungo la sua spirale: i piccoli in fila sulle due corsie, i grandi come felci che escono
## verso l'esterno, ognuno nel primo posto libero andando avanti lungo il braccio.
static func _braccio(rami: Array, angolo: float, t: Array, griglia: Griglia) -> void:
	var fine_x := absf(_posizioni[t[-1]].x)
	var inizio := fine_x + STACCO_DEI_BRACCI
	var s_fila := 0.0
	var n := 0
	for ramo in rami:
		var arco := 0.0
		if _quanto(ramo) >= NODI_PER_UNA_FELCE:
			var felce := _felce(ramo)
			var messo := false
			var s := s_fila
			while not messo:
				var p0 := _sulla_spirale(inizio, s, angolo, 0.0)
				var fuori := _giro_sulla_spirale(inizio, s, angolo)
				for uscita in USCITE_DELLA_FELCE:
					var th: float = fuori + deg_to_rad(uscita)
					for stacco in STACCHI_DELLA_FELCE:
						var radice: Vector2 = p0 + Vector2.from_angle(fuori) * stacco
						var nuovi := {}
						var entra := true
						for id in felce:
							nuovi[id] = radice + felce[id].rotated(th)
							if not griglia.libero(nuovi[id], ingombro(id)):
								entra = false
								break
						if entra:
							for id in nuovi:
								_posizioni[id] = nuovi[id]
								griglia.aggiungi(nuovi[id], ingombro(id))
							messo = true
							break
					if messo:
						break
				if not messo:
					s += 12.0
			arco = s
			s_fila = maxf(s_fila, s) + Stile.PASSO_DEL_BRACCIO
		else:
			arco = s_fila
			for id in _in_fila(ramo):
				var q := Vector2.ZERO
				while true:
					q = _sulla_spirale(inizio, s_fila, angolo, ((n % 2) - 0.5) * Stile.CORSIA_DEL_BRACCIO)
					if griglia.libero(q, ingombro(id)):
						break
					s_fila += 12.0
				_posizioni[id] = q
				griglia.aggiungi(q, ingombro(id))
				s_fila += Stile.PASSO_DEL_BRACCIO
				n += 1
		# Il legame dal tronco: dall'elemento alla fine della barra, poi lungo la spina fino al punto del ramo, poi al nodo.
		var elemento: String = Albero.nodo_dell_albero(ramo)["genitore"]
		var punti := PackedVector2Array([_posizioni[elemento], Vector2.from_angle(angolo) * fine_x])
		var passi := maxi(2, int(arco / 20.0))
		for i in passi + 1:
			punti.append(_sulla_spirale(inizio, arco * i / passi, angolo, 0.0))
		punti.append(_posizioni[ramo])
		_percorsi[ramo] = punti


## Il punto della spirale del braccio all'arco s, spostato di "fuori" verso l'esterno: r cresce con s come s per il seno
## dell'inclinazione, e l'angolo come il logaritmo di r diviso per la tangente (la spirale logaritmica).
static func _sulla_spirale(inizio: float, s: float, angolo: float, fuori: float) -> Vector2:
	var r := inizio + s * sin(INCLINAZIONE_DEI_BRACCI)
	return Vector2.from_angle(_giro_sulla_spirale(inizio, s, angolo)) * (r + fuori)


## L'angolo del punto della spirale all'arco s: anche la direzione verso l'esterno del braccio in quel punto.
static func _giro_sulla_spirale(inizio: float, s: float, angolo: float) -> float:
	var r := inizio + s * sin(INCLINAZIONE_DEI_BRACCI)
	return angolo + log(r / inizio) / tan(INCLINAZIONE_DEI_BRACCI)


## Un ramo piccolo in fila, in profondita: il nodo, poi i figli, i rami piu piccoli prima, cosi le foglie stanno accanto
## al genitore.
static func _in_fila(id: String) -> Array:
	var fila := [id]
	for f in _per_grandezza(_figli.get(id, []), false):
		fila.append_array(_in_fila(f))
	return fila


static func _quanto(id: String) -> int:
	if not _quanti.has(id):
		var n := 1
		for f in _figli.get(id, []):
			n += _quanto(f)
		_quanti[id] = n
	return _quanti[id]


## I nodi dati in ordine di grandezza del ramo, crescente o decrescente; a parita, nell'ordine della tabella.
static func _per_grandezza(ids: Array, decrescente: bool) -> Array:
	var copia := ids.duplicate()
	copia.sort_custom(func(a, b):
		var qa := _quanto(a)
		var qb := _quanto(b)
		if qa != qb:
			return qa > qb if decrescente else qa < qb
		return _ordine[a] < _ordine[b])
	return copia


# ---------- la felce ----------

## La distanza dal nodo a cui cominciano i suoi figli: piu figli ha, piu lontano, perche stiano in cerchio senza che il
## legame di uno passi sopra un altro.
static func _anello(id: String) -> float:
	var vicini: int = _figli.get(id, []).size() + 1
	var r := Stile.RAGGIO_DEL_NODO_DELL_ALBERO
	for f in _figli.get(id, []):
		r = maxf(r, ingombro(f))
	return maxf(PASSO_MINIMO, (r + 6.0) / sin(PI / (vicini + 1)))


## La felce di un nodo, in coordinate sue: la radice in (0,0), il legame del genitore arriva da -x, il gambo parte verso
## +x. Il gambo e il cammino dei figli piu grandi, fino alla punta: gira a ogni nodo nel verso delle felci, poco alla
## base e di piu verso la punta, cosi si arriccia. Poi i rami laterali di ogni nodo del gambo, felci piu piccole fatte
## allo stesso modo, sul lato esterno del ricciolo, nel primo posto in cui non toccano niente.
static func _felce(nodo: String) -> Dictionary:
	var gambo := [nodo]
	while not _figli.get(gambo[-1], []).is_empty():
		var piu_grande: String = ""
		for f in _figli[gambo[-1]]:
			if piu_grande == "" or _quanto(f) > _quanto(piu_grande):
				piu_grande = f
		gambo.append(piu_grande)
	var n := gambo.size()
	var verso := VERSO_DELLE_FELCI
	var scarti := _scarti()
	# I rami laterali, gia fatti, e la loro larghezza.
	var laterali := {}
	var sotto := {}
	var larghezza := {}
	for c in gambo:
		laterali[c] = _figli.get(c, []).filter(func(f): return not f in gambo)
		larghezza[c] = 0.0
		for f in laterali[c]:
			sotto[f] = _felce(f)
			var y_min := INF
			var y_max := -INF
			for q in sotto[f].values():
				y_min = minf(y_min, q.y)
				y_max = maxf(y_max, q.y)
			larghezza[c] = maxf(larghezza[c], minf(y_max - y_min + 48.0, TETTO_DELLA_LARGHEZZA))
	var pos := {}
	var griglia := Griglia.new()
	pos[nodo] = Vector2.ZERO
	griglia.aggiungi(Vector2.ZERO, ingombro(nodo))
	var direzione := {nodo: 0.0}
	var h := 0.0
	var p := Vector2.ZERO
	# Il gambo.
	for i in range(1, n):
		var giro := deg_to_rad(lerpf(GIRO_ALLA_BASE, GIRO_ALLA_PUNTA, float(i) / maxi(1, n - 1)))
		var voluta := h + verso * giro
		var minimo := maxf(maxf(PASSO_MINIMO, _mezzo_anello(gambo[i - 1], laterali) + _mezzo_anello(gambo[i], laterali)),
			ALLARGA_IL_GAMBO * (larghezza[gambo[i - 1]] + larghezza[gambo[i]]) / 2.0)
		var messo := false
		var q := Vector2.ZERO
		var hn := voluta
		for passo in range(int(minimo), 1200, 6):
			for scarto in [0.0, 10.0, -10.0, 20.0, -20.0, 35.0, -35.0]:
				hn = voluta + deg_to_rad(scarto)
				q = p + Vector2.from_angle(hn) * passo
				if griglia.libero(q, ingombro(gambo[i])) and not _nel_corridoio(q) and griglia.legame_libero(p, q, p):
					messo = true
					break
			if messo:
				break
		if not messo:
			push_error("FormaDellAlbero: il gambo di %s non entra a %s" % [nodo, gambo[i]])
			break
		pos[gambo[i]] = q
		griglia.aggiungi(q, ingombro(gambo[i]))
		direzione[gambo[i]] = hn
		p = q
		h = hn
	# I rami laterali: il settore esterno di un nodo va dalla direzione del prossimo nodo del gambo a quella da cui si
	# arriva, girando dal lato opposto al ricciolo. I rami si spartiscono il settore, i grandi in mezzo, e si mettono dal
	# piu grande; se il posto assegnato non va, si prova accanto e piu lontano.
	for i in n:
		var c: String = gambo[i]
		if not pos.has(c) or laterali[c].is_empty():
			continue
		var pc: Vector2 = pos[c]
		var avanti: float = direzione[gambo[i + 1]] if i + 1 < n and direzione.has(gambo[i + 1]) else direzione[c]
		var indietro: float = direzione[c] + PI
		var ampiezza := fposmod((avanti - indietro) * verso, TAU)
		if ampiezza < 0.6:
			ampiezza = PI
		var k: int = laterali[c].size()
		var ordine := []
		ordine.resize(k)
		var sx := 0
		var dx := k - 1
		var j := 0
		for f in _per_grandezza(laterali[c], false):
			if j % 2 == 0:
				ordine[dx] = f
				dx -= 1
			else:
				ordine[sx] = f
				sx += 1
			j += 1
		var assegnato := {}
		for m in k:
			assegnato[ordine[m]] = avanti - verso * ampiezza * (m + 1) / (k + 1)
		var anello := _anello(c)
		for f in _per_grandezza(laterali[c], true):
			var trovati := {}
			for dd in range(0, 1200, 8):
				for a in scarti:
					var th: float = assegnato[f] + deg_to_rad(a)
					var radice := pc + Vector2.from_angle(th) * (anello + dd)
					trovati = _prova(griglia, pc, sotto[f], f, radice, th + verso * deg_to_rad(PIEGA_DEI_LATERALI))
					if not trovati.is_empty():
						break
				if not trovati.is_empty():
					break
			if trovati.is_empty():
				push_error("FormaDellAlbero: il ramo %s non entra" % f)
				continue
			for id in trovati:
				pos[id] = trovati[id]
				griglia.aggiungi(trovati[id], ingombro(id))
	return pos


## Gli scarti provati attorno al posto assegnato a un ramo laterale, in gradi: 0, 6, -6, 12, -12 e cosi fino a 180.
static func _scarti() -> Array:
	var a := [0.0]
	for y in range(6, 181, 6):
		a.append(float(y))
		a.append(-float(y))
	return a


## Meta dello spazio che un nodo del gambo vuole lungo il gambo: l'anello dei suoi figli se ha almeno due rami laterali,
## altrimenti mezzo passo.
static func _mezzo_anello(c: String, laterali: Dictionary) -> float:
	return _anello(c) if laterali[c].size() >= 2 else PASSO_MINIMO / 2.0


## Il corridoio da cui arriva il legame del genitore della felce, dietro la radice: resta libero.
static func _nel_corridoio(q: Vector2) -> bool:
	return q.x < -20.0 and absf(q.y) < Stile.RAGGIO_DEL_NODO_DELL_ALBERO + 26.0


## Prova il ramo "sotto" con la radice in "radice", girato di th: i suoi nodi se entra, vuoto se no. Entra se nessun nodo
## tocca quelli messi o sta nel corridoio, e se il legame dal genitore non passa sopra un nodo, ne vecchio ne nuovo.
static func _prova(griglia: Griglia, padre: Vector2, sotto: Dictionary, radice_id: String, radice: Vector2,
		th: float) -> Dictionary:
	var nuovi := {}
	for id in sotto:
		var q: Vector2 = radice + sotto[id].rotated(th)
		if not griglia.libero(q, ingombro(id)) or _nel_corridoio(q):
			return {}
		nuovi[id] = q
	if not griglia.legame_libero(padre, radice, padre):
		return {}
	for id in nuovi:
		if id != radice_id and _dal_segmento(nuovi[id], padre, radice) < Stile.RAGGIO_DEL_NODO_DELL_ALBERO + 4.0:
			return {}
	return nuovi


## La distanza piu corta tra due nodi qualsiasi, e lo spazio piu stretto tra i loro ingombri: per la prova.
static func distanza_piu_corta() -> float:
	var p := posizioni()
	var ids := p.keys()
	var minima := INF
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			minima = minf(minima, (p[ids[i]] - p[ids[j]]).length())
	return minima


static func spazio_piu_stretto() -> float:
	var p := posizioni()
	var ids := p.keys()
	var minimo := INF
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			minimo = minf(minimo, (p[ids[i]] - p[ids[j]]).length() - ingombro(ids[i]) - ingombro(ids[j]))
	return minimo
