shader_type spatial;
render_mode unshaded, fog_disabled, world_vertex_coords;

// Opaque, low-altitude sky. Reuse the cloud texture baked into each island.
// Two noise octaves and a sunward sample replace transparent depth reads.
uniform sampler3D billow : repeat_enable, filter_linear;
uniform float moment;
uniform bool sunset;
uniform bool twilight;
varying vec3 p;

void vertex() {
	p = vec3(VERTEX.xz*vec2(.034,.052),.25)+vec3(-.0058,.0014,.0023)*moment;
}

void fragment() {
	float field = texture(billow,p).r;
	float detail = texture(billow,p*2.881+vec3(.316,.232,.471)).r;
	float light = texture(billow,p+vec3(.043,-.053,.079)).r;
	float fog = .731*field+.269*detail;
	float bank = smoothstep(.447,.596,fog);
	float rim = smoothstep(-.139,.178,field-light);
	vec3 air = sunset ? vec3(.96,.634,.486) : vec3(.171,.487,.887);
	vec3 shade = sunset ? vec3(.489,.298,.431) : vec3(.419,.614,.942);
	vec3 sun = sunset ? vec3(1.27,1.014,.819) : vec3(1.134,1.123,1.09);
	if (twilight) {
		air = vec3(.064,.069,.214);
		shade = vec3(.221,.077,.338);
		sun = vec3(1.34,.659,.352);
	}
	vec3 vapour = mix(shade,sun,rim*.69+.31*smoothstep(.425,.713,fog));
	vec3 haze = mix(air,shade,.316*field);
	vec3 cloud = mix(haze,vapour,bank);
	ALBEDO = OUTPUT_IS_SRGB ? sqrt(cloud) : cloud;
}
