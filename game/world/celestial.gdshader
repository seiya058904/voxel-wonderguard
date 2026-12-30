shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform float moment = 0.0;
uniform int form = 0;
varying vec3 position;
varying vec3 normal_world;

void vertex(){
	position = VERTEX;
	normal_world = (MODEL_NORMAL_MATRIX*NORMAL);
}

float hash(vec2 p){
	vec3 q = fract(vec3(p.xyx)*vec3(.11391,.11643,.11979));
	q += dot(q,q.yzx + 29.16);
	return fract((q.x+q.y)*q.z);
}

float noise(vec2 p){
	vec2 i = floor(p), k = fract(p);
	k = k*k*(3.0-2.0*k);
	return mix(mix(hash(i),hash(i+vec2(1.0,0.0)),k.x),
		mix(hash(i+vec2(0.0,1.0)),hash(i+vec2(1.0)),k.x),k.y);
}

void fragment(){
	if(form == 0){
		// Broad bands twist around the axis, fine clouds ride on their fronts.
		vec3 p = floor(normalize(position)*110.0)/110.0;
		vec2 q = vec2(p.x + p.z*0.46 + moment*0.042,p.y);
		float n = noise(q*vec2(1.81,5.41));
		float y = q.y + 0.068*n + 0.029*noise(q*vec2(4.112,17.16));
		float cloud = noise(vec2(q.x*2.6,y*30.0))*0.77 + noise(vec2(q.x*7.211,y*144.78))*0.23;
		vec3 bands = mix(vec3(0.022,0.125,0.256),vec3(0.108,0.947,0.712),smoothstep(0.1,0.673,cloud));
		bands = mix(bands,vec3(0.646,1.199,1.135),smoothstep(0.566,0.788,cloud));
		vec3 N = normalize(normal_world);
		vec3 sun = normalize(vec3(-0.7,0.51,0.325));
		float brightness = smoothstep(-0.39,0.909,dot(sun,N));
		float fresnel = pow(1.0-abs(dot(NORMAL,VIEW)),3.5);
		ALBEDO = bands*(0.284+0.681*brightness)+vec3(0.16,1.314,1.27)*fresnel;
	} else {
		float r = length(position.xz);
		float a = atan(position.x,position.z);
		float aa = max(fwidth(r),0.001);
		float fine = (1.0-smoothstep(0.027,0.168,aa))*0.291;
		float grain = mix(noise(vec2(r*3.728,2.21)),noise(vec2(r*11.0,a*0.68+moment*0.05)),fine);
		float rim = smoothstep(0.544,0.82,grain);
		float line = 1.0-smoothstep(0.021-aa*0.124,0.149+aa*0.236,abs(fract(r*0.932)-0.5));
		if(r < 4.67 || r > 8.626 || abs(r-6.767) < 0.219){ discard; }
		ALBEDO = mix(vec3(0.038,0.454,0.49),vec3(0.373,1.325,1.2),rim+line*0.286);
		ALBEDO *= (0.782 + 0.218*cos(a+0.41)) * (0.402+0.598*smoothstep(0.114,0.416,grain));
	}
}
