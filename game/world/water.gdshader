shader_type spatial;
render_mode cull_back, depth_draw_always, specular_schlick_ggx;

uniform sampler2D screen_color : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform float moment = 0.0;
uniform int detail = 3;
uniform bool meadow = false;
uniform vec3 deep : source_color = vec3(0.003, 0.165, 0.28);
uniform vec3 shallows : source_color = vec3(0.02, 0.55, 0.54);
uniform vec3 sky : source_color = vec3(0.58, 0.88, 1.0);
varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec3 at_depth(vec2 at, mat4 inverse_projection) {
	float depth = textureLod(scene_depth, at, 0.0).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	depth = depth * 2.0 - 1.0;
#endif
	vec4 clip = inverse_projection * vec4(at * 2.0 - 1.0, depth, 1.0);
	return clip.xyz / clip.w;
}

vec3 reflected_color(vec3 view_pos, vec3 ray, mat4 projection, mat4 inverse_projection) {
	vec3 color = sky;
	// Restrict tracing to the streams. The cliff faces and wheel sit a few
	// metres from the water; beyond them the island opens directly to sky.
	if (detail >= 2) {
		int samples = detail == 3 ? 15 : 7;
		for (int i = 1; i <= samples; i++) {
			float f = float(i) / float(samples);
			vec3 pos = view_pos + ray * (0.06 + 3.7 * f * f);
			vec4 clip = projection * vec4(pos, 1.0);
			vec2 uv = clip.xy / clip.w * 0.5 + 0.5;
			if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) { break; }
			vec3 hit = at_depth(uv, inverse_projection);
			float thickness = hit.z - pos.z;
			if (thickness > 0.012 && thickness < 0.61) {
				color = mix(textureLod(screen_color, uv, 0.0).rgb, sky, f * f * 0.48);
				break;
			}
		}
	}
	return color;
}

float spill(vec2 p, vec2 lip, float t) {
	vec2 offset = (p-lip) * vec2(0.87,1.19);
	float distance = length(offset);
	float ring = fract(3.71*distance - t*1.732 + sin(6.41*offset.x) * 0.086);
	float foam = smoothstep(0.846,1.0,ring);
	return foam*(1.0-smoothstep(0.171,1.223,distance));
}

void fragment() {
	vec2 p = floor(world_pos.xz * vec2(17.0, 23.0)) / vec2(17.0, 23.0);
	float t = moment;
	float swell = sin(p.y * 9.1 + p.x * 4.0 - t * 3.9 + sin(p.y * 2.3 + p.x * 4.7));
	float roll = cos(p.x * 7.3 - p.y * 6.3 + t * 3.2);
	float crest = sin(p.y * 17.6 + p.x * 1.1 - t * 5.4 + roll * 0.54);
	float shimmer = sin(p.x * 13.7 - p.y * 1.3 + t * 1.9 + swell + 2.0 * roll);
	vec3 up = normalize(vec3(roll * 0.091 + shimmer * 0.035, 1.0, swell * 0.067 + crest * 0.047));
	vec3 normal = normalize(mat3(VIEW_MATRIX) * up);
	float bottom = max(0.0, VERTEX.z - at_depth(SCREEN_UV, INV_PROJECTION_MATRIX).z);
	vec2 offset = (mat3(VIEW_MATRIX) * vec3(up.x, 0.0, up.z)).xy * min(bottom, 0.85) * 0.033;
	vec2 refracted_uv = SCREEN_UV + offset;
	if (at_depth(refracted_uv, INV_PROJECTION_MATRIX).z >= VERTEX.z) {
		refracted_uv = SCREEN_UV;
	}
	vec3 submerged = textureLod(screen_color, refracted_uv, 0.0).rgb;
	vec3 reflection = reflected_color(VERTEX, reflect(-VIEW, normal), PROJECTION_MATRIX, INV_PROJECTION_MATRIX);
	float fresnel = pow(1.0 - max(0.0, dot(normal, VIEW)), 2.4);
	float shelf = 1.0 - smoothstep(0.0, 1.34, bottom);
	vec3 tint = mix(deep, shallows, shelf + 0.13 * swell + 0.08 * roll);
	float foam = 1.0 - smoothstep(0.041, 0.124 + 0.045 * swell, bottom);
	float glint = smoothstep(1.86, 1.98, crest + shimmer) * smoothstep(0.53, 0.85, roll);
	float band = step(0.75, crest) * smoothstep(0.4, 0.98, shimmer) * 0.22;
	NORMAL = normal;
	ALBEDO = max(tint * 0.72, vec3(0.0));
	EMISSION = submerged*(0.20+shelf*0.21)+reflection*(0.069+fresnel*0.37);
	EMISSION += vec3(0.005,0.124,0.14)*(0.67+shelf*0.47+0.084*swell);
	EMISSION += vec3(0.52, 0.91, 1.0) * (foam * (meadow ? .224 : .68) + glint * 1.21 + band);
	if (meadow) {
		float surge = spill(p,vec2(-11.25,-4.611),t)+spill(p,vec2(-13.,-1.118),t);
		surge += spill(p,vec2(-13.,-4.172),t)+spill(p,vec2(12.251,-2.613),t);
		float sun = smoothstep(1.397,1.887,crest + shimmer) * smoothstep(-0.1,0.74,swell);
		vec3 ripple = vec3(0.42,0.779,0.867) * (sun*.871+surge*.903);
		// The dorsal fins and stones should remain visible below the ripples.
		float shallow = 1.0-smoothstep(.043,.536,bottom);
		ALBEDO *= vec3(.67,.91,.97)*(1.0-.362*shallow);
		EMISSION += submerged*shallow*.281 + ripple;
		// Aeration gathers around the outlets and disperses in the current.
		EMISSION += vec3(.52,.91,1.)*foam*.461*surge;
		EMISSION += vec3(.002,.088,.079)*smoothstep(0.48,1.769,roll+crest);
		// Refracted sunlight converges under the shallows. The wave
		// fronts travel down each reach instead of changing with the camera.
		if (detail>0) {
			vec2 flow=p*vec2(4.97,4.28)-vec2(.02,t*1.97);
			float bend=sin(.39*flow.y+.667*flow.x+t*.57);
			float ridge=cos(flow.x+1.13*bend+sin(flow.y));
			float ray=sin(flow.y+.79*ridge+.74*cos(.39*flow.x+.37*t));
			float net=1.-smoothstep(.023,.214,abs(ray+ridge*.838));
			EMISSION+=vec3(.081,.232,.211)*net*(.367+.61*shelf)*(.394+.671*sun);
			ALBEDO*=vec3(.843,.817,.861);
		}
	}
	ROUGHNESS = 0.31;
	SPECULAR = 0.19;
	ALPHA = 1.0;
}
