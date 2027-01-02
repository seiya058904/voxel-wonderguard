shader_type spatial;
render_mode world_vertex_coords;
uniform float moment;
varying vec3 p;
varying float splash;
void vertex() {
	vec3 pivot=MODEL_MATRIX[3].xyz;
	p=VERTEX;
	splash=INSTANCE_CUSTOM.r;
	if(OUTPUT_IS_SRGB) { COLOR.rgb=sqrt(max(vec3(.0),COLOR.rgb)); }
	if(splash>.5) {
		float a=fract(1.392*moment+7.932*pivot.x+5.713*pivot.z);
		VERTEX=pivot+(p-pivot)*(.11+a*(1.-a)*4.217);
		VERTEX+=vec3(.246*a*sin(pivot.x*137.),1.559*a-1.828*a*a,.361*a);
	} else {
		VERTEX.z+=.054*cos(moment*3.68+p.y*1.48+5.533*p.x);
	}
}
void fragment() {
	float v=.947*p.z-p.y;
	float f=p.x*8.+.789*sin(p.x*41.)+.341*p.z;
	float drape=.5+.5*sin(4.73*f+.619*cos(p.y*3.761+3.678*moment));
	float travel=moment*3.82;
	float run=.5+.5*cos(4.363*v+f*3.483-travel*2.18+sin(f*3.44));
	float crest=pow(run,6.)*(.218+.782*drape);
	float glint=pow(max(0.,dot(NORMAL,VIEW)),3.);
	vec3 base=mix(vec3(.003,.074,.346),COLOR.rgb,.17+.511*drape);
	ALBEDO=base*.436;
	EMISSION=base*(.446+.316*glint)+vec3(.316,1.052,1.253)*(.527*crest+.871*splash);
	ROUGHNESS=.31;
}
