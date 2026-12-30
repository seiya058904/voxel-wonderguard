shader_type spatial;
render_mode unshaded, depth_draw_never, fog_disabled;

uniform float moment = 0.0;
uniform sampler3D billow : filter_linear, repeat_enable;
uniform sampler2D opaque_depth : hint_depth_texture, repeat_disable, filter_nearest;
varying vec2 point;
varying float away;

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	point = p.xz;
	away = -dot(point,normalize(INV_VIEW_MATRIX[2].xz));
}

float density(vec3 p) {
	float low = textureLod(billow,p,0.0).r;
	float mid = textureLod(billow,p*2.31 + vec3(0.24,0.41,0.0),0.0).r;
	float high = textureLod(billow,p*5.76 + vec3(0.14,0.07,0.61),0.0).r;
	return 0.64 * low + 0.248 * mid + 0.112 * high;
}

void fragment() {
	float depth = textureLod(opaque_depth, SCREEN_UV, 0.0).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	depth = depth * 2.0 - 1.0;
#endif
	vec4 clip = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0,depth,1.0);
	float column = max(0.0,VERTEX.z - clip.z / clip.w);
	vec3 uv = vec3(point * vec2(0.031,0.049),0.3) + moment * vec3(-0.0064,0.0011,0.0018);
	float fog = density(uv);
	float light = density(uv + vec3(-0.024,0.053,0.068));
	float rim = smoothstep(0.043,0.263,fog - light);
	vec3 tint = mix(vec3(0.328,0.214,0.397),vec3(1.16,0.892,0.867),smoothstep(0.19,0.755,fog));
	float far_fade = smoothstep(8.5,26.5,away);
	vec3 col = mix(tint + vec3(0.661,0.352,0.201) * rim,vec3(1.189,0.799,0.654),far_fade * 0.58);
	ALBEDO = col;
	ALPHA = smoothstep(0.0,3.61,column + (fog-0.5)*0.84) * (1.0 - smoothstep(18.4,31.3,away));
}
