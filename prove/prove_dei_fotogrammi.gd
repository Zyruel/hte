extends "res://prove/base_delle_prove.gd"
## Il gioco tiene i 60 fotogrammi al secondo (R-GEN-559). Qui gira la partita con piu cose a
## schermo, il capitolo 5 con tutti i nodi, e una prova fallisce se il lavoro di un fotogramma torna a crescere: il giro
## dei testi fatto tutto insieme, una vista nascosta che si rilegge, l'albero disegnato tutto invece del tratto che si
## vede, un conto pesante rifatto quando niente e cambiato.
## I millisecondi dipendono dal computer: i limiti si contano in "metri", un lavoro fisso misurato nello stesso momento
## (_un_metro). Di ogni misura vale la piu veloce di tante, perche il resto del computer puo solo rallentare.

const CARTELLA := "user://prove_dei_fotogrammi/"
const PARTITA_PIENA := ["--senza-prologo", "--senza-finestre", "--run-giocate=8", "--totale=1000000000", "--capitolo-5",
	"--classe=intermedia", "--tutto-l-albero", "--compagno=Pulsar", "--accesa", "--avanti=1", "--disco=300:300:0.1"]
const MISURE := 12
## Quanto puo costare, in metri, cio che cade in un fotogramma solo: circa il doppio di quanto costa oggi. Un giro fatto
## tutto insieme li supera.
const PASSO_AL_MASSIMO := 1.5
const FOTOGRAMMA_AL_MASSIMO := 1.6
const SCORRIMENTO_AL_MASSIMO := 1.2
## E tutto il giro, che si paga quattro volte al secondo.
const GIRO_AL_MASSIMO := 8.0
## Quanti fotogrammi ci sono in un giro, a 60 al secondo.
const FOTOGRAMMI_DI_UN_GIRO := 15

var _di_prima: Array = []


func prova_il_lavoro_di_un_fotogramma_resta_piccolo() -> void:
	var scena := await _apri_la_scena()
	for dove in [["Run", 0], ["Run", 1], ["Albero", 0], ["Tavola", 0]]:
		await _vai(scena, dove)
		var nome := "%s, vista %d" % dove
		var costi := _costi_dei_passi(scena)
		controlla(costi.max() <= PASSO_AL_MASSIMO, "%s: il passo piu lungo del giro costa %.2f metri, al massimo %.2f: %s"
			% [nome, costi.max(), PASSO_AL_MASSIMO, costi])
		var giro: float = costi.reduce(func(a, b): return a + b, 0.0)
		controlla(giro <= GIRO_AL_MASSIMO, "%s: il giro costa %.2f metri, al massimo %.2f" % [nome, giro, GIRO_AL_MASSIMO])
		_controlla_i_passi_di_un_fotogramma(scena, nome, costi.size())
	await _controlla_l_elenco(scena)
	_controlla_il_fotogramma_senza_passi(scena)
	await _controlla_l_albero(scena)
	_chiudi_la_scena(scena)


## A 60 fotogrammi al secondo un giro si finisce prima che cominci il dopo, e un fotogramma ne fa la sua parte e basta.
func _controlla_i_passi_di_un_fotogramma(scena: Node, nome: String, quanti: int) -> void:
	_lascia_il_giro(scena, scena.OGNI_QUANTO_AGGIORNARE)
	var piu_passi := 0
	var fotogrammi := 0
	var restano := quanti
	while fotogrammi == 0 or not scena._passi.is_empty():
		scena._aggiorna_un_poco(1.0 / 60.0)
		piu_passi = maxi(piu_passi, restano - scena._passi.size())
		restano = scena._passi.size()
		fotogrammi += 1
	controlla(piu_passi <= ceili(float(quanti) / FOTOGRAMMI_DI_UN_GIRO) and fotogrammi <= FOTOGRAMMI_DI_UN_GIRO,
		"%s: %d passi in %d fotogrammi, al massimo %d insieme" % [nome, quanti, fotogrammi, piu_passi])


## La Run con l'elenco degli elementi aperto, il foglio con piu righe.
func _controlla_l_elenco(scena: Node) -> void:
	await _vai(scena, ["Run", 1])
	scena.interfaccia.apri_l_elenco()
	await _aspetta(5)
	var costi := _costi_dei_passi(scena)
	controlla(costi.max() <= PASSO_AL_MASSIMO, "con l'elenco aperto il passo piu lungo costa %.2f metri, al massimo %.2f: %s"
		% [costi.max(), PASSO_AL_MASSIMO, costi])
	scena.finestre.chiudi()


