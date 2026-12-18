class_name RisparmioASchermo
extends RefCounted
## Mette in pratica l'opzione di risparmio energetico che tocca il motore (logica/risparmio_energetico.gd, R-GEN-458):
## il tetto dei fotogrammi. Le altre due opzioni le leggono da sole le cose che cambiano: la nube (stella.gd), il giro
## delle voci (immagine_della_voce.gd), i passaggi (principale.gd) e lo sfondo dell'albero (sfondo_dell_albero.gd).
##
## Il modo a basso consumo di Godot (OS.low_processor_usage_mode, acceso in project.godot) non si tocca: ridisegna lo
## schermo solo quando qualcosa e cambiato, e a schermo fermo dorme. E una regola sempre attiva, non un'opzione
## (R-GEN-458).


## Da chiamare all'avvio, dopo RisparmioEnergetico.carica(), e a ogni cambio nella finestra dell'ingranaggio.
static func applica() -> void:
	var tetto := RisparmioEnergetico.tetto()
	if OS.has_feature("web"):
		# Nel web il tetto lo fa la pagina (R-GEN-402): il pezzo di JavaScript di html/head_include, in
		# export_presets.cfg, legge a ogni giro questo intervallo. Il tetto e la pausa di Godot restano spenti
		# (principale.gd, _spegni_l_attesa_nel_web).
		JavaScriptBridge.eval("window.hte_intervallo_ms = 1000 / %d;" % tetto)
	else:
		Engine.max_fps = tetto
