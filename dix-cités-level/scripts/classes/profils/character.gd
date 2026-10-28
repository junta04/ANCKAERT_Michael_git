class_name Character

extends Resource

enum features { FOR, DEX, CON, INT, SAG, CHA }

# Nom affiché de l'objet
var character_name: String = ""

# Description visible dans l'inventaire
var description: String = ""

# Icône représentant l'objet dans l'interface
var portrait: Texture2D

# Caractéristiques: Force, Desctérité, Sagesse, Intellignece, Charisme
var stats: Array[int] = [10, 10, 10, 10, 10, 10]

# Vie du personnage
var health: int = 100

# Mana du personnage
var mana: int = 100

# Dégât
var damage: int

var cac: bool 

var HEALTH_MAX: int
var MANA_MAX: int

# Constructeur de la classe (optionnel)
func _init(p_name: String = "", p_portrait: Texture2D = null, p_description: String = "", p_stats: Array[int] = [10, 10, 10, 10, 10, 10]) -> void:
	set_character_name(p_name)
	set_portrait(p_portrait)
	set_description(p_description)
	set_stats(p_stats)
	HEALTH_MAX= 10 * get_stats()[features.CON]
	set_health(HEALTH_MAX)
	MANA_MAX = 10 * get_stats()[features.INT]
	set_mana(0)
	set_damage(10)
	set_cac(true)
	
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
	
func is_alive() -> bool:
	return true if get_health() > 0 else false

# --- Setters ---
func set_character_name(p_name: String) -> void:
	character_name = p_name

func set_portrait(p_portrait: Texture2D) -> void:
	portrait = p_portrait

func set_description(p_description: String) -> void:
	description = p_description
	
func set_stats(p_stats:  Array[int]) -> void:
	stats = p_stats
	
func set_health(p_health:  int) -> void:
	health = p_health
	
func set_mana(p_mana:  int) -> void:
	mana = p_mana
	
func set_damage(p_damage:  int) -> void:
	damage = p_damage

func set_cac(p_cac:  bool) -> void:
	cac = p_cac

func fight(targets: Array[Character], current_target: int) -> bool:
	var current_mana = get_mana()
	if get_mana() >= get_damage() and targets.size() > 0:
		if targets[current_target].is_alive():
			set_mana(clamp(get_mana()-get_damage(), 0, MANA_MAX))
			targets[current_target].set_health(clamp(targets[current_target].get_health()-randi_range(5, get_damage()), 0, targets[current_target].HEALTH_MAX))
	return true if current_mana  >= get_damage() and targets.size() > 0 else false
	
func fight_all(targets: Array[Character]) -> bool:
	var current_mana = get_mana()
	if get_mana() >= get_damage() and targets.size() > 0:
		for target in targets:
			if target.is_alive():
				set_mana(clamp(get_mana()-get_damage(), 0, MANA_MAX))
				target.set_health(clamp(target.get_health()-randi_range(1, get_damage()), 0, target.HEALTH_MAX))
	return true if current_mana  >= get_damage() and targets.size() > 0 else false
	
func recover_mana() -> void:
	set_mana(clamp(get_mana() + get_stats()[features.INT]/2.0, 0, MANA_MAX))

func reborn() -> void:
	pass
