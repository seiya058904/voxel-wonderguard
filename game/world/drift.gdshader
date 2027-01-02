shader_type spatial;
render_mode world_vertex_coords, specular_disabled;

uniform float moment = 0.0;
varying float haze;

void vertex() {
	if (OUTPUT_IS_SRGB) { COLOR.rgb=sqrt(max(COLOR.rgb,vec3(.0))); }
	// One instanced mesh holds petals, milkweed, chimney puffs and pairs of
	// butterfly wings. The latter share a hinge and a flight phase.
	vec3 center = MODEL_MATRIX[3].xyz;
	int kind = int(round(INSTANCE_CUSTOM.r));
	float phase = INSTANCE_CUSTOM.b;
	float t = moment;
	haze = 0.0;
	if (kind == 1) {
		float u = fract(phase + t * (0.127 + 0.059 * phase));
		float flutter = sin(u * 6.283 + phase * 13.0);
		vec3 arm = VERTEX - center;
		float roll = u * 9.5 + flutter * 0.54;
		arm.xy = mat2(vec2(cos(roll), sin(roll)), vec2(-sin(roll), cos(roll))) * arm.xy;
		VERTEX = center + arm * max(0.02, sin(u * 3.14159));
		VERTEX += vec3(u * 1.51 + flutter * 0.235, -u * 2.58 + sin(u * 17.0) * 0.117, cos(u * 7.9 + phase * 10.3) * 0.384);
	} else if (kind == 2) {
		float u = fract(t * 0.307 + phase);
		float trans = 1.0 - smoothstep(0.58, 1.0, u);
		VERTEX = center + (VERTEX - center) * (0.71 + u * 0.51) * trans;
		VERTEX += vec3(u * (0.15 + u * 0.96) + 0.076 * sin(t * 1.61 + phase * 15.34), u * 2.61, u * 0.24);
		haze = 0.67;
	} else if (kind == 3) {
		float side = INSTANCE_CUSTOM.g;
		float cycle = t * 1.07 + phase * 16.5;
		float flap = 0.34 + sin(t * 33.0 + phase * 70.12) * 0.939;
		vec3 arm = VERTEX - center;
		arm.x += side * length(MODEL_MATRIX[0].xyz) * 0.51;
		arm.xy = mat2(vec2(cos(flap), side * sin(flap)), vec2(-side * sin(flap), cos(flap))) * arm.xy;
		VERTEX = center + arm + vec3(sin(cycle) * 0.58, sin(cycle * 2.1) * 0.118, cos(cycle * 1.7) * 0.337);
		haze = 0.29;
	} else if (kind == 4) {
		float u = fract(t * 0.132 + phase);
		VERTEX = center + (VERTEX - center) * max(0.02, sin(u * 3.14159));
		VERTEX += vec3(1.36 * u, 0.49 * sin(u * 4.0 + phase * 17.0), 0.31 * sin(u * 11.0));
		haze = 0.43;
	} else if (kind == 5) {
		float a = t * 0.49 + phase * 8.41;
		VERTEX += vec3(sin(a) * 0.31, sin(a * 1.48) * 0.41, cos(a * 0.67) * 0.255);
		haze = 1.0;
	} else if (kind == 6) {
		float u = fract(t * (0.097 + phase * 0.051) + phase);
		float a = u * 4.58 + phase * 18.7;
		VERTEX = center + (VERTEX - center) * smoothstep(0.0,0.133,u) * (1.0 - smoothstep(0.82,1.0,u));
		VERTEX += vec3(sin(a) * 0.37 + u * 1.63, -6.92 * u, cos(a * 1.539) * 0.35);
		haze = 0.84;
	} else if (kind == 7) {
		float u = fract(t * 2.37 + phase);
		float jump = 4.0 * u * (1.0 - u);
		vec3 aim = normalize(MODEL_MATRIX[0].xyz);
		vec3 side = normalize(MODEL_MATRIX[2].xyz);
		VERTEX = center + (VERTEX - center) * jump;
		VERTEX += (aim * (0.28 + 0.487 * phase) + side * sin(phase * 42.16) * 0.383) * u;
		VERTEX.y += jump * (0.101 + phase * 0.217);
		haze = 0.847;
	} else if (kind == 8) {
		float u = fract(phase + t * (0.047 + 0.043 * phase));
		vec3 v = VERTEX - center;
		float turn = 7.37 * u + phase * 3.71;
		v.xy = mat2(vec2(cos(turn),sin(turn)),vec2(-sin(turn),cos(turn))) * v.xy;
		VERTEX = center + v * smoothstep(0.0,0.14,u) * (1.0-smoothstep(0.84,1.0,u));
		VERTEX.x += 2.631 * u - 1.37 + 0.531 * sin(turn);
		VERTEX.y += 1.63 * sin(u * 3.14159) + 0.316 * cos(turn * 1.764);
		VERTEX.z += 0.644 * cos(turn);
		haze = 0.33;
	} else if (kind == 9) {
		float u = fract(phase+t*(.464+.327*phase));
		float s = sin(phase*73.65);
		VERTEX = center + (VERTEX-center)*sin(3.14159*u);
		VERTEX += vec3(.471*s*u,-u*(1.626+3.721*u),.231*sin(u*5.91+phase));
		haze = 1.743;
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	EMISSION = COLOR.rgb * haze;
	ROUGHNESS = 0.84;
}
