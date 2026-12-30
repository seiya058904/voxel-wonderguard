shader_type spatial;
render_mode unshaded, fog_disabled, blend_add, depth_draw_never;

uniform float moment = 0.0;
uniform float surface_y = -1.392;
varying flat float phase;
varying flat float power;

void vertex() {
	vec3 p = MODEL_MATRIX[3].xyz;
	phase = p.x * 3.12 + p.z * 1.05;
	vec3 line = vec3(INV_VIEW_MATRIX[2].x,0.0,INV_VIEW_MATRIX[2].z);
	float off = (p.y - surface_y) / max(0.297,INV_VIEW_MATRIX[2].y);
	vec3 reflection = vec3(p.x, surface_y, p.z) + line * off;
	power = INSTANCE_CUSTOM.g;
	float w = INSTANCE_CUSTOM.b;
	vec3 center = reflection - normalize(line) * VERTEX.y * (3.09+w) + INV_VIEW_MATRIX[0].xyz * VERTEX.x * w;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(center,1.0)).xyz;
}

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float y = floor(p.y * 43.0);
	float k = phase + 2.41 * moment;
	float r = 0.65 * sin(y * 19.539 + k) + 0.34 * sin(y * 6.43 - k);
	float x = abs(p.x + r * 0.27 + 0.168 * sin(y * 38.671 - phase + moment));
	float sparkle = smoothstep(-0.22,0.78,r + 0.372);
	float center = 1.0 - smoothstep(0.024,0.202 + 0.36 * sparkle,x);
	float roll = pow(max(0.0,1.0-abs(p.y)), 1.173);
	float shine = center * center * roll * (0.046 + sparkle * 0.956);
	ALBEDO = mix(vec3(0.93,0.103,0.01),vec3(1.47,0.815,0.26),shine);
	ALPHA = clamp(shine * power,0.0,1.0);
}
