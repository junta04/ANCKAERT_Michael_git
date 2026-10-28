class_name  Wizard

extends Hero

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [10, 16, 8, 20, 8, 12]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)
	reborn()

func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.INT]/1.5, 0, MANA_MAX))

func reborn() -> void:
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX*0.4))
	set_damage(randi_range(5, get_stats()[features.INT]))
	set_cac(false)
	set_ally(Paladin.new())
