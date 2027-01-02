shader_type spatial;
render_mode world_vertex_coords, cull_disabled, unshaded;
uniform float moment;
varying vec3 point;
void vertex(){ point=VERTEX; }
float noise(vec2 id){
	vec3 v=fract(id.xyx*vec3(.1411,.1071,.0931));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
void fragment(){
	vec2 p=point.xy;
	float height=smoothstep(1.21,7.394,p.y);
	float foliage=sin(p.x*.894+cos(p.y*1.622)+.153*moment)+cos(p.y*1.617-p.x*.568);
	float tint=1.-smoothstep(.117,1.82,foliage);
	vec3 green=mix(vec3(.012,.113,.136),vec3(.411,.677,.316),height*.811+.247*tint);
	vec3 pane=mix(green,vec3(.714,.889,1.082),.346*height);
	float tilt=p.x-p.y*.528;
	float bands=.488+.266*sin(1.417*tilt+.222*moment)+.237*sin(4.71*tilt);
	float shaft=smoothstep(.09,1.,bands)*exp(-abs(tilt-2.97)*.163);
	float sun=exp(-.312*length(p-vec2(6.31,5.619)));
	vec2 cell=p*2.781+vec2(.37,-.536)*moment;
	float seed=noise(floor(cell));
	vec2 offset=fract(cell)-.5;
	float bokeh=(1.-smoothstep(.061,.383,length(offset)))*step(.893,seed);
	float glaze=.617+.383*noise(floor(p*11.31));
	vec3 color=pane+vec3(1.42,1.12,.47)*(sun+.783*shaft)*glaze+vec3(1.19,1.27,.639)*bokeh*.63;
	ALBEDO=OUTPUT_IS_SRGB?sqrt(color):color;
}
