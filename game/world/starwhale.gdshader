shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment;
uniform bool postal=false;
uniform float wheel_angle=0.;
varying vec3 point;
varying float glimmer;
varying float depth;
varying float axial;

void vertex() {
	point=VERTEX;
	float mode=INSTANCE_CUSTOM.r;
	axial=mode;
	glimmer=INSTANCE_CUSTOM.g;
	depth=INSTANCE_CUSTOM.b;
	if(OUTPUT_IS_SRGB){COLOR.rgb=sqrt(max(COLOR.rgb,vec3(0.)));}
	if(mode>5.5){
		vec3 center=MODEL_MATRIX[3].xyz;
		float phase=fract(.79*moment+13.71*center.x+5.43*center.z+center.y);
		float rise=phase*(1.-phase);
		VERTEX=center+(point-center)*(.083+rise*4.);
		VERTEX+=vec3(.28*sin(center.x*82.)*phase,.72*phase-1.732*phase*phase,.61*phase);
	}else if(mode>4.5){
		// Skin and catchlights fold into a curved eyelid with a long opening.
		float pulse=mod(moment+(postal?1.312:.0),7.38);
		float shut=smoothstep(2.64,2.81,pulse)*(1.-smoothstep(2.88,3.263,pulse));
		float crease=-2.027+.137*(point.x-12.34);
		VERTEX.y=mix(point.y,crease,shut*.961);
		VERTEX.z-=sign(point.z)*shut*.059;
	}else if(mode>3.5){
		// Each wheel is modelled around its axle. Rotate all six sets
		// in one batch at the locomotive's actual speed divided by radius.
		vec3 center=MODEL_MATRIX[3].xyz;
		vec3 axle=normalize(MODEL_MATRIX[1].xyz);
		vec3 delta=point-center;
		float angle=wheel_angle;
		VERTEX=center+delta*cos(angle)+cross(axle,delta)*sin(angle)+axle*dot(axle,delta)*(1.-cos(angle));
		NORMAL=NORMAL*cos(angle)+cross(axle,NORMAL)*sin(angle)+axle*dot(axle,NORMAL)*(1.-cos(angle));
	}else if(mode>2.5){
		VERTEX.z+=smoothstep(.0,2.41,-point.y)*.107*sin(moment*3.18+point.y*2.21+point.x);
	}else if(mode>.5 && mode<1.5){
		float travel=max(0.,abs(point.z)-7.)+.245*max(0.,6.-point.x);
		float open=smoothstep(.0,10.7,travel);
		float stroke=moment*.93-travel*.202+sign(point.z)*.28;
		float fall=sin(stroke)+.211*sin(stroke*2.+.72);
		VERTEX.y+=open*(1.68*fall+.25*cos(moment*1.81-point.x*.421));
		VERTEX.z+=sign(point.z)*open*(.47*cos(stroke)-.37*fall*fall);
		NORMAL=normalize(NORMAL+vec3(.089,0.,-.214*sign(point.z))*cos(stroke)*open*NORMAL.y);
	}else if(mode>1.5){
		float travel=max(0.,-point.x-15.)+.47*abs(point.z);
		float open=smoothstep(.0,5.7,travel+.67*max(.0,point.y));
		float phase=moment*.868-.252*travel-.191*point.y;
		VERTEX.y+=open*(.829*sin(phase)+.181*sin(moment*1.744-point.z*.31));
		VERTEX.x+=.731*open*cos(phase);
		VERTEX.z+=open*(.294*point.y+.32)*sin(phase);
	}
}

