shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment;
uniform vec3 hinge;
uniform bool dragon = false;
varying float radiance;
varying float edge;

void vertex() {
	if (dragon) {
		// The head moves rigidly. The wake fades into the cliffs at the roots.
		float x = clamp(VERTEX.x, -12., 7.);
		float wave = 1.41 * moment - .37 * x;
		VERTEX.y += .14 * sin(wave);
		VERTEX.z += .072 * cos(wave);
		if (VERTEX.y > 1. && VERTEX.x > 8.) { VERTEX.y += .046 * (VERTEX.x-8.) * cos(wave); }
	} else {
		// A local +Z vector points out along a petal. Rotate the blade about
		// its root in that vertical plane, preserving the voxel dimensions.
		vec3 axis = normalize(MODEL_MATRIX[2].xyz);
		float ring = INSTANCE_CUSTOM.r;
		float tilt = -.331-.49*ring-.167*cos(1.48*moment+.413*ring);
		float c = cos(tilt);
		float s = sin(tilt);
		vec3 v = VERTEX-hinge;
		VERTEX += axis*((c-1.)*dot(v,axis)+s*v.y);
		VERTEX.y = hinge.y+c*v.y-s*dot(v,axis);
		float radial = dot(NORMAL,axis);
		NORMAL += axis*((c-1.)*radial+s*NORMAL.y);
		NORMAL.y = c*NORMAL.y-s*radial;
	}
	edge = .5 + .5 * dot(NORMAL, normalize(vec3(-.39, .95, -.5)));
	radiance = INSTANCE_CUSTOM.g;
	if (OUTPUT_IS_SRGB) { COLOR.rgb = sqrt(COLOR.rgb); }
}

void fragment() {
	ALBEDO = COLOR.rgb * (dragon ? mix(vec3(.416,.431,.65), vec3(1.08), edge) : vec3(1.));
	if (dragon && COLOR.b < COLOR.r*.67) { METALLIC = .37; }
	EMISSION = COLOR.rgb*radiance;
	ROUGHNESS = dragon ? .311 : .414;
	SPECULAR = .437;
}
