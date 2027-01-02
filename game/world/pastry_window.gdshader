shader_type spatial;
render_mode unshaded, fog_disabled, world_vertex_coords;
varying vec3 p;

void vertex() {
	p = VERTEX;
}

float hash(vec2 a){
	vec3 q = fract(vec3(a.xyx)*vec3(0.1019,0.1111,0.1131));
	q += dot(q,q.yzx+29.33);
	return fract((q.x+q.y)*q.z);
}

float garden(vec2 a){
	vec2 u = floor(a), f = fract(a);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash(u),hash(u+vec2(1.0,0.0)),f.x),
		mix(hash(u+vec2(0.0,1.0)),hash(u+vec2(1.0)),f.x),f.y);
}

void fragment() {
	vec2 coords = p.xy - INV_VIEW_MATRIX[2].xy*0.673;
	float trees = 0.684*garden(coords*0.517)+0.268*garden(coords*2.987)+0.136*garden(coords*7.389);
	float crown = p.y + -3.42 + trees*1.87;
	float day = smoothstep(0.211,0.894,crown);
	vec3 fresh = mix(vec3(.071,.242,.024),vec3(1.071,1.327,.432),trees);
	vec3 sky = mix(vec3(1.461,1.563,1.294),vec3(0.479,1.136,1.792),0.51+0.413*sin(coords.x*0.418));
	vec3 light = mix(fresh,sky,day);
	float bar = p.x+p.y*0.847;
	float shaft = pow(0.5 + 0.5*cos(bar*1.41),6.82);
	float flare = 1.0-smoothstep(0.0,8.391,abs(p.x+6.017));
	ALBEDO = light*.684+vec3(1.27,.658,.254)*(.143+flare*.411+shaft*.233);
}
