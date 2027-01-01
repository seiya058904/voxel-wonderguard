shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
uniform float moment;
varying float fade;
varying vec3 ink;
varying float heat;
void vertex(){
	float t = (moment-MODEL_MATRIX[2].z)*INSTANCE_CUSTOM.y;
	fade=0.;heat=0.;ink=vec3(0.);
	if(t<0. || t>=1. || INSTANCE_CUSTOM.y<=0.) {
		VERTEX=vec3(0.,0.,7.);
	} else {
		vec3 p=MODEL_MATRIX[3].xyz;
		p.xz+=VERTEX.xy*MODEL_MATRIX[1].x*2.*(.48+.52*smoothstep(0.,.18,t));
		heat=(1.-smoothstep(.03,.24,t))*INSTANCE_CUSTOM.z;
		fade=INSTANCE_CUSTOM.w*(1.-smoothstep(.18,1.,t));
		ink=vec3(MODEL_MATRIX[2].xy,INSTANCE_CUSTOM.x);
		VERTEX=(VIEW_MATRIX*vec4(p,1.)).xyz;
	}
}
void fragment(){
	vec2 centered=floor((UV*2.-1.)*21.+.5)/21.;
	float r=length(centered);
	float a=atan(centered.y+.00002,centered.x);
	float noise=.063*sin(11.*a)+.056*sin(21.*a)+.022*sin(40.*a);
	float mask=1.-smoothstep(.34,.94,r+noise);
	float streak=.32*pow(abs(sin(11.*a)),14.)*(1.-smoothstep(.5,.97,r));
	ALBEDO=ink+vec3(.41,.056,.001)*heat*(1.-r);
	ALPHA=clamp((mask+streak)*fade,0.,.8);
}
