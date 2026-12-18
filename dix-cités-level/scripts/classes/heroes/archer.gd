class_name  Archer

extends Hero

# Constructeur 
func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [12, 20, 11, 15, 8, 7]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats) # Appel du cinstructeur de la classe mère
	set_stats(p_stats) # Application des stats personnelles
	reborn() # Réinitialisation du personnage

# Déclaration de la méthode de combat simple
func fight(targets: Array, current_target: int, _allies: Array = []) -> bool:
	set_damage(get_damage() + int(get_stats()[features.DEX]/8.0))
	return super.fight(targets, current_target, _allies)

# Déclaration de la méthode de combat spécial
func fight_all(targets: Array, _allies: Array = []) -> bool:
	set_damage(get_damage() + int(get_stats()[features.DEX]/4.0 * targets.size()))
	return super.fight_all(targets, _allies)

# Déclaration de la méthode du déclenchement du personnage
func trigger_power(mobs, current_target: int = -1, allies: Array = []) -> bool:
	var is_done = super.trigger_power(mobs, current_target, allies)

	for mob in mobs:
		mob.set_state(states_enabled.freezed, true)
		mob.set_state(states_enabled.normal, false)

	return is_done

# Déclaration de la méthode de récupération de la mana
func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.DEX]/2.0, 0, MANA_MAX))

# Déclaration de la méthode de réinitialisation
func reborn() -> void:
	super.reborn()
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX/2.0*get_stats()[features.INT]/20.0))
	set_damage(randi_range(5, get_stats()[features.DEX]))
	set_cac(false)
	set_ally(Warrior.new("Oswald"))
