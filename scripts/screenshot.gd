extends RefCounted
## Screenshots (Zenith's add-on API 1.6): the "Take screenshot" key (F12 by default) and *Take a
## screenshot* in the camera window's Shot tab. Both call api.view.screenshot(), which holds the game
## (where the bridge may), hides the interface, draws everything at full detail, waits until what the
## camera sees is drawn, takes the picture at the Screenshot resolution and brings the interface back;
## Zenith shows its progress meanwhile and says "Screenshot saved". The key again (or Esc) cancels it.
## Screenshot mode (an option) holds the chunks already loaded while it is on
## (api.world.hold_chunks), so a shot after a long flight still shows everything flown over.

## Screenshot resolution: the window's size (0), or a 16:9 picture that many pixels high, drawn again
## off screen by Zenith at that size (the window's height framed: a window of another shape shows
## more or less at the sides).
const RESOLUTIONS := [["The window's size", 0], ["1080p (1920 × 1080)", 1080], ["1440p (2560 × 1440)", 1440],
	["4K (3840 × 2160)", 2160], ["5K (5120 × 2880)", 2880], ["8K (7680 × 4320)", 4320]]

var d  # the director (main.gd)
var _holding := false


func _init(director) -> void:
	d = director


## Zenith has the calls (API 1.6).
func available() -> bool:
	return d.api.get("level") != null and float(d.api.level) >= 1.6 - 0.0001


## One is being taken (the camera holds still meanwhile).
func busy() -> bool:
	return available() and d.api.in_game() and d.api.view.screenshot_busy()


## The picture's size for a Screenshot resolution (pixels high), or (0, 0) for the window's.
static func size_for(height: int) -> Vector2i:
	if height <= 0:
		return Vector2i.ZERO
	return Vector2i(roundi(height * 16.0 / 9.0), height)


## Takes one, or cancels the one being taken.
func take() -> void:
	if not available():
		d.api.ui.message("Screenshots need Zenith's add-on API 1.6: update Zenith")
		return
	if not d.api.in_game():
		return
	if d.api.view.screenshot_busy():
		if d.api.view.has_method("screenshot_cancel") and d.api.view.screenshot_cancel():
			d.api.note("screenshot cancelled")
		return
	var folder: String = str(d.options["screenshot_folder"]).strip_edges()
	# The game held while it is taken (Zenith lets it go after, and leaves a game you paused alone).
	var options: Dictionary = {"pause": true}
	var size := size_for(int(d.options["screenshot_resolution"]))
	if size != Vector2i.ZERO:
		options["size"] = size
	if folder != "":
		options["folder"] = folder
	var path: String = d.api.view.screenshot(null, options)
	if path != "":
		d.api.note("screenshot: %s%s" % [path, " at %d x %d" % [size.x, size.y] if size != Vector2i.ZERO else ""])


## Each frame: chunks held while Screenshot mode is on.
func tick() -> void:
	if not available():
		return
	var hold: bool = bool(d.options["screenshot_mode"]) and d.api.in_game()
	if hold != _holding:
		_holding = hold
		d.api.world.hold_chunks(hold)


func stop() -> void:
	if _holding:
		_holding = false
		d.api.world.hold_chunks(false)
