class_name  Knight

extends Character

const healthMax: int = 150
const manaMax: int = 150

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [10, 10, 10, 10, 10]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_health(healthMax)
	set_mana(manaMax)
	set_stats([15, 13, 16, 10, 11, 13])
