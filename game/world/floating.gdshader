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
		float tail = sin(moment*5.471+phase-w*4.931);
		VERTEX += vec3(1.819*sin(a),.559*cos(1.418*a),1.384*sin(.713*a));
		VERTEX.y += w*.069*tail;
		VERTEX.z += w*w*.114*tail;
	}
	atmosphere = .118+.147*smoothstep(2.0,10.0,-p.y);
	glaze = COLOR.rgb;
}

void fragment() {
	ALBEDO = glaze*(1.0-atmosphere);
	EMISSION = glaze*.317+vec3(.234,.487,.878)*atmosphere;
	ROUGHNESS = .811;
}
