class_name  Barbarian

extends Character

func _init(p_name: String, p_portrait: Texture2D, p_description: String, p_stats: Array[int]=[20, 12, 15, 8, 10, 10]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)
	set_health(HEALTH_MAX)
	set_mana(0)
	set_damage(randi_range(5, get_stats()[features.FOR]))
	set_cac(true)

func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.INT]/2.0, 0, MANA_MAX))
