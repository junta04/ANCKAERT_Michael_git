class_name  Barbarian

extends Hero

func _init(p_name: String, p_portrait: Texture2D, p_description: String, p_stats: Array[int]=[20, 12, 18, 8, 7, 9]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)

func fight(targets: Array, current_target: int, _allies: Array = []) -> bool:
	set_damage(get_damage() + int(get_stats()[features.FOR]/5.0))
	return super.fight(targets, current_target, _allies)
	
func fight_all(targets: Array, _allies: Array = []) -> bool:
	set_damage(get_damage() + int(get_stats()[features.FOR]/5.0 * targets.size()))
	return super.fight_all(targets, _allies)

func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.CON]/2.0, 0, MANA_MAX))

func reborn() -> void:
	super.reborn()
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX/2.0*get_stats()[features.INT]/20.0))
	set_damage(randi_range(12, get_stats()[features.FOR]))
	set_cac(true)
	super.set_ally(Druid.new("Solaris"))
