shader_type spatial;
render_mode world_vertex_coords, specular_schlick_ggx;

uniform float moment = 0.0;
varying vec3 world_pos;
varying float stripe;
varying float fall;
varying float splinter;

void vertex() {
	if (OUTPUT_IS_SRGB) { COLOR.rgb=sqrt(max(COLOR.rgb,vec3(.0))); }
	vec3 center = MODEL_MATRIX[3].xyz;
	float h = max(0.001, length(MODEL_MATRIX[1].xyz));
	fall = 0.5 - (VERTEX.y - center.y) / h;
	stripe = fract(sin(center.x * 157.0 + center.z * 71.0) * 152.43);
	VERTEX.z += sin(moment * 4.6 + stripe * 6.28) * 0.019 * fall;
	splinter = INSTANCE_CUSTOM.r;
	if (splinter > 0.5) {
		float reach = min(1.0,0.41*h);
		float stream = sin(moment*3.183 + stripe*14.91);
		VERTEX.z += fall * (0.091+stream*0.068) * reach;
		if (splinter > 1.5) {
			VERTEX.y += fall*(0.363*stream+0.141*sin(moment*5.14+stripe*23.142));
			VERTEX.x += fall*0.064*sin(stripe*51.21);
		}
	}
	world_pos = VERTEX;
}

void fragment() {
	float p = floor(world_pos.y * 24.0) / 24.0;
	float a = fract(p * 0.79 + moment * (1.67 + stripe) + stripe * 5.5);
	float b = fract(p * 0.43 + moment * (1.13 + stripe * 0.49) + stripe * 3.13);
	float streak = step(0.86, a) * 0.237 + step(0.91, b) * 0.29;
	float white = smoothstep(0.89, 1.0, fall) + 1.0 - smoothstep(0.015, 0.14, fall);
	if (splinter > 0.5) {
		float rush = fract(p*0.217+moment*(0.869+stripe*0.312)+stripe*9.44);
		streak += smoothstep(0.76,0.97,rush) * 0.298;
		if (splinter > 1.5) {
			white += smoothstep(0.674,0.962,fall)*0.517;
		}
	}
	ALBEDO = mix(COLOR.rgb, vec3(0.74, 0.97, 1.0), min(1.0, streak + white * 0.61));
	float mist = (1.0-smoothstep(-5.69,-2.911,world_pos.y))*0.791;
	EMISSION = ALBEDO*(0.31+streak+0.124*white)+vec3(0.218,0.372,0.669)*mist;
	ROUGHNESS = 0.32;
	SPECULAR = 0.41;
}
