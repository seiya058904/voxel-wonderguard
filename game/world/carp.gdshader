shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment;
varying float lacquer;
varying float sheen;
varying float gradient;

void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz;
	int body = int(round(INSTANCE_CUSTOM.r));
	sheen = INSTANCE_CUSTOM.g;
	float h = (VERTEX.y-c.y) / max(length(MODEL_MATRIX[1].xyz),0.001);
	gradient = 1.0-clamp(0.5-h,0.0,1.0)*INSTANCE_CUSTOM.b;
	lacquer = smoothstep(0.23,0.53,COLOR.r-COLOR.b) * smoothstep(0.16,0.36,COLOR.g);
	if (OUTPUT_IS_SRGB) { COLOR.rgb = sqrt(COLOR.rgb); }
	float t = moment;
	sheen += smoothstep(0.973,1.0,sin(1.537*c.x + 2.851*c.y + t*1.818)) * 0.369 * lacquer;
	if (body == 1) {
		// Wave speed and amplitude increase towards the tips of both lobes.
		float s = smoothstep(13.16,22.94,VERTEX.x);
		float bend = t*1.577 - (VERTEX.x-13.14)*0.388;
		VERTEX.z += s * (sin(bend)*2.047 + sin(3.031*t+VERTEX.y*0.386)*0.298);
		VERTEX.y += s * (0.25*cos(bend*1.24)+0.063*sin(3.18*t-0.73*VERTEX.y));
		VERTEX.x -= s * 0.363 * sin(bend)*sin(bend);
	} else if (body == 2 || body == 3) {
		float start = body == 2 ? -10.983 : -1.692;
		float s = smoothstep(0.0,body == 2 ? 6.24 : 4.2,VERTEX.x-start);
		float stroke = 1.634*t-0.48*VERTEX.x + sign(VERTEX.z)*0.313;
		VERTEX.y += s * (sin(stroke)*0.578 + 0.116*cos(stroke*2.0));
		VERTEX.z += s * cos(stroke)*0.381*sign(VERTEX.z);
	} else if (body == 4) {
		float s = smoothstep(3.2,9.7,abs(VERTEX.z));
		float a = 1.61*t - abs(VERTEX.z)*1.127;
		VERTEX.x += s*(sin(a)*0.235+0.07*sin(a*2.0));
		VERTEX.y += s*0.244*cos(a+0.7);
		VERTEX.z += s*0.251*sin(a*0.67);
	} else if (body == 5) {
		// The enamel tassels swing from the gill pivots.
		float s = smoothstep(1.306,4.718,-VERTEX.y);
		VERTEX.x += s*0.313*sin(2.737*t+VERTEX.y*0.616);
		VERTEX.z += s*0.078*cos(t*2.737);
	} else if (body == 6) {
		float blink = fract(0.193*t+0.613);
		float close = 1.0-smoothstep(0.004,0.026,abs(blink-0.5));
		VERTEX.y = mix(VERTEX.y,-2.302,0.954*close);
	} else if (body == 7) {
		float jaw = 0.046*sin(1.931*t)+0.041*sin(0.841*t);
		VERTEX.y -= jaw*smoothstep(15.01,17.578,-VERTEX.x);
	}
}

void fragment() {
	vec3 skin = COLOR.rgb*gradient;
	ALBEDO = skin;
	ROUGHNESS = 0.791 - 0.418*lacquer;
	METALLIC = 0.191*lacquer;
	SPECULAR = 0.25+0.241*lacquer;
	// The belly gets a little reflected warmth from the layer of sunlit cloud.
	EMISSION = skin*(vec3(0.091,0.079,0.067)+sheen+0.091*lacquer);
}
