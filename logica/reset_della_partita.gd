class_name ResetDellaPartita
extends RefCounted
## Il reset della stella e i suoi conti: il fattore di resa, la metallicita della formula e dei venti, gli elementi
## dell'esplosione e della nebulosa planetaria, i traguardi di metallicita e la supernova (fai_reset), con il suo
## riepilogo. Sta in un file suo perche partita.gd non superi gli 80 KB (R-GEN-365, A-GEN-099, scelta di design:
## "Spazio per i capitoli"): qui le funzioni mettono "p." davanti a cio che e della partita.
##
## Sono funzioni "static", come quelle di offline.gd: non hanno uno stato loro. La partita ha le sue funzioni
## (fai_reset, fattore_di_resa, metallicita_della_formula, venti_della_run, metallicita_del_reset,
## filo_del_neon_acceso), che chiamano queste: la vista e le prove passano di li. Da qui si chiamano anche alcune
## funzioni della partita con il trattino basso davanti (_nuova_run, _aggiungi_al_totale, _segna_dalle_righe,
## _apri_il_capitolo_3, _intera): in GDScript il trattino dice "di uso interno", non chiude la funzione, e restano
## nella partita perche le usa anche la run.

const R := preload("res://logica/regole_capitolo_1.gd")
const CL := preload("res://logica/cattura_lenta.gd")


## Il fattore di resa della run (R-COS-550): l'ossigeno espulso alla massa della stella diviso
## quello alla massa piu piccola della fascia della sua classe (R-COS-553: da 13 a 25 masse solari la
## massiccia, da 25 a 40 la molto massiccia). La massa sale con la metallicita totale (R-COS-557). Una
## classe senza fascia ha fattore 1.
static func fattore_di_resa(p: Partita) -> float:
	var fascia := Classi.fascia(p.classe)
	if fascia.is_empty():
		return 1.0
	var piccola: float = fascia[0]
	var grande: float = fascia[1]
	var quota := clampf(p.metallicita_totale.a_float() / R.TOTALE_ALLA_MASSA_PIU_GRANDE, 0.0, 1.0)
	var massa := piccola + (grande - piccola) * quota
	return _ossigeno_alla_massa(massa) / _ossigeno_alla_massa(piccola)


static func _ossigeno_alla_massa(massa: float) -> float:
	var masse: Array = R.MASSE_LETTE
	var ossigeno: Array = R.OSSIGENO_ESPULSO
	if massa <= masse[0]:
		return ossigeno[0]
	for i in range(1, masse.size()):
		if massa <= masse[i]:
			# In linea retta tra le due masse lette piu vicine.
			var t: float = (massa - masse[i - 1]) / (masse[i] - masse[i - 1])
			return lerpf(ossigeno[i - 1], ossigeno[i], t)
	return ossigeno[-1]


## La metallicita della formula, con l'albero degli elementi (R-COS-1448, R-COS-1631, R-COS-1632): la radice quarta della
## somma dei metalli della run per il coefficiente dei metalli e per il fattore di resa, per la quota della classe, per
## difetto (R-COS-550; la molto massiccia rende meta, R-COS-363).
static func metallicita_della_formula(p: Partita) -> NumeroGrande:
	var metalli := AlberoDegliElementi.metalli_della_run(p)
	if metalli.e_zero():
		return NumeroGrande.zero()
	var quota: float = Classi.profilo(p.classe)["quota"]
	# Gli elementi della polvere della stella dopo alzano la quota dell'intermedia (R-COS-1719 e seguenti, R-COS-1765).
	if p.classe == Classi.INTERMEDIA:
		quota *= EffettiDegliElementi.quota_della_polvere(p.albero)
	# Esplosioni ricche e Gas riciclato: il fattore entra nella quota, prima del per difetto (A-COS-244).
	quota *= p.albero.fattore_della_resa_dei_nodi(p.metallicita_totale.a_float())
	return metalli.per(AlberoDegliElementi.COEFFICIENTE_DEI_METALLI * fattore_di_resa(p)) \
		.potenza(R.ESPONENTE_DELLA_METALLICITA).per(quota).piu(R.MARGINE).per_difetto()


