extends "res://prove/base_delle_prove.gd"
## Le prove che confrontano il gioco con il simulatore: la prima run, l'albero, le righe della tavola, gli
## achievement, l'offline con gli automatismi, i venti e le caselle. Divise da prove.gd il 2026-11-23
## (A-GEN-090): il testo delle prove e quello di prima.
##
## Le prove confrontano il gioco con il simulatore (R-GEN-318): i numeri attesi li scrive il simulatore nel file dei
## casi, con tools/cosmo_casi_di_prova.py (A-GEN-088), e qui si leggono con caso("contro_il_simulatore/..."). Le
## chiamate del simulatore che li danno sono in tools/cosmo/casi_di_prova/contro_il_simulatore.py.


# ---------- il giocatore simulato, con la produzione contata una volta a passo ----------

## La produzione al secondo di ogni generatore nel passo di adesso, per _entrata.
var _al_secondo := []


## Il prossimo evento e quello di base_delle_prove.gd ("super" chiama la funzione di la). Qui cambia solo chi conta
## la produzione: la base la richiede per ogni fusione a tutti i generatori, e con i 16.000 passi della run con i
## Grumi erano la meta del tempo di questo file. Tra una fusione e l'altra la partita non cambia: si conta una volta.
func _prossimo_evento(p: Partita) -> float:
	_al_secondo.clear()
	for j in R.GENERATORI.size():
		_al_secondo.append(p.produzione_al_secondo(j).a_float())
	return super(p)


## Come _entrata di base_delle_prove.gd, con le stesse somme nello stesso ordine, sui numeri contati qui sopra. La
## chiama solo _prossimo_evento, che li ha appena riempiti.
func _entrata(p: Partita, k: int) -> float:
	if k < 2:
		return _al_secondo[0] * p.idrogeno_libero() * 0.5
	var elemento: String = R.GENERATORI[k]["paga"]
	if not AlberoDegliElementi.elemento_aperto(p.albero, elemento):
		return 0.0
	var somma := 0.0
	for j in R.GENERATORI.size():
		var g: Dictionary = R.GENERATORI[j]
		if g["produce"] == elemento:
			somma += _al_secondo[j]
		somma += _al_secondo[j] * g["in_piu"].get(elemento, 0.0)
	return somma


# ---------- la prima run, contro il simulatore ----------

## Il giocatore simulato del simulatore: divide l'idrogeno a meta tra accrescimento e fusione
## dell'idrogeno, compra tutto appena puo, e salta da un acquisto al successivo.
func prova_della_prima_run() -> void:
	var p := _partita_di_oggi()
	p.avanza(p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP))
	p.tieni_premuto(p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP))
	var accensioni := []
	for k in R.GENERATORI.size():
		accensioni.append(-1.0)
	for passo in 100000:
		_compra_come_il_simulatore(p)
		for k in R.GENERATORI.size():
			if accensioni[k] < 0.0 and p.livelli[k] > 0:
				accensioni[k] = p.secondi_di_run
		if p.avviso:
			break
		p.avanza(_prossimo_evento(p))
	var dal_simulatore: Dictionary = caso("contro_il_simulatore/prima_run")
	controlla(vicini(p.secondi_di_run, dal_simulatore["secondo_dell_avviso"], 1e-6),
		"avviso al secondo %.4f, il simulatore dice %.4f" % [p.secondi_di_run, dal_simulatore["secondo_dell_avviso"]])
	var attese: Array = dal_simulatore["accensioni"]
	for k in attese.size():
		controlla(absf(accensioni[k] - attese[k]) < 0.01,
			"%s acceso al secondo %.3f invece di %.3f" % [R.GENERATORI[k]["nome"], accensioni[k], attese[k]])
	controlla(p.metallicita_del_reset().a_float() == dal_simulatore["metallicita"],
		"la prima supernova da %d di metallicita" % dal_simulatore["metallicita"])
	var riepilogo := p.fai_reset()
	var del_simulatore: Dictionary = dal_simulatore["totali"]
	for elemento in del_simulatore:
		var nel_gioco: float = p.elementi_totali.get(elemento, NumeroGrande.zero()).a_float()
		controlla(vicini(nel_gioco, del_simulatore[elemento], 1e-4),
			"%s dopo la prima run: %f, il simulatore dice %f" % [elemento, nel_gioco, del_simulatore[elemento]])
	# Le soglie della tavola sono 2,5 volte quanto da la prima run (R-COS-536): lo stesso conto fatto qui.
	for elemento in del_simulatore:
		var nel_gioco: float = p.elementi_totali[elemento].a_float()
		controlla(vicini(Tavola.soglia(elemento), 2.5 * nel_gioco, 1e-4),
			"soglia di %s: %f, 2,5 volte la prima run da %f" % [elemento, Tavola.soglia(elemento), 2.5 * nel_gioco])
	controlla(riepilogo["totale_dopo"].a_float() == dal_simulatore["metallicita"] and p.numero_run == 2,
		"dopo il reset: il totale della prima supernova, run 2")
	controlla(p.fase == Partita.Fase.INNESCO and p.livelli[0] == 0, "la run nuova riparte dall'innesco")
	controlla(p.fattore_di_resa() > 1.0, "con metallicita totale 10 la stella e un po' piu massiccia")