## Le stelle con piu generatori e piu elementi: tutta la catena accesa, con ogni elemento gia arrivato. L'elenco aperto,
## e le righe degli strati dopo un'assenza, dove ogni elemento senza una riga sua cerca chi lo fa.
func prova_le_massicce_restano_leggere() -> void:
	for classe in [Classi.MASSICCIA, Classi.MOLTO_MASSICCIA]:
		var opzioni := PARTITA_PIENA.duplicate()
		opzioni[opzioni.find("--classe=intermedia")] = "--classe=" + classe
		var scena := await _apri_la_scena(opzioni)
		var p: Partita = scena.partita
		controlla(not p.avviso, "%s: all'inizio l'avviso di fine vita non c'e" % classe)
		var arrivati := {}
		for k in p.generatori():
			# L'ultimo fa il ferro dell'avviso: con 30 livelli come gli altri la stella si fermerebbe a meta delle misure.
			p.livelli[k] = 1 if k == p.ultimo_della_catena() else 30
			for coppia in p.produzione_degli_elementi(k):
				arrivati[coppia[0]] = NumeroGrande.da(1000.0)
		for e in arrivati:
			p._aggiungi(e, arrivati[e])
		controlla(p.classe == classe and p.generatori().size() == 7 and p.elementi_della_run().size() > 10,
			"%s: %d generatori e %d elementi" % [classe, p.generatori().size(), p.elementi_della_run().size()])
		await _controlla_l_elenco(scena)
		var strati: VistaStrati = scena.interfaccia._la_run.strati
		strati.arrivati = arrivati
		var costi := _costi_dei_passi(scena)
		controlla(costi.max() <= PASSO_AL_MASSIMO, "%s, mentre eri via: il passo piu lungo costa %.2f metri, al massimo %.2f: %s"
			% [classe, costi.max(), PASSO_AL_MASSIMO, costi])
		controlla(p.fase == Partita.Fase.ACCESA and not p.avviso and strati._ordine.size() > 5,
			"%s: alla fine la stella brucia ancora, con %d righe" % [classe, strati._ordine.size()])
		_chiudi_la_scena(scena)


## Cio che si paga a ogni fotogramma anche senza passi: la partita che avanza e la stella.
func _controlla_il_fotogramma_senza_passi(scena: Node) -> void:
	scena.mostra("Run")
	var costo := _in_metri(func():
		_lascia_il_giro(scena, -1.0)
		scena._dal_salvataggio = -1.0
		scena._ultimo_istante = Time.get_unix_time_from_system()
		scena._process(1.0 / 60.0))
	controlla(costo <= FOTOGRAMMA_AL_MASSIMO, "un fotogramma senza passi costa %.2f metri, al massimo %.2f"
		% [costo, FOTOGRAMMA_AL_MASSIMO])


## L'albero disegna solo il tratto a schermo, un nodo che cambia rifa solo la sua fascia, e scorrerlo con una scheda
## aperta costa poco.
func _controlla_l_albero(scena: Node) -> void:
	await _vai(scena, ["Albero", 0])
	var schermata: SchermataAlbero = scena.schermate["Albero"]
	var mappa: AlberoDisegnato = schermata.albero
	for parte in 5:
		mappa.scorri_a(mappa.scorrimento_massimo() * parte / 4.0)
		var nodi: FasceDellaDiscesa = mappa._nodi
		controlla(nodi.quante() > 20 and nodi.a_schermo() * 3 <= nodi.quante(),
			"scorso a %d: si disegnano %d fasce di nodi su %d" % [mappa.scorrimento, nodi.a_schermo(), nodi.quante()])
	mappa.scorri_a(mappa.scorrimento_massimo() / 2.0)
	await _aspetta(3)
	var rifatte := [0]
	for fascia in mappa._nodi._fasce:
		fascia.draw.connect(func(): rifatte[0] += 1)
	var al_centro: Array = mappa.visibili.filter(func(id): return mappa._nodi._fasce[mappa._nodi._fascia_di[id]].visible)
	mappa._ridisegna([al_centro[0]])
	await _aspetta(3)
	controlla(rifatte[0] == 1, "un nodo cambiato rifa una fascia sola: %d" % rifatte[0])
	schermata.apri_la_scheda(al_centro[al_centro.size() / 2])
	await _aspetta(30)
	var costo := _in_metri(func(): mappa.scorri_a(mappa.scorrimento + 5.0))
	controlla(costo <= SCORRIMENTO_AL_MASSIMO, "scorrere l'albero con la scheda aperta costa %.2f metri, al massimo %.2f"
		% [costo, SCORRIMENTO_AL_MASSIMO])


