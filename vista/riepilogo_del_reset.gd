class_name RiepilogoDelReset
extends RefCounted
## Il reset e cio che viene subito dopo: la fine della run (da R-COS-2014, fine_della_run.gd), la nube troppo piccola, i
## riquadri dei capitoli (R-COS-744), che mostra anche l'albero, e la finestra Scegli la stella con il compagno
## (R-COS-219, R-COS-933). Che cosa dice la pagina della fine lo decide la logica (PaginaDellaFine).
##
## Sono funzioni "static", come quelle di riepilogo e ricompense nella logica: non hanno uno stato loro. L'interfaccia
## tiene le funzioni con i loro nomi (fai_reset, apri_la_scelta), che chiamano queste.


## Il reset: la pagina della fine si scrive nella partita e l'interfaccia la annuncia; la disegna chi la ascolta.
static func fai_reset(ui: Interfaccia) -> void:
	var p := ui.partita
	# Il disegno della stella si prende prima: il reset lo azzera. La run del Sole si chiude senza esplosione (R-COS-2044).
	var stella := {} if p.e_la_run_del_sole else PaginaDellaFine.stato_della_stella(p)
	var posa := {}
	if ui.stella_solida_in_vista():
		posa["posizione"] = ui.camera_della_run.posizione
	var r := p.fai_reset()
	if r.is_empty():
		return
	ui.fine_della_run.emit(PaginaDellaFine.dopo_il_reset(p, r, stella), true, posa)
	ui.aggiorna()


## La nube troppo piccola si e spenta (R-COS-224): la stessa pagina della fine, senza esplosione (R-COS-2044), che dice
## che cosa e successo e che cosa e arrivato, e riporta a Scegli la stella. La classe resta quella di prima.
static func nube_spenta(ui: Interfaccia) -> void:
	ui.fine_della_run.emit(PaginaDellaFine.dalla_nube(ui.partita), true, {})
	ui.aggiorna()


# ---------- la scelta della stella (R-COS-219, R-COS-220; scelta di design del 2026-11-23) ----------

## La schermata "Scegli la stella" (R-COS-219, R-COS-220; scelta di design del 2026-11-23): e l'asse delle
## masse (R-COS-1907), in scelta_della_stella.gd. Resta qui il nome di prima, che chiamano il bottone Nuova stella, la
## fine della run e le prove. Chiusa senza scegliere (il gesto indietro), resta la classe di prima.
static func apri_la_scelta(ui: Interfaccia, fascia := "") -> void:
	SceltaDellaStella.apri(ui, fascia)
