// Brass-hull miniatures. Slowing the battle also slows the motors.
if (part >= 280 && part <= 285) {
	float rudder = .38*sin(t*8.1+.33*stride);
	if (part == 281) {
		pose = around_x(.31+.24*sin(t*7.71)+.11*hit);
	} else if (part == 282) {
		pose = around_y(rudder);
	} else if (part == 283) {
		pose = around_z(sign(pivot.x)*(.21*sin(t*8.71+stride*.14)-.17*hit));
	} else if (part == 284) {
		pose = around_z(t*12.41)*around_y(.31*rudder);
	} else if (part == 285) {
		float age = fract(t*1.43-pivot.z*4.61);
		pose = around_x(t*5.1)*around_z(t*2.3);
		pose *= .14+.91*sin(age*3.14159);
		offset.y += age*.14;
		offset.x += .07*sin(t*4.11+pivot.y*9.1);
		offset.z -= age*.21;
	}
	mat3 ship = around_y(.071*sin(stride*.31))*around_x(.079*sin(t*4.71)-.21*hit);
	vec3 center = vec3(.0,.4055,.0);
	offset += ship*(pivot-center)-(pivot-center);
	offset.y += .037*sin(3.11*t);
	pose = ship*pose;
}


else if (part >= 286 && part <= 291) {
	float stroke = t*5.91+.417*stride;
	if (part == 287) {
		pose = around_y(sign(pivot.x)*(.17*sin(stroke)-.49*action));
		pose *= around_z(sign(pivot.x)*(.23*cos(stroke)+.27*action));
	} else if (part == 288) {
		pose = around_x(.107*sin(stroke+pivot.z*2.71)-.21*action-.14*hit);
		pose *= around_z(.117*cos(stroke+pivot.z*4.71));
	} else if (part == 289) {
		pose = around_x(.23*sin(stroke)-.21*action);
	} else if (part == 290) {
		pose = around_y(.51*cos(stroke));
	} else if (part == 291) {
		pose = around_z(.14*sign(pivot.x)*sin(stroke));
		pose *= around_x(.11*cos(stroke)+.19*action);
	}
	float tail_power = smoothstep(.09,.77,-VERTEX.z);
	offset.x += .117*tail_power*sin(stroke+VERTEX.z*2.17);
}


else if (part == 292) {
	float age = fract((stride*.94 + (pivot.z<.0 ? 2.71 : .0) + (pivot.x<.0 ? .81 : .0)-2.41)/6.28318);
	float power = stun ? .0 : smoothstep(.0,.09,age)*(1.-smoothstep(.14,.39,age));
	pose *= power;
	offset = vec3(sign(pivot.x)*age*.11,.094*power,-.39*age);
}
else if (part >= 293 && part <= 299) {
	if (part == 294 || part == 295) {
		float step_age = stride + 2.41*step(.11,abs(pivot.z)) + 3.14159*step(.0,pivot.x);
		float leg = sign(pivot.x);
		float planted = stun ? .0 : max(.0,sin(step_age));
		offset = vec3(-leg*.027*planted,.104*planted,-.107*cos(step_age));
		if (part == 295) { pose = around_z(-leg*.16*planted); }
	} else {
		if (part == 297) { pose = around_y(.79*sin(t*1.71)+.31*hit); }
		if (part == 298) { pose = around_x(sign(pivot.x)*.23*sin(4.91*t)); }
		if (part == 299) { pose[1].y -= .81*smoothstep(.964,.999,cos(t*1.74)); }
		if (part == 296 || part == 299) {
			pose = around_z(.057*cos(t*4.11))*pose;
			offset.y += .019*sin(6.11*t)+.034*hit;
		}
		mat3 hull = around_z(.057*gait)*around_x(.041*cos(stride)-.11*hit);
		vec3 keel = vec3(.0,.44,.0);
		offset += hull*(pivot-keel)-(pivot-keel);
		pose = hull*pose;
	}
}


