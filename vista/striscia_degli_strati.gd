class_name StrisciaDegliStrati
extends HBoxContainer
## In fondo alla scheda, i tre strati di una voce (R-GEN-153): un tratto a facce per strato, del colore della voce se e
## aperto e buio se e chiuso, con il nome sotto. Toccarne uno mostra la sua pagina (R-GEN-567).

signal scelto(numero: int)

const NOMI := ["Incontro", "Familiarità", "Altro mondo"]
const PEZZI := 5


func _init() -> void:
	add_theme_constant_override("separation", Stile.SPAZIO_TRA_GLI_STRATI)


## Rifa i tre tratti: quanti strati sono aperti, quale si guarda (da 1), il colore, e il nome del primo chiuso, che dice
## quanto manca.
func mostra(aperti: int, guardato: int, colore: Color, quanto_manca: String) -> void:
	Stile.svuota(self)
	for i in 3:
		var aperto := i < aperti
		var tratto := Button.new()
		Stile.senza_lastra(tratto)
		tratto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tratto.custom_minimum_size.y = Stile.ALTEZZA_DEGLI_STRATI_IN_FONDO
		tratto.set_meta("aperto", aperto)
		var qui := i + 1 == guardato
		tratto.draw.connect(_disegna.bind(tratto, colore if aperto else Stile.C_BOTTONE_BLU, qui or not aperto, i))
		var nome := Stile.testo(quanto_manca if i == aperti and quanto_manca != "" else NOMI[i],
			"SopraDelloStrato" if qui else "TestoPiccolo")
		nome.position.y = Stile.SPESSORE_DELLA_STRISCIA + Stile.STACCO_DEI_NOMI_DEGLI_STRATI
		tratto.add_child(nome)
		tratto.resized.connect(func(): nome.size.x = tratto.size.x)
		tratto.pressed.connect(func(): scelto.emit(i + 1))
		add_child(tratto)


## Il tratto a facce: ogni pezzo quattro triangoli attorno a un punto fuori centro.
func _disegna(tratto: Button, colore: Color, acceso: bool, seme: int) -> void:
	var caso := RandomNumberGenerator.new()
	caso.seed = 31 + seme
	var alto := Stile.SPESSORE_DELLA_STRISCIA
	var largo := tratto.size.x / PEZZI
	for k in PEZZI:
		var a := Vector2(k * largo, 0.0)
		var mezzo := a + Vector2(largo * caso.randf_range(0.3, 0.7), alto * caso.randf_range(0.3, 0.7))
		var angoli := [a, a + Vector2(largo, 0.0), a + Vector2(largo, alto), a + Vector2(0.0, alto)]
		for q in 4:
			tratto.draw_colored_polygon(PackedVector2Array([angoli[q], angoli[(q + 1) % 4], mezzo]),
				Stile.con_la_luce(colore, (0.8 if acceso else 0.5) + 0.32 * caso.randf()))
