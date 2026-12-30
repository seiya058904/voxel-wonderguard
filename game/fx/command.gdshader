shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_add, depth_draw_never, skip_vertex_transform;
uniform float gain=1.;
varying flat int kind;
varying flat vec3 hue;
varying flat vec3 sample_data;
varying float rim;

// All surfaces share the same UV grid. Coordinates are kept in world space
// through deformation so the caster can turn the corner independently.
void vertex(){
	kind=int(INSTANCE_CUSTOM.z+.5);
	float t=clamp(INSTANCE_CUSTOM.x,.0,1.);
	float phase=INSTANCE_CUSTOM.y;
	float tick=INSTANCE_CUSTOM.w;
	sample_data=vec3(t,phase,tick);
	vec3 axis=MODEL_MATRIX[0].xyz;
	vec3 dims=MODEL_MATRIX[1].xyz;
	hue=MODEL_MATRIX[2].xyz;
	vec3 point=MODEL_MATRIX[3].xyz;
	float a=TAU*UV.x;
	float v=UV.y;
	vec3 ring=vec3(sin(a),0.,cos(a));
	vec3 up=vec3(0.,1.,0.);
	vec3 side=vec3(axis.z,0.,-axis.x);
	vec2 panel=vec2(.0);
	rim=.0;
	vec3 local=vec3(0.);
	if(kind==0){
		// Vent nozzles. The column tapers from a visible orange base.
		float h=v*(.79+.22*sin(tick*16.5+phase)+.096*sin(4.*a+11.*tick));
		local=ring*dims.x*(.94-.47*v+.081*cos(a*6.+v*5.));
		local+=up*h*dims.y-axis*v*v*.31;
	}else if(kind==1){
		// A pair of segmented, rippling command pennants.
		float u=UV.x;
		local=axis*u*dims.x*(.87+.11*cos(tick*7.2));
		local.y=v*dims.y+.32*u-.51*abs(sin(PI*u))*(1.-v);
		local+=side*u*(.151*sin(8.*u-tick*5.+v*.9));
	}else if(kind==2){
		float advance=smoothstep(.0,.96,t);
		float swell=sin(PI*t);
		float fold=v*PI*1.22;
		float swell_line=.632+.161*sin(8.*a+7.*t)+.079*cos(15.*a+5.*t);
		float radius=mix(dims.x,.941,advance)+sin(fold)*swell*.37-(1.-v)*.279;
		local=ring*radius+up*(1.-cos(fold))*dims.y*.54*swell_line*(.13+.87*swell);
	}else if(kind==3){
		float lift=smoothstep(.0,.28,t);
		local=axis*t*dims.z+up*(4.*t*(1.-t)*dims.y);
		panel=(UV*2.-1.)*vec2(1.67,1.)*dims.x*(.67+.33*lift);
	}else if(kind==4){
		float r=dims.x*(.77+.21*v+.08*sin(6.*a+4.*t+v));
		local=ring*r+up*(v*dims.y+.091*sin(a*6.+t*3.));
	}else if(kind==5){
		// Counter-rotating orbital hands. Only one third of each annulus is visible.
		a=phase+1.73*UV.x-t*8.33;
		ring=vec3(sin(a),0.,cos(a));
		float r=(dims.x-.124+.248*v)*(.84+.16*sin(PI*t));
		local=ring*r+up*(.71*cos(a+phase)+.31*sin(7.82*t));
	}else if(kind==6){
		float j=floor(phase);
		float angle=j-2.5;
		// The counter flanks the moving joystick, regardless of which side
		// of the lane the player is watching from.
		local=INV_VIEW_MATRIX[0].xyz*(angle*.348+sign(angle)*.284)
			+up*(.042*angle*angle-.163)+INV_VIEW_MATRIX[2].xyz*.21;
		panel=(UV*2.-1.)*dims.x;
	}else if(kind==7){
		// Cone between the articulated bulb and the point under the moving scan.
		vec3 lengthwise=normalize(axis);
		vec3 x=normalize(cross(lengthwise,up));
		vec3 y=cross(x,lengthwise);
		vec3 radial=x*cos(a)+y*sin(a);
		local=axis*v+radial*mix(dims.x,dims.y,v);
		rim=abs(dot(radial,normalize(INV_VIEW_MATRIX[3].xyz-point-local)));
	}else if(kind==8){
		float sweep=(UV.x-.5)*dims.y;
		local=(cos(sweep)*axis+sin(sweep)*side)*(dims.x*v);
	}else if(kind==9){
		vec3 dir=ring*sin(v*PI);
		dir.y=cos(v*PI);
		local=dir*vec3(dims.x,dims.y,dims.x)*(.86+.14*smoothstep(0.,.19,t));
		rim=abs(dot(dir,normalize(INV_VIEW_MATRIX[3].xyz-point-local)));
	}else if(kind==10){
		a=phase+5.491*t;
		local=vec3(sin(a)*dims.y,.23*cos(2.*a),cos(a)*dims.z);
		panel=(UV*2.-1.)*dims.x;
	}else{
		a+=tick*2.211;
		float radius=dims.x*(.81+.26*v);
		local=vec3(sin(a)*radius,dims.y+.113*cos(4.53*tick),cos(a)*radius);
	}
	VERTEX=(VIEW_MATRIX*vec4(point+local,1.)).xyz+vec3(panel,.0);
}

