// Cam-driven hinges in the Foundry used to swing in a common plane.
// Rotate each member around its own tangential pin on the parent wheel.
if (part == 340 || part == 341 || part == 344) {
	vec2 hub = pivot.xz + vec2(0., part == 340 ? .0555 : 0.);
	float yaw = atan(hub.x, hub.y);
	float flutter = sin(t * 2.87 + pivot.z * 5.3 + pivot.x * 4.1);
	float delta = .073 * flutter - .171 * windup + .229 * kick;
	if (part == 340) { delta = .087 * flutter - .341 * windup + .448 * kick; }
	if (part == 344) { delta = .039 * breath - .134 * windup + .279 * kick; }
	pose = around_y(yaw) * around_x(delta) * around_y(-yaw);
}
else if (part == 342) {
	// The culture medium rises within a moving vial.
	offset.y += .048 * sin(4.0 * t + pivot.z * 7.0) + windup * .08;
	offset.y += .068 * sin(2.92*t + pivot.z * 3.7 + pivot.x * 4.7) + .049 * windup - .048 * kick;
}
else if (part == 343 || part == 349) {
	float seed = pivot.x * 3.17 + pivot.z * 5.47;
	float u = fract(t * .74 + seed);
	float wave = sin(3.14159 * u);
	float drift = part == 343 ? 1. : -1.;
	float turn = seed + drift * u * 1.41;
	offset += vec3(.049 * sin(turn), drift * (.31 * u + .17 * kick), .043 * cos(turn));
	pose = around_y(turn) * around_z(turn * 2.1) * max(.012, wave * (.81 + .28 * windup));
}
else if (part == 345) {
	// Local aperture is tilted with the barrel, as in CLOCK.
	float close = .084 * breath + .91 * windup - .74 * kick;
	float turn = -.53 * t + .48 * close;
	mat3 gearing = around_z(turn);
	float radius = 1. - .19 * clamp(close,-.49,1.);
	gearing[0] *= radius;
	gearing[1] *= radius;
	pose = around_x(-.38397) * gearing * around_x(.38397);
}
else if (part == 346) {
	offset.z -= .073 * windup + .156 * kick;
	offset.y += .016 * sin(t * 3.26 + pivot.z * 4.1);
}
else if (part == 347) {
	offset.z += .021 * sin(3.1 * t + pivot.x * 4.7) - .028 * kick;
	offset.y += .075 * kick - .019 * windup;
}
else if (part == 348) {
	offset.y += .048 * sin(4. * t - 1.4) + windup * .08;
	float gap = .013 * sin(5.13 * t + pivot.x * 1.84) + .057 * windup - .067 * kick;
	offset.x -= sign(pivot.x) * gap;
	pulse += feedback ? .24 * sin(t * 7.11 + pivot.y * 4.72) : .0;
}
else if (part == 350) {
	// Endless travel between two enclosed ends of the ammunition chute.
	// One pitch is 15 degrees. Elliptic guide radii are 7.42 and 5.8.
	float roll = fract(t * .83 + .12 * sin(2.67 * t)) * .261799;
	pose = around_x(-roll - .173 * kick + .064 * windup);
	pose[1].z *= .78167;
	pose[2].y *= 1.27931;
}
