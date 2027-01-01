class_name MiniaturaDellAlbero
extends RefCounted
## I conti sui nodi che una classe di stella serve (R-COS-1894, R-COS-2335): i nodi che chiedono un elemento che lei fa, e
## quanti ne restano da aprire. Nonostante il nome, qui non si disegna niente: la miniatura dell'albero sulla carta di
## una classe, sul telefono, e una macchia di pochi punti (R-COS-1907).
## I conti li usano la riga Nell'albero di Scegli la stella (scelta_della_stella.gd) e le prove dei prezzi: e logica di
## sola lettura sulla partita, senza schermo (la sola cosa che prende dalla vista e dove sta un nodo, per scegliere il
## primo).

## I nodi che la classe serve: quelli che chiedono un elemento che lei fa (R-COS-2335).
static func nodi_serviti(la_classe: String) -> Array:
	var ids := []
	for id in Albero.PREZZI_IN_ELEMENTI:
		if Albero.classe_del_prezzo(id) == la_classe:
			ids.append(id)
	return ids


## Quanti nodi serviti dalla classe sono ancora da aprire, tra quelli che il giocatore vede (R-COS-1442): gli altri non si
## contano, per non dire dove sta cio che non ha ancora scoperto.
static func quanti_da_aprire(p: Partita, la_classe: String) -> int:
	var quanti := 0
	for id in nodi_serviti(la_classe):
		if p.nodo_visibile(id) and not AlberoDegliElementi.aperto(p.albero, id):
			quanti += 1
	return quanti


## Il nodo a cui porta la riga Nell'albero (R-COS-1931): il piu in alto nella discesa tra quelli serviti dalla classe che il
## giocatore vede e non ha aperto; vuoto se non ce n'e.
static func primo_da_aprire(p: Partita, la_classe: String) -> String:
	var posizioni := FormaDellAlbero.posizioni()
	var scelto := ""
	for id in nodi_serviti(la_classe):
		if p.nodo_visibile(id) and not AlberoDegliElementi.aperto(p.albero, id) \
				and (scelto == "" or posizioni[id].y < posizioni[scelto].y):
			scelto = id
	return scelto


