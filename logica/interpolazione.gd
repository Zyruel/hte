class_name Interpolazione
extends RefCounted
## Leggere una tabella tra una riga e l'altra. Ogni riga comincia con la sua grandezza (una massa, una sacca), dalla piu
## piccola alla piu grande; i valori li mescola chi chiama, con lerpf(valore di a, valore di b, peso).


## Le due righe attorno a x e il peso della seconda, sul logaritmo della grandezza: [a, b, peso]. Fuori dalla tabella
## resta la riga di bordo, due volte e con peso 0.
static func in_scala_logaritmica(righe: Array, x: float) -> Array:
	var ultima := righe.size() - 1
	if x <= righe[0][0]:
		return [0, 0, 0.0]
	if x >= righe[ultima][0]:
		return [ultima, ultima, 0.0]
	var i := 0
	while righe[i + 1][0] <= x:
		i += 1
	return [i, i + 1, (log(x) - log(righe[i][0])) / (log(righe[i + 1][0]) - log(righe[i][0]))]