## La metallicita dei venti di questa run, con i decimali (nodo Venti stellari, R-COS-312). Solo
## da stella accesa: i minuti si contano dall'accensione. "formula" e metallicita_della_formula(p), per chi l'ha gia
## contata: e il conto piu lungo, e la barra della Run lo chiede quattro volte al secondo.
static func venti_della_run(p: Partita, formula: NumeroGrande = null) -> float:
	# L'intermedia non ha i venti del nodo (R-COS-363, colonna "Venti e rotazione").
	if p.fase != Partita.Fase.ACCESA or not Classi.profilo(p.classe)["venti"]:
		return 0.0
	# La stella ferma non soffia piu: i venti contano fino all'avviso.
	var fino := p.secondi_all_avviso if p.stella_ferma() else p.secondi_di_run
	# Il cloro della stella dopo (R-COS-1716): i venti contano da un tempo prima dell'accensione, come nel simulatore.
	var inizio := p.secondi_all_accensione * EffettiDegliElementi.inizio_dei_venti(p.albero)
	if formula == null:
		formula = metallicita_della_formula(p)
	return p.albero.venti((fino - inizio) / 60.0, p.metallicita_totale.a_float(), formula.a_float())


## Quanta metallicita darebbe il reset adesso (R-COS-737): la formula piu i venti, con la parte
## intera dei venti e dei decimali rimasti dalle run prima.
static func metallicita_del_reset(p: Partita) -> NumeroGrande:
	# Con i metalli trattenuti dell'album Galassia (R-COS-585, R-COS-1309).
	var formula := metallicita_della_formula(p)
	return Capitolo4.con_i_metalli_trattenuti(
		formula.piu(floorf(p.resto_venti + venti_della_run(p, formula) + R.MARGINE)), p.metalli_trattenuti)


## Gli elementi che nascono nell'esplosione, in rapporto al ferro della run (R-COS-521), prima del
## fattore di resa. Le righe della tavola li alzano (Quota) o ne danno altri (Trasformazione: dal
## nichel il ferro, dal titanio il calcio); la Trasformazione parte da cio che la Quota ha gia alzato,
## come nel simulatore. Cio che le righe danno in piu si segna anche in dalle_righe.
static func _elementi_dell_esplosione(p: Partita, ferro: NumeroGrande) -> Dictionary:
	var quota: Dictionary = p.effetti_tavola.get("quota_al_reset", {})
	var esplosione := {}
	for elemento in R.AL_RESET:
		var base := ferro.per(R.AL_RESET[elemento])
		if base.e_zero():
			continue
		var q: float = quota.get(elemento, 1.0)
		esplosione[elemento] = base.per(q)
		if q != 1.0:
			p._segna_dalle_righe(elemento, base.per(q - 1.0))
	var in_piu := {}
	for t in p.effetti_tavola.get("trasformazioni_al_reset", []):
		var da: NumeroGrande = esplosione.get(t[0], NumeroGrande.zero())
		if da.e_zero():
			continue
		var quanto := da.per(t[2] - 1.0)
		in_piu[t[1]] = in_piu.get(t[1], NumeroGrande.zero()).piu(quanto)
		p._segna_dalle_righe(t[1], quanto)
	# La riga del neon: il filo del processo s debole, per unita di ferro della run, con le quote delle righe sul
	# filo (R-COS-177, R-COS-538). Il filo con la rotazione se la stella ha il nodo Rotazione.
	var con_la_rotazione := p.effetti_tavola.duplicate()
	con_la_rotazione["rotazione"] = p.albero.livello("rotazione") > 0 and Classi.profilo(p.classe)["rotazione"]
	var filo := RigheDellaTavola.filo_per_ferro(con_la_rotazione)
	for elemento in filo:
		var quanto := ferro.per(filo[elemento])
		in_piu[elemento] = in_piu.get(elemento, NumeroGrande.zero()).piu(quanto)
		p._segna_dalle_righe(elemento, quanto)
	for elemento in in_piu:
		esplosione[elemento] = esplosione.get(elemento, NumeroGrande.zero()).piu(in_piu[elemento])
	return esplosione


