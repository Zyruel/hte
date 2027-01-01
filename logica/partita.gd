class_name Partita
extends RefCounted
## Lo stato della partita e le sue regole: la Run dei capitoli 1 e 2, con la classe della stella
## (classi.gd), il reset, il salvataggio e il guadagno offline. Non sa niente dello schermo: la vista (cartella vista/) legge lo stato e chiama
## le funzioni qui sotto (tocca, compra, fai_reset...). Cosi le regole si provano senza grafica
## (prove/prove.gd) e la grafica si puo rifare senza toccare le regole.
##
## Il tempo e continuo (R-COS-356): tra due acquisti la produzione di ogni generatore e costante,
## quindi avanza(secondi) aggiunge produzione x secondi, ed e esatto qualunque sia la durata del
## passo. Per questo l'offline e la stessa funzione con piu secondi (R-GEN-319).

## I segnali sono avvisi che la partita manda a chi ascolta (la vista), senza sapere chi e.
signal stella_accesa
signal avviso_di_fine_vita
## Un evento a schermo e stato preso, con un tocco o con la raccolta automatica: la vista mostra che
## cosa ha dato. "esito" e il dizionario di tocca_evento.
signal evento_preso(esito: Dictionary)
## Un tocco sulla stella accesa ha dato qualcosa, con i nodi del Tocco: la vista lo mostra. "esito" e il
## dizionario di tocca_stella_accesa.
signal stella_toccata(esito: Dictionary)
## La nube troppo piccola si e spenta: la fusione dell'idrogeno non e partita, ed e arrivata la Nana bruna.
signal nube_spenta
## Una o piu novae sulla nana bianca al posto "compagno" (R-COS-563): "esito" e il dizionario di Compagno.prendi.
signal nova(esito: Dictionary)
## Una ricetta fatta al banco (R-COS-261): "esito" e il dizionario di Banco.fai.
signal ricetta_fatta(esito: Dictionary)

enum Fase { INNESCO, ACCESA }

const R := preload("res://logica/regole_capitolo_1.gd")
## La cattura lenta della stella di massa intermedia (cattura_lenta.gd): l'ottavo generatore, dopo i sette
## della catena. I livelli, la spesa e il prodotto di ogni generatore stanno in liste con un posto per lei.
const CL := preload("res://logica/cattura_lenta.gd")
## Il posto della Fusione dell'elio tra i generatori (R.GENERATORI): la scorta del litio paga lei.
const FUSIONE_DELL_ELIO := 2
## Quanti posti hanno le liste dei generatori: i sette della catena piu la cattura lenta.
const POSTI_DEI_GENERATORI := 8

var fase: Fase = Fase.INNESCO
## L'idrogeno raccolto con i tap prima dell'accensione.
var idrogeno_dei_tap := 0.0
var livelli: Array[int] = []
## Quanto ha prodotto la run di ogni elemento, e quanto ne ha speso in livelli.
var prodotto: Dictionary = {}
var speso: Dictionary = {}
## Quanto ha speso ogni generatore: serve alle prove, per giocare come il giocatore simulato.
var speso_dal_generatore: Array = []
var avviso := false
## La Run a due viste (R-COS-1978, R-COS-1979): l'ultima vista di questa run, 0 la stella e 1 gli strati, e se il
## gesto che porta agli strati e gia stato imparato.
var vista_della_run := 0
var gesto_insegnato := false
var secondi_di_run := 0.0
var numero_run := 1
var metallicita_totale := NumeroGrande.zero()
var metallicita_spendibile := NumeroGrande.zero()
## I contatori degli elementi, che il reset non azzera (R-COS-550).
var elementi_totali: Dictionary = {}
## Quanto i nodi hanno consumato di ogni elemento (R-COS-1894). Il totale prodotto non cala, perche conta per la
## tavola periodica e per i requisiti; quello che resta da spendere e il totale meno questo.
var elementi_spesi: Dictionary = {}
## Le voci della barra in basso e i loro pallini (R-GEN-332, R-GEN-333).
var barra := VociDellaBarra.new()
## Gli album: le copie delle voci, la garanzia, i bonus (album.gd).
var album := Album.new()
## L'albero del Cosmo: i livelli dei nodi e i loro effetti (albero.gd).
var albero := Albero.new()
## Vero dal reset al primo tap della run nuova: e il momento "al reset" in cui si comprano i nodi
## (R-COS-446, R-COS-757). Il primo tap fa partire la run, e da li i nodi si guardano soltanto (R-COS-740).
var al_reset := false
## La pagina della fine della run (pagina_della_fine.gd), da quando la stella muore alla stella nuova: nel salvataggio,
## cosi riaprendo l'app si torna dove si era (R-COS-2043). Vuota se non c'e.
var fine_della_run := {}
## Vero da quando il giocatore ha letto perche una stella massiccia muore rossa (R-COS-2110): si dice una volta.
var morte_rossa_detta := false
## Cio che l'ultimo acquisto di un nodo ha aperto (AperturaDeiCapitoli.dopo_l_acquisto): {"capitolo", "voci"}, o vuoto.
## La vista lo annuncia; non si salva.
var ultima_apertura: Dictionary = {}
## I secondi di run al momento dell'accensione: i venti contano i minuti da li.
var secondi_all_accensione := 0.0
## La metallicita totale al momento dell'accensione: decide se la stella massiccia puo morire rossa (R-COS-2098). Il
## banco puo dare metallicita a run cominciata, quindi non basta leggere il totale di adesso.
var metallicita_all_accensione := NumeroGrande.zero()
## I decimali della metallicita dei venti, che passano alla run dopo (R-COS-758, come nel simulatore).
var resto_venti := 0.0
## Gli effetti delle righe della tavola in questa run (righe_della_tavola.gd), con i livelli dell'ultimo
## reset: si calcolano quando la run comincia e restano fermi fino al reset dopo (R-COS-756).
var effetti_tavola: Dictionary = {}
## Quanto hanno dato in piu le righe della tavola in questa run, elemento per elemento: serve al riepilogo.
var dalle_righe: Dictionary = {}
## Gli achievement gia arrivati (achievement.gd).
var achievement := Achievement.new()
## Gli achievement dei tocchi sugli eventi arrivati in questa run: arrivano al tocco, e il riepilogo del
## reset li ricorda insieme a quelli del reset.
var achievement_della_run: Array = []
## Il bonus per sempre degli eventi com'era all'inizio di questa run (bonus_degli_eventi.gd).
var bonus_della_run: Dictionary = {}
## Una scorta d'idrogeno di un salvataggio di prima, in attesa del reset: la davano gli achievement del Grumo.
var idrogeno_alla_run_dopo := NumeroGrande.zero()
## La scorta della run (l'elio del litio, R-COS-819): paga i generatori come il prodotto,
## ma non e prodotta. {elemento: NumeroGrande}. Vale per una run sola.
var scorta: Dictionary = {}
## L'elio che la riga del litio ha dato quando la stella si e accesa, in questa run (R-COS-819): e gia
## dentro "scorta", qui si tiene a parte perche la vista e la scheda del litio lo dicono.
var elio_dal_litio := NumeroGrande.zero()
## Quanto ha prodotto ogni generatore del suo prodotto in questa run.
var prodotto_dal_generatore: Array = []
## Le voci arrivate con i venti all'avviso di questa run (R-COS-641): il riepilogo le dice.
var voci_dei_venti: Array = []
## I processi completi che il riepilogo ha gia annunciato (R-COS-1892): un processo completo si annuncia una volta
## sola, al primo reset dopo che si e completato. Si salva.
var processi_annunciati: Array = []
## I nodi dei passaggi della discesa che il giocatore ha gia visto (R-COS-1940): ogni passaggio parte una volta sola, anche
## se il gioco si chiude prima di aprire l'albero. Si salva.
var passaggi_visti: Array = []
## Gli elementi il cui nodo e stato comprato da poco (R-COS-1892): la Tavola accende la loro casella con un lampo, la prima
## volta che si vede, e svuota l'elenco. Non si salva: un lampo che non e stato visto prima di chiudere il gioco si perde.
var elementi_accesi_di_recente: Array = []
## La Tavola come il giocatore l'ha vista l'ultima volta che si e guardata (Tavola.segna_i_cambiamenti): per ogni elemento
## arrivato il suo livello, e l'ultimo cambiato, che la Tavola sceglie quando si apre (R-COS-2358). All'inizio ci sono
## i tre elementi del prologo e l'ultimo e l'idrogeno. Si salva.
var tavola_vista := {"idrogeno": 0, "elio": 0, "litio": 0}
var tavola_ultimo := "idrogeno"
## Gli eventi a schermo (eventi.gd): quando compaiono e se sono a schermo. Avanzano solo con la Run
## davanti (avanza_eventi), mai offline.
var eventi := Eventi.new()
## Il tocco sulla stella accesa, con i nodi del Tocco (tocco.gd): la Pioggia di gas, il calore del
## nucleo.
var tocco := Tocco.new()
## La classe stellare della run (classi.gd). Si sceglie al reset, prima del primo tap (R-COS-219), e resta
## per le run dopo finche il giocatore non ne sceglie un'altra: anche la Stella dopo automatica rigioca questa
## (Proposta). Nel capitolo 1 e sempre la massiccia (R-COS-2456).
var classe := Classi.MASSICCIA
## I secondi di run all'avviso di fine vita: la stella molto massiccia si ferma li (R-COS-228), e i venti
## contano i minuti fino a li.
var secondi_all_avviso := 0.0
## Quanto e durata l'ultima run di ogni classe, in minuti, fino all'avviso o fino al reset se e venuto
## prima: la schermata della scelta lo dice (R-COS-220). {classe: minuti}.
var ultime_durate: Dictionary = {}
## Il resto di ogni stella chiusa, dal primo reset, in ordine: lo sfondo della Run li disegna tutti
## (R-COS-815, R-COS-849).
var resti: Array = []
## La nube troppo piccola mentre la si prova (R-COS-224), o null. Non si salva: chi chiude il gioco a meta
## la ritrova chiusa, e la riprova.
var nube_piccola: NubeTroppoPiccola = null
## Il posto "compagno" del capitolo 3 (compagno.gd, R-COS-260).
var compagno := Compagno.new()
## Il capitolo aperto piu avanti, dal 3 in su: 0 finche il capitolo 3 non si apre, perche i capitoli 1 e 2 vengono
## dalla metallicita totale (Classi.capitolo). I capitoli si aprono in ordine (R-COS-650) e un capitolo aperto resta
## aperto, anche se il banco consuma le copie (R-COS-936): basta un numero. Si legge con aperto_il_capitolo(n) e si
## cambia con apri_il_capitolo(n). Un numero solo, e non un booleano per capitolo, perche quattro booleani
## potevano dire due cose diverse; un salvataggio di prima li ha ancora, e partita_in_dizionario.gd li converte.
## Il 3 si apre con i tre resti e la soglia (R-COS-254, R-COS-930), il 4 in capitolo_4.gd (R-COS-1304), il 5 al reset
## con la soglia Polvere (R-COS-239), il 6 al reset con cinque voci comuni dei Pianeti e uranio e torio (R-COS-284).
var capitolo_aperto := 0
## Il capitolo 2 si apre comprando un nodo, fuori dal reset: la sua pagina aspetta il primo reset con il giocatore
## presente (R-COS-2457).
var capitolo_2_da_annunciare := false
## Il banco delle ricette del capitolo 3 (banco.gd, R-COS-261).
var banco := Banco.new()
## Il prologo (prologo.gd, R-GEN-024): una partita nuova comincia da li; finche non e fatto il Cosmo non parte.
var prologo := Prologo.new()
## Il censimento galattico del capitolo 4 (censimento.gd, R-COS-274): conta dalla prima run (R-COS-1305).
var censimento := Censimento.new()
## La ragnatela del capitolo 7 (ragnatela.gd, R-COS-302): la mappa, i nodi, i filamenti, il bonus dell'album.
var ragnatela := Ragnatela.new()
## Il finale, l'orologio delle decadi cosmiche (finale.gd, R-COS-306).
var finale := Finale.new()
## I metalli trattenuti, il bonus dell'album Galassia in vigore nella run (R-COS-585): si contano al reset e valgono
## dal reset dopo (R-COS-1309).
var metalli_trattenuti := 1.0
## Il disco della run (disco.gd), che c'e nelle run partite a capitolo 5 aperto (R-COS-593).
var disco := Disco.new()
## La run del Sole (run_del_sole.gd, R-COS-291): vero nella run che e la run del Sole, dal reset che la prepara alla
## chiusura; "sole_fatto" dopo la chiusura, perche si gioca una volta sola (R-COS-2285).
var run_del_sole := RunDelSole.new()
var e_la_run_del_sole := false
var sole_fatto := false
## La classe da cui si torna dopo la run del Sole, che si gioca con la stella intermedia.
var classe_prima_del_sole := Classi.MASSICCIA
## Le voci arrivate nella run del Sole, nell'ordine: il riepilogo della chiusura le elenca.
var voci_della_run_del_sole: Array = []
## Vero mentre l'offline gioca da solo: un reset fatto offline non avvia la run del Sole (R-COS-2285).
var in_assenza := false
## Gli automatismi con l'interruttore spento (R-COS-2273, automatismi.gd): gli id dei loro nodi.
var automatismi_spenti: Array = []
## I secondi che mancano alla partenza da sola della run nuova, con il giocatore presente (R-COS-2275); -1 se nessuna
## partenza e in attesa. Non si salva: a chi torna dopo la run nuova la fa partire l'offline.
var partenza_automatica := -1.0
## Vero dalla chiusura della run del Sole al primo tocco della run dopo: la chiusura non compra nodi (R-COS-612).
var chiusura_del_sole := false
## La pagina fissa della run del Sole (pagina_fissa.gd, R-COS-721, R-COS-724): la scorta delle teste delle catene,
## {elemento: quanto}, presa alla chiusura e poi solo in calo, e l'eta del Sistema Solare in anni, che avanza con i secondi
## di run (R-COS-962). Vuota prima della chiusura.
var pagina_fissa: Dictionary = {}
var eta_della_pagina := 0.0
## Il totale del loro elemento quando sono arrivate le voci Isotopi della run del Sole che crescono fino allo strato 2
## (A-COS-166, R-COS-903): l'uranio-238, il potassio-40 e il cloro-36.
var isotopi_del_sole_all_arrivo: Dictionary = {}
## La polvere dei dischi dalla run del Sole in poi, alla scala della run del Sole, e quella della sua chiusura: lo strato 2
## dell'album Sistema Solare arriva quando la prima e tre volte la seconda (R-COS-991). -1 prima della chiusura.
var polvere_della_chiusura_del_sole := -1.0
var polvere_dal_sole := 0.0


