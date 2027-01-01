shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled;

uniform float moment;
uniform float flash_gain=1.;
varying flat vec3 shade;

// A multi-lobed plume rolls outward with the shock front. Each voxel is
// coloured from its own centre, so the gradient reads as lit blocks.
void vertex() {
	float age=moment-MODEL_MATRIX[2].z;
	float t=age*INSTANCE_CUSTOM.y;
	if (t<0. || t>=1. || INSTANCE_CUSTOM.y<=0.) {
		VERTEX=vec3(0.,0.,8.);
		shade=vec3(0.);
	} else {
		float seed=float(INSTANCE_ID%223)*2.39996;
		int mode=int(INSTANCE_CUSTOM.z+.5);
		vec3 p=MODEL_MATRIX[3].xyz;
		vec3 v=MODEL_MATRIX[0].xyz;
		vec3 size=MODEL_MATRIX[1].xyz;
		vec3 pigment=vec3(MODEL_MATRIX[2].xy,INSTANCE_CUSTOM.x);
		float core=INSTANCE_CUSTOM.w;
		vec3 axis=vec3(cos(seed),0.,sin(seed));
		float az=(floor(seed*.6366)+.32*t)*1.5708;
		float turn=.14*sin(seed)+t*1.08;
		float a=cos(az), b=sin(az), x=cos(turn), y=sin(turn);
		mat3 pose=mat3(vec3(a,0.,-b),vec3(b*y,x,a*y),vec3(b*x,-y,a*x));
		vec3 local=pose*CUSTOM0.xyz;
		vec3 face=pose*NORMAL;
		vec3 light=vec3(-.49,.81,.32);
		float sun=dot(face,light);
		float scatter=dot(normalize(local+.001),light);
		float ground=clamp(.46-local.y,0.,1.);
		float noise=CUSTOM0.w-.5;
		vec2 radial=normalize(v.xz+vec2(.0001));
		float side=dot(radial,local.xz);
		if(mode==7){
			// A plume expanding from a fixed breach. It shares the voxel shell
			// with smoke but flares at the base and shears toward its trajectory.
			vec3 path=normalize(v+vec3(.0001,.0001,.0));
			vec3 right=normalize(cross(vec3(.0,.0,1.),path));
			vec3 tangent=cross(right,path);
			pose=mat3(right,path,tangent);
			float open=1.-pow(1.-t,3.81);
			float decay=1.-smoothstep(.34,1.,t);
			float length_scale=.23+.77*open;
			float height=clamp(VERTEX.y+.51,.0,1.);
			float stretch=1.18-height*.781;
			float curl=.081*sin(seed+t*6.+VERTEX.y*5.83);
			VERTEX.xz*=stretch;
			VERTEX.x+=curl*height;
			size.xz*=(.51+.62*sin(PI*t))*decay;
			size.y*=length_scale*(.59+.41*decay);
			p+=path*size.y*(.371+.144*t)+v*t*t*.436;
			float hot=clamp(.94+.236*noise-.35*CUSTOM0.y-.41*length(CUSTOM0.xz)-.525*t-.038*scatter,.0,1.);
			vec3 ember=mix(vec3(.23,.026,.021),vec3(.961,.044,.003),smoothstep(.0,.31,hot));
			ember=mix(ember,vec3(1.48,.331,.003),smoothstep(.285,.52,hot));
			ember=mix(ember,vec3(1.73,.95,.081),smoothstep(.496,.731,hot));
			ember=mix(ember,vec3(2.25,1.791,.879),smoothstep(.683,.89,hot));
			shade=ember*pigment*flash_gain*(.88+.12*sun)*mix(.63,1.14,core);
		} else if(mode==6) {
			// The black seed of a collapsing gravity well. A luminous
			// irregular boundary keeps its edge readable on night maps.
			size*=(.16+.84*smoothstep(.0,.27,t))*(1.-smoothstep(.31,.92,t));
			vec3 side=(VIEW_MATRIX*vec4(local,0.)).xyz;
			float edge=smoothstep(.32,.58,length(side.xy)+noise*.085);
			shade=vec3(.008,.003,.024)+pigment*edge*edge*1.21*flash_gain;
		} else if(mode>=3) {
			// Rolling basalt and polished starlight follow the same ballistic
			// chord as the simulation. Veins are in object space.
			p+=v*t;
			p.y+=core*4.*t*(1.-t);
			float u=seed+t*6.7;
			float c=cos(u), s=sin(u);
			pose=mat3(vec3(c,s,0.),vec3(-s,c,0.),vec3(0.,0.,1.))*pose;
			float facing=clamp(.4+.46*dot(pose*NORMAL,light)+noise*.18,0.,1.);
			vec3 q=CUSTOM0.xyz;
			float band=abs(sin(q.y*7.+q.z*5.+2.1*sin(q.x*6.2)+noise*.88));
			float seam=1.-smoothstep(.25,.39,band);
			float back=dot(pose*q,normalize(v+vec3(.0001,4.*core*(1.-2.*t),0.)));
			float edge=smoothstep(.19,.46,back);
			vec3 basalt=vec3(.042,.024,.028)+vec3(.144,.092,.051)*facing;
			if(mode==4)basalt=vec3(.026,.022,.069)+vec3(.132,.062,.196)*facing;
			if(mode==5)basalt=vec3(.51,.024,.042)+vec3(.35,.07,.025)*facing;
			shade=basalt+pigment*(seam*2.1+edge*.72+.07)*flash_gain;
			shade+=vec3(.57,.51,.45)*edge*seam;
		} else if(mode==0) {
			p+=v*(1.-pow(1.-t,3.));
			p.y+=t*t*size.y*.45;
			float open=smoothstep(0.,.21,t);
			size*=(.21+.83*open)*(1.-smoothstep(.41,1.,t));
			float life=core+.19*ground-.47*side-.14*local.y+.18*noise-.1*sun;
			float fire=clamp(life+.11-.68*t-.48*t*t,0.,1.);
			vec3 dull=mix(vec3(.036,.013,.016),vec3(.19,.043,.009),ground);
			vec3 c=mix(dull,vec3(.84,.037,.003),smoothstep(.03,.33,fire));
			c=mix(c,vec3(1.47,.285,.009),smoothstep(.23,.58,fire));
			c=mix(c,vec3(1.88,.88,.063),smoothstep(.46,.82,fire));
			c=mix(c,vec3(2.8,1.92,.61),smoothstep(.78,1.,fire));
			shade=c*pigment*mix(.84,1.04,.5+.5*sun)*flash_gain;
		} else if(mode==2) {
			// Luminous vapour around a crystal or a summoned flame.
			p+=v*age*(.75+.25*t);
			p+=axis*size*.27*sin(t*4.);
			size*=(.25+smoothstep(0.,.25,t))*(1.-smoothstep(.25,1.,t));
			float hot=clamp(.99-.48*side-.74*t-.55*local.y+.28*noise,.0,1.);
			shade=mix(pigment*.42,pigment*1.55+vec3(.11),hot);
			shade+=vec3(.39,.57,.76)*smoothstep(.85,1.,hot);
			shade*=core*flash_gain*(.86+.24*sun);
		} else {
			p+=v*age*(1.-.37*t);
			p+=axis*size*.14*sin(t*3.1);
			p.y+=size.y*t*t*.45;
			size*=(.13+.95*smoothstep(0.,.43,t))*(1.-smoothstep(.4,1.,t));
			float ambient=clamp(.4+.25*sun+.23*scatter+.31*local.y+.18*noise,0.,1.);
			vec3 dark=vec3(.023,.012,.021);
			vec3 soot=mix(dark,pigment,ambient*.95);
			soot=mix(soot,pigment*1.6,smoothstep(.48,1.,t)*.51);
			float heat=clamp((.28+ground*.63-side*.44+noise*.14)-1.19*t,0.,1.);
			shade=soot+pow(heat,2.)*vec3(1.76,.207,.019)*core*flash_gain;
		}
		VERTEX=(VIEW_MATRIX*vec4(p+pose*(VERTEX*size),1.)).xyz;
	}
}

void fragment(){
	ALBEDO=shade;
}