## Vero se al reset di questa stella agisce la riga del neon: una stella massiccia o molto massiccia, con la
## riga accesa. Da il Neon-22 (R-COS-017).
static func filo_del_neon_acceso(p: Partita) -> bool:
	return Classi.finale(p.classe) != Classi.CATTURA_LENTA and p.effetti_tavola.get("filo", 1.0) != 1.0


## Cio che arriva con la nebulosa planetaria dell'intermedia: il tecnezio, 0,00247 volte lo zirconio della
## cattura lenta della run, se la cattura lenta ha almeno un livello (R-COS-258, R-COS-534), con la quota della
## riga del molibdeno (R-COS-462). Nel prototipo lo zirconio della run viene solo dalla cattura lenta. E il neon
## della riga del fluoro: una parte del fluoro della run diventa neon (R-COS-176), come nel simulatore, che lo
## conta tra gli elementi della run.
static func _elementi_della_nebulosa(p: Partita) -> Dictionary:
	var nebulosa := {}
	for t in p.effetti_tavola.get("trasformazioni_intermedia", []):
		var da := p.quantita_prodotta(t[0])
		if da.e_zero():
			continue
		var quanto := da.per(t[2] - 1.0)
		nebulosa[t[1]] = nebulosa.get(t[1], NumeroGrande.zero()).piu(quanto)
		p._segna_dalle_righe(t[1], quanto)
	var zirconio := p.quantita_prodotta("zirconio")
	if p.livelli[CL.INDICE] < 1 or zirconio.e_zero():
		return nebulosa
	var q: float = p.effetti_tavola.get("quota_tecnezio", 1.0)
	var tecnezio := zirconio.per(CL.TECNEZIO_PER_ZIRCONIO)
	nebulosa["tecnezio"] = tecnezio.per(q)
	if q != 1.0:
		p._segna_dalle_righe("tecnezio", tecnezio.per(q - 1.0))
	return nebulosa


## Le voci dei traguardi di metallicita totale (R-GEN-240): la Nana rossa alla soglia del Raffreddamento del
## gas (R-COS-033), come nel simulatore, una copia (R-COS-882). Si guarda dopo che la metallicita totale e salita, e anche
## quando si carica una partita che l'ha gia passata (un salvataggio di prima della 2.2.2). Restituisce le voci
## arrivate.
static func traguardi_della_metallicita(p: Partita) -> Array:
	if p.metallicita_totale.a_float() >= Classi.SOGLIA_DEL_RAFFREDDAMENTO and p.album.copie_di("Nana rossa") == 0:
		p.album.aggiungi_copia("Nana rossa")
		return ["Nana rossa"]
	return []


