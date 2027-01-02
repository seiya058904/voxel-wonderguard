shader_type sky;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
render_mode use_half_res_pass;
#endif

uniform vec3 upper : source_color = vec3(0.3,0.66,0.96);
uniform vec3 lower : source_color = vec3(0.86,0.94,1.0);
uniform vec3 haze : source_color = vec3(0.94,0.97,1.0);
uniform float dusk = 0.0;
uniform float moment = 0.0;

float hash(vec2 p) {
	vec3 v = fract(p.xyx * vec3(.1031,.11369,.13787));
	v += dot(v, v.yzx + 19.19);
	return fract((v.x + v.y) * v.z);
}

float soft_noise(vec2 p){
	vec2 ip=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(ip),hash(ip+vec2(1.,0.)),f.x), mix(hash(ip+vec2(0.,1.)),hash(ip+vec2(1.)),f.x),f.y);
}

// The two dust bands are sampled in screen space; the nearby planets are
// independent 3D objects and retain their own parallax.
vec3 night(vec2 uv){
	vec2 p=uv*vec2(1.79,1.);
	vec2 q=p+vec2(.003,.00081)*sin(moment*.07);
	float a=soft_noise(q*4.1);
	float b=soft_noise(q*7.7+vec2(14.));
	float c=soft_noise(q*21.+vec2(.1,b));
	q+=.084*vec2(b,a);
	float veil=soft_noise(q*41.+a)*.15+soft_noise(q*131.)*.094+soft_noise(q*270.)*.061;
	float f=a*.176+b*.283+c*.23+veil;
	float d=abs(p.y+.45*p.x-.51+(f-.5)*.75);
	float d2=abs(p.y-.42*p.x-.65+(c-.5)*.19+(f-.5)*.47);
	float cloud=exp(-13.*d)+.42*exp(-9.*d2);
	float dust=exp(-39.*d)*.42+exp(-26.*d2)*.15;
	vec3 rim=mix(vec3(.021,.047,.34),vec3(.68,.087,.78),b*b);
	vec3 color=rim*(cloud*pow(f,2.)*2.32+smoothstep(.36,.76,f)*.18);
	color+=vec3(.92,.22,.42)*dust*(smoothstep(.22,.69,f)*.48);
	color*=mix(.54,1.26,smoothstep(.074,.245,veil));
	vec2 dustmap=p*262.;
	vec2 dustpt=fract(dustmap)-.5;
	float deep=(1.-smoothstep(.03,.31,length(dustpt)))*step(.966-.089*cloud,hash(floor(dustmap)));
	vec2 grid=p*107.;
	vec2 r=abs(fract(grid)-.5);
	float stars=(1.-smoothstep(.01,.18,length(r)))*step(.967,hash(floor(grid)));
	vec2 h=p*29.;
	vec2 x=abs(fract(h)-.5);
	float sparkle=exp(-x.x*34.-x.y*8.)+exp(-x.y*41.-x.x*8.);
	float bright=hash(floor(h));
	float gleam=step(.974,bright)*(sparkle+exp(-length(x)*11.)*.16);
	color+=deep*vec3(.31,.47,.74)+stars*mix(vec3(.43,.61,1.),vec3(1.,.81,.6),hash(floor(grid)*3.1))*1.24;
	color+=gleam*vec3(1.87,1.31,2.1)*(.76+.24*sin(moment*1.53+floor(h.x)*3.));
	return color;
}

