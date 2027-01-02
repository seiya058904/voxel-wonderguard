shader_type spatial;
render_mode cull_disabled,world_vertex_coords;
uniform float moment;
varying float pearl;
varying vec3 tint;
void vertex(){
	tint=OUTPUT_IS_SRGB ? COLOR.rgb:pow(COLOR.rgb,vec3(2.2));
	pearl=.5+.5*cos(VERTEX.x*4.663+VERTEX.y*3.171-1.816*moment);
}
void fragment(){
	float glint=pow(1.-abs(dot(NORMAL,VIEW)),2.613);
	if(!FRONT_FACING){NORMAL=-NORMAL;}
	ALBEDO=tint*.711;
	EMISSION=tint*vec3(.317,.471,.561)+glint*vec3(.269,.94,.66)+vec3(.016,.186,.143)*pearl;
	ROUGHNESS=.392;
	SPECULAR=.346;
}