## La prima run di chi tocca ogni Grumo di gas in caduta appena compare, contro il simulatore (prompt 66): lo stile
## "sempre" del simulatore, con i nodi a zero (il caso "prima_run_con_i_grumi"). Il simulatore usa l'attesa media, 45 secondi (la prima comparsa a un
## terzo, 15), e mette l'idrogeno dei Grumi come media al secondo; qui l'attesa e quella media, ma i Grumi arrivano
## interi, uno per uno, come nel gioco. All'innesco il conto e lo stesso (un Grumo a 15 secondi, accensione a 45);
## l'avviso puo differire di poco: la verifica (cosmo_verifica.py, controllo 25) misura lo scarto tra la media e gli
## scatti, lo 0,17% in questa run.
func prova_della_prima_run_con_i_grumi() -> void:
	const GRUMO := "Grumo di gas in caduta"
	const ATTESA_MEDIA := 45.0
	var p := _partita_di_oggi()
	p.eventi.stato[GRUMO]["attesa"] = ATTESA_MEDIA / 3.0
	var grumi_nell_innesco := 0
	var grumi := 0
	for passo in 200000:
		if p.fase == Partita.Fase.ACCESA:
			_compra_come_il_simulatore(p)
			if p.avviso:
				break
		if p.eventi.visibile(GRUMO):
			if p.fase == Partita.Fase.INNESCO:
				grumi_nell_innesco += 1
			p.tocca_evento(GRUMO)
			grumi += 1
			# l'attesa dopo e quella media, non a caso
			p.eventi.stato[GRUMO]["attesa"] = ATTESA_MEDIA
			continue
		# il passo arriva fino alla prossima comparsa del Grumo, all'accensione o al prossimo acquisto
		# (un Grumo gia pronto aspetta la fine di un altro evento, R-COS-2321: il passo resta intero)
		var attesa: float = p.eventi.stato[GRUMO]["attesa"]
		var dt := minf(0.05, attesa) if attesa > 0.0 else 0.05
		if p.fase == Partita.Fase.INNESCO:
			dt = minf(dt, (p.soglia_di_innesco() - p.idrogeno_dei_tap) / R.TAP_AL_SECONDO)
		else:
			dt = minf(dt, _prossimo_evento(p))
		dt = maxf(dt, 1e-9)
		if p.fase == Partita.Fase.INNESCO:
			p.avanza(dt)
			p.tieni_premuto(dt)
		else:
			p.avanza(dt)
		p.avanza_eventi(dt)
	var dal_simulatore: Dictionary = caso("contro_il_simulatore/prima_run_con_i_grumi")
	var senza_grumi: float = caso("contro_il_simulatore/prima_run/secondo_dell_avviso")
	controlla(grumi_nell_innesco == 1 and vicini(p.secondi_all_accensione, dal_simulatore["secondo_dell_accensione"], 1e-9),
		"un Grumo all'innesco e la stella accesa al secondo %.4f, come il simulatore (%.4f)" % [
		p.secondi_all_accensione, dal_simulatore["secondo_dell_accensione"]])
	controlla(absf(p.secondi_di_run / dal_simulatore["secondo_dell_avviso"] - 1.0) < 0.005,
		"con tutti i Grumi l'avviso al secondo %.2f, il simulatore con la media dice %.2f (entro lo 0,5%%)" % [
		p.secondi_di_run, dal_simulatore["secondo_dell_avviso"]])
	controlla(p.secondi_di_run < senza_grumi, "i Grumi accorciano la prima run (senza: secondo %.2f)" % senza_grumi)
	controlla(p.album.copie_di(GRUMO) == grumi, "ogni Grumo preso da una copia della sua voce: %d" % grumi)


# ---------- l'albero (R-COS-364), contro il simulatore ----------