func _init() -> void:
	# L'albero degli elementi: una partita nuova comincia con i nodi aperti dall'inizio (R-COS-1439).
	AlberoDegliElementi.apri_l_inizio(albero)
	_nuova_run()


func _nuova_run() -> void:
	# Le run delle prime stelle (R-COS-1445): finche il ferro e chiuso la stella e una delle prime stelle; dalla run dopo la
	# quarta e la stella massiccia di oggi.
	if AlberoDegliElementi.stadio_delle_prime_stelle(albero) > 0:
		classe = Classi.PRIME_STELLE
	elif classe == Classi.PRIME_STELLE:
		classe = Classi.MASSICCIA
	fase = Fase.INNESCO
	idrogeno_dei_tap = 0.0
	livelli.clear()
	speso_dal_generatore.clear()
	prodotto_dal_generatore.clear()
	# La run parte con i livelli dell'Arricchimento chimico (R-COS-443); il livello dopo costa come se
	# quelli di partenza fossero stati pagati, ma non sono spesi.
	# I generatori che la classe non ha (le fusioni oltre l'elio per l'intermedia, la cattura lenta) partono
	# da zero: nel simulatore quei livelli non esistono.
	var di_partenza := albero.livelli_di_partenza()
	for k in POSTI_DEI_GENERATORI:
		livelli.append(di_partenza[k] if k < fusioni() else 0)
		speso_dal_generatore.append(NumeroGrande.zero())
		prodotto_dal_generatore.append(NumeroGrande.zero())
	prodotto = {}
	speso = {}
	avviso = false
	# Una run nuova comincia sempre dalla vista stella (R-COS-1977).
	vista_della_run = 0
	secondi_di_run = 0.0
	secondi_all_accensione = 0.0
	metallicita_all_accensione = NumeroGrande.zero()
	secondi_all_avviso = 0.0
	elio_dal_litio = NumeroGrande.zero()
	dalle_righe = {}
	voci_dei_venti = []
	achievement_della_run = []
	bonus_della_run = BonusDegliEventi.di_adesso(self)
	eventi.nuova_run(albero)
	tocco.nuova_run()
	compagno.nuova_run()
	banco.nuova_run()
	disco.spegni()
	aggiorna_righe()


# ---------- la nube troppo piccola (R-COS-224) ----------

## Vero se si puo provare la nube troppo piccola: dal capitolo 2, al posto della stella, prima del primo tap
## della run nuova (la scelta si fa prima, R-COS-2267).
func puo_provare_la_nube() -> bool:
	return nube_piccola == null and fase == Fase.INNESCO and idrogeno_dei_tap == 0.0 		and classe_giocabile(Classi.NUBE_TROPPO_PICCOLA)


## Comincia la prova della nube troppo piccola. La classe della stella resta quella di prima.
func prova_la_nube() -> bool:
	if not puo_provare_la_nube():
		return false
	nube_piccola = NubeTroppoPiccola.new()
	return true


## Mentre si prova la nube troppo piccola il tempo passa solo per lei: la run nuova non e ancora partita.
## Quando il bagliore finisce arriva la Nana bruna, una copia per prova, e la nube sparisce: niente reset e
## niente metallicita (R-COS-224).
func _avanza_la_nube_piccola(secondi: float) -> void:
	if nube_piccola.avanza(secondi):
		nube_piccola = null
		album.innesco_mancato()
		# Il potassio della stella dopo (R-COS-1788): una copia in piu di Nana bruna.
		for i in EffettiDegliElementi.copie_di_nana_bruna_in_piu(albero):
			album.innesco_mancato()
		nube_spenta.emit()


## Il capitolo aperto: dal capitolo 2 c'e la scelta della classe, dal 3 il posto "compagno". Il capitolo 2 si apre con il
## nodo della prima stella comprata nell'albero degli elementi (R-COS-2456).
func capitolo() -> int:
	return capitolo_aperto if capitolo_aperto >= 3 else AlberoDegliElementi.capitolo(albero)


## Vero se la classe si gioca adesso nell'albero degli elementi: le prime stelle finche il ferro e chiuso, poi la massiccia,
## e le altre classi con il loro nodo (R-COS-1445).
func classe_aperta(c: String) -> bool:
	return AlberoDegliElementi.classe_aperta(albero, c)


## Vero se questa run e la quarta delle prime stelle, quella che esplode davvero: la prima supernova (R-COS-1445).
func e_la_prima_supernova() -> bool:
	return classe == Classi.PRIME_STELLE and AlberoDegliElementi.stadio_delle_prime_stelle(albero) == AlberoDegliElementi.APERTI_DALLE_PRIME_STELLE.size()


## Il nome del reset di questa run, per il bottone e il riepilogo: quello della classe (R-COS-738), ma la quarta run delle
## prime stelle esplode davvero e si chiama "Supernova", non "Supernova debole" (Proposta).
func nome_del_reset() -> String:
	if e_la_prima_supernova():
		return Classi.profilo(Classi.MASSICCIA)["nome_del_reset"]
	return Classi.profilo(classe)["nome_del_reset"]


## Vero se la classe e aperta e gia nel prototipo.
func classe_giocabile(c: String) -> bool:
	if c == Classi.NUBE_TROPPO_PICCOLA:
		return classe_aperta(c) and Classi.NUBE["nel_prototipo"]
	return classe_aperta(c) and Classi.profilo(c)["nel_prototipo"]


