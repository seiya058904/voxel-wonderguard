shader_type spatial;
render_mode world_vertex_coords,unshaded,blend_add,depth_draw_never;
uniform float moment;
varying float pulse;
void vertex(){
	float v=INSTANCE_CUSTOM.r;
	pulse=.397+.763*smoothstep(-.16,.83,sin(moment*1.436+.117*v));
}
void fragment(){
	vec3 light=COLOR.rgb;
	float sparkle=pow(max(.0,cos(UV.x*9.41+UV.y*4.26-moment*11.49)),4.);
	ALBEDO=light*(1.375+sparkle*.749)+vec3(.137)*sparkle;
	ALPHA=clamp(.911*pulse,0.,1.);
}
