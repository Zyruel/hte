class_name TestoDelCuore
extends RefCounted
## Che cosa dicono il cuore della Run a due viste (R-COS-1971 - R-COS-1975) e l'avviso di fine vita (R-COS-736). Il
## prodotto della fine vita e quello vero della run (R-COS-1630): il ferro per le massicce, il carbonio per l'intermedia,
## e per le prime stelle l'ultimo del loro strato, che non e il ferro. Solo conti e testo: la vista li scrive.


## La parte del prodotto di fine vita gia fatta, "18%". Fino all'avviso non arriva a 100.
static func percento(partita: Partita) -> String:
	if partita.avviso:
		return "100%"
	return "%d%%" % clampi(floori(StratiDellaRun.quota_del_cuore(partita) * 100.0), 0, 99)


## Nella vista stella, in grande nel cuore: quanto e pieno; pieno, la metallicita che il reset darebbe (R-COS-2091).
static func grande(partita: Partita) -> String:
	if partita.avviso:
		return "+%s" % partita.metallicita_del_reset().testo()
	return percento(partita)


## Sotto il numero grande: la metallicita che il reset darebbe adesso (R-COS-737); pieno, il nome della fine.
static func piccolo(partita: Partita) -> String:
	if partita.avviso:
		return partita.nome_del_reset()
	return "+%s adesso" % partita.metallicita_del_reset().testo()


## Nella vista strati, la prima riga del cuore.
static func titolo(partita: Partita) -> String:
	if partita.avviso:
		return "%s · +%s" % [partita.nome_del_reset(), partita.metallicita_del_reset().testo()]
	return "Il cuore, %s" % percento(partita)


## Nella vista strati, la seconda riga del cuore: che cosa succede, con il prodotto di fine vita di questa run.
static func frase(partita: Partita) -> String:
	var prodotto := Nomi.numero(partita.prodotto_di_fine_vita())
	if Classi.finale(partita.classe) == Classi.CATTURA_LENTA:
		# Il cuore dell'intermedia e il nucleo di carbonio e ossigeno (R-COS-1975).
		if not partita.avviso:
			return "Quando è tutto %s e %s si apre la cattura lenta" % [prodotto, Nomi.numero("ossigeno")]
		var cresciuto := "Il nucleo è cresciuto del %s%%" % _decimale(partita.crescita_del_nucleo() * 100.0)
		if partita.arrivata_alla_fine():
			return cresciuto + ": gli automatismi l'avrebbero già chiuso"
		return cresciuto + "; al %s%% gli automatismi chiudono" % _decimale(Partita.percento_della_chiusura())
	if partita.stella_ferma():
		return "La stella si è fermata e aspetta la fine"
	if partita.avviso:
		return "Il nucleo è tutto %s: la stella è alla fine" % prodotto
	return "Quando è tutto %s la stella esplode" % prodotto


## Il riquadro dell'avviso di fine vita (R-COS-736). Per l'intermedia: il nucleo e di carbonio e ossigeno, la cattura
## lenta e aperta, di quanto e cresciuto il nucleo, e la chiusura, dove gli automatismi resettano (R-COS-652). La soglia
## della nana bianca rara non si dice: si scopre (scelta di design del 2026-11-23).
static func avviso(partita: Partita) -> String:
	var metallicita := partita.metallicita_del_reset().testo()
	var fine := partita.nome_del_reset().to_lower()
	if Classi.finale(partita.classe) == Classi.CATTURA_LENTA:
		var testo := "Il nucleo è tutto %s e %s: si è aperta la cattura lenta. Il nucleo è cresciuto del %s%%" % [
			Nomi.elemento("carbonio"), Nomi.elemento("ossigeno"), _decimale(partita.crescita_del_nucleo() * 100.0)]
		# Se gli automatismi avrebbero gia chiuso la stella lo dice la partita, con lo stesso conto degli automatismi.
		if not partita.arrivata_alla_fine():
			testo += "; al %s%% gli automatismi chiudono la stella." % _decimale(Partita.percento_della_chiusura())
		else:
			testo += ": gli automatismi avrebbero già chiuso la stella, tu puoi aspettare ancora."
		return testo + " La %s dà %s di metallicità." % [fine, metallicita]
	# La stella molto massiccia si ferma all'avviso (R-COS-223, R-COS-228).
	var stato := "si è fermata e aspetta la fine" if partita.stella_ferma() else "è alla fine"
	return "Il nucleo è tutto %s: la stella %s. La %s dà %s di metallicità." % [
		Nomi.elemento(partita.prodotto_di_fine_vita()), stato, fine, metallicita]


## La riga della finestra dell'offline quando l'avviso e arrivato mentre il giocatore era via.
static func avviso_offline(partita: Partita) -> String:
	if Classi.finale(partita.classe) == Classi.CATTURA_LENTA:
		return "Intanto il nucleo è diventato tutto %s e %s, e la cattura lenta è arrivata alla chiusura: la nebulosa è pronta." % [
			Nomi.elemento("carbonio"), Nomi.elemento("ossigeno")]
	return "Intanto il nucleo è diventato tutto %s: la %s è pronta." % [
		Nomi.elemento(partita.prodotto_di_fine_vita()), partita.nome_del_reset().to_lower()]


## Un numero con un decimale e la virgola italiana.
static func _decimale(x: float) -> String:
	return ("%.1f" % x).replace(".", ",")
