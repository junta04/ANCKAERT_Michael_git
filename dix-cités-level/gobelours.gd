class_name Gobelours

extends Monster

const healthMax: int = 200
const manaMax: int = 200

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [10, 10, 10, 10, 10]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_health(healthMax)
	set_stats([12, 12, 12, 12, 12, 12])
