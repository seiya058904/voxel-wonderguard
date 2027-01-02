shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, skip_vertex_transform, depth_draw_never;
uniform float moment;
uniform int style=0;

float hash(vec2 p) {
	vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

float noise(vec2 p) {
	vec2 cell=floor(p);
	vec2 k=fract(p);
	k=k*k*(3.-2.*k);
	return mix(mix(hash(cell),hash(cell+vec2(1,0)),k.x),
		mix(hash(cell+vec2(0,1)),hash(cell+vec2(1,1)),k.x),k.y);
}

float surf(vec2 p) {
	mat2 twist=mat2(vec2(1.586,1.389),vec2(-1.389,1.586));
	float n=.546*noise(p);
	p=twist*p;
	n+=.272*noise(p);
	p=twist*p;
	n+=.141*noise(p);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	n+=.074*noise(twist*p);
#endif
	return n;
}

void vertex() {
	// The orthographic sky is otherwise a single colour. Paint behind
	// the last bank of clouds at constant depth, without a screen copy.
	vec4 back=PROJECTION_MATRIX*vec4(0.,0.,-89.,1.);
	POSITION=vec4(VERTEX.xy*2.*back.w,back.z,back.w);
}

void fragment() {
	vec2 uv=vec2(UV.x,1.-UV.y);
	float t=moment*.056;
	vec2 q=uv-vec2(.423,.506);
	float radius=length(q);
	float th=atan(q.y,q.x+.0001);
	vec2 sky=uv*vec2(1.76,1.);
	float cloud=surf(sky*7.2+vec2(t*.21,0.));
	float tendril=surf(sky*21.5+cloud*3.31);
	float hot=smoothstep(.589,1.11,uv.x+.31*cloud-.18*uv.y);
	vec3 mist=mix(vec3(.008,.011,.092),vec3(.261,.081,.439),pow(cloud,2.1));
	mist+=vec3(.061,.189,.381)*tendril*tendril;
	vec3 apricot=mix(vec3(.188,.053,.21),vec3(1.56,.61,.306),smoothstep(.119,.831,cloud));
	apricot+=vec3(.75,.66,.56)*smoothstep(.412,.881,tendril);
	float amber=clamp(hot+.51*smoothstep(.69,.964,uv.x),.0,1.);
	vec3 color=mix(mist,apricot,amber);
	vec2 star_uv=sky*154.;
	float seed=hash(floor(star_uv));
	float point=length(fract(star_uv)-.5);
	float flicker=.7+.3*cos(47.3*seed+moment*1.28);
	color+=(1.-smoothstep(.03,.289,point))*smoothstep(.941,1.,seed)*vec3(1.25,1.48,2.)*flicker;
	if(style==0) {
		// A tilted spiral nebula appears through a break in the crest.
		vec2 star=(uv-vec2(.523,.191))*vec2(1.76,1.);
		star.y+=.246*star.x;
		star.y*=2.71;
		float d=length(star);
		float turn=atan(star.y,star.x+.00001);
		float spoke=pow(.5+.5*sin(turn*2.+d*97.+t*1.5+cloud*1.9),4.);
		float arms=exp(-d*12.)*(.42+spoke*1.61)*tendril;
		vec3 halo=vec3(2.04,.691,1.541)*arms+vec3(3.91,1.86,.946)*exp(-d*61.);
		// Two counter-moving banks of foam roll in angular coordinates.
		// The signed distance is warped before shading, preserving the
		// illuminated lip through the curl and the dark trough beneath it.
		vec2 az=vec2(cos(th),sin(th));
		float phase=th-t*.38;
		float arch=radius+.036*sin(3.*phase+.54)+.021*sin(5.*phase-1.37);
		float seam=.441+.061*cos(2.*th-.281)+.021*sin(10.*th+t);
		float flow=arch+.047*(cloud-.5)+.042*(tendril-.5);
		vec2 p=vec2(az.x*cos(t)+az.y*sin(t),az.y*cos(t)-az.x*sin(t));
		float froth=surf(p*5.13+q*17.6+vec2(37.1*arch,9.*arch));
		float edge=flow-seam+.084*(froth-.5);
		float crest=1.-smoothstep(.0,.033,abs(edge));
		float wash=1.-smoothstep(.0,.147,abs(edge-.08));
		float rib=.5+.5*cos(183.*flow+6.68*froth-t*4.0);
		vec3 wave=mix(vec3(.008,.036,.143),vec3(.011,.191,.391),.21+.69*froth+.23*rib);
		wave+=vec3(.007,.145,.173)*(.44*wash+rib*tendril);
		float white=clamp(crest*(.58+.92*tendril)+smoothstep(.61,.96,froth)*wash*.81,.0,1.);
		wave=mix(wave,vec3(.661,.892,1.11),white);
		float window=smoothstep(-.037,.004,edge)*(1.-smoothstep(.118,.266,edge));
		window*=1.-smoothstep(.839,1.003,uv.x+cloud*.129);
		color=mix(color,wave,window)+halo;
		vec2 fleck=sky*240.;
		float spray=smoothstep(.92,1.,hash(floor(fleck)))*(1.-smoothstep(.04,.391,length(fract(fleck)-.5)));
		color+=vec3(.66,.91,1.02)*spray*smoothstep(.29,.71,cloud)*exp(-abs(edge)*18.);
	}
	if(style==1) {
		// A gas giant over the postal dome. Its rim and rings are silent
		// behind the sailboats, leaving the playable grass bright.
		vec2 moon=(uv-vec2(.792,.098))*vec2(1.76,1.);
		float r=length(moon);
		float body=1.-smoothstep(.073,.075,r);
		float rim=1.-smoothstep(.0,.017,abs(r-.072));
		vec3 face=mix(vec3(.026,.015,.113),vec3(.694,.266,.299),smoothstep(.025,.066,moon.x-.19*moon.y+.03*cloud));
		float y=moon.y+.36*moon.x;
		float ring=abs(length(vec2(moon.x,5.22*y))-.128);
		color=mix(color,face,body);
		color+=vec3(.911,.587,.411)*(rim*(.22+.73*smoothstep(-.041,.051,moon.x))+.66*(1.-smoothstep(.002,.007,ring))*step(.0,y));
		float m=.621-.21*sin(2.61*uv.x);
		float sun=smoothstep(.237,.902,uv.y+.89*cloud+.22*tendril-m);
		color=mix(color,mix(vec3(.38,.113,.297),apricot,smoothstep(.152,.89,cloud)),sun);
	}
	if(style==2){
		float east=smoothstep(.36,.67,uv.x+.16*cloud);
		vec3 pearl=mix(apricot,vec3(.92,.557,.754),tendril*.49);
		vec3 marine=mix(vec3(.007,.013,.107),vec3(.022,.127,.316),tendril);
		float drift=surf(vec2(uv.x*21.+.43*t,uv.y*71.+.72*t)+tendril*2.2);
		float shine=smoothstep(.591,.847,drift+.137*sin(uv.y*217.+cloud*22.));
		vec3 water=mix(vec3(.003,.071,.197),vec3(.011,.438,.614),tendril);
		water+=shine*vec3(.41,.72,.783);
		float coast=smoothstep(.22,.43,uv.y+.181*cloud-.057);
		marine=mix(marine,water,coast);
		color=mix(mix(color,pearl,.829),marine,east);
	}
	if(style==3){
		float orbit=th+radius*6.-t*2.;
		float edge=radius+.042*sin(3.*orbit)+.022*sin(7.*orbit)+.126*(tendril-.5);
		float crest=pow(.51+.49*sin(46.*edge-2.*th),4.);
		float breaker=smoothstep(.228,.91,crest)*smoothstep(.14,.87,tendril);
		float foam=smoothstep(.537,.959,crest*cloud+.13*tendril);
		vec3 water=mix(vec3(.006,.031,.106),vec3(.014,.256,.319),tendril+.11*sin(61.*edge));
		water+=vec3(.012,.296,.359)*breaker+vec3(.89,1.07,1.31)*foam;
		vec3 dusk=mix(vec3(.012,.021,.097),vec3(.076,.138,.306),tendril);
		dusk=mix(dusk,apricot,smoothstep(.38,.87,cloud)*smoothstep(.47,.974,uv.x));
		color=mix(dusk,water,smoothstep(.063,.218,uv.y+.28*(cloud-.47)-.012*sin(uv.x*7.)));
		// Distant sheet lightning breathes behind the spray. No hard cut
		// to white, and the warm shaft stays outside the playable lane.
		vec2 sun=sky-vec2(1.479,.073);
		float arc=atan(sun.y,sun.x+.00001);
		float distance_to_sun=length(sun);
		float beam=.43+.31*sin(23.*arc+.63*cloud)+.26*sin(54.*arc);
		float shaft=beam*smoothstep(.021,.106,sun.y)*(1.-smoothstep(.0,.319,sun.y))*(1.-smoothstep(.121,.423,distance_to_sun));
		color+=vec3(1.162,.661,.142)*(1.823*exp(-distance_to_sun*27.)+shaft*.553);
		float branch=.15-.37*uv.y+.029*(noise(vec2(uv.y*105.,.35))-.5)+.018*(noise(vec2(uv.y*43.,.81))-.5)+.016*(tendril-.5);
		float bolt=abs(uv.x-branch);
		float twig=abs(uv.x-.119-abs(uv.y-.066)*.311+.019*(noise(vec2(uv.y*164.,.667))-.5));
		bolt=min(bolt,twig+.087*max(.0,uv.y-.127));
		float aura=exp(-58.*bolt)*.418+exp(-576.0*bolt);
		float alpha=smoothstep(.023,.063,uv.y)*(1.-smoothstep(.139,.231,uv.y));
		color+=vec3(.423,.647,1.61)*aura*alpha*(.48+.52*pow(.5+.5*sin(.642*moment),6.));
	}
	if(OUTPUT_IS_SRGB){color=sqrt(max(color,vec3(0.)));}
	ALBEDO=color;
}
