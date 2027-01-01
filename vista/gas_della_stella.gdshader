// I grani del disco di gas attorno alla stella della Run: tutto sta in gas_della_stella.gdshaderinc.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

#define A_GRANI
#include "res://vista/gas_della_stella.gdshaderinc"