## Vero se c'e una classe da scegliere: oltre alla massiccia, una classe con il suo nodo, o la nube troppo piccola. Con le
## prime stelle la scelta non c'e.
func c_e_una_scelta() -> bool:
	for c in [Classi.MOLTO_MASSICCIA, Classi.INTERMEDIA, Classi.NUBE_TROPPO_PICCOLA]:
		if classe_aperta(c):
			return true
	return false


## Vero se il capitolo n, dal 3 in su, e aperto: lo e anche quando si e gia aperto un capitolo dopo.
func aperto_il_capitolo(n: int) -> bool:
	return capitolo_aperto >= n


## Apre il capitolo n, dal 3 in su; un capitolo gia aperto, o uno prima di uno aperto, non cambia niente.
func apri_il_capitolo(n: int) -> void:
	capitolo_aperto = maxi(capitolo_aperto, n)


## Si puo scegliere la classe adesso: dal capitolo 2, prima che la run nuova parta, cioe prima del primo
## tap sulla nube (R-COS-219: all'inizio della run). Alla prima partita, prima del primo tap, il gioco e
## ancora al capitolo 1, e la classe e la massiccia.
func puo_scegliere_la_classe() -> bool:
	# La run del Sole si gioca con la stella intermedia: non si sceglie (R-COS-291).
	return c_e_una_scelta() and fase == Fase.INNESCO \
		and idrogeno_dei_tap == 0.0 and not e_la_run_del_sole


## Sceglie la classe della run nuova. Restituisce falso se la classe non si puo giocare adesso. La run nuova
## si prepara di nuovo, come dopo l'acquisto di un nodo: non e ancora partita.
func scegli_classe(nuova: String) -> bool:
	if not puo_scegliere_la_classe() or not classe_giocabile(nuova) or nuova == Classi.NUBE_TROPPO_PICCOLA:
		return false
	classe = nuova
	# Con un'altra classe la stella di neutroni non da niente: il posto torna a Nessuno (R-COS-951).
	if nuova != Classi.MOLTO_MASSICCIA and compagno.resto == Compagno.STELLA_DI_NEUTRONI:
		compagno.resto = ""
	_nuova_run()
	return true


# ---------- il posto "compagno" (R-COS-260, compagno.gd) ----------

## Vero se il resto si puo mettere al posto adesso: dal capitolo 3, nello stesso momento della classe (R-COS-562), con
## almeno una copia della sua voce nell'album e se il prototipo lo gioca. "" (Nessuno) si puo sempre.
func puo_scegliere_il_compagno(resto: String) -> bool:
	if capitolo() < 3 or not puo_scegliere_la_classe():
		return false
	# Con l'albero degli elementi il resto va al posto solo con i suoi nodi (R-COS-1641).
	if not AlberoDegliElementi.resto_al_posto(albero, resto):
		return false
	if resto in Compagno.DAL_CAPITOLO_5 and capitolo() < 5:
		return false
	return resto == "" or (resto in Compagno.NEL_PROTOTIPO and album.copie_di(resto) > 0)


func scegli_compagno(resto: String) -> bool:
	if not puo_scegliere_il_compagno(resto):
		return false
	compagno.resto = resto
	return true


## La quota dell'idrogeno prodotto che il compagno prende in questa run (R-COS-563): zero con il posto vuoto.
func quota_del_compagno() -> float:
	# Il disco della run del Sole e senza compagno (R-COS-608): il resto resta al suo posto, fermo, fino alla run dopo.
	if e_la_run_del_sole:
		return 0.0
	return Compagno.QUOTA if capitolo() >= 3 and compagno.resto != "" else 0.0


## L'idrogeno prodotto che resta alla stella e paga l'accrescimento e la fusione dell'idrogeno, come frazione.
func idrogeno_libero() -> float:
	return 1.0 - quota_del_compagno()


## L'idrogeno che il compagno ha preso nella run: la sua quota dell'idrogeno prodotto, per la riga dell'idrogeno
## (R-COS-168) e per il nodo Trasferimento di massa (R-COS-974), che moltiplicano quello che arriva al compagno senza
## toglierne di piu alla stella. Come nel simulatore, anche l'idrogeno dell'innesco e dei Grumi.
func idrogeno_preso_dal_compagno() -> float:
	return quantita_prodotta("idrogeno").a_float() * quota_del_compagno() \
		* effetti_tavola.get("righe", {}).get("R-COS-168", 1.0) * albero.fattore_del_trasferimento()


## L'idrogeno che serve alla nana bianca al posto compagno per una nova: 200, abbassato dal nodo Accensione precoce
## (R-COS-972). La barra del compagno lo dice ("Nova: 140 / 200").
func soglia_della_nova() -> float:
	return albero.soglia_della_nova(Compagno.IDROGENO_PER_NOVA)


## Il compagno conta l'idrogeno nuovo e fa le sue novae: le copie arrivano negli album, il litio nella Tavola
## (R-COS-564; nel simulatore al reset, qui con la nova: alla fine della run e lo stesso, R-COS-935). Ogni nova da
## anche una copia di litio, il cui livello conta le copie (R-COS-958, scelta di design del 2026-11-25), come un
## frammento del Raggio cosmico, che arriva subito.
func _aggiorna_il_compagno() -> void:
	if quota_del_compagno() <= 0.0:
		return
	var esito := compagno.prendi(idrogeno_preso_dal_compagno(), soglia_della_nova())
	if esito.is_empty():
		return
	for voce in esito["voci"]:
		album.aggiungi_copia(voce)
	for i in int(esito["novae"]):
		album.copia_dell_elemento("litio")
	_aggiungi_al_totale("litio", NumeroGrande.da(esito["litio"]))
	# Le copie di litio di una nova cambiano la Tavola (R-COS-2358).
	Tavola.segna_i_cambiamenti(self)
	nova.emit(esito)


# ---------- il banco delle ricette (R-COS-261, banco.gd) ----------

## Vero se la run e partita: dopo il primo tap sulla nube. Prima, al reset, si sceglie la stella (R-COS-219).
func run_partita() -> bool:
	return not (fase == Fase.INNESCO and idrogeno_dei_tap == 0.0)


func puo_fare_la_ricetta(ricetta: String) -> bool:
	return banco.puo_fare(self, ricetta)


## Fa una ricetta al banco e lo dice a chi ascolta. Vuoto se non si puo.
func fai_la_ricetta(ricetta: String) -> Dictionary:
	var esito := banco.fai(self, ricetta)
	if not esito.is_empty():
		# Una ricetta fatta prima del primo tap e della run nuova (R-COS-943): le righe della run la contano, come nel
		# simulatore, che la fa al reset di prima (la kilonova N accende le sue righe del capitolo 3).
		if not run_partita():
			aggiorna_righe()
		ricetta_fatta.emit(esito)
	return esito


## La metallicita di una ricetta, totale e spendibile (il pacchetto della Ia, R-COS-263).
func aggiungi_metallicita(quanta: float) -> void:
	metallicita_totale = _intera(metallicita_totale.piu(quanta))
	metallicita_spendibile = _intera(metallicita_spendibile.piu(quanta))
	_traguardi_della_metallicita()


## Gli elementi di una ricetta, nei totali e con la loro casella nella Tavola (R-GEN-058).
func aggiungi_elementi(numeri: Dictionary) -> void:
	for e in AlberoDegliElementi.solo_aperti(albero, numeri):
		_aggiungi_al_totale(e, numeri[e])
		album.elemento_nuovo(e)
	# Cio che arriva dal banco e dalle esplosioni cambia la Tavola (R-COS-2358).
	Tavola.segna_i_cambiamenti(self)


## Vero se la stella si e fermata: la molto massiccia all'avviso di fine vita (R-COS-223, R-COS-228). Da
## li non produce, non si comprano livelli e il tocco non da niente; aspetta il reset.
func stella_ferma() -> bool:
	return avviso and Classi.finale(classe) == Classi.SPRINT


## La camera della Run va a questa vista (0 la stella, 1 gli strati): il gioco se la ricorda, e la prima volta negli
## strati il gesto e imparato (R-COS-1978, R-COS-1979). Prima dell'accensione non c'e nessuna vista strati.
func ricorda_la_vista(vista: float) -> void:
	if fase != Fase.ACCESA:
		return
	vista_della_run = 1 if vista >= 1.0 else 0
	if vista_della_run == 1:
		gesto_insegnato = true


# ---------- i generatori della classe ----------

## I dati del generatore k: uno dei sette della catena (R.GENERATORI) o la cattura lenta (CL.GENERATORE).
static func dati_del_generatore(k: int) -> Dictionary:
	return CL.GENERATORE if k == CL.INDICE else R.GENERATORI[k]


## Gli indici dei generatori della classe della run, nell'ordine della lista: la catena fino al prodotto
## della fine vita (tutta per le massicce, fino alla fusione dell'elio per l'intermedia, R-COS-221) e, per
## l'intermedia, la cattura lenta, che si apre all'avviso (R-COS-214).
func generatori() -> Array:
	var lista := range(fusioni())
	if Classi.finale(classe) == Classi.CATTURA_LENTA:
		lista.append(CL.INDICE)
	return lista


## Il generatore che fa il prodotto della fine vita: la fusione del silicio delle massicce, quella
## dell'elio dell'intermedia.
func ultimo_della_catena() -> int:
	return fusioni() - 1


## Quanti generatori della catena ha la run: quelli della classe, e non oltre il tronco aperto (R-COS-1440, R-COS-1446).
func fusioni() -> int:
	return mini(Classi.fusioni(classe), AlberoDegliElementi.generatori_accesi(albero))


## Il prodotto della fine vita (R-COS-363, colonna "Avviso di fine vita"): il ferro per le massicce, il
## carbonio per l'intermedia. L'avviso scatta quando la run ne ha prodotto R.SOGLIA_FINE_VITA, e la
## metallicita e la sua radice quarta.
func prodotto_di_fine_vita() -> String:
	# Nelle run delle prime stelle il prodotto dell'ultimo strato aperto all'inizio della run (R-COS-1630).
	var stadio := AlberoDegliElementi.stadio_delle_prime_stelle(albero)
	if classe == Classi.PRIME_STELLE and stadio > 0:
		return AlberoDegliElementi.elemento_dell_avviso(stadio)
	return R.GENERATORI[ultimo_della_catena()]["produce"]


