shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float moment = 0.0;
uniform bool cosmic = false;
uniform bool lantern = false;
uniform bool meridian = false;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(0.1031,0.1030,0.0973));
	q += dot(q,q.yzx + 33.33);
	return fract((q.x+q.y)*q.z);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	p.y *= -1.0;
	float r = length(vec2(p.x, max(p.y,0.0)));
	if (r > 1.0) { discard; }
	float a = atan(p.y,p.x);
	float spiral = sin(6.0*a + length(p)*8.73 - moment*1.827);
	vec2 uv = p*vec2(19.0,19.0)+vec2(moment*0.23,-moment*0.51);
	float seed = hash(floor(uv));
	float star = (1.0-smoothstep(0.016,0.201,length(fract(uv)-vec2(0.5))))*step(0.893,seed);
	star *= 0.58+0.41*sin(seed*115.0+moment*3.372);
	vec3 hue = cosmic ? vec3(0.254,0.037,0.811) : vec3(0.054,0.061,0.626);
	vec3 violet = vec3(0.268,0.032,0.501);
	float caustic = 0.048 + 0.186*spiral*spiral*smoothstep(0.24,0.938,r);
	float halo = 0.387*pow(r,4.69) + 1.96*pow(r,18.19);
	ALBEDO = hue*caustic + mix(violet,hue,0.437+0.472*spiral)*halo + vec3(1.9,1.51,2.67)*star;
	if (meridian) {
		float radius=length(p);
		float turn=3.*a+moment*.47+radius*7.;
		float veil=.5+.5*cos(turn+.592*cos(p.x*14.-moment*.73));
		float arc=pow(veil,19.);
		float fleck=hash(floor(vec2(a*103.,radius*75.)));
		ALBEDO=vec3(.014,.004,.077)+vec3(.182,.016,.547)*veil*veil;
		ALBEDO+=mix(vec3(.072,.342,.826),vec3(.737,.153,.413),.5+.5*sin(a+moment*.317))*(.63+.47*fleck)*arc;
		ALBEDO+=vec3(1.13,.76,.319)*pow(radius,12.)+vec3(1.389,1.614,2.474)*star;
	}
	if(lantern){
		float embers=sin(moment*1.59+p.y*2.22+p.x*.389);
		ALBEDO=vec3(1.,.313,.039)*(.269+.719*halo+.36*star+.067*embers);
		ALBEDO+=vec3(1.53,.79,.164)*exp(-3.13*length(p+vec2(.0,.873)));
	}
}
