// Motion joints for the Sun Troupe and Prism Band.

if (part <= 229) {
	if (part == 228) {
		float rise = fract(t*.94 + pivot.y*2.07);
		offset.y = .47*rise;
		pose = around_y(t*.73);
		pose *= sin(3.14159*rise)*(1.36-.51*rise);
	} else {
		vec3 anchor = vec3(.0,1.37,-.07);
		mat3 hover = around_x(.071*sin(t*3.37)-.121*windup+.094*kick) * around_z(.061*sin(t*2.93));
		offset += vec3(.031*sin(t*2.73),.069*sin(4.81*t)+.086*windup-.041*kick,.049*cos(t*3.81)-.091*kick);
		if (part == 221) {
			pose[1].y = (1. - .91*smoothstep(.976,.997,cos(t*2.44))) * (1.-1.71*windup);
		} else if (part == 222 || part == 223) {
			float side = sign(pivot.x);
			float beat = sin(t*13.74) + .33*sin(t*27.48);
			pose = around_z(side * (.19*beat + .11*windup - .31*kick));
			pose *= around_y(side * (.41*cos(t*13.74)+.16*windup));
		} else if (part == 225) { pose = around_z(9.41*t); }
		else if (part == 226) {
			float recoil = second == (pivot.x>.0) ? kick : .14*kick;
			offset += hover*vec3(.0,.0,-.139*recoil);
		} else if (part == 224 || part == 227 || part == 229) {
			vec3 wing = vec3(pivot.x*.61,1.2585,-.3305);
			if (part != 227) { wing = pivot; }
			mat3 dive = around_x(.084*breath-.13*kick);
			offset += hover * (dive*(pivot-wing)-(pivot-wing));
			if (part == 227) {
				dive[2].z *= 1. + .21*sin(23.11*t+6.13*pivot.x) + .44*windup + .36*kick;
			}
			pose = dive;
		}
		offset += hover*(pivot-anchor)-(pivot-anchor);
		pose = hover*pose;
	}
}

else if (part <= 239) {
	// The head and tassels are lifted by a second dancer. Collapse the
	// membrane under the leading paw and spring back before the next beat.
	float step_beat = t*4.42;
	float beat = sin(step_beat);
	float bounce = sin(3.14159*kick);
	float handed = second ? 1. : -1.;
	if (part == 235) {
		float strike = sign(pivot.x) == handed ? kick : .31*kick;
		float lift = .096 + .12*sign(pivot.x)*beat + windup*.31 + .141*bounce;
		pose = around_x(.11*strike-lift*(1.-kick));
	} else if (part == 236) {
		offset.y += -.043*kick + .027*bounce;
	} else if (part == 239) {
		offset += vec3(pivot.x, .74+pivot.y*.19, pivot.z-.69)*(1.-kick);
		pose *= kick*(1.14+.19*bounce);
	} else if (part == 238) {
		pose = around_x(-.17*beat+.19*bounce) * around_z(.27*sin(t*3.41));
	} else if (part == 234) {
		pose = around_x(.056*beat+.11*kick);
	} else {
		vec3 neck = vec3(.0,1.31,-.17);
		mat3 nod = around_z(.053*sin(2.21*t)-.091*handed*kick)
			* around_x(.067*beat-.147*windup+.14*kick-.11*bounce);
		if (part == 231) {
			pose[1].y -= .94*smoothstep(.976,.999,cos(t*2.17));
			offset.x -= .041*sign(pivot.x)*windup;
		} else if (part == 232) {
			pose = around_x(.083+.067*beat+.21*windup+.24*bounce);
		} else if (part == 233) {
			pose = around_z(sign(pivot.x)*(.19*sin(step_beat-.76)+.33*bounce));
			pose *= around_x(.094*cos(step_beat-.76)+.36*kick);
		} else if (part == 237) {
			pose = around_x(.11*sin(step_beat-.83)-.23*windup-.31*bounce);
			pose *= around_y(.17*cos(2.4*t));
		}
		offset += nod*(pivot-neck)-(pivot-neck);
		offset.y += .057*beat+.071*windup+.094*bounce;
		pose = nod*pose;
	}
}

