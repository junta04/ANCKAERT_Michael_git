class_name Gift

extends Resource

enum type_enabled {health, mana}

var value: int:
	set = set_value, get = get_value
var type: int:
	set = set_type, get = get_type

# Constructeur 
func _init(p_level: int, p_type) -> void:
	set_type(p_type)
	if get_type() == type_enabled.health:
		set_value(clamp(15 * randi_range(1, p_level), 15, 15 * p_level))
	else:
		set_value(clamp(10 * randi_range(1, p_level), 10, 10 * p_level))
	
# Méthodes accesseurs
func set_value(p_value: int) -> void:
		value = p_value
		
func set_type(p_type: int) -> void:
		type = p_type
		
func get_value() -> int:
	return value
	
func get_type() -> int:
	return type
