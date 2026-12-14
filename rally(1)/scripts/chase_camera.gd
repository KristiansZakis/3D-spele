extends Camera3D

@export var distance := 15.0
@export var height := 5.0
@export var look_height := 1.5
@export var follow_speed := 6.0

@onready var target: Node3D = get_parent()

func _ready() -> void:
	top_level = true
	current = true
	_snap()

func _snap() -> void:
	global_position = _desired_position()
	look_at(target.global_position + Vector3.UP * look_height, Vector3.UP)

func _desired_position() -> Vector3:
	var fwd := target.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length() > 0.001 else Vector3.BACK
	return target.global_position - fwd * distance + Vector3.UP * height

func _physics_process(delta: float) -> void:
	var t := 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(_desired_position(), t)
	look_at(target.global_position + Vector3.UP * look_height, Vector3.UP)
