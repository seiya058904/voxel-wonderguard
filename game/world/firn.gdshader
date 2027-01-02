shader_type spatial;
render_mode world_vertex_coords;
uniform float moment;
varying float flash;
void vertex(){
	float shoal=INSTANCE_CUSTOM.r;
	float u=fract(.14*moment+shoal*.41);
	float t=moment*3.136+shoal*34.17;
	float jump=pow(max(.0,sin(t*.647)),5.);
	float arc=4.*u*(1.-u);
	VERTEX+=vec3((u-.5)*10.734,jump*.831+.056*sin(t)-1.08*(1.-arc),.421*sin(t*.37)-u*1.34);
	flash=sin(t)*.5+.5;
	if(OUTPUT_IS_SRGB){ COLOR.rgb=sqrt(COLOR.rgb); }
}
void fragment(){
	ALBEDO=COLOR.rgb;
	EMISSION=COLOR.rgb*(.657+.531*flash);
	ROUGHNESS=.276;
}
