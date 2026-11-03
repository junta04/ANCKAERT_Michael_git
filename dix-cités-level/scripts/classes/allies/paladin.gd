class_name  Paladin

extends Ally

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [13, 9, 17, 11, 11, 15]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)
	reborn()

func trigger_power(mobs, current_target: int = -1, allies: Array = []) -> bool:
	var is_done = super.trigger_power(mobs, current_target, allies)

	if is_done:
		for mob in mobs:
			mob.set_state(states_enabled.electrocuted, true)
			mob.set_state(states_enabled.normal, false)
	return is_done

func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.CHA]/2.0, 0, MANA_MAX))

func reborn() -> void:
	super.reborn()
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX/2.0*get_stats()[features.INT]/20.0))
	set_damage(randi_range(5, get_stats()[features.FOR]))
	set_cac(true)