else if (part >= 300 && part <= 306) {
	float run = stride * .94;
	float gallop = sin(run*2.);
	offset = vec3(.027*sin(run),.047+.061*gallop,.0);
	if (part == 303) {
		float step_age = run + (pivot.z<.0 ? 2.71 : .0) + (pivot.x<.0 ? .81 : .0);
		float speed = stun ? .11 : 1.;
		float swing = speed*sin(step_age)*.73;
		float raised = max(.0,cos(step_age));
		pose = around_x(swing);
		offset.y = (.17*raised-.14*abs(sin(step_age)))*speed;
	} else {
		mat3 body = around_x(.061*cos(run*2.)-.133*hit)*around_z(.037*sin(run));
		vec3 shoulder = vec3(.0,.571,.0);
		if (part == 301 || part == 306) {
			vec3 head = vec3(.0,.8235,.4385);
			mat3 neck = around_x(-.066*cos(run*2.)-.071*hit)*around_y(.054*sin(3.1*t));
			offset += neck*(pivot-head)-(pivot-head);
			if (part == 306) { pose[1].y -= .81*smoothstep(.971,.999,cos(t*1.31)); }
			pose = neck*pose;
		} else if (part == 302) {
			float ripple = clamp(length(VERTEX-pivot)*1.81,.0,1.);
			offset.y += .061*ripple*sin(run*2.+VERTEX.z*6.41);
			offset.x += .027*ripple*sin(t*4.71+VERTEX.z*3.14);
		} else if (part == 304) {
			pose = around_y(.34*sin(run*.91))*around_x(.211*cos(run)-.11*hit);
		} else if (part == 305) {
			pose = around_z(.29*sin(run+1.37))*around_x(.31*cos(run*2.));
		}
		offset += body*(pivot-shoulder)-(pivot-shoulder);
		pose = body*pose;
	}
}


else if (part >= 307 && part <= 312) {
	float huff = max(.0,sin(t*3.71));
	float swell = huff*huff;
	if (part == 310) {
		float step_age = stride+step(.0,pivot.x)*3.14159;
		float airborne = max(.0,sin(step_age));
		pose = around_x(.77*cos(step_age));
		offset = vec3(.0,.117*airborne-.084*abs(cos(step_age)),.011*airborne);
	} else {
		if (part == 311) {
			pose = around_x(.117*cos(stride)-.11*swell-.29*hit);
		} else if (part == 308 || part == 309) {
			float scale = 1.+.086*swell-.11*hit;
			vec3 belly = vec3(.0,.9385,.0655);
			if (part == 309) {
				if (pivot.z>.14) {
					pose[1].y -= .91*smoothstep(.929,.993,cos(t*1.77));
				} else {
					pose = around_y(sign(pivot.x)*.43*sin(t*8.11));
				}
			}
			offset += (scale-1.)*(pivot-belly);
			offset.y += .031*breath;
			pose *= scale;
		} else if (part == 312) {
			float age = fract((t*3.71-.61)/6.28318-(pivot.z-.6355)*1.87);
			float visible_ring = smoothstep(.0,.07,age)*(1.-smoothstep(.29,.47,age));
			pose *= visible_ring*(.41+2.11*age);
			offset.y += .27*age*age;
			offset.z += .84*age+.041;
		}
		mat3 basket = around_z(.107*gait)*around_x(.063*cos(2.*stride)-.11*hit);
		vec3 center = vec3(.0,.47,.0);
		offset += basket*(pivot-center)-(pivot-center);
		pose = basket*pose;
	}
}


else if (part >= 313 && part <= 319) {
	float float_y = .081*sin(2.71*t)+.177*action;
	float stage = t*3.61+pivot.x*3.61+pivot.z*4.11;
	float swell = sin(2.71*t+1.17);
	offset.y += float_y;
	if (part == 314) {
		pose[0].x += .037*swell+.11*action;
		pose[2].z += .037*swell+.11*action;
		pose[1].y -= .037*swell;
	} else if (part == 315 || part == 316) {
		float yaw = atan(pivot.x,pivot.z);
		float sweep = -.17-.17*cos(stage)-.37*action;
		pose = around_y(yaw)*around_x(sweep)*around_z(.24*sin(stage))*around_y(-yaw);
		float relay = smoothstep(.0,.37,pivot.y-VERTEX.y);
		offset.x += relay*.047*cos(stage*1.11);
		offset.z += relay*.081*sin(stage*1.11);
		if (part == 316) { pulse += feedback ? .14*swell+.31*action : .0; }
	} else if (part == 317) {
		pose = around_z(.17*sin(stage))*around_x(.191*cos(stage));
	} else if (part == 319) {
		offset.y += .027*swell+.049*action;
		pose = around_y(.061*sin(2.71*t)+.24*action);
	}
	mat3 shell = around_x(.041*swell-.11*hit)*around_z(.039*sin(2.41*t));
	vec3 cabin = vec3(.0,.89,.0);
	offset += shell*(pivot-cabin)-(pivot-cabin);
	pose = shell*pose;
}
