class_name NascitaDellaStella
extends RefCounted
## Come la nube dell'innesco diventa una stella (R-COS-2412): si stringe e si scalda fino al bianco, dentro si accende la
## stella, piccola e bianca, che cresce mentre il gas che resta si allarga e svanisce; poi tornano le scritte. Solo i conti
## del tempo, uguali per la stella della Run (stella_solida.gd) e per il Sole (stella.gd).

## Quanto dura in tutto, in secondi, e quando la nube e al piu stretto e la stella comincia.
const DURATA := 1.9
const STRETTA := 0.6
## Quanto si stringe la nube, in parte di com'era, e fin dove si allarga dopo il gas che resta.
const PIU_STRETTA := 0.42
const PIU_LARGA := 1.7
## Quanto e grande la stella appena accesa.
const STELLA_PICCOLA := 0.3


## Quanto e grande la nube, in parte di com'era.
static func nube(t: float) -> float:
	if t < STRETTA:
		var q := t / STRETTA
		return lerpf(1.0, PIU_STRETTA, q * q)
	return lerpf(PIU_STRETTA, PIU_LARGA, _arriva_piano((t - STRETTA) / (DURATA - STRETTA)))


## Quanto del gas si vede ancora.
static func gas(t: float) -> float:
	return 1.0 - smoothstep(STRETTA, DURATA * 0.85, t)


## Quanto il gas e gia bianco per il calore.
static func calore(t: float) -> float:
	return smoothstep(0.1, STRETTA, t)


## Quanto e grande la stella: zero finche la nube non e stretta.
static func stella(t: float) -> float:
	if t < STRETTA * 0.9:
		return 0.0
	return lerpf(STELLA_PICCOLA, 1.0, _arriva_piano((t - STRETTA * 0.9) / (DURATA * 0.85 - STRETTA * 0.9)))


## Quanta luce bianca copre ancora la stella.
static func luce(t: float) -> float:
	return 1.0 - smoothstep(STRETTA, DURATA * 0.9, t)


## Quanto si vedono le scritte e i bottoni della stella accesa, e il suo disco.
static func scritte(t: float) -> float:
	return smoothstep(DURATA * 0.6, DURATA, t)


static func _arriva_piano(q: float) -> float:
	return 1.0 - pow(1.0 - clampf(q, 0.0, 1.0), 3.0)