## La supernova: la metallicita va nei due contatori, gli elementi della run (per il fattore di
## resa) e quelli dell'esplosione nei contatori permanenti, e la run ricomincia. Restituisce cio
## che serve al riepilogo (R-COS-738). L'ordine dei passi conta: ognuno legge cio che hanno scritto quelli prima.
static func fai_reset(p: Partita) -> Dictionary:
	if not p.puo_fare_reset():
		return {}
	var capitolo_prima := p.capitolo()
	var intermedia := Classi.finale(p.classe) == Classi.CATTURA_LENTA
	# Prima dei conti: gli eventi raccolti dal nodo appartengono alla run che si chiude (R-COS-2178).
	RicompenseDegliEventi.raccogli_al_reset(p)
	var riepilogo := _conta_la_run(p)
	var guadagno: NumeroGrande = riepilogo["metallicita_guadagnata"]
	var traguardi := _incassa_la_metallicita(p, riepilogo, guadagno)
	_conta_i_semi(p, riepilogo, intermedia)
	# I totali di prima di questa run: i semi della cattura rapida si danno piu sotto, quando si sa se e arrivata la
	# Supernova magnetorotazionale, ma si contano su questi.
	var totali_prima := p.elementi_totali.duplicate()
	var kilonova_della_run := p.banco.kilonova_in_questa_run(p)
	_incassa_gli_elementi(p, riepilogo, intermedia)
	# Il resto della classe arriva solo con il suo nodo (R-COS-1651): vale per le voci e per i resti nello sfondo.
	var resto: String = Classi.profilo(p.classe)["resto"]
	var lasciato := AlberoDegliElementi.resto_lasciato(p.albero, resto)
	var dal_reset := _assegna_le_voci(p, riepilogo, intermedia, traguardi, lasciato)
	if kilonova_della_run or riepilogo.has("elementi_della_magnetorotazionale"):
		_dai_i_semi_rapidi(p, riepilogo, totali_prima)
	_nomina_il_collasso(riepilogo, dal_reset)
	if lasciato:
		p.resti.append(resto)
	_passa_per_i_capitoli(p, riepilogo)
	_ricorda_la_durata(p)
	var scorta_dopo := _assegna_gli_achievement(p, riepilogo, guadagno)
	_segna_lo_sblocco(p, riepilogo, totali_prima)
	_prepara_lo_strato_delle_prime_stelle(p, riepilogo)
	_comincia_la_run_dopo(p, riepilogo, capitolo_prima, scorta_dopo)
	return riepilogo


## I conti della run che finisce, prima di toccare i contatori: e l'inizio del riepilogo. Tiene anche i decimali dei
## venti rimasti per la run dopo.
static func _conta_la_run(p: Partita) -> Dictionary:
	var fattore := fattore_di_resa(p)
	var formula := metallicita_della_formula(p)
	var venti := venti_della_run(p, formula)
	var venti_interi := floorf(p.resto_venti + venti + R.MARGINE)
	p.resto_venti = maxf(0.0, p.resto_venti + venti - venti_interi)
	# I metalli trattenuti dell'album Galassia moltiplicano formula e venti, per difetto (R-COS-585).
	var guadagno := Capitolo4.con_i_metalli_trattenuti(formula.piu(venti_interi), p.metalli_trattenuti)
	var ferro := p.quantita_prodotta("ferro")
	var fine_vita := p.prodotto_di_fine_vita()
	var intermedia := Classi.finale(p.classe) == Classi.CATTURA_LENTA
	# L'azoto della Rotazione: dal carbonio della run, con la metallicita totale di prima del reset. Solo
	# nelle classi con la rotazione, non nell'intermedia (R-COS-363).
	var azoto := 0.0
	if Classi.profilo(p.classe)["rotazione"]:
		azoto = p.albero.azoto(p.quantita_prodotta("carbonio").a_float(), p.metallicita_totale.a_float())
	# Al reset delle massicce arrivano gli elementi dell'esplosione (R-COS-521); a quello dell'intermedia il
	# tecnezio, se la cattura lenta e partita (R-COS-258, R-COS-534).
	var esplosione := _elementi_della_nebulosa(p) if intermedia else _elementi_dell_esplosione(p, ferro)
	# La catena si blocca (R-COS-1440): gli elementi chiusi nell'albero non escono, nemmeno nel riepilogo.
	esplosione = AlberoDegliElementi.solo_aperti(p.albero, esplosione)
	for elemento in esplosione:
		esplosione[elemento] = esplosione[elemento].per(fattore)
	var della_run := {}
	for elemento in p.prodotto:
		della_run[elemento] = p.quantita_prodotta(elemento).per(fattore)
	# Cio che le righe hanno dato in piu, per il riepilogo: anche questo con il fattore di resa.
	var righe_della_run := {}
	for elemento in p.dalle_righe:
		righe_della_run[elemento] = p.dalle_righe[elemento].per(fattore)
	if azoto > 0.0 and AlberoDegliElementi.elemento_aperto(p.albero, "azoto"):
		della_run["azoto"] = NumeroGrande.da(azoto).per(fattore)
	return {
		"nome": p.nome_del_reset(),
		"classe": p.classe,
		"numero_run": p.numero_run,
		"minuti": p.secondi_di_run / 60.0,
		"ferro": ferro,
		# Il prodotto della fine vita, che fa la metallicita: il ferro per le massicce, il carbonio per l'intermedia.
		"elemento_della_fine": fine_vita,
		"prodotto_della_fine": p.quantita_prodotta(fine_vita),
		"fattore_di_resa": fattore,
		"metallicita_guadagnata": guadagno,
		"metallicita_dei_venti": venti_interi,
		"metalli_trattenuti": p.metalli_trattenuti,
		"totale_prima": p.metallicita_totale,
		"spendibile_prima": p.metallicita_spendibile,
		"elementi_della_run": della_run,
		"elementi_dell_esplosione": esplosione,
		"dalle_righe": righe_della_run,
		# Il compagno della run e le sue novae (R-COS-563, R-COS-564), per il riepilogo.
		"compagno": p.compagno.resto if p.quota_del_compagno() > 0.0 else "",
		"novae": p.compagno.novae_della_run,
		"litio_delle_novae": p.compagno.litio_della_run,
	}


