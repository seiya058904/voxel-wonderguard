shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment = 0.0;
uniform int biome = 0;
uniform int island = 0;
uniform bool far_bank = false;
uniform bool satellite = false;
varying float shine;
varying float cushion;
varying float mist;
varying float depth_glow;
varying vec3 timber;
varying float elevation;

void vertex() {
	// Instance colours in the shared scenes are linear. The Compatibility
	// renderer works in sRGB, so convert once per vertex before lighting.
	if (OUTPUT_IS_SRGB) { COLOR.rgb = sqrt(max(COLOR.rgb,vec3(0.))); }
	vec3 pivot = MODEL_MATRIX[3].xyz;
	timber = pivot;
	elevation = NORMAL.y;
	float size_y = max(0.03, length(MODEL_MATRIX[1].xyz));
	float height = clamp((VERTEX.y - pivot.y) / size_y + 0.5, 0.0, 1.0);
	cushion = 1.0 - (1.0 - height) * INSTANCE_CUSTOM.b;
	shine = INSTANCE_CUSTOM.g;
	mist = 0.0;
	depth_glow = 0.0;
	if (biome == 0) {
		mist = (1.0-smoothstep(-5.72,-1.196,VERTEX.y))*(satellite ? 0.173 : 0.694);
		if (satellite && INSTANCE_CUSTOM.r < -1.0) {
			mist = mix(mist,0.864,1.0-smoothstep(-0.153,0.916,height));
			if (INSTANCE_CUSTOM.r < -2.5) {
				VERTEX.y += (1.0-height)*sin(moment*4.168+pivot.x*29.013)*0.213;
			}
		}
	} else if (biome == 6 && satellite) {
		mist = mix(0.181,0.566,1.0-smoothstep(-10.61,-0.69,VERTEX.y));
		if (INSTANCE_CUSTOM.r < -1.0) {
			mist = mix(mist,0.928,1.0-smoothstep(-0.134,0.883,height));
			if (INSTANCE_CUSTOM.r < -2.5) {
				// Slivers of falling water on the islands under the festival.
				VERTEX.y += (1.0-height)*sin(moment*4.168+pivot.x*29.013)*0.213;
			}
		}
	} else if (biome == 1) {
		mist = 1.0 - smoothstep(-9.37, -0.69, VERTEX.y);
	} else if (biome == 2) {
		depth_glow = max(0.0,1.0 - abs(VERTEX.y + 1.36) * 0.755);
	} else if (biome >= 8) {
		float depth = 1.0 - smoothstep(-7.35,-.52,VERTEX.y);
		mist = depth*(biome == 9 ? .31 : (island==15 ? .116 : (island==13 ? .263 : .43)));
		if (biome == 11 && INSTANCE_CUSTOM.r < -.5) {
			float a = moment*.49 - INSTANCE_CUSTOM.r*2.39;
			VERTEX += vec3(.339*sin(a),.84*sin(1.097*a),.72*cos(a));
		}
		if (satellite) {
			mist = (.15 + .49*depth) * (1.-step(1.9,shine));
			if (biome == 8 || biome == 10) { mist *= .639; }
		}
	}
	if (biome == 0 && !satellite && INSTANCE_CUSTOM.r < -1.5 && INSTANCE_CUSTOM.r > -4.) {
		float pin=moment*(.69*20./12.)-.2617994;
		float pulse=.5+.5*cos(pin);
		if (INSTANCE_CUSTOM.r > -2.5) {
			VERTEX.xz = pivot.xz+(VERTEX.xz-pivot.xz)*(.418+.59*pulse);
			shine+=.367*pulse;
		} else {
			float s=fract(moment*.536+INSTANCE_CUSTOM.r);
			VERTEX+=vec3(-.548,0.,.836)*s*2.229;
		}
	}
	if (biome == 0 && !satellite && INSTANCE_CUSTOM.r < -8.) {
		float wing=-INSTANCE_CUSTOM.r;
		float pair=round(wing);
		float side=sign(wing-pair);
		float phase=moment*(1.077+.161*sin(pair))+pair*3.507;
		float flutter=.453+.873*sin(moment*20.41+pair*2.41+.96*sin(phase*3.12));
		float pivot_dx=length(MODEL_MATRIX[0].xyz);
		float end = pivot_dx>.121 ? .077 : (pivot_dx>.076 ? .053 : .122);
		float w=VERTEX.x-pivot.x+side*end;
		VERTEX.y+=side*w*sin(flutter);
		VERTEX.x-=w*(1.-cos(flutter))*abs(side);
		VERTEX+=vec3(.791*cos(phase),.294+.262*cos(phase*2.13)+.071*sin(phase*6.71),.496*sin(phase*1.713));
	}
	if (biome == 1 && INSTANCE_CUSTOM.r < -.99) {
		if (INSTANCE_CUSTOM.r < -2.5) {
			float u=clamp((VERTEX.x-6.23)/5.577,.0,1.);
			float sag=sin(3.14159*u);
			VERTEX.z+=sag*.142*cos(moment*1.1);
			VERTEX.y+=sag*(.067*cos(moment*1.773)+.047*sin(u*4.63-moment*2.673));
		} else {
			float end=-1.-INSTANCE_CUSTOM.r;
			float phase=moment*3.104+end*7.543+pivot.x*.217;
			VERTEX.y+=end*(.19*sin(phase)+.063*cos(2.1*phase));
			VERTEX.z+=end*.117*cos(phase*.694);
		}
	}
	if (biome == 2 && INSTANCE_CUSTOM.r < -.99) {
		float bend=-1.-INSTANCE_CUSTOM.r;
		float t=moment*2.069+VERTEX.x*1.471+VERTEX.y*.371;
		VERTEX.z+=bend*(.091*cos(t)+.046*sin(t*1.647));
		VERTEX.x+=bend*.031*cos(t*.811);
	}
	if (biome == 3 && INSTANCE_CUSTOM.r < -.99) {
		float t = -1.-INSTANCE_CUSTOM.r;
		float phase = moment*3.917-6.73*t+VERTEX.x*.236;
		VERTEX.y += t*(.247*sin(phase)+.134*sin(phase*1.37));
		VERTEX.x += t*.113*cos(phase);
	}
	if (biome == 6 && !satellite && INSTANCE_CUSTOM.r < -.99) {
		if (INSTANCE_CUSTOM.r < -3.) {
			float drift=fract(-INSTANCE_CUSTOM.r+moment*1.161);
			VERTEX=pivot+(VERTEX-pivot)*sin(drift*3.14159);
			VERTEX+=vec3(.117*sin(drift*6.721+2.793*moment),.523*drift,.089*cos(10.176*drift))*drift;
		} else {
			// Cup pitch of the garden wheel, 16 cups at .616/1.317 rad/s.
			float drop=fract(moment*(16.*.616/(1.317*6.2831853))-INSTANCE_CUSTOM.r);
			VERTEX+=vec3(-.437*drop+.177*drop*drop,-1.848*drop*drop+.469*drop,.559*drop);
		}
	}
	if (biome == 8 && INSTANCE_CUSTOM.r < -.99) {
		float phase=fract(moment*.52-INSTANCE_CUSTOM.r);
		float size=(.41+phase*1.376)*smoothstep(.0,.17,phase)*(1.-smoothstep(.68,1.,phase));
		VERTEX=pivot+(VERTEX-pivot)*(.017+size);
		VERTEX+=vec3(-1.763*phase*phase+.156*sin(phase*12.),phase*2.347,.169*sin(.231*moment+pivot.y*23.));
	}
	// Broadcloth bows between spars. The row weights keep the stitched
	// hems, heraldry and gold piping on the same pressure surface.
	if (biome == 10 && INSTANCE_CUSTOM.r < -.01) {
		float s = -INSTANCE_CUSTOM.r;
		vec3 bend = normalize(MODEL_MATRIX[2].xyz);
		float wind = .64*sin(moment*1.81 - pivot.x*.74) + .36*sin(moment*3.14 - pivot.x*1.8 + pivot.y*.26);
		VERTEX += bend*s*wind;
	}
	if (INSTANCE_CUSTOM.r > 0.0) {
		float gust = sin(moment * 1.74 - pivot.x * 0.78 + pivot.z * 0.57);
		float rustle = sin(moment * 3.9 - pivot.x * 2.35 - pivot.y * 1.5);
		float amount = INSTANCE_CUSTOM.r * (0.68 + height * 0.32);
		VERTEX.x += amount * (gust * 0.76 + rustle * 0.24);
		VERTEX.z += amount * 0.39 * cos(moment * 2.1 + pivot.z - pivot.x * 0.5);
	}
}

