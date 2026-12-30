shader_type spatial;
render_mode world_vertex_coords, unshaded, cull_back, depth_draw_never;

uniform float moment;
varying float fade;

void vertex() {
	float rise = INSTANCE_CUSTOM.r;
	float phase = INSTANCE_CUSTOM.g;
	float speed = INSTANCE_CUSTOM.b;
	float t = fract(moment*speed+phase);
	float p = phase*31.41;
	vec3 drift = vec3(.177*sin(p+6.74*t),rise*t,.173*sin(t*8.412+p*.693));
	vec3 anchor = MODEL_MATRIX[3].xyz;
	float stretch = .973+.133*sin(7.37*moment+p);
	vec3 size = vec3(stretch,1.0/stretch,1.0);
	fade = smoothstep(.0,.127,t)*(1.0-smoothstep(.751,.997,t));
	VERTEX = anchor+(VERTEX-anchor)*size*(.599+.674*t)+drift;
}

void fragment() {
	float rim = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),1.33);
	float highlight = pow(max(0.0,dot(NORMAL,normalize(vec3(-.501,.513,.628)))),29.);
	float reflection = pow(max(0.0,dot(NORMAL,normalize(vec3(.362,-.834,.228)))),23.);
	vec3 blue = vec3(.106,.562,1.241);
	vec3 white = vec3(1.23,1.471,1.725);
	ALBEDO = mix(blue,white,clamp(rim+highlight+.53*reflection,0.0,1.0));
	ALPHA = fade*clamp(.067+1.547*rim+1.518*highlight+.781*reflection,.0,.936);
}
