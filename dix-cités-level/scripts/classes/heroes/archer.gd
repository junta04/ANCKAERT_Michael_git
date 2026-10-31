class_name  Archer

extends Hero

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [12, 20, 11, 15, 8, 7]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)
	reborn()

func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.DEX]/2.0, 0, MANA_MAX))

func reborn() -> void:
	super.reborn()
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX*0.2))
	set_damage(randi_range(5, get_stats()[features.DEX]))
	set_cac(false)
	set_ally(Warrior.new("Oswald"))
