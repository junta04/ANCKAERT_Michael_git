class_name  Ally

extends Character

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [10, 10, 10, 10, 10, 10]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	super.reborn()	

func trigger_power(mobs: Array, current_traget: int = -1, _allies: Array = []) -> bool:
	var is_done = super.trigger_power(mobs, current_traget, _allies)
	if get_mana() == MANA_MAX:
		for mob in mobs:
			if mob.is_alive():
				mob.set_health(clamp(mob.get_health()-get_damage(), 0, mob.HEALTH_MAX))
			else:
				mobs.erase(mob)
		set_mana(0)
	return true if is_done and get_mana() == MANA_MAX else false
	