## La soglia dell'avviso di fine vita: R.SOGLIA_FINE_VITA, e nelle run delle prime stelle quella del loro strato
## (R-COS-1635).
func soglia_di_fine_vita() -> float:
	var stadio := AlberoDegliElementi.stadio_delle_prime_stelle(albero)
	if classe == Classi.PRIME_STELLE and stadio > 0:
		return AlberoDegliElementi.soglia_dell_avviso(stadio)
	return R.SOGLIA_FINE_VITA


## Quanto cresce al secondo il prodotto della fine vita: la produzione dell'ultimo generatore; nelle run delle prime
## stelle tutto cio che fa il loro elemento dell'avviso, che puo venire da piu generatori (R-COS-1630).
func produzione_verso_la_fine() -> NumeroGrande:
	if classe == Classi.PRIME_STELLE:
		return produzione_al_secondo_di(prodotto_di_fine_vita())
	return produzione_al_secondo(ultimo_della_catena())


## Gli altri elementi del generatore k, per la classe della run: quelli della fusione dell'elio
## dell'intermedia sono suoi (R-COS-526), gli altri quelli delle massicce (R-COS-519).
func in_piu(k: int) -> Dictionary:
	return Classi.profilo(classe)["in_piu"].get(k, dati_del_generatore(k)["in_piu"])


## Il carbonio prodotto dopo l'avviso di fine vita, che paga la cattura lenta: quello di prima resta nel
## nucleo (R-COS-216). Zero prima dell'avviso.
func carbonio_dopo_l_avviso() -> NumeroGrande:
	var carbonio := quantita_prodotta("carbonio")
	if carbonio.minore_di(R.SOGLIA_FINE_VITA):
		return NumeroGrande.zero()
	return carbonio.meno(R.SOGLIA_FINE_VITA)


## Di quanto e cresciuto il nucleo dell'intermedia dall'avviso, come frazione: 0,075 alla chiusura
## (R-COS-652). Zero prima dell'avviso e per le altre classi.
func crescita_del_nucleo() -> float:
	if Classi.finale(classe) != Classi.CATTURA_LENTA or not avviso:
		return 0.0
	return maxf(quantita_prodotta("carbonio").a_float() / R.SOGLIA_FINE_VITA - 1.0, 0.0)


## Di quanto cresce il nucleo dell'intermedia dall'avviso alla chiusura, in percento: 7,5 (R-COS-652). L'avviso di
## fine vita lo scrive accanto alla crescita.
static func percento_della_chiusura() -> float:
	return (CL.CHIUSURA - 1.0) * 100.0


## Il prodotto della fine vita a cui gli automatismi fermano o resettano la stella: l'avviso per le
## massicce, la chiusura per l'intermedia, 1,075 volte l'avviso (R-COS-555, R-COS-2270, R-COS-652).
func punto_di_fine() -> float:
	if Classi.finale(classe) == Classi.CATTURA_LENTA:
		return R.SOGLIA_FINE_VITA * CL.CHIUSURA
	return soglia_di_fine_vita()


## Vero quando la stella e arrivata al punto in cui gli automatismi la fermano o la resettano: l'avviso per le
## massicce, la chiusura per l'intermedia. Chi gioca puo continuare (R-COS-228).
func arrivata_alla_fine() -> bool:
	# La run del Sole si chiude da sola nello stesso punto in cui la puo chiudere il giocatore (R-COS-612).
	if e_la_run_del_sole:
		return puo_fare_reset()
	if not avviso:
		return false
	if Classi.finale(classe) != Classi.CATTURA_LENTA:
		return true
	return quantita_prodotta("carbonio").almeno(punto_di_fine() * (1.0 - R.TOLLERANZA_DELLE_SOGLIE))


## La nana bianca che l'intermedia lascerebbe adesso (R-COS-253, R-COS-527): quella di ossigeno, neon e
## magnesio se il carbonio della run e almeno 1,9 volte quello dell'avviso, rara per condizione; se no
## quella di carbonio e ossigeno.
func nana_bianca() -> String:
	if quantita_prodotta("carbonio").almeno(R.SOGLIA_FINE_VITA * CL.SOGLIA_DELLA_NANA_RARA * (1.0 - R.TOLLERANZA_DELLE_SOGLIE)):
		return "Nana bianca di ossigeno, neon e magnesio"
	return "Nana bianca di carbonio e ossigeno"


## Rilegge i livelli della tavola e ricalcola gli effetti delle righe. Si chiama all'inizio di ogni
## run e quando si carica una partita: i livelli salgono solo al reset.
## Gli elementi gia nella Tavola servono alla riga del neon, che vuole lo stronzio (R-COS-177).
func aggiorna_righe() -> void:
	var livelli_della_tavola := {}
	for elemento in RigheDellaTavola.elementi_da_leggere():
		livelli_della_tavola[elemento] = Tavola.livello_di(self, elemento)
	# Oro e platino contano le copie (R-COS-165): Tavola.livello_di lo sa. Le righe del capitolo 3 aspettano la loro
	# kilonova (R-COS-681 e le altre).
	effetti_tavola = RigheDellaTavola.effetti(livelli_della_tavola, elementi_totali.keys(), false, banco.kilonove_totali)


## Le quote delle righe sugli elementi in piu delle fusioni, per la classe della run: quelle di ogni classe e,
## nella stella di massa intermedia, anche le sue (R-COS-172, R-COS-198). Si sommano (R-GEN-239).
func _quota_nella_run() -> Dictionary:
	var quota: Dictionary = effetti_tavola.get("quota_nella_run", {})
	if Classi.finale(classe) != Classi.CATTURA_LENTA:
		return quota
	var somma := quota.duplicate()
	var dell_intermedia: Dictionary = effetti_tavola.get("quota_nella_run_intermedia", {})
	for elemento in dell_intermedia:
		somma[elemento] = somma.get(elemento, 1.0) + dell_intermedia[elemento] - 1.0
	return somma


## Cio che la cattura lenta da al secondo al suo livello, con le righe della tavola e le porte aperte.
## Dopo l'avviso la stella va piu piano (velocita_della_stella): la cattura lenta, che si apre li, esce al secondo
## per la velocita, come nel simulatore. CL.produzione resta senza velocita: e la regola della sacca, uguale sempre.
func uscita_della_cattura_lenta() -> Dictionary:
	var uscita := CL.produzione(livelli[CL.INDICE], effetti_tavola.get("cattura_lenta", {}))
	var velocita := velocita_della_stella()
	if velocita != 1.0:
		for e in uscita:
			uscita[e] *= velocita
	return uscita


## Quanto va veloce la stella adesso (A-COS-090): dopo l'avviso la stella di massa intermedia va piu piano, e ogni sua
## produzione al secondo e per CL.VELOCITA_DELLA_FASE_LUNGA; prima dell'avviso, e nelle altre classi, 1. Come nel
## simulatore vale per tutto cio che si conta in secondi di produzione (i generatori, la cattura lenta, i Grumi, la
## Pioggia di gas), anche offline, dove si moltiplica con il fattore offline; non cambia ogni quanto
## arrivano gli eventi, che non sono produzione.
func velocita_della_stella() -> float:
	if avviso and Classi.finale(classe) == Classi.CATTURA_LENTA:
		return CL.VELOCITA_DELLA_FASE_LUNGA
	return 1.0


# ---------- l'innesco ----------

## Un tap sulla stella. Durante l'innesco da idrogeno; alla soglia la stella si accende. Il nodo
## Innesco rapido raddoppia l'idrogeno di ogni tap a ogni livello. Il primo tap chiude il momento
## del reset: la run nuova e partita. Sulla stella accesa il tocco passa ai nodi del Tocco.
func tocca(quanti_tap: float = 1.0) -> void:
	if nube_piccola != null:
		nube_piccola.tocca(quanti_tap * albero.idrogeno_per_tap(R.IDROGENO_PER_TAP))
		return
	if fase != Fase.INNESCO:
		tocca_stella_accesa(Tocco.STELLA)
		return
	# Se il giocatore e arrivato al primo tocco senza prendere il tronco pronto (la finestra del riepilogo chiusa in un
	# altro modo), lo prende adesso, pagando 1 per nodo (R-COS-1769, R-COS-1842): la run non resta ferma (Proposta di
	# Claude).
	if not run_partita() and not tronco_da_prendere().is_empty():
		prendi_il_tronco([], true)
	al_reset = false
	chiusura_del_sole = false
	# Il primo tocco fa partire la run: prende il bonus delle Fusioni fatte fin qui (banco.gd).
	if not run_partita():
		banco.alla_partenza_della_run(self)
	_comprimi(quanti_tap * albero.idrogeno_per_tap(R.IDROGENO_PER_TAP))


## La temperatura del nucleo a cui parte la fusione dell'idrogeno, in milioni di kelvin: circa 12 milioni
## per il libro di testo OpenStax (F-GEN-134). La barra dell'innesco va fino a lei.
const TEMPERATURA_DELL_ACCENSIONE := 12.0


## La temperatura del nucleo durante l'innesco, in milioni di kelvin (R-COS-2053):
## sale in proporzione all'idrogeno compresso, da zero alla temperatura dell'accensione. Licenza: nella stella
## vera la temperatura sale con la contrazione, non con l'idrogeno raccolto. Accesa, e quella dell'accensione.
func temperatura_del_nucleo() -> float:
	if fase != Fase.INNESCO:
		return TEMPERATURA_DELL_ACCENSIONE
	return TEMPERATURA_DELL_ACCENSIONE * clampf(idrogeno_dei_tap / soglia_di_innesco(), 0.0, 1.0)


## L'idrogeno che serve all'innesco: con lo zolfo della stella dopo la nube collassa prima (R-COS-1717).
func soglia_di_innesco() -> float:
	return R.SOGLIA_DI_INNESCO * EffettiDegliElementi.fattore_dell_innesco(albero)


