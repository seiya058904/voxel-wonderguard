shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform int design = 3;
uniform float moment = 0.0;
varying vec3 pigment;
varying float height;

void vertex() {
	pigment = OUTPUT_IS_SRGB ? COLOR.rgb : pow((COLOR.rgb + vec3(0.055))/1.055,vec3(2.4));
	height = VERTEX.y;
}

void fragment() {
	vec2 c = UV;
	float border = abs(c.y);
	ALBEDO = pigment;
	ROUGHNESS = 0.63;
	SPECULAR = 0.326;
	if (height > 0.022) {
		if (design == 3) {
			float aa = max(fwidth(c.x),fwidth(c.y));
			float d1 = sin(c.x * 119.0 + c.y*61.0);
			float d2 = sin(c.x * 89.0 - c.y*83.0);
			float threads = 0.912 + 0.184 * d1*d2*(1.0-smoothstep(0.012,0.048,aa));
			float weave = sin(12.5664 * (c.x-c.y))*sin(12.5664 * (c.x+c.y));
			float fringe = smoothstep(0.441,0.756,border);
			float shine = 0.087 * smoothstep(0.469,0.871,weave) * (0.43 + 0.57*fringe);
			float pleat = c.x*2.35+sin(0.928*c.x)+0.71*c.y;
			float valley = pow(abs(sin(pleat)),13.781);
			float roll = 0.92 + 0.128*cos(pleat) - valley*0.25;
			vec2 p = vec2((fract(c.x*0.171)-0.5)*5.84,c.y);
			float knot = abs(p.x)+border;
			float leaf = abs(knot-0.257);
			float gilt = 1.0-smoothstep(0.014-aa*0.211,0.023+aa*0.49,leaf);
			gilt += (1.0-smoothstep(0.107,0.137,knot));
			gilt += (1.0-smoothstep(0.022,0.047,min(abs(p.x),border)))*(1.0-smoothstep(0.399,0.442,knot));
			gilt += 1.0-smoothstep(0.007,0.019+aa*0.358,abs(border-0.618-0.013*sin(c.x*18.661)));
			gilt = clamp(gilt,0.0,1.0);
			vec3 cloth = pigment*roll*threads*(1.0-fringe*0.21)+vec3(0.86,0.18,0.07)*shine;
			ALBEDO = mix(cloth,vec3(0.932,0.486,0.117)*roll,gilt);
			EMISSION = pigment*0.091 + vec3(0.528,0.234,0.031)*gilt;
			ROUGHNESS = 0.511 - 0.135*gilt;
			METALLIC = 0.46*gilt;
		} else if (design == 4) {
			float step_y = smoothstep(0.469,0.501,border) * (1.0-smoothstep(0.511,0.54,border));
			float pulse = exp(-abs(fract(c.x*0.139 - moment*0.497)-0.5)*24.0);
			float flux = (0.41+pulse*0.76) * smoothstep(0.34,0.71,border);
			float scale = abs(fract(c.x*0.56+border*0.29)-0.5);
			float chevron = (1.0-smoothstep(0.0,0.029,scale))* (1.0-smoothstep(0.2,0.41,border));
			float joint = (1.0-smoothstep(0.007,0.034,abs(fract(c.x*1.673)-0.5)))*smoothstep(0.395,0.55,border);
			float cell=abs(fract(c.x*1.823)-.5);
			float rib=1.-smoothstep(.009,.037,cell);
			float shine=pow(max(.0,sin(c.y*9.72+moment*.396+sin(c.x*1.136))),9.);
			ALBEDO = mix(vec3(.049,.182,.397),vec3(.17,.451,.671),.663+.236*cos(c.y*7.99)+.164*sin(c.x*4.71));
			EMISSION = pigment * (.327+flux*.696+step_y*.691+joint*.517) + vec3(.232,.416,.673)*(pulse*.577+chevron+rib*.391+shine*.611);
			EMISSION += vec3(.117,.313,.514)*smoothstep(.61,.763,border);
			ROUGHNESS = 0.414;
		} else if (design == 5) {
			float grain = 0.031 * sin(c.x * 67.53 + c.y*4.97) + 0.027 * cos(c.y*14.7);
			float temper = smoothstep(0.851,0.996,cos(c.y*11.47+sin(c.x*2.673)+0.283*grain));
			float brim = smoothstep(0.543,0.589,border)*(1.0-smoothstep(0.588,0.632,border));
			ALBEDO = pigment * (1.0 + grain + 0.114*temper) * (1.0 - smoothstep(0.49,0.74,border)*0.44);
			ALBEDO += vec3(0.077,0.039,0.019) * brim;
			ROUGHNESS = 0.394-0.098*temper;
			SPECULAR = 0.341;
		} else if (design == 6) {
			// A pair of scalloped bands echoes the scales below the garden.
			float u = (fract(c.x*1.68)-.5)*.595;
			float wave = length(vec2(u,border-.631));
			float aa = clamp(fwidth(c.x),.006,.057);
			float ribs = min(abs(wave-.297),abs(border-.605));
			float stroke = 1.-smoothstep(.014,.021+.51*aa,ribs);
			float motif = stroke*smoothstep(.28,.36,border);
			ALBEDO = mix(pigment,vec3(.617,.213,.043),.61*motif);
			ROUGHNESS = .63-.173*motif;
		} else if (design >= 8) {
			float edge = smoothstep(0.56,0.62,border);
			float aa = min(0.09,max(fwidth(c.x),fwidth(c.y)));
			float width = 0.013 + 0.53*aa;
			float line = 1.-smoothstep(0.,width,abs(border-0.603));
			float joint = 1.-smoothstep(0.,width,abs(border-.242));
			float x = fract(c.x * .25 + .5)*4.-2.;
			ALBEDO = pigment * (1.-.14*edge-.115*joint);
			// Stagger the three courses by half a brick. Fade individual
			// joints when a slab becomes too small to read at atlas scale.
			vec2 blocks = vec2(c.x*1.846+.46*floor(c.y*2.+1.5),c.y*2.+1.5);
			vec2 grout = abs(fract(blocks)-.5);
			float cut = smoothstep(.464-aa,.491,max(grout.x,grout.y));
			float tone = fract(dot(floor(blocks),vec2(.631,.314)));
			ALBEDO *= 1.+(.169*(tone-.5)-.142*cut)*(1.-smoothstep(.036,.103,aa));
			if (design == 8) {
				// Honeycomb seals set flush into the garden walk.
				float hex = max(border,abs(x)*.866+border*.5);
				float wax = 1.-smoothstep(.018,.018+width,abs(hex-.203));
				ALBEDO = mix(ALBEDO,vec3(.962,.43,.041),max(line,wax*.57));
			} else if (design == 9) {
				float stud = step(.9,fract(c.x*.82))*smoothstep(.46,.53,border);
				ALBEDO *= 1.-.32*max(stud,line);
			} else if (design == 10) {
				float stamp = 1.-smoothstep(.017,.017+width,abs(x+border*.828));
				ALBEDO = mix(ALBEDO,vec3(.887,.399,.109),max(line,stamp*(1.-smoothstep(.24,.29,border))*.44));
				float run = smoothstep(.54,.57,border);
				float strap = 1.-smoothstep(.009,.009+width,abs(border-.538));
				float fix = 1.-smoothstep(.021,.021+.464*aa,length(vec2(fract(c.x*2.)*.5-.25,border-.678)));
				ALBEDO *= (1.-.241*cut-.237*strap-.109*run);
				ALBEDO = mix(ALBEDO,vec3(.33,.119,.067),fix*.741);
				EMISSION = vec3(.14,.091,.067)*line+vec3(.195,.117,.043)*run;
				METALLIC=.36*run;
				ROUGHNESS = .471;
			} else {
				float bud = 1.-smoothstep(.008,.008+width,abs(length(vec2(x,border-.482))-.072));
				ALBEDO = mix(ALBEDO,vec3(.741,.414,.151),max(line,bud*.52));
				EMISSION = pigment*.113+vec3(.167,.106,.047)*line;
				ROUGHNESS = .431;
			}
		}
	}
}
