shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment;
varying float crease;

void vertex() {
	if (OUTPUT_IS_SRGB) { COLOR.rgb=sqrt(max(COLOR.rgb,vec3(.0))); }
	float u = INSTANCE_CUSTOM.r;
	float phase = INSTANCE_CUSTOM.b;
	float t = 2.371*moment - 6.612*u + phase;
	float s = sin(t);
	// The mouth is laced to the mast. Motion travels down the body before
	// splitting into two ripples in the forked ribbons of the tail.
	float gust = .241*u + .287*u*u;
	VERTEX.y += gust*(.64*s+.23*sin(1.93*t+.173));
	VERTEX.z += gust*(.58*cos(t*.819)+.37*cos(2.343*t));
	VERTEX.x += .071*u*(cos(2.0*t)-1.0);
	crease = 1.0-.174*(.5+.5*cos(27.13*u+t+phase));
}

void fragment() {
	ALBEDO = COLOR.rgb*crease;
	EMISSION = COLOR.rgb*.164;
	ROUGHNESS = .661;
	SPECULAR = .36;
}
