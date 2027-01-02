shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment;
uniform bool postal=false;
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
	if(mode>3.5){
		// Each wheel is modelled around its axle. Rotate all six sets
		// in one batch at the locomotive's actual speed divided by radius.
		vec3 center=MODEL_MATRIX[3].xyz;
		vec3 axle=normalize(MODEL_MATRIX[1].xyz);
		vec3 delta=point-center;
		float angle=-moment*.98/.291;
		VERTEX=center+delta*cos(angle)+cross(axle,delta)*sin(angle)+axle*dot(axle,delta)*(1.-cos(angle));
		NORMAL=NORMAL*cos(angle)+cross(axle,NORMAL)*sin(angle)+axle*dot(axle,NORMAL)*(1.-cos(angle));
	}else if(mode>2.5){
		VERTEX.z+=smoothstep(.0,2.41,-point.y)*.107*sin(moment*3.18+point.y*2.21+point.x);
	}else if(mode>.5 && mode<1.5){
		float travel=max(0.,abs(point.z)-7.);
		float open=smoothstep(.0,6.8,travel);
		VERTEX.y+=open*(1.17*sin(moment*.892-travel*.283)+.23*cos(moment*1.81-point.x*.421));
		VERTEX.z+=sign(point.z)*open*.39*sin(moment*.91-travel*.269);
	}else if(mode>1.5){
		float travel=max(0.,-point.x-15.)+.47*abs(point.z);
		float open=smoothstep(.0,7.8,travel);
		VERTEX.y+=open*(.86*sin(moment*.98-travel*.31)+.214*sin(moment*1.83-point.z*.31));
		VERTEX.x+=.529*open*cos(moment*.982-travel*.27);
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
	float warmth=smoothstep(2.,6.44,-point.y)*smoothstep(6.,15.,point.x);
	EMISSION+=warmth*c*vec3(.882,.394,.111);
}
