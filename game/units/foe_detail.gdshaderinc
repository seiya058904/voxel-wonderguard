// Independent secondary movements on the existing enemy draw. Pivots are
// shared with the fracture pose. Keep the compatibility path inexpensive.
if (part == 73) {
	pose = around_y(.34*sin(t*2.74) * (1.-hit)) * around_x(-.24*hit);
} else if (part == 74) {
	float stroke = .5 + .5*cos(stride*2.31+pivot.z*7.);
	offset.y += .094*stroke + .11*action;
	pulse += feedback ? .51*stroke : .0;
} else if (part == 75) {
	pose[1].y = 1. + .26*sin(t*12.3+pivot.x*9.) - .31*hit;
} else if (part == 76) {
	pose = around_y(-1.91*t);
	offset.y += .084*sin(4.31*t);
} else if (part == 77) {
	pose = around_x(.11*cos(stride) - .33*action + .27*hit);
} else if (part == 78) {
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	float u = fract(t*1.17 + 7.13*pivot.x + 2.71*pivot.z);
	offset += vec3(.071*sin(6.*u+pivot.y),.68*u,-.41*u*u);
	pose = around_z(5.*u)*max(.01,sin(u*3.14159));
#else
	pose *= .17;
#endif
} else if (part == 79) {
	pose = around_z(sign(pivot.x)*(.13*sin(4.81*t+pivot.z) - .27*hit)) * around_x(.09*gait);
} else if (part == 80) {
	float hem = smoothstep(.0,.61,length(VERTEX-pivot));
	offset.z -= hem*(.093+.116*sin(stride+VERTEX.x*4.33));
	offset.x += hem*.073*cos(3.41*t+VERTEX.y*6.11);
} else {
	pose[1].y = 1.-.89*smoothstep(.976,.999,cos(t*2.1));
	offset.x += .029*sin(t*2.43);
}