## Tra un fotogramma e l'altro la schermata non mostra mai un pezzo nuovo e uno vecchio che non stanno insieme: uno strato
## che si apre porta subito la sua riga, piena, e la camera conta gli stessi strati.
func prova_uno_strato_nuovo_arriva_tutto_insieme() -> void:
	var scena := await _apri_la_scena(["--senza-prologo", "--senza-finestre", "--tutto-l-albero", "--accesa"])
	await _vai(scena, ["Run", 1])
	var p: Partita = scena.partita
	for k in p.generatori():
		p.livelli[k] = 0
	var run: RunADueViste = scena.interfaccia._la_run
	_un_fotogramma(scena, 20)
	var prima := run.strati._ordine.size()
	var quando := 0
	for k in p.generatori():
		if p.livelli[k] > 0:
			continue
		p._aggiungi(Partita.dati_del_generatore(k)["paga"], NumeroGrande.da(1.0e12))
		run.strati._compra(k)
		for i in 20:
			_un_fotogramma(scena)
			var ordine: Array = run.strati._ordine
			var vuote := ordine.filter(func(g): return run.strati.righe[g]["titolo"].text == "")
			if ordine.size() != run._quanti_strati + 1 or not vuote.is_empty() \
					or ordine.size() != StratiDellaRun.strati_visibili(p).size() + 1:
				quando += 1
	controlla(run.strati._ordine.size() > prima, "si e aperto almeno uno strato: da %d a %d righe"
		% [prima, run.strati._ordine.size()])
	controlla(quando == 0, "%d fotogrammi con righe vuote, o in numero diverso dagli strati" % quando)
	_chiudi_la_scena(scena)


## Chi compra a ogni fotogramma non ferma il giro: anche l'ultimo passo, quello della barra in basso, si fa.
func prova_comprare_in_fretta_non_ferma_il_giro() -> void:
	var scena := await _apri_la_scena(["--senza-prologo", "--senza-finestre", "--accesa", "--avanti=1"])
	await _vai(scena, ["Run", 1])
	_un_fotogramma(scena, 20)
	var fatti := 0
	for i in 60:
		var erano: int = scena._passi.size()
		scena.interfaccia.giro_chiesto.emit()
		_un_fotogramma(scena)
		if erano > 0 and scena._passi.is_empty():
			fatti += 1
	controlla(fatti >= 2, "in un secondo di acquisti continui i giri finiti sono %d" % fatti)
	_chiudi_la_scena(scena)


## Una scheda chiusa a meta di un giro lascia dei passi che non fanno piu niente; e con una scheda aperta il Reset
## automatico parte lo stesso (R-COS-2314), e la scheda della run finita si chiude.
func prova_una_scheda_aperta_non_ferma_il_gioco() -> void:
	var scena := await _apri_la_scena()
	await _vai(scena, ["Run", 0])
	var p: Partita = scena.partita
	scena.interfaccia.apri_l_elenco()
	await _aspetta(3)
	_lascia_il_giro(scena, 0.0)
	scena._passi = scena._passi_del_giro()
	scena._passi_del_giro_intero = scena._passi.size()
	scena.finestre.chiudi()
	scena.finestre.apri([Stile.testo("Un'altra", "Titolo")], true)
	await _aspetta(3)
	var arrivato := [false]
	scena._passi.append(func(): arrivato[0] = true)
	for i in 100:
		scena._aggiorna_un_poco(1.0 / 60.0)
	controlla(arrivato[0], "i passi della scheda chiusa si saltano, e il giro finisce")
	scena.finestre.chiudi()
	scena.interfaccia.apri_l_elenco()
	p.albero.livelli["reset_auto"] = 1
	Automatismi.interruttore(p, "reset_auto", true)
	p.avanza_con_acquisti(1.0e6, true)
	controlla(p.reset_automatico_pronto(), "la stella e arrivata alla fine")
	var run := p.numero_run
	_un_fotogramma(scena)
	controlla(p.numero_run == run + 1, "con l'elenco aperto il Reset automatico parte")
	scena._aggiorna_un_poco(scena.OGNI_QUANTO_AGGIORNARE)
	scena._aggiorna_un_poco(scena.OGNI_QUANTO_AGGIORNARE)
	controlla(not scena.finestre.aperta(), "e l'elenco della run finita si chiude")
	_chiudi_la_scena(scena)


