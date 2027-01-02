shader_type spatial;
render_mode world_vertex_coords,unshaded,cull_disabled;

uniform float moment;
varying float along;
varying float seed;
varying float power;
varying vec3 place;

void vertex() {
	along=COLOR.r;
	seed=COLOR.g;
	power=smoothstep(.53,.951,sin(moment*1.16-.931));
	float u=moment*9.219-8.37*along-11.19*seed;
	float stretch=.29+.628*power+.069*sin(u*.641)+.071*cos(21.74*seed+moment*13.);
	vec3 origin=vec3(-14.7,1.317,-5.853);
	vec3 axis=vec3(-.737,0.,.676);
	vec3 delta=VERTEX-origin;
	float d=dot(delta,axis);
	VERTEX=origin+axis*d*stretch+(delta-axis*d)*(.61+.167*cos(u)+.28*power);
	VERTEX+=along*vec3(.13*cos(u),.354*sin(.786*u)+.761*along*COLOR.b,.16*cos(u));
	place=VERTEX;
}

void fragment(){
	float ripple=sin(moment*9.3+place.y*9.+place.x*7.21-place.z*.684)+cos(14.*place.y+place.z*13.184-moment*17.);
	float heat=1.-.63*along+.074*ripple-.186*seed;
	vec3 color=mix(vec3(1.7,.031,.003),vec3(2.6,.423,.013),smoothstep(.136,.453,heat));
	color=mix(color,vec3(4.62,2.181,.36),smoothstep(.421,.841,heat));
	ALBEDO=OUTPUT_IS_SRGB?sqrt(color):color*(.764+.367*power);
}
