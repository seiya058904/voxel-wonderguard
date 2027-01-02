shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;
varying vec3 pos;
varying vec3 side;

void vertex() {
	pos = VERTEX;
	side = NORMAL;
}

float hash(vec2 v) {
	vec3 p = fract(vec3(v.xyx)*vec3(0.1031,0.1030,0.0973));
	p += dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}

void fragment(){
	vec2 uv = side.y>0.5 ? pos.xz : vec2(abs(side.z)>0.5 ? pos.x : pos.z, pos.y);
	float tile = hash(floor(uv*2.0));
	float crumb = hash(floor(uv*24.0));
	float sand = hash(floor(uv*61.0));
	vec2 cut = abs(fract(uv*2.0)-0.5);
	float seam = smoothstep(0.463,0.51,max(cut.x,cut.y));
	vec3 butter = vec3(0.816,0.482,0.307);
	vec3 cake = vec3(0.648,0.329,0.126);
	vec3 cream = vec3(0.973,0.775,0.635);
	vec3 jam = vec3(0.691,0.044,0.069);
	vec3 c = mix(butter,cream,0.094+tile*0.247);
	float gloss = 0.0;
	if (side.y>0.5) {
		// Broad spatula strokes in the buttercream, followed by a light
		// dusting of powdered sugar on the raised ridges.
		vec2 p = floor(uv*19.0)/19.0;
		float wave = 0.46*sin(p.x*1.23+p.y*0.72)+0.23*cos(p.y*1.53-p.x*0.77);
		float cutline = p.y*0.48-p.x*0.23+wave*0.24;
		float ridge = smoothstep(0.38,0.516,abs(fract(cutline)-0.5));
		float flakes = smoothstep(0.93,0.99,crumb)*smoothstep(0.039,0.56,wave+ridge*0.46);
		c = mix(c,cream,0.163+0.307*ridge+wave*0.159+0.21*flakes);
		c *= 0.853+wave*0.087+ridge*0.062+flakes*0.114;
		// Flattened sugar wafer lattice, lightly caramelised at the seams.
		vec2 wafer = abs(fract(vec2(uv.x+uv.y,uv.x-uv.y)*.54)-.5);
		float border = smoothstep(.399,.493,max(wafer.x,wafer.y));
		float glaze = smoothstep(.324,.572,wave+.078*tile);
		c = mix(c,c*vec3(.979,.759,.562)*(1.08-.227*border),glaze);
		gloss = ridge*.169+glaze*.143;
	} else {
		float h = floor(pos.y*26.0)/26.0;
		float d = floor(uv.x*13.0)/13.0;
		float wobble = 0.037*sin(d*3.64)+0.029*sin(d*15.01);
		float y = h + wobble;
		c = cake;
		if(y > -1.916) c = butter;
		if(y > -1.657) c = cream;
		if(y > -1.385) {
			c = mix(jam,vec3(0.926,0.061,0.112),tile*0.54+0.15*crumb);
			gloss = 0.354;
		}
		if(y > -0.82) c = cream;
		if(y > -0.524) c = butter;
		if(y > -0.277) c = mix(cream,butter,0.284);
		// A sliced berry cross-section, interrupted by short runs of jelly.
		float span = floor((d+0.431)/1.432);
		float x = abs(fract((d+0.431)/1.432)-0.5)*1.432;
		float seed = hash(vec2(span,0.2));
		float section = length(vec2(x*(1.38+0.872*(h+1.096)),(h+1.131)*0.927));
		if(seed>0.221 && section<0.521 && h>=-1.465) {
			c = mix(vec3(0.961,0.284,0.294),vec3(0.642,0.018,0.029),smoothstep(0.308,0.515,section));
			float ribs = sin(28.0*x - 11.7*h);
			if (section<0.356 && ribs>0.43) c = mix(c,cream,0.21);
			if (section<0.132+0.055*cos(x*16.7)) c = vec3(1.0,0.62,0.428);
			if (section>0.337 && crumb>0.938) c = vec3(1.0,0.692,0.34);
			gloss = 0.288;
		}
		c *= 0.671+smoothstep(-2.61,0.0,h)*0.519;
		EMISSION = c * (0.079+0.16*gloss);
	}
	float grain = 0.937+crumb*0.054+sand*0.046+0.074*(tile-0.46);
	ALBEDO = c*grain * (1.0 - seam*0.082) * (OUTPUT_IS_SRGB ? sqrt(max(COLOR.rgb,vec3(.0))) : COLOR.rgb);
	ROUGHNESS = 0.783-gloss;
	SPECULAR = 0.319 + 0.157*gloss;
}
