shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

// 0 is solid sculpture, 1 the shelf of sand, 2 the tessellated path.
// A single moving light field crosses all surfaces in world metres.
uniform int substrate = 0;
uniform float moment;
uniform int detail = 2;
uniform int district = 0;
varying vec3 at;
varying vec3 pigment;
varying float lustre;
varying float nacre;
varying float slope;

vec2 salt(vec2 p) {
	vec3 d = fract(p.xyx*vec3(.1493,.1131,.1327));
	d += dot(d,d.zxy+19.19);
	return fract((d.xx+d.yz)*d.zy);
}

float lens(vec2 p, float t) {
	p += .159*vec2(cos(p.y*2.231+p.x*.663+t*.861), sin(p.x*2.367-p.y*.379-t*.76));
	vec2 tile = floor(p);
	vec2 st = fract(p);
	vec2 closest = vec2(6.0);
	for (int x=-1; x<=1; x++) {
		for (int y=-1; y<=1; y++) {
			vec2 n = vec2(float(x),float(y));
			vec2 seed = salt(tile+n);
			vec2 site = n+.5+.151*(seed-.5)+.239*sin(6.2831853*seed+t*.741);
			vec2 d = st-site;
			float m = dot(d,d);
			closest = vec2(min(m,closest.x),min(closest.y,max(m,closest.x)));
		}
	}
	float gap = closest.y-closest.x;
	float refraction = .592+.408*sin(p.x*2.86+p.y*4.01+t*1.832);
	return (1.0-smoothstep(.0,.071,gap))*refraction+(1.0-smoothstep(.0,.228,gap))*.277;
}

void vertex() {
	if (substrate == 0) {
		float motion = INSTANCE_CUSTOM.r;
		vec3 pivot = MODEL_MATRIX[3].xyz;
		float w = clamp(.5+(VERTEX.y-pivot.y)/max(.02,length(MODEL_MATRIX[1].xyz)),0.0,1.0);
		lustre = INSTANCE_CUSTOM.g;
		nacre = float(motion<-.5 && motion> -8.0);
		float shade = INSTANCE_CUSTOM.b;
		if (motion< -8.0) {
			// All blocks of a fish share its phase. The tail gets an extra
			// flick about the right axis of the individual swimmer.
			float a = shade+moment*(1.873+.568*cos(shade*7.74));
			float swing = floor(abs(motion)*.1);
			float weight = fract(abs(motion));
			float drift = (.079+.084*swing)*cos(a*1.293);
			float tail = weight*.093*sin(3.198*a);
			VERTEX += normalize(MODEL_MATRIX[0].xyz)*(drift+tail);
			VERTEX.y += (.054+.089*swing)*sin(.876*a);
			shade = .08;
		} else if (motion>0.0) {
			float bend = sin(moment*.875+pivot.z*1.262+VERTEX.y*.733);
			VERTEX.x += motion*(.532*bend+.389*sin(1.861*moment+pivot.x*.557+VERTEX.y*.511));
			VERTEX.z += motion*.526*cos(1.116*moment+pivot.z*.766+VERTEX.y*.664);
		} else if (motion < -1.5) {
			// A short wave travels from the mantle to each of the curled arms.
			float phase = moment*1.497 - 5.287*shade - motion*4.431;
			float reach=shade*shade;
			float draw=.5+.5*sin(moment*.917+motion*4.1);
			VERTEX.x += shade*.107*sin(phase)+reach*.239*draw*cos(phase-.38);
			VERTEX.z += shade*.093*cos(phase)+reach*.241*sin(phase-.781);
			VERTEX.y += reach*(.147+.316*draw)*(1.0+sin(phase-.613));
			shade = .097;
		}
		pigment = (OUTPUT_IS_SRGB ? sqrt(COLOR.rgb) : COLOR.rgb) * (1.0-shade*(1.0-w));
	} else {
		pigment = OUTPUT_IS_SRGB ? COLOR.rgb : pow((COLOR.rgb+vec3(.055))/1.055,vec3(2.4));
		lustre = 0.0;
		nacre = 0.0;
	}
	at = VERTEX;
	slope = max(.0,NORMAL.y);
}