float trace(float d,float thickness){
	float w=max(.004,min(.086,fwidth(d)));
	return 1.-smoothstep(thickness-w*.55,thickness+w*.89,abs(d));
}

void fragment(){
	float t=sample_data.x;
	float phase=sample_data.y;
	float tick=sample_data.z;
	float angle=UV.x*TAU;
	float h=UV.y;
	vec3 ink=hue;
	float intensity=0.;
	float edge=smoothstep(.0,.062,t)*(1.-smoothstep(.76,1.,t));
	vec2 m=UV*2.-1.;
	if(kind==0){
		float slit=smoothstep(.475,.917,sin(8.*angle-2.*h+tick));
		float gold=1.-smoothstep(.17,.88,h);
		float bar=trace(fract(h*3.-6.*tick+phase)-.5,.067);
		intensity=(.113+.25*bar+.48*slit)*gold+.56*trace(h-.17,.077);
		ink=mix(ink,vec3(1.,.74,.253),bar*.59+gold*.27);
	}else if(kind==1){
		vec2 block=abs(m);
		float frame=max(trace(block.x-.886,.031),trace(block.y-.911,.029));
		float rose=trace(length(m)-.46-.097*sin(4.*atan(m.y,m.x+.0001)),.06);
		float blazon=rose+trace(abs(m.x)+abs(m.y)-.246,.074);
		ink=mix(ink,vec3(1.,.73,.34),clamp(frame+.81*blazon,.0,1.));
		intensity=.096+.8*frame+.94*blazon;
	}else if(kind==2){
		float wave=cos(13.*angle+4.2*h-17.*t);
		float wash=smoothstep(.65,.79,h+.067*wave+.04*cos(24.*angle));
		float veins=trace(fract(h*3.6+wave*.13-2.2*t)-.5,.066);
		ink=mix(ink,vec3(.691,.964,1.),wash);
		intensity=(.144+.19*veins+.6*wash)*(.54+.46*sin(t*PI));
	}else if(kind==3){
		// Candy in its twist wrapper. Quantized edges match the play pieces.
		vec2 p=floor(m*vec2(11.,7.)+.5)/vec2(11.,7.);
		float r=length(p*vec2(1.56,1.));
		float drops=1.-smoothstep(.676,.736,r);
		float tail=step(.389,abs(p.x))*step(abs(p.y),.83*abs(p.x)-.15);
		float twist=step(.39,fract(p.x*2.+p.y*.93+tick*.512));
		intensity=tail*.84+drops;
		ink=mix(ink,vec3(1.,.871,.241),twist);
	}else if(kind==4){
		float petals=.641+.17*cos(7.*angle+4.92*t);
		float base=.38*trace(h-.129,.036);
		vec2 bud=vec2(fract(UV.x*7.+.5)-.5,h-petals);
		float plus=trace(min(max(abs(bud.x)-.127,abs(bud.y)-.048),max(abs(bud.x)-.043,abs(bud.y)-.136)),.046);
		intensity=base+plus+.29*trace(h-petals+.257,.029);
		ink=mix(ink,vec3(.733,1.,.617),plus*.66);
	}else if(kind==5){
		float edge_glow=trace(h-.5,.11);
		float tickmark=trace(fract(UV.x*14.)-.5,.114);
		intensity=(1.-UV.x)*(.19+edge_glow+.42*tickmark);
		ink+=edge_glow*vec3(.27,.39,.417);
	}else if(kind==6){
		float width=max(abs(m.y),abs(m.x));
		float line=trace(width-.719,.174);
		float active=step(.19,fract(phase));
		intensity=line+active*step(width,.57);
		ink+=vec3(.29,.195,.075)*line;
	}else if(kind==7){
		float stripe=.7+.3*sin(4.*angle-6.31*t);
		intensity=(.031+.27*pow(1.-rim,4.)+.087*pow(1.-h,3.))*stripe+.43*trace(h-.97,.022);
		ink+=vec3(.293,.234,.16)*h;
	}else if(kind==8){
		float head=smoothstep(.012,.908,t);
		float beam=trace(UV.x-head,.012)+.247*trace(UV.x-head,.079);
		float span=trace(h-.959,.008)+.57*trace(h-.991,.009);
		float notch=step(.88,h)*trace(fract(UV.x*21.+.5)-.5,.094);
		intensity=(.042+.45*span+.22*notch+.54*beam)*smoothstep(.18,.44,h);
	}else if(kind==9){
		float wall=pow(1.-rim,2.);
		vec2 cell=UV*vec2(12.,8.);
		cell.x+=floor(cell.y)*.5;
		float dash=trace(abs(fract(cell.x)-.5)+.87*abs(fract(cell.y)-.5)-.51,.033);
		intensity=.062+.88*wall+.236*dash;
		ink+=wall*vec3(.33,.426,.212);
	}else if(kind==10){
		float spark=.696+.289*cos(5.*atan(m.x,m.y+.00001));
		intensity=1.-smoothstep(spark-.072,spark+.031,length(m));
		ink+=vec3(.311,.271,.212);
	}else{
		float ticks=step(.16,fract(UV.x*4.));
		intensity=ticks*(.364+.625*trace(h-.45,.128));
	}
	ALBEDO=ink*gain*1.34;
	ALPHA=clamp(intensity*edge,.0,.999);
}
