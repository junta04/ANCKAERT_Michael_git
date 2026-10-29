class_name  Barbarian

extends Hero

func _init(p_name: String, p_portrait: Texture2D, p_description: String, p_stats: Array[int]=[20, 12, 15, 8, 10, 10]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)


func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.CON]/2.0, 0, MANA_MAX))

func reborn() -> void:
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX*0.1))
	#set_mana(MANA_MAX)
	set_damage(randi_range(12, get_stats()[features.FOR]))
	set_cac(true)
	super.set_ally(Invoker.new())
