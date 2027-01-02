shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment;
uniform vec3 umbilical;
varying float enamel;
varying float shimmer;
void vertex() {
	float u = INSTANCE_CUSTOM.r;
	enamel=step(0.,u);
	if (u<0.) {
		float sway=-u;
		VERTEX+=sway*umbilical;
		VERTEX.y+=sin(sway*3.14159)*.313*cos(sway*6.91-moment);
	} else {
		float phase=moment*1.367-u*8.173;
		float weight=smoothstep(.071,.319,abs(u-.51));
		VERTEX+=vec3(.086*cos(phase),.164*sin(phase),.129*cos(phase))*weight;
	}
	shimmer=pow(max(.0,cos(u*23.273-moment*3.417)),6.);
	if (OUTPUT_IS_SRGB){COLOR.rgb=sqrt(max(COLOR.rgb,vec3(0.)));}
}
void fragment(){
	float edge=pow(1.-max(.0,dot(VIEW,NORMAL)),2.71);
	float glint=pow(max(.0,dot(reflect(-VIEW,NORMAL),normalize(vec3(-.591,.33,.489)))),18.);
	float green=smoothstep(.046,.268,COLOR.g-COLOR.r);
	ALBEDO=COLOR.rgb;
	ROUGHNESS=.347;
	METALLIC=.137+.267*(1.-green);
	EMISSION=COLOR.rgb*(.09+.146*enamel+.173*edge);
	EMISSION+=mix(vec3(.867,.463,.064),vec3(.16,1.,.511),green)*(.671*glint+shimmer*.161+.213*edge);
}
