class_name  Archer

extends Character

const healthMax: int = 125
const manaMax: int = 175

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [10, 10, 10, 10, 10]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_health(healthMax)
	set_mana(manaMax)
	set_stats([12, 20, 11, 15, 8, 7])