## La metallicita guadagnata e il pacchetto della Ia entrano nei due contatori. Restituisce le voci dei traguardi.
static func _incassa_la_metallicita(p: Partita, riepilogo: Dictionary, guadagno: NumeroGrande) -> Array:
	p.metallicita_totale = Partita._intera(p.metallicita_totale.piu(guadagno))
	p.metallicita_spendibile = Partita._intera(p.metallicita_spendibile.piu(guadagno))
	# Il pacchetto della Ia fatta al banco a run partita entra adesso (banco.gd), con la ricetta della run.
	riepilogo["ricetta"] = p.banco.ultima_ricetta if p.banco.fatte_in_questa_run(p) > 0 else ""
	riepilogo["pacchetto_della_ia"] = p.banco.pacchetto_al_reset()
	if riepilogo["pacchetto_della_ia"] > 0:
		p.metallicita_totale = Partita._intera(p.metallicita_totale.piu(riepilogo["pacchetto_della_ia"]))
		p.metallicita_spendibile = Partita._intera(p.metallicita_spendibile.piu(riepilogo["pacchetto_della_ia"]))
	return traguardi_della_metallicita(p)


static func _conta_i_semi(p: Partita, riepilogo: Dictionary, intermedia: bool) -> void:
	# I semi della stella dopo (R-COS-1713, R-COS-1758): la cattura lenta dell'intermedia, se e partita, e la riga del
	# neon della stella massiccia partono con una parte di quanto la partita ha gia prodotto dei semi aperti. Si contano
	# sui totali di prima della run, senza il fattore di resa, e solo gli elementi aperti, come nel simulatore.
	riepilogo["semi"] = AlberoDegliElementi.solo_aperti(p.albero, EffettiDegliElementi.semi(p.albero, p.elementi_totali,
		intermedia and p.livelli[CL.INDICE] >= 1, not intermedia and filo_del_neon_acceso(p)))


## Gli elementi della run, dell'esplosione e dei semi nei contatori permanenti, e cio che arriva con loro.
static func _incassa_gli_elementi(p: Partita, riepilogo: Dictionary, intermedia: bool) -> void:
	for elemento in riepilogo["elementi_della_run"]:
		p._aggiungi_al_totale(elemento, riepilogo["elementi_della_run"][elemento])
	for elemento in riepilogo["elementi_dell_esplosione"]:
		p._aggiungi_al_totale(elemento, riepilogo["elementi_dell_esplosione"][elemento])
	for elemento in riepilogo["semi"]:
		p._aggiungi_al_totale(elemento, riepilogo["semi"][elemento])
	# La cattura lenta della galassia, dalla prima run che parte a capitolo 4 aperto, se la run non e di intermedia
	# (R-COS-728, R-COS-1308): senza il fattore di resa, con le porte dell'inizio della run.
	if p.aperto_il_capitolo(4) and not intermedia:
		# La catena si blocca anche fuori dalla run (R-COS-1645): gli elementi chiusi non arrivano.
		riepilogo["galassia"] = AlberoDegliElementi.solo_aperti(p.albero,
			Capitolo4.cattura_lenta_della_galassia(p.effetti_tavola.get("porte", [])))
		for elemento in riepilogo["galassia"]:
			p._aggiungi_al_totale(elemento, riepilogo["galassia"][elemento])
	# Dopo la run del Sole la pagina fissa decade per i secondi di questa run (pagina_fissa.gd, R-COS-721): non e produzione
	# della stella, e non ha il fattore di resa. L'eta del Sistema Solare avanza con la scala del tempo (R-COS-962).
	var decadimento := PaginaFissa.al_reset(p, p.secondi_di_run)
	if not decadimento.is_empty():
		riepilogo["decadimento"] = decadimento
		riepilogo["eta_della_pagina"] = p.eta_della_pagina
	# Le caselle della Tavola degli elementi arrivati con il reset (l'esplosione, l'azoto): entrano nel turno
	# di questa run, prima che l'album lo chiuda.
	for elemento in p.elementi_totali:
		p.album.elemento_nuovo(elemento)


