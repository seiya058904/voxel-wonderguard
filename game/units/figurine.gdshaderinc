// Both rigs use the same attributes, lighting, and pigment. Select the joint
// palette at compile time so a browser never links both in a single program.
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

// 0 = guardian. 1..7 = mite, dash, shell, wisp, bloom, ward, boss.
uniform int family = 0;
uniform int lineage = 0;
uniform bool bevel = true;
uniform bool feedback = true;
uniform float fracture_detail = 0.7;

varying flat vec4 state;
varying flat float pulse;
varying flat vec2 affliction;
varying vec3 paint_position;
#ifndef FOE_RIG
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
varying vec2 shell_projection;
#endif
#endif

mat3 around_x(float a) {
	float c = cos(a), s = sin(a);
	return mat3(vec3(1., 0., 0.), vec3(0., c, s), vec3(0., -s, c));
}

mat3 around_y(float a) {
	float c = cos(a), s = sin(a);
	return mat3(vec3(c, 0., -s), vec3(0., 1., 0.), vec3(s, 0., c));
}

mat3 around_z(float a) {
	float c = cos(a), s = sin(a);
	return mat3(vec3(c, s, 0.), vec3(-s, c, 0.), vec3(0., 0., 1.));
}

float stipple(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1171, 0.1297));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

