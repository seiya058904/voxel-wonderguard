shader_type spatial;
render_mode world_vertex_coords, specular_disabled;

uniform float moment = 0.0;

void vertex() {
	if (OUTPUT_IS_SRGB) { COLOR.rgb=sqrt(max(COLOR.rgb,vec3(.0))); }
	vec3 center = MODEL_MATRIX[3].xyz;
	float seed = fract(sin(center.x * 44.13 + center.z * 131.0) * 319.7);
	if (INSTANCE_CUSTOM.r > 1.5) {
		float phase = INSTANCE_CUSTOM.b;
		if (INSTANCE_CUSTOM.r < 2.5) {
			float distance = max(INSTANCE_CUSTOM.g,0.19);
			float u = fract(moment * (1.91 + 0.59*phase) / sqrt(distance) + phase);
			float amount = smoothstep(0.0,0.071,u)*(1.0-smoothstep(0.847,1.0,u));
			VERTEX = center + (VERTEX - center) * amount;
			VERTEX.x += u*(phase-0.5)*min(1.77,distance*0.241);
			VERTEX.y -= distance*u*(0.261+u*0.739);
			VERTEX.z += u*(0.69*seed+0.244)*min(1.0,distance*0.718);
		} else {
			float u = fract(moment*(0.814+phase*0.378)+phase);
			float pulse = 4.0*u*(1.0-u);
			VERTEX = center + (VERTEX - center)*pulse;
			VERTEX.x += u*0.926*(phase-0.5);
			VERTEX.y += pulse*0.517-u*0.431;
			VERTEX.z += u*(seed-0.5)*0.461;
		}
	} else {
		float cycle = fract(seed + moment * (1.21 + seed * 0.62));
		float life = 4.0 * cycle * (1.0 - cycle);
		float s = mix(1.0, max(0.01, life), INSTANCE_CUSTOM.r);
		VERTEX = center + (VERTEX - center) * s;
		VERTEX.y += 0.048 * sin(moment * 4.1 + seed * 6.283);
		VERTEX.y += life * (0.24 + seed * 0.51) * INSTANCE_CUSTOM.r;
		VERTEX.z += cycle * (0.6 - seed * 0.44) * INSTANCE_CUSTOM.r;
		VERTEX.x += cycle * (seed - 0.5) * 0.65 * INSTANCE_CUSTOM.r;
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	EMISSION = COLOR.rgb * 0.3;
	ROUGHNESS = 0.38;
}
