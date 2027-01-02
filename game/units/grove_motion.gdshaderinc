// Coils maintain their cross-section through a shared hinge. The head and
// the forked tongue follow the crest instead of floating above it.
if (part == 518) {
	float cycle = 3.81*t;
	pose = around_y(.139*cos(cycle)-.043*windup);
	pose *= around_x(.067*sin(cycle)+.039*windup-.066*kick);
	pose *= around_z(.081*cos(cycle-.81));
} else if (part == 519) {
	float cycle = 3.81*t;
	pose = around_y(cycle);
	offset.y += .014*sin(2.*cycle+pivot.x) + .024*windup;
	pulse += .14*windup + .09*kick;
} else if (part == 512) {
	float flow = fract(1.18*t + pivot.x*7.3 + pivot.z*1.67);
	offset.y -= .25*flow*flow;
	offset.z += .14*flow;
	pose *= .93*sin(flow*3.14159);
	pose[1].y *= 1.+flow*2.2;
	pulse += .37*windup + .21*flow;
}
else if (part == 516) {
	pose = around_z(sign(pivot.x)*(.66*t+windup-.46*kick));
	offset.y += .071*sin(3.16*t+pivot.x);
}
else if (part <= 112 || part == 514) {
	vec3 brace = vec3(0., .77, .69);
	mat3 heave = around_x(.042 * sin(t * 2.07) - .19 * windup + .13 * kick);
	heave *= around_y(.084 * cos(t * 1.77));
	offset += heave * (pivot - brace) - (pivot - brace);
	if (part == 111) { pose[1].y -= .83 * smoothstep(.983, .998, cos(1.52 * t + 1.67)); }
	if (part == 112) {
		pose = around_x(.17 * sin(t * 2.47 + pivot.x * 7.33) - .36 * kick);
		pose *= around_z(.088 * cos(t * 3.41 + pivot.x * 9.7));
	}
	if (part == 514 || part == 112) {
		vec3 hinge = vec3(.03,.99,.98);
		mat3 bite = around_x(.047+.038*sin(2.07*t+.4)+.06*windup+.18*kick);
		offset += heave * (bite*(pivot-hinge)-(pivot-hinge));
		pose = bite * pose;
	}
	pose = heave * pose;
}
else if (part <= 116 || part == 515) {
	float rise = smoothstep(.84, 1.83, pivot.y);
	float uncoil = sin(2.46 * t - 1.6 * min(1.83, pivot.y));
	mat3 coil = around_x(rise * (.077 * uncoil - .13 * windup + .195 * kick));
	coil *= around_z(rise * .096 * sin(2.11 * t));
	vec3 hinge = vec3(0., 1.26, -.16);
	offset += coil * (pivot - hinge) - (pivot - hinge);
	offset.y += rise * (.038 * breath + .072 * windup - .083 * kick);
	if (part == 115) { pose[1].y -= .77 * smoothstep(.971, .995, cos(1.79 * t + 1.17)); }
	if (part == 116) {
		pose[2].z = .36 + .72 * smoothstep(-.6, .52, sin(t * 4.63)) + .57 * windup;
		pose = around_y(.19 * sin(t * 13.68) + .14 * kick) * pose;
	}
	if (part == 515) {
		pose = around_x(.061+.041*sin(2.46*t)+.17*windup+.06*kick);
	}
	pose = coil * pose;
}
else if (part == 117) {
	offset.y += .047 * sin(t * 3.18) + .071 * windup - .052 * kick;
	offset.z += .12 * kick;
	pose = around_y(t * 1.7) * around_z(.72 * t);
	pose *= 1. + .14 * windup + .25 * kick + .043 * breath;
	pulse += feedback ? .41 * sin(t * 5.47) + .6 * windup : .0;
}
else if (part == 118) {
	float crest = sin(3.68 * t + pivot.x * 6.11 + pivot.z * 5.41);
	offset.y += .039 * crest + .19 * kick;
	pose[1].y += .31 * crest + .63 * kick;
}
else if (part == 119) {
	pose = around_x(.11 * cos(3.41 * t + pivot.z * 6.7) + .21 * kick);
	pose *= around_z(.11 * sin(3.06 * t + pivot.x * 5.4));
}

