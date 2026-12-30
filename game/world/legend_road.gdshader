shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform int design = 3;
uniform float moment = 0.0;
varying vec3 pigment;
varying float height;

void vertex() {
	pigment = pow((COLOR.rgb + vec3(0.055))/1.055,vec3(2.4));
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
			ALBEDO = pigment * (0.68+0.206*cos(c.y*4.19));
			EMISSION = pigment * (0.56 + flux + step_y*0.91 + joint) + vec3(0.119,0.407,0.779) * (pulse + chevron);
			ROUGHNESS = 0.414;
		} else if (design == 5) {
			float grain = 0.031 * sin(c.x * 67.53 + c.y*4.97) + 0.027 * cos(c.y*14.7);
			float temper = smoothstep(0.851,0.996,cos(c.y*11.47+sin(c.x*2.673)+0.283*grain));
			float brim = smoothstep(0.543,0.589,border)*(1.0-smoothstep(0.588,0.632,border));
			ALBEDO = pigment * (1.0 + grain + 0.114*temper) * (1.0 - smoothstep(0.49,0.74,border)*0.44);
			ALBEDO += vec3(0.077,0.039,0.019) * brim;
			ROUGHNESS = 0.394-0.098*temper;
			SPECULAR = 0.341;
		}
	}
}
