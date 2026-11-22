class_name  Warrior

extends Ally

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [20, 5, 18, 8, 7, 5]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)
	reborn()

func fight(targets: Array, current_target: int, _allies: Array = []) -> bool:
	set_health(clamp(get_health() + int(get_stats()[features.CON]/2.5), 0 , HEALTH_MAX))
	set_damage(get_damage() + int(get_stats()[features.FOR]/4.0))
	return super.fight(targets, current_target, _allies)
	
func fight_all(targets: Array, _allies: Array = []) -> bool:
	set_health(clamp(get_health() + int(get_stats()[features.CON]/1.25), 0 , HEALTH_MAX))
	set_damage(get_damage() + int(get_stats()[features.FOR]/2.0 * targets.size()))
	return super.fight_all(targets, _allies)
	
func trigger_power(mobs: Array, current_traget: int = -1, _allies: Array = []) -> bool:
	var is_done = super.trigger_power(mobs, current_traget, _allies)
	set_state(states_enabled.protected, true)
	set_state(states_enabled.normal, false)
	_allies[0].set_state(states_enabled.protected, true)
	_allies[0].set_state(states_enabled.normal, false)
	return is_done

func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.INT], 0, MANA_MAX))

func reborn() -> void:
	super.reborn()
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX/2.0*get_stats()[features.INT]/20.0))
	set_damage(randi_range(5, get_stats()[features.FOR]))
	set_cac(true)
