// Optical finishes for the same single-surface parts in play, the portrait
// booth and the catalogue. Keep tiny highlights continuous at board scale.
{
	vec3 ray=reflect(-VIEW,NORMAL);
	float panel=smoothstep(.63,.987,dot(ray,vec3(-.457,.628,.627)));
	float strip=smoothstep(.74,.998,dot(ray,vec3(.714,.312,.626)));
	float clear=smoothstep(.32,.994,up);
	float shade=smoothstep(-.66,.86,up);
	float lit=clamp(.36+.53*shade+.11*panel,.0,1.);
	vec3 pearl=vec3(.507,.706,.979);
	vec3 honey=vec3(1.03,.673,.293);
	float spec=panel*panel+.51*strip*strip;
	float width=clamp(footprint+.07,.0,1.);
	// The bevel is model-relative. Iron stays cool. Exposed brass reflects
	// warm light on the face and a pale, narrow line along the turned edge.
	float shoulder=max(edge_band.x,edge_band.y);
	float thin=shoulder*width;
	if (coat==1 || coat==7 || coat==14) {
		float turn=.005+.039*rim+.207*thin;
		vec3 alloy=(coat==1) ? honey : mix(pearl,vec3(1.,.886,.742),.37);
		float wash=.53+.43*lit+.112*thin;
		ALBEDO*=wash;
		float mirror=spec*(.068+.531*width)+.046*clear;
		METALLIC=coat==14 ? .213 : (coat==1 ? .573 : .336);
		ROUGHNESS=mix(.584,coat==14 ? .296 : .266,width);
		SPECULAR=.47;
		EMISSION+=alloy*(turn+mirror)*(.135+.103*thin+.413*pigment);
		if (coat==1) {
			EMISSION+=pigment*(.046+.063*lit);
		} else {
			EMISSION+=vec3(.006,.009,.016)*rim;
		}
	} else if (coat==0 || coat==11) {
		vec3 white=mix(vec3(.703,.812,.942),vec3(1.063,1.015,.973),lit);
		ALBEDO*=white*(.787+.217*shade+.09*thin);
		ROUGHNESS=mix(.628,coat==11 ? .252 : .373,width)-.07*thin;
		EMISSION+=(pigment*.121+vec3(.032,.04,.058))*(thin+spec*.773*width+.18*rim);
	} else if (coat==6 || coat==13) {
		// Two intersecting refraction planes carry colour into the heel of
		// the crystal. Keep a saturated core even in direct noon light.
		vec3 v=paint_position+ray*1.927;
		vec2 wedge=fract(vec2(dot(v,vec3(.098,.171,-.126)),dot(v,vec3(-.166,.103,.078))));
		float facet=smoothstep(.217,.736,wedge.x-.321*wedge.y);
		float vein=1.-smoothstep(.023,.103,abs(wedge.x-wedge.y));
		float deep=.483+.387*facet*width+.114*up;
		ALBEDO*=max(.19,deep)*vec3(.91,.979,1.043);
		EMISSION*=.529+.32*facet;
		EMISSION+=pigment*(.213*rim+.063*lit+.149*facet*width);
		EMISSION+=vec3(.681,.897,1.)*(.115*vein+.431*spec+.153*thin)*width;
		ROUGHNESS=mix(.396,.169,width);
		SPECULAR=.673;
	} else if (coat==4) {
		// A tiny highlight follows the eye surface even when the head turns.
		vec2 glint=(UV-vec2(.328,.736))*vec2(1.,1.245);
		float roundness=clamp(1.-dot(UV-.5,UV-.5)*2.71,.0,1.);
		float dot_light=(1.-smoothstep(.067,.137,length(glint)))*width;
		ALBEDO*=.583+.319*roundness;
		EMISSION+=vec3(.877,.946,1.04)*(dot_light*.693+.197*spec*width+.061*rim);
		ROUGHNESS=.216;
		SPECULAR=.559;
	} else if (coat==5) {
		float velvet=(.24+.76*shade)*rim;
		ALBEDO*=.712+.23*lit;
		EMISSION+=(pigment+.133)*velvet*.16;
	} else if (coat==2 || coat==3) {
		float socket=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
		float bulb=smoothstep(.003,.332,socket);
		EMISSION*=mix(1.,.54+.617*bulb,width);
		EMISSION+=vec3(.89,.924,1.)*bulb*.114*pulse*width;
	}
}
