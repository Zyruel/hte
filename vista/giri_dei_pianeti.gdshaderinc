// Quanti giri interi fa, in un moto, cio che sta a "lontano" dal centro: "dentro" giri al raggio di dentro, di meno piu
// in fuori, come i pianeti (Keplero). Giri interi, almeno uno, cosi alla fine la figura e quella di prima.
float giri_interi(float dentro, float raggio, float lontano, float sorte) {
	return max(floor(dentro * pow(raggio / max(lontano, raggio), 1.5) + sorte), 1.0);
}
