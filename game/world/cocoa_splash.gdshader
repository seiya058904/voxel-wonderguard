shader_type spatial;
render_mode world_vertex_coords, specular_schlick_ggx;

uniform float moment = 0.0;
varying float glint;

void vertex() {
	if (OUTPUT_IS_SRGB) { COLOR.rgb=sqrt(max(COLOR.rgb,vec3(.0))); }
	// Instance data packs azimuth, phase and energy for each droplet.
	float a = INSTANCE_CUSTOM.r*6.283185;
	float energy = INSTANCE_CUSTOM.b;
	float period = 0.64+energy*0.55;
	float age = fract(moment/period + INSTANCE_CUSTOM.g);
	float u = min(1.0,age*1.29);
	float h = (0.27+energy*0.578)*4.0*u*(1.0-u);
	vec2 heading = vec2(cos(a),sin(a));
	VERTEX.xz += heading*(u*0.631+0.071*h);
	VERTEX.y += h;
	glint = h;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.237;
	SPECULAR = 0.625;
	EMISSION = vec3(0.123,0.036,0.016)*glint;
}
