class_name Gnoll

extends Monster

# Constructeur 
func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [15, 5, 12, 6, 3, 1]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats) # Appel du cinstructeur de la classe mère
	set_stats(p_stats) # Application des stats personnelles
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX/2.0*get_stats()[features.INT]/20.0))
	set_damage(randi_range(8, get_stats()[features.FOR]))
	set_cac(true)
	set_xp(105)

# Définition du nombre d'objets retournés
func get_nb_gifts() -> int:
	return 3
