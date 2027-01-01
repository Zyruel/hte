class_name RocciaDellaDiscesa
extends Node2D
## La roccia a facce in cui sono scavati i nodi e le gallerie dell'albero: la stella grande in cima, a strati, e la stella
## gialla del capitolo 2. Le facce sono gia pronte in un file (RocciaScavata, lo fa prova_a_mano/scava_la_roccia.gd), con
## tre colori ognuna: intera, sull'orlo di uno scavo, in fondo a uno scavo. Qui si sceglie quale mostrare: un nodo che il
## giocatore non conosce non ha ancora il suo scavo, attorno a uno che si compra la roccia si accende di arancio, e uno
## strato spento resta un tono appena visibile.

## Le facce sono divise in fasce una sotto l'altra, alte come le altre della discesa: quando cambia un nodo si rifa solo
## la sua.
const ALTA := FasceDellaDiscesa.ALTA
## Quanto e scura la meta di sotto della stella, finche non esplode.
const OMBRA_DI_SOTTO := 0.45

var _dati: RocciaScavata
## Per ogni fascia: le facce, il suo disegno e cio che mostrava l'ultima volta.
var _fasce: Array[Dictionary] = []
## La meta di sotto della stella grande, che un passaggio muove da sola.
var sotto := Node2D.new()
## Il nucleo di ferro, tutto: il passaggio dell'esplosione lo fa crollare prima del resto, e poi non c'e piu.
var nucleo := Node2D.new()


func _init(dati: RocciaScavata) -> void:
	_dati = dati
	add_child(sotto)
	add_child(nucleo)
	# Di ogni fascia, a quale parte appartiene: a cio che resta, alla meta di sotto o al nucleo.
	var parti := [self, sotto, nucleo]
	var per_fascia := {}
	for f in dati.strato.size():
		var alto := INF
		for k in 3:
			alto = minf(alto, dati.punti[dati.facce[f * 3 + k]].y)
		var parte := int(dati.di_sotto[f])
		if dati.ultimo_strato > 0 and dati.strato[f] == dati.ultimo_strato:
			parte = 2
		var chiave := Vector2i(floori(alto / ALTA), parte)
		if not per_fascia.has(chiave):
			per_fascia[chiave] = PackedInt32Array()
		per_fascia[chiave].append(f)
	for chiave: Vector2i in per_fascia:
		var disegno := MeshInstance2D.new()
		parti[chiave.y].add_child(disegno)
		var facce: PackedInt32Array = per_fascia[chiave]
		var punti := PackedVector2Array()
		var di_chi := {}
		var strati := {}
		for f in facce:
			for k in 3:
				punti.append(dati.punti[dati.facce[f * 3 + k]])
			strati[dati.strato[f]] = true
			for j in range(dati.da_chi[f], dati.da_chi[f + 1]):
				di_chi[dati.chi_scava[j]] = true
			for j in range(dati.da_quale_luce[f], dati.da_quale_luce[f + 1]):
				di_chi[dati.chi_illumina[j]] = true
		_fasce.append({"facce": facce, "punti": punti, "disegno": disegno, "di_chi": di_chi.keys(),
			"strati": strati.keys(), "visto": []})


## Rifa le fasce che cambiano. "scavati" e "accesi" sono i nomi (di un nodo, o "via:" e il nodo per la sua galleria, o
## "filone:" e il numero) di chi ha il suo scavo e di chi ha la roccia arancio; "strati_accesi" uno per strato.
func metti(scavati: Dictionary, accesi: Dictionary, strati_accesi: Array) -> void:
	var scava := PackedByteArray()
	var accende := PackedByteArray()
	for nome in _dati.nomi:
		scava.append(int(scavati.has(nome)))
		accende.append(int(accesi.has(nome)))
	for fascia in _fasce:
		var visto := []
		for i: int in fascia["di_chi"]:
			visto.append(scava[i] + 2 * accende[i])
		for s: int in fascia["strati"]:
			visto.append(strati_accesi[s])
		if visto != fascia["visto"]:
			fascia["visto"] = visto
			_rifai(fascia, scava, accende, strati_accesi)


func _rifai(fascia: Dictionary, scava: PackedByteArray, accende: PackedByteArray, strati_accesi: Array) -> void:
	var colori := PackedColorArray()
	for f: int in fascia["facce"]:
		var quanto := 0
		for j in range(_dati.da_chi[f], _dati.da_chi[f + 1]):
			if scava[_dati.chi_scava[j]]:
				quanto = maxi(quanto, _dati.quanto_scava[j])
		var colore := Color.hex(_dati.colori[f * 3 + quanto])
		if not strati_accesi[_dati.strato[f]]:
			colore = colore.lerp(FondaleDellaDiscesa.C_SPENTO, 0.87)
		elif _dati.di_sotto[f] and _dati.strato[f] < _dati.ultimo_strato:
			colore = colore.lerp(FondaleDellaDiscesa.C_SPENTO, OMBRA_DI_SOTTO)
		if quanto < 2:
			for j in range(_dati.da_quale_luce[f], _dati.da_quale_luce[f + 1]):
				if accende[_dati.chi_illumina[j]]:
					colore = colore.lerp(Color.hex(_dati.arancio[f]), _dati.quanto_illumina[j])
		for _k in 3:
			colori.append(colore)
	var dati := []
	dati.resize(Mesh.ARRAY_MAX)
	dati[Mesh.ARRAY_VERTEX] = fascia["punti"]
	dati[Mesh.ARRAY_COLOR] = colori
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dati)
	fascia["disegno"].mesh = mesh


## Si disegnano solo le fasce vicine a cio che e a schermo.
func in_vista(alto: float, basso: float) -> void:
	for fascia in _fasce:
		var da: float = fascia["punti"][0].y
		fascia["disegno"].visible = da > alto - 2.0 * ALTA and da < basso + 2.0 * ALTA
