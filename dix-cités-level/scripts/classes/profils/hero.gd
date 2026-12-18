class_name Hero

extends Character

var ally: Ally
var ally_invocated: bool

# Constructeur 
func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [10, 10, 10, 10, 10]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats) # Appel du cinstructeur de la classe mère
	reborn() # Réinitialisation du personnage

# Méthodes accesseurs
func invocate_ally(p_invocated: bool) -> void:
	ally_invocated=p_invocated
	
func is_ally_invocated() -> bool:
	return ally_invocated
	
func set_ally(p_ally: Ally):
	ally=p_ally
	
func get_ally() -> Ally:
	return ally

# Déclaration de la méthode du déclenchement du personnage
func trigger_power(mobs, current_target: int = -1, allies: Array = []) -> bool:
	var current_mana = get_mana()
	var is_done = super.trigger_power(mobs, current_target, allies)
	if is_done:
		if current_mana == MANA_MAX:
			if not is_ally_invocated():
				invocate_ally(true)
			else:
				get_ally().set_health(get_ally().HEALTH_MAX)
				get_ally().set_mana(get_ally().MANA_MAX)
			set_mana(0)
		else:
			if current_mana >= int(MANA_MAX/2.0) and mobs.size() > 0:
				var nb_mobs_alive = 0
				for mob in mobs:
					if mob.is_alive():
						nb_mobs_alive += 1
				var nb_mobs_dead =  mobs.size()-nb_mobs_alive
				for mob in mobs:
					for i in range(nb_mobs_alive):
						mob.set_health(clamp(mob.get_health()-randi_range(nb_mobs_dead + 1, int(get_damage()/2.0) * nb_mobs_dead), 0, mob.HEALTH_MAX))
				set_mana(clamp(get_mana()-int(MANA_MAX/2.0), 0, MANA_MAX))
	return is_done and mobs.size() > 0	

# Déclaration de la méthode de réinitialisation
func reborn() -> void:
	super.reborn()
	invocate_ally(false) 
