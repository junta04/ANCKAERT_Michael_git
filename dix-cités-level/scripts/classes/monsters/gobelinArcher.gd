class_name GobelinArcher

extends Gobelin

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [3, 7, 3, 2, 2, 2]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX/2.0*get_stats()[features.INT]/20.0))
	set_damage(randi_range(4, get_stats()[features.DEX]))
	set_cac(false)
	set_xp(35)

func get_nb_gifts() -> int:
	return 1
