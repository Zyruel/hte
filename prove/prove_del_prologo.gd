extends "res://prove/base_delle_prove.gd"
## Le prove del prologo (logica/prologo.gd, passo 9b della scaletta del progetto): i sei passi con i loro testi (da
## R-GEN-374 a R-GEN-379), la barra a tacche con una frase per tratto (R-GEN-418), i tocchi per tratto e il dito
## tenuto premuto (R-GEN-419), il salvataggio dal passo (R-GEN-420), le partite di prima del prologo (R-GEN-422) e il
## codice della partita (R-GEN-423).

## Le frasi di ogni passo, contate a mano sui testi dei documenti: i tratti delle sei barre (R-GEN-418, R-GEN-419).
const FRASI_PER_PASSO := [2, 3, 2, 2, 2, 3]
## Un testo di un passo e lungo come lo strato 2 di una voce, circa 40 parole (R-GEN-373): lo stesso margine delle
## prove dei testi.
const PAROLE_DEL_TESTO := 50


## Sei passi, nell'ordine dei documenti, con nome, testo e contorno; i testi non troppo lunghi, e con i nomi del
## Cosmo quando passano da Nomi.nel_testo.
func prova_dei_passi_e_dei_testi() -> void:
	controlla(Prologo.PASSI.size() == 6, "il prologo ha sei passi, dal \"prima\" alla nube (R-GEN-027 - R-GEN-032)")
	for i in Prologo.PASSI.size():
		var p: Dictionary = Prologo.PASSI[i]
		controlla(p["codice"] == "R-GEN-%d" % (374 + i), "il passo %d ha il testo della riga R-GEN-%d" % [i, 374 + i])
		controlla(p["nome"] != "" and p["testo"] != "" and p["contorno"] != "", "il passo %d ha nome, testo e contorno" % i)
		var parole: int = p["testo"].split(" ", false).size()
		controlla(parole <= PAROLE_DEL_TESTO, "il testo del passo %d ha %d parole, circa 40 (R-GEN-373)" % [i, parole])
	controlla(Nomi.nel_testo(Prologo.PASSI[4]["testo"]) != Prologo.PASSI[4]["testo"],
		"il testo del passo 4 passa ai nomi del Cosmo (idrogeno ed elio)")
	controlla(Prologo.PASSI[5]["contorno"] == "Vincola la fiamma.",
		"il contorno del passo 5 e quello che riprende la pagina finale (R-COS-1295)")


## Le frasi finiscono con un punto, un punto di domanda o uno esclamativo; il punto dentro "380.000" no.
func prova_delle_frasi() -> void:
	var totale := 0
	for i in Prologo.PASSI.size():
		var frasi := Prologo.frasi(Prologo.PASSI[i]["testo"])
		controlla(frasi.size() == FRASI_PER_PASSO[i], "il passo %d ha %d frasi: %d" % [i, FRASI_PER_PASSO[i], frasi.size()])
		controlla(" ".join(frasi) == Prologo.PASSI[i]["testo"], "le frasi del passo %d rifanno il testo intero" % i)
		totale += frasi.size()
	controlla(totale == 14, "i sei passi hanno 14 tratti in tutto (R-GEN-419): %d" % totale)
	controlla(Prologo.frasi(Prologo.PASSI[4]["testo"])[0].begins_with("Per 380.000 anni"),
		"il punto di 380.000 non chiude la frase")


## Il passo 0: la prima frase dall'inizio, la seconda alla prima tacca, il contorno a barra piena, poi il passo dopo
## con un tocco (R-GEN-418); ogni tratto vuole 3 tocchi (R-GEN-419).
func prova_della_barra_a_tacche() -> void:
	var p := Prologo.new()
	controlla(p.passo == 0 and not p.fatto, "una partita nuova comincia dal passo 0 del prologo")
	controlla(p.frasi_mostrate().size() == 1 and not p.contorno_mostrato(), "all'inizio del passo si legge solo la prima frase")
	controlla(p.tocchi_del_passo() == 2 * Prologo.TOCCHI_PER_TRATTO, "il passo 0 vuole 3 tocchi per ognuna delle sue due frasi")
	controlla(p.tocca() == Prologo.NIENTE and p.tocca() == Prologo.NIENTE, "i primi due tocchi riempiono la barra senza frasi nuove")
	controlla(p.tocca() == Prologo.FRASE and p.frasi_mostrate().size() == 2, "il terzo tocco passa la tacca: compare la seconda frase")
	controlla(not p.contorno_mostrato(), "il contorno aspetta la barra piena")
	p.tocca()
	p.tocca()
	controlla(p.tocca() == Prologo.FRASE and p.contorno_mostrato() and p.barra_piena(), "a barra piena compare il contorno")
	controlla(p.passo == 0, "a barra piena il passo resta, finche non si tocca ancora")
	controlla(p.tocca() == Prologo.PASSO and p.passo == 1 and p.quota() == 0.0, "un tocco a barra piena porta al passo dopo, con la barra vuota")


