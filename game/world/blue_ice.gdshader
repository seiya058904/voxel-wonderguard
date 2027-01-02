shader_type spatial;
render_mode world_vertex_coords,diffuse_burley;
uniform float moment;
varying vec3 p;
varying float up;
varying float crystal;
void vertex(){
	p=VERTEX;
	up=max(.0,NORMAL.y);
	crystal=INSTANCE_CUSTOM.g;
	if(OUTPUT_IS_SRGB)COLOR.rgb=sqrt(max(COLOR.rgb,vec3(.0)));
}
void fragment(){
	vec2 a=vec2(p.x+p.z*.481,p.y);
	float cliff=1.-smoothstep(.37,.771,COLOR.r);
	float rind=1.-smoothstep(.019,.697,abs(sin(a.x*3.883+sin(a.y*2.183)+.313*cos(a.x*13.71))));
	float band=sin(a.x*5.977+.131*a.y+1.197*cos(a.x*1.317));
	float rift=abs(a.y-.879-1.21*cos(a.x*1.33+.13*sin(a.y*8.1))-.411*sin(a.x*4.17));
	float ledge=smoothstep(.61,.976,band+.161*sin(moment-a.y));
	float froth=.74*exp(-1.56*abs(p.y+1.193));
	float glint=pow(max(.0,dot(reflect(-VIEW,NORMAL),normalize(vec3(-.49,.457,.676)))),16.);
	float spec=(1.-smoothstep(.031,.244,rift))*(.83+.19*cos(moment*.76+a.x));
	vec3 tint=vec3(.026,.571,.847);
	ALBEDO=COLOR.rgb*(.737+.234*up+.079*band);
	EMISSION=COLOR.rgb*(.13+.081*up+crystal);
	EMISSION+=cliff*tint*(froth*(.683+.387*band)+.317*ledge+spec*.579+.036*rind+.394*glint);
	float distance_tint=smoothstep(10.73,17.13,-p.z);
	ALBEDO*=mix(vec3(1.),vec3(.137,.21,.379),distance_tint);
	EMISSION*=1.-.854*distance_tint;
	EMISSION+=vec3(.011,.031,.094)*distance_tint;
	ROUGHNESS=.773-.466*cliff;
	SPECULAR=.414;
}
