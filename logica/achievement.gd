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
## - un gruppo di risorse, quando tutti gli elementi che una fusione produce sono allo strato 2: il 10% in
##   più alla produzione di quella fusione, per sempre (R-COS-2306). Entra con la run che comincia, perché gli
##   achievement arrivano al reset;
## - un gruppo di voci, quando tutte le sue voci sono nell'album: una copia di ogni voce del gruppo.
##   Sono due, come nel simulatore: i tre resti che aprono il capitolo 3 (dalla 2.4.3, scelta di design del
##   2026-11-27: prima il prototipo non lo dava) e la luce della supernova.
## Ogni achievement arriva una volta sola (R-GEN-180: il premio e una tantum).
##
## Gli achievement degli eventi tappati (prompt 68, scelte di design del 2026-11-23, Proposta; i numeri in
## docs/cosmo/03-bilanciamento-tavola-e-album.md, sezione Album) arrivano invece al tocco, non al reset:
## - contano solo i tocchi del dito, non la raccolta automatica: l'achievement festeggia il gesto;
## - Berillio-8 e il Raggio cosmico a 5, 10 e 20 tocchi, il Grumo di gas in caduta a 10, 25, 50 e 100: ogni
##   achievement da il bonus per sempre alla cosa abbinata all'evento (R-GEN-549, bonus_degli_eventi.gd).
##
## Gli achievement degli album al 100% (R-GEN-180, R-COS-1084): l'album ha tutte le sue voci, almeno una copia di
## ognuna. Dalla sessione 9b-16 c'e solo Ogni filo, la Ragnatela cosmica, che si completa nel finale con la galassia nata
## dalla fusione: arriva al reset, senza premio, perche il premio cosmetico non e ancora deciso (scelta di design "Senza
## premio, per ora", motivo "Una cosa per volta"). Il simulatore non lo conta (R-COS-548): non cambia il ritmo.

const R := preload("res://logica/regole_capitolo_1.gd")

const NUMERI_DI_RESET := [10, 25, 50, 100, 250, 500, 1000]
const BONUS_DEL_GRUPPO := 0.1
## I gruppi di voci, nell'ordine del simulatore. "nana bianca" vale per tutte e due le nane bianche: basta
## una delle due, e il premio da una copia a ognuna di quelle che ci sono (come il simulatore, partita.py).
const GRUPPI_DI_VOCI := {
	"i tre resti": ["Stella di neutroni", "Buco nero stellare", "nana bianca"],
	"la luce della supernova": ["Nichel-56", "Cobalto-56", "Ferro-56"],
}
const NANE_BIANCHE := ["Nana bianca di carbonio e ossigeno", "Nana bianca di ossigeno, neon e magnesio"]

## Gli achievement degli eventi: a quanti tocchi del dito arriva ognuno, per evento.
const TOCCHI_DEGLI_EVENTI := {
	"Grumo di gas in caduta": [10, 25, 50, 100],
	"Berillio-8": [5, 10, 20],
	"Raggio cosmico": [5, 10, 20],
}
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


## Il nome dell'achievement del gruppo di risorse della fusione k, come si salva.
static func nome_del_gruppo(k: int) -> String:
	return "Gruppo di risorse: " + String(R.GENERATORI[k]["nome"]).to_lower()


## Quanto in piu ha la fusione k per il suo gruppo di risorse: 0 senza.
func bonus_del_gruppo(k: int) -> float:
	return BONUS_DEL_GRUPPO if nome_del_gruppo(k) in fatti and gruppi_di_risorse().has(k) else 0.0


## Al reset, dopo che i contatori e gli album hanno ricevuto la run. "numero" e la run che si chiude,
## "guadagno" la sua metallicita, "livello_di" una funzione che da il livello di un elemento.
## Da le copie dei gruppi di voci all'album. Restituisce gli achievement arrivati, ognuno con il suo
## premio: {"nome", "metallicita" (NumeroGrande), "generatore" (la fusione del gruppo), "copie" ([voci])}.
func al_reset(numero: int, guadagno: NumeroGrande, album: Album, livello_di: Callable) -> Array:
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
		var nome := nome_del_gruppo(k)
		if nome in fatti or not gruppi[k].all(func(e): return livello_di.call(e) >= 1):
			continue
		arrivati.append({"nome": nome, "generatore": k})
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


## Un tocco del dito su un evento (non la raccolta automatica). Restituisce gli achievement arrivati con questo
## tocco: {"nome", "evento"}.
func al_tocco(evento: String) -> Array:
	tocchi[evento] = int(tocchi.get(evento, 0)) + 1
	var quanti: int = tocchi[evento]
	var nome := nome_dell_evento(evento, quanti)
	if not quanti in TOCCHI_DEGLI_EVENTI.get(evento, []) or nome in fatti:
		return []
	fatti.append(nome)
	return [{"nome": nome, "evento": evento}]


func a_dizionario() -> Dictionary:
	return {"fatti": fatti.duplicate(), "tocchi": tocchi.duplicate()}


static func da_dizionario(d: Dictionary) -> Achievement:
	var a := Achievement.new()
	a.fatti = Array(d.get("fatti", []))
	# Un salvataggio di prima della 2.0.2 non ha i tocchi: zero.
	for evento in d.get("tocchi", {}):
		a.tocchi[evento] = int(d["tocchi"][evento])
	return a
