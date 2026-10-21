class_name  Barbarian

extends Character

const healthMax: int = 200
const manaMax: int = 100

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [10, 10, 10, 10, 10]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_health(healthMax)
	set_mana(manaMax)
	set_stats([20, 12, 15, 8, 10, 10])
