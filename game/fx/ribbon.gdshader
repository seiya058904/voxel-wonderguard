shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, skip_vertex_transform, shadows_disabled, depth_draw_never, fog_disabled;
uniform float moment;
uniform float flash_gain=1.0;
varying float phase;
varying float kind;
varying float seed;
varying vec3 tint;
varying float force;
varying float meters;

// A narrow ribbon is perpendicular to the projected chord. World-space
// endpoints keep the glow attached while orbiting and crossing over bridges.
void vertex(){
	phase=(moment-MODEL_MATRIX[2].z)*INSTANCE_CUSTOM.y;
	kind=INSTANCE_CUSTOM.z;
	force=INSTANCE_CUSTOM.w;
	tint=vec3(MODEL_MATRIX[2].xy,INSTANCE_CUSTOM.x);
	seed=mod(float(INSTANCE_ID),73.)*2.399963+mod(MODEL_MATRIX[2].z,16.)*7.31;
	vec3 span=MODEL_MATRIX[0].xyz;
	meters=length(span);
	if(phase<0. || phase>=1. || INSTANCE_CUSTOM.y<=0. || meters<.015){
		VERTEX=vec3(0.,0.,8.);
	}else{
		vec3 a=(VIEW_MATRIX*vec4(MODEL_MATRIX[3].xyz,1.)).xyz;
		vec3 chord=(VIEW_MATRIX*vec4(span,0.)).xyz;
		vec2 side=normalize(vec2(-chord.y,chord.x)+vec2(.00001));
		float width=MODEL_MATRIX[1].x;
		vec3 quad=VERTEX;
		float u=.5+quad.x;
		VERTEX=a+chord*u;
		if(kind>9.5){
			float open=sin(PI*u)*(.17+.28*sin(phase*PI));
			VERTEX.xy+=side*(kind<10.5?open:-open);
			VERTEX.y+=.63*open;
			width*=.74+.43*sin(PI*u);
		}else if(kind>8.5){
			// One discharge per real hop. Bind the two leaders to the same
			// moving knots as the backbone, including when viewed end-on.
			float lateral=MODEL_MATRIX[1].y;
			float style=MODEL_MATRIX[1].z;
			float knot=round(u*12.);
			vec2 wobble=fract(vec2(.1031,.1241)*(seed+knot*2.33));
			wobble=fract(wobble*(wobble.yx+21.51))*2.-1.;
			wobble*=1.+.15*sin(phase*13.7+seed+knot);
			float envelope=4.*u*(1.-u);
			float swing=style<.5?0.:sin(u*(style<1.5?PI:2.*PI)+phase*2.2);
			float bend=mix(wobble.x,swing,style<.5?0.:.59);
			VERTEX.xy+=side*bend*lateral*envelope;
			VERTEX.z+=wobble.y*lateral*envelope*.56;
			float fork=abs(quad.z);
			float tip=fork*sign(quad.z);
			float reach=lateral*.94*tip;
			VERTEX.xy+=side*reach*(1.5+.27*sin(18.*fork+seed));
			VERTEX+=chord*fork*(.13+.03*sin(25.*fork+seed));
			width*=(1.-.22*u)*(1.-.98*fork)*(1.-.37*phase);
		}
		VERTEX.xy+=side*width*quad.y;
		VERTEX.z+=.014+width*.232;
	}
}