func prove_dell_albero() -> void:
	# L'avviso della prima run con CNO, innesco e arricchimento: [cno, innesco, arricchimento, secondo dell'avviso].
	var dal_simulatore: Dictionary = caso("contro_il_simulatore/albero")
	for avviso in dal_simulatore["avvisi"]:
		var p := _partita_con({"cno": int(avviso[0]), "innesco": int(avviso[1]), "arricchimento": int(avviso[2])})
		var secondi := _gioca_fino_all_avviso(p)
		controlla(vicini(secondi, avviso[3], 1e-6), "CNO %d, innesco %d, arricchimento %d: avviso al secondo %.4f, il simulatore dice %.4f" % [
			avviso[0], avviso[1], avviso[2], secondi, avviso[3]])
	# Venti stellari 2 e Rotazione all'avviso della prima run, a totale 0 e a totale 10: [totale, venti, azoto, fattore di resa].
	var attesi := []
	for v in dal_simulatore["venti_e_rotazione"]:
		attesi.append([v["totale"], v["venti"], v["azoto"], v["fattore_di_resa"]])
	for atteso in attesi:
		# La Rotazione con il nodo Azoto, suo genitore nell'albero degli elementi (R-COS-1453): l'azoto si apre con lui.
		var p := _partita_con({"venti": 2, "rotazione": 1, "cno": 1})
		p.metallicita_totale = NumeroGrande.da(atteso[0])
		_gioca_fino_all_avviso(p)
		controlla(vicini(p.venti_della_run(), atteso[1], 1e-6), "venti a totale %d: %.5f, il simulatore dice %.5f" % [
			atteso[0], p.venti_della_run(), atteso[1]])
		controlla(p.metallicita_del_reset().a_float() == p.metallicita_della_formula().a_float() + floorf(atteso[1]),
			"la metallicita della barra e la formula piu gli interi dei venti")
		# Dopo tanto tempo i venti arrivano al tetto, che e una parte della formula.
		var di_run := p.secondi_di_run
		p.secondi_di_run = 1.0e9
		var tetto := Albero.VENTI_TETTO * p.metallicita_della_formula().a_float()
		controlla(p.venti_della_run() == tetto, "i venti si fermano al tetto: %f su %f" % [p.venti_della_run(), tetto])
		controlla(p.metallicita_del_reset().a_float() == p.metallicita_della_formula().a_float() + floorf(tetto + R.MARGINE),
			"e la barra conta lo stesso tetto")
		p.secondi_di_run = di_run
		var r := p.fai_reset()
		controlla(r["metallicita_dei_venti"] == floorf(atteso[1]), "dei venti contano gli interi")
		controlla(vicini(p.resto_venti, atteso[1] - floorf(atteso[1]), 1e-6), "i decimali dei venti passano alla run dopo")
		controlla(vicini(p.elementi_totali["azoto"].a_float(), atteso[2] * atteso[3], 1e-6),
			"azoto della Rotazione a totale %d: %.4f, il simulatore dice %.4f per il fattore di resa" % [
			atteso[0], p.elementi_totali["azoto"].a_float(), atteso[2]])
	# L'acquisto automatico compra come il giocatore simulato: la prima run finisce allo stesso secondo.
	var da_solo := _partita_con({"rotazione": 7})
	controlla(vicini(_gioca_fino_all_avviso(da_solo, true), dal_simulatore["secondo_dell_avviso"], 1e-6),
		"con l'acquisto automatico la prima run arriva all'avviso al secondo %.4f, come il simulatore" % dal_simulatore["secondo_dell_avviso"])
	controlla(_partita_con({}).compra_da_solo() == 0, "senza il nodo Rotazione non si compra da solo")
	# Comprare i nodi: solo al reset, con la metallicita spendibile.
	var p := _partita_di_oggi()
	_gioca_fino_all_avviso(p)
	controlla(not p.puo_comprare_nodo("cno"), "durante la run i nodi non si comprano (R-COS-740)")
	p.fai_reset()
	controlla(p.al_reset and p.puo_comprare_nodo("arricchimento"), "al reset i nodi si comprano (R-COS-446)")
	controlla(p.compra_nodo("arricchimento") and vicini(p.metallicita_spendibile.a_float(), 7.0),
		"l'Arricchimento chimico 1 costa 3: della metallicita 10 ne restano 7")
	controlla(p.livelli[0] == 5 and p.livelli[2] == 2, "la run nuova parte gia con i livelli dell'Arricchimento chimico")
	controlla(vicini(p.costo(0, 1).a_float(), 20.0 * pow(1.15, 5)), "il livello dopo costa come se i cinque fossero pagati")
	controlla(p.metallicita_spendibile.testo() == "7", "la spendibile dopo l'acquisto si scrive 7, non %s" % p.metallicita_spendibile.testo())
	controlla(not p.compra_nodo("reset_auto"), "il Reset automatico costa 40: con 7 non si compra")
	p.tocca()
	controlla(not p.al_reset and not p.puo_comprare_nodo("cno"), "il primo tap fa partire la run: i nodi si guardano")
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario())))
	controlla(riletta.albero.livello("arricchimento") == 1, "i livelli dei nodi passano dal salvataggio")
	var con_reset := _partita_con({"reset_auto": 1})
	controlla(not con_reset.reset_automatico_pronto(), "il Reset automatico aspetta la fine della stella")
	_gioca_fino_all_avviso(con_reset)
	controlla(con_reset.reset_automatico_pronto(), "all'avviso il Reset automatico e pronto")


