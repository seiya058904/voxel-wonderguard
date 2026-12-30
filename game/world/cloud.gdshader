shader_type spatial;
render_mode unshaded, depth_draw_never, fog_disabled;

uniform float moment = 0.0;
uniform sampler3D billow : filter_linear, repeat_enable;
uniform sampler2D opaque_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform bool cumulus = false;
uniform int samples = 12;
uniform vec3 shadow_tint : source_color = vec3(0.364, 0.522, 0.898);
uniform vec3 sun_tint : source_color = vec3(1.49, 1.36, 1.25);
varying vec3 local_point;
varying flat vec3 local_ray;
varying flat vec3 weather;
varying flat vec3 sunlight;
varying flat vec2 level;

void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz;
	mat3 world_to_local = inverse(mat3(MODEL_MATRIX));
	local_point = VERTEX;
	sunlight = normalize(world_to_local * vec3(-0.704,0.71,-0.316));
	level = vec2(smoothstep(7.8,17.0,-c.y),fract(c.x*0.619+c.z*0.541));
	// Orthographic camera rays are parallel; carry the complete inverse scale
	// so a metre in view space remains a metre for a stretched cloud volume.
	local_ray = world_to_local * -INV_VIEW_MATRIX[2].xyz;
	vec3 shift = vec3(
		sin(moment * 0.069 + c.z * 0.16) * 0.811,
		sin(moment * 0.19 + c.z * 0.33 + c.x * 0.61) * 0.109,
		cos(moment * 0.051 + c.x * 0.09) * 0.366
	);
	weather = c * 0.177 + vec3(-moment * 0.011, moment * 0.006, moment * 0.003);
	VERTEX += world_to_local * shift;
}

float mass(vec3 p) {
	float a = 0.616 - length(p - vec3(-0.057, 0.133, 0.0));
	float b = 0.411 - length(p - vec3(0.477, -0.039, -0.067));
	float c = 0.393 - length(p - vec3(-0.491, -0.067, 0.037));
	return max(max(a, b), c);
}

// A bank is a small union of rounded heads. The lower portion is clipped
// softly by a temperature inversion. Secondary lobes vary per instance.
float domes(vec3 p) {
	float side = level.y * 2.0 - 1.0;
	float d = 0.62 - length(p - vec3(side*0.134,0.126,0.019));
	d = max(d,0.413 - length(p - vec3(.49,-.054,.106)));
	d = max(d,0.394 - length(p - vec3(-.489,-.039,-.055)));
	d = max(d,0.347 - length(p - vec3(-.28,.077,.389)));
	d = max(d,0.331 - length(p - vec3(.232,-.046,-.477)));
	d = max(d,0.299 - length(p - vec3(.295,-.044,.467)));
	d = max(d,0.265 - length(p - vec3(-.37,.214*side,-.378)));
	return min(d,0.385+p.y);
}

float turbulence(vec3 p) {
	float a = textureLod(billow,p*.451+weather,0.).r - .5;
	float b = textureLod(billow,p*1.04+weather*.86,0.).r - .5;
	return a*.311+b*.129;
}

vec3 daylight(vec3 p, float d, float noise) {
	// The relief is measured in the light direction, not the view direction.
	// Hollow out the undersides with a soft second, deeper shadow sample.
	vec3 near_pt = p + sunlight*.188;
	vec3 far_pt = p + sunlight*.413;
	float blocker = domes(near_pt)+turbulence(near_pt);
	float mass_far = domes(far_pt);
	float edge = smoothstep(-.181,.188,d+noise-blocker);
	float clear = (1. - smoothstep(-.16,.156,blocker)) * (1. - smoothstep(-.26,.136,mass_far));
	float bounce = smoothstep(-.477,.65,p.y);
	float direct = clamp(.055+clear*.481+edge*.34+bounce*.132,0.,1.);
	vec3 penumbra = mix(vec3(.124,.207,.56),vec3(.507,.661,1.14),bounce);
	vec3 lit = mix(penumbra,vec3(2.534,2.283,2.019),smoothstep(.187,1.092,direct));
	return mix(lit,vec3(.445,.706,1.22),level.x*.42);
}

void fragment() {
	float depth = textureLod(opaque_depth, SCREEN_UV, 0.0).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	depth = depth * 2.0 - 1.0;
#endif
	vec4 hit = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	vec3 dir = local_ray + vec3(0.00000024);
	vec3 edge = (sign(dir) * 0.5 - local_point) / dir;
	float range_m = min(min(edge.x, edge.y), min(edge.z, VERTEX.z - hit.z / hit.w));
	vec3 step_p = dir * (max(0.0, range_m) / float(samples));
	vec3 point = local_point + step_p * 0.5;
	float opacity = 0.0;
	vec3 light = vec3(0.0);
	for (int i = 0; i < samples; i++) {
		vec3 p = point * 2.24;
		float d = cumulus ? domes(p) : mass(p);
		if (d > -0.38) {
			float noise = cumulus ? turbulence(p) : (textureLod(billow, p * 0.636 + weather, 0.0).r - 0.5) * .781;
			float density = cumulus ? smoothstep(-.093,.147,d+noise) : smoothstep(-.19,.17,d+noise);
			vec3 bounds = abs(p);
			density *= 1.0-smoothstep(0.872,1.113,max(max(bounds.x,bounds.y),bounds.z));
			float amount = (1.0 - opacity) * (1.0 - exp(-density * length(step_p) * (cumulus ? 15.3 : 5.9)));
			float l = clamp(0.59 + p.y * 0.66 - p.x * 0.333 + noise * 0.602 - density * 0.181, 0.0, 1.0);
			if (amount > .0001) { light += (cumulus ? daylight(p,d,noise) : mix(shadow_tint, sun_tint, l)) * amount; }
			opacity += amount;
			if (opacity > 0.983) { break; }
		}
		point += step_p;
	}
	ALBEDO = light / max(opacity, 0.0001);
	ALPHA = opacity;
}
