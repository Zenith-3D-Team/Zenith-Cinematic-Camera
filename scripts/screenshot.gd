extends RefCounted
## Screenshots (Zenith's add-on API 1.6): the "Take screenshot" key (F12 by default), and a camera
## button at the top left shown while this add-on has the camera. Both call api.view.screenshot(),
## which hides the interface (this button too), draws everything at full detail, waits until it is
## all drawn, takes the picture and brings the interface back; Zenith says "Screenshot saved".
## Screenshot mode (an option) holds the chunks already loaded while it is on
## (api.world.hold_chunks), so a shot after a long flight still shows everything flown over.

const CameraIcon := preload("camera_icon.gd")

## Screenshot size: the window's, or that many times it (drawn again off screen).
const SCALES := [["The window's size", 1], ["Twice the window's size", 2], ["Four times", 4]]

var d  # the director (main.gd)
var _holder: Control
var _button: Button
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
	var options: Dictionary = {"scale": int(d.options["screenshot_scale"])}
	if folder != "":
		options["folder"] = folder
	var path: String = d.api.view.screenshot(null, options)
	if path != "":
		d.api.note("screenshot: " + path)


## Each frame: the button shown while the add-on has the camera (and the interface shows), and
## chunks held while Screenshot mode is on.
func tick() -> void:
	if not available():
		return
	var hold: bool = bool(d.options["screenshot_mode"]) and d.api.in_game()
	if hold != _holding:
		_holding = hold
		d.api.world.hold_chunks(hold)
	var show: bool = d.api.in_game() and d.api.camera.has() and not d.api.view.interface_hidden() \
		and not d.api.view.screenshot_busy() and not d.api.ui.menu_open()
	if show and _holder == null:
		_build()
	if _holder != null:
		_holder.visible = show


func stop() -> void:
	if _holding:
		_holding = false
		d.api.world.hold_chunks(false)
	if _holder != null:
		_holder.queue_free()
		_holder = null
		_button = null


## The button in Factorio's style: a side button (as the minimap's) in a frame, top left, on the
## add-on's own layer (Zenith hides it in the picture).
func _build() -> void:
	var kit = d.api.ui.kit
	_holder = Control.new()
	_holder.name = "ScreenshotButton"
	_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_holder.theme = d.api.ui.menu_kit.theme()
	var frame: PanelContainer = PanelContainer.new()
	frame.theme_type_variation = "FFrame"
	frame.position = Vector2(kit.px(8), kit.px(8))
	_button = Button.new()
	_button.name = "TakeScreenshot"
	_button.theme_type_variation = "FSideButton"
	_button.custom_minimum_size = Vector2(kit.px(36), kit.px(36))
	_button.focus_mode = Control.FOCUS_NONE
	_button.tooltip_text = "Take a screenshot (%s)" % d.api.keys.text("screenshot")
	_button.pressed.connect(func() -> void:
		take())
	var icon: Control = CameraIcon.new()
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = kit.px(6)
	icon.offset_top = kit.px(6)
	icon.offset_right = -kit.px(6)
	icon.offset_bottom = -kit.px(6)
	_button.add_child(icon)
	frame.add_child(_button)
	_holder.add_child(frame)
	d.api.ui.layer().add_child(_holder)
