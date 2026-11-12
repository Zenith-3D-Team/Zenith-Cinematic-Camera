extends RefCounted
## Screenshots (Zenith's add-on API 1.6): the "Take screenshot" key (F12 by default) and *Take a
## screenshot* in the camera window's Shot tab. Both call api.view.screenshot(), which pauses the
## game where Zenith can resume it, hides the interface, draws everything at full detail, waits until
## it is all drawn, takes the picture and brings the interface back; Zenith says "Screenshot saved".
## Screenshot mode (an option) holds the chunks already loaded while it is on
## (api.world.hold_chunks), so a shot after a long flight still shows everything flown over.

## Screenshot size: the window's, or that many times it (drawn again off screen).
const SCALES := [["The window's size", 1], ["Twice the window's size", 2], ["Four times", 4]]

var d  # the director (main.gd)
var _holding := false


func _init(director) -> void:
	d = director


## Zenith has the calls (API 1.6).
func available() -> bool:
	return d.api.get("level") != null and float(d.api.level) >= 1.6 - 0.0001


func take() -> void:
	if not available():
		d.api.ui.message("Screenshots need Zenith's add-on API 1.6: update Zenith")
		return
	if not d.api.in_game() or d.api.view.screenshot_busy():
		return
	var folder: String = str(d.options["screenshot_folder"]).strip_edges()
	# The game paused while it is taken (Zenith resumes it after, and leaves a game you paused alone).
	var options: Dictionary = {"scale": int(d.options["screenshot_scale"]), "pause": true}
	if folder != "":
		options["folder"] = folder
	var path: String = d.api.view.screenshot(null, options)
	if path != "":
		d.api.note("screenshot: " + path)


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
