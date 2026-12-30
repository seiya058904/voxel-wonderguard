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
	float wave = phase - x*2.126 + .427*p.z;
	float bend = sin(wave);
	float depth = smoothstep(.0,1.0,x);
	float lift = x*x*(1.421*bend+.174)+.114*depth*sin(phase+.338*p.z);
	float fold = -p.x*.066*depth*bend*bend;
	float lash = smoothstep(-2.314,-.467,p.z+2.367);
	float whip = (1.0-lash)*sin(phase*1.22+.951*p.z);
	VERTEX += axes*vec3(fold+.849*whip,lift+.229*whip,-.132*depth*cos(wave));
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
	ALBEDO = COLOR.rgb;
	EMISSION = COLOR.rgb*(.197+shine*(.741+depth_sheen*.314))+glow;
	ROUGHNESS = .492;
	SPECULAR = .538;
}
