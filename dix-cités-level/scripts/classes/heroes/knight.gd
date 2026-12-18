class_name  Knight

extends Hero

# Constructeur 
func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [16, 9, 16, 7, 9, 17]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats) # Appel du cinstructeur de la classe mère
	set_stats(p_stats) # Application des stats personnelles
	reborn() # Réinitialisation du personnage

# Déclaration de la méthode de combat simple
func fight(mobs: Array[Character], current_target: int, _allies: Array = []) -> bool:
	var is_done = super.fight(mobs, current_target)
	if is_done:
		set_health(clamp(get_health() + get_stats()[features.CHA]/5.0, 0, HEALTH_MAX))
	return is_done

# Déclaration de la méthode du déclenchement du personnage
func trigger_power(mobs, current_target: int = -1, allies: Array = []) -> bool:
	var is_done = super.trigger_power(mobs, current_target, allies)
	set_state(states_enabled.protected, true)
	set_state(states_enabled.normal, false)

	return is_done

# Déclaration de la méthode de récupération de la mana
func recover_mana() -> void:
	set_mana(clamp(int(get_mana() + get_stats()[features.CHA]/2.0), 0, MANA_MAX))

# Déclaration de la méthode de réinitialisation
func reborn() -> void:
	super.reborn()
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX/2.0*get_stats()[features.INT]/20.0))
	set_damage(randi_range(2, int(get_stats()[features.FOR]/2.0)))
	set_cac(true)
	set_ally(Invoker.new("Eusebus"))
