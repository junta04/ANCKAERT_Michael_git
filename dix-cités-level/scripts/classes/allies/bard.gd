class_name  Bard

extends Ally

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [14, 11, 15, 8, 9, 20]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)
	reborn()

func fight(mobs: Array[Character], current_target: int, allies: Array = []) -> bool:
	var current_mana = get_mana()
	var is_done = super.fight(mobs, current_target, allies)
	if is_done:
		set_health(clamp(get_health() + int(get_stats()[features.CON]/6.0), 0, HEALTH_MAX))
		allies[0].set_health(clamp(allies[0].get_health() + int(allies[0].get_stats()[features.CON]/8.0), 0, allies[0].HEALTH_MAX))
		set_pos(super.get_pos())
		if current_mana == MANA_MAX:
			set_damage(clamp(get_damage() + int(get_stats()[features.CHA]/3.0), 0, MANA_MAX))
	return is_done

func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.INT]/2.0, 0, MANA_MAX))

func reborn() -> void:
	super.reborn()
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX/2.0*get_stats()[features.INT]/20.0))
	set_damage(randi_range(4, get_stats()[features.FOR]))
	set_cac(true)
