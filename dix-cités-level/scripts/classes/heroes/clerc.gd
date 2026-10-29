class_name  Clerc

extends Hero

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [12, 10, 10, 12, 20, 13]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)
	reborn()
	
func fight(mobs: Array[Character], current_target: int) -> bool:
	var is_done = super.fight(mobs, current_target)
	if is_done:
		set_health(clamp(get_health() + get_stats()[features.CON]/2.0, 0, HEALTH_MAX))
	return is_done

func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.SAG]/2.0, 0, MANA_MAX))

func trigger_power(mobs: Array[Character]) -> bool:
	var is_done = super.trigger_power(mobs)
	if is_done and is_ally_invocated() and get_mana() == MANA_MAX:
		get_ally().set_health(clamp(get_health() + get_stats()[features.CON]/2.0,0,get_ally().HEALTHMAX))
	return is_done

func reborn() -> void:
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX*0.3))
	#set_mana(MANA_MAX)
	set_damage(randi_range(5, get_stats()[features.FOR]))
	set_cac(false)
	set_ally(Paladin.new())
