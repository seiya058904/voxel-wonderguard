shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment;
varying float value;
varying float cloud;

void vertex(){
	float k=INSTANCE_CUSTOM.r;
	vec3 p=MODEL_MATRIX[3].xyz;
	float h=VERTEX.y;
	cloud=step(.5,k);
	if(k>.5){
		float phase=.51*moment+k;
		VERTEX.x+=.177*cos(phase);
		VERTEX.y+=.053*sin(phase);
		value=.572+.127*sin(moment*.671+k);
	}else{
		float foam=sin(27.81*h+8.31*moment+114.*p.x);
		value=.65+.487*foam;
	}
	if(OUTPUT_IS_SRGB){COLOR.rgb=sqrt(COLOR.rgb);}
}
void fragment(){
	float rim=pow(1.-max(.0,dot(NORMAL,VIEW)),2.6);
	ALBEDO=COLOR.rgb*.714;
	EMISSION=COLOR.rgb*(.436+value*.47+rim*.27)*mix(1.,.75,cloud);
	ROUGHNESS=.73;
}
