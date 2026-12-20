extends Control

signal vector_changed(value: Vector2)

var value := Vector2.ZERO
var active := false
var active_touch := -1

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and Rect2(Vector2.ZERO, size).has_point(event.position):
			active = true
			active_touch = event.index
			_update_value(event.position)
			accept_event()
		elif not event.pressed and (active_touch == -1 or event.index == active_touch):
			_reset()
			accept_event()
	elif event is InputEventScreenDrag and active and event.index == active_touch:
		_update_value(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			active = true
			_update_value(event.position)
		else:
			_reset()
		accept_event()
	elif event is InputEventMouseMotion and active:
		_update_value(event.position)
		accept_event()

func _update_value(point: Vector2) -> void:
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.34
	value = (point - center) / maxf(radius, 1.0)
	if value.length() > 1.0:
		value = value.normalized()
	vector_changed.emit(value)
	queue_redraw()

func _reset() -> void:
	active = false
	active_touch = -1
	value = Vector2.ZERO
	vector_changed.emit(value)
	queue_redraw()

func _draw() -> void:
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.34
	draw_circle(center, radius, Color(0.025, 0.045, 0.055, 0.48))
	draw_arc(center, radius, 0.0, TAU, 56, Color(0.72, 0.84, 0.82, 0.62), 4.0, true)
	draw_circle(center + value * radius * 0.68, radius * 0.39, Color(0.70, 0.84, 0.79, 0.74))
	draw_arc(center + value * radius * 0.68, radius * 0.39, 0.0, TAU, 40, Color(0.92, 0.98, 0.92, 0.85), 2.0, true)
