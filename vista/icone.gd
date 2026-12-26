class_name Icone
extends RefCounted
## I glifi dell'interfaccia, a facce (R-GEN-487): poche facce piane con la luce da sinistra in alto, ognuna del suo
## colore, come la stella della Run. Il font di Godot non ha i simboli, e un pacchetto di icone avrebbe un'altra lingua.
## I poligoni stanno in dati_dei_glifi.gd (li scrive tools/hte_glifi.py): qui si portano sullo schermo.
##
## Ci sono le voci della barra (R-GEN-310), l'ingranaggio, il ritorno indietro, la voce chiusa (R-COS-843) e i simboli
## dei potenziamenti, una forma per tipo (R-COS-1381, R-COS-1988). Le voci della barra hanno anche la copia spenta,
## in azzurri smorzati, per quando non si e li (R-GEN-486).

## I poligoni gia costruiti: un glifo ha da 8 a 40 pezzi e a schermo sono decine, quindi i punti si fanno una volta.
static var _pronti := {}


## I pezzi di un glifo, ognuno [colore, punti], su un quadrato da -1 a 1. Vuoto se il glifo non c'e.
static func pezzi(nome: String, spento: bool = false) -> Array:
	var chiave := nome + ("/spento" if spento else "")
	if not _pronti.has(chiave):
		var dati: Array = DatiDeiGlifi.SPENTI[nome] if spento and DatiDeiGlifi.SPENTI.has(nome) \
			else DatiDeiGlifi.ACCESI.get(nome, [])
		var meta: float = DatiDeiGlifi.LATO / 2.0
		var fatti := []
		for pezzo in dati:
			var numeri: Array = pezzo[1]
			var punti := PackedVector2Array()
			for i in range(0, numeri.size(), 2):
				punti.append(Vector2(numeri[i] - meta, numeri[i + 1] - meta) / meta)
			fatti.append([Color(pezzo[0]), punti])
		_pronti[chiave] = fatti
	return _pronti[chiave]


## Disegna il glifo "nome" su "dove", al centro "centro", grande 2 x "lato".
static func disegna(dove: CanvasItem, nome: String, centro: Vector2, lato: float, spento: bool = false) -> void:
	var posto := Transform2D(0.0, Vector2(lato, lato), 0.0, centro)
	for pezzo in pezzi(nome, spento):
		dove.draw_colored_polygon(posto * (pezzo[1] as PackedVector2Array), pezzo[0])
