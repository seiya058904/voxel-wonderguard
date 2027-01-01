shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment;
uniform vec3 hinge;
varying float radiance;

void vertex() {
	// A local +Z vector points out along a petal. Rotate the blade about
	// its root in that vertical plane, preserving the voxel dimensions.
	vec3 axis = normalize(MODEL_MATRIX[2].xyz);
	float ring = INSTANCE_CUSTOM.r;
	float tilt = -.612-.43*ring-.217*cos(1.48*moment+.413*ring);
	float c = cos(tilt);
	float s = sin(tilt);
	vec3 v = VERTEX-hinge;
	VERTEX += axis*((c-1.)*dot(v,axis)+s*v.y);
	VERTEX.y = hinge.y+c*v.y-s*dot(v,axis);
	float radial = dot(NORMAL,axis);
	NORMAL += axis*((c-1.)*radial+s*NORMAL.y);
	NORMAL.y = c*NORMAL.y-s*radial;
	radiance = INSTANCE_CUSTOM.g;
	if (OUTPUT_IS_SRGB) { COLOR.rgb = sqrt(COLOR.rgb); }
}

void fragment() {
	ALBEDO = COLOR.rgb;
	EMISSION = COLOR.rgb*radiance;
	ROUGHNESS = .414;
	SPECULAR = .437;
}
