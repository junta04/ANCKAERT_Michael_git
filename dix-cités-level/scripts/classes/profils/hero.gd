class_name Hero

extends Character

var ally: Ally
var ally_invocated: bool

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [10, 10, 10, 10, 10]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	reborn()

func trigger_power(mobs: Array[Character]) -> bool:
	var current_mana = get_mana()
	if get_mana() == MANA_MAX:
		invocate_ally(true)
		set_mana(0)
	else:
		if get_mana() >= int(MANA_MAX/2.0) and mobs.size() > 0:
			for mob in mobs:
				for i in range(5):
					mob.set_health(clamp(mob.get_health()-randi_range(1, get_damage()), 0, mob.HEALTH_MAX))
			set_mana(get_mana()-int(MANA_MAX/2.0))
	return true if current_mana >= int(MANA_MAX/2.0) and mobs.size() > 0 else false

func invocate_ally(p_invocated: bool) -> void:
	ally_invocated=p_invocated
	
func is_ally_invocated() -> bool:
	return ally_invocated
	
func set_ally(p_ally: Ally):
	ally=p_ally
	
func get_ally() -> Ally:
	return ally
	
func reborn() -> void:
	invocate_ally(false) 
