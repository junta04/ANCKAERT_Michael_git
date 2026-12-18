class_name  Bard

extends Ally

# Constructeur 
func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int]= [14, 11, 15, 8, 9, 20]) -> void:
	super._init(p_name, p_portrait, p_description, p_stats) # Appel du cinstructeur de la classe mère
	set_stats(p_stats) # Application des stats personnelles
	reborn() # Réinitialisation du personnage

# Déclaration de la méthode de combat simple
func fight(mobs: Array[Character], current_target: int, allies: Array = []) -> bool:
	var current_mana = get_mana()
	var is_done = super.fight(mobs, current_target, allies)
	if is_done:
		allies[0].set_health(clamp(allies[0].get_health() + int(allies[0].get_stats()[features.CON]/10.0), 0, allies[0].HEALTH_MAX))
		set_pos(super.get_pos())
		if current_mana == MANA_MAX:
			set_damage(clamp(get_damage() + int(get_stats()[features.CHA]/2.0), 0, MANA_MAX))
	return is_done

# Déclaration de la méthode du déclenchement du personnage
func trigger_power(mobs: Array, current_traget: int = -1, _allies: Array = []) -> bool:
	var is_done = super.trigger_power(mobs, current_traget, _allies)
	
	for mob in mobs:
		mob.set_state(states_enabled.weakened, true)
		mob.set_state(states_enabled.normal, false)
		mob.set_health(clamp(mob.get_mana()-get_damage(), 0, mob.MANA_MAX))
		
	return is_done

# Déclaration de la méthode de récupération de la mana
func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.INT]/2.0, 0, MANA_MAX))

# Déclaration de la méthode de réinitialisation
func reborn() -> void:
	super.reborn()
	set_health(HEALTH_MAX)
	set_mana(int(MANA_MAX/2.0*get_stats()[features.INT]/20.0))
	set_damage(randi_range(4, get_stats()[features.FOR]))
	set_cac(true)
