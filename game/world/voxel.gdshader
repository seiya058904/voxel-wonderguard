shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment = 0.0;
uniform int biome = 0;
uniform bool far_bank = false;
uniform bool satellite = false;
varying float shine;
varying float cushion;
varying float mist;
varying float depth_glow;

void vertex() {
	// Instance colours in the shared scenes are linear. The Compatibility
	// renderer works in sRGB, so convert once per vertex before lighting.
	if (OUTPUT_IS_SRGB) { COLOR.rgb = sqrt(max(COLOR.rgb,vec3(0.))); }
	vec3 pivot = MODEL_MATRIX[3].xyz;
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
		mist = depth*(biome == 9 ? .31 : .43);
		if (biome == 11 && INSTANCE_CUSTOM.r < -.5) {
			float a = moment*.49 - INSTANCE_CUSTOM.r*2.39;
			VERTEX += vec3(.339*sin(a),.84*sin(1.097*a),.72*cos(a));
		}
		if (satellite) {
			mist = (.15 + .49*depth) * (1.-step(1.9,shine));
			if (biome == 8 || biome == 10) { mist *= .639; }
		}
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
		METALLIC = .039+.534*alloy;
		ALBEDO *= .949+.173*bevel;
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
