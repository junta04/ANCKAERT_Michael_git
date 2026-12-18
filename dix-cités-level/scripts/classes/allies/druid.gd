class_name  Druid

extends Ally

# Constructeur 
func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [7, 17, 9, 17, 20, 15]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats) # Appel du cinstructeur de la classe mère
	set_stats(p_stats) # Application des stats personnelles
	reborn() # Réinitialisation du personnage

# Déclaration de la méthode de récupération de la mana
func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.INT]/2.0, 0, MANA_MAX))

# Déclaration de la méthode de combat simple
func fight(targets: Array[Character], current_target: int, allies: Array = []) -> bool:
	allies[0].set_health(clamp(0, allies[0].get_health() + int(allies[0].HEALTH_MAX/5.0), allies[0].HEALTH_MAX))
	allies[0].set_mana(clamp(0, allies[0].get_mana() + int(allies[0].MANA_MAX/10.0), allies[0].MANA_MAX))
	targets[current_target].set_mana(clamp(0, targets[current_target].get_mana() - int(targets[current_target].MANA_MAX/2.0), targets[current_target].MANA_MAX))
	return super.fight(targets, current_target, allies)

# Déclaration de la méthode de combat spécial
func fight_all(targets: Array[Character], allies: Array = []) -> bool:
	allies[0].set_health(clamp(0, allies[0].get_health() + int(allies[0].HEALTH_MAX/2.5), allies[0].HEALTH_MAX))
	allies[0].set_mana(clamp(0, allies[0].get_mana() + int(allies[0].MANA_MAX/5.0), allies[0].MANA_MAX))
		
	for mob in targets:
		mob.set_mana(clamp(0, mob.get_mana() - int(mob.MANA_MAX/2.0), mob.MANA_MAX))
	return super.fight_all(targets,  allies)

# Déclaration de la méthode du déclenchement du personnage
func trigger_power(mobs: Array, current_traget: int = -1, _allies: Array = []) -> bool:
	var is_done = super.trigger_power(mobs, current_traget, _allies)
	set_state(states_enabled.healed, true)
	set_state(states_enabled.normal, false)
	_allies[0].set_state(states_enabled.healed, true)
	_allies[0].set_state(states_enabled.normal, false)
	return is_done

# Déclaration de la méthode de réinitialisation
func reborn() -> void:
	super.reborn()
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX/2.0*get_stats()[features.INT]/20.0))
	set_damage(randi_range(5, get_stats()[features.SAG]))
	set_cac(false)
