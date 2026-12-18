class_name Character

extends Resource

enum features { FOR, DEX, CON, INT, SAG, CHA }
enum states_enabled {normal, freezed, burned, electrocuted, protected, weakened, healed, dead}

# Nom affiché de l'objet
var character_name: String = "":
	set = set_character_name, get = get_character_name
	
# Description visible dans l'inventaire
var description: String = "":
	set = set_description, get = get_description
	
# Icône représentant l'objet dans l'interface
var portrait: Texture2D:
	set = set_portrait, get = get_portrait

# Caractéristiques: Force, Desctérité, Sagesse, Intellignece, Charisme
var stats: Array[int] = [10, 10, 10, 10, 10, 10]:
	set = set_stats, get = get_stats

# Vie du personnage
var health: int = 100:
	set = set_health, get = get_health

# Mana du personnage
var mana: int = 100:
	set = set_mana, get = get_mana

# Dégât
var damage: int:
	set = set_damage, get = get_damage

# Si combat au corps à corps
var cac: bool:
	set = set_cac, get = is_cac

# Si dégâts spéciaux
var states: Array[bool] = [true, false, false, false, false, false, false, false]:
	set = set_states, get = get_states

# Position de base pour les projectiles
var pos = Vector2():
	set = set_pos, get = get_pos

# Stats MAX
var HEALTH_MAX: int
var MANA_MAX: int


# Constructeur de la classe de base
func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int] = [10, 10, 10, 10, 10, 10], p_states: Array[bool] = [true, false, false, false, false, false, false, false]) -> void:
	set_character_name(p_name)
	set_portrait(p_portrait)
	set_description(p_description)
	set_stats(p_stats)
	HEALTH_MAX = int(7.5 * get_stats()[features.CON] + 2.5 * get_stats()[features.CHA])
	set_health(HEALTH_MAX)
	MANA_MAX = 20 * get_stats()[features.INT]
	set_mana(0)
	set_damage(10)
	set_cac(true)
	set_states(p_states)
	set_pos(Vector2(-70, 40))
	
# --- Getters ---
func get_character_name() -> String:
	return character_name

func get_portrait() -> Texture2D:
	return portrait

func get_description() -> String:
	return description

func get_stats() -> Array[int]:
	return stats
	
func get_health() -> int:
	return health
	
func get_mana() -> int:
	return mana
	
func get_damage() -> int:
	return damage
	
func is_cac() -> bool:
	return cac
	
func get_states() -> Array[bool]:
	return states

func get_pos() -> Vector2:
	return pos
	
func is_alive() -> bool:
	return true if get_health() > 0 else false

# --- Setters ---
func set_character_name(p_name: String) -> void:
	character_name = p_name

func set_portrait(p_portrait: Texture2D) -> void:
	portrait = p_portrait

func set_description(p_description: String) -> void:
	description = p_description
	
func set_stats(p_stats: Array[int]) -> void:
	stats = p_stats
	
func set_health(p_health: int) -> void:
	health = p_health
	
func set_mana(p_mana: int) -> void:
	mana = p_mana
	
func set_damage(p_damage: int) -> void:
	damage = p_damage

func set_cac(p_cac: bool) -> void:
	cac = p_cac
	
func set_states(p_state: Array[bool]) -> void:
	states = p_state
	
func set_state(p_indice, p_state: bool) -> void:
	states[p_indice] = p_state
	
func set_pos(p_pos: Vector2) -> void:
	pos = p_pos

# Déclaration de la méthode de combat simple
func fight(targets: Array, current_target: int, _allies: Array = []) -> bool:
	var current_mana = get_mana()
	if current_mana  >= get_damage() and targets.size() > 0:
		if targets[current_target].is_alive():
			set_mana(clamp(current_mana - get_damage(), 0, MANA_MAX))
			targets[current_target].set_health(clamp(targets[current_target].get_health()-randi_range(5, get_damage()), 0, targets[current_target].HEALTH_MAX))
	return true if current_mana  >= get_damage() and targets.size() > 0 else false

# Déclaration de la méthode de combat spécial
func fight_all(targets: Array, _allies: Array =[]) -> bool:
	var current_mana = get_mana()
	if current_mana >= get_damage() and targets.size() > 0:
		for target in targets:
			if target.is_alive():
				set_mana(clamp(current_mana-get_damage(), 0, MANA_MAX))
				target.set_health(clamp(target.get_health()-randi_range(3, get_damage()), 0, target.HEALTH_MAX))
	return true if current_mana  >= get_damage() and targets.size() > 0 else false

# Déclaration de la méthode du déclenchement du personnage
func trigger_power(targets: Array, current_target: int, allies: Array =[]) -> bool:
	var current_mana = get_mana()
	var is_done
	if is_cac():
		is_done = fight(targets, current_target, allies)
		targets[current_target].set_damage(clamp(targets[current_target].get_damage()-(10*targets.size()), 0, get_stats()[features.FOR]))
	else:
		is_done = fight_all(targets, allies)
		targets[current_target].set_damage(clamp(targets[current_target].get_damage()-(5*targets.size()), 0, get_stats()[features.FOR]))
	set_mana(0)
	return is_done and current_mana >= int(MANA_MAX/2.0)

# Déclaration de la méthode de récupération de la mana
func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.INT]/1.5, 0, MANA_MAX))

# Déclaration de la méthode de réinitialisation
func reborn() -> void:
	pass
