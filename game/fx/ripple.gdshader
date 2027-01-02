shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never,shadows_disabled,skip_vertex_transform;
uniform float moment;
uniform float flash_gain = 1.0;
varying vec3 rgb;
varying float age;
varying float type;
varying float weight;

void vertex(){
	float t=(moment-MODEL_MATRIX[2].z)*INSTANCE_CUSTOM.y;
	age=t;
	type=INSTANCE_CUSTOM.z;
	weight=INSTANCE_CUSTOM.w;
	rgb=vec3(MODEL_MATRIX[2].xy,INSTANCE_CUSTOM.x);
	if(t<0. || t>=1. || INSTANCE_CUSTOM.y<=0.){
		VERTEX=vec3(0.,0.,5.);
	} else {
		vec3 center=MODEL_MATRIX[3].xyz;
		vec3 velocity=MODEL_MATRIX[0].xyz;
		float size=MODEL_MATRIX[1].x;
		center+=velocity*(moment-MODEL_MATRIX[2].z);
		if(type>23.5){
			center.xz+=VERTEX.xy*size*2.;
			VERTEX=(VIEW_MATRIX*vec4(center,1.)).xyz;
		} else if(type>22.5){
			VERTEX=(VIEW_MATRIX*vec4(center,1.)).xyz+vec3(VERTEX.xy*size*2.,0.);
		} else if(type>20.5){
			float span=size*2.*(.33+.71*smoothstep(.0,.36,t));
			if(length(velocity)>.01){
				VERTEX=(VIEW_MATRIX*vec4(center,1.)).xyz+vec3(VERTEX.xy*span,0.);
			}else{
				center.xz+=VERTEX.xy*span;
				VERTEX=(VIEW_MATRIX*vec4(center,1.)).xyz;
			}
		} else if(type>19.5){
			// An expanding wavefront leaves the mouth of the tuba.
			vec3 normal=normalize(velocity+vec3(.0001,0.,0.));
			vec3 side=normalize(cross(normal,abs(normal.y)>.96?vec3(0.,0.,1.):vec3(0.,1.,0.)));
			vec3 ring=side*VERTEX.x+cross(side,normal)*VERTEX.y;
			VERTEX=(VIEW_MATRIX*vec4(center+ring*size*(1.+1.31*t),1.)).xyz;
		} else if(type<1.5) {
			// Radial pulse or pre-strike circle.
			center.xz+=VERTEX.xy*size*2.*(type<.5? (.08+.92*(1.-pow(1.-t,2.55))) : (1.-.48*t));
			VERTEX=(VIEW_MATRIX*vec4(center,1.0)).xyz;
		} else if(type>12.5 && type<15.5) {
			float extent = type>14.5 ? (.08+.92*(1.-pow(1.-t,2.85))) : (.37+.63*smoothstep(.0,.28,t));
			center.xz+=VERTEX.xy*size*2.*extent;
			VERTEX=(VIEW_MATRIX*vec4(center,1.)).xyz;
		} else if(type>11.5){
			float radius=.43+.63*sin(PI*t);
			if(type>15.5 && type<16.5) radius=(.27+.69*smoothstep(0.,.17,t)+.17*t)*(1.-.22*smoothstep(.87,1.,t));
			VERTEX=(VIEW_MATRIX*vec4(center,1.0)).xyz+vec3(VERTEX.xy*size*2.*radius,0.);
		} else if(type>5.5 && type<7.5) {
			float ang=type>6.5?-.24:1.18;
			vec3 side=vec3(cos(ang),0.,sin(ang));
			vec3 up=vec3(.55*sin(ang),.83,-.55*cos(ang));
			float radius=.17+.88*smoothstep(.0,.31,t)-.51*smoothstep(.44,.96,t);
			vec3 wing=side*VERTEX.x+up*VERTEX.y;
			VERTEX=(VIEW_MATRIX*vec4(center+wing*size*2.*radius,1.0)).xyz;
		} else if(type>3.5) {
			// Physical ground seal or halo. UV glyphs rotate inside the ring.
			center.xz+=VERTEX.xy*size*2.*(.32+.68*smoothstep(0.,.32,t));
			VERTEX=(VIEW_MATRIX*vec4(center,1.)).xyz;
		} else {
			// A billboard with a soft centre, no screen-reading shader.
			float radius=(type<2.5?.72+sin(t*PI)*.36:.8+t*.64);
			VERTEX=(VIEW_MATRIX*vec4(center,1.0)).xyz+vec3(VERTEX.xy*size*2.*radius,0.);
		}
	}
}

