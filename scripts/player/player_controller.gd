extends CharacterBody3D

## Minimal camera-relative controller for the first LAST ZONE prototype.
@export var move_speed: float = 5.0
@export var acceleration: float = 20.0
@export var deceleration: float = 24.0
@export var jump_velocity: float = 4.5
@export var turn_speed: float = 12.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var visual_root: Node3D = $VisualRoot

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))


func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var camera_forward := -camera_pivot.global_basis.z
	var camera_right := camera_pivot.global_basis.x
	camera_forward.y = 0.0
	camera_right.y = 0.0
	camera_forward = camera_forward.normalized()
	camera_right = camera_right.normalized()

	var move_direction := camera_right * input_vector.x + camera_forward * -input_vector.y
	if move_direction.length_squared() > 1.0:
		move_direction = move_direction.normalized()

	var target_x := move_direction.x * move_speed
	var target_z := move_direction.z * move_speed
	var change_rate := acceleration if move_direction.length_squared() > 0.001 else deceleration
	velocity.x = move_toward(velocity.x, target_x, change_rate * delta)
	velocity.z = move_toward(velocity.z, target_z, change_rate * delta)

	if is_on_floor():
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
	else:
		velocity.y -= gravity * delta

	if move_direction.length_squared() > 0.001:
		var target_yaw := atan2(-move_direction.x, -move_direction.z)
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_yaw, turn_speed * delta)

	move_and_slide()
