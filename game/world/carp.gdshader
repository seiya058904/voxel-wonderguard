shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment;
varying float lacquer;
varying float sheen;
varying float gradient;
varying float iris;
varying float eyelid;
varying float inside;

void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz;
	int body = int(round(INSTANCE_CUSTOM.r));
	sheen = INSTANCE_CUSTOM.g;
	float h = (VERTEX.y-c.y) / max(length(MODEL_MATRIX[1].xyz),0.001);
	gradient = 1.0-clamp(0.5-h,0.0,1.0)*INSTANCE_CUSTOM.b;
	lacquer = smoothstep(0.23,0.53,COLOR.r-COLOR.b) * smoothstep(0.16,0.36,COLOR.g);
	if (OUTPUT_IS_SRGB) { COLOR.rgb = sqrt(COLOR.rgb); }
	float t = moment;
	iris = body == 6 ? 1.0 : 0.0;
	eyelid = 0.0;
	inside = 0.0;
	float swim = t*1.51 + 0.087*sin(3.02*t);
	float breath = 1.828*t + 0.223*cos(0.867*t);
	vec3 p = VERTEX;
	sheen += smoothstep(0.973,1.0,sin(1.537*c.x + 2.851*c.y + t*1.818)) * 0.369 * lacquer;
	if (body == 1) {
		// Wave speed and amplitude increase towards the tips of both lobes.
		float s = smoothstep(13.29,22.46,p.x);
		float bend = swim - (p.x-13.14)*0.332 + 0.096*p.y;
		float stroke = sin(bend)+0.145*sin(2.0*bend-0.33);
		VERTEX.z += s * (stroke*2.465 + sin(3.02*t+p.y*0.42)*0.257);
		VERTEX.y += s * (0.371*cos(bend*1.24)+0.106*sin(3.18*t-0.73*p.y));
		VERTEX.x -= s * 0.708 * stroke*stroke;
		float dz = s*(-0.806*cos(bend))+0.294*stroke;
		NORMAL = normalize(vec3(NORMAL.x-dz*NORMAL.z,NORMAL.y,NORMAL.z));
	} else if (body == 2 || body == 3) {
		float start = body == 2 ? -10.983 : -1.692;
		float s = smoothstep(0.0,body == 2 ? 6.24 : 4.2,VERTEX.x-start);
		float stroke = swim-0.312*(p.x-start)+sign(p.z)*0.313 + (body==3 ? -1.456 : 0.0);
		s = max(s,0.87*smoothstep(-3.2,-1.0,-10.577-p.x)*smoothstep(4.0,8.0,-p.y));
		float push = sin(stroke)+0.253*sin(2.0*stroke-0.743);
		VERTEX.y += s*(0.924*push +0.119*cos(stroke*2.0));
		VERTEX.z += s*(cos(stroke)*0.677+0.142*sin(2.683*p.y-stroke))*sign(p.z);
		VERTEX.x -= s*(0.274*cos(stroke)+0.172*push*push);
		NORMAL = normalize(vec3(NORMAL.x+s*0.369*cos(stroke)*NORMAL.y,NORMAL.y,NORMAL.z));
	} else if (body == 4) {
		float s = smoothstep(3.2,9.7,abs(VERTEX.z));
		float a = swim - abs(VERTEX.z)*1.127;
		VERTEX.x += s*(sin(a)*0.235+0.07*sin(a*2.0));
		VERTEX.y += s*0.406*cos(a+0.7);
		VERTEX.z += s*0.251*sin(a*0.67);
	} else if (body == 5) {
		// The enamel tassels swing from the gill pivots.
		float s = smoothstep(0.791,3.963,-VERTEX.y);
		VERTEX.x += s*0.242*sin(2.737*t+VERTEX.y*0.616);
		VERTEX.z += s*0.078*cos(t*2.737);
	} else if (body == 6) {
		float blink = fract(0.193*t+0.613);
		float close = 1.0-smoothstep(0.004,0.026,abs(blink-0.5));
		// Lids meet over a still spherical iris, catching the highlight at rest.
		float dy = VERTEX.y+2.302;
		eyelid = (dy+0.045+0.069*(c.x+15.149)*(c.x+15.149))*0.912;
		inside = close;
	} else if (body == 7) {
		float jaw = 0.098*sin(breath)+0.041*sin(0.841*t);
		VERTEX.y -= jaw*smoothstep(15.01,17.578,-VERTEX.x);
	} else if (body == 8) {
		float open = smoothstep(-14.66,-11.31,p.x);
		VERTEX.z += sign(p.z)*open*(0.096+0.113*sin(breath-0.783));
		VERTEX.y += 0.064*open*cos(breath-0.351);
	}
	float lift = smoothstep(0.249,3.589,-p.y);
	VERTEX.y += lift*(0.093*sin(swim-0.211*p.x)+0.047*sin(breath+p.x*0.072));
	VERTEX.z += lift*0.128*sin(swim-p.x*0.197);
}

void fragment() {
	float shut = iris*smoothstep(0.995,1.01,abs(eyelid)+inside*1.074);
	vec3 lid = mix(vec3(0.99,0.771,0.6),vec3(0.951,0.085,0.024),smoothstep(-0.065,0.095,eyelid));
	lid *= mix(0.036,1.0,smoothstep(0.037,0.079,abs(eyelid)));
	vec3 skin = mix(COLOR.rgb,lid,shut)*gradient;
	ALBEDO = skin;
	ROUGHNESS = 0.716 - 0.397*lacquer - 0.365*iris;
	METALLIC = 0.247*lacquer;
	SPECULAR = 0.266+0.241*lacquer+0.157*iris;
	// The belly gets a little reflected warmth from the layer of sunlit cloud.
	EMISSION = skin*(vec3(0.148,0.118,0.109)+sheen*(1.0-shut)+0.092*lacquer);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	vec2 pixel = max(fwidth(UV),vec2(0.001));
	vec2 uv = min(UV,1.-UV);
	vec2 band = (1.-smoothstep(vec2(.0),min(vec2(.137),pixel+.022),uv))*(1.-smoothstep(.087,.321,max(pixel.x,pixel.y)));
	vec2 roll = sign(UV-.5)*band;
	NORMAL = normalize(NORMAL+0.527*(roll.x*TANGENT+roll.y*BINORMAL));
	vec3 reflection = reflect(-VIEW,NORMAL);
	float pale = pow(max(dot(reflection,vec3(-.301,.632,.713)),.0),16.);
	float glint = pow(max(dot(reflection,vec3(.409,.456,.786)),.0),25.);
	float cut = max(band.x,band.y);
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),.0,1.),2.);
	EMISSION += vec3(1.,.646,.262)*lacquer*(.489*pale+.791*glint+.214*cut+.137*rim);
	EMISSION += vec3(.417,.608,.926)*iris*(1.-shut)*(.164*pale+.079*rim);
	EMISSION += (skin+.106)*.087*cut;
	ALBEDO *= 1.0-.129*cut;
#endif
}
