shader_type spatial;
render_mode diffuse_burley;
uniform float moment = 0.0;
varying vec3 tone;
varying float pattern;

void vertex() {
	tone = OUTPUT_IS_SRGB ? COLOR.rgb : pow((COLOR.rgb + vec3(0.055))/1.055, vec3(2.4));
	pattern = floor(COLOR.a*3.0+0.5);
}

float line(float d, float width, float aa){
	return 1.0-smoothstep(width-aa,width+aa,abs(d));
}

void fragment() {
	float r = length(UV);
	float a = atan(UV.y,UV.x+0.00001);
	float aa = max(0.001,fwidth(r)*0.49);
	float spokes = abs(sin(4.0*a));
	float ticks = abs(sin(24.0*a));
	float seam = line(spokes*r,0.007,aa*4.0) + line(r-0.566,0.002,aa);
	float plated = line(r-0.897,0.023,aa) + line(r-0.984,0.032,aa);
	float etch = line(r-0.834,0.005,aa) + line(r-0.861,0.003,aa);
	etch += line(spokes*r,0.02,aa*4.0)*smoothstep(0.177,0.45,r);
	etch += line(ticks,0.132,20.0*aa)*line(r-0.795,0.025,aa);
	float rose = r + smoothstep(0.0,0.469,spokes*r)*0.447+0.071*(1.0-cos(4.0*a));
	float compass = 1.0-smoothstep(0.496-3.0*aa,0.496+3.0*aa,rose);
	compass += line(r-0.27,0.009,aa)+line(r-0.314,0.004,aa);
	vec3 ground = tone;
	if (pattern > 2.5) {
		vec2 tile = abs(fract(UV*5.5)-0.5);
		float gap = line(max(tile.x,tile.y)-0.5,0.014,aa*5.5);
		float square=max(abs(UV.x),abs(UV.y));
		float frost = 1.-smoothstep(.525-aa,.525+aa,square);
		etch += line(square-.52,.017,aa)+line(square-.569,.006,aa);
		ground = mix(tone,vec3(0.879,0.697,0.509)*(1.0-gap*.489),frost);
		etch += line(r-0.637,0.014,aa);
		// The enamel sun has long gilt rays between the dark hour lines.
		float rays = line(abs(sin(a*6.0))*r,.054,aa*6.)*line(r-.36,.173,aa);
		compass = max(rays,1.-smoothstep(.214-aa,.214+aa,r));
		ground = mix(ground,vec3(.204,.089,.054),line(r-.248,.011,aa));
	} else if (pattern > 1.5) {
		// A lapis moon-phase dial. The crescent and stars lie flush
		// with the floor, leaving every possible tower position unchanged.
		float moon = 1.-smoothstep(.362-aa,.362+aa,r);
		float cut = smoothstep(.318-aa,.318+aa,length(UV-vec2(.163,-.106)));
		ground = mix(ground,vec3(.035,.067,.194),moon);
		compass = moon*cut+line(r-.469,.008,aa);
		vec2 star = abs(UV-vec2(.187,-.121));
		etch += line(min(star.x,star.y)+.29*max(star.x,star.y),.037,aa);
		etch += line(length(UV-vec2(.069,.041)),.032,aa);
		etch += line(length(UV-vec2(.033,-.177)),.019,aa);
		seam *= 1.-moon;
	} else if (pattern > 0.5) {
		// A miniature chart with pinprick stars and off-centre moon
		// paths, engraved flush with the walkable metal.
		etch *= 1.0-smoothstep(0.0,1.0,0.82-r);
		etch += line(length(UV+vec2(-0.041,0.09))-0.583,0.006,aa);
		etch += line(length(UV+vec2(0.063,0.041))-0.442,0.003,aa);
		vec2 orbit = vec2(cos(moment*.154),sin(moment*.154));
		etch += line(length(UV-.583*orbit-vec2(.041,-.09)),.072,aa);
		etch += line(length(UV+.442*orbit.yx+vec2(.063,.041)),.052,aa);
		compass = line(abs(sin(a*3.))*r,.017,aa*3.)*line(r-.148,.13,aa)
			+line(r-.168,.037,aa)+line(r,.087,aa);
	}
	float rivet=line(ticks,.217,aa*16.)*line(r-.929,.016,aa);
	float plate=line(r-.916,.046,aa);
	float segment=sin(32.*a);
	ground=mix(ground,mix(vec3(.054,.029,.068),vec3(.319,.144,.101),.671+.319*cos(32.*a)),plate);
	plated*=.94-.471*plate;
	etch+=rivet+line(segment,.106,aa*21.)*plate;
	float brass = clamp(plated+etch+compass,0.0,1.0);
	float facet = step(0.0,sin(8.0*a));
	float tick = 0.5 + 0.5 * cos(a*88.0);
	float light = pow(max(0.0,cos(a-moment*0.408+tone.b*18.0)),15.0);
	vec3 metal = mix(vec3(0.52,0.219,0.078),vec3(0.966,0.586,0.204),facet*0.43+0.31*tick+0.22*light);
	float ceramic = 0.86 + cos(a*8.0)*0.06 + 0.135*step(0.0,cos(a*8.0+0.45)) + r*0.103;
	float key = 0.944+0.056*sin(r*172.0+1.16*cos(a*8.0)) + 0.025*cos(r*513.0);
	ALBEDO = mix(ground*ceramic*key*(1.0-0.33*min(1.0,seam)),metal,brass);
	ROUGHNESS = 0.571 - 0.243*brass;
	METALLIC = 0.124 + 0.344*brass;
	SPECULAR = 0.52;
	EMISSION = metal*brass*(0.145+light*0.582) + tone*0.12;
}