# ---------- le righe della tavola (R-COS-535, R-COS-537), contro il simulatore ----------

## Cinque run di fila della stella massiccia, senza nodi e senza album, da totali che accendono le nove righe
## del capitolo 1 a livelli diversi; dalla seconda run si accendono le righe dello zolfo, dello scandio e del
## cromo, e salgono altre. I numeri attesi: il caso "righe" del simulatore, con gli album spenti, prepara() e
## chiudi() all'avviso per cinque run; per ogni run le nove righe del capitolo 1 (1 quelle spente) e i totali.
const RIGHE_DEL_CAPITOLO_1 := ["R-COS-174", "R-COS-181", "R-COS-192", "R-COS-194", "R-COS-449", "R-COS-450",
	"R-COS-451", "R-COS-452", "R-COS-454"]


func prova_delle_righe() -> void:
	var dal_simulatore: Dictionary = caso("contro_il_simulatore/righe")
	var partenza: Dictionary = dal_simulatore["partenza"]
	var righe_attese := []
	var totali_attesi := []
	for run in dal_simulatore["run"]:
		righe_attese.append(run["righe"])
		totali_attesi.append(run["totali"])
	var p := _partita_di_oggi()
	for elemento in partenza:
		p.elementi_totali[elemento] = NumeroGrande.da(partenza[elemento])
	p._nuova_run()
	for n in totali_attesi.size():
		# Le nove righe del capitolo 1, accese o spente (per 1) come nel simulatore. Quelle del capitolo 2 si possono
		# accendere (il carbonio, il ferro, lo zinco arrivano allo strato 2), ma toccano la stella di massa
		# intermedia, la cattura lenta o il filo del neon: in queste run di massiccia non cambiano niente, e i
		# totali qui sotto lo controllano.
		for codice in RIGHE_DEL_CAPITOLO_1:
			controlla(vicini(p.effetti_tavola["righe"][codice], righe_attese[n][codice], 1e-12),
				"run %d, riga %s: per %f, il simulatore dice %f" % [n + 1, codice, p.effetti_tavola["righe"][codice], righe_attese[n][codice]])
		_gioca_fino_all_avviso(p)
		var riepilogo := p.fai_reset()
		# Gli album sono spenti come nel simulatore della prova: niente bonus di Destini stellari e niente bonus dei
		# gruppi di risorse (R-COS-2306), che il gioco ricava dagli achievement fatti.
		p.album.accrescimento = 1.0
		for a in riepilogo["achievement"]:
			p.achievement.fatti.erase(a["nome"])
		for elemento in totali_attesi[n]:
			var nel_gioco: float = p.elementi_totali[elemento].a_float()
			controlla(vicini(nel_gioco, totali_attesi[n][elemento], 1e-6),
				"run %d, totale di %s: %f, il simulatore dice %f" % [n + 1, elemento, nel_gioco, totali_attesi[n][elemento]])
	# Un conto a parte: nella prima run il sodio e quello della prima run senza righe (17,6924) per la
	# riga dell'azoto al livello 3, 1 + 3 x 0,08; il ferro in piu e il nichel dell'esplosione (309,8) per 0,16.
	var q := _partita_di_oggi()
	q.elementi_totali["azoto"] = NumeroGrande.da(Tavola.soglia("azoto") * 9.0)
	q.elementi_totali["nichel"] = NumeroGrande.da(Tavola.soglia("nichel") * 4.0)
	q._nuova_run()
	_gioca_fino_all_avviso(q)
	var r := q.fai_reset()
	controlla(vicini(q.elementi_totali["sodio"].a_float(), 17.6924 * 1.24, 1e-4), "sodio per la riga dell'azoto al livello 3")
	controlla(vicini(r["dalle_righe"]["ferro"].a_float(), 309.8 * 0.16, 1e-6), "il riepilogo dice il ferro dato dalla riga del nichel")
	controlla(vicini(r["ferro"].a_float(), 10000.0, 1e-9), "il ferro della run, che fa la metallicita, non cambia (R-COS-188)")
	# La riga del generatore mostra tutti i suoi prodotti (R-COS-765): la fusione del carbonio da anche il sodio,
	# alzato dalla riga dell'azoto; la somma delle quantita al secondo e quella che avanza() aggiunge.
	var s := _partita_di_oggi()
	s.elementi_totali["azoto"] = NumeroGrande.da(Tavola.soglia("azoto") * 9.0)
	s._nuova_run()
	_gioca_fino_all_avviso(s)
	var prodotti := s.produzione_degli_elementi(3)
	controlla(prodotti.size() == 6 and prodotti[0][0] == "neon" and prodotti[2][0] == "sodio",
		"la fusione del carbonio mostra sei elementi, il neon per primo")
	controlla(vicini(prodotti[2][1].a_float(), s.produzione_al_secondo(3).a_float() * 0.00187 * 1.24),
		"il sodio al secondo ha gia la riga dell'azoto")
	var sodio_prima := s.quantita_prodotta("sodio").a_float()
	s.avanza(10.0)
	controlla(vicini(s.quantita_prodotta("sodio").a_float() - sodio_prima, prodotti[2][1].a_float() * 10.0),
		"in 10 secondi arriva il sodio al secondo per 10")
	controlla(RigheDellaTavola.moltiplicatore(13) == 2.0 and RigheDellaTavola.moltiplicatore(12) == 1.96, "il tetto e 2")


