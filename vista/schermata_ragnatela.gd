class_name SchermataRagnatela
extends Schermata
## La Ragnatela, la schermata della mappa del capitolo 7 nella barra, accanto alla Run (scelta di design della sessione
## 9b-12, "Un posto del gioco"). In cima il totale del censimento galattico, che e la massa che scorre (R-COS-485,
## R-COS-481); poi la mappa disegnata dai dati (mappa_della_ragnatela.gd); sotto, il filamento toccato con i suoi numeri
## e lo stato della mappa. Il filamento si tocca sulla mappa quando si vuole e vale dal prossimo reset ("Scelta con
## calma", R-COS-478); un nodo toccato apre la sua scheda in una finestra, come le altre schede ("Come le altre
## schede"). Legge la logica (ragnatela.gd, capitolo_7.gd) e non rifa i conti (R-GEN-327).

var finestre: Finestre
var _censimento := Label.new()
var _mappa: MappaDellaRagnatela
var _filamento := Label.new()
var _stato := Label.new()
## Cio che e disegnato: la mappa si ridisegna solo quando la ragnatela cambia.
var _disegnata := ""


func _init(la_partita: Partita, le_finestre: Finestre) -> void:
	super(la_partita)
	finestre = le_finestre


func costruisci() -> void:
	titolo.text = "Ragnatela"
	for l in [_censimento, _filamento, _stato]:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_censimento.theme_type_variation = "TestoPiccolo"
	corpo.add_child(_censimento)
	_mappa = MappaDellaRagnatela.new(partita.ragnatela)
	_mappa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mappa.filamento_toccato.connect(func(i: int):
		# Dalla decade 11 la mappa e ferma e non c'e piu la scelta del filamento (R-COS-658).
		if partita.finale.mappa_ferma():
			return
		partita.ragnatela.tocca(i)
		aggiorna())
	_mappa.nodo_toccato.connect(_apri_il_nodo)
	corpo.add_child(_mappa)
	corpo.add_child(_filamento)
	_stato.theme_type_variation = "TestoPiccolo"
	corpo.add_child(_stato)


func aggiorna() -> void:
	var r := partita.ragnatela
	# La mappa legge la ragnatela della partita di adesso: dopo un codice importato e un'altra.
	_mappa.ragnatela = r
	_censimento.text = "Censimento galattico: %s masse solari. Al reset scorre sulla mappa quanto ne aggiunge la stella della run; nell'ultimo reset %s." % [
		_masse(Capitolo7.totale_del_censimento(partita)), _masse(r.ultimo_flusso)]
	_filamento.text = testo_del_filamento(r)
	_stato.text = testo_dello_stato(r)
	if partita.finale.mappa_ferma():
		_censimento.text = "La mappa è ferma dalla decade 11: le galassie fuori dal nostro gruppo sono uscite dall'orizzonte, e a ogni reset non scorre più niente. Restano il nostro gruppo e le voci nell'album."
		_filamento.text = "Non c'è più un filamento da toccare."
	var impronta := JSON.stringify(r.a_dizionario())
	if impronta != _disegnata:
		_disegnata = impronta
		_mappa.queue_redraw()


static func _masse(x: float) -> String:
	return NumeroGrande.da(x).testo()


static func _nome_del_filamento(i: int) -> String:
	var f: Array = Ragnatela.FILAMENTI[i]
	return "%s · %s" % [String(Ragnatela.NOMI_DEI_NODI[f[0]]).trim_prefix("Nodo "), String(Ragnatela.NOMI_DEI_NODI[f[1]]).trim_prefix("Nodo ")]


## La riga del filamento toccato (R-COS-478, R-COS-485): quale, che quota porta, quanto ha portato nell'ultimo reset e a
## chi; senza tocco, i cinque filamenti hanno parti uguali.
static func testo_del_filamento(r: Ragnatela) -> String:
	if r.filamento_scelto < 0:
		return "Tocca un filamento: dal prossimo reset porta metà del flusso, e gli altri quattro si dividono il resto. Finché non ne tocchi uno, le parti sono uguali."
	var i := r.filamento_scelto
	var testo := "Filamento toccato: %s. Dal prossimo reset porta il %d%% del flusso." % [_nome_del_filamento(i),
		roundi(Ragnatela.QUOTA_SCELTA * 100.0)]
	if i < r.ultimi_flussi_dei_filamenti.size():
		var f: Dictionary = r.ultimi_flussi_dei_filamenti[i]
		var a: String = Ragnatela.FILAMENTI[i][0]
		var b: String = Ragnatela.FILAMENTI[i][1]
		testo += " Nell'ultimo reset ha portato %s masse solari: %s al %s, %s al %s." % [_masse(float(f["flusso"])),
			_masse(float(f.get(a, 0.0))), String(Ragnatela.NOMI_DEI_NODI[a]).to_lower(), _masse(float(f.get(b, 0.0))),
			String(Ragnatela.NOMI_DEI_NODI[b]).to_lower()]
	# Di che cosa e fatto il flusso (R-COS-436, R-COS-485): i dati di F-COS-183, a parole.
	testo += " È soprattutto materia oscura; il gas ha circa dieci volte la massa delle stelle, che sono la parte piccola e visibile."
	return testo


