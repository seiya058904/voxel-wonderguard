shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment = 0.;
uniform vec3 eye_west;
uniform vec3 eye_east;
uniform bool satellite = false;
uniform int biome = 10;
varying float light;
varying float shadow;
varying float distance_fog;
varying float ripple;
varying float enamel;

void vertex() {
	vec3 p = MODEL_MATRIX[3].xyz;
	float h = clamp((VERTEX.y-p.y)/max(.031,length(MODEL_MATRIX[1].xyz))+.5,0.,1.);
	float motion = INSTANCE_CUSTOM.r;
	light = INSTANCE_CUSTOM.g;
	shadow = 1.-(1.-h)*INSTANCE_CUSTOM.b;
	float inhale = sin(moment*1.167);
	vec3 drift = vec3(.064*inhale+.067*sin(.818*moment),.146*inhale,.057*cos(moment*1.167));
	if (motion < -4.5) {
		// A school of fish swims in one batch. Tail tips move further.
		float phase = -motion-5.;
		float a = moment*.627+phase;
		float tail = smoothstep(.0,.427,p.x-VERTEX.x);
		VERTEX += vec3(1.87*sin(a),.263*sin(a*1.69+p.z),.674*cos(a)+.269*tail*sin(24.*a));
	} else if (motion < -3.05) {
		float curl = clamp((-motion-3.1)/.821,0.,1.);
		float pulse = 2.131*moment-2.89*curl+p.x*.713;
		VERTEX += drift+curl*vec3(.253*cos(pulse),.137*sin(pulse+.9),.224*sin(pulse));
	} else if (motion < -1.5) {
		// Curls share a continuous deformation field including the suction cups.
		float amount = clamp(-motion-2.,0.,1.);
		float a = moment*1.073+VERTEX.x*.493+VERTEX.z*.187;
		float b = moment*.883+VERTEX.y*.46;
		float phase = a+1.12*b-1.748*amount;
		VERTEX += amount*vec3(.468*cos(b+.21*a),.55*sin(a)+.111*sin(phase),.432*cos(phase));
		light += .127*amount*pow(max(.0,sin(1.143*moment-6.417*amount)),4.);
	} else if (motion < -.5 || motion > 3.5) {
		if (motion > 3.5) {
			// The irises follow the passing couriers. A narrow double lid
			// closes over their glow while the outer sockets stay rigid.
			bool left = mod(motion,2.) < .5;
			vec3 center = left ? eye_west : eye_east;
			float time = moment+(left?.0:.034);
			float squint = smoothstep(.892,.992,cos(time*.864-3.32));
			float turn = smoothstep(-.31,.59,sin(.91*time-.8))-.5;
			if (motion>5.5) {
				VERTEX += vec3(.374*turn,.064*cos(time*1.845),.078*turn*(left?1.:-1.));
			}
			VERTEX.y = mix(VERTEX.y,center.y,.948*squint);
			light *= (1.-.92*squint)*(1.+.19*cos(time*2.5));
		}
		VERTEX += drift;
	} else if (motion > 1.5) {
		// Flex the two fins from opposite sides of the knee.
		float kick = (motion>2.5?1.:-1.)*sin(moment*6.671+p.x);
		VERTEX.y += kick*clamp((p.x-VERTEX.x+.129)*.39,0.,.151);
	} else if (motion > .0) {
		float a = moment*3.6-VERTEX.x*2.876;
		VERTEX.z += motion*sin(a);
		VERTEX.y += motion*.347*cos(a*1.37);
	}
	float deep = 1.-smoothstep(-15.74,-2.63,VERTEX.y);
	float far_side = 1.-smoothstep(-25.41,-10.7,VERTEX.z);
	distance_fog = min(.744,.243*deep+.194*far_side);
	if (satellite) { distance_fog += .057*(1.-distance_fog); }
	float a = VERTEX.x*.699+VERTEX.y*.476+.551*moment;
	float b = VERTEX.z*1.48+VERTEX.x*.594-.713*moment;
	float glint = cos(a*2.37+sin(b*.92))+sin(b+cos(a*1.39));
	ripple = smoothstep(.843,1.957,glint);
	enamel = smoothstep(.046,.321,COLOR.r-COLOR.b)*(1.-smoothstep(.55,.83,COLOR.b));
	if (motion<-.5) { enamel *= .24; }
	if (OUTPUT_IS_SRGB) { COLOR.rgb = sqrt(max(COLOR.rgb,vec3(.0))); }
}

void fragment() {
	vec2 border = min(UV,1.-UV);
	float bevel = (1.-smoothstep(.009,.052,min(border.x,border.y)))*step(.001,UV.x+UV.y);
	vec3 ray = reflect(-VIEW,NORMAL);
	float glint = pow(max(.0,dot(ray,normalize(vec3(.27,.627,.75)))),22.);
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.91);
	vec3 pigment = COLOR.rgb*shadow;
	ALBEDO = pigment*(.897+.26*bevel+.147*ripple)*(1.-distance_fog);
	ROUGHNESS = .561-.281*enamel-.143*bevel;
	METALLIC = .173+.36*enamel;
	float varnish = .042+.139*enamel+(.447+1.197*enamel)*glint+rim*.176+.176*bevel;
	vec3 gilt = mix(vec3(.017,.039,.119),vec3(.437,.157,.014),enamel);
	vec3 fog = OUTPUT_IS_SRGB?vec3(.062,.204,.389):vec3(.004,.042,.147);
	vec3 cyan = vec3(.002,.032,.073)*ripple+vec3(.0,.017,.057)*rim;
	EMISSION = (COLOR.rgb*(light+varnish)+gilt*(bevel*.716+rim*.573)+cyan)*(1.-distance_fog*.79)+fog*distance_fog;
}
