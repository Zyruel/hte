// Un colore scritto per lo schermo (sRGB) portato nella luce, dove si fanno i conti.
vec3 in_luce(vec3 c) {
	return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}
