class_name ImmaginiDelleReti
extends RefCounted
## La famiglia Rete (R-COS-1300): i nodi e i filamenti della ragnatela cosmica, le voci della Ragnatela cosmica del
## capitolo 7 (sessione scaletta-passo-9b-14). Il ponte di materia, il gas dei filamenti, il nodo verso cui cadiamo, il
## nostro bacino e i due nodi che si attraversano. I colori sono quelli della mappa della ragnatela
## (vista/mappa_della_ragnatela.gd, R-COS-1388), cosi la voce si riconosce dalla mappa: le galassie dei filamenti azzurro
## chiaro, i nodi bianco caldo; l'ammasso in collisione ha i colori delle immagini composte dei telescopi, come lo
## Scontro tra ammassi a schermo (R-COS-1395). Le misure vengono da FormeDelleVoci.MISURE_DELLA_RAGNATELA, cioe dai dati
## dello strato 2 (docs/cosmo/02-fatti-strato-2-capitolo-7.md).

## Le galassie che scorrono nei filamenti e i nodi, come sulla mappa.
const C_GALASSIE_DEI_FILI := ColoriDegliOggetti.GALASSIE_DEI_FILI
const C_NODO := ColoriDegliOggetti.NODO_DEI_FILI
## Il gas dei filamenti: il velo della mappa, piu chiaro, e le galassie spente perche si veda il gas. Licenza: il gas tra
## le galassie non si vede a occhio, e brilla appena nei raggi X.
const C_GAS_DEI_FILI := ColoriDegliOggetti.GAS_DEI_FILI
## Le frecce dei moti e la casa: l'arancio del filamento toccato sulla mappa, il bianco caldo della Galassia.
const C_FRECCE := Stile.C_FILAMENTO_SCELTO[0]
const C_CASA := ColoriDegliOggetti.BIANCO_DELLA_GALASSIA


## Il ponte di materia (R-COS-098): due nodi e il filamento che li unisce, un fiume di galassie lungo quanto il riquadro
## e largo quanto dicono i dati; dai nodi partono altri filamenti verso fuori, perche e un pezzo di una rete.
static func filamento(con_il_gas: bool) -> Node3D:
	var m := FormeDelleVoci.MISURE_DELLA_RAGNATELA
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var caso := RandomNumberGenerator.new()
	caso.seed = 98 if not con_il_gas else 105
	var stelle := []
	var a := Vector3(-1.75, -0.35, 0.55)
	var b := Vector3(1.75, 0.35, -0.55)
	var lungo := a.distance_to(b)
	var largo := lungo * float(m["spessore_del_filamento"]) / float(m["lunghezza_del_filamento"])
	var colore := C_GALASSIE_DEI_FILI
	if con_il_gas:
		# Le galassie ci sono ancora, ma spente: il gas e la parte grande della materia ordinaria (F-COS-197).
		colore = PezziDelleImmagini.spento(C_GALASSIE_DEI_FILI).lerp(C_GALASSIE_DEI_FILI, 0.35)
	fiume(stelle, caso, a, b, 150, largo, colore, 0.035, 0.06)
	for n in [a, b]:
		nodo(stelle, caso, n, 0.32, 70, not con_il_gas)
		for i in 2:
			# Verso fuori dal ponte: a sinistra dal nodo di sinistra, a destra da quello di destra.
			var verso := Vector3(0.3 * signf(n.x), caso.randf_range(-0.6, 0.6), caso.randf_range(-1.0, 1.0)).normalized()
			fiume(stelle, caso, n, n + verso * 1.1, 26, largo * 0.8, colore.darkened(0.35), 0.03, 0.045)
	if con_il_gas:
		# Il gas: tanti puntini radi del colore del velo, che riempiono il filamento piu largo delle galassie, perche il
		# gas caldo sta attorno a loro lungo tutto il ponte (F-COS-198).
		for i in 520:
			var t := caso.randf()
			var p := a.lerp(b, t) + _scarto(caso, largo * 1.5)
			stelle.append([p, caso.randf_range(0.022, 0.04), C_GAS_DEI_FILI.darkened(caso.randf_range(0.0, 0.3))])
	PezziDelleImmagini.metti_le_stelle(gira, stelle)
	return radice


