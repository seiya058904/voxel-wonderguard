// Each linkage uses simulation time and the signed kick of the active port.
// The four primary joints mirror the event-time transforms in sockets.gd.
if (part == 437 || part == 438) {
	float force = (pivot.x > .0) == second ? kick : .11 * kick;
	float pitch = .041 * sin(2.37 * t + sign(pivot.x)) - .41 * windup - .31 * force;
	pose = around_x(pitch);
	offset -= vec3(.0,.079,.13) * force;
	if (part == 438) {
		// The rocket leaves the pack. The remaining rounds sink for reloading.
		float reload = smoothstep(.0,.26,force) * (1. - smoothstep(.49,.97,force));
		offset += pose * vec3(.0,.276,.961) * (.061 * windup + .123 * force - .29 * reload);
		pulse += .57 * force;
	}
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 439 || part == 440) {
	float side = sign(pivot.x);
	pose = around_y(side * (.074 * sin(t * 2.91 + side) + .23 * windup - .27 * kick))
		* around_x(.051 * breath - .16 * windup + .19 * kick);
	if (part == 440) {
		vec3 hinge = vec3(.14 * side,-.11,.37);
		mat3 nip = around_x(.11 * breath - .31 * windup + .57 * kick);
		offset += pose * (hinge - nip * hinge);
		pose *= nip;
	}
#endif
} else if (part == 441 || part == 442) {
	// The ramp swings about its own sill while the deck banks as one piece.
	vec3 deck = vec3(.0,1.55,.0);
	mat3 hover = around_z(.033 * sin(1.81 * t) + .041 * kick)
		* around_x(.037 * breath - .071 * windup + .089 * kick);
	offset += hover * (pivot - deck) - (pivot - deck);
	offset += vec3(.0, .112 * sin(2.63 * t) + .11 * windup - .081 * kick, -.14 * kick);
	pose = hover;
	if (part == 442) {
		pose *= around_x(.097 * breath + .41 * windup + .29 * kick);
	}
} else if (part == 443) {
	float phase = pivot.x * 4.1 + pivot.z * 3.7;
	float bank = .21 * sin(4.17 * t + phase) - .33 * windup + .47 * kick;
	mat3 orbit = around_y(.87 * t + .19 * windup + .33 * kick);
	offset += orbit * (pivot * vec3(1. - .16 * windup + .11 * kick,1.,1. - .16 * windup + .11 * kick)) - pivot;
	offset.y += .17 * sin(2.21*t + phase) + .29 * windup - .13 * kick;
	pose = orbit * around_x(.041 * breath - .13 * kick) * around_z(bank);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 444) {
	float rise = fract(t * 1.24 + pivot.x * 3.7 + pivot.z * 1.9);
	offset.y += .87 * rise;
	pose *= .041 + .93 * sin(rise * 3.14159);
	pulse += .67 * windup;
#endif
} else if (part == 445) {
	// Weight transfer hinges at the toe plate. Keep every foot planted.
	float k = smoothstep(.14, .84, VERTEX.y);
	float load = .031 * sin(t * 3.14 + pivot.x * 4.1 + pivot.z * 3.71);
	offset *= k;
	offset.x += (load + .091 * windup + .086 * kick) * sign(pivot.x) * (k - k*k);
	offset.y -= (.037 * windup + .041 * kick - .51 * load) * k;
} else if (part == 446 || part == 447) {
	float force = (pivot.x == .0 || (pivot.x > .0) == second) ? kick : .17 * kick;
	offset.z += .077 * windup - .27 * force;
	offset.y -= .041 * force;
	if (part == 447) {
		float side = sign(VERTEX.y - pivot.y);
		offset.y += side * (.011 * breath + .077 * windup + .061 * force);
		offset.z += .023 * sin(t * 5.1) - .081 * windup;
		pulse += feedback ? .71 * windup + .91 * force : .0;
	}
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 448) {
	pose = around_y(.37 * sin(2.7 * t) * (1. - max(windup,kick)))
		* around_x(.061 * breath - .11 * windup + .11 * kick);
#endif
} else if (part == 449 || (part == 450 && pivot.y > 1.25)) {
	float force = (pivot.x == .0 || (pivot.x > .0) == second) ? kick : .17 * kick;
	pose = around_x(.031 * breath - .137 * windup - .071 * force);
	// The high sleeve runs on a short buffer behind the lip. Compress it
	// after the shell clears, and keep the mouth ahead of the outer tube.
	float load_round = part == 450 ? .215 * smoothstep(.04,.42,force) * (1. - smoothstep(.51,1.,force)) : .0;
	offset += pose * vec3(.0,.559193,.829038) * (.047 * windup - .279 * force - load_round);
} else {
	// The ram extends in the direction of the shot as the breech tilts.
	pose[1].y = 1. + .029 * breath + .137 * windup - .151 * kick;
	offset.z -= .061 * kick;
}