## L'idrogeno che entra nella nube durante l'innesco: dai tocchi o da un Grumo di gas in caduta.
## Alla soglia la stella si accende.
func _comprimi(idrogeno: float) -> void:
	idrogeno_dei_tap += idrogeno
	if idrogeno_dei_tap >= soglia_di_innesco():
		# Come nel simulatore, la run parte con l'idrogeno della soglia.
		fase = Fase.ACCESA
		secondi_all_accensione = secondi_di_run
		metallicita_all_accensione = metallicita_totale
		prodotto["idrogeno"] = NumeroGrande.da(soglia_di_innesco())
		_aggiorna_il_compagno()
		# Il disco del capitolo 5 nasce quando la stella si accende (R-COS-280, R-COS-593).
		Capitolo5.accendi_il_disco(self)
		# La run del Sole si accende: il disco guidato, il Sole e i solidi piu antichi (capitolo_6.gd).
		Capitolo6.accendi(self)
		# La riga del litio: il litio brucia con i protoni e da elio (R-COS-169, R-COS-819).
		elio_dal_litio = scorta_del_litio()
		if not elio_dal_litio.e_zero():
			scorta["elio"] = scorta.get("elio", NumeroGrande.zero()).piu(elio_dal_litio)
		stella_accesa.emit()


## La scorta d'elio che la riga del litio darebbe adesso, all'accensione (R-COS-819; scelta di design
## del 2026-11-22, Proposta): il moltiplicatore della riga meno 1, per il costo del prossimo livello
## della Fusione dell'elio. Al tetto il moltiplicatore e 2, e la scorta paga un livello intero; sotto lo
## strato 2 il moltiplicatore e 1, e la scorta e zero. Il livello del litio conta le copie (R-COS-795).
## Il costo si legge con i livelli di partenza dell'Arricchimento chimico, quindi la scorta resta la
## stessa parte di un livello in ogni run.
func scorta_del_litio() -> NumeroGrande:
	var m := RigheDellaTavola.moltiplicatore(Tavola.livello_di(self, "litio"))
	return costo(FUSIONE_DELL_ELIO, 1).per(m - 1.0)


## Tenere premuto la stella: 4 tap al secondo (R-COS-211). Durante l'innesco i tap si sommano anche a
## meta; sulla stella accesa contano solo i tocchi interi, uno per uno, perche ogni tocco e un colpo.
## "dove" dice, con la stella accesa, se il dito tiene premuto il gas attorno o la stella (Tocco.GAS,
## Tocco.STELLA).
func tieni_premuto(secondi: float, dove: String = Tocco.STELLA) -> void:
	if fase == Fase.INNESCO:
		tocca(secondi * R.TAP_AL_SECONDO)
		return
	for i in tocco.tocchi_da_tenere(secondi, R.TAP_AL_SECONDO):
		tocca_stella_accesa(dove)


## Un tocco sulla stella accesa (Proposta). Senza i nodi del Tocco non da niente (R-COS-791).
## Con la Pioggia di gas, nello spazio, da l'idrogeno di qualche secondo di produzione; sulla stella non fa niente,
## la scalda lo swipe (scorri_la_stella). Restituisce l'esito di Tocco.tocca, con in piu "idrogeno" (NumeroGrande).
func tocca_stella_accesa(dove: String = Tocco.STELLA) -> Dictionary:
	# Nella run del Sole il Sole non fonde niente (R-COS-607): il tocco non da niente, come nel simulatore.
	if fase != Fase.ACCESA or stella_ferma() or e_la_run_del_sole:
		return {}
	var esito := tocco.tocca(albero, dove)
	var s_gas: float = esito["secondi_di_gas"]
	if s_gas > 0.0:
		var idrogeno := produzione_al_secondo_di("idrogeno").per(s_gas)
		_aggiungi("idrogeno", idrogeno)
		esito["idrogeno"] = idrogeno
	if s_gas > 0.0:
		stella_toccata.emit(esito)
	return esito


## Vero se la stella di adesso si puo scaldare con lo swipe: accesa, non ferma all'avviso, non il Sole (R-COS-607).
func si_scalda() -> bool:
	return fase == Fase.ACCESA and not stella_ferma() and not e_la_run_del_sole and albero.livello("tocco_calore") > 0


## Il dito ha percorso "radianti" lungo il bordo della stella accesa (Tocco.scorri): scalda il nucleo. Vuoto quando la
## stella non si puo scaldare.
func scorri_la_stella(radianti: float) -> Dictionary:
	if not si_scalda():
		return {}
	var esito := tocco.scorri(albero, radianti)
	if esito["swipe"] > 0:
		stella_toccata.emit(esito)
	return esito


# ---------- gli elementi ----------

func quantita_prodotta(elemento: String) -> NumeroGrande:
	return prodotto.get(elemento, NumeroGrande.zero())


## Quanto di un elemento si puo ancora spendere: il prodotto piu la scorta, meno lo speso.
## Per l'intermedia il carbonio spendibile e solo quello prodotto dopo l'avviso, che paga la cattura lenta
## (R-COS-216): nessun altro suo generatore si paga con il carbonio. Come nel simulatore, la scorta non lo paga.
func disponibile(elemento: String) -> NumeroGrande:
	if elemento == "carbonio" and Classi.finale(classe) == Classi.CATTURA_LENTA:
		return carbonio_dopo_l_avviso().meno(speso.get("carbonio", NumeroGrande.zero()))
	# L'idrogeno che prende il compagno non paga i generatori (R-COS-563); la scorta resta tutta alla stella.
	var prodotta := quantita_prodotta(elemento)
	if elemento == "idrogeno":
		prodotta = prodotta.per(idrogeno_libero())
	return prodotta.piu(scorta.get(elemento, NumeroGrande.zero())).meno(speso.get(elemento, NumeroGrande.zero()))


func _aggiungi(elemento: String, quanto: NumeroGrande) -> void:
	# La catena si blocca (R-COS-1440): la run non da un elemento chiuso nell'albero.
	if not AlberoDegliElementi.elemento_aperto(albero, elemento):
		return
	prodotto[elemento] = quantita_prodotta(elemento).piu(quanto)
	if elemento == "idrogeno":
		_aggiorna_il_compagno()


func _segna_dalle_righe(elemento: String, quanto: NumeroGrande) -> void:
	dalle_righe[elemento] = dalle_righe.get(elemento, NumeroGrande.zero()).piu(quanto)


## Gli elementi che la run ha prodotto, in ordine di numero di protoni.
func elementi_della_run() -> Array:
	var risultato := []
	for elemento in R.elementi_in_ordine():
		if prodotto.has(elemento):
			risultato.append(elemento)
	return risultato


# ---------- i generatori ----------

## Una fusione si accende solo quando quella prima di lei e accesa (R-COS-522).
## La cattura lenta si apre all'avviso di fine vita dell'intermedia (R-COS-214); un generatore che la classe
## non ha non si accende mai.
func generatore_acceso(k: int) -> bool:
	if fase != Fase.ACCESA or stella_ferma():
		return false
	if k == CL.INDICE:
		return avviso and Classi.finale(classe) == Classi.CATTURA_LENTA
	if k >= fusioni():
		return false
	return k < 2 or livelli[generatore_prima_di(k)] > 0


## Il generatore che viene prima del generatore k, quello che gli da il combustibile: per una fusione la fusione
## prima; per la cattura lenta la fusione dell'elio, che le da il carbonio. La riga del generatore k si vede quando
## quello prima ha un livello.
static func generatore_prima_di(k: int) -> int:
	return FUSIONE_DELL_ELIO if k == CL.INDICE else k - 1


## Produzione al secondo: base x livelli, raddoppiata ogni 25 livelli, per la produzione della classe
## (R-COS-363: la molto massiccia produce il doppio). L'accrescimento ha in piu il
## bonus dell'album Destini stellari (R-COS-539), che vale 1 nella prima run. Le fusioni hanno il bonus
## del calore del nucleo, con il nodo Compressione del nucleo: "con_calore" falso lo lascia fuori, per
## avanza, che usa il calore medio del passo.
func produzione_al_secondo(k: int, con_calore: bool = true) -> NumeroGrande:
	if k == CL.INDICE:
		# La cattura lenta non ha un prodotto solo: qui la somma dei suoi elementi, senza il calore del nucleo.
		var somma := 0.0
		var uscita := uscita_della_cattura_lenta()
		for e in uscita:
			somma += uscita[e]
		return NumeroGrande.da(somma)
	var g: Dictionary = R.GENERATORI[k]
	var raddoppi := livelli[k] / R.LIVELLI_PER_RADDOPPIO
	var produzione := _potenza_intera(R.FATTORE_DI_RADDOPPIO, raddoppi).per(
		g["produzione_base"] * Classi.profilo(classe)["produzione"] * livelli[k])
	if k == 0:
		produzione = produzione.per(BonusDegliEventi.accrescimento(self))
	# I bonus per sempre sulla fusione: le voci degli eventi (Brillamento, Berillio-8) e il gruppo di risorse, sommati.
	var piu := BonusDegliEventi.sulla_fusione(self, k) + achievement.bonus_del_gruppo(k)
	if piu > 0.0:
		produzione = produzione.per(1.0 + piu)
	if k == 1:
		# Il ciclo CNO accelera solo la fusione dell'idrogeno (R-COS-317).
		produzione = produzione.per(albero.fattore_cno())
	if k >= 1 and con_calore:
		produzione = produzione.per(tocco.fattore_del_calore(albero))
	# Il bonus delle Fusioni con una galassia nana: tutti i generatori della stella, non la cattura lenta, come nel
	# simulatore (R-COS-2310, R-COS-917).
	var fusioni := banco.fattore_delle_fusioni()
	if fusioni != 1.0:
		produzione = produzione.per(fusioni)
	# Dopo l'avviso dell'intermedia la stella va piu piano (A-COS-090). La cattura lenta, qui sopra, ha gia la sua.
	var velocita := velocita_della_stella()
	if velocita != 1.0:
		produzione = produzione.per(velocita)
	return produzione