## Il nodo verso cui cadiamo (R-COS-106): un nodo grande, fatto di due grumi vicini, i grandi ammassi che lo segnano, con
## i filamenti che arrivano da ogni parte e le frecce dei moti che puntano verso di lui.
static func grande_attrattore() -> Node3D:
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var caso := RandomNumberGenerator.new()
	caso.seed = 106
	var stelle := []
	var centro := Vector3.ZERO
	nodo(stelle, caso, centro + Vector3(-0.18, 0.05, 0.1), 0.34, 120, true)
	nodo(stelle, caso, centro + Vector3(0.22, -0.04, -0.12), 0.26, 80, true)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		var t := TAU * (i + caso.randf_range(-0.2, 0.2)) / 7.0
		var da := Vector3(cos(t) * 2.15, caso.randf_range(-0.7, 0.7), sin(t) * 2.15)
		fiume(stelle, caso, da, centro, 70, 0.16, C_GALASSIE_DEI_FILI, 0.03, 0.05)
		freccia(st, da.lerp(centro, 0.45), da.lerp(centro, 0.62), 0.1, C_FRECCE)
	PezziDelleImmagini.aggiungi(gira, st)
	PezziDelleImmagini.metti_le_stelle(gira, stelle)
	return radice


## Il nostro bacino (R-COS-107): un pezzo di ragnatela visto da sopra, con i filamenti che si uniscono e scendono tutti
## verso il nodo verso cui cadiamo, al centro, con le frecce dei moti; il bordo del bacino e una linea di puntini, oltre
## cui i moti vanno altrove, e la Galassia sta vicino al bordo (F-COS-187). Le misure sono quelle dei dati: il bacino e
## largo circa 520 milioni di anni luce.
static func laniakea() -> Node3D:
	var m := FormeDelleVoci.MISURE_DELLA_RAGNATELA
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var caso := RandomNumberGenerator.new()
	caso.seed = 107
	var stelle := []
	var raggio := 2.05
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Il bordo: un giro irregolare, appena schiacciato.
	var bordo := func(t: float) -> float:
		return raggio * (0.88 + 0.08 * sin(3.0 * t + 0.6) + 0.05 * sin(5.0 * t + 1.9))
	for i in 140:
		var t := TAU * i / 140.0
		stelle.append([Vector3(cos(t), 0.0, sin(t)) * bordo.call(t), 0.03, C_FRECCE.darkened(0.2)])
	nodo(stelle, caso, Vector3.ZERO, 0.3, 110, true)
	# I rami: ogni ramo grande parte dal bordo, si piega verso il centro e raccoglie due rami piu piccoli.
	for i in 6:
		var t := TAU * (i + 0.15) / 6.0 + caso.randf_range(-0.2, 0.2)
		var fuori: Vector3 = Vector3(cos(t), caso.randf_range(-0.08, 0.08), sin(t)) * bordo.call(t) * 0.97
		var mezzo: Vector3 = fuori * 0.5 + Vector3(-sin(t), 0.0, cos(t)) * 0.25
		fiume(stelle, caso, fuori, mezzo, 34, 0.09, C_GALASSIE_DEI_FILI, 0.028, 0.042)
		fiume(stelle, caso, mezzo, Vector3.ZERO, 34, 0.1, C_GALASSIE_DEI_FILI, 0.03, 0.045)
		freccia(st, mezzo.lerp(Vector3.ZERO, 0.35), mezzo.lerp(Vector3.ZERO, 0.55), 0.08, C_FRECCE)
		for lato in [-1.0, 1.0]:
			var t2: float = t + lato * 0.45
			var da: Vector3 = Vector3(cos(t2), 0.0, sin(t2)) * bordo.call(t2) * 0.9
			fiume(stelle, caso, da, mezzo, 18, 0.07, C_GALASSIE_DEI_FILI.darkened(0.15), 0.025, 0.035)
	# La casa: la Galassia vicino al bordo, un puntino chiaro con un anello, piu grande del vero perche si veda.
	var t_casa := deg_to_rad(float(m["angolo_della_casa"]))
	var casa: Vector3 = Vector3(cos(t_casa), 0.0, sin(t_casa)) * bordo.call(t_casa) * 0.88
	stelle.append([casa + Vector3(0, 0.05, 0), 0.09, C_CASA])
	for i in 18:
		var a := TAU * i / 18.0
		stelle.append([casa + Vector3(cos(a), 0.0, sin(a)) * 0.17 + Vector3(0, 0.05, 0), 0.022, C_CASA])
	PezziDelleImmagini.aggiungi(gira, st)
	PezziDelleImmagini.metti_le_stelle(gira, stelle)
	gira.rotation.x = deg_to_rad(-10.0)
	return radice