# ---------- gli achievement (R-COS-548), contro il simulatore ----------

## Undici run di fila della stella massiccia, senza nodi, con gli album, reset all'avviso. I numeri attesi: il caso
## "achievement" del simulatore, prepara() e chiudi() all'avviso. Le voci rare il simulatore non le tira a sorte (le da
## al tentativo mediano), il prototipo si: per questo dopo ogni reset la prova mette l'accrescimento della run dopo
## uguale a quello del simulatore.
## Alla run 1 arriva la luce della supernova, alla run 3 i cinque gruppi di risorse (dalla run 4, con il loro bonus,
## le run durano meno), alla run 10 il premio dei 10 reset. Lo strato 2 dei quattro isotopi del prologo (R-COS-905): alla run 3
## idrogeno ed elio arrivano al livello 1 e i primi tre isotopi alla seconda copia; poi salgono con i livelli. Il litio
## resta a una copia: senza un tocco sul Raggio cosmico non sale.
func prova_degli_achievement() -> void:
	var dal_simulatore: Dictionary = caso("contro_il_simulatore/achievement")
	var attese: Array = dal_simulatore["run"]
	var isotopi := ["Deuterio", "Elio-3", "Elio-4", "Litio-7"]
	var p := _partita_di_oggi()
	for n in attese.size():
		var atteso: Dictionary = attese[n]
		var secondi := _gioca_fino_all_avviso(p)
		controlla(vicini(secondi, atteso["secondo_dell_avviso"], 1e-6), "run %d: avviso al secondo %.4f, il simulatore dice %.4f" % [
			n + 1, secondi, atteso["secondo_dell_avviso"]])
		var r := p.fai_reset()
		controlla(r["achievement"].size() == atteso["achievement"], "run %d: %d achievement, il simulatore dice %d" % [
			n + 1, r["achievement"].size(), atteso["achievement"]])
		var con_il_bonus: Array = Achievement.gruppi_di_risorse().keys().filter(
			func(k): return p.achievement.bonus_del_gruppo(k) > 0.0)
		var attesi_i_gruppi: Array = atteso["gruppi"].map(func(k): return int(k))
		controlla(con_il_bonus == attesi_i_gruppi,
			"run %d: i gruppi con il bonus sono %s, il simulatore dice %s" % [n + 1, con_il_bonus, attesi_i_gruppi])
		controlla(p.scorta.is_empty(), "run %d: nessun achievement da una scorta (R-COS-2306)" % [n + 1])
		controlla(vicini(p.metallicita_spendibile.a_float(), atteso["spendibile"]), "run %d: spendibile %s, il simulatore dice %s" % [
			n + 1, p.metallicita_spendibile.testo(), atteso["spendibile"]])
		for e in atteso["totali"]:
			controlla(vicini(p.elementi_totali[e].a_float(), atteso["totali"][e], 1e-6),
				"run %d, totale di %s: %f, il simulatore dice %f" % [n + 1, e, p.elementi_totali[e].a_float(), atteso["totali"][e]])
		for i in isotopi.size():
			controlla(p.album.copie_di(isotopi[i]) == atteso["isotopi"][i], "run %d: %s a %d copie, il simulatore dice %d" % [
				n + 1, isotopi[i], p.album.copie_di(isotopi[i]), atteso["isotopi"][i]])
		p.album.accrescimento = atteso["accrescimento"]
	controlla(p.album.copie_di("Nichel-56") == dal_simulatore["copie_di_nichel_56"],
		"la luce della supernova da una copia in piu: %d copie in 11 run" % dal_simulatore["copie_di_nichel_56"])
	controlla(p.achievement.fatti.size() == dal_simulatore["achievement_in_tutto"],
		"%d achievement in 11 run, come il simulatore" % dal_simulatore["achievement_in_tutto"])
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario())))
	controlla(riletta.achievement.fatti.size() == dal_simulatore["achievement_in_tutto"], "gli achievement passano dal salvataggio")
	# Il litio-7 sale con le copie del litio, che arrivano a frammenti con il Raggio cosmico: con 3 copie il litio e
	# al livello 1, e al reset dopo il litio-7 riceve la seconda copia (R-COS-905, R-COS-165). Una per reset.
	controlla(riletta.album.isotopi_del_prologo(func(e): return Tavola.livello_di(riletta, e)).is_empty(),
		"senza livelli nuovi nessun isotopo del prologo riceve copie")
	for i in 2:
		riletta.album.copia_dell_elemento("litio")
	var arrivate := riletta.album.isotopi_del_prologo(func(e): return Tavola.livello_di(riletta, e))
	controlla(arrivate == ["Litio-7"] and riletta.album.copie_di("Litio-7") == 2,
		"con il litio al livello 1 il litio-7 riceve la seconda copia")
	# Con tutti gli elementi al livello 4 arriva solo la terza copia del litio-7: una per reset, e nessuna oltre lo
	# strato 2 per gli altri tre, che ne hanno gia 3.
	var al_livello_4 := riletta.album.isotopi_del_prologo(func(_e): return 4)
	controlla(al_livello_4 == ["Litio-7"] and riletta.album.copie_di("Litio-7") == 3
		and riletta.album.copie_di("Deuterio") == 3 and riletta.album.copie_di("Elio-4") == 3,
		"una copia per reset, e nessuna oltre lo strato 2")
	# La scorta paga ma non e prodotta: non conta per la tavola.
	var q := _partita_di_oggi()
	q.scorta = {"elio": NumeroGrande.da(1000.0)}
	q.tieni_premuto(50.0)
	controlla(q.disponibile("elio").a_float() == 1000.0 and q.quantita_prodotta("elio").e_zero(),
		"la scorta si spende ma non e prodotto della run")