## Tutti gli elementi che il generatore k produce al secondo, in ordine: prima il prodotto della
## catena, poi gli altri elementi della fusione (R-COS-519), con le righe di Quota della tavola gia
## applicate (R-COS-535). E una lista di coppie [elemento, quanto al secondo]: la vista la mostra
## nella riga del generatore senza rifare i conti (R-GEN-327).
## La cattura lenta da i suoi cinque elementi, dal piu abbondante: con i livelli il primo passa dallo stronzio
## al piombo (R-COS-525), e la riga del generatore lo mostra davanti.
func produzione_degli_elementi(k: int) -> Array:
	if k == CL.INDICE:
		var uscita := uscita_della_cattura_lenta()
		var coppie := []
		for e in uscita:
			coppie.append([e, NumeroGrande.da(uscita[e])])
		coppie.sort_custom(func(a, b): return a[1].a_float() > b[1].a_float())
		return coppie
	var g: Dictionary = R.GENERATORI[k]
	var al_secondo := produzione_al_secondo(k)
	var quota := _quota_nella_run()
	var risultato := [[g["produce"], al_secondo]]
	var altri := in_piu(k)
	for elemento in altri:
		# Un elemento chiuso nell'albero non esce (R-COS-1440).
		if AlberoDegliElementi.elemento_aperto(albero, elemento):
			risultato.append([elemento, al_secondo.per(altri[elemento] * quota.get(elemento, 1.0))])
	return risultato


## Se il generatore k fa quell'elemento: la stessa risposta di produzione_degli_elementi, senza contare quanto ne fa.
func fa_l_elemento(k: int, elemento: String) -> bool:
	if k == CL.INDICE:
		return uscita_della_cattura_lenta().has(elemento)
	return R.GENERATORI[k]["produce"] == elemento \
		or (in_piu(k).has(elemento) and AlberoDegliElementi.elemento_aperto(albero, elemento))


## Quanto si produce al secondo di ogni elemento, sommando tutti i generatori accesi: {elemento: quanto}, senza quelli
## che nessuno fa. Un giro solo sui generatori: chi li mostra tutti, come l'elenco degli elementi, parte da qui e non li
## chiede uno per uno.
func produzioni_al_secondo() -> Dictionary:
	var somme := {}
	for k in generatori():
		if livelli[k] == 0:
			continue
		for coppia in produzione_degli_elementi(k):
			somme[coppia[0]] = coppia[1].piu(somme[coppia[0]]) if somme.has(coppia[0]) else coppia[1]
	return somme


## Lo stesso per un elemento solo, saltando i generatori che non lo fanno.
func produzione_al_secondo_di(elemento: String) -> NumeroGrande:
	var somma := NumeroGrande.zero()
	for k in generatori():
		if livelli[k] == 0 or not fa_l_elemento(k, elemento):
			continue
		for coppia in produzione_degli_elementi(k):
			if coppia[0] == elemento:
				somma = somma.piu(coppia[1])
	return somma


## Quanto costano i prossimi "quanti" livelli: costo base x crescita^livelli, sommato sui livelli.
## La somma di una serie geometrica: c x (r^n - 1) / (r - 1), senza contare un livello alla volta.
func costo(k: int, quanti: int = 1) -> NumeroGrande:
	var g: Dictionary = dati_del_generatore(k)
	var r: float = g["crescita"]
	var primo := _potenza_intera(r, livelli[k]).per(g["costo_base"])
	return primo.per(_potenza_intera(r, quanti).meno(1).diviso(r - 1.0))


## Quanti livelli si possono comprare adesso, al massimo: si inverte la somma della serie.
func quanti_al_massimo(k: int) -> int:
	if not generatore_acceso(k):
		return 0
	var g: Dictionary = dati_del_generatore(k)
	var r: float = g["crescita"]
	var soldi := disponibile(g["paga"])
	var primo := costo(k, 1)
	if soldi.minore_di(primo):
		return 0
	# soldi >= primo x (r^n - 1) / (r - 1)  =>  n <= log(1 + soldi x (r - 1) / primo) / log(r)
	var x := soldi.per(r - 1.0).diviso(primo).piu(1)
	var n := floori(x.log10() / (log(r) / NumeroGrande.LOG_DI_10))
	# Il logaritmo puo sbagliare di un'unita per arrotondamento: si controlla con il costo vero.
	while n > 0 and soldi.minore_di(costo(k, n)):
		n -= 1
	while soldi.almeno(costo(k, n + 1)):
		n += 1
	return n


func puo_comprare(k: int, quanti: int) -> bool:
	if quanti <= 0 or not generatore_acceso(k):
		return false
	# Acceso, il Sole della run del Sole non ha generatori da comprare (R-COS-607).
	if e_la_run_del_sole and fase == Fase.ACCESA:
		return false
	var g: Dictionary = dati_del_generatore(k)
	return disponibile(g["paga"]).almeno(costo(k, quanti))


## Fra quanti secondi il disponibile paghera i prossimi "quanti" livelli, con la produzione di adesso
## dell'elemento che paga (R-COS-834): il costo meno il disponibile, diviso quanto se ne produce al
## secondo. E una stima: comprare altro la cambia. Zero se basta gia; INF se quell'elemento non si produce.
func secondi_per_pagare(k: int, quanti: int) -> float:
	var g: Dictionary = dati_del_generatore(k)
	var prezzo := costo(k, maxi(quanti, 1))
	var soldi := disponibile(g["paga"])
	if soldi.almeno(prezzo):
		return 0.0
	var al_secondo := produzione_al_secondo_di(g["paga"])
	if g["paga"] == "idrogeno":
		al_secondo = al_secondo.per(idrogeno_libero())
	if al_secondo.e_zero():
		return INF
	return prezzo.meno(soldi).diviso(al_secondo).a_float()


## Compra "quanti" livelli del generatore k. Restituisce falso se non bastano gli elementi.
func compra(k: int, quanti: int = 1) -> bool:
	if not puo_comprare(k, quanti):
		return false
	var g: Dictionary = dati_del_generatore(k)
	var prezzo := costo(k, quanti)
	speso[g["paga"]] = speso.get(g["paga"], NumeroGrande.zero()).piu(prezzo)
	speso_dal_generatore[k] = speso_dal_generatore[k].piu(prezzo)
	livelli[k] += quanti
	return true


# ---------- il tempo ----------

## Passano "secondi" di run; se la stella e accesa, produce. Esatto per qualunque durata, perche
## tra due acquisti la produzione non cambia: la produzione non consuma il combustibile, lo
## consumano gli acquisti. Il calore del nucleo invece scende col tempo: le fusioni usano il suo
## fattore medio sul passo, che e esatto anche lui (Tocco.fattore_medio_del_calore).
## Compra "quanti" livelli di una zona del disco (R-COS-593), con la polvere del disco.
func compra_zona(zona: String, quanti: int = 1) -> bool:
	if e_la_run_del_sole:
		return fase == Fase.ACCESA and run_del_sole.compra(zona, quanti)
	return fase == Fase.ACCESA and disco.compra(zona, quanti)


func avanza(secondi: float) -> void:
	if secondi <= 0.0:
		return
	if nube_piccola != null:
		_avanza_la_nube_piccola(secondi)
		return
	# La run del Sole, accesa: conta solo il disco guidato (R-COS-607), senza produzione della stella e senza avviso.
	if e_la_run_del_sole and fase == Fase.ACCESA:
		Capitolo6.avanza(self, secondi)
		secondi_di_run += secondi
		return
	# Il disco va avanti fino al reset, anche dopo l'avviso e con la stella ferma, come nel simulatore, che lo fa
	# crescere dall'accensione al reset (R-COS-593).
	if fase == Fase.ACCESA:
		disco.avanza(secondi)
	# La stella molto massiccia si ferma all'avviso (R-COS-228): se l'avviso cade dentro il passo, la stella
	# produce fino a li e poi il tempo passa senza produzione. L'intermedia all'avviso rallenta (A-COS-090): produce
	# fino a li alla velocita di prima, e il resto del passo alla velocita della fase lunga. Cosi il conto resta esatto
	# anche offline, dove un passo solo puo scavalcare l'avviso.
	if fase == Fase.ACCESA and not avviso and Classi.finale(classe) != Classi.NORMALE:
		var fino := _secondi_fino_all_avviso(secondi)
		if fino < secondi:
			_avanza_e_produci(fino)
			_segna_l_avviso()
			if Classi.finale(classe) == Classi.SPRINT:
				secondi_di_run += secondi - fino
			else:
				_avanza_e_produci(secondi - fino)
			return
	_avanza_e_produci(secondi)


## Fra quanti secondi il prodotto della fine vita arriva alla soglia dell'avviso, con la produzione di adesso
## e il calore medio del passo. INF se non si produce.
func _secondi_fino_all_avviso(secondi: float) -> float:
	var ultimo := ultimo_della_catena()
	if livelli[ultimo] == 0:
		return INF
	var al_secondo := produzione_al_secondo(ultimo, false).per(tocco.fattore_medio_del_calore(secondi, albero))
	if al_secondo.e_zero():
		return INF
	var manca := NumeroGrande.da(soglia_di_fine_vita()).meno(quantita_prodotta(prodotto_di_fine_vita()))
	return maxf(manca.diviso(al_secondo).a_float(), 0.0)


func _avanza_e_produci(secondi: float) -> void:
	secondi_di_run += secondi
	if fase != Fase.ACCESA or stella_ferma():
		return
	var calore_medio := tocco.fattore_medio_del_calore(secondi, albero)
	for k in generatori():
		if livelli[k] == 0:
			continue
		if k == CL.INDICE:
			_produci_la_cattura_lenta(secondi)
			continue
		var quanto := produzione_al_secondo(k, false).per(secondi)
		if k >= 1:
			quanto = quanto.per(calore_medio)
		_produci(k, quanto)
	tocco.avanza(secondi, albero)
	# Le voci degli album che nascono con il loro elemento: una copia a run (R-GEN-240); e le caselle
	# della Tavola degli elementi prodotti per la prima volta.
	album.dopo_la_produzione(prodotto)
	var visti := album.elementi_visti.size()
	for elemento in prodotto:
		album.elemento_nuovo(elemento)
	# Un elemento arrivato durante la run e l'ultimo cambiato della Tavola (R-COS-2358).
	if album.elementi_visti.size() != visti:
		Tavola.segna_i_cambiamenti(self)
	# L'azoto-14: l'azoto della run di intermedia alla soglia della run di riferimento (R-COS-015).
	if Classi.finale(classe) == Classi.CATTURA_LENTA 			and quantita_prodotta("azoto").almeno(DatiDegliAlbum.SOGLIA_DELL_AZOTO_14 * (1.0 - R.TOLLERANZA_DELLE_SOGLIE)):
		album.produzione_partita("Azoto-14")
	if not avviso and quantita_prodotta(prodotto_di_fine_vita()).almeno(soglia_di_fine_vita()):
		_segna_l_avviso()


