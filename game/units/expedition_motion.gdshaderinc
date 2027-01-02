// Rabbit ears answer the action of the bow independently, while the
// cheek, lens and eye follow the same small scanning motion.
if (part <= 162) {
	vec3 neck = vec3(0.,1.14,-.09);
	mat3 nod = around_x(.057 * breath + .12 * windup - .16 * kick);
	nod *= around_y(.15 * sin(2.16 * t) * (1. - windup));
	if (part == 161) {
		pose[1].y -= .93 * smoothstep(.978,.993,cos(2.11*t+.97));
	} else if (part == 162) {
		float s = sign(pivot.x);
		float flinch = smoothstep(.79,.97,sin(t*2.73+s));
		pose = around_z(s * (.079 * sin(t*3.44+s) - .18*windup + .14*kick));
		float tip = smoothstep(.16,.97,VERTEX.y - pivot.y);
		pose *= around_x(.09 * cos(t*3.37+s) - .27*flinch + .29*kick);
		pose *= around_z(s * tip * (.113*sin(t*3.73+s-.61)+.23*flinch-.19*kick));
	}
	offset += nod*(pivot-neck)-(pivot-neck);
	pose = nod * pose;
}
else if (part == 163) {
	pose = around_y(.31 * sin(5.43*t) - .27*kick) * around_x(.21 * breath + .49*kick);
}
else if (part <= 166) {
	float pull = .093*windup + .29*sin(3.14159*kick) - .104*kick;
	if (part == 166) { offset.z -= pull; }
	if (part == 165) { offset.z -= pull * max(.0,1.-abs(VERTEX.x/pivot.x)); }
	offset.z -= .059*kick;
	offset.y += .017 * sin(3.61*t);
}
else if (part == 167) {
	// The centre winding drum takes up the bowstring while the two
	// carriage wheels only rock under recoil.
	float roll = pivot.z < -.71 ? .24*t + 1.84*windup - 2.44*kick : .093*windup-.277*kick;
	pose = around_x(roll);
	offset.y = .0;
}
else if (part == 168) {
	float span = max(0.,pivot.z-VERTEX.z);
	float wave = 4.21*t - span*5.36 + pivot.x*7.41;
	offset.y += span*(.16*sin(wave)+.33*kick-.16*windup);
	offset.x += span*(.11*cos(wave*.77)-.16*kick);
	pose = around_x(.083 * sin(3.44*t+pivot.x*7.31)+.14*kick);
}
else if (part == 169) {
	pose = around_x(.067 * sin(t*2.94) + .16*kick);
}

else if (part <= 172 || part == 522) {
	vec3 chin = vec3(.0,1.47,-.19);
	mat3 nod = around_x(.059 * breath + .13 * windup - .17 * kick);
	nod *= around_y(.14 * cos(1.69 * t));
	if (part == 522) {
		pose[1].y += .067*breath - .26*windup + .39*kick;
	}
	else if (part == 171) { pose[1].y -= .86 * smoothstep(.984,.998,cos(1.93*t+1.14)); }
	else if (part == 172) {
		pose = around_z(.14 * sin(t*4.41+pivot.x*5.91));
		pose *= around_x(.093 * sin(t*4.19+pivot.z*7.31) + .27*kick);
	}
	offset += nod*(pivot-chin)-(pivot-chin);
	offset.y += .019 * cos(4.67*t) + .061 * kick;
	pose = nod * pose;
}
else if (part == 173) {
	float w = clamp(pivot.z - VERTEX.z,.0,.97);
	offset.y += w * (.18 * sin(t*5.74 - w*4.77) + .36*kick);
	offset.x += w * (.11 * cos(t*4.11 - w*5.17));
}
else if (part == 174 || part == 521) {
	if (pivot.x > .0) {
		pose = around_x(.21*sin(t*3.11)+.77*windup-.81*kick);
		pose *= around_z(-.16*breath+.43*kick-.37*windup);
	} else {
		float drive = .076*sin(t*2.77)-.36*windup+.19*kick;
		if (part == 521) {
			float guide = smoothstep(.67,1.24,VERTEX.y);
			pose = around_x(drive * guide);
		} else { pose = around_x(drive); }
	}
}
else if (part == 175 || part == 520) {
	float roll = .089*windup-.277*kick;
	offset = vec3(.0,.0,roll*.21);
	mat3 wheel = around_x(roll);
	if (part == 520) {
		// Both pins have the same throw. The bar translates without rotating.
		vec3 pin = vec3(.0,-.0675,.0905);
		offset += wheel * pin - pin;
	} else { pose = wheel; }
}
else if (part == 176) {
	float turn = t*.86 + .41*windup + .81*kick;
	pose = pivot.z > -.61 ? around_x(turn) : around_z(turn);
}
else if (part == 177) {
	pose = around_x(.036 * sin(t*2.76) - .23*windup - .11*kick);
	offset -= vec3(.0,.061,.219)*kick;
}
else if (part == 178) {
	if (pivot.z < -.73) {
		pose = around_z(.37+.11*sin(t*6.41)-1.41*windup+1.34*kick);
	} else {
		offset.z += .051*sin(t*4.84) + .054*windup-.14*kick;
		offset.y += .043*cos(t*4.84) + .071*kick;
	}
}
else if (part == 179) {
	float w = fract(.79*t + 71.*pivot.y + pivot.x);
	offset += vec3((.03+w*.11)*cos(w*7.67+pivot.x*5.),.59*w,-.24*w*w);
	pose = around_x(1.87*w) * around_z(.96*w);
	pose *= sin(w*3.14159)*(.94+w*.47+.53*kick);
}

