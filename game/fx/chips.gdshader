shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, shadows_disabled;
// The instance transform is a compact ballistic record. No per-fragment scene
// nodes or CPU integration. One instance is a single cube of the unit BoxMesh.
uniform float moment;
uniform float flash_gain = 1.0;
varying vec3 color;
const float G = 17.0;

mat3 point_along(vec3 v) {
	vec3 f = normalize(v + vec3(.00001,0.,0.));
	vec3 r = normalize(cross(f,abs(f.y)>.98?vec3(0,0,1):vec3(0,1,0)));
	return mat3(r,cross(f,r),f);
}
mat3 rotate_box(float a,float b){
	float s = sin(a), c = cos(a), z = sin(b), w = cos(b);
	return mat3(vec3(c*w,z,-s*w),vec3(-c*z,w,s*z),vec3(s,0,c));
}

void vertex() {
	float age = moment-MODEL_MATRIX[2].z;
	float t = age*INSTANCE_CUSTOM.y;
	float param = INSTANCE_CUSTOM.w;
	int mode = int(INSTANCE_CUSTOM.z+0.5);
	if(t<0. || t>=1. || INSTANCE_CUSTOM.y <= .0) {
		// Collapse expired slots outside of the view.
		VERTEX=vec3(0.,0.,5.);
		color=vec3(0.);
	} else {
		vec3 p = MODEL_MATRIX[3].xyz;
		vec3 v = MODEL_MATRIX[0].xyz;
		vec3 scale = MODEL_MATRIX[1].xyz;
		vec3 rgb = vec3(MODEL_MATRIX[2].xy,INSTANCE_CUSTOM.x);
		float fade = 1.-t;
		float seed = float(INSTANCE_ID % 199)*2.39996;
		float lum = 1.;
		mat3 orient = mat3(1.);
		if(mode==0 || mode==1) {
			// Debris and hot metal. First bounce has exact time of impact.
			float floor_y=.075;
			float fall = (v.y+sqrt(max(0.,v.y*v.y+2.*G*(p.y-floor_y)))) / G;
			p += age*v;
			p.y -= .5*G*age*age;
			if(age>fall && mode==0) {
				float b=age-fall;
				p.xz -= v.xz*b*.60;
				p.y=floor_y+max(0.,(G*fall-v.y)*.32*b-.5*G*b*b);
			}
			if(mode==0) {
				orient=rotate_box(seed + min(age,fall+.12)*10.,seed*.58+age*5.);
				scale *= 1.-smoothstep(.55,1.,t);
				lum=1.06;
			} else {
				orient=point_along(v-vec3(0,G*age,0));
				scale *= sqrt(fade);
				lum=param*(.25+fade)*flash_gain;
			}
		} else if(mode==2) {
			// Smokestack puffs and dust, carried away from the impact.
			p += v*age + vec3(.15*t*t, .28*t*t, .12*t*sin(seed));
			orient=rotate_box(seed*.48+t*.64,.2*sin(seed)+t*.33);
			scale *= (.25+1.3*sqrt(t))*(1.-smoothstep(.50,1.,t));
			rgb=mix(rgb*vec3(1.48,.91,.8),rgb+vec3(.064),t);
			lum=.79+.27*sin(seed)+.57*t;
		} else if(mode==3) {
			// Two-temperature expanding fire. Keep the hot centre short.
			p += v*age*(1.0-.48*t);
			orient=rotate_box(seed+t*2.4,seed*.55-t*.96);
			scale *= (1.-pow(t,1.62)) * (.36+.94*smoothstep(0.,.22,t));
			float edge = clamp(.5+.32*sin(seed)+.19*length(v.xz),.0,1.);
			rgb = mix(rgb,vec3(1.,.052,.002),clamp(edge*.36+t*.79,0.,1.));
			rgb = mix(rgb,vec3(.12,.025,.021),smoothstep(.49,.93,t)*edge);
			lum=(.92+3.72*fade*fade)*(1.-edge*.22)*flash_gain;
		} else if(mode==4) {
			// Pulse, glint, muzzle star.
			p += v*age;
			scale*=1.-smoothstep(.03,1.,t);
			orient=rotate_box(seed+t,seed*1.61);
			lum=param*flash_gain;
		} else if(mode==5) {
			// Parabolic projectile. param is apex height above the chord.
			p+=v*t;
			p.y+=param*4.*t*(1.-t);
			orient=point_along(v+vec3(0.,4.*param*(1.-2.*t),0.));
			lum=2.2*flash_gain;
		} else if(mode==6 || mode==15) {
			// Fading segment between fixed endpoints.
			p+=v*.5;
			orient=point_along(v);
			scale.xy*=.13+.87*pow(fade,.68);
			if(mode==15){
				// Offset the bright lips to either side of the sun's dark chord.
				vec3 side=cross(v,INV_VIEW_MATRIX[2].xyz);
				p+=side*scale.y*inversesqrt(max(.00001,dot(side,side)));
				scale.y=scale.x;
			}
			scale.z=length(v)+.012;
			lum=param*(.53+.47*fade)*flash_gain;
		} else if(mode==7) {
			// Fast dart with a stretched tail.
			float pos=min(1.,t*1.67);
			p+=v*pos;
			orient=point_along(v);
			scale*=1.-smoothstep(.63,1.,t);
			lum=param*flash_gain;
		} else if(mode==8) {
			// Lances sprout from the ground, fracture, then dissolve.
			float grow=smoothstep(0.,.22,t)*(1.-smoothstep(.55,1.,t));
			p+=v*.5*grow;
			orient=point_along(v);
			scale.z=length(v)*grow;
			scale.xy*=sqrt(grow);
			lum=param*(1.0-.27*t)*flash_gain;
		} else if(mode==10 || mode==11) {
			// Curling wakes spin outwards. Inward fragments collapse on a star.
			float f=mode==10?t:1.-t;
			float theta=f*2.7*sign(param);
			float s=sin(theta),c=cos(theta);
			vec2 dir=mat2(vec2(c,s),vec2(-s,c))*v.xz;
			p.xz+=dir*(.12+.88*(1.-pow(1.-f,1.95)));
			p.y+=v.y*sin(f*PI*.77);
			orient=point_along(vec3(-dir.y,cos(f*PI)*v.y*.49,dir.x));
			scale*=sqrt(max(0.,sin(PI*t)));
			lum=abs(param)*flash_gain;
		} else if(mode==13) {
			// Roots form from overlapping segments, then retract along the same axis.
			float grow=smoothstep(.0,.24,t)*(1.-smoothstep(.57,1.,t));
			float spring=1.+.12*sin((t-.24)*21.)*(1.-smoothstep(.24,.55,t));
			p+=v*.5*grow;
			orient=point_along(v);
			scale.z=length(v)*grow*1.08;
			scale.xy*=sqrt(grow)*spring;
			lum=mix(1.,param,flash_gain);
		} else if(mode==14) {
			// Mist jets bend and fan out after leaving a broken pressure valve.
			float k=1.-pow(1.-t,2.43);
			p+=v*k;
			p.y+=.47*t*t;
			orient=point_along(v+vec3(0.,t*t,0.));
			scale*=vec3(.38+.66*k,.38+.66*k,1.-k*.51)*sin(PI*t);
			lum=param*flash_gain;
		} else if(mode==12) {
			// Paper slips and petals oscillate on descent.
			p+=v*age;
			p.xz+=vec2(cos(seed+t*8.),sin(seed+t*9.))*.13*t;
			p.y-=2.75*age*age;
			orient=rotate_box(seed+t*4.23,seed*.69+3.1*sin(t*3.5));
			scale*=min(1.,t*8.)*(1.-smoothstep(.52,1.,t));
			lum=param*flash_gain;
		} else {
			p+=v*age;
			orient=rotate_box(seed+age*.92, seed*1.72);
			scale*=sin(PI*t);
			lum=param*flash_gain;
		}
		vec3 wn=orient*NORMAL;
		float shade=.66+.36*max(0.,dot(wn,vec3(-.45,.78,.43)))+.12*wn.y;
		color=rgb*lum*mix(shade,1.0,clamp((lum-1.)*.45,0.,mode==3?.27:1.));
		VERTEX=(VIEW_MATRIX*vec4(p+orient*(VERTEX*scale),1.)).xyz;
	}
}

void fragment() { ALBEDO=color; }