else if (part == 120) {
	float a = atan(pivot.x, pivot.z);
	float spread = .08 * sin(2.61 * t + a) + .27 * kick - .19 * windup;
	pose = around_y(a) * around_x(spread) * around_y(-a);
	offset.y *= .56;
}
else if (part <= 122 || (part == 129 && pivot.y > 1.84)) {
	vec3 neck = vec3(.0, 1.83, .0);
	mat3 nod = around_x(.056 * breath - .13 * windup + .21 * kick) * around_y(.14 * cos(t * 1.63));
	offset += nod * (pivot - neck) - (pivot - neck);
	if (part == 121 && pivot.y < 1.6) {
		// The scarf pins the first cut. Each ring of the throat follows
		// progressively more of the skull's turn without a sliding seam.
		float weight = smoothstep(1.53, 1.95, VERTEX.y);
		offset -= (1. - weight) * (nod * (VERTEX - neck) - (VERTEX - neck));
	}
	if (part == 122) { pose[1].y -= .92 * smoothstep(.977, .996, cos(1.87 * t + .84)); }
	if (part == 129) { pose = around_x(.17 * sin(t * 3.61 + pivot.x * 7.67) - .21 * kick); }
	pose = nod * pose;
}
else if (part == 123) {
	if (pivot.y < 1.1) {
		pose = around_x(.105 * sin(2.13*t + .36) + .17 * windup - .29 * kick);
	} else {
		float fold = smoothstep(.04,.41,length(VERTEX - pivot));
		float flap = .14 * breath - .22 * windup + .33 * kick;
		pose = around_z(sign(pivot.x)*flap*fold);
		pose *= around_x((.091*sin(2.71*t)-.16*kick)*fold);
	}
}
else if (part == 124) {
	float distance_back = max(.0, pivot.z - VERTEX.z);
	float gust = 4.81 * t - 5.73 * distance_back + pivot.y * 9.16;
	offset.x += distance_back * .11 * cos(gust * .83);
	offset.y += distance_back * (.16 * sin(gust) + .31 * kick);
}
else if (part <= 128) {
	float release = .16 * kick - .183 * windup - .141 * sin(kick * 3.14159);
	float advance = .047 * kick - .027 * windup;
	float anchor = part == 125 ? 1. : .0;
	if (part == 127) { anchor = clamp(abs(VERTEX.y - 1.368) / max(.05, abs(pivot.y - 1.368)), .0, 1.); }
	if (part == 126 || (part == 125 && pivot.z < .4)) {
		float w = smoothstep(.0, .24, length(VERTEX - pivot));
		offset.z += w * mix(release, advance, anchor);
	} else { offset.z += mix(release, advance, anchor); }
}
else if (part == 129) {
	pose = around_z(.066 * sin(t * 3.09 + pivot.x * 6.41));
	pose *= around_x(.105 * breath + .24 * kick - .12 * windup);
}

