// Parent transforms are composed about the physical hinges, also used by
// abyss_boss.gd to place light, splash and launch events. Half-turns are
// visible in reflections and in the frozen, segmented destruction pose.
vec3 cruise=offset;
offset=vec3(.0);
vec3 arm_axis=vec3(.0,2.75,.45);
vec3 brow_axis=vec3(.0,2.175,-.33);
vec3 door_axis=vec3(.0,1.155,-.305);
vec3 shaft_axis=vec3(.0,1.68,-1.05);
mat3 gate=around_x(-.013-.116*action-.019*cos(t*2.574));
mat3 snout=around_x(-.156+.207*action+.053*cos(t*2.574));
mat3 rudder=around_y(.157*cos(t*2.157+.167*stride));
if(part==321 || part==334){
	if(part==334){
		float glide=fract(pivot.z*.83-t*1.318);
		pulse+=pow(glide,2.)*(.67+1.77*action);
	}
	offset+=snout*(pivot-door_axis)-(pivot-door_axis);
	pose=snout*pose;
}else if(part==322 || part==323 || part==324 || part==325 || part==331){
	if(part==323){
		offset.x-=sign(pivot.x)*(.043*sin(t*3.44)+.066*action);
		pulse+=.51*action+.211*sin(5.113*t);
	}else if(part==324 || part==325){
		mat3 mast=around_z(.167*sin(t*1.907)+action*.142)
			*around_x(.047*cos(t*2.48)-.154*action)*around_y(.103*cos(t*1.857));
		if(part==325){
			pose=around_z(-.148*sin(t*1.907-.68)-.161*action);
			pose*=around_x(.131*cos(t*2.132));
			pulse+=.38*sin(t*4.687)+1.049*action;
		}
		offset+=mast*(pivot-arm_axis)-(pivot-arm_axis);
		pose=mast*pose;
	}else if(part==331){
		offset.x+=.163*sin(t*1.914);
		pose=around_z(.24*sin(t*1.914-.76));
	}
	offset=gate*(offset+pivot-brow_axis)-(pivot-brow_axis);
	pose=gate*pose;
}else if(part==326){
	float fin_beat=.214*sin(t*2.483+sign(pivot.x)*.524);
	pose=around_z(sign(pivot.x)*(fin_beat+.51*action-.12*hit));
	pose*=around_x(.094*cos(t*2.483-.79)+.143*action);
}else if(part==327 || part==328){
	if(part==327)pose=around_z(sign(pivot.y-1.68)*(t*8.187+stride*2.116+action*2.21));
	offset+=rudder*(pivot-shaft_axis)-(pivot-shaft_axis);
	pose=rudder*pose;
}else if(part==329){
	pose=around_x(.123*sin(t*2.151+pivot.z*5.007)+.296*action);
}else if(part==330){
	pose=around_y(sign(pivot.x)*(.43+.25*sin(t*3.281+pivot.z*6.889)+.93*action));
}else if(part==332){
	float ready=smoothstep(.11,.98,action);
	// The two departing models become projectiles. The replacements
	// start behind the deck and travel through the loading hatch.
	if((flags & 128)!=0){
		ready=0.;
		offset.z-=1.12*smoothstep(.001,.42,action);
	}
	offset.z+=.183*sin(3.74*t+pivot.x*9.212)+.957*ready;
	offset.y+=.041*sin(t*2.973+pivot.z*2.23)+.08*ready;
	pose=around_z(.086*sin(t*2.614+pivot.z*3.61))*around_x(-.167*ready);
}
mat3 trim=around_z(.043*sin(t*1.747)+.013*sin(stride))*around_x(.043*sin(t*1.801+.617)+.027*action);
vec3 keel=vec3(.0,1.65,-.10);
offset=cruise+trim*(offset+pivot-keel)-(pivot-keel);
offset.y -= abs(gait)*.1404;
offset.y += .131*sin(t*2.103+.234);
pose=trim*pose;