void fragment() {
	vec2 p = at.xz + at.y*vec2(-.387,.238);
	float t = moment;
	float falloff = smoothstep(-11.75,-.79,at.y);
	float light = .0;
	if (detail>0 && falloff>.02 && district!=1) {
		light = lens(p*.764,t)*(.178+.822*slope)*falloff;
	} else {
		light = .127*slope*falloff;
	}
	vec3 base = pigment;
	vec3 glow = base*lustre;
	float roughness = .783;
	if (substrate == 1) {
		float ripples = .5+.5*sin(2.612*p.y+1.728*sin(2.3*p.x-.6*p.y));
		float sand = salt(floor(p*19.273)).x;
		float ribbon = smoothstep(.62,.96,ripples+.08*sand);
		base *= (.687 + .128*ripples + .14*(sand-.5));
		base = mix(base,vec3(.139,.446,.394),.24*ribbon);
		glow += base*.061;
		light *= .817+.187*cos(p.y*.79+p.x*.427);
	} else if (substrate == 2 && at.y>.026) {
		// Fan-shaped shell mosaics follow arc-length UVs around every turn.
		float x = (fract(UV.x*.741)-.5)*1.35;
		float y = abs(UV.y);
		float aa = max(.004,.54*max(fwidth(UV.x),fwidth(UV.y)));
		vec2 fan = vec2(x,y+.177);
		float r = length(fan);
		// The alternating rows of chipped field tiles sit beneath the gilded fans.
		vec2 stagger = vec2((UV.x+.146*step(.0,UV.y))/.292, y*4.511);
		stagger.x += .5*mod(floor(stagger.y),2.0);
		vec2 micro = salt(floor(stagger));
		vec2 seam = abs(fract(stagger)-.5);
		float grout_tile = smoothstep(.425,.492,max(seam.x,seam.y));
		base *= .861+.15*micro.x-.173*grout_tile;
		float rib = abs(sin(7.0*atan(x,fan.y)))*r*.159;
		float shell = min(min(abs(r-.743),abs(y-.641)),rib+.271*step(.743,r));
		float joint = min(abs(y-.578),abs(abs(x)-.675));
		float line = 1.0-smoothstep(.013-aa,.022+aa,shell);
		float grout = 1.0-smoothstep(.004-aa,.012+aa,joint);
		float pearl = 1.0-smoothstep(.037-aa,.05+aa,length(vec2(abs(x)-.49,y-.429)));
		float gilt = max(max(line,grout*.627),pearl);
		base = mix(base*.882,vec3(.631,.231,.026),gilt);
		glow += base*(.118+.113*gilt);
		roughness = .573-.173*gilt;
		light *= .419;
	} else if (nacre>.5) {
		float fresnel = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.1);
		vec3 ray = reflect(-VIEW,NORMAL);
		float specular_rim = pow(max(0.0,dot(ray,normalize(vec3(-.332,.561,.711)))),22.0);
		float film = dot(ray,vec3(4.171,5.133,2.92))+.419*sin(at.x*3.67+at.z*3.97);
		vec3 pearl = .5+.5*cos(film+vec3(.0,2.05,4.2));
		glow += (.027+fresnel*.053)*pearl+.533*specular_rim+.246*base*vec3(1.0,.335,.179);
		float patina=salt(floor(at.xy*8.71+at.z*2.87)).y;
		float opal=smoothstep(.663,.971,patina)*(.171+.274*fresnel+.642*specular_rim);
		vec3 shell_ice=vec3(.104,.62,.873)*opal;
		base = base*vec3(.947,.629,.492)*(.797+.219*patina) + shell_ice*.85;
		glow+=shell_ice*.591+vec3(1.06,.44,.131)*smoothstep(.961,.997,patina)*.229;
		roughness = .274+.176*patina;
	}
	glow += (vec3(.156,.211,.169)+base*.374)*light;
	float haze = (1.0-smoothstep(-9.478,-.117,at.y))*.734;
	if (district==1) {
		float distance_haze = smoothstep(13.1,26.87,length(at.xz));
		haze = .238+.469*distance_haze;
		base *= vec3(.104,.218,.327);
		glow = vec3(.0,.098,.147)*min(.791,max(0.0,at.y*.193+.259));
	} else if (district==2) {
		haze *= .187;
		float warm = smoothstep(.17,.714,base.r-base.b);
		glow += base*vec3(.73,.475,.287)*warm;
		roughness = .349;
	}
	ALBEDO = base*(1.0-haze);
	EMISSION = glow*(1.0-haze)+vec3(.005,.068,.136)*haze;
	ROUGHNESS = roughness;
	SPECULAR = .394;
}