## Le voci degli album che il reset da. "lasciato" dice se il nodo del resto della classe e aperto. Restituisce quelle
## di album.al_reset.
static func _assegna_le_voci(p: Partita, riepilogo: Dictionary, intermedia: bool, traguardi: Array, lasciato: bool) -> Array:
	# Le voci dell'intermedia che arrivano al reset per una condizione della run: la nana bianca, quella rara se il
	# nucleo e cresciuto abbastanza (R-COS-253); il tecnezio-99 se la cattura lenta e partita (R-COS-258). Il
	# carbonio-13 e gia arrivato durante la run, con la produzione della cattura lenta (R-COS-016).
	var condizioni := []
	if intermedia:
		riepilogo["nana_bianca"] = p.nana_bianca()
		riepilogo["crescita_del_nucleo"] = p.crescita_del_nucleo()
		var cattura := {}
		for e in CL.tutti_gli_elementi():
			if p.prodotto.has(e):
				cattura[e] = p.quantita_prodotta(e)
		riepilogo["cattura_lenta"] = cattura
		# La nana bianca arriva solo con il suo nodo (R-COS-1651, R-COS-1652).
		if lasciato:
			condizioni.append(p.nana_bianca())
		if p.livelli[CL.INDICE] >= 1:
			condizioni.append("Tecnezio-99")
	# Il Neon-22: ogni run di stella massiccia o molto massiccia con la riga del neon accesa (R-COS-017).
	if filo_del_neon_acceso(p):
		condizioni.append("Neon-22")
	# La binaria a raggi X e la Supernova magnetorotazionale del capitolo 3 (esplosioni_del_capitolo_3.gd).
	condizioni.append_array(EsplosioniDelCapitolo3.condizioni_del_reset(p))
	# La quarta run delle prime stelle esplode davvero: da le voci della supernova (R-COS-028).
	if p.e_la_prima_supernova():
		condizioni.append(Album.PRIMA_SUPERNOVA)
	# Senza il nodo del resto, la voce del resto non arriva.
	var senza := [] if lasciato else [Classi.profilo(p.classe)["voce_del_resto"]]
	var dal_reset := p.album.al_reset(p.classe, condizioni, senza)
	riepilogo["voci"] = p.voci_dei_venti.map(func(v): return v + " (dai venti)") + dal_reset + traguardi
	EsplosioniDelCapitolo3.dopo_il_reset(p, dal_reset, riepilogo)
	return dal_reset


## I semi della cattura rapida: una kilonova al banco o una Supernova magnetorotazionale in questa run,
## e gli elementi della cattura rapida aperti partono con una parte di quanto la partita ne ha gia prodotto. Senza il
## fattore di resa, come i semi della stella dopo, e solo gli elementi aperti.
static func _dai_i_semi_rapidi(p: Partita, riepilogo: Dictionary, totali_prima: Dictionary) -> void:
	var semi_rapidi := AlberoDegliElementi.solo_aperti(p.albero,
		EffettiDegliElementi.semi(p.albero, totali_prima, false, false, true))
	for elemento in semi_rapidi:
		p._aggiungi_al_totale(elemento, semi_rapidi[elemento])
		riepilogo["semi"][elemento] = riepilogo["semi"].get(elemento, NumeroGrande.zero()).piu(semi_rapidi[elemento])


