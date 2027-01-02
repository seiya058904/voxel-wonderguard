shader_type spatial;
render_mode unshaded, depth_draw_never, fog_disabled;

uniform sampler2D screen_image : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D screen_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float moment = 0.0;
uniform int detail = 3;
uniform vec4 wake = vec4(100.0, 100.0, 0.0, 1.0);
uniform float lift = 0.0;
varying vec3 world_position;
varying float away;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	away = -dot(world_position.xz, normalize(INV_VIEW_MATRIX[2].xz));
}

float hash(vec2 v) {
	vec3 p = fract(vec3(v.xyx) * vec3(0.113, 0.1053, 0.1239));
	p += dot(p, p.yzx + 35.456);
	return fract((p.x + p.y) * p.z);
}

float water_column(vec2 uv, mat4 inverse_projection) {
	float d = textureLod(screen_depth, uv, 0.0).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	d = d * 2.0 - 1.0;
#endif
	vec4 clip = inverse_projection * vec4(uv * 2.0 - 1.0, d, 1.0);
	return clip.z / clip.w;
}

// The orthographic camera maps a reflected line to a constant screen-space
// increment. Step in metres to keep ripples stable at all camera zooms.
vec4 reflection(vec3 start, vec3 ray, vec2 uv, mat4 proj, mat4 inverse_projection) {
	int count = detail == 3 ? 23 : (detail == 2 ? 13 : (detail == 1 ? 6 : 0));
	vec2 step_uv = 0.5 * (proj * vec4(ray,0.0)).xy;
	for (int j = 1; j <= count; j++) {
		float u = float(j) / float(count);
		float dist = 0.047 + 6.1 * u * u;
		vec2 q = uv + dist * step_uv;
		if (q.y < 0.0 || q.y > 1.0 || q.x < 0.0 || q.x > 1.0) { break; }
		float gap = water_column(q, inverse_projection) - (start.z + ray.z * dist);
		if (gap > -0.033 && gap < 0.37 + u * 0.67) {
			vec3 hit = textureLod(screen_image,q,0.0).rgb;
			float strength = 1.0 - 0.73 * u * u;
			return vec4(hit, strength);
		}
	}
	return vec4(0.0);
}

void fragment() {
	float t = moment;
	vec2 p = world_position.xz;
	// Retain the blocky wave crests up close. Once a pixel spans several
	// ripples, fold their fine normals back into the broad underlying swell.
	vec2 v = vec2(8.0,23.0);
	float resolve = 1.0 - 0.827*smoothstep(0.017,0.092,length(fwidth(p)));
	vec2 at = mix(p,(floor(p*v)+0.5)/v,0.315+0.66*resolve);
	float roll = sin(at.y * 5.16 + at.x * 2.8 - t * 2.5 + sin(at.x * 2.17 - at.y * 4.77));
	float rush = sin(at.x * 3.318 + at.y * 19.8 + t * 4.93 + 0.571 * roll);
	float cap = sin(at.y * 27.174 - at.x * 0.546 + 1.36 * rush + t * 3.04);
	float spark = hash(floor(at * vec2(5.8,16.0)));
	float jitter = 0.038 * (spark - 0.5)*resolve;
	vec3 normal = normalize(vec3(roll * 0.026 + cap * 0.018 * resolve + jitter,
		1.0, rush * 0.027 + cap * 0.027 * resolve));
	vec3 norm = mat3(VIEW_MATRIX) * normal;
	vec4 mirrored = reflection(VERTEX, reflect(vec3(0.0,0.0,-1.0),norm), SCREEN_UV,
			PROJECTION_MATRIX, INV_PROJECTION_MATRIX);
	float depth = max(0.0, VERTEX.z - water_column(SCREEN_UV, INV_PROJECTION_MATRIX));
	float shallow = 1.0 - smoothstep(0.024, 1.83, depth);
	float frost = 1.0 - smoothstep(0.026, 0.085 + 0.031 * roll, depth);
	float band = sin(at.x * 1.173 + at.y * 0.19 + t * 0.311 + rush * 0.11 - roll * 0.113);
	float aurora = pow(max(0.0, band), 5.0) * (0.22 + 0.78 * smoothstep(0.2, 11.7, away));
	float flicker = pow(clamp(0.48 + 0.28 * cap + 0.27 * rush,0.0,1.0),3.0);
	vec3 sky_glint = mix(vec3(0.0,0.47,0.57), vec3(0.4,0.05,0.67), 0.5 + 0.49 * sin(at.x * 0.546));
	vec3 color = mix(vec3(0.002,0.013,0.069), vec3(0.004,0.067,0.193),
			0.32 + 0.103 * roll + 0.157 * cap + 0.113 * spark);
	color += sky_glint * (0.218 + flicker * 0.81) * aurora;
	color += vec3(0.022,0.189,0.317) * (flicker * 0.261 + 0.541 * shallow);
	vec2 q = SCREEN_UV + (mat3(VIEW_MATRIX) * vec3(normal.x,0.0,normal.z)).xy * 0.021;
	if (water_column(q, INV_PROJECTION_MATRIX) > VERTEX.z) { q = SCREEN_UV; }
	vec3 under = textureLod(screen_image,q,0.0).rgb;
	color += (0.25 + 0.26 * shallow) * under * shallow;
	float bright = max(mirrored.r, max(mirrored.g, mirrored.b));
	color = mix(color, color * 0.35 + mirrored.rgb * vec3(0.52,0.61,0.78),
			mirrored.a * (0.651 + 0.22 * flicker + min(0.231, bright * 0.057)));
	color += vec3(0.137,0.681,0.901) * frost * (0.5 + 0.37 * roll);
	color += vec3(0.192,0.659,1.0) * smoothstep(0.921,1.0,spark) * flicker * resolve;
	vec2 delta = p - wake.xy;
	float behind = -dot(delta, wake.zw);
	float across = dot(delta, vec2(-wake.w,wake.z));
	float radius = length(vec2(across,behind * 0.277));
	float rings = smoothstep(0.626, 0.991, sin(radius * 38.5 - t * 7.94 + roll * 0.5));
	float ripple = smoothstep(-0.18, 0.14, behind) * (1.0 - smoothstep(0.43, 1.133, radius));
	ripple *= 1.0 - smoothstep(0.011, 0.21, abs(abs(across) - 0.249 * behind));
	color += lift * ripple * (0.23 + rings * 0.87) * vec3(0.5,0.864,1.0);
	ALBEDO = OUTPUT_IS_SRGB ? sqrt(max(vec3(.0),color)) : color;
	// At a low pitch or a wide zoom the far bank can be much farther away
	// than it is in the starting view. Keep water behind it as the view turns.
	float reach = 1.0 / (abs(PROJECTION_MATRIX[1][1]) * max(0.25, INV_VIEW_MATRIX[2].y));
	float stretch = max(1.0,reach / 14.7);
	float coast = 1.0 - smoothstep(0.52,2.11,depth);
	ALPHA = max(coast,1.0 - smoothstep(10.17 * stretch, 15.66 * stretch, away));
}
