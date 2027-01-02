shader_type spatial;
render_mode world_vertex_coords, specular_schlick_ggx;

// 0 enchanted ink, 1 melted chocolate, 2 mint syrup, 3 molten basalt
uniform int kind = 0;
uniform float moment = 0.0;
varying vec3 pos;
varying float top;

void vertex() {
	pos = VERTEX;
	top = max(0.0,NORMAL.y);
}

float hash(vec2 v) {
	vec3 p = fract(vec3(v.xyx)*vec3(0.1031,0.1030,0.0973));
	p += dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}

void fragment() {
	vec3 p = floor(pos * vec3(24.0,42.0,34.0)) / vec3(24.0,42.0,34.0);
	float t = moment * (kind == 1 ? 0.527 : 1.0);
	float v = p.z - p.y * 1.16;
	float a = v - t*1.427;
	float b = p.x + 0.33 * top * sin(v*2.39-t*1.23 + p.x*0.682);
	float roll = sin(a*4.01 + b*7.1 + sin(a * 2.48 - p.x*7.0));
	float ring = sin(b*14.97 + roll*1.23 + cos(a*2.41));
	float trail = cos(b*27.01 - a*4.12 + roll*2.1);
	float streak = smoothstep(1.335,1.924,trail+roll) * smoothstep(-0.192,0.911,ring);
	float grain = hash(floor(vec2(b*32.0,v*39.0)));
	float glitter = smoothstep(0.891,1.0,ring)*smoothstep(0.862,0.986,grain);
	float shine = 0.64 + 0.236*ring + 0.221*roll;
	if (kind == 0) {
		vec3 ink = mix(vec3(0.002,0.011,0.084),vec3(0.002,0.048,0.581),shine);
		ALBEDO = ink*0.39;
		EMISSION = ink*0.519 + vec3(0.057,0.324,1.0) * (streak*1.08 + glitter*1.874);
		EMISSION += vec3(0.037,0.131,0.624) * smoothstep(0.813,0.959,trail);
		if (pos.y < -2.045 && top > 0.5) {
			vec2 dr = pos.xz - vec2(0.0,9.078);
			dr.x -= clamp(dr.x,-0.711,0.711);
			float r = length(dr);
			float rings = sin(r*24.7 - t*7.4 + 0.377*roll);
			float sink = 1.0-smoothstep(0.144,1.579,r);
			ALBEDO = ink * 0.173;
			EMISSION *= 0.124 + 0.37*sink;
			EMISSION += vec3(0.155,0.432,1.11)*sink*smoothstep(0.764,1.0,rings);
		}
	} else if (kind == 1) {
		float fall = smoothstep(-0.52,0.03,pos.y);
		float rib = cos(13.73 * (p.x - p.z*0.407) + sin(a*3.17)*0.32);
		float crease = smoothstep(0.75,0.99,rib)*fall;
		float agitation = length((p.xz - vec2(-12.36,-3.75))*vec2(0.87,1.12));
		float splash = smoothstep(0.53,0.96,cos(agitation*16.7 - t*11.7 + roll*0.61));
		splash *= (1.0-smoothstep(0.64,1.29,agitation))*(1.0-fall);
		ALBEDO = mix(vec3(0.043,0.008,0.011),vec3(0.204,0.043,0.019),0.31+0.34*shine+0.25*rib*fall);
		EMISSION = vec3(0.731,0.253,0.097)*(0.11*fall+0.28*streak + glitter*0.26 + 0.25*splash);
		EMISSION += vec3(0.55,0.28,0.19)*crease*(0.28+shine*0.113);
	} else if (kind == 3) {
		float falls = smoothstep(7.27,9.01,p.z);
		float ore = sin(5.18*b+1.46*roll+cos(v*3.72-t*2.31));
		ore = mix(ore,sin(19.7*p.x+2.73*p.z+.24*roll+.411*cos(v*2.33-t*4.66)),falls);
		float white = 1.-smoothstep(.046,.234,abs(ore));
		float veins = smoothstep(.708,.943,trail)*smoothstep(-.061,.84,roll);
		float slag = smoothstep(.38,.76,ore)*.69*(1.-falls);
		float heat = .58+.19*roll+.16*grain+.16*falls-slag;
		vec3 magma = vec3(1.684,.174,.004)*max(.14,heat);
		magma += vec3(1.71,.811,.036)*max(white,veins);
		ALBEDO = magma*.11;
		EMISSION = magma*mix(.51,1.319,smoothstep(-7.27,-4.41,p.y));
	} else {
		ALBEDO = mix(vec3(0.023,0.161,0.136),vec3(0.095,0.718,0.621),shine);
		EMISSION = vec3(0.419,0.887,0.862)*(0.49*streak + glitter*0.73);
	}
	ROUGHNESS = (kind==0 ? 0.309 : 0.231) + grain*0.047;
	SPECULAR = kind==0 ? 0.281 : 0.638;
	NORMAL = normalize(NORMAL + vec3(0.069*roll,0.087*ring,0.027*trail));
}