else if (part <= 132) {
	vec3 head = vec3(0., 1.39, .23);
	mat3 nod = around_x(.051 * sin(1.83 * t) - .16 * windup + .21 * kick) * around_y(.11 * sin(2.27 * t));
	offset += nod * (pivot - head) - (pivot - head);
	if (part == 131) { pose[1].y -= .87 * smoothstep(.982, .997, cos(t * 1.41 + .71)); }
	if (part == 132) {
		pose = around_z(.089 * sin(3.86 * t + pivot.x * 13.73));
		pose *= around_x(.16 * sin(3.31 * t + pivot.y * 3.77) - .34 * kick);
	}
	pose = nod * pose;
}
else if (part == 133) {
	float sway = sin(2.34 * t + pivot.x * 3.74 + pivot.z * 1.71);
	vec3 trunk = vec3(.0, 1.47, .0);
	float shake = sin(9.42 * kick) * kick;
	mat3 drift = around_z(.056 * sway + .042 * shake) * around_x(.027 * breath - .103 * kick + .063 * windup);
	offset += drift * (pivot - trunk) - (pivot - trunk);
	pose = drift;
}
else if (part <= 138) {
	vec3 tug = vec3(-.21, -.071, -.161) * windup + vec3(.14, .069, .19) * kick;
	tug.y += .014*sin(2.73*t-.27);
	vec3 flung = vec3(-.051, .03, .041) * windup + vec3(.073, .069, .142) * kick;
	flung.y += .053 * sin(t * 2.73);
	if (part <= 135) {
		float weight = smoothstep(.0, .48, length(VERTEX - pivot));
		offset += weight * (part == 134 ? flung : tug);
	} else if (part == 137) {
		offset += mix(tug, flung, clamp((VERTEX.y - 1.0305) / .595, .0, 1.));
	} else {
		offset += flung;
		pose = around_z(.18 * breath - .21 * windup);
		pose *= (1. + .21 * windup) * (1. - smoothstep(.12, .89, kick));
		if (part == 138) {
			float flicker = sin(t * 8.74 + VERTEX.z * 7.41 + VERTEX.x * 11.16);
			offset.y += .09 * flicker + .13 * windup;
			pose[1].y *= 1.3 + .46 * flicker + windup;
		}
	}
}
else if (part == 139) {
	float u = fract(.31 * t + 3.37 * pivot.y + .71 * pivot.z);
	offset += vec3(.14 * cos(5.18 * t + pivot.x * 13.73), .18 - .93 * u, .14 * sin(3.61 * t));
	pose = around_z(t * 2.41) * around_x(t * 1.79) * sin(u * 3.14159);
}

else if (part <= 145 || part == 513) {
	vec3 flight = vec3(.0, 1.68, .0);
	mat3 glide = around_x(.047 * sin(t * 3.26) - .16 * windup + .21 * kick);
	glide *= around_z(.064 * sin(t * 2.13));
	vec3 lift = vec3(.0, .069 * sin(t * 3.31) + .054 * windup + .155 * kick, .0);
	if (part == 513) {
		float side = sign(pivot.x);
		float reach = sin(3.31*t + .81*side);
		pose = around_z(.13*side*reach+.11*kick);
		pose *= around_x(.22*side*reach-.24*windup+.43*side*kick);
	}
	else if (part == 141) {
		pose[1].y -= .92 * smoothstep(.978, .996, cos(t * 1.97 + 2.14));
	} else if (part == 142) {
		float reach = length(VERTEX - pivot);
		float flap = sin(t * 10.41 - pivot.y * 4.16 - reach*1.43);
		offset.z += .093 * reach * cos(10.41*t - reach*2.31);
		pose = around_y(sign(pivot.x) * (.34 * flap + .017 + .39 * windup - .27 * kick));
		pose *= around_z(sign(pivot.x) * (.16 * flap + .09 * windup));
	} else if (part == 143 || part == 144) {
		float s = sign(pivot.x);
		pose = around_z(s * (.11 * breath + .23 * windup - .19 * kick));
		pose *= around_x(s * (.083 * sin(3.44 * t) - .29 * windup + .53 * kick));
		if (part == 144) { lift.y += .063 * sin(t * 4.31) + .079 * windup; }
	} else if (part == 145) {
		pose = around_y(.16 * sin(t * 4.07 + pivot.x * 4.83));
		pose *= around_x(.18 * sin(t * 4.31 + pivot.z * 4.41) + .31 * kick);
	}
	offset += lift + glide * (pivot - flight) - (pivot - flight);
	pose = glide * pose;
}
else if (part == 146 && pivot.y > 1.3) {
	// The petal tips shed free ice shards. Contract the orbit before
	// release, then fling them out in a wave around the fairy's waist.
	mat3 orbit = around_y(t * 1.46 + .34 * windup - .58 * kick);
	vec3 shard = orbit * pivot;
	shard.xz *= 1. - .17 * windup + .19 * kick;
	shard.y += -.26 * shard.z + .077 * shard.x + .047 * breath + .093 * windup;
	offset += shard - pivot;
	pose = orbit * around_z(.22 * sin(3.87*t+pivot.x) - .31*kick);
}
else if (part == 146) {
	float a = atan(pivot.x, pivot.z);
	pose = around_y(a) * around_x(.061 * sin(t * 3.11 + a) - .21 * windup + .44 * kick) * around_y(-a);
}