## La cattura lenta produce per "secondi": tra due acquisti la sacca e costante, quindi ogni elemento cresce
## in linea retta, come nel simulatore. Il calore del nucleo non la tocca: i neutroni non vengono dalle fusioni
## che il tocco scalda.
## Le quote delle righe sulla cattura lenta (dallo stronzio all'ittrio, R-COS-182...) si segnano in dalle_righe.
func _produci_la_cattura_lenta(secondi: float) -> void:
	var uscita := uscita_della_cattura_lenta()
	var quota: Dictionary = effetti_tavola.get("cattura_lenta", {}).get("quota", {})
	# Gli elementi che danno solo le righe di Trasformazione (dal capitolo 3: il rodio, l'europio...) sono tutti delle righe.
	var trasformati: Array = effetti_tavola.get("cattura_lenta", {}).get("trasformazioni", []).map(func(t): return t[1])
	var somma := 0.0
	for e in uscita:
		var q: float = uscita[e] * secondi
		# Un elemento chiuso nell'albero non esce (R-COS-1440).
		if q > 0.0 and AlberoDegliElementi.elemento_aperto(albero, e):
			_aggiungi(e, NumeroGrande.da(q))
			somma += q
			var m: float = quota.get(e, 1.0)
			if e in trasformati:
				_segna_dalle_righe(e, NumeroGrande.da(q))
			elif m != 1.0:
				_segna_dalle_righe(e, NumeroGrande.da(q * (m - 1.0) / m))
	prodotto_dal_generatore[CL.INDICE] = prodotto_dal_generatore[CL.INDICE].piu(somma)
	# Il carbonio-13 arriva quando la cattura lenta comincia a produrre: la sua via e la produzione (R-COS-016),
	# una copia a run (R-GEN-240).
	if somma > 0.0:
		album.produzione_partita("Carbonio-13")


## L'avviso di fine vita (R-COS-228): il nucleo e tutto ferro, o per l'intermedia tutto carbonio e ossigeno.
func _segna_l_avviso() -> void:
	if avviso:
		return
	avviso = true
	secondi_all_avviso = secondi_di_run
	# Con il nodo Venti stellari, all'avviso le voci dei venti fanno il loro tentativo (R-COS-641, R-COS-766):
	# solo le classi con i venti, non l'intermedia (R-COS-363).
	if albero.livello("venti") > 0 and Classi.profilo(classe)["venti"]:
		voci_dei_venti = album.tentativi_dei_venti()
	avviso_di_fine_vita.emit()


## Il generatore k produce "quanto" del suo prodotto della catena, con gli altri elementi della sua
## fusione nel loro rapporto (R-COS-519).
func _produci(k: int, quanto: NumeroGrande) -> void:
	var g: Dictionary = R.GENERATORI[k]
	var quota := _quota_nella_run()
	_aggiungi(g["produce"], quanto)
	prodotto_dal_generatore[k] = prodotto_dal_generatore[k].piu(quanto)
	var altri := in_piu(k)
	for elemento in altri:
		# Un elemento chiuso nell'albero non esce (R-COS-1440).
		if not AlberoDegliElementi.elemento_aperto(albero, elemento):
			continue
		# Le righe di Quota della tavola alzano gli elementi in piu delle fusioni (R-COS-535).
		var base := quanto.per(altri[elemento])
		var q: float = quota.get(elemento, 1.0)
		_aggiungi(elemento, base.per(q))
		if q != 1.0:
			_segna_dalle_righe(elemento, base.per(q - 1.0))


# ---------- gli eventi a schermo (R-COS-336 - R-COS-338, R-COS-741; ricompense_degli_eventi.gd) ----------

## Le funzioni stanno in ricompense_degli_eventi.gd dal 2026-11-27, quando questo file stava per superare gli 80 KB
## (R-GEN-365, A-GEN-099, scelta di design). Qui restano con i loro nomi, perche la vista e le prove le chiamano dalla
## partita.

func condizioni_degli_eventi() -> Dictionary:
	return RicompenseDegliEventi.condizioni(self)


func avanza_eventi(secondi: float) -> Array:
	# Nella run del Sole non compaiono gli eventi della stella, come nel simulatore (lo Sciame di meteore e della 9b-10).
	if e_la_run_del_sole:
		return []
	return RicompenseDegliEventi.avanza(self, secondi)


func tocca_evento(nome: String) -> Dictionary:
	return RicompenseDegliEventi.tocca(self, nome)


func idrogeno_del_grumo() -> NumeroGrande:
	return RicompenseDegliEventi.idrogeno_del_grumo(self)


func _elemento_del_frammento(ottenuti: Array) -> String:
	return RicompenseDegliEventi.elemento_del_frammento(self, ottenuti)


# ---------- il reset (reset_della_partita.gd) ----------

## I conti del reset e la supernova stanno in reset_della_partita.gd dal 2026-11-27 (R-GEN-365, A-GEN-099, scelta di
## design). Qui restano con i loro nomi, perche la vista e le prove le chiamano dalla partita.

func fattore_di_resa() -> float:
	return ResetDellaPartita.fattore_di_resa(self)


func metallicita_della_formula() -> NumeroGrande:
	return ResetDellaPartita.metallicita_della_formula(self)


func venti_della_run() -> float:
	return ResetDellaPartita.venti_della_run(self)


func metallicita_del_reset() -> NumeroGrande:
	return ResetDellaPartita.metallicita_del_reset(self)


func filo_del_neon_acceso() -> bool:
	return ResetDellaPartita.filo_del_neon_acceso(self)


func _traguardi_della_metallicita() -> Array:
	return ResetDellaPartita.traguardi_della_metallicita(self)


## Il capitolo 3 si apre con la stella di neutroni, la nana bianca e il buco nero nell'album e la soglia di
## metallicita totale (R-COS-254, R-COS-930), dopo il capitolo 2 (R-COS-650). Si guarda al reset, dopo gli album, come
## nel simulatore, e quando si carica una partita. Una volta aperto resta aperto.
func _apri_il_capitolo_3() -> void:
	# Con l'albero degli elementi anche il suo nodo comprato (R-COS-1450).
	if not aperto_il_capitolo(3) and Classi.si_apre_il_capitolo_3(metallicita_totale.a_float(), album) \
			and AlberoDegliElementi.aperto(albero, AlberoDegliElementi.NODO_DEL_CAPITOLO_3):
		apri_il_capitolo(3)


## Il reset si puo fare quando si vuole, anche prima dell'avviso (R-COS-531), ma non prima che la
## stella sia accesa: senza stella non c'e una supernova.
func puo_fare_reset() -> bool:
	# La run del Sole si chiude solo con tutti i suoi corpi (R-COS-612).
	if e_la_run_del_sole:
		return fase == Fase.ACCESA and run_del_sole.si_puo_chiudere()
	return fase == Fase.ACCESA


## La supernova: la metallicita va nei due contatori, gli elementi della run (per il fattore di
## resa) e quelli dell'esplosione nei contatori permanenti, e la run ricomincia. Restituisce cio
## che serve al riepilogo (R-COS-738).
func fai_reset() -> Dictionary:
	# La pagina della stella di prima non vale piu; chi mostra la fine scrive la sua dopo il reset. Cosi un reset fatto da
	# solo mentre il giocatore e via non lascia la pagina di una stella vecchia (R-COS-2043).
	if not puo_fare_reset():
		return {}
	fine_della_run = {}
	# La run del Sole non finisce con un reset: si chiude (R-COS-292, capitolo_6.gd).
	var riepilogo: Dictionary = Capitolo6.chiudi(self) if e_la_run_del_sole else ResetDellaPartita.fai_reset(self)
	Automatismi.dopo_il_reset(self)
	return riepilogo


# ---------- l'albero ----------

## La metallicita spendibile dopo il reset: quella di adesso piu quanta ne darebbe il reset adesso
## (R-COS-836). Dal riepilogo del reset, quando il reset e gia fatto, e la spendibile. Anche durante la run del Sole:
## il suo reset e la chiusura, che non da metallicita (R-COS-612).
func metallicita_dopo_il_reset() -> NumeroGrande:
	if al_reset or e_la_run_del_sole:
		return metallicita_spendibile
	return metallicita_spendibile.piu(metallicita_del_reset())


## Quanta metallicita manca per il prossimo livello di un nodo: durante la run rispetto a quella dopo
## il reset (R-COS-837), dal riepilogo rispetto alla spendibile (R-COS-838). Zero se basta; -1 se il
## nodo e al massimo. "ci_sono" e metallicita_dopo_il_reset() gia calcolata, per chi chiede tanti nodi insieme
## (l'albero a schermo): il conto costa piu di tutto il resto del nodo. Sotto zero, si calcola qui.
func mancano_per_il_nodo(id: String, ci_sono: float = -1.0) -> int:
	var c := albero.costo(id)
	if c < 0:
		return -1
	if ci_sono < 0.0:
		ci_sono = metallicita_dopo_il_reset().a_float()
	return maxi(ceili(float(c) - ci_sono - 1e-9), 0)


## Si puo comprare il prossimo livello di un nodo: al reset, con abbastanza metallicita spendibile,
## e se il nodo non e al massimo.
func puo_comprare_nodo(id: String) -> bool:
	var c := albero.costo(id)
	# Il tronco pronto si compra per primo (R-COS-1842): finche c'e un nodo da prendere, gli altri non si comprano.
	return al_reset and c > 0 and metallicita_spendibile.almeno(c) and nodo_aperto(id) and nodo_visibile(id) \
		and not chiusura_del_sole and albero.pronti.is_empty()


