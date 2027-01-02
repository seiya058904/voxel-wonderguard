extends Camera3D
## Smooth orthographic tabletop camera. Coordinates already include canvas stretch.
var yaw := 7.0
var pitch := 43.0
var span := 20.15
var centre := Vector3(0.0,0.0,0.45)
var goal_yaw := 7.0
var goal_pitch := 43.0
var goal_span := 20.15
var goal_centre := Vector3(0.0,0.0,0.45)
var recoil := 0.0
var calm := false
var _moment := 0.0
var _motion := CameraAttributesPractical.new()
var _menu := false
var _lens := false
var _atlas := false

func _ready() -> void:
	projection = Camera3D.PROJECTION_ORTHOGONAL
	current = true
	near = .2
	far = 94.
	attributes = _motion
	_apply()

func home() -> void:
	_menu = false
	_atlas = false
	goal_yaw = 7.0
	goal_pitch = 43.0
	goal_span = 20.15
	goal_centre = Vector3(0.0,0.0,0.45)
	lens(false)

func title(on: bool = true) -> void:
	_menu = on
	_atlas = false
	goal_yaw = -15.0
	goal_pitch = 34.0
	goal_span = 14.3
	goal_centre = Vector3(3.31,1.28,-2.87)
	lens(true)

func atlas(id:int)->void:
	_menu=false
	_atlas=true
	goal_yaw=[6.,-4.,4.,6.,-6.,5.,-18.,6.,0.,0.,15.,0.,0.,0.,15.,0.][id]
	goal_pitch=[41.,39.,43.,44.,42.,42.,28.,33.,29.,29.,24.,32.,31.,32.,24.,30.][id]
	goal_span=[30.95,31.62,32.32,32.26,31.54,32.44,36.5,32.8,33.,33.,33.,33.,33.,33.,33.,33.][id]
	goal_centre=Vector3(0,-1.21,0)
	lens(false)
	snap()

# A small easing movement after the cut keeps the framing inside the
# island. The same camera transform is used for input and for rendering.
func settle()->void:
	if calm:return
	span=goal_span*1.034
	_apply()

func lens(on: bool) -> void:
	on = on and RenderingServer.get_current_rendering_method()!="gl_compatibility"
	_lens = on
	_motion.dof_blur_far_enabled = on
	_motion.dof_blur_far_distance = 53.2
	_motion.dof_blur_far_transition = 4.0
	_motion.dof_blur_near_enabled = on
	_motion.dof_blur_near_distance = 39.5
	_motion.dof_blur_near_transition = 4.5
	_motion.dof_blur_amount = 0.075

func focus(where: Vector3, turn: float, elevation: float, height: float, instant: bool = false) -> void:
	_menu = false
	_atlas = false
	goal_centre = where
	goal_yaw = turn
	goal_pitch = elevation
	goal_span = height
	if instant: snap()

func snap() -> void:
	yaw = goal_yaw
	pitch = goal_pitch
	centre = goal_centre
	span = goal_span
	recoil = 0.0
	_apply()

func terrain(screen: Vector2) -> Vector2:
	var o := project_ray_origin(screen)
	var dir := project_ray_normal(screen)
	var p := o - dir * o.y / dir.y
	return Vector2(p.x,p.z)

func project(p: Vector2, y: float = 0.0) -> Vector2:
	return unproject_position(Vector3(p.x,y,p.y))

func zoom(amount: float, at: Vector2) -> void:
	var next := clampf(goal_span * pow(1.13,amount),5.0,32.0)
	var point := terrain(at)
	var fraction := 1.0 - next / goal_span
	goal_centre += (Vector3(point.x,0,point.y) - goal_centre) * fraction
	goal_span = next
	if next > 20.6: goal_centre = goal_centre.lerp(Vector3(0,0,.45),clampf(fraction*-2,0,1))
	_limit()

func orbit(offset: Vector2) -> void:
	goal_yaw -= offset.x * .26
	goal_pitch = clampf(goal_pitch+offset.y*.21,22.,78.)

# Use the destination pose so successive touch events in one frame compose.
# The midpoint stays on the same tile throughout a twist or pinch.
func _ground_offset(screen_pos:Vector2) -> Vector3:
	var screen:=get_viewport().get_visible_rect().size
	var offset:=(screen_pos-screen*.5)*goal_span*maxf(1.,1.68*screen.y/screen.x)/screen.y
	var angle:=deg_to_rad(goal_yaw)
	var slope:=deg_to_rad(goal_pitch)
	var depth:=(offset.y-goal_centre.y*cos(slope))/sin(slope)
	return Vector3(cos(angle)*offset.x+sin(angle)*depth,0.,cos(angle)*depth-sin(angle)*offset.x)

func pinch(fixed:Vector2,before:Vector2,after:Vector2)->void:
	var focus_at:=goal_centre+_ground_offset(fixed+before*.5)
	goal_span=clampf(goal_span*before.length()/after.length(),5.,32.)
	goal_yaw+=rad_to_deg(before.angle_to(after))
	goal_pitch=clampf(goal_pitch+(after.y-before.y)*.068,22.,78.)
	goal_centre=focus_at-_ground_offset(fixed+after*.5)
	_limit()

func pan(drag: Vector2) -> void:
	var q := terrain(Vector2.ZERO)-terrain(drag)
	goal_centre += Vector3(q.x,0,q.y)
	_limit()

func _limit() -> void:
	goal_centre.x = clampf(goal_centre.x,-14.1,14.1)
	goal_centre.z = clampf(goal_centre.z,-8.0,8.4)

func kick(impact: float) -> void:
	if not calm: recoil = maxf(recoil, minf(0.17,impact))

func advance(dt: float) -> void:
	_moment += dt
	if _menu and not calm:
		goal_yaw = -15.0 + 5.5 * sin(_moment * 0.16)
		goal_pitch = 34.0 + 1.8 * sin(_moment*.22)
	var f := 1.0-exp(-dt*(22. if calm else (16. if _atlas else 11.2)))
	yaw += wrapf(goal_yaw-yaw,-180.,180.)*f
	pitch = lerpf(pitch,goal_pitch,f)
	span = lerpf(span,goal_span,f)
	centre = centre.lerp(goal_centre,f)
	recoil = move_toward(recoil,0.0,dt*0.76)
	_apply()

func _apply() -> void:
	var theta := deg_to_rad(yaw)
	var phi := deg_to_rad(pitch)
	var line := Vector3(sin(theta)*cos(phi),sin(phi),cos(theta)*cos(phi))
	var target := centre
	if recoil > 0.0 and not calm:
		target += Vector3(cos(_moment*70.0),0,sin(_moment*55.0))*recoil
	var screen := get_viewport().get_visible_rect().size
	var aspect := screen.x / maxf(1.0,screen.y)
	size = span * maxf(1.0,1.68/aspect)
	if _atlas:
		var width:=maxf(1.,screen.x-548.)
		size=span*maxf(.88,1052./width*screen.y/900.)
		var right:=Vector3(cos(theta),0,-sin(theta))
		target-=right*(260.*size/screen.y)
	look_at_from_position(target + line * 47.0, target)