// Sunlit water seen from below. Layered horizontal folds move past
// one another. Shaft width increases with depth from the surface line.
vec3 lagoon(vec2 uv){
	vec2 p=uv*vec2(1.778,1.);
	float t=moment*.086;
	float z=clamp(p.y,0.,1.);
	vec3 sea=mix(upper,lower,1.-exp(-z*4.34));
	float band=exp(-4.87*abs(p.x-.316-.239*z));
	float lightwell=exp(-13.56*(p.x-.319)*(p.x-.319)-3.63*z);
	vec2 u=vec2((p.x-.257-.406*z)/(1.+1.14*z),z*.143);
	float reef=soft_noise(u*vec2(29.,7.)+vec2(-.461*t,.323*t));
	float wake=soft_noise(u*vec2(87.,21.)+vec2(.149*t,1.82*t));
	float caustics=soft_noise(u*vec2(218.,49.)+vec2(.317*t,-.217*t));
	float rays=pow(max(.0,.51*reef+.31*wake+.18*caustics),2.4)*2.68;
	float rib=exp(-z*2.91)*(.13+.71*band);
	sea+=haze*rib*rays;
	sea+=vec3(.356,.92,.827)*lightwell*(.268+.478*rays);
	// Inverse depth projection foreshortens the ripples at the surface.
	vec2 wave=vec2((p.x-.31)*8.,p.y*53.)/(.55+max(0.,z)*2.86);
	float cut=soft_noise(wave+vec2(t*1.72,-t));
	float crest=soft_noise(wave*2.21+vec2(-1.41*t,3.76*t)+cut);
	float tip=pow(max(0.,1.-abs(.651-.48*cut-.52*crest)*4.36),2.);
	sea+=mix(upper,vec3(.68,.98,.98),.67)*tip*(.33+lightwell*1.04)*exp(-19.*z);
	sea+=vec3(.043,.121,.141)*soft_noise(p*vec2(5.,11.)-t*.15)*exp(-2.64*z);
	// Two sparse layers of motes drift at different speeds.
	for(int i=0;i<2;i++){
		vec2 far_cell=p*(51.+float(i)*42.)+vec2(t*.211,t*(.741+float(i)*.465));
		float seed=hash(floor(far_cell));
		vec2 dust=fract(far_cell)-.5;
		dust.x+=.127*sin(t*2.61+seed*16.41);
		float point=(1.-smoothstep(.02,.178,length(dust)))*smoothstep(.91,.998,seed);
		sea+=point*vec3(.27,.766,.77)*(.31+.28*cos(t*7.7+seed*281.));
	}
	return sea;
}

// Overlapping, wind-sheared banks sit behind the 3D peaks and falls.
vec3 highlands(vec2 uv) {
	bool jade = dusk > 4.5;
	vec2 p = uv * vec2(7.6, 4.7);
	float t = moment * .017;
	p.x += t;
	float curl = soft_noise(p * 1.54);
	vec2 q = p * vec2(.97,1.58) + vec2(.66*curl, .17*t+.23*curl);
	float n = soft_noise(q)*.41 + soft_noise(q*2.13 + curl)*.241;
	q += vec2(n, .27*curl);
	n += .179*soft_noise(q*4.57)+.087*soft_noise(q*9.5)+.046*soft_noise(q*19.3);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	n += .026*soft_noise(q*43.)+.018*soft_noise(q*86.);
#endif
	float edge = abs(uv.x-.5);
	float rim = uv.y*.233 + edge*.40;
	float fog = smoothstep(.58,.83,rim+n);
	float silver = pow(smoothstep(.31,.84,n),2.);
	float blush = exp(-abs(uv.y-.75)*6.);
	if (jade) {
		// Reuse the cloud field for the Milky Way instead of evaluating
		// the observatory's second, independent six-octave nebula.
		vec3 sky = mix(upper,lower,uv.y);
		float band = exp(-10.*abs(uv.y+.73*uv.x-.56+.42*(n-.46)));
		sky += vec3(.124,.027,.168)*band*(.27+silver);
		vec2 star = uv*vec2(156.,88.);
		float seed = hash(floor(star));
		vec2 delta = abs(fract(star)-.5);
		float sparkle = max(.0,1.-min(delta.x+delta.y*4.,delta.y+delta.x*4.)*2.33);
		float gleam = (.72+.28*sin(117.*seed+moment*1.33))*smoothstep(.947,.998,seed);
		sky += vec3(.624,.807,1.32)*gleam*(sparkle+.38*(1.-smoothstep(.034,.189,length(delta))));
		vec3 lit = mix(vec3(.014,.036,.163),vec3(.31,.456,.96),silver);
		lit += vec3(.66,.62,.65)*pow(silver,4.);
		// The reflected moon breaks into short bands in the channel between
		// the two low banks. The water stays behind the playable ledges.
		float channel=smoothstep(.56,.74,uv.y+.104*(n-.5));
		float bank=smoothstep(.504,.749,n+.287*smoothstep(.653,.929,uv.y));
		float lane=exp(-34.*min(abs(uv.x-.113+.014*curl),abs(uv.x-.89+.014*curl)));
		float drift=soft_noise(vec2(137.*uv.x+moment*.15,uv.y*217.-moment*.97));
		float ridges=pow(max(.0,sin(uv.y*379.+curl*11.+drift*4.314+moment*1.283)),6.)*smoothstep(.17,.811,drift);
		float sheen=(.31+.69*ridges)*(.77+.27*silver);
		vec3 water=mix(vec3(.016,.036,.223),vec3(.036,.107,.421),sheen);
		water+=vec3(1.343,1.117,.994)*lane*(ridges+.074)*(.671+silver);
		vec3 background=mix(sky,lit,fog*(1.-.397*smoothstep(.01,.33,uv.y)));
		return mix(background,mix(water,lit,bank),channel);
	}
	vec3 violet = mix(vec3(.058,.019,.131),vec3(.451,.104,.37),silver);
	vec3 lit = violet + vec3(1.1,.49,.44)*silver*silver*(.38+blush);
	float fire = exp(-5.*length((uv-vec2(.685,.19))*vec2(1.78,1.)));
	return mix(upper,lit,.23+.77*fog)+vec3(.93,.156,.02)*fire*(.61+silver);
}

