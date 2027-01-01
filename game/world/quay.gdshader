shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

// Quay stones are close to dozens of tiny deck lights. The attachment points
// are static, so their warm falloff is stored with the paving vertices.
varying vec3 stone;
varying float lamp;

void vertex() {
	stone = OUTPUT_IS_SRGB ? COLOR.rgb : pow((COLOR.rgb + vec3(0.055))/1.055,vec3(2.4));
	lamp = UV.x;
}

void fragment() {
	ALBEDO = stone;
	EMISSION = lamp * vec3(1.06,0.238,0.025) + stone * vec3(0.294,0.095,0.336);
	ROUGHNESS = 0.668;
	SPECULAR = 0.386;
}