void vertex() {
	int part = int(round(UV.x));
	paint_position = VERTEX * 20.0 + NORMAL * 0.21;
	vec3 pivot = vec3(UV2.x, UV.y, UV2.y);
	mat3 pose = mat3(1.0);
	vec3 offset = vec3(0.0);
	state = vec4(0.0);
	affliction = vec2(0.0);
#ifndef FOE_RIG
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	shell_projection = vec2(2.);
#endif
#endif
	// Use simulation time, including for the moving armour. Pausing works on the GPU too.
	float t = INSTANCE_CUSTOM.x;
	float angle = INSTANCE_CUSTOM.z;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// See Cast.Batch.portable. Mesh previews have no packed animation data.
	if (family == 0 && angle < 0.) {
		t += (-1. - angle) * 8.;
		if (part < 2 || part == 45 || part == 46 || part == 402) {
			angle = atan(MODEL_MATRIX[2].x, MODEL_MATRIX[2].z);
		}
	} else if (family != 0) {
		t = angle < 0. ? abs(t) : t + floor(angle) * 8.;
	}
#endif
	float breath = sin(2.1 * t);
	pulse = 0.85 + 0.15 * breath;
#ifndef FOE_RIG
	if (family == 0) {
		float kick = abs(INSTANCE_CUSTOM.y);
		bool second = INSTANCE_CUSTOM.y < 0.0;
		float heat = floor(INSTANCE_CUSTOM.w * 0.5);
		float windup = INSTANCE_CUSTOM.w - 2.0 * heat;
		if (part == 0) { pose = around_y(-angle); }
		else if (part == 1) { pose = around_y(-angle + t * 0.33); }
		else if (part >= 2) {
			// The carriage settles before release and catches the return
			// spring as the heavy parts decelerate. Also applied in Sockets.
			float spring = kick * (1. - kick);
			offset.y = breath * .019 - kick * .044 + spring * .157 - windup * .028;
			offset.z = -.098 * spring;
			if (part == 65 || (part >= 477 && part <= 479)) {
				vec3 neck = vec3(0.,1.68,.05);
				float watch = sin(1.61*t)*.14*(1.-max(windup,kick));
				mat3 head = around_y(watch) * around_x(.039*breath + .18*windup - .21*kick);
				offset += head*(pivot-neck) - (pivot-neck);
				pose = head;
				if (part == 65) {
					float twitch = smoothstep(.64,1.,sin(2.73*t + pivot.x));
					pose *= around_z(sign(pivot.x)*(twitch*(.17+.067*sin(t*12.63))+.19*kick));
				} else if (part == 478) {
					pose[1] *= 1.-.88*smoothstep(.931,.997,cos(t*1.73+2.81));
				} else if (part == 479) {
					pose *= around_z(.19*breath + .67*windup - .91*kick);
					pulse += .83 * windup;
				}
			} else if (part == 475 || part == 476) {
				// Follow the gun's trunnion before articulating the lower
				// casting or the tassel. The launch socket stays on CANNON.
				float force = second ? .13 * kick : kick;
				mat3 recoil = around_x(-.08 * force);
				vec3 axis = vec3(0., 1.0005, 0.);
				offset += recoil*(pivot-axis)-(pivot-axis);
				offset.z -= .19*force;
				offset.y -= .055*force;
				if (part == 475) {
					pose = recoil * around_x(.054 * breath + .071 * windup + .37 * smoothstep(.01,.73,force));
				} else {
					float lag = force*(1.-force);
					pose = recoil * around_x(.104 * sin(2.73*t+pivot.x) + .88*lag - .23*force);
				}
			} else if (part >= 37 && part <= 39) {
				vec3 neck = vec3(0., 2.413, -.154);
				mat3 turn = around_y(.086*sin(t*1.86)*(1.-max(kick, windup))) * around_x(.043*breath - .16*kick + .094*windup);
				pose = turn;
				offset += turn*(pivot-neck) - (pivot-neck);
				if (part == 38) {
					pose *= around_x(.116 + .071*breath + .29*kick + .074*windup);
				} else if (part == 39) {
					float tail = min(1., length(VERTEX-pivot)*1.71);
					offset.y += tail*.078*sin(4.*t + VERTEX.z*5. + pivot.y*4.7);
					offset.x += tail*.041*cos(3.2*t + VERTEX.z*8.);
				}
			} else if (part >= 481 && part <= 486) {
				if (part <= 483) {
					vec3 neck = vec3(0., 1.864, .008);
					float glance = .127*sin(1.41*t) - .073;
					mat3 head = around_y(glance*(1.-max(windup,kick))) * around_x(.059*breath+.131*windup-.115*kick);
					offset += head*(pivot-neck)-(pivot-neck);
					pose = head;
					if (part == 482) {
						pose[1] *= 1.-.931*smoothstep(.919,.996,cos(1.71*t+1.29));
					} else if (part == 483) {
						float lock = smoothstep(.0,.97,length(VERTEX-pivot));
						offset += lock*vec3(.081*sin(2.73*t+VERTEX.y*4.92+pivot.x*6.87),0.,.063*cos(t*3.2+VERTEX.y*4.1)-.167*kick);
					}
				} else if (part <= 485) {
					vec3 root=vec3(-.211,1.751,.036);
					pose=around_z(.039*breath-.181*windup+.111*kick)*around_y(.127*sin(2.31*t)+.21*kick);
					offset+=pose*(pivot-root)-(pivot-root);
					if (part==485) {
						offset.y+=.084*sin(3.14*t+pivot.x*7.13)+.11*windup;
						pose*=around_y(t*1.78);
						pulse+=.96*windup;
					}
				} else {
					float skirt=smoothstep(.0,.71,pivot.y-VERTEX.y);
					float wave=sin(3.1*t+pivot.x*5.36+pivot.z*4.12);
					offset.xz+=skirt*(VERTEX.xz*vec2(.036*wave+.062*windup-.046*kick) + vec2(.031*sin(t*2.7),.017*wave));
				}
			} else if (part==48 || part==488 || part==489) {
				vec3 neck=vec3(.1131,2.007,.3481);
				float look=(.139*cos(t*1.44)-.193)*(1.-max(kick,windup));
				mat3 head=around_y(look)*around_x(.047*breath+.173*kick-.123*windup);
				offset+=head*(pivot-neck)-(pivot-neck);
				pose=head;
				if (part==488) {
					pose[1]*=1.-.89*smoothstep(.941,.998,cos(t*1.84+.73));
				} else if (part==489) {
					float s=sign(pivot.x-neck.x);
					pose*=around_z(s*(.251*smoothstep(.63,1.,sin(2.69*t+s))-.27*kick));
				}
			} else if (part==490) {
				float tip=smoothstep(.0,.391,length(VERTEX-pivot));
				pose=around_y(.24*sin(3.67*t)+.27*kick);
				offset.y+=tip*(.054*sin(t*3.43+VERTEX.z*7.)+.079*windup);
			} else if (part==491 || part==56) {
				float side=sign(pivot.x);
				vec3 shoulder=vec3(side*.4205,1.0055,.0815);
				mat3 arm=around_x(-.134*windup+.087*kick+.063*sin(2.61*t+side))
					*around_z(side*(.081*sin(2.33*t+side)+.116*windup-.123*kick));
				offset+=arm*(pivot-shoulder)-(pivot-shoulder);
				pose=arm;
				if(part==56) {
					pose*=around_x(.093*cos(3.61*t+side)-.169*windup+.226*kick);
				}
			} else if (part==492) {
				float force=second ? .13*kick : kick;
				mat3 barrel=around_x(-.08*force);
				vec3 axis=vec3(0.,1.477,-.1335);
				offset+=barrel*(pivot-axis)-(pivot-axis);
				offset.z-=.19*force;
				offset.y-=.055*force;
				pose=barrel*around_z(t*3.44)*around_x(t*4.76);
				float spark=.814+.193*sin(23.46*t)+.274*windup;
				pose*=spark;
				pulse+=.76*windup;
			} else if (part==493) {
				float beat=fract(t*1.13+abs(pivot.x)*6.37+pivot.z*17.57);
				float up=sin(3.14159*beat);
				offset.xz+=pivot.xz*beat*.66;
				offset.y+=.647*up+.087*windup-.19*beat+.17*kick;
				pose*=smoothstep(.0,.34,up);
				pose[1]*=.37+up*.89;
				pulse+=.76*up;
			} else if ((part>=57 && part<=60) || part==494 || part==495) {
				float glide=sin(t*2.69);
				mat3 drift=around_x(.088*glide-.143*kick);
				vec3 center=vec3(0.,1.68,0.);
				offset+=drift*(pivot-center)-(pivot-center);
				offset.y+=glide*.089+.10*windup;
				if (part==58) {
					pose[1].y=1.-.91*smoothstep(.969,.99,cos(1.33*t+2.03));
				} else if (part==59) {
					float fin=sin(t*2.69-abs(VERTEX.x)*2.09);
					pose=around_z(sign(pivot.x)*(.274*fin+.183*windup-.221*kick));
				} else if (part==60 || part==495) {
					float tail=min(1.,length(VERTEX-pivot)*1.64);
					offset.x+=tail*.104*sin(t*2.69+VERTEX.z*3.61);
					offset.y+=tail*.091*cos(t*3.17+VERTEX.z*5.39);
					if (part==495) {
						float middle=1.-smoothstep(.03,.239,abs(VERTEX.x));
						offset.y+=middle*.059*sin(floor(t*19.31)+VERTEX.x*32.6);
						pulse+=1.4*windup+.37*sin(t*17.21);
					}
				} else if (part==494) {
					pose=around_y(1.4*t);
					offset.y+=.037*breath+.044*windup;
					pulse+=.83*windup;
				}
				pose=drift*pose;
			} else if (part==496) {
				float drop=fract(t*.73+pivot.y*1.81+pivot.z*.83);
				mat3 orbit=around_y(t*1.79+.56*windup);
				offset+=orbit*pivot-pivot;
				offset.y+=.31*sin(3.14159*drop)-.19*drop+.117*kick;
				pose=orbit*around_x(t*2.31);
				pose*=smoothstep(.0,.17,min(drop,1.-drop));
			} else if (part==487) {
				float h=clamp((VERTEX.y-pivot.y)/.913,0.,1.);
				float span=sin(h*3.14159);
				float breeze=sin(t*2.06-2.47*VERTEX.x)+.39*sin(3.48*t+6.73*h);
				offset.z+=span*(.063*breeze+.079*kick);
				offset.x+=span*.034*cos(t*2.31+3.52*h);
			} else if (part == 480) {
				float yaw = atan(pivot.x,pivot.z-.0155);
				offset.y += .048 * sin(4.0*t) + windup*.08;
				pose = around_y(yaw)*around_x(.064*breath-.22*windup+.32*kick)*around_y(-yaw);
			} else if ((part >= 351 && part <= 474) || (part >= 524 && part <= 529)) {
				#include "res://units/wonder_motion.gdshaderinc"
			} else {
			if (part == 3) { offset.z -= 0.155 * kick + 0.038 * windup; }
			else if (part == 4 || part == 5) {
				float s = part == 4 ? -1.0 : 1.0;
				pose = around_y(s * (windup * 0.22 - kick * 0.29));
				pose *= around_z(s * (0.06 * breath + kick * 0.19));
			}
			else if (part == 6) {
				offset.y += 0.072 * breath + windup * 0.06;
				pose = around_y(1.4 * t);
			}
			else if (part == 7 || part == 12) {
				pose = around_z((part == 7 ? 1.0 : -1.0) * (t * 0.64 + kick * 0.28));
			}
			else if (part == 8) { pose = around_x(t * 1.8 + kick * 1.5); }
			else if (part == 9) { pose = around_x(0.115 * sin(3.9 * t) + 0.29 * kick); }
			else if (part == 10) {
				pose[1].y = 1.0 - 0.9 * smoothstep(0.955, 0.995, cos(t * 1.7 + 2.5));
			}
			else if (part == 11) { offset.y *= 0.4; }
			if (part == 13 || part == 19) {
				float strength = ((part == 19) == second) ? kick : kick * 0.13;
				offset.z -= 0.19 * strength;
				offset.y -= 0.055 * strength;
				pose = around_x(-0.08 * strength);
			}
			else if (part == 14) { offset.y += 0.048 * sin(4.0 * t + pivot.z * 7.0) + windup * 0.08; }
			else if (part == 15 || part == 18) {
				pose = around_y((part == 15 ? 1.0 : -1.0) * (t * 0.8 + kick * 0.36));
			}
			else if (part == 16) { pose = around_z(sign(pivot.x) * (0.06 * breath + 0.3 * kick)); }
			else if (part == 17) { offset.y += 0.085 * windup + 0.02 * sin(13.0 * t); }
			else if (part == 20) {
				pose = around_z(t * .27 + .69 * windup + 1.18 * kick);
				offset.z -= .094 * kick;
			}
			else if (part == 32 || part == 33) {
				// The trichroic prism emits from all three orbiting glass tips.
				float spin = (part == 32 ? 1.0 : -1.0) * (t * 0.53 + kick * 0.13);
				pose = around_x(-0.38397) * around_z(spin) * around_x(0.38397);
			}
			else if (part == 35) {
				pose = around_y(t * 0.96 + kick * 0.32);
				offset.y += 0.083 * sin(t * 3.0 + pivot.y * 8.63) + 0.10 * windup;
			}
			else if (part == 44) {
				offset.y += 0.064 * breath;
				pose = around_z(0.44 * t + kick * 0.19);
			}
			else if (part == 52) {
				float draw_back = windup * .239 + .37 * sin(3.14159 * kick) - .084 * kick;
				offset.z -= draw_back;
				offset.y -= .306 * draw_back;
			}
			if (part == 76 || part == 99) {
				vec3 hinge = vec3(.31, .88, .0);
				mat3 turn = around_z(.034 * sin(2.11 * t) + .137 * windup - .19 * kick);
				offset += turn * (pivot - hinge) - (pivot - hinge);
				if (part == 99) { pose = around_y(t * 1.66 + .41 * kick); }
				pose = turn * pose;
			}
			else if ((part >= 77 && part <= 79) || (part >= 497 && part <= 500)) {
				vec3 center = vec3(.0, .51, .0);
				float trot = sin(4.67 * t);
				mat3 turn = around_z(.064 * trot + .116 * kick);
				offset += turn * (pivot - center) - (pivot - center);
				offset.y += .061 * abs(trot);
				if (part == 78 || part == 499) {
					float side = sign(pivot.x);
					float step_phase = 4.67*t;
					float stride = side * .69 * cos(step_phase);
					float swing = max(0., side * trot);
					// Roll the shoe through the stride and keep the sole out
					// of the turf as the knee leads the swing.
					turn = around_x(stride);
					offset = vec3(0.,.103*swing,.0);
					if (part == 499) {
						vec3 ankle = vec3(side*.252,.5735,0.);
						offset += turn * (pivot-ankle) - (pivot-ankle);
						pose = around_x(-stride*.64 - .29*swing);
					}
				} else if (part == 79) {
					pose = around_z(sign(pivot.x) * (.047 * breath + .15 * windup + .27 * kick));
				} else if (part == 497) {
					pose = around_z(.083*breath+.32*windup-.43*kick) * around_y(-.29*kick);
				} else if (part == 498) {
					pose[1].y -= .89*smoothstep(.967,.996,sin(1.93*t));
				} else if (part == 500) {
					float leaf = smoothstep(.36,.74,fract(t*.41+pivot.z*.33));
					float arc = sin(3.14159*leaf);
					pose = around_x(-.105) * around_z(.41 + 2.32*leaf) * around_x(.105);
					offset.y += arc * (.049 + .09*windup);
					offset.z += arc*VERTEX.x*.14;
				}
				pose = turn * pose;
			}
			else if (part == 80 || part == 100 || part == 501) {
				float flutter = t * 3.46 + pivot.y * 4.71 + pivot.z * 2.37;
				float wing = sin(12.47 * t + pivot.y * .97);
				offset += vec3(.087 * sin(flutter), .106 * cos(flutter) + .13 * windup, .072 * sin(flutter * .71) + .23 * kick);
				pose = around_y(.23*sin(.71*flutter)) * around_x(.14 * sin(flutter) - .14 * windup + .23 * kick);
				if (part != 80) {
					pose *= around_z((part==501 ? -1. : 1.) * (wing * .47 - .21 * kick));
				}
			}
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
			// The eaves and their fittings counter-rotate with the plinth.
			else if (part == 45) {
				pose = around_z(.13 * sin(t * 3.75 + pivot.x * 5.4) + .31 * kick);
			}
			else if (part == 46) {
				offset.x += (.073 * sin(4.1 * t + VERTEX.y * 4.09) + .11 * kick) * min(1., length(VERTEX - pivot));
			}
			// Most tools reuse wonder_motion through TowerRig.PORTABLE_DRIVES.
			// Keep the few releases that depend on a specific stroke or latch.
			else if (part == 127 || part == 128) {
				float draw = .16 * kick - .183 * windup - .141 * sin(kick * 3.14159);
				offset.z += part == 128 ? draw : draw * smoothstep(.0, .39, length(VERTEX - pivot));
			}
			else if (part == 235) {
				float strike = (pivot.x > 0.) == second ? kick : .31 * kick;
				pose = around_x(.11 * strike - (.12 + .11 * sign(pivot.x) * breath + .31 * windup) * (1. - kick));
			}
			else if (part == 236) { offset.y += -.043 * kick + .027 * sin(3.14159 * kick); }
			else if (part == 239) { pose *= max(.001, kick); }
			else if (part == 290) {
				float yaw = atan(pivot.x, pivot.z);
				float lift = .79 * smoothstep(.01, .43, max(windup, kick));
				pose = around_y(yaw) * around_x(lift) * around_y(-yaw);
			}
			else if (part == 293 || part == 294) {
				offset.y += .029 * breath + .31 * windup + .39 * kick;
				if (part == 293) {
					float released = (1. - smoothstep(.69, .98, kick)) * smoothstep(.0, .33, kick);
					offset.y -= .31 * released;
					pose[1].y *= 1. - released;
				} else {
					pose *= max(.001, kick + .41 * windup);
				}
			}
			else if (part == 320) { NORMAL = normalize(VERTEX - pivot); }
			else if (part == 321 || part == 322 || part == 329) {
				mat3 plane = around_x(1.27409) * around_z(.296706);
				float drive = part == 321 ? .61 : (part == 322 ? 1.91 : -1.31);
				pose = plane * around_z(drive * t + 1.41 * kick + .71 * windup) * transpose(plane);
			}
#else
			else if (part == 21) { offset.y += 0.055 * kick - 0.08 * windup; }
			else if (part == 22) { offset.y += 0.075 * kick; }
			else if (part == 23) { pose = around_z(sin(t * 4.0) * 0.055 + 0.15 * kick); }
			else if (part == 24) { pose = around_x(0.4 * t + kick * 0.8); }
			else if (part == 25) { pose = around_y(sign(pivot.x) * kick * 0.47); }
			else if (part == 26) { offset.x += sign(pivot.x) * (0.053 * windup + 0.096 * kick); }
			else if (part == 27) {
				if (lineage == 0) {
					// Jaw tips pivot while the other end of the spark stays
					// latched to the cube. Pin the ends, vary just the span.
					float side = sign(VERTEX.x);
					vec3 anchor = vec3(side*.375,.8285,0.);
					float alpha = side * (breath*.025 + .069*windup - .14*kick);
					vec3 arm = VERTEX-anchor;
					offset += (around_z(alpha)*arm - arm) * smoothstep(.204,.51,abs(VERTEX.x));
					offset.y += (.054*breath + .059*windup)*(1.-smoothstep(.208,.52,abs(VERTEX.x)));
				}
				float cycle = floor(t * 15.0);
				offset.y += sin(VERTEX.x * 23.0 + VERTEX.z * 13.0 + cycle * 12.9) * 0.023;
				offset.z += cos(VERTEX.y * 19.0 + cycle * 7.82) * 0.019;
				pulse += feedback ? 0.6 + 0.46 * sin(cycle * 23.06) : 0.2;
			}
			else if (part == 28) { pose = around_z(sign(pivot.x) * (breath * 0.025 + 0.069 * windup - 0.14 * kick)); }
			else if (part == 29) { pose = around_x(t * 1.37 + kick * 0.42); }
			else if (part == 30) { offset.x += sign(pivot.x) * (sin(t * 2.57) * 0.034 + 0.072 * kick); }
			else if (part == 31) { offset.y = 0.0; }
			else if (part == 34 || part == 45) {
				pose = around_z(0.13 * sin(t * 3.75 + pivot.x * 5.4) + 0.31 * kick);
				pose *= around_x(0.11 * cos(t * 2.7 + pivot.z * 6.3));
			}
			else if (part == 36 || part == 46) {
				float fall = min(1.0, length(VERTEX - pivot));
				offset.x += (0.073 * sin(4.1 * t + VERTEX.y * 4.09) + 0.11 * kick) * fall;
				offset.z += 0.083 * cos(3.2 * t + VERTEX.x * 2.1) * fall;
			}
			else if (part == 40) {
				float yaw = atan(pivot.x, pivot.z);
				pose = around_y(yaw) * around_x(breath * 0.105 + kick * 0.26 - windup * 0.27) * around_y(-yaw);
			}
			else if (part == 41) {
				float cloth = min(1.0, length(VERTEX - pivot) * 1.72);
				offset.z += cloth * (sin(t * 2.95 + VERTEX.x * 4.7) * 0.052 + kick * 0.065);
			}
			else if (part == 42) { pose = around_x(sin(2.6 * t) * 0.26 + kick * 0.22); }
			else if (part == 43) { pose = around_z(sign(pivot.x) * (sin(3.27 * t) * 0.18 + kick * 0.26)); }
			else if (part == 47) {
				offset.y += 0.048 * sin(4.0 * t + pivot.z * 7.0) + windup * 0.08;
				pose[1].y = 1.0 - 0.9 * smoothstep(0.968, 0.998, cos(t * 1.51 + 1.53));
			}
			else if (part >= 49 && part <= 51) {
				// A whale rocks at its shoulders. Keep the eye and flippers on this same frame.
				mat3 neck = around_x(0.041 * breath - 0.076 * kick + 0.035 * windup);
				vec3 origin = vec3(0., 1.01, 0.17);
				offset += neck * (pivot - origin) - (pivot - origin);
				if (part == 50) { pose = around_z(sign(pivot.x) * (sin(3.43 * t) * 0.24 + kick * 0.28)); }
				if (part == 51) { pose[1].y = 1.0 - 0.94 * smoothstep(0.987, 0.999, cos(t * 1.5 + 1.37)); }
				pose = neck * pose;
			}
			else if (part == 53) {
				pose = around_x(0.24 * sin(3.1 * t) + kick * 0.16);
				pose *= around_y(0.10 * cos(t * 2.3));
			}
			else if (part == 54) {
				float beat = sin(t * 8.6 + pivot.x * 9.1 + pivot.z * 5.3);
				offset.y += 0.044 * beat + 0.13 * kick - 0.057 * windup;
				pose[1].y += 0.17 * beat + 0.42 * kick;
			}
			else if (part == 55) {
				pose = around_z(sign(pivot.x) * (0.026 * breath + 0.27 * kick));
				offset.y += 0.12 * windup;
			}
			else if (part == 61) {
				pose = around_x(0.08 * sin(t * 2.56) + 0.23 * kick - 0.16 * windup);
				pose *= around_z(0.09 * cos(t * 2.56) - 0.17 * kick);
			}
			else if (part == 62) {
				float strand = min(1.0, length(VERTEX - pivot) * 1.53);
				offset.x += strand * 0.056 * sin(3.2 * t + VERTEX.y * 2.78 + pivot.x * 3.73);
				offset.z += strand * (0.071 * cos(3.63 * t + VERTEX.y * 5.47) - kick * 0.13);
			}
			else if (part == 63) {
				pose = around_y(t * 1.16 + kick * 0.21);
				offset.y += 0.103 * sin(3.12 * t + VERTEX.y * 4.41);
			}
			else if (part == 64) {
				float spill = min(1.0, length(VERTEX - pivot) * 1.47);
				offset.x += spill * 0.106 * sin(t * 2.56 + pivot.x * 18.64 + VERTEX.y * 4.83);
				offset.z += spill * 0.084 * cos(t * 2.23 + pivot.x * 19.78 + VERTEX.y * 3.31);
				pose = around_z(sign(pivot.x) * (windup * 0.071 - kick * 0.18));
			}
			else if (part == 66) {
				pose = around_z(sign(pivot.x) * (0.113 * sin(3.27 * t) + 0.24 * windup - 0.43 * kick));
				pose *= around_y(sign(pivot.x) * (0.158 * cos(3.27 * t) - 0.17 * kick));
			}
			else if (part >= 67 && part <= 70) {
				vec3 center = vec3(0., 1.06, .0);
				mat3 tilt = around_z(.063 * sin(t * 3.9)) * around_x(.028 * breath + .073 * kick);
				offset += tilt * (pivot - center) - (pivot - center);
				offset.y += .031 * cos(4.1 * t) + windup * .037;
				if (part == 67 && pivot.y > 1.1) {
					pose[1].y += .06*breath - .39*windup + .26*kick;
					pose[0].x += .18*windup - .15*kick;
				}
				if (part == 68) {
					pose[1].y -= .56 * smoothstep(.91, .98, sin(2.3 * t));
				}
				if (part == 69) {
					float reach = length(VERTEX - pivot);
					float fall = smoothstep(.07,.56,reach);
					float curl = sin(t * 4.1 + pivot.x * 8.1 + pivot.z * 9.3 - reach * 6.2);
					pose = around_z(sign(pivot.x) * fall * (.18 * curl - .13*windup + .22*kick));
					offset.y += fall * (.047 * curl + .044 * kick);
					offset.z += fall * (.033 * sin(t * 5.4 + VERTEX.x * 8.1) + .034 * windup);
				}
				if (part == 70) {
					float side = sign(pivot.x);
					float pulse_arm = (second == (side > 0.)) ? kick : .23 * kick;
					pose = around_x(.13 * sin(t * 5.3 + side) - .25 * windup + .57 * pulse_arm);
					pose *= around_y(-side * (.11 * windup + .16 * pulse_arm));
				}
				pose = tilt * pose;
			}
			else if (part == 71) {
				pose = around_z(2.23 * t + 1.21 * kick);
				offset.y += .068 * sin(4.31 * t + pivot.x * 2.08);
				offset.z += .091 * kick;
			}
			else if (part == 72 || part == 73) {
				vec3 center = vec3(0., 1.02, .0);
				mat3 turn = around_y(.107 * sin(t * 1.77)) * around_z(.044 * cos(t * 2.11) - .13 * windup);
				offset += turn * (pivot - center) - (pivot - center);
				// Project the helmet onto the moving head. Its interior stays
				// depth-writing, with no ordered transparency pass over the eyes.
				vec3 rel = turn * (VERTEX - vec3(0.,1.3465,0.));
				shell_projection = (mat3(MODELVIEW_MATRIX) * rel).xy / max(.001,.61 * length(MODELVIEW_MATRIX[0].xyz));
				if (part == 73) { pose[1].y -= .93 * smoothstep(.974, .998, cos(t * 1.4 + .63)); }
				pose = turn * pose;
			}
			else if (part == 74) {
				pose = around_x(.12 * sin(t * 2.6) - .26 * windup + .34 * kick);
				pose *= around_z(.11 * sin(t * 3.2));
			}
			else if (part == 75) {
				float lag = length(VERTEX - pivot);
				float fall = smoothstep(.073,1.,lag);
				offset.y += fall * .091 * sin(3.23*t-lag*5.8);
				pose = around_y(.31 * sin(t*2.86-2.3*lag) + .37*kick);
				pose *= around_z(.24*fall*sin(2.86*t-4.1*lag) - .14*windup);
			}
			else if ((part >= 81 && part <= 84) || (part >= 502 && part <= 504)) {
				float float_t = 2.67 * t;
				vec3 center = vec3(0., 1.16, .0);
				mat3 bob = around_x(.061 * sin(float_t) + .16 * windup - .14 * kick);
				offset.y += .086 * sin(float_t) + .057 * windup + .136 * kick;
				if (part == 82 || part == 83 || part == 502 || part == 504) {
					vec3 neck = vec3(.0,1.231,.51);
					offset += bob*(neck-center) - (neck-center);
					center = neck;
					bob *= around_z(.107*cos(float_t)+.11*kick) * around_y(.103*sin(t*1.71));
					if (part == 502) {
						float flop = .28*sin(float_t+.49+pivot.x) - .44 * windup + .49*kick;
						pose = around_z(sign(pivot.x)*flop);
					}
					if (part == 504) { pose[1].y *= .94+.19*sin(t*3.11)-.39*kick; }
					if (part == 83) { pulse += .37*windup + .26*kick; }
				}
				offset += bob*(pivot-center)-(pivot-center);
				if (part == 503) {
					pose = around_z(.16*sin(4.93*t+.71)+.24*kick)*around_x(.17*sin(float_t)+.37*kick-.18*windup);
				}
				if (part == 84) {
					float trot = 4.53*t + 1.57*sign(pivot.x*pivot.z);
					pose = around_x(.46*sin(trot)+.17*sign(pivot.z)+.31*kick);
					pose *= around_z(sign(pivot.x)*.116*cos(trot));
				}
				pose = bob * pose;
			}
			else if (part == 85) {
				float interval = fract(t*.94+pivot.x*6.11+pivot.z*1.74);
				offset.y -= .52*interval*interval;
				offset.x -= .067*interval;
				pose *= smoothstep(.0,.24,interval)*(1.-smoothstep(.79,.99,interval));
				pose[1] *= 1.+.37*interval;
			}
			else if (part == 86) {
				float arc = sin(11.61 * t + pivot.y * 6.51 + pivot.x * 2.14);
				pose = around_z(.11 * arc);
				pose[1].y *= .77 + .21 * arc + .39 * kick;
				pulse += feedback ? .27 * arc + .61 * windup : .04;
			}
			else if (part == 505) {
				float puff = sin(2.53*t+2.61*pivot.x+4.16*pivot.z);
				offset.y += .066*puff+.097*windup-.046*kick;
				offset.x += .067*cos(t*1.73+pivot.x*3.23);
				pose *= .97+.073*puff+.131*windup;
			}
			else if ((part >= 87 && part <= 92) || (part >= 506 && part <= 508)) {
				vec3 center = vec3(.0, 1.23, .17);
				float flight = t * 4.7;
				mat3 bob = around_x(.042 * sin(flight) + .041 * windup - .061 * kick);
				offset += bob * (pivot - center) - (pivot - center);
				offset.y += .063 * sin(flight) + .063 * windup;
				offset.z += .039 * cos(flight) - .107 * kick;
				if (part == 88) { offset.z -= .04 * kick; }
				if (part == 89 || part == 90) {
					float wing = t * 27.17 - (part == 89 ? .0 : .37);
					float side = sign(pivot.x);
					float span = length(VERTEX-pivot);
					float phase = wing - span * .71;
					float flex = sin(phase);
					pose = around_y(side * (.69 * flex + .16*windup - .31 * kick));
					pose *= around_z(side * (.23 * cos(phase) + .071*sin(2.*phase) + (part == 89 ? 1. : -1.) * (.14 * windup - .16 * kick)));
					pose *= around_x(.17*cos(phase) + .12*flex);
				}
				if (part == 506) { pose[1] *= 1.-.91*smoothstep(.961,.996,cos(2.44*t+1.79)); }
				if (part == 507) {
					pose = around_x(.044+.031*sin(flight)+.13*windup+.17*kick);
					offset.z -= .04*kick;
				}
				if (part == 508) {
					pose = around_y(.21*sin(flight*.7+pivot.x*3.41)+.31*windup*sign(pivot.x));
					pose *= around_x(.124*sin(flight*.67+pivot.x*4.37)-.11*kick);
				}
				if (part == 91) {
					pose = around_z(t * .56 + kick * .34);
					pulse += heat * .047;
				}
				if (part == 92) {
					pose = around_x(.21 * sin(flight + pivot.x * 3.57) + .2 * kick);
					pose *= around_z(.08 * sin(t * 3.61));
				}
				pose = bob * pose;
			}
			else if ((part >= 93 && part <= 98) || (part >= 509 && part <= 511)) {
				vec3 center = vec3(-.16, .53, .0);
				float inhale = t * 2.41;
				mat3 turn = around_y(.12 * sin(inhale) + .21 * windup - .36 * kick);
				offset += turn * (pivot - center) - (pivot - center);
				offset.y += .029 * cos(inhale);
				if (part == 94) {
					pose = around_x(.17*cos(inhale) + .43*windup - .39*kick);
					pose *= around_y(-.19*windup + .27*kick);
					offset.z += .21*kick;
				}
				if (part == 95) {
					pose = around_y(sign(pivot.x) * (.036 * breath + .29 * windup - .47 * kick));
					pose *= around_z(sign(pivot.x) * (.11 * cos(inhale) + .17 * kick));
				}
				if (part == 96) {
					float fall = min(1., length(VERTEX - pivot) * 1.44);
					offset.x -= fall * (.071 * sin(t * 4.67 + VERTEX.z * 5.9) + .11 * kick);
					offset.y += fall * .093 * cos(t * 4.13 + VERTEX.x * 6.71);
				}
				if (part == 97) {
					float drift = sin(t * 2.87 + pivot.x * 3.41 + pivot.y * 1.31);
					offset.y += .087 * drift + .13 * windup;
					offset.z += .19 * kick;
					pose = around_x(.19 * drift + .41 * kick);
					pose *= around_z(.113 * breath + .26 * windup);
				}
				if (part == 98) {
					float fall = min(1., length(VERTEX - pivot));
					offset.y += fall*.115*sin(2.71*t+VERTEX.x*3.71);
					pose = around_y(.29*sin(inhale+.61)-.31*kick);
					pose *= around_z(.14*sin(2.16*t+VERTEX.x*1.71)+.13*windup);
				}
				if (part == 509) { pose[1] *= .9 + .14*sin(3.41*t) - .34*kick; }
				if (part == 510) { pose[1] *= 1.+.093*breath-.27*windup+.19*kick; }
				if (part == 511) {
					float a = length(VERTEX-pivot);
					offset.y += a*(.12*cos(4.17*t-8.29*a)+.19*kick);
					offset.z += a*.157*cos(3.89*t-6.17*a);
				}
				pose = turn * pose;
			}
			else if (part == 101) {
				pose = around_y(.27 * sin(t * 2.74) * (1.0 - windup));
				pose *= around_x(-.28 * kick);
				offset.y += .034 * windup;
			}
			else if (part == 102) {
				offset.x += sign(pivot.x) * (.024 * windup + .09 * kick);
				pose = around_z(sign(pivot.x) * (.081 * windup - .21 * kick));
			}
			else if (part == 103) {
				pose = around_z(sign(pivot.x) * (.063 * breath + .12 * windup - .36 * kick));
				offset.y += .053 * windup;
			}
			else if (part == 104) {
				pose = around_z(sign(pivot.x) * (.074 * breath + .23 * windup - .39 * kick));
				offset.x += sign(pivot.x) * .073 * kick;
			}
			else if (part == 105) {
				pose = around_y(sign(pivot.x) * (.14 * breath + .27 * windup - .28 * kick));
				offset.y += .02 * heat / 4.;
			}
			else if (part == 106) {
				float open = .083 * sin(t * 2.51 + pivot.x * 6.37) - .17 * kick + .11 * windup;
				pose = around_z(sign(pivot.x) * open);
				pose *= around_x(.063 * cos(t * 3.17 + pivot.z * 5.71));
			}
			else if (part == 107) {
				float s = smoothstep(.17, .77, pivot.y) * (1. - smoothstep(1.8, 2.29, pivot.y));
				float wave = sin(t * 2.19 - pivot.y * 4.17);
				offset += vec3(pivot.x, .0, pivot.z) * s * (.057 * wave + .057 * windup - .061 * kick);
				offset.y += s * (.026 * cos(t * 2.19 - pivot.y * 4.17) + .044 * kick);
				pose = around_y(.039 * wave * s);
			}
			else if (part == 108) {
				float tail = min(1., length(VERTEX - pivot) * 1.34);
				offset.z += tail * (.079 * cos(t * 3.71 + VERTEX.y * 6.11) - .14 * kick);
				offset.x += tail * .056 * sin(t * 3.04 + VERTEX.y * 5.81);
			}
			else if (part == 109) {
				pose = around_z(sign(pivot.x) * (.053 * sin(t * 2.63 + .73 * sign(pivot.x)) + .14 * windup - .21 * kick));
				pose *= around_y(.073 * sin(t * 3.76 + pivot.x * 3.71));
			}
			else if ((part >= 110 && part <= 159) || (part >= 512 && part <= 519)) {
				#include "res://units/grove_motion.gdshaderinc"
			}
			else if ((part >= 160 && part <= 219) || (part >= 520 && part <= 523)) {
				#include "res://units/expedition_motion.gdshaderinc"
			}
			else if (part >= 220 && part <= 279) {
				#include "res://units/troupe_motion.gdshaderinc"
			}
			else if (part >= 280 && part <= 339) {
				#include "res://units/armada_motion.gdshaderinc"
			}
			else if (part >= 340 && part <= 350) {
				#include "res://units/foundry_motion.gdshaderinc"
			}
#endif
			}
			// A narrow wave runs from the power source to the front, then
			// travels back along the battery while it cools.
			float path = clamp(.31 * VERTEX.y + .19 * VERTEX.z, .0, 1.);
			float travel = max(windup,kick);
			float current = 1. - smoothstep(.06,.33,abs(path-travel));
			pulse += ((.93 * kick + .31 * windup) + 1.11 * travel * current)
				* (feedback ? 1. : .12) + heat * .064;
		}
	}
#else
	if (family != 0) {
		float stride = INSTANCE_CUSTOM.y;
		float hit = INSTANCE_CUSTOM.z;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		hit = hit < 0. ? (INSTANCE_CUSTOM.x < 0. ? .79 : 0.) : 2. * fract(hit);
#else
		if (hit < 0.) { hit = float((int(-hit) - 1) >> 8) / 15.; }
#endif
		if (!feedback) { hit = 0.; }
		int flags = int(INSTANCE_CUSTOM.w);
		float action = min(1.,fract(INSTANCE_CUSTOM.w) * 2.0408163);
		bool giant = family == 7;
		bool ice = (flags & 1) != 0;
		bool burn = (flags & 2) != 0;
		bool stun = (flags & 4) != 0;
		bool shield = (flags & 8) != 0;
		bool rage = (flags & 16) != 0;
		affliction = vec2((flags & 32) != 0 ? 1.0 : 0.0, (flags & 64) != 0 ? 1.0 : 0.0);
		state = vec4(hit, stun ? 1.0 : ice ? 0.75 : 0.0, burn ? 1.0 : rage ? 0.52 : 0.0, shield ? 1.0 : 0.0);
		float size = giant ? 2.6 : 1.0;
		float gait = sin(stride);
		float step_height = family == 2 ? .081 : (family == 3 ? .037 : .054);
		float lift = abs(gait) * step_height * size;
		if (!giant) {
			float contact = pow(max(.0,1.-abs(gait)),2.);
			lift -= contact * (family == 6 ? .027 : .013);
			if (stun) lift *= .18;
		}
		bool chassis = lineage == 0 && (family == 1 || family == 3 || family == 5);
		if (chassis) { lift *= .27; }
		float side = part == 1 || part == 4 || part == 11 ? -1.0 : 1.0;
		if (part == 1 || part == 2) {
			// Retraction on the planted half of the step opposes forward travel.
			// Long greaves and the little paper feet have different arcs.
			float pass = max(0., gait * side);
			float gait_scale = stun ? .18 : 1.;
			float reach = (giant ? .355 : (family == 1 ? .149 : .193)) * gait_scale;
			float heel = smoothstep(.0,.63,pass);
			float toe = (.034 + .317 * heel) * side * cos(stride) * gait_scale;
			offset.z -= side * reach * cos(stride);
			offset.y += pass * (.57 + .43 * pass) * size * (giant ? .108 : .147) * gait_scale;
			pose = around_x(toe);
			if (giant && lineage == 0) {
				float march = stride + pivot.z * 0.32;
				offset.z = -side * .24 * cos(march);
				offset.y = 0.0;
				pose = around_z(sign(pivot.x) * max(0.0, sin(march) * side) * 0.23);
			}
		} else {
			offset.y += lift + 0.021 * size * breath;
			offset.x += 0.024 * size * gait;
			if (chassis) { offset.x *= .34; offset.y *= .76; }
			if (part == 3) { pose = around_y(sin(stride * 0.7) * 0.38) * around_x(0.1 * cos(stride)); }
			else if (part == 4 || part == 5) { pose = around_z(0.34 * side * sin(t * 7.0)); }
			else if (part == 6) { offset.y += 0.092 * sin(t * 3.1 + pivot.x * 3.0); }
			else if (part == 7) { pose = around_y(t * 1.4); }
			else if (part == 8) { pose[1].y = 1.0 - 0.8 * smoothstep(0.969, 0.998, cos(t * 1.8 + 1.4)); }
			else if (part == 9) { pose = around_x(0.12 + sin(t * 4.0) * 0.10 + hit * 0.10 + action * 0.26); }
			else if (part == 10) { pose = around_z(t * 0.35); }
			else if (part == 11 || part == 12) {
				float wave = -side * .39 * cos(stride + .19);
				if (family == 6) {
					wave -= .63 * action;
					offset.y += .093 * action;
				}
				pose = around_x(wave + hit * .19);
			}
			// Keep the rigid parts of one body together. Animated attack ports
			// use the same pivot, timing and windup on both rendering backends.
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
			else if (part == 16) { pose = around_x(.75 * stride); offset = vec3(0.); }
			else if (part == 25) { offset = vec3(0.); }
			else if (part == 21 || part == 23 || part == 65 || part == 284) {
				pose = (part == 23 || part == 65) ? around_y(t*5.31) : around_z(t*7.81);
			} else if (part == 17 || part == 18 || part == 45 || part == 66 || part == 287) {
				pose = around_z(sign(pivot.x)*(.46+.17*action)*sin(t*20.3+pivot.z));
			} else if (part == 49 || part == 56 || part == 71) {
				pose = around_x(.1*gait - .52*action + .14*hit);
				offset.y += .1*action;
			}
#else
			else if (part == 13) { pose = around_z(0.085 * gait + hit * 0.12); }
			else if (part == 14) { pose = around_x(0.16 * cos(5.0 * t) + gait * 0.19); }
			else if (part == 15) { pose = around_y(-t * 0.87); }
			else if (part == 16) { pose = around_x(stride * 0.75); offset = vec3(0.0); }
			else if (part == 17 || part == 18) {
				float beat = sin(t * 35.0 + (part == 18 ? .44 : .0));
				pose = around_z(sign(pivot.x) * beat * (.64 + .11 * action));
				pose *= around_y(sign(pivot.x) * (.24 * action + .084 * cos(t * 35.)));
			}
#endif
			if (part == 19 || part == 20) {
				float open = smoothstep(.07, .87, action);
				pose = around_y(sign(pivot.x) * (sin(3.0 * t) * .13 + .065 + hit * .15 + open * .38));
				pose *= around_x(-open * .51);
			}
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
			else if (part == 21) { pose = around_z(1.7 * t); }
			else if (part == 22) { offset.y += 0.038 * sin(t * 5.0 + pivot.z); }
			else if (part == 23) { pose = around_y(t * 4.3); }
			else if (part == 24) { pose = around_y(sign(pivot.x) * 0.08 * sin(2.67 * t)); }
			else if (part == 25) { offset = vec3(0.0); }
			else if (part == 26) {
				float fall = min(1.0, length(VERTEX - pivot));
				offset.x += fall * 0.101 * sin(t * 2.91 + VERTEX.z * 4.87);
				offset.y += fall * 0.061 * cos(t * 3.47 + VERTEX.x * 5.5);
				offset.z += fall * 0.105 * cos(t * 3.24 + VERTEX.y * 6.8);
			}
#endif
			if (part == 27 || part == 28 || part == 50) {
				float swing = (part == 27 ? 1.0 : -1.0);
				pose = around_x(swing * cos(stride) * (rage ? 0.32 : 0.18) - 0.088 * hit - action * 0.75);
				pose *= around_z(0.051 * sin(t * 3.0));
				if (part == 27) {
					pose *= around_z(-.29 * action);
					pulse += feedback ? .38 * action : .0;
				}
				if (part == 50) {
					float plume = sin(t * 9.41 + VERTEX.x * 14.43 + VERTEX.z * 5.29);
					float fall = smoothstep(0.39, 0.98, VERTEX.y - pivot.y + 0.71);
					offset.y += fall * 0.11 * plume;
					offset.x += fall * 0.064 * sin(t * 7.44 + VERTEX.y * 5.67);
					pulse += feedback ? 0.36 * plume : 0.0;
				}
			}
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
			else if (part == 29) {
				float fall = min(1.0, length(VERTEX - pivot) * 2.1);
				offset.y += fall * sin(4.44 * t + VERTEX.z * 7.0) * 0.043;
				offset.z += fall * cos(5.71 * t + VERTEX.y * 6.0) * 0.048;
			}
			else if (part == 30) {
				pose = around_x(0.13 * sin(t * 3.0) + 0.18 * gait);
				offset.y += 0.1 * cos(t * 2.63);
			}
#endif
			else if (part == 31) {
				float swing = t * (rage ? 3.05 : 2.35) + sign(pivot.x) * 1.32 + pivot.z;
				pose = around_z(sign(pivot.x) * (.48 * sin(swing) + .15 * cos(swing * .5) + .06 + action * .57));
				pose *= around_y(sign(pivot.x) * 0.21 * cos(swing));
			}
			else if (part == 32) { pose = around_y(t * 0.49); }
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
			else if (part == 33) { pose = around_z(sign(pivot.x) * sin(t * 7.03) * 0.37); }
			else if (part == 34) {
				offset.y += 0.066 * sin(t * 3.33 + pivot.z * 2.04);
				offset.z += 0.12 * sin(t * 4.8 + pivot.x * 4.78);
			}
			else if (part == 35) { pose[1].y = 1.0 - max(.43 * hit, .84 * smoothstep(.987, .999, cos(t * 1.22 + .56))); }
			else if (part == 36) {
				float surf = 2.9 * t + pivot.x * 4.1 + pivot.z * 3.27;
				offset = vec3(0.042 * sin(surf), 0.045 * cos(surf), 0.078 * cos(surf));
				pose[1].y += 0.24 * sin(2.0 * surf);
			}
			else if (part == 37) {
				float fall = fract(t * 1.56 + 7.66 * pivot.x + 13.64 * pivot.z);
				pose[1].y = 0.15 + sin(3.14159 * fall);
				offset.y -= 0.41 * fall;
			}
			else if (part == 38) {
				pose = around_z(0.071 * sin(t * 2.3 + pivot.x * 5.3));
				pose *= around_x(0.09 * sin(t * 3.57 + pivot.x * 6.6));
			}
			else if (part == 39) {
				float tail = min(1.0, length(VERTEX - pivot) * 1.98);
				offset.x += 0.046 * tail * sin(3.5 * t + VERTEX.z * 7.73);
				offset.z += 0.058 * tail * cos(4.1 * t + VERTEX.x * 5.57);
			}
			else if (part == 40) {
				pose = around_y(0.15 * sin(t * 3.57)) * around_z(0.05 * cos(t * 2.96));
				float tail = lineage == 2 ? smoothstep(0.66, 1.27, length(VERTEX - pivot)) : 0.0;
				offset.z -= 0.096 * tail * cos(t * 4.37 + VERTEX.x * 7.6);
				offset.y += 0.073 * tail * sin(t * 3.27 + VERTEX.x * 6.4);
			}
			else if (part >= 41 && part <= 43) {
				vec3 anchor = vec3(0.0, 0.48, 0.0);
				float air = 0.037 * sin(4.6 * t) + 0.064 * cos(2.0 * stride) + 0.067 * hit;
				vec3 swell = vec3(air, -0.51 * air, air);
				offset += swell * (pivot - anchor);
				pose[0].x += swell.x;
				pose[1].y += swell.y;
				pose[2].z += swell.z;
				if (part == 42) { pose[1].y *= 1.0 - 0.91 * smoothstep(0.976, 0.998, cos(1.93 * t + 1.33)); }
				if (part == 43) { offset += 1.44 * air * (pivot - anchor); }
			}
			else if (part == 44) {
				float scoot = 1.52 * stride + 8.31 * pivot.z + 1.04 * sign(pivot.x);
				pose = around_x(0.35 * sin(scoot)) * around_z(sign(pivot.x) * (0.19 * cos(scoot) - 0.11));
				offset.y -= lift * 0.73;
			}
			else if (part == 45) {
				float flap = sin(17.3 * t);
				pose = around_z(sign(pivot.x) * flap * 0.52);
				pose *= around_y(sign(pivot.x) * 0.18 * cos(17.3 * t));
			}
			else if (part == 46) {
				float beat = sin(4.83 * t);
				pose[0].x = 1.0 + beat * 0.094;
				pose[2].z = pose[0].x;
				pose[1].y = 1.0 - beat * 0.14;
			}
			else if (part == 47) {
				float tail = min(1.0, length(VERTEX - pivot) * 1.57);
				offset.x += tail * 0.083 * sin(4.4 * t + VERTEX.y * 6.86 + pivot.z * 13.56);
				offset.z += tail * 0.076 * cos(3.77 * t + VERTEX.y * 7.87 + pivot.x * 5.57);
			}
			else if (part == 48) {
				vec3 axis = pivot - vec3(0., .63, -.07);
				offset += axis * (0.11 * sin(t * 4.48 + pivot.z * 9.1) + 0.18 * hit);
			}
			else if (part == 49) {
				pose = around_x(0.061 * gait - hit * 0.24 - 0.52 * action) * around_y(sign(pivot.x) * 0.11 * cos(stride));
				offset.y += action * 0.138;
			}
			else if (part == 51) {
				float fall = min(1.0, length(VERTEX - pivot) * 1.39);
				offset.x += fall * 0.083 * sin(3.4 * t + VERTEX.z * 4.37);
				offset.y += fall * 0.071 * cos(3.1 * t + VERTEX.x * 4.53);
				offset.z -= fall * (0.043 * sin(3.67 * t) + 0.11 * action);
			}
			else if (part == 52) {
				pose = around_x(gait * sign(pivot.x) * 0.13) * around_z(sign(pivot.x) * 0.047 * sin(t * 3.42));
			}
			else if (part == 53) {
				pose = around_x(0.071 * sin(3.41 * t) + 0.063 * gait + hit * 0.087);
				pose *= around_y(0.067 * sin(2.46 * t));
			}
			else if (part == 54) {
				float fall = min(1.0, length(VERTEX - pivot) * 1.69);
				offset.z -= fall * (0.091 * sin(3.44 * t + VERTEX.y * 6.12) + 0.106 * action);
				offset.x += fall * 0.094 * cos(4.41 * t + VERTEX.y * 4.15);
			}
			else if (part == 55) {
				pose = around_z(0.082 * sin(t * 4.27)) * around_x(0.074 * sin(t * 2.71));
				pulse += feedback ? 0.23 * sin(7.57 * t) : 0.0;
			}
			else if (part == 56) {
				pose = around_y(sign(pivot.x) * (0.086 * sin(4.78 * t) + 0.58 * action));
				pose *= around_x(-0.63 * action + 0.16 * cos(t * 3.74));
				offset.y += action * 0.11;
			}
#endif
			if (part == 57 || part == 58 || part == 62) {
				float spring = 0.037 * sin(2.0 * stride + 0.54) + 0.021 * breath;
				if ((flags & 128) != 0) {
					float u = 1.0 - action;
					spring += (0.034 * cos((u - 0.36) * 21.0) + 0.051) * (1.0 - smoothstep(.36, 1.0, u));
				}
				vec3 anchor = vec3(0., 1.03, 0.);
				vec3 squash = vec3(spring, -spring * 1.51, spring);
				offset += squash * (pivot - anchor);
				if (part == 58) {
					pose = around_z(0.074 * sin(2.0 * stride + 0.25) + 0.14 * action);
					offset.y += 0.059 * abs(sin(2.0 * stride));
				} else {
					pose[0].x += squash.x;
					pose[1].y += squash.y;
					pose[2].z += squash.z;
					if (part == 62) { pose *= around_z(sign(pivot.x) * (hit * 0.16 + action * 0.14)); }
				}
			}
			else if (part == 59 || part == 60) {
				// The contact point follows the fixed jaw. Keep in lockstep with boss_stack().
				float swing = sign(pivot.x) * 0.39 * cos(stride * 0.65 + 0.78) - 0.065;
				if ((flags & 128) != 0) {
					float u = 1.0 - action;
					float press = mix(-0.68, 0.46, smoothstep(0.0, 0.29, u));
					swing = mix(press, swing, smoothstep(0.44, 1.0, u));
					float planted = smoothstep(.17, .29, u) * (1.0 - smoothstep(.44, .59, u));
					offset.y *= 1.0 - planted;
				} else {
					swing = mix(swing, -0.68, action);
				}
				pose = around_x(swing);
				if (part == 60) {
					float gap = 0.16 * sin(t * 4.0 + pivot.x) - action * 0.19;
					vec3 hinge = vec3(sign(pivot.x) * 1.76, 1.29, 1.44);
					offset += pose * (hinge - pivot - around_x(gap) * (hinge - pivot));
					pose *= around_x(gap);
				}
			}
			else if (part == 61) {
				float phase = stride * 1.43 + pivot.z * 2.81 + sign(pivot.x) * 1.41;
				float step_height = max(0., sin(phase));
				pose = around_z(sign(pivot.x) * (0.079 * step_height - 0.014));
				pose *= around_y(sign(pivot.x) * 0.17 * cos(phase));
				offset.y = 0.087 * step_height;
			}
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
			else if (part == 63 || part == 64) {
				float bop = .088 * cos(2.0 * stride) - .11 * hit;
				pose = around_z(0.12 * gait);
				pose[1].y += bop;
				if (part == 64) { pose *= around_z(.19 * sin(stride + .51)) * around_x(.12 * cos(stride)); }
			}
			else if (part == 65) {
				pose = around_y(t * 2.11 + stride * .13);
				offset.y += .016 * sin(t * 8.);
			}
			else if (part == 66) {
				float flap = sin(t * 24.31 + pivot.z * 1.97);
				pose = around_z(sign(pivot.x) * (.41 + .16 * action) * flap);
				pose *= around_y(sign(pivot.x) * (.11 * cos(t * 24.31) + .16 * action));
			}
			else if (part == 67) {
				pose[1].y = 1.0 + .19 * sin(t * 3.94 + pivot.x * 14.31);
			}
			else if (part == 68 || part == 69) {
				float phase = stride + (part == 69 ? pivot.x * 4.17 + 2.63 : 0.);
				float bounce = abs(sin(phase));
				float spread = .197 * cos(phase * 2.) + hit * .14;
				pose[0].x += spread;
				pose[2].z += spread;
				pose[1].y -= spread * 1.34;
				offset.y = (.14 + (part == 69 ? .051 : .0)) * bounce;
				offset.x += .057 * cos(t * 3.71 + pivot.z * 5.91);
			}
			else if (part == 70) {
				pose = around_x(.17 * sin(stride + .54) - .13 * hit);
				pose *= around_z(.13 * sin(3.64 * t));
			}
			else if (part == 71) {
				pose = around_x(.19 * sin(stride) - .47 * action) * around_y(.12 * cos(stride) - .39 * action);
				offset.y += .13 * action;
				offset.z += .18 * hit;
			}
			else if (part == 72) {
				float flight = fract(t * 1.74 + pivot.x * 5.87 + pivot.y * 4.23);
				offset.y = .11 * sin(3.14 * flight) - .27 * flight;
				offset.z -= .17 * flight;
				pose *= 1. - .86 * flight;
			}
#endif
			else if (part >= 73 && part <= 81) {
				#include "res://units/foe_detail.gdshaderinc"
			}
			else if (part >= 96 && part < 150) {
				#include "res://units/wild_motion.gdshaderinc"
			}
			else if (part >= 150 && part < 200) {
				#include "res://units/toy_motion.gdshaderinc"
			}
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
			else if (part >= 280 && part < 320) {
				#include "res://units/abyss_motion.gdshaderinc"
			}
#endif
			else if (part >= 320 && part < 336) {
				#include "res://units/abyss_boss.gdshaderinc"
			}
		}
		if (family == 2 || (family == 4 && lineage != 7)) {
			float wave = t * (2.53 + .17*float(lineage));
			float hover = family == 4 ? .129 : .077;
			offset.y += hover * (sin(wave) + .23 * sin(2. * wave + .71)) - .081*action;
			offset.x += .048 * sin(wave*.81);
		}
		if (family == 2) {
			float flap = .027*sin(stride*.88+float(lineage));
			mat3 bank = around_x(.21 * action - .074 * cos(.28 * stride) - .17 * hit + flap);
			bank *= around_z(sin(0.34 * stride) * (0.088 + 0.08 * action));
			vec3 center = vec3(0., 0.83, 0.);
			offset += bank * (pivot - center) - (pivot - center);
			pose = bank * pose;
		}
		else if (!giant && part != 1 && part != 2 && part != 16 && part != 25) {
			// The feet and wheels keep contact while the chassis, staff and
			// shoulder plates absorb the impact about the base of the torso.
			vec3 waist = vec3(0., family == 4 ? .83 : .32, 0.);
			float swing = chassis ? .021*sin(stride*2.) : .0;
			float lean = chassis ? .013 * gait : family == 6 ? .052 * gait : .0;
			if (family == 4) {
				swing = .049 * sin(2.7*t) + .023 * cos(stride);
				lean = .061 * cos(2.11*t+float(lineage));
			} else if (!chassis) {
				float roll = family == 1 ? .074 : (family == 3 ? .029 : .045);
				lean += roll * sin(stride-.4);
				swing += .037 * cos(stride*2.-.87) - .054 * action;
			}
			mat3 recoil = around_x(swing - (chassis ? .071 : .109) * hit) * around_z(lean);
			offset += recoil * (pivot - waist) - (pivot - waist);
			pose = recoil * pose;
		}
		// Preserve the ground plane and formation order. The visual reaction
		// uses the same eased hit envelope as the material, even on WebGL.
		if (!giant && hit > .0) {
			if (family == 1) {
				offset.y += .055 * hit;
				offset.x += .047 * hit * gait;
			} else if (family == 2) {
				offset.y -= .084 * hit;
			} else if (family == 3 || family == 5) {
				// Braced shells settle on their treads. Broods squash and rebound.
				float drop = (family == 3 ? .054 : .116) * hit;
				offset.y -= (pivot.y + offset.y) * drop;
				pose[0].y *= 1.-drop;
				pose[1].y *= 1.-drop;
				pose[2].y *= 1.-drop;
			} else if (family == 4) {
				offset.y += .091 * hit;
				offset.z -= .06 * hit;
			} else {
				offset.z -= .068 * hit;
			}
		}
		offset.z -= (giant ? 0.024 : 0.056) * hit;
		if (stun && feedback) { offset.x += 0.028 * sin(t * 32.0); }
		pulse += rage ? 0.91 + (feedback ? 0.32 * sin(t * 7.0) : 0.0) : hit * 0.45;
		pulse += feedback ? 1.41 * action : 0.19 * action;
	}
#endif
	VERTEX = pose * (VERTEX - pivot) + pivot + offset;
#ifdef FOE_RIG
	if (family != 0 && INSTANCE_CUSTOM.z < 0.) {
		// The original joint pose above is frozen. Split it about the same
		// animated centres, including a raised hammer or a bent tentacle.
		float packet = -INSTANCE_CUSTOM.z;
		float age = fract(packet);
		int source = int(packet) - 1;
		float heading = float((source >> 3) & 31) * .19634954;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		heading *= 4.;
#endif
		int cause = source & 7;
		bool giant = family == 7;
		vec3 hub = (CUSTOM1.xyz * 255. - vec3(128., 8., 128.)) * .025;
		float cell = (giant ? .48 : .184) * (1. - fracture_detail);
		vec3 cluster = floor(hub / max(.025, cell) + .5);
		vec3 ctr = cell < .022 ? hub : cluster * cell;
		vec3 core = pose * (ctr - pivot) + pivot + offset;
		float salt = cell < .022 ? CUSTOM1.w : 0.;
		float seed = stipple(cluster + vec3(.4, 2.9, t * .41 + salt));
		float coin = fract(13.41 * seed + .37);
		float variation = fract(7.76 * seed + .42);
		float delay = (giant ? .141 : .057) * variation;
		float u = max(0., age - delay) / (1. - delay);
		state.w *= 1. - smoothstep(0., .13, age);
		vec2 push = vec2(sin(heading), cos(heading));
		vec2 radial = normalize(ctr.xz + vec2(.013, -.018) + vec2(coin - .5, variation - .5) * (giant ? .83 : .34));
		float spin = u * (seed * 2. - 1.) * (giant ? 4.17 : 6.63);
		float reach = (.47 + .57 * coin) * (giant ? 1.94 : .79);
		float rise = (.86 + 1.24 * variation) * (giant ? 1.89 : .93);
		float gravity = (giant ? 4.86 : 2.51) * (1. + .11 * coin);
		// Kinetic, explosive, brittle, arc, solar and spore reactions.
		float directed = .34;
		if (cause == 1) { directed = .84; reach *= .81; }
		else if (cause == 2 || cause == 0) { directed = .17; reach *= 1.27; rise *= 1.24; }
		else if (cause == 3) {
			spin *= .57;
			reach *= .71;
			state.y = max(state.y, .87 * smoothstep(.0, .23, u));
		}
		else if (cause == 4) {
			spin *= 1.27;
			reach *= 1.04;
			rise *= 1.19;
		}
		else if (cause == 5) {
			reach *= .51;
			gravity *= .34;
			state.z = max(state.z, .79 * smoothstep(.0, .14, u));
		}
		else if (cause == 6) {
			radial = (around_y(u * 2.91) * vec3(radial.x, .0, radial.y)).xz;
			gravity *= .61;
			affliction.x = max(affliction.x, .61 * smoothstep(.0, .27, u));
		}
		vec2 drift = (radial * reach + push * directed * .53) * (u * (1.29 - .29 * u));
		float floor_level = .027 - core.y;
		float height = max(floor_level, rise * u - gravity * u * u);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
		// First impact in normalized time. Metal skips and lacquer settles,
		// while ice breaks in place and the lighter spore particles drift.
		if (cause < 5 && cause != 3 && height <= floor_level && floor_level < .0) {
			float speed = sqrt(rise*rise - 4.*gravity*floor_level);
			float contact = (rise + speed) / (2.*gravity);
			float after = max(.0,u-contact);
			float elastic = lineage == 0 || lineage == 6 ? .41 : .29;
			height += max(.0,after * (elastic*speed - gravity*after));
			spin *= 1. - .11*smoothstep(.0,.26,after);
			drift *= 1. - .29*after;
		}
#endif
		float scale = 1. - smoothstep(.047 + .106 * coin, .79 + .21 * variation, u);
		mat3 tumble = around_z(spin) * around_x(spin * (1.36 * coin - .53)) * around_y(spin * .64);
		VERTEX = core + vec3(drift.x, height, drift.y) + tumble * (VERTEX - core) * scale;
		pose = tumble * pose;
		if (feedback) {
			state.x = max(.41, state.x) * (1. - smoothstep(.027, .26, u));
			pulse += .34 * sin(3.14159 * min(1., u * 3.));
		}
	}
#else
	if (family == 0 && (part == 45 || part == 46)) {
		mat3 fixed_pose = around_y(-angle);
		VERTEX = fixed_pose * VERTEX;
		pose = fixed_pose * pose;
	}
#endif
	NORMAL = pose * NORMAL;
	TANGENT = pose * TANGENT;
	BINORMAL = pose * BINORMAL;
	UV = CUSTOM0.xy;
	UV2 = CUSTOM0.zw * 63.75;
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + vec3(0.055)) / 1.055, vec3(2.4)), step(vec3(0.04045), COLOR.rgb));
	}
}

