shader_type spatial;
render_mode world_vertex_coords, unshaded, blend_mix, depth_draw_never;
uniform float moment = 0.;
varying float fade;
void vertex(){
	vec3 anchor=MODEL_MATRIX[3].xyz;
	float phase=INSTANCE_CUSTOM.r,seed=INSTANCE_CUSTOM.b;
	if(INSTANCE_CUSTOM.g>.5){
		float life=fract(phase+moment*(.494+.109*seed));
		float radius=.791+life*(.581+.427*seed);
		VERTEX=anchor+(VERTEX-anchor)*radius;
		VERTEX+=vec3(life*life*(.442+seed)+sin(phase*88.+moment)*life*.419,life*1.983,.124*sin(life*9.+phase*5.));
		fade=.739*(1.-smoothstep(.37,1.,life));
	} else {
		float t=moment*.529+phase*14.31;
		VERTEX+=vec3(.67*sin(t*1.147),.396*sin(t*1.327+seed*17.77),.364*cos(t));
		fade=.382+.337*cos(t*2.917);
	}
}
void fragment(){
	ALBEDO=vec3(2.38,1.67,1.07)*(.837+.163*NORMAL.y);
	ALPHA=fade;
}
