class_name  Clerc

extends Character

const healthMax: int = 100
const manaMax: int = 150

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [10, 10, 10, 10, 10]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_health(healthMax)
	set_mana(manaMax)
	set_stats([10, 20, 10, 14, 10, 13])
