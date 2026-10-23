class_name Gobelours

extends Monster


func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [11, 8, 12, 4, 4, 2]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)
	set_health(HEALTH_MAX)
	set_mana(MANA_MAX)
	set_damage(randi_range(4, get_stats()[features.FOR]))
	set_cac(true)
