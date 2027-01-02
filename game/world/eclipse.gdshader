shader_type spatial;
render_mode unshaded, depth_draw_never, fog_disabled;

uniform float moment = 0.;
varying float facing;

void vertex() {
	// The corona fades before its plane can be seen edge-on during an orbit.
	facing = smoothstep(.47,.91,dot(normalize(MODEL_MATRIX[2].xyz),INV_VIEW_MATRIX[2].xyz));
}

void fragment() {
	vec2 p = (UV-.5)*4.31;
	float r = length(p);
	vec2 n = p/max(.001,r);
	float spark = .5+.3*sin(37.*n.x+18.*n.y+1.96*moment)+.2*sin(51.*n.y-2.38*moment);
	float flare = .61+.22*sin(84.*n.y+13.*n.x+spark)+.17*cos(37.*n.x-4.*spark);
	float corona = exp(-abs(r-1.)*(4.29+3.17*flare));
	float tongue = exp(-abs(r-1.)*(3.86+3.61*spark))*flare;
	float crescent = 1.-smoothstep(.012,.048,abs(r-.994));
	float edge = smoothstep(.948,1.,r);
	vec3 umbra = mix(vec3(.011,.005,.042),vec3(.172,.034,.057),r*r);
	vec3 fire = vec3(2.38,.158,.018)*corona+vec3(3.51,.653,.059)*tongue;
	ALBEDO = mix(umbra,fire,edge)+vec3(3.47,1.481,.223)*crescent;
	ALPHA = facing*(1.-smoothstep(1.049,1.924,r-.146*spark));
}