## L'esito raro della molto massiccia: il collasso diretto da il buco nero e la metallicita normale, e il riepilogo
## prende il suo nome (R-COS-257, R-COS-738).
static func _nomina_il_collasso(riepilogo: Dictionary, dal_reset: Array) -> void:
	if "Collasso diretto, senza supernova" in dal_reset:
		riepilogo["nome"] = "Collasso diretto"


## Quanti minuti e durata la run di questa classe, fino all'avviso se c'e stato.
static func _ricorda_la_durata(p: Partita) -> void:
	p.ultime_durate[p.classe] = (p.secondi_all_avviso if p.avviso else p.secondi_di_run) / 60.0


static func _passa_per_i_capitoli(p: Partita, riepilogo: Dictionary) -> void:
	# Il capitolo 4: il censimento, l'apertura, le voci dell'album Galassia e il bonus della run dopo (capitolo_4.gd).
	Capitolo4.al_reset(p, riepilogo)
	# Il capitolo 5: i pianeti del disco, le voci rare del disco, l'apertura e il disco protoplanetario (capitolo_5.gd).
	Capitolo5.al_reset(p, riepilogo)
	# Il capitolo 6: l'apertura (capitolo_6.gd); la run del Sole parte dopo, con la run nuova.
	Capitolo6.al_reset(p, riepilogo)
	# Il capitolo 7: la mappa scorre con la massa che la stella ha portato al censimento (R-COS-481), poi l'apertura
	# (capitolo_7.gd, ragnatela.gd). Prima degli achievement, come nel simulatore.
	Capitolo7.al_reset(p, riepilogo, float((riepilogo.get("censimento", {}) as Dictionary).get("massa", 0.0)))


## Gli achievement e gli strati 2 che vengono dai totali. Restituisce la scorta per la run dopo.
static func _assegna_gli_achievement(p: Partita, riepilogo: Dictionary, guadagno: NumeroGrande) -> Dictionary:
	# Gli achievement (R-COS-548), dopo i contatori e gli album, come nel simulatore.
	var arrivati := p.achievement.al_reset(p.numero_run, guadagno, p.album,
		func(e): return Tavola.livello(p.elementi_totali.get(e, NumeroGrande.zero()), Tavola.soglia(e)))
	var scorta_dopo := {}
	# Una scorta d'idrogeno gia guadagnata in un salvataggio di prima, quando gli achievement del Grumo la davano: si
	# consegna una volta, poi resta a zero (R-GEN-555).
	if not p.idrogeno_alla_run_dopo.e_zero():
		scorta_dopo["idrogeno"] = p.idrogeno_alla_run_dopo
		p.idrogeno_alla_run_dopo = NumeroGrande.zero()
	for a in arrivati:
		if a.has("metallicita"):
			p.metallicita_spendibile = Partita._intera(p.metallicita_spendibile.piu(a["metallicita"]))
	if arrivati.any(func(a): return a.has("copie")):
		# Le copie in piu possono aprire uno strato di Destini stellari: il bonus si rilegge.
		p.album.accrescimento = p.album.bonus_destini()
	# Lo strato 2 dei quattro isotopi del prologo: una copia quando il loro elemento sale di livello nella
	# Tavola, con i totali di dopo il reset (R-COS-905). Viene dopo gli achievement, come nel simulatore.
	# Sono voci di Isotopi: alzano il guadagno offline, non l'accrescimento.
	riepilogo["voci"] += p.album.isotopi_del_prologo(func(e): return Tavola.livello_di(p, e))
	# Lo strato 2 dell'uranio-238, del potassio-40 e del cloro-36 della run del Sole, con il totale del loro elemento
	# (A-COS-166), e la prima copia di chi alla run del Sole mancava: anche questo dopo gli achievement, come nel
	# simulatore.
	riepilogo["voci"] += Capitolo6.isotopi_al_reset(p)
	riepilogo["achievement"] = p.achievement_della_run + arrivati
	return scorta_dopo


