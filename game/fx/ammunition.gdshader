shader_type spatial;
render_mode unshaded, skip_vertex_transform, shadows_disabled, cull_back;
uniform float moment;
uniform float flash_gain=1.;
varying vec3 pigment;

void vertex(){
	float dt=moment-INSTANCE_CUSTOM.x;
	float t=dt*INSTANCE_CUSTOM.y;
	if(t<0. || t>=1. || INSTANCE_CUSTOM.y<=0.) {
		VERTEX=vec3(0.,0.,8.);
		pigment=vec3(0.);
	}else{
		int id=int(INSTANCE_CUSTOM.z+.5);
		float rise=INSTANCE_CUSTOM.w;
		float age=t;
		bool tracer=id<9 || id==11 || id==13 || id==15 || id==16;
		if(tracer) age=min(1.,t*1.21);
		vec3 delta=MODEL_MATRIX[0].xyz;
		// An upright launch, a guided turn, then a vertical dive. The same
		// smoothstep derivative is sampled by GDScript for the exhaust trail.
		float along=id==14 ? smoothstep(0.,1.,age) : age;
		float speed=id==14 ? 6.*age*(1.-age) : 1.;
		vec3 p=MODEL_MATRIX[3].xyz+delta*along;
		p.y+=rise*4.*age*(1.-age);
		vec3 dir=normalize(delta*speed+vec3(.00001,4.*rise*(1.-2.*age),0.));
		vec3 x=normalize(cross(abs(dir.y)>.97?vec3(0.,0.,1.):vec3(0.,1.,0.),dir));
		vec3 y=cross(dir,x);
		mat3 basis=mat3(x,y,dir);
		float a=age*(id==1?1.94:4.45)+.31;
		if(id==12)a=age*8.721+.571;
		if(id==16)a=sin(PI*age)*2.8-.54;
		if(id==17)a=.083*sin(age*11.)-.146*sin(age*PI);
		float c=cos(a),s=sin(a);
		if(id==3 || id==6 || id==7){
			// Keep the toppings uppermost and let the roll spin around its own centre.
			float tilt=sin(age*5.1)*.34;
			float side=sin(tilt),up=cos(tilt);
			basis=mat3(vec3(c,0.,-s),vec3(0.,1.,0.),vec3(s,0.,c))
				*mat3(vec3(1.,0.,0.),vec3(0.,up,side),vec3(0.,-side,up));
		}else if(id==8 || id==12){
			basis=basis*mat3(vec3(1.,0.,0.),vec3(0.,c,s),vec3(0.,-s,c));
		}else{
			basis=basis*mat3(vec3(c,s,0.),vec3(-s,c,0.),vec3(0.,0.,1.));
		}
		vec3 normal=basis*NORMAL;
		float light=clamp(.58+.53*dot(normal,normalize(vec3(-.43,.83,.31))),.33,1.2);
		vec3 tint=pow(COLOR.rgb,vec3(2.2));
		pigment=tint*(light+COLOR.a*2.18*flash_gain);
		vec3 scale=MODEL_MATRIX[1].xyz;
		if(tracer)scale*=1.-smoothstep(.78,1.,t);
		if(id==17)scale*=(1.+.218*sin(age*PI))*(1.-smoothstep(.87,1.,age));
		VERTEX=(VIEW_MATRIX*vec4(p+basis*(scale*VERTEX),1.)).xyz;
	}
}
void fragment(){ALBEDO=pigment;}