else if (part <= 184 || part == 523) {
	vec3 neck = vec3(.0,1.43,.0);
	mat3 nod = around_x(.047*breath-.14*windup+.196*kick);
	nod *= around_y(.12 * cos(1.71*t) + .16*windup);
	if (part == 523) {
		pose[1].y += .052*breath + .26*windup -.17*kick;
	}
	else if (part == 181) {
		pose[1].y -= .87 * smoothstep(.974,.992,cos(2.27*t+.92));
	} else if (part == 182) {
		pose = around_y(.13*sin(t*3.67+pivot.x*6.34));
		pose *= around_x(.09*cos(t*4.74+pivot.z*9.47)+.33*kick);
	} else if (part == 184) {
		pose = around_x(.21*sin(t*3.41+pivot.z*2.41)+.34*kick);
		pose *= around_z(.17*cos(t*3.21+pivot.x*4.41)-.17*windup);
	}
	offset += nod*(pivot-neck)-(pivot-neck);
	pose = nod * pose;
}
else if (part == 185) {
	pose = around_x(.057 * sin(2.44*t) - .19*windup + .46*kick);
	pose *= around_z(.11 * breath - .14*windup + .19*kick);
}
else if (part <= 187) {
	offset.y += .091*sin(t*3.17) + .11*windup;
	mat3 drift = around_z(.097 * sin(t*2.47) - .21*kick);
	drift *= around_x(.11*breath);
	vec3 hinge = vec3(-.507,1.27,.631);
	offset += drift*(pivot-hinge)-(pivot-hinge);
	if (part == 187) {
		float page = smoothstep(.21,.96,fract(t*.61));
			mat3 cover = around_y(.506145) * around_x(-.471239) * around_z(-.10472);
			pose = cover * around_y(-.41+page*3.96) * transpose(cover);
	}
	pose = drift * pose;
}
else if (part == 188) {
	pose = around_x(.14*sin(2.71*t+pivot.x*4.17)+.41*kick);
	pose *= around_y(.15*cos(2.57*t+pivot.x*5.77));
}
else if (part == 189) {
	mat3 orbit = around_y(.91*t);
	offset += orbit*pivot-pivot;
	offset.y += .107 * sin(3.41*t+pivot.x*2.71) + .073*windup;
	pose = around_z(1.77*t) * around_x(t*.81);
	pose *= .74+.41*windup+.53*kick;
}

else if (part <= 192) {
	vec3 chin = vec3(.0,1.41,.0);
	float glance = smoothstep(-.67,.73,sin(1.87*t));
	mat3 nod = around_x(.094*breath - .14*windup + .112*kick);
	nod *= around_y((glance-.5)*.61*(1.-windup));
	if (part == 191) { pose[1].y -= .94 * smoothstep(.979,.996,cos(1.86*t+1.58)); }
	if (part == 192) {
		pose = around_z(sign(pivot.x)*(.073*breath+.13*windup-.31*kick));
	}
	offset += nod*(pivot-chin)-(pivot-chin);
	pose = nod*pose;
}
else if (part == 193) {
	float s = sign(pivot.x);
	pose = around_z(s * (.13 * sin(3.33*t) + .36*windup - .51*kick));
	pose *= around_x(.17*breath+.31*kick);
}
else if (part == 194) {
	pose = around_z(.12*sin(11.36*t) + .47*kick);
	offset.y += .087 * sin(3.11*t) + .097*windup;
	offset.x += .114*sin(4.13*t);
}
else if (part <= 196) {
	vec3 hinge = vec3(.0,1.0055,.6055);
	mat3 drift = around_z(.084*breath - .16*kick) * around_x(.11*breath+.16*windup);
	offset.y += .087 * sin(3.11*t) + .097*windup;
	offset += drift*(pivot-hinge)-(pivot-hinge);
	if (part == 196) {
		pose = around_x(-.541052) * around_y(-.41 + 3.96*smoothstep(.19,.94,fract(t*.73))) * around_x(.541052);
	}
	pose = drift*pose;
}
else if (part == 198) {
	pose = around_z(.19*cos(t*2.71+pivot.x*3.11));
	pose *= around_x(.11*breath-.36*kick);
	offset.y += .133*sin(t*3.61+pivot.x*4.47)+.16*windup;
}
else if (part == 197 || part == 199) {
	offset.y += .071*sin(t*3.71)+.119*windup-.061*kick;
	pose = around_y(part == 197 ? t*1.47 : -t*2.81);
	pose *= around_z(t*1.41);
	pose *= 1.+.13*windup+.31*kick;
	pulse += .39*windup;
}

