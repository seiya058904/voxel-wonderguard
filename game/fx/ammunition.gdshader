shader_type spatial;
render_mode unshaded, skip_vertex_transform, shadows_disabled, cull_back;
uniform float moment;
uniform float flash_gain=1.;
varying vec3 pigment;

void vertex(){
	float dt=moment-MODEL_MATRIX[2].z;
	float t=dt*INSTANCE_CUSTOM.y;
	if(t<0. || t>=1. || INSTANCE_CUSTOM.y<=0.) {
		VERTEX=vec3(0.,0.,8.);
		pigment=vec3(0.);
	}else{
		int id=int(INSTANCE_CUSTOM.z+.5);
		float rise=INSTANCE_CUSTOM.w;
		float age=t;
		bool tracer=id<9 || id==11 || id==13 || id==15 || id==16 || (id>=18 && id<24)
			|| (id>=30 && id<=40) || id==43 || id==44 || id>=46;
		if(tracer) age=min(1.,t*1.21);
		vec3 delta=MODEL_MATRIX[0].xyz;
		// An upright launch, a guided turn, then a vertical dive. The same
		// smoothstep derivative is sampled by GDScript for the exhaust trail.
		float along=id==14 ? smoothstep(0.,1.,age) : age;
		if(id==40 || id==45)along=0.; // Anchored to the socket.
		float speed=id==14 ? 6.*age*(1.-age) : 1.;
		vec3 p=MODEL_MATRIX[3].xyz+delta*along;
		p.y+=rise*4.*age*(1.-age);
		vec3 dir=normalize(delta*speed+vec3(.00001,4.*rise*(1.-2.*age),0.));
		if(id==40){
			// Keep the mouth visible even along the camera's horizon.
			vec3 eye=INV_VIEW_MATRIX[2].xyz;
			float view_dot=dot(eye,dir);
			dir=normalize(dir+eye*max(.58-abs(view_dot),0.)*(view_dot<0.?-1.:1.));
		}
		vec3 x=normalize(cross(abs(dir.y)>.97?vec3(0.,0.,1.):vec3(0.,1.,0.),dir));
		vec3 y=cross(dir,x);
		mat3 basis=mat3(x,y,dir);
		float a=age*(id==1?1.94:4.45)+.31;
		if(id==19)a=age*16.45;
		if(id==30 || id==32)a=.24*sin(PI*age)-.45;
		if(id==51)a=age*9.7;
		if(id==22 || id==23 || id==27)a=.22*sin(age*PI*2.);
		if(id==20 || id==39)a=(id==20?1.:-1.)*(age*3.14-2.49);
		if(id==40)a=-t*1.72;
		if(id==44)a=.37*sin(age*PI*2.)-.21;
		if(id==45)a=.46*sin(t*PI*2.+MODEL_MATRIX[2].z);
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
		}else if(id==8 || id==12 || id==24 || id==26 || id==29){
			basis=basis*mat3(vec3(1.,0.,0.),vec3(0.,c,s),vec3(0.,-s,c));
		}else{
			basis=basis*mat3(vec3(c,s,0.),vec3(-s,c,0.),vec3(0.,0.,1.));
		}
		vec3 normal=basis*NORMAL;
		float light=clamp(.58+.53*dot(normal,normalize(vec3(-.43,.83,.31))),.33,1.2);
		vec3 tint=COLOR.rgb;
		if((id==20 || id==39 || id==40) && tint.b>tint.r+.1)
			tint=vec3(MODEL_MATRIX[2].xy,INSTANCE_CUSTOM.x)*tint.b;
		if(!OUTPUT_IS_SRGB)tint=pow(tint,vec3(2.2));
		pigment=tint*(light+COLOR.a*2.18*flash_gain);
		vec3 scale=MODEL_MATRIX[1].xyz;
		if(tracer)scale*=1.-smoothstep(.78,1.,t);
		if(id==17)scale*=(1.+.218*sin(age*PI))*(1.-smoothstep(.87,1.,age));
		if(id==40)scale.xy*=.37+.63*smoothstep(0.,.22,t);
		if(id==45){
			// The three strands extend and retract along the same chord.
			// Pin the knot and the tip and carry a travelling bend in between.
			float lane=round(VERTEX.x*2.);
			float reach=smoothstep(.0,.34,t)*(1.-smoothstep(.58,1.,t));
			float u=VERTEX.z*reach;
			float mid=sin(u*PI);
			float theta=u*8.14+lane*1.81-t*9.71;
			vec2 wave=vec2(cos(theta),sin(theta))*.113+vec2(.151,.128)*lane;
			vec2 edge=vec2(VERTEX.x-.5*lane,VERTEX.y);
			vec2 xy=mid*wave+edge*(1.-.82*VERTEX.z)*reach;
			vec3 at=p+delta*u+basis*vec3(xy*scale.x,0.);
			VERTEX=(VIEW_MATRIX*vec4(at,1.)).xyz;
			vec3 rim=OUTPUT_IS_SRGB ? vec3(.79,.17,1.) : vec3(.59,.024,1.);
			pigment=mix(pigment,rim*(.66+flash_gain),.87*abs(NORMAL.y));
		}else if(id>=36 && id<=38){
			// Orient the emblem in the projected flight direction, including
			// on the far side of a full camera orbit.
			vec2 v=(VIEW_MATRIX*vec4(delta,0.)).xy;
			float turn=id==38?atan(v.y,v.x+.0001):id==36?age*.64:sin(age*PI*2.)*.27;
			vec2 axis=vec2(cos(turn),sin(turn));
			vec2 q=VERTEX.xy*scale.xy*(.72+.36*sin(age*PI));
			vec2 face=axis*q.x+vec2(-axis.y,axis.x)*q.y;
			VERTEX=(VIEW_MATRIX*vec4(p,1.)).xyz+vec3(face,VERTEX.z*scale.z);
			pigment=tint*(.88+COLOR.a*1.31*flash_gain);
		}else{
			VERTEX=(VIEW_MATRIX*vec4(p+basis*(scale*VERTEX),1.)).xyz;
		}
	}
}
void fragment(){ALBEDO=pigment;}
