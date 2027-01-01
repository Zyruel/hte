class_name FigureDelleVoci
extends Node
## Le figure ferme delle voci negli album (R-COS-2354): il modello 3D di ogni voce si disegna una volta in una finestra
## a parte, e nella pagina sta la sua immagine piatta, anche colorata di un colore solo per la voce che manca (la
## sagoma). Si disegnano poche per fotogramma, solo quelle vicine a cio che si vede, mentre si scorre; restano finche
## chi le usa non le butta (butta), cosi tornando da una scheda non si rifanno. Le finestre stanno qui sotto, e non nei
## nodi della pagina, che si ricostruiscono.

## Le finestre gia disegnate, per chiave, e le figure che aspettano la loro.
var _finestre := {}
var _in_attesa: Array[TextureRect] = []
## I materiali delle sagome, uno per colore, gli stessi per tutte le schermate.
static var _sagome := {}
static var _ombra: Shader
static var _della_finestra: CanvasItemMaterial
## Lo stesso per le figure spente.
static var _spenti := {}
static var _spento: Shader


func _init() -> void:
	name = "FigureDelleVoci"


## Una figura di "misura" punti per la forma data; "chiave" dice di chi e, e due figure con la stessa chiave usano la
## stessa finestra. Con "sagoma" (un colore con alfa) la figura e di quel colore solo.
func figura(chiave: String, forma: Dictionary, misura: Vector2, sagoma := Color(0, 0, 0, 0)) -> TextureRect:
	var f := TextureRect.new()
	f.custom_minimum_size = misura
	f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	f.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.set_meta("chiave", "%s %dx%d" % [chiave, int(misura.x), int(misura.y)])
	f.set_meta("forma", forma)
	f.set_meta("misura", misura)
	f.material = materiale_della_sagoma(sagoma) if sagoma.a > 0.0 else materiale_della_finestra()
	if _finestre.has(f.get_meta("chiave")):
		f.texture = _finestre[f.get_meta("chiave")].get_texture()
	else:
		_in_attesa.append(f)
	return f


## Il materiale con cui si mostra una finestra 3D trasparente: i suoi colori sono gia moltiplicati per la trasparenza, e
## moltiplicati un'altra volta il gas verrebbe scuro.
static func materiale_della_finestra() -> CanvasItemMaterial:
	if _della_finestra == null:
		_della_finestra = CanvasItemMaterial.new()
		_della_finestra.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	return _della_finestra


## Il materiale che disegna un'immagine con un colore solo, tenendo il suo contorno.
static func materiale_della_sagoma(colore: Color) -> ShaderMaterial:
	if not _sagome.has(colore):
		if _ombra == null:
			_ombra = Shader.new()
			_ombra.code = "shader_type canvas_item;\nuniform vec4 tinta;\n" \
				+ "void fragment() { COLOR = vec4(tinta.rgb, texture(TEXTURE, UV).a * tinta.a); }"
		var m := ShaderMaterial.new()
		m.shader = _ombra
		m.set_shader_parameter("tinta", colore)
		_sagome[colore] = m
	return _sagome[colore]


## Il materiale di una figura spenta, per gli album non ancora aperti (R-COS-2352): le facce restano, in un colore
## solo, piu chiaro dove la figura era chiara. La sagoma qui sopra invece e piatta: dice solo il contorno.
static func materiale_spento(colore: Color) -> ShaderMaterial:
	if not _spenti.has(colore):
		if _spento == null:
			_spento = Shader.new()
			# "chiaro" e la luminanza, quanto un colore sembra chiaro all'occhio: il verde conta piu del blu.
			_spento.code = "shader_type canvas_item;\nuniform vec4 tinta;\n" \
				+ "void fragment() { vec4 c = texture(TEXTURE, UV); float chiaro = dot(c.rgb, vec3(0.299, 0.587, 0.114));\n" \
				+ "COLOR = vec4(tinta.rgb * (0.6 + 0.8 * chiaro), c.a * tinta.a); }"
		var m := ShaderMaterial.new()
		m.shader = _spento
		m.set_shader_parameter("tinta", colore)
		_spenti[colore] = m
	return _spenti[colore]


## Butta le figure disegnate: quando si lascia l'album.
func butta() -> void:
	for chiave in _finestre:
		_finestre[chiave].queue_free()
	_finestre.clear()
	_in_attesa.clear()


## Quante finestre ci sono e quante figure aspettano: per le prove.
func conto() -> Array:
	return [_finestre.size(), _in_attesa.size()]


func _process(_delta: float) -> void:
	if _in_attesa.is_empty():
		return
	var fatte := 0
	var restano: Array[TextureRect] = []
	for f in _in_attesa:
		# Una figura di una pagina ricostruita non c'e piu.
		if not is_instance_valid(f) or f.is_queued_for_deletion():
			continue
		var chiave: String = f.get_meta("chiave")
		if _finestre.has(chiave):
			f.texture = _finestre[chiave].get_texture()
			continue
		if fatte >= Stile.FIGURE_PER_FOTOGRAMMA or not _vicina(f):
			restano.append(f)
			continue
		var scala := clampf(f.get_viewport().get_final_transform().get_scale().x, 1.0, Stile.SCALA_DELLE_FIGURE)
		var finestra := ImmagineDellaVoce.finestra_ferma(f.get_meta("forma"), Vector2i(f.get_meta("misura") * scala))
		add_child(finestra)
		_finestre[chiave] = finestra
		f.texture = finestra.get_texture()
		fatte += 1
	_in_attesa = restano


## Vero se la figura si vede o sta per vedersi: vicino a cio che la finestra del gioco mostra.
func _vicina(f: TextureRect) -> bool:
	return f.is_visible_in_tree() and f.size.x > 0.0 \
		and f.get_viewport_rect().grow(Stile.MARGINE_DELLE_FIGURE).intersects(f.get_global_rect())