## Tenendo premuto la barra si riempie come 4 tocchi al secondo, quelli dell'innesco, e si ferma piena: il passo dopo
## vuole un tocco (R-GEN-418, R-GEN-419).
func prova_del_dito_tenuto_premuto() -> void:
	controlla(Prologo.TOCCHI_AL_SECONDO == R.TAP_AL_SECONDO, "tenendo premuto, il passo dei tocchi dell'innesco")
	var p := Prologo.new()
	p.tieni_premuto(0.5)
	controlla(vicini(p.tocchi, 2.0), "mezzo secondo tenendo premuto vale 2 tocchi: %.2f" % p.tocchi)
	p.tieni_premuto(10.0)
	controlla(p.barra_piena() and p.passo == 0, "tenendo premuto a lungo la barra si riempie, ma il passo non cambia")
	controlla(p.tieni_premuto(1.0) == Prologo.NIENTE and p.passo == 0, "a barra piena tenere premuto non fa niente")


## Tutto il prologo: 42 tocchi per le barre e 6 per passare da un passo all'altro e alla fine; poi niente.
func prova_del_prologo_intero() -> void:
	var p := Prologo.new()
	var tocchi := 0
	var fine := ""
	while fine != Prologo.FINE and tocchi < 1000:
		fine = p.tocca()
		tocchi += 1
	controlla(tocchi == 42 + 6, "il prologo intero vuole 48 tocchi: %d" % tocchi)
	controlla(p.fatto and p.passo == 5, "dopo l'ultimo passo il prologo e fatto")
	controlla(p.tocca() == Prologo.NIENTE, "un prologo fatto non torna (R-GEN-420)")


## Nel salvataggio il passo resta e i tocchi no: si riparte dall'inizio del passo (R-GEN-420).
func prova_del_salvataggio() -> void:
	var partita := Partita.new()
	controlla(not partita.prologo.fatto and not partita.prologo.domanda_da_fare, "una partita nuova ha il prologo da fare, senza domanda")
	for i in 20:
		partita.prologo.tocca()
	var passo := partita.prologo.passo
	controlla(passo > 0 and partita.prologo.tocchi > 0.0, "dopo 20 tocchi il prologo e a meta di un passo")
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(partita.a_dizionario())))
	controlla(riletta.prologo.passo == passo and riletta.prologo.tocchi == 0.0, "riletta, la partita riparte dall'inizio del passo %d" % passo)
	controlla(not riletta.prologo.fatto, "riletta, il prologo resta da finire")


## Un salvataggio di una versione senza prologo non ha la sua chiave: il prologo e gia fatto, e c'e la domanda
## (R-GEN-422). Una partita che ha risposto non la rifa.
func prova_delle_partite_di_prima() -> void:
	var d := Partita.new().a_dizionario()
	d.erase("prologo")
	var di_prima := Partita.da_dizionario(d)
	controlla(di_prima.prologo.fatto and di_prima.prologo.domanda_da_fare, "una partita della 2.4 ha il prologo fatto e la domanda da fare")
	di_prima.prologo.domanda_da_fare = false
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(di_prima.a_dizionario())))
	controlla(riletta.prologo.fatto and not riletta.prologo.domanda_da_fare, "dopo la risposta la domanda non torna")


## Un codice della partita non fa la domanda: chi importa ha appena giocato il prologo (R-GEN-423).
func prova_del_codice_della_partita() -> void:
	var p := Partita.new()
	p.prologo = Prologo.gia_fatto(true)
	var letto := CodiceDellaPartita.leggi(CodiceDellaPartita.scrivi(p, "2.4.12", 1_800_000_000.0), "2.5.0")
	controlla(letto["esito"] == "" and letto["partita"].prologo.fatto, "il codice porta il prologo fatto")
	controlla(not letto["partita"].prologo.domanda_da_fare, "un codice importato non chiede se guardare il prologo")