## I due nodi che si attraversano (R-COS-108), come l'ammasso in collisione 1E0657-558 e come lo Scontro tra ammassi a
## schermo (R-COS-1395): dopo l'incontro i due ammassi, uno grande a sinistra e uno piccolo a destra, sono andati avanti
## con le loro galassie gialle e con la massa misurata dalle lenti, un alone blu scuro attorno a ognuno; il gas caldo di
## tutti e due, rosa, e rimasto indietro tra loro, e davanti al gas del piccolo c'e l'arco dell'urto. La distanza tra i
## due ammassi e quella dei dati. I colori sono quelli delle immagini composte. Licenza: la materia oscura e il gas dei
## raggi X non si vedono a occhio.
static func ammasso_in_collisione() -> Node3D:
	return ImmaginiDelleReti.due_ammassi(1.0)


## Due ammassi che si attraversano, stesi in orizzontale sullo schermo: "dopo" e 0 al momento dell'incontro, quando i due
## ammassi sono quasi uno sull'altro e il gas si accende nel mezzo, con le scie da dove arrivano, e 1 quando sono lontani
## quanto l'ammasso in collisione dei dati. La massa delle lenti e una nube di puntini blu scuro (R-GEN-533), radi
## perche le galassie si vedano dentro, con un bordo chiaro che li stacca dal fondo; il gas caldo e un grumo rosa a facce.
static func due_ammassi(dopo: float) -> Node3D:
	var m := FormeDelleVoci.MISURE_DELLA_RAGNATELA
	var radice := Node3D.new()
	var gira := Node3D.new()
	gira.name = "gira"
	radice.add_child(gira)
	var caso := RandomNumberGenerator.new()
	caso.seed = 108 if dopo > 0.5 else 649
	var stelle := []
	# La materia oscura sta a parte, perche solo le sue palline hanno il bordo.
	var materia := []
	# Nel riquadro la distanza tra i due centri della massa e 2,7 dopo l'incontro; gli aloni hanno la misura dei dati
	# rispetto a quella distanza, e il piccolo e grande quanto dice "alone_piccolo_sul_grande".
	var distanza := 2.7 * dopo + 0.5 * (1.0 - dopo)
	var r_grande := 2.7 * float(m["raggio_dell_alone_grande"]) / float(m["distanza_dei_due_ammassi"])
	var r_piccolo := r_grande * float(m["alone_piccolo_sul_grande"])
	var grande := PezziDelleImmagini.sullo_schermo(-distanza * 0.5 + (0.2 if dopo < 0.5 else 0.0), 0.0, 0.0)
	var piccolo := PezziDelleImmagini.sullo_schermo(distanza * 0.5, -0.05, 0.0)
	var massa := EventiASchermo.C_MASSA_DELLE_LENTI
	for c in [[grande, r_grande, 70, 320], [piccolo, r_piccolo, 30, 160]]:
		for i in int(c[3]):
			var p: Vector3 = c[0] + PezziDelleImmagini.direzione(caso) * float(c[1]) * pow(caso.randf(), 0.7)
			materia.append([p, caso.randf_range(0.025, 0.045), massa.darkened(snappedf(caso.randf_range(0.0, 0.15), 0.05))])
		for i in int(c[2]):
			var p: Vector3 = c[0] + PezziDelleImmagini.direzione(caso) * float(c[1]) * 0.6 * pow(caso.randf(), 1.3)
			stelle.append([p, caso.randf_range(0.045, 0.08), EventiASchermo.C_GALASSIE_DELL_AMMASSO])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rosa := EventiASchermo.C_GAS_CALDO
	var avanti := PezziDelleImmagini.sullo_schermo(1.0, 0.0, 0.0)
	var gas_piccolo: Vector3
	if dopo > 0.5:
		# Dopo: il gas di tutti e due e rimasto indietro, verso il mezzo; quello del piccolo e una punta a proiettile.
		var gas_grande := grande.lerp(piccolo, 0.3)
		gas_piccolo = grande.lerp(piccolo, 0.66)
		PezziDelleImmagini.sfera(st, gas_grande, r_grande * 0.5, PezziDelleImmagini.toni(rosa), 2, 71, 0.06, false, 0.0,
			Vector3(0.9, 0.6, 0.9))
		PezziDelleImmagini.sfera(st, gas_piccolo, r_piccolo * 0.6, PezziDelleImmagini.toni(rosa.lightened(0.15)), 2, 72,
			0.06, false, 0.0, Vector3(0.9, 0.6, 0.9))
	else:
		# All'incontro: un solo gas schiacciato tra i due, acceso e piu chiaro, e le scie da dove arrivano i due ammassi.
		gas_piccolo = grande.lerp(piccolo, 0.55)
		PezziDelleImmagini.sfera(st, gas_piccolo, r_grande * 0.5, PezziDelleImmagini.toni(rosa.lightened(0.3)), 2, 73, 0.06,
			false, 0.0, Vector3(0.7, 0.8, 0.7))
		for c in [[grande, -1.0], [piccolo, 1.0]]:
			for i in 26:
				var t := float(i) / 25.0
				var p: Vector3 = c[0] + avanti * float(c[1]) * (0.5 + 1.3 * t)
				materia.append([p, 0.05 * (1.0 - 0.6 * t), massa.lightened(0.2).darkened(snappedf(0.6 * t, 0.15))])
	# L'arco dell'urto, davanti al gas del piccolo, verso dove corre: un arco di puntini rosa chiaro.
	var su := PezziDelleImmagini.sullo_schermo(0.0, 1.0, 0.0)
	var r_arco := r_piccolo * (0.85 if dopo > 0.5 else 1.1)
	for i in 44:
		var a := deg_to_rad(lerpf(-65.0, 65.0, i / 43.0))
		stelle.append([gas_piccolo + (avanti * cos(a) + su * sin(a)) * r_arco, 0.035, rosa.lightened(0.45)])
	PezziDelleImmagini.aggiungi(gira, st)
	PezziDelleImmagini.metti_le_stelle(gira, stelle)
	PezziDelleImmagini.metti_le_stelle(gira, materia)
	PezziDelleImmagini.metti_il_bordo(gira, materia, Stile.C_ORLO_DELLA_MATERIA_OSCURA, Stile.PALLINA_CON_IL_BORDO)
	return radice


