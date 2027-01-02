extends RefCounted
## Only event-time points need CPU transforms. The matching joints in
## figurine.gdshader still animate every vertex in the instanced draw.
const J := preload("res://units/tower_rig.gd").J
const F := preload("res://units/foe_rig.gd").J

static func _x(v: Vector3, center: Vector3, a: float) -> Vector3:
	return center + (v - center).rotated(Vector3.RIGHT, a)

static func _y(v: Vector3, center: Vector3, a: float) -> Vector3:
	return center + (v - center).rotated(Vector3.UP, a)

static func _z(v: Vector3, center: Vector3, a: float) -> Vector3:
	return center + (v - center).rotated(Vector3.BACK, a)

static func tower(point: Vector3, socket: Vector4, data: Color) -> Vector3:
	var pivot := Vector3(socket.x, socket.y, socket.z)
	var part := int(socket.w)
	var t := data.r
	var kick := absf(data.g)
	var second := data.g < .0
	var charge := fposmod(data.a, 2.0)
	var breath := sin(2.1 * t)
	var spring:=kick*(1.-kick)
	var offset := Vector3(0, .019 * breath - .044 * kick + .157 * spring - .028 * charge, -.098 * spring)
	match part:
		J.RAM:
			offset.z -= .155 * kick + .038 * charge
		J.JEWEL:
			offset.y += .072 * breath + charge * .06
			point = _y(point, pivot, 1.4 * t)
		J.CANNON, J.SECOND:
			var force := kick if (part == J.SECOND) == second else .13 * kick
			offset.z -= .19 * force
			offset.y -= .055 * force
			point = _x(point, pivot, -.08 * force)
		J.FLOAT:
			offset.y += .048 * sin(4.0 * t + pivot.z * 7.0) + charge * .08
		J.CLOCK, J.CLOCK_BACK:
			var speed := 1. if part == J.CLOCK else -1.
			var drive := Basis(Vector3.RIGHT,-.38397)
			point = pivot + drive * (Basis(Vector3.BACK, speed*(t*.53+kick*.13)) * (drive.transposed() * (point-pivot)))
		J.ROTOR:
			point = _z(point, pivot, t * .27 + .69 * charge + kick * 1.18)
			offset.z -= .094 * kick
		J.SWORD:
			point = _y(point, pivot, t * .96 + kick * .32)
			offset.y += .083 * sin(t * 3.0 + pivot.y * 8.63) + .10 * charge
		J.VULPINE_CRYSTAL:
			var neck := Vector3(0.,1.68,.05)
			point = _z(point,pivot,.19*breath + .67*charge - .91*kick)
			point = _x(point,neck,.039*breath + .18*charge - .21*kick)
			point = _y(point,neck,sin(1.61*t)*.14*(1.-maxf(charge,kick)))
		J.STORM_STONE:
			var glide:=sin(t*2.69)
			point=_y(point,pivot,1.4*t)
			point=_x(point,Vector3(0.,1.68,0.),.088*glide-.143*kick)
			offset.y+=glide*.089+.144*charge+.037*breath
		J.CRYSTAL:
			offset.y += .064 * breath
			point = _z(point, pivot, .44 * t + .19 * kick)
		J.BARB:
			var draw_back := charge * .239 + .37 * sin(PI * kick) - .084 * kick
			offset.z -= draw_back
			offset.y -= .306 * draw_back
		J.STAFF:
			point = _z(point, pivot, .09 * cos(t * 2.56) - .17 * kick)
			point = _x(point, pivot, .08 * sin(t * 2.56) + .23 * kick - .16 * charge)
		J.SUSHI:
			point = _z(point,pivot,2.23*t+1.21*kick)
			offset.y += .068 * sin(4.31*t+pivot.x*2.08)
			offset.z += .091 * kick
		J.CHOP:
			var side := signf(pivot.x)
			var pulse := kick if second == (side > 0.) else .23 * kick
			point = _y(point, pivot, -side * (.11 * charge + .16 * pulse))
			point = _x(point, pivot, .13 * sin(t * 5.3 + side) - .25 * charge + .57 * pulse)
			var hinge := Vector3(0., 1.06, .0)
			point = _x(point, hinge, .028 * breath + .073 * kick)
			point = _z(point, hinge, .063 * sin(t * 3.9))
			offset.y += .031 * cos(4.1 * t) + charge * .037
		J.ORRERY:
			point = _z(point, Vector3(.31, .88, 0.), .034 * sin(2.11 * t) + .137 * charge - .19 * kick)
		J.SCHOLAR, J.BOOK_HAND:
			if part == J.BOOK_HAND:
				point = _y(point,pivot,-.29*kick)
				point = _z(point,pivot,.083*breath+.32*charge-.43*kick)
			var trot := sin(4.67 * t)
			point = _z(point, Vector3(.0, .51, .0), .064 * trot + .116 * kick)
			offset.y += .061 * absf(trot)
		J.SHEEP, J.RAM_BELL:
			var beat := sin(2.67 * t)
			if part == J.RAM_BELL:
				point = _x(point,pivot,.17*beat+.37*kick-.18*charge)
				point = _z(point,pivot,.16*sin(4.93*t+.71)+.24*kick)
			point = _x(point, Vector3(.0, 1.16, .0), .061 * beat + .16 * charge - .14 * kick)
			offset.y += .086 * beat + .057 * charge + .136 * kick
		J.BEAK, J.HUM:
			var flight := t * 4.7
			point = _x(point, Vector3(.0, 1.23, .17), .042 * sin(flight) + .041 * charge - .061 * kick)
			offset.y += .063 * sin(flight) + .063 * charge
			offset.z += .039 * cos(flight) - (.147 if part==J.BEAK else .107)*kick
		J.BAMBOO:
			var inhale := t * 2.41
			var drift := sin(t * 2.87 + pivot.x * 3.41 + pivot.y * 1.31)
			point = _z(point, pivot, .113 * breath + .26 * charge)
			point = _x(point, pivot, .19 * drift + .41 * kick)
			point = _y(point, Vector3(-.16, .53, .0), .12 * sin(inhale) + .21 * charge - .36 * kick)
			offset.y += .029 * cos(inhale) + .087 * drift + .13 * charge
			offset.z += .19 * kick
		J.THUNDERBALL:
			offset.y += .047 * sin(t * 3.18) + .071 * charge - .052 * kick
			offset.z += .12 * kick
		J.ARROW:
			offset.z += .16 * kick - .183 * charge - .141 * sin(kick * PI)
		J.ACORN:
			offset += Vector3(-.051, .03, .041) * charge + Vector3(.073, .069, .142) * kick
			offset.y += .053 * sin(t * 2.73)
		J.NIXIE_GEM:
			var flight := Vector3(.0, 1.68, .0)
			point = _x(point, pivot, .083 * sin(3.44 * t) - .29 * charge + .53 * kick)
			point = _z(point, pivot, .11 * breath + .23 * charge - .19 * kick)
			point = _z(point, flight, .064 * sin(t * 2.13))
			point = _x(point, flight, .047 * sin(t * 3.26) - .16 * charge + .21 * kick)
			offset.y += .069 * sin(t * 3.31) + .054 * charge + .155 * kick + .063 * sin(t * 4.31) + .079 * charge
		J.SUN_GLASS:
			var fulcrum := Vector3(.0,1.41,-.041)
			point = _z(point,pivot,t*.47+.16*charge)
			point = _z(point,fulcrum,.064*sin(t*1.77))
			point = _y(point,fulcrum,.091*sin(t*1.68))
			point = _x(point,fulcrum,.037*breath-.063*charge+.086*kick)
			offset.z += .041*sin(t*4.16)+.109*charge-.057*kick
		J.LADLE, J.SPORE:
			var stir := t * 3.81
			point = _x(point,pivot,.11*sin(stir)+.09*charge-.47*kick)
			point = _y(point,pivot,.23*cos(stir)-.24*charge+.157*kick)
		J.CARROT:
			offset.z -= .093*charge + .29*sin(PI*kick) - .045*kick
			offset.y += .017*sin(3.61*t)
		J.HOWITZER:
			point = _x(point,pivot,.036*sin(t*2.76)-.23*charge-.11*kick)
			offset -= Vector3(.0,.061,.219)*kick
		J.SPELL:
			point = _z(point,pivot,.11*breath-.14*charge+.19*kick)
			point = _x(point,pivot,.057*sin(2.44*t)-.19*charge+.46*kick)
		J.LIGHTNING:
			offset.y += .071*sin(t*3.71)+.119*charge-.061*kick
		J.ECLIPSE:
			offset.z += .081*charge-.093*kick
		J.FLASK:
			point = _x(point,pivot,.17*cos(t*3.11)-.39*charge+.64*kick)
			point = _z(point,pivot,.11*breath+.27*charge-.19*kick)
		J.RAILGUN:
			var anchor := Vector3(.0,1.37,-.07)
			var hover := .069*sin(4.81*t)+.086*charge-.041*kick
			var recoil := kick if (pivot.x>0.)==second else .14*kick
			point.z -= .139*recoil
			point = _z(point,anchor,.061*sin(t*2.93))
			point = _x(point,anchor,.071*sin(t*3.37)-.121*charge+.094*kick)
			offset += Vector3(.031*sin(t*2.73),hover,.049*cos(t*3.81)-.091*kick)
		J.TABOR:
			offset.y += -.043*kick+.027*sin(PI*kick)
		J.FISH:
			point = _z(point,pivot,.043*breath-.14*charge+.29*kick)
			point = _x(point,pivot,.041*sin(t*2.74)-.34*charge+.93*kick+.17*sin(PI*kick))
			point = _y(point,pivot,.074*cos(t*3.07)+.24*charge-.41*kick)
		J.SAX:
			var bar:=6.21*t
			var hip:=Vector3(.0,1.04,-.037)
			point = _x(point,pivot,.061*cos(bar)-.141*charge-.197*kick)
			point = _y(point,pivot,.136*sin(bar*.5+.61)-.179*charge+.31*kick)
			point = _x(point,hip,.048*sin(bar)-.11*charge-.16*kick)
			point = _z(point,hip,.081*sin(bar*.5)-.041*charge+.086*kick)
			offset.y += .031*sin(bar)+.054*kick
		J.UMBRA:
			# The beam leaves the centre of the black sun, even as the neck bends.
			var neck:=Vector3(-.38,1.52,-.38)
			point = _x(point,neck,.037*breath-.103*charge+.092*kick)
			point = _y(point,neck,.052*sin(1.79*t)+.053*charge-.033*kick)
			offset += Vector3(0.,.023*breath+.055*charge,.03*sin(t*2.5)-.105*charge+.081*kick)
		J.BLOWPIPE:
			var neck:=Vector3(.0,1.37,.061)
			point = _x(point,pivot,.067*breath-.19*charge+.19*kick)
			point = _y(point,neck,.067*sin(1.71*t)+.041*charge)
			point = _x(point,neck,.049*breath-.11*charge+.076*kick)
			offset.z += .031*charge+.074*kick
		J.GAUSS:
			point = _x(point,pivot,.021*sin(2.47*t)-.024*charge-.063*kick)
			offset += Vector3(.0,-.027*kick,-.19*kick-.031*charge)
		J.SALVO:
			var released := (1.-smoothstep(.69,.98,kick))*smoothstep(.0,.33,kick)
			point.y = pivot.y+(point.y-pivot.y)*(1.-released)
			offset.y += .029*breath+.31*charge+.39*kick-.31*released
		J.ICE_CORE:
			var slide := .043*breath+.107*charge-.241*kick
			offset += Vector3(.0,.1391731,.9902681)*slide
		J.DIODE:
			offset.y += .058*sin(t*3.91)+.091*charge+.17*kick
		J.NOZZLE:
			point = _x(point,pivot,.041*sin(2.71*t)-.14*charge-.071*kick)
			offset += Vector3(.0,.743145,.669131)*(-.151*kick+.037*charge)
		# These are also used by the single-threaded WebGL rig.
		J.TRUNNION:
			point = _x(point, pivot, .035 * breath - .16 * charge - .084 * kick)
			offset -= Vector3(0, .137, .179) * kick
		J.LANCER:
			var force := kick if (pivot.x > 0.) == second or pivot.x == 0. else .09 * kick
			offset.z += .041 * charge - .216 * force
			offset.y -= .035 * force
		J.AUGER, J.FAN_BLADE, J.PRISM_LENS:
			var speed := 5.7 if part == J.AUGER else (3.7 if part == J.FAN_BLADE else .66)
			point = _z(point, pivot, t * speed + .41 * charge + .92 * kick)
			offset.z -= .22 * kick - .095 * charge if part == J.AUGER else .064 * kick
		J.STAMEN:
			offset.y += .061 * breath + .113 * charge + .091 * kick
			point = _y(point, pivot, 1.6 * t + .63 * kick)
		J.HULL, J.CALF:
			offset += Vector3(0., .096 * sin(t * 3.7) + .093 * charge, .036 * cos(t * 3.7) - .154 * kick)
			if part==J.CALF:
				var wake:=3.13*t+1.17*signf(pivot.x)
				offset+=Vector3(.06*sin(wake),.118*cos(wake),.17*sin(wake))
		J.PENDULUM:
			point = _x(point, pivot, .11 * sin(t * 2.71 + pivot.z * 4.9) + .19 * charge)
			point = _z(point, pivot, .18 * sin(3.3 * t + pivot.x * 4.8) - .41 * kick)
		J.FLING:
			point = _x(point, pivot, .089 * breath - .47 * charge + .71 * kick)
		J.SPELL_BALL:
			point = pivot + (point - pivot) * (1. + .054 * breath + .14 * charge - .083 * kick)
			offset.y += .065 * sin(t * 2.72) + .053 * charge
		J.COWL:
			offset.x += signf(pivot.x) * (.049 * breath + .166 * charge + .062 * kick)
			point = _y(point, pivot, signf(pivot.x) * (.24 * charge - .15 * kick))
		J.KALEIDOSCOPE, J.SUNDIAL:
			var pitch := .20943951 if part == J.KALEIDOSCOPE else .54105207
			point = _x(point, pivot, pitch)
			point = _z(point, pivot, t * .66 + .41 * charge + .92 * kick)
			point = _x(point, pivot, -pitch)
		J.STRUM:
			point = _x(point, pivot, .054 * breath - .16 * charge + .34 * kick)
			point = _z(point, pivot, .064 * sin(5.3 * t) + .14 * charge - .26 * kick)
		J.ICE_CHISEL:
			offset.y += .032 * sin(10. * t) + .14 * charge - .28 * kick
		J.GANTRY:
			point = _z(point, pivot, .078 * sin(2.3 * t) - .14 * kick)
			offset.y += .055 * breath + .083 * charge - .096 * kick
		J.RIFT:
			# Both mouths of the slit open on the same beat, along opposite normals.
			point.z = pivot.z + (point.z - pivot.z) * (1. + .16 * charge + .47 * kick)
			offset.y += .044 * breath + .067 * charge
		J.THUNDER_VANE:
			var aim := 1. - maxf(charge, smoothstep(.02, .58, kick))
			point = _x(point, pivot, .13 * charge - .077 * kick)
			point = _y(point, pivot, aim * (.43 + .21 * breath))
		J.INK_QUILL:
			point = _x(point, pivot, .17 * charge - .25 * kick)
			point = _z(point, pivot, signf(pivot.x) * (.077 * breath - .33 * charge + .51 * kick))
		J.WYRM_BREATH:
			var skull := Vector3(.0, 1.95, .10)
			point = pivot + (point - pivot) * (1. + .064 * breath + .23 * charge - .19 * kick)
			point = _x(point, skull, .052 * breath - .114 * charge + .086 * kick)
			point = _y(point, skull, .083 * sin(t * 1.67) * (1. - maxf(charge, kick)))
			offset += Vector3(.034 * sin(t * 2.47), .057 * breath + .078 * charge - .071 * kick,
				.029 * sin(t * 1.71) - .118 * charge + .114 * kick)
		J.RAY_WELL:
			point = pivot + (point - pivot) * (1. + .071 * breath + .22 * charge - .11 * kick)
			offset.y += .043 * breath + .057 * charge - .067 * kick
		J.BEACON:
			point = _y(point, pivot, .11 * breath - .21 * charge + .17 * kick)
			offset.y += .021 * breath + .041 * charge - .036 * kick
		J.ORCHID:
			point = pivot + (point - pivot) * (1. + .054 * breath + .114 * charge + .091 * kick)
			point = _x(point, pivot, .083 * sin(2.91 * t + 1.71 * pivot.x) + .21 * charge - .37 * kick)
			point = _z(point, pivot, .074 * breath + .21 * charge - .19 * kick)
		J.LILY_DROP:
			point = _y(point, pivot, 1.21 * t + .72 * kick)
			point = _x(point, pivot, .047 * breath - .13 * charge + .23 * kick)
			point = _z(point, pivot, .113 * sin(2.74 * t + pivot.x * 3.1) + .21 * charge - .29 * kick)
		J.MAPLE_LAMP:
			point = _y(point, pivot, .13 * sin(1.7 * t) + .31 * charge - .41 * kick)
			point = _x(point, pivot, .047 * breath + .09 * charge - .17 * kick)
			point = _z(point, pivot, .091 * sin(2.71 * t + pivot.x) - .12 * charge + .19 * kick)
		J.TRAP_LURE:
			point.z = pivot.z + (point.z - pivot.z) * (1. + .046 * breath - .17 * charge + .23 * kick)
			offset.y += .027 * sin(4.1 * t) + .043 * charge
		J.MECH_RACK, J.MECH_ROUND:
			var force := kick if (pivot.x > .0) == second else .11 * kick
			var pitch := .041 * sin(2.37 * t + signf(pivot.x)) - .41 * charge - .31 * force
			point = _x(point, pivot, pitch)
			offset -= Vector3(.0, .079, .13) * force
			if part == J.MECH_ROUND:
				var reload := smoothstep(.0,.26,force) * (1. - smoothstep(.49,.97,force))
				offset += Vector3(.0,.276,.961).rotated(Vector3.RIGHT, pitch) * (.061 * charge + .123 * force - .29 * reload)
		J.FLIGHT_DECK:
			var deck := Vector3(.0, 1.55, .0)
			point = _x(point, deck, .037 * breath - .071 * charge + .089 * kick)
			point = _z(point, deck, .033 * sin(1.81 * t) + .041 * kick)
			offset += Vector3(.0, .112 * sin(2.63 * t) + .11 * charge - .081 * kick, -.14 * kick)
		J.RAIL_CLUSTER:
			var force := kick if pivot.x == .0 or (pivot.x > .0) == second else .17 * kick
			offset.z += .077 * charge - .27 * force
			offset.y -= .041 * force
		J.HOWITZER_TUBE, J.CHARGE_RAM:
			var force := kick if pivot.x == .0 or (pivot.x > .0) == second else .17 * kick
			var pitch := .031 * breath - .137 * charge - .071 * force
			var stroke := .047 * charge - .279 * force
			if part == J.CHARGE_RAM:
				stroke -= .215 * smoothstep(.04,.42,force) * (1. - smoothstep(.51,1.,force))
			point = _x(point + Vector3(.0, .559193, .829038) * stroke, pivot, pitch)
	return point + offset

