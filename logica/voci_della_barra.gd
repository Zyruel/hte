class_name VociDellaBarra
extends RefCounted
## Quali voci ha la barra in basso e quali hanno il pallino. E logica, non schermo: la vista
## (vista/barra.gd) chiede l'elenco e lo disegna.
##
## Le regole (docs/interfaccia/01-comune.md, sezione Navigazione):
## - durante il prologo la barra non c'e (R-GEN-331): la nasconde la vista (vista/principale.gd), e la fa
##   salire alla fine del prologo (R-GEN-426);
## - alla fine del prologo ha Run, Album e Tavola; l'Albero compare al primo reset (R-GEN-332);
## - una voce nuova ha un pallino, che sparisce la prima volta che il giocatore la apre (R-GEN-333).

## L'ordine della barra (R-GEN-310): Run, Albero, Album, Tavola. L'Albero sta al suo posto anche
## se arriva per ultimo, cosi le altre voci non cambiano posto quando compare.
## Dal capitolo 7 c'e anche la Ragnatela, la mappa del capitolo, accanto alla Run: e un posto del gioco come la Run
## (scelta di design, sessione 9b-12).
## Dal finale c'e anche Futuro, l'orologio delle decadi cosmiche, dopo la Ragnatela: una schermata sua, nell'ordine dei
## capitoli (scelte di design "B: voce nuova della barra", "Futuro", "Dopo la Ragnatela", sessione 9b-15).
const ORDINE := ["Run", "Ragnatela", "Futuro", "Albero", "Album", "Tavola"]

## Le voci che il giocatore ha gia aperto almeno una volta: per loro niente pallino.
## La Run e aperta dall'inizio: e lo schermo su cui il gioco parte.
var aperte: Array = ["Run"]


## Le voci da mostrare, nell'ordine, ognuna con il suo pallino: [{"nome", "pallino"}].
## "primo_reset_fatto" lo dice la partita: vero dopo la prima supernova.
func voci(primo_reset_fatto: bool, ragnatela: bool = false, futuro: bool = false) -> Array:
	var risultato := []
	for nome in ORDINE:
		if nome == "Albero" and not primo_reset_fatto:
			continue
		if nome == "Ragnatela" and not ragnatela:
			continue
		if nome == "Futuro" and not futuro:
			continue
		risultato.append({"nome": nome, "pallino": not nome in aperte})
	return risultato


## Le voci della barra che prendono il segno del premio di un evento preso (R-COS-2239, R-COS-2401): la Tavola per i
## frammenti e per le voci degli elementi, l'Album per le altre voci. "esito" e quello di Partita.tocca_evento.
static func del_premio(esito: Dictionary) -> Array:
	var segnate := []
	for voce: String in esito.get("voci", []):
		var dove := "Tavola" if voce.begins_with("Elementi:") else "Album"
		if not dove in segnate:
			segnate.append(dove)
	if not (esito.get("frammenti", []) as Array).is_empty() and not "Tavola" in segnate:
		segnate.append("Tavola")
	return segnate


## Il giocatore ha aperto una voce: il suo pallino sparisce per sempre.
func apri(nome: String) -> void:
	if not nome in aperte:
		aperte.append(nome)


func a_dizionario() -> Dictionary:
	return {"aperte": aperte.duplicate()}


static func da_dizionario(d: Dictionary) -> VociDellaBarra:
	var v := VociDellaBarra.new()
	for nome in d.get("aperte", []):
		v.apri(String(nome))
	return v
