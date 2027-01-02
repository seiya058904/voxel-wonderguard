shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment = 0.;
uniform int biome = 10;
varying vec3 metal;
varying vec3 world;

void vertex() {
	world = VERTEX;
	metal = OUTPUT_IS_SRGB?COLOR.rgb:pow((COLOR.rgb+vec3(.055))/1.055,vec3(2.4));
}

float stain(vec2 p) {
	vec3 q = fract(p.xyx*vec3(.3319,.431,.512));
	q += dot(q,q.yzx+22.13);
	return fract(q.x*q.y+q.z);
}

void fragment() {
	// Staggered cast plates. A cut across the four corners forms a rivet bed.
	vec2 p = world.xz*vec2(.621,.87);
	p.x += .5*mod(floor(p.y),2.);
	vec2 q = abs(fract(p)-.5);
	float edge = max(q.x,max(q.y,q.x+q.y-.421));
	float feather = max(.009,.59*fwidth(edge));
	float groove = smoothstep(.488-feather,.488+feather,edge);
	float lip = smoothstep(.468-feather,.468+feather,edge);
	float bolt = 1.-smoothstep(.014,.041,length(q-vec2(.409)));
	float steel = .971+.113*stain(floor(p))+.083*stain(floor(world.xz*17.49));
	float a = world.x*.691+world.z*.632+.437*moment;
	float b = world.z*1.59-world.x*.36-.618*moment;
	float wave = cos(a*1.846+sin(b))+sin(b+cos(a*1.531));
	float ray = smoothstep(1.307,1.993,wave);
	ALBEDO = metal*steel*(1.+.217*lip-.714*groove);
	ALBEDO = mix(ALBEDO,vec3(.456,.297,.131),.641*bolt);
	EMISSION = vec3(.006,.037,.067)*(.71+ray*1.333)*steel+vec3(.078,.043,.014)*bolt;
	ROUGHNESS = .623-.157*lip;
	METALLIC = .172+.217*bolt;
}
