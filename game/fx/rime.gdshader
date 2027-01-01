shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled;
uniform float moment;
uniform float flash_gain=1.0;
varying vec3 shade;

void vertex(){
	float age=moment-MODEL_MATRIX[2].z;
	float t=age*INSTANCE_CUSTOM.y;
	if(t<0.||t>=1.||INSTANCE_CUSTOM.y<=.0){
		VERTEX=vec3(0.,0.,8.);
		shade=vec3(0.);
	}else{
		vec3 p=MODEL_MATRIX[3].xyz;
		vec3 span=MODEL_MATRIX[0].xyz;
		vec3 shape=MODEL_MATRIX[1].xyz;
		vec3 tint=vec3(MODEL_MATRIX[2].xy,INSTANCE_CUSTOM.x);
		vec3 f=normalize(span);
		vec3 x=normalize(cross(f,abs(f.y)>.98?vec3(0.,0.,1.):vec3(0.,1.,0.)));
		vec3 y=cross(f,x);
		float seed=float(INSTANCE_ID%53)*2.4;
		float a=seed+.14*t;
		mat3 pose=mat3(x*cos(a)+y*sin(a),y*cos(a)-x*sin(a),f);
		float grow=smoothstep(.0,.17,t)*(1.-smoothstep(.59,1.,t));
		float tip=VERTEX.z;
		vec3 size=vec3(shape.x*sqrt(grow),shape.x*sqrt(grow),length(span)*grow);
		size.xy*=1.-.48*smoothstep(.33,1.,t);
		vec3 face=pose*NORMAL;
		float sun=.41+.47*dot(face,vec3(-.63,.7,.38));
		float glint=1.-smoothstep(.04,.13,abs(tip+seed*.003-t*1.9));
		float crystal=clamp(.36*sun+.57*tip+.16*abs(NORMAL.z)+glint*.2,.0,1.);
		shade=mix(tint*.19,tint,crystal*1.37);
		shade=mix(shade,vec3(.87,1.52,2.07),smoothstep(.41,.92,crystal));
		shade+=glint*vec3(.46,.63,.79)*flash_gain;
		shade*=.76+.26*flash_gain;
		VERTEX=(VIEW_MATRIX*vec4(p+pose*(VERTEX*size),1.)).xyz;
	}
}
void fragment(){ ALBEDO=shade; }
