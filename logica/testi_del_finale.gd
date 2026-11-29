class_name TestiDelFinale
extends RefCounted
## I testi dell'orologio delle decadi cosmiche: le righe delle tappe e le pagine delle ere. Solo dati, come
## testi_degli_album.gd: li legge la schermata Futuro (vista/schermata_futuro.gd) e li fa passare da Nomi.nel_testo.
##
## Vengono da docs/cosmo/01-design-testi-capitolo-7-e-finale.md: le righe delle tappe da R-COS-1280 a R-COS-1289 e le
## pagine da R-COS-1290 a R-COS-1294 e la pagina finale R-COS-1295, scritti il 2026-11-27. L'era oscura e la pagina
## finale si aprono nel momento del Grande Freddo (sessione 9b-16).

## Le tappe, in ordine (la tabella delle tappe, R-COS-406 - R-COS-414): la decade della tacca e la riga (R-COS-1265).
## Le tappe che hanno una decade "entro" o "fino a circa" hanno la tacca alla decade piu tarda; la Fusione con la
## galassia vicina, rara alla decade 10 e certa alla 11, ha la tacca alla 10 (regola del prototipo della 9b-15).
const TAPPE := [
	{"decade": 10, "tappa": "La Grande Nube di Magellano si fonde con la Via Lattea",
		"riga": "La galassia satellite più grande cade nella Galassia e si fonde con lei, prima ancora della galassia vicina."},
	{"decade": 10, "tappa": "Fusione con la galassia vicina",
		"riga": "La Galassia e la galassia vicina: forse si fondono presto, ma col tempo tutto il gruppo diventerà una galassia sola."},
	{"decade": 11, "tappa": "Le galassie lontane escono dall'orizzonte",
		"riga": "L'espansione accelerata porta le galassie lontane oltre l'orizzonte: fuori dal nostro gruppo, il cielo si svuota."},
	{"decade": 12, "tappa": "Il fondo cosmico diventa inosservabile",
		"riga": "La luce più antica si allunga e si indebolisce, finché non si potrà più vederla, neanche in linea di principio."},
	{"decade": 13, "tappa": "Le nane rosse arrivano a fine vita",
		"riga": "Le stelle più piccole finiscono l'idrogeno e si spengono una dopo l'altra, in braci di elio."},
	{"decade": 14, "tappa": "Finisce la formazione delle stelle",
		"riga": "Il gas delle galassie è finito: nessuna nube accende più una stella nuova."},
	{"decade": 15, "tappa": "Era degenere",
		"riga": "Le ultime stelle si sono spente: dell'universo restano solo braci, noccioli, pozzi e stelle mancate."},
	{"decade": 17, "tappa": "Le nane bianche diventano nane nere",
		"riga": "Le nane bianche si sono raffreddate fino a pochi gradi sopra lo zero assoluto: ora sono braci spente."},
	{"decade": 98, "tappa": "Evaporano i buchi neri più grandi",
		"riga": "Evaporano anche i buchi neri più grandi, quelli che stavano al centro delle galassie."},
	{"decade": 101, "tappa": "Era oscura: il Grande Freddo",
		"riga": "Non resta niente che brilli: solo particelle leggere e luce fredda, in uno spazio sempre più vuoto."},
]

## Le righe "Nel futuro:" in fondo alla scheda di tre voci (R-COS-1265): la voce, la decade della tappa, la riga.
const NEL_FUTURO := {
	"Fusione con una galassia nana": [10, "La galassia satellite più grande cade nella Galassia e si fonde con lei, prima ancora della galassia vicina."],
	"Fondo cosmico": [12, "La luce più antica si allunga e si indebolisce, finché non si potrà più vederla, neanche in linea di principio."],
	"Nube molecolare": [14, "Il gas delle galassie è finito: nessuna nube accende più una stella nuova."],
}

## Le pagine dell'orologio (R-COS-1263, R-COS-1264): il testo e la riga di contorno, dove c'e.
const PAGINE := {
	"L'era delle stelle": {"decade": 10,
		"testo": "Oggi l'universo ha quasi quattordici miliardi di anni: è l'era delle stelle, che producono la maggior parte dell'energia fondendo i nuclei. Da qui il tempo si conta in decadi, e ogni decade dura dieci volte la precedente.",
		"contorno": "Ritorno al futuro."},
	"Le ultime stelle": {"decade": 14,
		"testo": "Il gas delle galassie è finito: nessuna nube si accende più. Le ultime nane rosse finiscono l'idrogeno, e da qui le stelle non si rinnovano. La luce delle galassie comincia a spegnersi.",
		"contorno": ""},
	"L'era degenere": {"decade": 15,
		"testo": "Delle stelle restano solo i resti: braci, noccioli, pozzi e stelle mancate. Ogni tanto due stelle mancate si scontrano e ne accendono una piccola. Intanto le galassie si sciolgono: i resti vengono lanciati via, o cadono nel buco nero centrale.",
		"contorno": "Le stelle sono morte, viva le stelle."},
	"L'era dei buchi neri": {"decade": 38,
		"testo": "Se il protone decade, verso 10³⁷ anni anche le braci e i noccioli si sono dissolti. Restano i buchi neri, che evaporano piano, i più piccoli per primi. Non si sa ancora se il protone decade davvero.",
		"contorno": ""},
	"L'era oscura": {"decade": 101,
		"testo": "Anche l'ultimo buco nero è evaporato. Restano particelle leggere e luce sempre più fredda, sparse in uno spazio che cresce, sempre più vicino allo zero assoluto. È lo scenario più probabile, ma misure recenti dicono che l'energia oscura potrebbe cambiare: non si sa ancora.",
		"contorno": "Il resto è silenzio."},
}

## La pagina finale (R-COS-1266, R-COS-1295): dopo l'era oscura, con i numeri del giocatore tra il testo e la riga di
## contorno. Il nome a schermo e quello del momento.
const PAGINA_FINALE := {"nome": "Il Grande Freddo",
	"testo": "Dall'idrogeno dei primi minuti hai acceso stelle, forgiato elementi e tessuto una ragnatela di galassie. Ora tutto è freddo, ma niente è perso: il Cosmo è ancora qui.",
	"contorno": "La prima fiamma si è spenta. Vuoi vincolarla ancora?"}


## Le tappe a cui l'orologio e arrivato.
static func tappe_raggiunte(decade: int) -> Array:
	return TAPPE.filter(func(t): return int(t["decade"]) <= decade)


## La riga "Nel futuro:" di una voce, se l'orologio ha raggiunto la sua tappa; "" se no.
static func nel_futuro(nome: String, finale: Finale) -> String:
	if not NEL_FUTURO.has(nome) or not finale.aperto or finale.decade < int(NEL_FUTURO[nome][0]):
		return ""
	return "Nel futuro: " + String(NEL_FUTURO[nome][1])
