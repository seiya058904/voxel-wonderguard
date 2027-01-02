shader_type spatial;
render_mode world_vertex_coords, unshaded;

uniform float moment = 0.;
varying vec3 world;
varying float mode;
varying float pulse;

void vertex() {
	mode = UV.x;
	pulse = 0.;
	if (mode>1.5 && mode<2.5 && VERTEX.x< -7.5) {
		// Keep the liquid inside the hourglass as the pump refills the
		// upper cup. A falling filament swells when pressure returns.
		float cycle=fract(moment*.077);
		float drop=smoothstep(.0,.777,cycle)-smoothstep(.781,1.,cycle);
		float gain=.5-drop;
		float top=smoothstep(1.081,1.449,UV.y);
		float basin=(1.-smoothstep(-1.562,-1.229,UV.y))*smoothstep(-2.272,-1.621,UV.y);
		VERTEX.y+=.383*gain*top-.372*gain*basin;
		vec2 source=vec2(-11.56,-5.83);
		vec2 offset=VERTEX.xz-source;
		float bead=sin(UV.y*14.31+9.23*moment);
		float neck=(1.-smoothstep(.16,.53,length(offset)));
		VERTEX.xz=source+offset*(1.-.061*top+.12*neck*bead);
		VERTEX.y+=.022*cos(length(offset)*8.-moment*3.77)*(top+basin);
		pulse=.319+.18*bead*neck;
	}
	if (mode>2.5) {
		// All vials share one mesh. The fill cycles advance along the manifold.
		float phase = fract(moment*.139-mode*(3./38.));
		float level = .178+.775*smoothstep(.08,.664,phase)-.775*smoothstep(.82,1.,phase);
		if (mode<30.) {
			VERTEX.y -= (1.-level)*UV.y;
		} else {
			float pumping = smoothstep(.04,.121,phase)*(1.-smoothstep(.634,.704,phase));
			VERTEX.y += (1.-pumping)*UV.y;
			pulse = pumping;
		}
	}
	world = VERTEX;
}

float grain(vec2 p) {
	vec3 v = fract(p.xyx*vec3(.1073,.1098,.1337));
	v += dot(v,v.zyx+33.33);
	return fract((v.x+v.y)*v.z);
}

void fragment() {
	float t = moment;
	float facing = max(.0,dot(NORMAL,VIEW));
	float rim = pow(1.-facing,2.47);
	vec3 ray = reflect(-VIEW,NORMAL);
	float shine = pow(max(0.,dot(ray,normalize(vec3(-.35,.44,.81)))),21.);
	vec2 p = vec2(world.x+world.z*.59,world.y);
	float depth = world.y;
	if (mode<.5) {
		p = world.xz;
		p.y -= t*.671;
		depth = -.831;
	} else if (mode<1.5) {
		p.x -= t*.89;
		p.y += t*.947;
	} else {
		p.y -= t*.337;
	}
	float wave = sin(p.y*7.+p.x*1.41+t*.83+sin(p.x*3.63));
	float spiral = sin(p.y*12.41+sin(p.x*6.37-t*1.74)+world.z*2.74+t*.61);
	float swirl = smoothstep(.144,.911,wave*.51+spiral*.49);
	float film = smoothstep(.56,.911,wave*.29+spiral*.71);
	vec2 bubble = p*vec2(3.647,3.71);
	float seed = grain(floor(bubble));
	float d = length(fract(bubble)-vec2(.391+.193*seed,.479));
	float radius = .044+.169*seed;
	float ring = (1.-smoothstep(.017,.063,abs(d-radius)))*step(.444,seed);
	float glint = ring*(.37+.63*step(.5,fract(bubble.y)));
	vec3 dark = vec3(.286,.037,.002);
	vec3 gold = vec3(1.523,.387,.006);
	float mask = .219+swirl*.293+rim*.733+.111*sin(depth*2.+world.z*.74);
	vec3 color = mix(dark,gold,mask);
	color += vec3(1.,.703,.077)*(.236*film+.126*wave+.41*rim+.294*pulse+.81*glint);
	color += vec3(1.54,1.04,.57)*shine;
	float caustic=pow(max(.0,sin(wave*1.941+spiral+t*.174)),7.);
	color+=caustic*vec3(.507,.114,.008)*(.233+.767*rim);
	color+=vec3(.51,.332,.031)*smoothstep(.735,.98,ray.y)*(.51+rim*.49);
	if (mode>1.5 && mode<2.5) {
		float edge=smoothstep(.21,.88,abs(ray.y));
		float core=1.-smoothstep(.53,1.,facing);
		color*=vec3(.82,.49,.373)*(.81+.27*edge+.14*core);
		color+=vec3(1.127,.484,.087)*(glint*1.41+.647*rim+.173*caustic);
	}
	if (mode<.5) {
		color *= .867;
		color += vec3(.19,.136,.046)*smoothstep(.931,1.,sin(p.x*11.+spiral+t*.71));
	}
	ALBEDO = OUTPUT_IS_SRGB?sqrt(max(vec3(.0),color)):max(vec3(.0),color);
}
