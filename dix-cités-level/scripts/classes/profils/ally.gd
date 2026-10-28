class_name  Ally

extends Character

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [14, 12, 15, 11, 10, 17]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	super.reborn()	

func trigger_power(mobs: Array[Character]) -> void:
	if get_mana() == MANA_MAX:
		for mob in mobs:
			if mob.is_alive():
				mob.set_health(clamp(mob.get_health()-get_damage()*2, 0, mob.HEALTH_MAX))
			else:
				mobs.erase(mob)
		set_mana(0)
		
	
