// Each face of the LED display lies on its own depth plane. Switch faces
// underneath the mask, so shadows and the fracture packet follow the tiles.
if (part == 150) {
	pose = around_x(-.185-.207*sin(t*4.23)-.348*action)*around_z(.263*sin(t*3.18)+.16*action);
} else if (part == 151) {
	pose = around_x(-.012-.114*cos(stride+.331)-1.573*smoothstep(.111,.895,action))*around_y(.055*sin(stride)-.126*action);
} else if (part == 152) {
	pose = around_x(-1.224+.818*cos(stride+.882)-.364*action)*around_z(.119+.126*sin(stride));
} else if (part == 153) {
	pose = around_x(.157+.136*cos(t*5.11)+.112*hit+.314*action);
} else if (part == 154 || part == 155) {
	float alarm = max(action, rage ? .47 + .39*sin(t*4.59) : .0);
	float row = (pivot.y-1.338)*.71;
	float face = smoothstep(.24,.37,alarm-row);
	if (part == 154) {
		offset.z -= .021 * face;
		pulse += .29*cos(t*6.37 + 12.41*pivot.y);
	} else {
		offset.z -= .021 * (1.-face);
		pulse += .43*sin(t*8.31+12.41*pivot.y);
	}
} else if (part == 156) {
	float press = smoothstep(.61,.99,sin(t*5.67+pivot.x*5.98+action*2.71));
	offset.y -= .038 * press;
	pulse += press*.33;
}
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
else if (part >= 159 && part <= 164) {
	float concert = sin(t*9.37 + .381*cos(stride));
	float expand = concert*.144-hit*.117;
	float scoot = sign(pivot.x)*.242*expand;
	if (part == 159 || part == 162) {
		pose[0].x = 1.+expand;
		if (part == 162) { offset.y += sign(pivot.y-.48)*.022*concert; }
	} else if (part == 163) {
		offset.x += .39*scoot;
		pose = around_z(sign(pivot.x) * (hit*.29-.066*concert));
	} else {
		offset.x += scoot;
		pose = around_z(-.135*sign(pivot.x)*concert);
		if (part == 164) {
			pose *= around_x(sign(pivot.x)*.827*gait);
			offset.y -= .034*sign(pivot.x)*cos(stride);
		}
	}
	mat3 dance = around_z(.082*cos(stride)) * around_x(.046-.117*hit);
	vec3 axle = vec3(0.,.383,.0);
	offset += dance*(pivot-axle)-(pivot-axle);
	pose = dance*pose;
} else if (part >= 166 && part <= 169) {
	float extension = .168*sin(stride*.864-.617) - .118*hit + .13*action;
	if (part == 166) {
		pose[1].y = 1.+extension/.321;
	} else {
		vec3 axle = vec3(0.,.587,0.);
		mat3 mount = around_x(.112*cos(stride*.868)+.31*action-.148*hit);
		if (part == 169) {
			pose = around_y(.22*sin(t*8.87 - pivot.y*9.3));
			pose *= around_x(.126*cos(t*9.361 + pivot.y*17.54)+.17*action);
		}
		if (part == 168) { pulse += action*1.63; }
		offset.y += extension;
		offset += mount*(pivot-axle) - (pivot-axle);
		pose = mount*pose;
	}
} else if (part >= 179 && part <= 183) {
	float wave = sin(t*4.412);
	float squash = .063*wave-.154*hit;
	if (part == 179) {
		pose[1].y+=squash;
		pose[0].x-=squash*.428;
		pose[2].z-=squash*.428;
	} else if (part == 181) {
		pose = around_y(t*17.933);
		offset.y+=.536*squash;
	} else if (part == 182) {
		pose = around_z(.147*sin(t*4.211))*around_x(.053*wave-.157*hit);
	} else if (part == 183) {
		float u = fract(t*.681+abs(pivot.z)*6.56);
		pose *= max(.006,sin(3.14159*u));
		offset+=vec3(.06*cos(t*4.+pivot.z*7.),u*.28,-u*.31);
	}
	mat3 float_ring = around_z(.074*cos(t*2.725)+.054*hit)*around_x(.091*wave);
	vec3 axle = vec3(0.,.575,0.);
	offset+=float_ring*(pivot-axle)-(pivot-axle);
	pose=float_ring*pose;
} else if (part >= 172 && part <= 178) {
	float thud = pow(abs(gait), 3.);
	if (part == 177) {
		float foot = stride + (pivot.x*pivot.z<.0?3.14159:.0);
		pose = around_x(.247 * sin(foot));
		offset.y += max(.0,cos(foot))*.096 - .028*thud;
	} else if (part == 174 || part == 175) {
		if (part == 174) {
			offset.y += .034*max(.0,sin(2.*stride+1.12))+.089*hit;
			pose = around_z(.063*cos(stride)+.174*hit);
		}
		vec3 bowls = vec3(.0,.379,-.077);
		mat3 rock = around_z(.052*gait)*around_x(.031*cos(2.*stride));
		offset += rock*(pivot-bowls)-(pivot-bowls);
		pose = rock*pose;
	} else {
		if (part == 176) {
			float rise = fract(t*.796+pivot.y*2.87);
			pose *= max(.011,sin(rise*3.14159));
			offset += vec3(.072*cos(t*5.821+rise*5.23),.432*rise,-.139*rise*rise);
		} else if (part == 173) {
			pose = around_z(sign(pivot.x)*.19*sin(t*7.9+pivot.x*3.7));
		}
		vec3 axle = vec3(.0,.501,.275);
		mat3 nod = around_x(.084*cos(2.*stride+.27)-.161*hit-.052)*around_y(.039*gait);
		offset += nod*(pivot-axle)-(pivot-axle);
		pose = nod*pose;
	}
} else if (part >= 184 && part <= 189) {
	float gallop = sin(stride*1.13);
	float vault = .119*abs(gallop);
	if (part == 184) {
		float swing = stride*1.13 + 1.87*sign(pivot.z) + .63*sign(pivot.x);
		pose = around_x(.661*sin(swing));
		offset.y += .083*max(.0,cos(swing))-.046*abs(gallop);
	} else if (part == 189) {
		float drop = fract(.971*t+pivot.x);
		pose = around_x(5.3*t)*around_z(8.3*t);
		pose *= max(.009,sin(3.14159*drop));
		offset += vec3(.13*sin(3.14*drop)*sign(pivot.x),.16*sin(3.14*drop)-.29*drop*drop,-.276*drop);
	} else if (part == 188) {
		pose = around_y(.31*cos(stride+pivot.y*36.01))*around_x(.244*sin(stride*1.91+pivot.x*7.3)+.274*hit);
	} else if (part == 187) {
		pose[1].y += .061*sin(stride*2.26) - .168*hit;
	} else {
		if (part == 185) {
			pose = around_x(.281*sin(stride*2.26+.711+pivot.x)*.755-.42*hit);
			pose *= around_z(.124*gallop);
		} else if (pivot.z > .74) {
			pose = around_x(.256*cos(2.26*stride+1.82))*around_y(.215*gait);
		}
		vec3 hinge = vec3(.0,.707,.218);
		mat3 nod = around_x(.14*sin(2.26*stride+1.43)-.18*hit)*around_y(.097*gallop);
		offset += nod*(pivot-hinge)-(pivot-hinge);
		pose = nod*pose;
	}
	offset.y += vault;
} else if (part >= 190 && part <= 196) {
	float release = sin(t*3.613+gait*.166);
	float extend = .088*release - .132*hit + .164*action;
	if (part == 190) {
		pose[1].y += extend/.474;
	} else if (part == 196) {
		pose = around_x(t*3.75+.27*gait);
	} else if (part == 191) {
		float phase = atan(pivot.x,pivot.z);
		float spin = t*1.765 + action*1.104;
		vec3 radial = vec3(pivot.x,.0,pivot.z);
		offset += ((1.+.348*action)*around_y(spin))*radial - radial;
		offset.y += .157*cos(t*3.53+phase+.64)+extend;
		pose = around_y(.57*sin(t*2.431+phase)+.38*spin);
		pose *= around_z(.268*cos(t*2.441+phase));
		pulse += action*.62;
	} else {
		if (part == 194) {
			pose = around_z(sign(pivot.x)*(.283*sin(t*4.017+pivot.x*9.39)+.578*action));
			pose *= around_y(.175*cos(t*3.+pivot.x*7.36));
		} else if (part == 193) {
			pose = around_z(sign(pivot.x)*(.118*sin(t*3.613-.816)+.143*action));
		} else if (part == 195) {
			offset.x += .072*sin(t*3.17)+.036*gait;
			pose[0].x += .231*sin(t*6.85)-.542*action;
		}
		vec3 hinge = vec3(.0,.907,.0);
		mat3 swing = around_y(.221*sin(t*2.187))*around_z(.158*cos(t*3.47)) * around_x(-.18*hit+.084*gait);
		offset += swing*(pivot-hinge)-(pivot-hinge);
		offset.y += extend;
		pose = swing*pose;
	}
}
#endif
