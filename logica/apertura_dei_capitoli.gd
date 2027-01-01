class_name AperturaDeiCapitoli
extends RefCounted
## Le aperture dei capitoli dal 3 al finale comprate al reset (R-COS-1644, prompt 96): un capitolo si apre quando ci sono
## le sue condizioni di oggi e il suo nodo e comprato (R-COS-1450). Al reset il capitolo si guarda come prima, con il nodo
## (capitolo_4.gd ... capitolo_7.gd); se il nodo si compra al reset in cui le condizioni ci sono gia, il capitolo si apre a
## quel reset, dopo l'acquisto, e il giocatore puo comprare subito i nodi del capitolo. E quello che fa il simulatore
## (partita_dell_albero.py, apri_con_l_albero): le voci dell'apertura sono le stesse, e quelle che il simulatore da al
## reset dopo (il disco protoplanetario, le voci delle soglie) arrivano al reset dopo anche qui.
##
## E logica, senza schermo: Partita.compra_nodo la chiama; il risultato resta in Partita.ultima_apertura per la vista.
## Sta in un file suo perche partita.gd e vicino agli 80 KB (R-GEN-365).


## Dopo l'acquisto del nodo "id": se e l'apertura di un capitolo, e le condizioni del capitolo ci sono gia, il capitolo si
## apre adesso. Restituisce {"capitolo": numero, "voci": [voci arrivate]}, o vuoto se non si apre niente.
static func dopo_l_acquisto(p: Partita, id: String) -> Dictionary:
	var c := AlberoDegliElementi.capitolo_dell_apertura(id)
	if c == 0 or p.aperto_il_capitolo(c):
		return {}
	var voci := []
	match c:
		3:
			if not Classi.si_apre_il_capitolo_3(p.metallicita_totale.a_float(), p.album):
				return {}
			p.apri_il_capitolo(3)
		4:
			if not Capitolo4.si_apre(p.aperto_il_capitolo(3), p.banco.kilonove_totali, p.metallicita_totale.a_float()):
				return {}
			p.apri_il_capitolo(4)
		5:
			if not Capitolo5.si_apre(p.aperto_il_capitolo(4), p.metallicita_totale.a_float()):
				return {}
			p.apri_il_capitolo(5)
			# La Popolazione I arriva con l'apertura del capitolo 5 (R-COS-277), come nel simulatore (apri_il_capitolo_5).
			if p.album.copie_di(Capitolo4.POPOLAZIONE_1) == 0:
				p.album.aggiungi_copia(Capitolo4.POPOLAZIONE_1)
				voci.append(Capitolo4.POPOLAZIONE_1)
		6:
			if not Capitolo6.si_apre(p):
				return {}
			p.apri_il_capitolo(6)
			# La run che sta per partire e la run del Sole (R-COS-2285).
			Capitolo6.dopo_il_reset(p, {})
		7:
			if not Capitolo7.si_apre(p):
				return {}
			p.apri_il_capitolo(7)
			p.album.aggiungi_copia(Capitolo7.FONDO_COSMICO)
			voci.append(Capitolo7.FONDO_COSMICO)
		Finale.CAPITOLO:
			# Laniakea e gia arrivata (tutti i filamenti accesi): il finale si apre con il suo nodo (R-COS-1644).
			if not p.aperto_il_capitolo(7) or p.finale.aperto \
					or not (p.ragnatela.laniakea or p.album.copie_di(Ragnatela.LANIAKEA) >= 1):
				return {}
			voci = p.finale.apri(p, p.album.caso.randf() < Finale.PARTENZA_DELLA_FUSIONE)
		_:
			return {}
	return {"capitolo": c, "voci": voci}