vec3 sunset(vec2 uv) {
	vec2 p=uv*vec2(1.77778,1.);
	float t=moment*.012;
	float cloud=soft_noise(p*vec2(4.,19.)+vec2(t,.0));
	float strip=soft_noise(p*vec2(12.,63.)+vec2(t*.783,cloud));
	float rough=soft_noise(p*vec2(47.,174.)+vec2(t*2.71,strip));
	float band=.54*cloud+.32*strip+.14*rough;
	vec3 color=mix(upper,lower,smoothstep(.01,.49,uv.y));
	vec2 ray=p-vec2(1.31,.131);
	float radius=length(ray);
	float glare=exp(-6.47*radius);
	color+=vec3(1.633,.673,.163)*glare;
	vec3 day=vec3(1.96,1.261,.591)+vec3(1.4,.84,.511)*(1.-smoothstep(.094,.104,radius));
	color=mix(color,day,1.-smoothstep(.108,.11,radius));
	float lit=smoothstep(.417,.582,band);
	float fog=smoothstep(.34,.77,uv.y+.147*(band-.41));
	vec3 wisps=mix(vec3(1.371,.633,.479),vec3(.493,.22,.387),lit);
	wisps+=vec3(1.421,.723,.283)*glare;
	float cover=smoothstep(.499,.702,band+.029*smoothstep(.047,.138,uv.y))*.771;
	return mix(mix(color,wisps,cover),vec3(1.041,.634,.67),fog);
}

void sky(){
	if (AT_CUBEMAP_PASS) {
		COLOR = mix(upper, haze, clamp(.7-EYEDIR.y * .6,0.,1.));
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	} else {
#else
	} else if (AT_HALF_RES_PASS) {
#endif
		vec2 uv = SCREEN_UV;
		vec3 col = mix(upper,lower,smoothstep(-.25,1.12,uv.y));
		float light = max(0.0, 1.0 - length((uv-vec2(.18,-.32))*vec2(1.2,1.0)));
		col += haze * (.52*light*light);
		if (dusk>3.5) {
			col=highlands(uv);
		} else if (dusk>2.5) {
			if (dusk > 3.2) {
				col=lagoon(vec2(1.-uv.x,uv.y+.017))*vec3(.56,.61,.98);
			} else {
				col=lagoon(uv);
			}
		} else if (dusk>1.5) {
			col = mix(upper,lower,uv.y) + night(uv)*(dusk>2.08 ? vec3(.413,.436,.596) : vec3(1.));
		} else if(dusk > .9) {
			float x = uv.x+.04*sin(moment*.21);
			float wave=.14+.061*cos(x*8.3+moment*.24)+.037*sin(x*19.547-moment*.211);
			float rib = .5 + .25*sin(12.*x+.49*moment) + .15*sin(112.*x+.27*moment+.3*sin(32.*x)) + .1*cos(220.*x);
			float aurora = rib*exp(-abs(uv.y-wave)*10.0)*(1.-smoothstep(-.08,.08,uv.y-wave));
			float needles=.531+.331*sin(491.*x+.387*moment)+.173*cos(x*287.+.371*moment);
			float curtain=exp(-abs(uv.y-wave+.039)*21.34);
			col*=vec3(.347,.477,.684);
			col+=mix(vec3(.011,.81,.496),vec3(.47,.089,.813),.5+.5*sin(13.*x+moment*.22))*(aurora+curtain*needles*.421);
			vec2 q = uv * vec2(235.,130.);
			col += (1.-smoothstep(.02,.23,distance(fract(q),vec2(.5)))) * step(.986,hash(floor(q))) * .9;
		} else if (dusk>.58) {
			col=sunset(uv);
		}
		COLOR = col;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	} else {
		COLOR = HALF_RES_COLOR.rgb;
#endif
	}
}
