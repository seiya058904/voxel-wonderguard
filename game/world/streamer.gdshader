shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;
uniform float moment;
uniform float clasp_x;
varying vec3 cloth;
void vertex() {
	if(OUTPUT_IS_SRGB) { COLOR.rgb=sqrt(max(vec3(0.),COLOR.rgb)); }
	cloth=VERTEX;
	// Bend both faces as one ribbon. At x=0 a brass clasp pins it to
	// the carrier. The travelling fold is strongest at the free ends.
	float dist=abs(VERTEX.x-clasp_x);
	float span=smoothstep(.36,5.91,dist);
	float phase=2.586*moment-1.106*dist-.16*VERTEX.y;
	VERTEX.z+=span*(.394*sin(phase)+.139*sin(phase*2.044));
	VERTEX.y+=span*.374*cos(phase);
	NORMAL=normalize(NORMAL+vec3(.373*span*cos(phase),0.,0.));
}
void fragment() {
	float clasp=smoothstep(.126,.421,COLOR.g);
	float thread=.5+.5*cos(dot(cloth,vec3(4.751,1.117,3.314))+moment*.772);
	float glint=pow(max(0.,dot(reflect(-VIEW,NORMAL),vec3(-.32,.614,.721))),13.);
	ALBEDO=COLOR.rgb*(.861+.139*thread);
	EMISSION=COLOR.rgb*(.141+.237*thread+.634*clasp+.852*glint);
	ROUGHNESS=.658-.403*clasp;
	METALLIC=.516*clasp;
}
