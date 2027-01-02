shader_type spatial;
render_mode world_vertex_coords, diffuse_burley;

uniform float moment;
uniform mat4 rig;
varying float shine;
varying float depth_sheen;

void vertex() {
	mat3 axes = mat3(rig);
	vec3 p = transpose(axes)*(VERTEX-rig[3].xyz);
	float phase = 1.43*moment;
	float x = abs(p.x)/4.646;
	float wave = phase - x*2.28 + .497*p.z;
	float bend = sin(wave);
	float depth = smoothstep(.0,1.0,x);
	float lift = x*x*(1.487*bend+.137)+.179*depth*sin(phase+.441*p.z);
	float fold = -p.x*.13*depth*bend*bend;
	float lash = smoothstep(-2.314,-.467,p.z+2.367);
	float whip = (1.0-lash)*sin(phase*1.22+.951*p.z);
	VERTEX += axes*vec3(fold+.849*whip,lift+.229*whip,-.132*depth*cos(wave));
	float fin=smoothstep(1.701,2.631,p.z);
	float flex=sin(phase*1.39+.871*p.z);
	VERTEX+=axes*vec3(sign(p.x)*fin*.074*cos(phase*.887),fin*.167*flex,fin*.065*flex);
	vec3 n = transpose(axes)*NORMAL;
	float a = sign(p.x)*(.569*x*bend-.428*x*x*cos(wave));
	n.xy = mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*n.xy;
	NORMAL = axes*n;
	shine = INSTANCE_CUSTOM.g;
	depth_sheen = .5+.5*sin(moment*1.682+p.y+2.38*p.x+1.641*p.z);
}

void fragment() {
	float rim = pow(1.0-clamp(dot(VIEW,NORMAL),0.0,1.0),2.0);
	vec3 glow = vec3(.019,.213,.344)*(rim*.347+shine*.145);
	vec3 c=OUTPUT_IS_SRGB?sqrt(COLOR.rgb):COLOR.rgb;
	ALBEDO=c*(.877+.096*depth_sheen);
	EMISSION = c*(.149+shine*(.749+depth_sheen*.571))+glow;
	ROUGHNESS = .492;
	SPECULAR = .538;
}