void fragment(){
	vec3 c=COLOR.rgb;
	float alloy=smoothstep(.031,.322,c.r-c.b);
	float coat=smoothstep(.053,.24,c.b-c.r)*(1.-smoothstep(.28,.57,c.g));
	vec2 edge=min(UV,vec2(1.)-UV);
	float bevel=(1.-smoothstep(.012,.066,min(edge.x,edge.y)))*alloy;
	float rim=pow(max(0.,1.-dot(NORMAL,VIEW)),2.4);
	vec3 refl=reflect(-VIEW,NORMAL);
	float glint=pow(max(0.,dot(refl,normalize(vec3(.38,.721,.37)))),17.);
	ALBEDO=c*(.83+.16*bevel-depth*.16);
	ROUGHNESS=.63-.22*alloy-.13*coat;
	METALLIC=.28*alloy+.08*coat;
	SPECULAR=.43;
	EMISSION=c*(glimmer+.094+.18*alloy+.134*rim+.34*glint+.087*bevel);
	EMISSION+=vec3(.83,.221,.053)*alloy*(.264*bevel+.34*rim);
	if(axial>2.5 && axial<3.5){
		float crest=.5+.5*sin(moment*8.+point.y*5.+point.x*17.);
		EMISSION+=c*(.49+.821*crest*crest);
	}else if(coat>.0){
		vec3 q=point;
		float shift=sin(.963*q.z-.769*q.x);
		float path=sin(1.147*q.z-.793*q.x+shift-.491*moment);
		float dust_mask=smoothstep(.28,.96,path)*smoothstep(.0,1.,axial);
		ALBEDO*=.713;
		EMISSION+=dust_mask*vec3(.039,.234,.46);
		float run=q.x*.65+q.z*.31;
		float band=sin(q.y*2.66+sin(run+moment*.18)+q.z*.843+q.x*.419);
		float wave=pow(.5+.5*band,4.);
		float dust=.5+.5*cos(.418*q.x+.499*q.y+q.z);
		vec3 nebula=mix((postal ? vec3(.242,.029,.321) : vec3(.096,.028,.192)), (postal ? vec3(.061,.092,.461) : vec3(.009,.216,.431)),dust);
		EMISSION+=coat*(wave*nebula+(.11+rim*.42)*vec3(.071,.141,.73));
		vec3 cell=fract(floor(q*4.77)*vec3(.1031,.1171,.1323));
		cell+=dot(cell,cell.yzx+33.33);
		float gate=fract((cell.y+cell.x)*cell.z);
		vec3 delta=abs(fract(q*4.77)-.5);
		float d=min(length(delta.xy),min(length(delta.yz),length(delta.xz)));
		float speck=(1.-smoothstep(.047,.14,d))*step(.946,gate);
		EMISSION+=coat*speck*vec3(1.71,1.64,2.43)*(.73+.327*cos(gate*71.+1.84*moment));
	}
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	if(coat>.03 && axial<2.5) {
		// Diffuse star nursery beneath a darker glass skin. The bright
		// current and tiny points follow model space through the fin stroke.
		float fin=step(.5,axial);
		vec2 p=vec2(point.x+.33*point.y,point.z*.61+point.y*1.14);
		float d=sin(p.x*.381+p.y*1.123+sin(.928*p.x+moment*.117));
		float f=abs(d+.173*sin(dot(p,vec2(2.417,2.612)))+.141*cos(3.73*p.y-p.x));
		vec2 cell=floor(p*11.7);
		vec3 rnd=fract(cell.xyx*vec3(.1081,.2183,.0973));
		rnd+=dot(rnd,rnd.yzx+33.33);
		float seed=fract((rnd.x+rnd.y)*rnd.z);
		float milk=exp(-3.74*f)*(.197+.803*seed);
		float pin=step(.976,seed)*(.62+.39*sin(.913*moment+107.*seed));
		vec3 blue=postal?vec3(.66,.097,.93):vec3(.083,.48,.83);
		EMISSION*=.66+.242*fin;
		EMISSION+=coat*(.441+.844*fin)*(milk*blue+vec3(.83,.83,1.28)*pin*(.52+milk));
	}
#endif
	if(axial<2.5) {
		float pearl=smoothstep(.19,.51,c.r)*smoothstep(.283,.68,c.b)*(1.-alloy);
		float dark=smoothstep(-8.62,-3.02,point.y);
		ALBEDO*=mix(vec3(.702,.646,.79),vec3(.921,1.,1.),dark);
		EMISSION+=pearl*vec3(.095,.098,.156)*dark;
		EMISSION+=alloy*(vec3(.53,.211,.071)*(.51*glint+.245*rim)+vec3(.122,.068,.024)*bevel);
	}
	float warmth=smoothstep(2.,6.44,-point.y)*smoothstep(6.,15.,point.x);
	EMISSION+=warmth*c*vec3(1.027,.453,.157);
}