else if (part <= 249) {
	if (part <= 242) {
		vec3 neck = vec3(-.09,1.26,.0);
		mat3 turn = around_y(.11*sin(t*1.71)+.13*windup-.083*kick)
			* around_x(.034*breath-.11*windup+.16*kick);
		if (part == 241) {
			pose[1].y -= .94*smoothstep(.987,.999,cos(t*2.68));
		} else if (part == 242) {
			pose = around_z(sign(pivot.x)*(.074*sin(9.31*t)+.17*kick));
		}
		offset += turn*(pivot-neck)-(pivot-neck);
		pose = turn*pose;
	} else if (part == 243) {
		if (pivot.y > 1.) {
			pose = around_x(.13*sin(t*4.41)-.27*kick)
				* around_z(.11*cos(t*3.87)+.21*windup);
		} else {
			pose = around_z(.16*sin(t*3.97)+.19*kick);
		}
	} else if (part == 244 || part == 246) {
		pose = around_x(.074*breath-.16*kick-.14*windup)
			* around_y(.091*sin(t*2.91)-.19*kick);
	} else if (part == 249) {
		pose = around_z(.094*sin(9.14*t+pivot.z*24.)-.19*kick);
		offset.y += .053*abs(sin(t*3.81+pivot.x*16.13))+.074*kick;
	} else {
		float arc = sin(kick*3.14159);
		float draw = .041*sin(t*2.74)-.34*windup+.93*kick+.17*arc;
		pose = around_y(.074*cos(t*3.07)+.24*windup-.41*kick)
			* around_x(draw)*around_z(.043*breath-.14*windup+.29*kick);
		if (part == 245) {
			offset += pose*vec3(.037+.031*sin(5.47*t)+.069*windup+.11*arc,.035*sin(t*4.33),.0);
		} else if (part == 247) {
			pose *= around_y(.087*sin(7.41*t)-.14*arc);
		}
	}
}

else if (part <= 259) {
	float bar = 6.21*t;
	float swing = sin(.5*bar);
	float beat = sin(bar);
	if (part == 259) {
		pose = around_y(-1.21*t-angle);
		offset.y = .0;
	} else if (part == 256 || part == 258) {
		float lilt = sin(bar+pivot.x*7.41);
		offset.y += .076*lilt + .091*kick;
		pose = around_z(.117*sin(t*2.67+pivot.x*4.71)) * around_y(.11*swing);
		if (part == 256) {
			float amplitude = .041*beat+.091*kick;
			offset += pose*vec3(.0,.0,amplitude);
			pose *= 1.+.071*beat+.27*kick;
		}
	} else if (part == 257) {
		pose = around_y(.27*swing+.34*windup) * around_z(.17*beat-.27*kick);
	} else {
		vec3 hip = vec3(.0,1.04,-.037);
		mat3 lean = around_z(.081*swing-.041*windup+.086*kick)
			* around_x(.048*beat-.11*windup-.16*kick);
		if (part == 251) {
			pose[1].y -= .93*smoothstep(.98,.997,cos(t*2.47));
		} else if (part >= 252) {
			vec3 embouchure = vec3(-.0705,1.807,.5205);
			mat3 jazz = around_y(.136*sin(bar*.5+.61)-.179*windup+.31*kick)
				* around_x(.061*cos(bar)-.141*windup-.197*kick);
			if (part == 253) {
				float key = .5+.5*sin(24.81*t+19.17*pivot.y);
				offset += lean*jazz*vec3(.0,.0,.037*key-.021*windup);
			} else if (part >= 254) {
				pose = around_y(.094*sin(12.41*t+pivot.y*11.41));
				offset.y += .027*cos(t*12.41+pivot.y*9.41);
			}
			offset += lean*(jazz*(pivot-embouchure)-(pivot-embouchure));
			pose = jazz*pose;
		}
		offset += lean*(pivot-hip)-(pivot-hip);
		offset.y += .031*beat+.054*kick;
		pose = lean*pose;
	}
}

