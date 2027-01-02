shader_type spatial;
render_mode world_vertex_coords;

uniform float moment;
uniform bool balloon = false;
varying vec3 glaze;
varying float atmosphere;

void vertex() {
	float phase = INSTANCE_CUSTOM.b;
	float w = INSTANCE_CUSTOM.r;
	vec3 p = VERTEX;
	if (balloon) {
		float a = .288*moment + phase;
		VERTEX += vec3(.394*sin(a),.439*cos(1.447*a),.381*sin(a*.649));
	} else {
		float a = moment*.547+phase;
		float tail = sin(moment*4.33+phase-w*4.17);
		// The shoal travels with the island. Each tail speeds up on the
		// forward stroke, slipping back slowly as the fins spread.
		float reach = 1.66*sin(a)+.34*sin(a*2.+.2);
		VERTEX += vec3(reach,.693*cos(1.418*a),1.443*sin(.713*a));
		VERTEX.y += w*(.127*tail+.156*sin(a*1.307));
		VERTEX.z += w*w*(.199*tail+.214*cos(a*1.173));
		VERTEX.x -= sign(p.x)*.106*w*w*tail*tail;
	}
	atmosphere = .118+.147*smoothstep(2.0,10.0,-p.y);
	glaze = OUTPUT_IS_SRGB ? sqrt(COLOR.rgb) : COLOR.rgb;
}

void fragment() {
	ALBEDO = glaze*(1.0-atmosphere);
	EMISSION = glaze*.317+vec3(.234,.487,.878)*atmosphere;
	ROUGHNESS = .811;
}
