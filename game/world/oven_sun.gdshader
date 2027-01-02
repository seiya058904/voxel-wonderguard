shader_type spatial;
render_mode blend_add, depth_draw_never, fog_disabled, cull_disabled, unshaded;
uniform float moment = 0.;
void fragment(){
	float bar=1.-smoothstep(.21,.493,abs(UV.x-.5));
	float streak=.709+.202*sin(52.*UV.x+.286*moment)+.086*sin(UV.x*26.-moment*.37);
	float cast=smoothstep(.0,.176,UV.y)*(1.-smoothstep(.29,.897,UV.y));
	ALBEDO=vec3(1.63,.719,.287);
	ALPHA=bar*streak*cast*.133;
}
