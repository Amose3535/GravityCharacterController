# base_component.gd
@abstract
@icon("res://addons/gravity_character_plugin/assets/textures/icons/ComponentIcon.png")
extends Node
class_name BaseComponent

signal state_toggled(active: bool)

@export var component_name: String = ""

@export var activation_parameters := {
	"active": true,
	"state_active": true,
	"region_active": true,
	"alive": true
}

@export var controller: GravityController3D:
	set(value):
		controller = value
		CORRECT_SETUP = (value != null)
		_update_activation()

var CORRECT_SETUP: bool = true:
	get:
		var correct = controller != null
		return correct

var is_active: bool = true

@export var debug: bool = false

## Function used to set a parameter key:value in the activation_parameters dictionary
func set_activation_parameter(key: String, value: bool) -> void:
	if not activation_parameters.has(key):
		push_warning("Activation parameter '%s' does not exist." % key)
		return
	
	activation_parameters[key] = value
	_update_activation()

## Function used to set multiple parameters key1:value1, etc in the activation_parameters dictionary
func set_activation_parameters(params: Dictionary) -> void:
	for key in params.keys():
		if activation_parameters.has(key):
			activation_parameters[key] = params[key]
		else:
			push_warning("Activation parameter '%s' does not exist." % key)
	
	_update_activation()


## Internal function used to update the activation state
func _update_activation() -> void:
	# Active if ALL parameters are "true" AND if CORRECT_SETUP is true
	var active := (false if (false in activation_parameters.values() or not CORRECT_SETUP) else true)
	
	if active == is_active: return # Prevents useless / recursive updates
	is_active = active # Update is_active state
	# Set process mode
	process_mode = (Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED)
	
	# Emit signal
	state_toggled.emit(active)
	
	# Debug print
	if debug: print("%s → %s" % [component_name, "ACTIVE" if active else "INACTIVE"])
	
