// Rigid sockets, then secondary motion. Keep launch transforms
// in lockstep with Sockets.tower. Simulation time also drives the guide.
if (part >= 430 && part <= 436) {
	// The hammer and the roller on its lever share the axle. Compression
	// peaks at impact, then the cam resets while the projectile is airborne.
	if (part == 430) {
		pose = around_x(.042 * breath - .31 * windup + .594 * smoothstep(.0, .94, kick));
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	} else if (part == 431) {
		pose = around_x((pivot.x > 0. ? 1. : -1.) * (1.72 * t + 1.08 * kick));
	} else if (part == 432) {
		float fire = .12 * sin(5.7 * t + pivot.x * 18.) + .16 * sin(7.4 * t + pivot.y * 7.);
		pose[1].y = .95 + fire + .37 * windup + .56 * kick;
		pulse += fire + .58 * kick;
#endif
	} else if (part == 433) {
		offset.y += .032 * sin(10. * t) + .14 * windup - .28 * kick;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	} else if (part == 434) {
		float cycle = fract(t * .67 + pivot.x * 2.1 + pivot.z * .97);
		offset.y += .42 * cycle;
		pose = around_y(2.93 * t) * max(.01,sin(3.14159 * cycle));
		pulse += .28 * windup + .39 * kick;
	} else if (part == 435) {
		pose = around_x(.052 * sin(t * 2.3) + .24 * windup - .08 * kick);
	} else {
		pose = around_z(.087 * sin(t * 6.5) - .88 * windup + .79 * kick);
#endif
	}
}
if (part >= 437 && part <= 450) {
	#include "res://units/siege_motion.gdshaderinc"
}
if (part >= 451 && part <= 464) {
	#include "res://units/celestial_motion.gdshaderinc"
}
if (part >= 465 && part <= 474) {
	float side = sign(pivot.x);
	if (part == 465) {
		pose = around_y(.34 * t + .14 * windup);
		pulse += .23 * sin(4.1 * t);
	} else if (part == 466 || part == 467) {
		// Precession of the two intersecting orbital planes.
		float tilt = part == 466 ? .32 : -.69;
		pose = around_z(tilt + .17 * sin(t * .75) - .22 * kick) * around_y(t * (part == 466 ? .99 : -1.52) + .74 * windup);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	} else if (part == 468) {
		pose = around_z(side * (.13 * sin(1.7 * t) + .27 * kick - .18 * windup));
	} else if (part == 469) {
		pose = around_z(side * (.024 * breath + .08 * windup + .22 * kick));
	} else if (part == 470) {
		float phase = fract(t * .72 + pivot.x * 4.11 + pivot.z * 7.32);
		pose *= max(.02, sin(phase * 3.14159));
		offset.y += .19 * phase;
	} else if (part == 471) {
		pose = around_z(-.72 * t - .63 * windup + 1.24 * kick);
#endif
	} else if (part == 472) {
		vec2 radial = normalize(vec2(pivot.x, pivot.y - 1.15));
		offset.xy += radial * (.012 * breath - .053 * windup + .082 * kick);
		offset.z += .045 * windup - .069 * kick;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	} else if (part == 473) {
		pose = around_z(side * (.04 * breath + .19 * windup - .17 * kick));
		offset.y += .034 * sin(2.9*t) + .091 * windup;
	} else {
		pose = around_z(.48 * t + .26 * windup - .65 * kick);
#endif
	}
} else if (part == 351) {
	// A heavy, elevated barrel lifts before the recoil drives it into the cradle.
	pose = around_x(.035 * breath - .16 * windup - .084 * kick);
	offset -= vec3(0., .137, .179) * kick;
} else if (part == 352) {
	float force = ((pivot.x > 0.) == second || pivot.x == 0.) ? kick : .09 * kick;
	offset.z += .041 * windup - .216 * force;
	offset.y -= .035 * force;
} else if (part == 353 || part == 362 || part == 378 || part == 381 || part == 382) {
	float speed = part == 353 ? 5.7 : (part == 362 ? 3.7 : .66);
	pose = around_z(t * speed + .41 * windup + .92 * kick);
	// The two inclined lenses spin about the barrel, not the global Z axis.
	if (part == 381 || part == 382) {
		float pitch = part == 381 ? .20943951 : .54105207;
		pose = around_x(-pitch) * pose * around_x(pitch);
	} else {
		offset.z -= part == 353 ? .22 * kick - .095 * windup : .064 * kick;
	}
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 354) {
	offset.y += .037 * sin(t * 4.7 + pivot.z * 6.1) + .146 * windup - .16 * kick;
#endif
} else if (part == 355) {
	float beat = t * 19.7 + pivot.y * 3.7;
	pose = around_z(sign(pivot.x) * (.43 * sin(beat) + .24 * windup - .42 * kick));
	pose *= around_y(sign(pivot.x) * (.29 * cos(beat) + .11 * kick));
}
if (part == 356 || part == 375) {
	float twitch = sin(t * 3.3 + pivot.x * 4.) * (part == 356 ? .19 : .078);
	pose = around_z(sign(pivot.x) * (twitch + .14 * windup - .23 * kick));
	pose *= around_x(.081 * breath - .13 * windup + .28 * kick);
} else if (part == 357) {
	float azimuth = atan(pivot.x, pivot.z);
	pose = around_y(azimuth) * around_x(.103 * breath - .31 * windup + .49 * kick) * around_y(-azimuth);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 358) {
	offset.y += .061 * breath + .113 * windup + .091 * kick;
	pose = around_y(1.6 * t + .63 * kick);
#endif
} else if ((part >= 359 && part <= 361) || (part >= 386 && part <= 388) || part == 392 || (part >= 524 && part <= 527)) {
	// Both engines ride the same heave as the hull, rudder and wing pins.
	offset += vec3(0., .096 * sin(t * 3.7) + .093 * windup, .036 * cos(t * 3.7) - .154 * kick);
	if (part == 360) {
		pose = around_z(sign(pivot.x) * (.18 * cos(t * 4.9) + .16 * windup - .36 * kick));
	} else if (part == 361) {
		pose = around_x(.19 * cos(t * 3.7) + .21 * kick);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	} else if (part == 527) {
		float wake = 3.13*t + 1.17*sign(pivot.x);
		offset += vec3(.06*sin(wake),.118*cos(wake),.17*sin(wake));
	} else if (part == 524) {
		float flight = fract(t * .87 + pivot.z * 3.4 + pivot.x * 7.);
		float jet = sin(3.141593 * flight);
		offset += vec3(sign(pivot.x) * .28 * flight, .34 * jet - .19*flight, .16 * flight);
		pose *= (.16 + .89 * jet);
	} else if (part == 525) {
		pose = around_x(.27*sin(t*3.7-.91) + .68*kick) * around_z(.14*cos(t*3.09+pivot.x));
	} else if (part == 526) {
		float span = max(.0,VERTEX.x - pivot.x);
		offset.z += span * (.27*sin(6.*t-9.*span) + .22 * kick);
		offset.y += span * .14*cos(4.*t-8.*span);
#endif
	} else if (part == 386) {
		float thrust = .81 + .14 * sin(t * 17. + pivot.x * 7.) + .41 * windup + .52 * kick;
		pose[2].z = thrust;
		pulse += feedback ? .23 * thrust : .0;
	} else if (part == 387) {
		float speed = pivot.x == 0. ? .63 : sign(pivot.x) * 5.6;
		pose = around_z(speed * t + .74 * windup + 1.23 * kick);
	} else if (part == 388) {
		pose[1].y = 1. - .86 * smoothstep(.976, .998, cos(t * 1.71 + 1.2));
	} else if (part == 392) {
		// Roll the shutters out of the optical axis before the beam fires.
		float open_lens = max(smoothstep(.02, .68, windup), smoothstep(.04, .51, kick));
		float lift = sign(pivot.x) * (.19 + .073 * breath + .87 * open_lens);
		pose = around_y(lift) * around_z(.41 * lift);
		offset.x += .061 * lift;
	}
} else if (part == 363) {
	pose = around_z(.18 * sin(3.3 * t + pivot.x * 4.8) - .41 * kick);
	pose *= around_x(.11 * sin(t * 2.71 + pivot.z * 4.9) + .19 * windup);
} else if (part == 364) {
	float seed = pivot.x * 4.3 + pivot.z * 7.1;
	float phase = fract(.58 * t + seed);
	float turn = phase * 5. + seed;
	offset += vec3(.08 * cos(turn), .46 * phase + .11 * kick, .08 * sin(turn));
	pose = around_y(turn) * around_z(turn * 1.69) * max(.01, sin(3.14159 * phase));
} else if (part == 365 || part == 366) {
	pose = around_x((part == 365 ? -1. : 1.) * (.087 * breath + .39 * windup - .26 * kick));
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 367) {
	float press = smoothstep(.57, .97, sin(t * 7.4 + pivot.x * 10.));
	pose = around_x(.19 * press + .09 * kick);
}
if (part >= 408 && part <= 419) {
	// Instrument linkages are secondary to the existing muzzle joints.
	if (part == 408) {
		float press = smoothstep(.1,.93,sin(7.2*t+11.*pivot.x));
		offset.y += .018*breath-.082*press+.038*windup-.114*kick;
	} else if (part == 409) {
		// The lower lug stays on the plinth. The top compresses under recoil.
		pose[1].y = 1.+.028*breath+.11*windup-.19*kick;
	} else if (part == 410) {
		pose = around_z(.73+.24*sin(t*4.)-1.49*windup-2.07*kick);
	} else if (part == 411) {
		offset.y += .057*sin(4.9*t+12.*pivot.x)+.074*windup-.081*kick;
	} else if (part == 412) {
		offset.x += .35*sin(3.8*t)+.084*kick;
		pose = around_z(.25*sin(3.8*t)-.57*kick);
	} else if (part == 413) {
		offset.z += .029*sin(t*15.2+pivot.x*3.)+.129*kick-.053*windup;
		pulse += feedback ? .29*breath+.42*kick : .0;
	} else if (part == 414) {
		pose = around_z(.35*sin(3.7*t))*around_x(.19*sin(t*7.4)-.37*windup+.76*kick);
	} else if (part == 415) {
		pose = around_z(sign(pivot.x)*(.071*breath+.32*windup-.21*kick));
		offset.y += .067*sin(t*3.2+pivot.x*7.)+.147*windup;
	} else if (part == 416) {
		pose = around_y(.57*t+.67*windup+1.41*kick);
		offset.y += .076*breath;
	} else if (part == 417) {
		pose = around_y(-.34*t-.29*windup-.68*kick);
	} else if (part == 418) {
		pose = around_y(.78*t+.91*windup+.21*kick)*around_z(.31*breath+.87*kick);
	} else {
		pose = around_z(.089*sin(2.4*t+pivot.x*3.)+sign(pivot.x)*(.21*windup-.33*kick));
	}
#endif
} else if (part == 368) {
	// The string ends stay on the bridge.
	float span = clamp(1. - abs(VERTEX.y - pivot.y) * 1.5, 0., 1.);
	offset.x += span * (.009 + .057 * kick) * sin(t * 44. + 21.7 * pivot.x);
} else if (part == 369) {
	float pull = .18*breath+.25*windup-.32*kick;
	offset.x += pivot.x * pull*.53;
	pose = around_z(-pivot.x*.91*pull);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 370) {
	pose = around_y(-1.41 * t - .79 * kick);
#endif
} else if (part == 371) {
	pose = around_x(.089 * breath - .47 * windup + .71 * kick);
} else if (part == 372) {
	pose = around_z(sign(pivot.x) * (.09 * breath + .31 * windup - .27 * kick));
	offset.y += .069 * sin(t * 3.4 + pivot.x * 6.3) + .17 * windup;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 373) {
	pose = around_x(1.18 * t + .76 * kick);
#endif
} else if (part == 374) {
	float energy = 1. + .054 * breath + .14 * windup - .083 * kick;
	pose = mat3(energy);
	offset.y += .065 * sin(t * 2.72) + .053 * windup;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 528) {
	float lengthwise = length(VERTEX-pivot);
	float beat = 3.37*t - lengthwise*5.41 + 2.19*pivot.x;
	offset.y += lengthwise * (.15*sin(beat) + .19*kick);
	offset.z += lengthwise * .11*cos(beat);
} else if (part == 529) {
	float turn = atan(pivot.x-.135,pivot.z-.575);
	float open = .064*breath - .26*windup + .41*kick;
	pose = around_y(turn) * around_x(open) * around_y(-turn);
} else if (part == 376 || part == 377) {
	pose = around_z((part == 376 ? 1. : -1.) * (.064 * breath + .19 * windup - .39 * kick));
#endif
} else if (part == 379) {
	offset.x += sign(pivot.x) * (.049 * breath + .166 * windup + .062 * kick);
	pose = around_y(sign(pivot.x) * (.24 * windup - .15 * kick));
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 380) {
	pose[1].y = 1. - .87 * smoothstep(.976, .998, cos(t * 1.71 + 1.2));
} else if (part == 383) {
	pose = around_z(.064 * sin(5.3 * t) + .14 * windup - .26 * kick);
	pose *= around_x(.054 * breath - .16 * windup + .34 * kick);
} else if (part == 384) {
	pose = around_z(.078 * sin(2.3 * t) - .14 * kick);
	offset.y += .055 * breath + .083 * windup - .096 * kick;
#endif
} else if (part == 385) {
	// Whale ballista. Hold the stock, flex the limbs, and keep the string
	// pulled back at the exact nock on the harpoon (joint 52).
	vec3 span = VERTEX - pivot;
	float flex = .42 * smoothstep(.04, .41, abs(span.x));
	float nock = 1. - smoothstep(.03, .36, length(span));
	float draw_back = windup * .239 + .37 * sin(3.14159 * kick) - .084 * kick;
	offset -= vec3(.0, .306, 1.) * (flex + nock) * draw_back;
} else if (part == 389 || part == 390) {
	// The brass hooks counter-turn on the same pins. The two long points
	// cross in separate depth planes at full cut.
	float side = sign(pivot.x);
	float cut = smoothstep(.02, .59, kick);
	float latch = part == 390 ? .61 * windup - .53 * cut : .0;
	float shear = .039 * breath + .23 * windup - .28 * cut;
	pose = around_z(shear - latch) * around_y(side * (.21 * windup - .13 * cut + latch));
	offset.x += side * (.018 * breath + .18 * windup - .187 * cut);
	offset.y += .041 * breath + .067 * windup;
	offset.z += side * .14 * cut;
	pulse += feedback ? .51 * windup + .84 * cut : .0;
} else if (part == 391) {
	// Keep the two animated Z ports in sync with Sockets.tower.
	pose[0].x = 1. + .29 * windup + .45 * kick;
	pose[2].z = 1. + .16 * windup + .47 * kick;
	offset.y += .044 * breath + .067 * windup;
	pulse += feedback ? .61 * windup + 1.12 * kick : .0;
} else if (part == 393) {
	// The hinge positions are planar. Their unused Z records the rotor height.
	vec3 hub = vec3(.0, pivot.z, .0);
	pivot.z = .0;
	float cut = smoothstep(.02, .56, kick);
	mat3 rotor = around_y(-.24 + .17 * breath) * around_x(-.16) * around_z(.51 * t - .34 * windup + .51 * cut);
	pose = rotor * around_z(-.27 * windup + .21 * cut);
	offset += (rotor * (1. + .13 * windup - .12 * cut) - mat3(1.)) * (pivot - hub);
	offset.y += .041 * breath + .067 * windup;
} else if (part == 394) {
	float cut = smoothstep(.02, .57, kick);
	pose = around_z(sign(pivot.z) * (.024 * breath - .179 * windup + .107 * cut));
	offset.y += .041 * breath + .067 * windup;
	pulse += feedback ? .67 * windup + .91 * cut : .0;
} else if (part == 395) {
	float aim = 1. - max(windup, smoothstep(.02, .58, kick));
	pose = around_y(aim * (.43 + .21 * breath)) * around_x(.13 * windup - .077 * kick);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 396) {
	pose = around_y(4.16 * t + .63 * windup + 1.47 * kick);
} else if (part == 397) {
	offset.y += .019 * breath + .041 * windup - .067 * kick;
	pose = around_y(.64 * t + kick);
	pulse += feedback ? .41 * sin(27. * t) + 1.21 * kick : .0;
} else if (part == 398) {
	float side = sign(pivot.x);
	pose = around_z(side * (.077 * breath - .33 * windup + .51 * kick));
	pose *= around_x(.17 * windup - .25 * kick);
} else if (part == 399) {
	float drift = t * 2.41 + pivot.x * 3.71;
	offset.y += .084 * sin(drift) + .091 * windup;
	pose = around_x(.18 * cos(drift) - .23 * kick);
	pose *= around_y(.21 * sin(drift) + .34 * kick);
} else if (part == 400) {
	float phase = fract(.77 * t + 2.31 * pivot.z);
	offset += vec3(.064 * sin(t * 4.1), -.33 * phase, .18 * kick);
	pose = mat3(max(.01, sin(3.14159 * phase)));
#endif
} else if (part == 401) {
	// The string spans a gold COWL and the single or twin LANCER carriage.
	float side = sign(pivot.x);
	vec3 arm = (around_y(side * (.24 * windup - .15 * kick)) - mat3(1.)) * (VERTEX - pivot);
	arm.x += side * (.049 * breath + .166 * windup + .062 * kick);
	float force = abs(pivot.x) < .13 || (pivot.x > 0.) == second ? kick : .09 * kick;
	vec3 nock = vec3(.0, -.035 * force, .041 * windup - .216 * force);
	offset += mix(nock, arm, smoothstep(.19, .91, abs(VERTEX.x)));
} else if (part == 402) {
	pose = around_y(-angle + .13 * breath - .18 * windup + .24 * kick);
	offset.y = .027 * breath + .031 * windup + .014 * kick;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
}
if (part == 403 || part == 407) {
	float sway = sin(t * 2.41 + pivot.x * 3.27 + pivot.y * 2.71);
	pose = around_z(.13 * sway + .14 * windup - .34 * kick);
	pose *= around_x(.11 * breath + .24 * kick);
} else if (part == 404) {
	pose = around_y(.11 * breath - .21 * windup + .17 * kick);
	offset.y += .021 * breath + .041 * windup - .036 * kick;
	pulse += feedback ? .71 * windup + .91 * kick : .0;
} else if (part == 405) {
	pose = around_z(.074 * breath + .21 * windup - .19 * kick);
	pose *= around_x(.083 * sin(2.91 * t + 1.71 * pivot.x) + .21 * windup - .37 * kick);
	pose *= 1. + .054 * breath + .114 * windup + .091 * kick;
#endif
} else if (part == 406) {
	float drip = fract(.54 * t + 1.24 * pivot.x + 2.37 * pivot.z);
	offset.y -= .16 * drip * drip + .21 * kick;
	pose = mat3(smoothstep(.0, .28, drip) * (1. - smoothstep(.71, 1., drip)) + .01);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 420 || part == 421) {
	// Both the petal skirt and spinning crystal are suspended from the calyx.
	pose = around_z(.113 * sin(2.74 * t + pivot.x * 3.1) + .21 * windup - .29 * kick)
		* around_x(.047 * breath - .13 * windup + .23 * kick);
	if (part == 421) {
		pose *= around_y(1.21 * t + .72 * kick);
		pulse += feedback ? .39 * windup + .69 * kick : .0;
	}
} else if (part == 422) {
	float note = sin(t * 4.7 + pivot.x * 13.1 - pivot.y * 4.7);
	pose = around_x(.19 * note + .26 * windup - .41 * kick) * around_z(.077 * note);
} else if (part == 423 || part == 424) {
	pose = around_z(.091 * sin(2.71 * t + pivot.x) - .12 * windup + .19 * kick)
		* around_x(.047 * breath + .09 * windup - .17 * kick)
		* around_y(.13 * sin(1.7 * t) + .31 * windup - .41 * kick);
	if (part == 424) {
		float length_from_bell = max(.0, pivot.y - VERTEX.y - 1.03);
		offset += pose * vec3(length_from_bell * (.19 * breath + .27 * kick), .0,
			length_from_bell * (.2 * sin(3.1 * t) - .23 * windup));
	}
} else if (part == 425) {
	float phase = pivot.x * 7. + pivot.y * 4.7;
	offset += vec3(.14 * cos(2.4 * t + phase), .13 * sin(3.3 * t + phase) + .091 * windup,
		.12 * sin(2.4 * t + phase) + .22 * kick);
	pose = around_y(.57 * sin(t * 4.7 + phase)) * around_z(.19 * sin(t * 21. + phase));
	pulse += .57 + .56 * sin(t * 4.1 + phase);
#endif
} else if (part == 426) {
	float force = ((pivot.x > 0.) == second || pivot.x == 0.) ? kick : .09 * kick;
	pose = around_z(t * 2.1 + .81 * windup + 1.4 * force);
	offset.z += .041 * windup - .216 * force;
	offset.y -= .035 * force;
} else if (part == 427) {
	pose[1].y = 1. + .019 * breath + .12 * windup - .26 * kick;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
} else if (part == 428) {
	pose = around_x(-.54105207) * around_z(-.17 * t - .23 * windup - .29 * kick) * around_x(.54105207);
} else if (part == 429) {
	pose[2].z = 1. + .046 * breath - .17 * windup + .23 * kick;
	offset.y += .027 * sin(4.1 * t) + .043 * windup;
#endif
}