static func _segna_lo_sblocco(p: Partita, riepilogo: Dictionary, totali_prima: Dictionary) -> void:
	# Il segno dello sblocco (R-COS-1892): gli elementi aperti prodotti per la prima volta in questa run, e i
	# processi che si sono completati dall'ultima volta che il riepilogo ne ha parlato.
	var nuovi := []
	for e in p.elementi_totali:
		var prima: NumeroGrande = totali_prima.get(e, NumeroGrande.zero())
		if prima.e_zero() and not (p.elementi_totali[e] as NumeroGrande).e_zero():
			nuovi.append(e)
	riepilogo["elementi_nuovi"] = nuovi
	var completi := EffettiDegliElementi.processi_completi(p.albero)
	riepilogo["processi_completati"] = completi.filter(func(x): return not p.processi_annunciati.has(x))
	p.processi_annunciati = completi
	riepilogo["totale_dopo"] = p.metallicita_totale
	riepilogo["spendibile_dopo"] = p.metallicita_spendibile


static func _prepara_lo_strato_delle_prime_stelle(p: Partita, riepilogo: Dictionary) -> void:
	# La supernova debole di una run delle prime stelle rende pronto lo strato dopo (R-COS-1677): l'ossigeno, poi il neon
	# e il magnesio, il silicio, e con la quarta il ferro e la supernova da collasso. Il giocatore lo prende con un tocco
	# nel riepilogo (Partita.prendi_il_tronco).
	riepilogo["strato_aperto"] = []
	riepilogo["prima_stella"] = 0
	if p.classe == Classi.PRIME_STELLE:
		var stadio := AlberoDegliElementi.stadio_delle_prime_stelle(p.albero)
		if stadio > 0:
			riepilogo["strato_aperto"] = AlberoDegliElementi.rendi_pronto_lo_strato(p.albero, stadio)
			# Quale delle quattro: il riepilogo ha il suo riquadro.
			riepilogo["prima_stella"] = stadio


static func _comincia_la_run_dopo(p: Partita, riepilogo: Dictionary, capitolo_prima: int,
		scorta_dopo: Dictionary) -> void:
	p._apri_il_capitolo_3()
	# Il capitolo che questo reset apre, se ne apre uno: il riepilogo lo annuncia (R-COS-744).
	riepilogo["capitolo_nuovo"] = p.capitolo() if p.capitolo() > capitolo_prima else 0
	# Il capitolo 2 aperto comprando un nodo: lo annuncia questo reset, se il giocatore c'e.
	if p.capitolo_2_da_annunciare and not p.in_assenza:
		if riepilogo["capitolo_nuovo"] == 0:
			riepilogo["capitolo_nuovo"] = 2
		p.capitolo_2_da_annunciare = false
	p.numero_run += 1
	# Le Fusioni che la run chiusa non aveva ancora: il riepilogo dice il bonus preso (R-COS-2308).
	var bonus_delle_fusioni := Banco.bonus_delle_fusioni(p.albero.livello("spinta_lunga") > 0,
		p.album.copie_di(Banco.FUSIONE))
	riepilogo["bonus_delle_fusioni"] = bonus_delle_fusioni \
		if bonus_delle_fusioni > p.banco.bonus_delle_fusioni_della_run else 0.0
	p._nuova_run()
	# Se il capitolo 6 e aperto e la run del Sole non c'e ancora stata, la run nuova e la run del Sole (R-COS-2285).
	Capitolo6.dopo_il_reset(p, riepilogo)
	# La scorta vale per la run dopo, e per lei sola.
	p.scorta = scorta_dopo
	p.al_reset = true
	# I livelli saliti con il reset e gli elementi arrivati: l'ultimo cambiato della Tavola (R-COS-2358).
	Tavola.segna_i_cambiamenti(p)
