shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

uniform float moment;
varying float radius;

void vertex() {
	radius = clamp(.5-VERTEX.z/3.64,0.0,1.0);
}

void fragment() {
	float f = clamp(radius,0.0,1.0);
	float density = f*f*(1.51-.51*f);
	float rim = clamp(abs(dot(NORMAL,VIEW)),0.0,1.0);
	float pulse = .921+.079*sin(1.89*moment);
	ALBEDO = vec3(1.0,.871,.342);
	ALPHA = pulse*.216*density*rim*rim;
}
