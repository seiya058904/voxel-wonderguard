// Frost wyrm. The collar ends at the skull hinge (0,39,2) in art steps.
// Vertebrae follow the same heave with increasing weight. The mouth crystal
// first scales around its centre, then moves with the head as in Sockets.tower.
if (part >= 451 && part <= 454) {
	float pitch = .052 * breath - .114 * windup + .086 * kick;
	float yaw = .083 * sin(t * 1.67) * (1. - max(windup, kick));
	vec3 heave = vec3(.034 * sin(t * 2.47), .057 * breath + .078 * windup - .071 * kick,
		.029 * sin(t * 1.71) - .118 * windup + .114 * kick);
	if (part == 451) {
		float lift = smoothstep(.91, 1.94, pivot.y);
		offset += heave * lift;
		pose = around_y(yaw * lift) * around_x(pitch * lift);
	} else {
		offset += heave;
		pose = around_y(yaw) * around_x(pitch);
		if (part == 453) {
			pose *= around_x(.097 + .053 * breath + .184 * windup + .203 * kick - .017 * sin(t*5.03));
		} else if (part == 454) {
			offset += (pose - mat3(1.)) * (pivot - vec3(.0, 1.95, .10));
			pose *= 1. + .064 * breath + .23 * windup - .19 * kick;
			pulse += feedback ? .81 * windup + 1.63 * kick : .0;
		}
	}
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 455) {
	pose = around_z(sign(pivot.x) * (.046 * breath - .089 * windup + .051 * kick));
} else if (part == 456) {
	float phase = fract(.57 * t + .73 * pivot.x + 1.37 * pivot.z);
	pose = around_y(t * 1.83) * max(.01, sin(phase * 3.14159));
	offset.y += .46 * phase + .17 * windup;
#endif
} else {
	// The vortex and manta heave on different beats. Interpolate only the
	// filaments between them, so the rays always start on the horizon.
	float pitch = .054 * sin(t * 2.47) - .081 * windup + .073 * kick;
	mat3 bank = around_x(pitch) * around_z(.071 * breath + .137 * kick);
	float flight = .107 * breath + .166 * windup - .118 * kick;
	float horizon = .043 * breath + .057 * windup - .067 * kick;
	if (part <= 459) {
		pose = bank;
		offset.y += flight;
		if (part == 458) {
			float span = smoothstep(.29, 1.34, abs(VERTEX.x));
			float lag = 1. - smoothstep(-.41,.44,VERTEX.z);
			float wave = .32 * sin(3.21 * t - 1.79 * span + .84 - .57*lag) + .29 * windup - .26 * kick;
			pose *= around_z(sign(pivot.x) * wave * span);
			offset += (bank - mat3(1.)) * (pivot - vec3(.0, 1.61, .0));
		} else if (part == 459) {
			float u = smoothstep(.41, 1.91, -VERTEX.z);
			float phase = t * 3.24 - 4.11 * u;
			offset += vec3(.187 * sin(phase) - .164 * kick, .127 * cos(phase) + .23 * windup, .0) * u;
			pulse += feedback ? .17 * cos(phase) + .51 * kick : .0;
		}
	} else if (part == 460) {
		float u = smoothstep(.77, 1.41, VERTEX.y);
		offset.y += mix(horizon, flight, u);
		offset += (bank - mat3(1.)) * (VERTEX - vec3(.0, 1.61, .0)) * u;
		pulse += feedback ? .31 * sin(11. * t - 12. * VERTEX.y) + .61 * windup : .0;
	} else {
		offset.y += horizon;
		if (part == 461) {
			// HORIZON uses a continuous radial normal across the stepped shell.
			NORMAL = normalize(VERTEX - pivot);
			pose *= 1. + .071 * breath + .22 * windup - .11 * kick;
			pulse += feedback ? .71 * windup + 1.21 * kick : .0;
		} else {
			float tilt = .11 + .073 * breath - .11 * windup + .11 * kick;
			float speed = part == 462 ? 1.97 : (part == 463 ? -.61 : -1.41);
			pose = around_z(tilt) * around_x(.117) * around_y(speed * t + .61 * windup + 1.13 * kick);
			pose *= 1. + .024 * breath - .13 * windup + .11 * kick;
			pulse += feedback ? .47 * windup + .81 * kick : .0;
		}
	}
}
