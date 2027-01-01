shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform float moment = 0.0;
varying vec3 paper;

void vertex() {
	vec3 place = MODEL_MATRIX[3].xyz;
	float flap = sin(moment*5.631 + place.z*1.624);
	float angle = sign(VERTEX.z) * (0.38 + 0.541*flap) * COLOR.a;
	mat2 turn = mat2(vec2(cos(angle),-sin(angle)),vec2(sin(angle),cos(angle)));
	VERTEX.yz = turn * VERTEX.yz;
	NORMAL.yz = turn * NORMAL.yz;
	paper = OUTPUT_IS_SRGB ? COLOR.rgb : pow((COLOR.rgb + vec3(0.055))/1.055,vec3(2.4));
}

void fragment() {
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	ALBEDO = paper;
	EMISSION = paper * 0.314;
	ROUGHNESS = 0.793;
}
