class_name Hero

extends Character

var ally: Ally
var ally_invocated: bool

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [10, 10, 10, 10, 10]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	ally_invocated=false

func trigger_power(mobs: Array[Character]) -> void:
	if get_health() == HEALTH_MAX:
		invocate_ally()
		
func invocate_ally()-> void:
	ally_invocated=true	
	
func is_ally_invocated() -> bool:
	return ally_invocated

func set_ally(p_ally: Ally):
	ally=p_ally
	
func get_ally() -> Ally:
	return ally
