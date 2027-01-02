shader_type spatial;
render_mode unshaded;
uniform float moment = 0.;
void fragment(){
	vec2 q=floor(UV*vec2(55.,61.))/vec2(55.,61.);
	float v=1.-q.y, t=moment*2.38;
	float u=(q.x-.5)*2.;
	float swell=.093*sin(11.*u+t)+.082*sin(18.*u-v*6.+t*1.257)+.066*sin(24.*u+12.*v-t*1.341);
	float energy=1.-smoothstep(.11,.91,v-swell+abs(u)*.249);
	float gold=smoothstep(.319,.743,energy);
	vec2 brick=abs(fract(vec2(q.x*3.6+.5*floor(v*7.),v*7.))-.5);
	float edge=smoothstep(.354,.496,max(brick.x,brick.y));
	vec3 crust=mix(vec3(.32,.023,.006),vec3(.055,.006,.002),edge);
	vec3 fire=mix(vec3(1.677,.118,.007),vec3(4.91,1.846,.087),gold);
	ALBEDO=mix(crust,fire,energy)+vec3(1.,.489,.219)*smoothstep(.801,1.,energy);
}
