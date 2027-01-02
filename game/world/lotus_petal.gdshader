shader_type spatial;
render_mode world_vertex_coords, diffuse_burley, cull_disabled;

uniform float moment;
varying float radiance;
varying float inner;

void vertex(){
	vec3 axis=normalize(mat3(MODEL_MATRIX)*vec3(UV.x,0.,UV.y));
	vec3 hinge=MODEL_MATRIX[3].xyz;
	float ring=length(UV)-1.;
	float tilt=-.154-.304*ring-.225*cos(1.09*moment+.761*ring+.17*axis.x);
	float c=cos(tilt);
	float s=sin(tilt);
	vec3 v=VERTEX-hinge;
	VERTEX+=axis*((c-1.)*dot(v,axis)+s*v.y);
	VERTEX.y=hinge.y+c*v.y-s*dot(v,axis);
	float radial=dot(NORMAL,axis);
	NORMAL+=axis*((c-1.)*radial+s*NORMAL.y);
	NORMAL.y=c*NORMAL.y-s*radial;
	inner=1.-smoothstep(.27,1.26,length(v));
	radiance=.109+.233*inner+.044*sin(moment*2.18+ring);
	if(OUTPUT_IS_SRGB){COLOR.rgb=sqrt(COLOR.rgb);}
}
void fragment(){
	float rim=pow(1.-abs(dot(NORMAL,VIEW)),3.);
	ALBEDO=COLOR.rgb*.759;
	EMISSION=COLOR.rgb*(radiance+.358*rim)+vec3(.59,.163,.017)*inner;
	ROUGHNESS=.489;
	SPECULAR=.218;
}
