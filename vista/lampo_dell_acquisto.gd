class_name LampoDellAcquisto
extends Control
## Comprato un livello, dal bottone parte una scia che risale il filo della riga fino al suo strato, e li c'e un lampo: si
## vede dove e andato cio che si e speso. Si ridisegna solo mentre c'e una scia, e non riceve il tocco.

## I secondi in tutto, e in parti di quei secondi quando la scia arriva e comincia il lampo.
const DURATA := 0.9
const ARRIVO := 0.45
const GRANI := 60
const LUNGO_IL_LAMPO := 92.0

## Le scie a schermo, per generatore: chi compra in fretta riparte, e non ne ha due sullo stesso filo.
var _scie := {}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(false)


## La scia del generatore k lungo i punti di "strada", dal bottone allo strato.
func parti(k: int, strada: PackedVector2Array) -> void:
	if RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE):
		return
	var curva := Curve2D.new()
	for punto in strada:
		curva.add_point(punto)
	_scie[k] = {"eta": 0.0, "curva": curva}
	set_process(true)


func _process(delta: float) -> void:
	for k in _scie.keys():
		_scie[k]["eta"] += delta
		if _scie[k]["eta"] >= DURATA:
			_scie.erase(k)
	if _scie.is_empty():
		set_process(false)
	queue_redraw()


func _draw() -> void:
	var punti := PackedVector2Array()
	var colori := PackedColorArray()
	var trama := PackedVector2Array()
	for scia: Dictionary in _scie.values():
		var p: float = scia["eta"] / DURATA
		var curva: Curve2D = scia["curva"]
		var lunga := curva.get_baked_length()
		for i in GRANI:
			var q := p / ARRIVO - i * 0.008
			if q <= 0.0 or p >= ARRIVO + 0.08:
				continue
			var sparso := Vector2(PezziDelFondale.caso(i) - 0.5, PezziDelFondale.caso(i + 50) - 0.5) * (4.0 + i * 0.3)
			VeliDiGas.aggiungi_un_grano(curva.sample_baked(lunga * smoothstep(0.0, 1.0, q)) + sparso,
				6.0 * (1.0 - float(i) / GRANI) + 1.0, Color(Stile.C_ACCENTO if i % 3 else LuciECorpi.LUCE_CALDA, 0.9), punti,
				colori, trama)
	if not punti.is_empty():
		VeliDiGas.manda(self, punti, colori, trama)
	for scia: Dictionary in _scie.values():
		var curva: Curve2D = scia["curva"]
		LuciECorpi.raggi(self, curva.get_point_position(curva.point_count - 1), LUNGO_IL_LAMPO,
			LuciECorpi.tra(scia["eta"] / DURATA, ARRIVO - 0.03, 1.0), LuciECorpi.LUCE_CALDA, LuciECorpi.ORO_DEI_RAGGI, 26)
