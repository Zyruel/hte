class_name CodiceDellaPartita
extends RefCounted
## Il codice della partita (A-GEN-095, scelta di design del 2026-11-27): la partita intera scritta come un
## testo, da copiare su un dispositivo e incollare su un altro. E uguale sul PC, su Android e nel web, e passa
## dove passano i messaggi: una chat, una mail, una nota.
##
## Com'e fatto: "HTE1-" e poi la partita in Base64. Dentro c'e un dizionario con la versione del gioco che
## l'ha fatto, l'istante in cui e stato fatto e la partita (Partita.a_dizionario), scritto in JSON e compresso
## con gzip. Base64 scrive dei byte qualunque con sole lettere, cifre e i segni + / =, che si copiano senza
## rovinarsi; gzip rende il testo da cinque a dieci volte piu corto.
##
## Qui non c'e schermo: la vista chiama scrivi() e leggi() e mostra il risultato.

const PREFISSO := "HTE1-"
## Il JSON non compresso di una partita e di qualche decina di KB; il tetto ferma un testo che, una volta
## decompresso, diventerebbe enorme (gzip arriva a ridurre i dati fino a mille volte).
const TETTO_DECOMPRESSO := 16 * 1024 * 1024

## I segni del Base64: le lettere, le cifre, + e /, e = in fondo.
const ALFABETO_BASE64 := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/="

## Gli esiti di leggi() quando il codice non va. La vista li trasforma in una frase.
const VUOTO := "vuoto"
const NON_E_UN_CODICE := "non_e_un_codice"
const ROVINATO := "rovinato"
const VERSIONE_PIU_NUOVA := "versione_piu_nuova"
## Un codice di prima dell'albero degli elementi (R-COS-1454): la partita non si converte, e il codice si rifiuta.
const DI_PRIMA_DELL_ALBERO := "di_prima_dell_albero"


## Il codice della partita di adesso. "versione" e la versione del gioco (project.godot), "istante" i
## secondi dal 1970 (Time.get_unix_time_from_system): all'importazione il tempo da allora conta come
## offline, come quando si riapre il gioco (scelta di design).
static func scrivi(partita: Partita, versione: String, istante: float) -> String:
	var dati := {"gioco": versione, "istante": istante, "partita": partita.a_dizionario()}
	var byte := JSON.stringify(dati, "", false, true).to_utf8_buffer()
	return PREFISSO + Marshalls.raw_to_base64(byte.compress(FileAccess.COMPRESSION_GZIP))


## Rilegge un codice incollato. Restituisce {"esito": "", "partita": Partita, "istante": float,
## "versione": String} se va; altrimenti {"esito": uno dei quattro nomi qui sopra}, e con
## VERSIONE_PIU_NUOVA anche "versione". "versione_del_gioco" e la versione che sta leggendo.
static func leggi(testo: String, versione_del_gioco: String) -> Dictionary:
	# Le app dei messaggi a volte spezzano un testo lungo in piu righe o aggiungono spazi: in un codice
	# non ce ne sono, quindi si tolgono tutti.
	var pulito := ""
	for c in testo:
		if not c in [" ", "\n", "\r", "\t"]:
			pulito += c
	if pulito.is_empty():
		return {"esito": VUOTO}
	if not pulito.begins_with(PREFISSO):
		return {"esito": NON_E_UN_CODICE}
	var base64 := pulito.substr(PREFISSO.length())
	# Prima i segni: con un segno che il Base64 non ha, base64_to_raw scriverebbe un errore nel registro di
	# Godot. Cosi il codice si rifiuta in silenzio, e la finestra lo dice al giocatore.
	for c in base64:
		if not (c in ALFABETO_BASE64):
			return {"esito": ROVINATO}
	# Il Base64 va a gruppi di quattro segni, e gli = in fondo riempiono l'ultimo gruppo. Se si sono persi
	# copiando si rimettono; un resto di uno non e mai Base64, quindi il codice e tagliato.
	base64 = base64.rstrip("=")
	if base64.length() % 4 == 1:
		return {"esito": ROVINATO}
	while base64.length() % 4 != 0:
		base64 += "="
	var compressi := Marshalls.base64_to_raw(base64)
	if compressi.is_empty():
		return {"esito": ROVINATO}
	# decompress_dynamic: la grandezza dei dati non compressi non si conosce, e la si lascia crescere fino
	# al tetto. Un codice tagliato a meta da vuoto o da un JSON che non si legge.
	var byte := compressi.decompress_dynamic(TETTO_DECOMPRESSO, FileAccess.COMPRESSION_GZIP)
	if byte.is_empty():
		return {"esito": ROVINATO}
	var dati = JSON.parse_string(byte.get_string_from_utf8())
	if not (dati is Dictionary and dati.get("partita") is Dictionary and dati.get("gioco") is String):
		return {"esito": ROVINATO}
	# Una versione piu nuova puo avere cose che questa non conosce, e che andrebbero perse: si rifiuta.
	if confronta_versioni(dati["gioco"], versione_del_gioco) > 0:
		return {"esito": VERSIONE_PIU_NUOVA, "versione": dati["gioco"]}
	if PartitaInDizionario.di_prima_dell_albero(dati["partita"]):
		return {"esito": DI_PRIMA_DELL_ALBERO, "versione": dati["gioco"]}
	var partita := Partita.da_dizionario(dati["partita"])
	# Chi importa ha appena giocato il prologo, che viene prima dell'ingranaggio: un codice di una versione senza
	# prologo non fa la domanda se guardarlo (R-GEN-423).
	partita.prologo.domanda_da_fare = false
	return {"esito": "", "partita": partita,
		"istante": float(dati.get("istante", 0.0)), "versione": dati["gioco"]}


## -1, 0 o 1 se la versione a e piu vecchia, uguale o piu nuova di b, nell'ordine delle novita (R-GEN-447):
## "2.4.10" e piu nuova di "2.4.9", e la 1.0.0-alpha.1 e piu nuova della 2.23.0, da cui la numerazione riparte.
static func confronta_versioni(a: String, b: String) -> int:
	return Novita.confronta(a, b)
