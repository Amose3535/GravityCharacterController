# rotation_component.gd
extends BaseComponent
class_name RotationComponent
## A component used to handle mouse rotation. Now (alongside the new head - head_pivot relationship) fixes the camera jitter issue



## Sensitivity for the mouse/analog stick X axis (Yaw)
@export_range(0.0, 1.0, 0.0001) var mouse_sensitivity_x : float = 0.002
## Sensitivity for the mouse/analog stick Y axis (Pitch)
@export_range(0.0, 1.0, 0.0001) var mouse_sensitivity_y : float = 0.002
## Maximum vertical angle for the head_pivot rotation (in degrees)
@export_range(0.1, 89.9, 0.100) var max_vertical_angle : float = 89.9
## Enable / Disable strafe tilt
@export var strafe_tilt_enabled: bool = true
## Determines how much can the head_pivot tilt from the rest position to left/right
@export var max_stilt_angle: float = 3.5
## Determines how fast does the head_pivot tilt to its desired angle
@export var stilt_speed: float = 3.5
## Wether the RotationComponent should use interpolation for the head node
@export var use_interpolation: bool = true


## The relative mouse rotation. Updated at every input and reset to 0 at every physics frame
var mouse_rotation: Vector2 = Vector2.ZERO

func _ready() -> void:
	controller.head.top_level = true
	controller.head_pivot.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# ⬇️⬇️⬇️⬇️⬇️⬇⬇️⬇️ GODOT PLEASE SYBAU ik i'm interpolating from _process, stfu idc.
	controller.head.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _unhandled_input(event: InputEvent) -> void:
	if !is_active: print("Rotation component isn't active. Skipping input");return
	# Mouse rotation
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			mouse_rotation.x = -event.relative.x * mouse_sensitivity_x
			mouse_rotation.y = -event.relative.y * mouse_sensitivity_y

func _process(delta: float) -> void:
	_update_strafe_tilt(delta)
	
	_handle_mouse_rotation(delta)
	_interpolate_head()




func _update_strafe_tilt(delta: float) -> void:
	if !controller || !controller.head_pivot || !strafe_tilt_enabled: return
	var target_angle = max_stilt_angle*get_strafing_axis()
	controller.head_pivot.rotation_degrees.z = lerp(controller.head_pivot.rotation_degrees.z, target_angle, delta*stilt_speed)

## Internal function used to rotate the head 
func _handle_mouse_rotation(delta: float) -> void:
	# Early return for incorrect setup
	if !CORRECT_SETUP: return
	# Get desired yaw (L/R)
	var yaw : float = mouse_rotation.x
	# Get desired pitch (U/D)
	var pitch : float = controller.head_pivot.rotation.x + (mouse_rotation.y)
	# Limit pitch angle
	pitch = clamp(pitch, -deg_to_rad(max_vertical_angle), deg_to_rad(max_vertical_angle))
	
	# Rotate Head Pivot
	controller.head_pivot.rotation.x = pitch
	# Rotate player
	controller.global_transform.basis = controller.global_transform.basis.rotated(controller.up_direction, yaw)
	
	# After using the rotation vector, flush it so that it doesn't keep rotating after an initial input
	mouse_rotation = Vector2.ZERO

## Internal function used to set the head's global transform to the head pivot's interpolated global transform (rotation and position)
## Internal function used to set the head's global transform
func _interpolate_head() -> void:
	# Get interpolated position
	var interpolated_pos: Vector3 = controller.head_pivot.get_global_transform_interpolated().origin
	# Get current rotation
	var current_basis: Basis = controller.head_pivot.global_transform.basis
	# Buold final transform
	var final_transform: Transform3D = Transform3D(current_basis, interpolated_pos)
	# Apply
	controller.head.global_transform = final_transform

func get_strafing_axis() -> float:
	return Input.get_axis("move_right", "move_left")


func get_class() -> String:
	return "RotationComponent"
