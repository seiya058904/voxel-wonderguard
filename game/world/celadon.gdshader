shader_type spatial;
render_mode world_vertex_coords,diffuse_burley;

uniform float moment;
uniform vec3 neck;
uniform vec3 along;
uniform vec3 up;
uniform vec3 across;
varying float radiance;
varying float blue;
varying float gilt;
varying float highlight;

// Bend in the local frame so that both sides of the jaw keep the same
// hinge and every fang remains embedded in its own row of enamel.
vec3 swivel(vec3 p,vec3 axis,float a) {
	float c=cos(a);
	return p*c+cross(axis,p)*sin(a)+axis*dot(axis,p)*(1.-c);
}

void vertex(){
	vec3 world=VERTEX;
	float joint=COLOR.a<.888?COLOR.a:INSTANCE_CUSTOM.r;
	radiance=INSTANCE_CUSTOM.g;
	if(world.z<-.5) {
		vec3 delta=VERTEX-neck;
		float phase=moment*1.188;
		float pull=smoothstep(-2.93,.17,dot(delta,along));
		float open=.113+.126*sin(1.764*moment)+.056*sin(moment*3.191);
		if (joint>.457 && joint<.559) {
			vec3 hinge=along*.793-up*.614;
			delta=hinge+swivel(delta-hinge,across,-open);
			NORMAL=swivel(NORMAL,across,-open);
		} else if(joint>.6 && joint<.7) {
			float lid=.904*smoothstep(.97,1.,cos(moment*1.267-3.871));
			delta-=up*(dot(delta,up)-.297)*lid;
			radiance*=1.-lid;
		} else if(joint>.031 && joint<.439){
			float flex=joint*joint*3.211;
			float sign_side=sign(dot(delta,across));
			delta+=flex*(up*sin(phase*2.24-8.21*joint+sign_side*.59)+across*.69*cos(phase*2.417-9.341*joint)+along*.49*sin(2.41*phase-6.241*joint));
		}
		float turn=pull*(.124*sin(.74*phase)+.043*cos(2.18*phase));
		float pitch=pull*(.099*sin(1.441*phase)+.119*open);
		delta=swivel(swivel(delta,across,pitch),up,turn);
		NORMAL=swivel(swivel(NORMAL,across,pitch),up,turn);
		VERTEX=neck+delta;
		float x=clamp(world.x,-8.1,7.1);
		float wave=phase-.416*x+.221*world.y;
		VERTEX+=vec3(.118*cos(wave*.691),.276*sin(wave),.24*cos(wave));
	} else {
		// A second wave travels down the tail and opens the feather fan.
		float f=smoothstep(5.,10.69,world.z);
		float reach=smoothstep(-14.71,-9.16,world.x)*f;
		float phase=moment*1.876-world.x*.61;
		VERTEX.y+=(.29*f+.613*reach)*sin(phase);
		VERTEX.z+=.527*reach*cos(phase*.719);
		VERTEX.x+=.151*sin(phase*.591)*f;
	}
	gilt=smoothstep(.143,.591,COLOR.r-COLOR.b);
	blue=smoothstep(.081,.614,COLOR.b-COLOR.r);
	highlight=pow(max(.0,cos(world.x*1.47+world.y*.5+.781*moment)),8.);
	if(OUTPUT_IS_SRGB) { COLOR.rgb=sqrt(max(vec3(.0),COLOR.rgb)); }
}
void fragment(){
	float edge=.5+.5*dot(NORMAL,normalize(vec3(-.43,.95,-.41)));
	float rim=pow(1.-max(.0,dot(NORMAL,VIEW)),2.3);
	float glaze=pow(max(.0,dot(normalize(vec3(.133,.719,.68)),reflect(-VIEW,NORMAL))),22.);
	vec2 uv=min(UV,1.-UV);
	float border=(1.-smoothstep(.01,.069,min(uv.x,uv.y)))*step(.001,UV.x+UV.y);
	ALBEDO=COLOR.rgb*mix(vec3(.359,.411,.632),vec3(.931,.916,1.041),edge)*(.91+.156*border);
	METALLIC=.073+.473*gilt;
	ROUGHNESS=.36-.119*gilt+.063*blue;
	SPECULAR=.363;
	EMISSION=COLOR.rgb*(radiance+.066+.12*rim+.123*gilt+.157*blue*highlight);
	EMISSION+=mix(vec3(.196,.296,.546),vec3(.923,.411,.074),gilt)*(rim*.421+glaze*.873+.147*border);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	float china=smoothstep(.43,.77,COLOR.b)*smoothstep(.373,.742,COLOR.r);
	EMISSION+=COLOR.rgb*(.074+.484*china+.129*blue);
	EMISSION+=mix(vec3(.061,.093,.221),vec3(.164,.117,.036),gilt)*max(.0,edge);
#endif
}
