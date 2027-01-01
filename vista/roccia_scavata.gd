class_name RocciaScavata
extends Resource
## Le facce di una stella di roccia della discesa, gia divise e gia in luce: calcolarle all'avvio costerebbe secondi sul
## telefono. Le scrive prova_a_mano/scava_la_roccia.gd, e le mostra RocciaDellaDiscesa. Una faccia e il suo numero.

## I punti, in punti della discesa, e i tre di ogni faccia.
@export var punti: PackedVector2Array
@export var facce: PackedInt32Array
## Lo strato di ogni faccia, e se sta nella meta di sotto della stella, quella che l'esplosione rompe.
@export var strato: PackedByteArray
@export var di_sotto: PackedByteArray
@export var ultimo_strato: int
## Tre colori per faccia, scritti come interi: intera, sull'orlo di uno scavo, in fondo. E il suo arancio, vicino a un
## nodo che si compra.
@export var colori: PackedInt64Array
@export var arancio: PackedInt64Array
## Chi scava: i nomi, e per ogni faccia, da "da_chi" della faccia a quello della faccia dopo, quale nome e quanto (1 orlo,
## 2 fondo). Lo stesso per la luce arancio.
@export var nomi: PackedStringArray
@export var da_chi: PackedInt32Array
@export var chi_scava: PackedInt32Array
@export var quanto_scava: PackedByteArray
@export var da_quale_luce: PackedInt32Array
@export var chi_illumina: PackedInt32Array
@export var quanto_illumina: PackedFloat32Array
