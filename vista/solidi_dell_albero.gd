class_name SolidiDellAlbero
extends RefCounted
## I cristalli dei nodi dell'albero: la forma dice il tipo (R-COS-2342), il colore lo stato. Sono fermi e visti di fronte,
## quindi si modellano una volta (FacceASchermo) e restano forme piatte con la luce gia dentro: la scheda grafica non fa
## conti, e scorrere li sposta soltanto. Un elemento e la pietra a sei lati della Tavola; un potenziamento una piramide,
## un evento un ottaedro, una meccanica un dodecaedro, una classe di stella una stella, una ricetta un cubo, un'apertura
## un anello. Fa eccezione la supernova da collasso: aperta e cio che resta della stella, una stella di neutroni
## (R-COS-2133).

## Quanto un cristallo e chiaro da solo, per stato: chi si compra piu di tutti, chi e chiuso quasi niente.
const BRILLA_APERTO := 0.3
const BRILLA_DA_COMPRARE := 0.42
const BRILLA_CHIUSO := 0.1
## Le forme si modellano con questo raggio, in punti, e si disegnano alla misura che serve.
const RAGGIO := 32.0
## Quante zolle ha la stella di neutroni, e quanto e chiara da sola.
const ZOLLE_DELLA_STELLA_DI_NEUTRONI := 7
const BRILLA_LA_STELLA_DI_NEUTRONI := 0.3

static var _forme := {}


## Vero se il nodo si disegna come la stella di neutroni che resta dopo l'esplosione.
static func e_la_stella_di_neutroni(id: String, stato: int) -> bool:
	return id == FormaDellAlbero.NODO_CHE_APRE_LA_STELLA and stato == AlberoDisegnato.Stato.APERTO


## La forma del nodo "id" nello stato dato, di raggio RAGGIO attorno allo zero. "esplosa" e falso finche il passaggio 1
## non arriva al lampo: fino ad allora la stella di neutroni non c'e.
static func forma(id: String, stato: int, esplosa := true) -> ArrayMesh:
	var di_neutroni := esplosa and e_la_stella_di_neutroni(id, stato)
	var tipo := String(Albero.nodo_dell_albero(id)["tipo"])
	var colore := colore_del_nodo(id, stato)
	var chiave := "%s %s %d" % [tipo, colore.to_html(), stato]
	if stato == AlberoDisegnato.Stato.DA_SCOPRIRE:
		chiave = "gabbia"
	elif di_neutroni:
		chiave = "stella di neutroni"
	if not _forme.has(chiave):
		var t := PezziDelFondale.Tavolozza.new()
		t.scala = 1.0
		if chiave == "gabbia":
			_gabbia(t)
		elif di_neutroni:
			FacceASchermo.new(t).corpo(Vector2.ZERO, RAGGIO, ImmaginiDeiDestini.pelle_di_neutroni,
				ZOLLE_DELLA_STELLA_DI_NEUTRONI, BRILLA_LA_STELLA_DI_NEUTRONI)
		else:
			FacceASchermo.new(t).cristallo(tipo, RAGGIO, colore, {AlberoDisegnato.Stato.APERTO: BRILLA_APERTO,
				AlberoDisegnato.Stato.COMPRABILE: BRILLA_DA_COMPRARE}.get(stato, BRILLA_CHIUSO))
		_forme[chiave] = t.forma()
	return _forme[chiave]


## Il colore di un nodo: arancio si compra, blu spento chiuso; aperto e avorio, e un elemento ha il colore della strada da
## cui viene, come nella Tavola.
static func colore_del_nodo(id: String, stato: int) -> Color:
	if stato == AlberoDisegnato.Stato.APERTO:
		var z := numero(id)
		return ColoriDegliOggetti.colore_dell_elemento(z) if z > 0 else Stile.C_NODO_APERTO_DELL_ALBERO
	return AlberoDisegnato.colore_dello_stato(stato)


## Il numero atomico dell'elemento di un nodo; 0 se il nodo non e un elemento.
static func numero(id: String) -> int:
	var nodo := Albero.nodo_dell_albero(id)
	return Nomi.protoni(String(nodo["nome"])) if nodo["tipo"] == "Elemento" else 0


## Il nodo da scoprire: gli spigoli di un cristallo vuoto, che non dice il tipo.
static func _gabbia(t: PezziDelFondale.Tavolozza) -> void:
	var solido := PezziDelleImmagini.icosaedro(0)
	var gira := Basis.from_euler(Vector3(0.35, 0.2, 0.1))
	for f: Array in solido[1]:
		for k in 3:
			var a: Vector3 = gira * (solido[0][f[k]] as Vector3).normalized() * RAGGIO * 0.86
			var b: Vector3 = gira * (solido[0][f[(k + 1) % 3]] as Vector3).normalized() * RAGGIO * 0.86
			# Ogni spigolo e di due facce: si disegna una volta sola, e solo se sta davanti.
			if f[k] < f[(k + 1) % 3] and a.z + b.z > -RAGGIO * 0.3:
				t.tratto(Stile.C_NODO_DA_SCOPRIRE_DELL_ALBERO, Vector2(a.x, -a.y), Vector2(b.x, -b.y), 3.0)
