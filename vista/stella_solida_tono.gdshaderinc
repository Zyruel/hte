// Il tono delle facce della stella della Run in 3D, per i due shader che la disegnano (stella_solida.gdshader e
// stella_solida_pelle.gdshader). Un .gdshaderinc e un pezzo di shader che altri includono.
//
// La luce e fissa, da sinistra in alto e da davanti (R-COS-1994): e la stella che gira. Il renderer di
// compatibilita disegna i colori dello shader cosi come arrivano, senza convertirli.

// La direzione della luce nello spazio della camera: x a destra, y in su, z verso chi guarda.
const vec3 LUCE = vec3(-0.5171, 0.6166, 0.5867);
const vec3 CHIARO = vec3(1.0, 0.956, 0.878);
const vec3 SCURO = vec3(0.043, 0.067, 0.125);

// "quanto" sopra zero schiarisce la faccia verso il chiaro, sotto zero la porta verso il blu notte.
vec3 tono(vec3 colore, float quanto) {
	if (quanto > 0.0) {
		return mix(colore, CHIARO, min(1.0, quanto) * 0.62);
	}
	return mix(colore, SCURO, min(1.0, -quanto) * 0.72);
}

// Quanto la faccia guarda la luce. La normale si gira verso chi guarda: delle pareti si vede il lato di dentro.
float verso_la_luce(vec3 normale, vec3 vista) {
	vec3 n = normalize(normale);
	if (dot(n, vista) < 0.0) {
		n = -n;
	}
	return dot(n, LUCE);
}
