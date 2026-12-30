shader_type fog;
uniform vec3 sun_vector = vec3(-.69,.79,-.6);
uniform vec3 halo : source_color = vec3(1.,.83,.53);
uniform float density = .018;
uniform float moment = 0.;
uniform float offset = 0.;
uniform bool underwater = false;
void fog(){
	vec3 v=WORLD_POSITION;
	vec2 xz=v.xz-v.y*sun_vector.xz/max(.08,abs(sun_vector.y));
	float t=.16*moment;
	float q=xz.x+.33*xz.y+offset+.57*sin(t);
	float a=1.-smoothstep(.05,1.12,abs(q+7.85));
	float b=1.-smoothstep(.14,2.54,abs(q+12.6));
	float c=1.-smoothstep(.03,.49,abs(q+10.28));
	float d=1.-smoothstep(.12,2.3,abs(q-9.9));
	float air=a*.6+b+c*.64+d*.64;
	float cover=clamp(.6+.22*sin(xz.y*3.+.5*t)+.16*cos(xz.y*6.-t)+.13*sin(xz.x*4.6),.1,1.);
	float top=(1.-smoothstep(6.,14.,v.y))*smoothstep(-1.1,1.6,v.y);
	float edge=1.-smoothstep(-3.,.0,SDF);
	float intensity=air*top*cover*edge;
	if(underwater){
		// Long narrow bands parallel to the actual light direction.
		float layer=sin(xz.x*1.7+.54*sin(xz.y*2.146+t)+t*.61);
		float filaments=.342+.274*layer+.23*cos(xz.x*3.01-xz.y*.31-t)+.147*cos(xz.x*5.163+xz.y*1.844+t);
		float plume=1.-smoothstep(.6,7.81,abs(q+9.6));
		float depth=(1.-smoothstep(8.,14.,v.y))*smoothstep(-2.5,1.13,v.y);
		intensity+=(.31+.691*plume)*max(.0,filaments)*depth*edge;
	}
	DENSITY=density*intensity;
	ALBEDO=halo;
	EMISSION=halo*.54*intensity*density;
}
