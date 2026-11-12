extends Control
## A camera drawn as Factorio draws its shortcut icons: a light flat glyph with a dark outline, no
## picture file needed (Factorio has no camera icon to borrow). Fills its rect, keeping its shape.

const BODY := Color(0.89, 0.89, 0.89)
const OUTLINE := Color(0.1, 0.1, 0.1, 0.9)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var s := minf(size.x, size.y)
	var o := (size - Vector2(s, s)) * 0.5
	var line := maxf(s * 0.06, 1.0)
	# The body, the viewfinder's hump on top and the lens: outline first, then the light glyph.
	var body := Rect2(o + Vector2(s * 0.08, s * 0.3), Vector2(s * 0.84, s * 0.56))
	var hump := Rect2(o + Vector2(s * 0.34, s * 0.16), Vector2(s * 0.32, s * 0.18))
	var lens_at := o + Vector2(s * 0.5, s * 0.58)
	for grow in [line, 0.0]:
		var c: Color = OUTLINE if grow > 0.0 else BODY
		draw_rect(body.grow(grow), c)
		draw_rect(hump.grow(grow), c)
	draw_circle(lens_at, s * 0.2 + line * 0.5, OUTLINE)
	draw_circle(lens_at, s * 0.2 - line, BODY)
	draw_circle(lens_at, s * 0.11, OUTLINE)
	draw_rect(Rect2(o + Vector2(s * 0.74, s * 0.38), Vector2(s * 0.1, s * 0.07)), OUTLINE)
