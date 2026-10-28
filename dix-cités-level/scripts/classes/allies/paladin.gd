class_name  Paladin

extends Ally

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [14, 12, 15, 11, 10, 17]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)
	reborn()

func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.CHA]/2.0, 0, MANA_MAX))

func reborn() -> void:
	super.reborn()
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX*0.4))
	set_damage(randi_range(5, get_stats()[features.FOR]))
	set_cac(true)