## Lo stato della mappa: nodi e filamenti accesi, la materia scorsa, i vuoti, Laniakea.
static func testo_dello_stato(r: Ragnatela) -> String:
	var testo := "Nodi accesi: %d su 4. Filamenti accesi: %d su 5. Materia scorsa: %s masse solari." % [
		r.nodi_accesi.size(), r.filamenti_accesi.size(), _masse(r.materia_scorsa)]
	var pareti := 0
	for v in Ragnatela.VUOTI.size():
		pareti += int(r.pareti_accese(v))
	if pareti > 0:
		testo += " Pareti accese: %d vuoto%s su 2." % [pareti, "" if pareti == 1 else " e l'altro"]
	if r.laniakea:
		testo += " Tutti i filamenti sono accesi: è il nostro bacino. Da qui parte il finale, nella barra sotto Futuro."
	else:
		testo += " Un nodo si accende a %s masse solari arrivate; un filamento con i suoi due nodi accesi." % _masse(Ragnatela.SOGLIA_DI_GRUPPO)
	return testo


## La scheda di un nodo, in una finestra (R-COS-438, R-COS-483, R-COS-1027).
func _apri_il_nodo(nodo: String) -> void:
	var righe: Array = [Stile.testo(String(Ragnatela.NOMI_DEI_NODI[nodo]), "Titolo")]
	for t in testi_del_nodo(partita.ragnatela, nodo):
		righe.append(Stile.testo(t[0], t[1]))
	finestre.apri(righe, true)


## I testi della scheda di un nodo: [testo, variante]. Le prove li leggono.
static func testi_del_nodo(r: Ragnatela, nodo: String) -> Array:
	var massa: float = r.massa_dei_nodi[nodo]
	var acceso: bool = nodo in r.nodi_accesi
	var ammasso := r.e_un_ammasso(nodo)
	var stato := "ammasso" if ammasso else ("gruppo" if acceso else "spento")
	var righe := [["%s: %s masse solari arrivate." % [stato.capitalize(), _masse(massa)], ""]]
	if not acceso:
		righe.append(["Si accende a %s: ne mancano %s." % [_masse(Ragnatela.SOGLIA_DI_GRUPPO),
			_masse(maxf(0.0, Ragnatela.SOGLIA_DI_GRUPPO - massa))], "TestoPiccolo"])
	elif nodo != "casa" and not ammasso:
		righe.append(["Diventa un ammasso a %s: ne mancano %s." % [_masse(Ragnatela.SOGLIA_DI_AMMASSO),
			_masse(maxf(0.0, Ragnatela.SOGLIA_DI_AMMASSO - massa))], "TestoPiccolo"])
	var dischi: int = r.dischi_dei_nodi[nodo]
	if nodo == "casa":
		righe.append(["Galassie a disco arrivate qui: %d; al banco ne restano %d per la galassia ellittica." % [dischi,
			r.dischi_di_casa_disponibili()], "TestoPiccolo"])
		righe.append(["Il nodo di casa resta un gruppo, il nostro: non diventa un ammasso, e non attira massa da fuori la mappa.", "TestoPiccolo"])
	else:
		righe.append(["Galassie a disco arrivate qui: %d. Restano nel nodo: al banco vanno solo quelle di casa." % dischi, "TestoPiccolo"])
		var da_fuori := float(r.ultima_massa_da_fuori.get(nodo, 0.0))
		if da_fuori > 0.0:
			righe.append(["Nell'ultimo reset ha attirato %s masse solari da fuori la mappa, come un alone che cresce." % _masse(da_fuori), "TestoPiccolo"])
	if ammasso:
		righe.append(["Il suo gas si è scaldato e brilla in raggi X, e tiene gli elementi pesanti usciti dalle galassie. Una galassia a disco che arriva qui perde il suo gas.", "TestoPiccolo"])
	return righe
