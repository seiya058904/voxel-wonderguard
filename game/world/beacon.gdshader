shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled;

uniform sampler2D opaque_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform int steps = 12;
varying vec3 local_point;
varying flat vec3 local_ray;

void vertex() {
	local_point = VERTEX;
	local_ray = inverse(mat3(MODEL_MATRIX)) * -INV_VIEW_MATRIX[2].xyz;
}

void fragment() {
	float depth = textureLod(opaque_depth, SCREEN_UV, 0.0).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	depth = depth * 2.0 - 1.0;
#endif
	vec4 clip = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	vec3 dir = local_ray + vec3(0.00000017);
	vec3 edge = (sign(dir) * 0.5 - local_point) / dir;
	float range = min(min(edge.x,edge.y),min(edge.z,VERTEX.z - clip.z / clip.w));
	vec3 hop = dir * max(0.0,range) / float(steps);
	vec3 point = local_point + 0.5 * hop;
	float total = 0.0;
	for (int i = 0; i < steps; i++) {
		float u = point.z + 0.5;
		float radius = mix(0.055,0.482,u);
		float d = length(point.xy) / radius;
		float cone = 1.0 - smoothstep(0.63,1.0,d);
		float soft = (1.0 - smoothstep(0.06,1.0,u)) / (0.529 + u * 3.13);
		total += cone * soft * (1.0 + 0.17 * sin(d * 25.2));
		point += hop;
	}
	ALBEDO = vec3(1.0,0.496,0.109) * 1.53;
	ALPHA = clamp(total * max(0.0,range) / float(steps),0.0,0.86);
}
