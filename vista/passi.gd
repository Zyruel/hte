class_name Passi
extends RefCounted
## Il lavoro di una schermata diviso in passi, da farne uno a fotogramma (R-GEN-556): li fa principale.gd. Qui la strada
## di chi li vuole tutti adesso.


static func falli(passi: Array[Callable]) -> void:
	for passo in passi:
		passo.call()
