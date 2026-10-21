class_name Gnoll

extends Monster

const healthMax: int = 100
const manaMax: int = 100

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [10, 10, 10, 10, 10]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_health(healthMax)
	set_stats([10, 10, 10, 10, 10, 10])
