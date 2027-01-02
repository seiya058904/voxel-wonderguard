shader_type spatial;
render_mode world_vertex_coords, specular_disabled;

uniform float moment = 0.0;
uniform float lake_level = 0.0;
varying float bubble;

void vertex(){
	float id = INSTANCE_CUSTOM.r;
	bool right = id > 2.5;
	float phase = id*2.483;
	float progress = moment*(0.372+0.025*sin(id*1.716))+phase;
	float breadth = 0.476+0.126*cos(phase*1.316);
	float length_m = 2.181+0.166*sin(phase*2.533);
	// The stream is oblique on the right bank, almost straight on the left.
	float shear = right ? -0.379 : 0.135;
	vec2 mid = right ? vec2(10.43,3.364) : vec2(-11.282,-0.102);
	vec2 offset = vec2(breadth*cos(progress),length_m*sin(progress));
	vec2 velocity = vec2(-breadth*sin(progress),length_m*cos(progress));
	offset.x += shear*offset.y;
	velocity.x += shear*velocity.y;
	if (lake_level<0.) {
		// Three loose pairs patrol the water beyond the porcelain rim.
		breadth = .576+.147*cos(phase);
		length_m = 2.494+.399*cos(phase*1.393);
		mid = vec2((mod(id,3.)-1.)*8.467,11.184+.313*sin(phase));
		offset = vec2(length_m*sin(progress),breadth*cos(progress));
		velocity = vec2(length_m*cos(progress),-breadth*sin(progress));
	}
	vec2 tangent = normalize(velocity);
	vec2 side = vec2(tangent.y,-tangent.x);
	vec3 local = VERTEX;
	float wave = sin(moment*7.849 + phase + local.z*7.31);
	float weight = smoothstep(0.037,0.374,-local.z);
	float immersion = sin(moment*1.621+phase);
	// Leave the water on the long side of the ellipse. Turning at the
	// tip would spin the whole fish in mid-air.
	float age = mod(progress-(right ? 2.297 : .176)+3.141593,6.283186)-3.141593;
	float hop = lake_level<0.0 ? 0. : max(0.,1.-(age/.197)*(age/.197));
	float splashing = smoothstep(.1,.197,age)*(1.-smoothstep(.197,.406,age));
	float leap = .452*hop;
	bubble = INSTANCE_CUSTOM.g > 0.0 ? 1.0 : 0.0;
	bool drop = INSTANCE_CUSTOM.g > 1.01;
	if (drop) {
		float seed=INSTANCE_CUSTOM.g-1.;
		float time=clamp((age-.122-.047*seed)/.181,.0,1.);
		float size=sin(3.141593*time);
		local=(VERTEX-MODEL_MATRIX[3].xyz)*size;
		local.y+=size*(.181+.173*seed);
		local.xz+=MODEL_MATRIX[3].xz*(.797+2.171*time);
	} else if (bubble>0.5) {
		float expand = 1.38+0.147*sin(moment*4.672+phase);
		if (lake_level>=0.) {
			expand+=2.44*splashing*INSTANCE_CUSTOM.g;
			local.y+=splashing*.087-hop*.159;
		}
		local.xz *= expand;
	} else {
		local.x += wave * (0.019+weight*0.173);
		if (lake_level>=0.) {
			// Pitch rises on take-off. The flexible tail is still in the
			// pool when the head clears the surface, then folds on landing.
			float tilt = -1.07*sin(11.784*age)*smoothstep(.0,.853,hop);
			tilt-=weight*hop*.31;
			local.yz = mat2(vec2(cos(tilt),-sin(tilt)),vec2(sin(tilt),cos(tilt)))*local.yz;
			local.y+=leap-.023+.064*weight*sin(phase+moment*5.13);
			local.z+=.093*hop*sin(8.594*age);
		}
	}
	VERTEX.xz = mid + offset + tangent*local.z + side*local.x;
	VERTEX.y = (bubble > 0.5 ? -0.373 : -0.437) + 0.041*immersion + local.y;
	if (lake_level<0.) {
		VERTEX.y = lake_level + .021 + .052*immersion + local.y;
	}
	if (OUTPUT_IS_SRGB) { COLOR.rgb = sqrt(COLOR.rgb); }
}

void fragment(){
	ALBEDO = COLOR.rgb;
	EMISSION = COLOR.rgb*(0.6-0.177*bubble);
}