func _un_fotogramma(scena: Node, quanti := 1) -> void:
	for i in quanti:
		scena._dal_salvataggio = -1.0
		scena._ultimo_istante = Time.get_unix_time_from_system()
		scena._process(1.0 / 60.0)


func _lascia_il_giro(scena: Node, dall_ultimo: float) -> void:
	scena._viste_del_giro = [scena.interfaccia.serve_la_vista(0), scena.interfaccia.serve_la_vista(1)] \
		if scena.attiva == "Run" else []
	scena._passi.clear()
	scena._dall_aggiornamento = dall_ultimo


func _vai(scena: Node, dove: Array) -> void:
	scena.mostra(dove[0])
	if dove[0] == "Run":
		scena.camera_della_run.salta(dove[1])
	await _aspetta(30)


## Quanti metri costa ogni passo del giro della schermata davanti, un quarto di secondo di gioco dopo l'altro.
func _costi_dei_passi(scena: Node) -> Array:
	var migliori := []
	var metro := INF
	for i in MISURE:
		scena.partita.avanza(0.25)
		metro = minf(metro, _millisecondi(_un_metro))
		var passi: Array = scena._passi_del_giro()
		for n in passi.size():
			var suo := _millisecondi(passi[n])
			if i == 0:
				migliori.append(suo)
			else:
				migliori[n] = minf(migliori[n], suo)
	return migliori.map(func(ms): return snappedf(ms / metro, 0.01))


func _in_metri(fai: Callable) -> float:
	var migliore := INF
	var metro := INF
	for i in MISURE:
		metro = minf(metro, _millisecondi(_un_metro))
		migliore = minf(migliore, _millisecondi(fai))
	return migliore / metro


func _millisecondi(fai: Callable) -> float:
	var t := Time.get_ticks_usec()
	fai.call()
	return (Time.get_ticks_usec() - t) / 1000.0


## Il metro: un lavoro sempre uguale, fatto delle cose che fa il gioco (dizionari, numeri, testi).
func _un_metro() -> void:
	var d := {}
	var somma := 0.0
	for i in 4000:
		d[i % 97] = float(i) * 1.5
		somma += d[i % 97]
		if i % 8 == 0:
			d["testo"] = str(somma)


func _apri_la_scena(opzioni := PARTITA_PIENA) -> Node:
	_di_prima = [Salvataggio.percorso_della_partita, Salvataggio.percorso_di_prima, Salvataggio.percorso_della_versione,
		Engine.max_fps, OpzioniDiProva.della_riga]
	DirAccess.make_dir_recursive_absolute(CARTELLA)
	Salvataggio.percorso_della_partita = CARTELLA + "partita.json"
	Salvataggio.percorso_di_prima = CARTELLA + "partita_di_prima.json"
	Salvataggio.percorso_della_versione = CARTELLA + "versione_vista.txt"
	Salvataggio.scrivi_versione_vista(ProjectSettings.get_setting("application/config/version", ""))
	OpzioniDiProva.della_riga = PackedStringArray(opzioni)
	var scena: Node = load("res://scene/principale.tscn").instantiate()
	prove.root.add_child(scena)
	await _aspetta(5)
	scena.set_process(false)
	return scena


func _chiudi_la_scena(scena: Node) -> void:
	scena.free()
	# La scena aggancia lascia_scorrere all'albero dei nodi e non lo stacca: senza, resterebbe per le prove dopo.
	if prove.node_added.is_connected(Stile.lascia_scorrere):
		prove.node_added.disconnect(Stile.lascia_scorrere)
	for file in DirAccess.get_files_at(CARTELLA):
		DirAccess.remove_absolute(CARTELLA + file)
	DirAccess.remove_absolute(CARTELLA)
	Salvataggio.percorso_della_partita = _di_prima[0]
	Salvataggio.percorso_di_prima = _di_prima[1]
	Salvataggio.percorso_della_versione = _di_prima[2]
	Engine.max_fps = _di_prima[3]
	OpzioniDiProva.della_riga = _di_prima[4]
