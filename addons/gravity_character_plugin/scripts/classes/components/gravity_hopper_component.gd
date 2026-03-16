extends BaseComponent
class_name GravityHopperComponent
## A class used to change a GravityCharacter3D's gravity to the direction you're looking using a raycast.

@export var changeable : bool = false
@export_range(0.1,100,0.1,"or_greater") var gravity_hop_range : float = 100.0:
	set(new_range):
		if controller:
			if controller.head:
				gravity_hopper_raycast.target_position = -controller.head.transform.basis.z * new_range
			else:
				gravity_hopper_raycast.target_position = -controller.transform.basis.z * new_range
		gravity_hop_range = new_range
@export_flags_3d_physics var gravity_change_mask: int = 1

@onready var gravity_hopper_raycast : RayCast3D = RayCast3D.new()

func _ready() -> void:
	_setup_gravity_hopper_raycast()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if !changeable: return
		if Input.is_action_just_pressed("hop"):
			#print("Distance: %f"%gravity_hop_range)
			if gravity_hopper_raycast.get_collider() != null:
				controller.set_new_gravity_direction(-gravity_hopper_raycast.get_collision_normal())
				#print("Normal direction: %s"%get_collision_normal())
		if Input.is_action_pressed("de_hop"):
			var default_gravity : Vector3 = ProjectSettings.get_setting("physics/3d/default_gravity_vector")
			controller.set_new_gravity_direction(default_gravity)

func _setup_gravity_hopper_raycast() -> void:
	if !gravity_hopper_raycast: gravity_hopper_raycast = RayCast3D.new()
	if controller.head_pivot:
		# Add the raycast as a child of the head and set target position
		controller.head_pivot.add_child(gravity_hopper_raycast)
		gravity_hopper_raycast.target_position = -controller.head_pivot.transform.basis.z * gravity_hop_range
	else:
		# Add the raycast as a child of controller and set target position
		controller.add_child(gravity_hopper_raycast)
		gravity_hopper_raycast.target_position = -controller.transform.basis.z * gravity_hop_range
	
	# Add controller to raycast exceptions
	gravity_hopper_raycast.add_exception(controller)
	gravity_hopper_raycast.collision_mask = gravity_change_mask
