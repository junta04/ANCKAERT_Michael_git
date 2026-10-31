class_name Monster

extends Character

func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [5, 5, 5, 5, 5, 5]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats)
	set_health(100)
	set_stats(p_stats)
	set_pos(Vector2(-50, -10))
