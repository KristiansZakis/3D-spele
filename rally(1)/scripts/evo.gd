extends VehicleBody3D

@export var max_engine_force := 45.0
@export var reverse_force_ratio := 0.5
@export var max_brake_force := 22.0
@export var idle_brake := 0.4             
@export var max_speed := 55.0            

@export var max_steer_angle := 0.5     
@export var min_steer_angle := 0.1      
@export var steer_full_speed := 35.0     
@export var steer_speed := 3.0          
@export var steer_return_speed := 5.0    

var _spawn_transform: Transform3D

func _ready() -> void:
	_spawn_transform = global_transform

func _physics_process(delta: float) -> void:
	if Input.is_physical_key_pressed(KEY_R):
		_reset()
		return

	var throttle := Input.get_axis("back", "forward")
	var steer_input := Input.get_axis("right", "left")  
	var forward_speed := linear_velocity.dot(global_transform.basis.z)  
	var speed := absf(forward_speed)

	var lock := lerpf(max_steer_angle, min_steer_angle, clampf(speed / steer_full_speed, 0.0, 1.0))
	var rate := steer_speed if steer_input != 0.0 else steer_return_speed
	steering = move_toward(steering, steer_input * lock, rate * delta)

	var power := clampf(1.0 - speed / max_speed, 0.0, 1.0)
	engine_force = 0.0
	brake = 0.0

	if throttle > 0.0:
		if forward_speed < -1.0:
			brake = max_brake_force            
		else:
			engine_force = throttle * max_engine_force * power
	elif throttle < 0.0:
		if forward_speed > 1.0:
			brake = -throttle * max_brake_force 
		else:
			engine_force = throttle * max_engine_force * reverse_force_ratio * power
	else:
		brake = idle_brake

func _reset() -> void:
	global_transform = _spawn_transform
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	engine_force = 0.0
	steering = 0.0
