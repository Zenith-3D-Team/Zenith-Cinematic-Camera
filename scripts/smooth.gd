extends RefCounted
## Smoothing for every move the camera makes: easing, damping, a critically damped spring, ramped
## speeds (no instant starts or stops), and the Pose the modes hand to the director.


## Where the camera is and where it looks: yaw turns about the vertical (0 looks north, positive
## turns left, towards west), pitch tilts (negative looks down), both in radians; fov in degrees
## (0: the add-on's setting); ortho > 0 is an orthographic camera that many tiles high.
class Pose:
	static var _nat_inst: Object = null

	static func _native() -> Object:
		if _nat_inst == null and ClassDB.class_exists(&"CinematicCameraNative"):
			_nat_inst = ClassDB.instantiate(&"CinematicCameraNative")
		return _nat_inst

	var pos := Vector3.ZERO
	var yaw := 0.0
	var pitch := 0.0
	var fov := 0.0
	var ortho := 0.0

	func copy() -> Pose:
		var p := Pose.new()
		p.pos = pos
		p.yaw = yaw
		p.pitch = pitch
		p.fov = fov
		p.ortho = ortho
		return p

	func basis() -> Basis:
		return Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)

	func transform() -> Transform3D:
		return Transform3D(basis(), pos)

	## The way it looks (unit vector).
	func forward() -> Vector3:
		return -basis().z

	## Turns it to look at a point.
	func look_at_point(at: Vector3) -> void:
		var nat: Object = _native()
		if nat != null:
			var res: Array = nat.call(&"pose_look_at", pos, at)
			if res.size() >= 2:
				yaw = float(res[0])
				pitch = float(res[1])
			return
		var d := at - pos
		if d.length() < 0.001:
			return
		d = d.normalized()
		yaw = atan2(-d.x, -d.z)
		pitch = asin(clampf(d.y, -1.0, 1.0))


static var _nat_inst: Object = null


static func _native() -> Object:
	if _nat_inst == null and ClassDB.class_exists(&"CinematicCameraNative"):
		_nat_inst = ClassDB.instantiate(&"CinematicCameraNative")
	return _nat_inst


static func native() -> Object:
	return _native()


static func pose_from(t: Transform3D, fov := 0.0) -> Pose:
	var p := Pose.new()
	p.pos = t.origin
	var e := t.basis.orthonormalized().get_euler()  # YXZ: x pitch, y yaw
	p.pitch = e.x
	p.yaw = e.y
	p.fov = fov
	return p


## a and b mixed by t (0 a, 1 b): positions straight, angles the short way round.
static func mix(a: Pose, b: Pose, t: float) -> Pose:
	var p := Pose.new()
	p.pos = a.pos.lerp(b.pos, t)
	p.yaw = lerp_angle(a.yaw, b.yaw, t)
	p.pitch = lerpf(a.pitch, b.pitch, t)
	var fa := a.fov if a.fov > 0.0 else b.fov
	var fb := b.fov if b.fov > 0.0 else a.fov
	p.fov = lerpf(fa, fb, t)
	p.ortho = b.ortho if t >= 0.5 else a.ortho
	return p


## Exponential approach: the share of the way to go covered this frame, frame-rate independent.
static func blend(rate: float, delta: float) -> float:
	var nat: Object = _native()
	if nat != null:
		return float(nat.call(&"smooth_blend", rate, delta))
	return 1.0 - exp(-rate * delta)


## Slow at both ends, 0 -> 0, 1 -> 1 (smootherstep: no jolt at either end).
static func ease_in_out(t: float) -> float:
	var nat: Object = _native()
	if nat != null:
		return float(nat.call(&"smooth_ease_in_out", t))
	t = clampf(t, 0.0, 1.0)
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0)


## Distance covered after `t` seconds by something that speeds up smoothly from rest to `speed`
## over `ramp` seconds and then keeps going.
static func ramp_distance(t: float, speed: float, ramp: float) -> float:
	var nat: Object = _native()
	if nat != null:
		return float(nat.call(&"smooth_ramp_distance", t, speed, ramp))
	return 0.0


## A move of `length` at `speed` that starts and stops smoothly: [distance at time t, its whole
## duration]. Short moves ramp over less time.
static func ramped_move(t: float, length: float, speed: float, ramp: float) -> Array:
	var nat: Object = _native()
	if nat != null:
		var v: Vector2 = nat.call(&"smooth_ramped_move", t, length, speed, ramp)
		return [v.x, v.y]
	return [0.0, 0.0]


## A critically damped spring: follows a moving goal smoothly, never overshooting.
class Spring:
	static var _nat_inst: Object = null

	static func _native() -> Object:
		if _nat_inst == null and ClassDB.class_exists(&"CinematicCameraNative"):
			_nat_inst = ClassDB.instantiate(&"CinematicCameraNative")
		return _nat_inst

	var value := Vector3.ZERO
	var velocity := Vector3.ZERO
	var started := false

	func reset(v: Vector3) -> void:
		value = v
		velocity = Vector3.ZERO
		started = true

	## `omega` is its stiffness (about 4 / the seconds it takes to catch up).
	func update(goal: Vector3, omega: float, delta: float) -> Vector3:
		var nat: Object = _native()
		if nat != null:
			var r: Array = nat.call(&"spring_step", value, velocity, started, goal, omega, delta)
			if r.size() >= 3:
				value = r[0] as Vector3
				velocity = r[1] as Vector3
				started = bool(r[2])
			return value
		if not started:
			reset(goal)
			return value
		return value