# ---------- l'offline con gli automatismi (R-COS-2270, R-COS-2271), contro il simulatore ----------

## Con la Rotazione al massimo, il Reset automatico e la Stella dopo, offline si giocano run intere, innesco compreso, comprando da soli.
## I numeri attesi: il caso "offline_automatico" del simulatore, con i due nodi, gli album accesi e Pulsar e Magnetar
## gia a 3 copie (cosi il caso non cambia il bonus di Destini stellari), prepara() e chiudi() all'avviso per due run.
func prova_dell_offline_automatico() -> void:
	var dal_simulatore: Dictionary = caso("contro_il_simulatore/offline_automatico")
	var avvisi: Array = dal_simulatore["avvisi"]
	var p := _partita_con({"rotazione": 7, "reset_auto": 1, "stella_dopo": 1, "cno": 1})
	p.album.copie["Pulsar"] = 3
	p.album.copie["Magnetar"] = 3
	var esito := p.gioca_offline(avvisi[0] + avvisi[1] + 500.0)
	controlla(esito["supernove"].size() == 2, "in 2.279 secondi di run offline due supernove, non %d" % esito["supernove"].size())
	controlla(p.numero_run == 3 and p.fase == Partita.Fase.ACCESA, "la terza run e partita da sola, innesco compreso")
	controlla(vicini(p.secondi_di_run, 500.0, 1e-6), "la terza run e al secondo %.4f, non 500" % p.secondi_di_run)
	controlla(vicini(esito["supernove"][1]["minuti"] * 60.0, avvisi[1], 1e-6),
		"la seconda run offline arriva all'avviso al secondo %.4f, il simulatore dice %.4f" % [esito["supernove"][1]["minuti"] * 60.0, avvisi[1]])
	var attesi: Dictionary = dal_simulatore["totali"]
	for e in attesi:
		controlla(vicini(p.elementi_totali[e].a_float(), attesi[e], 1e-6), "dopo due run offline, %s %f; il simulatore dice %f" % [
			e, p.elementi_totali[e].a_float(), attesi[e]])
	controlla(p.metallicita_spendibile.a_float() == dal_simulatore["spendibile"]
		and esito["metallicita_offline"].a_float() == dal_simulatore["spendibile"],
		"offline la metallicita spendibile si accumula: %d, come il simulatore (R-COS-2270)" % dal_simulatore["spendibile"])
	controlla(p.albero.livello("cno") == 1 and p.albero.livello("arricchimento") == 0, "offline non si comprano nodi")
	# Dopo acquisti fatti a mano (tutto l'idrogeno nell'accrescimento) la parte della fusione dell'idrogeno basta ma
	# l'idrogeno da spendere no: l'acquisto automatico aspetta che ce ne sia, e il tempo va avanti lo stesso.
	var a_mano := _partita_con({"rotazione": 7, "reset_auto": 1, "stella_dopo": 1, "cno": 1})
	a_mano.tieni_premuto(50.0)
	a_mano.avanza(30.0)
	a_mano.compra(0, a_mano.quanti_al_massimo(0))
	var e1 := a_mano.gioca_offline(2000.0)
	controlla(e1["supernove"].size() >= 1 and a_mano.numero_run >= 2, "dopo acquisti a mano l'offline automatico arriva alla supernova")
	# Senza la Rotazione la run nuova offline non compra: resta all'innesco fatto, senza generatori.
	var senza := _partita_con({"reset_auto": 1, "stella_dopo": 1})
	var e2 := senza.gioca_offline(2000.0)
	controlla(e2["supernove"].is_empty() and senza.fase == Partita.Fase.ACCESA and senza.livelli[0] == 0,
		"con il solo Reset automatico la run offline si accende ma non compra")
	# Senza Reset automatico, con la Rotazione: la stella va oltre l'avviso e continua a comprare.
	var sola := _partita_con({"rotazione": 7})
	sola.gioca_offline(1000.0)
	controlla(sola.numero_run == 1 and not sola.avviso and sola.secondi_di_run == 0.0,
		"senza il Reset automatico l'innesco offline aspetta il giocatore")
	sola.tieni_premuto(50.0)
	var e3 := sola.gioca_offline(1000.0)
	controlla(sola.numero_run == 1 and sola.avviso and e3["avviso_arrivato"] and e3["supernove"].is_empty(),
		"senza il Reset automatico la run arriva all'avviso e non resetta")