static func boss(point: Vector3, socket: Vector4, data: Color, feedback: bool) -> Vector3:
	var part := int(socket.w)
	var pivot := Vector3(socket.x, socket.y, socket.z)
	var t := data.r
	var stride := data.g
	var hit := data.b if feedback else 0.
	var flags := roundi(data.a)
	var action := fposmod(data.a, 1.) / .49
	var gait := sin(stride)
	var breath := sin(2.1 * t)
	var offset := Vector3(gait * .0624, absf(gait) * .1404 + .0546 * breath, -.024 * hit)
	if (flags & 4) != 0 and feedback: offset.x += .028 * sin(t * 32.)
	match part:
		F.GHOSTFIRE:
			var plume := sin(t * 9.41 + point.x * 14.43 + point.z * 5.29)
			var fall := smoothstep(.39, .98, point.y - pivot.y + .71)
			offset.y += fall * .11 * plume
			offset.x += fall * .064 * sin(t * 7.44 + point.y * 5.67)
			var swing := -cos(stride) * (.32 if (flags & 16) else .18) - .088 * hit - action * .75
			point = _z(point, pivot, .051 * sin(t * 3.0))
			point = _x(point, pivot, swing)
		F.CARAMEL:
			var swing := signf(point.x) * .39 * cos(stride * .65 + .78) - .065
			if flags & 128:
				var u := 1.0 - action
				var press := lerpf(-.68, .46, smoothstep(.0, .29, u))
				swing = lerpf(press, swing, smoothstep(.44, 1., u))
				offset.y *= 1. - smoothstep(.17, .29, u) * (1. - smoothstep(.44, .59, u))
			else:
				swing = lerpf(swing, -.68, action)
			point = _x(point, pivot, swing)
		F.CROWN:
			var spring := .037 * sin(2. * stride + .54) + .021 * breath
			if flags & 128:
				var u := 1. - action
				spring += (.034 * cos((u - .36) * 21.) + .051) * (1. - smoothstep(.36, 1., u))
			offset += Vector3(spring, -spring * 1.51, spring) * (pivot - Vector3(0., 1.03, 0.))
			offset.y += .059 * absf(sin(2. * stride))
			point = _z(point, pivot, .074 * sin(2. * stride + .25) + .14 * action)
	return point + offset
