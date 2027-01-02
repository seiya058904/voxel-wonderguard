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
	// Orthographic low-angle views used to clip this plane at the far
	// distance, leaving a sharp horizontal line through the sky.
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(VERTEX,1.);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	POSITION.z=-.99996*POSITION.w;
#else
	POSITION.z=.00002*POSITION.w;
#endif
	p = vec3(VERTEX.xz*vec2(.032,.043),.25)+vec3(-.0058,.0014,.0023)*moment;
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
	vec2 uv=SCREEN_UV;
	if (sunset) {
		vec2 ray=(uv-vec2(.737,.132))*vec2(1.778,1.);
		float radius=length(ray);
		vec3 pink=mix(vec3(.609,.182,.207),vec3(.977,.552,.216),smoothstep(.0,.379,uv.y));
		pink+=vec3(1.,.49,.109)*exp(-5.94*radius);
		vec3 orb=vec3(1.87,1.42,.786);
		pink=mix(pink,orb,1.-smoothstep(.106,.109,radius));
		cloud=mix(pink,cloud,.136*bank+.864*smoothstep(.156,.526,uv.y+.134*(fog-.51)));
	} else {
		float high=1.-smoothstep(.034,.473,uv.y);
		vec3 sky=mix(vec3(.194,.436,.991),vec3(.045,.154,.559),high);
		cloud=mix(cloud,sky,.57*high);
	}
	ALBEDO = OUTPUT_IS_SRGB ? sqrt(max(cloud,vec3(.0))) : cloud;
}
