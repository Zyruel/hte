class_name Achievement
extends RefCounted
## Gli achievement del capitolo 1 e i loro premi (R-COS-548). E logica: Partita lo chiama al reset, e
## la vista mostra nel riepilogo quelli arrivati. Qui si chiamano con quello che festeggiano: i nomi a
## schermo li da Nomi.achievement (R-COS-856), le righe di contorno testi_degli_album.gd (R-COS-1083).
##
## Le regole (docs/cosmo/03-bilanciamento-tavola-e-album.md, R-COS-548; i numeri da PARAMETRI['album']
## di tools/cosmo_multirun.py, letti il 2026-11-22):
## - un numero di reset (10, 25, 50, 100, 250, 500, 1.000): metallicita spendibile pari a quella della
##   run che arriva al numero;
## - un gruppo di risorse, quando tutti gli elementi che una fusione produce sono allo strato 2: alla
##   run dopo, una scorta di quegli elementi pari al 10% di quanto la fusione ne ha prodotto nella run.
##   Conta solo cio che paga i generatori: la scorta paga come il prodotto, ma non e prodotta (non
##   conta per la tavola e per gli album);
## - un gruppo di voci, quando tutte le sue voci sono nell'album: una copia di ogni voce del gruppo.
##   Sono due, come nel simulatore: i tre resti che aprono il capitolo 3 (dalla 2.4.3, scelta di design del
##   2026-11-27: prima il prototipo non lo dava) e la luce della supernova.
## Ogni achievement arriva una volta sola (R-GEN-180: il premio e una tantum).
##
## Gli achievement degli eventi tappati (prompt 68, scelte di design del 2026-11-23, Proposta; i numeri in
## docs/cosmo/03-bilanciamento-tavola-e-album.md, sezione Album) arrivano invece al tocco, non al reset:
## - contano solo i tocchi del dito, non la raccolta automatica: l'achievement festeggia il gesto;
## - Berillio-8 e il Raggio cosmico a 5, 10 e 20 tocchi: ogni achievement aggiunge per sempre un passo
##   alla garanzia dell'evento (R-GEN-180), sommato a quello dello strato 2 della voce (R-COS-797);
## - il Grumo di gas in caduta, che non ha una garanzia, a 10, 25, 50 e 100 tocchi: alla run dopo una
##   scorta d'idrogeno pari all'idrogeno di tanti Grumi quanti l'achievement festeggia, misurato al tocco.
##
## Gli achievement degli album al 100% (R-GEN-180, R-COS-1084): l'album ha tutte le sue voci, almeno una copia di
## ognuna. Dalla sessione 9b-16 c'e solo Ogni filo, la Ragnatela cosmica, che si completa nel finale con la galassia nata
## dalla fusione: arriva al reset, senza premio, perche il premio cosmetico non e ancora deciso (scelta di design "Senza
## premio, per ora", motivo "Una cosa per volta"). Il simulatore non lo conta (R-COS-548): non cambia il ritmo.

const R := preload("res://logica/regole_capitolo_1.gd")

const NUMERI_DI_RESET := [10, 25, 50, 100, 250, 500, 1000]
const QUOTA_DELLA_SCORTA := 0.1
## I gruppi di voci, nell'ordine del simulatore. "nana bianca" vale per tutte e due le nane bianche: basta
## una delle due, e il premio da una copia a ognuna di quelle che ci sono (come il simulatore, partita.py).
const GRUPPI_DI_VOCI := {
	"i tre resti": ["Stella di neutroni", "Buco nero stellare", "nana bianca"],
	"la luce della supernova": ["Nichel-56", "Cobalto-56", "Ferro-56"],
}
const NANE_BIANCHE := ["Nana bianca di carbonio e ossigeno", "Nana bianca di ossigeno, neon e magnesio"]
## Il ferro della fusione del silicio: non paga nessun generatore, e la sua scorta va nel totale prodotto, dove conta
## per il livello della riga del ferro (R-COS-996). E la sola scorta che conta come prodotta.
const FERRO := "ferro"
## Gli elementi che pagano un generatore: la scorta e fatta solo di questi.
const PAGANO := ["elio", "carbonio", "neon", "ossigeno", "silicio"]

## Gli achievement degli eventi: a quanti tocchi del dito arriva ognuno, per evento.
const TOCCHI_DEGLI_EVENTI := {
	"Grumo di gas in caduta": [10, 25, 50, 100],
	"Berillio-8": [5, 10, 20],
	"Raggio cosmico": [5, 10, 20],
}
## L'evento senza garanzia: il suo premio e una scorta d'idrogeno, non un passo.
const EVENTO_SENZA_GARANZIA := "Grumo di gas in caduta"

## Gli album che hanno gia il loro achievement al 100% nel prototipo; il nome dell'achievement e "Album al 100%: " e
## l'album, e quello a schermo lo da Nomi.achievement.
const ALBUM_AL_100 := ["Ragnatela cosmica"]

## Gli achievement gia arrivati, per nome.
var fatti: Array = []
## I tocchi del dito su ogni evento, dall'inizio della partita: il reset non li azzera.
var tocchi: Dictionary = {}


## I gruppi di risorse: per ogni fusione, dalla fusione dell'elio a quella del silicio, il suo
## prodotto e gli altri elementi che da. {indice del generatore: [elementi]}.
static func gruppi_di_risorse() -> Dictionary:
	var gruppi := {}
	for k in range(2, R.GENERATORI.size()):
		var g: Dictionary = R.GENERATORI[k]
		gruppi[k] = [g["produce"]] + g["in_piu"].keys()
	return gruppi


