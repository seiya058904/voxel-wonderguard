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
	var offset := Vector3(0, .019 * breath - .044 * kick, 0)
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
		J.ROTOR:
			point = _z(point, pivot, t * .27 + kick * 1.18)
			offset.z -= .094 * kick
		J.SWORD:
			point = _y(point, pivot, t * .96 + kick * .32)
			offset.y += .083 * sin(t * 3.0 + pivot.y * 8.63) + .10 * charge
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
		J.SCHOLAR:
			var trot := sin(4.67 * t)
			point = _z(point, Vector3(.0, .51, .0), .064 * trot + .116 * kick)
			offset.y += .061 * absf(trot)
		J.SHEEP:
			var beat := sin(2.67 * t)
			point = _x(point, Vector3(.0, 1.16, .0), .061 * beat + .16 * charge - .14 * kick)
			offset.y += .086 * beat + .057 * charge + .136 * kick
		J.BEAK:
			var flight := t * 4.7
			point = _x(point, Vector3(.0, 1.23, .17), .042 * sin(flight) + .041 * charge - .061 * kick)
			offset.y += .063 * sin(flight) + .063 * charge
			offset.z += .039 * cos(flight) - .147 * kick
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
			offset.y += .033 * sin(t * 2.73)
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
		J.SPORE:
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
		J.BREAST:
			var body:=Vector3(.0,.81,.041)
			point = pivot+(point-pivot)*(1.+.071*charge+.11*kick)
			point = _y(point,body,.051*sin(2.37*t)-.073*charge)
			point = _x(point,body,.039*breath-.096*charge+.13*kick)
			offset.z += .034*sin(3.47*t)+.071*charge+.063*kick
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
