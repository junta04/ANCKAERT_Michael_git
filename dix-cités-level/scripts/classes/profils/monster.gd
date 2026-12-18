class_name Monster

extends Character

var xp: int = 0:
	set = set_xp, get = get_xp

# Constructeur 
func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [5, 5, 5, 5, 5, 5]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats) # Appel du cinstructeur de la classe mère
	set_health(100)
	set_stats(p_stats)
	set_pos(Vector2(-50, -10))

# Méthodes accesseurs
func get_xp() -> int:
	return xp
		
func set_xp(p_xp:int):
	xp = p_xp
