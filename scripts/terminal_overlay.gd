extends Control
class_name TerminalOverlay

@export var scanline_spacing := 5
@export var grid_spacing := 96
@export var scanline_color := Color(0.45, 0.62, 0.46, 0.055)
@export var grid_color := Color(0.45, 0.62, 0.46, 0.05)
@export var corner_color := Color(0.7, 0.95, 0.66, 0.4)

var flicker := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	flicker = fmod(flicker + delta * 0.75, 1.0)
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y

	for y in range(0, int(h), scanline_spacing):
		var alpha_boost := 0.025 if int(y + flicker * 20.0) % 31 == 0 else 0.0
		var color := Color(scanline_color.r, scanline_color.g, scanline_color.b, scanline_color.a + alpha_boost)
		draw_line(Vector2(0, y), Vector2(w, y), color, 1.0)

	for x in range(0, int(w), grid_spacing):
		draw_line(Vector2(x, 0), Vector2(x, h), grid_color, 1.0)

	for y in range(0, int(h), grid_spacing):
		draw_line(Vector2(0, y), Vector2(w, y), grid_color, 1.0)

	var corner := 34.0
	var weight := 2.0
	draw_line(Vector2(16, 16), Vector2(16 + corner, 16), corner_color, weight)
	draw_line(Vector2(16, 16), Vector2(16, 16 + corner), corner_color, weight)
	draw_line(Vector2(w - 16, 16), Vector2(w - 16 - corner, 16), corner_color, weight)
	draw_line(Vector2(w - 16, 16), Vector2(w - 16, 16 + corner), corner_color, weight)
	draw_line(Vector2(16, h - 16), Vector2(16 + corner, h - 16), corner_color, weight)
	draw_line(Vector2(16, h - 16), Vector2(16, h - 16 - corner), corner_color, weight)
	draw_line(Vector2(w - 16, h - 16), Vector2(w - 16 - corner, h - 16), corner_color, weight)
	draw_line(Vector2(w - 16, h - 16), Vector2(w - 16, h - 16 - corner), corner_color, weight)
