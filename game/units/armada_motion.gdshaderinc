// Emplacement hardpoints and linked mechanisms.

if (part <= 289) {
	if (part == 281 || part == 282 || part == 284 || part == 285) {
		float elevation = .021*sin(2.47*t) - .024*windup - .063*kick;
		mat3 lift = around_x(elevation);
		offset += vec3(.0,-.027*kick,-.19*kick-.031*windup);
		if (part == 284 || part == 285) {
			float spool = smoothstep(.03,.14,windup+kick);
			if (part == 285) {
				vec3 radius = vec3(.0,.11588*pivot.z,pivot.z);
				offset += lift*radius-radius;
			}
			pose *= spool;
		}
		pose = lift*pose;
	} else if (part == 283 || part == 287) {
		float spin = part == 283 ? 3.17 : -4.41;
		pose = around_x(sign(pivot.x)*(spin*t + .71*windup + 1.47*kick));
		pulse += .17*windup+.39*kick;
	} else if (part == 286) {
		pose = around_z(sign(pivot.x)*(.043*sin(3.14*t)-.14*windup-.19*kick));
		offset.x += sign(pivot.x)*(.049*windup+.094*kick);
	} else if (part == 288) {
		float reach = smoothstep(.97,1.99,pivot.y);
		float pulse_z = .036*sin(2.14*t+pivot.y*3.71)+.093*windup-.071*kick;
		offset.z += reach*pulse_z;
		offset.y += reach*(.031*breath+.121*windup-.093*kick);
	} else if (part == 289) {
		pose = around_z(5.37*t + .41*windup + .91*kick);
		pulse += .51*windup+.74*kick;
	}
}

