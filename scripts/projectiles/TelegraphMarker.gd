extends Node2D

@export var warn_time: float = 0.9
@export var radius: float = 28.0

var _t: float = 0.0


func _ready() -> void:
	var poly := Polygon2D.new()
	var points := PackedVector2Array()
	for i in 8:
		var a := TAU * i / 8.0
		points.append(Vector2(cos(a), sin(a)) * radius)
	poly.polygon = points
	poly.color = Color(1.0, 0.15, 0.15, 0.55)
	add_child(poly)


func _process(delta: float) -> void:
	_t += delta
	modulate.a = 0.45 + 0.35 * sin(_t * 14.0)
	if _t >= warn_time:
		queue_free()