else if (part <= 269) {
	if (part == 265 || part == 267) {
		vec3 hub = vec3(.0,.8305,-.3155);
		vec3 stem = pivot-hub;
		float fan = atan(stem.x,stem.y);
		float unfurl = .057*sin(2.37*t+abs(fan)*1.37) + .19*windup - .074*kick;
		float angle_z = fan * unfurl;
		mat3 fold = around_z(angle_z) * around_x(.069*sin(2.91*t+abs(fan)*3.14)-.21*windup+.11*kick);
		offset += fold*stem-stem;
		pose = fold;
		if (part == 267) {
			offset.z += .019*sin(4.61*t+fan*3.)+.037*windup+.027*kick;
		}
	} else {
		vec3 body = vec3(.0,.81,.041);
		mat3 sway = around_x(.039*breath-.096*windup+.13*kick)
			* around_y(.051*sin(2.37*t)-.073*windup);
		if (part == 261) {
			pose[1].y -= .94*smoothstep(.981,.999,cos(t*2.03));
		} else if (part == 262) {
			pose = around_z(.16*sin(t*3.14)) * around_x(.067*breath-.17*kick);
		} else if (part == 263) {
			offset.z += .034*sin(3.47*t)+.071*windup+.063*kick;
			pose *= 1.+.071*windup+.11*kick;
		} else if (part == 264) {
			pose = around_z(sign(pivot.x)*(.114*breath+.34*windup+.29*kick));
			pose *= around_x(.083*sin(3.27*t)-.21*kick);
		} else if (part == 266) {
			pose = around_y(.16*sin(t*3.41)) * around_x(.096*breath+.21*windup);
		} else if (part == 268) {
			pose = around_z(t*1.41+.39*kick+.21*windup);
		}
		offset += sway*(pivot-body)-(pivot-body);
		pose = sway*pose;
	}
}

else if (part <= 279) {
	if (part == 275 || part == 277) {
		float lift = t*2.13+pivot.x*5.61+pivot.z*2.11;
		offset += vec3(.067*sin(lift),.11*cos(lift)+.24*kick,.061*sin(lift-.74)+.31*kick);
		pose = around_y(.34*sin(lift*.54)) * around_z(.21*cos(lift*.71));
		if (part == 277) {
			pose *= around_y(t*1.71+pivot.y*4.81) * around_z(.71*sin(lift));
		}
		pose *= 1.+.046*sin(lift)-.19*windup;
	} else if (part == 276) {
		offset.y += .044*sin(t*3.47+pivot.x*11.37)+.074*windup;
		pose = around_z(t*2.77+pivot.x*4.31);
	} else if (part == 273) {
		pose = around_z(.16*sin(t*2.37)+.11*kick-.21*windup);
		pose *= 1.-.057*breath+.11*kick;
	} else if (part == 278) {
		pose = around_x(.043*breath+.17*kick);
	} else if (part == 279) {
		pose = around_z(.119*sin(3.41*t)+.21*kick);
		pose *= around_y(.167*cos(2.71*t));
	} else {
		vec3 neck = vec3(.0,1.37,.061);
		mat3 lean = around_x(.049*breath-.11*windup+.076*kick)
			* around_y(.067*sin(1.71*t)+.041*windup);
		if (part == 271) {
			offset += vec3(.042*sin(3.77*t+pivot.x),.021*cos(3.11*t+pivot.x),.0);
			pose[1].y -= .91*smoothstep(.976,.997,cos(t*2.73+pivot.x));
		} else if (part == 272) {
			offset.y += .011*breath+.031*windup-.071*smoothstep(.961,.997,cos(t*2.73+pivot.x));
		} else if (part == 274) {
			pose = around_x(.067*breath-.19*windup+.19*kick);
			offset.z += .031*windup+.074*kick;
		}
		offset += lean*(pivot-neck)-(pivot-neck);
		pose = lean*pose;
	}
}