else if (part >= 290 && part <= 299) {
	float opened = max(smoothstep(.01,.43,windup),smoothstep(.02,.47,kick));
	if (part == 290) {
		float yaw = atan(pivot.x,pivot.z);
		pose = around_y(yaw)*around_x(.79*opened+.039*breath)*around_y(-yaw);
	} else if (part == 291) {
		offset.y += .024*sin(2.84*t+pivot.z*5.11)+.071*windup-.11*kick;
		pulse += opened*(.41+.34*sin(t*21.71+pivot.x*4.47));
	} else if (part == 293) {
		float released = (1.-smoothstep(.69,.98,kick))*smoothstep(.0,.33,kick);
		offset.y += .029*breath+.31*windup+.39*kick-.31*released;
		pose[1].y *= 1. - released;
	} else if (part == 294) {
		float opened_valve = smoothstep(.19,.77,kick) + .57*smoothstep(.57,.98,windup);
		offset.y += .029*breath+.31*windup+.39*kick;
		pose *= opened_valve;
		pose[1].y *= 1.37+.23*sin(31.71*t);
	} else if (part == 295) {
		float age = 1.-kick;
		float plume = smoothstep(.0,.19,kick) * (1.-smoothstep(.74,1.,kick));
		offset += vec3(pivot.x, .47+.14*sin(14.*pivot.y), pivot.z) * age;
		pose = around_x(age*2.77) * around_z(age*4.41+pivot.z);
		pose *= max(.001,plume*(1.11+age));
	} else if (part == 296 || part == 297) {
		float reload = smoothstep(.01,.41,kick) * (1.-smoothstep(.61,.97,kick));
		vec3 tube = vec3(part == 296 ? -.3767 : .3767,.682,.627);
		offset += tube*(.071*windup+.087*kick-.211*reload);
	} else if (part == 298) {
		pose = around_x(.17*breath+.71*opened);
	} else if (part == 299) {
		pose = around_y(.81*sin(t*1.41)+.31*windup);
	}
}
else if (part >= 300 && part <= 309) {
	if (part >= 301 && part <= 303) {
		mat3 slope = around_x(-.13962634);
		float slide = .043*breath+.107*windup-.241*kick;
		offset += slope*vec3(.0,.0,slide);
		if (part > 301) {
			float rotor = (part == 302 ? 1.11 : -.89)*(1.47*t+.94*windup+1.17*kick);
			pose = slope*around_z(rotor)*transpose(slope);
		}
	} else if (part == 305) {
		offset.y += .013*sin(t*5.11+pivot.x)+.051*windup-.039*kick;
	} else if (part == 306) {
		float cycle = fract(1.27*t + pivot.x*3.91 + pivot.z*1.71);
		offset.z += .297*cycle+.071*windup+.47*kick;
		offset.y += .063*cycle+.11*sin(4.1*t+pivot.z)-.13*kick;
		pose = around_z(t*4.73)*around_y(.67*cycle);
		pose *= (.43+.39*windup+.81*kick)*sin(cycle*3.14159);
	} else if (part == 307) {
		float cycle = fract(.79*t + pivot.y*2.1);
		pose = around_x(t*.74)*around_z(t*.57);
		pose *= (.71+.41*windup+.39*kick)*sin(cycle*3.14159);
		offset += vec3(.081*cycle*sin(t*4.41+pivot.y),.24*cycle,.0);
	} else if (part == 308) {
		float age = fract(.47*t + pivot.x*2.41 + pivot.z*1.67 + pivot.y*3.11);
		pose *= .41+.67*sin(age*3.14159);
		offset.y += .19*(age-.5)+.053*windup-.037*kick;
		pulse += .34*windup+.61*kick;
	} else if (part == 309) {
		pose = around_z(sign(pivot.x)*(.079*breath+.29*windup-.21*kick));
		offset.z += .027*windup-.14*kick;
	}
}
else if (part >= 310 && part <= 319) {
	float float_y = .058*sin(t*3.91)+.091*windup+.17*kick;
	if (part == 310) {
		offset.y += float_y;
		pose = around_y(1.91*t+.91*windup+1.67*kick);
		pose *= 1.+.071*breath+.17*windup-.14*kick;
	} else if (part >= 312 && part <= 316) {
		float side = sign(pivot.x);
		float tilt = side * (.037*sin(2.69*t) + .14*windup - .154*kick);
		pose = around_z(tilt);
		if (part == 314 || part == 315) {
			mat3 bracket = around_z(-side*.33161256);
			pose *= bracket * around_y(side*(2.47*t+1.27*windup+.71*kick))*transpose(bracket);
		}
		pulse += (.19+.29*windup+.41*kick)*sin(VERTEX.y*13.61-11.47*t);
		if (part == 316) {
			// The centre follows the crystal, the far end stays welded to
			// the moving insulator. Disturbance fades out at both terminals.
			float h = clamp(abs(VERTEX.x)*1.41, .0, 1.);
			float edge = 4.*h*(1.-h);
			offset += mix(vec3(0.,float_y,0.),pose*(VERTEX-pivot)-(VERTEX-pivot),h);
			pose = mat3(1.);
			float phase = floor(t*(feedback ? 15. : 7.));
			float jitter = sin(phase*3.71+VERTEX.x*19.41+VERTEX.z*9.11);
			offset.y += jitter*edge*(.074+.036*windup+.11*kick);
			offset.z += edge*.041*cos(phase*1.74+VERTEX.y*5.61);
			pulse += feedback ? .34+.41*cos(phase*2.21) : .17;
		}
	} else if (part == 317) {
		pose = around_y(t*1.14+.41*windup+1.14*kick);
		offset.y += float_y+.17*breath;
	} else if (part == 318) {
		pose = around_z(.47*t+windup*.91+kick*1.91);
	} else if (part == 319) {
		pose = around_z(sign(pivot.x)*(.081*breath-.17*windup+.17*kick));
	}
}
else if (part >= 320 && part <= 329) {
	float flux = min(1.,heat*.063);
	if (part == 320) {
		NORMAL = normalize(VERTEX-pivot);
		pose = around_y(.29*t);
		pose *= 1.+.031*breath+.091*windup+.063*flux-.11*kick;
	} else if (part == 321 || part == 322 || part == 329) {
		float drive = part == 321 ? .61 : part == 322 ? 1.91 : -1.31;
		mat3 plane = around_x(1.27409) * around_z(.296706);
		pose = around_z(.14*sin(1.91*t)-.091*windup)
			* plane*around_z(drive*t+1.41*kick+.71*windup)*transpose(plane);
		pose *= 1.+.021*breath+.071*kick-.14*windup;
	} else if (part == 323) {
		mat3 mount = around_y(-.47124)*around_x(-.47124);
		pose = around_y(.24*sin(1.37*t)-.16*kick)*mount*around_z(.91*t+windup*.61)*transpose(mount);
	} else if (part == 324) {
		mat3 mount = around_y(.593412)*around_x(-.541052);
		pose = around_y(.21*sin(1.11*t)+.14*kick)*mount*around_z(.43*t-.19*windup)*transpose(mount);
	} else if (part == 325) {
		pose = around_z(.11*cos(1.77*t)-.17*kick)*around_y(.27*sin(t*.94)-.18*windup);
	} else if (part == 326) {
		float distance = length(pivot.xz);
		float drift = t*(.81+.17*distance)+.41*windup-.21*kick;
		vec3 orbit = vec3(pivot.x,.0,pivot.z);
		offset += around_y(drift)*orbit*(1.-.21*windup+.093*kick-.141*flux)-orbit;
		offset.y += .117*sin(t*2.41+distance*9.81);
		pose = around_x(t*1.31)*around_z(-t*1.74);
		pulse += .37*flux+.61*kick;
	} else if (part == 327) {
		pose = around_z(-.24*t-.47*windup-.21*kick);
	} else if (part == 328) {
		offset = vec3(.0);
		pose = around_y(t*.61);
	}
}
else if (part >= 330 && part <= 339) {
	if (part == 330) {
		float inflation = .013*sin(2.14*t+pivot.y*3.71)+.033*windup-.051*kick;
		pose *= 1.+inflation;
		offset.y += .027*sin(3.37*t+pivot.x)+.047*windup;
	} else if (part == 331) {
		float age = fract(.54*t+pivot.x*7.41+pivot.z*4.37);
		pose *= .71+.54*sin(age*3.14159);
		offset.y += .143*(age-.51)+.034*windup;
	} else if (part == 332 || part == 339) {
		float swing = .041*sin(2.71*t)-.14*windup-.071*kick;
		pose = around_x(swing);
		offset += vec3(.0,.743145,.669131)*(-.151*kick+.037*windup);
		if (part == 339) {
			vec3 axis = vec3(.0,.743145,.669131);
			float reach = dot(VERTEX-pivot,axis);
			float surface = reach > 1.61 ? .0 : VERTEX.x*13.11+VERTEX.z*11.71;
			float droplet = .047*sin(t*5.61+surface)+.19*windup+.24*kick;
			offset += pose*axis*droplet;
		}
	} else if (part == 333) {
		float pointer = .67*sin(t*2.11)-1.31*windup+1.41*kick;
		mat3 dial = around_y(sign(pivot.x)*.680678)*around_x(-.191986);
		pose = dial*around_z(pointer)*transpose(dial);
	} else if (part == 334) {
		pose = around_x(sign(pivot.x)*(1.11*t+windup*.41+kick*.91));
	} else if (part == 335) {
		// The hose runs from the flask cap to the moving barrel. Weight the
		// same motion used by 332 at the breech and pin the inlet to the tank.
		float u = smoothstep(.0,.81,VERTEX.z-pivot.z);
		vec3 trunnion = pivot + vec3(.341,-.909,.481);
		mat3 swivel = around_x(.041*sin(2.71*t)-.14*windup-.071*kick);
		vec3 barrel = swivel*(VERTEX-trunnion)-(VERTEX-trunnion);
		barrel += vec3(.0,.743145,.669131)*(-.151*kick+.037*windup);
		offset += u*barrel;
		pulse += .31*sin(u*11.71-t*7.41)+.39*windup;
	} else if (part == 336) {
		float age = fract(.91*t+pivot.y*2.31);
		pose = around_x(t*1.41)*around_y(t*.41);
		pose *= .34+1.11*sin(age*3.14159);
		offset.y += .111*age+.047*windup;
		offset.x += .071*sin(t*1.61+pivot.y*4.67);
	} else if (part == 337) {
		offset.y += .037*sin(6.31*t+sign(pivot.x)*1.57)+.061*windup-.071*kick;
	}
}
