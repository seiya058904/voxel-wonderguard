shader_type spatial;
render_mode world_vertex_coords, cull_disabled;
varying vec3 pos;
varying vec3 tint;
varying float horizontal;

void vertex() {
	pos = VERTEX;
	tint = OUTPUT_IS_SRGB ? COLOR.rgb : pow((COLOR.rgb+vec3(0.055))/1.055,vec3(2.4));
	horizontal = abs(NORMAL.y);
}

float dither(vec2 v) {
	vec3 p = fract(vec3(v.xyx)*vec3(0.1031,0.1030,0.0973));
	p += dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}

void fragment() {
	vec2 uv = vec2(pos.x+pos.y*0.76,pos.z-pos.y*0.83);
	float fibre = dither(floor(uv*vec2(21.37,44.53)));
	float weave = dither(floor(uv*vec2(7.9,13.82)));
	float seam = max(smoothstep(14.1,14.8,abs(pos.x)),smoothstep(7.54,8.51,abs(pos.z)));
	vec3 ink = tint * (0.901+0.061*fibre+0.054*weave) * (1.0-0.08*seam);
	if (abs(pos.y) < 0.001 && horizontal > 0.99) {
		float field = sin(uv.x*0.862 + sin(uv.y*1.163)) + sin(uv.y*1.217 - 0.73*cos(uv.x*1.187));
		float band = abs(fract(1.91 * field + 0.41*sin(uv.x*3.71+uv.y))-0.5);
		float contour = (1.0-smoothstep(0.021,0.096,band)) * smoothstep(0.42,1.41,abs(field));
		ink *= 1.0 - contour * vec3(0.057,0.093,0.107);
	}
	ALBEDO = ink;
	EMISSION = ink * vec3(0.39,0.248,0.094) * (1.0-0.811*horizontal);
	ROUGHNESS = 0.871;
	SPECULAR = 0.137;
}
