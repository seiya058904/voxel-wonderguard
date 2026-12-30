extends RefCounted
## Stepped ice lance, +Z from foot to tip. Thin offset blades leave a broken outline.
const Kit=preload("res://core/blocks.gd")
static var mesh:ArrayMesh

static func bake()->ArrayMesh:
	if mesh:return mesh
	var out:=Kit.new()
	var white:=Color.WHITE
	# The thickness of the central column changes at the frozen facets.
	var pts:=[Vector2(.0,.65),Vector2(.14,.87),Vector2(.33,1.),Vector2(.58,.82),Vector2(.74,.61),Vector2(.85,.39),Vector2(.94,.17),Vector2(1.,0.)]
	for i in pts.size()-1:
		var a:Vector2=pts[i]
		var b:Vector2=pts[i+1]
		var center:=Vector3(0,0,(a.x+b.x)*.5)
		out.add(center,Vector3(a.y,.59*a.y,b.x-a.x+.0001),white)
		out.add(center,Vector3(.59*a.y,a.y,b.x-a.x+.0001),white)
	for i in 3:
		var s:=1.-i*.23
		out.add(Vector3(.23,.26,.24+.14*i),Vector3(.17*s,.26*s,.29*s),white)
	mesh=out.mesh()
	return mesh
