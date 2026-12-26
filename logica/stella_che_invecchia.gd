class_name StellaCheInvecchia
extends RefCounted
## La stella della Run che invecchia: in quale fase e la sua superficie, e quindi di che colore (R-COS-2097,
## R-COS-2098), e quanto e spesso adesso ogni strato e il cuore (R-COS-2100 - R-COS-2105). Solo conti: il colore lo
## da la vista (colori_degli_oggetti.gd), e il disegno anche.

## Le fasi di vita di una stella che cambia colore (R-GEN-539), nell'ordine in cui arrivano.
enum Fase {NASCITA, GIGANTE, ELIO, FINE}

## I punti di metallicita totale, all'accensione, sotto cui la stella massiccia resta azzurra fino alla fine
## (R-COS-2098).
const METALLI_PER_LA_FINE_ROSSA := 70.0
## La soglia e accesa; le prove la spengono per confrontare le due strade.
const CON_LA_SOGLIA := true

## Gli spessori sono parti del raggio dell'apertura, dal centro. Uno strato che c'e non e piu sottile di un
## ventesimo, e il cuore non piu piccolo di 0,24, perche il suo numero si legga (R-COS-2105).
const SPESSORE_MINIMO := 0.05
const CUORE_MINIMO := 0.24
## Gli spessori all'avviso di fine vita, per classe (R-COS-2101 - R-COS-2103): "cuore", e per numero di generatore
## gli strati di fusione. Lo strato dell'idrogeno (il generatore 1) non c'e: prende cio che resta, che alla fine e
## 0,19 per la massiccia, 0,42 per la molto massiccia e le prime stelle, 0,34 per l'intermedia.
const _SENZA_METALLI := {"cuore": 0.30, 2: 0.05, 3: 0.06, 4: 0.06, 5: 0.06, 6: 0.05}
const SPESSORI_FINALI := {
	Classi.MASSICCIA: {"cuore": 0.37, 2: 0.11, 3: 0.10, 4: 0.09, 5: 0.09, 6: 0.05},
	Classi.MOLTO_MASSICCIA: _SENZA_METALLI,
	Classi.PRIME_STELLE: _SENZA_METALLI,
	Classi.INTERMEDIA: {"cuore": 0.56, 2: 0.05, CatturaLenta.INDICE: 0.05},
}


## La superficie di adesso: {"classe", "fase", "verso_la_gigante"}. La fase la da la fusione piu avanzata che ha
## almeno un livello. "verso_la_gigante", da 0 a 1, e quanta strada ha fatto la stella di massa intermedia appena
## nata verso il colore da gigante: l'elio prodotto nella run sul prezzo del primo livello della fusione dell'elio.
## "con_la_soglia" accende la soglia dei metalli (R-COS-2098).
static func superficie(partita: Partita, con_la_soglia: bool = CON_LA_SOGLIA) -> Dictionary:
	var classe := partita.classe
	var fase := Fase.NASCITA
	var verso := 0.0
	var elio: bool = partita.livelli[Partita.FUSIONE_DELL_ELIO] > 0
	if partita.e_la_run_del_sole:
		# Il Sole resta arancio (R-GEN-523), il colore della gigante di massa intermedia, qualunque cosa faccia.
		fase = Fase.GIGANTE
	elif classe == Classi.MASSICCIA:
		var rossa := not con_la_soglia or partita.metallicita_all_accensione.almeno(METALLI_PER_LA_FINE_ROSSA)
		# Dopo l'elio viene il carbonio (il generatore 3): con un suo livello la stella e alla fine.
		if rossa and partita.livelli[Partita.FUSIONE_DELL_ELIO + 1] > 0:
			fase = Fase.FINE
		elif rossa and elio:
			fase = Fase.ELIO
	elif classe == Classi.INTERMEDIA:
		if partita.avviso:
			fase = Fase.FINE
		elif elio:
			fase = Fase.ELIO
		else:
			var prezzo := partita.costo(Partita.FUSIONE_DELL_ELIO, 1)
			verso = clampf(partita.quantita_prodotta("elio").diviso(prezzo).a_float(), 0.0, 1.0)
	# La molto massiccia e le prime stelle restano del colore della nascita per tutta la run (R-COS-2093).
	return {"classe": classe, "fase": fase, "verso_la_gigante": verso}


## Gli spessori di adesso: {"cuore", "strati"}, con gli strati dal fuori verso il cuore, gli stessi e nello stesso
## ordine di StratiDellaRun.stato. Insieme fanno 1, il raggio dell'apertura. Tutto cresce, tranne l'idrogeno, il primo,
## che prende cio che resta. La run del Sole non ha la stella in 3D, e qui non conta.
static func spessori(partita: Partita, visibili: Array = []) -> Dictionary:
	var finali: Dictionary = SPESSORI_FINALI.get(partita.classe, SPESSORI_FINALI[Classi.MASSICCIA])
	var della_run := partita.generatori()
	# La parte di una fusione che la run non ha va al cuore (R-COS-2100).
	var cuore_finale: float = finali["cuore"]
	for voce in finali:
		if voce is int and not voce in della_run:
			cuore_finale += finali[voce]
	var log_della_soglia := log(1.0 + partita.soglia_di_fine_vita())
	var verso_la_fine := partita.quantita_prodotta(partita.prodotto_di_fine_vita())
	var cuore := lerpf(CUORE_MINIMO, cuore_finale, _quota(partita.avviso, verso_la_fine, log_della_soglia))
	var strati := []
	var resto := 1.0 - cuore
	# Chi ha gia cercato gli strati visibili li passa: cercarli costa piu di tutto il resto di questo conto.
	for k in (StratiDellaRun.strati_visibili(partita) if visibili.is_empty() else visibili):
		# Il generatore 1 e lo strato dell'idrogeno, che prende cio che resta: gli altri hanno il loro spessore.
		if k < 2:
			continue
		var quanto := _quota(partita.avviso, partita.prodotto_dal_generatore[k], log_della_soglia)
		var spesso := lerpf(SPESSORE_MINIMO, finali[k], quanto)
		strati.append(spesso)
		resto -= spesso
	strati.push_front(resto)
	return {"cuore": cuore, "strati": strati}


## Quanta strada ha fatto uno strato dal suo spessore minimo a quello finale, da 0 a 1 (R-COS-2104): con "prodotto"
## del suo prodotto principale nella run e S la soglia di fine vita, log(1 + prodotto) / log(1 + S). All'avviso e 1
## per tutti.
static func _quota(avviso: bool, prodotto: NumeroGrande, log_della_soglia: float) -> float:
	return 1.0 if avviso else clampf(log(1.0 + prodotto.a_float()) / log_della_soglia, 0.0, 1.0)