# ---------- l'alluminio-26 dai venti (R-COS-641) e le caselle 6 per run (R-COS-559) ----------

func prova_dei_venti_e_delle_caselle() -> void:
	# Con il nodo Venti stellari l'Alluminio-26 tenta all'avviso. Con 19 tentativi a vuoto la probabilita e 100%.
	var p := _partita_con({"venti": 1})
	p.album.falliti["Alluminio-26"] = 19
	_gioca_fino_all_avviso(p)
	controlla(p.album.copie_di("Alluminio-26") == 1 and p.album.falliti.get("Alluminio-26", 0) == 0,
		"all'avviso, con i venti, l'Alluminio-26 arriva e la garanzia riparte (R-GEN-307)")
	var r := p.fai_reset()
	controlla("Alluminio-26 (dai venti)" in r["voci"], "il riepilogo dice l'Alluminio-26 arrivato dai venti")
	var senza := _partita_con({})
	senza.album.falliti["Alluminio-26"] = 19
	_gioca_fino_all_avviso(senza)
	controlla(senza.album.copie_di("Alluminio-26") == 0, "senza il nodo Venti stellari all'avviso non si tenta")
	# Le caselle nuove: nella prima run tutte; dopo, 6 per run (R-COS-559).
	controlla(DatiDegliAlbum.CASELLE_PER_RUN == 6, "le caselle nuove sono 6 per run, il limite per ondata (R-COS-559)")
	var a := Album.new()
	a._dai_copia("Pulsar")
	controlla(a.visibile("Pulsar"), "nella prima run una voce nuova si vede subito (R-GEN-241)")
	a.al_reset()
	# Voci che il reset non da: cosi il caso delle voci rare non entra nel conto.
	for nome in ["Carbonio-12", "Neon-20", "Magnesio-24", "Carbonio-13", "Neon-22", "Azoto-14", "Zolfo-32", "Silicio-28"]:
		a._dai_copia(nome)
	controlla(a.visibile("Carbonio-12") and a.visibile("Azoto-14") and not a.visibile("Zolfo-32") and a.coda.size() == 2,
		"nella seconda run delle otto voci nuove se ne vedono 6, e 2 aspettano")
	controlla(a.copie_di("Zolfo-32") == 1, "una voce in coda ha gia la sua copia")
	a.al_reset()
	controlla(a.coda.slice(0, 2) == ["Zolfo-32", "Silicio-28"],
		"il reset della run che ha gia mostrato 6 caselle non mostra le 2 in coda")
	a.al_reset()
	controlla(a.visibile("Zolfo-32") and a.visibile("Silicio-28"),
		"le 2 in coda escono al reset della run dopo, prima delle voci arrivate dopo di loro")
	# Una casella della Tavola: l'azoto della Rotazione, che arriva dopo la prima run.
	var t := _partita_con({})
	_gioca_fino_all_avviso(t)
	t.fai_reset()
	t.albero.livelli["rotazione"] = 1
	# Con l'albero degli elementi l'azoto si apre con il nodo Azoto, genitore della Rotazione (R-COS-1453, R-COS-1440).
	t.albero.livelli["cno"] = 1
	t._nuova_run()
	t.album.mostrate_nella_run = DatiDegliAlbum.CASELLE_PER_RUN
	_gioca_fino_all_avviso(t)
	t.fai_reset()
	controlla(not Tavola.aperta(t, "azoto") and "Elementi:azoto" in t.album.coda, "con il turno pieno l'azoto aspetta in coda")
	_gioca_fino_all_avviso(t)
	t.fai_reset()
	controlla(Tavola.aperta(t, "azoto"), "al reset della run dopo la casella dell'azoto si mostra")
	# Le sagome: l'istruzione esplicita dopo 3 tentativi a vuoto (R-GEN-159).
	var s := Album.new()
	controlla(not s.istruzione_visibile("Pulsar", 0), "all'inizio la sagoma ha solo l'indizio")
	s.falliti["Pulsar"] = 3
	controlla(s.istruzione_visibile("Pulsar", 0), "dopo 3 tentativi a vuoto c'e l'istruzione esplicita")
	controlla(s.istruzione_visibile("Zolfo-32", 3) and not s.istruzione_visibile("Zolfo-32", 2),
		"per una voce che non e rara i tentativi sono i reset (R-GEN-160)")
	controlla(not s.istruzione_visibile("Berillio-8", 10), "le voci degli eventi aspettano gli eventi")


