class_name  Clerc

extends Character

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [12, 10, 10, 12, 20, 13]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_stats(p_stats)
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX*0.5))
	set_damage(randi_range(5, get_stats()[features.FOR]))
	set_cac(false)

func fight(mobs: Array[Character]) -> void:
	super.fight(mobs)
	set_health(clamp(get_health() + get_stats()[features.CON]/2.0, 0, HEALTH_MAX))

func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.SAG]/2.0, 0, MANA_MAX))