## Al reset, dopo che i contatori e gli album hanno ricevuto la run. "numero" e la run che si chiude,
## "guadagno" la sua metallicita, "livello_di" una funzione che da il livello di un elemento,
## "prodotto_dal_generatore" quanto ha prodotto ogni generatore del suo prodotto nella run.
## Da le copie dei gruppi di voci all'album. Restituisce gli achievement arrivati, ognuno con il suo
## premio: {"nome", "metallicita" (NumeroGrande), "scorta" ({elemento: NumeroGrande}), "copie" ([voci])}.
func al_reset(numero: int, guadagno: NumeroGrande, album: Album, livello_di: Callable,
		prodotto_dal_generatore: Array) -> Array:
	var arrivati := []
	for gruppo in GRUPPI_DI_VOCI:
		var nome: String = "Gruppo di voci: " + gruppo
		if nome in fatti:
			continue
		# Per ogni voce del gruppo, le voci dell'album che la fanno: una sola, o le nane bianche che ci sono.
		var per_voce := []
		for v in GRUPPI_DI_VOCI[gruppo]:
			var quali: Array = NANE_BIANCHE if v == "nana bianca" else [v]
			per_voce.append(quali.filter(func(w): return album.copie_di(w) > 0))
		if not per_voce.all(func(quali): return not quali.is_empty()):
			continue
		var voci := []
		for quali in per_voce:
			voci.append_array(quali)
		for v in voci:
			album.aggiungi_copia(v)
		arrivati.append({"nome": nome, "copie": voci})
	if numero in NUMERI_DI_RESET:
		arrivati.append({"nome": "%d reset" % numero, "metallicita": guadagno})
	var gruppi := gruppi_di_risorse()
	for k in gruppi:
		var nome: String = "Gruppo di risorse: " + String(R.GENERATORI[k]["nome"]).to_lower()
		if nome in fatti or not gruppi[k].all(func(e): return livello_di.call(e) >= 1):
			continue
		var scorta := {}
		var ferro := NumeroGrande.zero()
		var g: Dictionary = R.GENERATORI[k]
		for e in gruppi[k]:
			if not e in PAGANO and e != FERRO:
				continue
			var rapporto: float = 1.0 if e == g["produce"] else g["in_piu"].get(e, 0.0)
			var quanto: NumeroGrande = prodotto_dal_generatore[k].per(rapporto * QUOTA_DELLA_SCORTA)
			if quanto.e_zero():
				continue
			if e in PAGANO:
				scorta[e] = quanto
			else:
				ferro = quanto
		var premio := {"nome": nome, "scorta": scorta}
		# Il ferro non paga nessun generatore: la sua scorta entra nel totale prodotto e conta per la Tavola (R-COS-996).
		if not ferro.e_zero():
			premio["ferro_alla_tavola"] = ferro
		arrivati.append(premio)
	# Gli album al 100%, dopo gli altri: tutte le voci dell'album con almeno una copia. Nessun premio, per ora.
	for nome_album in ALBUM_AL_100:
		var nome := nome_dell_album_al_100(nome_album)
		if nome in fatti:
			continue
		if album.voci_dell_album(nome_album).all(func(v): return album.copie_di(String(v["nome"])) > 0):
			arrivati.append({"nome": nome, "album": nome_album})
	for a in arrivati:
		fatti.append(a["nome"])
	return arrivati


## Il nome dell'achievement di un album al 100%, come si salva.
static func nome_dell_album_al_100(nome_album: String) -> String:
	return "Album al 100%: " + nome_album


## Il nome di un achievement degli eventi: l'evento e i tocchi che festeggia. I nomi veri non sono scelti
## (A-COS-044).
static func nome_dell_evento(evento: String, quanti: int) -> String:
	return "%s: %d tocchi" % [evento, quanti]


## Un tocco del dito su un evento (non la raccolta automatica). "idrogeno_del_grumo" e l'idrogeno che il
## Grumo ha appena dato: la scorta e quella di tanti Grumi quanti l'achievement festeggia. Restituisce gli
## achievement arrivati con questo tocco: {"nome", "evento", e "passo" (vero) per Berillio-8 e il Raggio,
## "idrogeno" (NumeroGrande, la scorta della run dopo) per il Grumo}.
func al_tocco(evento: String, idrogeno_del_grumo: NumeroGrande = NumeroGrande.zero()) -> Array:
	tocchi[evento] = int(tocchi.get(evento, 0)) + 1
	var quanti: int = tocchi[evento]
	var nome := nome_dell_evento(evento, quanti)
	if not quanti in TOCCHI_DEGLI_EVENTI.get(evento, []) or nome in fatti:
		return []
	fatti.append(nome)
	if evento == EVENTO_SENZA_GARANZIA:
		return [{"nome": nome, "evento": evento, "idrogeno": idrogeno_del_grumo.per(quanti)}]
	return [{"nome": nome, "evento": evento, "passo": true}]


## I passi in piu sulla garanzia di ogni evento, uno per achievement arrivato: {evento: passi}.
func passi_in_piu() -> Dictionary:
	var passi := {}
	for evento in TOCCHI_DEGLI_EVENTI:
		if evento == EVENTO_SENZA_GARANZIA:
			continue
		passi[evento] = TOCCHI_DEGLI_EVENTI[evento].filter(
			func(n): return nome_dell_evento(evento, n) in fatti).size()
	return passi


func a_dizionario() -> Dictionary:
	return {"fatti": fatti.duplicate(), "tocchi": tocchi.duplicate()}


static func da_dizionario(d: Dictionary) -> Achievement:
	var a := Achievement.new()
	a.fatti = Array(d.get("fatti", []))
	# Un salvataggio di prima della 2.0.2 non ha i tocchi: zero.
	for evento in d.get("tocchi", {}):
		a.tocchi[evento] = int(d["tocchi"][evento])
	return a
