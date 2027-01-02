shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;
uniform float moment = 0.;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

void fragment() {
	vec3 ray = reflect(-VIEW,NORMAL);
	float grazing = 1.-clamp(dot(NORMAL,VIEW),0.,1.);
	float rim = pow(grazing,1.89);
	float stripe = dot(ray,normalize(vec3(.857,.136,.218)));
	float reflection = abs(stripe+.284+.046*sin(moment*.686));
	float line = 1.-smoothstep(.011,.049,reflection);
	line += .46*(1.-smoothstep(.007,.027,abs(reflection-.117)));
	float light = pow(max(0.,dot(ray,normalize(vec3(-.53,.41,.837)))),34.);
	line *= smoothstep(-.79,.96,ray.y+sin(world.y*1.84)*.41);
	vec3 tint = mix(vec3(.658,.821,1.12),vec3(1.341,1.143,.819),line+light);
	float alpha = min(.864,.021+.287*rim+.617*line+.384*light);
	if (COLOR.r<.5) {
		tint = mix(vec3(1.697,.849,.181),vec3(1.673,1.499,1.403),rim+line);
		alpha = min(.829,.047+.276*rim+.684*line+.572*light);
		if (COLOR.g<.5) {
			float y = world.y*3.194+moment*.717;
			float flash = smoothstep(.631,1.,sin(y));
			tint = vec3(1.721,1.417,.911)+vec3(.671,.991,1.371)*flash;
			alpha = .381+.317*COLOR.b+.147*flash;
		}
	}
	// Reflect the slanted skylight and the brass ribs of the conservatory.
	float aperture=dot(ray,normalize(vec3(.513,.694,-.431)));
	float skylight=pow(max(.0,aperture),11.);
	float rib=abs(fract(ray.x*3.11+ray.y*1.43+world.x*.119)-.5);
	float lattice=(1.-smoothstep(.011,.049,rib))*skylight;
	float edge=pow(1.-abs(dot(NORMAL,VIEW)),4.);
	tint+=vec3(.644,.792,.941)*(skylight+.711*edge);
	alpha=min(.943,alpha+.146*skylight+.318*lattice+.27*edge);
	ALBEDO = tint;
	ALPHA = alpha;
}
