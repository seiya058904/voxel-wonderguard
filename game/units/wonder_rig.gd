extends "res://units/tower_rig.gd"
## Shared joinery for the visiting workshops. Everything, including flying pieces,
## is a rigid joint on the same instanced surface. Most ornaments keep their parent pin.
const SIDES := [-1., 1.]
const SOOT := Color("201b2e")
const WALNUT := Color("612f27")
const TANGERINE := Color("ff900e")
const BUTTER := Color("ffe486")
const GILT := Color("ffb431")
const BLUSH := Color("ff7e91")
const SKY := Color("4ed7fa")
const NIGHT := Color("193873")
const SEA := Color("118980")
const PLUM := Color("882847")
const IRIS_BLUE := Color("8369eb")
const MINT := Color("37f5c1")
const MILK := Color("fff7e4")
const ENAMEL := Finish.ARMOUR
const GLAZE := Finish.PORCELAIN
const CUT := Finish.VITREOUS
const EYE := Finish.EYE

func _choice(normal: Color, first: Color, second: Color) -> Color:
	return first if path == 1 else second if path == 2 else normal

# Faceted fruit, balloons or round shells. Each band is a separate stepped plate.
func _oval(at: Vector3, size: Vector3, tint: Color, finish := Finish.LACQUER) -> void:
	for i in range(-2, 3):
		var f: float = [1., .9, .64][absi(i)]
		slab(at.x, at.y + i * size.y * .199, at.z, size.x * f, size.y * .201, size.z * f,
			minf(size.x, size.z) * f * .23, tint, finish)

func _stud(x: float, y: float, z: float, r: float, tint := GILT) -> void:
	box(x, y, z, r, r, r * .72, tint, BR, Vector3(0,0,45))
	box(x, y, z + .39 * r, .49 * r, .49 * r, .23 * r, BUTTER, BR)

func _bead_eye(x: float, y: float, z: float, w: float, rim := WALNUT) -> void:
	mask(x, y, z, w, w * 1.21, .83, w * .22, rim)
	mask(x, y + .17, z + .36, w * .83, w * 1.07, .84, w * .19, Color("100e23"), BR)
	box(x - .14 * w, y + .24 * w, z + .89, .32 * w, .32 * w, .34, MILK, EYE)
	box(x + .19 * w, y - .21 * w, z + .84, .16 * w, .16 * w, .24, SKY, GLAZE)

func _star(at: Vector3, scale: float, tint := GILT, finish := BR) -> void:
	motif(["...x...","..xxx..","xxxxxxx",".xxxxx.",".xxxxx.",".xx.xx.","x.....x"], at, scale, scale, tint, finish)

func _gem(at: Vector3, r: float, tint: Color) -> void:
	push(at, Vector3(0,45,0))
	for i in range(-2, 3):
		var w := (1.72 - .56 * absi(i)) * r
		box(0, .47 * i * r, 0, w, .48 * r, w, tint.lightened(.13 * (i + 2)), CUT)
	box(-.71*r, .38*r, .61*r, .27*r, .64*r, .23*r, MILK, EYE)
	pop()

# A hollow +Z tube with a recessed luminous breech. tip() belongs to the
# outermost barrel, never a ground decoration or the shared chassis.
func _tube(length: float, r: float, casing: Color, rim: Color, flame: Color, recessed := false) -> void:
	mask(0,0,-.8,r*2.38,r*2.38,3.6,.57*r,SOOT,FE)
	ring(0,0,length*.44,r*.82,r*.45,length*.94,casing,ENAMEL)
	ring(0,0,.96,r*1.03,.29*r,2.34,rim,BR)
	ring(0,0,length-.63,r*.94,.37*r,1.88,rim,BR)
	var seat := length - (r*.84 if recessed else 2.71)
	mask(0,0,seat,r*1.51,r*1.51,1.22,r*.36,SOOT)
	if recessed:
		ring(0,0,length-r*.41,r*.66,r*.23,r*.64,Color("341e25"),FE)
		mask(0,0,seat+.69,r*.63,r*.63,.37,r*.14,flame,CUT)
	else:
		mask(0,0,seat+.69,r*1.12,r*1.12,.37,r*.25,flame,LIT)
		box(0,0,seat+.97,.47*r,.47*r,.25,LEMON,CORE,Vector3(0,0,45))
	tip(Vector3(0,0,length+.46))

# Brass-edged wooden case. Pins at each corner keep the feet readable
# regardless of the active gun's orientation.
func _case(body: Color, rim: Color, w := 24., d := 22.) -> void:
	joint(J.BASE)
	slab(0,1.22,0,w+1.7,2.44,d+1.7,2.8,SOOT,FE)
	slab(0,2.79,0,w,2.81,d,2.4,body)
	slab(0,4.21,0,w+.42,.81,d+.42,2.51,rim,BR)
	slab(0,5.17,0,w-3.6,1.29,d-3.6,2.8,WALNUT)
	for x in SIDES:
		for z in SIDES:
			box(x*(w*.5-1.4),2.51,z*(d*.5-1.4),4.5,4.39,4.5,rim,BR)
			box(x*(w*.5-1.4),2.53,z*(d*.5+1.),1.47,1.47,.63,BUTTER,BR)
			box(x*(w*.5+1.),2.53,z*(d*.5-1.4),.63,1.47,1.47,BUTTER,BR)
	joint(J.BODY)
	slab(0,6.1,0,17.,1.67,16.,4.,SOOT,FE)
	slab(0,7.21,0,15.4,1.29,14.5,3.3,rim,BR)

func _sparkle(at: Vector3, tint: Color, r := 1.) -> void:
	joint(J.FIREFLY,at)
	box(at.x,at.y,at.z,.78*r,3.17*r,.78*r,tint,LIT)
	box(at.x,at.y,at.z,2.17*r,.82*r,.77*r,LEMON,EYE)

func _key(x: float, y: float, z: float, r: float, rim := GILT) -> void:
	push(Vector3(x,y,z),Vector3(0,90*signf(x),0))
	joint(J.WIND_KEY)
	mask(0,0,0,r*1.54,r*1.54,2.,r*.32,WALNUT,BR)
	box(0,0,2.4,r*.81,r*.82,5.,rim,BR)
	for side in SIDES:
		ring(0,side*r,5.1,r,r*.56,1.64,rim,BR)
	box(0,0,5.5,r*1.19,r*1.19,1.22,BUTTER,BR,Vector3(0,0,45))
	pop()