void fragment() {
	vec3 paint=rgb;
	vec2 p=UV*2.-1.;
	float r=length(p);
	float f=1.-clamp(age,0.,1.);
	float energy=0.;
	if(type<1.5) {
		float rim=1.-smoothstep(.012,.057,abs(r-.92));
		float echo=1.-smoothstep(.0,.023,abs(r-.76));
		float sector=sin(atan(p.y,p.x)*24.+age*9.);
		energy=(rim+echo*smoothstep(-.2,.4,sector)*.66+.13*(1.-smoothstep(.64,1.,r)));
		energy*=type<.5?pow(f,1.2):.84;
	} else if(type>23.5) {
		// Converging teeth reach the strike at the exact contact phase.
		float a=atan(p.y,p.x+.00001);
		float tooth=abs(fract(a*1.2732395+.5)-.5);
		float aa=clamp(fwidth(r),.009,.09);
		float radius=.87-.51*age*age;
		float d=abs(r-radius-.19*tooth);
		float teeth=(1.-smoothstep(.011,.027+aa,d))*(1.-smoothstep(.13,.33,tooth));
		float track=1.-smoothstep(.005,.014+aa,abs(r-.91));
		energy=(.52*track+.89*teeth)*smoothstep(.0,.12,age);
		paint+=vec3(.41,.37,.26)*teeth;
	} else if(type>22.5) {
		// Six plates split along the impact seams. The centre stays open.
		float a=atan(p.y,p.x+.00001);
		float sector=floor(a*3./PI+.5);
		float u=age*age*(.76+.24*cos(sector*2.09));
		float ang=a-sector*PI/3.;
		vec2 cell=r*vec2(cos(ang),sin(ang))-vec2(.41+.43*u,.0);
		float rim=abs(cell.x)-(.116-.069*age);
		float edge=abs(cell.y)-(.57*(cell.x+.41)-.127*u);
		float d=max(rim,edge);
		float aa=clamp(fwidth(d),.008,.043);
		float cut=1.-smoothstep(.009,.021+aa,abs(d));
		energy=(cut+.23*(1.-smoothstep(-aa,aa,d)))*(1.-smoothstep(.17,1.,age));
		paint=mix(paint,vec3(.84,.98,1.),.59*cut);
	} else if(type>21.5) {
		// Folded envelope. A single moving seal lifts clear of the flap.
		vec2 q=abs(p);
		float rim=max(q.x-.79,q.y-.49);
		float seam=abs(p.y-.12+.75*q.x);
		float aa=clamp(fwidth(rim),.02,.12);
		float seal=1.-smoothstep(.112,.18+aa,length(p-vec2(0.,.12)));
		energy=(1.-smoothstep(.026,.064+aa,abs(rim))
			+step(rim,.0)*(1.-smoothstep(.017,.059+aa,seam))+seal)*sin(PI*age);
		paint=mix(paint,vec3(1.,.89,.54),seal);
	} else if(type>20.5) {
		// Six wax walls lock around the centre as the cell opens.
		vec2 q=abs(p);
		float h=max(q.y,dot(q,vec2(.8660254,.5)));
		float aa=clamp(fwidth(h),.014,.114);
		float contour=min(abs(h-.76),abs(h-.4));
		float rib=min(q.y,abs(.8660254*q.x-.5*q.y));
		float wall=step(.4,h)*step(h,.76)*(1.-smoothstep(.01,.04+aa,rib));
		energy=(wall+1.-smoothstep(.013,.047+aa,contour))*sin(PI*age);
		paint+=vec3(.41,.26,.047)*wall;
	} else if(type>19.5) {
		float aa=clamp(fwidth(r),.011,.091);
		float crest=1.-smoothstep(.019,.051+aa,abs(r-.81));
		float falloff=1.-smoothstep(.03,.17+aa,abs(r-.71));
		energy=(crest+.29*falloff)*f;
		paint+=vec3(.73,.57,.49)*crest;
	} else if(type>18.5) {
		// One pixel heart lofts from a defeated arcade cabinet.
		vec2 cell=floor(vec2(abs(p.x),p.y+1.)*vec2(5.,5.));
		float outline=step(cell.x,3.)*step(cell.y,8.)*step(1.,cell.y);
		outline*=step(cell.x+1.,cell.y);
		outline*=1.-step(7.,cell.y)*max(step(3.,cell.x),1.-step(1.,cell.x));
		float lit=step(.0,cell.x)*step(1.,cell.x)*step(cell.x,1.)*step(6.,cell.y)*step(cell.y,6.);
		paint=mix(paint,vec3(1.,.92,.47),lit);
		energy=outline*max(.0,sin(PI*age));
	} else if(type>17.5) {
		// Small paired eighth notes. Arc attacks draw only one on each accent.
		float phase=.19+.24*sin(age*4.871);
		vec2 q=mat2(vec2(cos(phase),sin(phase)),vec2(-sin(phase),cos(phase)))*p;
		q.y-=.29*q.x;
		float circle=length((vec2(abs(q.x+.107)-.32,q.y-.372))*vec2(.86,1.24))-.213;
		float bar=max(abs(abs(q.x-.048)-.32)-.065,abs(q.y+.128)-.493);
		float tie=max(abs(q.x-.047)-.386,abs(q.y+.532)-.115);
		float d=min(tie,min(bar,circle));
		float edge=clamp(fwidth(d),.032,.18);
		energy=(1.-smoothstep(-.019,.02+edge,d)+.175*(1.-smoothstep(.031,.233,d)))*max(0.,sin(PI*age));
		paint=mix(paint,vec3(1.,.96,.39),.36*step(d,-.041));
	} else if(type>16.5) {
		// Iridescent rhombus splinters at each refraction.
		float a=age*1.967;
		vec2 q=abs(mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*p);
		float line=abs(q.x*1.53+q.y-.681);
		float prism=1.-smoothstep(.017,.083+fwidth(line),line);
		float core=1.-smoothstep(.0,.43,q.x*1.62+q.y);
		energy=(prism*.847+.941*core)*max(.0,sin(PI*age));
		paint=mix(paint,vec3(.96,1.,.951),core);
	} else if(type>15.5) {
		// Soap film. The translucent centre preserves the enemy silhouette.
		float th=atan(p.y,p.x+.000001);
		float phase=th*2.+2.61*age;
		float aa=clamp(fwidth(r),.014,.182);
		float edge=1.-smoothstep(.0,.045+aa,abs(r-.824+.026*cos(phase)));
		float shine=1.-smoothstep(.0,.102+aa,abs(r-.651));
		shine*=pow(max(0.,cos(th+2.291+.23*age)),19.);
		float bead=1.-smoothstep(.038,.091+aa,length(p-vec2(.364,-.496)));
		float film=1.-smoothstep(.0,.32,abs(r-.75));
		vec3 tint=.595+.396*cos(vec3(0.,2.1,4.2)+phase-r*2.01);
		paint=mix(mix(paint,tint,.562),vec3(.95,1.,.957),max(shine,bead));
		energy=(edge*.846+film*.2+shine+bead)*smoothstep(.0,.07,age)*(1.-smoothstep(.63,1.,age));
	} else if(type>14.5){
		float th=atan(p.y,p.x+.000001);
		float dist=r+.028*cos(th*8.+5.12*age);
		float aa=clamp(fwidth(r),.009,.11);
		float edge=1.-smoothstep(.013,.064+aa,abs(dist-.846));
		float fringe=pow(.5+.5*sin(th*18.+age*11.),2.);
		float spokes=step(.53,dist)*step(dist,.783)*fringe;
		float echo=1.-smoothstep(.0,.043+aa,abs(dist-.514));
		energy=(.74*edge+.52*echo+.62*spokes)*pow(f,1.046);
		paint+=.34*vec3(1.,.61,.22)*edge;
	} else if(type>13.5){
		float th=atan(p.y,p.x+.000001);
		float sw=fract(th*.159155+age*1.76);
		float aa=clamp(fwidth(r),.012,.12);
		float sweep=step(.12,r)*step(r,.91)*pow(sw,13.);
		float ping=1.-smoothstep(.015,.027+aa,abs(r-.913));
		float grid=1.-smoothstep(.01,.038+aa,abs(fract(r*3.333)-.5));
		float ticks=1.-smoothstep(.0,.114,abs(fract(th*6.36619)-.5));
		energy=(sweep+.71*ping+grid*.36*step(r,.713)+ticks*step(.747,r)*step(r,.859))*max(0.,sin(PI*age));
		paint+=sweep*vec3(.37,.78,.73);
	} else if(type>12.5){
		// A segmented double square dissolves like a shifting raster.
		vec2 q=abs(p);
		float box=max(q.x,q.y);
		float aa=clamp(fwidth(box),.011,.131);
		float frame=1.-smoothstep(.015,.048+aa,abs(box-.859));
		float tick=1.-smoothstep(.0,.08+aa,abs(box-.673));
		float edge=step(.47,min(q.x,q.y));
		float cell=fract(5.*min(q.x,q.y)-age*2.3);
		float blink=1.-smoothstep(.26,.39,abs(cell-.5));
		float scan=pow(.5+.5*cos(71.*p.y-42.*age),2.);
		energy=(frame*(.4+.61*edge)+.8*blink*tick+.21*scan*step(box,.771))*max(0.,sin(PI*age));
		paint=mix(paint,vec3(.26,.91,1.),.89*edge);
	} else if(type>11.5){
		// A four-point spark. The secondary rays flicker on a slower beat.
		float v=age*.9;
		vec2 q=abs(mat2(vec2(cos(v),sin(v)),vec2(-sin(v),cos(v)))*p);
		float ray=1.-smoothstep(.07,.31,sqrt(q.x*q.y)*3.+r*r*.26);
		float cut=1.-smoothstep(.0,.13,q.x+q.y);
		energy=(ray+cut+.19*(1.-smoothstep(.0,.48,r)))*max(0.,sin(age*PI));
		paint+=vec3(.71,.61,.46)*cut;
	} else if(type>7.5){
		float a=atan(p.y,p.x+.00001);
		float u=a*.159155;
		float aa=clamp(fwidth(r),.004,.055);
		float rim=1.-smoothstep(.006,.015+aa,abs(r-.94));
		float mark=0.;
		if (type<8.5){
			// Two staggered whorls of lotus petals, unfolding outwards.
			float outer=.36+.522*pow(.5+.5*cos(8.*a-age*1.77),.48);
			float inner=.18+.49*pow(.5+.5*cos(8.*a+3.14159-age*1.77),.6);
			float petals=min(abs(r-outer),abs(r-inner));
			mark=1.-smoothstep(.0,.028+aa,petals);
			mark+=.32*(1.-smoothstep(.0,.14,petals));
			paint=mix(paint,vec3(.88,.99,1.),smoothstep(.38,.89,r)*.76);
		}else if(type<9.5){
			// Twin overlapping triangles, with small planets at their corners.
			float cell=abs(fract(6.*u+age*.51)-.5);
			float spike=.416/max(.45,cos((1.-2.*cell)*1.0472));
			float line=abs(r-spike);
			float jewel=length(vec2(cell*.94,r-.84));
			mark=.89*(1.-smoothstep(.0,.023+aa,line));
			mark+=1.-smoothstep(.027,.058+aa,jewel);
			mark+=.42*(1.-smoothstep(.0,.027+aa,abs(r-.37)));
			paint=mix(paint,vec3(.85,.98,1.),.55*(1.-smoothstep(.0,.14,jewel)));
		}else if(type<10.5){
			// A clock face with two driven hands and sixty minute ticks.
			float tooth=abs(fract(u*60.)-.5);
			float hour=abs(fract(u*12.)-.5);
			float tick=smoothstep(.73,.77,r)*(1.-smoothstep(.858,.89,r));
			float slow=max(0.,cos(a+age*1.84-1.8));
			float fast=max(0.,cos(a-age*5.4));
			mark=(1.-smoothstep(.03,.24,tooth))*.68*tick;
			mark+=(1.-smoothstep(.025,.093,hour))*step(.61,r)*step(r,.88);
			mark+=max(pow(slow,270.)*step(r,.39),pow(fast,550.)*step(r,.72));
			mark+=1.-smoothstep(.027,.055+aa,r);
		}else{
			float petal=cos(a*14.+age*3.28);
			float disk=r-.64-.207*petal;
			float rays=step(.45,r)*step(r,.856)*pow(max(0.,petal),3.);
			mark=.83*(1.-smoothstep(.0,.049+aa,abs(disk)))+rays*.53;
			mark+=1.-smoothstep(.0,.031+aa,abs(r-.38));
		}
		energy=(mark+.52*rim)*max(0.,sin(PI*age));
	} else if(type>5.5) {
		float angle=atan(p.y,p.x+.00001);
		float ribbon=abs(r-.75+.075*sin(angle*2.-age*11.));
		float point=sin(angle*3.-age*15.);
		float disk=1.-smoothstep(.0,.08,ribbon);
		float outer=1.-smoothstep(.0,.29,ribbon);
		float arc=1.-smoothstep(.0,.023,abs(ribbon-.128));
		energy=(disk*1.15+outer*.42+arc*.83)*(.68+point*.41)*sqrt(max(0.,sin(age*PI)));
		paint+=vec3(.79,.6,.37)*disk;
	} else if(type>3.5) {
		float angle=atan(p.y,p.x+.00001);
		float ring=1.-smoothstep(.0,.029,abs(r-.89));
		float fillet=1.-smoothstep(.0,.018,abs(r-.62));
		float center=1.-smoothstep(.0,.025,abs(r-.26));
		float sun=abs(fract((angle*.159155+age*.104)*8.)-.5);
		float diamond=1.-smoothstep(.009,.038,abs(abs(r-.75)+sun*.48-.133));
		float dash=1.-smoothstep(.08,.19,abs(fract((angle*.159155-age*.143)*32.)-.5));
		float text=diamond+.6*fillet+.77*ring+.48*center+dash*smoothstep(.62,.67,r)*(1.-smoothstep(.726,.78,r));
		if(type>4.5) {
			float wave=1.-smoothstep(.0,.055,abs(r-.72-.18*sin(3.*angle-8.*age)));
			text=.87*ring+wave*.51+center*.53+.87*dash*smoothstep(.69,.84,r)*(1.-smoothstep(.84,.94,r));
		}
		energy=text*sin(PI*max(age,0.));
	} else {
		float glow=pow(max(0.,1.-r),3.);
		float star=pow(max(0.,1.-abs(p.x*p.y)*65.),3.)*pow(max(0.,1.-r),2.);
		energy=type<2.5?(glow*1.9+star*.55)*f*f:glow*(sin(age*PI)*.66);
	}
	ALBEDO=paint*flash_gain;
	ALPHA=clamp(energy*weight,0.,1.);
}
