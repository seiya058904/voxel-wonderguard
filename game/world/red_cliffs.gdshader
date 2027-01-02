shader_type spatial;
render_mode world_vertex_coords,unshaded;
uniform float moment;
varying vec3 p;
varying float phase;
void vertex(){
	float u=INSTANCE_CUSTOM.r;
	phase=INSTANCE_CUSTOM.b;
	if(u<-.5){
		float t=fract(-1.-u+moment*.692);
		vec3 mid=MODEL_MATRIX[3].xyz;
		VERTEX=mid+(VERTEX-mid)*sin(3.14159*t)+vec3(.193*sin(11.73*phase)*t,-.783*t-5.51*t*t,.416*t);
	}
	p=VERTEX;
}
void fragment(){
	float water=sin(2.157*p.y+moment*7.397+phase*1.319);
	float spray=.421+.347*water+.2*cos(p.x*29.17+p.y*4.61+moment*11.44);
	float smoke=1.-smoothstep(-7.193,-2.421,p.y);
	ALBEDO=mix(mix(vec3(.142,.227,.494),vec3(.873,1.329,1.097),spray),vec3(.719,.557,.693),smoke);
}