## Un fiume di galassie da "da" ad "a": "quante" palline sparse attorno alla linea, appena curva, larghe "largo".
static func fiume(stelle: Array, caso: RandomNumberGenerator, da: Vector3, a: Vector3, quante: int, largo: float,
		colore: Color, piccola: float, grande: float) -> void:
	var curva := _scarto(caso, da.distance_to(a) * 0.12)
	for i in quante:
		var t := caso.randf()
		var p := da.lerp(a, t) + curva * sin(PI * t) + _scarto(caso, largo * 0.5)
		stelle.append([p, caso.randf_range(piccola, grande), colore.darkened(caso.randf_range(0.0, 0.25))])


## Un nodo: un grumo di galassie piu fitto al centro, bianco caldo se acceso, del colore dei filamenti se no.
static func nodo(stelle: Array, caso: RandomNumberGenerator, centro: Vector3, raggio: float, quante: int,
		acceso: bool) -> void:
	for i in quante:
		var p := centro + PezziDelleImmagini.direzione(caso) * raggio * pow(caso.randf(), 1.6)
		stelle.append([p, caso.randf_range(0.04, 0.08), (C_NODO if acceso else C_GALASSIE_DEI_FILI).darkened(
			caso.randf_range(0.0, 0.2))])


## Una freccia piatta da "da" ad "a": un'asta sottile e una punta, larga "larga".
static func freccia(st: SurfaceTool, da: Vector3, a: Vector3, larga: float, colore: Color) -> void:
	var verso := (a - da).normalized()
	var lato := verso.cross(Vector3.UP).normalized() * larga
	var punta := a + verso * larga * 1.6
	st.set_color(colore)
	for v in [a + lato, punta, a - lato]:
		st.add_vertex(v + Vector3(0, 0.04, 0))
	var asta := lato * 0.3
	for v in [da + asta, a + asta, a - asta, da + asta, a - asta, da - asta]:
		st.add_vertex(v + Vector3(0, 0.04, 0))


## Uno spostamento a caso in una palla di raggio circa "raggio", piu fitto al centro.
static func _scarto(caso: RandomNumberGenerator, raggio: float) -> Vector3:
	return Vector3(caso.randfn(0.0, raggio * 0.5), caso.randfn(0.0, raggio * 0.5), caso.randfn(0.0, raggio * 0.5))
