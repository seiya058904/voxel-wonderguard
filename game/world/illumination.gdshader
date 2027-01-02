shader_type spatial;
render_mode world_vertex_coords,diffuse_burley;

uniform float moment;
varying float lumens;
varying float metal;
varying float ice;
varying float pulse;

void vertex() {
	lumens=INSTANCE_CUSTOM.g;
	ice=smoothstep(.141,.631,COLOR.b-COLOR.r)*smoothstep(.074,.397,COLOR.g-COLOR.r);
	metal=smoothstep(.171,.64,COLOR.r-COLOR.b)*(1.-smoothstep(.37,.86,COLOR.b));
	pulse=.5+.5*cos(7.31*VERTEX.x-2.137*moment+VERTEX.y*1.163);
	if(OUTPUT_IS_SRGB){ COLOR.rgb=sqrt(COLOR.rgb); }
}
void fragment(){
	vec3 n=NORMAL;
	float edge=pow(clamp(1.-dot(n,VIEW),.0,1.),2.8);
	float sky=clamp(dot(n,vec3(-.417,.631,.487)),.0,1.);
	vec3 r=reflect(-VIEW,n);
	float gloss=pow(max(.0,dot(r,normalize(vec3(-.617,.51,.701)))),16.);
	vec2 uv=min(UV,1.-UV);
	float seam=step(.001,UV.x+UV.y)*(1.-smoothstep(.014,.081,min(uv.x,uv.y)));
	ALBEDO=COLOR.rgb*(.787+.233*sky+.134*seam);
	METALLIC=.09+.417*metal;
	ROUGHNESS=.574-.28*metal-.193*ice;
	SPECULAR=.287+.316*ice;
	EMISSION=COLOR.rgb*(lumens+.033+.079*seam+.136*metal*edge);
	EMISSION+=vec3(.039,.394,.937)*ice*(.31+.26*pulse+.417*edge+.914*gloss);
	EMISSION+=mix(vec3(.091,.067,.153),vec3(.936,.474,.153),metal)*(edge*.164+gloss*.471);
}
