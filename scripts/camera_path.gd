extends RefCounted
## Paths and keyframes: points placed round the base, each the camera's position, direction and
## field of view; the camera glides through them on a smooth curve (centripetal Catmull-Rom), at an
## even speed along it, easing in at the start and out at the end, or round and round as a loop.
## Paths are kept with the save (api.storage) and can be played again after the base changes.

const Smooth := preload("smooth.gd")

## Curve samples per stretch between two points (for an even speed along it).
const SAMPLES := 48
const RAMP := 2.0

var d  # the director
var takes_input := true
## The points: [{pos (Vector3), yaw, pitch, fov}].
var points: Array = []
var name := "Path 1"

var _t := 0.0
var _total := 0.0
var _pose := Smooth.Pose.new()
var _loop := false
var _nat: Object = null
var _warned := false


func _native() -> Object:
	if _nat == null and ClassDB.class_exists(&"CinematicCameraNative"):
		_nat = ClassDB.instantiate(&"CinematicCameraNative")
	return _nat


func _init(director) -> void:
	d = director


func label() -> String:
	return "Path \"%s\", %d points" % [name, points.size()]


func add_point(p: Smooth.Pose) -> void:
	points.append({"pos": p.pos, "yaw": p.yaw, "pitch": p.pitch, "fov": p.fov if p.fov > 0.0 else float(d.options["fov"])})


func remove_last() -> void:
	if not points.is_empty():
		points.pop_back()


func clear() -> void:
	points.clear()


func can_play() -> bool:
	return points.size() >= 2


func start(_from: Smooth.Pose) -> void:
	_t = 0.0
	_loop = bool(d.options["path_loop"]) and points.size() >= 3
	_build()


func stop() -> void:
	pass


func focus_point():
	return null


func update(delta: float) -> Smooth.Pose:
	var nat: Object = _native()
	if nat == null or points.size() < 2 or _total <= 0.0:
		return null
	_t += delta
	var speed := float(d.options["path_speed"])
	var step_res: Array = nat.call(&"path_step_distance", _t, speed, RAMP, _loop)
	if bool(step_res[0]):
		return null
	_sample(float(step_res[1]))
	return _pose


func input(_event: InputEvent) -> bool:
	return false


## Saved form (plain JSON): {"name", "points": [[x, y, z, yaw, pitch, fov], ...]}.
func to_data() -> Dictionary:
	var out: Array = []
	for p: Dictionary in points:
		var v: Vector3 = p["pos"]
		out.append([v.x, v.y, v.z, p["yaw"], p["pitch"], p["fov"]])
	return {"name": name, "points": out}


func from_data(data: Dictionary) -> void:
	points.clear()
	name = str(data.get("name", "Path"))
	for r in data.get("points", []):
		if r is Array and r.size() >= 6:
			points.append({"pos": Vector3(float(r[0]), float(r[1]), float(r[2])), "yaw": float(r[3]),
				"pitch": float(r[4]), "fov": float(r[5])})


func _build() -> void:
	_total = 0.0
	var nat: Object = _native()
	if nat == null:
		if not _warned:
			_warned = true
			push_error("Cinematic camera: CinematicCameraNative is missing (needs Zenith 0.3.3 or newer); camera paths are off.")
		return
	if points.size() < 2:
		return
	var pos_arr := PackedVector3Array()
	var yaw_arr := PackedFloat32Array()
	var pitch_arr := PackedFloat32Array()
	var fov_arr := PackedFloat32Array()
	for p: Dictionary in points:
		pos_arr.append(p["pos"] as Vector3)
		yaw_arr.append(float(p["yaw"]))
		pitch_arr.append(float(p["pitch"]))
		fov_arr.append(float(p["fov"]))
	_total = float(nat.call(&"path_build", pos_arr, yaw_arr, pitch_arr, fov_arr, _loop, SAMPLES))


## The pose at distance s along the curve.
func _sample(s: float) -> void:
	var nat: Object = _native()
	if nat == null:
		return
	var smp: Dictionary = nat.call(&"path_sample_s", s)
	if smp.is_empty():
		return
	_pose.pos = smp["pos"] as Vector3
	_pose.yaw = float(smp["yaw"])
	_pose.pitch = float(smp["pitch"])
	_pose.fov = float(smp["fov"])