## Vero se il nodo si vede nell'albero degli elementi (R-COS-1442): quando il suo genitore e aperto, e non prima del suo
## capitolo. Per il capitolo 2 basta la sua soglia di metallicita totale, come per comprare (AlberoDegliElementi.requisiti).
func nodo_visibile(id: String) -> bool:
	return AlberoDegliElementi.visibile(self, id)


## Vero se il nodo ha tutti i requisiti dell'albero oltre al costo (R-COS-1449, R-COS-1450): il genitore e gli altri nodi
## che chiede aperti, la metallicita totale, il capitolo, e i requisiti della partita (le kilonove, le porte, il resto al
## posto, gli elementi prodotti, le voci, il censimento).
func nodo_aperto(id: String) -> bool:
	return AlberoDegliElementi.comprabile(self, id)


## Vero se il nodo mostra il suo nome: aperto, o con tutti i requisiti; prima e un punto di domanda (R-COS-1443).
func nodo_noto(id: String) -> bool:
	return AlberoDegliElementi.noto(self, id)


## I requisiti del nodo, ognuno con la sua spunta (R-COS-1443): [[testo, vero se c'e]].
func requisiti_del_nodo(id: String) -> Array:
	return AlberoDegliElementi.requisiti(self, id)


## I nodi del tronco pronti, che aspettano il tocco del giocatore nel riepilogo del reset (R-COS-1677). Finche ci sono,
## Nuova stella e spenta (scelta di design "Nuova stella spenta", con il motivo "Il tocco non si salta").
func tronco_da_prendere() -> Array:
	return albero.pronti.duplicate()


## Quanto costa prendere il tronco (R-COS-1841): 1 di metallicita per nodo. Con "ids" il costo di quei nodi, senza quello
## di tutti i pronti.
func costo_del_tronco(ids: Array = []) -> int:
	return AlberoDegliElementi.costo_del_tronco(albero.pronti.filter(func(id): return ids.is_empty() or id in ids))


## Vero se la metallicita spendibile basta a prendere il tronco (R-COS-1841): il bottone Prendi si accende solo allora.
## Il tronco si paga per primo (R-COS-1842), quindi basta quasi sempre: la run 1 ne da 2 e l'ossigeno ne costa 1.
func puo_prendere_il_tronco(ids: Array = []) -> bool:
	return al_reset and not tronco_da_prendere().is_empty() and metallicita_spendibile.almeno(costo_del_tronco(ids))


## Il tocco nel riepilogo (R-COS-1677, R-COS-1841): i nodi del tronco pronti si aprono pagando 1 di metallicita spendibile
## per nodo. Con "ids" prende solo quelli, senza tutti i pronti. La run nuova non e ancora partita: si prepara di nuovo,
## con lo strato aperto (i generatori che accende, la classe). Restituisce gli id presi, o niente se non c'e da pagare.
## "anche_senza_il_prezzo" e per il primo tocco e per l'innesco da solo dell'offline (R-COS-1769): se la metallicita non
## basta, prende lo stesso e paga quanto c'e, cosi un salvataggio di prima, o una partita ferma ai primi reset, non si
## blocca (Proposta di Claude).
func prendi_il_tronco(ids: Array = [], anche_senza_il_prezzo: bool = false) -> Array:
	var costo := costo_del_tronco(ids)
	if metallicita_spendibile.almeno(costo):
		metallicita_spendibile = _intera(metallicita_spendibile.meno(costo))
	elif anche_senza_il_prezzo:
		metallicita_spendibile = NumeroGrande.zero()
	else:
		return []
	var presi := AlberoDegliElementi.prendi_i_pronti(albero, ids)
	if not presi.is_empty() and not run_partita():
		_nuova_run()
	return presi


## Compra un livello di un nodo. La run nuova non e ancora partita: si prepara di nuovo, cosi parte
## gia con l'effetto del nodo (i livelli dell'Arricchimento chimico).
func compra_nodo(id: String) -> bool:
	if not puo_comprare_nodo(id):
		return false
	metallicita_spendibile = _intera(metallicita_spendibile.meno(albero.costo(id)))
	var capitolo_prima := capitolo()
	albero.aggiungi_livello(id)
	if capitolo_prima < 2 and capitolo() >= 2:
		capitolo_2_da_annunciare = true
	AlberoDegliElementi.paga_il_prezzo(self, id)
	if Albero.nodo_dell_albero(id).get("tipo", "") == "Elemento":
		elementi_accesi_di_recente.append("azoto" if id == "cno" else id)
	_nuova_run()
	# Un capitolo il cui nodo si compra al reset in cui le sue condizioni ci sono gia si apre adesso (R-COS-1644).
	ultima_apertura = AperturaDeiCapitoli.dopo_l_acquisto(self, id)
	return true


## Il nodo Reset automatico, se l'interruttore e acceso: la supernova parte da sola quando la stella arriva alla fine.
## Lo chiede la vista, che poi fa il reset e mostra il riepilogo.
## L'intermedia resetta alla chiusura (R-COS-2270, R-COS-652).
func reset_automatico_pronto() -> bool:
	return Automatismi.acceso(self, "reset_auto") and arrivata_alla_fine()


## L'acquisto automatico di cio che ha il suo automatismo (R-COS-2271): compra come il giocatore simulato
## (R-COS-752, R-COS-759). L'idrogeno prodotto si divide a meta tra accrescimento e fusione dell'idrogeno; ogni
## altro generatore usa tutto il suo elemento. Un generatore compra finche cio che ha speso piu il
## prossimo livello sta nella sua parte. Restituisce quanti livelli ha comprato.
func compra_da_solo() -> int:
	if fase != Fase.ACCESA:
		return 0
	# La run del Sole: la zona che riceve la polvere compra appena puo (R-COS-617).
	if e_la_run_del_sole:
		return run_del_sole.compra_da_solo() if Automatismi.zone(self) else 0
	# Le zone del disco: meta della polvere a ciascuna, come il giocatore simulato (R-COS-602).
	var comprati := disco.compra_da_solo() if Automatismi.zone(self) else 0
	for k in generatori():
		if not Automatismi.generatore(self, k):
			continue
		var parte := _cassa_automatica(k)
		while generatore_acceso(k) and speso_dal_generatore[k].piu(costo(k, 1)).confronta(parte) <= 0:
			if not compra(k, 1):
				break
			comprati += 1
	return comprati


## I resti delle stelle chiuse, uno per reset, dal primo (R-COS-815, R-COS-849): lo sfondo della Run
## li disegna tutti. Il resto dipende dalla classe della stella (F-COS-252): la stella massiccia lascia
## una stella di neutroni, la molto massiccia un buco nero, quella di massa intermedia una nana bianca.
func resti_delle_stelle_chiuse() -> Array:
	return resti.duplicate()


## Vero dopo la prima supernova: da li la barra ha anche l'Albero (R-GEN-332).
func primo_reset_fatto() -> bool:
	return numero_run > 1


func _aggiungi_al_totale(elemento: String, quanto: NumeroGrande) -> void:
	# La catena si blocca anche fuori dalla run (R-COS-1440): un elemento chiuso nell'albero non entra nei totali.
	if not AlberoDegliElementi.elemento_aperto(albero, elemento):
		return
	elementi_totali[elemento] = elementi_totali.get(elemento, NumeroGrande.zero()).piu(quanto)


# ---------- il tempo con gli acquisti automatici e l'offline (offline.gd) ----------

## Le funzioni stanno in offline.gd dal 2026-11-26, quando questo file stava per superare gli 80 KB (R-GEN-365,
## scelta di design). Qui restano con i loro nomi, perche la vista e le prove le chiamano dalla partita.

func _cassa_automatica(k: int) -> NumeroGrande:
	return Offline.cassa_automatica(self, k)


func _prossimo_evento(fino_alla_fine: bool) -> float:
	return Offline.prossimo_evento(self, fino_alla_fine)


func avanza_con_acquisti(secondi: float, fino_alla_fine: bool = false) -> float:
	return Offline.avanza_con_acquisti(self, secondi, fino_alla_fine)


## Le ore che contano di un'assenza che comincia adesso, con le copie della Nana rossa (R-COS-987).
func ore_offline_che_contano() -> float:
	return Offline.ore_che_contano(self)


func applica_assenza(secondi_via: float) -> Dictionary:
	return Offline.applica_assenza(self, secondi_via)


func gioca_offline(secondi: float) -> Dictionary:
	return Offline.gioca_offline(self, secondi)


# ---------- il salvataggio (partita_in_dizionario.gd) ----------

## Le funzioni stanno in partita_in_dizionario.gd dal 2026-11-27 (R-GEN-365, A-GEN-099, scelta di design).

## Tutta la partita come dizionario di numeri e testi, da scrivere in JSON.
func a_dizionario() -> Dictionary:
	return PartitaInDizionario.a_dizionario(self)


static func da_dizionario(d: Dictionary) -> Partita:
	return PartitaInDizionario.da_dizionario(d)


## La metallicita e sempre un numero intero: i guadagni sono la parte intera della formula (R-COS-359,
## R-COS-758) e i costi dei nodi sono interi. Ma NumeroGrande somma le mantisse con la virgola, e 14 - 10
## diventa 1,4 - 1,0 = 0,3999999999999999 per 10: 3,9999999999999996, che lo schermo scrive "4" ma che
## non basta a un nodo da 4. Finche il numero sta in un float esatto (sotto 10^15) si arrotonda all'intero.
static func _intera(n: NumeroGrande) -> NumeroGrande:
	var x := n.a_float()
	if absf(x) < 1e15:
		return NumeroGrande.da(roundf(x))
	return n


## base^n per un esponente intero: con il float finche il risultato ci sta, oltre con i logaritmi.
static func _potenza_intera(base: float, n: int) -> NumeroGrande:
	if n * log(base) / NumeroGrande.LOG_DI_10 < 300.0:
		return NumeroGrande.da(pow(base, n))
	return NumeroGrande.da(base).potenza(n)
