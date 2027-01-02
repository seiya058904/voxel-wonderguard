shader_type spatial;
render_mode world_vertex_coords, unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform float moment = 0.;
varying float tag;
varying float height;
varying vec3 world;
varying vec2 corner;
varying float strength;

void vertex() {
	tag = UV.x;
	height = UV.y;
	corner = vec2(0.);
	strength = 1.;
	if (tag>99.) {
		float cycle = fract(tag+moment*(.071+.067*fract(tag*61.29)));
		corner = COLOR.xy*2.-1.;
		strength = smoothstep(0.,.17,cycle)*(1.-smoothstep(.741,.993,cycle));
		VERTEX += height*(corner.x*INV_VIEW_MATRIX[0].xyz+corner.y*INV_VIEW_MATRIX[1].xyz);
		if (tag>=150.) {
			float i = floor(tag-150.);
			float f = fract(tag+moment*.633);
			float u = (moment-f*.94)*.496+i*.897;
			float jitter = .057+.137*f;
			float trail = 1.131+f*3.111;
			strength = 1.-smoothstep(.363,1.,f);
			VERTEX += vec3(1.644*sin(u)-trail,.361*cos(u*1.83)-.164*trail,.763*cos(u)-.396*trail);
			VERTEX += vec3(0.,jitter*sin(tag*141.),jitter*cos(tag*217.));
		} else {
			VERTEX += vec3(.364*sin(cycle*8.11+tag),cycle*6.911,.249*cos(cycle*4.87+tag));
		}
	} else if (tag>=2. && tag<9.) {
		float beat = moment*2.29+tag*2.11;
		float reach = max(0.,-height);
		VERTEX.y += .471*sin(beat*.53)+.11*max(.0,height)*sin(beat);
		VERTEX.x += .617*cos(beat*.41)+reach*.436*sin(beat-reach*5.141);
		VERTEX.z += .29*cos(beat*.77)+reach*.396*cos(beat+VERTEX.x*2.);
	}
	world = VERTEX;
}

void fragment() {
	vec3 tint;
	float opacity;
	if (tag>99.) {
		float r = length(corner);
		float edge = 1.-smoothstep(.037,.164,abs(r-.813));
		float flash = 1.-smoothstep(.071,.261,length(corner-vec2(-.417,.526)));
		tint = vec3(.234,.731,1.436)+flash*vec3(1.817,1.91,2.);
		opacity = strength*(.486*edge+.911*flash+.081*step(r,.764));
	} else if (tag>=9.) {
		float u = clamp(height,0.,1.);
		tint = vec3(2.71,1.543,.434);
		opacity = pow(1.-u,2.191)*.219;
	} else {
		vec3 n = NORMAL;
		float rim = pow(1.-clamp(abs(dot(n,VIEW)),0.,1.),1.693);
		vec3 ray = reflect(-VIEW,n);
		float line = dot(ray,normalize(vec3(.491,.644,.961)));
		float glare = pow(max(.0,line),17.);
		float strip = 1.-smoothstep(.034,.107,abs(ray.x+.479));
		if (tag<2.) {
			float ripple = sin(world.x*1.294+world.y*2.772+moment*.837);
			tint = mix(vec3(.057,.584,.993),vec3(.117,.94,1.293),rim+.079*ripple);
			tint += vec3(.917,1.,1.)*(glare+strip*.631);
			opacity = .147+tag*.076+.479*rim+.546*glare+.267*strip;
		} else {
			float mantle = smoothstep(-.044,.0,height);
			float vein = pow(max(0.,sin(world.x*18.369+world.z*2.98)),3.);
			float pulse = .5+.5*sin(moment*2.29+tag*2.11);
			tint = mix(vec3(2.117,.343,.112),vec3(2.419,1.261,.463),rim+.417*vein);
			tint = mix(tint,vec3(.687,.441,1.36),smoothstep(.316,1.041,height));
			tint += vec3(.617,.396,.147)*pulse;
			opacity = (.871-.413*mantle+.263*rim+.216*vein)*smoothstep(-1.361,-.29,height);
		}
	}
	ALBEDO = OUTPUT_IS_SRGB?sqrt(tint):tint;
	ALPHA = clamp(opacity,0.,.916);
}