# ---------- i costi di tutti i nodi, contro il simulatore (prompt 81) ----------

## Ogni nodo dell'albero costa, livello per livello, quanto nel simulatore (PARAMETRI['nodi']). I costi dei nodi dei
## capitoli 1 e 2 sono scritti a mano anche in albero.gd: prima li confrontava solo una lettura a occhio. I nodi del
## simulatore che il prototipo non ha sono di un capitolo dopo l'ultimo che il prototipo ha.
func prova_dei_costi_di_tutti_i_nodi() -> void:
	var dal_simulatore: Dictionary = caso("contro_il_simulatore/albero/costi_dei_nodi")
	var ultimo_capitolo := 1
	for n in Albero.NODI:
		ultimo_capitolo = maxi(ultimo_capitolo, int(n.get("dal_capitolo", 1)))
		var id: String = n["id"]
		if not dal_simulatore.has(id):
			controlla(false, "il nodo %s del prototipo non c'e nel simulatore" % id)
			continue
		var attesi: Array = dal_simulatore[id]["costi"].map(func(c): return int(c))
		controlla(Albero.costi_del_nodo(id) == attesi, "i costi di %s sono quelli del simulatore: %s, il simulatore dice %s" % [
			id, Albero.costi_del_nodo(id), attesi])
		controlla(int(n.get("dal_capitolo", 1)) == int(dal_simulatore[id]["dal_capitolo"]),
			"%s c'e dallo stesso capitolo del simulatore, il %d" % [id, int(dal_simulatore[id]["dal_capitolo"])])
	# I nodi del simulatore che non sono nodi di oggi sono i nodi nuovi dell'albero degli elementi (prompt 91): ci sono tutti
	# nel prototipo, e quelli che si comprano costano come nel simulatore; quelli del tronco non si comprano.
	var fuori := []
	for id in dal_simulatore:
		if not Albero.dati_del_nodo(id).is_empty():
			continue
		var n := Albero.nodo_dell_albero(id)
		if n.is_empty():
			if int(dal_simulatore[id]["dal_capitolo"]) <= ultimo_capitolo:
				fuori.append(id)
			continue
		var attesi: Array = dal_simulatore[id]["costi"].map(func(c): return int(c))
		if n.get("aperto_dall_inizio", false) or n.get("si_apre_giocando", false):
			controlla(Albero.costi_del_nodo(id).is_empty() and attesi == [0], "%s e del tronco: non si compra" % id)
		else:
			controlla(Albero.costi_del_nodo(id) == attesi, "i costi del nodo nuovo %s sono quelli del simulatore: %s, il simulatore dice %s" % [
				id, Albero.costi_del_nodo(id), attesi])
	controlla(fuori.is_empty(), "i nodi del simulatore fino al capitolo %d sono tutti nel prototipo, mancano: %s" % [
		ultimo_capitolo, fuori])