void fragment() {
	ALBEDO = COLOR.rgb * cushion * (1.0 - mist);
	vec3 sky_fill = biome == 1 ? vec3(0.713,0.482,0.569) : vec3(0.227,0.396,0.659);
	if (biome == 8) { sky_fill = vec3(.022,.119,.067); }
	if (biome == 9) { sky_fill = vec3(.247,.069,.302); }
	if (biome == 11) { sky_fill = vec3(.039,.091,.193); }
	EMISSION = COLOR.rgb * shine * (1.0 - mist * 0.78) + sky_fill * mist;
	EMISSION += depth_glow * vec3(0.0,0.344,0.349) * max(0.0,COLOR.b - COLOR.r * 0.3);
	if (far_bank) {
		ALBEDO *= 0.237;
		EMISSION = EMISSION * 0.424 + vec3(0.013,0.026,0.083);
	}
	ROUGHNESS = mix(0.84, 0.4, min(1.0, shine));
	SPECULAR = 0.32;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	// The chamfer is measured in screen space so exposed arrises pick up
	// a rim at play distance without turning every tiny cube into a grid.
	vec2 edge_uv = min(UV,1.-UV);
	vec2 grain = clamp(fwidth(UV),vec2(.001),vec2(1.));
	vec2 shoulder = min(vec2(.105),.018+grain*.94);
	vec2 band = (1.-smoothstep(vec2(.0),shoulder,edge_uv)) * (1.-smoothstep(vec2(.082),vec2(.41),grain));
	vec2 slope = sign(UV-.5)*band;
	float lip = max(band.x,band.y);
	vec3 cut_n = normalize(NORMAL+.48*(TANGENT*slope.x+BINORMAL*slope.y));
	float upward = max(.0,elevation);

	float seam = .47*smoothstep(.06,.72,lip);
	NORMAL = cut_n;
	float enamel = smoothstep(.081,.31,COLOR.b-COLOR.r);
	float gilding = smoothstep(.20,.55,COLOR.r)*smoothstep(.049,.236,COLOR.g-COLOR.b);
	gilding *= (1.-smoothstep(.35,1.16,shine))*(1.-smoothstep(.0,.14,COLOR.g-COLOR.r));
	float face = max(.0,dot(cut_n,VIEW));
	float satin = pow(1.-min(1.,face),2.);
	vec3 reflected = reflect(-VIEW,cut_n);
	float lamp = pow(max(0.,dot(reflected,vec3(-.418,.62,.657))),17.);
	float pin = pow(max(0.,dot(reflected,vec3(.65,.359,.668))),24.);
	float bounce = (.25+.75*smoothstep(-.14,.86,dot(cut_n,vec3(-.278,.892,.362))));
	vec3 alloy = vec3(1.06,.726,.312);
	ALBEDO *= mix(vec3(.866,.897,.956),vec3(1.03),upward) * (1.+.132*lip);
	EMISSION += (COLOR.rgb*.224+.036)*seam*bounce*(1.-mist);
	ROUGHNESS = min(ROUGHNESS,.77-.144*lip-.189*enamel-.29*gilding);
	SPECULAR += .079*seam;
	if (biome != 8 && biome != 9) {
		METALLIC = .31*gilding;
		EMISSION += (1.-mist)*gilding*alloy*(.106*lip+.12*satin+.69*lamp+.39*pin);
	}
	if (island == 15 || island == 13) {
		ALBEDO *= vec3(.866,.821,.892)*(.764+.328*upward);
		EMISSION *= vec3(.947,.815,.743);
	}
	if (biome == 10) {
		// Oiled mahogany, rolled brass and blue enamel need different
		// reflections on the mail quay. Retain the red signal lights.
		vec3 local = timber*vec3(.872,1.137,.611);
		float plank = .5+.5*sin(local.x+local.z+sin(local.y*3.338));
		float bloom = max(gilding,enamel);
		ALBEDO *= mix(vec3(.688,.732,.827),vec3(1.046,.997,.975),upward);
		ALBEDO *= 1.-.143*plank*(1.-bloom);
		EMISSION += (1.-mist)*enamel*vec3(.148,.342,.621)*(.24*lip+.42*satin+.53*lamp);
		EMISSION += (1.-mist)*alloy*gilding*(.132*bounce+.31*lip);
	}
#else
	// One broad skylight is enough to recover the profiles of the lunar
	// dragon and the ore carrier without enabling extra lights on Web.
	float metal=smoothstep(.177,.511,COLOR.r-COLOR.b)*smoothstep(.187,.469,COLOR.g);
	float bounce=.296+.704*max(.0,dot(NORMAL,vec3(-.494,.337,.801)));
	float night = (biome == 9 || biome == 11 || island == 12 || island == 2 || island == 14) ? 1. : .0;
	float edge = 1.-clamp(dot(NORMAL,VIEW),.0,1.);
	EMISSION+=COLOR.rgb*(.064+.087*bounce+.091*edge+night*.175)*(1.-mist);
	if (biome == 11 || biome == 9) {
		EMISSION+=vec3(.064,.084,.147)*bounce*(1.-mist);
	}
	if (island == 13 || island == 15 || (biome == 10 && island != 14)) {
		ALBEDO*=vec3(.87,.797,.888)*(.793+.272*max(.0,elevation));
		ALBEDO*=1.-.146*metal;
		EMISSION*=1.-.187*metal;
	} else if (island == 14) {
		EMISSION+=vec3(.038,.017,.067)*bounce;
	}
#endif
	if (biome == 9 || biome == 8) {
		// Brass has two crisp glints, the basalt has only a cool rim. Exclude
		// yellow-green foliage and emissive inserts from metallic reflections.
		float alloy = smoothstep(.048,.339,COLOR.r-COLOR.b);
		alloy *= smoothstep(-.018,.066,COLOR.r-COLOR.g)*(1.-smoothstep(.52,1.2,shine));
		vec2 margin = min(UV,1.-UV);
		float facet = min(margin.x,margin.y);
		float bevel = (1.-smoothstep(.018,.054,facet))*step(.001,UV.x+UV.y);
		vec2 cut = sign(UV-.5)*(1.-smoothstep(vec2(.0),vec2(.051),margin));
		vec3 bevel_normal = normalize(NORMAL+.331*bevel*vec3(cut.x,-cut.y,0.));
		float rim = pow(1.-max(0.,dot(NORMAL,VIEW)),2.);
		vec3 ray = reflect(-VIEW,bevel_normal);
		float gleam = pow(max(0.,dot(ray,vec3(-.391,.531,.748))),21.);
		float glint = pow(max(0.,dot(ray,vec3(.544,.789,.281))),45.);
		float side = 1.-max(0.,dot(NORMAL,vec3(.0,.837,.547)));
		ROUGHNESS = .684-.374*alloy-.103*bevel;
		METALLIC = .039+(OUTPUT_IS_SRGB ? .286 : .534)*alloy;
		ALBEDO *= .949+.173*bevel;
		if (biome == 8) {
			float leaf=smoothstep(.022,.196,COLOR.g-COLOR.r);
			float shade=smoothstep(.0,.52,sin(timber.z*1.239+timber.x*.38+moment*.347)+cos(timber.y*.41-timber.x*.618));
			ALBEDO*=mix(vec3(.647,.488,.454),vec3(1.),.151+.72*max(0.,elevation));
			ALBEDO*=1.-leaf*(.236+.189*shade);
			EMISSION+=vec3(.107,.192,.071)*leaf*rim*(.63+.37*shade);
			if (satellite) {
				ALBEDO*=mix(vec3(.389,.572,.681),vec3(.926,.94,.678),shade);
				EMISSION+=vec3(.181,.227,.034)*shade*smoothstep(.6,4.3,timber.y)*leaf;
			}
			ROUGHNESS+=.114*alloy;
		}
		if (biome == 9) {
			ALBEDO *= mix(vec3(1.),vec3(.581,.611,.734),side);
			EMISSION += vec3(.038,.036,.089)*rim*(1.-alloy);
		}
		EMISSION += COLOR.rgb*(.048+.073*alloy+rim*.254);
		EMISSION += vec3(1.238,.813,.469)*(gleam*.791+glint*.886)*alloy;
		EMISSION += vec3(.148,.104,.057)*bevel*(.32+.76*alloy);
	}
	if (biome == 4) {
		float copper = smoothstep(0.066,0.363,COLOR.r - COLOR.b);
		float glint = pow(max(0.0,dot(reflect(-VIEW,NORMAL),
			normalize(vec3(-0.5+0.54*sin(moment*0.431),0.364,0.71)))),37.0);
		ROUGHNESS = 0.611 - 0.314*copper;
		METALLIC = 0.18 + 0.28*copper;
		EMISSION += COLOR.rgb * (0.12 + copper*(0.18+glint*0.814));
	}
}
