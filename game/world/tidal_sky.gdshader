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
		float arch=radius+.046*sin(3.*phase+.54)+.036*sin(5.*phase-1.37)+.012*sin(11.*phase+.712);
		float seam=.441+.061*cos(2.*th-.281)+.021*sin(10.*th+t);
		float flow=arch+.047*(cloud-.5)+.042*(tendril-.5);
		vec2 p=vec2(az.x*cos(t)+az.y*sin(t),az.y*cos(t)-az.x*sin(t));
		float froth=surf(p*5.13+q*17.6+vec2(37.1*arch,9.*arch));
		float edge=flow-seam+.086*(froth-.5);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
		float lace=surf((az+q*.7)*vec2(44.,71.)+flow*33.+vec2(2.77*t,t*.93));
		edge+=.047*(lace-.51);
		froth+=.591*(lace-.49);
#endif
		float crest=1.-smoothstep(.0,.033,abs(edge));
		float wash=1.-smoothstep(.0,.147,abs(edge-.08));
		float rib=.5+.5*cos(183.*flow+6.68*froth-t*4.0);
		vec3 wave=mix(vec3(.008,.036,.143),vec3(.011,.191,.391),.21+.69*froth+.23*rib);
		wave+=vec3(.007,.145,.173)*(.44*wash+rib*tendril);
		float white=clamp(crest*(.58+.92*tendril)+smoothstep(.61,.96,froth)*wash*.81,.0,1.);
		wave=mix(wave,vec3(.661,.892,1.11),white);
		float window=smoothstep(-.037,.004,edge)*(1.-smoothstep(.129,.249,edge));
		float hook=fract((flow+t*.029)*42.+tendril*1.17+froth*.41);
		float streak=smoothstep(.12,.64,rib)*smoothstep(.72,.98,hook);
		wave=mix(wave*.77,vec3(.317,.797,1.297),.64*streak);
		wave+=vec3(.491,.63,.686)*smoothstep(.47,.92,froth)*smoothstep(.37,.97,wash);
		color=mix(color*.72,vec3(.054,.118,.256),.183*cloud);
		color+=vec3(.063,.291,.41)*exp(-51.*abs(edge+.033));
		window*=1.-smoothstep(.839,1.003,uv.x+cloud*.129);
		color=mix(color,wave,window)+halo;
		vec2 fleck=sky*240.;
		float spray=smoothstep(.92,1.,hash(floor(fleck)))*(1.-smoothstep(.04,.391,length(fract(fleck)-.5)));
		color+=vec3(.66,.91,1.02)*spray*smoothstep(.29,.71,cloud)*exp(-abs(edge)*18.);
	}
	if(style==1) {
		// A gas giant over the postal dome. Its rim and rings are silent
		// behind the sailboats, leaving the playable grass bright.
		float latitude=uv.y-.521*uv.x;
		float g=exp(-abs(.491*uv.y+.247*uv.x-.209+.076*cloud)*39.);
		float fleck=hash(floor(sky*271.));
		vec3 night=mix(vec3(.005,.006,.051),vec3(.116,.061,.317),cloud*cloud);
		night+=vec3(.371,.106,.69)*g*smoothstep(.314,.91,tendril);
		night+=vec3(.47,.68,.86)*smoothstep(.983,.998,fleck)*(.14+.61*g);
		color=night+vec3(.68,.72,.84)*(1.-smoothstep(.0,.218,point))*smoothstep(.92,.99,seed)*flicker;
		vec2 moon=(uv-vec2(.818,.118))*vec2(1.76,1.);
		float r=length(moon);
		float body=1.-smoothstep(.073,.075,r);
		float rim=1.-smoothstep(.0,.017,abs(r-.072));
		vec3 face=mix(vec3(.026,.015,.113),vec3(.694,.266,.299),smoothstep(.025,.066,moon.x-.19*moon.y+.03*cloud));
		float y=moon.y+.36*moon.x;
		float ring=abs(length(vec2(moon.x,5.22*y))-.128);
		color=mix(color,face,body);
		color+=vec3(.911,.587,.411)*(rim*(.22+.73*smoothstep(-.041,.051,moon.x))+.66*(1.-smoothstep(.002,.007,ring))*step(.0,y));
		// Two banks drift at different rates. The scalloped upper lips
		// catch the sunset, while the undersides stay cool in silhouette.
		for(int layer=0;layer<2;layer++) {
			float i=float(layer);
			vec2 puff=sky*vec2(8.3,10.6)+vec2(.23*t+3.2*i+.16*t*i,4.4*i);
			float u=fract(puff.x+.27)-.5;
			float lobe=sqrt(max(.0,.36-u*u));
			float billow=surf(puff*1.41+tendril*.88);
			float edge=latitude-.369+.327*billow+.114*tendril+.134*lobe-i*.172;
			float rim_light=exp(-abs(edge)*32.);
			float sun=smoothstep(-.014,.04,edge);
			float light=.128+.411*billow+.231*tendril+.313*uv.x;
			vec3 bank=mix(vec3(.151,.052,.261),vec3(1.203,.412,.494),smoothstep(.393,.852,light));
			bank=mix(bank,vec3(1.216,.746,.614),smoothstep(.65,1.0,light+rim_light*.133));
			bank+=rim_light*vec3(1.03,.542,.426)*(.21+.82*tendril);
			color=mix(color,bank,sun*(.819+.141*i));
		}
		color+=vec3(.343,.086,.12)*smoothstep(.31,.96,uv.x)*smoothstep(.031,.343,uv.y);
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
		float curls=abs(uv.y-.7-.167*sin(uv.x*11.+t)+.126*(cloud-.5));
		vec3 dawn=mix(color,pearl,.379+.474*smoothstep(.36,.636,cloud));
		vec3 night=mix(marine,vec3(.009,.004,.123),.683*(1.-coast));
		float tail=pow(max(.0,cos((.78*uv.x+.38*uv.y)*26.+cloud+t*2.)),8.);
		night+=vec3(.112,.316,.89)*(1.-coast)*tail*smoothstep(.383,.846,cloud);
		night+=vec3(1.136,1.373,1.939)*(1.-smoothstep(.049,.258,point))*step(.946,seed)*flicker;
		dawn+=vec3(.666,.273,.154)*(1.-smoothstep(.01,.113,curls))*tendril;
		color=mix(dawn,night,east);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
		float air=surf(sky*44.+vec2(3.33*t,cloud));
		float lighting=smoothstep(.411,.694,air+.251*tendril);
		color+=vec3(.793,.328,.203)*lighting*smoothstep(.29,.751,cloud)*(1.-east);
		color+=vec3(.0,.317,.541)*east*coast*pow(.5+.5*cos(114.*uv.y+21.*uv.x+t*9.+air*4.),11.);
#endif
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
		// A breaking wall of water behind the whale rolls out into a lower,
		// faster wake. The weather moves independently of the time scale.
		vec2 d=sky-vec2(.519,.278);
		float rad=length(d*vec2(1.,1.37));
		float ang=atan(d.y*1.37,d.x+.0001);
		float throat=rad-.24+.124*sin(.919*ang+rad*2.6-.531*t);
		vec2 centre=uv-vec2(.526,.443);
		float flank=length(centre*vec2(1.,1.094));
		float slope=atan(centre.y,centre.x+.0001);
		float tide=flank+.028*cos(6.*slope+.183*moment)+.114*(tendril-.5)+.064*(cloud-.5);
		float rim=abs(tide-.475);
		float breaker_line=exp(-rim*27.)+exp(-abs(rim-.087)*53.)*.63;
		float frill=sin(tide*126.+slope*4.+t*19.);
		water=mix(water,vec3(.007,.069,.184),.3+.221*frill);
		float spray=clamp(breaker_line*(.21+.95*tendril)+.121*frill,0.,1.);
		vec3 ice=vec3(.447,.998,1.276);
		vec3 jet=vec3(.0,.56,.661)*(.5+.5*frill);
		float mask=smoothstep(.213,.572,uv.y+abs(uv.x-.5)*.356);
		color=mix(color,water+ice*spray*spray+jet*spray,mask*.931);
		float curl=abs(throat+.113*(cloud-.5)+.113*(tendril-.5));
		float cut=exp(-18.*curl)+.51*exp(-abs(curl-.089)*44.);
		float swell=smoothstep(.063,.26,uv.x)*(1.-smoothstep(.329,.491,uv.x))*(1.-smoothstep(.18,.347,uv.y));
		vec3 deep=mix(vec3(.003,.03,.117),vec3(.014,.399,.44),.5+.459*cos(42.*throat+t*6.));
		color=mix(color,deep+ice*pow(cut,1.49)*(.53+.83*tendril),swell);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
		float lather=surf(sky*72.+vec2(1.13*t,.93*t)+2.617*tendril);
		vec2 grid=sky*vec2(182.,173.)+vec2(-4.61,3.52)*t;
		float salt=hash(floor(grid));
		float grain=1.-smoothstep(.06,.341,length(fract(grid)-.5));
		float spray_zone=mask*smoothstep(.16,.861,spray)+swell*smoothstep(.053,.72,cut);
		color+=ice*spray_zone*(smoothstep(.586,.84,lather)*.713+grain*step(.77,salt)*.97);
		color+=vec3(.123,.337,.466)*lather*pow(.5+.5*cos(tide*219.+slope*8.+t*6.),4.)*mask;
#endif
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
		float strike=pow(.5+.5*cos(1.176*moment+.853),14.);
		color+=vec3(.449,.653,1.671)*aura*alpha*(.342+1.377*strike);
		color+=vec3(.36,.423,.807)*strike*alpha*smoothstep(.24,.71,cloud)*exp(-abs(uv.x-.121)*7.);
	}
	if(OUTPUT_IS_SRGB){color=sqrt(max(color,vec3(0.)));}
	ALBEDO=color;
}