else if (part == 200 || part == 207) {
	vec3 head = vec3(-.335,1.57,-.116);
	mat3 peer = around_y(.19 * sin(t*1.67)+.16*windup);
	peer *= around_x(.094 * breath - .061*windup + .083*kick);
	if (part == 207) { pose = around_z(.094 * cos(5.37*t)+.19*kick); }
	offset += peer * (pivot-head) - (pivot-head);
	pose = peer * pose;
}
else if (part == 201) {
	pose = around_z(t*.47 + .17*kick);
	pose *= around_y(.44 * sin(.91*t) + .24*windup);
}
else if (part == 202) {
	offset.y += .041 * sin(t*2.71)+.114*windup;
	pose = around_y(t*1.23)*around_x(t*.64);
	pose *= 1. + .011*heat+.19*kick;
}
else if (part == 203 || part == 204) {
	offset.z += .081*windup - .093*kick;
	if (part == 203) {
		float spin = .91*t + .23*windup + .037*heat;
		pose = around_x(-.191986) * around_z(spin) * around_x(.191986);
		pulse += .027*heat + .46*windup;
	}
}
else if (part == 205) {
	pose = around_z(sign(pivot.x)*(.14*breath+.27*windup-.11*kick));
	pose *= around_x(.16*sin(t*2.71));
}
else if (part == 206) {
	pose = around_x(.086*sin(6.34*t+7.11*pivot.x) + .14*kick);
}
else if (part == 208) {
	offset += vec3(.087*cos(2.47*t),.094*sin(t*3.61)+.081*kick,.14*cos(t*2.91));
	pose = around_z(.31*breath) * around_y(.41*sin(2.17*t));
}
else if (part == 209) {
	vec3 centre = vec3(.567,pivot.y,-.2355);
	mat3 orbit = around_y(t*.94+.21*kick);
	offset += orbit*(pivot-centre) - (pivot-centre);
	offset.y += .071 * sin(t*2.81+pivot.z*4.31);
	pose = around_z(1.17*t)*around_y(t*2.11);
}

else if (part <= 211 || part == 219) {
	vec3 neck = vec3(.0,1.33,-.071);
	mat3 nod = around_x(.077*breath + .13*windup - .16*kick);
	nod *= around_y(.11*sin(1.84*t)+.14*windup);
	if (part == 211) { pose[1].y -= .91*smoothstep(.971,.996,cos(t*1.93+2.19)); }
	if (part == 219) { pose = around_x(.14*sin(t*3.46+pivot.z*7.34)+.26*kick); }
	offset += nod*(pivot-neck)-(pivot-neck);
	pose = nod*pose;
}
else if (part == 212 || part == 213) {
	vec3 roost = vec3(-.635,1.37,-.0065);
	mat3 perch = around_y(.39*sin(t*2.31)-.31*windup);
	perch *= around_x(.11*cos(t*4.67)+.27*kick);
	offset.y += .067*max(.0,sin(4.11*t))+.097*kick;
	offset += perch*(pivot-roost)-(pivot-roost);
	if (part == 212) {
		pose = around_z(-sign(pivot.x-roost.x)*(.36*sin(t*8.61)+.77*kick));
	}
	pose = perch*pose;
}
else if (part == 214 || part == 215) {
	pose = around_z(.11*breath + .27*windup - .19*kick);
	pose *= around_x(.17*cos(t*3.11) - .39*windup + .64*kick);
	if (part == 215) { offset += pose * vec3(.011,.17,.0) * sin(3.14159 * kick); }
}
else if (part == 216) {
	float wave = min(.73,length(VERTEX-pivot));
	offset.z += .187 * wave*sin(t*5.41 - 9.67*wave);
	offset.y += .091 * wave*cos(t*4.61 - 5.71*wave);
}
else if (part == 217) {
	float wave = sin(3.11*t+7.66*pivot.x+5.41*pivot.z);
	offset.y = .024*wave;
	pose[1].y += .47*wave + .66*kick;
}
else if (part == 218) {
	pose = around_z(.41*sin(t*2.46) + .43*windup-.73*kick);
}
