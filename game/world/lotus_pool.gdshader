shader_type spatial;
render_mode unshaded, world_vertex_coords;
uniform float moment;
varying vec2 pond;

void vertex() {
	pond = VERTEX.xz;
}

void fragment() {
	// Opaque moonlight with a short, stepped reflection below the gallery.
	// No screen reads or additional colour/depth attachments are needed.
	vec2 p = floor(pond * vec2(16.,24.)) / vec2(16.,24.);
	// Cross the two currents at an angle. Only the local wave crests
	// catch the moonlight, leaving quieter stretches under the bridges.
	float wake = sin(.891*p.x+1.427*p.y-moment*.527)+cos(.327*p.x-.669*p.y+moment*.723);
	float phase = p.y*4.783+p.x*.516+wake*1.646+.538*cos(2.62*p.x+.92*p.y+moment);
	float swell = sin(phase-moment*1.718);
	float chime = cos(-1.358*p.x+2.39*p.y+wake+moment*1.124);
	float glint = smoothstep(.73,.988,sin(phase*2.13+chime*1.347+moment))*smoothstep(-.74,.621,chime);
	vec2 q = p + vec2(.301*swell,.338*chime);
	vec2 delta = q - vec2(.47,-11.34);
	vec2 gallery = q - vec2(-10.626,-4.672);
	float moon = exp(-delta.x*delta.x*.58-delta.y*delta.y*.037);
	float lantern = exp(-gallery.x*gallery.x*.43-gallery.y*gallery.y*.011);
	vec3 low = vec3(.004,.089,.151);
	vec3 high = vec3(.026,.617,.717);
	vec3 lake = mix(low,high,.498+.155*swell+.143*chime+.193*cos(.27*p.x+.13*p.y+.38*wake));
	lake += vec3(.318,.727,.912)*glint*(.502+.143*wake);
	lake += vec3(.219,.469,.967)*moon*(.142+.58*glint);
	lake += vec3(.958,.367,.082)*lantern*(.172+.526*glint);
	ALBEDO = OUTPUT_IS_SRGB ? sqrt(max(lake,vec3(0.))) : lake;
}
