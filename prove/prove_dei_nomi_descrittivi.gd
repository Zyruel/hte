extends "res://prove/base_delle_prove.gd"
## Le prove dei nomi descrittivi delle voci e degli achievement (prompt 64, scelte di design del 2026-11-23,
## Deciso per ora: R-COS-854, R-COS-856 e la colonna "Nome descrittivo" delle tabelle degli album).
## Stanno in un file a parte, come tutte le prove dal 2026-11-23 (A-GEN-090): le lancia prove.gd, dal suo elenco, e
## usano il suo "controlla", cosi il conto delle prove riuscite e uno solo.

## Dal prompt 81 eredita da base_delle_prove.gd, come gli altri file: la base ha "prove", il lanciatore, e l'esegui che
## trova da sola le funzioni di prova.

const DATI_ALBUM := preload("res://logica/dati_degli_album.gd")
const ACHIEVEMENT := preload("res://logica/achievement.gd")


## Le voci di Destini stellari del capitolo 1 hanno il nome descrittivo; il Grumo e il Raggio tengono il loro.
func prova_delle_voci_del_capitolo_1() -> void:
	prove.controlla(Nomi.voce("Resto di supernova") == "Nube in espansione"
		and Nomi.voce("Stella di neutroni") == "Nocciolo di venticinque chilometri"
		and Nomi.voce("Magnetar") == "Nocciolo calamita",
		"le voci di Destini stellari del capitolo 1 hanno il nome descrittivo")
	prove.controlla(Nomi.voce("Grumo di gas in caduta") == "Grumo di gas in caduta"
		and Nomi.voce("Raggio cosmico") == "Raggio cosmico", "il Grumo e il Raggio tengono il loro nome")


## Un elemento dentro un nome descrittivo diventa il numero nel tassello (R-COS-789).
func prova_degli_elementi_nei_nomi() -> void:
	prove.controlla(Nomi.voce("Nana bianca di carbonio e ossigeno") == "Brace di {6} e {8}"
		and Nomi.voce("Nana bianca di elio") == "Brace di {2}", "le braci dicono i loro elementi con il tassello")


## I nomi degli achievement (R-COS-856), dalle chiavi con cui achievement.gd li salva.
func prova_degli_achievement() -> void:
	prove.controlla(Nomi.achievement("10 reset") == "10 generazioni"
		and Nomi.achievement("1000 reset") == "1000 generazioni", "un numero di reset: le generazioni")
	var ceneri := [Nomi.achievement("Gruppo di risorse: fusione dell'idrogeno"),
		Nomi.achievement("Gruppo di risorse: fusione dell'ossigeno"),
		Nomi.achievement("Gruppo di risorse: fusione del silicio")]
	prove.controlla(ceneri == ["Le ceneri del primo combustibile", "Le ceneri di quello che torna",
		"Le ceneri dell'ultimo combustibile"], "un gruppo di risorse: le ceneri del combustibile, con l'articolo giusto: %s" % str(ceneri))
	prove.controlla(Nomi.achievement("Gruppo di voci: la luce della supernova") == "La catena della luce",
		"il gruppo di voci della luce della supernova")
	var presi := [Nomi.achievement(ACHIEVEMENT.nome_dell_evento("Grumo di gas in caduta", 10)),
		Nomi.achievement(ACHIEVEMENT.nome_dell_evento("Berillio-8", 5)),
		Nomi.achievement(ACHIEVEMENT.nome_dell_evento("Raggio cosmico", 20))]
	prove.controlla(presi == ["10 grumi afferrati", "5 attimi afferrati", "20 raggi afferrati"],
		"gli eventi tappati: la cosa presa al volo: %s" % str(presi))
	# Ogni achievement che il gioco puo dare ha un nome scelto: nessuno esce con la chiave interna.
	var interni := []
	for n in ACHIEVEMENT.NUMERI_DI_RESET:
		interni.append("%d reset" % n)
	for evento in ACHIEVEMENT.TOCCHI_DEGLI_EVENTI:
		for q in ACHIEVEMENT.TOCCHI_DEGLI_EVENTI[evento]:
			interni.append(ACHIEVEMENT.nome_dell_evento(evento, q))
	for g in ACHIEVEMENT.GRUPPI_DI_VOCI:
		interni.append("Gruppo di voci: " + g)
	var senza_nome := []
	for n in interni:
		var a := Nomi.achievement(n)
		if a == n or "reset" in a or "tocchi" in a or "Gruppo" in a:
			senza_nome.append(n)
	prove.controlla(senza_nome.is_empty(), "ogni achievement ha il suo nome: %s" % str(senza_nome))


## Nessuna voce del prototipo che ha un nome descrittivo esce a schermo con il nome umano.
func prova_che_nessun_nome_umano_resti() -> void:
	var umani := []
	for v in DATI_ALBUM.VOCI:
		if Nomi.VOCI.has(v["nome"]) and Nomi.voce(v["nome"]) == v["nome"]:
			umani.append(v["nome"])
	prove.controlla(umani.is_empty(), "le voci con un nome descrittivo non escono con il nome umano: %s" % str(umani))