void fragment(){
	float t=clamp(phase,0.,1.);
	float x=UV.x;
	float y=2.*UV.y-1.;
	float fade=1.-smoothstep(.15,.99,t);
	float w=abs(y);
	float hot;
	float soft;
	float gain=1.;
	vec3 out_rgb=tint;
	if(kind>8.5){
		// A pressure wave races from junction to junction. The core stays
		// legible between the first strike and its secondary discharge.
		float aa=min(.22,fwidth(y)*.39);
		float packet=1.-smoothstep(.01,.21,abs(x-(t-.31)*3.8));
		hot=1.-smoothstep(.043,.174+aa,w);
		soft=pow(max(0.,1.-w),2.5);
		gain=.88+.19*cos(t*17.+seed)+.46*packet;
		out_rgb=mix(tint,vec3(.87,.98,1.),.58*hot);
		out_rgb*=1.24+packet*.68;
	}else if(kind<.5){
		// Electrical corona. Flicker the hairline, leave the branch points fixed.
		float oscillate=sin(x*PI)*.08*sin(9.4*x-39.*t+seed);
		w=abs(y+oscillate);
		hot=1.-smoothstep(.016,.143,w);
		soft=pow(max(0.,1.-w),2.7);
		gain=.8+.2*cos(t*18.+seed);
		out_rgb=mix(tint,vec3(.73,.94,1.),hot*.77);
	}else if(kind<1.5){
		// Two filaments travel along the focused beam at different speeds.
		float envelope=sin(PI*x);
		float u=x*meters;
		float coil=.41*envelope*sin(u*5.91-t*9.7+seed);
		float band=(1.-smoothstep(0.,.088,abs(y-coil)))*.47;
		float band_b=(1.-smoothstep(0.,.051,abs(y+.68*coil)))*.42;
		float packet=pow(.5+.5*cos(u*3.8-t*17.+seed),6.);
		hot=1.-smoothstep(.016,.093+.06*packet,w);
		soft=pow(1.-w,3.)+band+band_b;
		gain=.74+.26*packet;
		out_rgb=mix(tint,vec3(1.,.89,.64),hot*.86);
	}else if(kind>7.5){
		// A cold breath widens from the throat to two turbulent edges.
		float wave=x*meters*4.7-t*14.+seed;
		float flow=sin(wave)*.093+sin(wave*1.91)*.058;
		float cone=.13+x*(.67+flow);
		float d=abs(y+flow*x)/cone;
		hot=1.-smoothstep(.02,.32,d);
		soft=(1.-smoothstep(.23,1.,d))+.51*(1.-smoothstep(0.,.14,abs(d-.68)));
		gain=(.76+.24*cos(wave))*(1.-smoothstep(.72,1.,x));
		out_rgb=mix(tint,vec3(.89,.99,1.),hot*.87);
	}else if(kind>6.5){
		// Prominences peel off the two lips of the eclipse. Leave the
		// opaque, black centre unobscured as the beam collapses.
		float lip=.24*(.13+.87*pow(1.-t,.68));
		float wave=sin(x*meters*5.31-t*15.+seed);
		float plume=sin(x*PI)*(.17+.13*wave);
		float d=abs(w-lip-plume);
		hot=1.-smoothstep(.0,.081,d);
		soft=(1.-smoothstep(lip,1.,w))*smoothstep(lip*.52,lip+.05,w);
		gain=.56+.32*wave*wave;
		out_rgb=mix(tint,vec3(1.,.78,.16),hot*.42);
	}else if(kind>5.5){
		// Standing wave down the rail. White tips and the energized ring
		// propagate at the same rate as the projectile.
		float head=min(1.,t*1.21);
		float spiral=sin(PI*x)*.511*sin(x*meters*8.62+seed-t*17.2);
		float core=1.-smoothstep(.011,.122,w);
		float braid=1.-smoothstep(.019,.114,abs(y-spiral));
		hot=core*.74+braid*.5;
		soft=pow(max(.0,1.-w),3.6);
		gain=(1.-smoothstep(head-.04,head+.04,x))*(.57+.52*smoothstep(head-.52,head,x));
		out_rgb=mix(tint,vec3(.82,.98,1.),.76*core);
	}else if(kind>4.5){
		// An audio waveform breaks into two partials after the downbeat.
		float beat=x*meters*7.26-t*13.1+seed;
		float wave=sin(PI*x)*(.572*sin(beat)+.152*sin(2.43*beat));
		float d=abs(y-wave);
		hot=1.-smoothstep(.022,.161,d);
		soft=pow(max(0.,1.-d),3.3)+.37*pow(max(0.,1.-w),2.);
		out_rgb=mix(tint,vec3(1.,.84,.21),hot*.64);
	}else if(kind>3.5){
		// At full heat the beam separates into three moving spectral planes.
		float split=.51*sin(PI*x)*(.85+.14*sin(4.*x-11.*t));
		vec3 wings=abs(vec3(y-split,y,y+split));
		vec3 bands=1.-smoothstep(vec3(.014),vec3(.134),wings);
		hot=max(max(bands.r,bands.g),bands.b);
		soft=pow(max(.0,1.-w),2.)*.924+hot*.31;
		out_rgb=mix(tint,bands.r*vec3(1.,.083,.14)+bands.g*vec3(.53,1.,.71)+bands.b*vec3(.04,.47,1.),.83);
	}else{
		// Blade after-image, bright towards the traveling tip.
		float head=kind>2.5?min(1.,1.21*t):smoothstep(0.,.71,t);
		float front=1.-smoothstep(.0,.075,abs(head-x));
		float in_trail=1.-smoothstep(head-.04,head+.04,x);
		float cutoff=smoothstep(head-.78,head-.085,x);
		float arch=kind>2.5?0.:sin(x*PI)*.33*sign(cos(seed));
		w=abs(y-arch);
		hot=1.-smoothstep(0.,.084,w);
		soft=pow(max(0.,1.-w),3.);
		gain=in_trail*cutoff+.59*front;
		out_rgb=mix(tint,vec3(1.,.99,.82),front*.85);
	}
	ALBEDO=out_rgb*(1.13+.73*hot)*flash_gain;
	ALPHA=clamp((hot+.56*soft)*fade*force*gain,.0,1.);
}
