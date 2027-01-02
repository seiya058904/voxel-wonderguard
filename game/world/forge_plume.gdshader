shader_type spatial;
render_mode world_vertex_coords, unshaded, shadows_disabled;

uniform float moment;
varying vec3 flame;

void vertex() {
	vec3 p=MODEL_MATRIX[3].xyz;
	float seed=INSTANCE_CUSTOM.b;
	float noise=fract(seed*147.145);
	float kind=INSTANCE_CUSTOM.r;
	vec3 delta=VERTEX-p;
	flame=COLOR.rgb;
	if(kind<.5) {
		float age=fract(moment*.476+seed);
		float origin=5.086*sin((moment-age*2.101)*.347);
		float size=(.57+1.79*sqrt(age))*(1.-smoothstep(.619,1.,age));
		VERTEX=p+vec3(origin-age*(3.719+.391*noise),.183+2.124*sqrt(age)+.219*age*sin(12.*age+6.*noise),
			age*.319*cos(14.*seed))+delta*max(.001,size);
		flame*=.89-.618*age;
	} else if(kind<1.5) {
		float breath=smoothstep(.53,.951,sin(moment*1.16-.931));
		float age=fract(moment*(1.627+.577*noise)+seed);
		float ring=age*(1.026+3.194*breath);
		vec3 d=vec3(-.737,.119,.676);
		float wav=sin(8.54*age+28.61*seed);
		float size=(.34+.673*breath)*(1.-smoothstep(.317,.971,age));
		VERTEX=p+d*ring+vec3(.113*wav,age*age*(.311+1.037*noise)+.131*wav,.114*wav)+delta*size;
		flame=mix(flame,vec3(1.,.088,.007),age)*(2.9+3.*breath)*(1.-.75*age);
	} else if(kind<2.5) {
		float age=fract(moment*(.71+.523*noise)+seed);
		float angle=seed*177.41;
		VERTEX=p+vec3(.416*sin(angle)*age,-.37*age-8.394*age*age,.337*age*cos(angle)+age*.491)
			+delta*smoothstep(.0,.213,age)*(1.-smoothstep(.62,1.,age));
		flame*=3.71*(1.-age);
	} else if(kind>3.5) {
		float age=fract(moment*.427+seed);
		float arc=age*(1.-age);
		VERTEX=p+vec3(4.731*age*cos(144.34*seed),arc*(3.98+4.72*noise)-1.74*age,2.51*age*sin(28.91*seed))
			+delta*(1.-age);
		flame*=2.841*(1.-age*age);
	} else {
		float push=smoothstep(.217,.936,sin(1.237*moment-.377));
		float age=fract(moment*(1.77+.57*noise)+seed);
		float theta=seed*126.91;
		vec3 speed=vec3(1.081*sin(theta),1.077+noise*.396,1.117*cos(theta));
		VERTEX=p+vec3(-.116,-.156,.273)*push+age*speed+vec3(0.,-2.167*age*age,0.)
			+delta*push*(1.-age*age);
		flame*=push*(1.-age)*5.91;
	}
	if(OUTPUT_IS_SRGB) { flame=sqrt(flame); }
}

void fragment() {
	ALBEDO=flame;
}
