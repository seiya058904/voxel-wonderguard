shader_type spatial;
render_mode world_vertex_coords;

uniform bool maple = false;
varying vec3 pos;

void vertex() { pos = VERTEX; }

float hash(vec2 cell) {
	vec3 p = fract(vec3(cell.xyx)*vec3(0.1031,0.1030,0.0973));
	p += dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}

float noise(vec2 uv) {
	vec2 base = floor(uv);
	vec2 f = fract(uv);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash(base),hash(base+vec2(1.0,0.0)),f.x),
		mix(hash(base+vec2(0.0,1.0)),hash(base+vec2(1.0,1.0)),f.x),f.y);
}

void fragment() {
	vec2 p = pos.xz;
	float board = floor(p.y * 0.481);
	float bias = hash(vec2(board,3.16));
	float seam = abs(fract(p.y * 0.481) - 0.5) * 2.0;
	float curl = 0.091 * noise(p*vec2(0.699,1.358)) + 0.13 * noise(p*vec2(0.237,1.8));
	float grain = noise(vec2(p.x * 0.832, (p.y + curl) * 11.6 + 17.0*bias));
	float fine = noise(vec2(p.x * 1.034, p.y*84.0 + grain*7.34));
	float power = 0.61 + grain*0.19 + fine*0.229 + bias*0.11;
	vec3 tone = maple ? vec3(0.409,0.189,0.091) : vec3(0.111,0.034,0.021);
	ALBEDO = tone * power * (1.0-0.57*smoothstep(0.989,1.0,seam));
	ROUGHNESS = 0.466 + 0.244*grain;
	SPECULAR = 0.312;
}
