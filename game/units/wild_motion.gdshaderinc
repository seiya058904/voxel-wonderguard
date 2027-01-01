// Foe bone IDs 96 and above, evaluated before the shared bob and impact.
if (lineage == 4) {
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	if (part == 96) {
		pose = around_z(0.064 * cos(stride) - 0.138 * hit) * around_y(0.087 * sin(stride));
		offset.z += 0.038 * gait + 0.127 * action;
	} else if (part == 97) {
		pose = around_z(0.089 * sin(stride + 0.36) + 0.14 * hit);
		pose *= around_x(0.068 * sin(t * 3.14) - 0.057 * action);
	} else if (part == 98) {
		float beat = t*31.33 + 0.34*sin(t*3.29);
		pose = around_z(sign(pivot.x)*(0.718*sin(beat)+0.109*action));
		pose *= around_y(sign(pivot.x)*0.194*cos(beat));
	} else if (part == 99) {
		pose = around_y(0.261*cos(t*5.17))*around_x(0.151*sin(t*5.17)-0.239*action);
	} else if (part == 100) {
		float leg = stride + (pivot.z<0.0 ? 0.59 : 0.0);
		float sign_leg = sign(pivot.x*pivot.z);
		offset = vec3(0.,max(0.,sign_leg*sin(leg))*0.093,sign_leg*0.115*cos(leg));
		pose = around_x(sign_leg*0.126*sin(leg));
	} else if (part == 101) {
		float ruffle = 0.011*sin(t*4.03 + pivot.y*5.31) + 0.047*action + 0.026*hit;
		offset.xz += pivot.xz*ruffle*4.14;
	} else if (part == 102) {
		pose = around_z(0.107*sin(t*3.19) + hit*0.172);
		pose[1].y += 0.116*cos(t*4.1);
	} else if (part == 103) {
		float wave = t*5.77 + 5.0*pivot.x + 7.0*pivot.z;
		pose = around_z(0.256*sin(wave))*around_x(0.277*cos(wave*0.74));
	} else if (part == 104) {
		pose = around_y(t*0.684);
		pose[1].y += 0.078*sin(t*3.53) - 0.144*hit;
		// Air streaming up the face carries the lowest filaments clear of the eyes.
		offset.y += 0.166*smoothstep(0.181,0.463,(pose*(VERTEX-pivot)).z);
	} else if (part == 105) {
		pose = around_z(0.18*cos(t*4.04+pivot.x*18.27))*around_x(0.131*sin(stride));
	} else if (part == 106) {
		pose = around_x(0.089*cos(stride+0.47)-0.319*action);
		pose *= around_z(0.044*sin(t*3.497));
	} else if (part == 107) {
		pose = around_y(0.079*sin(t*2.73)) * around_x(-0.136*action+0.036*hit);
	} else if (part == 108) {
		pose = around_z(0.079*sin(t*3.33+pivot.x*7.61)) * around_x(0.062*sin(stride*1.739));
	} else
#endif
	if (part == 110 || part == 118) {
		mat3 staff = around_x(0.103*cos(stride+0.349)-0.364*action);
		staff *= around_z(0.057*sin(stride*0.71)+0.089*action);
		pose = staff;
		if (part == 118) {
			vec3 elbow = vec3(-16.72,26.631,1.362)*0.05;
			offset += staff*(pivot-elbow)-(pivot-elbow);
			pose *= around_z(t*2.823);
			pulse += feedback ? 0.411+0.267*sin(t*6.163) : 0.156;
		}
	} else if (part == 111) {
		pose = around_x(-0.217*cos(stride+0.41)-0.684*action);
		pose *= around_y(0.113*sin(stride)-0.228*action);
	} else if (part == 112) {
		float plant = sign(pivot.x);
		float kick = max(0.,plant*gait);
		offset = vec3(0.017*gait,kick*0.389,plant*0.34*cos(stride));
		pose = around_x(-0.231*kick);
	} else if (part == 113) {
		float sway = t*3.917+pivot.z*4.42+pivot.x*5.71;
		pose = around_x(0.056*cos(sway)-0.047*action)*around_z(0.064*sin(sway));
	} else if (part == 114) {
		float edge = smoothstep(0.39,1.61,length(VERTEX.xz-pivot.xz));
		offset.y += edge*(0.051*sin(stride*2.+VERTEX.x*2.281)-0.105*hit+0.078*action);
	} else if (part == 115) {
		pose = around_z(0.059*sin(t*3.27)+0.071*action);
	} else if (part == 116) {
		pose = around_z(0.083*sin(t*4.344+pivot.x*4.761));
		pose *= around_x(0.113*sin(stride*2.011+pivot.z*2.16)-0.19*action);
	} else if (part == 117) {
		pose[1].y -= 0.794*smoothstep(0.978,0.998,cos(t*1.76+2.64));
		offset.x += 0.023*sin(t*1.741);
	} else if (part == 119) {
		float flight = fract(t*0.814+pivot.x*8.31+pivot.y*5.153);
		offset.y += flight*0.479;
		offset.x += 0.059*sin(6.28*flight);
		offset.z -= 0.327*flight;
		pose *= 0.029+sin(3.14159*flight);
	}
} else if (lineage == 5) {
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	if (part == 120) {
		pose = around_x(0.309*cos(stride+0.541)+0.774*action);
		pose *= around_z(0.112*sin(t*3.18)-0.21*hit);
	} else if (part == 121) {
		float ratio = smoothstep(0.0,0.32,length(VERTEX-pivot));
		offset.y += 0.047*sin(t*7.315+VERTEX.z*8.21)*ratio;
		offset.x += 0.059*cos(t*5.117+VERTEX.z*9.24)*ratio;
	} else if (part == 122) {
		pose = around_z(t*27.15*sign(pivot.x));
	} else if (part == 123) {
		pose = around_y(t*3.782+0.156*sin(t*9.41));
	} else if (part == 124) {
		pose = around_y(0.322*sin(t*5.668)+0.231*action);
	} else if (part == 125) {
		pose = around_x(-0.596 - 0.169*sin(stride*1.61+0.31) + 0.121*hit - 0.287*action);
	} else if (part == 126) {
		float fall = smoothstep(0.04,0.477,VERTEX.z-pivot.z);
		offset.x += 0.109*fall*sin(t*6.113+VERTEX.z*9.721);
		offset.y += 0.056*fall*sin(stride*1.616+VERTEX.z*4.11);
	} else if (part == 127) {
		float leg = stride + 3.14*step(0.0,pivot.z);
		float lead = sign(pivot.x);
		offset = vec3(0.,max(0.,lead*sin(leg))*0.106,lead*0.134*cos(leg));
		pose = around_x(lead*0.127*sin(leg));
	} else if (part == 128) {
		float w = smoothstep(0.0,0.31,length(VERTEX-pivot));
		offset.x += w*0.133*sin(t*4.139+VERTEX.z*6.14+pivot.x*5.33);
		offset.y += w*0.084*cos(t*5.41+pivot.x*8.86+VERTEX.z*3.31);
	} else if (part == 129) {
		pose = around_y(0.226*cos(t*2.037))*around_x(0.109*sin(t*3.662)-0.178*action);
	} else if (part == 130) {
		pose = around_z(0.094*sin(t*2.621)+0.049*cos(stride)+0.147*hit);
		offset.y += 0.04*sin(t*3.461);
	} else if (part == 131) {
		float phase = pivot.x*17.41+pivot.z*6.08+t*4.967;
		pose = around_z(0.268*sin(phase))*around_x(0.213*cos(phase));
		offset.y = max(0.0,0.126*sin(phase*1.323));
	} else if (part == 132) {
		pose = around_y(0.34*cos(t*2.634));
		offset.y += 0.156*sin(t*3.078+VERTEX.x);
	} else if (part == 133) {
		pose = around_x(0.19*cos(stride*0.877+0.274)-0.389*action);
		pose *= around_z(0.068*sin(t*3.167)+0.197*hit);
	} else if (part == 134) {
		pose = around_z(0.141*sin(t*5.93)+0.07*sin(stride));
		pose *= around_y(0.182*cos(t*3.477));
	} else if (part == 135) {
		pose = around_x(sign(pivot.x)*0.108*cos(stride)-0.156*action);
	} else
#endif
	if (part == 136) {
		pose = around_z(t*0.436);
	} else if (part == 137) {
		pose = around_z(-t*0.147);
	} else if (part == 138 || part == 149) {
		offset += vec3(0.069*sin(t*2.438),0.133*sin(t*2.738)+0.184*action,0.117*action);
		pose = around_z(t*(part==138 ? .731 : -1.761) + (part==138 ? .71 : -1.15)*action);
		if (part == 149) { pose *= 1.+.31*action-.07*hit; }
		pulse += feedback ? 0.081+0.137*sin(t*6.832) : 0.038;
	} else if (part == 139) {
		float side = sign(pivot.x);
		pose = around_x(0.051*cos(t*2.738+side*0.197)-0.126*action);
		pose *= around_y(side*(0.044*sin(t*2.43)+0.245*action));
		offset.y += 0.06*sin(t*2.738);
	} else if (part == 144) {
		pose = around_z(-0.183*t+0.47*action);
	} else if (part >= 140 && part <= 145) {
		vec3 skull = vec3(-3.264,56.817,9.482)*0.05;
		mat3 turn = around_y(0.112*sin(t*1.753)+0.043*cos(stride))*around_x(0.063*sin(t*2.667)-0.174*action);
		float wave = t*2.319;
		offset += vec3(0.11*sin(wave),0.082*cos(wave)+0.184*action,0.078*sin(wave+0.57));
		offset += turn*(pivot-skull)-(pivot-skull);
		pose = turn;
		if (part == 140) {
			pose *= around_x(0.105*sin(t*3.183)+0.179*action+0.04*hit);
		} else if (part == 141 || part == 143) {
			float w = smoothstep(0.03,1.27,length(VERTEX-pivot));
			float curl = t*4.187+pivot.x*3.121+VERTEX.z*4.917;
			offset += turn*vec3(0.076*sin(curl),0.113*cos(curl),0.054*sin(curl+0.76))*w;
		} else if (part == 142) {
			float side = sign(pivot.x-skull.x);
			mat3 tilt = around_y(side*0.995-0.2967)*around_x(-0.228);
			pose *= tilt*around_z(side*t*0.831)*transpose(tilt);
		}
	} else if (part >= 146 && part <= 148) {
		// Each scale carries distance along the actual spine in the pivot's Y component.
		float u = part == 147 ? 1.0 : pivot.y;
		if (part == 148) {
			pulse += feedback ? 0.318*pow(0.5+0.5*cos(t*3.641-u*22.197),4.) : 0.024;
		}
		float wave = t*2.319-u*9.17;
		offset += vec3((0.11+0.106*u*u)*sin(wave),(0.082+0.037*u)*cos(wave)+0.184*action*(1.0-u),(0.078+0.128*u*u)*sin(wave+0.57));
		offset.y += 0.101*smoothstep(0.34,0.58,u);
		if (part == 147) {
			pose = around_x(0.237*sin(t*3.13))*around_z(0.18*cos(t*3.86));
		}
	}
}
