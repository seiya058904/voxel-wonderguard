shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;

// Two triangles per figure share one batch. Keep the edge slightly stepped
// like the scenery, with a dark core close to the actual feet.
void fragment() {
	vec2 p = floor((UV - 0.5) * 24.0 + 0.5) / 12.0;
	float falloff = 1.0 - smoothstep(0.06, 0.98, dot(p, p));
	ALBEDO = vec3(0.015, 0.028, 0.082);
	ALPHA = 0.44 * falloff;
}
