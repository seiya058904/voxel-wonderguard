shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment = 0.;
uniform int biome = 8;
varying vec3 world;
varying vec3 earth;
varying float cap;

void vertex() {
	world = VERTEX;
	earth = OUTPUT_IS_SRGB ? COLOR.rgb : pow((COLOR.rgb + vec3(.055))/1.055,vec3(2.4));
	cap = max(0.,NORMAL.y);
}

float grain(vec2 p) {
	vec3 v = fract(p.xyx*vec3(.1073,.1098,.1337));
	v += dot(v,v.zyx+33.33);
	return fract((v.x+v.y)*v.z);
}

void fragment() {
	if (cap > .91) {
		// The nearest of the two offset grids gives a honeycomb seam.
		vec2 p = world.xz*1.126;
		vec2 span = vec2(1.,1.73205);
		vec2 a = mod(p,span)-.5*span;
		vec2 b = mod(p+.5*span,span)-.5*span;
		vec2 q = dot(a,a)<dot(b,b)?a:b;
		float shade = grain(floor((p-q)*10.+.5));
		q = abs(q);
		float edge = max(q.x,dot(q,vec2(.5,.866025)));
		float edge_width = max(.012,fwidth(edge)*.67);
		float lip = smoothstep(.466-edge_width,.466+edge_width,edge);
		float seam = smoothstep(.488-edge_width,.488+edge_width,edge);
		vec2 light = world.xz*vec2(.524,.412)-moment*vec2(.114,.054);
		float leaf = smoothstep(.474,1.85,sin(light.x+cos(light.y))+cos(light.y-.58*light.x));
		float glaze = .986+.134*(shade-.5)+.046*(grain(floor(p*17.))-.47);
		ALBEDO = earth*glaze*(1.-.185*leaf+.187*lip-.462*seam);
		ROUGHNESS = .681-.174*lip;
		SPECULAR = .38;
	} else {
		ALBEDO = earth;
		ROUGHNESS = .837;
	}
}