void fragment() {
	int coat = int(round(COLOR.a * 16.0));
	vec3 pigment = COLOR.rgb;
	bool bronze = coat == 1 || coat == 7 || coat == 14;
	vec2 w = fwidth(UV) * UV2;
	float texel = max(w.x, w.y);
	float footprint = 1.0 - smoothstep(0.21, 0.85, texel);
	vec2 edge_band=vec2(.0);
	if (bevel && coat != 15) {
		// A small edge catch light, smoothly dropped below pixel size.
		vec2 d = min(UV, 1.0 - UV) * UV2;
		vec2 r = vec2(bronze ? 0.36 : 0.25);
		vec2 band = (1.0 - smoothstep(vec2(0.0), r + w * 0.56, d)) * (r / (r + w * 0.38));
		edge_band=band;
		band *= sign(UV - 0.5) * footprint;
		NORMAL = normalize(NORMAL + (TANGENT * band.x + BINORMAL * band.y) * 0.75);
		if (coat == 0 || bronze) {
			float visibility = 1.0 - smoothstep(0.16, 0.46, texel);
			float facet = stipple(floor(paint_position * 0.57));
			float chip = stipple(floor(paint_position * 2.3));
			float scuff = (1.0 - smoothstep(0.07, 0.60, min(d.x, d.y))) * step(0.949, chip);
			pigment *= 1.0 + visibility * (facet - 0.5) * 0.118;
			// Chipping lifts the existing hue rather than stamping a light
			// enamel colour onto very dark costumes and folded fabric.
			vec3 wear = bronze ? vec3(.48,.39,.30) : min(vec3(1.),pigment*1.31 + .046);
			pigment = mix(pigment, wear, visibility * scuff * (bronze ? 0.18 : 0.33));
		}
	}
	float rim = 1.0 - max(dot(NORMAL, VIEW), 0.0);
	rim *= rim;
	float up = dot(NORMAL, VIEW_MATRIX[1].xyz);
	float ambient = smoothstep(-0.8, 1.0, up) * 0.16 + smoothstep(0.0, 13.0, paint_position.y) * 0.15;
	AO = 0.69 + ambient;
	AO_LIGHT_AFFECT = 0.25;
	float impact = state.x * (family == 7 ? 0.52 : 1.0);
	// Ice cools the base colour. A second layer of broad emission here used
	// to erase painted insignia when a chilled unit also gained a shield.
	pigment *= mix(vec3(1.), vec3(.84, .96, 1.09), state.y);
	pigment = mix(pigment, vec3(.04, .28, .61), state.y * (family == 7 ? .028 : .052));
	pigment = mix(pigment, vec3(0.90, 0.12, 0.028), state.z * (family == 7 ? 0.085 : 0.17));
	ALBEDO = pigment * (1.0 + impact * 0.28);
	ROUGHNESS = bronze ? mix(0.68, 0.36, footprint) : coat == 5 ? 0.82 : coat == 6 ? mix(0.58, 0.27, footprint) : 0.60;
	METALLIC = bronze ? 0.45 : 0.02;
	SPECULAR = coat == 5 ? 0.22 : 0.44;
	float energy = coat == 2 ? 1.4 : coat == 3 ? 3.8 : coat == 4 ? 0.66 : coat == 6 ? 0.33 : 0.024;
	EMISSION = pigment * energy * pulse;
	if (coat == 14) {
		// Ceramic hardcoat over alloy. Restrict chipped paint to visible edges.
		METALLIC = .19;
		ROUGHNESS = mix(.57,.31,footprint);
		vec2 d = min(UV,1.-UV)*UV2;
		float edge = 1. - smoothstep(.08,.51,min(d.x,d.y));
		float nick = stipple(floor(paint_position * 2.17));
		ALBEDO = mix(ALBEDO, vec3(.34,.23,.17),edge * smoothstep(.88,.97,nick)*footprint*.67);
	}
	if (coat == 15) {
		// The central horizon is a fully opaque stepped sphere. An amber limb
		// follows its 3D silhouette as the camera orbits the gun.
		ALBEDO = vec3(.00013,.00003,.00022);
		ROUGHNESS = 1.;
		METALLIC = 0.;
		SPECULAR = 0.;
		EMISSION = pigment * smoothstep(.27,.67,rim) * (2.11+min(pulse,1.91));
	}
	if (coat == 16) {
		// Tinted liquid under glass. Light bands and moving bubbles are fully
		// opaque to keep depth ordering deterministic in a crowded battery.
		vec3 reflected = reflect(-VIEW, NORMAL);
		float stripe = smoothstep(.89,.996,dot(normalize(vec2(-.71,.61)),normalize(reflected.xz+vec2(.0001))));
		float undulation = paint_position.y*.69 + pulse*1.37;
		float wave = sin(undulation + sin(.67*paint_position.z + pulse));
		wave += cos(undulation*.83 - .91*paint_position.x + wave*.67);
		float ripple = smoothstep(.87,1.71,wave) * footprint;
		float gleam = smoothstep(1.67,1.94,wave)*footprint;
		ALBEDO *= .58 + .24*ripple + rim*.21;
		ROUGHNESS = mix(.47,.16,footprint);
		SPECULAR = .77;
		EMISSION = pigment * (.43 + ripple*.57 + .23*rim) * (.57+.43*pulse);
		EMISSION += vec3(.77,.94,1.) * (gleam*.31 + stripe*.16 + rim*.18);
	}
	if (coat == 8 || coat == 10 || coat == 11) {
		// Internal colour bands on amber glass and jelly. Opaque surfaces preserve
		// depth order when many small actors overlap across switchbacks.
		ROUGHNESS = mix(0.49, 0.23, footprint);
		SPECULAR = 0.57;
		float edge = rim * (0.41 + footprint * 0.08);
		vec3 glaze = coat == 10 ? vec3(1., 0.49, .04) : coat == 8 ? vec3(1., .46, .68) : vec3(.84,.91,1.);
		float key = max(0., dot(reflect(-VIEW, NORMAL), normalize(vec3(-.48, .71, .82))));
		float bright = smoothstep(.84, .98, key) * footprint;
		EMISSION += glaze * (edge * 0.37 + bright * .16);
		if (coat != 11) {
			vec3 facet = floor(paint_position * 0.54);
			float sparkle = 0.52 + 0.33 * stipple(facet) * footprint;
			EMISSION += pigment * (sparkle + rim * .52) * pulse;
			ALBEDO = mix(ALBEDO, pigment * 1.16 + glaze * .18, edge);
		}
	}
	// A voxel sun and the gate use existing finishes in this workshop only.
	// Opaque depth keeps both readable through the cage, even on WebGL.
	if (family == 0 && lineage == 14 && coat == 10) {
		float spot = stipple(floor(paint_position * 1.28));
		float fire = smoothstep(.16,.91,spot) * (.42 + .58 * footprint);
		vec3 plasma = mix(vec3(.34,.007,.0002), vec3(1.,.241,.005),fire);
		plasma += vec3(.51,.42,.08) * (smoothstep(.87,.98,spot) * footprint + .7 * rim);
		ALBEDO = .21 * plasma;
		EMISSION = plasma * (1.18 + min(1.58,pulse));
	} else if (family == 0 && lineage == 14 && coat == 8) {
		// Unbroken local coordinates across the stepped, rotating disk.
		vec2 q = (paint_position.xy - vec2(0.,23.)) * .088;
		float radius = length(q);
		float turns = atan(q.y, q.x + .0001);
		float v = sin(5. * turns - 19. * radius + sin(3. * turns + 9. * radius));
		float swirls = .5 + .5 * sin(8. * turns - 38. * radius + 2.7 * v);
		float crest = smoothstep(.19,.81,radius) * (1. - smoothstep(.8,1.11,radius));
		float fire = (swirls * .25 + .25 * v + .51) * crest;
		vec3 ether = mix(vec3(.015,.0001,.038),vec3(.56,.011,.95),fire);
		ether += vec3(.91,.14,.61) * smoothstep(.57,.92,fire);
		ether += vec3(.63,.13,.57) * smoothstep(.83,.99,swirls) * crest * footprint;
		ALBEDO = vec3(.006,.0007,.022);
		EMISSION = ether * (1.03 + min(1.4,pulse)*.6);
		SPECULAR = .0;
	}
	if (coat == 9) {
		float fog = sin(0.46 * paint_position.y - .38 * paint_position.x + .34 * sin(paint_position.z));
		float stars = step(.978, stipple(floor(paint_position * 1.73))) * smoothstep(.19, .83, footprint);
		ROUGHNESS = mix(.58, .28, footprint);
		EMISSION += vec3(.15,.028,.29) * smoothstep(.32, 1., fog) * pulse;
		EMISSION += vec3(.44,.54,1.) * (stars * 1.97 + rim * .28);
	}
	if (coat == 12 || coat == 13) {
		vec3 reflected = reflect(-VIEW, NORMAL);
		float slope = max(.0, dot(reflected,normalize(vec3(-.42,.77,.31))));
		float glint = smoothstep(.84,.98,slope) * footprint;
		ROUGHNESS = mix(.49,.23,footprint);
		SPECULAR = .57;
		if (coat == 12) {
			vec2 pitch = max(vec2(1.),round(UV2*.73));
			vec2 uv = UV * pitch;
			vec2 edge = abs(fract(uv-.5)-.5);
			vec2 fade = 1. - smoothstep(vec2(.017),.034 + fwidth(uv)*.57,edge);
			float grid = max(fade.x,fade.y) * (1. - smoothstep(.21,.54,texel));
			ALBEDO *= .68 + .31*UV.y;
			EMISSION += pigment * (.27 + .24*rim) * pulse;
			EMISSION += vec3(.31,.64,.74) * (.27*grid + .43*glint);
		} else {
			float facet = .17 * step(UV.x,UV.y) + .28 * step(.89, UV.x + UV.y);
			ALBEDO *= .87 + facet;
			EMISSION += pigment * (.43 + .41*facet + .31*rim) * (.83 + .17*pulse);
			EMISSION += vec3(.66,.81,.94) * glint * .29;
		}
	}
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	#include "res://units/finishes.gdshaderinc"
#ifndef FOE_RIG
	if (lineage == 3 && dot(shell_projection, shell_projection) < 1.) {
		vec2 q = shell_projection;
		float radial = dot(q,q);
		float edge = smoothstep(.47,1.,radial);
		float outer = smoothstep(.65,.74,radial)*(1.-smoothstep(.74,.78,radial));
		float glint = outer * smoothstep(.78,.85,dot(q,vec2(-.71,.71)));
		vec2 spec = (q-vec2(-.39,.62))*vec2(6.,9.);
		float streak = 1.-smoothstep(.49,.96,dot(spec,spec));
		ALBEDO *= vec3(.89,.94,1.);
		EMISSION += vec3(.033,.13,.23)*(.14 + edge*1.32) + vec3(.57,.87,1.)*(glint+.54*streak);
	}
#endif
#else
	// Single broad highlight, no subpixel refraction on Compatibility.
	float light_edge=smoothstep(.74,1.,dot(reflect(-VIEW,NORMAL),vec3(-.458,.616,.637)));
	float dot_glow=(.039+.112*rim+.121*light_edge)*footprint;
	if (bronze || coat==0) {
		ALBEDO*=.873+.119*max(up,.0);
		EMISSION+=mix(COLOR.rgb,vec3(.751,.886,1.),.312)*dot_glow;
	}
	if (coat==6 || coat==13) {
		ALBEDO*=.731;
		EMISSION*=.639;
		EMISSION+=vec3(.424,.687,.961)*(.129*rim+dot_glow);
	}
#endif
	float crest = smoothstep(.091, .67, rim);
	EMISSION += vec3(.04, .75, 1.22) * state.w * (.89 * crest + .095 * rim);
	EMISSION += vec3(.44, .73, 1.0) * state.y * (.23 * crest + .036 * rim);
	EMISSION += vec3(1.0, 0.15, 0.02) * rim * state.z;
	EMISSION += mix(rim, crest, .67) * (vec3(.11, .62, .07) * affliction.x + vec3(.44, .55, .67) * affliction.y);
	EMISSION += impact * (pigment * 0.18 + vec3(0.58, 0.29, 0.15) * (rim + 0.033));
}
