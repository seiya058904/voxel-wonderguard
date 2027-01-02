shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment = 0.0;
uniform int biome = 0;
varying vec3 world_pos;
varying vec3 earth;
varying float cap;

void vertex() {
	world_pos = VERTEX;
	cap = max(0.0, NORMAL.y);
	earth = OUTPUT_IS_SRGB ? COLOR.rgb : pow((COLOR.rgb + vec3(0.055)) / 1.055, vec3(2.4));
}

float hash(vec2 v) {
	vec3 p = fract(vec3(v.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

void fragment() {
	vec2 p = world_pos.xz + vec2(world_pos.y * 0.71, world_pos.y);
	float pixel = hash(floor(p * 23.0));
	float fleck = hash(floor(p * 7.0));
	float light = 0.941 + pixel * 0.072 + (fleck - 0.45) * 0.123;
	vec2 joint = abs(fract(world_pos.xz * 2.0) - 0.5);
	float seam = smoothstep(0.463, 0.5, max(joint.x, joint.y));
	light *= 1.0 - seam * cap * (0.047 + 0.061 * fleck);
	// Slow islands of cloud shade anchor the little world in the moving sky.
	vec2 flow = p * 0.51 - vec2(moment * 0.21, moment * 0.047);
	float cloud = sin(flow.x + cos(flow.y)) + cos(flow.y * 0.7 - flow.x * 0.4);
	float shade = smoothstep(0.55, 1.94, cloud);
	vec3 tint = vec3(1.0) - vec3(0.282, 0.19, 0.115) * shade;
	ALBEDO = earth * light * mix(vec3(1.0), tint, cap);
	if (biome == 0) {
		float dew = smoothstep(0.839,1.0,pixel)*smoothstep(0.427,0.858,fleck);
		ALBEDO *= 1.0 + 0.129*dew;
		float mist = (1.0-smoothstep(-5.72,-1.196,world_pos.y))*0.724;
		ALBEDO *= 1.0-mist;
		EMISSION += vec3(0.227,0.396,0.659)*mist;
	} else if (biome == 1) {
		float mist = 1.0 - smoothstep(-8.21, -0.61, world_pos.y);
		ALBEDO *= 1.0 - mist;
		EMISSION = vec3(0.713, 0.482, 0.569) * mist;
	} else if (biome == 2) {
		float stria = hash(floor(world_pos.xz * 8.0));
		float gel = exp(-abs(world_pos.y + 1.26 + stria * 0.19) * 2.737);
		float firn = 1.0 - smoothstep(-0.978, -0.09, world_pos.y);
		EMISSION = vec3(0.0,0.684,0.795) * gel + earth * (0.084 + 0.126 * firn);
		float glimmer = 0.132*sin(world_pos.x*4.66 + world_pos.z*2.34 + moment*1.727) + 0.891;
		EMISSION += vec3(0.002,0.36,0.465) * stria * (1.0 - cap) * (glimmer + 0.857*gel);
		ALBEDO *= mix(vec3(1.0),vec3(0.263,0.78,0.969),firn);
		vec2 wind = floor(world_pos.xz * 23.0) / 23.0;
		float dune = sin(wind.y*2.49 + sin(wind.x*1.14+wind.y*0.873));
		float ribbon = smoothstep(0.75,0.985,dune - 0.17*pixel) * cap;
		ALBEDO = mix(ALBEDO,vec3(0.789,0.876,1.0),0.35 * ribbon);
		EMISSION += vec3(0.032,0.064,0.106) * ribbon;
		// The frozen surface opens into shallow veins of blue ice where
		// the snow was blown away. Their irregular branches have no outline.
		float shoal = sin(0.764*wind.x+0.692*sin(wind.y*1.327)) + cos(wind.y*1.778+0.486*wind.x);
		float frost = smoothstep(1.084,1.761,shoal+0.15*fleck) * cap;
		float vein = sin(wind.x*2.741+wind.y*3.417+0.217*sin(wind.y*9.117));
		float fracture = (1.0-smoothstep(0.073,0.216,abs(vein))) * frost;
		ALBEDO = mix(ALBEDO,vec3(0.251,0.714,0.923),frost*0.379 + fracture*0.247);
		EMISSION += vec3(0.11,0.19,0.24) * fracture;
	}
	ROUGHNESS = 0.9;
	SPECULAR = 0.24;
	if (biome == 9 && cap > .9) {
		// Patched boiler plates with inset bolts on the copper replacements.
		vec2 plate = world_pos.xz * .5;
		plate.x += .5*mod(floor(plate.y),2.);
		vec2 corner = abs(fract(plate)-.5);
		float copper = step(.733,hash(floor(plate)));
		float bevel = max(corner.x,corner.y);
		float bolt = length(corner-.402);
		float stud = (1.-smoothstep(.033,.051,bolt))*copper;
		vec3 rust = vec3(.66,.215,.067)*(.74+.21*fleck+.196*pixel);
		ALBEDO = mix(ALBEDO,rust,copper*.793);
		ALBEDO *= 1.-.531*smoothstep(.481,.499,bevel);
		ALBEDO += vec3(.096,.061,.05)*(1.-smoothstep(.001,.013,abs(bevel-.478)));
		ALBEDO = mix(ALBEDO,vec3(.977,.539,.142),stud);
		ROUGHNESS = .767-.296*copper;
		METALLIC = copper*.287;
	}
	if (biome == 10 && cap > .9) {
		// Faded winged postmarks on the three quays. Keep the silhouette
		// flat so a tower placed over the ink sits flush on the ground.
		vec2 pt = world_pos.xz;
		vec2 hub = pt.x < -3.5 ? vec2(-5.92,-.37) : (pt.x>4. ? vec2(8.693,.19) : vec2(.296,-2.514));
		vec2 offset = pt-hub;
		offset.x += offset.y*.19;
		vec2 stamp = abs(offset);
		float hem = max(stamp.x-.817,stamp.y-.498);
		float flap = abs(stamp.x*.602-offset.y-.037);
		float ink = 1.-smoothstep(.021,.074,min(abs(hem),flap+step(.0,hem)));
		float feather = abs(fract((offset.y-.117*stamp.x)*4.41)-.5);
		float wings = smoothstep(.877,.96,stamp.x)*(1.-smoothstep(1.464,1.57,stamp.x+offset.y*.619));
		wings *= 1.-smoothstep(.112,.227,feather);
		wings *= 1.-smoothstep(.341,.418,abs(offset.y-.137*stamp.x));
		ALBEDO = mix(ALBEDO,vec3(.91,.991,.79),.222*max(ink,wings));
	}
	if (biome == 11 && cap>.9) {
		// Three cloud scrolls in pale jade. The curls stay flush with the deck.
		vec2 pt = world_pos.xz;
		vec2 hub = pt.x < -6. ? vec2(-9.623,1.21) : (pt.x>3. ? vec2(8.321,1.817) : vec2(-.729,2.415));
		vec2 q = pt-hub;
		q.y += .184*q.x;
		q.x -= .242*q.y;
		float hook = abs(length(q+vec2(.56,.0))-.488);
		float coil = abs(length(q+vec2(.424,.0))-.223);
		float tail = abs(q.y-.136*sin(5.52*q.x)+.244);
		float scroll = min(max(hook,-.151-q.y),max(coil,q.y-.117));
		scroll = min(scroll,max(tail,abs(q.x-.616)-.914));
		float ink = 1.-smoothstep(.061,.152,scroll);
		ALBEDO = mix(ALBEDO,vec3(.833,.888,.437),ink*.561);
		EMISSION = earth*.154;
		ROUGHNESS = .674;
	}
}
