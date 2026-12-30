shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;
uniform float moment = 0.0;
uniform bool globe = false;
varying vec3 normal_world;

void vertex() {
	normal_world = MODEL_NORMAL_MATRIX*NORMAL;
}

void fragment() {
	float edge = pow(1.0-abs(dot(NORMAL,VIEW)),2.42);
	vec3 sky = reflect(-VIEW,NORMAL);
	float glint = pow(max(0.0,dot(normalize(vec3(-0.349,0.694,0.785)),sky)),91.0);
	float streak = smoothstep(0.73,0.945,sin(sky.y*7.645+sin(sky.x*3.923+moment*0.169)));
	vec3 base = mix(vec3(0.026,0.199,0.864),vec3(0.412,0.687,1.365),clamp(normal_world.y,0.0,1.0));
	ALBEDO = mix(base,vec3(0.614,1.472,1.795),edge) + vec3(streak*0.173+glint*2.93);
	ALPHA = clamp((globe ? 0.133 : 0.416) + 0.633*edge + 0.118*streak + 0.747*glint,0.0,1.0);
}
