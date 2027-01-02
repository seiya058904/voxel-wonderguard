shader_type spatial;
render_mode unshaded, world_vertex_coords, blend_add, cull_disabled, depth_draw_never, fog_disabled;
uniform float moment;
varying vec3 at;
void vertex() { at=VERTEX; }
void fragment() {
	float span=1.-smoothstep(.091,.5,abs(UV.x-.5));
	span*=smoothstep(.02,.284,UV.y)*(1.-smoothstep(.319,.986,UV.y));
	float pane=.644+.271*cos(.439*moment+at.x*1.179)+.083*cos(11.78*UV.x);
	ALBEDO=vec3(1.113,.784,.389);
	ALPHA=.247*span*pane;
}
