class_name  Clerc

extends Hero

# Constructeur 
func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [8, 16, 9, 11, 20, 15]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats) # Appel du cinstructeur de la classe mère
	set_stats(p_stats) # Application des stats personnelles
	reborn() # Réinitialisation du personnage

# Déclaration de la méthode de combat simple
func fight(mobs: Array[Character], current_target: int, allies: Array = []) -> bool:
	var is_done = super.fight(mobs, current_target, allies)
	if is_done:
		set_health(clamp(get_health() + int(get_stats()[features.CON]/2.0), 0, HEALTH_MAX))
		get_ally().set_health(clamp(get_ally().get_health() + int(get_ally().get_stats()[features.CON]/2.0), 0, get_ally().HEALTH_MAX))
		set_pos(super.get_pos())
	return is_done

# Déclaration de la méthode de récupération de la mana
func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.SAG]/2.0, 0, MANA_MAX))

# Déclaration de la méthode du déclenchement du personnage
func trigger_power(mobs: Array[Character], current_target: int= -1, allies: Array = []) -> bool:
	var is_done = super.trigger_power(mobs, current_target, allies)
	
	set_state(states_enabled.healed, true)
	set_state(states_enabled.normal, false)
	get_ally().set_state(states_enabled.healed, true)
	get_ally().set_state(states_enabled.normal, false)
	
	if is_done and is_ally_invocated() and get_mana() == MANA_MAX:
		set_pos(Vector2(-70, 0))
		get_ally().set_health(clamp(get_health() + get_stats()[features.CON]/2.0,0,get_ally().HEALTHMAX))
			
	return is_done

# Déclaration de la méthode de réinitialisation
func reborn() -> void:
	super.reborn()
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX/2.0*get_stats()[features.INT]/20.0))
	set_damage(randi_range(5, get_stats()[features.FOR]))
	set_cac(false)
	set_ally(Paladin.new("Phaen"))
