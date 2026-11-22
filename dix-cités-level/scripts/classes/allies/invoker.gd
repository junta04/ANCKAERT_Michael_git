class_name  Invoker

extends Ally

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [8, 15, 7, 18, 16, 13]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)
	reborn()

func trigger_power(mobs, current_target: int = -1, allies: Array = []) -> bool:
	var is_done = super.trigger_power(mobs, current_target, allies)
	
	for mob in mobs:
		mob.set_state(states_enabled.burned, true)
		mob.set_state(states_enabled.normal, false)
		mob.set_health(clamp(mob.get_health()-get_damage(), 0, mob.HEALTH_MAX))

	return is_done

func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.INT]/2.0, 0, MANA_MAX))

func reborn() -> void:
	super.reborn()
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX/2.0*get_stats()[features.INT]/20.0))
	set_damage(randi_range(5, get_stats()[features.INT]))
	set_cac(false)
	set_pos(Vector2(-30,-30))