else if (part <= 150 || part == 517) {
	if (part == 149) {
		pose = around_z(sign(pivot.z) * (.11 * cos(3.01 * t) + .13 * kick));
		pose *= around_x(.14 * sin(t * 2.76 + pivot.y * 5.33));
	} else {
		vec3 stem = vec3(.0, 1.41, -.041);
		mat3 seek = around_x(.037 * breath - .063 * windup + .086 * kick);
		seek *= around_y(.091 * sin(t * 1.68)) * around_z(.064 * sin(t * 1.77));
		offset += seek * (pivot - stem) - (pivot - stem);
		if (part == 147 && abs(pivot.x) > .11) {
			pose[1].y -= .91 * smoothstep(.972, .996, cos(1.57 * t + .87));
		} else if (part == 148 || part == 517) {
			if (part == 148) { pose = around_z(t * .47 + .16 * windup); }
			offset.z += .041 * sin(t * 4.16) + .109 * windup - .057 * kick;
			pulse += .037 * heat + .33 * windup;
		} else if (part == 150) {
			float a = atan(pivot.x, pivot.y - 1.74);
			pose = around_z(-a) * around_x(.13 * sin(3.17 * t + a*2.) + .17 * windup - .23 * kick) * around_z(a);
		}
		pose = seek * pose;
	}
}
else if (part <= 152) {
	float s = -sign(pivot.x);
	float loop = t * 3.24 + 5.61 * pivot.z + pivot.y * 4.93;
	vec3 aim = vec3(.21,1.73,.71);
	float focus = .13 * windup + .006 * heat;
	offset += (aim - pivot) * focus;
	offset += vec3(.11 * cos(loop),.174 * sin(loop) + .036 * sin(3.37 * loop),.087 * cos(2.34 * loop));
	pose = around_y(.34 * cos(loop)) * around_x(.17 * sin(loop + .71));
	if (part == 152) {
		mat3 oriented = around_y(s * .71558) * around_x(-.05236) * around_z(-s * .157);
		float side = sign((transpose(oriented) * (VERTEX - pivot)).x);
		vec3 hinge = oriented * vec3(side * .0435,.0605,-.0805);
		mat3 hum = oriented * around_z(side * (.73 * sin(43.1 * t) - .14)) * transpose(oriented);
		offset += pose * (hinge - hum * hinge);
		pose *= hum;
	}
}

else if (part <= 154) {
	vec3 hinge = vec3(.0,1.23,-.174);
	mat3 nod = around_z(.076 * sin(2.44 * t) + .11 * kick);
	nod *= around_x(.079 * sin(2.38 * t) + .13 * windup - .21 * kick);
	if (part == 154) {
		float cap = sin(4.78 * t);
		pose = around_y(.09 * cap);
		offset.y += .031 * cap + .081 * kick;
	} else if (abs(pivot.x) > .091) {
		pose[1].y -= .94 * smoothstep(.971, .992, cos(2.61 * t + 1.49));
	}
	offset += nod * (pivot - hinge) - (pivot - hinge);
	pose = nod * pose;
}
else if (part == 155) {
	offset.y += .011 * sin(t * 11.73);
	pose = around_z(.021 * sin(t * 9.77) + .041 * kick);
}
else if (part <= 157) {
	float stir = t * 3.81;
	pose = around_y(.23 * cos(stir) - .24 * windup + .157 * kick);
	pose *= around_x(.11 * sin(stir) + .09 * windup - .47 * kick);
	if (part == 157) {
		float toss = smoothstep(.18, .71, kick);
		offset += pose * vec3(-.23,.356,.789) * toss;
		pose *= 1. - toss;
	}
}
else if (part == 158) {
	float flare = sin(t * 12.71 + pivot.z * 9.47 + pivot.x * 6.26);
	pose[1].y += .56 * flare + .49 * windup;
	pulse += feedback ? .27 * flare : .0;
}
else if (part == 159) {
	float u = fract(t * .77 + 3.67 * pivot.x + 5.87 * pivot.z);
	offset += vec3(.039 * sin(t * 4.37 + pivot.z), .37 * u + .194 * u * windup, .046 * u);
	pose = around_x(t * 2.43 + pivot.x) * around_z(.78 * t);
	pose *= sin(3.14159 * sqrt(u));
}
